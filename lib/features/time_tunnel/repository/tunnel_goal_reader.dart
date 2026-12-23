import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_reader.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/logic/signals/signal_day_buckets.dart';

/// The stored key of the daily step count, the first scene goal.
const String tunnelStepCountType = GoalHealthDataTypes.steps;

/// A scene goal and its value on each day that has one.
typedef TunnelGoalSource = ({TunnelGoal goal, Map<DateTime, num> byDay});

/// Reads the goal that lights the scene.
class TunnelGoalReader {
  new({required this._db, required this._signals});

  final JournalDb _db;
  final GoalSignalReader _signals;

  /// The goals with something measured, which can light the scene.
  Future<List<GoalEntry>> choices() async => [
    for (final goal in await _db.getGoals())
      if (_measured(goal.data.criteria) != null) goal,
  ];

  /// The year of the goal [id] ending at [now], the start of tomorrow, or of
  /// the steps without one. A goal that is gone, or hidden, leaves the steps.
  Future<TunnelGoalSource> read(String? id, DateTime now) async {
    final goal = id == null
        ? null
        : (await choices()).where((goal) => goal.meta.id == id).firstOrNull;
    if (goal == null) {
      final start = now.subtract(const Duration(days: 7 * tunnelWeekCount));
      final entries = await _db.getQuantitativeByType(
        type: tunnelStepCountType,
        rangeStart: start,
        rangeEnd: now,
      );
      return (
        goal: const TunnelGoal(),
        byDay: bucketQuantitativeByDay(entries, tunnelStepCountType),
      );
    }
    final measured = _measured(goal.data.criteria)!;
    final today = now.subtract(const Duration(microseconds: 1));
    final signals = await _signals.read(
      criteria: measured,
      reference: today,
      shortTermDays: 7 * tunnelWeekCount,
      includeTimeEntryEvidence: false,
      goalEntryId: goal.meta.id,
    );
    TunnelGoalSource source(
      Map<DateTime, num>? byDay,
      TunnelGoalUnit unit, {
      GoalDirection direction = GoalDirection.atLeast,
      String? unitName,
    }) => (
      goal: TunnelGoal(
        id: goal.meta.id,
        title: goal.data.title,
        unit: unit,
        unitName: unitName,
        lessIsMore: direction == GoalDirection.atMost,
      ),
      byDay: unit == TunnelGoalUnit.reading || unit == TunnelGoalUnit.steps
          ? byDay ?? const {}
          : _withEmptyDays(byDay ?? const {}, today),
    );

    return switch (measured) {
      GoalCriterionMetric(:final dataType, :final direction) => source(
        signals.quantitativeDailySums[dataType],
        dataType == tunnelStepCountType
            ? TunnelGoalUnit.steps
            : TunnelGoalUnit.reading,
        direction: direction,
        unitName: switch (dataType) {
          GoalHealthDataTypes.weight => 'kg',
          GoalHealthDataTypes.bloodPressureSystolic ||
          GoalHealthDataTypes.bloodPressureDiastolic => 'mmHg',
          _ => null,
        },
      ),
      GoalCriterionMeasurable(:final dataTypeId, :final direction) => source(
        signals.measurableDailySums[dataTypeId],
        TunnelGoalUnit.reading,
        direction: direction,
        unitName: (await _db.getMeasurableDataTypeById(dataTypeId))?.unitName,
      ),
      GoalCriterionHabit(:final habitId) => source(
        signals.habitSuccessesByDay[habitId],
        TunnelGoalUnit.timesAWeek,
      ),
      GoalCriterionCategoryTime(:final criterionId, :final direction) => source(
        signals.categoryTimeDailyHours[criterionId],
        TunnelGoalUnit.hoursADay,
        direction: direction,
      ),
      GoalCriterionLabelTime(:final criterionId, :final direction) => source(
        signals.labelTimeDailyHours[criterionId],
        TunnelGoalUnit.hoursADay,
        direction: direction,
      ),
      GoalCriterionCheckInTime(:final direction) => source(
        signals.checkInDailyMinutes,
        TunnelGoalUnit.minutesADay,
        direction: direction,
      ),
      // [_measured] only finds the kinds above.
      _ => throw StateError('Nothing is measured by ${measured.runtimeType}'),
    };
  }

  /// The first thing [criterion] measures: one light, one measure.
  static GoalCriterion? _measured(GoalCriterion criterion) =>
      switch (criterion) {
        GoalCriterionAllOf(:final criteria) ||
        GoalCriterionAnyOf(:final criteria) ||
        GoalCriterionAtLeastCount(
          :final criteria,
        ) => criteria.map(_measured).nonNulls.firstOrNull,
        GoalCriterionUnsupported() => null,
        _ => criterion,
      };

  /// [byDay] with zero on every day without an entry since the first one: a
  /// habit not done and an hour not spent count, unlike a reading not taken.
  static Map<DateTime, num> _withEmptyDays(
    Map<DateTime, num> byDay,
    DateTime today,
  ) {
    if (byDay.isEmpty) return byDay;
    final first = byDay.keys.reduce((a, b) => a.isBefore(b) ? a : b);
    final last = GoalWindow.dayUtc(today);
    return {
      for (
        var day = first;
        !day.isAfter(last);
        day = DateTime.utc(day.year, day.month, day.day + 1)
      )
        day: byDay[day] ?? 0,
    };
  }
}
