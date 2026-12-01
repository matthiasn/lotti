import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/agent_creation_modal.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/design_system/components/calendar_pickers/design_system_date_picker_modal.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/plaza/ui/project_plaza_page.dart';
import 'package:lotti/features/projects/service/project_lifecycle_service.dart';
import 'package:lotti/features/projects/state/project_detail_controller.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/state/project_task_list_options_controller.dart';
import 'package:lotti/features/projects/ui/widgets/project_action_bar.dart';
import 'package:lotti/features/projects/ui/widgets/project_mobile_detail_content.dart';
import 'package:lotti/features/projects/ui/widgets/project_recommendations_panel.dart';
import 'package:lotti/features/projects/ui/widgets/project_status_picker.dart';
import 'package:lotti/features/projects/ui/widgets/showcase/showcase_palette.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/projects/project_status_attributes.dart';
import 'package:lotti/widgets/ui/error_state_widget.dart';
import 'package:material_ui/material_ui.dart';

typedef ProjectTaskCreator = Future<Task?> Function(String projectId);
typedef ProjectTaskAgentAssigner = Future<void> Function(Task task);
typedef ProjectByIdResolver = Future<ProjectEntry?> Function(String projectId);

/// Injectable task-creation seam used by the project detail action.
final projectTaskCreatorProvider = Provider<ProjectTaskCreator>(
  (ref) {
    final domainLogger = ref.watch(domainLoggerProvider);
    return (projectId) =>
        createTask(domainLogger: domainLogger, projectId: projectId);
  },
  name: 'projectTaskCreatorProvider',
);

/// Captures the task-agent service before task creation crosses an async gap.
final projectTaskAgentAssignerProvider = Provider<ProjectTaskAgentAssigner>(
  (ref) {
    final service = ref.watch(taskAgentServiceProvider);
    final domainLogger = ref.watch(domainLoggerProvider);
    return (task) =>
        autoAssignCategoryAgentWith(service, task, domainLogger: domainLogger);
  },
  name: 'projectTaskAgentAssignerProvider',
);

/// Re-reads a project immediately before a delayed UI flow creates durable
/// state for it, preventing provisioning against a project deleted by sync.
final projectByIdResolverProvider = Provider<ProjectByIdResolver>(
  (ref) => ref.watch(projectRepositoryProvider).getProjectById,
  name: 'projectByIdResolverProvider',
);

