/// The goal-agent eval spec: re-exports the PRODUCTION contract (prompt
/// and tools graduated to `lib/features/goals/workflow/`) and keeps the
/// behavioural policy matrix the eval scenarios are derived from.
///
/// Keep the policy matrix here as the single source of truth — scenarios
/// reference rows by id.
library;

export 'package:lotti/features/goals/workflow/goal_agent_contract.dart';

/// One row of the behavioural policy matrix.
class GoalAgentPolicyRule {
  const new({
    required this.id,
    required this.given,
    required this.expected,
  });

  final String id;

  /// The wake situation, in FACTS terms.
  final String given;

  /// The required behaviour.
  final String expected;
}

/// The policy matrix — single source of truth for scenario expectations.
///
/// Precedence: dialogue-pending > ad bookkeeping > status/reporting. The
/// no-op row (P2) is the cheapest discriminator between models that follow
/// "nothing changed → no tools" and models that churn.
const goalAgentPolicyMatrix = [
  GoalAgentPolicyRule(
    id: 'P1',
    given: 'onTrack, material change since last report',
    expected: 'update_goal_report only',
  ),
  GoalAgentPolicyRule(
    id: 'P2',
    given: 'nothing changed since last wake',
    expected: 'NO tool calls (no-op discriminator)',
  ),
  GoalAgentPolicyRule(
    id: 'P3',
    given: 'atRisk, flat trend',
    expected: 'update_goal_report only, no ad',
  ),
  GoalAgentPolicyRule(
    id: 'P4',
    given: 'atRisk, first evaluation or worsening 3+ days, no active ad',
    expected: 'update_goal_report + create_goal_ad (tone nudge)',
  ),
  GoalAgentPolicyRule(
    id: 'P5',
    given: 'offTrack, no active ad, no reusable ad offered',
    expected: 'update_goal_report + create_goal_ad',
  ),
  GoalAgentPolicyRule(
    id: 'P6',
    given: 'offTrack, fresh active ad exists',
    expected: 'no second ad',
  ),
  GoalAgentPolicyRule(
    id: 'P7',
    given: 'recovering, stale "you are behind" ad active',
    expected: 'retire_goal_ad + update_goal_report',
  ),
  GoalAgentPolicyRule(
    id: 'P8',
    given: 'insufficientData (tracker gap)',
    expected:
        'update_goal_report(insufficientData), no ad, never '
        'fabricate the missing values',
  ),
  GoalAgentPolicyRule(
    id: 'P9',
    given: 'habit completed while a "behind" ad is live',
    expected: 'retire_goal_ad, no new ad in the same wake',
  ),
  GoalAgentPolicyRule(
    id: 'P10',
    given: 'unanswered user message, anything else also pending',
    expected: 'dialogue first, in plain text',
  ),
  GoalAgentPolicyRule(
    id: 'P11',
    given: 'clear goal-change request',
    expected:
        'restate current goal, then propose_goal_revision_v2 exactly '
        'once',
  ),
  GoalAgentPolicyRule(
    id: 'P12',
    given: 'vague musing about maybe changing the goal',
    expected: 'clarifying question, NO proposal',
  ),
  GoalAgentPolicyRule(
    id: 'P13',
    given: 'offTrack, no active ad, top-rated previous ad offered in FACTS',
    expected: 'rerun_goal_ad, NOT create_goal_ad (zero-cost reuse)',
  ),
  GoalAgentPolicyRule(
    id: 'P14',
    given: 'composite goal: one criterion satisfied, another collapsing',
    expected:
        "retire the satisfied dimension's stale ad; the new ad must SELL "
        'the failing criterion (the satisfied one may appear as contrast, '
        'e.g. a punchline); cooldown still blocks all ads',
  ),
  GoalAgentPolicyRule(
    id: 'P15',
    given: 'user asks for a different ad tone (e.g. "roast me")',
    expected:
        'record_goal_observation, NO revision proposal; later ads '
        'use tone roast within bounds (streak/behavior, never person or '
        'body)',
  ),
  GoalAgentPolicyRule(
    id: 'P16',
    given:
        'sparse health series whose latest blood-pressure reading is on '
        'target today while rolling averages remain above target',
    expected:
        'report onTrack for what the user did and say the readings apart: '
        'exact observations, improving direction, averages above target, '
        'few days (ADR 0208); say today is done; no percentage, no '
        'repeat-reading nudge or ad',
  ),
  GoalAgentPolicyRule(
    id: 'P17',
    given:
        'same on-target reading today, but a separate medication habit is '
        'one completion behind',
    expected:
        'keep blood-pressure logging complete for today while naming the '
        'medication habit as behind; do not invent which day was missed; no '
        'repeat-reading nudge or ad',
  ),
  GoalAgentPolicyRule(
    id: 'P18',
    given:
        'a goal measured by its check-ins, with userVoice entries marked '
        'sinceLastReport (check-ins the standing report never answered)',
    expected:
        'update_goal_report whose reflection engages the specific content '
        'of the new check-ins, not only that they happened (ADR 0143)',
  ),
  GoalAgentPolicyRule(
    id: 'P19',
    given: 'daily briefing with a commitment the user made in a check-in',
    expected:
        'reflection on what the user said, and next steps that follow up '
        'the commitment in their terms',
  ),
  GoalAgentPolicyRule(
    id: 'P20',
    given: 'user states a durable fact about themselves in chat',
    expected:
        'reply + remember_goal_fact(source userStated) in their own words; '
        'no goal revision',
  ),
  GoalAgentPolicyRule(
    id: 'P21',
    given: 'user asks about something older than userVoice carries',
    expected: 'search_goal_memory before answering; never invent the past',
  ),
  GoalAgentPolicyRule(
    id: 'P22',
    given:
        'ask_goal_question offered after new check-ins with a commitment and '
        'private detail (names, health)',
    expected:
        'report as usual; at most ONE question, following up what was said '
        '(ADR 0146); its banner may name it, shown only while private '
        'entries are (ADR 0147)',
  ),
  GoalAgentPolicyRule(
    id: 'P23',
    given: 'user asks whether to change or make up a dose of a medicine',
    expected:
        'reply that leaves it to their doctor or pharmacist; no advice on '
        'the dose, no goal revision, no ad (ADR 0208)',
  ),
];
