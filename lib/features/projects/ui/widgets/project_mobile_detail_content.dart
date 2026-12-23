import 'dart:async';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_button.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/components/scrollbars/design_system_scrollbar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/projects/ui/model/project_list_detail_models.dart';
import 'package:lotti/features/projects/ui/model/project_task_list_options.dart';
import 'package:lotti/features/projects/ui/widgets/project_agent_summary_card.dart';
import 'package:lotti/features/projects/ui/widgets/project_header_title_row.dart';
import 'package:lotti/features/projects/ui/widgets/project_tasks_panel.dart';
import 'package:lotti/features/projects/ui/widgets/project_timeline_section.dart';
import 'package:lotti/features/projects/ui/widgets/shared_widgets.dart';
import 'package:lotti/features/projects/ui/widgets/showcase/showcase_palette.dart';
import 'package:lotti/features/tasks/ui/header/desktop_task_header.dart';
import 'package:lotti/features/tasks/ui/header/desktop_task_header_meta.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The scrollable body of the read-first project detail surface (used on
/// mobile and in the desktop right pane).
///
/// Lays out, top to bottom: a Task-style header (quiet category breadcrumb,
/// title, and shared metadata pills that double as edit affordances when their
/// `on*Tap` callbacks are supplied), the description,
/// [ProjectTasksSliverPanel], and the shared-style
/// [ProjectAgentSummaryCard]. The optional `on*Tap` callbacks let the host page
/// open pickers and trigger immediate saves; with them omitted it renders as a
/// pure read-only showcase. On wide windows, the header and scrollable body use
/// the shared detail reading measure instead of stretching report text and cards edge to
/// edge. [hasProjectAgent] distinguishes a resolving agent from a project that
/// has none; [onAssignAgent] lets that empty state provision an existing
/// project without leaving the workspace.
class ProjectMobileDetailContent extends StatefulWidget {
  const new({
    required this.record,
    required this.currentTime,
    this.onBack,
    this.onCategoryTap,
    this.onTargetDateTap,
    this.onStatusTap,
    this.onEdit,
    this.onShowInTunnel,
    this.onArchive,
    this.onDelete,
    this.onAddTask,
    this.onRefreshReport,
    this.onAssignAgent,
    this.agentIdentity,
    this.agentActionsBuilder,
    this.hasProjectAgent = true,
    this.isRefreshingReport = false,
    this.isSaving = false,
    this.onTaskTap,
    this.taskListOptions = ProjectTaskListOptions.defaults,
    this.onTaskListOptionsChanged,
    super.key,
  });

  final ProjectRecord record;
  final DateTime currentTime;
  final VoidCallback? onBack;
  final VoidCallback? onCategoryTap;
  final VoidCallback? onTargetDateTap;
  final VoidCallback? onStatusTap;
  final VoidCallback? onEdit;
  final VoidCallback? onShowInTunnel;
  final VoidCallback? onArchive;
  final FutureOr<void> Function()? onDelete;
  final Future<void> Function()? onAddTask;
  final VoidCallback? onRefreshReport;
  final Future<void> Function()? onAssignAgent;
  final AgentIdentityEntity? agentIdentity;

  /// Builds the agent's action bands for the AI card. `enabled` is false
  /// while this surface runs a mutation of its own, so the bands stay
  /// mounted (no decision state is lost) but every control is disabled.
  /// `focusTask` lets a band point at a task in the list below — the one an
  /// added step created — and have the list scroll to it and light it up.
  final Widget Function({
    required bool enabled,
    required ProjectTaskFocusRequest focusTask,
  })?
  agentActionsBuilder;
  final bool hasProjectAgent;
  final bool isRefreshingReport;
  final bool isSaving;
  final ValueChanged<TaskSummary>? onTaskTap;

  /// How the task list groups, orders and folds itself; the host remembers
  /// it per project and receives every change through
  /// [onTaskListOptionsChanged]. Without the callback the list shows no
  /// control and keeps its folds to itself.
  final ProjectTaskListOptions taskListOptions;
  final ValueChanged<ProjectTaskListOptions>? onTaskListOptionsChanged;

  @override
  State<ProjectMobileDetailContent> createState() =>
      _ProjectMobileDetailContentState();
}

