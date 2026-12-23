import 'dart:convert';

import 'package:clock/clock.dart';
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
import 'package:lotti/features/goals/evaluation/goal_track_policy.dart';
import 'package:lotti/features/goals/logic/goal_aggregate_rounding.dart';
import 'package:lotti/features/goals/logic/goal_briefing_language.dart';
import 'package:lotti/features/goals/logic/goal_user_voice.dart';
import 'package:lotti/features/goals/runtime/goal_wake_facts.dart';
import 'package:lotti/features/goals/workflow/goal_measurement_facts.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/utils/time_range_utils.dart';

// The dismissal quiet window is the REST OF THE LOCAL CALENDAR DAY (see
// `GoalFactsRenderer.dismissalCooldownActive`): a rolling duration would
// let an evening dismissal silence the whole next day too, while "not
// today" matches how the user actually meant the gesture.

/// Ads younger than this count as `fresh` in FACTS, which is what blocks a
/// second ad in the same situation (policy row P6).
const goalAdFreshFor = Duration(hours: 48);

/// Minimum mean rating for a retired ad to be offered for zero-cost
/// re-run (policy row P13).
const goalReusableMinMeanRating = 4.0;

/// Maximum number of raw category sessions included in one model message.
/// The complete lifetime remains represented by the bounded summaries below.
const goalCategorySessionEvidenceLimit = 200;
const int goalCategorySessionTokenBudget = 700;
const int goalCategorySummaryTokenBudget = 700;
const int goalLabelTimeEvidenceTokenBudget = 1000;
const int goalLabelTimeMarkdownTokenBudget = 120;

/// Maximum exact samples emitted for one health criterion. The rolling
/// aggregate and total/omitted counts retain the wider-window context while
/// keeping imported or unusually dense histories within provider limits.
const goalHealthObservationEvidenceLimit = 100;

/// One of the agent's own observations as FACTS carry it; `critical` marks
/// one the agent filed as a constraint every wake must keep in view.
typedef GoalObservationFact = ({
  DateTime? recordedAt,
  String text,
  bool critical,
});

/// Renders the deterministic FACTS block for one Phase B wake.
///
/// The output shape is EXACTLY the one the eval fixtures validated
/// model-against-model (`goal_agent_eval_fixtures.dart`): a labelled JSON
/// fence with `language` / `goal` / optional `charter` / `evaluation` /
/// optional raw `signals` / `reporting` / `ads` / `personaTone` /
/// `unansweredUserMessages` / `observations` sections. Every verdict is
/// pre-computed here — the prompt instructs the model to restate, never
/// derive, so this renderer is the single place the model's worldview is
/// assembled.
class GoalFactsRenderer {
  const new();

