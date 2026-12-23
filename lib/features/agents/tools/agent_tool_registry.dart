import 'dart:convert';

// Registry of tool names and definitions available to agents.

import 'package:lotti/features/agents/tools/evolution_tool_definitions.dart';
import 'package:lotti/features/agents/tools/task_agent_tool_definitions.dart';
import 'package:lotti/features/agents/tools/task_time_tool_definitions.dart';
import 'package:openai_dart/openai_dart.dart';

export 'package:lotti/features/agents/tools/evolution_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_agent_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_checklist_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_field_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_link_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_planning_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_project_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_pull_request_tool_definitions.dart';
export 'package:lotti/features/agents/tools/task_time_tool_definitions.dart';

/// Metadata describing a single tool that an agent can call.
///
/// Each definition includes the tool's name, a human-readable description, and
/// a JSON Schema object that describes the expected parameters.
class AgentToolDefinition {
  const new({
    required this.name,
    required this.description,
    required this.parameters,
  });

  /// The tool name used in function-call messages.
  final String name;

  /// Human-readable description of what the tool does.
  final String description;

  /// JSON Schema object describing the tool's parameters.
  final Map<String, dynamic> parameters;

  /// This tool as an OpenAI-compatible function tool, exactly as declared.
  Tool toChatCompletionTool() => Tool(
    type: 'function',
    function: FunctionDefinition(
      name: name,
      description: description,
      parameters: parameters,
    ),
  );
}

/// Tool names models reach for that differ only in their verb prefix.
///
/// The registry mixes `set_task_*` (title, language, status) with
/// `update_task_*` (estimate, due date, priority), and a model that generalises
/// from one to the other invents a name that does not exist. DeepSeek V4 Flash
/// 0731 did this in both directions during the 2026-08-07 evaluation —
/// `set_task_estimate` and `update_task_status` — and did not recover when told
/// the tool was unknown, so the user's requested change was silently lost while
/// the report claimed it had been applied.
///
/// Accepting the near-miss costs nothing and turns a dropped mutation into a
/// correct one. Renaming the tools for consistency would be the deeper fix.
const Map<String, String> taskAgentToolAliases = {
  'set_task_estimate': TaskAgentToolNames.updateTaskEstimate,
  'set_task_due_date': TaskAgentToolNames.updateTaskDueDate,
  'set_task_priority': TaskAgentToolNames.updateTaskPriority,
  'update_task_status': TaskAgentToolNames.setTaskStatus,
  'update_task_title': TaskAgentToolNames.setTaskTitle,
  'update_task_language': TaskAgentToolNames.setTaskLanguage,
};

/// Resolves [toolName] through [taskAgentToolAliases], or returns it unchanged.
String resolveTaskAgentToolAlias(String toolName) =>
    taskAgentToolAliases[toolName] ?? toolName;

/// Decodes arguments a model sent as a JSON string instead of a structure.
///
/// Small models routinely double-encode collection arguments — Qwen3.6 35B A3B
/// sent `{"items": "[{\"id\": …, \"isChecked\": true}]"}` with entirely correct
/// contents, including `reason` fields citing the log evidence, and the handler
/// rejected it on `items is! List`. Correct work should not be discarded over
/// its encoding.
///
/// Only strings that parse to a list or map are converted; anything else is
/// passed through untouched so genuine string arguments keep their type.
Map<String, dynamic> decodeStringifiedJsonArguments(Map<String, dynamic> args) {
  Map<String, dynamic>? decoded;
  for (final entry in args.entries) {
    final value = entry.value;
    if (value is! String) continue;
    final trimmed = value.trim();
    if (!trimmed.startsWith('[') && !trimmed.startsWith('{')) continue;
    try {
      final parsed = jsonDecode(trimmed);
      if (parsed is List || parsed is Map) {
        (decoded ??= Map<String, dynamic>.of(args))[entry.key] = parsed;
      }
    } on FormatException {
      // Leave malformed JSON alone; the handler reports the type mismatch.
    }
  }
  return decoded ?? args;
}

