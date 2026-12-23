import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/logic/goal_briefing_language.dart';
import 'package:lotti/features/goals/logic/goal_charter.dart';
import 'package:lotti/features/goals/runtime/goal_wake_facts.dart';
import 'package:lotti/features/goals/workflow/goal_facts_renderer.dart';
import 'package:lotti/features/goals/workflow/goal_measurement_facts.dart';
import 'package:openai_dart/openai_dart.dart' show ChatMessage;

import '../../ai/benchmark/offline_request.dart';
import '../../ai/benchmark/request_prefix.dart';

void main() {
  const renderer = GoalFactsRenderer();
  final now = DateTime(2026, 8, 9, 12);
  final fixedClock = Clock.fixed(now);

  GoalSpecVersionEntity version({GoalCriterion? criteria}) =>
      AgentDomainEntity.goalSpecVersion(
        id: 'goal-1:spec-v1',
        agentId: 'goal-1',
        version: 1,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Steps',
        statement: 'Average 10,000 steps per day over a rolling week.',
        criteria:
            criteria ??
            const GoalCriterion.metric(
              criterionId: 'steps',
              dataType: 'cumulative_step_count',
              window: GoalWindow.rollingDays(count: 7),
              aggregation: GoalAggregation.dailySumThenAverage,
              target: 10000,
            ),
        createdAt: DateTime(2026),
        vectorClock: null,
      ) as GoalSpecVersionEntity;

  GoalWakeFacts facts({
    GoalTrackStatus status = GoalTrackStatus.offTrack,
    GoalTrackStatus? previous = GoalTrackStatus.atRisk,
    int? deficit,
    int? buffer,
    int? projectedDaysToTarget,
    bool onTrackByTrend = false,
    bool justStarted = false,
    num actual = 6400,
    Map<String, List<GoalCategoryTimeSession>> categoryTimeSessions = const {},
    DateTime? categoryTimeEvidenceStart,
    DateTime? categoryTimeEvidenceEnd,
    Map<String, List<GoalLabelTimeEntryEvidence>> labelTimeEntries = const {},
    DateTime? labelTimeEvidenceStart,
    DateTime? labelTimeEvidenceEnd,
  }) => GoalWakeFacts(
    trackStatus: status,
    previousStatus: previous,
    evaluation: GoalEvaluation(
      attainment: 0.64,
      satisfied: false,
      dataCoverage: 1,
      deficit: deficit,
      buffer: buffer,
      onTrackByTrend: onTrackByTrend,
      results: {
        'steps': GoalCriterionResult(
          criterionId: 'steps',
          actual: actual,
          target: 10000,
          ratio: 0.64,
          satisfied: false,
          sampleCount: 7,
          deficit: deficit,
          buffer: buffer,
          projectedDaysToTarget: projectedDaysToTarget,
        ),
      },
    ),
    shortTermAttainment: 0.5,
    justStarted: justStarted,
    categoryTimeSessionsByCategory: categoryTimeSessions,
    categoryTimeEvidenceStart: categoryTimeEvidenceStart,
    categoryTimeEvidenceEnd: categoryTimeEvidenceEnd,
    labelTimeEntriesByCriterion: labelTimeEntries,
    labelTimeEvidenceStart: labelTimeEvidenceStart,
    labelTimeEvidenceEnd: labelTimeEvidenceEnd,
  );

  GoalNudgeEntity nudge({
    required String id,
    required NudgeStatus status,
    List<NudgeRating> ratings = const [],
    DateTime? activatedAt,
    DateTime? dismissedAt,
    DateTime? staleAt,
    int activationCount = 1,
    List<NudgeSnooze> snoozeHistory = const [],
    List<NudgeDayDismissal> dismissalHistory = const [],
  }) => AgentDomainEntity.goalNudge(
    id: id,
    agentId: 'goal-1',
    status: status,
    brief: const NudgeBrief(
      headline: 'Your inner couch potato is winning.',
      tagline: 'Six days of quiet shoes.',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.pulse,
    ),
    briefDigest: 'digest-$id',
    createdAt: DateTime(2026, 8, 8),
    updatedAt: DateTime(2026, 8, 8),
    vectorClock: null,
    ratings: ratings,
    activatedAt: activatedAt,
    dismissedAt: dismissedAt,
    staleAt: staleAt,
    activationCount: activationCount,
    snoozeHistory: snoozeHistory,
    dismissalHistory: dismissalHistory,
  ) as GoalNudgeEntity;

  Map<String, dynamic> renderedJson({
    List<GoalNudgeEntity> nudges = const [],
    GoalWakeFacts? wakeFacts,
    List<GoalProgressEntity> priors = const [],
    GoalCriterion? criteria,
    DateTime? evaluationReference,
    List<GoalObservationFact> observations = const [],
    List<ObservationDigestFact> observationDigests = const [],
    List<String> observationDigestMonthsNotShown = const [],
    List<String> unansweredUserMessages = const [],
    List<Map<String, Object>> recentDialogue = const [],
    Map<String, String> criterionNames = const {},
    Map<String, Object?>? charter,
    List<Map<String, Object?>> userVoice = const [],
    Map<String, Object?>? userVoiceHistory,
    int newCheckIns = 0,
    GoalBriefingLanguage? language,
    Map<String, Object?>? habitDays,
    DateTime? targetDate,
  }) {
    final text = withClock(
      fixedClock,
      () => renderer.render(
        version: version(criteria: criteria).copyWith(targetDate: targetDate),
        facts: wakeFacts ?? facts(),
        priorRegisters: priors,
        nudges: nudges,
        evaluationReference: evaluationReference ?? now,
        observations: observations,
        observationDigests: observationDigests,
        observationDigestMonthsNotShown: observationDigestMonthsNotShown,
        unansweredUserMessages: unansweredUserMessages,
        recentDialogue: recentDialogue,
        criterionNames: criterionNames,
        charter: charter,
        userVoice: userVoice,
        userVoiceHistory: userVoiceHistory,
        newCheckInsSinceLastReport: newCheckIns,
        language: language,
        habitDays: habitDays,
      ),
    );
    expect(
      text,
      startsWith('FACTS (deterministic, authoritative'),
      reason: 'the labelled fence is part of the validated contract',
    );
    final fence = text.substring(
      text.indexOf('```json\n') + 8,
      text.lastIndexOf('\n```'),
    );
    return jsonDecode(fence) as Map<String, dynamic>;
  }

  test('names the language every word of prose is written in', () {
    expect(
      renderedJson(
        language: resolveGoalBriefingLanguage(chosen: null, journal: 'de'),
      )['language'],
      'de (German)',
    );
    expect(
      renderedJson(
        language: resolveGoalBriefingLanguage(chosen: 'fr', journal: 'de'),
      )['language'],
      'fr (French)',
    );
  });

  test("without a language FACTS still carry one: the user's own words, "
      'English when there are none', () {
    expect(renderedJson()['language'], goalUnsetLanguageFactsLine);
    expect(
      renderedJson(
        language: resolveGoalBriefingLanguage(chosen: null, journal: null),
      )['language'],
      goalUnsetLanguageFactsLine,
    );
  });

  test('the work section follows knowledge, and is left out when a wake '
      'has none (ADR 0194)', () {
    String render({Map<String, Object?>? work}) => withClock(
      Clock.fixed(now),
      () => renderer.render(
        version: version(),
        facts: facts(),
        priorRegisters: const [],
        nudges: const [],
        evaluationReference: now,
        knowledge: const {'route': 'North'},
        work: work,
      ),
    );

    final withWork = render(
      work: const {
        'nextStep': null,
        'openTaskCount': 0,
      },
    );
    expect(withWork, contains('"work": {'));
    // "No next step" is a fact the agent acts on, so the null is spelled out.
    expect(withWork, contains('"nextStep": null'));
    expect(
      withWork.indexOf('"knowledge"'),
      lessThan(withWork.indexOf('"work"')),
    );
    expect(render(), isNot(contains('"work"')));
  });

  test('the habit days follow the work section, and are left out when a '
      'wake has none (ADR 0201)', () {
    String render({Map<String, Object?>? habitDays}) => withClock(
      Clock.fixed(now),
      () => renderer.render(
        version: version(),
        facts: facts(),
        priorRegisters: const [],
        nudges: const [],
        evaluationReference: now,
        work: const {'nextStep': null, 'openTaskCount': 0},
        habitDays: habitDays,
      ),
    );

    final withDays = render(
      habitDays: const {
        'walk': {
          'title': 'Evening walk',
          'days': {'2027-03-04': 'open', '2027-03-03': 'done'},
        },
      },
    );
    final json = jsonDecode(
      withDays.substring(
        withDays.indexOf('```json\n') + 8,
        withDays.lastIndexOf('\n```'),
      ),
    ) as Map<String, dynamic>;
    expect(json['habitDays'], {
      'walk': {
        'title': 'Evening walk',
        // Newest first, as given: the order is the reader's to keep.
        'days': {'2027-03-04': 'open', '2027-03-03': 'done'},
      },
    });
    expect(
      (((json['habitDays'] as Map)['walk'] as Map)['days'] as Map).keys,
      ['2027-03-04', '2027-03-03'],
    );
    expect(
      withDays.indexOf('"work"'),
      lessThan(withDays.indexOf('"habitDays"')),
    );
    expect(render(), isNot(contains('"habitDays"')));
  });

  test('clock-only changes preserve the complete non-clock prefix', () {
    String renderAt(DateTime at) => withClock(
      Clock.fixed(at),
      () => renderer.render(
        version: version(),
        facts: facts(),
        priorRegisters: const [],
        nudges: const [],
        evaluationReference: now,
        charter: const {'text': 'Walk to the colony'},
        knowledge: const {'route': 'North'},
        userVoice: const [
          {'text': 'More walks'},
        ],
      ),
    );
    final first = renderAt(now);
    final later = now.add(const Duration(minutes: 1));
    final second = renderAt(later);
    final prefix = first.substring(0, first.indexOf('"generatedAt"'));
    expect(prefix, contains('More walks'));
    expect(second, startsWith(prefix));
    expect(second, contains(later.toUtc().toIso8601String()));
    expect(second, contains(later.toIso8601String()));
    // Counterfactual with identical facts, whitespace and adapter settings.
    String clockFirst(String text) {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}') + 1;
      final data =
          jsonDecode(text.substring(start, end)) as Map<String, dynamic>;
      final reordered = {
        'generatedAt': data.remove('generatedAt'),
        'localTime': data.remove('localTime'),
        ...data,
      };
      return text.replaceRange(
        start,
        end,
        const JsonEncoder.withIndent('  ').convert(reordered),
      );
    }

    RequestSnapshot capture(String text) =>
        OfflineRequest(messages: [ChatMessage.user(text)]).openAI();
    final actual = capture(second)
        .compare(capture(first), RequestPhase.opening);
    final early = capture(clockFirst(second))
        .compare(capture(clockFirst(first)), RequestPhase.opening);
    reportPrefix(PrefixScenario.goalClock, actual);
    reportPrefix(PrefixScenario.goalClockFirst, early);
    expect(actual.bytes, early.bytes);
    expect(actual.sharedBytes, greaterThan(early.sharedBytes!));
    expect(first, isNot(second));
  });

  test('renders the exact section vocabulary the evals validated', () {
    final json = renderedJson();
    expect(json.keys, {
      'generatedAt',
      'localTime',
      'language',
      'goal',
      'evaluation',
      'reporting',
      'ads',
      'personaTone',
      'unansweredUserMessages',
      'observations',
    });
    final localTime = json['localTime'] as Map<String, dynamic>;
    expect(localTime['iso8601'], isA<String>());
    expect(localTime['utcOffsetMinutes'], isA<int>());
    expect(localTime['timeZoneName'], isA<String>());
    final evaluation = json['evaluation'] as Map<String, dynamic>;
    expect(evaluation['referenceIsCurrentDay'], isTrue);
    expect(evaluation['todayGuidance'], {
      'healthLoggingCompleteCriterionIds': <String>[],
      'healthLoggingNeededCriterionIds': <String>[],
      'rollingHabitCriterionIdsBehind': <String>[],
    });
    expect(evaluation['trackStatus'], 'offTrack');
    expect(evaluation['attainment'], 0.64);
    expect(evaluation['trailing3DayAttainment'], 0.5);
    final reporting = json['reporting'] as Map<String, dynamic>;
    expect(reporting['materialChangeSinceLastReport'], isTrue);
    expect(reporting['lastReportStatus'], 'atRisk');
    final goal = json['goal'] as Map<String, dynamic>;
    expect(
      (goal['criteria'] as Map<String, dynamic>)['window'],
      'rolling 7 days',
    );
  });

  test('check-ins the report has not answered are a material change on their '
      'own, and say how many there are', () {
    // The status held, it is not the briefing: before, this wake was told
    // nothing had changed and to write nothing.
    final held = facts(
      status: GoalTrackStatus.onTrack,
      previous: GoalTrackStatus.onTrack,
    );
    final quiet =
        renderedJson(wakeFacts: held)['reporting'] as Map<String, dynamic>;
    expect(quiet['materialChangeSinceLastReport'], isFalse);
    expect(quiet.containsKey('newCheckInsSinceLastReport'), isFalse);

    final spoken =
        renderedJson(wakeFacts: held, newCheckIns: 2)['reporting']
            as Map<String, dynamic>;
    expect(spoken['materialChangeSinceLastReport'], isTrue);
    expect(spoken['newCheckInsSinceLastReport'], 2);
  });

  test('tells the coach that days before a new goal do not count against it, '
      'and says nothing once its first week is over', () {
    Object? firstWeek({required bool justStarted}) =>
        (renderedJson(wakeFacts: facts(justStarted: justStarted))['evaluation']
            as Map<String, dynamic>)['firstWeek'];

    expect(
      firstWeek(justStarted: true),
      'The goal is new: earlier days do not count against it.',
    );
    expect(firstWeek(justStarted: false), isNull);
  });

  test('marks a delayed evaluation reference as historical', () {
    final json = renderedJson(
      evaluationReference: DateTime(2026, 8, 8, 23, 59, 59),
    );
    final evaluation = json['evaluation'] as Map<String, dynamic>;
    expect(evaluation['referenceIsCurrentDay'], isFalse);
  });

  test('older observations ride beside the recent ones as month digests, '
      'and only when there are any', () {
    expect(renderedJson().containsKey('observationDigests'), isFalse);

    final json = renderedJson(
      observationDigests: const [
        (month: '2026-07', notes: 9, text: 'July: mornings were the problem.'),
        (month: '2026-06', notes: 4, text: 'June: started journaling.'),
      ],
    );

    expect(json['observationDigests'], [
      {
        'month': '2026-07',
        'notes': 9,
        'text': 'July: mornings were the problem.',
      },
      {'month': '2026-06', 'notes': 4, 'text': 'June: started journaling.'},
    ]);
    expect(json.containsKey('observationDigestsNotShown'), isFalse);
  });

  test('months whose digest did not fit are indexed by count and span', () {
    final json = renderedJson(
      observationDigestMonthsNotShown: const ['2026-04', '2026-01', '2025-09'],
    );

    expect(json['observationDigestsNotShown'], {
      'months': 3,
      'firstMonth': '2025-09',
      'lastMonth': '2026-04',
    });
    expect(json.containsKey('observationDigests'), isFalse);
  });

  test('renders dated observations and real pending dialogue context', () {
    final recordedAt = DateTime(2026, 8, 7, 9, 30);
    final json = renderedJson(
      observations: [
        (
          recordedAt: recordedAt,
          text: 'Knee pain limits steep routes.',
          critical: true,
        ),
        (
          recordedAt: null,
          text: 'Legacy note without a timestamp.',
          critical: false,
        ),
      ],
      unansweredUserMessages: const ['What did you mean by easier?'],
      recentDialogue: const [
        {'role': 'assistant', 'text': 'Which route feels realistic?'},
      ],
    );

    expect(json['unansweredUserMessages'], ['What did you mean by easier?']);
    expect(json['recentDialogue'], [
      {'role': 'assistant', 'text': 'Which route feels realistic?'},
    ]);
    expect(json['observations'], [
      {
        'recordedAt': recordedAt.toIso8601String(),
        'text': 'Knee pain limits steep routes.',
        'critical': true,
      },
      {'text': 'Legacy note without a timestamp.'},
    ]);
    expect(
      (json['personaTone'] as Map<String, dynamic>).containsKey(
        'userPreference',
      ),
      isFalse,
      reason: 'production must not claim a preference field it cannot derive',
    );
  });

  test('rolling-window recovery facts reach the authoritative block so the '
      'agent can restate them without recomputing', () {
    final json = renderedJson(
      wakeFacts: facts(deficit: 2, buffer: 1),
      habitDays: const {},
    );
    final evaluation = json['evaluation'] as Map<String, dynamic>;
    // Root-level, and per-criterion.
    expect(evaluation['daysToRecover'], 2);
    expect(evaluation['bufferDays'], 1);
    final steps = (evaluation['criterionResults'] as List).single;
    expect((steps as Map<String, dynamic>)['daysToRecover'], 2);
    expect(steps['bufferDays'], 1);
  });

  test('no combined percentage is given to quote: a result has its actual '
      'and target, and readings have a section of their own', () {
    Map<String, dynamic> evaluationOf(GoalCriterion? criteria) =>
        renderedJson(criteria: criteria)['evaluation'] as Map<String, dynamic>;

    final steps = evaluationOf(null);
    expect(
      (steps['criterionResults'] as List).single,
      isNot(contains('ratio')),
    );
    expect(steps, isNot(contains('measurements')));

    final readings =
        evaluationOf(
              const GoalCriterion.allOf(
                criterionId: 'root',
                criteria: [
                  GoalCriterion.habit(
                    criterionId: 'walk',
                    habitId: 'walk',
                    window: GoalWindow.rollingDays(count: 7),
                    targetCount: 3,
                  ),
                  // Answers to the one result the facts fixture carries.
                  GoalCriterion.metric(
                    criterionId: 'steps',
                    dataType: GoalHealthDataTypes.weight,
                    window: GoalWindow.rollingDays(count: 7),
                    aggregation: GoalAggregation.dailySumThenAverage,
                    target: 90,
                    direction: GoalDirection.atMost,
                  ),
                ],
              ),
            )['measurements']
            as Map<String, dynamic>;
    expect(
      (readings['readings'] as List).single,
      containsPair(
        'verdict',
        'offTarget',
      ),
    );
  });

  test('the policy for readings follows the target date', () {
    const criteria = GoalCriterion.allOf(
      criterionId: 'root',
      criteria: [
        GoalCriterion.habit(
          criterionId: 'walk',
          habitId: 'walk',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 3,
        ),
        GoalCriterion.metric(
          criterionId: 'weight',
          dataType: GoalHealthDataTypes.weight,
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 88,
          direction: GoalDirection.atMost,
        ),
      ],
    );
    String policy(DateTime targetDate) {
      final json = renderedJson(criteria: criteria, targetDate: targetDate);
      final evaluation = json['evaluation'] as Map<String, dynamic>;
      return (evaluation['measurements'] as Map<String, dynamic>)['policy']
          as String;
    }

    expect(policy(now), goalMeasurementPolicy);
    expect(
      policy(now.subtract(const Duration(days: 1))),
      goalMeasurementFinalPolicy,
    );
  });

  test('while the habits cannot be read, no days to recover are given', () {
    final evaluation =
        renderedJson(
              wakeFacts: facts(deficit: 2),
            )['evaluation']
            as Map<String, dynamic>;

    expect(evaluation.containsKey('daysToRecover'), isFalse);
    expect(
      ((evaluation['criterionResults'] as List).single as Map<String, dynamic>)
          .containsKey('daysToRecover'),
      isFalse,
    );
  });

  test('a medicine has no days to recover, and neither has its goal', () {
    for (final isMedicine in [true, false]) {
      final evaluation =
          renderedJson(
                wakeFacts: facts(deficit: 2),
                habitDays: {
                  'steps': {
                    'title': 'Evening tablet',
                    if (isMedicine) 'medicine': 'As prescribed.',
                    'days': const <String, String>{},
                  },
                },
              )['evaluation']
              as Map<String, dynamic>;
      final result = (evaluation['criterionResults'] as List).single;

      expect(evaluation.containsKey('daysToRecover'), !isMedicine);
      expect(
        (result as Map<String, dynamic>).containsKey('daysToRecover'),
        !isMedicine,
      );
    }
  });

  test('the criterion actual is quantized with the card display rule', () {
    // The card headline shows 7,700 for this mean; the agent quotes the
    // FACTS actual, so an unrounded 7684.428571 here put a number on the
    // banner the card directly above it did not show.
    final rounded = renderedJson(wakeFacts: facts(actual: 7684.428571));
    final roundedResult =
        ((rounded['evaluation'] as Map<String, dynamic>)['criterionResults']
                as List)
            .single;
    expect((roundedResult as Map<String, dynamic>)['actual'], 7700);

    // The against-guard survives the shared path: a value one coarse step
    // from its target must not round onto the target.
    final near = renderedJson(wakeFacts: facts(actual: 9950));
    final nearResult =
        ((near['evaluation'] as Map<String, dynamic>)['criterionResults']
                as List)
            .single;
    expect((nearResult as Map<String, dynamic>)['actual'], 9950);
  });

  test('health trend projections reach the authoritative facts block', () {
    final json = renderedJson(
      wakeFacts: facts(projectedDaysToTarget: 12, onTrackByTrend: true),
    );
    final evaluation = json['evaluation'] as Map<String, dynamic>;
    expect(evaluation['onTrackByTrend'], isTrue);
    final result = (evaluation['criterionResults'] as List).single;
    expect(
      (result as Map<String, dynamic>)['projectedDaysToTarget'],
      12,
    );
  });

  test('health criteria expose every ordered observation and latest-day '
      'status alongside the rolling aggregate', () {
    const criteria = GoalCriterion.allOf(
      criterionId: 'blood-pressure-and-weight',
      criteria: [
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
    GoalCriterionResult result({
      required String id,
      required num actual,
      required num target,
      required int sampleCount,
    }) => GoalCriterionResult(
      criterionId: id,
      actual: actual,
      target: target,
      ratio: target / actual,
      satisfied: false,
      sampleCount: sampleCount,
    );
    final json = renderedJson(
      criteria: criteria,
      wakeFacts: GoalWakeFacts(
        trackStatus: GoalTrackStatus.insufficientData,
        evaluation: GoalEvaluation(
          attainment: 0.94,
          satisfied: false,
          dataCoverage: 2 / 7,
          results: {
            'health-blood-pressure-systolic': result(
              id: 'health-blood-pressure-systolic',
              actual: 127,
              target: 125,
              sampleCount: 2,
            ),
            'health-blood-pressure-diastolic': result(
              id: 'health-blood-pressure-diastolic',
              actual: 89,
              target: 85,
              sampleCount: 2,
            ),
            'health-weight': result(
              id: 'health-weight',
              actual: 95,
              target: 88,
              sampleCount: 3,
            ),
          },
        ),
        quantitativeObservationsByType: {
          GoalHealthDataTypes.bloodPressureSystolic: [
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 9, 11),
              value: 125,
            ),
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 2, 21, 48),
              value: 140,
            ),
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 8, 21, 48),
              value: 129,
            ),
          ],
          GoalHealthDataTypes.bloodPressureDiastolic: [
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 8, 21, 48),
              value: 94,
            ),
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 9, 11),
              value: 84,
            ),
          ],
          GoalHealthDataTypes.weight: [
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 7, 8),
              value: 96,
            ),
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 8, 8),
              value: 95,
            ),
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 9, 8),
              value: 94,
            ),
          ],
        },
      ),
    );
    final evaluation = json['evaluation'] as Map<String, dynamic>;
    expect(evaluation['todayGuidance'], {
      'healthLoggingCompleteCriterionIds': [
        'health-blood-pressure-diastolic',
        'health-blood-pressure-systolic',
      ],
      'healthLoggingNeededCriterionIds': <String>[],
      'rollingHabitCriterionIdsBehind': <String>[],
    });
    final results = (evaluation['criterionResults'] as List)
        .cast<Map<String, dynamic>>();
    Map<String, dynamic> healthSeries(String criterionId) =>
        results.singleWhere(
              (entry) => entry['criterionId'] == criterionId,
            )['healthSeries']
            as Map<String, dynamic>;

    final systolic = healthSeries('health-blood-pressure-systolic');
    expect(systolic['observationCount'], 2);
    expect(systolic['observationsOmitted'], 0);
    expect(systolic['observations'], [
      {'recordedAt': '2026-08-08T21:48:00.000', 'value': 129},
      {'recordedAt': '2026-08-09T11:00:00.000', 'value': 125},
    ]);
    expect(systolic['latest'], {
      'recordedAt': '2026-08-09T11:00:00.000',
      'value': 125,
      'onTarget': true,
      'isToday': true,
      'todayStatus': 'completeOnTarget',
    });
    expect(systolic['latestChange'], {
      'fromValue': 129,
      'toValue': 125,
      'direction': 'towardTarget',
    });
    expect(
      (healthSeries('health-blood-pressure-diastolic')['latest']
          as Map<String, dynamic>)['onTarget'],
      isTrue,
    );
    expect(
      (healthSeries('health-weight')['observations'] as List)
          .map((entry) => (entry as Map<String, dynamic>)['value'])
          .toList(),
      [96, 95, 94],
    );
    expect(
      (healthSeries('health-weight')['latest']
          as Map<String, dynamic>)['todayStatus'],
      'measuredOffTarget',
    );
    expect(healthSeries('health-weight')['latestChange'], {
      'fromValue': 95,
      'toValue': 94,
      'direction': 'towardTarget',
    });
  });

  test(
    'today guidance keeps unmeasured health and rolling habits actionable',
    () {
      const criteria = GoalCriterion.allOf(
        criterionId: 'health-routine',
        criteria: [
          GoalCriterion.metric(
            criterionId: 'health-weight',
            dataType: GoalHealthDataTypes.weight,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: 88,
            direction: GoalDirection.atMost,
          ),
          GoalCriterion.habit(
            criterionId: 'habit-bp-meds',
            habitId: 'habit-bp-meds',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 7,
          ),
        ],
      );
      final json = renderedJson(
        criteria: criteria,
        evaluationReference: DateTime(2026, 8, 9, 12),
        wakeFacts: GoalWakeFacts(
          trackStatus: GoalTrackStatus.insufficientData,
          evaluation: const GoalEvaluation(
            attainment: 0.9,
            satisfied: false,
            dataCoverage: 1 / 7,
            results: {
              'health-weight': GoalCriterionResult(
                criterionId: 'health-weight',
                actual: 95,
                target: 88,
                ratio: 88 / 95,
                satisfied: false,
                sampleCount: 1,
              ),
              'habit-bp-meds': GoalCriterionResult(
                criterionId: 'habit-bp-meds',
                actual: 6,
                target: 7,
                ratio: 6 / 7,
                satisfied: false,
                sampleCount: 6,
                deficit: 7,
              ),
            },
          ),
          quantitativeObservationsByType: {
            GoalHealthDataTypes.weight: [
              GoalMetricObservation(
                recordedAt: DateTime(2026, 8, 8, 8),
                value: 95,
              ),
            ],
          },
        ),
      );
      final evaluation = json['evaluation'] as Map<String, dynamic>;
      expect(evaluation['todayGuidance'], {
        'healthLoggingCompleteCriterionIds': <String>[],
        'healthLoggingNeededCriterionIds': ['health-weight'],
        'rollingHabitCriterionIdsBehind': ['habit-bp-meds'],
      });
      final result = (evaluation['criterionResults'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .singleWhere((entry) => entry['criterionId'] == 'health-weight');
      final latest =
          (result['healthSeries'] as Map<String, dynamic>)['latest']
              as Map<String, dynamic>;
      expect(latest['todayStatus'], 'notMeasuredToday');
    },
  );

  test(
    'latest health change respects authored direction and flat readings',
    () {
      const criteria = GoalCriterion.allOf(
        criterionId: 'direction-checks',
        criteria: [
          GoalCriterion.metric(
            criterionId: 'weight-at-most',
            dataType: GoalHealthDataTypes.weight,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.max,
            target: 88,
            direction: GoalDirection.atMost,
          ),
          GoalCriterion.metric(
            criterionId: 'weight-at-least',
            dataType: GoalHealthDataTypes.weight,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.max,
            target: 95,
          ),
          GoalCriterion.metric(
            criterionId: 'flat-systolic',
            dataType: GoalHealthDataTypes.bloodPressureSystolic,
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.max,
            target: 125,
            direction: GoalDirection.atMost,
          ),
        ],
      );
      GoalCriterionResult result(String id, num actual, num target) =>
          GoalCriterionResult(
            criterionId: id,
            actual: actual,
            target: target,
            ratio: 0.9,
            satisfied: false,
            sampleCount: 2,
          );
      final json = renderedJson(
        criteria: criteria,
        wakeFacts: GoalWakeFacts(
          trackStatus: GoalTrackStatus.atRisk,
          evaluation: GoalEvaluation(
            attainment: 0.9,
            satisfied: false,
            dataCoverage: 1,
            results: {
              'weight-at-most': result('weight-at-most', 91, 88),
              'weight-at-least': result('weight-at-least', 91, 95),
              'flat-systolic': result('flat-systolic', 130, 125),
            },
          ),
          quantitativeObservationsByType: {
            GoalHealthDataTypes.weight: [
              GoalMetricObservation(
                recordedAt: DateTime(2026, 8, 8),
                value: 90,
              ),
              GoalMetricObservation(
                recordedAt: DateTime(2026, 8, 9),
                value: 91,
              ),
            ],
            GoalHealthDataTypes.bloodPressureSystolic: [
              GoalMetricObservation(
                recordedAt: DateTime(2026, 8, 8),
                value: 130,
              ),
              GoalMetricObservation(
                recordedAt: DateTime(2026, 8, 9),
                value: 130,
              ),
            ],
          },
        ),
      );
      final results =
          ((json['evaluation'] as Map<String, dynamic>)['criterionResults']
                  as List<dynamic>)
              .cast<Map<String, dynamic>>();
      String direction(String id) =>
          (((results.singleWhere(
                        (entry) => entry['criterionId'] == id,
                      )['healthSeries']
                      as Map<String, dynamic>)['latestChange']
                  as Map<String, dynamic>)['direction'])
              as String;
      expect(direction('weight-at-most'), 'awayFromTarget');
      expect(direction('weight-at-least'), 'towardTarget');
      expect(direction('flat-systolic'), 'flat');
    },
  );

  test('current report actions expose only unmeasured health criteria', () {
    const criteria = GoalCriterion.allOf(
      criterionId: 'health-routine',
      criteria: [
        GoalCriterion.metric(
          criterionId: 'health-weight',
          dataType: GoalHealthDataTypes.weight,
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 88,
          direction: GoalDirection.atMost,
        ),
        GoalCriterion.habit(
          criterionId: 'habit-bp-meds',
          habitId: 'habit-bp-meds',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 7,
        ),
      ],
    );
    final wakeFacts = GoalWakeFacts(
      trackStatus: GoalTrackStatus.insufficientData,
      evaluation: const GoalEvaluation(
        attainment: 0.9,
        satisfied: false,
        dataCoverage: 1 / 7,
        results: {
          'health-weight': GoalCriterionResult(
            criterionId: 'health-weight',
            actual: 95,
            target: 88,
            ratio: 88 / 95,
            satisfied: false,
            sampleCount: 1,
          ),
          'habit-bp-meds': GoalCriterionResult(
            criterionId: 'habit-bp-meds',
            actual: 6,
            target: 7,
            ratio: 6 / 7,
            satisfied: false,
            sampleCount: 6,
          ),
        },
      ),
      quantitativeObservationsByType: {
        GoalHealthDataTypes.weight: [
          GoalMetricObservation(
            recordedAt: DateTime(2026, 8, 8, 8),
            value: 95,
          ),
        ],
      },
    );

    expect(
      renderer.healthLoggingNeededCriterionIds(
        criteria: criteria,
        facts: wakeFacts,
        evaluationReference: DateTime(2026, 8, 9, 12),
      ),
      {'health-weight'},
    );
  });

  test('health evidence keeps the newest bounded sample and omitted count', () {
    const criteria = GoalCriterion.metric(
      criterionId: 'health-weight',
      dataType: GoalHealthDataTypes.weight,
      window: GoalWindow.rollingDays(count: 3650),
      aggregation: GoalAggregation.dailySumThenAverage,
      target: 88,
      direction: GoalDirection.atMost,
    );
    final observations = [
      for (
        var index = 0;
        index < goalHealthObservationEvidenceLimit + 2;
        index++
      )
        GoalMetricObservation(
          recordedAt: DateTime(2026).add(Duration(hours: index)),
          value: 100 - index / 10,
        ),
    ];
    final json = renderedJson(
      criteria: criteria,
      evaluationReference: DateTime(2026, 8, 9, 12),
      wakeFacts: GoalWakeFacts(
        trackStatus: GoalTrackStatus.atRisk,
        evaluation: const GoalEvaluation(
          attainment: 0.9,
          satisfied: false,
          dataCoverage: 1,
          results: {
            'health-weight': GoalCriterionResult(
              criterionId: 'health-weight',
              actual: 90,
              target: 88,
              ratio: 0.9,
              satisfied: false,
              sampleCount: 102,
            ),
          },
        ),
        quantitativeObservationsByType: {
          GoalHealthDataTypes.weight: observations,
        },
      ),
    );
    final evaluation = json['evaluation'] as Map<String, dynamic>;
    final result =
        (evaluation['criterionResults'] as List<dynamic>).single
            as Map<String, dynamic>;
    final series = result['healthSeries'] as Map<String, dynamic>;
    final emitted = series['observations'] as List<dynamic>;

    expect(series['observationCount'], goalHealthObservationEvidenceLimit + 2);
    expect(series['observationsOmitted'], 2);
    expect(emitted, hasLength(goalHealthObservationEvidenceLimit));
    expect(
      (emitted.first as Map<String, dynamic>)['recordedAt'],
      observations[2].recordedAt.toIso8601String(),
    );
    expect(
      (series['latest'] as Map<String, dynamic>)['recordedAt'],
      observations.last.recordedAt.toIso8601String(),
    );
  });

  test('nested non-health criteria remain aggregate-only', () {
    const criteria = GoalCriterion.anyOf(
      criterionId: 'any-routine',
      criteria: [
        GoalCriterion.atLeastCount(
          criterionId: 'two-of-three',
          successes: 2,
          criteria: [
            GoalCriterion.habit(
              criterionId: 'gym',
              habitId: 'gym-habit',
              window: GoalWindow.rollingDays(count: 7),
              targetCount: 3,
            ),
            GoalCriterion.measurable(
              criterionId: 'water',
              dataTypeId: 'water-id',
              window: GoalWindow.day(),
              aggregation: GoalAggregation.sum,
              target: 2000,
            ),
            GoalCriterion.categoryTime(
              criterionId: 'coding',
              categoryId: 'coding-category',
              window: GoalWindow.rollingDays(count: 7),
              aggregation: GoalAggregation.sum,
              targetHours: 4,
            ),
          ],
        ),
      ],
    );
    final json = renderedJson(
      criteria: criteria,
      wakeFacts: const GoalWakeFacts(
        trackStatus: GoalTrackStatus.atRisk,
        evaluation: GoalEvaluation(
          attainment: 1 / 3,
          satisfied: false,
          dataCoverage: 1,
          results: {
            'gym': GoalCriterionResult(
              criterionId: 'gym',
              actual: 1,
              target: 3,
              ratio: 1 / 3,
              satisfied: false,
              sampleCount: 7,
            ),
          },
        ),
      ),
    );

    final evaluation = json['evaluation'] as Map<String, dynamic>;
    final result =
        (evaluation['criterionResults'] as List<dynamic>).single
            as Map<String, dynamic>;
    expect(result, isNot(contains('healthSeries')));
  });

  test('active ads carry freshness; a stale-marked ad is exposed as such', () {
    final recordedOutcome = NudgeRating(
      activation: 1,
      ratedAt: now.subtract(const Duration(hours: 1)),
      rating: 4,
    );
    final json = renderedJson(
      nudges: [
        nudge(
          id: 'ad-fresh',
          status: NudgeStatus.active,
          activatedAt: now.subtract(const Duration(hours: 6)),
          staleAt: now.add(const Duration(hours: 66)),
          ratings: [recordedOutcome],
        ),
        nudge(
          id: 'ad-stale',
          status: NudgeStatus.active,
          activatedAt: now.subtract(const Duration(hours: 80)),
          staleAt: now.subtract(const Duration(hours: 8)),
        ),
      ],
    );
    final ads = json['ads'] as Map<String, dynamic>;
    final active = (ads['active'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(active, hasLength(2));
    final fresh = active.singleWhere((a) => a['adId'] == 'ad-fresh');
    expect(fresh['fresh'], isTrue);
    expect(fresh['markedStale'], isFalse);
    expect(fresh['outcomeRecorded'], isTrue);
    final stale = active.singleWhere((a) => a['adId'] == 'ad-stale');
    expect(stale['fresh'], isFalse);
    expect(stale['markedStale'], isTrue);
    expect(stale['outcomeRecorded'], isFalse);
  });

  test('only retired ads with mean rating >= 4 are offered for re-run, '
      'best first; skips never count', () {
    NudgeRating rating(
      int activation,
      int? value, {
      bool skipped = false,
    }) => NudgeRating(
      activation: activation,
      ratedAt: DateTime(2026, 8, activation),
      rating: value,
      skipped: skipped,
    );
    final json = renderedJson(
      nudges: [
        nudge(
          id: 'ad-great',
          status: NudgeStatus.retired,
          ratings: [rating(1, 5), rating(2, null, skipped: true), rating(3, 4)],
          activationCount: 3,
        ),
        nudge(
          id: 'ad-good',
          status: NudgeStatus.retired,
          ratings: [rating(1, 4)],
        ),
        nudge(
          id: 'ad-meh',
          status: NudgeStatus.retired,
          ratings: [rating(1, 2)],
        ),
        nudge(id: 'ad-unrated', status: NudgeStatus.retired),
        nudge(
          id: 'ad-active-top',
          status: NudgeStatus.active,
          ratings: [rating(1, 5)],
        ),
      ],
    );
    final reusable =
        ((json['ads'] as Map<String, dynamic>)['reusableTopRated']
                as List<dynamic>)
            .cast<Map<String, dynamic>>();
    expect(
      [for (final ad in reusable) ad['adId']],
      ['ad-great', 'ad-good'],
    );
    expect(reusable.first['meanRating'], 4.5);
    expect(reusable.first['timesRun'], 3);
  });

  test('snooze behavior gives the model durable local timing patterns', () {
    NudgeSnooze event(
      String id, {
      required int startHourUtc,
      required int durationHours,
      int returnUtcOffsetMinutes = 120,
    }) => NudgeSnooze(
      id: id,
      activation: 1,
      snoozedAt: DateTime.utc(2026, 8, 10, startHourUtc),
      snoozedUntil: DateTime.utc(
        2026,
        8,
        10,
        startHourUtc + durationHours,
      ),
      duration: nudgeBannerSnoozeDurationFor(
        Duration(hours: durationHours),
      ),
      durationMinutes: durationHours * 60,
      utcOffsetMinutes: 120,
      returnUtcOffsetMinutes: returnUtcOffsetMinutes,
    );
    final json = renderedJson(
      nudges: [
        nudge(
          id: 'ad-history',
          status: NudgeStatus.retired,
          snoozeHistory: [
            event(
              's1',
              startHourUtc: 8,
              durationHours: 3,
              returnUtcOffsetMinutes: 180,
            ),
            event('s2', startHourUtc: 9, durationHours: 1),
            event('s3', startHourUtc: 12, durationHours: 3),
          ],
        ),
      ],
    );

    final behavior =
        (json['ads'] as Map<String, dynamic>)['snoozeBehavior']
            as Map<String, dynamic>;
    expect(behavior['totalCount'], 3);
    expect(behavior['countByDurationMinutes'], {'60': 1, '180': 2});
    final startHours = behavior['countByStartLocalHour'] as List<dynamic>;
    expect(startHours[10], 1);
    expect(startHours[11], 1);
    expect(startHours[14], 1);
    final returnHours =
        behavior['countByRequestedReturnLocalHour'] as List<dynamic>;
    expect(returnHours[12], 1);
    expect(returnHours[14], 1);
    expect(returnHours[17], 1);
    final recent = (behavior['recent'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(recent.last['requestedReturnLocal'], '2026-08-10T17:00:00');
  });

  test('dismissal behavior gives the model durable local timing patterns', () {
    NudgeDayDismissal event(
      String id, {
      required int day,
      required int hourUtc,
      required int quietHours,
    }) => NudgeDayDismissal(
      id: id,
      activation: 1,
      dismissedAt: DateTime.utc(2026, 8, day, hourUtc),
      dismissedUntil: DateTime.utc(2026, 8, day, hourUtc + quietHours),
      utcOffsetMinutes: 120,
    );
    final json = renderedJson(
      nudges: [
        nudge(
          id: 'ad-dismissal-history',
          status: NudgeStatus.retired,
          dismissalHistory: [
            event('d1', day: 10, hourUtc: 18, quietHours: 4),
            event('d2', day: 11, hourUtc: 19, quietHours: 3),
          ],
        ),
      ],
    );

    final behavior =
        (json['ads'] as Map<String, dynamic>)['dismissalBehavior']
            as Map<String, dynamic>;
    expect(behavior['totalCount'], 2);
    final startHours = behavior['countByStartLocalHour'] as List<dynamic>;
    expect(startHours[20], 1);
    expect(startHours[21], 1);
    final weekdays = behavior['countByStartLocalWeekday'] as List<dynamic>;
    expect(weekdays[DateTime.monday - DateTime.monday], 1);
    expect(weekdays[DateTime.tuesday - DateTime.monday], 1);
    final recent = (behavior['recent'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(recent.last['dismissedAtLocal'], '2026-08-11T21:00:00');
    expect(recent.last['quietMinutes'], 180);
  });

  test('a dismissal quiets the rest of ITS calendar day; yesterday does '
      'not carry over', () {
    bool cooldown(DateTime dismissedAt) =>
        ((renderedJson(
                      nudges: [
                        nudge(
                          id: 'ad-x',
                          status: NudgeStatus.dismissed,
                          dismissedAt: dismissedAt,
                        ),
                      ],
                    )['ads'] ??
                    <String, dynamic>{})
                as Map<String, dynamic>)['dismissalCooldownActive']
            as bool;
    // Same local day (test clock is 2026-08-09 12:00): quiet.
    expect(cooldown(DateTime(2026, 8, 9, 8)), isTrue);
    expect(cooldown(DateTime(2026, 8, 9, 23, 30)), isTrue);
    // Late last night — a rolling 24h would still be quiet; a new day
    // must not be.
    expect(cooldown(DateTime(2026, 8, 8, 23)), isFalse);
  });

  test('trend worsening needs three strictly declining points', () {
    expect(renderer.trendWorsening(0.5, [0.6, 0.7]), isTrue);
    expect(renderer.trendWorsening(0.5, [0.6]), isFalse);
    expect(renderer.trendWorsening(0.7, [0.6, 0.7]), isFalse);
    expect(renderer.trendWorsening(0.5, [0.5, 0.7]), isFalse);
  });

  test('an untitled habit or measurable criterion is titled after its entity '
      'from the names map; a title of its own wins; the ids stay out', () {
    const habitId = '71ca84b0-1f1e-4f5d-9c2e-6b4a1d0c9e01';
    const dataTypeId = '0d2f9b6a-3c4e-4a1b-8e7d-5f6a7b8c9d0e';
    const names = {habitId: 'Measure blood pressure', dataTypeId: 'Water'};
    const tree = GoalCriterion.allOf(
      criterionId: 'all',
      criteria: [
        GoalCriterion.habit(
          criterionId: 'bp',
          habitId: habitId,
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 5,
        ),
        GoalCriterion.measurable(
          criterionId: 'water',
          dataTypeId: dataTypeId,
          window: GoalWindow.day(),
          aggregation: GoalAggregation.sum,
          target: 2000,
        ),
        GoalCriterion.habit(
          criterionId: 'bp-titled',
          habitId: habitId,
          title: 'BP check',
          window: GoalWindow.day(),
          targetCount: 1,
        ),
      ],
    );

    final children = (criterionJson(tree, names: names)['allOf']! as List)
        .cast<Map<String, dynamic>>();
    expect(children[0]['title'], 'Measure blood pressure');
    expect(children[1]['title'], 'Water');
    expect(children[2]['title'], 'BP check', reason: 'own title outranks');
    expect(criterionJson(tree).toString(), isNot(contains(habitId)));
    expect(criterionJson(tree).toString(), isNot(contains(dataTypeId)));
    // Without a map an untitled criterion stays untitled, never id-named.
    final bare = (criterionJson(tree)['allOf']! as List)
        .cast<Map<String, dynamic>>();
    expect(bare[0].containsKey('title'), isFalse);

    // And the same through render, which is what the wake calls.
    final json = renderedJson(criteria: tree, criterionNames: names);
    final rendered =
        ((json['goal'] as Map)['criteria'] as Map)['allOf'] as List;
    expect((rendered[0] as Map)['title'], 'Measure blood pressure');
  });

  test('criterionJson renders every composite variant', () {
    const composite = GoalCriterion.atLeastCount(
      criterionId: 'two-of-three',
      successes: 2,
      criteria: [
        GoalCriterion.habit(
          criterionId: 'gym',
          habitId: 'gym-habit',
          window: GoalWindow.calendarWeek(),
          targetCount: 3,
        ),
        GoalCriterion.measurable(
          criterionId: 'water',
          dataTypeId: 'water-id',
          window: GoalWindow.day(),
          aggregation: GoalAggregation.sum,
          target: 2000,
        ),
        GoalCriterion.anyOf(
          criterionId: 'either',
          criteria: [
            GoalCriterion.allOf(criterionId: 'both', criteria: []),
          ],
        ),
      ],
    );
    final json = criterionJson(composite);
    expect(json['atLeast'], 2);
    expect(
      criterionJson(
        const GoalCriterion.metric(
          criterionId: 'monthly',
          dataType: 'x',
          window: GoalWindow.calendarMonth(),
          aggregation: GoalAggregation.sum,
          target: 1,
        ),
      )['window'],
      'calendar month',
    );
    final children = (json['of']! as List<dynamic>)
        .cast<Map<String, dynamic>>();
    // Neither the habit id nor the measurable's data-type id reaches the
    // model: both are UUIDs in production, and a model handed one writes it
    // into prose ("Close the gap on habit 71ca84b0"). `criterionId` is the
    // handle every tool call references, and `title` is what names the thing.
    expect(children[0]['habit'], isNull);
    expect(children[0]['criterionId'], 'gym');
    expect(children[0]['window'], 'calendar week (Mon-Sun)');
    expect(children[1]['measurable'], isNull);
    expect(children[1]['criterionId'], 'water');
    expect(children[1]['window'], 'day');
    expect(
      ((children[2]['anyOf'] as List<dynamic>).single
          as Map<String, dynamic>)['allOf'],
      isEmpty,
    );
  });

  test(
    'criterionJson labels tracked category time and its local daily band',
    () {
      final json = criterionJson(
        const GoalCriterion.categoryTime(
          criterionId: 'late-coding',
          categoryId: 'vibe-coding',
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.sum,
          targetHours: 0,
          title: 'Late-night coding',
          dailyTimeRange: GoalDailyTimeRange(
            startMinute: 21 * 60 + 30,
            endMinute: 7 * 60,
          ),
        ),
      );

      expect(json['categoryTime'], 'vibe-coding');
      expect(json['title'], 'Late-night coding');
      expect(json['targetHours'], 0);
      expect(json['direction'], 'atMost');
      expect(json['evidence'], 'tracked Lotti time entries only');
      expect(json['dailyTimeRange'], {
        'startMinute': 21 * 60 + 30,
        'endMinute': 7 * 60,
      });
    },
  );

  test('label-time facts expose semantic markdown with counted duration', () {
    final json = renderedJson(
      criteria: const GoalCriterion.labelTime(
        criterionId: 'daily-content',
        labelId: 'content',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetHours: 1,
      ),
      wakeFacts: facts(
        labelTimeEntries: {
          'daily-content': [
            GoalLabelTimeEntryEvidence(
              entryId: 'entry-1',
              labelId: 'content',
              categoryId: 'work',
              dateFrom: DateTime(2026, 8, 9, 9),
              dateTo: DateTime(2026, 8, 9, 9, 45),
              markdown: 'Outlined **three** sections and revised the intro.',
            ),
          ],
        },
        labelTimeEvidenceStart: DateTime(2026, 8, 9),
        labelTimeEvidenceEnd: DateTime(2026, 8, 10),
      ),
    );

    final goal = json['goal'] as Map<String, dynamic>;
    expect((goal['criteria'] as Map<String, dynamic>)['labelTime'], 'content');
    final signals = json['signals'] as Map<String, dynamic>;
    final entry =
        (signals['labelTimeEntries'] as List).single as Map<String, dynamic>;
    expect(entry['criterionId'], 'daily-content');
    expect(entry['categoryId'], 'work');
    expect(entry['countedMinutes'], 45);
    expect(
      entry['markdown'],
      'Outlined **three** sections and revised the intro.',
    );
  });

  test('criterionJson exposes label-time category and daily band', () {
    final json = criterionJson(
      const GoalCriterion.labelTime(
        criterionId: 'late-content',
        labelId: 'content',
        categoryId: 'work',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetHours: 1,
        dailyTimeRange: GoalDailyTimeRange(
          startMinute: 20 * 60,
          endMinute: 23 * 60,
        ),
      ),
    );

    expect(json['categoryId'], 'work');
    expect(json['dailyTimeRange'], {
      'startMinute': 20 * 60,
      'endMinute': 23 * 60,
    });
  });

  test('criterionJson names check-in time in minutes and points at the '
      "user's own words", () {
    final json = criterionJson(
      const GoalCriterion.checkInTime(
        criterionId: 'reflect',
        title: 'Check-in time',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetMinutes: 3,
      ),
    );

    expect(json['checkInTime'], isTrue);
    expect(json['targetMinutes'], 3);
    expect(json['title'], 'Check-in time');
    expect(json['direction'], 'atLeast');
    expect(json.containsKey('targetHours'), isFalse);
    expect(json['evidence'], contains('userVoice'));
  });

  test('a charter is rendered verbatim right after the goal it defines', () {
    final charter = goalCharterFacts([
      GoalCharterEntry(
        entryId: 'about',
        writtenAt: DateTime(2026, 8),
        text: 'Ask me one guided question each morning.',
      ),
    ]);

    final json = renderedJson(charter: charter);

    final keys = json.keys.toList();
    expect(keys.indexOf('charter'), keys.indexOf('goal') + 1);
    final rendered = json['charter'] as Map<String, dynamic>;
    expect(
      (rendered['entries'] as List).single,
      containsPair('text', 'Ask me one guided question each morning.'),
    );
    expect(rendered['interpretationPolicy'], goalCharterInterpretationPolicy);
  });

  test('userVoice leads with how far back the check-ins go, and carries '
      'no history line when there is none', () {
    const entry = <String, Object?>{'whatHappened': 'Walked the colony.'};
    const history = <String, Object?>{
      'checkIns': 40,
      'firstLocalDay': '2025-12-31',
      'lastLocalDay': '2026-11-02',
    };

    final voice =
        renderedJson(userVoice: [entry], userVoiceHistory: history)['userVoice']
            as Map<String, dynamic>;
    expect(voice.keys.first, 'history');
    expect(voice['history'], history);
    expect(voice['entries'], [entry]);

    final bare =
        renderedJson(userVoice: [entry])['userVoice'] as Map<String, dynamic>;
    expect(bare.containsKey('history'), isFalse);

    // Nothing summarised yet: the span alone still says there is something
    // to recall.
    final unsummarised =
        renderedJson(userVoiceHistory: history)['userVoice']
            as Map<String, dynamic>;
    expect(unsummarised['history'], history);
    expect(unsummarised['entries'], isEmpty);
    expect(renderedJson().containsKey('userVoice'), isFalse);
  });

  test('a check-in time goal renders its leaf and asks for no health '
      'logging', () {
    final json = renderedJson(
      criteria: const GoalCriterion.checkInTime(
        criterionId: 'reflect',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetMinutes: 3,
      ),
    );

    expect(jsonEncode(json), contains('"checkInTime":true'));
    expect(jsonEncode(json), contains('"healthLoggingNeededCriterionIds":[]'));
  });

  test('label-time facts retain a bounded recent markdown sample', () {
    final entries = [
      for (var index = 0; index < 205; index++)
        GoalLabelTimeEntryEvidence(
          entryId: 'entry-$index',
          labelId: 'content',
          dateFrom: DateTime(2026).add(Duration(minutes: index)),
          dateTo: DateTime(2026).add(Duration(minutes: index + 1)),
          markdown: 'Entry $index',
        ),
    ];
    final json = renderedJson(
      criteria: const GoalCriterion.labelTime(
        criterionId: 'daily-content',
        labelId: 'content',
        window: GoalWindow.day(),
        aggregation: GoalAggregation.sum,
        targetHours: 1,
      ),
      wakeFacts: facts(
        labelTimeEntries: {'daily-content': entries},
      ),
    );

    final signals = json['signals'] as Map<String, dynamic>;
    expect(signals['labelTimeEntrySegmentCount'], 205);
    final recent = signals['labelTimeEntries'] as List;
    expect(recent.length, greaterThan(1));
    expect(recent.length, lessThan(200));
    expect(signals['labelTimeEntrySegmentsOmitted'], 205 - recent.length);
    expect((recent.last as Map<String, dynamic>)['markdown'], 'Entry 204');
  });

  test('raw time evidence stays inside its assigned wake-budget slices', () {
    final longMarkdown = List.filled(500, 'journal-word').join(' ');
    final entries = [
      for (var index = 0; index < 200; index++)
        GoalLabelTimeEntryEvidence(
          entryId: 'entry-$index',
          labelId: 'content',
          dateFrom: DateTime(2026).add(Duration(minutes: index)),
          dateTo: DateTime(2026).add(Duration(minutes: index + 1)),
          markdown: longMarkdown,
        ),
    ];
    final sessions = {
      for (var index = 0; index < 200; index++)
        'category-$index': [
          GoalCategoryTimeSession(
            categoryId: 'category-$index',
            dateFrom: DateTime(2026).add(Duration(hours: index)),
            dateTo: DateTime(2026).add(Duration(hours: index + 1)),
          ),
        ],
    };
    final json = renderedJson(
      wakeFacts: facts(
        categoryTimeSessions: sessions,
        labelTimeEntries: {'daily-content': entries},
      ),
    );
    final fullFacts = withClock(
      fixedClock,
      () => renderer.render(
        version: version(),
        facts: facts(
          categoryTimeSessions: sessions,
          labelTimeEntries: {'daily-content': entries},
        ),
        priorRegisters: const [],
        nudges: const [],
        evaluationReference: now,
      ),
    );
    final signals = json['signals'] as Map<String, dynamic>;
    final labelRows = signals['labelTimeEntries'] as List;
    final categoryRows = signals['categoryTimeSessions'] as List;
    final categorySummaries = signals['categoryTimeLifetimeSummary'] as List;

    expect(
      TextChunker.estimateTokens(jsonEncode(labelRows)),
      lessThanOrEqualTo(goalLabelTimeEvidenceTokenBudget + 20),
    );
    expect(
      TextChunker.estimateTokens(jsonEncode(categoryRows)),
      lessThanOrEqualTo(goalCategorySessionTokenBudget + 20),
    );
    expect(
      TextChunker.estimateTokens(jsonEncode(categorySummaries)),
      lessThanOrEqualTo(goalCategorySummaryTokenBudget + 50),
    );
    expect(
      TextChunker.estimateTokens(
        (labelRows.last as Map<String, dynamic>)['markdown'] as String,
      ),
      lessThanOrEqualTo(goalLabelTimeMarkdownTokenBudget),
    );
    expect(
      TextChunker.estimateTokens(fullFacts),
      lessThanOrEqualTo(6000),
      reason: 'raw evidence must leave room for the system prompt and tools',
    );
  });

  test(
    'category session evidence exposes local timing without deciding success',
    () {
      final json = renderedJson(
        wakeFacts: facts(
          categoryTimeSessions: {
            'vibe-coding': [
              GoalCategoryTimeSession(
                categoryId: 'vibe-coding',
                dateFrom: DateTime(2026, 8, 8, 23, 15),
                dateTo: DateTime(2026, 8, 9, 1, 45),
              ),
            ],
          },
          categoryTimeEvidenceStart: DateTime(2026, 8, 2),
          categoryTimeEvidenceEnd: DateTime(2026, 8, 10),
        ),
      );

      final signals = json['signals'] as Map<String, dynamic>;
      expect(signals['categoryTimeEvidenceStart'], '2026-08-02T00:00:00.000');
      expect(signals['categoryTimeEvidenceEnd'], '2026-08-10T00:00:00.000');
      final session =
          (signals['categoryTimeSessions'] as List).single
              as Map<String, dynamic>;
      expect(session['categoryId'], 'vibe-coding');
      expect(session['startedAtLocal'], '2026-08-08T23:15:00.000');
      expect(session['endedAtLocal'], '2026-08-09T01:45:00.000');
      expect(session['durationMinutes'], 150);
      expect(session.containsKey('satisfied'), isFalse);
      final summary =
          (signals['categoryTimeLifetimeSummary'] as List).single
              as Map<String, dynamic>;
      expect(summary['sessionCount'], 1);
      expect(summary['totalMinutes'], 150);
      final minutesByHour = summary['minutesByLocalHour'] as List;
      expect(minutesByHour[23], 45);
      expect(minutesByHour[0], 60);
      expect(minutesByHour[1], 45);
    },
  );

  test('lifetime category summaries union overlapping raw sessions', () {
    final json = renderedJson(
      wakeFacts: facts(
        categoryTimeSessions: {
          'vibe-coding': [
            GoalCategoryTimeSession(
              categoryId: 'vibe-coding',
              dateFrom: DateTime(2026, 8, 8, 9),
              dateTo: DateTime(2026, 8, 8, 10, 30),
            ),
            GoalCategoryTimeSession(
              categoryId: 'vibe-coding',
              dateFrom: DateTime(2026, 8, 8, 9, 30),
              dateTo: DateTime(2026, 8, 8, 11),
            ),
          ],
        },
      ),
    );

    final signals = json['signals'] as Map<String, dynamic>;
    expect(signals['categoryTimeSessionCount'], 2);
    expect(signals['categoryTimeSessions'], hasLength(2));
    final summary =
        (signals['categoryTimeLifetimeSummary'] as List).single
            as Map<String, dynamic>;
    expect(summary['sessionCount'], 2, reason: 'raw evidence stays auditable');
    expect(
      summary['totalMinutes'],
      120,
      reason: 'the 09:30–10:30 overlap must count only once',
    );
    final minutesByHour = summary['minutesByLocalHour'] as List;
    expect(minutesByHour[9], 60);
    expect(minutesByHour[10], 60);
  });

  test('bounded lifetime summaries retain the highest-volume categories', () {
    final sessions = <String, List<GoalCategoryTimeSession>>{
      'category-dominant': [
        GoalCategoryTimeSession(
          categoryId: 'category-dominant',
          dateFrom: DateTime(2026, 8, 8, 8),
          dateTo: DateTime(2026, 8, 8, 18),
        ),
      ],
      for (var index = 0; index < 12; index++)
        'category-small-$index': [
          GoalCategoryTimeSession(
            categoryId: 'category-small-$index',
            dateFrom: DateTime(2026, 8, 8, 8),
            dateTo: DateTime(2026, 8, 8, 8, 1),
          ),
        ],
    };
    final json = renderedJson(
      wakeFacts: facts(categoryTimeSessions: sessions),
    );

    final signals = json['signals'] as Map<String, dynamic>;
    final summaries = signals['categoryTimeLifetimeSummary'] as List;
    expect(
      signals['categoryTimeLifetimeSummariesOmitted'],
      greaterThan(0),
      reason: 'the fixture must exercise the summary token boundary',
    );
    expect(
      summaries.cast<Map<String, dynamic>>().map(
        (summary) => summary['categoryId'],
      ),
      contains('category-dominant'),
    );
  });

  test('category summaries preserve seconds across local-hour splits', () {
    final json = renderedJson(
      wakeFacts: facts(
        categoryTimeSessions: {
          'vibe-coding': [
            GoalCategoryTimeSession(
              categoryId: 'vibe-coding',
              dateFrom: DateTime(2026, 8, 8, 9, 59, 30),
              dateTo: DateTime(2026, 8, 8, 10, 0, 30),
            ),
          ],
        },
      ),
    );

    final signals = json['signals'] as Map<String, dynamic>;
    final raw =
        (signals['categoryTimeSessions'] as List).single
            as Map<String, dynamic>;
    expect(raw['durationMinutes'], 1);
    final summary =
        (signals['categoryTimeLifetimeSummary'] as List).single
            as Map<String, dynamic>;
    expect(summary['totalMinutes'], 1);
    final minutesByHour = summary['minutesByLocalHour'] as List;
    expect(minutesByHour[9], 0.5);
    expect(minutesByHour[10], 0.5);
  });

  test('lifetime category evidence keeps a bounded recent raw sample', () {
    final sessions = [
      for (var index = 0; index < 205; index++)
        GoalCategoryTimeSession(
          categoryId: 'vibe-coding',
          dateFrom: DateTime(2026).add(Duration(hours: index)),
          dateTo: DateTime(2026).add(
            Duration(hours: index, minutes: 30),
          ),
        ),
    ];

    final json = renderedJson(
      wakeFacts: facts(
        categoryTimeSessions: {'vibe-coding': sessions},
        categoryTimeEvidenceStart: DateTime(2026),
        categoryTimeEvidenceEnd: DateTime(2026, 8, 10),
      ),
    );
    final signals = json['signals'] as Map<String, dynamic>;

    expect(signals['categoryTimeSessionCount'], 205);
    final recent = signals['categoryTimeSessions'] as List;
    expect(recent.length, greaterThan(1));
    expect(recent.length, lessThan(200));
    expect(signals['categoryTimeSessionsOmitted'], 205 - recent.length);
    expect(
      (recent.first as Map<String, dynamic>)['startedAtLocal'],
      sessions[205 - recent.length].dateFrom.toIso8601String(),
      reason: 'the bounded sample must retain the most recent raw sessions',
    );
    final summary =
        (signals['categoryTimeLifetimeSummary'] as List).single
            as Map<String, dynamic>;
    expect(summary['sessionCount'], 205);
    expect(summary['totalMinutes'], 205 * 30);
  });

  test('an unknown criterion reaches FACTS as unsupported, with its title '
      'and nothing to measure (ADR 0145)', () {
    expect(
      criterionJson(
        const GoalCriterion.unsupported(
          criterionId: 'quality',
          title: 'Sleep quality',
        ),
      ),
      {'criterionId': 'quality', 'title': 'Sleep quality', 'unsupported': true},
    );
  });
}
