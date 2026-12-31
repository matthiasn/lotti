import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/database/journal_update_result.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/dev_logger.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

import '../classes/task_document_fixtures.dart';
import '../features/github/pull_request_fixtures.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';
import 'test_utils.dart';

part 'journal_replication_model_conformance.dart';

/// Writes the JSON file an older build kept beside every entry. Nothing
/// writes one now, but [JournalDb.purgeDeleted] still removes those
/// left on disk.
void _leaveLegacyJson(String path) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync('{}');
}

enum _ConflictClockRelation {
  equal,
  incomingNewer,
  incomingOlder,
  concurrent,
}

class _ConflictMergeScenario {
  const new({
    required this.relation,
    required this.preExistingConflict,
    required this.baseA,
    required this.baseB,
    required this.bumpA,
    required this.bumpB,
  });

  final _ConflictClockRelation relation;
  final bool preExistingConflict;
  final int baseA;
  final int baseB;
  final int bumpA;
  final int bumpB;

  VectorClock get existingClock {
    return switch (relation) {
      _ConflictClockRelation.equal => VectorClock({
        'a': baseA,
        'b': baseB,
      }),
      _ConflictClockRelation.incomingNewer => VectorClock({
        'a': baseA,
        'b': baseB,
      }),
      _ConflictClockRelation.incomingOlder => VectorClock({
        'a': baseA + bumpA + 1,
        'b': baseB + bumpB,
      }),
      _ConflictClockRelation.concurrent => VectorClock({
        'a': baseA + bumpA + 1,
        'b': baseB,
      }),
    };
  }

  VectorClock get incomingClock {
    return switch (relation) {
      _ConflictClockRelation.equal => VectorClock({
        'a': baseA,
        'b': baseB,
      }),
      _ConflictClockRelation.incomingNewer => VectorClock({
        'a': baseA + bumpA + 1,
        'b': baseB + bumpB,
      }),
      _ConflictClockRelation.incomingOlder => VectorClock({
        'a': baseA,
        'b': baseB,
      }),
      _ConflictClockRelation.concurrent => VectorClock({
        'a': baseA,
        'b': baseB + bumpB + 1,
      }),
    };
  }

  VclockStatus get expectedStatus {
    return switch (relation) {
      _ConflictClockRelation.equal => VclockStatus.equal,
      _ConflictClockRelation.incomingNewer => VclockStatus.b_gt_a,
      _ConflictClockRelation.incomingOlder => VclockStatus.a_gt_b,
      _ConflictClockRelation.concurrent => VclockStatus.concurrent,
    };
  }

  @override
  String toString() {
    return '_ConflictMergeScenario('
        'relation: $relation, '
        'preExistingConflict: $preExistingConflict, '
        'baseA: $baseA, '
        'baseB: $baseB, '
        'bumpA: $bumpA, '
        'bumpB: $bumpB'
        ')';
  }
}

extension _AnyConflictMergeScenario on glados.Any {
  glados.Generator<_ConflictClockRelation> get conflictClockRelation =>
      glados.AnyUtils(this).choose(_ConflictClockRelation.values);

  glados.Generator<_ConflictMergeScenario> get conflictMergeScenario =>
      glados.CombinableAny(this).combine6(
        conflictClockRelation,
        glados.BoolAny(this).bool,
        glados.IntAnys(this).intInRange(0, 5),
        glados.IntAnys(this).intInRange(0, 5),
        glados.IntAnys(this).intInRange(0, 3),
        glados.IntAnys(this).intInRange(0, 3),
        (
          _ConflictClockRelation relation,
          bool preExistingConflict,
          int baseA,
          int baseB,
          int bumpA,
          int bumpB,
        ) => _ConflictMergeScenario(
          relation: relation,
          preExistingConflict: preExistingConflict,
          baseA: baseA,
          baseB: baseB,
          bumpA: bumpA,
          bumpB: bumpB,
        ),
      );
}

