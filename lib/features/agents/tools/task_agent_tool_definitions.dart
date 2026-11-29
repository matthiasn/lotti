import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/task_document_tool_definitions.dart';

/// Backing list for [AgentToolRegistry.taskAgentTools].
///
/// The definitions are organised by concern into sibling files and
/// concatenated here so the registry exposes a single flat list:
/// - [taskFieldTools] — core task fields and metadata.
/// - [taskChecklistTools] — checklist items and follow-up task splitting.
/// - [taskLinkTools] — typed relationships to other tasks.
/// - [taskProjectTools] — the project the task belongs to.
/// - [taskPullRequestTools] — the pull requests linked to the task.
/// - [taskTimeTools] — time entries and running timers.
/// - [taskPlanningTools] — attention, reporting, and observations.
/// - [agentMemorySearchTool] — recall over the agent's own folded log.
final taskAgentToolList = <AgentToolDefinition>[
  ...taskFieldTools,
  ...taskChecklistTools,
  ...taskLinkTools,
  ...taskProjectTools,
  ...taskPullRequestTools,
  ...taskDocumentTools,
  ...taskTimeTools,
  ...taskPlanningTools,
  agentMemorySearchTool,
];