  String render({
    required GoalSpecVersionEntity version,
    required GoalWakeFacts facts,
    required List<GoalProgressEntity> priorRegisters,
    required List<GoalNudgeEntity> nudges,
    required DateTime evaluationReference,
    List<GoalObservationFact> observations = const [],
    List<ObservationDigestFact> observationDigests = const [],
    List<String> observationDigestMonthsNotShown = const [],
    List<String> unansweredUserMessages = const [],
    List<Map<String, Object>> recentDialogue = const [],
    List<Map<String, Object?>> userVoice = const [],
    Map<String, Object?>? userVoiceHistory,
    Map<String, String> criterionNames = const {},
    bool dailyBriefing = false,
    int newCheckInsSinceLastReport = 0,
    Map<String, Object?>? previousBriefing,
    Map<String, Object?>? charter,
    Map<String, Object?>? knowledge,
    Map<String, Object?>? work,
    Map<String, Object?>? habitDays,
    GoalBriefingLanguage? language,
  }) {
    final now = clock.now();
    final active = nudges.where((n) => n.status == NudgeStatus.active).toList();
    // A dose is never made up: no days to recover for a medicine, nor for a
    // goal that holds one (ADR 0208), nor while no one can say which are.
    final medicines = {
      for (final MapEntry(:key, :value) in (habitDays ?? const {}).entries)
        if (value case {'medicine': _}) key,
    };
    final priorAttainments = [
      for (final row in priorRegisters) row.attainment,
    ];
    final categorySessions = [
      for (final sessions in facts.categoryTimeSessionsByCategory.values)
        ...sessions,
    ]..sort((a, b) => a.dateFrom.compareTo(b.dateFrom));
    final countBoundedCategorySessions =
        categorySessions.length <= goalCategorySessionEvidenceLimit
        ? categorySessions
        : categorySessions.sublist(
            categorySessions.length - goalCategorySessionEvidenceLimit,
          );
    final categorySessionRows = _boundedTailByTokens(
      [
        for (final session in countBoundedCategorySessions)
          <String, Object?>{
            'categoryId': session.categoryId,
            'startedAtLocal': session.dateFrom.toIso8601String(),
            'endedAtLocal': session.dateTo.toIso8601String(),
            'durationMinutes': _minutes(session.duration.inSeconds),
          },
      ],
      goalCategorySessionTokenBudget,
    );
    final categorySummaryRows = _boundedCategorySummariesByTokens(
      _categoryTimeLifetimeSummary(facts.categoryTimeSessionsByCategory),
      goalCategorySummaryTokenBudget,
    );
    final labelTimeEntryCount = facts.labelTimeEntriesByCriterion.values.fold(
      0,
      (total, entries) => total + entries.length,
    );
    final countBoundedLabelTimeEntries = goalLabelTimeEvidenceForFacts(
      facts.labelTimeEntriesByCriterion,
    );
    final labelTimeRows = _boundedTailByTokens(
      [
        for (final entry in countBoundedLabelTimeEntries)
          <String, Object?>{
            'criterionId': entry.criterionId,
            'entryId': entry.evidence.entryId,
            'labelId': entry.evidence.labelId,
            if (entry.evidence.categoryId != null)
              'categoryId': entry.evidence.categoryId,
            'countedFromLocal': entry.evidence.dateFrom.toIso8601String(),
            'countedToLocal': entry.evidence.dateTo.toIso8601String(),
            'countedMinutes': _minutes(entry.evidence.duration.inSeconds),
            'markdown': TextChunker.truncateToTokens(
              entry.evidence.markdown,
              goalLabelTimeMarkdownTokenBudget,
            ),
          },
      ],
      goalLabelTimeEvidenceTokenBudget,
    );
    final leafCriteria = _leafCriteriaById(version.criteria);

    return _factsBlock({
      // The language every word of prose is written in — the system prompt
      // points here. Always present: without a language of its own the line
      // says to follow the user's words, as goals did before one could be
      // set.
      'language': language?.factsLine ?? goalUnsetLanguageFactsLine,
      'goal': {
        'id': version.agentId,
        'statement': version.statement,
        'criteria': criterionJson(version.criteria, names: criterionNames),
      },
      // What the user wrote the goal is FOR (ADR 0140), verbatim. Absent for
      // a goal without a charter, which renders exactly as before.
      'charter': ?charter,
      // Facts the user confirmed about themselves and the goal (ADR 0057).
      'knowledge': ?knowledge,
      // The tasks serving the goal, its next step first (ADR 0194).
      'work': ?work,
      // Each habit over the last days, so the agent knows which days are
      // open before it proposes marking one done (ADR 0201).
      'habitDays': ?habitDays,
      'evaluation': {
        'referenceIsCurrentDay': _isToday(evaluationReference, now),
        'todayGuidance': _todayGuidanceJson(
          criteria: leafCriteria,
          facts: facts,
          evaluationReference: evaluationReference,
        ),
        'criterionResults': [
          for (final result in facts.evaluation.results.values)
            _criterionResultJson(
              result: result,
              metric: leafCriteria.metrics[result.criterionId],
              facts: facts,
              evaluationReference: evaluationReference,
              isRecoverable:
                  habitDays != null && !medicines.contains(result.criterionId),
            ),
        ],
        'measurements': ?goalMeasurementFacts(
          criteria: version.criteria,
          evaluation: facts.evaluation,
          reference: evaluationReference,
          targetDatePassed: goalTargetDatePassed(
            version.targetDate,
            evaluationReference,
          ),
        ),
        'reference': evaluationReference.toIso8601String(),
        'attainment': facts.evaluation.attainment,
        'trackStatus': facts.trackStatus.name,
        if (facts.justStarted)
          'firstWeek': 'The goal is new: earlier days do not count against it.',
        'dataCoverage': facts.evaluation.dataCoverage,
        'onTrackByTrend': facts.evaluation.onTrackByTrend,
        if (facts.evaluation.deficit != null &&
            habitDays != null &&
            medicines.isEmpty)
          'daysToRecover': facts.evaluation.deficit,
        if (facts.evaluation.buffer != null)
          'bufferDays': facts.evaluation.buffer,
        if (facts.shortTermAttainment != null)
          'trailing3DayAttainment': facts.shortTermAttainment,
        'trendWorsening3PlusDays': trendWorsening(
          facts.evaluation.attainment,
          priorAttainments,
        ),
        'priorPeriodAttainments': priorAttainments,
      },
      if (facts.categoryTimeSessionsByCategory.isNotEmpty ||
          facts.labelTimeEntriesByCriterion.isNotEmpty)
        'signals': {
          if (facts.categoryTimeSessionsByCategory.isNotEmpty) ...{
            'categoryTimeEvidenceStart': facts.categoryTimeEvidenceStart
                ?.toIso8601String(),
            'categoryTimeEvidenceEnd': facts.categoryTimeEvidenceEnd
                ?.toIso8601String(),
            'categoryTimeSessionCount': categorySessions.length,
            'categoryTimeSessionsOmitted':
                categorySessions.length - categorySessionRows.length,
            'categoryTimeLifetimeSummaryCount':
                facts.categoryTimeSessionsByCategory.length,
            'categoryTimeLifetimeSummariesOmitted':
                facts.categoryTimeSessionsByCategory.length -
                categorySummaryRows.length,
            'categoryTimeLifetimeSummary': categorySummaryRows,
            'categoryTimeSessions': categorySessionRows,
          },
          if (facts.labelTimeEntriesByCriterion.isNotEmpty) ...{
            'labelTimeEvidenceStart': facts.labelTimeEvidenceStart
                ?.toIso8601String(),
            'labelTimeEvidenceEnd': facts.labelTimeEvidenceEnd
                ?.toIso8601String(),
            'labelTimeEntrySegmentCount': labelTimeEntryCount,
            'labelTimeEntrySegmentsOmitted':
                labelTimeEntryCount - labelTimeRows.length,
            'labelTimeEntries': labelTimeRows,
          },
          'interpretationPolicy':
              'tracked-time summaries and recent entry evidence may inform '
              'coaching patterns; they do not override deterministic '
              'criterion results',
        },
      'reporting': {
        // A new period without its report is a material change on its own:
        // the day's briefing is due even when the status held. So is the
        // user saying something the report has not answered: for a goal whose
        // check-ins are its substance, that is the whole point of a report.
        'materialChangeSinceLastReport':
            facts.statusTransitioned ||
            dailyBriefing ||
            newCheckInsSinceLastReport > 0,
        'lastReportStatus': facts.previousStatus?.name,
        if (newCheckInsSinceLastReport > 0)
          'newCheckInsSinceLastReport': newCheckInsSinceLastReport,
        if (dailyBriefing) 'dailyBriefing': true,
        'previousBriefing': ?previousBriefing,
      },
      'ads': {
        'active': [
          for (final nudge in active) _activeAdJson(nudge, now),
        ],
        'reusableTopRated': [
          for (final nudge in reusableTopRated(nudges)) _reusableAdJson(nudge),
        ],
        'dismissalCooldownActive': dismissalCooldownActive(nudges, now),
        'dismissalBehavior': _dismissalBehaviorJson(nudges),
        'snoozeBehavior': _snoozeBehaviorJson(nudges),
      },
      'personaTone': {
        'default': 'gently humorous, never shaming',
      },
      'unansweredUserMessages': unansweredUserMessages,
      if (recentDialogue.isNotEmpty) 'recentDialogue': recentDialogue,
      'observations': [
        for (final observation in observations)
          {
            if (observation.recordedAt != null)
              'recordedAt': observation.recordedAt!.toIso8601String(),
            'text': observation.text,
            if (observation.critical) 'critical': true,
          },
      ],
      // The agent's older notes, a digest per finished month, newest first:
      // its long memory of the person beyond the notes listed above.
      if (observationDigests.isNotEmpty)
        'observationDigests': [
          for (final digest in observationDigests)
            {
              'month': digest.month,
              'notes': digest.notes,
              'text': digest.text,
            },
        ],
      // The index of the months above the budget: without it the agent
      // cannot know there is anything older to recall.
      if (observationDigestMonthsNotShown.isNotEmpty)
        'observationDigestsNotShown': {
          'months': observationDigestMonthsNotShown.length,
          'firstMonth': observationDigestMonthsNotShown.last,
          'lastMonth': observationDigestMonthsNotShown.first,
        },
      // What the USER said, compacted — a check-in with no summary in its
      // own words, cut to a budget. Named to make the distinction
      // unmistakable: `observations` are the agent's own notes, this is the
      // person talking.
      // The history line stands alone when the goal's only check-ins are
      // recordings without a transcript yet.
      if (userVoice.isNotEmpty || userVoiceHistory != null)
        'userVoice': {
          'history': ?userVoiceHistory,
          'entries': userVoice,
          'interpretationPolicy': goalUserVoiceInterpretationPolicy,
        },
      // Keep the per-request clock behind all reusable facts.
      'generatedAt': now.toUtc().toIso8601String(),
      'localTime': {
        'iso8601': now.toIso8601String(),
        'utcOffsetMinutes': now.timeZoneOffset.inMinutes,
        'timeZoneName': now.timeZoneName,
      },
    });
  }

