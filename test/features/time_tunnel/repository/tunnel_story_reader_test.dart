import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_story_reader.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../test_utils.dart';

const _event = 'launch';
final _launched = DateTime(2026, 5, 13, 9);

Metadata _meta(String id, DateTime at, {bool private = false}) => Metadata(
  id: id,
  createdAt: at,
  updatedAt: at,
  dateFrom: at,
  dateTo: at,
  private: private,
);

JournalEntity _note(String id, DateTime at, String text, {bool? private}) =>
    JournalEntity.journalEntry(
      meta: _meta(id, at, private: private ?? false),
      entryText: EntryText(plainText: text),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  var links = 0;
  late TunnelStoryReader reader;

  Future<void> save(JournalEntity entity, {String? under}) async {
    await bench.journalDb.updateJournalEntity(entity);
    if (under == null) return;
    await bench.journalDb.upsertEntryLink(
      EntryLink.basic(
        id: 'link-${links++}',
        fromId: under,
        toId: entity.meta.id,
        createdAt: _launched,
        updatedAt: _launched,
        vectorClock: null,
      ),
    );
  }

  /// A chapter that shows [text], sealed at [sealedAt] or still a draft.
  Future<void> chapter(
    String id,
    String text, {
    DateTime? sealedAt,
    String title = 'Launch day',
  }) async {
    final version = '$id-v1';
    await save(
      taskDocumentVersionEntry(id: version, documentId: id, markdown: text),
    );
    await save(
      taskDocumentEntry(
        id: id,
        title: title,
        clock: const {'a': 1},
        current: taskDocumentRef(1, id: version),
        seal: sealedAt == null
            ? null
            : TaskDocumentSeal(versionId: version, sealedAt: sealedAt),
      ),
      under: _event,
    );
  }

  setUp(() async {
    await bench.setUp();
    reader = TunnelStoryReader(
      db: bench.journalDb,
      photoOnDevice: (image) => '/on/device/${image.data.imageFile}',
    );
    await save(
      JournalEntity.event(
        meta: _meta(_event, _launched),
        data: const EventData(
          title: 'Launch day',
          stars: 0,
          status: EventStatus.completed,
        ),
      ),
    );
  });
  tearDown(bench.tearDown);

  test('there is none about an event that is not there to see', () async {
    await save(_note('elsewhere', _launched, 'No event at all.'));
    expect(await reader.read('gone'), isNull);
    expect(await reader.read('elsewhere'), isNull);
  });

  test('holds what led up to it, what came since, and each sealed chapter at '
      'the date it was sealed', () async {
    final before = DateTime(2026, 4, 2, 20);
    final after = DateTime(2028, 5, 13, 21);
    final taken = DateTime(2026, 5, 13, 10, 30);
    await save(_note('plan', before, ' Pack the good fish. '), under: _event);
    await save(_note('timer', before, '  '), under: _event);
    await save(
      penguinRecording('memo', after, 'Two years on, I still hear the count.'),
      under: _event,
    );
    final line = TestAiResponseFactory.create(
      id: 'line',
      type: AiResponseType.audioSummary,
      dateFrom: after,
    );
    await save(
      line.copyWith(data: line.data.copyWith(oneLiner: 'Still hearing it.')),
      under: 'memo',
    );
    await save(
      TestImageFactory.create(id: 'photo', dateFrom: taken),
      under: _event,
    );
    await chapter('first', 'We lined up.', sealedAt: DateTime(2026, 5, 14, 22));
    await chapter(
      'later',
      'It meant more than I knew.',
      sealedAt: DateTime(2028, 5, 14, 8),
      title: 'Two years on',
    );
    await chapter('draft', 'Not finished.');

    final story = (await reader.read(_event))!;
    expect(story.eventId, _event);
    expect(story.title, 'Launch day');
    final byId = {for (final it in story.sources) it.id: it};
    expect(
      {for (final it in story.sources) it.id: it.at},
      {
        'plan': before,
        'memo': after,
        'photo': taken,
        'first': DateTime(2026, 5, 14, 22),
        'later': DateTime(2028, 5, 14, 8),
      },
    );
    expect(
      {for (final it in story.sources) it.id: it.checkIn.kind},
      {
        'plan': TunnelCheckInKind.note,
        'memo': TunnelCheckInKind.recording,
        'photo': TunnelCheckInKind.photo,
        'first': TunnelCheckInKind.chapter,
        'later': TunnelCheckInKind.chapter,
      },
    );
    expect(byId['plan']!.checkIn.ownWords, 'Pack the good fish.');
    expect(byId['plan']!.checkIn.path, '/events/$_event/entries/plan');
    expect(byId['memo']!.checkIn.summary, 'Still hearing it.');
    expect(byId['memo']!.checkIn.recording?.meta.id, 'memo');
    expect(byId['photo']!.photoPath, startsWith('/on/device/'));
    // A chapter with the title of its event is not named twice.
    expect(byId['first']!.checkIn.summary, isNull);
    expect(byId['first']!.checkIn.ownWords, 'We lined up.');
    expect(byId['first']!.checkIn.path, '/events/$_event/chapters/first');
    expect(byId['later']!.checkIn.summary, 'Two years on');
    // Nothing here can be marked: the event is what counts.
    expect(story.sources.any((it) => it.checkIn.canMark), isFalse);
  });

  test('says nothing of what is private while that is hidden', () async {
    await save(
      _note('secret', _launched, 'Only for me.', private: true),
      under: _event,
    );
    await save(_note('open', _launched, 'For everyone.'), under: _event);
    Future<Set<String>> ids() async => {
      for (final TunnelCheckInSource(:id) in (await reader.read(
        _event,
      ))!.sources)
        id,
    };
    final private = (await bench.journalDb.getConfigFlagByName('private'))!;
    await bench.journalDb.upsertConfigFlag(private.copyWith(status: false));
    expect(await ids(), {'open'});
    await bench.journalDb.upsertConfigFlag(private.copyWith(status: true));
    expect(await ids(), {'open', 'secret'});
  });

  test('chapters come newest seal first, drafts and empty ones not at '
      'all', () async {
    await chapter('old', 'Then.', sealedAt: DateTime(2026, 5, 14));
    await chapter('new', 'Now.', sealedAt: DateTime(2027, 5, 14));
    await chapter('blank', ' ', sealedAt: DateTime(2027, 6));
    await chapter('draft', 'Not finished.');
    final chapters = await readTunnelChapters(
      bench.journalDb,
      await bench.journalDb.getBulkLinkedEntities({_event}),
    );
    expect(
      [for (final it in chapters[_event]!) (it.document.meta.id, it.text)],
      [('new', 'Now.'), ('old', 'Then.')],
    );
  });
}
