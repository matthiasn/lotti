// ignore_for_file: avoid_redundant_argument_values
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/habits/habit_completion_resolution.dart';
import 'package:lotti/services/dev_logger.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:research_package/model.dart';

import '../mocks/mocks.dart';
import '../test_data/test_data.dart';
import 'test_utils.dart';

void main() {
  setUpAll(registerJournalDbTestFallbacks);

  JournalDb? db;
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockLoggingService = MockDomainLogger();
  late Directory testDirectory;

  group('JournalDb data queries - ', () {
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

    group('Time-range queries -', () {
      test('getMeasurementsByType filters by type and range', () async {
        final measurementDate = DateTime(2024, 3, 5);
        final inRangeWater = testMeasurementChocolateEntry.copyWith(
          meta: testMeasurementChocolateEntry.meta.copyWith(
            id: 'measurement-water',
            createdAt: measurementDate,
            updatedAt: measurementDate,
            dateFrom: measurementDate,
            dateTo: measurementDate,
          ),
          data: testMeasurementChocolateEntry.data.copyWith(
            dataTypeId: measurableWater.id,
            dateFrom: measurementDate,
            dateTo: measurementDate,
          ),
        );
        final oldMeasurementDate = DateTime(2023, 12, 1);
        final outOfRangeWater = inRangeWater.copyWith(
          meta: inRangeWater.meta.copyWith(
            id: 'measurement-water-old',
            createdAt: oldMeasurementDate,
            updatedAt: oldMeasurementDate,
            dateFrom: oldMeasurementDate,
            dateTo: oldMeasurementDate,
          ),
        );
        final otherType = inRangeWater.copyWith(
          meta: inRangeWater.meta.copyWith(
            id: 'measurement-chocolate',
          ),
          data: inRangeWater.data.copyWith(dataTypeId: measurableChocolate.id),
        );

        await db!.updateJournalEntity(inRangeWater);
        await db!.updateJournalEntity(outOfRangeWater);
        await db!.updateJournalEntity(otherType);

        final rangeStart = DateTime(2024, 3, 1);
        final rangeEnd = DateTime(2024, 3, 31);
        final results = await db!.getMeasurementsByType(
          type: measurableWater.id,
          rangeStart: rangeStart,
          rangeEnd: rangeEnd,
        );

        expect(results, hasLength(1));
        expect(results.first.meta.id, 'measurement-water');
      });

      test('getHabitCompletionsByHabitId filters correctly', () async {
        final habitId = habitFlossing.id;
        final inRange = buildHabitCompletionEntry(
          id: 'habit-complete-1',
          habitId: habitId,
          timestamp: DateTime(2024, 4, 15),
        );
        final outsideRange = buildHabitCompletionEntry(
          id: 'habit-complete-old',
          habitId: habitId,
          timestamp: DateTime(2024, 1, 1),
        );
        final otherHabit = buildHabitCompletionEntry(
          id: 'habit-other',
          habitId: 'other-habit',
          timestamp: DateTime(2024, 4, 16),
        );

        await db!.updateJournalEntity(inRange);
        await db!.updateJournalEntity(outsideRange);
        await db!.updateJournalEntity(otherHabit);

        final rangeStart = DateTime(2024, 4, 1);
        final rangeEnd = DateTime(2024, 4, 30);
        final results = await db!.getHabitCompletionsByHabitId(
          habitId: habitId,
          rangeStart: rangeStart,
          rangeEnd: rangeEnd,
        );

        expect(results.map((e) => e.meta.id), equals(['habit-complete-1']));
      });

      test(
        'habit completion reads return the latest write for each habit day',
        () async {
          final habitId = habitFlossing.id;
          final day = DateTime(2024, 4, 15, 21);
          final older = buildHabitCompletionEntry(
            id: 'habit-complete-older-success',
            habitId: habitId,
            timestamp: day,
            writtenAt: DateTime(2024, 4, 15, 22),
            completionType: HabitCompletionType.success,
          );
          final newer = buildHabitCompletionEntry(
            id: 'habit-complete-newer-fail',
            habitId: habitId,
            timestamp: day,
            writtenAt: DateTime(2024, 4, 15, 23),
            completionType: HabitCompletionType.fail,
          );

          // Insert newest first so the query must choose by stored recency,
          // not insertion order.
          await db!.upsertJournalDbEntity(toDbEntity(newer));
          await db!.upsertJournalDbEntity(toDbEntity(older));

          final rangeStart = DateTime(2024, 4);
          final rangeEnd = DateTime(2024, 4, 30);
          final byHabit = await db!.getHabitCompletionsByHabitId(
            habitId: habitId,
            rangeStart: rangeStart,
            rangeEnd: rangeEnd,
          );
          final inRange = await db!.getHabitCompletionRecordsInRange(
            rangeStart: rangeStart,
          );

          expect(byHabit, hasLength(1));
          expect(byHabit.single.meta.id, 'habit-complete-newer-fail');
          expect(
            (byHabit.single as HabitCompletionEntry).data.completionType,
            HabitCompletionType.fail,
          );

          // The record read carries no entity id, so the winning row is
          // identified by the fields it does project — which is exactly what
          // the consumers use.
          expect(inRange, hasLength(1));
          expect(inRange.single.habitId, habitId);
          expect(inRange.single.completionType, HabitCompletionType.fail);
        },
      );

      test(
        'getHabitCompletionRecordsInRange projects the completion source',
        () async {
          await db!.upsertJournalDbEntity(
            toDbEntity(
              buildHabitCompletionEntry(
                id: 'auto',
                habitId: 'habit-auto',
                timestamp: DateTime(2024, 4, 15, 8, 12),
                completionType: HabitCompletionType.success,
                source: HabitCompletionSource.auto,
                autoCompleteReason: 'Steps · 7412',
              ),
            ),
          );
          await db!.upsertJournalDbEntity(
            toDbEntity(
              buildHabitCompletionEntry(
                id: 'manual',
                habitId: 'habit-manual',
                timestamp: DateTime(2024, 4, 15, 9),
                completionType: HabitCompletionType.success,
              ),
            ),
          );

          final records = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024, 4),
          );
          final byHabit = {for (final r in records) r.habitId: r};
          expect(byHabit['habit-auto']!.source, HabitCompletionSource.auto);
          expect(byHabit['habit-auto']!.autoCompleteReason, 'Steps · 7412');
          expect(byHabit['habit-manual']!.source, HabitCompletionSource.manual);
          expect(byHabit['habit-manual']!.autoCompleteReason, isNull);
        },
      );

      test(
        'getHabitCompletionRecordsInRange preserves write-recency tie breakers',
        () async {
          final habitId = habitFlossing.id;
          final day = DateTime(2024, 4, 16, 21);
          final updatedAt = DateTime(2024, 4, 16, 23);
          final earlierCreatedAt = JournalEntity.habitCompletion(
            meta: Metadata(
              id: 'habit-created-earlier',
              createdAt: DateTime(2024, 4, 16, 21),
              updatedAt: updatedAt,
              dateFrom: day,
              dateTo: DateTime(2024, 4, 16, 21),
              private: false,
            ),
            data: HabitCompletionData(
              habitId: habitId,
              dateFrom: day,
              dateTo: DateTime(2024, 4, 16, 21),
              completionType: HabitCompletionType.success,
            ),
          );
          final laterCreatedAt = JournalEntity.habitCompletion(
            meta: Metadata(
              id: 'habit-created-later',
              createdAt: DateTime(2024, 4, 16, 22),
              updatedAt: updatedAt,
              dateFrom: day,
              dateTo: DateTime(2024, 4, 16, 21),
              private: false,
            ),
            data: HabitCompletionData(
              habitId: habitId,
              dateFrom: day,
              dateTo: DateTime(2024, 4, 16, 21),
              completionType: HabitCompletionType.fail,
            ),
          );

          await db!.updateJournalEntity(earlierCreatedAt);
          await db!.updateJournalEntity(laterCreatedAt);

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024, 4),
          );

          expect(result, hasLength(1));
          expect(result.single.habitId, habitId);
          expect(result.single.completionType, HabitCompletionType.fail);
        },
      );

      test(
        'getHabitCompletionRecordsInRange settles two edits within one second '
        'like the Dart collapse',
        () async {
          // The columns hold whole seconds; the entries keep microseconds. A
          // ranking by the columns ties the two edits and lets the later
          // creation win, while every other reader keeps the later edit.
          final day = DateTime(2024, 4, 16, 21);
          final laterEdit =
              buildHabitCompletionEntry(
                    id: 'later-edit',
                    habitId: 'second-habit',
                    timestamp: day,
                    writtenAt: DateTime(2024, 4, 16, 21, 5),
                    completionType: HabitCompletionType.success,
                  )
                  as HabitCompletionEntry;
          final edited = laterEdit.copyWith(
            meta: laterEdit.meta.copyWith(
              updatedAt: DateTime(2024, 4, 16, 23, 0, 0, 200),
            ),
          );
          final earlierEdit = laterEdit.copyWith(
            meta: laterEdit.meta.copyWith(
              id: 'earlier-edit',
              createdAt: DateTime(2024, 4, 16, 22),
              updatedAt: DateTime(2024, 4, 16, 23, 0, 0, 100),
            ),
            data: laterEdit.data.copyWith(
              completionType: HabitCompletionType.fail,
            ),
          );
          await db!.upsertJournalDbEntity(toDbEntity(edited));
          await db!.upsertJournalDbEntity(toDbEntity(earlierEdit));

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024, 4),
          );

          expect(
            latestHabitCompletionsByDay([edited, earlierEdit]).single.meta.id,
            'later-edit',
          );
          expect(result.single.completionType, HabitCompletionType.success);
        },
      );

      test(
        'getHabitCompletionRecordsInRange keeps one winner per recorded day, '
        'not per day the epoch column reconstructs to',
        () async {
          // 23:30 on the 18th and 08:00 on the 19th, recorded in two zones,
          // can be the same local day here; they are still two days.
          Future<void> insertRaw(String id, String dateFrom, int epoch) {
            final serialized =
                '{"data":{"habitId":"habit-days","completionType":"success"},'
                '"meta":{"id":"$id","dateFrom":"$dateFrom"}}';
            return db!.customStatement(
              'INSERT INTO journal (id, created_at, updated_at, date_from, '
              'date_to, type, subtype, serialized, deleted, starred, private, '
              'task, flag) VALUES (?1, ?2, ?2, ?2, ?2, ?3, ?4, ?5, 0, 0, 0, '
              '0, 0)',
              [id, epoch, 'HabitCompletionEntry', '', serialized],
            );
          }

          await insertRaw('late', '2024-04-18T23:30:00.000', 1713480000);
          await insertRaw('early', '2024-04-19T08:00:00.000', 1713480060);

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024),
          );

          expect(
            [for (final record in result) record.dateFrom.day],
            [18, 19],
          );
        },
      );

      test(
        "getHabitCompletionRecordsInRange settles a day on the person's "
        'entry over a later automatic one, like the Dart collapse',
        () async {
          final day = DateTime(2024, 4, 16, 7);
          final skip =
              buildHabitCompletionEntry(
                    id: 'phone-skip',
                    habitId: 'race-habit',
                    timestamp: day,
                    completionType: HabitCompletionType.skip,
                  )
                  as HabitCompletionEntry;
          final auto = skip.copyWith(
            meta: skip.meta.copyWith(
              id: 'desktop-auto',
              updatedAt: skip.meta.updatedAt.add(const Duration(hours: 1)),
              createdAt: skip.meta.createdAt.add(const Duration(hours: 1)),
            ),
            data: skip.data.copyWith(
              completionType: HabitCompletionType.success,
              source: HabitCompletionSource.auto,
            ),
          );
          await db!.upsertJournalDbEntity(toDbEntity(auto));
          await db!.upsertJournalDbEntity(toDbEntity(skip));

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024, 4),
          );
          expect(result, hasLength(1));
          expect(result.single.completionType, HabitCompletionType.skip);
          expect(result.single.source, HabitCompletionSource.manual);
          expect(
            latestHabitCompletionsByDay([auto, skip]).single.meta.id,
            'phone-skip',
            reason: 'the SQL ranking and the Dart collapse agree',
          );
        },
      );

      for (final tieBreaker in ['dateTo', 'id']) {
        test(
          'winning completion keeps $tieBreaker tie-breaking after ranking',
          () async {
            final day = DateTime(2024, 4, 16, 12);
            // Both automatic: the tie-breakers order rows of one source.
            final earlier =
                buildHabitCompletionEntry(
                      id: tieBreaker == 'id' ? 'a' : 'z',
                      habitId: 'tie-habit',
                      timestamp: day,
                      completionType: HabitCompletionType.success,
                      source: HabitCompletionSource.auto,
                    )
                    as HabitCompletionEntry;
            final winner = earlier.copyWith(
              meta: earlier.meta.copyWith(
                id: tieBreaker == 'id' ? 'z' : 'a',
                dateTo: tieBreaker == 'dateTo'
                    ? day.add(const Duration(hours: 1))
                    : day,
              ),
              data: earlier.data.copyWith(
                completionType: HabitCompletionType.fail,
                source: HabitCompletionSource.auto,
                autoCompleteReason: 'Synthetic winning write',
              ),
            );
            await db!.upsertJournalDbEntity(toDbEntity(winner));
            await db!.upsertJournalDbEntity(toDbEntity(earlier));
            final result = await db!.getHabitCompletionRecordsInRange(
              rangeStart: DateTime(2024, 4),
            );
            expect(result, hasLength(1));
            expect(result.single.habitId, 'tie-habit');
            expect(result.single.dateFrom, day);
            expect(result.single.completionType, HabitCompletionType.fail);
            expect(result.single.source, HabitCompletionSource.auto);
            expect(result.single.autoCompleteReason, 'Synthetic winning write');
          },
        );
      }

      test(
        'getHabitCompletionRecordsInRange decodes an unknown completion type '
        'as null rather than throwing',
        () async {
          // Forward compatibility: a newer peer can sync a completion type
          // this build does not know. Decoding to null keeps it in the same
          // bucket as a legacy entry — recorded, but not counted as a success
          // or streak day — rather than throwing and taking out the
          // whole heatmap for one unrecognised row.
          const serialized =
              '{"data":{"habitId":"habit-future",'
              '"completionType":"teleported"},'
              '"meta":{"id":"future-type",'
              '"dateFrom":"2024-04-16T21:00:00.000"}}';
          await db!.customStatement(
            'INSERT INTO journal (id, created_at, updated_at, date_from, '
            'date_to, type, subtype, serialized, deleted, starred, private, '
            'task, flag) VALUES (?1, 1713000000, 1713000000, 1713000000, '
            '1713000000, ?2, ?3, ?4, 0, 0, 0, 0, 0)',
            ['future-type', 'HabitCompletionEntry', '', serialized],
          );

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024),
          );

          final future = result.where((r) => r.habitId == 'habit-future');
          expect(future, hasLength(1));
          expect(
            future.single.completionType,
            isNull,
            reason: 'an unrecognised type must decode to null, not throw',
          );
        },
      );

      test(
        'getHabitCompletionRecordsInRange reports the recorded wall-clock day, '
        'not the day the epoch column reconstructs to',
        () async {
          // `date_from` is stored as a Unix epoch and reconstructed in the
          // reader's zone; `meta.dateFrom` is a naive local timestamp that
          // keeps the wall clock it was recorded with. A completion entered at
          // 23:30 in Berlin and read later in Auckland reconstructs from the
          // column as 11:30 the NEXT day, which would move it between heatmap
          // cells, "completed today" buckets and streak windows.
          //
          // Rather than switch the test process's timezone, the two are given
          // deliberately different values: whichever one the projection reads
          // is then unambiguous.
          const serialized =
              '{"data":{"habitId":"habit-tz","completionType":"success"},'
              '"meta":{"id":"tz-row","dateFrom":"2024-04-18T23:30:00.000"}}';
          await db!.customStatement(
            'INSERT INTO journal (id, created_at, updated_at, date_from, '
            'date_to, type, subtype, serialized, deleted, starred, private, '
            'task, flag) VALUES (?1, 1713470000, 1713470000, 1713480000, '
            '1713480000, ?2, ?3, ?4, 0, 0, 0, 0, 0)',
            ['tz-row', 'HabitCompletionEntry', '', serialized],
          );

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024),
          );
          final row = result.singleWhere((r) => r.habitId == 'habit-tz');

          expect(
            row.dateFrom,
            DateTime.parse('2024-04-18T23:30:00.000'),
            reason:
                'the projection must carry the recorded meta.dateFrom, '
                'not the value the date_from epoch column reconstructs to',
          );
        },
      );

      test(
        'getHabitCompletionRecordsInRange skips rows with no habit id or '
        'recorded timestamp instead of throwing',
        () async {
          // Both projected fields come from json_extract, so a malformed
          // payload yields NULL rather than failing the query. Reading those
          // as non-null would throw and take out every habit's history for one
          // bad row.
          Future<void> insertRaw(String id, String serialized) {
            return db!.customStatement(
              'INSERT INTO journal (id, created_at, updated_at, date_from, '
              'date_to, type, subtype, serialized, deleted, starred, private, '
              'task, flag) VALUES (?1, 1713470000, 1713470000, 1713480000, '
              '1713480000, ?2, ?3, ?4, 0, 0, 0, 0, 0)',
              [id, 'HabitCompletionEntry', '', serialized],
            );
          }

          await insertRaw(
            'no-habit-id',
            '{"data":{"completionType":"success"},'
                '"meta":{"id":"no-habit-id","dateFrom":"2024-04-18T10:00:00.000"}}',
          );
          await insertRaw(
            'no-date',
            '{"data":{"habitId":"habit-nodate","completionType":"success"},'
                '"meta":{"id":"no-date"}}',
          );
          await insertRaw(
            'bad-date',
            '{"data":{"habitId":"habit-baddate","completionType":"success"},'
                '"meta":{"id":"bad-date","dateFrom":"not-a-timestamp"}}',
          );
          await insertRaw(
            'good',
            '{"data":{"habitId":"habit-good","completionType":"success"},'
                '"meta":{"id":"good","dateFrom":"2024-04-18T11:00:00.000"}}',
          );

          final result = await db!.getHabitCompletionRecordsInRange(
            rangeStart: DateTime(2024),
          );

          expect(
            result.map((r) => r.habitId),
            contains('habit-good'),
            reason: 'the well-formed row must still come back',
          );
          expect(
            result.map((r) => r.habitId),
            isNot(anyElement(anyOf('habit-nodate', 'habit-baddate'))),
            reason: 'rows with no usable day are skipped, not surfaced',
          );
        },
      );

      test('getQuantitativeByType filters correctly', () async {
        final weightEntry = buildQuantitativeEntry(
          id: 'weight-1',
          dataType: 'weight',
          timestamp: DateTime(2024, 5, 10),
        );
        final weightOutsideRange = buildQuantitativeEntry(
          id: 'weight-old',
          dataType: 'weight',
          timestamp: DateTime(2023, 5, 10),
        );
        final otherType = buildQuantitativeEntry(
          id: 'blood-pressure',
          dataType: 'bp',
          timestamp: DateTime(2024, 5, 10),
        );

        await db!.updateJournalEntity(weightEntry);
        await db!.updateJournalEntity(weightOutsideRange);
        await db!.updateJournalEntity(otherType);

        final quantStart = DateTime(2024, 5, 1);
        final quantEnd = DateTime(2024, 5, 31);
        final results = await db!.getQuantitativeByType(
          type: 'weight',
          rangeStart: quantStart,
          rangeEnd: quantEnd,
        );

        expect(results.map((e) => e.meta.id), equals(['weight-1']));
      });

      test('latestQuantitativeByType returns most recent entry', () async {
        final older = buildQuantitativeEntry(
          id: 'quant-old',
          dataType: 'coverage',
          timestamp: DateTime(2024, 6, 1),
        );
        final newer = buildQuantitativeEntry(
          id: 'quant-new',
          dataType: 'coverage',
          timestamp: DateTime(2024, 6, 2),
        );
        await db!.updateJournalEntity(older);
        await db!.updateJournalEntity(newer);

        final result = await db!.latestQuantitativeByType('coverage');
        expect(result, isNotNull);
        expect(result!.meta.id, 'quant-new');
      });

      test('latestQuantitativeByType returns null when none exist', () async {
        DevLogger.clear();

        final result = await db!.latestQuantitativeByType('missing-type');
        expect(result, isNull);
        expect(
          DevLogger.capturedLogs.any(
            (message) => message.contains('no result for missing-type'),
          ),
          isTrue,
        );
      });

      test('latestWorkout returns most recent workout', () async {
        final first = buildWorkoutEntry(
          id: 'workout-1',
          start: DateTime(2024, 7, 1, 8),
          end: DateTime(2024, 7, 1, 9),
        );
        final latest = buildWorkoutEntry(
          id: 'workout-2',
          start: DateTime(2024, 7, 2, 7),
          end: DateTime(2024, 7, 2, 8),
        );
        await db!.updateJournalEntity(first);
        await db!.updateJournalEntity(latest);

        final result = await db!.latestWorkout();
        expect(result, isNotNull);
        expect(result!.meta.id, 'workout-2');
      });

      test('latestWorkout returns null when none exist', () async {
        DevLogger.clear();

        final result = await db!.latestWorkout();
        expect(result, isNull);
        expect(
          DevLogger.capturedLogs.any(
            (message) => message.contains('no workout found'),
          ),
          isTrue,
        );
      });
    });

    group('getSurveyCompletionsByType -', () {
      test('returns survey entries matching type in range', () async {
        final base = DateTime(2024, 11, 7, 10);
        final taskResult = RPTaskResult(identifier: 'phq9')
          ..startDate = base
          ..endDate = base.add(const Duration(minutes: 10));
        final surveyEntry = JournalEntity.survey(
          meta: Metadata(
            id: 'survey-phq9-1',
            createdAt: base,
            updatedAt: base,
            dateFrom: base,
            dateTo: base.add(const Duration(minutes: 10)),
            starred: false,
            private: false,
          ),
          data: SurveyData(
            taskResult: taskResult,
            scoreDefinitions: const {
              'Total': {'q1', 'q2'},
            },
            calculatedScores: const {'Total': 5},
          ),
        );
        await db!.updateJournalEntity(surveyEntry);

        final results = await db!.getSurveyCompletionsByType(
          type: 'phq9',
          rangeStart: base.subtract(const Duration(hours: 1)),
          rangeEnd: base.add(const Duration(hours: 1)),
        );
        expect(results.map((e) => e.meta.id), contains('survey-phq9-1'));
      });

      test('returns empty list when none exist', () async {
        final base = DateTime(2024, 11, 7, 11);
        final results = await db!.getSurveyCompletionsByType(
          type: 'nonexistent-survey',
          rangeStart: base,
          rangeEnd: base.add(const Duration(hours: 1)),
        );
        expect(results, isEmpty);
      });
    });

    group('getWorkouts -', () {
      test(
        'returns workouts fully inside the range, newest first, and '
        'excludes deleted or out-of-range entries',
        () async {
          final rangeStart = DateTime(2024, 5);
          final rangeEnd = DateTime(2024, 5, 8);

          await db!.updateJournalEntity(
            buildWorkoutEntry(
              id: 'workout-early',
              start: DateTime(2024, 5, 2, 8),
              end: DateTime(2024, 5, 2, 9),
            ),
          );
          await db!.updateJournalEntity(
            buildWorkoutEntry(
              id: 'workout-late',
              start: DateTime(2024, 5, 6, 18),
              end: DateTime(2024, 5, 6, 19),
            ),
          );
          await db!.updateJournalEntity(
            buildWorkoutEntry(
              id: 'workout-outside',
              start: DateTime(2024, 4, 20, 8),
              end: DateTime(2024, 4, 20, 9),
            ),
          );
          await db!.updateJournalEntity(
            buildWorkoutEntry(
              id: 'workout-deleted',
              start: DateTime(2024, 5, 3, 8),
              end: DateTime(2024, 5, 3, 9),
              deletedAt: DateTime(2024, 5, 4),
            ),
          );

          final workouts = await db!.getWorkouts(
            rangeStart: rangeStart,
            rangeEnd: rangeEnd,
          );

          // date_from DESC ordering: latest workout first.
          expect(
            workouts.map((w) => w.meta.id).toList(),
            ['workout-late', 'workout-early'],
          );
          expect(workouts.first, isA<WorkoutEntry>());
        },
      );

      test('getWorkoutsByType filters on the workout type', () async {
        await db!.updateJournalEntity(
          buildWorkoutEntry(
            id: 'run',
            start: DateTime(2024, 5, 2, 8),
            end: DateTime(2024, 5, 2, 9),
          ),
        );
        await db!.updateJournalEntity(
          buildWorkoutEntry(
            id: 'swim',
            start: DateTime(2024, 5, 3, 8),
            end: DateTime(2024, 5, 3, 9),
            workoutType: 'swimming',
          ),
        );
        await db!.updateJournalEntity(
          buildWorkoutEntry(
            id: 'swim-deleted',
            start: DateTime(2024, 5, 4, 8),
            end: DateTime(2024, 5, 4, 9),
            workoutType: 'swimming',
            deletedAt: DateTime(2024, 5, 5),
          ),
        );

        final swims = await db!.getWorkoutsByType(
          workoutType: 'swimming',
          rangeStart: DateTime(2024, 5),
          rangeEnd: DateTime(2024, 5, 8),
        );
        expect(swims.map((w) => w.meta.id), ['swim']);
        expect(
          await db!.getWorkoutsByType(
            workoutType: 'cycling',
            rangeStart: DateTime(2024, 5),
            rangeEnd: DateTime(2024, 5, 8),
          ),
          isEmpty,
        );
      });

      test('getWorkoutsByType keeps a workout that crosses midnight', () async {
        await db!.updateJournalEntity(
          buildWorkoutEntry(
            id: 'late-run',
            start: DateTime(2024, 5, 2, 23, 45),
            end: DateTime(2024, 5, 3, 0, 15),
          ),
        );
        final onStartDay = await db!.getWorkoutsByType(
          workoutType: 'running',
          rangeStart: DateTime(2024, 5, 2),
          rangeEnd: DateTime(2024, 5, 3),
        );
        expect(onStartDay.map((w) => w.meta.id), ['late-run']);
        // It belongs to the day it started, not the day it ended.
        expect(
          await db!.getWorkoutsByType(
            workoutType: 'running',
            rangeStart: DateTime(2024, 5, 3),
            rangeEnd: DateTime(2024, 5, 4),
          ),
          isEmpty,
        );
      });

      test('getWorkoutTypes lists each imported type once, sorted', () async {
        for (final (id, type) in [
          ('a', 'walking'),
          ('b', 'running'),
          ('c', 'running'),
        ]) {
          await db!.updateJournalEntity(
            buildWorkoutEntry(
              id: id,
              start: DateTime(2024, 5, 2, 8),
              end: DateTime(2024, 5, 2, 9),
              workoutType: type,
            ),
          );
        }
        await db!.updateJournalEntity(
          buildWorkoutEntry(
            id: 'gone',
            start: DateTime(2024, 5, 2, 8),
            end: DateTime(2024, 5, 2, 9),
            workoutType: 'cycling',
            deletedAt: DateTime(2024, 5, 3),
          ),
        );
        expect(await db!.getWorkoutTypes(), ['running', 'walking']);
      });

      test('returns empty list when no workouts fall in range', () async {
        final workouts = await db!.getWorkouts(
          rangeStart: DateTime(2030),
          rangeEnd: DateTime(2030, 2),
        );
        expect(workouts, isEmpty);
      });
    });

    group('Private flag -', () {
      final at = DateTime(2024, 6, 10, 12);
      final rangeStart = DateTime(2024, 6, 1);
      final rangeEnd = DateTime(2024, 6, 30);
      const hour = Duration(hours: 1);

      Future<void> disablePrivate() => db!.upsertConfigFlag(
        const ConfigFlag(
          name: privateFlag,
          description: 'Show private entries?',
          status: false,
        ),
      );

      JournalEntity asPrivate(JournalEntity entity) =>
          entity.copyWith(meta: entity.meta.copyWith(private: true));

      // The fixture itself is private; the helper makes the public baseline
      // explicit and asPrivate flips it back.
      JournalEntity measurement(String id, DateTime when) =>
          testMeasurementChocolateEntry.copyWith(
            meta: testMeasurementChocolateEntry.meta.copyWith(
              id: id,
              createdAt: when,
              updatedAt: when,
              dateFrom: when,
              dateTo: when,
              private: false,
            ),
            data: testMeasurementChocolateEntry.data.copyWith(
              dataTypeId: measurableWater.id,
              dateFrom: when,
              dateTo: when,
            ),
          );

      JournalEntity workout(String id, DateTime when, String type) =>
          testWorkoutRunning.copyWith(
            meta: testWorkoutRunning.meta.copyWith(
              id: id,
              createdAt: when,
              updatedAt: when,
              dateFrom: when,
              dateTo: when.add(hour),
              private: false,
            ),
            data: testWorkoutRunning.data.copyWith(
              id: id,
              workoutType: type,
              dateFrom: when,
              dateTo: when.add(hour),
            ),
          );

      JournalEntity survey(String id, DateTime when) => JournalEntity.survey(
        meta: Metadata(
          id: id,
          createdAt: when,
          updatedAt: when,
          dateFrom: when,
          dateTo: when.add(const Duration(minutes: 10)),
          starred: false,
          private: false,
        ),
        data: SurveyData(
          taskResult: RPTaskResult(identifier: 'phq9')
            ..startDate = when
            ..endDate = when.add(const Duration(minutes: 10)),
          scoreDefinitions: const {
            'Total': {'q1'},
          },
          calculatedScores: const {'Total': 3},
        ),
      );

      Set<String> ids(Iterable<JournalEntity> entities) =>
          entities.map((e) => e.meta.id).toSet();

      // The private row is always the newer one, so a "latest" read changes
      // its answer with the flag rather than merely its count.
      Future<void> seedSeries() async {
        final rows = <JournalEntity>[
          measurement('measurement-public', at),
          asPrivate(measurement('measurement-private', at.add(hour))),
          buildHabitCompletionEntry(
            id: 'habit-public',
            habitId: habitFlossing.id,
            timestamp: at,
          ),
          // A day later: completions collapse to one per day.
          asPrivate(
            buildHabitCompletionEntry(
              id: 'habit-private',
              habitId: habitFlossing.id,
              timestamp: at.add(const Duration(days: 1)),
            ),
          ),
          buildQuantitativeEntry(
            id: 'weight-public',
            dataType: 'weight',
            timestamp: at,
          ),
          asPrivate(
            buildQuantitativeEntry(
              id: 'weight-private',
              dataType: 'weight',
              timestamp: at.add(hour),
            ),
          ),
          workout('workout-public', at, 'running'),
          asPrivate(workout('workout-private-run', at.add(hour), 'running')),
          asPrivate(
            workout('workout-private-swim', at.add(hour * 2), 'swimming'),
          ),
          survey('survey-public', at),
          asPrivate(survey('survey-private', at.add(hour))),
        ];
        for (final row in rows) {
          await db!.updateJournalEntity(row);
        }
      }

      test(
        'every series read hides private entries while the flag is off and '
        'shows them while it is on',
        () async {
          await seedSeries();
          final reads =
              <
                ({
                  String name,
                  Future<Set<String>> Function() read,
                  Set<String> on,
                  Set<String> off,
                })
              >[
                (
                  name: 'getMeasurementsByType',
                  read: () async => ids(
                    await db!.getMeasurementsByType(
                      type: measurableWater.id,
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                    ),
                  ),
                  on: {'measurement-public', 'measurement-private'},
                  off: {'measurement-public'},
                ),
                (
                  name: 'getHabitCompletionsByHabitId',
                  read: () async => ids(
                    await db!.getHabitCompletionsByHabitId(
                      habitId: habitFlossing.id,
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                    ),
                  ),
                  on: {'habit-public', 'habit-private'},
                  off: {'habit-public'},
                ),
                (
                  name: 'getQuantitativeByType',
                  read: () async => ids(
                    await db!.getQuantitativeByType(
                      type: 'weight',
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                    ),
                  ),
                  on: {'weight-public', 'weight-private'},
                  off: {'weight-public'},
                ),
                (
                  name: 'getWorkouts',
                  read: () async => ids(
                    await db!.getWorkouts(
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                    ),
                  ),
                  on: {
                    'workout-public',
                    'workout-private-run',
                    'workout-private-swim',
                  },
                  off: {'workout-public'},
                ),
                (
                  name: 'getWorkoutsByType',
                  read: () async => ids(
                    await db!.getWorkoutsByType(
                      workoutType: 'running',
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                    ),
                  ),
                  on: {'workout-public', 'workout-private-run'},
                  off: {'workout-public'},
                ),
                (
                  name: 'getWorkoutTypes',
                  read: () async => (await db!.getWorkoutTypes()).toSet(),
                  on: {'running', 'swimming'},
                  off: {'running'},
                ),
                (
                  name: 'getSurveyCompletionsByType',
                  read: () async => ids(
                    await db!.getSurveyCompletionsByType(
                      type: 'phq9',
                      rangeStart: rangeStart,
                      rangeEnd: rangeEnd,
                    ),
                  ),
                  on: {'survey-public', 'survey-private'},
                  off: {'survey-public'},
                ),
              ];

          // The flag is on by default in this harness.
          for (final read in reads) {
            expect(await read.read(), read.on, reason: '${read.name}, flag on');
          }
          await disablePrivate();
          for (final read in reads) {
            expect(
              await read.read(),
              read.off,
              reason: '${read.name}, flag off',
            );
          }
        },
      );

      test(
        'import checkpoints and the reindex, repair and automation reads see '
        'private rows while the flag is off',
        () async {
          await seedSeries();
          await disablePrivate();

          // Health-import checkpoints: the newest stored sample, whatever its
          // flag, or the import re-reads the whole default window.
          expect(
            (await db!.latestQuantitativeByType('weight'))!.meta.id,
            'weight-private',
          );
          expect((await db!.latestWorkout())!.meta.id, 'workout-private-swim');

          expect(
            ids(
              await db!.getMeasurementsByTypeIncludingPrivate(
                type: measurableWater.id,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
              ),
            ),
            {'measurement-public', 'measurement-private'},
          );
          expect(
            ids(
              await db!.getHabitCompletionsByHabitIdIncludingPrivate(
                habitId: habitFlossing.id,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
              ),
            ),
            {'habit-public', 'habit-private'},
          );
          expect(
            ids(
              await db!.getQuantitativeByTypeIncludingPrivate(
                type: 'weight',
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
              ),
            ),
            {'weight-public', 'weight-private'},
          );
        },
      );
    });
  });
}
