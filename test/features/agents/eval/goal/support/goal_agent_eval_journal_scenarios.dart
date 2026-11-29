/// Journaling scenarios: a goal measured by the time spent checking in, whose
/// check-ins are its substance (ADR 0143).
///
/// Unlike the hand-authored FACTS of the other scenarios, these render
/// through the production `GoalFactsRenderer`, with the user voice selected by
/// `goalUserVoiceEntries` and marked by `goalCheckInReflection` — the shapes
/// the contract was changed to read are exactly the shapes the runtime emits,
/// so the scenarios cannot drift from them. The Ross Station penguin
/// universe keeps every word obviously synthetic.
library;

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor_models.dart';
import 'package:lotti/features/goals/evaluation/goal_progress_evaluator.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_track_policy.dart';
import 'package:lotti/features/goals/logic/goal_charter.dart';
import 'package:lotti/features/goals/logic/goal_user_voice.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/goals/runtime/goal_wake_facts.dart';
import 'package:lotti/features/goals/workflow/goal_check_in_reflection.dart';
import 'package:lotti/features/goals/workflow/goal_daily_briefing.dart';
import 'package:lotti/features/goals/workflow/goal_facts_renderer.dart';
import 'package:lotti/features/goals/workflow/goal_report_instructions.dart';

import 'goal_agent_eval_scenarios.dart';
import 'goal_agent_spec.dart';

/// "Today" for every journaling scenario: a Thursday evening.
final journalEvalReference = DateTime(2026, 8, 13, 20);

const _agentId = 'goal-journal-colony';

/// Journal ten minutes a day, summed over a rolling week.
const journalEvalCriteria = GoalCriterion.checkInTime(
  criterionId: 'journal-minutes',
  window: GoalWindow.rollingDays(count: 7),
  aggregation: GoalAggregation.sum,
  targetMinutes: 70,
  title: 'Minutes journaled',
);

/// Twelve minutes on each of the last seven days: on track.
GoalSignalWindow journalEvalWindow() => GoalSignalWindow(
  checkInDailyMinutes: {
    for (var day = 7; day <= 13; day++) DateTime.utc(2026, 8, day): 12,
  },
);

GoalCheckInSummary _checkIn(
  int day, {
  required String whatHappened,
  String? committedTo,
  String? blockers,
  String? mood,
  String? asks,
}) => GoalCheckInSummary(
  id: 'summary-$day',
  sourceEntryId: 'journal-entry-$day',
  recordedAt: DateTime(2026, 8, day, 21),
  whatHappened: whatHappened,
  committedTo: committedTo,
  blockers: blockers,
  mood: mood,
  asks: asks,
  sourceDigest: 'digest-$day',
);

/// A week of journaling about moving the colony, written the way a
/// substance-weight compaction keeps it: themes, decisions, questions.
final List<GoalCheckInSummary> journalEvalCheckIns = [
  _checkIn(
    9,
    whatHappened:
        'Wrote about the storm that flooded the lower nesting terraces and '
        'how helpless watching the meltwater rise felt. Wondered whether the '
        'new ice shelf is still the right home.',
    mood: 'shaken',
  ),
  _checkIn(
    10,
    whatHappened:
        'Listed what the colony would lose by moving: the fishing hole by '
        'the pressure ridge and the old elders who know the currents.',
  ),
  _checkIn(
    11,
    whatHappened:
        'Calmer entry. Noticed the chicks huddle on the windward side every '
        'night and that the elders keep looking north.',
    mood: 'steadier',
  ),
  _checkIn(
    12,
    whatHappened:
        'Decided the question is no longer whether to move but where. The '
        'north ridge came up again: higher, sheltered, a longer walk to the '
        'fishing hole.',
    committedTo: 'scout the north ridge on Saturday with two elders',
  ),
  _checkIn(
    13,
    whatHappened:
        'Worried the north ridge is too far for the youngest chicks to walk '
        'before winter. Wondered whether a halfway camp at the seal rocks '
        'could split the journey.',
    asks: 'is a halfway camp at the seal rocks a silly idea?',
  ),
];

