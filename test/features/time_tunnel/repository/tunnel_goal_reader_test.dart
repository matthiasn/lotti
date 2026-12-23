import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_reader.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../goals/helpers/goal_task_fixtures.dart';

/// The start of tomorrow, as the year has it.
final _now = DateTime(2026, 12, 22);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);
  final bench = RealJournalPersistence();
  late TunnelGoalReader reader;

  setUp(() async {
    await bench.setUp();
    reader = TunnelGoalReader(
      db: bench.journalDb,
      signals: GoalSignalReader(journalDb: bench.journalDb),
    );
  });
  tearDown(bench.tearDown);

  Future<void> save(JournalEntity entity) =>
      bench.journalDb.updateJournalEntity(entity);

  Metadata meta(String id, DateTime at) => Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
  );

  Future<void> reading(String type, DateTime at, num value) => save(
    JournalEntity.quantitative(
      meta: meta('$type-$at', at),
      data: QuantitativeData.cumulativeQuantityData(
        dateFrom: at,
        dateTo: at,
        value: value,
        dataType: type,
        unit: 'count',
      ),
    ),
  );

  Future<void> saveGoal(String id, GoalCriterion criteria) {
    final plain = goalTestEntry(id, title: 'Goal $id');
    return save(plain.copyWith(data: plain.data.copyWith(criteria: criteria)));
  }

  const weight = GoalCriterion.metric(
    criterionId: 'weight',
    dataType: GoalHealthDataTypes.weight,
    window: GoalWindow.rollingDays(count: 7),
    aggregation: GoalAggregation.dailySumThenAverage,
    target: 9,
    direction: GoalDirection.atMost,
  );
  const reflection = GoalCriterion.checkInTime(
    criterionId: 'reflect',
    window: GoalWindow.day(),
    aggregation: GoalAggregation.sum,
    targetMinutes: 3,
  );

  test('without a goal the light is the steps of each day', () async {
    await reading(tunnelStepCountType, DateTime(2026, 12, 20, 9), 3000);
    await reading(tunnelStepCountType, DateTime(2026, 12, 20, 21), 9000);
    await reading(tunnelStepCountType, DateTime(2026, 12, 19, 21), 7000);
    await reading(tunnelStepCountType, DateTime(2025, 6), 12345);

    // A goal that is gone leaves them too.
    for (final id in [null, 'gone']) {
      final (:goal, :byDay) = await reader.read(id, _now);
      expect(goal.id, isNull);
      expect(goal.unit, TunnelGoalUnit.steps);
      expect(byDay, {
        DateTime.utc(2026, 12, 20): 9000,
        DateTime.utc(2026, 12, 19): 7000,
      });
    }
  });

  test('a habit not done counts from the first time it was done', () async {
    await save(goalTestEntry('run', title: 'Run on the ice'));
    for (final (day, done) in [
      (17, HabitCompletionType.success),
      (19, HabitCompletionType.success),
      (20, HabitCompletionType.fail),
    ]) {
      final at = DateTime(2026, 12, day, 8);
      await save(
        JournalEntity.habitCompletion(
          meta: meta('run-$day', at),
          data: HabitCompletionData(
            habitId: 'habit-run',
            dateFrom: at,
            dateTo: at,
            completionType: done,
          ),
        ),
      );
    }

    final (:goal, :byDay) = await reader.read('run', _now);
    expect(goal.title, 'Run on the ice');
    expect(goal.unit, TunnelGoalUnit.timesAWeek);
    expect(byDay, {
      DateTime.utc(2026, 12, 17): 1,
      DateTime.utc(2026, 12, 18): 0,
      DateTime.utc(2026, 12, 19): 1,
      DateTime.utc(2026, 12, 20): 0,
      DateTime.utc(2026, 12, 21): 0,
    });
  });

  test('a reading not taken is no reading of zero, and a goal to stay below '
      'has its good weeks where there is less', () async {
    await saveGoal('light', weight);
    await reading(GoalHealthDataTypes.weight, DateTime(2026, 12, 1, 7), 11);
    await reading(GoalHealthDataTypes.weight, DateTime(2026, 12, 20, 7), 10);

    final (:goal, :byDay) = await reader.read('light', _now);
    expect(goal.unit, TunnelGoalUnit.reading);
    expect(goal.unitName, 'kg');
    expect(goal.lessIsMore, isTrue);
    expect(byDay, {
      DateTime.utc(2026, 12): 11,
      DateTime.utc(2026, 12, 20): 10,
    });
  });

  test('blood pressure is read in its unit', () async {
    for (final type in [
      GoalHealthDataTypes.bloodPressureSystolic,
      GoalHealthDataTypes.bloodPressureDiastolic,
    ]) {
      await saveGoal(
        type,
        GoalCriterion.metric(
          criterionId: type,
          dataType: type,
          window: const GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 80,
          direction: GoalDirection.atMost,
        ),
      );
      expect((await reader.read(type, _now)).goal.unitName, 'mmHg');
    }
  });

  test('a goal of several parts is lit by its first measured one', () async {
    await saveGoal(
      'both',
      const GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [
          GoalCriterion.anyOf(criterionId: 'none', criteria: []),
          GoalCriterion.atLeastCount(
            criterionId: 'one',
            successes: 1,
            criteria: [reflection],
          ),
          weight,
        ],
      ),
    );
    final (:goal, :byDay) = await reader.read('both', _now);
    expect(goal.unit, TunnelGoalUnit.minutesADay);
    expect(byDay, isEmpty);
  });

  test('time goals are hours a day, in their own direction', () async {
    await saveGoal(
      'desk',
      const GoalCriterion.categoryTime(
        criterionId: 'desk',
        categoryId: 'colony',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetHours: 6,
      ),
    );
    await saveGoal(
      'choir',
      const GoalCriterion.labelTime(
        criterionId: 'choir',
        labelId: 'choir',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetHours: 1,
      ),
    );
    for (final (id, lessIsMore) in [('desk', true), ('choir', false)]) {
      final (:goal, byDay: _) = await reader.read(id, _now);
      expect(goal.unit, TunnelGoalUnit.hoursADay);
      expect(goal.lessIsMore, lessIsMore);
    }
  });

  test('something counted by hand brings the name of its unit', () async {
    final at = DateTime(2026, 12, 20, 9);
    await bench.journalDb.upsertEntityDefinition(
      EntityDefinition.measurableDataType(
        id: 'fish',
        createdAt: at,
        updatedAt: at,
        displayName: 'Fish',
        description: '',
        unitName: 'sardines',
        version: 1,
        vectorClock: null,
      ),
    );
    await saveGoal(
      'eat',
      const GoalCriterion.measurable(
        criterionId: 'fish',
        dataTypeId: 'fish',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        target: 12,
      ),
    );
    await save(
      JournalEntity.measurement(
        meta: meta('m', at),
        data: MeasurementData(
          dateFrom: at,
          dateTo: at,
          value: 7,
          dataTypeId: 'fish',
        ),
      ),
    );
    final (:goal, :byDay) = await reader.read('eat', _now);
    expect(goal.unitName, 'sardines');
    expect(byDay, {DateTime.utc(2026, 12, 20): 7});
  });

  test('only goals with something measured can be picked', () async {
    await saveGoal('light', weight);
    await saveGoal(
      'dream',
      const GoalCriterion.allOf(criterionId: 'root', criteria: []),
    );
    expect(
      [for (final goal in await reader.choices()) goal.meta.id],
      ['light'],
    );
  });
}