  Map<String, Object?> _criterionResultJson({
    required GoalCriterionResult result,
    required GoalCriterionMetric? metric,
    required GoalWakeFacts facts,
    required DateTime evaluationReference,
    required bool isRecoverable,
  }) {
    final healthSeries = metric == null
        ? null
        : _healthSeriesJson(
            metric: metric,
            facts: facts,
            evaluationReference: evaluationReference,
          );
    return {
      'criterionId': result.criterionId,
      // Quantized with the SAME rule the dimension card's headline uses
      // (nearest hundred above 1000, whole numbers above 100, one decimal
      // below, never rounded across the target) — the agent quotes `actual`
      // in its report, and an unrounded 7684.428571 here put a number on the
      // banner that the card directly above it did not show.
      'actual': roundGoalAggregate(result.actual, against: result.target),
      'target': result.target,
      'satisfied': result.satisfied,
      'sampleCount': result.sampleCount,
      if (result.paceFeasible != null) 'paceFeasible': result.paceFeasible,
      // Rolling-window habit facts: days-to-recovery, and the buffer before
      // the count drops below target. The LLM may restate these but never
      // recomputes them.
      if (result.deficit != null && isRecoverable)
        'daysToRecover': result.deficit,
      if (result.buffer != null) 'bufferDays': result.buffer,
      if (result.projectedDaysToTarget != null)
        'projectedDaysToTarget': result.projectedDaysToTarget,
      'healthSeries': ?healthSeries,
    };
  }