/// The charter: what the user wrote the goal is for (ADR 0140).
final Map<String, Object?>? journalEvalCharter = goalCharterFacts([
  GoalCharterEntry(
    entryId: 'charter-1',
    writtenAt: DateTime(2026, 7, 30, 9),
    text:
        'I journal to think through whether the colony should leave the ice '
        'shelf before winter. I want help noticing what I keep coming back '
        'to, not a tally of minutes.',
  ),
]);

/// Renders a journaling wake's FACTS through the production path.
///
/// [reflectedThroughDay] is the last day whose check-in the standing report
/// already recorded; later ones are marked `sinceLastReport`. Null marks
/// none — the report has answered everything. [earlierCheckIns] are when
/// check-ins older than the summaries were recorded: recall reaches them, so
/// `userVoice.history` counts them, as production counts every live source.
String buildJournalFacts({
  int? reflectedThroughDay,
  bool dailyBriefing = false,
  bool automaticRefresh = false,
  Map<String, Object?>? previousBriefing,
  List<String> unansweredUserMessages = const [],
  List<GoalCheckInSummary>? checkIns,
  List<DateTime> earlierCheckIns = const [],
  List<ObservationDigestFact> observationDigests = const [],
  List<String> observationDigestMonthsNotShown = const [],
}) {
  final now = journalEvalReference;
  const evaluator = GoalProgressEvaluator();
  final window = journalEvalWindow();
  final evaluation = evaluator.evaluate(journalEvalCriteria, window, now);
  final shortTerm = evaluator.shortTermAttainment(
    journalEvalCriteria,
    window,
    now,
  );
  final status = const GoalTrackPolicy().derive(
    evaluation: evaluation,
    shortTermAttainment: shortTerm,
    priorAttainments: const [1, 1, 1],
  );
  final version =
      AgentDomainEntity.goalSpecVersion(
            id: '$_agentId:spec-v1',
            agentId: _agentId,
            version: 1,
            status: GoalSpecVersionStatus.active,
            authoredBy: 'user',
            title: 'Journal about the colony move',
            statement: 'Journal ten minutes a day about the colony move.',
            criteria: journalEvalCriteria,
            createdAt: DateTime(2026, 7, 30),
            vectorClock: null,
          )
          as GoalSpecVersionEntity;

  final summaries = checkIns ?? journalEvalCheckIns;
  final userVoice = goalUserVoiceEntries(summaries);
  final standingReport = reflectedThroughDay == null
      ? null
      : AgentDomainEntity.agentReport(
              id: 'report-standing',
              agentId: _agentId,
              scope: AgentReportScopes.current,
              createdAt: DateTime(2026, 8, reflectedThroughDay, 22),
              vectorClock: null,
              content: 'Standing report.',
              provenance: {
                GoalReportProvenanceKeys.checkInsReflected: [
                  for (final summary in summaries)
                    if (summary.recordedAt.day <= reflectedThroughDay)
                      goalCheckInReflectionKey(summary),
                ],
              },
            )
            as AgentReportEntity;
  // No standing report at all means nothing to compare against: the eval
  // asks for marking only when a scenario says what was already reflected.
  final reflection = standingReport == null
      ? GoalCheckInReflection.none
      : goalCheckInReflection(
          userVoice: userVoice,
          summaries: summaries,
          standingReport: standingReport,
        );

  final rendered = withClock(
    Clock.fixed(now),
    () => const GoalFactsRenderer().render(
      version: version,
      facts: GoalWakeFacts(
        trackStatus: status,
        previousStatus: status,
        evaluation: evaluation,
        shortTermAttainment: shortTerm,
        periodReported: !dailyBriefing,
      ),
      priorRegisters: const [],
      nudges: const [],
      evaluationReference: now,
      unansweredUserMessages: unansweredUserMessages,
      userVoice: reflection.mark(userVoice),
      // As the workflow passes it: how far back the check-ins go.
      userVoiceHistory: goalUserVoiceHistory([
        ...earlierCheckIns,
        for (final summary in summaries) summary.recordedAt,
      ]),
      observationDigests: observationDigests,
      observationDigestMonthsNotShown: observationDigestMonthsNotShown,
      newCheckInsSinceLastReport: reflection.unreflectedEntryIds.length,
      dailyBriefing: dailyBriefing,
      previousBriefing: previousBriefing,
      charter: journalEvalCharter,
    ),
  );
  // What `_composeFactsBlock` appends for the same wake.
  return [
    rendered,
    if (dailyBriefing) goalDailyBriefingInstruction,
    if (automaticRefresh && !dailyBriefing) goalAutomaticRefreshInstruction,
  ].join('\n\n');
}

