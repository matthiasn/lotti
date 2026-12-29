import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/features/events/service/post_event_maker.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../post_event_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  late MockDomainLogger logger;
  late MockEntryCategoryMove moves;
  late List<String> transcribed;
  late List<String> assigned;

  PostEventMaker maker({PersistenceLogic? persistence}) => PostEventMaker(
    persistence: persistence ?? bench.persistenceLogic,
    journal: bench.journalRepository(),
    moves: moves,
    assignAgent: (event) async => assigned.add(event.meta.id),
    transcribe: (audioId, eventId) async => transcribed.add(audioId),
    logger: logger,
  );

  JournalImage image(String id) =>
      testImageEntry.copyWith(meta: testImageEntry.meta.copyWith(id: id));

  JournalAudio note(String id, {String? words}) => testAudioEntry.copyWith(
    meta: testAudioEntry.meta.copyWith(id: id),
    entryText: words == null ? null : EntryText(plainText: words),
  );

  Future<void> save(JournalEntity entity) =>
      bench.journalDb.updateJournalEntity(entity);

  /// What is linked from [id], in the order it was linked.
  Future<List<String>> linkedFrom(String id) async {
    final rows = await bench.journalDb.linksFromId(id, [false]).get();
    final links = rows.map(entryLinkFromLinkedDbEntry).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return [for (final it in links) it.toId];
  }

  /// The import of a photo saves and links it.
  FakePhotoLibrary library({Map<String, bool> broken = const {}}) =>
      FakePhotoLibrary(
        broken: broken,
        onImport: (id, linkedId) async {
          await save(image(id));
          await bench.persistenceLogic.createLink(
            fromId: linkedId!,
            toId: id,
          );
        },
      );

  setUp(() async {
    await bench.setUp();
    logger = MockDomainLogger();
    moves = MockEntryCategoryMove();
    when(
      () => moves.adoptInto(any(), subjectId: any(named: 'subjectId')),
    ).thenAnswer((_) async {});
    transcribed = [];
    assigned = [];
    await save(image('own-1'));
    await save(image('own-2'));
  });
  tearDown(bench.tearDown);

  test('an event has the post first, its photos, the chosen ones and the '
      'notes, and lasts as long as the photos', () async {
    final post = nuukPost(mediaIds: ['own-1', 'own-2'], private: true);
    final said = note('said', words: 'Nugget was cold.');
    final mute = note('mute');
    for (final it in [post, said, mute]) {
      await save(it);
    }
    final first = libraryPhoto(DateTime(2019, 9, 17, 9));
    final last = libraryPhoto(DateTime(2019, 9, 21, 12));
    final photos = library();
    final numbers = <int>[];

    final made = (await maker().make(
      post: post,
      title: 'Nuuk',
      categoryId: 'trips',
      photos: [last, first],
      library: photos,
      notes: [said, mute],
      onPhoto: numbers.add,
    ))!;

    final id = made.event.meta.id;
    final stored = await bench.journalDb.journalEntityById(id);
    final event = stored! as JournalEvent;
    expect(event.data.title, 'Nuuk');
    expect(event.data.status, EventStatus.completed);
    expect(event.meta.dateFrom, first.at);
    expect(event.meta.dateTo, last.at);
    expect(event.meta.categoryId, 'trips');
    expect(event.meta.private, isTrue);
    expect(await linkedFrom(id), [
      post.meta.id,
      'own-1',
      'own-2',
      'image-${first.id}',
      'image-${last.id}',
      'said',
      'mute',
    ]);
    expect(photos.imported.map((it) => it.categoryId).toSet(), {'trips'});
    expect(numbers, [1, 2]);
    expect(made.missingPhotos, 0);
    expect(assigned, [id]);
    // What has its words already is not sent off again.
    expect(transcribed, ['mute']);
    // The post is as it was imported.
    expect(await bench.journalDb.journalEntityById(post.meta.id), post);
  });

  test('without photos it is at the time of its post', () async {
    final post = nuukPost();
    await save(post);
    final made = await maker().make(post: post, title: 'Nuuk');
    expect(made!.event.meta.dateFrom, post.meta.dateFrom);
    expect(made.event.meta.dateTo, post.meta.dateFrom);
    expect(made.event.meta.private ?? false, isFalse);
  });

  test('photos that cannot be read are counted, and the others are '
      'added', () async {
    final post = nuukPost();
    await save(post);
    final [gone, unreadable, fine] = [
      for (final hour in [9, 10, 11]) libraryPhoto(DateTime(2019, 9, 19, hour)),
    ];
    final made = (await maker().make(
      post: post,
      title: 'Nuuk',
      photos: [gone, unreadable, fine],
      library: library(broken: {gone.id: false, unreadable.id: true}),
    ))!;
    expect(made.missingPhotos, 2);
    expect(
      await linkedFrom(made.event.meta.id),
      [post.meta.id, 'image-${fine.id}'],
    );
  });

  test('a note that cannot be linked does not cost the event', () async {
    final post = nuukPost();
    await save(post);
    when(
      () => moves.adoptInto('lost', subjectId: any(named: 'subjectId')),
    ).thenThrow(StateError('locked'));
    final made = await maker().make(
      post: post,
      title: 'Nuuk',
      notes: [note('lost'), note('kept')],
    );
    expect(made, isNotNull);
    expect(transcribed, ['kept']);
    verify(
      () => logger.error(
        LogDomain.persistence,
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'PostEventMaker.linkNote',
      ),
    ).called(1);
  });

  group('when saving goes wrong', () {
    late MockPersistenceLogic persistence;
    late JournalEvent event;

    setUp(() async {
      persistence = MockPersistenceLogic();
      event = (await bench.persistenceLogic.createEventEntry(
        data: const EventData(
          title: 'Nuuk',
          status: EventStatus.completed,
          stars: 0,
        ),
        entryText: const EntryText(plainText: ''),
      ))!;
    });

    void answers(JournalEvent? it) => when(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        private: any(named: 'private'),
      ),
    ).thenAnswer((_) async => it);

    test('there is no event', () async {
      answers(null);
      final made = await maker(
        persistence: persistence,
      ).make(post: nuukPost(), title: 'Nuuk');
      expect(made, isNull);
      expect(assigned, isEmpty);
    });

    for (final (how, link) in [
      ('with an error', () => throw StateError('locked')),
      ('without a word', () => false),
    ]) {
      test('an event whose post is not linked $how is deleted', () async {
        answers(event);
        when(
          () => persistence.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
          ),
        ).thenAnswer((_) async => link());
        final made = await maker(
          persistence: persistence,
        ).make(post: nuukPost(), title: 'Nuuk');
        expect(made, isNull);
        expect(assigned, isEmpty);
        final left = await bench.journalDb.journalEntityById(event.meta.id);
        expect(left?.meta.deletedAt, left == null ? isNull : isNotNull);
      });
    }

    test('a post that cannot be added is null', () async {
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
        ),
      ).thenThrow(StateError('locked'));
      expect(
        await maker(persistence: persistence).add(nuukPost(), 'event'),
        isNull,
      );
    });

    test('a post of which only a part could be added is taken out again, '
        'and what was there before stays', () async {
      final id = event.meta.id;
      final post = nuukPost(mediaIds: ['own-1', 'own-2']);
      await save(post);
      await bench.persistenceLogic.createLink(fromId: id, toId: 'own-1');
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
        ),
      ).thenAnswer((it) async {
        final toId = it.namedArguments[#toId] as String;
        if (toId == 'own-2') throw StateError('locked');
        return bench.persistenceLogic.createLink(fromId: id, toId: toId);
      });

      expect(await maker(persistence: persistence).add(post, id), isNull);
      expect(await linkedFrom(id), ['own-1']);

      // Asked again it is all there, and all of it can be undone.
      expect(await maker().add(post, id), [post.meta.id, 'own-2']);
    });
  });

  test('adding a post to an event can be undone, without what was there '
      'before', () async {
    final first = nuukPost(mediaIds: ['own-1']);
    final second = nuukPost(id: 'fjord-post', mediaIds: ['own-1', 'own-2']);
    await save(first);
    await save(second);
    final made = await maker().make(post: first, title: 'Nuuk');
    final id = made!.event.meta.id;

    final linked = await maker().add(second, id);
    expect(linked, ['fjord-post', 'own-2']);
    expect(await linkedFrom(id), [
      first.meta.id,
      'own-1',
      'fjord-post',
      'own-2',
    ]);

    await maker().takeBack(id, linked!);
    expect(await linkedFrom(id), [first.meta.id, 'own-1']);
  });
}
