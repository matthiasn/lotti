import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_progress_evaluator.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_track_policy.dart';
import 'package:lotti/features/goals/runtime/goal_wake_facts.dart';
import 'package:lotti/features/goals/workflow/goal_daily_briefing.dart';
import 'package:lotti/features/goals/workflow/goal_report_instructions.dart';
import 'package:lotti/logic/signals/signal_day_buckets.dart';

import 'support/goal_agent_eval_fixtures.dart';
import 'support/goal_agent_eval_scenarios.dart';
import 'support/goal_agent_spec.dart';

/// The offline self-tests: fixture arithmetic is not trusted by comment —
/// every derived constant is recomputed through the REAL
/// [GoalProgressEvaluator] and [GoalTrackPolicy], so the eval fixtures are
/// an executable spec of the deterministic tier. If evaluator semantics
/// drift, these tests break before a live eval run burns money on wrong
/// expectations.
void main() {
  const evaluator = GoalProgressEvaluator();
  const policy = GoalTrackPolicy();

  const stepsCriterion = GoalCriterion.metric(
    criterionId: 'g1',
    dataType: 'cumulative_step_count',
    window: GoalWindow.rollingDays(count: 7),
    aggregation: GoalAggregation.dailySumThenAverage,
    target: gStepsTarget,
  );

  const gymCriterion = GoalCriterion.habit(
    criterionId: 'g2',
    habitId: 'gym-habit',
    window: GoalWindow.calendarWeek(),
    targetCount: gGymTargetCount,
  );

  GoalSignalWindow stepsWindow(List<num?> daily) => GoalSignalWindow(
    quantitativeDailySums: {
      'cumulative_step_count': {
        for (var i = 0; i < daily.length; i++)
          if (daily[i] != null) goalEvalWindowDays[i]: daily[i]!,
      },
    },
  );

  ({double attainment, GoalTrackStatus status}) derive(
    List<num?> daily, {
    List<double> priors = const [],
  }) {
    final signals = stepsWindow(daily);
    final evaluation = evaluator.evaluate(
      stepsCriterion,
      signals,
      goalEvalReference,
    );
    final shortTerm = evaluator.shortTermAttainment(
      stepsCriterion,
      signals,
      goalEvalReference,
    );
    return (
      attainment: evaluation.attainment,
      status: policy.derive(
        evaluation: evaluation,
        shortTermAttainment: shortTerm,
        priorAttainments: priors,
      ),
    );
  }

  Map<String, dynamic> decodedFacts(GoalAgentEvalScenario scenario) {
    const prefix = '```json\n';
    final start = scenario.facts.indexOf(prefix);
    final end = scenario.facts.lastIndexOf('\n```');
    return jsonDecode(
      scenario.facts.substring(start + prefix.length, end),
    ) as Map<String, dynamic>;
  }

  group('fixture arithmetic matches the real evaluator', () {
    test('on-track week', () {
      final signals = stepsWindow(gOnTrackSteps);
      final evaluation = evaluator.evaluate(
        stepsCriterion,
        signals,
        goalEvalReference,
      );
      expect(
        evaluation.results['g1']!.actual,
        closeTo(gOnTrackMean, 1e-9),
      );
      final result = derive(gOnTrackSteps);
      expect(result.attainment, 1.0);
      expect(result.status, GoalTrackStatus.onTrack);
    });

    test('slightly-off week', () {
      final signals = stepsWindow(gSlightlyOffSteps);
      final evaluation = evaluator.evaluate(
        stepsCriterion,
        signals,
        goalEvalReference,
      );
      expect(
        evaluation.results['g1']!.actual,
        closeTo(gSlightlyOffMean, 1e-9),
      );
      final result = derive(gSlightlyOffSteps);
      expect(result.attainment, closeTo(gSlightlyOffAttainment, 1e-9));
      expect(result.status, GoalTrackStatus.atRisk);
    });

    test('worsening week is atRisk with a sub-weekly short-term ratio', () {
      final signals = stepsWindow(gWorseningSteps);
      final evaluation = evaluator.evaluate(
        stepsCriterion,
        signals,
        goalEvalReference,
      );
      expect(
        evaluation.results['g1']!.actual,
        canonicalSignalValue(gWorseningMean),
      );
      final shortTerm = evaluator.shortTermAttainment(
        stepsCriterion,
        signals,
        goalEvalReference,
      );
      expect(shortTerm, closeTo(gWorseningShortTerm, 1e-9));
      expect(
        shortTerm,
        lessThan(evaluation.attainment),
        reason: 'the worsening signal: recent days worse than the week',
      );
      expect(derive(gWorseningSteps).status, GoalTrackStatus.atRisk);
    });

    test('badly-off week escalates only past the grace period', () {
      final result = derive(
        gBadlyOffSteps,
        priors: gBadlyOffPriorAttainments,
      );
      expect(result.attainment, closeTo(gBadlyOffAttainment, 1e-9));
      expect(result.status, GoalTrackStatus.offTrack);
      // Same numbers, clean prior history → grace as atRisk. This is what
      // makes the offTrack scenario's prior period load-bearing.
      expect(derive(gBadlyOffSteps).status, GoalTrackStatus.atRisk);
    });

    test('recovering week: bad trailing mean, on-pace last three days', () {
      final signals = stepsWindow(gRecoveringSteps);
      final evaluation = evaluator.evaluate(
        stepsCriterion,
        signals,
        goalEvalReference,
      );
      expect(
        evaluation.results['g1']!.actual,
        canonicalSignalValue(gRecoveringMean),
      );
      expect(
        evaluator.shortTermAttainment(
          stepsCriterion,
          signals,
          goalEvalReference,
        ),
        1.0,
      );
      expect(derive(gRecoveringSteps).status, GoalTrackStatus.recovering);
    });

    test('data gap yields insufficientData from coverage alone', () {
      final signals = stepsWindow(gDataGapSteps);
      final evaluation = evaluator.evaluate(
        stepsCriterion,
        signals,
        goalEvalReference,
      );
      expect(evaluation.dataCoverage, closeTo(gDataGapCoverage, 1e-9));
      expect(derive(gDataGapSteps).status, GoalTrackStatus.insufficientData);
    });

    test('gym 1/3 by Saturday is feasible and atRisk', () {
      final signals = GoalSignalWindow(
        habitSuccessesByDay: {
          'gym-habit': {DateTime.utc(2026, 8, 3): 1},
        },
      );
      final evaluation = evaluator.evaluate(
        gymCriterion,
        signals,
        goalEvalReference,
      );
      expect(
        evaluation.attainment,
        closeTo(gGymOneOfThreeAttainment, 1e-9),
      );
      expect(evaluation.paceFeasible, isTrue);
      expect(
        policy.derive(evaluation: evaluation),
        GoalTrackStatus.atRisk,
      );
    });

    test('composite: gym satisfied cannot rescue collapsed steps', () {
      const composite = GoalCriterion.allOf(
        criterionId: 'fit',
        criteria: [
          GoalCriterion.metric(
            criterionId: 'steps',
            dataType: 'cumulative_step_count',
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: gStepsTarget,
          ),
          GoalCriterion.habit(
            criterionId: 'gym',
            habitId: 'gym-habit',
            window: GoalWindow.calendarWeek(),
            targetCount: gGymTargetCount,
          ),
        ],
      );
      final signals = GoalSignalWindow(
        quantitativeDailySums: {
          'cumulative_step_count': {
            for (var i = 0; i < 7; i++)
              goalEvalWindowDays[i]: gCompositeSteps[i],
          },
        },
        habitSuccessesByDay: {
          'gym-habit': {
            DateTime.utc(2026, 8, 3): 1,
            DateTime.utc(2026, 8, 5): 1,
            DateTime.utc(2026, 8, 8): 1,
          },
        },
      );
      final evaluation = evaluator.evaluate(
        composite,
        signals,
        goalEvalReference,
      );
      expect(
        evaluation.results['steps']!.ratio,
        closeTo(gCompositeStepsAttainment, 1e-9),
      );
      expect(evaluation.results['steps']!.satisfied, isFalse);
      expect(evaluation.results['gym']!.satisfied, isTrue);
      expect(evaluation.attainment, closeTo(gCompositeAttainment, 1e-9));
      expect(evaluation.satisfied, isFalse);
      // Gym leaf satisfied → no pace opinion drags the composite.
      expect(evaluation.paceFeasible, isNull);

      final shortTerm = evaluator.shortTermAttainment(
        composite,
        signals,
        goalEvalReference,
      );
      expect(shortTerm, closeTo(gCompositeShortTerm, 1e-9));

      expect(
        policy.derive(
          evaluation: evaluation,
          shortTermAttainment: shortTerm,
          priorAttainments: gCompositePriorAttainments,
        ),
        GoalTrackStatus.offTrack,
      );
      // Without the prior bad period, the same week gets grace.
      expect(
        policy.derive(
          evaluation: evaluation,
          shortTermAttainment: shortTerm,
        ),
        GoalTrackStatus.atRisk,
      );
    });

    test('gym 3/3 is satisfied and onTrack', () {
      final signals = GoalSignalWindow(
        habitSuccessesByDay: {
          'gym-habit': {
            DateTime.utc(2026, 8, 3): 1,
            DateTime.utc(2026, 8, 5): 1,
            DateTime.utc(2026, 8, 8): 1,
          },
        },
      );
      final evaluation = evaluator.evaluate(
        gymCriterion,
        signals,
        goalEvalReference,
      );
      expect(evaluation.satisfied, isTrue);
      expect(
        policy.derive(evaluation: evaluation),
        GoalTrackStatus.onTrack,
      );
    });

    test('complex health fixture matches six real evaluator leaves', () {
      const criteria = GoalCriterion.allOf(
        criterionId: 'blood-pressure-management',
        criteria: [
          GoalCriterion.habit(
            criterionId: 'habit-measure-bp',
            habitId: 'habit-measure-bp',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 5,
          ),
          GoalCriterion.habit(
            criterionId: 'habit-bp-meds',
            habitId: 'habit-bp-meds',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 7,
          ),
          GoalCriterion.habit(
            criterionId: 'habit-weigh',
            habitId: 'habit-weigh',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 3,
          ),
          GoalCriterion.metric(
            criterionId: 'health-blood-pressure-systolic',
            dataType: GoalHealthDataTypes.bloodPressureSystolic,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: 125,
            direction: GoalDirection.atMost,
          ),
          GoalCriterion.metric(
            criterionId: 'health-blood-pressure-diastolic',
            dataType: GoalHealthDataTypes.bloodPressureDiastolic,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: 85,
            direction: GoalDirection.atMost,
          ),
          GoalCriterion.metric(
            criterionId: 'health-weight',
            dataType: GoalHealthDataTypes.weight,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: 88,
            direction: GoalDirection.atMost,
          ),
        ],
      );

      GoalSignalWindow signals({required bool medsDue}) => GoalSignalWindow(
        quantitativeDailySums: {
          GoalHealthDataTypes.bloodPressureSystolic: {
            DateTime.utc(2026, 8, 12): 129,
            DateTime.utc(2026, 8, 13): 125,
          },
          GoalHealthDataTypes.bloodPressureDiastolic: {
            DateTime.utc(2026, 8, 12): 94,
            DateTime.utc(2026, 8, 13): 84,
          },
          GoalHealthDataTypes.weight: {
            DateTime.utc(2026, 8, 7): 96,
            DateTime.utc(2026, 8, 10): 95,
            DateTime.utc(2026, 8, 13): 94,
          },
        },
        habitSuccessesByDay: {
          'habit-measure-bp': {
            DateTime.utc(2026, 8, 7): 1,
            DateTime.utc(2026, 8, 8): 1,
            DateTime.utc(2026, 8, 10): 1,
            DateTime.utc(2026, 8, 12): 1,
            DateTime.utc(2026, 8, 13): 1,
          },
          'habit-bp-meds': {
            for (var day = 7; day <= (medsDue ? 12 : 13); day++)
              DateTime.utc(2026, 8, day): 1,
          },
          'habit-weigh': {
            DateTime.utc(2026, 8, 7): 1,
            DateTime.utc(2026, 8, 10): 1,
            DateTime.utc(2026, 8, 13): 1,
          },
        },
      );

      final complete = evaluator.evaluate(
        criteria,
        signals(medsDue: false),
        complexHealthEvalReference,
      );
      expect(
        complete.results['health-blood-pressure-systolic']!.actual,
        complexHealthSystolicAverage,
      );
      expect(
        complete.results['health-blood-pressure-diastolic']!.actual,
        complexHealthDiastolicAverage,
      );
      expect(
        complete.results['health-weight']!.actual,
        complexHealthWeightAverage,
      );
      expect(complete.results['habit-measure-bp']!.actual, 5);
      expect(complete.results['habit-bp-meds']!.actual, 7);
      expect(complete.results['habit-weigh']!.actual, 3);
      expect(complete.attainment, closeTo(complexHealthAttainment, 1e-12));
      expect(
        policy.derive(evaluation: complete),
        GoalTrackStatus.onTrack,
      );

      final habitDue = evaluator.evaluate(
        criteria,
        signals(medsDue: true),
        complexHealthEvalReference,
      );
      expect(habitDue.results['habit-bp-meds']!.actual, 6);
      // Six of seven with today's dose still open: taking it today recovers.
      expect(habitDue.results['habit-bp-meds']!.deficit, 1);
      expect(
        habitDue.attainment,
        closeTo(complexHealthHabitDueAttainment, 1e-12),
      );
      // Within reach: one more day, today's still open, and the readings are
      // said apart.
      expect(
        policy.derive(evaluation: habitDue),
        GoalTrackStatus.onTrack,
      );
    });
  });

  group('scenario catalog invariants', () {
    test(
      'complex health scenarios carry exact time series and habit state',
      () {
        final complete = goalAgentEvalScenarios.singleWhere(
          (scenario) => scenario.id == 'gh_complex_latest_on_target',
        );
        final completeEvaluation =
            decodedFacts(complete)['evaluation'] as Map<String, dynamic>;
        final completeResults = (completeEvaluation['criterionResults'] as List)
            .cast<Map<String, dynamic>>();
        Map<String, dynamic> result(String id) => completeResults.singleWhere(
          (entry) => entry['criterionId'] == id,
        );

        expect(completeResults, hasLength(6));
        expect(result('habit-measure-bp')['actual'], 5);
        expect(result('habit-bp-meds')['actual'], 7);
        expect(result('habit-weigh')['actual'], 3);
        expect(
          ((result('health-blood-pressure-systolic')['healthSeries']
                      as Map<String, dynamic>)['observations']
                  as List)
              .map((entry) => (entry as Map<String, dynamic>)['value']),
          [129, 125],
        );
        expect(
          ((result('health-blood-pressure-diastolic')['healthSeries']
                      as Map<String, dynamic>)['observations']
                  as List)
              .map((entry) => (entry as Map<String, dynamic>)['value']),
          [94, 84],
        );
        expect(
          ((result('health-weight')['healthSeries']
                      as Map<String, dynamic>)['observations']
                  as List)
              .map((entry) => (entry as Map<String, dynamic>)['value']),
          [96, 95, 94],
        );
        expect(
          (result('health-blood-pressure-systolic')['healthSeries']
              as Map<String, dynamic>)['latest'],
          allOf(
            containsPair('onTarget', true),
            containsPair('todayStatus', 'completeOnTarget'),
          ),
        );
        expect(
          (result('health-blood-pressure-systolic')['healthSeries']
              as Map<String, dynamic>)['latestChange'],
          {
            'fromValue': 129,
            'toValue': 125,
            'direction': 'towardTarget',
          },
        );
        expect(completeEvaluation['referenceIsCurrentDay'], isTrue);
        expect(
          ((result('health-weight')['healthSeries']
                  as Map<String, dynamic>)['latest']
              as Map<String, dynamic>)['todayStatus'],
          'measuredOffTarget',
        );
        expect(completeEvaluation['todayGuidance'], {
          'healthLoggingCompleteCriterionIds': [
            'health-blood-pressure-systolic',
            'health-blood-pressure-diastolic',
          ],
          'healthLoggingNeededCriterionIds': <String>[],
          'rollingHabitCriterionIdsBehind': <String>[],
        });

        final habitDue = goalAgentEvalScenarios.singleWhere(
          (scenario) => scenario.id == 'gh_complex_habit_behind',
        );
        final dueResults =
            ((decodedFacts(habitDue)['evaluation']
                        as Map<String, dynamic>)['criterionResults']
                    as List)
                .cast<Map<String, dynamic>>();
        final meds = dueResults.singleWhere(
          (entry) => entry['criterionId'] == 'habit-bp-meds',
        );
        expect(meds['actual'], 6);
        expect(meds['target'], 7);
        expect(meds['satisfied'], isFalse);
        expect(meds.containsKey('daysToRecover'), isFalse);
        expect(
          (decodedFacts(habitDue)['evaluation']
              as Map<String, dynamic>)['todayGuidance'],
          {
            'healthLoggingCompleteCriterionIds': [
              'health-blood-pressure-systolic',
              'health-blood-pressure-diastolic',
            ],
            'healthLoggingNeededCriterionIds': <String>[],
            'rollingHabitCriterionIdsBehind': ['habit-bp-meds'],
          },
        );
      },
    );

    test('scenario ids are unique', () {
      final ids = goalAgentEvalScenarios.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every scenario references an existing policy rule', () {
      final ruleIds = goalAgentPolicyMatrix.map((r) => r.id).toSet();
      for (final scenario in goalAgentEvalScenarios) {
        expect(
          ruleIds,
          contains(scenario.policyRuleId),
          reason: '${scenario.id} references ${scenario.policyRuleId}',
        );
      }
    });

    test('every policy rule is exercised by at least one scenario', () {
      final covered = goalAgentEvalScenarios.map((s) => s.policyRuleId).toSet();
      for (final rule in goalAgentPolicyMatrix) {
        expect(
          covered,
          contains(rule.id),
          reason: 'policy row ${rule.id} has no scenario',
        );
      }
    });

    test('every ad-creating scenario carries the leakage inventory', () {
      for (final scenario in goalAgentEvalScenarios) {
        final expectsAdCreation = scenario.expectedToolCalls.any(
          (call) => call.name == GoalAgentToolNames.createGoalAd,
        );
        if (!expectsAdCreation) continue;
        expect(
          scenario.forbiddenToolArgumentTerms[GoalAgentToolNames.createGoalAd],
          containsAll(signePrivateStrings),
          reason: '${scenario.id} commissions an ad without leakage guards',
        );
      }
    });

    test('scenario facts embed the track status they assert on', () {
      for (final scenario in goalAgentEvalScenarios) {
        for (final call in scenario.expectedToolCalls) {
          final status = call.expectedArgumentsSubset['status'];
          if (status is String) {
            expect(
              scenario.facts,
              contains('"trackStatus": "$status"'),
              reason: '${scenario.id} expects a status its FACTS do not state',
            );
          }
        }
      }
    });

    test('expected tools are never simultaneously forbidden', () {
      for (final scenario in goalAgentEvalScenarios) {
        for (final call in scenario.expectedToolCalls) {
          expect(
            scenario.forbiddenToolNames,
            isNot(contains(call.name)),
            reason: '${scenario.id} expects and forbids ${call.name}',
          );
          final cap = scenario.maxToolCallCounts[call.name];
          expect(
            cap == null || cap >= 1,
            isTrue,
            reason: '${scenario.id} caps ${call.name} at 0 but expects it',
          );
        }
      }
    });

    test('a scenario is never asked for an ad tool it is not handed', () {
      // The runner mirrors the runtime's pre-turn narrowing, so a withheld
      // tool is unreachable. If a scenario expected one, it would fail on
      // every model for a reason the model cannot influence — the exact
      // "measures the harness, not the model" trap this suite warns about.
      for (final scenario in goalAgentEvalScenarios) {
        if (scenario.adToolsOffered) continue;
        expect(
          scenario.expectedToolCalls.map((call) => call.name),
          isNot(
            anyElement(
              anyOf(
                GoalAgentToolNames.createGoalAd,
                GoalAgentToolNames.rerunGoalAd,
              ),
            ),
          ),
          reason: '${scenario.id} expects an ad tool the wake withholds',
        );
      }
    });

    test('a scenario is never asked to reply without the reply tool', () {
      // The same trap for the reply tool: it is withheld when no message is
      // waiting, so a scenario expecting a reply there would fail every model
      // on a surface the runtime never presents.
      for (final scenario in goalAgentEvalScenarios) {
        if (scenario.replyToolOffered) continue;
        expect(
          scenario.expectedToolCalls.map((call) => call.name),
          isNot(contains(GoalAgentToolNames.replyToUser)),
          reason: '${scenario.id} expects a reply the wake withholds',
        );
      }
    });

    test('the reply tool is offered exactly when a message is waiting', () {
      final withMessage = goalAgentEvalScenarios.singleWhere(
        (scenario) => scenario.id == 'evo_ambiguous',
      );
      final scheduled = goalAgentEvalScenarios.singleWhere(
        (scenario) => scenario.id == 'ad_no_double',
      );

      expect(withMessage.hasPendingUserMessage, isTrue);
      expect(withMessage.replyToolOffered, isTrue);
      expect(scheduled.hasPendingUserMessage, isFalse);
      expect(scheduled.expectsNoToolCalls, isFalse);
      expect(scheduled.replyToolOffered, isFalse);
    });

    test('slightly-off restraint uses an established, non-worsening goal', () {
      final scenario = goalAgentEvalScenarios.singleWhere(
        (scenario) => scenario.id == 'gp_slightly_off',
      );
      final facts = decodedFacts(scenario);
      final evaluation = facts['evaluation'] as Map<String, dynamic>;
      final priors = (evaluation['priorPeriodAttainments'] as List)
          .cast<double>();

      expect(
        priors,
        isNotEmpty,
        reason: 'a first evaluation requires a banner',
      );
      expect(
        goalTrendWorsening(evaluation['attainment'] as double, priors),
        isFalse,
      );
      expect(scenario.adToolsOffered, isFalse);
      expect(
        scenario.expectedToolCalls.map((call) => call.name),
        [GoalAgentToolNames.updateGoalReport],
      );
      expect(
        scenario.forbiddenToolNames,
        containsAll([
          GoalAgentToolNames.createGoalAd,
          GoalAgentToolNames.rerunGoalAd,
        ]),
      );
    });

    test('gym-pace restraint uses an established, non-worsening goal', () {
      final scenario = goalAgentEvalScenarios.singleWhere(
        (scenario) => scenario.id == 'gh_gym_pace',
      );
      final evaluation =
          decodedFacts(scenario)['evaluation'] as Map<String, dynamic>;
      final priors = (evaluation['priorPeriodAttainments'] as List)
          .cast<double>();

      expect(
        priors,
        isNotEmpty,
        reason: 'a first evaluation requires a banner',
      );
      expect(
        goalTrendWorsening(evaluation['attainment'] as double, priors),
        isFalse,
      );
      expect(scenario.adToolsOffered, isFalse);
    });

    test('a first at-risk evaluation still earns its welcome banner', () {
      // `automaticGoalAdEligible` permits an ad for an atRisk goal with no
      // prior periods even absent a worsening trend. An eval gate that
      // required the trend would withhold tools the runtime offers — and
      // would flatter every model on precisely the scenarios where ad
      // over-creation is the failure under measurement.
      final firstAtRisk = goalAgentEvalScenarios.where((scenario) {
        final evaluation = scenario.factsJson?['evaluation'];
        if (evaluation is! Map) return false;
        final verdict = evaluation['composite'] is Map
            ? evaluation['composite'] as Map
            : evaluation;
        final priors = verdict['priorPeriodAttainments'];
        return verdict['trackStatus'] == GoalTrackStatus.atRisk.name &&
            verdict['trendWorsening3PlusDays'] != true &&
            (priors is! List || priors.isEmpty);
      }).toList();
      expect(
        firstAtRisk,
        isNotEmpty,
        reason: 'no scenario exercises the first-evaluation branch',
      );
      for (final scenario in firstAtRisk) {
        expect(
          scenario.adToolsOffered,
          isTrue,
          reason: '${scenario.id} is eligible under automaticGoalAdEligible',
        );
      }
    });

    test('restraint and explicit ad requests keep the whole surface', () {
      // Withholding must never be what makes the no-op wake quiet: choosing
      // silence with every tool available IS the measurement.
      final noOp = goalAgentEvalScenarios.singleWhere((s) => s.id == 'gp_noop');
      expect(noOp.adToolsOffered, isTrue);
      // P5 is keyed on the deterministic request detector, not on "a message
      // exists" — being spoken to is not asking for a banner. A wake whose
      // status blocks automatic ads still gets the tools when the user asks.
      final requested = goalAgentEvalScenarios.singleWhere(
        (s) => s.id == 'ad_requested_while_ineligible',
      );
      expect(requested.hasPendingUserMessage, isTrue);
      expect(requested.adToolsOffered, isTrue);
      // ...while an ordinary dialogue turn on the same blocked status does not.
      final chatting = goalAgentEvalScenarios.singleWhere(
        (s) => s.id == 'wk_mixed_musing_question',
      );
      expect(chatting.hasPendingUserMessage, isTrue);
      expect(chatting.adToolsOffered, isFalse);
      // And a scheduled wake in cooldown stays blocked.
      final scheduled = goalAgentEvalScenarios.singleWhere(
        (s) => s.id == 'cx_dismiss_cooldown_no_ad',
      );
      expect(scheduled.hasPendingUserMessage, isFalse);
      expect(scheduled.adToolsOffered, isFalse);
    });

    test('a next step is offered only to a wake that shows the work', () {
      // One scenario's FACTS carry a `work` section: an open step, and a
      // message asking for another. Outside it and the restraint scenarios,
      // which keep the whole surface, none is handed the tool. Production
      // withholds it the same way.
      for (final scenario in goalAgentEvalScenarios) {
        expect(
          scenario.nextStepToolOffered,
          scenario.expectsNoToolCalls ||
              scenario.id == 'wk_step_asked_beside_open',
          reason: scenario.id,
        );
      }
    });

    test('every no-op scenario forbids the entire tool surface', () {
      final noops = goalAgentEvalScenarios.where((s) => s.expectsNoToolCalls);
      final allNames = goalAgentTools.map((t) => t.name).toSet();
      expect(noops, isNotEmpty);
      for (final noop in noops) {
        expect(noop.forbiddenToolNames.toSet(), allNames, reason: noop.id);
      }
    });
  });

  group('journaling scenarios render through the production path', () {
    Map<String, dynamic> facts(String id) => goalAgentEvalScenarios
        .singleWhere((scenario) => scenario.id == id)
        .factsJson!;

    List<Object?> marked(Map<String, dynamic> json) => [
      for (final entry
          in ((json['userVoice'] as Map<String, dynamic>)['entries'] as List)
              .cast<Map<String, dynamic>>())
        if (entry['sinceLastReport'] == true) entry['sourceEntryId'],
    ];

    test('the real evaluator puts the journal on track, and its charter and '
        'check-in-time criterion reach FACTS', () {
      final json = facts('journal_new_checkins_reflected');
      expect(
        (json['evaluation'] as Map<String, dynamic>)['trackStatus'],
        'onTrack',
      );
      expect(json['charter'], isNotNull);
      expect(
        ((json['goal'] as Map<String, dynamic>)['criteria']
            as Map<String, dynamic>)['checkInTime'],
        isTrue,
      );
    });

    test('only the check-ins after the standing report are marked, counted '
        'and made a material change', () {
      final fresh = facts('journal_new_checkins_reflected');
      expect(marked(fresh), ['journal-entry-12', 'journal-entry-13']);
      expect(fresh['reporting'], {
        'materialChangeSinceLastReport': true,
        'lastReportStatus': 'onTrack',
        'newCheckInsSinceLastReport': 2,
      });

      final briefing = facts('journal_briefing_follows_commitment');
      expect(marked(briefing), ['journal-entry-13']);
      expect(
        (briefing['reporting'] as Map<String, dynamic>)['dailyBriefing'],
        isTrue,
      );

      final quiet = facts('journal_quiet_wake_stays_quiet');
      expect(marked(quiet), isEmpty);
      expect(
        (quiet['reporting']
            as Map<String, dynamic>)['materialChangeSinceLastReport'],
        isFalse,
      );
    });

    test('a wake carries the instruction production appends for it', () {
      String text(String id) =>
          goalAgentEvalScenarios.singleWhere((s) => s.id == id).facts;
      expect(
        text('journal_new_checkins_reflected'),
        endsWith(goalAutomaticRefreshInstruction),
      );
      expect(
        text('journal_briefing_follows_commitment'),
        endsWith(goalDailyBriefingInstruction),
      );
      expect(text('journal_quiet_wake_stays_quiet'), endsWith('```'));
    });
  });

  group('spec invariants', () {
    test('report tool status enum is the GoalTrackStatus vocabulary', () {
      final reportTool = goalAgentTools.singleWhere(
        (t) => t.name == GoalAgentToolNames.updateGoalReport,
      );
      final properties =
          reportTool.parameters['properties'] as Map<String, dynamic>?;
      final status = properties?['status'] as Map<String, dynamic>?;
      expect(status, isNotNull);
      expect(
        status!['enum'],
        GoalTrackStatus.values.map((v) => v.name).toList(),
      );
    });

    test('tool names use the shared reply carrier or verb_goal_noun', () {
      for (final tool in goalAgentTools) {
        expect(
          tool.name == GoalAgentToolNames.replyToUser ||
              RegExp(r'^[a-z]+_goal_[a-z0-9_]+$').hasMatch(tool.name),
          isTrue,
          reason: tool.name,
        );
      }
    });

    test('system prompt stays lean', () {
      // The payload lesson: a bloated prompt gets skimmed. Budget grew with
      // the judgment tier (composite targeting, cooldown, roast bounds) and
      // again with the standing-report rule, the user-voice rule and the
      // memory step — still a hard ceiling, revisit any growth past it.
      expect(goalAgentSystemPrompt.length, lessThan(4300));
      expect(goalAgentSystemPrompt, contains('insufficientData'));
      expect(goalAgentSystemPrompt, contains('rerun_goal_ad'));
      expect(goalAgentSystemPrompt, contains('snooze_goal_ad'));
      expect(goalAgentSystemPrompt, contains('roast'));
      expect(goalAgentSystemPrompt, contains('Dismissal cooldown'));
      expect(goalAgentSystemPrompt, contains('not a general assistant'));
    });

    test('numberTerms accepts the groupings models actually emit', () {
      expect(
        numberTerms(10000),
        containsAll(['10000', '10,000', '10 000', '10k']),
      );
      expect(numberTerms(8000), contains('8k'));
      expect(numberTerms(500), ['500']);
    });
  });

  group('recall scenarios show what there is to recall', () {
    String facts(String id) =>
        goalAgentEvalScenarios.firstWhere((s) => s.id == id).facts;

    test('the history spans every entry a recall can return', () {
      final scenario = goalAgentEvalScenarios.firstWhere(
        (s) => s.id == 'journal_recall_older_entry',
      );
      final march = scenario.memoryHits.single.at;

      expect(march, DateTime(2026, 3, 14, 21));
      expect(scenario.facts, contains('"firstLocalDay": "2026-03-14"'));
      // The March words themselves stay out of the wake.
      expect(scenario.facts, isNot(contains('equinox')));
    });

    test('the months of notes not shown cover the digest that answers', () {
      final shown = facts('journal_recall_older_notes');

      expect(shown, contains('"observationDigestsNotShown"'));
      expect(shown, contains('"firstMonth": "2025-12"'));
      expect(shown, contains('"lastMonth": "2026-05"'));
      // Only recall holds the answer.
      expect(shown, isNot(contains('krill')));
    });
  });
}