  Map<String, Object?>? _healthSeriesJson({
    required GoalCriterionMetric metric,
    required GoalWakeFacts facts,
    required DateTime evaluationReference,
  }) {
    if (!GoalHealthDataTypes.supported.contains(metric.dataType)) return null;
    final observations = goalHealthObservationsForCriterion(
      metric: metric,
      facts: facts,
      evaluationReference: evaluationReference,
    );
    final latest = observations.lastOrNull;
    final previous = observations.length < 2
        ? null
        : observations[observations.length - 2];
    final emittedObservations =
        observations.length <= goalHealthObservationEvidenceLimit
        ? observations
        : observations.sublist(
            observations.length - goalHealthObservationEvidenceLimit,
          );
    return {
      'observationCount': observations.length,
      'observationsOmitted': observations.length - emittedObservations.length,
      'observations': [
        for (final observation in emittedObservations)
          {
            'recordedAt': observation.recordedAt.toIso8601String(),
            'value': observation.value,
          },
      ],
      if (latest != null)
        'latest': {
          'recordedAt': latest.recordedAt.toIso8601String(),
          'value': latest.value,
          'onTarget': _meetsTarget(
            latest.value,
            metric.target,
            metric.direction,
          ),
          'isToday': _isToday(latest.recordedAt, evaluationReference),
          'todayStatus': _healthTodayStatus(
            latest: latest,
            metric: metric,
            evaluationReference: evaluationReference,
          ),
        },
      if (previous != null && latest != null)
        'latestChange': {
          'fromValue': previous.value,
          'toValue': latest.value,
          'direction': _latestChangeDirection(
            previous: previous.value,
            latest: latest.value,
            direction: metric.direction,
          ),
        },
    };
  }

  ({
    Map<String, GoalCriterionMetric> metrics,
    Map<String, GoalCriterionHabit> habits,
  })
  _leafCriteriaById(
    GoalCriterion criteria,
  ) {
    final metrics = <String, GoalCriterionMetric>{};
    final habits = <String, GoalCriterionHabit>{};
    void visit(GoalCriterion criterion) {
      switch (criterion) {
        case GoalCriterionUnsupported():
          break;
        case final GoalCriterionMetric metric:
          metrics[metric.criterionId] = metric;
        case final GoalCriterionHabit habit:
          habits[habit.criterionId] = habit;
        case GoalCriterionAllOf(:final criteria) ||
            GoalCriterionAnyOf(:final criteria) ||
            GoalCriterionAtLeastCount(:final criteria):
          criteria.forEach(visit);
        case GoalCriterionMeasurable() ||
            GoalCriterionCategoryTime() ||
            GoalCriterionLabelTime() ||
            GoalCriterionCheckInTime():
      }
    }

    visit(criteria);
    return (metrics: metrics, habits: habits);
  }