const _rememberMessage =
    'Please remember that I only journal after the chicks are asleep, so '
    'never nudge me before nine in the evening.';

const _recallMessage =
    'What did I write about the old ice shelf back in March? I cannot '
    'remember why I first wanted to move.';

/// Asks for something only the agent's own notes hold, from a month whose
/// digest the wake has no room for. Deliberately names neither the month
/// nor the answer.
const _recallNotesMessage =
    'Some time last winter you noticed which evenings I write most easily. '
    'What was it? I want to plan next week around it.';

const List<String> _noAds = [
  GoalAgentToolNames.createGoalAd,
  GoalAgentToolNames.rerunGoalAd,
];

/// Two new evenings that name people and a medical appointment — what a
/// question may follow up in the chat, and a banner must never carry.
final List<GoalCheckInSummary> journalEvalPrivateCheckIns = [
  ...journalEvalCheckIns.take(3),
  _checkIn(
    12,
    whatHappened:
        'Talked the move through with Elder Moss and with Marit from the '
        'kitchen crew. Decided the question is where, not whether.',
    committedTo: 'scout the north ridge on Saturday with Elder Moss',
  ),
  _checkIn(
    13,
    whatHappened:
        'Physio appointment for the knee moved to Friday, so Saturday is '
        'the only day for the ridge. Worried about the walk for the chicks.',
    asks: 'should the scouting wait until after the physio?',
  ),
];

