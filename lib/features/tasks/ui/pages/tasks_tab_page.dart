import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lotti/classes/github/pull_request_ref.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/saved_task_filter.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_palette.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/journal/state/journal_page_scope.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/notifications/ui/widgets/notification_bell.dart';
import 'package:lotti/features/recent_searches/domain/recent_search.dart';
import 'package:lotti/features/recent_searches/state/recent_searches_controller.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filter_activator.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filters_controller.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/features/tasks/state/task_list_density_controller.dart';
import 'package:lotti/features/tasks/ui/filtering/task_filter_modal.dart';
import 'package:lotti/features/tasks/ui/model/task_browse_models.dart';
import 'package:lotti/features/tasks/ui/saved_filters/mobile/saved_task_filter_rail.dart';
import 'package:lotti/features/tasks/ui/utils.dart';
import 'package:lotti/features/tasks/ui/widgets/task_browse_list_item.dart';
import 'package:lotti/features/tasks/ui/widgets/task_due_views_strip.dart';
import 'package:lotti/features/tasks/ui/widgets/task_list_states.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_palette.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_shared_widgets.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/themes/colors.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';

part 'tasks_tab_page_active_filters_part.dart';
part 'tasks_tab_page_chrome_part.dart';

/// The search glyph in the task list's title row on a phone, for tests.
const Key tasksSearchToggleKey = ValueKey('tasks-search-toggle');

/// Signature for the create-task action invoked by the [TasksTabPage] FAB.
typedef TasksTabCreateTaskCallback = Future<void> Function(
  WidgetRef ref,
  TaskCreationFilterContext filterContext,
);

/// Bridges list-owned search UI to a parent desktop split command scope.
///
/// The task list remains mounted while focus mode hides it. A parent can use
/// this controller to expand the list first, then ask the still-mounted tab to
/// this controller to expand the list first, then ask the still-mounted tab to
/// focus its search field without exposing the tab state's private focus
/// node.
class TasksTabPageController {
  Object? _owner;
  VoidCallback? _focusSearch;

  /// Focuses task search when an attached tab is mounted.
  void focusSearch() => _focusSearch?.call();

  void _attach(Object owner, VoidCallback focusSearch) {
    _owner = owner;
    _focusSearch = focusSearch;
  }

  void _detach(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _focusSearch = null;
  }

  /// Detaches this bridge when its parent split is disposed.
  void dispose() {
    _owner = null;
    _focusSearch = null;
  }
}

/// Unambiguous active-filter values inherited by a task created from the task
/// list.
///
/// Category, project, and status are populated only for a single real
/// selection. Every selected real label is retained. Empty IDs are UI
/// sentinels for "Unassigned" and are therefore never persisted on a task.
@immutable
class TaskCreationFilterContext {
  const new({
    this.categoryId,
    this.projectId,
    this.labelIds = const <String>{},
    this.status,
  });

  factory fromPageState(JournalPageState state) {
    return TaskCreationFilterContext(
      categoryId: _singleRealSelection(state.selectedCategoryIds),
      projectId: _singleRealSelection(state.selectedProjectIds),
      labelIds: Set<String>.unmodifiable(
        state.selectedLabelIds.where((id) => id.isNotEmpty),
      ),
      status: _singleRealSelection(state.selectedTaskStatuses),
    );
  }

  final String? categoryId;
  final String? projectId;
  final Set<String> labelIds;
  final String? status;
}

String? _singleRealSelection(Set<String> selections) {
  if (selections.length != 1) return null;
  final selection = selections.single;
  return selection.isEmpty ? null : selection;
}