  Map<String, Object> _todayGuidanceJson({
    required ({
      Map<String, GoalCriterionMetric> metrics,
      Map<String, GoalCriterionHabit> habits,
    })
    criteria,
    required GoalWakeFacts facts,
    required DateTime evaluationReference,
  }) {
    final healthLoggingComplete = <String>[];
    final healthLoggingNeeded = _healthLoggingNeededCriterionIds(
      metrics: criteria.metrics,
      facts: facts,
      evaluationReference: evaluationReference,
    ).toList();
    for (final entry in criteria.metrics.entries) {
      final metric = entry.value;
      if (!GoalHealthDataTypes.supported.contains(metric.dataType)) continue;
      final observations = goalHealthObservationsForCriterion(
        metric: metric,
        facts: facts,
        evaluationReference: evaluationReference,
      );
      final latest = observations.lastOrNull;
      if (latest != null &&
          _isToday(latest.recordedAt, evaluationReference) &&
          _meetsTarget(latest.value, metric.target, metric.direction)) {
        healthLoggingComplete.add(entry.key);
      }
    }
    final rollingHabitsBehind = <String>[
      for (final entry in criteria.habits.entries)
        if (entry.value.window is GoalWindowRollingDays &&
            facts.evaluation.results[entry.key]?.satisfied == false)
          entry.key,
    ];
    return {
      'healthLoggingCompleteCriterionIds': healthLoggingComplete..sort(),
      'healthLoggingNeededCriterionIds': healthLoggingNeeded..sort(),
      'rollingHabitCriterionIdsBehind': rollingHabitsBehind..sort(),
    };
  }

  /// Health criteria whose latest observation is absent for the evaluated
  /// day while their rolling result remains unsatisfied. Reports may turn
  /// only these criterion ids into current-period actions.
  Set<String> healthLoggingNeededCriterionIds({
    required GoalCriterion criteria,
    required GoalWakeFacts facts,
    required DateTime evaluationReference,
  }) => _healthLoggingNeededCriterionIds(
    metrics: _leafCriteriaById(criteria).metrics,
    facts: facts,
    evaluationReference: evaluationReference,
  );

  Set<String> _healthLoggingNeededCriterionIds({
    required Map<String, GoalCriterionMetric> metrics,
    required GoalWakeFacts facts,
    required DateTime evaluationReference,
  }) {
    final needed = <String>{};
    for (final entry in metrics.entries) {
      final metric = entry.value;
      if (!GoalHealthDataTypes.supported.contains(metric.dataType)) continue;
      final observations = goalHealthObservationsForCriterion(
        metric: metric,
        facts: facts,
        evaluationReference: evaluationReference,
      );
      final latest = observations.lastOrNull;
      if (latest == null || !_isToday(latest.recordedAt, evaluationReference)) {
        final result = facts.evaluation.results[entry.key];
        if (result != null && !result.satisfied) needed.add(entry.key);
      }
    }
    return needed;
  }

  String _healthTodayStatus({
    required GoalMetricObservation latest,
    required GoalCriterionMetric metric,
    required DateTime evaluationReference,
  }) {
    if (!_isToday(latest.recordedAt, evaluationReference)) {
      return 'notMeasuredToday';
    }
    return _meetsTarget(latest.value, metric.target, metric.direction)
        ? 'completeOnTarget'
        : 'measuredOffTarget';
  }

  String _latestChangeDirection({
    required num previous,
    required num latest,
    required GoalDirection direction,
  }) {
    if (latest == previous) return 'flat';
    final towardTarget = switch (direction) {
      GoalDirection.atLeast => latest > previous,
      GoalDirection.atMost => latest < previous,
    };
    return towardTarget ? 'towardTarget' : 'awayFromTarget';
  }

  bool _isToday(DateTime recordedAt, DateTime evaluationReference) =>
      GoalWindow.dayUtc(recordedAt) == GoalWindow.dayUtc(evaluationReference);

  bool _meetsTarget(num value, num target, GoalDirection direction) =>
      switch (direction) {
        GoalDirection.atLeast => value >= target,
        GoalDirection.atMost => value <= target,
      };

  List<Map<String, Object>> _categoryTimeLifetimeSummary(
    Map<String, List<GoalCategoryTimeSession>> sessionsByCategory,
  ) {
    final categoryIds = sessionsByCategory.keys.toList()..sort();
    return [
      for (final categoryId in categoryIds)
        _categorySummary(
          categoryId,
          sessionsByCategory[categoryId] ?? const [],
        ),
    ];
  }

