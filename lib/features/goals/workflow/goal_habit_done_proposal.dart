import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';

/// The goal agent's proposal to mark one habit of its goal done for one day
/// the user said they did it on (ADR 0201): recorded only once the user
/// accepts it on the goal page.
typedef GoalHabitDoneProposal = ({
  String criterionId,
  String habitId,
  String title,
  DateTime day,
});

/// The tool the proposal travels under — as a tool call, and as the pending
/// change item the user decides.
const goalHabitDoneToolName = 'propose_goal_habit_done';

/// How many decided proposals the habit days read back for refusals: the
/// ledger's change-set fetch limit, far past what four days can hold.
const goalHabitLedgerDecisions = 200;

/// What a habit holds over the days read, by calendar day
/// (`GoalWindow.dayUtc`): what it recorded, and the days it takes no
/// completion for at all (before it started, after it ended, inactive).
typedef GoalHabitRecorded = ({
  Map<DateTime, HabitCompletionType> outcomes,
  Set<DateTime> closed,
  bool isMedicine,
});

/// Reads what a goal's habits hold, by habit id, for the days from [from]
/// through [to].
typedef GoalHabitOutcomeReader =
    Future<Map<String, GoalHabitRecorded>> Function(
      Set<String> habitIds, {
      required DateTime from,
      required DateTime to,
    });

/// What a habit holds for a day, as the agent reads it in `habitDays`. Only
/// an [open] day may be proposed.
abstract final class GoalHabitDayStatus {
  static const open = 'open';
  static const done = 'done';
  static const skipped = 'skipped';
  static const missed = 'missed';

  /// A proposal for the day waits for the user.
  static const proposed = 'proposed';

  /// The user declined a proposal for the day: it is not asked again.
  static const declined = 'declined';

  /// The habit takes no completion for the day: it had not started, had
  /// ended, or is switched off.
  static const closed = 'closed';
}

/// The days of [proposals] the agent already asked about, by habit id and
/// day key: one that waits for the user, or that the user declined.
Map<(Object?, Object?), String> goalHabitDaysAsked(
  Iterable<LedgerEntry> proposals,
) => {
  for (final entry in proposals)
    if (entry.toolName == goalHabitDoneToolName)
      (entry.args['habitId'], entry.args['day']): ?switch (entry.status) {
        ChangeItemStatus.pending ||
        ChangeItemStatus.deferred => GoalHabitDayStatus.proposed,
        ChangeItemStatus.rejected => GoalHabitDayStatus.declined,
        _ => null,
      },
};

/// One habit of a goal over the days a check-off may be proposed for.
typedef GoalHabitDaysOf = ({
  String habitId,
  String title,
  Map<String, String> days,
  bool isMedicine,
});

/// How the coach speaks of a medicine (ADR 0208).
const goalMedicinePolicy =
    'Taken or skipped as prescribed. A skipped dose is not a failure and is '
    'never made up. Never suggest starting, stopping or changing it: that is '
    'for their doctor.';

/// A goal's habits over today and the [goalCheckInBackfillDays] before it:
/// the `habitDays` FACTS section, and what a `propose_goal_habit_done` call
/// is checked against, so the agent can only propose what it was shown.
class GoalHabitDays {
  const new(this.byCriterionId);

  /// Each habit leaf of the goal's criteria, by its criterion id.
  final Map<String, GoalHabitDaysOf> byCriterionId;

  /// The FACTS section: newest day first, each with its
  /// [GoalHabitDayStatus].
  Map<String, Object?> toFacts() => {
    for (final MapEntry(key: criterionId, value: habit)
        in byCriterionId.entries)
      criterionId: {
        'title': habit.title,
        if (habit.isMedicine) 'medicine': goalMedicinePolicy,
        'days': habit.days,
      },
  };

  /// The proposal in a `propose_goal_habit_done` call's [args], or the error
  /// to answer the model with.
  ({GoalHabitDoneProposal? proposal, String? error}) parse(
    Map<String, dynamic> args,
  ) {
    final criterionId = args['criterionId'];
    final habit = byCriterionId[criterionId];
    if (criterionId is! String || habit == null) {
      return (
        proposal: null,
        error:
            'Error: "criterionId" must be a habit of this goal from FACTS '
            'habitDays: ${byCriterionId.keys.join(', ')}. A habit that is '
            'not listed cannot be marked done from here: tell the user so.',
      );
    }
    final day = parseGoalDay(args['day']);
    final status = day == null ? null : habit.days[goalDayKey(day)];
    if (day == null || status == null) {
      return (
        proposal: null,
        error:
            'Error: "day" must be one of the days FACTS habitDays lists '
            'for $criterionId, as YYYY-MM-DD: ${habit.days.keys.join(', ')}.',
      );
    }
    if (status != GoalHabitDayStatus.open) {
      return (
        proposal: null,
        error:
            'Error: ${goalDayKey(day)} is "$status" for $criterionId, not '
            'open. Nothing is proposed for it.',
      );
    }
    return (
      proposal: (
        criterionId: criterionId,
        habitId: habit.habitId,
        title: habit.title,
        day: day,
      ),
      error: null,
    );
  }
}

