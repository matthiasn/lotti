import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/features/goals/evaluation/goal_reading_verdict.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/unified/goal_reading_words.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

void main() {
  final messages = AppLocalizationsEn();
  final today = DateTime.utc(2026, 8, 11);

  GoalMetricProgressView metric(
    String type,
    GoalReadingVerdict? verdict, {
    GoalDirection direction = GoalDirection.atMost,
    bool judgedApart = true,
    String? name,
  }) => GoalMetricProgressView(
    sourceId: type,
    name: name ?? type,
    target: 130,
    direction: direction,
    readingVerdict: verdict,
    judgedApart: judgedApart,
    days: const [],
  );
  GoalHabitProgressView habit({bool isMedicine = false}) =>
      GoalHabitProgressView(
        habitId: 'tablet',
        name: 'Evening tablet',
        targetCount: 7,
        days: const [],
        successfulWeeks: null,
        isMedicine: isMedicine,
      );
  String? hint(List<GoalMetricProgressView> metrics) => goalReadingHint(
    messages,
    GoalProgressView(today: today, metrics: metrics),
  );

  const systolic = GoalHealthDataTypes.bloodPressureSystolic;
  const diastolic = GoalHealthDataTypes.bloodPressureDiastolic;
  const weight = GoalHealthDataTypes.weight;

  test('a measurement without a title is named, never by its health type', () {
    expect(goalMetricName(messages, metric(weight, null)), 'Weight');
    expect(goalMetricName(messages, metric(systolic, null)), 'Systolic');
    expect(goalMetricName(messages, metric(diastolic, null)), 'Diastolic');
    expect(
      goalMetricName(messages, metric(weight, null, name: 'Morning weight')),
      'Morning weight',
    );
    expect(goalMetricName(messages, metric('steps', null)), 'steps');
  });

  test('each verdict has one label', () {
    String label(
      GoalReadingVerdict verdict, [
      GoalDirection direction = GoalDirection.atMost,
    ]) => goalReadingLabel(messages, verdict: verdict, direction: direction);

    expect(label(GoalReadingVerdict.none), 'Not enough data');
    expect(label(GoalReadingVerdict.few), 'Not enough data');
    expect(label(GoalReadingVerdict.onTarget), 'On target');
    expect(label(GoalReadingVerdict.offTarget), 'Above target');
    expect(
      label(GoalReadingVerdict.offTarget, GoalDirection.atLeast),
      'Below target',
    );
  });

  group('goalReadingHint', () {
    test('is silent without a measurement, and for one on target', () {
      expect(goalReadingHint(messages, null), isNull);
      expect(hint([]), isNull);
      expect(hint([metric(weight, GoalReadingVerdict.onTarget)]), isNull);
    });

    test('is silent for a measurement the status already judges', () {
      expect(
        hint([
          metric(weight, GoalReadingVerdict.offTarget, judgedApart: false),
        ]),
        isNull,
      );
    });

    test('says a blood pressure once, by its worse half', () {
      expect(
        hint([
          metric(systolic, GoalReadingVerdict.onTarget),
          metric(diastolic, GoalReadingVerdict.offTarget),
        ]),
        'Blood Pressure: above target',
      );
      expect(
        hint([
          metric(systolic, GoalReadingVerdict.offTarget),
          metric(diastolic, GoalReadingVerdict.few),
        ]),
        'Blood Pressure: above target',
      );
    });

    test('says every measurement that is not on target', () {
      expect(
        hint([
          metric(systolic, GoalReadingVerdict.none),
          metric(
            weight,
            GoalReadingVerdict.offTarget,
            direction: GoalDirection.atLeast,
          ),
        ]),
        'Blood Pressure: too few readings · Weight: below target',
      );
    });
  });

  test('days to recover are never named for a goal with a medicine', () {
    String? recovery(int? deficit, {bool isMedicine = false}) =>
        goalRecoveryHint(
          messages,
          deficit: deficit,
          progress: GoalProgressView(
            today: today,
            habits: [habit(isMedicine: isMedicine)],
          ),
        );

    expect(recovery(2), '2 successful days needed to recover');
    expect(recovery(2, isMedicine: true), isNull);
    expect(recovery(0), isNull);
    expect(recovery(null), isNull);
    // Before the habits are read, one of them may be a medicine.
    expect(goalRecoveryHint(messages, deficit: 2, progress: null), isNull);
  });

  test('a medicine is taken, a habit marked done', () {
    expect(goalCheckOffLabel(messages, habit()), 'Mark done');
    expect(goalCheckOffLabel(messages, habit(isMedicine: true)), 'Taken');
  });
}