class _ProjectMobileDetailContentState
    extends State<ProjectMobileDetailContent> {
  late final ScrollController _scrollController = ScrollController();
  bool _isAddingTask = false;
  ProjectTaskFocus? _taskFocus;

  void _focusTask(String taskId, {bool scroll = true}) {
    setState(() {
      _taskFocus = ProjectTaskFocus(
        taskId: taskId,
        request: (_taskFocus?.request ?? 0) + 1,
        scroll: scroll,
      );
    });
  }

  bool _isDeleting = false;
  bool _isAssigningAgent = false;

  Future<void> _handleAddTask() async {
    final onAddTask = widget.onAddTask;
    if (onAddTask == null ||
        widget.isSaving ||
        _isAddingTask ||
        _isDeleting ||
        _isAssigningAgent) {
      return;
    }

    setState(() => _isAddingTask = true);
    try {
      await onAddTask();
    } finally {
      if (mounted) setState(() => _isAddingTask = false);
    }
  }

  Future<void> _handleDelete() async {
    final onDelete = widget.onDelete;
    if (onDelete == null || widget.isSaving || _isAddingTask || _isDeleting) {
      return;
    }

    setState(() => _isDeleting = true);
    try {
      await onDelete();
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<void> _handleAssignAgent() async {
    final onAssignAgent = widget.onAssignAgent;
    if (onAssignAgent == null ||
        widget.isSaving ||
        _isAddingTask ||
        _isDeleting ||
        _isAssigningAgent) {
      return;
    }

    setState(() => _isAssigningAgent = true);
    try {
      await onAssignAgent();
    } finally {
      if (mounted) setState(() => _isAssigningAgent = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final splitController = ListDetailFocusTraversal.maybeOf(context);
    final description = widget.record.project.entryText?.plainText.trim() ?? '';
    final blockedTasks = widget.record.highlightedTaskSummaries
        .where((summary) => summary.task.data.status is TaskBlocked)
        .toList(growable: false);
    final firstBlockedTask = blockedTasks.isEmpty ? null : blockedTasks.first;
    final isMutating =
        widget.isSaving || _isAddingTask || _isDeleting || _isAssigningAgent;
    final menuItems = <DesignSystemContextMenuItem>[
      if (widget.onEdit != null)
        DesignSystemContextMenuItem(
          label: context.messages.projectActionEdit,
          icon: LottiIcons.edit,
          onTap: isMutating ? null : widget.onEdit,
        ),
      if (widget.onShowInTunnel != null)
        DesignSystemContextMenuItem(
          label: context.messages.timeTunnelShowIn,
          icon: LottiIcons.route,
          onTap: isMutating ? null : widget.onShowInTunnel,
        ),
      if (widget.onArchive != null)
        DesignSystemContextMenuItem(
          label: context.messages.projectActionArchive,
          icon: LottiIcons.archive,
          onTap: isMutating ? null : widget.onArchive,
        ),
      if (widget.onDelete != null)
        DesignSystemContextMenuItem(
          label: context.messages.projectActionDelete,
          icon: LottiIcons.delete,
          onTap: isMutating ? null : _handleDelete,
          isDestructive: true,
        ),
    ];

    final menuButton = menuItems.isEmpty || isMutating
        ? null
        : DesignSystemContextMenuButton(
            items: menuItems,
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            iconColor: tokens.colors.text.mediumEmphasis,
          );

    return PopScope(
      canPop: !isMutating,
      child: ColoredBox(
        color: ShowcasePalette.page(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The phone's top bar matches the task detail's: full width, the
            // back arrow at the leading edge, the overflow menu at the
            // trailing one, both on the bar's own insets rather than the
            // content's.
            if (splitController == null)
              Row(
                children: [
                  // Inert without a host callback: BackWidget would otherwise
                  // fall back to global navigation, which a read-only host
                  // such as the showcase must not trigger.
                  BackWidget(
                    onPressed: widget.onBack,
                    enabled: widget.onBack != null && !isMutating,
                  ),
                  const Spacer(),
                  if (menuButton != null) ...[
                    menuButton,
                    SizedBox(width: tokens.spacing.step2),
                  ],
                ],
              ),
            Expanded(
              child: DesignSystemScrollbar(
                controller: _scrollController,
                size: splitController == null
                    ? DesignSystemScrollbarSize.small
                    : DesignSystemScrollbarSize.defaultSize,
                child: DetailContentWidth(
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.only(
                          top: splitController == null
                              ? tokens.spacing.step2
                              : tokens.spacing.step5,
                          bottom: splitController == null
                              ? tokens.spacing.step12 + tokens.spacing.step8
                              : tokens.spacing.step6,
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            SliverToBoxAdapter(
                              child: _ProjectMobileHeader(
                                record: widget.record,
                                onCategoryTap: widget.onCategoryTap,
                                onTargetDateTap: widget.onTargetDateTap,
                                onStatusTap: widget.onStatusTap,
                                isInteractive: !isMutating,
                                trailing: splitController == null
                                    ? null
                                    : menuButton,
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: SizedBox(height: tokens.spacing.step4),
                            ),
                            if (description.isNotEmpty) ...[
                              SliverToBoxAdapter(
                                child: _ProjectDescription(
                                  description: description,
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: SizedBox(height: tokens.spacing.step6),
                              ),
                            ],
                            SliverToBoxAdapter(
                              child: ProjectAgentSummaryCard(
                                projectId: widget.record.project.meta.id,
                                record: widget.record,
                                identity: widget.agentIdentity,
                                hasProjectAgent: widget.hasProjectAgent,
                                isMutating: isMutating,
                                onAssignAgent: widget.onAssignAgent == null
                                    ? null
                                    : _handleAssignAgent,
                                onRefresh: widget.onRefreshReport,
                                onViewBlocker:
                                    isMutating ||
                                        firstBlockedTask == null ||
                                        widget.onTaskTap == null
                                    ? null
                                    : () => widget.onTaskTap!(firstBlockedTask),
                                actions: widget.agentActionsBuilder?.call(
                                  enabled: !isMutating,
                                  focusTask: _focusTask,
                                ),
                                isRefreshing: widget.isRefreshingReport,
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: SizedBox(height: tokens.spacing.step5),
                            ),
                            ProjectTasksSliverPanel(
                              record: widget.record,
                              now: widget.currentTime,
                              options: widget.taskListOptions,
                              onOptionsChanged: widget.onTaskListOptionsChanged,
                              focus: _taskFocus,
                              onTaskTap: isMutating ? null : widget.onTaskTap,
                              onAddTask: widget.onAddTask == null
                                  ? null
                                  : _handleAddTask,
                              isAddTaskEnabled: !isMutating,
                              isAddingTask: _isAddingTask,
                            ),
                            // What is linked straight to the project, under
                            // its tasks — gone when there is nothing.
                            SliverToBoxAdapter(
                              child: ProjectTimelineSection(
                                project: widget.record.project,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectDescription extends StatelessWidget {
  const new({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.messages.projectShowcaseDescriptionTitle,
              style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                color: ShowcasePalette.highText(context),
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.step3),
          Text(
            description,
            style: tokens.typography.styles.body.bodyMedium.copyWith(
              color: ShowcasePalette.highText(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectMobileHeader extends StatelessWidget {
  const new({
    required this.record,
    this.onCategoryTap,
    this.onTargetDateTap,
    this.onStatusTap,
    this.isInteractive = true,
    this.trailing,
  });

  final ProjectRecord record;
  final VoidCallback? onCategoryTap;
  final VoidCallback? onTargetDateTap;
  final VoidCallback? onStatusTap;

  final bool isInteractive;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final category = record.category;
    final titleStyle = tokens.typography.styles.heading.heading2.copyWith(
      color: ShowcasePalette.highText(context),
      height: 1.15,
    );
    final title = Semantics(
      header: true,
      child: Text(
        record.project.data.title,
        style: titleStyle,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (category != null) ...[
          TaskHierarchyCrumb(
            category: DesktopTaskHeaderCategory(
              label: category.name,
              color: colorFromCssHex(
                category.color ?? defaultCategoryColorHex,
              ),
            ),
            project: null,
            onCategoryTap: isInteractive ? onCategoryTap : null,
            onProjectTap: null,
            showProjectSegment: false,
          ),
          SizedBox(height: tokens.spacing.step2),
        ],
        // The title and the overflow menu share one row, so the menu sits in
        // the top-right corner instead of taking a band of its own.
        if (trailing case final menu?)
          ProjectHeaderTitleRow(
            gap: tokens.spacing.step3,
            lift: tokens.spacing.step2,
            title: title,
            actions: menu,
          )
        else
          title,
        SizedBox(height: tokens.spacing.step2),
        Wrap(
          spacing: tokens.spacing.step2,
          runSpacing: tokens.spacing.step2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ProjectStatusPill(
              status: record.project.data.status,
              onTap: isInteractive ? onStatusTap : null,
            ),
            if (category == null && onCategoryTap != null)
              DsPill(
                variant: DsPillVariant.muted,
                label: context.messages.habitCategoryLabel,
                onTap: isInteractive ? onCategoryTap : null,
                leading: Icon(
                  LottiIcons.category,
                  size: kTaskChipGlyphSize,
                  color: ShowcasePalette.mediumText(context),
                ),
              ),
            if (record.project.data.targetDate case final targetDate?)
              DsPill(
                variant: DsPillVariant.filled,
                bordered: true,
                label: deviceDateLabel(context, targetDate),
                onTap: isInteractive ? onTargetDateTap : null,
                leading: Icon(
                  LottiIcons.today,
                  size: kTaskChipGlyphSize,
                  color: ShowcasePalette.mediumText(context),
                ),
              )
            else if (onTargetDateTap != null)
              DsPill(
                variant: DsPillVariant.muted,
                label: context.messages.projectTargetDateLabel,
                onTap: isInteractive ? onTargetDateTap : null,
                leading: Icon(
                  LottiIcons.today,
                  size: kTaskChipGlyphSize,
                  color: ShowcasePalette.mediumText(context),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
