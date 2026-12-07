import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';

/// Outcome of applying category-default Task Agent creation to a task.
enum TaskAgentAssignmentStatus {
  /// A Task Agent was created for the task.
  assigned,

  /// No assignment was attempted because the category has no default template
  /// or the task/category relationship was incomplete.
  skipped,

  /// Assignment was attempted but failed.
  failed,
}

/// Structured result returned by [assignCategoryDefaultTaskAgent].
class TaskAgentAssignmentResult {
  /// Creates a result.
  const new({
    required this.status,
    this.agent,
    this.error,
    this.stackTrace,
  });

  /// Assignment created [agent].
  const new assigned(AgentIdentityEntity agent)
    : this(status: TaskAgentAssignmentStatus.assigned, agent: agent);

  /// Assignment was intentionally skipped.
  const new skipped() : this(status: TaskAgentAssignmentStatus.skipped);

  /// Assignment failed with [error].
  const new failed(Object error, StackTrace stackTrace)
    : this(
        status: TaskAgentAssignmentStatus.failed,
        error: error,
        stackTrace: stackTrace,
      );

  /// Assignment status.
  final TaskAgentAssignmentStatus status;

  /// Created Task Agent identity, when status is `assigned`.
  final AgentIdentityEntity? agent;

  /// Failure object, when status is `failed`.
  final Object? error;

  /// Failure stack, when status is `failed`.
  final StackTrace? stackTrace;

  /// Whether a Task Agent was created.
  bool get assigned => status == TaskAgentAssignmentStatus.assigned;
}

/// Creates the category's default Task Agent for [task], when configured.
///
/// This is the shared default-assignment path used by manual task creation and
/// Daily OS capture-created tasks. Failures are captured in the returned result
/// so callers can decide whether and how to report them without duplicating the
/// task/category/template checks.
///
/// The category's defaults travel with the new agent: its inference profile,
/// and its `automaticAgentWakesEnabled` preference as the agent's starting
/// automatic-updates value. [automaticUpdatesEnabled] replaces that starting
/// value for a caller that knows the user is waiting on this one task —
/// onboarding's first task, which would otherwise never be worked on: its
/// creation wake is dropped while the task is blank, and a transcript only
/// wakes an agent whose automatic updates are on.
///
/// This is the funnel for every *UI* creation path — onboarding's first task
/// included — but not the only place a category-default task agent is built:
/// the agent tools create them too
/// (`ProjectToolDispatcher._tryAutoAssignTaskAgent`,
/// `FollowUpTaskHandler._tryAutoAssignAgent`), forwarding the same category
/// defaults themselves. Every one passes `setupOrigin: categorySnapshot`, so
/// the agent follows its category — the category's profile at each run, else
/// the Settings default — instead of keeping the profile it was created with
/// as if the user had picked it. Any new category default added here has to
/// be mirrored in both.
Future<TaskAgentAssignmentResult> assignCategoryDefaultTaskAgent({
  required TaskAgentService service,
  required Task task,
  required CategoryDefinition? category,
  bool awaitContent = true,
  bool? automaticUpdatesEnabled,
}) async {
  final categoryId = task.meta.categoryId;
  final templateId = category?.defaultTemplateId;
  if (category == null || categoryId == null || templateId == null) {
    return const TaskAgentAssignmentResult.skipped();
  }

  try {
    final agent = await service.createTaskAgent(
      taskId: task.meta.id,
      templateId: templateId,
      profileId: category.defaultProfileId,
      setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
      setupOriginEntityId: categoryId,
      allowedCategoryIds: {categoryId},
      awaitContent: awaitContent,
      automaticUpdatesEnabled:
          automaticUpdatesEnabled ??
          category.automaticAgentWakesEnabledEffective,
    );
    return TaskAgentAssignmentResult.assigned(agent);
  } catch (e, s) {
    return TaskAgentAssignmentResult.failed(e, s);
  }
}
