import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';

import '../../../classes/listen_fixtures.dart';
import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../day_log_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  group('loadDayLog', () {
    final bench = RealJournalPersistence();
    setUp(bench.setUp);
    tearDown(bench.tearDown);

    Future<void> save(JournalEntity entity) =>
        bench.journalDb.updateJournalEntity(entity);

    Future<List<DayLogEntry>> load({bool showPrivate = false}) =>
        loadDayLog(bench.journalDb, logDay, showPrivate: showPrivate);

    test('has every kind of the day in the order they happened', () async {
      for (final entity in [
        logNote('late', logAt(23, 59), 'Good night'),
        logPhoto('photo', logAt(9)),
        logAudio('audio', logAt(12)),
        logVideo('video', logAt(13)),
        logTime('time', logAt(9), minutes: 30),
        logNote('early', logAt(0), 'Up early'),
        logNote('before', logAt(-1, 59), 'The day before'),
        logNote('after', logAt(24), 'The day after'),
        // Opened, and nothing written.
        logNote('empty', logAt(10), ' '),
        logTime('gone', logAt(11), minutes: 5, deleted: true),
      ]) {
        await save(entity);
      }
      expect(
        [for (final it in await load()) (it.id, it.kind)],
        const [
          ('early', DayLogKind.note),
          // As the time began first of the two.
          ('time', DayLogKind.time),
          ('photo', DayLogKind.photo),
          ('audio', DayLogKind.recording),
          ('video', DayLogKind.video),
          ('late', DayLogKind.note),
        ],
      );
    });

    test('a long episode under which songs ran is one sitting with them', () {
      ListenEntry played(String id, DateTime at, int minutes) => listenEntry(
        id: id,
        at: at,
        played: Duration(minutes: minutes),
      );
      final sittings = sittingsOf([
        played('episode', logAt(9), 120),
        played('song', logAt(9, 10), 3),
        played('later', logAt(9, 50), 4),
        played('after', logAt(11, 31), 4),
      ]);
      expect(
        [
          for (final sitting in sittings)
            [for (final it in sitting) it.meta.id],
        ],
        [
          ['episode', 'song', 'later'],
          ['after'],
        ],
      );
    });

    test('has what was listened to in one go in one, silence of more than '
        'half an hour between two', () async {
      ListenEntry song(String id, DateTime at) =>
          listenEntry(id: id, at: at, played: const Duration(minutes: 4));
      for (final entity in [
        song('second', logAt(9, 34)),
        song('first', logAt(9)),
        song('late', logAt(10, 9)),
        logNote('between', logAt(9, 10), 'Rowed on'),
        listenEntry(id: 'secret', at: logAt(9, 5), isPrivate: true),
        song('before', logAt(-1, 59)),
      ]) {
        await save(entity);
      }

      final log = await load();
      expect([for (final it in log) it.id], ['first', 'between', 'late']);
      expect(log.first.kind, DayLogKind.listening);
      expect(
        [for (final it in log.first.listens) it.meta.id],
        ['first', 'second'],
      );
      expect(log.first.tracked, Duration.zero);
      expect(
        log.first.words,
        'Thin Ice · The Emperors\nThin Ice · The Emperors',
      );
    });

    test('keeps songs of two categories apart, as a lockdown hides by '
        'category', () async {
      for (final (index, category) in ['choir', 'choir', null].indexed) {
        final song = listenEntry(id: 'song-$index', at: logAt(9, 5 * index));
        await save(
          song.copyWith(meta: song.meta.copyWith(categoryId: category)),
        );
      }
      expect(
        [for (final it in await load()) (it.categoryId, it.listens.length)],
        [('choir', 2), (null, 1)],
      );
    });

    test('has private entries only while they are shown', () async {
      await save(logAudio('secret', logAt(9), isPrivate: true));
      expect(await load(), isEmpty);
      expect((await load(showPrivate: true)).single.id, 'secret');
    });

    test(
      'names the task an entry is on, which can give it a category',
      () async {
        await save(logAudio('audio', logAt(9)));
        await save(
          JournalEntity.task(
            meta: logMeta('menu', logAt(8), category: 'kitchen'),
            data: TestTaskFactory.create(
              id: 'menu',
              title: 'Plan the menu',
            ).data,
          ),
        );
        await bench.journalDb.upsertEntryLink(
          EntryLink.basic(
            id: 'link',
            fromId: 'menu',
            toId: 'audio',
            createdAt: logDay,
            updatedAt: logDay,
            vectorClock: null,
          ),
        );
        final entry = (await load()).single;
        expect(entry.task?.data.title, 'Plan the menu');
        expect(entry.categoryId, 'kitchen');
      },
    );
  });

  test('a place is only one that was saved and can be on a map', () {
    expect(DayLogEntry(logAudio('a', logAt(9))).place, isNull);
    expect(
      DayLogEntry(logAudio('a', logAt(9), place: (0, 0))).place,
      isNull,
      reason: 'what a source without a fix reports',
    );
    expect(
      DayLogEntry(logAudio('a', logAt(9), place: brandenburgGate)).place,
      isNotNull,
    );
  });

  test('the day has a morning, an afternoon and an evening', () {
    DayPart part(int hour) => DayLogEntry(logPhoto('p', logAt(hour))).part;
    expect([part(0), part(11)], everyElement(DayPart.morning));
    expect([part(12), part(17)], everyElement(DayPart.afternoon));
    expect([part(18), part(23)], everyElement(DayPart.evening));
  });

  test('tracked time runs along what was recorded during it', () {
    final during = trackedDuring([
      DayLogEntry(logAudio('before', logAt(8))),
      DayLogEntry(logTime('long', logAt(9), minutes: 120)),
      DayLogEntry(logAudio('in-long', logAt(9))),
      DayLogEntry(logTime('short', logAt(10), minutes: 10)),
      DayLogEntry(logPhoto('in-both', logAt(10, 5))),
      DayLogEntry(logPhoto('in-long-again', logAt(10, 10))),
      DayLogEntry(logPhoto('after', logAt(11))),
    ]);
    expect(
      {for (final MapEntry(:key, :value) in during.entries) key: value.id},
      {
        'long': 'long',
        'in-long': 'long',
        'short': 'short',
        'in-both': 'short',
        'in-long-again': 'long',
      },
    );
  });

  group('withoutRoughPlaces', () {
    /// Whether each of a day with these accuracies is still on the map.
    List<bool> placed(List<double?> accuracies) => [
      for (final it in withoutRoughPlaces([
        for (final (i, accuracy) in accuracies.indexed)
          DayLogEntry(
            logAudio(
              '$i',
              logAt(8 + i),
              place: brandenburgGate,
              accuracy: accuracy,
            ),
          ),
      ]))
        it.place != null,
    ];

    test('leaves rough places out where there is a precise one', () {
      expect(placed([12, 50000, 300, 40]), [true, false, false, true]);
    });

    test('a hundred metres is still precise', () {
      expect(placed([100, 100.1]), [true, false]);
      expect(placed([100.1, 50000]), [true, true]);
    });

    test('keeps the rough ones of a day that has no others', () {
      expect(placed([50000, 300]), [true, true]);
    });

    test('keeps a place of unknown accuracy, which is no precise one', () {
      for (final unknown in [null, 0.0, -1.0, double.nan]) {
        expect(
          placed([12, unknown, 50000]),
          [true, true, false],
          reason: '$unknown',
        );
        expect(placed([unknown, 50000]), [true, true], reason: '$unknown');
      }
    });

    test('a precise fix that cannot be on a map does not count', () {
      final day = [
        DayLogEntry(
          logAudio('zero', logAt(8), place: (0, 0), accuracy: 5),
        ),
        DayLogEntry(
          logAudio('rough', logAt(9), place: timesSquare, accuracy: 50000),
        ),
      ];
      expect(withoutRoughPlaces(day).last.place, isNotNull);
    });

    test('keeps the entry, its task and what was saved with it', () {
      final task = TestTaskFactory.create(id: 'menu', title: 'Plan the menu');
      final rough = DayLogEntry(
        logAudio('rough', logAt(9), place: timesSquare, accuracy: 50000),
        task: task,
      );
      final it = withoutRoughPlaces([
        DayLogEntry(
          logAudio('near', logAt(8), place: brandenburgGate, accuracy: 5),
        ),
        rough,
      ]).last;
      expect(it.isTooRough, isTrue);
      expect(it.entity, same(rough.entity));
      expect(it.task, same(task));
      expect(it.savedPlace, rough.entity.geolocation);
    });
  });
}