/// Read-first project detail surface rendered in the desktop right pane and as
/// the mobile `/projects/<id>` route.
///
/// Drives [ProjectMobileDetailContent] from the composed
/// [projectDetailRecordProvider] (health, agent report, linked tasks), using
/// `skipLoadingOnReload: true` so a background refresh keeps the last rendered
/// data instead of flashing a spinner. The initial spinner only shows while the
/// [ProjectDetailController] is loading with no project yet.
///
/// Query chat uses [QueryCompanion] so reports, task-list state and initial
/// loading/error states remain mounted alongside the discussion.
///
/// Edits here are immediate-save inline pickers — category, target date, and
/// status each open a sheet/picker, mutate [ProjectDetailController], and call
/// `saveChanges()` right away (no explicit Save button). When the project has a
/// project agent it also exposes "refresh report" / "cancel scheduled wake"
/// actions wired to the project-agent service. Contrast with the form-style
/// `ProjectDetailPage`.
class ProjectDetailsPage extends ConsumerWidget {
  const ProjectDetailsPage({
    required this.projectId,
    super.key,
  });

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return QueryCompanion(
      entryViewBuilder: (entryId) =>
          EntryDetailsPage(itemId: entryId, showBackButton: false),
      scope: QueryScope(kind: QueryScopeKind.project, id: projectId),
      child: _buildDetail(context, ref),
    );
  }

  Widget _buildDetail(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(projectDetailControllerProvider(projectId));
    final recordAsync = ref.watch(projectDetailRecordProvider(projectId));
    final currentTime = ref.watch(projectDetailNowProvider)();
    final agentAsync = ref.watch(projectAgentProvider(projectId));
    final agent = agentAsync.value;
    final identity = agent?.mapOrNull(agent: (value) => value);
    final canAssignProjectAgent = agentAsync.hasValue && identity == null;
    final isRefreshingReport =
        identity != null &&
        (ref.watch(agentIsRunningProvider(identity.agentId)).value ?? false);

    if (detailState.isLoading && detailState.project == null) {
      return Scaffold(
        backgroundColor: ShowcasePalette.page(context),
        body: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    return recordAsync.when(
      skipLoadingOnReload: true,
      skipError: true,
      loading: () => Scaffold(
        backgroundColor: ShowcasePalette.page(context),
        body: const Center(child: CircularProgressIndicator.adaptive()),
      ),
      error: (_, stackTrace) => Scaffold(
        backgroundColor: ShowcasePalette.page(context),
        body: SafeArea(
          child: ErrorStateWidget(
            error: context.messages.commonError,
            mode: ErrorDisplayMode.inline,
          ),
        ),
      ),
      data: (record) {
        if (record == null) {
          return Scaffold(
            backgroundColor: ShowcasePalette.page(context),
            body: SafeArea(
              child: Center(child: Text(context.messages.projectNotFound)),
            ),
          );
        }

        return Scaffold(
          backgroundColor: ShowcasePalette.page(context),
          // The content paints behind the bar's glass; the body's safe area
          // takes in the bar's height, so the last section clears it.
          extendBody: true,
          bottomNavigationBar: ProjectActionBar(project: record.project),
          body: SafeArea(
            child: ProjectMobileDetailContent(
              record: record,
              currentTime: currentTime,
              onBack: () => _handleBack(context),
              onCategoryTap: () => _pickCategory(context, ref, record.project),
              onTargetDateTap: () =>
                  _pickTargetDate(context, ref, record.project),
              onStatusTap: () => _pickStatus(context, ref, record.project),
              onEdit: () => beamToNamed('/projects/$projectId/edit'),
              onArchive: record.project.data.status is ProjectArchived
                  ? null
                  : () => _archiveProject(context, ref),
              onDelete: () => _deleteProject(
                context,
                ref,
                record.project,
              ),
              onAddTask: () => _addTask(context, ref),
              onOpenPlaza: isDesktop
                  ? () => Navigator.of(context, rootNavigator: true).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ProjectPlazaPage(projectId: projectId),
                      ),
                    )
                  : null,
              onRefreshReport: identity == null
                  ? null
                  : () => ref
                        .read(projectAgentServiceProvider)
                        .triggerReanalysis(identity.agentId),
              onAssignAgent: canAssignProjectAgent
                  ? () => _assignProjectAgent(context, ref, record.project)
                  : null,
              agentIdentity: identity,
              agentActionsBuilder: identity == null
                  ? null
                  : ({required enabled, required focusTask}) =>
                        ProjectRecommendationsPanel(
                          projectId: projectId,
                          enabled: enabled,
                          onOpenTask: focusTask,
                          currentStatus: record.project.data.status,
                          onTaskCreated: (taskId) =>
                              focusTask(taskId, scroll: false),
                        ),
              hasProjectAgent: identity != null || agentAsync.isLoading,
              isRefreshingReport: isRefreshingReport,
              isSaving: detailState.isSaving,
              onTaskTap: (summary) => beamToNamed(
                '/tasks/${summary.task.meta.id}',
              ),
              taskListOptions: ref.watch(
                projectTaskListOptionsProvider(projectId),
              ),
              onTaskListOptionsChanged: ref
                  .read(projectTaskListOptionsProvider(projectId).notifier)
                  .update,
            ),
          ),
        );
      },
    );
  }

  Future<void> _assignProjectAgent(
    BuildContext context,
    WidgetRef ref,
    ProjectEntry project,
  ) async {
    final resolveProject = ref.read(projectByIdResolverProvider);
    final agentService = ref.read(projectAgentServiceProvider);
    final logger = ref.read(domainLoggerProvider);
    try {
      final templates = (await ref.read(agentTemplatesProvider.future))
          .whereType<AgentTemplateEntity>()
          .where((template) => template.kind == AgentTemplateKind.projectAgent)
          .where((template) => _templateAppliesToProject(template, project))
          .toList(growable: false);
      if (!context.mounted) return;
      if (templates.isEmpty) {
        context.showToast(
          tone: DesignSystemToastTone.warning,
          title: context.messages.agentTemplateNoTemplates,
        );
        return;
      }

      final result = await AgentCreationModal.show(
        context: context,
        templates: templates,
      );
      if (result == null || !context.mounted) return;

      final currentProject = await resolveProject(project.meta.id);
      if (!context.mounted) return;
      if (currentProject == null) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.projectNotFound,
        );
        return;
      }
      final selectedTemplate = templates
          .where((template) => template.id == result.templateId)
          .firstOrNull;
      if (selectedTemplate == null ||
          !_templateAppliesToProject(selectedTemplate, currentProject)) {
        context.showToast(
          tone: DesignSystemToastTone.warning,
          title: context.messages.agentTemplateNoTemplates,
        );
        return;
      }

      await agentService.createProjectAgent(
        projectId: currentProject.meta.id,
        templateId: result.templateId,
        displayName: currentProject.data.title,
        allowedCategoryIds: {
          if (currentProject.meta.categoryId case final String categoryId)
            categoryId,
        },
        profileId: result.profileId,
      );
      ref.invalidate(projectAgentProvider(currentProject.meta.id));
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.tasks,
        error,
        stackTrace: stackTrace,
        subDomain: 'ProjectDetailsPage',
        message: 'Failed to assign project agent',
      );
      if (!context.mounted) return;
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.taskAgentCreateError(error.toString()),
      );
    }
  }

  bool _templateAppliesToProject(
    AgentTemplateEntity template,
    ProjectEntry project,
  ) {
    final categoryIds = template.categoryIds;
    if (categoryIds.isEmpty) return true;
    final categoryId = project.meta.categoryId;
    return categoryId != null && categoryIds.contains(categoryId);
  }

  Future<void> _pickCategory(
    BuildContext context,
    WidgetRef ref,
    ProjectEntry project,
  ) async {
    final result = await showCategoryPicker(
      context: context,
      title: context.messages.habitCategoryLabel,
      currentCategoryId: project.meta.categoryId,
    );
    if (result == null || !context.mounted) return;
    final controller = ref.read(
      projectDetailControllerProvider(projectId).notifier,
    )..updateCategoryId(result.categoryOrNull?.id);
    await _saveInlineUpdate(context, ref, controller);
  }

  Future<void> _pickTargetDate(
    BuildContext context,
    WidgetRef ref,
    ProjectEntry project,
  ) async {
    final currentDate = project.data.targetDate;
    final firstDate = DateTime(2020);
    final lastDate = clock.now().add(const Duration(days: 365 * 5));
    final initialDate = currentDate ?? clock.now();
    final clampedInitial = initialDate.isBefore(firstDate)
        ? firstDate
        : initialDate.isAfter(lastDate)
        ? lastDate
        : initialDate;

    final result = await showDesignSystemDatePicker(
      context: context,
      title: context.messages.projectTargetDateLabel,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
      allowClear: currentDate != null,
    );

    if (result == null || !context.mounted) return;

    final controller = ref.read(
      projectDetailControllerProvider(projectId).notifier,
    )..updateTargetDate(result.cleared ? null : result.date);
    await _saveInlineUpdate(context, ref, controller);
  }

  Future<void> _pickStatus(
    BuildContext context,
    WidgetRef ref,
    ProjectEntry project,
  ) async {
    final selected = await showProjectStatusPickerModal(
      context: context,
      currentStatus: project.data.status,
    );

    if (selected == null || !context.mounted) {
      return;
    }

    final controller = ref.read(
      projectDetailControllerProvider(projectId).notifier,
    )..updateStatus(selected);
    await _saveInlineUpdate(context, ref, controller);
  }

  Future<void> _archiveProject(BuildContext context, WidgetRef ref) async {
    final controller =
        ref.read(
          projectDetailControllerProvider(projectId).notifier,
        )..updateStatus(
          buildProjectStatus(ProjectStatusKind.archived, clock.now()),
        );
    final saved = await _saveInlineUpdate(context, ref, controller);
    if (saved && context.mounted) {
      context.showToast(
        tone: DesignSystemToastTone.success,
        title: context.messages.projectArchiveSuccess,
      );
    }
  }

  Future<void> _deleteProject(
    BuildContext context,
    WidgetRef ref,
    ProjectEntry project,
  ) async {
    final confirmed = await showConfirmationModal(
      context: context,
      title: context.messages.projectDeleteConfirmTitle,
      message: context.messages.projectDeleteConfirmBody,
      confirmLabel: context.messages.projectActionDelete,
    );
    if (!confirmed || !context.mounted) return;

    final deleted = await ref
        .read(projectLifecycleServiceProvider)
        .deleteProject(project.id);
    if (!context.mounted) return;
    context.showToast(
      tone: deleted
          ? DesignSystemToastTone.success
          : DesignSystemToastTone.error,
      title: deleted
          ? context.messages.projectDeleteSuccess
          : context.messages.projectDeleteFailed,
    );
    if (deleted) _handleBack(context);
  }

  Future<void> _addTask(BuildContext context, WidgetRef ref) async {
    final createProjectTask = ref.read(projectTaskCreatorProvider);
    final assignTaskAgent = ref.read(projectTaskAgentAssignerProvider);
    final logger = ref.read(domainLoggerProvider);
    Task? task;
    try {
      task = await createProjectTask(projectId);
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.tasks,
        error,
        stackTrace: stackTrace,
        subDomain: 'ProjectDetailsPage',
        message: 'Failed to create project task',
      );
    }
    if (task == null) {
      if (!context.mounted) return;
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.commonError,
      );
      return;
    }
    try {
      await assignTaskAgent(task);
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.tasks,
        error,
        stackTrace: stackTrace,
        subDomain: 'ProjectDetailsPage',
        message: 'Failed to assign category agent to project task',
      );
      if (!context.mounted) return;
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.commonError,
      );
    }
    if (!context.mounted) return;
    beamToNamed('/tasks/${task.meta.id}');
  }

  Future<bool> _saveInlineUpdate(
    BuildContext context,
    WidgetRef ref,
    ProjectDetailController controller,
  ) async {
    await controller.saveChanges();
    if (!context.mounted) return false;
    final detailState = ref.read(projectDetailControllerProvider(projectId));
    if (detailState.error == null) return true;

    controller.discardChanges();
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: context.messages.projectErrorUpdateFailed,
    );
    return false;
  }

  void _handleBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }

    beamToNamed('/projects');
  }
}
