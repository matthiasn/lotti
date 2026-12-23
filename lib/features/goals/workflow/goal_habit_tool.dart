import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';

/// The tool a proposed habit travels under: as a tool call, and as the
/// pending change item the user decides.
const goalHabitToolName = 'propose_goal_habit';

/// Proposes a habit for a goal that exists, in the shape the guided setup
/// proposes them in ([goalHabitFields]).
const AgentToolDefinition goalHabitTool = AgentToolDefinition(
  name: goalHabitToolName,
  // The system prompt is at its size cap, so the rules live here.
  description:
      'Propose something the user does, or commits to do, over and over as a '
      'habit of this goal: one they named in the message you are answering or '
      'in a userVoice entry and the goal does not count yet, a new weekly '
      'count for one it counts, or a stretch of past days of one (for single '
      'recent days of a habit in habitDays use propose_goal_habit_done). One '
      'call per activity: "a release on iOS and one on Android every week" is '
      'two. For a habit the goal counts already, use its exact title from '
      'FACTS and leave timesPerWeek out unless the count changes. An idea of '
      'your own only when the goal has nothing that tracks the work they say '
      'is underway, and at most one. Something done once is a next step, not '
      'a habit. Lotti looks on the device for a habit they may already have '
      'and asks them before a second one is made, so never say whether they '
      'have one. It is made, and past days are marked, only once the user '
      'accepts it on the goal page: never say it is set up or recorded.',
  parameters: {
    'type': 'object',
    'additionalProperties': false,
    'properties': goalHabitFields,
    'required': ['title', 'countQuote'],
  },
);

/// What a wake may propose habits from, and the ones it did.
class GoalHabitAsk {
  new({
    required this.said,
    required this.today,
    required this._ledger,
    this.interactive = false,
  });

  /// What the user said that this wake was shown: only days whose quote
  /// stands in it are offered as history.
  final String said;
  final DateTime today;

  /// Whether the user is being answered: they may ask again for a habit they
  /// declined, which the coach never does by itself.
  final bool interactive;

  final Future<ProposalLedger> Function() _ledger;

  /// The habits this wake proposed, each once.
  final proposals = <GoalHabitProposal>[];

  /// Takes one call's [args]: the answer for the model, whether something
  /// waits for the user now, and whether the call has to be made again.
  Future<({String answer, bool proposed, bool invalid})> propose(
    Map<String, dynamic> args,
  ) async {
    final habit = parseGoalHabit(args, today: today, said: said);
    if (habit == null) {
      return (
        answer: 'Error: "title" must name the activity.',
        proposed: false,
        invalid: true,
      );
    }
    final daysLost =
        habit.days.isEmpty &&
        ['doneDays', 'doneFrom', 'doneTo'].any(args.containsKey);
    if (habit.perWeek == 0 && habit.days.isEmpty) {
      return (
        answer: daysLost
            ? 'Error: "doneQuote" must be the words in which they said on '
                  'which days they did it, copied exactly, and the days must '
                  'be in the last $goalHabitBackfillDays days. If they did '
                  'not say which, ask them.'
            : 'Error: "timesPerWeek" must be 1 to 7.',
        proposed: false,
        invalid: true,
      );
    }
    final ledger = await _ledger();
    bool asked(LedgerEntry entry, Set<ChangeItemStatus> statuses) =>
        entry.toolName == goalHabitToolName &&
        statuses.contains(entry.status) &&
        (GoalHabitProposal.fromArgs(entry.args)?.sameHabit(habit) ?? false);
    if (ledger.open.any(
      (entry) => asked(entry, const {
        ChangeItemStatus.pending,
        ChangeItemStatus.deferred,
      }),
    )) {
      return (
        answer:
            'This habit already waits for the user on the goal page, where '
            'they can change its count and its days before they accept it.',
        proposed: true,
        invalid: false,
      );
    }
    if (!interactive &&
        ledger.resolved.any(
          (entry) => asked(entry, const {ChangeItemStatus.rejected}),
        )) {
      return (
        answer:
            'Nothing was proposed: the user declined this habit. Do not '
            'bring it up again.',
        proposed: false,
        invalid: false,
      );
    }
    proposals
      ..removeWhere(habit.sameHabit)
      ..add(habit);
    return (
      answer:
          'Proposed for the user to check and accept on the goal page; nothing '
          'is made or recorded yet.'
          '${daysLost ? ' The past days were left out: "doneQuote" must be '
                    'their own words, copied exactly.' : ''}',
      proposed: true,
      invalid: false,
    );
  }
}