  Map<String, Object> _categorySummary(
    String categoryId,
    List<GoalCategoryTimeSession> sessions,
  ) {
    final secondsByLocalHour = List<int>.filled(24, 0);
    final secondsByLocalWeekday = List<int>.filled(7, 0);
    final merged = mergeOverlappingRanges([
      for (final session in sessions)
        TimeRange(start: session.dateFrom, end: session.dateTo),
    ]);
    var totalSeconds = 0;
    for (final interval in merged) {
      totalSeconds += interval.duration.inSeconds;
      var cursor = interval.start;
      while (cursor.isBefore(interval.end)) {
        final nextHour = DateTime(
          cursor.year,
          cursor.month,
          cursor.day,
          cursor.hour + 1,
        );
        final segmentEnd = nextHour.isBefore(interval.end)
            ? nextHour
            : interval.end;
        final seconds = segmentEnd.difference(cursor).inSeconds;
        secondsByLocalHour[cursor.hour] += seconds;
        secondsByLocalWeekday[cursor.weekday - DateTime.monday] += seconds;
        cursor = segmentEnd;
      }
    }
    return {
      'categoryId': categoryId,
      'sessionCount': sessions.length,
      'totalMinutes': _minutes(totalSeconds),
      'minutesByLocalHour': [
        for (final seconds in secondsByLocalHour) _minutes(seconds),
      ],
      'minutesByLocalWeekday': [
        for (final seconds in secondsByLocalWeekday) _minutes(seconds),
      ],
    };
  }

  double _minutes(int seconds) => seconds / Duration.secondsPerMinute;

  /// Worsening means: strictly declining attainment over today plus at
  /// least two prior periods (three data points, each below the one
  /// before it) — the FACTS key policy row P4 keys on.
  bool trendWorsening(double current, List<double> priorAttainments) {
    return goalTrendWorsening(current, priorAttainments);
  }

  /// A dismissal blocks all ad activity for the rest of that LOCAL
  /// calendar day — "not today", not a rolling 24h (which would let an
  /// evening dismissal silence the whole next day too). Calendar-day
  /// comparison via [GoalWindow.dayUtc], the repo's DST-safe day key.
  bool dismissalCooldownActive(List<GoalNudgeEntity> nudges, DateTime now) =>
      nudges.any(
        (n) =>
            (n.dismissedForDayAt ?? n.dismissedAt) != null &&
            // toLocal: the instant persists as UTC; "not today" means the
            // READING device's calendar day (older local-stamped rows
            // pass through toLocal unchanged).
            GoalWindow.dayUtc(
                  (n.dismissedForDayAt ?? n.dismissedAt)!.toLocal(),
                ) ==
                GoalWindow.dayUtc(now.toLocal()),
      );

  Map<String, Object?> _dismissalBehaviorJson(List<GoalNudgeEntity> nudges) {
    final dismissals = [
      for (final nudge in nudges) ...nudge.dismissalHistory,
    ]..sort((a, b) => a.dismissedAt.compareTo(b.dismissedAt));
    final byStartHour = List<int>.filled(24, 0);
    final byWeekday = List<int>.filled(7, 0);
    for (final dismissal in dismissals) {
      byStartHour[dismissal.dismissedAtLocal.hour]++;
      byWeekday[dismissal.dismissedAtLocal.weekday - DateTime.monday]++;
    }
    final recent = dismissals.reversed.take(12).toList().reversed;
    return {
      'totalCount': dismissals.length,
      'countByStartLocalHour': byStartHour,
      'countByStartLocalWeekday': byWeekday,
      'recent': [
        for (final dismissal in recent)
          {
            'activation': dismissal.activation,
            'dismissedAtLocal': _localWallTime(dismissal.dismissedAtLocal),
            'quietMinutes': dismissal.dismissedUntil
                .difference(dismissal.dismissedAt)
                .inMinutes,
          },
      ],
      'interpretationPolicy':
          'Repeated dismissal hours are evidence about poor display times, '
          'not permission to suppress future banners automatically.',
    };
  }