/// Tool name constants used by the task agent.
///
/// Centralizes magic strings so that the tool registry, dispatcher, deferred
/// tool set, and change-set builder all reference the same values.
abstract final class TaskAgentToolNames {
  static const setTaskTitle = 'set_task_title';
  static const updateTaskEstimate = 'update_task_estimate';
  static const updateTaskDueDate = 'update_task_due_date';
  static const updateTaskPriority = 'update_task_priority';
  static const addMultipleChecklistItems = 'add_multiple_checklist_items';
  static const updateChecklistItems = 'update_checklist_items';
  static const updateReport = 'update_report';
  static const recordObservations = 'record_observations';
  static const flagUnmetRequest = 'flag_unmet_request';
  static const retractSuggestions = 'retract_suggestions';
  static const assignTaskLabels = 'assign_task_labels';
  static const setTaskLanguage = 'set_task_language';
  static const setTaskStatus = 'set_task_status';
  static const findRelatedTasks = 'find_related_tasks';

  /// Recall over the agent's own log (`agentMemorySearchTool`).
  static const searchMemory = 'search_memory';
  static const getTaskTldr = 'get_task_tldr';
  static const getTaskReport = 'get_task_report';
  static const requestAttention = 'request_attention';
  static const resolveAttentionRequest = 'resolve_attention_request';

  // Task splitting tools.
  static const createFollowUpTask = 'create_follow_up_task';
  static const migrateChecklistItems = 'migrate_checklist_items';
  static const migrateChecklistItem = 'migrate_checklist_item';

  // Task relationship tools.
  static const linkTask = 'link_task';

  // Project assignment tools.
  static const getCategoryProjects = 'get_category_projects';
  static const setTaskProject = 'set_task_project';
  static const createTaskProject = 'create_task_project';

  // Pull request tools.
  static const getUnlinkedPullRequests = 'get_unlinked_pull_requests';
  static const linkPullRequest = 'link_pull_request';
  static const refreshPullRequests = 'refresh_pull_requests';

  // Document tools (ADR 0167).
  static const readDocument = 'read_document';
  static const writeDocumentVersion = 'write_document_version';

  /// Proposes a document for the user to review before a writing skill
  /// writes it: when the request names no clear skill, or no model resolves
  /// for the one it names. Only the user's Generate starts the call.
  static const proposeDocument = 'propose_document';

  // Time tracking tools.
  static const createTimeEntry = 'create_time_entry';
  static const updateTimeEntry = 'update_time_entry';

  /// Retired: folded into [updateTimeEntry] and no longer offered to models.
  /// Proposals under this name still exist — persisted before the merge, or
  /// written by an older build on a synced device — and are rewritten by
  /// `upgradeRetiredTaskAgentToolCall` (`model/retired_tool_calls.dart`)
  /// wherever a tool call is interpreted.
  static const updateRunningTimer = 'update_running_timer';

  // Legacy single-item aliases (dispatched to batch handlers).
  static const addChecklistItem = 'add_checklist_item';
  static const updateChecklistItem = 'update_checklist_item';
  static const assignTaskLabel = 'assign_task_label';
}

/// Tool name constants used by the evolution agent.
abstract final class EvolutionToolNames {
  static const proposeDirectives = 'propose_directives';
  static const proposeSoulDirectives = 'propose_soul_directives';
  static const recordEvolutionNote = 'record_evolution_note';
  static const publishRitualRecap = 'publish_ritual_recap';
}

/// Registry of tool definitions available to agents.
///
/// Each supported agent kind exposes a static list of [AgentToolDefinition]s
/// that can be serialised into the LLM's tool-call format at call time.
abstract final class AgentToolRegistry {
  /// Tools whose mutations require user confirmation before being applied.
  ///
  /// When the strategy encounters one of these tools, it adds the proposed
  /// change to a `ChangeSetBuilder` instead of executing immediately.
  static const deferredTools = <String>{
    TaskAgentToolNames.assignTaskLabels,
    TaskAgentToolNames.setTaskTitle,
    TaskAgentToolNames.updateTaskEstimate,
    TaskAgentToolNames.updateTaskDueDate,
    TaskAgentToolNames.updateTaskPriority,
    TaskAgentToolNames.setTaskStatus,
    TaskAgentToolNames.addMultipleChecklistItems,
    TaskAgentToolNames.updateChecklistItems,
    TaskAgentToolNames.setTaskLanguage,
    TaskAgentToolNames.createFollowUpTask,
    TaskAgentToolNames.linkTask,
    TaskAgentToolNames.setTaskProject,
    TaskAgentToolNames.createTaskProject,
    TaskAgentToolNames.linkPullRequest,
    TaskAgentToolNames.migrateChecklistItems,
    TaskAgentToolNames.createTimeEntry,
    TaskAgentToolNames.updateTimeEntry,
    TaskAgentToolNames.proposeDocument,
  };