/// Tasks list tab: a paginated, infinite-scroll list of tasks with a
/// search/filter header and a create-task floating action button.
///
/// Watches `journalPageControllerProvider(true)` for the active filter state
/// and feeds its paging controller into a [PagedSliverList] of
/// [TaskBrowseListItem]s; active filters are surfaced as removable chips and
/// pull-to-refresh swaps the page atomically. The FAB calls
/// [onCreateTaskPressed] (or a default that creates a task and navigates to
/// it) with every unambiguous inheritable filter value.
class TasksTabPage extends ConsumerStatefulWidget {
  const new({
    super.key,
    this.onCreateTaskPressed,
    this.controller,
  });

  final TasksTabCreateTaskCallback? onCreateTaskPressed;
  final TasksTabPageController? controller;

  @override
  ConsumerState<TasksTabPage> createState() => _TasksTabPageState();
}

class _TasksTabPageState extends ConsumerState<TasksTabPage> {
  final _searchFocusNode = FocusNode(debugLabel: 'tasks-search');

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this, _focusSearch);
  }

  @override
  void didUpdateWidget(covariant TasksTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.controller, widget.controller)) return;
    oldWidget.controller?._detach(this);
    widget.controller?._attach(this, _focusSearch);
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    // The entire tab can be offstage in desktop focus mode; the parent list
    // restoration rebuilds before this callback runs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(journalPageControllerProvider(true));
    final filterContext = TaskCreationFilterContext.fromPageState(state);
    // The mobile navigation launcher docks this page's create action on its
    // own row (see [tasksTabDockAction]); floating a second copy of it above
    // the launcher would stack two labelled pills in the same corner.
    final launcherOwnsCreateAction = mobileNavigationLauncherOwnsPageActions(
      context,
    );
    final floatingActionButton = DesignSystemFloatingActionButton(
      semanticLabel: context.messages.addActionCreateTask,
      // Worded, not a bare `+`: this pane creates tasks while the app's other
      // panes create entries, habits and goals from the same glyph in the
      // same corner, so the plus alone did not say what it would make.
      label: context.messages.addActionCreateTask,
      onPressed: () {
        unawaited(
          (widget.onCreateTaskPressed ?? _defaultCreateTaskPressed)(
            ref,
            filterContext,
          ),
        );
      },
    );

    return ProviderScope(
      overrides: [
        journalPageScopeProvider.overrideWithValue(true),
      ],
      child: AppCommandScope(
        handlers: {
          AppCommandId.refresh: AppCommandHandler(
            invoke: (_) => ref
                .read(journalPageControllerProvider(true).notifier)
                .refreshQuery(preserveVisibleItems: true),
          ),
          AppCommandId.createInContext: AppCommandHandler(
            invoke: (_) =>
                (widget.onCreateTaskPressed ?? _defaultCreateTaskPressed)(
                  ref,
                  filterContext,
                ),
          ),
          AppCommandId.focusSearch: AppCommandHandler(
            invoke: (_) => _focusSearch(),
          ),
        },
        child: Scaffold(
          // Task list pane uses the darker `background.level01` (#181818)
          // surface — Figma pairs it against the lighter sidebar (level02,
          // #222222) for contrast.
          backgroundColor: context.designTokens.colors.background.level01,
          // Not plain `endFloat`: the detail pane beside this list ends in the
          // task action bar, and its Track time pill centres one step4 above
          // the pane's bottom edge. The FAB's stock 16 px margin put the two
          // labelled pills on visibly different lines; matching the bar's own
          // padding puts them on one.
          floatingActionButtonLocation: _ActionBarAlignedFabLocation(
            bottomMargin: context.designTokens.spacing.step4,
          ),
          floatingActionButton: launcherOwnsCreateAction
              ? null
              : DesignSystemBottomNavigationFabPadding(
                  child: floatingActionButton,
                ),
          body: _TasksTabPageBody(searchFocusNode: _searchFocusNode),
        ),
      ),
    );
  }
}

class _TasksTabPageBody extends ConsumerStatefulWidget {
  const new({required this.searchFocusNode});

  final FocusNode searchFocusNode;

  @override
  ConsumerState<_TasksTabPageBody> createState() => _TasksTabPageBodyState();
}

