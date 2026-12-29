import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_around_reader.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../events/post_event_fixtures.dart';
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
  late TunnelAroundReader reader;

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

  /// A report that shows [text], closed at [closedAt] or still a draft.
  Future<void> saveReport(
    String id,
    String text, {
    DateTime? closedAt,
    String title = 'Launch day',
    String? confirmedTitle,
    bool isChanged = false,
    int createdSecond = 0,
  }) async {
    final version = '$id-v1';
    await save(
      taskDocumentVersionEntry(id: version, documentId: id, markdown: text),
    );
    final report = taskDocumentEntry(
      id: id,
      title: title,
      clock: const {'a': 1},
      current: isChanged
          ? taskDocumentRef(2, id: '$id-v2')
          : taskDocumentRef(1, id: version),
      closings: closedAt == null
          ? null
          : [
              TaskDocumentClosing(
                versionId: version,
                title: confirmedTitle ?? title,
                closedAt: closedAt,
              ),
            ],
    );
    await save(
      report.copyWith(
        meta: report.meta.copyWith(
          createdAt: report.meta.createdAt.add(
            Duration(seconds: createdSecond),
          ),
        ),
      ),
      under: _event,
    );
  }

  setUp(() async {
    await bench.setUp();
    reader = TunnelAroundReader(
      db: bench.journalDb,
      photoOnDevice: (image) => '/on/device/${image.data.imageFile}',
      messages: AppLocalizationsEn.new,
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

  test('holds what led up to it, what came since, and its report at the '
      'date it was closed', () async {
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
    await saveReport(
      'report',
      'We lined up.',
      closedAt: DateTime(2026, 5, 14, 22),
    );

    final around = (await reader.read(_event))!;
    expect(around.eventId, _event);
    expect(around.title, 'Launch day');
    final byId = {for (final it in around.sources) it.id: it};
    expect(
      {for (final it in around.sources) it.id: it.at},
      {
        'plan': before,
        'memo': after,
        'photo': taken,
        'report': DateTime(2026, 5, 14, 22),
      },
    );
    expect(
      {for (final it in around.sources) it.id: it.checkIn.kind},
      {
        'plan': TunnelCheckInKind.note,
        'memo': TunnelCheckInKind.recording,
        'photo': TunnelCheckInKind.photo,
        'report': TunnelCheckInKind.report,
      },
    );
    expect(byId['plan']!.checkIn.ownWords, 'Pack the good fish.');
    expect(byId['plan']!.checkIn.path, '/events/$_event/entries/plan');
    expect(byId['memo']!.checkIn.summary, 'Still hearing it.');
    expect(byId['memo']!.checkIn.recording?.meta.id, 'memo');
    expect(byId['photo']!.photoPath, startsWith('/on/device/'));
    // A report with the title of its event is not named twice.
    expect(byId['report']!.checkIn.summary, isNull);
    expect(byId['report']!.checkIn.ownWords, 'We lined up.');
    expect(byId['report']!.checkIn.path, '/events/$_event/report/report');
    // Nothing here can be marked: the event is what counts.
    expect(around.sources.any((it) => it.checkIn.canMark), isFalse);
  });

  test('knows where each thing was recorded, but not where the report was '
      'closed', () async {
    Geolocation located(DateTime at) => Geolocation(
      createdAt: at,
      latitude: 20,
      longitude: 30,
      geohashString: '',
    );
    final note = _note('there', _launched, 'We lined up.');
    await save(note.copyWith(geolocation: located(_launched)), under: _event);
    final closedAt = DateTime(2026, 5, 13, 22);
    await saveReport('report', 'We lined up.', closedAt: closedAt);
    final report = await bench.journalDb.journalEntityById('report');
    await save(report!.copyWith(geolocation: located(closedAt)));

    final sources = (await reader.read(_event))!.sources;
    expect(
      {for (final it in sources) it.id: it.place?.latitude},
      {'there': 20, 'report': null},
    );
  });

  test('an imported post is there with its words, one without any is '
      'not', () async {
    await save(nuukPost(at: _launched), under: _event);
    await save(nuukPost(id: 'mute', text: null), under: _event);
    final post = (await reader.read(_event))!.sources.single;
    expect(post.id, 'nuuk-post');
    expect(post.at, _launched);
    expect(post.checkIn.kind, TunnelCheckInKind.post);
    expect(post.checkIn.name, 'Instagram');
    expect(post.checkIn.ownWords, 'The whole harbour came out to wave.');
    expect(post.checkIn.path, '/events/$_event/entries/nuuk-post');
    expect(post.checkIn.canMark, isFalse);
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

  test('the report is the text the user confirmed, by its own title, and none '
      'while it is a draft or empty', () async {
    Future<TunnelReport?> read() async => (await readTunnelReports(
      bench.journalDb,
      await bench.journalDb.getBulkLinkedEntities({_event}),
    ))[_event];
    await saveReport('draft', 'Not finished.');
    expect(await read(), isNull);

    await saveReport(
      'report',
      'We lined up.',
      closedAt: DateTime(2026, 5, 14),
      title: 'The countdown',
      isChanged: true,
    );
    expect((await read())!.text, 'We lined up.');
    expect(
      (await reader.read(_event))!.sources.single.checkIn.summary,
      'The countdown',
    );

    // A new title is the user's to confirm first, like a new text.
    await saveReport(
      'report-named',
      'We lined up.',
      closedAt: DateTime(2026, 5, 14),
      title: 'The countdown',
      confirmedTitle: 'Launch log',
      isChanged: true,
      createdSecond: 5,
    );
    expect((await read())!.title, 'Launch log');

    // Two for a moment, as after a deletion on another device.
    await saveReport(
      'newer',
      'We lined up again.',
      closedAt: DateTime(2026, 5, 13),
      createdSecond: 9,
    );
    expect((await read())!.document.meta.id, 'newer');

    await saveReport(
      'blank',
      ' ',
      closedAt: DateTime(2026, 6),
      createdSecond: 20,
    );
    expect(await read(), isNull);
  });
}
