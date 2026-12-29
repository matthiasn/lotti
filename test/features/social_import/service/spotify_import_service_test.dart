import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/service/spotify_import_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';

import '../social_export_fixtures.dart';
import '../spotify_fixtures.dart';

/// A journal that takes no entry in [refused].
class _RefusingPersistenceLogic extends PersistenceLogic {
  new() : super(services: buildPersistenceServices());

  final refused = <String>{};

  /// Runs right before an entry is written.
  Future<void> Function(JournalEntity entry)? beforeWrite;

  @override
  Future<bool?> createDbEntity(
    JournalEntity journalEntity, {
    bool shouldAddGeolocation = true,
    bool enqueueSync = true,
    String? linkedId,
    bool linkCollapsed = false,
    Future<bool> Function()? precondition,
  }) async {
    await beforeWrite?.call(journalEntity);
    if (refused.contains(journalEntity.meta.id)) return null;
    return super.createDbEntity(
      journalEntity,
      shouldAddGeolocation: shouldAddGeolocation,
      enqueueSync: enqueueSync,
      linkedId: linkedId,
      linkCollapsed: linkCollapsed,
      precondition: precondition,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  group('readSpotifyHistory', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('spotify_read_'));
    tearDown(() => folder.deleteSync(recursive: true));

    Future<SpotifyHistoryProblem> problemOf(Map<String, Object> files) async {
      try {
        await readSpotifyHistory([writeZip(folder, 'my.zip', files)]);
      } on SpotifyHistoryException catch (exception) {
        return exception.problem;
      }
      fail('was read');
    }

    test('reads the plays of an export', () async {
      final history = await readSpotifyHistory([
        writeZip(
          folder,
          'my.zip',
          spotifyExport([spotifyRow(), spotifyEpisodeRow()]),
        ),
      ]);
      expect(history.plays.map((it) => it.data.title), [
        'Thin Ice',
        'Where the herring went',
      ]);
    });

    test(
      'an old and a new export name their files alike, and both count',
      () async {
        final history = await readSpotifyHistory([
          writeZip(
            folder,
            'old.zip',
            spotifyExport([
              spotifyRow(ts: '2019-01-01T10:00:00Z', track: 'Both'),
              spotifyRow(ts: '2018-01-01T10:00:00Z', track: 'Old'),
              spotifyRow(played: 1000),
            ]),
          ),
          writeZip(
            folder,
            'new.zip',
            spotifyExport([
              spotifyRow(ts: '2019-01-01T10:00:00Z', track: 'Both'),
              spotifyRow(ts: '2020-01-01T10:00:00Z', track: 'New'),
              spotifyRow(played: 1000),
            ]),
          ),
          // Nothing of it is a history, which does not matter beside one.
          writeZip(folder, 'other.zip', {'readme.txt': 'x'}),
        ]);
        expect(
          history.plays.map((it) => it.data.title),
          ['Old', 'Both', 'New'],
        );
        expect(history.short, 2);
      },
    );

    test('says what is wrong with a file', () async {
      expect(
        await problemOf({'MyData/StreamingHistory0.json': '[]'}),
        SpotifyHistoryProblem.accountData,
      );
      expect(
        await problemOf({'holiday/beach.jpg': 'jpg'}),
        SpotifyHistoryProblem.unknown,
      );
      expect(
        await problemOf({
          '$spotifyFolder/Streaming_History_Audio_0.json': '[{"ts": "20',
        }),
        SpotifyHistoryProblem.damaged,
      );
      final text = File('${folder.path}/no.zip')..writeAsStringSync('no zip');
      await expectLater(
        readSpotifyHistory([text.path]),
        throwsA(
          isA<SpotifyHistoryException>().having(
            (it) => it.problem,
            'problem',
            SpotifyHistoryProblem.damaged,
          ),
        ),
      );
    });
  });

  group('SpotifyImportService', () {
    final bench = RealJournalPersistence();
    late _RefusingPersistenceLogic persistence;
    late SpotifyImportService service;
    final plays = [
      for (var i = 0; i < 3; i++)
        spotifyPlay(DateTime(2019, 11, 5, 9, 5 * i), title: 'Song $i'),
    ];

    setUp(() async {
      await bench.setUp(
        persistenceLogic: () => persistence = _RefusingPersistenceLogic(),
      );
      service = SpotifyImportService(
        db: bench.journalDb,
        persistence: persistence,
      );
    });
    tearDown(bench.tearDown);

    Future<SpotifyImportResult> store(
      List<SpotifyPlay> plays, {
      bool Function()? isCancelled,
      List<int>? progress,
    }) => service.store(
      plays,
      onProgress: (done, _) => progress?.add(done),
      isCancelled: isCancelled ?? () => false,
    );

    Future<ListenEntry> stored(SpotifyPlay play) async =>
        (await bench.journalDb.journalEntityById(
              SpotifyImportService.idOf(play),
            ))!
            as ListenEntry;

    test('stores each play when it was, without a place', () async {
      final progress = <int>[];
      expect(await store(plays, progress: progress), (
        added: 3,
        failed: 0,
        cancelled: false,
      ));

      expect(progress, [3]);
      final entry = await stored(plays[1]);
      expect(entry.data.title, 'Song 1');
      expect(entry.meta.dateFrom, DateTime(2019, 11, 5, 9, 5));
      expect(entry.meta.dateTo, DateTime(2019, 11, 5, 9, 8));
      expect(entry.geolocation, isNull);
    });

    test('a second import adds only what is new', () async {
      await store(plays.take(2).toList());

      final plan = await service.plan(plays);
      expect(plan.fresh, [plays[2]]);
      expect(plan.known, 2);
      expect((await store(plays)).added, 1);
    });

    test(
      'what was deleted stays deleted, and what was written stays',
      () async {
        await store(plays);
        final gone = SpotifyImportService.idOf(plays[0]);
        await bench.journalRepository().deleteJournalEntity(gone);

        final plan = await service.plan(plays);
        expect((plan.fresh.length, plan.known, plan.deleted), (0, 2, 1));
        expect((await store(plays)).added, 0);
        final still = await bench.journalDb
            .getJournalEntitiesForIdsIncludingDeleted(
              {SpotifyImportService.idOf(plays[0])},
            );
        expect(still.single.isDeleted, isTrue);
      },
    );

    test('stops between two plays, says how far it got, and goes on', () async {
      var asked = 0;
      final progress = <int>[];
      final result = await store(
        plays,
        isCancelled: () => ++asked > 2,
        progress: progress,
      );
      expect(result, (added: 2, failed: 0, cancelled: true));
      expect(progress.last, 2);

      expect(await store(plays), (added: 1, failed: 0, cancelled: false));
    });

    test('says how far it got when the journal breaks', () async {
      final progress = <int>[];
      persistence.beforeWrite = (entry) async {
        if (entry.meta.id == SpotifyImportService.idOf(plays[2])) {
          throw StateError('disk full');
        }
      };
      await expectLater(store(plays, progress: progress), throwsStateError);
      expect(progress, [2]);
    });

    test('counts what the journal does not take', () async {
      persistence.refused.add(SpotifyImportService.idOf(plays[1]));
      expect(await store(plays), (added: 2, failed: 1, cancelled: false));
    });

    test(
      'one that came by sync meanwhile is neither added nor failed',
      () async {
        persistence.beforeWrite = (entry) async {
          persistence.beforeWrite = null;
          await bench.journalDb.updateJournalEntity(entry);
        };
        expect(await store(plays), (added: 2, failed: 0, cancelled: false));
      },
    );
  });
}