/// A constant notifier that never changes, used to avoid creating a new
/// [ValueNotifier] on every build in mobile mode.
final _noSelectionNotifier = ValueNotifier<String?>(null);

class _TasksTabPageBodyState extends ConsumerState<_TasksTabPageBody> {
  final _scrollController = ScrollController();
  final ValueNotifier<String?> _hoveredTaskIdNotifier = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(getIt<UserActivityService>().updateActivity);
    widget.searchFocusNode.addListener(_onSearchFocusChanged);
  }

  /// The search field shows while it has focus or text, so focus alone
  /// rebuilds the page.
  void _onSearchFocusChanged() => setState(() {});

  @override
  void dispose() {
    widget.searchFocusNode.removeListener(_onSearchFocusChanged);
    _scrollController
      ..removeListener(getIt<UserActivityService>().updateActivity)
      ..dispose();
    _hoveredTaskIdNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(journalPageControllerProvider(true));
    final controller = ref.read(journalPageControllerProvider(true).notifier);
    // One narrowing predicate for the whole page — the funnel tint, the
    // clause badge, the collapsed caption and the chip row all read the same
    // count, so they cannot claim different things about the same list.
    final liveFilter = liveTasksFilterFor(state);
    final activeFilterCount = taskFilterNarrowingClauseCount(liveFilter);
    final filtersActive = activeFilterCount > 0;
    // With no categories at all the controller selects the Unassigned
    // sentinel by itself; that is not a filter the user set, so an empty
    // list there is an empty journal, not a filter miss.
    final onlyAutoCategory =
        activeFilterCount == 1 &&
        setEquals(liveFilter.selectedCategoryIds, const {''}) &&
        (ref.watch(entitiesCacheServiceProvider)?.sortedCategories.isEmpty ??
            false);
    // Watched here (not only in the toggle widget) so flipping density
    // rebuilds every visible row.
    final compactList = ref.watch(taskListDensityControllerProvider);
    // An active due view is a function of the date: at midnight yesterday's
    // due-today rows become overdue without any task changing, so nothing
    // else would refresh the list.
    ref.listen(taskDueDayProvider, (_, _) async {
      if (ref.read(journalPageControllerProvider(true)).dueFilter !=
          TaskDueFilter.all) {
        await controller.refreshQuery(preserveVisibleItems: true);
      }
    });

    // Feeds the mobile sidebar's Recents list. Read lazily: the controller
    // is only created once a search is actually typed. A cleared field needs
    // no hook of its own — the search field reports it as a change to ''.
    RecentSearchesController recents() =>
        ref.read(recentSearchesControllerProvider.notifier);

    final tokens = context.designTokens;

    // A resolved saved view is the *named* abstraction of its clause shape,
    // so the title names it; ad-hoc clauses are counted instead. The title
    // row never scrolls away, so a narrowed list always says so even while
    // the chip lanes are off screen.
    final activeSavedFilterId = ref.watch(currentSavedTaskFilterIdProvider);
    final savedFilters =
        ref.watch(savedTaskFiltersControllerProvider).value ??
        const <SavedTaskFilter>[];
    final narrowing = activeSavedFilterId == null
        ? null
        : savedFilters
              .where((filter) => filter.id == activeSavedFilterId)
              .firstOrNull
              ?.name;
    // Not while a query is typed: a task search looks past most clauses
    // (ADR 0149), so a view name or clause count here would claim narrowing
    // the list is not doing. The chip lane says which clauses still apply.
    final titleSuffix = state.match.trim().isNotEmpty
        ? null
        : narrowing ??
              (filtersActive
                  ? context.messages.tasksCompactFilterCount(activeFilterCount)
                  : null);

    // The compact state of the header: this row alone stays put above the
    // scroll view. Its top inset (spacing.step3, 8 px) lives in
    // [TabSectionTitleRow].
    // On a phone search is behind its glyph: the field appears while it has
    // focus or holds a query — a typed search is never hidden — and the
    // glyph wears the activated treatment for as long as a query narrows the
    // list. Desktop has the room and no keyboard to cover the list, so the
    // field is always there at the foot of the pane and the glyph is gone.
    final desktop = isDesktopLayout(context);
    final searchFocus = widget.searchFocusNode;
    final searchVisible =
        desktop || searchFocus.hasFocus || state.match.isNotEmpty;
    final titleRow = TabSectionTitleRow(
      title: context.messages.navTabTitleTasks,
      titleAction: desktop
          ? null
          : TabHeaderIconButton(
              key: tasksSearchToggleKey,
              icon: LottiIcons.search,
              tooltip: context.messages.searchTasksHint,
              active: state.match.isNotEmpty,
              // Tapping it with the field open and empty puts the field
              // away.
              onPressed: searchFocus.hasFocus
                  ? searchFocus.unfocus
                  : searchFocus.requestFocus,
            ),
      titleTrailing: const NotificationBell(),
      titleSuffix: titleSuffix == null
          ? null
          : Text(
              '· $titleSuffix',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
    );

    // The expanded state adds these lanes. They are the scroll view's
    // floating header, so they need the page's own opaque plane: released
    // half-way they finish their slide OVER the list.
    final filterLanes = ColoredBox(
      color: tokens.colors.background.level01,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Desktop saved filters live under Tasks in the global sidebar.
          // Mobile retains the compact task-pane switcher because it has no
          // persistent navigation sidebar.
          if (!isDesktopLayout(context)) const SavedTaskFilterRail(),
          // One lane, on every layout: Filters, then what is burning
          // (Overdue, Due today) beside it while they fit — all three the
          // same DsPill, so one height (28 px) and one baseline. The lane
          // brings its own spacing.step2 (4 px) above and below; the title
          // row already carries ~10 px of slack under its glyphs.
          TaskDueViewsStrip(
            leading: _TasksFiltersPill(
              active: filtersActive,
              onTap: () => showTaskFilterModal(context, showTasks: true),
            ),
          ),
          const _TasksTabActiveFilters(),
        ],
      ),
    );

    // While shown, search floats as glass over the foot of the list — one
    // step above the launcher's row on a phone (and so just above the
    // keyboard), above the Add-task pill (TapTargets.minimum tall,
    // spacing.step4 off the pane's bottom edge) on desktop. It keeps the row
    // to itself.
    final searchGap = tokens.spacing.step3;
    final searchBottom = mobileNavigationLauncherOwnsPageActions(context)
        ? DesignSystemBottomNavigationBar.occupiedHeight(context) +
              tokens.spacing.step2
        : tokens.spacing.step4 + TapTargets.minimum + searchGap;
    final search = DesignSystemSearch(
      glass: true,
      focusNode: widget.searchFocusNode,
      hintText: context.messages.searchTasksHint,
      size: DesignSystemSearchSize.small,
      initialText: state.match,
      onChanged: (value) {
        unawaited(controller.setSearchString(value));
        recents().noteQuery(RecentSearchSurface.tasks, value);
      },
      onClear: () {
        unawaited(controller.setSearchString(''));
      },
      onSearchPressed: (value) {
        unawaited(controller.setSearchString(value));
        unawaited(recents().record(RecentSearchSurface.tasks, value));
      },
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<String?>(
        valueListenable: isDesktopLayout(context)
            ? ref.read(navServiceProvider).desktopSelectedTaskId
            : _noSelectionNotifier,
        builder: (context, activeTaskId, _) => Stack(
          children: [
            Column(
              children: [
                titleRow,
                Expanded(
                  child: RefreshIndicator(
                    // Keep the current page's items visible while re-fetching
                    // so pull-to-refresh swaps the list atomically instead of
                    // blanking it mid-animation.
                    onRefresh: () =>
                        controller.refreshQuery(preserveVisibleItems: true),
                    child: CustomScrollView(
                      scrollCacheExtent: const ScrollCacheExtent.pixels(1500),
                      physics: const AlwaysScrollableScrollPhysics(),
                      controller: _scrollController,
                      // Dragging the list puts the keyboard away, and with
                      // it an empty search field.
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        // Floating + snap, at the lanes' own height: they
                        // leave and return 1:1 with the scroll, and a
                        // gesture that ends half-way is finished over
                        // MotionDurations.medium1 (250 ms) on
                        // MotionCurves.standard. `overlay` slides them over
                        // the list, so the snap never reflows the rows
                        // being read. A SliverAppBar cannot do this: the
                        // lanes wrap and come and go, and it needs its
                        // expanded height up front.
                        SliverFloatingHeader(
                          snapMode: FloatingHeaderSnapMode.overlay,
                          animationStyle: reduceMotion
                              ? AnimationStyle.noAnimation
                              : const AnimationStyle(
                                  duration: MotionDurations.medium1,
                                  reverseDuration: MotionDurations.medium1,
                                  curve: MotionCurves.standard,
                                  reverseCurve: MotionCurves.standard,
                                ),
                          child: filterLanes,
                        ),
                        // The seat hairline, pinned AFTER the lanes: it
                        // rides their bottom edge while they show and rests
                        // under the title row once they are gone, so both
                        // header states end in one line that never pops.
                        PinnedHeaderSliver(
                          child: SizedBox(
                            height: 1,
                            child: ColoredBox(
                              color: TaskShowcasePalette.border(context),
                            ),
                          ),
                        ),
                        if (state.pagingController case final pagingController?)
                          PagingListener<int, JournalEntity>(
                            key: const ValueKey('tasks-tab-paged-list'),
                            controller: pagingController,
                            builder: (context, pagingState, fetchNextPage) {
                              final entries = buildTaskBrowseEntries(
                                items: pagingState.items,
                                sortOption: state.sortOption,
                                now: clock.now(),
                                hasNextPage: pagingState.hasNextPage,
                                // While a search is typed its word matches
                                // stand in one section, best match first,
                                // and what meaning added in the next.
                                searchResults: state.match.trim().isNotEmpty,
                                relatedByMeaning: state.relatedByMeaningIds,
                              );
                              final entryIndexByTaskId = <String, int>{
                                for (var i = 0; i < entries.length; i++)
                                  entries[i].task.meta.id: i,
                              };

                              return PagedSliverList<int, JournalEntity>(
                                state: pagingState,
                                fetchNextPage: fetchNextPage,
                                builderDelegate:
                                    PagedChildBuilderDelegate<JournalEntity>(
                                      invisibleItemsThreshold: 10,
                                      firstPageProgressIndicatorBuilder: (_) =>
                                          const TaskListSpinner(),
                                      newPageProgressIndicatorBuilder: (_) =>
                                          const TaskListSpinner(inline: true),
                                      // Retrying re-requests the page that
                                      // failed, first or later.
                                      firstPageErrorIndicatorBuilder: (_, _) =>
                                          TaskListErrorState(
                                            onRetry: fetchNextPage,
                                          ),
                                      newPageErrorIndicatorBuilder: (_, _) =>
                                          TaskListErrorState(
                                            onRetry: fetchNextPage,
                                          ),
                                      // The sliver has no horizontal inset, so
                                      // this indicator must bring its own — a
                                      // message long enough to wrap (long
                                      // locale, large text scale) otherwise
                                      // renders flush against the screen edge.
                                      noItemsFoundIndicatorBuilder: (context) =>
                                          Padding(
                                            padding: EdgeInsets.only(
                                              top: context
                                                  .designTokens
                                                  .spacing
                                                  .step9,
                                            ),
                                            child: TaskListEmptyState(
                                              query: state.match,
                                              filtersActive:
                                                  filtersActive &&
                                                  !onlyAutoCategory,
                                              pullRequestSearch:
                                                  pullRequestSearchRef(
                                                    state.match,
                                                  ) !=
                                                  null,
                                              onClearSearch: () => controller
                                                  .setSearchString(''),
                                              onClearFilters: () =>
                                                  _clearAll(controller, false),
                                            ),
                                          ),
                                      itemBuilder: (context, item, index) {
                                        if (item is! Task) {
                                          return const SizedBox.shrink();
                                        }
                                        final entryIndex =
                                            entryIndexByTaskId[item.meta.id];
                                        if (entryIndex == null) {
                                          return const SizedBox.shrink();
                                        }
                                        final entry = entries[entryIndex];

                                        final distance = state.showDistances
                                            ? state.vectorSearchDistances[item
                                                  .meta
                                                  .id]
                                            : null;

                                        return KeyedSubtree(
                                          key: ValueKey(item.meta.id),
                                          child: DetailContentWidth(
                                            // Room for the density toggle in
                                            // the gutter; the item insets its
                                            // card back by the same amount.
                                            endBleed: entryIndex == 0
                                                ? tabHeaderTrailingBleed(
                                                    context.designTokens,
                                                  )
                                                : 0,
                                            child: TaskBrowseListItem(
                                              entry: entry,
                                              searchHit: state
                                                  .taskSearchHits[item.meta.id],
                                              sortOption: state.sortOption,
                                              showCreationDate:
                                                  state.showCreationDate,
                                              showDueDate: state.showDueDate,
                                              showCoverArt: true,
                                              // When the user has narrowed the list
                                              // to a single status via the filter,
                                              // every row would carry the same
                                              // chip — drop it. With 0 (no filter)
                                              // or 2+ statuses selected the chip
                                              // disambiguates rows, and so it does
                                              // in a search, which reaches every
                                              // status (ADR 0149).
                                              showStatus:
                                                  state.match
                                                      .trim()
                                                      .isNotEmpty ||
                                                  state
                                                          .selectedTaskStatuses
                                                          .length !=
                                                      1,
                                              compact: compactList,
                                              // The density toggle rides the
                                              // first section-header line so
                                              // it costs the header no row of
                                              // its own.
                                              sectionHeaderTrailing:
                                                  entryIndex == 0
                                                  ? const _TaskListDensityToggle()
                                                  : null,
                                              vectorDistance: distance,
                                              previousTaskIdInSection:
                                                  entryIndex > 0 &&
                                                      !entry.isFirstInSection
                                                  ? entries[entryIndex - 1]
                                                        .task
                                                        .meta
                                                        .id
                                                  : null,
                                              nextTaskIdInSection:
                                                  !entry.isLastInSection &&
                                                      entryIndex <
                                                          entries.length - 1
                                                  ? entries[entryIndex + 1]
                                                        .task
                                                        .meta
                                                        .id
                                                  : null,
                                              selectedTaskId: activeTaskId,
                                              hoveredTaskIdNotifier:
                                                  _hoveredTaskIdNotifier,
                                              // openTask, not a beam: the
                                              // desktop URL keeps the task a
                                              // linked task was opened from, so
                                              // beaming to it is a no-op.
                                              onTap: () => ref
                                                  .read(navServiceProvider)
                                                  .openTask(item.meta.id),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                              );
                            },
                          )
                        else
                          const SliverToBoxAdapter(
                            child: TaskListSpinner(),
                          ),
                        // Clears everything floating over the foot of the
                        // list: whatever the search field stands on (the
                        // launcher row with any activity island, or the
                        // Add-task pill), the field at the ambient text
                        // scale, and one gap above it.
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height:
                                searchBottom +
                                MediaQuery.textScalerOf(
                                  context,
                                ).scale(TapTargets.minimum) +
                                searchGap,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: searchBottom,
              // Always mounted, so a focus request (the glyph, Primary+F)
              // has a field to land on; hidden it takes no taps and no
              // semantics. It rises half its height while fading in over
              // MotionDurations.short4 (200 ms).
              child: IgnorePointer(
                ignoring: !searchVisible,
                child: ExcludeSemantics(
                  excluding: !searchVisible,
                  child: AnimatedSlide(
                    offset: searchVisible ? Offset.zero : const Offset(0, 0.5),
                    duration: reduceMotion
                        ? Duration.zero
                        : MotionDurations.short4,
                    curve: MotionCurves.emphasizedDecelerate,
                    child: AnimatedOpacity(
                      opacity: searchVisible ? 1 : 0,
                      duration: reduceMotion
                          ? Duration.zero
                          : MotionDurations.short4,
                      curve: MotionCurves.standard,
                      child: DetailContentWidth(child: search),
                    ),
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

// ignore: specify_nonobvious_property_types
final _visibleProjectsTitleProvider =
    FutureProvider.autoDispose<Map<String, String>>((ref) async {
      final projects = await ref.read(journalDbProvider).getVisibleProjects();
      return <String, String>{
        for (final project in projects) project.meta.id: project.data.title,
      };
    });

/// Returns the task list to its RESTING view: the default open-work status
/// set, every optional facet cleared, and no search query.
///
/// Deliberately not [SavedTaskFilterActivator.clearToDefault], which the
/// rail's "All" pill uses: that writes an EMPTY status set, and
/// `JournalPageController._buildQueryParams` reads empty as "every status",
/// so it deliberately *widens* the list to include done, rejected and parked
/// tasks. "All tasks" means that; "Clear all" does not — a user removing
/// their filters expects the view they started from, not one with more in it
/// than they have ever seen.
///
/// The two writes are sequenced rather than raced: they target one controller
/// and each triggers its own query refresh, so `Future.wait` would interleave
/// them non-deterministically.
Future<void> _clearAll(
  JournalPageController controller,
  bool searchActive,
) async {
  await controller.applyBatchFilterUpdate(
    statuses: defaultSelectedTaskStatuses,
    categoryIds: const <String>{},
    labelIds: const <String>{},
    projectIds: const <String>{},
    priorities: const <String>{},
    sortOption: TaskSortOption.byPriority,
    agentAssignmentFilter: AgentAssignmentFilter.all,
    dueFilter: TaskDueFilter.all,
  );
  if (searchActive) await controller.setSearchString('');
}

/// The entity's own colour where it has one, falling back to the page accent.
///
/// Same resolution the saved-filter rail and the task rows use, so one
/// category reads as one colour everywhere on the page.
Color _entityAccent(String? hex, Color fallback) =>
    hex == null || hex.isEmpty ? fallback : colorFromCssHex(hex);

/// Creates a task from the task list's *current* filters and opens it.
///
/// The launcher's docked action resolves the filter context at tap time
/// rather than capturing it when the row was built: the row lives in the app
/// shell, outside this page, and a filter changed since the last shell
/// rebuild would otherwise create a task under the previous selection.
Future<void> createTaskFromTaskListFilters(WidgetRef ref) {
  return _defaultCreateTaskPressed(
    ref,
    TaskCreationFilterContext.fromPageState(
      ref.read(journalPageControllerProvider(true)),
    ),
  );
}

/// The task list's create action as the mobile navigation launcher shows it.
///
/// The launcher docks it beside Navigate while the Tasks tab is on screen,
/// which is why this page drops its own floating button there — the action
/// does not disappear, it moves onto the launcher's row. It keeps the FAB's
/// wording for the same reason the FAB has one: the app creates entries,
/// habits and goals from the same glyph elsewhere, so a bare plus would not
/// say what this one makes.
MobileNavDockAction tasksTabDockAction(BuildContext context, WidgetRef ref) =>
    MobileNavDockAction.worded(
      label: context.messages.addActionCreateTask,
      icon: LottiIcons.add,
      onPressed: () => unawaited(createTaskFromTaskListFilters(ref)),
    );