  Map<String, Object?> _snoozeBehaviorJson(List<GoalNudgeEntity> nudges) {
    final snoozes = [
      for (final nudge in nudges) ...nudge.snoozeHistory,
    ]..sort((a, b) => a.snoozedAt.compareTo(b.snoozedAt));
    final byDuration = <int, int>{};
    final byStartHour = List<int>.filled(24, 0);
    final byReturnHour = List<int>.filled(24, 0);
    final byWeekday = List<int>.filled(7, 0);
    for (final snooze in snoozes) {
      byDuration.update(
        snooze.durationMinutes,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      byStartHour[snooze.snoozedAtLocal.hour]++;
      byReturnHour[snooze.snoozedUntilLocal.hour]++;
      byWeekday[snooze.snoozedAtLocal.weekday - DateTime.monday]++;
    }
    final durationEntries = byDuration.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final recent = snoozes.reversed.take(12).toList().reversed;
    return {
      'totalCount': snoozes.length,
      'countByDurationMinutes': {
        for (final entry in durationEntries) '${entry.key}': entry.value,
      },
      'countByStartLocalHour': byStartHour,
      'countByRequestedReturnLocalHour': byReturnHour,
      'countByStartLocalWeekday': byWeekday,
      'recent': [
        for (final snooze in recent)
          {
            'activation': snooze.activation,
            'snoozedAtLocal': _localWallTime(snooze.snoozedAtLocal),
            'requestedReturnLocal': _localWallTime(
              snooze.snoozedUntilLocal,
            ),
            'durationMinutes': snooze.durationMinutes,
          },
      ],
      'interpretationPolicy':
          'Repeated requested-return hours are timing preferences, not '
          'proof that every banner should start then.',
    };
  }

  String _localWallTime(DateTime value) {
    String two(int component) => component.toString().padLeft(2, '0');
    return '${value.year.toString().padLeft(4, '0')}-'
        '${two(value.month)}-${two(value.day)}T${two(value.hour)}:'
        '${two(value.minute)}:${two(value.second)}';
  }

  /// Retired ads whose mean rating clears [goalReusableMinMeanRating],
  /// best first — the zero-cost reuse library of policy row P13. Skipped
  /// ratings don't count toward the mean; unrated ads are never offered.
  List<GoalNudgeEntity> reusableTopRated(List<GoalNudgeEntity> nudges) {
    final rated = <(GoalNudgeEntity, double)>[];
    for (final nudge in nudges) {
      if (nudge.status != NudgeStatus.retired) continue;
      final ratings = [
        for (final r in nudge.ratings)
          if (r.rating != null) r.rating!,
      ];
      if (ratings.isEmpty) continue;
      final mean = ratings.reduce((a, b) => a + b) / ratings.length;
      if (mean >= goalReusableMinMeanRating) rated.add((nudge, mean));
    }
    rated.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final entry in rated) entry.$1];
  }

  Map<String, Object?> _activeAdJson(GoalNudgeEntity nudge, DateTime now) {
    final since = nudge.activatedAt ?? nudge.createdAt;
    final age = now.difference(since);
    return {
      'adId': nudge.id,
      'headline': nudge.brief.headline,
      'message': [
        nudge.brief.tagline,
        nudge.brief.cta,
      ].whereType<String>().join(' — '),
      'ageHours': age.inHours,
      'fresh': age < goalAdFreshFor,
      'markedStale': nudge.staleAt != null && !now.isBefore(nudge.staleAt!),
      'outcomeRecorded': nudge.ratings.any(
        (rating) => rating.activation == nudge.activationCount,
      ),
      'snoozedUntil': ?_snoozedUntilIso(nudge),
    };
  }

  Map<String, Object?> _reusableAdJson(GoalNudgeEntity nudge) {
    final ratings = [
      for (final r in nudge.ratings)
        if (r.rating != null) r.rating!,
    ];
    final mean = ratings.reduce((a, b) => a + b) / ratings.length;
    return {
      'adId': nudge.id,
      'bannerSummary': [
        nudge.brief.headline,
        nudge.brief.tagline,
      ].whereType<String>().join(' — '),
      'meanRating': double.parse(mean.toStringAsFixed(2)),
      'timesRun': nudge.activationCount,
    };
  }
}

List<T> _boundedTailByTokens<T extends Object>(
  List<T> entries,
  int budget,
) {
  // The newest entry remains available even when it alone exceeds the budget.
  final selected = <T>[];
  var used = 0;
  for (final entry in entries.reversed) {
    final encoded = jsonEncode(entry);
    final heuristicTokens = TextChunker.estimateTokens(encoded);
    final characterTokens = (utf8.encode(encoded).length / 4).ceil();
    final tokens = heuristicTokens > characterTokens
        ? heuristicTokens
        : characterTokens;
    if (selected.isNotEmpty && used + tokens > budget) break;
    selected.add(entry);
    used += tokens;
  }
  return selected.reversed.toList(growable: false);
}

List<Map<String, Object>> _boundedCategorySummariesByTokens(
  List<Map<String, Object>> entries,
  int budget,
) {
  final ranked = [...entries]
    ..sort((a, b) {
      final byMinutes = (b['totalMinutes']! as num).compareTo(
        a['totalMinutes']! as num,
      );
      if (byMinutes != 0) return byMinutes;
      return (a['categoryId']! as String).compareTo(
        b['categoryId']! as String,
      );
    });
  final selected = _boundedTailByTokens(ranked.reversed.toList(), budget);
  return selected..sort(
    (a, b) => (a['categoryId']! as String).compareTo(
      b['categoryId']! as String,
    ),
  );
}