  /// Deferred tools the user confirms one at a time, never through a
  /// "Confirm all" gesture: a status change moves the task between lists, and
  /// DONE takes it off every open-task view; a proposed document starts a
  /// writing call that can cost money, so only its own Generate runs it.
  static const individualConfirmTools = <String>{
    TaskAgentToolNames.setTaskStatus,
    TaskAgentToolNames.proposeDocument,
  };

  /// The arguments of a deferred tool the user may change on its review card
  /// before confirming it, by tool; no other argument of any tool can be
  /// changed at confirmation (ADR 0187).
  static const confirmTimeChoices = <String, Set<String>>{
    TaskAgentToolNames.proposeDocument: {
      'skillId',
      'modelId',
      'thinkingMode',
      'profileId',
      'sources',
      'imageIds',
    },
    // The literal spelling: `features/agents` must not import goals.
    'propose_goal_habit': {
      'title',
      'perWeek',
      'habitId',
      'isMedicine',
      'days',
      'daysSaid',
      'searchWords',
      'checkedBy',
      'asNew',
    },
  };

  /// [args] of a [toolName] item with the user's [choices] applied; a null
  /// choice drops the argument. Throws an [ArgumentError] for a choice
  /// [confirmTimeChoices] does not allow for the tool — before any claim.
  static Map<String, dynamic> withChoices(
    String toolName,
    Map<String, dynamic> args,
    Map<String, Object?>? choices,
  ) {
    if (choices == null || choices.isEmpty) return args;
    final allowed = confirmTimeChoices[toolName] ?? const {};
    if (!choices.keys.every(allowed.contains)) {
      throw ArgumentError.value(
        choices,
        'choices',
        '$toolName takes no such choice',
      );
    }
    return {...args, ...choices}..removeWhere((key, value) => value == null);
  }

  /// Batch tools that should be exploded into individual change item entries.
  ///
  /// Each entry maps a tool name to the JSON key that contains the array of
  /// items. The builder splits the array so each element becomes a separate
  /// confirmable change item.
  static const explodedBatchTools = <String, String>{
    TaskAgentToolNames.addMultipleChecklistItems: 'items',
    TaskAgentToolNames.updateChecklistItems: 'items',
    TaskAgentToolNames.assignTaskLabels: 'labels',
    TaskAgentToolNames.migrateChecklistItems: 'items',
    // Explodes into items under the same name, each holding one session's
    // flat fields — the form the dispatcher applies.
    TaskAgentToolNames.createTimeEntry: createTimeEntryArrayKey,
  };

  /// Deferred tools a wake may call more than once.
  ///
  /// Every other deferred tool is single-use: the strategy rejects a second
  /// call in the same wake, because smaller models otherwise burn their turns
  /// re-proposing one field (e.g. `set_task_title` four times). The tools
  /// here legitimately repeat — a batch adds to what an earlier call queued,
  /// a wake may split off and link several tasks, `update_time_entry`
  /// targets one entry per call (a repeat for the same entry replaces the
  /// earlier proposal in the builder rather than piling up), and a request
  /// for several documents is one `propose_document` per document (a repeat
  /// under a title already proposed is dropped by the builder).
  static final repeatableDeferredTools = <String>{
    ...explodedBatchTools.keys,
    TaskAgentToolNames.createFollowUpTask,
    TaskAgentToolNames.linkTask,
    TaskAgentToolNames.updateTimeEntry,
    TaskAgentToolNames.proposeDocument,
  };

  /// All tools available to the Task Agent.
  static final List<AgentToolDefinition> taskAgentTools = taskAgentToolList;

  /// Tools available to the soul evolution agent during standalone soul
  /// 1-on-1 sessions. Excludes `propose_directives` since soul sessions
  /// cannot change template skills.
  static final List<AgentToolDefinition> soulEvolutionAgentTools =
      evolutionAgentTools
          .where((t) => t.name != EvolutionToolNames.proposeDirectives)
          .toList(growable: false);

  /// Tools available to the evolution agent during 1-on-1 sessions.
  static const List<AgentToolDefinition> evolutionAgentTools =
      evolutionAgentToolList;
}
