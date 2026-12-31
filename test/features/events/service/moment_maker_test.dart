import 'dart:io';

import 'package:clock/clock.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/service/moment_maker.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  final from = DateTime(2026, 7, 16, 18, 30);
  final to = DateTime(2026, 7, 16, 21);
  late MockPersonTimelineRepository people;
  late MockDomainLogger logger;
  late List<(String, DateTime, String, String?)> imported;

  MomentMaker maker() => MomentMaker(
    persistence: bench.persistenceLogic,
    journal: bench.journalRepository(),
    people: people,
    importPhoto: (file, {required linkedId, required categoryId}) async {
      if (file.path == 'broken') throw StateError('no such photo');
      imported.add((
        file.path,
        await file.lastModified(),
        linkedId,
        categoryId,
      ));
      if (file.path == 'unreadable') return [];
      if (file.path != 'unstored') {
        await bench.journalDb.updateJournalEntity(
          testImageEntry.copyWith(
            meta: testImageEntry.meta.copyWith(id: file.path),
          ),
        );
      }
      if (file.path != 'unlinked') {
        await bench.persistenceLogic.createLink(
          fromId: linkedId,
          toId: file.path,
        );
      }
      return [file.path];
    },
    videos: VideoImporter(
      db: bench.journalDb,
      persistence: bench.persistenceLogic,
      logger: logger,
      readFacts: (_) async => const Duration(seconds: 8),
    ),
    logger: logger,
  );

  setUp(() async {
    await bench.setUp();
    people = MockPersonTimelineRepository();
    logger = MockDomainLogger();
    imported = [];
    when(
      () => people.addToTimeline(
        personId: any(named: 'personId'),
        entryId: any(named: 'entryId'),
      ),
    ).thenAnswer((_) async => true);
  });
  tearDown(bench.tearDown);

  void verifyLogged(String subDomain) => verify(
    () => logger.error(
      LogDomain.persistence,
      any(),
      stackTrace: any(named: 'stackTrace', that: isNotNull),
      subDomain: subDomain,
    ),
  ).called(1);

  test('stores the event with its note, spot, people and photos, and it waits '
      'for a yes', () async {
    final numbers = <int>[];
    final at = DateTime(2026, 7, 16, 18, 35);
    final made = await withClock(
      Clock.fixed(DateTime(2026, 7, 17)),
      () => maker().make(
        title: 'Evening at the launch pad',
        notes: 'Place: Ice pad 4',
        span: (from: from, to: to),
        categoryId: 'trips',
        coordinates: (latitude: 64.18, longitude: -51.72),
        personIds: {'pip', 'skua'},
        photos: [
          (path: 'a', at: at, isVideo: false),
          (path: 'b', at: null, isVideo: false),
        ],
        onPhoto: numbers.add,
      ),
    );

    final id = made!.event.meta.id;
    final event =
        (await bench.journalDb.journalEntityById(id))! as JournalEvent;
    expect(event.data.title, 'Evening at the launch pad');
    expect(event.data.status, EventStatus.completed);
    expect(event.data.modelConsent, EventModelConsent.asked);
    expect(event.entryText?.plainText, 'Place: Ice pad 4');
    expect(event.meta.dateFrom, from);
    expect(event.meta.dateTo, to);
    expect(event.meta.categoryId, 'trips');
    expect(event.geolocation?.latitude, 64.18);
    expect(event.geolocation?.longitude, -51.72);
    expect(event.geolocation?.geohashString, isNotEmpty);
    for (final person in ['pip', 'skua']) {
      verify(() => people.addToTimeline(personId: person, entryId: id));
    }
    expect(imported, [('a', at, id, 'trips'), ('b', from, id, 'trips')]);
    expect(numbers, [1, 2]);
    expect(made.missingPhotos, 0);
  });

  test(
    'one still to come is planned, and has no spot without a place',
    () async {
      final made = await withClock(
        Clock.fixed(DateTime(2026, 7, 16)),
        () => maker().make(
          title: 'Launch',
          notes: '',
          span: (from: from, to: to),
        ),
      );
      expect(made!.event.data.status, EventStatus.planned);
      expect(made.event.geolocation, isNull);
      expect(imported, isEmpty);
    },
  );

  test('a photo or person that fails is logged, and the rest is '
      'added', () async {
    when(
      () => people.addToTimeline(
        personId: 'pip',
        entryId: any(named: 'entryId'),
      ),
    ).thenThrow(StateError('no link'));
    when(
      () => people.addToTimeline(
        personId: 'pebble',
        entryId: any(named: 'entryId'),
      ),
    ).thenAnswer((_) async => false);
    final made = await maker().make(
      title: 'Launch',
      notes: '',
      span: (from: from, to: to),
      personIds: ['pip', 'pebble', 'skua'],
      photos: [
        (path: 'broken', at: null, isVideo: false),
        (path: 'unreadable', at: null, isVideo: false),
        (path: 'unstored', at: null, isVideo: false),
        (path: 'unlinked', at: null, isVideo: false),
        (path: 'fine', at: null, isVideo: false),
      ],
    );
    verify(
      () => people.addToTimeline(
        personId: 'skua',
        entryId: made!.event.meta.id,
      ),
    );
    expect(imported.map((it) => it.$1), [
      'unreadable',
      'unstored',
      'unlinked',
      'fine',
    ]);
    expect(made!.missingPhotos, 4);
    expect(made.missingPeople, 2);
    verifyLogged('MomentMaker.addPerson');
    verifyLogged('MomentMaker.importPhoto');
  });

  test('a video comes along as an entry of its own, and one that is gone is '
      'counted', () async {
    final folder = Directory.systemTemp.createTempSync('moment');
    addTearDown(() => folder.deleteSync(recursive: true));
    final copy = File('${folder.path}/a.mov')..writeAsStringSync('video');
    final at = DateTime(2026, 7, 16, 18, 35);
    final numbers = <int>[];
    final made = await maker().make(
      title: 'Launch',
      notes: '',
      span: (from: from, to: to),
      categoryId: 'trips',
      photos: [
        (path: copy.path, at: at, isVideo: true),
        (path: '${folder.path}/gone.mov', at: null, isVideo: true),
      ],
      onPhoto: numbers.add,
    );
    final linked = await bench.journalRepository().getLinkedEntities(
      linkedTo: made!.event.meta.id,
    );
    final video = linked.single as JournalVideo;
    expect(video.data.capturedAt, at);
    expect(video.data.duration, const Duration(seconds: 8));
    expect(video.meta.categoryId, 'trips');
    expect(File(getFullVideoPath(video)).readAsStringSync(), 'video');
    expect(imported, isEmpty);
    expect(numbers, [1, 2]);
    expect(made.missingPhotos, 1);
  });

  test('adds nothing to an event that was not stored', () async {
    final persistence = MockPersistenceLogic();
    when(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        geolocation: any(named: 'geolocation'),
      ),
    ).thenAnswer((_) async => null);
    final made =
        await MomentMaker(
          persistence: persistence,
          journal: MockJournalRepository(),
          people: people,
          importPhoto: (XFile _, {required linkedId, required categoryId}) =>
              fail('imports a photo'),
          videos: MockVideoImporter(),
          logger: logger,
        ).make(
          title: 'Launch',
          notes: '',
          span: (from: from, to: to),
          personIds: ['pip'],
          photos: [(path: 'a', at: null, isVideo: false)],
        );
    expect(made, isNull);
    verifyZeroInteractions(people);
  });
}