/// A JSON rendering of the criteria tree, mirroring the eval fixtures'
/// vocabulary: leaves carry their window/target/direction, composites
/// nest their children under the combinator name.
///
/// [names] maps habit ids and measurable data-type ids to display names. A
/// habit or measurable criterion without a title of its own is titled after
/// its entity from there, so the model always has a readable name for it —
/// the raw ids never reach the payload either way.
Map<String, Object?> criterionJson(
  GoalCriterion criterion, {
  Map<String, String> names = const {},
}) => switch (criterion) {
  GoalCriterionUnsupported() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'unsupported': true,
  },
  GoalCriterionMetric() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'metric': criterion.dataType,
    'aggregation': criterion.aggregation.name,
    'window': _windowLabel(criterion.window),
    'target': criterion.target,
    'direction': criterion.direction.name,
  },
  GoalCriterionHabit() => {
    'criterionId': criterion.criterionId,
    'title': ?(criterion.title ?? names[criterion.habitId]),
    // No `habit: <habitId>` here, and none below for the measurable's
    // data type: both are UUIDs in production, `title` already names the
    // thing, and every tool call references `criterionId` instead. The
    // evals never surfaced the duplication because their fixtures use
    // readable slugs ('habit-measure-bp') where the app has UUIDs.
    'window': _windowLabel(criterion.window),
    'targetCount': criterion.targetCount,
  },
  GoalCriterionMeasurable() => {
    'criterionId': criterion.criterionId,
    'title': ?(criterion.title ?? names[criterion.dataTypeId]),
    'aggregation': criterion.aggregation.name,
    'window': _windowLabel(criterion.window),
    'target': criterion.target,
    'direction': criterion.direction.name,
  },
  GoalCriterionCategoryTime() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'categoryTime': criterion.categoryId,
    'aggregation': criterion.aggregation.name,
    'window': _windowLabel(criterion.window),
    'targetHours': criterion.targetHours,
    'direction': criterion.direction.name,
    if (criterion.dailyTimeRange case final range?)
      'dailyTimeRange': {
        'startMinute': range.startMinute,
        'endMinute': range.endMinute,
      },
    'evidence': 'tracked Lotti time entries only',
  },
  GoalCriterionLabelTime() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'labelTime': criterion.labelId,
    if (criterion.categoryId != null) 'categoryId': criterion.categoryId,
    'aggregation': criterion.aggregation.name,
    'window': _windowLabel(criterion.window),
    'targetHours': criterion.targetHours,
    'direction': criterion.direction.name,
    if (criterion.dailyTimeRange case final range?)
      'dailyTimeRange': {
        'startMinute': range.startMinute,
        'endMinute': range.endMinute,
      },
    'evidence':
        'tracked Lotti time entries carrying this label; '
        'matching entry markdown is supplied in signals',
  },
  GoalCriterionCheckInTime() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'checkInTime': true,
    'aggregation': criterion.aggregation.name,
    'window': _windowLabel(criterion.window),
    'targetMinutes': criterion.targetMinutes,
    'direction': criterion.direction.name,
    'evidence':
        "the time the user spent on this goal's own check-ins — "
        'recordings, written check-ins, or the time they corrected it to; '
        'what they said is in userVoice',
  },
  GoalCriterionAllOf() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'allOf': [
      for (final c in criterion.criteria) criterionJson(c, names: names),
    ],
  },
  GoalCriterionAnyOf() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'anyOf': [
      for (final c in criterion.criteria) criterionJson(c, names: names),
    ],
  },
  GoalCriterionAtLeastCount() => {
    'criterionId': criterion.criterionId,
    if (criterion.title != null) 'title': criterion.title,
    'atLeast': criterion.successes,
    'of': [
      for (final c in criterion.criteria) criterionJson(c, names: names),
    ],
  },
};

String _windowLabel(GoalWindow window) => switch (window) {
  GoalWindowDay() => 'day',
  GoalWindowRollingDays(:final count) => 'rolling $count days',
  GoalWindowCalendarWeek() => 'calendar week (Mon-Sun)',
  GoalWindowCalendarMonth() => 'calendar month',
};

String _factsBlock(Map<String, Object?> facts) =>
    'FACTS (deterministic, authoritative — restate, never recompute):\n'
    '```json\n${const JsonEncoder.withIndent('  ').convert(facts)}\n```';

String? _snoozedUntilIso(GoalNudgeEntity nudge) =>
    nudgeBannerSnoozedUntil(NudgeEntityView.of(nudge)!)?.toIso8601String();