/// The habit leaves of [criteria], by criterion id.
Map<String, GoalCriterionHabit> goalHabitCriteria(GoalCriterion criteria) {
  final habits = <String, GoalCriterionHabit>{};
  void visit(GoalCriterion node) {
    switch (node) {
      case final GoalCriterionHabit habit:
        habits[habit.criterionId] = habit;
      case GoalCriterionAllOf(:final criteria) ||
          GoalCriterionAnyOf(:final criteria) ||
          GoalCriterionAtLeastCount(:final criteria):
        criteria.forEach(visit);
      case GoalCriterionUnsupported() ||
          GoalCriterionMetric() ||
          GoalCriterionMeasurable() ||
          GoalCriterionCategoryTime() ||
          GoalCriterionLabelTime() ||
          GoalCriterionCheckInTime():
    }
  }

  visit(criteria);
  return habits;
}

/// The goal's habits over the days ending [now]. [recorded] is what each
/// holds, by habit id; [names] names a criterion authored without a title;
/// [proposals] are the agent's earlier ones, so a day that waits for the
/// user, or that the user declined, is not open to be asked again. A day
/// with an outcome says so even when the habit is closed for it since.
GoalHabitDays goalHabitDays({
  required GoalCriterion criteria,
  required Map<String, GoalHabitRecorded> recorded,
  required Map<String, String> names,
  required Iterable<LedgerEntry> proposals,
  required DateTime now,
}) {
  final asked = goalHabitDaysAsked(proposals);
  return GoalHabitDays({
    for (final MapEntry(key: criterionId, value: habit) in goalHabitCriteria(
      criteria,
    ).entries)
      criterionId: (
        habitId: habit.habitId,
        title: habit.title ?? names[habit.habitId] ?? criterionId,
        isMedicine: recorded[habit.habitId]?.isMedicine ?? false,
        days: {
          for (final day in goalCheckInDayChoices(now))
            goalDayKey(day): switch (recorded[habit.habitId]
                ?.outcomes[GoalWindow.dayUtc(day)]) {
              HabitCompletionType.success => GoalHabitDayStatus.done,
              HabitCompletionType.skip => GoalHabitDayStatus.skipped,
              HabitCompletionType.fail => GoalHabitDayStatus.missed,
              HabitCompletionType.open || null =>
                recorded[habit.habitId]?.closed.contains(
                          GoalWindow.dayUtc(day),
                        ) ??
                        false
                    ? GoalHabitDayStatus.closed
                    : asked[(habit.habitId, goalDayKey(day))] ??
                          GoalHabitDayStatus.open,
            },
        },
      ),
  });
}

/// The arguments the pending change item stores for [proposal]. The habit is
/// named by its own id: the day stays markable when the goal's criteria are
/// revised before the user decides.
Map<String, dynamic> goalHabitDoneArgs(GoalHabitDoneProposal proposal) => {
  'habitId': proposal.habitId,
  'day': goalDayKey(proposal.day),
  'title': proposal.title,
};

/// The tool a wake is offered when FACTS carry `habitDays`.
const AgentToolDefinition goalHabitDoneTool = AgentToolDefinition(
  name: goalHabitDoneToolName,
  // The system prompt is at its size cap, so the rules live here.
  description:
      'Propose marking one habit of this goal done for one day the user '
      'says they did it on: in the message you are answering, or in a '
      'userVoice entry (its aboutLocalDays, else the day it was '
      'recorded). Only for a day FACTS habitDays lists as "open" for that '
      'criterionId; on a "closed" day the habit does not run, so say that '
      'and propose nothing. One call per habit and day; several calls when they '
      'name several days. It is recorded only once the user accepts it on '
      'the goal page, so never say it is recorded. When they say they did '
      'it but not unmistakably on which day, do not guess a day: ask them '
      'which day. A habit that habitDays does not list cannot be marked '
      'done from here; say so rather than implying it was.',
  parameters: {
    'type': 'object',
    'additionalProperties': false,
    'properties': {
      'criterionId': {
        'type': 'string',
        'description': 'The habit, by its criterionId in FACTS habitDays.',
      },
      'day': {
        'type': 'string',
        'description': 'The day it was done, YYYY-MM-DD, from habitDays.',
      },
    },
    'required': ['criterionId', 'day'],
  },
);
