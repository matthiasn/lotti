import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/ai/backfill/inference_backfill.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Compact taxonomy of proposal kinds used by the AI card. Drives the
/// chip color/label, the activity-row icon, and the activity-row color.
/// Internal to the `ai_summary_card` library — exposed via the card's
/// barrel so its sibling row widgets can share one source of truth.
enum ProposalKind {
  add,
  update,
  remove,
  priority,
  estimate,
  status,
  label,
  due,
  task,

  /// Running inference an entry is missing — image analysis, transcription
  /// or a recording summary.
  media,

  /// A note the agent wrote for the user to add as their own — an event's
  /// account of what happened.
  note,

  /// A habit to add or change, or marked done for a day, on a goal's card.
  habit,
}

class KindMeta {
  const new({required this.label});

  final String label;
}

/// Resolves the proposal kind from a tool name. Tool names ending up in
/// the agent's change-set ledger come from
/// [`TaskAgentToolNames`](../tools/agent_tool_registry.dart); this maps
/// each one onto the closest visual kind.
ProposalKind resolveKind(String toolName, Map<String, dynamic> args) {
  if (InferenceBackfillKind.fromToolName(toolName) != null) {
    return ProposalKind.media;
  }
  switch (toolName) {
    case 'create_and_link_task':
    case EventAgentToolNames.suggestFollowUpTask:
      return ProposalKind.task;
    case EventAgentToolNames.suggestPerson:
      return ProposalKind.add;
    case EventAgentToolNames.suggestNote:
      return ProposalKind.note;
    case 'propose_goal_habit_done':
    case 'propose_goal_habit':
      return ProposalKind.habit;
    case TaskAgentToolNames.addMultipleChecklistItems:
    case TaskAgentToolNames.addChecklistItem:
    case TaskAgentToolNames.createFollowUpTask:
    case TaskAgentToolNames.createTimeEntry:
    case TaskAgentToolNames.migrateChecklistItems:
    case TaskAgentToolNames.migrateChecklistItem:
    case TaskAgentToolNames.linkTask:
    case TaskAgentToolNames.linkPullRequest:
    case TaskAgentToolNames.proposeDocument:
    case TaskAgentToolNames.createTaskProject:
      return ProposalKind.add;
    case TaskAgentToolNames.updateChecklistItems:
    case TaskAgentToolNames.updateChecklistItem:
    case TaskAgentToolNames.updateTimeEntry:
    case TaskAgentToolNames.updateRunningTimer:
    case TaskAgentToolNames.setTaskTitle:
      return ProposalKind.update;
    case TaskAgentToolNames.updateTaskPriority:
      return ProposalKind.priority;
    case TaskAgentToolNames.updateTaskEstimate:
      return ProposalKind.estimate;
    case TaskAgentToolNames.setTaskStatus:
      return ProposalKind.status;
    case TaskAgentToolNames.assignTaskLabels:
    case TaskAgentToolNames.assignTaskLabel:
      return ProposalKind.label;
    case TaskAgentToolNames.updateTaskDueDate:
      return ProposalKind.due;
    case TaskAgentToolNames.retractSuggestions:
      return ProposalKind.remove;
    default:
      return ProposalKind.update;
  }
}

/// Whether [toolName] with [args] proposes closing the task as DONE.
bool isDoneProposal(String toolName, Map<String, dynamic> args) =>
    toolName == TaskAgentToolNames.setTaskStatus &&
    args['status'].toString().trim().toUpperCase() == 'DONE';

/// Resolves the localized taxonomy label for [kind].
KindMeta kindMeta(BuildContext context, ProposalKind kind) {
  final messages = context.messages;
  switch (kind) {
    case ProposalKind.task:
      return KindMeta(label: messages.entryTypeLabelTask);
    case ProposalKind.add:
      return KindMeta(
        label: messages.aiCardProposalKindAdd,
      );
    case ProposalKind.update:
      return KindMeta(
        label: messages.aiCardProposalKindUpdate,
      );
    case ProposalKind.remove:
      return KindMeta(
        label: messages.aiCardProposalKindRemove,
      );
    case ProposalKind.priority:
      return KindMeta(
        label: messages.aiCardProposalKindPriority,
      );
    case ProposalKind.estimate:
      return KindMeta(
        label: messages.aiCardProposalKindEstimate,
      );
    case ProposalKind.status:
      return KindMeta(
        label: messages.aiCardProposalKindStatus,
      );
    case ProposalKind.label:
      return KindMeta(
        label: messages.aiCardProposalKindLabel,
      );
    case ProposalKind.due:
      return KindMeta(
        label: messages.aiCardProposalKindDue,
      );
    case ProposalKind.media:
      return KindMeta(
        label: messages.aiCardProposalKindMedia,
      );
    case ProposalKind.note:
      return KindMeta(label: messages.aiCardProposalKindNote);
    case ProposalKind.habit:
      return KindMeta(label: messages.entryTypeLabelHabitCompletionEntry);
  }
}