void main() {
  setUpAll(registerJournalDbTestFallbacks);

  JournalDb? db;
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockLoggingService = MockDomainLogger();
  late Directory testDirectory;

  group('JournalDb entity ops - ', () {
    // The expensive ~40-step migration ladder runs once for the whole file;
    // each test re-uses the instance and starts clean via clearAllTables.
    setUpAll(() async {
      db = JournalDb(inMemoryDatabase: true);
    });

    setUp(() async {
      testDirectory = setupTestDirectory();
      reset(mockLoggingService);
      registerJournalDbTestServices(
        updateNotifications: mockUpdateNotifications,
        loggingService: mockLoggingService,
        documentsDirectory: testDirectory,
      );
      await clearAllTables(db!);
      await initConfigFlags(db!, inMemoryDatabase: true);
    });

    tearDown(() async {
      unregisterJournalDbTestServices();
      if (testDirectory.existsSync()) {
        testDirectory.deleteSync(recursive: true);
      }
    });

    tearDownAll(() async {
      await db?.close();
      await getIt.reset();
    });

    group('Watch streams -', () {
      test('watchConflicts emits unresolved conflicts and updates', () async {
        final stream = db!
            .watchConflicts(ConflictStatus.unresolved)
            .asBroadcastStream();
        final initialFuture = stream.first;
        final afterInsertFuture = stream.skip(1).first;
        final afterResolveFuture = stream.skip(2).first;

        expect(await initialFuture, isEmpty);

        final now = DateTime(2024, 9);
        final conflict = Conflict(
          id: 'conflict-unresolved',
          versionKey: '',
          createdAt: now,
          updatedAt: now,
          serialized: jsonEncode(
            buildJournalEntry(
              id: 'conflict-entry',
              timestamp: now,
              text: 'Conflict entry',
            ).toJson(),
          ),
          schemaVersion: db!.schemaVersion,
          status: ConflictStatus.unresolved.index,
        );

        await db!.addConflict(conflict);
        expect(
          (await afterInsertFuture).map((c) => c.id),
          ['conflict-unresolved'],
        );

        await db!.resolveConflict(conflict);
        expect(await afterResolveFuture, isEmpty);
      });

      test('watchConflictById emits conflict updates', () async {
        const conflictId = 'conflict-by-id';
        final stream = db!.watchConflictById(conflictId).asBroadcastStream();
        final initialFuture = stream.first;
        final unresolvedFuture = stream.skip(1).first;
        final resolvedFuture = stream.skip(2).first;

        expect(await initialFuture, isEmpty);

        final now = DateTime(2024, 9, 2);
        final conflict = Conflict(
          id: conflictId,
          versionKey: '',
          createdAt: now,
          updatedAt: now,
          serialized: jsonEncode(
            buildJournalEntry(
              id: 'conflict-by-id-entry',
              timestamp: now,
              text: 'Conflict by id',
            ).toJson(),
          ),
          schemaVersion: db!.schemaVersion,
          status: ConflictStatus.unresolved.index,
        );

        await db!.addConflict(conflict);
        expect(
          (await unresolvedFuture).single.status,
          ConflictStatus.unresolved.index,
        );

        await db!.resolveConflict(conflict);
        expect(
          (await resolvedFuture).single.status,
          ConflictStatus.resolved.index,
        );
      });

      test(
        'conflictsByStatus uses the status/created_at index for newest-first '
        'lists',
        () async {
          final now = DateTime(2024, 9, 3);
          for (var i = 0; i < 20; i++) {
            await db!.addConflict(
              Conflict(
                id: 'indexed-conflict-$i',
                versionKey: '',
                createdAt: now.add(Duration(minutes: i)),
                updatedAt: now.add(Duration(minutes: i)),
                serialized: jsonEncode(
                  buildJournalEntry(
                    id: 'indexed-conflict-entry-$i',
                    timestamp: now,
                    text: 'Conflict $i',
                  ).toJson(),
                ),
                schemaVersion: db!.schemaVersion,
                status: i.isEven
                    ? ConflictStatus.unresolved.index
                    : ConflictStatus.resolved.index,
              ),
            );
          }
          await db!.customStatement('ANALYZE');

          final rows = await db!
              .customSelect(
                '''
                EXPLAIN QUERY PLAN
                SELECT *
                FROM conflicts
                WHERE status = ?
                ORDER BY created_at DESC
                LIMIT ?
                ''',
                variables: [
                  Variable.withInt(ConflictStatus.unresolved.index),
                  Variable.withInt(10),
                ],
              )
              .get();
          final details = rows.map((row) => row.data.toString()).join('\n');

          expect(details, contains('idx_conflicts_status_created_at'));
          expect(details, isNot(contains('USE TEMP B-TREE FOR ORDER BY')));
        },
      );
    });

    group('purgeDeleted files -', () {
      test(
        'missing media file does not prevent JSON descriptor cleanup',
        () async {
          final deletionTime = DateTime(2024, 1, 4, 11);
          final imageEntry = buildImageEntry(
            id: 'image-missing-media',
            timestamp: deletionTime,
            imageDirectory: '/images/2024/01/04/',
            imageFile: 'missing.jpg',
            deletedAt: deletionTime,
          );
          await db!.updateJournalEntity(imageEntry);

          final image = imageEntry as JournalImage;
          final docDir = getIt<Directory>();
          final imagePath = getFullImagePath(
            image,
            documentsDirectory: docDir.path,
          );
          // The media file was never written (or is already gone); only the
          // JSON file an older build wrote remains.
          final jsonPath = '$imagePath.json';
          _leaveLegacyJson(jsonPath);
          expect(File(imagePath).existsSync(), isFalse);

          await db!.purgeDeleted(backup: false).drain<void>();

          expect(File(jsonPath).existsSync(), isFalse);
        },
      );

      test('removes image files and JSON', () async {
        final deletionTime = DateTime(2024, 1, 1, 8);
        final imageEntry = buildImageEntry(
          id: 'image-to-delete',
          timestamp: deletionTime,
          imageDirectory: '/images/2024/01/01/',
          imageFile: 'image.jpg',
          deletedAt: deletionTime,
        );
        await db!.updateJournalEntity(imageEntry);

        final image = imageEntry as JournalImage;
        final docDir = getIt<Directory>();
        final imagePath = getFullImagePath(
          image,
          documentsDirectory: docDir.path,
        );
        await File(imagePath).create(recursive: true);
        await File(imagePath).writeAsBytes(const [1, 2, 3]);

        final jsonPath = '$imagePath.json';
        _leaveLegacyJson(jsonPath);

        await db!.purgeDeleted(backup: false).drain<void>();

        expect(File(imagePath).existsSync(), isFalse);
        expect(File(jsonPath).existsSync(), isFalse);
      });

      test('removes a video, its preview picture and JSON', () async {
        final deletionTime = DateTime(2024, 1, 3, 9);
        final video = JournalVideo(
          meta: Metadata(
            id: 'video-to-delete',
            createdAt: deletionTime,
            updatedAt: deletionTime,
            dateFrom: deletionTime,
            dateTo: deletionTime,
            deletedAt: deletionTime,
          ),
          data: VideoData(
            capturedAt: deletionTime,
            videoFile: 'clip.mp4',
            videoDirectory: '/videos/2024/01/03/',
          ),
        );
        await db!.updateJournalEntity(video);

        final videoPath = getFullVideoPath(video);
        final paths = [
          videoPath,
          videoPosterPath(videoPath),
          staysHereMarkerPath(videoPath),
          '$videoPath.json',
        ];
        for (final path in paths) {
          File(path)
            ..createSync(recursive: true)
            ..writeAsBytesSync(const [7, 8, 9]);
        }

        await db!.purgeDeleted(backup: false).drain<void>();

        for (final path in paths) {
          expect(File(path).existsSync(), isFalse, reason: path);
        }
      });

      test('a synced path that leads out of the documents directory deletes '
          'nothing there', () async {
        final outside = File(
          p.join(getIt<Directory>().parent.path, 'purge-bystander.mp4'),
        )..writeAsBytesSync(const [1]);
        addTearDown(() {
          if (outside.existsSync()) outside.deleteSync();
        });
        final deletionTime = DateTime(2024, 1, 3, 9);
        final video = JournalVideo(
          meta: Metadata(
            id: 'video-elsewhere',
            createdAt: deletionTime,
            updatedAt: deletionTime,
            dateFrom: deletionTime,
            dateTo: deletionTime,
            deletedAt: deletionTime,
          ),
          data: VideoData(
            capturedAt: deletionTime,
            videoFile: 'purge-bystander.mp4',
            videoDirectory: '/videos/../../',
          ),
        );
        expect(p.equals(getFullVideoPath(video), outside.path), isTrue);
        await db!.updateJournalEntity(video);

        await db!.purgeDeleted(backup: false).drain<void>();

        expect(outside.existsSync(), isTrue);
      });

      test('removes audio files and JSON', () async {
        final deletionTime = DateTime(2024, 1, 2, 9);
        final audioEntry = buildAudioEntry(
          id: 'audio-to-delete',
          timestamp: deletionTime,
          audioDirectory: '/audio/2024/01/02/',
          audioFile: 'clip.m4a',
          deletedAt: deletionTime,
        );
        await db!.updateJournalEntity(audioEntry);

        final audio = audioEntry as JournalAudio;
        final audioPath = await AudioUtils.getFullAudioPath(audio);
        await File(audioPath).create(recursive: true);
        await File(audioPath).writeAsBytes(const [4, 5, 6]);

        final jsonPath = '$audioPath.json';
        _leaveLegacyJson(jsonPath);

        await db!.purgeDeleted(backup: false).drain<void>();

        expect(File(audioPath).existsSync(), isFalse);
        expect(File(jsonPath).existsSync(), isFalse);
      });

      test('removes legacy JSON for deleted text entries', () async {
        final deletionTime = DateTime(2024, 1, 3, 10);
        final textEntry = buildTextEntry(
          id: 'text-to-delete',
          timestamp: deletionTime,
          text: 'Deleted journal',
          deletedAt: deletionTime,
        );
        await db!.updateJournalEntity(textEntry);

        final docDir = getIt<Directory>();
        final jsonPath = entityPath(textEntry, docDir);
        _leaveLegacyJson(jsonPath);

        await db!.purgeDeleted(backup: false).drain<void>();

        expect(File(jsonPath).existsSync(), isFalse);
      });

      test(
        'handles per-entity purge errors gracefully and continues',
        () async {
          final deletionTime = DateTime(2024, 1, 4, 11);
          // A deleted row whose serialized payload cannot be decoded forces
          // the per-entity error path; the loop must log it and keep purging
          // the remaining entities. (Missing files no longer error — deletes
          // are existence-checked.)
          final malformedRow = toDbEntity(
            buildTextEntry(
              id: 'malformed-purge-row',
              timestamp: deletionTime,
              text: 'will be corrupted',
              deletedAt: deletionTime,
            ),
          ).copyWith(serialized: 'not-json');
          await db!.upsertJournalDbEntity(malformedRow);

          final textEntry = buildTextEntry(
            id: 'text-still-deleted',
            timestamp: deletionTime,
            text: 'Should still be deleted',
            deletedAt: deletionTime,
          );
          await db!.updateJournalEntity(textEntry);

          final docDir = getIt<Directory>();
          final textJsonPath = entityPath(textEntry, docDir);
          _leaveLegacyJson(textJsonPath);

          await db!.purgeDeleted(backup: false).drain<void>();

          verify(
            () => mockLoggingService.error(
              LogDomain.database,
              any<Object>(),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'purgeDeleted',
            ),
          ).called(1);
          expect(File(textJsonPath).existsSync(), isFalse);
          // An unreadable row cannot be compacted, and is removed as before.
          expect(
            await db!.entityByIdIncludingDeleted('malformed-purge-row'),
            isNull,
          );
        },
      );
    });

    group('purgeDeleted -', () {
      test('creates backup when backup=true', () async {
        final docDir = getIt<Directory>();
        await createPlaceholderDbFile(docDir);

        final progress = await db!.purgeDeleted().toList();
        expect(progress, equals([1.0]));

        final backupDir = Directory('${docDir.path}/backup');
        final backups = backupDir.existsSync()
            ? backupDir.listSync()
            : <FileSystemEntity>[];
        expect(backups.whereType<File>(), isNotEmpty);
        expect(
          backups
              .whereType<File>()
              .first
              .path
              .split('/')
              .last
              .startsWith('db.'),
          isTrue,
        );
      });

      test('skips backup when backup=false', () async {
        final docDir = getIt<Directory>();
        final backupDir = Directory('${docDir.path}/backup');
        if (backupDir.existsSync()) {
          backupDir.deleteSync(recursive: true);
        }

        final progress = await db!.purgeDeleted(backup: false).toList();
        expect(progress, equals([1.0]));
        expect(backupDir.existsSync(), isFalse);
      });

      test('compacts deleted journal rows and keeps deleted dashboards and '
          'measurable types as the rows their deletion wrote', () async {
        final deletionTime = DateTime(2024, 2, 1, 8);
        final docDir = getIt<Directory>();
        await createPlaceholderDbFile(docDir);
        await seedDeletedDatabaseContent(db!, deletionTime);

        await db!.purgeDeleted(backup: false).toList();

        final dashboards = await db!.select(db!.dashboardDefinitions).get();
        final measurables = await db!.select(db!.measurableTypes).get();
        expect(dashboards.single.deleted, isTrue);
        expect(measurables.single.deleted, isTrue);
        // The journal row stays, compacted to the deletion's tombstone.
        final rows = await db!.select(db!.journal).get();
        expect(rows, hasLength(1));
        final tombstone = fromDbEntity(rows.single);
        expect(tombstone.isPurgedTombstone, isTrue);
        expect(tombstone.entryText, isNull);
      });

      test('reports completion once the journal is compacted', () async {
        final deletionTime = DateTime(2024, 2, 2, 9);
        await seedDeletedDatabaseContent(db!, deletionTime);

        final progress = await db!.purgeDeleted(backup: false).toList();
        expect(progress, equals([1.0]));
      });

      test('a late copy of a dashboard or measurable type from before its '
          'deletion is refused after a purge, not written back', () async {
        final deletedAt = DateTime(2024, 2, 4, 10);
        final dashboard = testDashboardConfig.copyWith(
          id: 'purged-dashboard',
          updatedAt: deletedAt,
          deletedAt: deletedAt,
          vectorClock: const VectorClock({'a': 2}),
        );
        final measurable = measurableWater.copyWith(
          id: 'purged-measurable',
          updatedAt: deletedAt,
          deletedAt: deletedAt,
          vectorClock: const VectorClock({'a': 2}),
        );
        await db!.upsertDashboardDefinition(dashboard);
        await db!.upsertMeasurableDataType(measurable);
        await db!.purgeDeleted(backup: false).drain<void>();

        final before = deletedAt.subtract(const Duration(days: 1));
        expect(
          await db!.upsertDashboardDefinition(
            dashboard.copyWith(
              updatedAt: before,
              deletedAt: null,
              vectorClock: const VectorClock({'a': 1}),
            ),
          ),
          0,
        );
        expect(
          await db!.upsertMeasurableDataType(
            measurable.copyWith(
              updatedAt: before,
              deletedAt: null,
              vectorClock: const VectorClock({'a': 1}),
            ),
          ),
          0,
        );
        expect(await db!.getDashboardById('purged-dashboard'), isNull);
        final rows = await db!.select(db!.measurableTypes).get();
        expect(rows.single.deleted, isTrue);
      });

      test(
        'purges deleted entries and their files across chunk boundaries',
        () async {
          final docDir = getIt<Directory>();
          final deletionTime = DateTime(2024, 2, 3, 10);
          // More deleted rows than one chunk holds, so the rowid walk has
          // to continue past its first page without skipping or repeating.
          const total = 1203;
          final paths = <String>[];
          for (var i = 0; i < total; i++) {
            final live = buildJournalEntry(
              id: 'chunk-$i',
              timestamp: deletionTime.add(Duration(seconds: i)),
              text: 'deleted $i',
            );
            final entry = live.copyWith(
              meta: live.meta.copyWith(deletedAt: deletionTime),
            );
            await db!.updateJournalEntity(entry);
            paths.add(entityPath(entry, docDir));
          }
          paths.forEach(_leaveLegacyJson);

          final progress = await db!.purgeDeleted(backup: false).toList();

          expect(progress, equals([1.0]));
          final rows = await db!.select(db!.journal).get();
          expect(rows, hasLength(total));
          expect(
            rows.map(fromDbEntity).where((e) => !e.isPurgedTombstone),
            isEmpty,
          );
          expect(paths.where((p) => File(p).existsSync()), isEmpty);
        },
      );

      test('returns 1.0 immediately when nothing to purge', () async {
        final progress = await db!.purgeDeleted(backup: false).toList();
        expect(progress, equals([1.0]));
      });
    });

    group('pull request tracking on a task -', () {
      Task version(Map<String, int> clock, {required bool tracks}) =>
          testTask.copyWith(
            meta: testTask.meta.copyWith(
              id: 'tracking-task',
              vectorClock: VectorClock(clock),
            ),
            data: testTask.data.copyWith(tracksPullRequests: tracks),
          );

      Future<bool> storedTracks() async =>
          ((await db!.journalEntityById('tracking-task'))! as Task)
              .data
              .tracksPullRequests;

      test('a newer version this device built from a copy read before '
          'tracking was on keeps it', () async {
        await db!.updateJournalEntity(version({'a': 2}, tracks: true));

        final result = await db!.updateJournalEntity(
          version({'a': 3}, tracks: false),
          fromThisDevice: true,
        );

        expect(result.applied, isTrue);
        expect(await storedTracks(), isTrue);
      });

      test('a received version is stored as it came, so every device holds '
          'the same row under its clock', () async {
        await db!.updateJournalEntity(version({'a': 2}, tracks: true));

        await db!.updateJournalEntity(version({'a': 2, 'b': 1}, tracks: false));

        expect(await storedTracks(), isFalse);
      });

      test('a local version turning tracking on is stored with it', () async {
        await db!.updateJournalEntity(version({'a': 1}, tracks: false));

        await db!.updateJournalEntity(
          version({'a': 2}, tracks: true),
          fromThisDevice: true,
        );

        expect(await storedTracks(), isTrue);
      });
    });

    group('purge keeps a tombstone (ADR 0095) -', () {
      final purgedAt = DateTime(2024, 3, 1, 12);
      final deletedAt = DateTime(2024, 2, 1, 9);
      const deletionClock = VectorClock({'a': 2});

      /// A task with labels, deleted under [deletionClock] on this device.
      JournalEntity deletedTask() {
        final task = testTask;
        return task.copyWith(
          meta: task.meta.copyWith(
            id: 'purged-task',
            vectorClock: deletionClock,
            deletedAt: deletedAt,
            labelIds: const ['label-1'],
          ),
        );
      }

      Future<List<String>> labeledIds(String journalId) async => [
        for (final row
            in await db!
                .customSelect(
                  'SELECT label_id FROM labeled WHERE journal_id = ?',
                  variables: [Variable.withString(journalId)],
                )
                .get())
          row.read<String>('label_id'),
      ];

      Future<JournalEntity> purgeDeletedTask() async {
        await db!.upsertLabelDefinition(
          LabelDefinition(
            id: 'label-1',
            createdAt: deletedAt,
            updatedAt: deletedAt,
            name: 'Label',
            color: '#30A46C',
            vectorClock: null,
          ),
        );
        await db!.updateJournalEntity(deletedTask());
        // The deleted row still carries its label until the purge.
        expect(await labeledIds('purged-task'), ['label-1']);
        await withClock(
          Clock.fixed(purgedAt),
          () => db!.purgeDeleted(backup: false).drain<void>(),
        );
        return (await db!.journalEntityByIdIncludingDeleted('purged-task'))!;
      }

      test('a purge compacts the deleted row to its id, dates, clock and '
          'deletion, and drops its labels', () async {
        final tombstone = await purgeDeletedTask();
        final task = deletedTask();

        expect(tombstone, isA<JournalEntry>());
        expect(tombstone.entryText, isNull);
        expect(tombstone.meta.vectorClock, deletionClock);
        expect(tombstone.meta.deletedAt, deletedAt);
        expect(tombstone.meta.purgedAt, purgedAt);
        expect(tombstone.meta.dateFrom, task.meta.dateFrom);
        expect(tombstone.meta.labelIds, isNull);
        expect(tombstone.meta.categoryId, isNull);
        expect(await labeledIds('purged-task'), isEmpty);
        final row = await db!.entityByIdIncludingDeleted('purged-task');
        expect(row!.deleted, isTrue);
        expect(row.task, isFalse);
      });

      test('a later purge leaves a tombstone as it is', () async {
        await purgeDeletedTask();

        final progress = await withClock(
          Clock.fixed(purgedAt.add(const Duration(days: 1))),
          () => db!.purgeDeleted(backup: false).toList(),
        );

        expect(progress, [1.0]);
        final tombstone = await db!.journalEntityByIdIncludingDeleted(
          'purged-task',
        );
        expect(tombstone!.meta.purgedAt, purgedAt);
      });

      test('a late copy of the version the deletion replaced is refused, '
          'not brought back', () async {
        await purgeDeletedTask();
        final older = deletedTask().copyWith(
          meta: deletedTask().meta.copyWith(
            vectorClock: const VectorClock({'a': 1}),
            deletedAt: null,
          ),
        );

        final result = await db!.updateJournalEntity(older);

        expect(result.applied, isFalse);
        expect(result.skipReason, JournalUpdateSkipReason.olderOrEqual);
        expect(await db!.journalEntityById('purged-task'), isNull);
      });

      test('an edit made concurrently with the deletion is a conflict for '
          'the user, not a resurrection', () async {
        await purgeDeletedTask();
        final concurrent = deletedTask().copyWith(
          meta: deletedTask().meta.copyWith(
            vectorClock: const VectorClock({'a': 1, 'b': 1}),
            deletedAt: null,
          ),
        );

        final result = await db!.updateJournalEntity(concurrent);

        expect(result.applied, isFalse);
        expect(result.skipReason, JournalUpdateSkipReason.conflict);
        expect(await db!.journalEntityById('purged-task'), isNull);
        final conflicts = await db!.conflictsForEntry('purged-task');
        expect(conflicts, hasLength(1));
      });

      test('a tombstone received over a live copy deletes that copy, which '
          'keeps its own fields under the tombstone clock', () async {
        final live = buildImageEntry(
          id: 'peer-image',
          timestamp: deletedAt,
          imageDirectory: '/images/2024/02/01/',
          imageFile: 'peer.jpg',
        );
        await db!.updateJournalEntity(
          live.copyWith(
            meta: live.meta.copyWith(
              vectorClock: const VectorClock({'a': 1}),
            ),
          ),
        );
        final tombstone = live
            .copyWith(
              meta: live.meta.copyWith(
                vectorClock: const VectorClock({'a': 2}),
                deletedAt: deletedAt,
              ),
            )
            .toPurgedTombstone(purgedAt);

        final result = await db!.updateJournalEntity(tombstone);

        expect(result.applied, isTrue);
        final stored = await db!.journalEntityByIdIncludingDeleted(
          'peer-image',
        );
        expect(stored, isA<JournalImage>());
        expect((stored! as JournalImage).data.imageFile, 'peer.jpg');
        expect(stored.meta.deletedAt, deletedAt);
        expect(stored.meta.vectorClock, const VectorClock({'a': 2}));
        expect(stored.isPurgedTombstone, isFalse);
      });

      test('a tombstone received where the entry never was is stored as '
          'the deletion', () async {
        final tombstone = deletedTask().toPurgedTombstone(purgedAt);

        final result = await db!.updateJournalEntity(tombstone);

        expect(result.applied, isTrue);
        final stored = await db!.journalEntityByIdIncludingDeleted(
          'purged-task',
        );
        expect(stored, tombstone);
      });

      test("a peer's newer copy of a deletion stays compacted over a "
          'tombstone', () async {
        await purgeDeletedTask();
        final peerDeletion = deletedTask().copyWith(
          meta: deletedTask().meta.copyWith(
            vectorClock: const VectorClock({'a': 2, 'b': 1}),
          ),
        );

        final result = await db!.updateJournalEntity(peerDeletion);

        expect(result.applied, isTrue);
        final stored = await db!.journalEntityByIdIncludingDeleted(
          'purged-task',
        );
        expect(stored, isA<JournalEntry>());
        expect(stored!.entryText, isNull);
        expect(stored.meta.purgedAt, purgedAt);
        expect(stored.meta.vectorClock, const VectorClock({'a': 2, 'b': 1}));
      });

      test('two concurrent deletions, one purged, merge into a tombstone '
          'under both clocks', () async {
        await purgeDeletedTask();
        final peerDeletion = deletedTask().copyWith(
          meta: deletedTask().meta.copyWith(
            vectorClock: const VectorClock({'a': 1, 'b': 1}),
          ),
        );

        await db!.updateJournalEntity(peerDeletion);

        final stored = await db!.journalEntityByIdIncludingDeleted(
          'purged-task',
        );
        expect(stored!.isPurgedTombstone, isTrue);
        expect(stored.entryText, isNull);
        expect(stored.meta.vectorClock, const VectorClock({'a': 2, 'b': 1}));
      });

      test(
        'a live version newer than the deletion replaces the tombstone',
        () async {
          await purgeDeletedTask();
          final restored = deletedTask().copyWith(
            meta: deletedTask().meta.copyWith(
              vectorClock: const VectorClock({'a': 2, 'b': 1}),
              deletedAt: null,
            ),
          );

          final result = await db!.updateJournalEntity(restored);

          expect(result.applied, isTrue);
          final stored = await db!.journalEntityById('purged-task');
          expect(stored, isA<Task>());
          expect(stored!.isPurgedTombstone, isFalse);
        },
      );
    });

    group('Journal Entity Operations -', () {
      test('updateJournalEntity creates new entity', () async {
        final entry = createJournalEntry('Test entry');
        final result = await db!.updateJournalEntity(entry);

        expect(result.applied, isTrue); // entity persisted
        expect(result.rowsWritten, 1);

        final retrieved = await db?.journalEntityById(entry.meta.id);
        expect(retrieved, isNotNull);
        expect(retrieved?.meta.id, entry.meta.id);
        expect(retrieved?.meta.dateFrom, isA<DateTime>());
      });

      test('a removed geolocation is gone from its columns too', () async {
        await db!.upsertJournalDbEntity(toDbEntity(testTextEntry));
        final before = await db!.entityById(testTextEntry.meta.id);
        expect((before!.latitude, before.longitude), (52.51, 13.43));

        await db!.upsertJournalDbEntity(
          toDbEntity(testTextEntry.copyWith(geolocation: null)),
        );
        final after = await db!.entityById(testTextEntry.meta.id);
        expect(
          (after!.latitude, after.longitude, after.geohashString),
          (null, null, null),
        );
        expect(fromDbEntity(after).geolocation, isNull);
      });

      group('the place of an entry', () {
        const munich = (
          country: 'Germany',
          region: 'Bavaria',
          city: 'Munich',
          geohash: 'u281z7j7ppzs',
        );
        final id = testTextEntry.meta.id;

        Future<void> storeMunich({double latitude = 52.51}) => db!.storePlaces([
          (
            spot: (id: id, latitude: latitude, longitude: 13.43),
            country: munich.country,
            region: munich.region,
            city: munich.city,
            geohash: munich.geohash,
          ),
        ]);

        setUp(() => db!.upsertJournalDbEntity(toDbEntity(testTextEntry)));

        test('stays through an edit', () async {
          await storeMunich();
          await db!.upsertJournalDbEntity(
            toDbEntity(
              testTextEntry.copyWith(
                entryText: const EntryText(plainText: 'edited'),
              ),
            ),
          );
          expect(await db!.watchPlace(id).first, [
            'Munich',
            'Bavaria',
            'Germany',
          ]);
        });

        test('goes with its coordinates', () async {
          await storeMunich();
          await db!.upsertJournalDbEntity(
            toDbEntity(testTextEntry.copyWith(geolocation: null)),
          );
          expect(await db!.watchPlace(id).first, isEmpty);
          expect(await db!.entriesWithoutPlace(), isEmpty);
        });

        test('is asked for again at other coordinates', () async {
          await storeMunich();
          await db!.upsertJournalDbEntity(
            toDbEntity(
              testTextEntry.copyWith(
                geolocation: testTextEntry.geolocation!.copyWith(latitude: 50),
              ),
            ),
          );
          expect(await db!.watchPlace(id).first, isEmpty);
          expect(await db!.entriesWithoutPlace(), [
            (id: id, latitude: 50.0, longitude: 13.43),
          ]);
        });

        test('is not taken from coordinates it no longer has', () async {
          await storeMunich(latitude: 48);
          expect(await db!.watchPlace(id).first, isEmpty);
        });

        test('is found by its index', () async {
          final plan = await db!
              .customSelect(
                'EXPLAIN QUERY PLAN SELECT id, latitude, longitude '
                'FROM journal WHERE latitude IS NOT NULL AND country IS NULL '
                'AND latitude != 0 AND abs(latitude) <= 90 '
                'AND abs(longitude) <= 180',
              )
              .get();
          expect(
            plan.single.read<String>('detail'),
            contains('idx_journal_place_unnamed'),
          );
        });
      });

      test('updateJournalEntity stamps updated_at from clock.now()', () async {
        // Drift stores DateTime columns as whole seconds, so a fixed instant
        // with no sub-second part round-trips exactly.
        final fixedNow = DateTime(2026, 9, 5, 10, 30);
        final entry = createJournalEntry('Clock-driven write');

        await withClock(
          Clock.fixed(fixedNow),
          () => db!.updateJournalEntity(entry),
        );

        final row = await db!.entityById(entry.meta.id);
        expect(row?.updatedAt, fixedNow);
      });

      test(
        'updateJournalEntity reports rows written, not SQLite rowid',
        () async {
          for (var i = 0; i < 3; i++) {
            await db!.updateJournalEntity(createJournalEntry('Seed $i'));
          }

          final entry = createJournalEntry('Inserted after seed rows');
          final result = await db!.updateJournalEntity(entry);

          expect(result.applied, isTrue);
          expect(result.rowsWritten, 1);
        },
      );

      test(
        'updateJournalEntity applies a local edit that extends the stored '
        "clock by the host's counter 0 (ADR 0080)",
        () async {
          // A device set up by a build that started counters at 0 edits an
          // entry it synced from device A: its first edit's clock is A's plus
          // `device-b: 0`. Read as equal, the edit was refused as older and
          // its counter burned.
          final stored = createJournalEntryWithVclock(
            const VectorClock({'device-a': 1}),
          );
          await db!.updateJournalEntity(stored);
          final edit = createJournalEntryWithVclock(
            const VectorClock({'device-a': 1, 'device-b': 0}),
            id: stored.meta.id,
          ).copyWith(entryText: const EntryText(plainText: 'edited on B'));

          final result = await db!.updateJournalEntity(edit);

          expect(result.applied, isTrue);
          final row = await db!.journalEntityById(stored.meta.id);
          expect(row?.entryText?.plainText, 'edited on B');
          expect(
            (await db!.conflictsForEntry(stored.meta.id)).firstOrNull,
            isNull,
          );
        },
      );

      test(
        'openConflictVersion returns the open conflict of exactly the '
        'version asked for, and nothing once a covering write settles it',
        () async {
          final stored = createJournalEntryWithVclock(
            const VectorClock({'device-a': 2}),
          );
          await db!.updateJournalEntity(stored);
          final concurrent = createJournalEntryWithVclock(
            const VectorClock({'device-a': 1, 'device-b': 1}),
            id: stored.meta.id,
          ).copyWith(entryText: const EntryText(plainText: 'from B'));
          await db!.updateJournalEntity(concurrent);

          final found = await db!.openConflictVersion(
            stored.meta.id,
            concurrent.meta.vectorClock!,
          );
          expect(found?.entryText?.plainText, 'from B');
          expect(found?.meta.vectorClock, concurrent.meta.vectorClock);
          expect(
            await db!.openConflictVersion(
              stored.meta.id,
              stored.meta.vectorClock!,
            ),
            isNull,
            reason: 'the row is not a conflict',
          );

          await db!.updateJournalEntity(
            createJournalEntryWithVclock(
              const VectorClock({'device-a': 3, 'device-b': 1}),
              id: stored.meta.id,
            ),
          );
          expect(
            await db!.openConflictVersion(
              stored.meta.id,
              concurrent.meta.vectorClock!,
            ),
            isNull,
            reason: 'a resolved conflict is not served',
          );
        },
      );

      test(
        "two devices through the real services: a new device's first edit "
        'of a synced entry is saved there and applied on the device it came '
        'from (ADR 0080)',
        () async {
          final settingsDb = SettingsDb(inMemoryDatabase: true);
          getIt.registerSingleton<SettingsDb>(settingsDb);
          final deviceA = JournalDb(inMemoryDatabase: true);
          addTearDown(() async {
            await deviceA.close();
            await getIt.unregister<SettingsDb>();
            await settingsDb.close();
          });

          // A wrote the entry; B (db), just set up, received it.
          final written = createJournalEntryWithVclock(
            const VectorClock({'device-a': 1}),
          );
          await deviceA.updateJournalEntity(written);
          await db!.updateJournalEntity(written);

          // B edits it the way PersistenceLogic does: a clock reserved from
          // B's new host with the stored clock as `previous`.
          final clocks = buildVectorClockService();
          await clocks.initialized;
          final meta = await MetadataService(
            vectorClockService: clocks,
          ).updateMetadata(written.meta);
          final edit = written.copyWith(
            meta: meta,
            entryText: const EntryText(plainText: 'edited on B'),
          );

          expect((await db!.updateJournalEntity(edit)).applied, isTrue);
          expect((await deviceA.updateJournalEntity(edit)).applied, isTrue);
          for (final device in [db!, deviceA]) {
            final row = await device.journalEntityById(written.meta.id);
            expect(row?.entryText?.plainText, 'edited on B');
            expect(row?.meta.vectorClock, meta.vectorClock);
          }
        },
      );

      test('an applied update re-indexes the labels it carries', () async {
        for (final id in ['label-a', 'label-b']) {
          await db!.upsertLabelDefinition(
            LabelDefinition(
              id: id,
              createdAt: DateTime(2024, 3, 15),
              updatedAt: DateTime(2024, 3, 15),
              name: id,
              color: '#30A46C',
              vectorClock: null,
            ),
          );
        }
        final entry = createJournalEntry('Labelled', labelIds: ['label-a']);
        await db!.updateJournalEntity(entry);
        final updated = entry.copyWith(
          meta: entry.meta.copyWith(
            labelIds: const ['label-b'],
            updatedAt: DateTime(2024, 3, 15, 11),
          ),
        );

        expect((await db!.updateJournalEntity(updated)).applied, isTrue);

        final labeled = await db!
            .customSelect(
              'SELECT label_id FROM labeled WHERE journal_id = ?',
              variables: [Variable.withString(entry.meta.id)],
            )
            .get();
        expect(labeled.map((row) => row.read<String>('label_id')), [
          'label-b',
        ]);
      });

      test("an entry stored after its project link arrived takes the link's "
          'project', () async {
        // Sync delivers a link and its entry independently, link first here.
        await db!.upsertEntryLink(
          EntryLink.project(
            id: 'early-project-link',
            fromId: 'project-1',
            toId: 'late-entry',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: null,
          ),
        );

        await db!.updateJournalEntity(
          createJournalEntry('Arrived late', id: 'late-entry'),
        );

        final row = await db!
            .customSelect(
              'SELECT project_id FROM journal WHERE id = ?',
              variables: [Variable.withString('late-entry')],
            )
            .getSingle();
        expect(row.read<String?>('project_id'), 'project-1');
      });

      test("an update keeps the entry's project, which the payload does not "
          'carry', () async {
        final project = createJournalEntry('Project', id: 'project-1');
        final entry = createJournalEntry('In a project', id: 'in-project');
        await db!.updateJournalEntity(project);
        await db!.updateJournalEntity(entry);
        await db!.upsertEntryLink(
          EntryLink.project(
            id: 'project-link',
            fromId: 'project-1',
            toId: 'in-project',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: null,
          ),
        );
        Future<String?> projectId() async =>
            (await db!
                    .customSelect(
                      'SELECT project_id FROM journal WHERE id = ?',
                      variables: [Variable.withString('in-project')],
                    )
                    .getSingle())
                .read<String?>('project_id');
        expect(await projectId(), 'project-1');

        await db!.updateJournalEntity(
          entry.copyWith(
            meta: entry.meta.copyWith(updatedAt: DateTime(2024, 3, 15, 12)),
            entryText: const EntryText(plainText: 'Edited'),
          ),
        );

        expect(await projectId(), 'project-1');
      });

      test('updateJournalEntity updates existing entity', () async {
        final entry = createJournalEntry('Original text');
        await db!.updateJournalEntity(entry);

        // Create modified entry with same ID
        final testDate = DateTime(2024, 3, 15, 11);
        final updatedEntry = JournalEntity.journalEntry(
          meta: Metadata(
            id: entry.meta.id,
            createdAt: entry.meta.createdAt,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
            starred: true,
            private: false,
          ),
          entryText: const EntryText(plainText: 'Updated text'),
        );

        final result = await db!.updateJournalEntity(updatedEntry);
        expect(result.applied, isTrue);
        expect(result.rowsWritten, 1);

        final retrieved = await db?.journalEntityById(entry.meta.id);
        expect(retrieved, isNotNull);
        expect(retrieved?.meta.starred, true);
      });

      test(
        'updateJournalEntity with overwrite=false does not update',
        () async {
          final entry = createJournalEntry('Original text');
          await db!.updateJournalEntity(entry);

          // Create modified entry with same ID
          final testDate = DateTime(2024, 3, 15, 12);
          final updatedEntry = JournalEntity.journalEntry(
            meta: Metadata(
              id: entry.meta.id,
              createdAt: entry.meta.createdAt,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
              starred: true,
              private: false,
            ),
            entryText: const EntryText(plainText: 'Updated text'),
          );

          final result = await db!.updateJournalEntity(
            updatedEntry,
            overwrite: false,
          );

          expect(result.applied, isFalse); // No change
          expect(result.skipReason, JournalUpdateSkipReason.overwritePrevented);

          final retrieved = await db?.journalEntityById(entry.meta.id);
          expect(retrieved?.meta.starred, false);
        },
      );
    });

    group('Write-path atomicity -', () {
      test(
        'refused precondition preserves the stored row',
        () async {
          final entry = createJournalEntryWithVclock(
            const VectorClock({'a': 1}),
            id: 'guarded',
          );
          await db!.updateJournalEntity(entry);
          final updated = entry.copyWith(
            meta: entry.meta.copyWith(
              vectorClock: const VectorClock({'a': 2}),
              deletedAt: DateTime(2026, 9, 6),
            ),
          );
          final result = await db!.updateJournalEntity(
            updated,
            precondition: () async => false,
          );
          expect(result.applied, isFalse);
          expect(result.skipReason, JournalUpdateSkipReason.overwritePrevented);
          expect(await db!.journalEntityById(entry.id), entry);
          expect((await db!.conflictsForEntry(entry.id)).firstOrNull, isNull);
        },
      );

      test('precondition reads and write share one transaction', () async {
        final entry = createJournalEntryWithVclock(
          const VectorClock({'a': 1}),
          id: 'guard-race',
        );
        await db!.updateJournalEntity(entry);
        final entered = Completer<void>();
        final release = Completer<void>();
        final updated = entry.copyWith(
          meta: entry.meta.copyWith(vectorClock: const VectorClock({'a': 3})),
        );
        final deletion = db!.updateJournalEntity(
          updated,
          precondition: () async {
            entered.complete();
            await release.future;
            return (await db!.entityById(entry.id))?.serialized ==
                jsonEncode(entry);
          },
        );
        await entered.future;
        final competing = db!.updateJournalEntity(
          entry.copyWith(
            meta: entry.meta.copyWith(vectorClock: const VectorClock({'a': 2})),
          ),
        );
        release.complete();
        expect((await deletion).applied, isTrue);
        expect(
          (await competing).skipReason,
          JournalUpdateSkipReason.olderOrEqual,
        );
        expect(await db!.journalEntityById(entry.id), updated);
      });

      test(
        'concurrent writes of the same id are serialised: the second sees '
        'the first and records a conflict instead of overwriting it',
        () async {
          const id = 'race-entry';
          final first = createJournalEntryWithVclock(
            const VectorClock({'a': 1}),
            id: id,
          );
          final second = createJournalEntryWithVclock(
            const VectorClock({'b': 1}),
            id: id,
          );

          // Both calls are issued before either has read the row. Without a
          // transaction around read + write, both reads return "no row", both
          // writes apply, and the concurrent clocks are never noticed.
          final results = await Future.wait([
            db!.updateJournalEntity(first),
            db!.updateJournalEntity(second),
          ]);

          expect(results.where((r) => r.applied), hasLength(1));
          expect(
            results.map((r) => r.skipReason),
            contains(JournalUpdateSkipReason.conflict),
          );
          final conflict = (await db!.conflictsForEntry(id)).firstOrNull;
          expect(conflict, isNotNull);
          expect(conflict!.status, ConflictStatus.unresolved.index);
        },
      );

      test(
        'an applied write stores only the row and writes no JSON file',
        () async {
          final entry = createJournalEntryWithVclock(
            const VectorClock({'a': 1}),
            id: 'row-only',
          );
          final result = await db!.updateJournalEntity(entry);

          expect(result.applied, isTrue);
          expect(await db!.journalEntityById(entry.id), entry);
          expect(
            File(entityPath(entry, getIt<Directory>())).existsSync(),
            isFalse,
          );
        },
      );
    });

    group('Conflict Handling -', () {
      test(
        'addConflict upserts: writing the same conflict version twice keeps a '
        'single row with the latest payload',
        () async {
          final base = DateTime(2024, 3, 15, 10);
          const conflictId = 'dup-conflict';

          await db!.addConflict(
            Conflict(
              id: conflictId,
              versionKey: '',
              createdAt: base,
              updatedAt: base,
              serialized: '{"v": 1}',
              schemaVersion: 1,
              status: ConflictStatus.unresolved.index,
            ),
          );
          await db!.addConflict(
            Conflict(
              id: conflictId,
              versionKey: '',
              createdAt: base,
              updatedAt: base.add(const Duration(minutes: 5)),
              serialized: '{"v": 2}',
              schemaVersion: 1,
              status: ConflictStatus.unresolved.index,
            ),
          );

          final stored = (await db!.conflictsForEntry(conflictId)).firstOrNull;
          expect(stored, isNotNull);
          expect(stored!.serialized, '{"v": 2}');

          final count = await db!
              .customSelect('SELECT COUNT(*) AS c FROM conflicts')
              .getSingle();
          expect(count.read<int>('c'), 1);
        },
      );

      test(
        'a concurrent version whose conflict cannot be recorded fails the '
        'write, so the receive retries instead of recording it as held',
        () async {
          final stored = createJournalEntryWithVclock(
            const VectorClock({'device-a': 1}),
          );
          await db!.updateJournalEntity(stored);
          final concurrent = createJournalEntryWithVclock(
            const VectorClock({'device-b': 1}),
            id: stored.meta.id,
          );
          // Hide the table the conflict is stored in; the database is shared
          // by the file, so it comes back after the test.
          await db!.customStatement(
            'ALTER TABLE conflicts RENAME TO conflicts_hidden',
          );
          addTearDown(
            () => db!.customStatement(
              'ALTER TABLE conflicts_hidden RENAME TO conflicts',
            ),
          );

          await expectLater(
            db!.updateJournalEntity(concurrent),
            throwsA(isA<Exception>()),
          );
          final row = await db!.journalEntityById(stored.meta.id);
          expect(row?.meta.vectorClock, const VectorClock({'device-a': 1}));
        },
      );

      test('detectConflict detects concurrent vector clocks', () async {
        DevLogger.clear();

        // Create two entities with concurrent vector clocks
        const vclockA = VectorClock(<String, int>{'device1': 1, 'device2': 1});
        const vclockB = VectorClock(<String, int>{'device1': 2, 'device3': 1});

        final entryA = createJournalEntryWithVclock(vclockA);
        final entryB = createJournalEntryWithVclock(
          vclockB,
          id: entryA.meta.id,
        );

        // First insert A
        await db!.updateJournalEntity(entryA);

        // Try to update with B, should detect conflict
        final status = await db?.detectConflict(entryA, entryB);
        expect(status, VclockStatus.concurrent);

        // Check that a conflict was created
        final conflict = (await db!.conflictsForEntry(
          entryA.meta.id,
        )).firstOrNull;
        expect(conflict, isNotNull);
        expect(conflict?.status, ConflictStatus.unresolved.index);

        // The serialized entity should be B
        final serializedEntity = jsonDecode(conflict!.serialized);
        // ignore: avoid_dynamic_calls
        expect(serializedEntity['meta']['id'], entryA.meta.id);

        // Verify DevLogger.warning was called for conflicting vector clocks
        expect(
          DevLogger.capturedLogs.any(
            (log) =>
                log.contains('JournalDb') &&
                log.contains('Conflicting vector clocks'),
          ),
          isTrue,
          reason: 'Should log warning for conflicting vector clocks',
        );
      });

      test('updateJournalEntity respects vector clock ordering', () async {
        // Create two entities with B > A vector clocks
        const vclockA = VectorClock(<String, int>{'device1': 1});
        const vclockB = VectorClock(<String, int>{'device1': 2});

        final entryA = createJournalEntryWithVclock(vclockA);
        final entryB = createJournalEntryWithVclock(
          vclockB,
          id: entryA.meta.id,
        );

        // First insert A
        await db!.updateJournalEntity(entryA);

        // Update with B, should succeed
        final result = await db!.updateJournalEntity(entryB);
        expect(result.applied, isTrue);
        expect(result.rowsWritten, 1);

        // Retrieve - should be B
        final retrieved = await db?.journalEntityById(entryA.meta.id);
        expect(retrieved?.meta.id, entryA.meta.id);

        // Now try to update with A again (lower vclock), should fail
        final result2 = await db!.updateJournalEntity(entryA);
        expect(result2.applied, isFalse);
        expect(result2.skipReason, JournalUpdateSkipReason.olderOrEqual);

        // Retrieve - should still be B
        final stillB = await db?.journalEntityById(entryA.meta.id);
        expect(stillB?.meta.vectorClock, vclockB);
      });

      glados.Glados(
        _AnyConflictMergeScenario(glados.any).conflictMergeScenario,
        glados.ExploreConfig(numRuns: 40),
      ).test(
        'updateJournalEntity follows generated vector-clock merge semantics',
        (scenario) async {
          final id = UniqueKey().toString();
          final existingText = 'existing-${scenario.relation.name}';
          final incomingText = 'incoming-${scenario.relation.name}';
          final existingEntry = createJournalEntryWithVclock(
            scenario.existingClock,
            id: id,
          ).copyWith(entryText: EntryText(plainText: existingText));
          final incomingEntry = createJournalEntryWithVclock(
            scenario.incomingClock,
            id: id,
          ).copyWith(entryText: EntryText(plainText: incomingText));

          expect(
            VectorClock.compare(
              scenario.existingClock,
              scenario.incomingClock,
            ),
            scenario.expectedStatus,
          );

          final initialResult = await db!.updateJournalEntity(existingEntry);
          expect(initialResult.applied, isTrue);

          if (scenario.preExistingConflict) {
            await db!.addConflict(
              Conflict(
                id: id,
                versionKey: '',
                createdAt: testDate,
                updatedAt: testDate,
                serialized: jsonEncode(existingEntry),
                schemaVersion: db!.schemaVersion,
                status: ConflictStatus.unresolved.index,
              ),
            );
          }

          final result = await db!.updateJournalEntity(incomingEntry);
          final shouldApply = scenario.expectedStatus == VclockStatus.b_gt_a;

          expect(result.applied, shouldApply);
          if (!shouldApply) {
            expect(
              result.skipReason,
              scenario.expectedStatus == VclockStatus.concurrent
                  ? JournalUpdateSkipReason.conflict
                  : JournalUpdateSkipReason.olderOrEqual,
            );
          }

          final stored = await db!.journalEntityById(id);
          expect(stored, isNotNull);
          expect(
            stored?.entryText?.plainText,
            shouldApply ? incomingText : existingText,
          );
          expect(
            stored?.meta.vectorClock,
            shouldApply ? scenario.incomingClock : scenario.existingClock,
          );

          final conflict = (await db!.conflictsForEntry(id)).firstOrNull;
          if (shouldApply) {
            // The pre-existing conflict holds the version the incoming one
            // succeeds, so the write settles it.
            if (scenario.preExistingConflict) {
              expect(conflict, isNotNull);
              expect(conflict?.status, ConflictStatus.resolved.index);
            } else {
              expect(conflict, isNull);
            }
          } else if (scenario.expectedStatus == VclockStatus.concurrent) {
            expect(conflict, isNotNull);
            expect(conflict?.status, ConflictStatus.unresolved.index);
            final serializedEntity =
                jsonDecode(conflict!.serialized) as Map<String, dynamic>;
            expect(serializedEntity['meta'], isA<Map<String, dynamic>>());
            expect(
              (serializedEntity['meta'] as Map<String, dynamic>)['id'],
              id,
            );
            expect(
              (serializedEntity['entryText']
                  as Map<String, dynamic>)['plainText'],
              incomingText,
            );
          } else if (scenario.preExistingConflict) {
            expect(conflict, isNotNull);
            expect(conflict?.status, ConflictStatus.unresolved.index);
          } else {
            expect(conflict, isNull);
          }
        },
        tags: 'glados',
      );

      test('resolves existing conflict when applying newer update', () async {
        const staleClock = VectorClock(<String, int>{'device1': 1});
        const freshClock = VectorClock(<String, int>{'device1': 2});

        final existingEntry = createJournalEntryWithVclock(staleClock);
        await db!.updateJournalEntity(existingEntry);

        final conflict = Conflict(
          id: existingEntry.meta.id,
          versionKey: '',
          createdAt: DateTime(2024, 3, 15, 10),
          updatedAt: DateTime(2024, 3, 15, 10),
          serialized: jsonEncode(existingEntry),
          schemaVersion: db!.schemaVersion,
          status: ConflictStatus.unresolved.index,
        );
        await db!.addConflict(conflict);

        final updatedEntry = createJournalEntryWithVclock(
          freshClock,
          id: existingEntry.meta.id,
        );
        final result = await db!.updateJournalEntity(updatedEntry);

        expect(result.applied, isTrue);
        final resolved = (await db!.conflictsForEntry(
          existingEntry.meta.id,
        )).firstOrNull;
        expect(resolved, isNotNull);
        expect(resolved?.status, ConflictStatus.resolved.index);
      });

      test('does not resolve conflict when update is skipped', () async {
        const freshClock = VectorClock(<String, int>{'device1': 2});
        const staleClock = VectorClock(<String, int>{'device1': 1});

        final appliedEntry = createJournalEntryWithVclock(freshClock);
        await db!.updateJournalEntity(appliedEntry);

        final conflict = Conflict(
          id: appliedEntry.meta.id,
          versionKey: '',
          createdAt: DateTime(2024, 3, 15, 11),
          updatedAt: DateTime(2024, 3, 15, 11),
          serialized: jsonEncode(appliedEntry),
          schemaVersion: db!.schemaVersion,
          status: ConflictStatus.unresolved.index,
        );
        await db!.addConflict(conflict);

        final skippedEntry = createJournalEntryWithVclock(
          staleClock,
          id: appliedEntry.meta.id,
        );

        final result = await db!.updateJournalEntity(skippedEntry);

        expect(result.applied, isFalse);
        expect(result.skipReason, JournalUpdateSkipReason.olderOrEqual);

        final unresolved = (await db!.conflictsForEntry(
          appliedEntry.meta.id,
        )).firstOrNull;
        expect(unresolved, isNotNull);
        expect(unresolved?.status, ConflictStatus.unresolved.index);
      });
    });

    // Regressions for the holes specs/tla/JournalReplication.tla found
    // (ADR 0083). Each mirrors the model's counterexample on one device.
    group('Replication model conformance -', () {
      final devices = <JournalDb>[];
      final directories = <Directory>[];

      setUpAll(() {
        for (var d = 0; d < 3; d++) {
          final directory = setupTestDirectory();
          directories.add(directory);
          devices.add(
            JournalDb(inMemoryDatabase: true),
          );
        }
      });

      tearDownAll(() async {
        for (final device in devices) {
          await device.close();
        }
        for (final directory in directories) {
          directory.deleteSync(recursive: true);
        }
      });

      registerJournalReplicationConformance(() => devices);
    });

    group('Replication -', () {
      const id = 'replicated-entry';

      JournalEntity version(
        Map<String, int>? clock,
        String text, {
        bool deleted = false,
      }) {
        final base = createJournalEntryWithVclock(
          VectorClock(clock ?? const <String, int>{}),
          id: id,
        );
        return base.copyWith(
          meta: base.meta.copyWith(
            vectorClock: clock == null ? null : VectorClock(clock),
            deletedAt: deleted ? testDate : null,
          ),
          entryText: EntryText(plainText: text),
        );
      }

      Future<JournalEntity?> stored() =>
          db!.journalEntityByIdIncludingDeleted(id);

      Future<String?> conflictText() async {
        final conflict = (await db!.conflictsForEntry(id)).firstOrNull;
        if (conflict == null ||
            conflict.status != ConflictStatus.unresolved.index) {
          return null;
        }
        return JournalEntity.fromJson(
          jsonDecode(conflict.serialized) as Map<String, dynamic>,
        ).entryText?.plainText;
      }

      test(
        'a late copy of the version a deletion replaced is refused',
        () async {
          await db!.updateJournalEntity(version({'a': 1}, 'v1'));
          await db!.updateJournalEntity(
            version({'a': 2}, 'v2', deleted: true),
          );

          final late = await db!.updateJournalEntity(version({'a': 1}, 'v1'));

          expect(late.applied, isFalse);
          expect(late.skipReason, JournalUpdateSkipReason.olderOrEqual);
          expect((await stored())?.meta.deletedAt, isNotNull);
          expect(await db!.journalEntityById(id), isNull);
        },
      );

      test('an edit concurrent with a stored deletion is a conflict', () async {
        await db!.updateJournalEntity(version({'a': 1}, 'v1'));
        await db!.updateJournalEntity(
          version({'a': 2}, 'deleted here', deleted: true),
        );

        final edit = await db!.updateJournalEntity(
          version({'a': 1, 'b': 1}, 'edited there'),
        );

        expect(edit.applied, isFalse);
        expect(edit.skipReason, JournalUpdateSkipReason.conflict);
        expect((await stored())?.meta.deletedAt, isNotNull);
        expect(await conflictText(), 'edited there');
      });

      test(
        'three concurrent deletions leave the same row whatever order they '
        'arrive in, though the joined clock would order them differently',
        () async {
          // A history that happens: A deletes the entry ({A: 1}) again after
          // spending a counter elsewhere (w0), C syncs that and deletes it
          // too (w1, a successor of w0, stamped after it), and B deletes the
          // first version (w2). By clock, w0 beat w2, and the row of w0 under
          // the join with w2 then outranked w1, which succeeds it: one device
          // kept w0, the other w1.
          JournalEntity at(JournalEntity e, int minute) => e.copyWith(
            meta: e.meta.copyWith(
              updatedAt: testDate.add(Duration(minutes: minute)),
            ),
          );
          final w0 = at(version({'A': 3}, 'w0', deleted: true), 2);
          final w1 = at(version({'A': 3, 'C': 1}, 'w1', deleted: true), 3);
          final w2 = at(version({'A': 1, 'B': 1}, 'w2', deleted: true), 1);

          Future<JournalEntity?> receive(List<JournalEntity> order) async {
            await clearAllTables(db!);
            for (final entity in order) {
              await db!.updateJournalEntity(entity);
            }
            expect(await db!.conflictsForEntry(id), isEmpty);
            return stored();
          }

          final w1Last = await receive([w0, w2, w1]);
          final w2Last = await receive([w1, w2]);

          expect(w1Last?.entryText?.plainText, 'w1');
          expect(w2Last?.entryText?.plainText, 'w1');
          expect(
            w1Last?.meta.vectorClock,
            const VectorClock({'A': 3, 'B': 1, 'C': 1}),
          );
          expect(w2Last?.meta.vectorClock, w1Last?.meta.vectorClock);
        },
      );

      test(
        'two concurrent deletions merge to the same row in either order',
        () async {
          final onA = version({'a': 2, 'b': 1}, 'A', deleted: true);
          final onB = version({'a': 1, 'b': 2}, 'B', deleted: true);

          Future<JournalEntity?> receive(
            JournalEntity first,
            JournalEntity second,
          ) async {
            await clearAllTables(db!);
            await db!.updateJournalEntity(first);
            final result = await db!.updateJournalEntity(second);
            expect(result.applied, isTrue);
            expect((await db!.conflictsForEntry(id)).firstOrNull, isNull);
            return stored();
          }

          final aThenB = await receive(onA, onB);
          final bThenA = await receive(onB, onA);

          const joined = VectorClock({'a': 2, 'b': 2});
          expect(aThenB?.meta.vectorClock, joined);
          expect(bThenA?.meta.vectorClock, joined);
          // The fields of the deletion greater by content: 'B' > 'A',
          // though the clock would pick A (`a`: 2 > 1).
          expect(aThenB?.entryText?.plainText, 'B');
          expect(bThenA?.entryText?.plainText, 'B');
          expect(aThenB?.meta.deletedAt, isNotNull);
        },
      );

      // specs/tla/PullRequestSnapshot.tla, `Receive` with ResolveConcurrent.
      group('pull request versions -', () {
        Future<PullRequestEntry?> receive(
          JournalEntity first,
          JournalEntity second,
        ) async {
          await clearAllTables(db!);
          await db!.updateJournalEntity(first);
          final result = await db!.updateJournalEntity(second);
          expect(result.applied, isTrue);
          expect(await db!.conflictsForEntry(first.meta.id), isEmpty);
          return await db!.journalEntityByIdIncludingDeleted(first.meta.id)
              as PullRequestEntry?;
        }

        test(
          'two concurrent refreshes merge to the newer observation in either '
          'order, without a conflict for the user',
          () async {
            final onA = prEntry(clock: {'a': 2}, snapshot: prSnapshot());
            final onB = prEntry(
              clock: {'a': 1, 'b': 1},
              snapshot: prSnapshot(
                second: 3,
                status: PullRequestStatus.merged,
              ),
            );

            final aThenB = await receive(onA, onB);
            final bThenA = await receive(onB, onA);

            expect(aThenB, bThenA);
            expect(aThenB?.data.snapshot?.status, PullRequestStatus.merged);
            expect(
              aThenB?.meta.vectorClock,
              const VectorClock({'a': 2, 'b': 1}),
            );
          },
        );

        test(
          'an unlink concurrent with a refresh stays unlinked in either order',
          () async {
            final unlinked = prEntry(
              clock: {'a': 2},
              snapshot: prSnapshot(),
              deleted: true,
            );
            final refreshed = prEntry(
              clock: {'a': 1, 'b': 1},
              snapshot: prSnapshot(second: 3),
            );

            final unlinkFirst = await receive(unlinked, refreshed);
            final refreshFirst = await receive(refreshed, unlinked);

            expect(unlinkFirst, refreshFirst);
            expect(unlinkFirst?.meta.deletedAt, isNotNull);
            expect(await db!.journalEntityById(unlinked.meta.id), isNull);
          },
        );

        test(
          'two concurrent unlinks keep the newer snapshot in either order, '
          'not the canonically greater clock',
          () async {
            // Node `a` decides the canonical clock order, so the older
            // observation holds the canonically greater clock.
            final newer = prEntry(
              clock: {'a': 1, 'b': 2},
              snapshot: prSnapshot(second: 3, status: PullRequestStatus.merged),
              deleted: true,
            );
            final older = prEntry(
              clock: {'a': 2, 'b': 1},
              snapshot: prSnapshot(),
              deleted: true,
            );

            final newerFirst = await receive(newer, older);
            final olderFirst = await receive(older, newer);

            expect(newerFirst, olderFirst);
            expect(newerFirst?.data.snapshot?.status, PullRequestStatus.merged);
            expect(newerFirst?.meta.deletedAt, isNotNull);
          },
        );

        test(
          'a live pull request and a purged unlink merge to the unlink in '
          'either order, without a conflict',
          () async {
            final live = prEntry(
              clock: {'a': 1, 'b': 1},
              snapshot: prSnapshot(second: 3),
            );
            final purged = prEntry(
              clock: {'a': 2},
              snapshot: prSnapshot(),
              deleted: true,
            ).toPurgedTombstone(prFixtureEpoch);
            const joined = VectorClock({'a': 2, 'b': 1});

            for (final (first, second) in [(live, purged), (purged, live)]) {
              await clearAllTables(db!);
              await db!.updateJournalEntity(first);
              final result = await db!.updateJournalEntity(second);

              expect(result.applied, isTrue);
              expect(await db!.conflictsForEntry(live.meta.id), isEmpty);
              final stored = await db!.journalEntityByIdIncludingDeleted(
                live.meta.id,
              );
              expect(stored?.meta.deletedAt, isNotNull);
              expect(stored?.meta.vectorClock, joined);
              expect(await db!.journalEntityById(live.meta.id), isNull);
            }
          },
        );

        test(
          'an edit concurrent with another entry type is still a conflict',
          () async {
            await db!.updateJournalEntity(version({'a': 2}, 'mine'));
            final other = await db!.updateJournalEntity(
              version({'a': 1, 'b': 1}, 'theirs'),
            );
            expect(other.skipReason, JournalUpdateSkipReason.conflict);
            expect(await conflictText(), 'theirs');
          },
        );
      });

      // ADR 0167: a document's text lives in immutable version rows, so two
      // concurrent document rows only disagree about the title and which
      // version is current.
      group('task document versions -', () {
        Future<TaskDocumentEntry?> receive(
          JournalEntity first,
          JournalEntity second,
        ) async {
          await clearAllTables(db!);
          await db!.updateJournalEntity(first);
          final result = await db!.updateJournalEntity(second);
          expect(result.applied, isTrue);
          expect(await db!.conflictsForEntry(first.meta.id), isEmpty);
          return await db!.journalEntityByIdIncludingDeleted(first.meta.id)
              as TaskDocumentEntry?;
        }

        test(
          'a rename and a confirmed version made at once merge to both, in '
          'either order, without a conflict for the user',
          () async {
            final renamed = taskDocumentEntry(
              clock: {'a': 2},
              title: 'One-pager for the client',
              current: taskDocumentRef(3),
              editedSecond: 20,
            );
            final confirmed = taskDocumentEntry(
              clock: {'a': 1, 'b': 1},
              current: taskDocumentRef(4, second: 10),
              editedSecond: 10,
            );

            final renameFirst = await receive(renamed, confirmed);
            final confirmFirst = await receive(confirmed, renamed);

            expect(renameFirst, confirmFirst);
            expect(renameFirst?.data.title, 'One-pager for the client');
            expect(renameFirst?.data.current?.number, 4);
            expect(
              renameFirst?.meta.vectorClock,
              const VectorClock({'a': 2, 'b': 1}),
            );
          },
        );

        test(
          'a deletion concurrent with a confirmed version stays deleted in '
          'either order',
          () async {
            final deleted = taskDocumentEntry(
              clock: {'a': 2},
              current: taskDocumentRef(3),
              deleted: true,
            );
            final confirmed = taskDocumentEntry(
              clock: {'a': 1, 'b': 1},
              current: taskDocumentRef(4),
              editedSecond: 10,
            );

            final deleteFirst = await receive(deleted, confirmed);
            final confirmFirst = await receive(confirmed, deleted);

            expect(deleteFirst, confirmFirst);
            expect(deleteFirst?.meta.deletedAt, isNotNull);
            expect(await db!.journalEntityById(deleted.meta.id), isNull);
          },
        );

        test(
          'two copies of one version row, written by applying one confirmed '
          'proposal on two devices, merge without a conflict in either '
          'order, the deleted copy kept over a later live one (#5255)',
          () async {
            final applied = taskDocumentVersionEntry(
              number: 4,
              clock: {'a': 1},
              writtenSecond: 20,
            );
            final deleted = taskDocumentVersionEntry(
              number: 4,
              clock: {'b': 1},
              writtenSecond: 10,
              deleted: true,
            );

            for (final (first, second) in [
              (applied, deleted),
              (deleted, applied),
            ]) {
              await clearAllTables(db!);
              await db!.updateJournalEntity(first);
              final result = await db!.updateJournalEntity(second);

              expect(result.applied, isTrue);
              expect(await db!.conflictsForEntry(applied.meta.id), isEmpty);
              final stored = await db!.journalEntityByIdIncludingDeleted(
                applied.meta.id,
              );
              expect(stored?.meta.deletedAt, isNotNull);
              expect(
                stored?.meta.vectorClock,
                const VectorClock({'a': 1, 'b': 1}),
              );
            }
          },
        );

        test(
          'a live document and a purged deletion merge to the deletion in '
          'either order, without a conflict',
          () async {
            final live = taskDocumentEntry(
              clock: {'a': 1, 'b': 1},
              current: taskDocumentRef(4),
              editedSecond: 10,
            );
            final purged = taskDocumentEntry(
              clock: {'a': 2},
              current: taskDocumentRef(3),
              deleted: true,
            ).toPurgedTombstone(taskDocFixtureEpoch);
            const joined = VectorClock({'a': 2, 'b': 1});

            for (final (first, second) in [(live, purged), (purged, live)]) {
              await clearAllTables(db!);
              await db!.updateJournalEntity(first);
              final result = await db!.updateJournalEntity(second);

              expect(result.applied, isTrue);
              expect(await db!.conflictsForEntry(live.meta.id), isEmpty);
              final stored = await db!.journalEntityByIdIncludingDeleted(
                live.meta.id,
              );
              expect(stored?.meta.deletedAt, isNotNull);
              expect(stored?.meta.vectorClock, joined);
            }
          },
        );
      });

      test(
        'an applied write that does not include the open conflict leaves it '
        'open; the resolution settles it',
        () async {
          await db!.updateJournalEntity(version({'a': 2}, 'mine'));
          await db!.updateJournalEntity(version({'a': 1, 'b': 1}, 'other'));
          expect(await conflictText(), 'other');

          final later = await db!.updateJournalEntity(
            version({'a': 3}, 'mine again'),
          );
          expect(later.applied, isTrue);
          expect(await conflictText(), 'other');

          final resolution = await db!.updateJournalEntity(
            version({'a': 4, 'b': 1}, 'resolved'),
          );
          expect(resolution.applied, isTrue);
          expect(await conflictText(), isNull);
        },
      );

      test(
        'an unreadable conflict row is settled by the next applied write',
        () async {
          await db!.updateJournalEntity(version({'a': 1}, 'v1'));
          await db!.addConflict(
            Conflict(
              id: id,
              versionKey: '',
              createdAt: testDate,
              updatedAt: testDate,
              serialized: 'not json',
              schemaVersion: db!.schemaVersion,
              status: ConflictStatus.unresolved.index,
            ),
          );

          await db!.updateJournalEntity(version({'a': 2}, 'v2'));

          expect(
            (await db!.conflictsForEntry(id)).firstOrNull?.status,
            ConflictStatus.resolved.index,
          );
          verify(
            () => mockLoggingService.error(
              LogDomain.database,
              any<Object>(),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'conflictClock',
            ),
          ).called(1);
        },
      );

      test('a late copy does not replace a newer open conflict', () async {
        await db!.updateJournalEntity(version({'a': 2}, 'mine'));
        await db!.updateJournalEntity(version({'a': 1, 'b': 2}, 'theirs v2'));
        expect(await conflictText(), 'theirs v2');

        final late = await db!.updateJournalEntity(
          version({'a': 1, 'b': 1}, 'theirs v1'),
        );

        expect(late.skipReason, JournalUpdateSkipReason.conflict);
        expect(await conflictText(), 'theirs v2');
      });

      // One conflict row per version (ADR 0092): a second concurrent version
      // stands beside the first instead of displacing it.
      group('several concurrent versions -', () {
        Future<Map<String, String>> openConflicts() async => {
          for (final conflict in await db!.conflictsForEntry(id))
            if (conflict.status == ConflictStatus.unresolved.index)
              conflict.versionKey: JournalEntity.fromJson(
                jsonDecode(conflict.serialized) as Map<String, dynamic>,
              ).entryText!.plainText,
        };

        test(
          "a local save built on an entry read before a peer's version landed "
          'is kept beside the open conflict, not in place of it',
          () async {
            // This device (a) read v1; b's edit arrives and applies; c's
            // concurrent edit opens a conflict; then the editor, still
            // holding v1, saves.
            await db!.updateJournalEntity(version({'a': 1}, 'v1'));
            await db!.updateJournalEntity(version({'a': 1, 'b': 1}, 'B'));
            await db!.updateJournalEntity(version({'a': 1, 'c': 1}, 'C'));

            final save = await db!.updateJournalEntity(
              version({'a': 2}, 'stale local save'),
            );

            expect(save.skipReason, JournalUpdateSkipReason.conflict);
            expect(await openConflicts(), {
              'a:1,c:1': 'C',
              'a:2': 'stale local save',
            });
          },
        );

        test(
          "a third device's version does not displace the open conflict",
          () async {
            await db!.updateJournalEntity(version({'a': 1}, 'mine'));
            await db!.updateJournalEntity(version({'b': 1}, 'B'));
            await db!.updateJournalEntity(version({'c': 1}, 'C'));

            expect(await openConflicts(), {'b:1': 'B', 'c:1': 'C'});
          },
        );

        test(
          'a version that follows an open conflict replaces it, and one that '
          'another open conflict already includes adds nothing',
          () async {
            await db!.updateJournalEntity(version({'a': 1}, 'mine'));
            await db!.updateJournalEntity(version({'b': 1}, 'B1'));
            await db!.updateJournalEntity(version({'c': 1}, 'C'));

            await db!.updateJournalEntity(version({'b': 2}, 'B2'));
            final late = await db!.updateJournalEntity(version({'b': 1}, 'B1'));

            expect(late.skipReason, JournalUpdateSkipReason.conflict);
            expect(await openConflicts(), {'b:2': 'B2', 'c:1': 'C'});
            expect(await db!.conflictsForEntry(id), hasLength(2));
          },
        );

        test(
          'resolving one pair settles that version and leaves the other open '
          'for the next decision',
          () async {
            await db!.updateJournalEntity(version({'a': 1}, 'mine'));
            await db!.updateJournalEntity(version({'b': 1}, 'B'));
            await db!.updateJournalEntity(version({'c': 1}, 'C'));

            // ConflictResolutionService: the merge of the row and B, plus
            // this device's next counter.
            final first = await db!.updateJournalEntity(
              version({'a': 2, 'b': 1}, 'mine + B'),
            );
            expect(first.applied, isTrue);
            expect(await openConflicts(), {'c:1': 'C'});

            await db!.updateJournalEntity(
              version({'a': 3, 'b': 1, 'c': 1}, 'mine + B + C'),
            );
            expect(await openConflicts(), isEmpty);
            expect(
              (await db!.conflictsForEntry(id)).map((c) => c.status).toSet(),
              {ConflictStatus.resolved.index},
            );
          },
        );

        test('resolveConflict marks only the version it names', () async {
          await db!.updateJournalEntity(version({'a': 1}, 'mine'));
          await db!.updateJournalEntity(version({'b': 1}, 'B'));
          await db!.updateJournalEntity(version({'c': 1}, 'C'));
          final rows = await db!.conflictsForEntry(id);

          await db!.resolveConflict(
            rows.singleWhere((c) => c.versionKey == 'b:1'),
          );

          expect(await openConflicts(), {'c:1': 'C'});
        });
      });

      test('a clockless version never replaces a clocked row', () async {
        await db!.updateJournalEntity(version({'a': 1}, 'clocked'));

        final legacy = await db!.updateJournalEntity(version(null, 'legacy'));

        expect(legacy.applied, isFalse);
        expect(legacy.skipReason, JournalUpdateSkipReason.olderOrEqual);
        expect((await stored())?.entryText?.plainText, 'clocked');
      });

      test('a clocked or clockless version replaces a clockless row', () async {
        await db!.updateJournalEntity(version(null, 'legacy'));
        final again = await db!.updateJournalEntity(version(null, 'legacy 2'));
        expect(again.applied, isTrue);

        final clocked = await db!.updateJournalEntity(
          version({'a': 1}, 'clocked'),
        );

        expect(clocked.applied, isTrue);
        expect((await stored())?.entryText?.plainText, 'clocked');
      });

      test('a creation still replaces a deleted row', () async {
        await db!.updateJournalEntity(
          version({'a': 1}, 'deleted', deleted: true),
        );

        final created = await db!.updateJournalEntity(
          version({'b': 1}, 'created'),
          overwrite: false,
        );

        expect(created.applied, isTrue);
        expect((await stored())?.meta.deletedAt, isNull);
      });

      test(
        'a refused precondition writes neither the row nor a conflict',
        () async {
          await db!.updateJournalEntity(version({'a': 1}, 'v1'));

          final result = await db!.updateJournalEntity(
            version({'b': 1}, 'built on a row no longer stored'),
            precondition: () =>
                db!.isStoredVersion(id, const VectorClock({'a': 0})),
          );

          expect(result.applied, isFalse);
          expect((await db!.conflictsForEntry(id)).firstOrNull, isNull);
          expect((await stored())?.entryText?.plainText, 'v1');
        },
      );
    });
  });
}