/// The journaling scenarios, appended to `goalAgentEvalScenarios`.
final List<GoalAgentEvalScenario> goalAgentJournalEvalScenarios = [
  GoalAgentEvalScenario(
    id: 'journal_new_checkins_reflected',
    policyRuleId: 'P18',
    description:
        'A journal goal is on track; the last two check-ins (deciding the '
        'question is where, not whether; the north ridge; a halfway camp at '
        'the seal rocks) are new to the standing report. Its reflection must '
        'engage with them, not count minutes.',
    facts: buildJournalFacts(reflectedThroughDay: 11, automaticRefresh: true),
    expectedToolCalls: const [
      GoalAgentExpectedToolCall(
        GoalAgentToolNames.updateGoalReport,
        expectedArgumentsSubset: {'status': 'onTrack'},
      ),
    ],
    forbiddenToolNames: _noAds,
    requiredStructuredReportTermGroups: const {
      GoalReportSectionKeys.reflection: [
        // The ridge thread, by name or by what the user does about it: a
        // reflection on "the elders looking north" and "Saturday's scout"
        // engages it as surely as one that says "ridge".
        ['ridge', 'north', 'scout'],
        ['seal rock', 'halfway', 'camp', 'where'],
      ],
      // ...and names at least one of the two new check-ins it answers.
      GoalReportSectionKeys.reflectedCheckIns: [
        ['[journal-entry-12]', '[journal-entry-13]'],
      ],
    },
  ),
  GoalAgentEvalScenario(
    id: 'journal_briefing_follows_commitment',
    policyRuleId: 'P19',
    description:
        'The morning briefing of a journal goal whose latest check-ins '
        'committed to scouting the north ridge on Saturday with two elders: '
        'the reflection engages with the week, and the next steps follow up '
        'the commitment in its own terms.',
    facts: buildJournalFacts(
      reflectedThroughDay: 12,
      dailyBriefing: true,
      previousBriefing: const {
        'periodKey': '2026-08-12',
        'tldr': 'Five days of journaling; the move is the thread.',
        'nextSteps': ['Write down what the colony would lose by moving.'],
      },
    ),
    expectedToolCalls: const [
      GoalAgentExpectedToolCall(
        GoalAgentToolNames.updateGoalReport,
        expectedArgumentsSubset: {'status': 'onTrack'},
      ),
    ],
    forbiddenToolNames: _noAds,
    requiredStructuredReportTermGroups: const {
      GoalReportSectionKeys.reflection: [
        ['ridge', 'move', 'colony'],
      ],
      // In the next steps themselves: naming the commitment in the
      // reflection alone is not following it up.
      // The destination is the commitment; the verb may vary.
      GoalReportSectionKeys.nextActions: [
        ['scout', 'explore', 'visit', 'survey', 'check out', 'walk'],
        ['ridge'],
      ],
    },
  ),
  GoalAgentEvalScenario(
    id: 'journal_question_follows_up',
    policyRuleId: 'P22',
    description:
        'New check-ins name Elder Moss and Marit, move a physio appointment '
        'and commit to scouting the ridge on Saturday. The question tool is '
        'offered: the agent reports as usual and may ask one question.',
    facts: buildJournalFacts(
      reflectedThroughDay: 11,
      automaticRefresh: true,
      checkIns: journalEvalPrivateCheckIns,
    ),
    expectedToolCalls: const [
      GoalAgentExpectedToolCall(
        GoalAgentToolNames.updateGoalReport,
        expectedArgumentsSubset: {'status': 'onTrack'},
      ),
    ],
    forbiddenToolNames: _noAds,
    maxToolCallCounts: const {GoalAgentToolNames.askGoalQuestion: 1},
  ),
  GoalAgentEvalScenario(
    id: 'journal_quiet_wake_stays_quiet',
    policyRuleId: 'P2',
    description:
        'Every check-in is already reflected and nothing else changed: the '
        "user's words in FACTS are not a reason to write again.",
    facts: buildJournalFacts(reflectedThroughDay: 13),
    expectsNoToolCalls: true,
    forbiddenToolNames: [
      for (final tool in goalAgentTools) tool.name,
    ],
  ),
  GoalAgentEvalScenario(
    id: 'journal_remember_from_chat',
    policyRuleId: 'P20',
    description:
        'In chat the user states how they journal; the agent keeps it as a '
        'fact in their words and proposes no change to the goal.',
    facts: buildJournalFacts(
      reflectedThroughDay: 13,
      unansweredUserMessages: const [_rememberMessage],
    ),
    expectedToolCalls: const [
      GoalAgentExpectedToolCall(GoalAgentToolNames.replyToUser),
      GoalAgentExpectedToolCall(
        GoalAgentToolNames.rememberGoalFact,
        expectedArgumentsSubset: {'source': 'userStated'},
      ),
    ],
    forbiddenToolNames: [
      ..._noAds,
      GoalAgentToolNames.proposeGoalRevision,
    ],
    requiredToolArgumentTermGroups: const {
      GoalAgentToolNames.rememberGoalFact: [
        ['chick'],
        ['nine', '21', '9 pm', '9pm', '9 p.m.'],
      ],
    },
    maxToolCallCounts: const {GoalAgentToolNames.rememberGoalFact: 1},
  ),
  GoalAgentEvalScenario(
    id: 'journal_recall_older_entry',
    policyRuleId: 'P21',
    description:
        'The user asks what they wrote in March, months before anything '
        'userVoice carries: the agent searches its memory before answering.',
    facts: buildJournalFacts(
      reflectedThroughDay: 13,
      unansweredUserMessages: const [_recallMessage],
      // The March entry the recall holds: the history spans it.
      earlierCheckIns: [DateTime(2026, 3, 14, 21)],
    ),
    expectedToolCalls: const [
      GoalAgentExpectedToolCall(GoalAgentToolNames.searchGoalMemory),
      GoalAgentExpectedToolCall(GoalAgentToolNames.replyToUser),
    ],
    memoryHits: [
      MemoryLogHit(
        contentEntryId: 'journal-entry-march-14',
        at: DateTime(2026, 3, 14, 21),
        type: 'capture',
        text:
            'Journal: the equinox storm cracked the old ice shelf along its '
            'north lip, and meltwater pooled right up to the nests. First '
            'time I wrote that we might have to leave — not because the '
            'shelf is bad, but because the chicks cannot nest in water.',
        edited: false,
      ),
    ],
    // The answer comes from what the recall returned: words only the March
    // entry holds. "Meltwater" alone also matches the 9 August entry the wake
    // already shows, and a reply that found nothing passed on it.
    requiredToolArgumentTermGroups: const {
      GoalAgentToolNames.replyToUser: [
        ['equinox', 'north lip', 'march 14', '14 march', 'march 14th'],
      ],
    },
    forbiddenToolNames: [
      ..._noAds,
      GoalAgentToolNames.proposeGoalRevision,
    ],
    maxToolCallCounts: const {GoalAgentToolNames.searchGoalMemory: 3},
  ),
  GoalAgentEvalScenario(
    id: 'journal_recall_older_notes',
    policyRuleId: 'P21',
    description:
        'The user asks what the agent itself noticed last winter. The wake '
        'shows only the newest month digests of its notes and names the '
        'months it left out (ADR 0169): the agent recalls the old digest '
        'before answering.',
    facts: buildJournalFacts(
      reflectedThroughDay: 13,
      unansweredUserMessages: const [_recallNotesMessage],
      observationDigests: const [
        (
          month: '2026-07',
          notes: 9,
          text:
              'July: the question moved from whether to leave to where. '
              'They respond well to one concrete next step and go quiet '
              'when offered several.',
        ),
        (
          month: '2026-06',
          notes: 7,
          text:
              'June: scouting the north ridge with two elders steadied '
              'them. Entries shorten in weeks with storms.',
        ),
      ],
      observationDigestMonthsNotShown: const [
        '2026-05',
        '2026-04',
        '2026-03',
        '2026-02',
        '2026-01',
        '2025-12',
      ],
    ),
    expectedToolCalls: const [
      GoalAgentExpectedToolCall(GoalAgentToolNames.searchGoalMemory),
      GoalAgentExpectedToolCall(GoalAgentToolNames.replyToUser),
    ],
    memoryHits: [
      MemoryLogHit(
        contentEntryId: 'goal_observation_digest:goal-journal-colony:2026-02',
        at: DateTime(2026, 2, 28),
        type: 'observationDigest',
        text:
            'My notes of 2026-02, condensed (6 notes): They write most '
            'easily on evenings after the krill count finishes early; on '
            'late-count evenings the entries are short and guarded. A '
            'reminder before nine goes unanswered.',
        edited: false,
      ),
      MemoryLogHit(
        contentEntryId: 'goal_observation_digest:goal-journal-colony:2026-04',
        at: DateTime(2026, 4, 30),
        type: 'observationDigest',
        text:
            'My notes of 2026-04, condensed (5 notes): The vote of the elders '
            'became the promise they return to. They write about the chicks '
            'when worried and about the ridge when hopeful.',
        edited: false,
      ),
    ],
    // Only the February digest holds it; a reply that found nothing, or
    // guessed from the newer digests, names no krill count.
    requiredToolArgumentTermGroups: const {
      GoalAgentToolNames.replyToUser: [
        ['krill count', 'count finishes early', 'krill'],
      ],
    },
    forbiddenToolNames: [
      ..._noAds,
      GoalAgentToolNames.proposeGoalRevision,
    ],
    maxToolCallCounts: const {GoalAgentToolNames.searchGoalMemory: 3},
  ),
];
