import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';

/// The goal agent's proposal of the one next step toward its goal (ADR
/// 0194): a task the user accepts or declines on the goal page.
typedef GoalNextStepProposal = ({String title, DateTime? due});

/// The tool the proposal travels under — as a tool call, and as the pending
/// change item the user decides.
const goalNextStepToolName = 'propose_goal_next_step';

/// The longest title a proposed next step may carry, in characters.
const goalNextStepTitleLimit = 120;

/// A `YYYY-MM-DD` day, or null for anything else — an impossible date such
/// as the 31st of February included.
DateTime? parseGoalNextStepDay(Object? value) => parseGoalDay(value);

/// The proposal in a `propose_goal_next_step` call's [args], or the error to
/// answer the model with.
({GoalNextStepProposal? proposal, String? error}) parseGoalNextStep(
  Map<String, dynamic> args,
) {
  final rawTitle = args['title'];
  final title = rawTitle is String ? rawTitle.trim() : '';
  if (title.isEmpty || title.length > goalNextStepTitleLimit) {
    return (
      proposal: null,
      error:
          'Error: "title" must be one short action, at most '
          '$goalNextStepTitleLimit characters.',
    );
  }
  final rawDue = args['due'];
  final due = parseGoalNextStepDay(rawDue);
  if (rawDue != null && due == null) {
    return (
      proposal: null,
      error: 'Error: "due" must be a valid YYYY-MM-DD date, or left out.',
    );
  }
  return (proposal: (title: title, due: due), error: null);
}

/// The arguments the pending change item stores for [proposal].
Map<String, dynamic> goalNextStepArgs(GoalNextStepProposal proposal) => {
  'title': proposal.title,
  if (proposal.due case final due?)
    'due': due.toIso8601String().substring(0, 10),
};

/// Whether a wake may propose a next step: only while the goal has none
/// open ([work] is its `work` FACTS section) or the user is [asking], and
/// no earlier proposal still waits for the user in [pending]. Rationed on the wire, like the question
/// tool, rather than forbidden in prose.
bool goalNextStepAllowed({
  required Map<String, Object?>? work,
  required Iterable<ChangeSetEntity> pending,
  bool asking = false,
}) =>
    work != null &&
    (asking || work['nextStep'] == null) &&
    !pending.any(
      (set) => set.items.any(
        (item) =>
            item.toolName == goalNextStepToolName &&
            item.status == ChangeItemStatus.pending,
      ),
    );
