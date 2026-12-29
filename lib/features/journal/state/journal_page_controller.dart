import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/task_search_hit.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/journal/state/journal_filter_persistence.dart';
import 'package:lotti/features/journal/state/journal_page_subscriptions.dart';
import 'package:lotti/features/journal/state/journal_paging_controller.dart';
import 'package:lotti/features/journal/state/journal_query_runner.dart';
import 'package:lotti/features/journal/utils/entry_type_gating.dart';
import 'package:lotti/features/journal/utils/entry_types.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';

part 'journal_page_controller_filters.dart';

/// Controller for managing journal/tasks page state.
///
/// Uses a family provider pattern with showTasks as the family key.
/// keepAlive: true to preserve state when switching tabs.
final NotifierProviderFamily<JournalPageController, JournalPageState, bool>
journalPageControllerProvider =
    NotifierProvider.family<JournalPageController, JournalPageState, bool>(
      JournalPageController.new,
      name: 'journalPageControllerProvider',
    );

class JournalPageController extends Notifier<JournalPageState>
    with _JournalPageFilters {
  new([this._showTasks = false]);

  // Storage keys
  static const tasksCategoryFiltersKey = 'TASKS_CATEGORY_FILTERS';
  static const journalCategoryFiltersKey = 'JOURNAL_CATEGORY_FILTERS';
  static const int pageSize = JournalQueryRunner.pageSize;

  /// Canonical list of task-status strings persisted in the DB.
  ///
  /// Kept here alongside the controller that drives the query so the
  /// paging layer does not depend on the tasks UI module to know what
  /// "all statuses" means.
  static const List<String> allTaskStatusValues = <String>[
    'OPEN',
    'GROOMED',
    'IN PROGRESS',
    'BLOCKED',
    'ON HOLD',
    'DONE',
    'REJECTED',
  ];

  // Delegates
  late final JournalFilterPersistence _persistence;
  late final JournalQueryRunner _queryRunner;
  late final JournalPageSubscriptions _subscriptions;
  late final DomainLogger _domainLogger;
  StreamSubscription<int>? _navIndexSubscription;

  // Internal state (mutable for efficiency, exposed via immutable state)
  bool _isVisible = false;
  bool _needsRefreshOnVisible = false;
  Set<String> _lastIds = {};
  @override
  Set<String> _selectedEntryTypes = entryTypes.toSet().difference(
    quietEntryTypes,
  );
  @override
  Set<DisplayFilter> _filters = {};
  bool _enableEvents = false;
  bool _enableHabits = false;
  bool _enableDashboards = false;
  bool _enableRelationships = false;

  /// Types the filter gained after the persisted selection was saved, not
  /// yet offered to it — they join the selection once they are (see
  /// [_adoptPendingEntryTypes]).
  Set<String> _pendingEntryTypes = {};
  bool _enableProjects = false;
  String _query = '';
  bool _showPrivateEntries = false;
  final bool _showTasks;
  Set<String> _rawCategoryIds = {};

  @override
  Set<String> get _selectedCategoryIds => _rawCategoryIds;

  /// Lockdown owns the category axis: while it is active, category edits
  /// (chips, the filter sheet's Apply, saved filters) are dropped so the raw
  /// selection — the one persisted and shown again on exit — survives the
  /// demo untouched. The applied filter is [_effectiveCategoryIds] either
  /// way, so nothing the user could pick would change what is shown.
  @override
  set _selectedCategoryIds(Set<String> value) {
    if (ref.read(lockdownControllerProvider).isActive) return;
    _rawCategoryIds = value;
  }

  @override
  Set<String> _selectedProjectIds = {};
  @override
  Set<String> _selectedLabelIds = {};
  @override
  Set<String> _selectedPriorities = {};
  Set<String> _fullTextMatches = {};

  /// Bumped by every [refreshQuery]. A query run writes the shared search
  /// state — its matches, its hits, what meaning added — only while it is
  /// still the latest, so a slower run for an earlier keystroke cannot land
  /// over a newer one.
  int _queryGeneration = 0;

  @override
  TaskSortOption _sortOption = TaskSortOption.byPriority;
  @override
  bool _showCreationDate = false;
  @override
  bool _showDueDate = true;
  bool _showCoverArt = true;
  bool _showProjectsHeader = true;
  bool _showDistances = false;
  @override
  AgentAssignmentFilter _agentAssignmentFilter = AgentAssignmentFilter.all;
  @override
  TaskDueFilter _dueFilter = TaskDueFilter.all;
  int? _postFilterNextRawOffset;
  @override
  Set<String> _selectedTaskStatuses = {...defaultSelectedTaskStatuses};

  @override
  JournalPageState build() {
    // Initialize services
    final db = ref.read(journalDbProvider);
    final settingsDb = ref.read(settingsDbProvider);
    final updateNotifications = ref.read(updateNotificationsProvider);
    final entitiesCacheService = getIt<EntitiesCacheService>();
    _domainLogger = ref.read(domainLoggerProvider);

    // Initialize delegates
    _persistence = JournalFilterPersistence(
      settingsDb,
      domainLogger: _domainLogger,
    );
    _queryRunner = JournalQueryRunner(
      db: db,
      fts5Db: getIt.get<Fts5Db>,
      entitiesCacheService: entitiesCacheService,
      domainLogger: _domainLogger,
    );
    _subscriptions = JournalPageSubscriptions(
      db: db,
      updateNotifications: updateNotifications,
    );

    // Visibility tracking is driven by the top-level nav index. The
    // controller starts visible if its tab is the active one when
    // build() runs (the page provider is keepAlive, so the first build
    // typically coincides with the tab being shown).
    final navService = ref.read(navServiceProvider);
    _isVisible = navService.index == _myTabIndex(navService);
    _navIndexSubscription = navService.getIndexStream().listen(
      _handleNavIndex,
    );

    // Initialize category selection for tasks tab
    if (_showTasks) {
      final allCategoryIds = entitiesCacheService.sortedCategories
          .map((e) => e.id)
          .toSet();
      if (allCategoryIds.isEmpty) {
        _selectedCategoryIds = {''};
      }
    }

    // Lockdown narrows the effective category filter (see
    // [_effectiveCategoryIds]); entering or leaving it must re-query, and the
    // emitted state must show the clamped selection so chips and the filter
    // modal reflect what is actually being shown.
    ref.listen(lockdownControllerProvider, (previous, next) {
      _emitState();
      unawaited(refreshQuery());
    });

    // Create pagination controller
    final controller = _createPagingController()..fetchNextPage();

    // Set up subscriptions
    _subscriptions.setup(
      showTasks: _showTasks,
      onPrivateFlagChanged: (showPrivate) {
        _showPrivateEntries = showPrivate;
        _emitState();
      },
      onJournalConfigFlagsChanged: _onJournalConfigFlagsChanged,
      onUpdateNotification: (affectedIds) =>
          _onUpdateNotification(affectedIds, showTasks: _showTasks),
    );

    // Load persisted filters
    _loadPersistedFilters();
    _loadPersistedEntryTypes();

    // Clean up on dispose
    ref.onDispose(() {
      _subscriptions.dispose();
      _navIndexSubscription?.cancel();
      controller.dispose();
    });

    return JournalPageState(
      showTasks: _showTasks,
      pagingController: controller,
      selectedEntryTypes: _selectedEntryTypes.toList(),
      allowedEntryTypes: _allowedEntryTypes(),
      selectedCategoryIds: _effectiveCategoryIds,
      selectedProjectIds: _selectedProjectIds,
      selectedLabelIds: _selectedLabelIds,
      selectedPriorities: _selectedPriorities,
      taskStatuses: allTaskStatusValues,
      selectedTaskStatuses: _selectedTaskStatuses,
      sortOption: _sortOption,
      showCreationDate: _showCreationDate,
      showDueDate: _showDueDate,
      showCoverArt: _showCoverArt,
      showProjectsHeader: _showProjectsHeader,
      showDistances: _showDistances,
    );
  }

  // ---------------------------------------------------------------
  // Paging controller
  // ---------------------------------------------------------------

  PagingController<int, JournalEntity> _createPagingController() {
    return JournalPagingController(
      getNextPageKey: _getNextPageKey,
      fetchPage: _fetchPage,
      domainLogger: _domainLogger,
    );
  }

  int? _getNextPageKey(
    PagingState<int, JournalEntity> pagingState, {
    bool consumePostFilterOffset = true,
  }) {
    final currentKeys = pagingState.keys;
    if (currentKeys.isEmpty) return 0;
    if (!pagingState.hasNextPage) return null;
    final currentPages = pagingState.pages;
    if (currentPages.isNotEmpty && currentPages.last.length < pageSize) {
      return null;
    }
    if (_postFilterNextRawOffset != null) {
      final offset = _postFilterNextRawOffset!;
      if (consumePostFilterOffset) _postFilterNextRawOffset = null;
      return offset;
    }
    // Keys and pages grow in lockstep; the next raw offset is past the last
    // page. (`currentKeys` is non-empty here, so equal lengths imply a last
    // page exists.)
    return currentKeys.last +
        (currentPages.length == currentKeys.length
            ? currentPages.last.length
            : 0);
  }

  // ---------------------------------------------------------------
  // Subscription callbacks
  // ---------------------------------------------------------------

  void _onJournalConfigFlagsChanged(JournalConfigFlags flags) {
    final result = JournalPageSubscriptions.applyJournalConfigFlags(
      flags: flags,
      enableEvents: _enableEvents,
      enableHabits: _enableHabits,
      enableDashboards: _enableDashboards,
      enableRelationships: _enableRelationships,
      enableProjects: _enableProjects,
      selectedEntryTypes: _selectedEntryTypes,
      selectedProjectIds: _selectedProjectIds,
    );

    final prevSelection = _selectedEntryTypes;
    _enableEvents = result.enableEvents;
    _enableHabits = result.enableHabits;
    _enableDashboards = result.enableDashboards;
    _enableRelationships = result.enableRelationships;
    _enableProjects = result.enableProjects;
    _selectedEntryTypes = result.selectedEntryTypes;
    _selectedProjectIds = result.selectedProjectIds;
    _adoptPendingEntryTypes();

    _emitState();

    if (result.shouldRefresh) {
      unawaited(refreshQuery(preserveVisibleItems: true));
    }
    if (!setEquals(prevSelection, _selectedEntryTypes)) {
      persistEntryTypes();
    }
  }

  Future<void> _onUpdateNotification(
    Set<String> affectedIds, {
    required bool showTasks,
  }) async {
    if (_isVisible) {
      String idMapper(JournalEntity entity) => entity.meta.id;
      final displayedIds =
          state.pagingController?.value.items.map(idMapper).toSet() ??
          <String>{};
      final affectsDisplayedItems = displayedIds
          .intersection(affectedIds)
          .isNotEmpty;

      if (showTasks) {
        if (affectsDisplayedItems) {
          await refreshQuery(preserveVisibleItems: true);
          return;
        }
        final savedOffset = _postFilterNextRawOffset;
        final newIds = (await _runQuery(0)).map(idMapper).toSet();
        _postFilterNextRawOffset = savedOffset;
        if (!setEquals(_lastIds, newIds)) {
          _lastIds = newIds;
          await refreshQuery(preserveVisibleItems: true);
        }
      } else {
        if (affectsDisplayedItems) {
          await refreshQuery(preserveVisibleItems: true);
        }
      }
    } else {
      _needsRefreshOnVisible = true;
    }
  }

  // ---------------------------------------------------------------
  // State emission
  // ---------------------------------------------------------------

  @override
  void _emitState() {
    state = state.copyWith(
      match: _query,
      filters: _filters,
      showPrivateEntries: _showPrivateEntries,
      showTasks: _showTasks,
      selectedEntryTypes: _selectedEntryTypes.toList(),
      allowedEntryTypes: _allowedEntryTypes(),
      fullTextMatches: _fullTextMatches,
      selectedTaskStatuses: _selectedTaskStatuses,
      selectedCategoryIds: _effectiveCategoryIds,
      selectedProjectIds: _selectedProjectIds,
      selectedLabelIds: _selectedLabelIds,
      selectedPriorities: _selectedPriorities,
      sortOption: _sortOption,
      showCreationDate: _showCreationDate,
      showDueDate: _showDueDate,
      showCoverArt: _showCoverArt,
      showProjectsHeader: _showProjectsHeader,
      showDistances: _showDistances,
      agentAssignmentFilter: _agentAssignmentFilter,
      dueFilter: _dueFilter,
      enableProjects: _enableProjects,
    );
  }

  // ---------------------------------------------------------------
  // Search and query
  // ---------------------------------------------------------------

  /// Runs the search for [query], keeping the results on screen until the new
  /// ones replace them: a semantic search waits on the embedding model, and
  /// emptying the list for each keystroke made it flicker.
  Future<void> setSearchString(String query) async {
    _query = query;
    await refreshQuery(preserveVisibleItems: true);
  }

  @override
  Future<void> refreshQuery({bool preserveVisibleItems = false}) async {
    _queryGeneration++;
    _queryRunner.clearCache();
    _emitState();

    final pagingController = state.pagingController;
    if (pagingController == null) {
      _domainLogger.log(
        LogDomain.persistence,
        'refreshQuery called but pagingController is null',
        subDomain: 'JournalPageController',
        level: InsightLevel.warn,
      );
      return;
    }

    if (preserveVisibleItems &&
        pagingController is JournalPagingController &&
        pagingController.hasVisibleItems) {
      await pagingController.refreshLoadedPages(
        runQuery: _runQuery,
        requiresSequential: _requiresSequentialRetainedRefresh,
        pageSize: pageSize,
        isMounted: () => ref.mounted,
        onPostFilterOffset: (offset) => _postFilterNextRawOffset = offset,
        onLeadingItems: _rememberLeadingTaskIds,
      );
      return;
    }

    pagingController
      ..refresh()
      ..fetchNextPage();
  }

  /// Tab index that this controller's page lives at, derived from
  /// `showTasks`. The tasks tab is always at index 0; the journal tab
  /// position depends on which other tabs are enabled, so we ask the
  /// NavService for it.
  int _myTabIndex(NavService navService) =>
      _showTasks ? navService.tasksIndex : navService.journalIndex;

  /// Drains a deferred refresh when this controller's tab becomes the
  /// active top-level tab. Updates from the DB stream while the tab is
  /// hidden are coalesced via `_needsRefreshOnVisible`; this method
  /// fires the held-back refresh on the inactive→active edge.
  void _handleNavIndex(int newIndex) {
    if (!ref.mounted) return;

    final isVisible = newIndex == _myTabIndex(ref.read(navServiceProvider));
    if (!_isVisible && isVisible && _needsRefreshOnVisible) {
      _needsRefreshOnVisible = false;
      unawaited(refreshQuery(preserveVisibleItems: true));
    }
    _isVisible = isVisible;
  }

  Future<List<JournalEntity>> _fetchPage(int pageKey) async {
    try {
      final items = await _runQuery(pageKey);
      if (pageKey == 0) _rememberLeadingTaskIds(items);
      return items;
    } catch (error, stackTrace) {
      if (kDebugMode) print('Error in _fetchPage: $error\n$stackTrace');
      rethrow;
    }
  }

  Future<List<JournalEntity>> _runQuery(
    int pageKey, {
    void Function(int? nextRawOffset)? setPostFilterNextRawOffset,
  }) async {
    final applyOffset =
        setPostFilterNextRawOffset ??
        (int? value) => _postFilterNextRawOffset = value;

    final params = _buildQueryParams();
    final generation = _queryGeneration;
    bool current() => generation == _queryGeneration && ref.mounted;

    // A search is one page (see [JournalQueryRunner.runQuery]), so a later
    // page has nothing to run.
    if (pageKey > 0 && params.query.trim().isNotEmpty) {
      if (current()) applyOffset(null);
      return const <JournalEntity>[];
    }

    // A pasted pull request link is a lookup, not a search.
    final pullRequestTasks = await _queryRunner.runPullRequestSearch(params);
    if (pullRequestTasks != null) {
      if (current()) {
        applyOffset(null);
        _fullTextMatches = {for (final task in pullRequestTasks) task.meta.id};
        _showTaskSearchHits(const {});
        _showRelatedByMeaning(const [], const {});
      }
      return pullRequestTasks;
    }

    // The words and the meaning are searched at once; either finds nothing
    // for a blank query.
    final (matches, meaning) = await (
      _queryRunner.fts5Search(params),
      _queryRunner.meaningSearch(params),
    ).wait;
    // What meaning found that the words did not; it follows the word matches.
    final related = [
      for (final id in meaning.ids)
        if (!matches.ids.contains(id)) id,
    ];
    if (current()) {
      _fullTextMatches = matches.ids;
      _showTaskSearchHits(matches.taskHits);
      _showRelatedByMeaning(related, meaning.distances);
    }
    return _queryRunner.runQuery(
      params,
      pageKey,
      // This run's own matches: the shared ones may belong to a newer query.
      fullTextMatches: matches.ids,
      relatedByMeaning: related,
      setPostFilterNextRawOffset: (offset) {
        if (current()) applyOffset(offset);
      },
    );
  }

  /// Publishes where the live full-text search found each task — the
  /// snippets the result cards show — and drops them for a lookup, which
  /// has none.
  void _showTaskSearchHits(Map<String, TaskSearchHit> hits) {
    if (mapEquals(state.taskSearchHits, hits)) return;
    state = state.copyWith(taskSearchHits: hits);
  }

  /// Publishes what search by meaning added to the results, and how near
  /// each of its results was, for the heading over them and the distance
  /// read-out.
  void _showRelatedByMeaning(
    List<String> related,
    Map<String, double> distances,
  ) {
    final ids = related.toSet();
    if (setEquals(state.relatedByMeaningIds, ids) &&
        mapEquals(state.vectorSearchDistances, distances)) {
      return;
    }
    state = state.copyWith(
      relatedByMeaningIds: ids,
      vectorSearchDistances: distances,
    );
  }

  /// The entry types active feature flags currently permit — the baseline the
  /// un-narrowed selection matches. Mirrors the reconciliation in
  /// [JournalPageSubscriptions.applyJournalConfigFlags].
  List<String> _allowedEntryTypes() => computeAllowedEntryTypes(
    events: _enableEvents,
    habits: _enableHabits,
    dashboards: _enableDashboards,
    relationships: _enableRelationships,
  );

  /// The category filter actually applied: the user's selection, clamped to
  /// the lockdown set while lockdown is active.
  ///
  /// The raw [_selectedCategoryIds] is what gets persisted, so a demo never
  /// rewrites the user's own filter; only the applied and displayed value is
  /// narrowed. See `LockdownState.restrict` for the clamping rules.
  Set<String> get _effectiveCategoryIds =>
      ref.read(lockdownControllerProvider).restrict(_selectedCategoryIds);

  JournalQueryParams _buildQueryParams() {
    // While a query is typed, a task search reaches every task in scope
    // (ADR 0149): the status, label, priority, project and agent selections
    // narrow the browsing list, not what a search finds — a done task is
    // often the one being looked for. Category (and lockdown with it), the
    // due view, starred and private mode still scope it.
    final searching = _showTasks && _query.trim().isNotEmpty;
    // An empty selection means "no status filter" → query across all statuses
    // rather than returning zero rows because `task_status IN ()` matches
    // nothing.
    final effectiveTaskStatuses = searching || _selectedTaskStatuses.isEmpty
        ? allTaskStatusValues.toSet()
        : _selectedTaskStatuses;
    return JournalQueryParams(
      showTasks: _showTasks,
      selectedEntryTypes: _selectedEntryTypes,
      selectedCategoryIds: _effectiveCategoryIds,
      selectedProjectIds: searching ? const {} : _selectedProjectIds,
      selectedLabelIds: searching ? const {} : _selectedLabelIds,
      selectedPriorities: searching ? const {} : _selectedPriorities,
      selectedTaskStatuses: effectiveTaskStatuses,
      sortOption: _sortOption,
      agentAssignmentFilter: searching
          ? AgentAssignmentFilter.all
          : _agentAssignmentFilter,
      filters: _filters,
      dueFilter: _showTasks ? _dueFilter : TaskDueFilter.all,
      query: _query,
      enableEvents: _enableEvents,
      enableHabits: _enableHabits,
      enableDashboards: _enableDashboards,
      enableRelationships: _enableRelationships,
    );
  }

  bool get _requiresSequentialRetainedRefresh =>
      _showTasks &&
      (_agentAssignmentFilter != AgentAssignmentFilter.all ||
          _selectedProjectIds.isNotEmpty);

  void _rememberLeadingTaskIds(Iterable<JournalEntity> items) {
    if (!_showTasks) return;
    _lastIds = items.map((entity) => entity.meta.id).toSet();
  }

  // ---------------------------------------------------------------
  // Filter mutation + persistence
  // ---------------------------------------------------------------

  String _getCategoryFiltersKey() {
    return _showTasks
        ? JournalPageController.tasksCategoryFiltersKey
        : JournalPageController.journalCategoryFiltersKey;
  }

  /// Completes once the filters saved by the last session are in [state]
  /// (or there turned out to be none). Until then the state holds the
  /// defaults, so a reader that acts on the filter right after a cold start
  /// — a task made from a home screen widget — awaits this first.
  Future<void> get persistedFiltersLoaded => _persistedFiltersLoaded.future;
  final _persistedFiltersLoaded = Completer<void>();

  Future<void> _loadPersistedFilters() async {
    final perTabKey = _getCategoryFiltersKey();
    final TasksFilter? loaded;
    try {
      loaded = await _persistence.loadFilters(perTabKey);
      if (loaded != null) {
        if (_showTasks) {
          _selectedTaskStatuses = loaded.selectedTaskStatuses;
          _selectedProjectIds = loaded.selectedProjectIds;
          _selectedLabelIds = loaded.selectedLabelIds;
          _selectedPriorities = loaded.selectedPriorities;
          _sortOption = loaded.sortOption;
          _showCreationDate = loaded.showCreationDate;
          _showDueDate = loaded.showDueDate;
          _showCoverArt = loaded.showCoverArt;
          _showProjectsHeader = loaded.showProjectsHeader;
          _showDistances = loaded.showDistances;
          _agentAssignmentFilter = loaded.agentAssignmentFilter;
          _dueFilter = loaded.dueFilter;
        } else {
          _selectedLabelIds = {};
          _selectedPriorities = {};
        }

        // Persisted state is the raw selection by definition — it bypasses the
        // lockdown guard on the setter.
        _rawCategoryIds = loaded.selectedCategoryIds;
        _emitState();
      }
    } finally {
      if (!_persistedFiltersLoaded.isCompleted) {
        _persistedFiltersLoaded.complete();
      }
    }
    if (loaded != null) await refreshQuery();
  }

  Future<void> _loadPersistedEntryTypes() async {
    final entryTypes = await _persistence.loadEntryTypes();
    if (entryTypes == null) return;
    _selectedEntryTypes = entryTypes;
    _pendingEntryTypes = await _persistence.loadPendingEntryTypes();
    final adopted = _adoptPendingEntryTypes();
    _emitState();
    if (adopted) {
      await persistEntryTypes();
    } else {
      await refreshQuery();
    }
  }

  /// Adds the pending types the filter now offers to the selection — a type
  /// added to the Logbook since the selection was saved, which its user
  /// never had the chance to deselect. A type behind a flag that is off
  /// stays pending until the flag turns on. Returns whether any joined; the
  /// caller persists, which records them as reconciled.
  bool _adoptPendingEntryTypes() {
    final offered = _pendingEntryTypes.intersection(
      _allowedEntryTypes().toSet(),
    );
    if (offered.isEmpty) return false;
    _selectedEntryTypes = _selectedEntryTypes.union(offered);
    _pendingEntryTypes = _pendingEntryTypes.difference(offered);
    return true;
  }

  @override
  Future<void> persistTasksFilter() async {
    // Swap visible items in place instead of clearing-then-refetching so the
    // list doesn't flicker when the user toggles a filter chip.
    await refreshQuery(preserveVisibleItems: true);
    await _persistTasksFilterWithoutRefresh();
  }

  Future<void> _persistTasksFilterWithoutRefresh() async {
    final filter = TasksFilter(
      selectedCategoryIds: _selectedCategoryIds,
      selectedProjectIds: _showTasks ? _selectedProjectIds : {},
      selectedTaskStatuses: _showTasks ? _selectedTaskStatuses : {},
      selectedLabelIds: _showTasks ? _selectedLabelIds : {},
      selectedPriorities: _showTasks ? _selectedPriorities : {},
      sortOption: _showTasks ? _sortOption : TaskSortOption.byPriority,
      showCreationDate: _showTasks && _showCreationDate,
      showDueDate: _showTasks && _showDueDate,
      showCoverArt: _showTasks && _showCoverArt,
      showProjectsHeader: _showTasks && _showProjectsHeader,
      showDistances: _showTasks && _showDistances,
      agentAssignmentFilter: _showTasks
          ? _agentAssignmentFilter
          : AgentAssignmentFilter.all,
      dueFilter: _showTasks ? _dueFilter : TaskDueFilter.all,
    );
    await _persistence.saveFilters(filter, _getCategoryFiltersKey());
  }

  @override
  Future<void> persistEntryTypes() async {
    await refreshQuery();
    await _persistence.saveEntryTypes(
      _selectedEntryTypes,
      offered: _allowedEntryTypes().toSet(),
    );
  }
}
