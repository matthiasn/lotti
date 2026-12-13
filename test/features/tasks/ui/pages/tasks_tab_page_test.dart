// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/saved_task_filter.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_search_hit.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/journal/state/journal_page_scope.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/ui/app_command_controller.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/recent_searches/domain/recent_search.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filter_activator.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filter_count_provider.dart';
import 'package:lotti/features/tasks/state/saved_filters/saved_task_filters_controller.dart';
import 'package:lotti/features/tasks/state/task_due_view_counts.dart';
import 'package:lotti/features/tasks/state/task_due_views_provider.dart';
import 'package:lotti/features/tasks/state/task_list_density_controller.dart';
import 'package:lotti/features/tasks/ui/pages/tasks_tab_page.dart';
import 'package:lotti/features/tasks/ui/saved_filters/mobile/saved_task_filter_rail.dart';
import 'package:lotti/features/tasks/ui/widgets/task_browse_list_item_rows.dart';
import 'package:lotti/features/tasks/ui/widgets/task_due_views_strip.dart';
import 'package:lotti/features/tasks/ui/widgets/task_list_states.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/fake_journal_page_controller.dart';
import '../../../../widget_test_utils.dart';
import '../../../recent_searches/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registerAllFallbackValues);

  late FakeJournalPageController fakeController;
  // What the due-date smart views count; nothing urgent unless a test says so.
  var dueViewCounts = TaskDueViewCounts.zero;
  late FakeRecentSearchesController fakeRecents;
  late TestGetItMocks getItMocks;
  late MockEntitiesCacheService mockEntitiesCacheService;
  late MockNavService mockNavService;
  late MockTimeService mockTimeService;
  late MockPersistenceLogic mockPersistenceLogic;
  late List<JournalEntity> tasks;
  late PagingController<int, JournalEntity> pagingController;

  setUp(() async {
    mockEntitiesCacheService = MockEntitiesCacheService();
    mockNavService = MockNavService();
    mockTimeService = MockTimeService();
    mockPersistenceLogic = MockPersistenceLogic();

    when(
      () => mockNavService.beamToNamed(any(), data: any(named: 'data')),
    ).thenReturn(null);
    when(
      () => mockTimeService.getStream(),
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockTimeService.linkedFrom).thenReturn(null);

    final workCategory = CategoryDefinition(
      id: 'cat-1',
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 1),
      name: 'Work',
      vectorClock: null,
      private: false,
      active: true,
      favorite: false,
      color: '#3355FF',
    );
    final focusLabel = LabelDefinition(
      id: 'label-1',
      name: 'Focus',
      color: '#FFAA00',
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 1),
      vectorClock: null,
      private: false,
    );

    when(
      () => mockEntitiesCacheService.getCategoryById('cat-1'),
    ).thenReturn(workCategory);
    when(
      () => mockEntitiesCacheService.getLabelById('label-1'),
    ).thenReturn(focusLabel);
    when(
      () => mockEntitiesCacheService.sortedCategories,
    ).thenReturn([workCategory]);
    when(() => mockEntitiesCacheService.sortedLabels).thenReturn([focusLabel]);
    when(() => mockEntitiesCacheService.showPrivateEntries).thenReturn(true);

    final mockUserActivityService = MockUserActivityService();
    when(mockUserActivityService.updateActivity).thenReturn(null);

    getItMocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<TimeService>(mockTimeService)
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<UserActivityService>(mockUserActivityService);
      },
    );
    when(
      () => getItMocks.journalDb.getProjectsForCategory(any()),
    ).thenAnswer((_) async => <ProjectEntry>[]);
    when(
      () => getItMocks.journalDb.getVisibleProjects(),
    ).thenAnswer((_) async => <ProjectEntry>[]);
    when(
      () => getItMocks.journalDb.getTaskEstimatesByIds(any()),
    ).thenAnswer((invocation) async {
      final ids = invocation.positionalArguments.first as Set<String>;
      return {for (final id in ids) id: null};
    });
    when(
      () => getItMocks.journalDb.getBulkLinkedTimeSpans(any()),
    ).thenAnswer((_) async => <String, List<LinkedEntityTimeSpan>>{});

    tasks = [
      TestTaskFactory.create(
        id: 'task-1',
        title: 'Write migration',
        categoryId: 'cat-1',
        dateFrom: DateTime(2026, 4, 8, 9),
        dateTo: DateTime(2026, 4, 8, 10),
      ),
      TestTaskFactory.create(
        id: 'task-2',
        title: 'Validate grouping',
        categoryId: 'cat-1',
        dateFrom: DateTime(2026, 4, 8, 11),
        dateTo: DateTime(2026, 4, 8, 12),
      ),
    ];

    pagingController =
        PagingController<int, JournalEntity>(
            getNextPageKey: (_) => null,
            fetchPage: (_) async => const <JournalEntity>[],
          )
          ..value = PagingState<int, JournalEntity>(
            pages: [tasks],
            keys: const [0],
            hasNextPage: false,
          );
  });

  tearDown(() async {
    pagingController.dispose();
    dueViewCounts = TaskDueViewCounts.zero;
    await tearDownTestGetIt();
  });

  JournalPageState state({
    Set<String> selectedLabelIds = const <String>{},
    Set<String> selectedCategoryIds = const <String>{'cat-1'},
    Set<String> selectedTaskStatuses = const <String>{'OPEN'},
    Set<String> selectedPriorities = const <String>{},
    Set<String> selectedProjectIds = const <String>{},
    bool enableProjects = false,
    AgentAssignmentFilter agentAssignmentFilter = AgentAssignmentFilter.all,
    TaskDueFilter dueFilter = TaskDueFilter.all,
    String match = '',
  }) {
    return JournalPageState(
      match: match,
      agentAssignmentFilter: agentAssignmentFilter,
      dueFilter: dueFilter,
      showTasks: true,
      pagingController: pagingController,
      taskStatuses: const ['OPEN', 'IN PROGRESS'],
      selectedTaskStatuses: selectedTaskStatuses,
      selectedCategoryIds: selectedCategoryIds,
      selectedLabelIds: selectedLabelIds,
      selectedPriorities: selectedPriorities,
      selectedProjectIds: selectedProjectIds,
      selectedEntryTypes: const ['Task'],
      fullTextMatches: const <String>{},
      enableProjects: enableProjects,
    );
  }

  List<Override> pageOverrides() => withServiceOverrides([
    ...getItServiceOverrides(),
    projectRepositoryProvider.overrideWithValue(MockProjectRepository()),
    journalPageScopeProvider.overrideWithValue(true),
    journalPageControllerProvider(true).overrideWith(() => fakeController),
    // The page asks the cache whether any category exists at all.
    entitiesCacheServiceProvider.overrideWithValue(mockEntitiesCacheService),
    fakeRecentSearches(fakeRecents = FakeRecentSearchesController()),
    taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
    taskDueViewCountsProvider.overrideWith((ref) async => dueViewCounts),
  ]);

  /// The desktop list pane reads the desktop selection; stub it before
  /// pumping the page at [desktopLayoutMediaQueryData].
  void stubDesktopSelection() => when(
    () => mockNavService.desktopSelectedTaskId,
  ).thenReturn(ValueNotifier<String?>(null));

  /// [desktop] pumps the page on a desktop-wide window — the one place it
  /// still floats its own create button. On a phone the mobile navigation
  /// launcher docks that action on its own row, so the FAB tests below run
  /// at desktop width.
  Widget buildSubject({
    required JournalPageState state,
    TasksTabCreateTaskCallback? onCreateTaskPressed,
    TasksTabPageController? controller,
    MediaQueryData? mediaQueryData,
    bool desktop = false,
  }) {
    fakeController = FakeJournalPageController(state);
    if (desktop) stubDesktopSelection();

    return makeTestableWidgetNoScroll(
      AppCommandHost(
        handlers: const {},
        platform: TargetPlatform.windows,
        child: TasksTabPage(
          onCreateTaskPressed: onCreateTaskPressed,
          controller: controller,
        ),
      ),
      mediaQueryData: desktop ? desktopLayoutMediaQueryData : mediaQueryData,
      overrides: withServiceOverrides(pageOverrides()),
    );
  }

  /// Renders only a [Consumer] in the page's provider scope, for the two
  /// launcher entry points that are plain functions over a `WidgetRef`
  /// rather than part of the page's tree. The [Scaffold] is what the failed
  /// create's toast presents into.
  Widget buildRefProbe({
    required JournalPageState state,
    required void Function(BuildContext context, WidgetRef ref) onBuild,
  }) {
    fakeController = FakeJournalPageController(state);

    return makeTestableWidgetNoScroll(
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) {
            // Keeps the list's controller alive, so the docked action reads
            // live filters the way the page does.
            ref.watch(journalPageControllerProvider(true));
            onBuild(context, ref);
            return const SizedBox.shrink();
          },
        ),
      ),
      overrides: [
        ...getItServiceOverrides(),
        projectRepositoryProvider.overrideWithValue(MockProjectRepository()),
        journalPageScopeProvider.overrideWithValue(true),
        journalPageControllerProvider(true).overrideWith(() => fakeController),
        taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
      ],
    );
  }

  testWidgets('FAB inherits every unambiguous active task filter', (
    tester,
  ) async {
    TaskCreationFilterContext? receivedContext;
    var calls = 0;
    await tester.pumpWidget(
      buildSubject(
        state: state(
          selectedCategoryIds: const {'cat-1'},
          selectedProjectIds: const {'project-1'},
          selectedLabelIds: const {'label-1', 'label-2'},
          selectedTaskStatuses: const {'IN PROGRESS'},
          enableProjects: true,
        ),
        onCreateTaskPressed: (ref, filterContext) async {
          calls++;
          receivedContext = filterContext;
        },
        desktop: true,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byType(DesignSystemFloatingActionButton));
    await tester.pump();

    expect(calls, 1);
    expect(receivedContext?.categoryId, 'cat-1');
    expect(receivedContext?.projectId, 'project-1');
    expect(receivedContext?.labelIds, {'label-1', 'label-2'});
    expect(receivedContext?.status, 'IN PROGRESS');
  });

  testWidgets('FAB leaves ambiguous single-value filters at their defaults', (
    tester,
  ) async {
    TaskCreationFilterContext? receivedContext;
    await tester.pumpWidget(
      buildSubject(
        state: state(
          selectedCategoryIds: const {'cat-1', 'cat-2'},
          selectedProjectIds: const {'project-1', 'project-2'},
          selectedLabelIds: const <String>{},
          selectedTaskStatuses: const {'OPEN', 'IN PROGRESS'},
          enableProjects: true,
        ),
        onCreateTaskPressed: (ref, filterContext) async {
          receivedContext = filterContext;
        },
        desktop: true,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byType(DesignSystemFloatingActionButton));
    await tester.pump();

    expect(receivedContext?.categoryId, isNull);
    expect(receivedContext?.projectId, isNull);
    expect(receivedContext?.labelIds, isEmpty);
    expect(receivedContext?.status, isNull);
  });

  testWidgets('commands refresh, create, and focus task search', (
    tester,
  ) async {
    TaskCreationFilterContext? createdFilterContext;
    await tester.pumpWidget(
      buildSubject(
        state: state(),
        onCreateTaskPressed: (ref, filterContext) async {
          createdFilterContext = filterContext;
        },
      ),
    );
    await tester.pump();

    final commandContext = tester.element(find.byType(Scaffold).first);
    final commandController = AppCommandControllerProvider.of(commandContext);
    expect(
      await commandController.invoke(commandContext, AppCommandId.refresh),
      isTrue,
    );
    expect(fakeController.refreshQueryPreserveFlags, contains(true));

    expect(
      await commandController.invoke(
        commandContext,
        AppCommandId.createInContext,
      ),
      isTrue,
    );
    expect(createdFilterContext?.categoryId, 'cat-1');
    expect(createdFilterContext?.status, 'OPEN');

    expect(
      await commandController.invoke(commandContext, AppCommandId.focusSearch),
      isTrue,
    );
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isTrue,
    );
  });

  testWidgets('external search bridge follows the attached tab controller', (
    tester,
  ) async {
    final firstController = TasksTabPageController();
    final secondController = TasksTabPageController();
    addTearDown(firstController.dispose);
    addTearDown(secondController.dispose);

    await tester.pumpWidget(
      buildSubject(state: state(), controller: firstController),
    );
    await tester.pump();

    firstController.focusSearch();
    await tester.pump();
    await tester.pump();

    TextField searchField() => tester.widget<TextField>(find.byType(TextField));
    expect(searchField().focusNode?.hasFocus, isTrue);

    searchField().focusNode?.unfocus();
    await tester.pumpWidget(
      buildSubject(state: state(), controller: secondController),
    );
    await tester.pump();

    firstController.focusSearch();
    await tester.pump();
    await tester.pump();
    expect(searchField().focusNode?.hasFocus, isFalse);

    secondController.focusSearch();
    await tester.pump();
    await tester.pump();
    expect(searchField().focusNode?.hasFocus, isTrue);
  });

  test('filter inheritance ignores empty and Unassigned selections', () {
    for (final pageState in [
      const JournalPageState(),
      const JournalPageState(
        selectedCategoryIds: {''},
        selectedProjectIds: {''},
        selectedLabelIds: {''},
        selectedTaskStatuses: {''},
      ),
    ]) {
      final filterContext = TaskCreationFilterContext.fromPageState(pageState);

      expect(filterContext.categoryId, isNull);
      expect(filterContext.projectId, isNull);
      expect(filterContext.labelIds, isEmpty);
      expect(filterContext.status, isNull);
    }
  });

  testWidgets('feeds typed, submitted and cleared searches to Recents as '
      'the Tasks surface', (tester) async {
    await tester.pumpWidget(buildSubject(state: state()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(tasksSearchToggleKey));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'fish feeder');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(fakeRecents.noted, [(RecentSearchSurface.tasks, 'fish feeder')]);
    expect(fakeRecents.recorded, isEmpty);

    Finder inHeader(IconData icon) => find.descendant(
      of: find.byType(DesignSystemSearch),
      matching: find.byIcon(icon),
    );

    // The search glyph is the explicit submit: recorded at once, not timed.
    await tester.tap(inHeader(LottiIcons.search));
    await tester.pump();
    expect(fakeRecents.recorded, [(RecentSearchSurface.tasks, 'fish feeder')]);

    // Clearing reaches Recents as a change to '', which is what cancels a
    // search still inside its settle window.
    await tester.tap(inHeader(LottiIcons.closeCircled));
    await tester.pump();
    expect(fakeRecents.noted.last, (RecentSearchSurface.tasks, ''));
  });

  testWidgets('search updates, filter modal opens, and row taps navigate', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject(state: state()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField), 'agentic');
    await tester.pump();
    expect(fakeController.searchStringCalls, contains('agentic'));

    await tester.tap(find.byKey(tabSectionHeaderFiltersKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Filter tasks'), findsOneWidget);

    final rowTapTarget = find.ancestor(
      of: find.text('Write migration'),
      matching: find.byType(InkWell),
    );
    tester.widget<InkWell>(rowTapTarget.first).onTap?.call();
    await tester.pump();
    verify(
      () => mockNavService.openTask('task-1'),
    ).called(1);
  });

  testWidgets(
    'renders the correct tasks when paging items include non-task entities',
    (tester) async {
      final mixedItems = <JournalEntity>[
        JournalEntity.journalEntry(
          meta: TestMetadataFactory.create(
            id: 'entry-1',
            dateFrom: DateTime(2026, 4, 8, 8),
            dateTo: DateTime(2026, 4, 8, 8, 30),
            categoryId: 'cat-1',
          ),
        ),
        ...tasks,
      ];
      pagingController.value = PagingState<int, JournalEntity>(
        pages: [mixedItems],
        keys: const [0],
        hasNextPage: false,
      );

      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Write migration'), findsOneWidget);
      expect(find.text('Validate grouping'), findsOneWidget);

      final secondRowTapTarget = find.ancestor(
        of: find.text('Validate grouping'),
        matching: find.byType(InkWell),
      );
      tester.widget<InkWell>(secondRowTapTarget.first).onTap?.call();
      await tester.pump();

      verify(
        () => mockNavService.openTask('task-2'),
      ).called(1);
    },
  );

  testWidgets(
    'on desktop, tapping the task a linked task was opened from reopens it '
    'rather than beaming to the URL already shown',
    (tester) async {
      // The pane shows a linked task stacked over 'task-1'; the URL is still
      // '/tasks/task-1', so a beam there would leave the linked task in view.
      await tester.pumpWidget(buildSubject(state: state(), desktop: true));
      when(
        () => mockNavService.desktopSelectedTaskId,
      ).thenReturn(ValueNotifier<String?>('linked-task'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final baseRow = find.ancestor(
        of: find.text('Write migration'),
        matching: find.byType(InkWell),
      );
      tester.widget<InkWell>(baseRow.first).onTap?.call();
      await tester.pump();

      verify(() => mockNavService.openTask('task-1')).called(1);
      verifyNever(
        () => mockNavService.beamToNamed(any(), data: any(named: 'data')),
      );
    },
  );

  testWidgets(
    'shows the active label chip and FAB hook with custom create callback',
    (tester) async {
      String? createdCategoryId;

      await tester.pumpWidget(
        buildSubject(
          state: state(
            selectedLabelIds: const {'label-1'},
            enableProjects: true,
          ),
          onCreateTaskPressed: (ref, filterContext) async {
            createdCategoryId = filterContext.categoryId;
          },
          desktop: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('Active label filters'), findsNothing);
      expect(find.text('Focus'), findsOneWidget);

      await tester.tap(find.byIcon(LottiIcons.add));
      await tester.pump();
      expect(createdCategoryId, 'cat-1');
    },
  );

  testWidgets('shows loading indicator when pagingController is null', (
    tester,
  ) async {
    const nullPagingState = JournalPageState(
      match: '',
      showTasks: true,
      taskStatuses: ['OPEN', 'IN PROGRESS'],
      selectedTaskStatuses: {'OPEN'},
      selectedCategoryIds: {'cat-1'},
      selectedEntryTypes: ['Task'],
      fullTextMatches: <String>{},
    );

    await tester.pumpWidget(buildSubject(state: nullPagingState));
    await tester.pump();

    expect(find.byType(TaskListSpinner), findsOneWidget);
  });

  testWidgets('the title sits one step3 under the status bar at phone '
      'width, with no search field between it and the Filters chip', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        state: state(),
        mediaQueryData: const MediaQueryData(size: Size(400, 844)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final titleRow = find.byType(TabSectionTitleRow);
    final tokens = tester.element(titleRow).designTokens;
    // The row is the 48 px slot plus its top inset — 8 px, where phones
    // used to get 20.
    expect(tester.getTopLeft(titleRow).dy, 0);
    expect(
      tester.getSize(titleRow).height,
      TapTargets.minimum + tokens.spacing.step3,
    );
    expect(
      find.descendant(of: titleRow, matching: find.text('Tasks')),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byKey(tabSectionHeaderFiltersKey)).dy -
          tester.getBottomLeft(titleRow).dy,
      tokens.spacing.step2,
    );
    // Filters is the same pill as the due views beside it: one height.
    expect(
      tester.getSize(find.byKey(tabSectionHeaderFiltersKey)).height,
      DsPill.height,
    );
  });

  for (final failure in ['exception', 'null', 'disposed']) {
    testWidgets('default FAB handles creation failure: $failure', (
      tester,
    ) async {
      final result = Completer<Task?>();
      when(
        () => mockPersistenceLogic.createTaskEntry(
          data: any(named: 'data'),
          entryText: any(named: 'entryText'),
          categoryId: any(named: 'categoryId'),
          labelIds: any(named: 'labelIds'),
        ),
      ).thenAnswer((_) => result.future);
      await tester.pumpWidget(buildSubject(state: state(), desktop: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final message = tester
          .element(find.byType(TasksTabPage))
          .messages
          .commonError;
      await tester.tap(find.byIcon(LottiIcons.add));
      await tester.pump();
      if (failure == 'disposed') {
        await tester.pumpWidget(const SizedBox.shrink());
      }
      if (failure == 'null') {
        result.complete();
      } else {
        result.completeError(StateError('Task cleanup failed'));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      verifyNever(
        () => mockNavService.beamToNamed(any(), data: any(named: 'data')),
      );
      expect(
        find.text(message),
        failure == 'disposed' ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('default FAB creates task and navigates', (tester) async {
    final createdTask = TestTaskFactory.create(
      id: 'new-task',
      title: 'New Task',
      categoryId: 'cat-1',
      dateFrom: DateTime(2026, 4, 8, 9),
      dateTo: DateTime(2026, 4, 8, 10),
    );
    when(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
        labelIds: any(named: 'labelIds'),
      ),
    ).thenAnswer((_) async => createdTask);

    await tester.pumpWidget(
      buildSubject(
        state: state(selectedLabelIds: const {'label-1'}),
        // Do NOT provide onCreateTaskPressed — exercises default path
        desktop: true,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(LottiIcons.add));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    verify(
      () => mockNavService.beamToNamed('/tasks/new-task', data: null),
    ).called(1);
    final capturedLabelIds = verify(
      () => mockPersistenceLogic.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
        labelIds: captureAny(named: 'labelIds'),
      ),
    ).captured.single;
    expect(capturedLabelIds, ['label-1']);
  });

  testWidgets(
    "the default FAB waits for the category's agent assignment before it "
    'navigates, so the new task opens on the layout it will keep',
    (tester) async {
      final createdTask = TestTaskFactory.create(
        id: 'agent-task',
        title: '',
        categoryId: 'cat-1',
        dateFrom: DateTime(2026, 4, 8, 9),
        dateTo: DateTime(2026, 4, 8, 10),
      );
      when(
        () => mockPersistenceLogic.createTaskEntry(
          data: any(named: 'data'),
          entryText: any(named: 'entryText'),
          categoryId: any(named: 'categoryId'),
          labelIds: any(named: 'labelIds'),
        ),
      ).thenAnswer((_) async => createdTask);

      // A category that auto-assigns an agent — the case where navigating
      // first meant the page painted first-run and then reflowed into the
      // established layout as the agent landed.
      when(() => mockEntitiesCacheService.getCategoryById('cat-1')).thenReturn(
        CategoryDefinition(
          id: 'cat-1',
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 1),
          name: 'Work',
          vectorClock: null,
          private: false,
          active: true,
          favorite: false,
          color: '#3355FF',
          defaultTemplateId: 'template-1',
        ),
      );

      final assignment = Completer<AgentIdentityEntity>();
      addTearDown(() {
        if (!assignment.isCompleted) assignment.completeError(Exception('x'));
      });
      final agentService = MockTaskAgentService();
      when(
        () => agentService.createTaskAgent(
          taskId: any(named: 'taskId'),
          allowedCategoryIds: any(named: 'allowedCategoryIds'),
          templateId: any(named: 'templateId'),
          profileId: any(named: 'profileId'),
          setupOrigin: any(named: 'setupOrigin'),
          setupOriginEntityId: any(named: 'setupOriginEntityId'),
          awaitContent: any(named: 'awaitContent'),
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      ).thenAnswer((_) => assignment.future);

      fakeController = FakeJournalPageController(state());
      stubDesktopSelection();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const AppCommandHost(
            handlers: {},
            platform: TargetPlatform.windows,
            child: TasksTabPage(),
          ),
          mediaQueryData: desktopLayoutMediaQueryData,
          overrides: [
            ...getItServiceOverrides(),
            projectRepositoryProvider.overrideWithValue(
              MockProjectRepository(),
            ),
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
            taskAgentServiceProvider.overrideWithValue(agentService),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(LottiIcons.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      verifyNever(
        () => mockNavService.beamToNamed('/tasks/agent-task', data: null),
      );

      assignment.completeError(Exception('assignment finished'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Even a failed assignment releases the navigation — the task exists,
      // and stranding the user on the list would be the worse outcome.
      verify(
        () => mockNavService.beamToNamed('/tasks/agent-task', data: null),
      ).called(1);
    },
  );

  testWidgets('uses the design-system FAB with bottom-nav padding', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject(state: state(), desktop: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(DesignSystemBottomNavigationFabPadding), findsOneWidget);
    expect(find.byType(DesignSystemFloatingActionButton), findsOneWidget);
  });

  group('the mobile navigation launcher owns the create action', () {
    testWidgets(
      'the task list drops its floating button so the launcher can dock the '
      'same action on its own row',
      (tester) async {
        await tester.pumpWidget(buildSubject(state: state()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
        // The clearance wrapper goes with it: nothing is left to pad away
        // from the launcher.
        expect(
          find.byType(DesignSystemBottomNavigationFabPadding),
          findsNothing,
        );
        // The page itself is untouched — only the action moved.
        expect(find.byType(TabSectionTitleRow), findsOneWidget);
      },
    );

    testWidgets(
      'a desktop window keeps the floating button — the sidebar replaces the '
      'launcher there',
      (tester) async {
        await tester.pumpWidget(buildSubject(state: state(), desktop: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(DesignSystemFloatingActionButton), findsOneWidget);
      },
    );

    testWidgets('tasksTabDockAction words the chip the way the FAB words '
        'itself', (tester) async {
      MobileNavDockAction? docked;
      await tester.pumpWidget(
        buildRefProbe(
          state: state(),
          onBuild: (context, ref) => docked = tasksTabDockAction(context, ref),
        ),
      );
      await tester.pump();

      final messages = tester.element(find.byType(Consumer)).messages;
      expect(docked, isNotNull);
      expect(docked!.label, messages.addActionCreateTask);
      expect(docked!.icon, LottiIcons.add);
      expect(docked!.semanticLabel, isNull);
    });

    testWidgets(
      'the docked action creates a task under the filters the list carries '
      'at tap time, not the ones the shell last built with',
      (tester) async {
        final createdTask = TestTaskFactory.create(
          id: 'docked-task',
          title: 'Docked',
          categoryId: 'cat-1',
          dateFrom: DateTime(2026, 4, 8, 9),
          dateTo: DateTime(2026, 4, 8, 10),
        );
        when(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
          ),
        ).thenAnswer((_) async => createdTask);

        MobileNavDockAction? docked;
        await tester.pumpWidget(
          buildRefProbe(
            state: state(selectedLabelIds: const {'label-1'}),
            onBuild: (context, ref) =>
                docked = tasksTabDockAction(context, ref),
          ),
        );
        await tester.pump();

        // The list's filters move on after the shell built the row.
        fakeController.updateState(
          state(
            selectedLabelIds: const {'label-2'},
            selectedCategoryIds: const {'cat-9'},
          ),
        );
        await tester.pump();

        docked!.onPressed();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final captured = verify(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            categoryId: captureAny(named: 'categoryId'),
            labelIds: captureAny(named: 'labelIds'),
          ),
        ).captured;
        expect(
          captured,
          containsAll(<Object?>[
            'cat-9',
            ['label-2'],
          ]),
        );
        verify(
          () => mockNavService.beamToNamed('/tasks/docked-task', data: null),
        ).called(1);
      },
    );

    testWidgets(
      'createTaskFromTaskListFilters surfaces a failed create as a toast '
      'instead of navigating',
      (tester) async {
        when(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
          ),
        ).thenThrow(Exception('nope'));

        WidgetRef? probeRef;
        await tester.pumpWidget(
          buildRefProbe(
            state: state(),
            onBuild: (context, ref) => probeRef = ref,
          ),
        );
        await tester.pump();

        await createTaskFromTaskListFilters(probeRef!);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        verifyNever(
          () => mockNavService.beamToNamed(any(), data: any(named: 'data')),
        );
      },
    );
  });

  testWidgets(
    'the worded FAB matches the task action bar: 48 high, one step4 above '
    'the content edge',
    (tester) async {
      await tester.pumpWidget(buildSubject(state: state(), desktop: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final tokens = tester
          .element(find.byType(DesignSystemFloatingActionButton))
          .designTokens;
      final fab = tester.getRect(
        find.byType(DesignSystemFloatingActionButton),
      );
      // Same height as the Track time pill in the detail pane's action bar,
      // which is the control it sits beside on a desktop split.
      expect(fab.height, TapTargets.minimum);

      // ...and the same distance off the bottom edge as that bar's own
      // padding, so the two pills share a centreline rather than the FAB
      // riding four pixels high on the framework's fixed 16.
      final scaffold = tester.getRect(find.byType(Scaffold).first);
      final padded = tester.getRect(
        find.byType(DesignSystemBottomNavigationFabPadding),
      );
      expect(
        scaffold.bottom - padded.bottom,
        closeTo(tokens.spacing.step4, 0.01),
      );
    },
  );

  testWidgets(
    'rebuilding the page does not restart the FAB move transition',
    (tester) async {
      await tester.pumpWidget(
        buildSubject(
          state: state(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.hasRunningAnimations,
        isFalse,
        reason: 'baseline: the page must be settled before the rebuild',
      );
      FloatingActionButtonLocation? fabLocation() => tester
          .widget<Scaffold>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Scaffold &&
                  widget.floatingActionButtonLocation != null,
            ),
          )
          .floatingActionButtonLocation;
      final before = fabLocation();
      expect(before, isNotNull);

      // Rebuild the page with an equivalent tree — the Scaffold element is
      // reused, so `didUpdateWidget` compares the old and new FAB locations.
      await tester.pumpWidget(
        buildSubject(
          state: state(),
        ),
      );
      await tester.pump();

      // A fresh instance that is value-equal, with a matching hash, so it
      // behaves as the same key wherever a location is compared or hashed.
      final after = fabLocation();
      expect(identical(after, before), isFalse);
      expect(after, before);
      expect(after.hashCode, before.hashCode);

      // The FAB location is rebuilt from tokens on every build. Without value
      // equality Scaffold reads each fresh instance as a move to a new spot
      // and restarts the transition — a setState and an animation per journal
      // query result, for a FAB that never actually moves.
      expect(tester.hasRunningAnimations, isFalse);
    },
  );

  testWidgets('desktop mode listens to desktopSelectedTaskId', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final selectedNotifier = ValueNotifier<String?>('task-1');
    when(
      () => mockNavService.desktopSelectedTaskId,
    ).thenReturn(selectedNotifier);

    await tester.pumpWidget(
      buildSubject(
        state: state(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // The selected task row should receive the selectedTaskId prop,
    // which triggers visual highlighting in desktop mode.
    expect(find.text('Write migration'), findsOneWidget);
    expect(find.text('Validate grouping'), findsOneWidget);
  });

  testWidgets('desktop mode passes activeTaskId to list items', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final selectedNotifier = ValueNotifier<String?>('task-1');
    when(
      () => mockNavService.desktopSelectedTaskId,
    ).thenReturn(selectedNotifier);

    await tester.pumpWidget(
      buildSubject(
        state: state(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Change selected task and verify the notifier drives a rebuild
    selectedNotifier.value = 'task-2';
    await tester.pump();

    // Both tasks should still be visible
    expect(find.text('Write migration'), findsOneWidget);
    expect(find.text('Validate grouping'), findsOneWidget);
  });

  testWidgets(
    'pull-to-refresh calls refreshQuery with preserveVisibleItems: true '
    'so the list is swapped atomically without a visible blank flash',
    (tester) async {
      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Trigger pull-to-refresh by dragging the scroll view down enough
      // for RefreshIndicator to fire.
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeController.refreshQueryCalled, greaterThanOrEqualTo(1));
      expect(
        fakeController.refreshQueryPreserveFlags,
        everyElement(isTrue),
        reason:
            'pull-to-refresh must use preserveVisibleItems to avoid the '
            'empty-then-repopulate flicker users reported.',
      );
    },
  );

  testWidgets(
    'tasks header sits outside the RefreshIndicator so pull-to-refresh '
    'only drags the list below it',
    (tester) async {
      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final headerFinder = find.byType(TabSectionTitleRow);
      final refreshFinder = find.byType(RefreshIndicator);
      final scrollFinder = find.byType(CustomScrollView);

      expect(headerFinder, findsOneWidget);
      expect(refreshFinder, findsOneWidget);
      expect(scrollFinder, findsOneWidget);

      // Header must not be a descendant of either RefreshIndicator or the
      // scroll view — otherwise the title would drag with pull-to-refresh.
      expect(
        find.descendant(of: refreshFinder, matching: headerFinder),
        findsNothing,
      );
      expect(
        find.descendant(of: scrollFinder, matching: headerFinder),
        findsNothing,
      );
    },
  );

  group('active-filter chip row', () {
    for (final query in ['krill', '']) {
      testWidgets(
        query.isEmpty
            ? 'without a search every chip applies at full strength'
            : 'while a search is typed, the chips it looks past recede and '
                  'say why; category still scopes it',
        (tester) async {
          await tester.pumpWidget(
            buildSubject(
              state: state(
                match: query,
                selectedPriorities: const {'P1'},
                agentAssignmentFilter: AgentAssignmentFilter.hasAgent,
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          final chips = {
            for (final chip in tester.widgetList<ActiveFilterChip>(
              find.byType(ActiveFilterChip),
            ))
              chip.label: chip,
          };
          expect(
            chips.keys,
            containsAll(['Has agent', 'Open', 'High', 'Work']),
          );
          for (final label in ['Has agent', 'Open', 'High']) {
            expect(chips[label]!.muted, query.isNotEmpty, reason: label);
            expect(
              chips[label]!.mutedReason,
              query.isEmpty ? isNull : 'Search looks past this filter',
              reason: label,
            );
          }
          expect(chips['Work']!.muted, isFalse);
        },
      );
    }

    testWidgets(
      'the agent clause is a removable chip, so the funnel and the chip row '
      'agree about what is narrowing the list',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedCategoryIds: const <String>{},
              agentAssignmentFilter: AgentAssignmentFilter.hasAgent,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(ActiveFilterChip), findsOneWidget);
        final chip = tester.widget<ActiveFilterChip>(
          find.byType(ActiveFilterChip),
        );
        expect(chip.leadingIcon, LottiIcons.aiModel);
        expect(chip.label, 'Has agent');

        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pump();

        expect(fakeController.applyBatchFilterUpdateCalled, 1);
        expect(
          fakeController.agentAssignmentFilterCalls.last,
          AgentAssignmentFilter.all,
        );
      },
    );

    for (final desktop in [false, true]) {
      testWidgets('the due views ride the header between search and the '
          'clause chips (${desktop ? 'desktop' : 'mobile'})', (tester) async {
        dueViewCounts = const TaskDueViewCounts(overdue: 2, dueToday: 0);
        await tester.pumpWidget(
          buildSubject(
            desktop: desktop,
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedPriorities: const <String>{'P0'},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final overdue = find.byKey(
          TaskDueViewsStripKeys.view(TaskDueFilter.overdue),
        );
        expect(overdue, findsOneWidget);
        expect(
          find.byKey(TaskDueViewsStripKeys.view(TaskDueFilter.dueToday)),
          findsNothing,
        );
        expect(
          tester.getTopLeft(overdue).dy,
          lessThan(tester.getTopLeft(find.byType(ActiveFilterChip).first).dy),
        );
      });
    }

    testWidgets('an active due view refreshes the list at local midnight', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(state: state(dueFilter: TaskDueFilter.dueToday)),
      );
      await tester.pump();
      final before = fakeController.refreshQueryCalled;

      // Past the next local midnight, wherever the fake clock started.
      await tester.pump(const Duration(hours: 24, minutes: 1));

      expect(fakeController.refreshQueryCalled, greaterThan(before));
    });

    testWidgets('without a due view, midnight leaves the list alone', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      final before = fakeController.refreshQueryCalled;

      await tester.pump(const Duration(hours: 24, minutes: 1));

      expect(fakeController.refreshQueryCalled, before);
    });

    testWidgets('the noAgent clause names itself too, not just hasAgent', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          state: state(
            selectedTaskStatuses: const <String>{},
            selectedCategoryIds: const <String>{},
            agentAssignmentFilter: AgentAssignmentFilter.noAgent,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester.widget<ActiveFilterChip>(find.byType(ActiveFilterChip)).label,
        'No agent',
      );
    });

    testWidgets(
      'Clear all clears the search query it sits beside, not just the '
      'clauses — and appears once a query plus one clause are narrowing',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedCategoryIds: const <String>{'cat-1'},
              match: 'roof',
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // One clause chip only, yet the batch reset is offered: the query is
        // the second narrowing.
        expect(find.byType(ActiveFilterChip), findsOneWidget);
        final clearAll = find.widgetWithText(DesignSystemChip, 'Clear all');
        expect(clearAll, findsOneWidget);

        await tester.tap(clearAll);
        await tester.pump();

        expect(fakeController.setSelectedCategoryIdsCalls.last, isEmpty);
        expect(fakeController.searchStringCalls.last, isEmpty);
        // Back to the RESTING view, not to "every status". An empty status
        // set means "no status filter" to the query builder, so clearing
        // filters through the rail's reset would silently ADD done, rejected
        // and parked tasks — more than the user has ever seen on this page.
        expect(
          fakeController.setSelectedTaskStatusesCalls.last,
          defaultSelectedTaskStatuses,
        );
        // A due view is a clause like any other: Clear all lifts it too.
        expect(fakeController.dueFilterCalls.last, TaskDueFilter.all);
      },
    );

    testWidgets(
      'is hidden entirely when no status/priority/category/label/project '
      'filters are selected',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedCategoryIds: const <String>{},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(ActiveFilterChip), findsNothing);
      },
    );

    testWidgets(
      'renders a status chip with the localised label and removes it via '
      'applyBatchFilterUpdate when ✕ is tapped',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{'OPEN'},
              selectedCategoryIds: const <String>{},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The only ActiveFilterChip rendered is the OPEN status chip.
        expect(find.byType(ActiveFilterChip), findsOneWidget);
        final chip = tester.widget<ActiveFilterChip>(
          find.byType(ActiveFilterChip),
        );
        expect(chip.label, isNotEmpty);
        expect(chip.leadingIcon, LottiIcons.radioUnselected);

        // Tapping the chip's InkWell fires onRemove, which the widget wires
        // to applyBatchFilterUpdate(statuses: {}).
        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pump();

        expect(fakeController.applyBatchFilterUpdateCalled, 1);
        expect(fakeController.setSelectedTaskStatusesCalls.last, isEmpty);
      },
    );

    testWidgets(
      'renders a category chip for each selected category using the '
      'EntitiesCacheService name and removes it on tap',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedCategoryIds: const <String>{'cat-1'},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Category chip uses the category's name from EntitiesCacheService.
        expect(find.byType(ActiveFilterChip), findsOneWidget);
        final chip = tester.widget<ActiveFilterChip>(
          find.byType(ActiveFilterChip),
        );
        expect(chip.label, 'Work');

        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pump();

        // Removing a category chip clears that category *and* any project
        // selection, since category change invalidates the project set.
        expect(fakeController.applyBatchFilterUpdateCalled, 1);
        expect(fakeController.setSelectedCategoryIdsCalls.last, isEmpty);
        expect(fakeController.setSelectedProjectIdsCalls.last, isEmpty);
      },
    );

    testWidgets(
      'renders a priority chip with the P-label avatar and calls '
      'applyBatchFilterUpdate on remove',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedCategoryIds: const <String>{},
              selectedPriorities: const <String>{'P0'},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(ActiveFilterChip), findsOneWidget);
        final chip = tester.widget<ActiveFilterChip>(
          find.byType(ActiveFilterChip),
        );
        expect(chip.label, 'Urgent');
        // Priority chips use the shared TaskShowcasePriorityGlyph via the
        // [avatar] slot — no leadingIcon set.
        expect(chip.avatar, isNotNull);
        expect(chip.leadingIcon, isNull);

        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pump();

        expect(fakeController.applyBatchFilterUpdateCalled, 1);
        expect(fakeController.setSelectedPrioritiesCalls.last, isEmpty);
      },
    );

    testWidgets(
      'renders one chip for each selected label and removes it on tap',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{},
              selectedCategoryIds: const <String>{},
              selectedLabelIds: const <String>{'label-1'},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(ActiveFilterChip), findsOneWidget);
        final chip = tester.widget<ActiveFilterChip>(
          find.byType(ActiveFilterChip),
        );
        expect(chip.label, 'Focus');

        await tester.tap(find.byType(ActiveFilterChip));
        await tester.pump();

        expect(fakeController.applyBatchFilterUpdateCalled, 1);
        expect(fakeController.setSelectedLabelIdsCalls.last, isEmpty);
      },
    );

    for (final selection in [
      (
        name: 'category',
        categoryIds: const <String>{''},
        labelIds: const <String>{},
      ),
      (
        name: 'label',
        categoryIds: const <String>{},
        labelIds: const <String>{''},
      ),
    ]) {
      testWidgets(
        'renders and removes the Unassigned ${selection.name} chip',
        (tester) async {
          await tester.pumpWidget(
            buildSubject(
              state: state(
                selectedTaskStatuses: const <String>{},
                selectedCategoryIds: selection.categoryIds,
                selectedLabelIds: selection.labelIds,
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(ActiveFilterChip), findsOneWidget);
          expect(
            tester
                .widget<ActiveFilterChip>(find.byType(ActiveFilterChip))
                .label,
            'Unassigned',
          );

          await tester.tap(find.byType(ActiveFilterChip));
          await tester.pump();

          expect(fakeController.applyBatchFilterUpdateCalled, 1);
          if (selection.name == 'category') {
            expect(fakeController.setSelectedCategoryIdsCalls.last, isEmpty);
            expect(fakeController.setSelectedProjectIdsCalls.last, isEmpty);
          } else {
            expect(fakeController.setSelectedLabelIdsCalls.last, isEmpty);
          }
        },
      );
    }

    testWidgets(
      'renders one chip per active filter when several are selected at once',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: state(
              selectedTaskStatuses: const <String>{'OPEN', 'IN PROGRESS'},
              selectedCategoryIds: const <String>{'cat-1'},
              selectedLabelIds: const <String>{'label-1'},
              selectedPriorities: const <String>{'P0', 'P2'},
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // 2 statuses + 2 priorities + 1 category + 1 label = 6 chips.
        expect(find.byType(ActiveFilterChip), findsNWidgets(6));
      },
    );
  });

  group('Tasks saved-filter controls', () {
    // The header no longer carries a "· {name}" suffix; task-local controls
    // surface the active saved filter instead. These tests exercise page-level
    // responsive wiring, collapse behavior, and the active view name.
    Widget buildSubjectWithSavedFilter({
      required String? activeId,
      required List<SavedTaskFilter> seed,
      JournalPageState? pageState,
      bool hasUnsaved = false,
      MediaQueryData? mediaQueryData,
    }) {
      fakeController = FakeJournalPageController(pageState ?? state());

      return makeTestableWidgetNoScroll(
        const TasksTabPage(),
        mediaQueryData: mediaQueryData,
        overrides: [
          ...getItServiceOverrides(),
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
          taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
          savedTaskFiltersControllerProvider.overrideWith(
            () => _StubSavedTaskFiltersController(seed),
          ),
          currentSavedTaskFilterIdProvider.overrideWith((ref) => activeId),
          tasksFilterHasUnsavedClausesProvider.overrideWith(
            (ref) => hasUnsaved,
          ),
          // Keep counts off the GetIt-backed repository in this page-level test.
          savedTaskFilterCountsProvider.overrideWith(
            (ref) async => const {'sv-1': 3},
          ),
          allTasksTotalCountProvider.overrideWith((ref) async => 50),
        ],
      );
    }

    testWidgets('omits the rail entirely when no saved filters exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubjectWithSavedFilter(
          activeId: null,
          seed: const [],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The mobile rail collapses to nothing — no Filters button — and the old
      // "· {name}" header suffix is gone for good.
      expect(find.byKey(SavedTaskFilterRailKeys.savedButton), findsNothing);
    });

    testWidgets('surfaces the active saved filter name in the rail', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubjectWithSavedFilter(
          activeId: 'sv-1',
          seed: const [
            SavedTaskFilter(
              id: 'sv-1',
              name: 'In Progress P0',
              filter: TasksFilter(),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(SavedTaskFilterRailKeys.savedButton), findsOneWidget);
      // The Filters button keeps a plain label (its saved-count rides a
      // separate slot, not a parenthetical).
      expect(find.text('Views'), findsOneWidget);
      // The active pill shows the saved filter's name. Scoped to the rail:
      // the (offstage) collapsed compact bar now carries the name too, as
      // its context label.
      expect(
        find.descendant(
          of: find.byKey(SavedTaskFilterRailKeys.root),
          matching: find.text('In Progress P0'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('does not duplicate saved filters in the desktop task pane', (
      tester,
    ) async {
      final selectedTaskId = ValueNotifier<String?>(null);
      addTearDown(selectedTaskId.dispose);
      when(
        () => mockNavService.desktopSelectedTaskId,
      ).thenReturn(selectedTaskId);

      // The collapse gate reads the real pane width via LayoutBuilder, so the
      // desktop scenario needs a desktop-sized VIEW, not just a MediaQuery.
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildSubjectWithSavedFilter(
          activeId: 'sv-1',
          seed: const [
            SavedTaskFilter(
              id: 'sv-1',
              name: 'Desktop focus',
              filter: TasksFilter(),
            ),
          ],
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        ),
      );
      await tester.pump();

      expect(find.text('Desktop focus'), findsNothing);
      expect(find.byKey(SavedTaskFilterRailKeys.root), findsNothing);
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets(
      'matched saved filter replaces rather than duplicates its filter chips',
      (tester) async {
        final selectedTaskId = ValueNotifier<String?>(null);
        addTearDown(selectedTaskId.dispose);
        when(
          () => mockNavService.desktopSelectedTaskId,
        ).thenReturn(selectedTaskId);

        // Desktop-sized VIEW so the pane-width collapse gate stays static.
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          buildSubjectWithSavedFilter(
            activeId: 'sv-1',
            seed: const [
              SavedTaskFilter(
                id: 'sv-1',
                name: 'Urgent in progress',
                filter: TasksFilter(
                  selectedTaskStatuses: {'IN PROGRESS'},
                  selectedPriorities: {'P0'},
                ),
              ),
            ],
            pageState: state(
              selectedTaskStatuses: const {'IN PROGRESS'},
              selectedCategoryIds: const {},
              selectedPriorities: const {'P0'},
            ),
            mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          ),
        );
        await tester.pump();

        expect(find.text('Urgent in progress'), findsNothing);
        expect(find.byType(ActiveFilterChip), findsNothing);
      },
    );

    testWidgets(
      'custom desktop filter keeps removable chips in the task pane',
      (
        tester,
      ) async {
        final selectedTaskId = ValueNotifier<String?>(null);
        addTearDown(selectedTaskId.dispose);
        when(
          () => mockNavService.desktopSelectedTaskId,
        ).thenReturn(selectedTaskId);

        await tester.pumpWidget(
          buildSubjectWithSavedFilter(
            activeId: null,
            hasUnsaved: true,
            seed: const [
              SavedTaskFilter(
                id: 'sv-1',
                name: 'Saved baseline',
                filter: TasksFilter(),
              ),
            ],
            pageState: state(
              selectedTaskStatuses: const {'OPEN'},
              selectedCategoryIds: const {},
            ),
            mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          ),
        );
        await tester.pump();

        expect(find.byType(ActiveFilterChip), findsOneWidget);
        expect(find.text('Saved baseline'), findsNothing);
        expect(find.text('Custom'), findsNothing);
      },
    );

    testWidgets(
      'rail collapses when activeId does not resolve to any saved filter',
      (tester) async {
        // Stale-id case: provider says sv-1 is active, but the list is empty
        // (e.g. concurrent delete). The rail must collapse rather than throw.
        await tester.pumpWidget(
          buildSubjectWithSavedFilter(
            activeId: 'sv-1',
            seed: const [],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byKey(SavedTaskFilterRailKeys.savedButton), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('stale active id keeps custom filter chips removable', (
      tester,
    ) async {
      final selectedTaskId = ValueNotifier<String?>(null);
      addTearDown(selectedTaskId.dispose);
      when(
        () => mockNavService.desktopSelectedTaskId,
      ).thenReturn(selectedTaskId);

      await tester.pumpWidget(
        buildSubjectWithSavedFilter(
          activeId: 'deleted',
          seed: const [
            SavedTaskFilter(
              id: 'still-saved',
              name: 'Still saved',
              filter: TasksFilter(),
            ),
          ],
          pageState: state(
            selectedPriorities: const {'P0'},
            selectedCategoryIds: const {},
          ),
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        ),
      );
      await tester.pump();

      expect(find.byType(ActiveFilterChip), findsNWidgets(2));
      expect(find.text('Custom'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('search results', () {
    Task withPriority(String id, String title, TaskPriority priority) {
      final task = TestTaskFactory.create(
        id: id,
        title: title,
        categoryId: 'cat-1',
        dateFrom: DateTime(2026, 4, 8, 9),
        dateTo: DateTime(2026, 4, 8, 10),
      );
      return task.copyWith(data: task.data.copyWith(priority: priority));
    }

    setUp(() {
      pagingController.value = PagingState<int, JournalEntity>(
        pages: [
          [
            withPriority(
              'low',
              'Negotiate sardine futures',
              TaskPriority.p3Low,
            ),
            withPriority('high', 'Krill run', TaskPriority.p1High),
          ],
        ],
        keys: const [0],
        hasNextPage: false,
      );
    });

    testWidgets('while a query is typed, the results stand in one section, '
        'best match first, each with where it matched', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          state: state(match: 'krill').copyWith(
            taskSearchHits: const {
              'low': TaskSearchHit(
                taskId: 'low',
                snippet: 'unlike \uE000krill\uE001, sardines',
                matchedType: 'JournalEntry',
              ),
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Results'), findsOneWidget);
      expect(find.text('P3 Low'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Negotiate sardine futures')).dy,
        lessThan(tester.getTopLeft(find.text('Krill run')).dy),
        reason: 'the order the search gave, not the priority order',
      );
      expect(
        find.text('unlike krill, sardines', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('what meaning added follows the matches under its own '
        'heading', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          state: state(
            match: 'krill',
          ).copyWith(relatedByMeaningIds: const {'high'}),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Results'), findsOneWidget);
      expect(find.text('Related by meaning'), findsOneWidget);
      final related = tester.getTopLeft(find.text('Related by meaning')).dy;
      expect(
        tester.getTopLeft(find.text('Negotiate sardine futures')).dy,
        lessThan(related),
      );
      expect(
        related,
        lessThan(tester.getTopLeft(find.text('Krill run')).dy),
      ); // A search reaches every status, so each card shows its own, even
      // with one status selected.
      expect(find.byType(TaskShowcaseStatusLabel), findsNWidgets(2));
    });

    testWidgets('without a query the chosen sort groups them again', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Results'), findsNothing);
      expect(find.text('P3 Low'), findsOneWidget);
      // One status selected: every row would carry the same chip.
      expect(find.byType(TaskShowcaseStatusLabel), findsNothing);
    });
  });

  group('no-results empty state', () {
    // The fixture's default state narrows the list (a category and a
    // status), so its empty page is a filter miss.
    const message = 'No tasks match these filters';

    setUp(() {
      pagingController.value = PagingState<int, JournalEntity>(
        pages: const [<JournalEntity>[]],
        keys: const [0],
        hasNextPage: false,
      );
    });

    Future<void> pumpEmpty(
      WidgetTester tester, {
      MediaQueryData? mediaQueryData,
      String match = '',
      JournalPageState? pageState,
    }) async {
      await tester.pumpWidget(
        buildSubject(
          state: pageState ?? state(match: match),
          mediaQueryData: mediaQueryData,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets(
      'composes the design-system empty state with the tasks glyph',
      (tester) async {
        await pumpEmpty(tester);

        final emptyState = find.byType(DesignSystemEmptyState);
        expect(emptyState, findsOneWidget);
        expect(
          tester.widget<DesignSystemEmptyState>(emptyState).icon,
          LottiIcons.list,
        );
        expect(
          find.descendant(of: emptyState, matching: find.text(message)),
          findsOneWidget,
        );
      },
    );

    testWidgets('a list nothing narrows says there are no open tasks', (
      tester,
    ) async {
      await pumpEmpty(
        tester,
        pageState: state(
          selectedCategoryIds: const <String>{},
          selectedTaskStatuses: defaultSelectedTaskStatuses,
        ),
      );

      expect(
        tester
            .widget<DesignSystemEmptyState>(find.byType(DesignSystemEmptyState))
            .title,
        'No open tasks',
      );
      expect(find.text('Clear filters'), findsNothing);
      expect(find.text('Clear search'), findsNothing);
    });

    testWidgets(
      'with no categories at all, the self-selected Unassigned category is '
      'not a filter: a fresh install sees no open tasks, not a filter miss',
      (tester) async {
        when(() => mockEntitiesCacheService.sortedCategories).thenReturn([]);
        await pumpEmpty(
          tester,
          pageState: state(
            selectedCategoryIds: const {''},
            selectedTaskStatuses: defaultSelectedTaskStatuses,
          ),
        );

        expect(
          tester
              .widget<DesignSystemEmptyState>(
                find.byType(DesignSystemEmptyState),
              )
              .title,
          'No open tasks',
        );
        expect(find.text('Clear filters'), findsNothing);
      },
    );

    testWidgets('a filter miss offers to reset the filters, search untouched', (
      tester,
    ) async {
      await pumpEmpty(tester);

      await tester.tap(find.text('Clear filters'));
      await tester.pump();

      expect(fakeController.applyBatchFilterUpdateCalled, 1);
      expect(fakeController.searchStringCalls, isEmpty);
    });

    testWidgets('a search miss offers to clear the search', (tester) async {
      await pumpEmpty(tester, match: 'penguin census');

      await tester.tap(find.text('Clear search'));
      await tester.pump();

      expect(fakeController.searchStringCalls.last, '');
      expect(fakeController.applyBatchFilterUpdateCalled, 0);
    });

    for (final (match, shown) in [
      (
        'https://github.com/matthiasn/lotti/pull/42',
        'No linked tasks found for this pull request.',
      ),
      ('matthiasn/lotti#42', 'Nothing matches “matthiasn/lotti#42”'),
      ('penguin census', 'Nothing matches “penguin census”'),
    ]) {
      testWidgets('a search for "$match" that finds nothing says "$shown"', (
        tester,
      ) async {
        await pumpEmpty(tester, match: match);

        final emptyState = find.byType(DesignSystemEmptyState);
        expect(
          tester.widget<DesignSystemEmptyState>(emptyState).title,
          shown,
        );
      });
    }

    testWidgets(
      'the message is never laid out edge to edge on a phone-width pane',
      (tester) async {
        tester.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await pumpEmpty(
          tester,
          mediaQueryData: const MediaQueryData(size: Size(390, 844)),
        );

        final messageFinder = find.text(message);
        final inset = tester.element(messageFinder).designTokens.spacing.step6;
        final paragraph = tester.renderObject<RenderParagraph>(messageFinder);

        // The layout contract, not the painted position: whatever width the
        // rendered lines happen to take, the paragraph must never be OFFERED
        // the full pane width — that is exactly the state in which a wrapping
        // message painted flush against the screen edge.
        expect(
          paragraph.constraints.maxWidth,
          lessThanOrEqualTo(390 - 2 * inset + 0.01),
        );
      },
    );

    testWidgets(
      'a message wrapped by a large text scale keeps clear of both edges',
      (tester) async {
        tester.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await pumpEmpty(
          tester,
          mediaQueryData: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(2),
          ),
        );

        final messageFinder = find.text(message);
        final inset = tester.element(messageFinder).designTokens.spacing.step6;
        final paragraph = tester.renderObject<RenderParagraph>(messageFinder);

        // Measure per word, not over the whole string: a wrapped line's
        // trailing space glyph legitimately extends past the visual line
        // edge, so its selection box would fail an edge assertion without
        // any ink being rendered there.
        final wordBoxes = <TextBox>[];
        var searchStart = 0;
        for (final word in message.split(' ')) {
          final start = message.indexOf(word, searchStart);
          searchStart = start + word.length;
          wordBoxes.addAll(
            paragraph.getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: searchStart),
            ),
          );
        }

        // Guard against a vacuous pass: the accessibility scale must
        // actually wrap the message, since a single centered line kept
        // clear of the edges even before the empty state carried an inset.
        final lineTops = wordBoxes.map((box) => box.top).toSet();
        expect(
          lineTops.length,
          greaterThan(1),
          reason: 'the scaled message must wrap for this test to bite',
        );

        for (final box in wordBoxes) {
          final left = paragraph.localToGlobal(Offset(box.left, box.top)).dx;
          final right = paragraph.localToGlobal(Offset(box.right, box.top)).dx;
          expect(
            left,
            greaterThanOrEqualTo(inset - 0.01),
            reason: 'no rendered word may reach the left screen edge',
          );
          expect(
            right,
            lessThanOrEqualTo(390 - inset + 0.01),
            reason: 'no rendered word may reach the right screen edge',
          );
        }
      },
    );
  });

  testWidgets(
    'header filter is inactive for the default status set and no other facets',
    (tester) async {
      await tester.pumpWidget(
        buildSubject(
          state: state(
            selectedCategoryIds: const <String>{},
            selectedTaskStatuses: defaultSelectedTaskStatuses,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<DsPill>(find.byKey(tabSectionHeaderFiltersKey)).selected,
        isFalse,
      );
    },
  );

  testWidgets(
    'header filter is active when the status selection differs from default',
    (tester) async {
      // Narrowed to a single non-default status, no other facets → the
      // affordance still flips active on the status dimension alone.
      await tester.pumpWidget(
        buildSubject(
          state: state(
            selectedCategoryIds: const <String>{},
            selectedTaskStatuses: const <String>{'DONE'},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<DsPill>(find.byKey(tabSectionHeaderFiltersKey)).selected,
        isTrue,
      );
    },
  );

  testWidgets(
    'clear and submit on the search header route through setSearchString',
    (tester) async {
      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Pull the wired callbacks straight off the field to avoid
      // flakiness from the search bar's internal show-clear-when-non-empty
      // state. Each callback should land in setSearchString.
      tester.widget<DesignSystemSearch>(find.byType(DesignSystemSearch))
        ..onSearchPressed!('agentic')
        ..onClear!();
      await tester.pump();

      expect(
        fakeController.searchStringCalls,
        containsAll(<String>['agentic', '']),
      );
    },
  );

  testWidgets(
    'looks up vectorSearchDistances when showDistances is true',
    (tester) async {
      // The first task in `tasks` is task-1; rows are keyed by task id,
      // so a distance entry under that key is what the row would
      // forward into TaskBrowseListItem.vectorDistance.
      final stateWithDistances = state().copyWith(
        showDistances: true,
        vectorSearchDistances: const {'task-1': 0.31},
      );

      await tester.pumpWidget(buildSubject(state: stateWithDistances));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Layout-time success here means itemBuilder ran and the
      // showDistances branch was taken without throwing — the same
      // pre-existing 'search updates...' test verifies the row content
      // for the same fixture. Sanity-check both tasks rendered.
      expect(find.text('Write migration'), findsOneWidget);
      expect(find.text('Validate grouping'), findsOneWidget);
    },
  );

  testWidgets(
    'renders a project chip and removes the id via applyBatchFilterUpdate',
    (tester) async {
      final project = TestProjectFactory.create(
        id: 'proj-1',
        title: 'Migration',
        categoryId: 'cat-1',
      );
      when(
        () => getItMocks.journalDb.getVisibleProjects(),
      ).thenAnswer((_) async => [project]);

      await tester.pumpWidget(
        buildSubject(
          state: state(
            selectedTaskStatuses: const <String>{},
            selectedCategoryIds: const <String>{},
            selectedProjectIds: const <String>{'proj-1'},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ActiveFilterChip), findsOneWidget);
      final chip = tester.widget<ActiveFilterChip>(
        find.byType(ActiveFilterChip),
      );
      expect(chip.label, 'Migration');
      expect(chip.leadingIcon, LottiIcons.folder);

      await tester.tap(find.byType(ActiveFilterChip));
      await tester.pump();

      expect(fakeController.applyBatchFilterUpdateCalled, 1);
      expect(fakeController.setSelectedProjectIdsCalls.last, isEmpty);
    },
  );

  testWidgets(
    'renders a P3 priority chip with the matching avatar glyph',
    (tester) async {
      // Covers the P3 arms of _priorityFromInternalId / _priorityAccent.
      // The earlier "P0 priority chip" test already exercises P0; this
      // hits the bottom rung of the priority palette.
      await tester.pumpWidget(
        buildSubject(
          state: state(
            selectedTaskStatuses: const <String>{},
            selectedCategoryIds: const <String>{},
            selectedPriorities: const <String>{'P3'},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ActiveFilterChip), findsOneWidget);
      final chip = tester.widget<ActiveFilterChip>(
        find.byType(ActiveFilterChip),
      );
      expect(chip.label, 'Low');
      expect(chip.avatar, isNotNull);
    },
  );

  testWidgets(
    "loading and error builders are the task list's own states",
    (tester) async {
      // The two builders never fire on their own without a real paging
      // lifecycle, but coverage just needs the closures invoked once.
      // Pull the delegate off the rendered PagedSliverList and call the
      // builders against a live BuildContext, then inspect the returned
      // widget tree to confirm both wire a Padding > Center > spinner.
      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final pagedList = tester.widget<PagedSliverList<int, JournalEntity>>(
        find.byType(PagedSliverList<int, JournalEntity>),
      );
      final delegate = pagedList.builderDelegate;
      final ctx = tester.element(
        find.byType(PagedSliverList<int, JournalEntity>),
      );

      final firstPage =
          delegate.firstPageProgressIndicatorBuilder!(ctx) as TaskListSpinner;
      final newPage =
          delegate.newPageProgressIndicatorBuilder!(ctx) as TaskListSpinner;
      expect(firstPage.inline, isFalse);
      expect(newPage.inline, isTrue);
      expect(
        delegate.firstPageErrorIndicatorBuilder!(ctx, Exception()),
        isA<TaskListErrorState>(),
      );
      expect(
        delegate.newPageErrorIndicatorBuilder!(ctx, Exception()),
        isA<TaskListErrorState>(),
      );
    },
  );

  group('floating filter lanes and glass search', () {
    late PagingController<int, JournalEntity> longListController;

    setUp(() {
      final manyTasks = [
        for (var i = 0; i < 20; i++)
          TestTaskFactory.create(
            id: 'scroll-task-$i',
            title: 'Scrollable task $i',
            categoryId: 'cat-1',
            dateFrom: DateTime(2026, 4, 8, 9),
            dateTo: DateTime(2026, 4, 8, 10),
          ),
      ];
      longListController =
          PagingController<int, JournalEntity>(
              getNextPageKey: (_) => null,
              fetchPage: (_) async => const <JournalEntity>[],
            )
            ..value = PagingState<int, JournalEntity>(
              pages: [manyTasks],
              keys: const [0],
              hasNextPage: false,
            );
    });

    tearDown(() => longListController.dispose());

    JournalPageState longListState() {
      return JournalPageState(
        match: '',
        showTasks: true,
        pagingController: longListController,
        taskStatuses: const ['OPEN', 'IN PROGRESS'],
        selectedTaskStatuses: const {'OPEN'},
        selectedCategoryIds: const {'cat-1'},
        selectedEntryTypes: const ['Task'],
        fullTextMatches: const <String>{},
      );
    }

    Rect chipRect(WidgetTester tester) =>
        tester.getRect(find.byKey(tabSectionHeaderFiltersKey));
    double titleBottom(WidgetTester tester) =>
        tester.getRect(find.byType(TabSectionTitleRow)).bottom;
    Rect hairlineRect(WidgetTester tester) => tester.getRect(
      find.descendant(
        of: find.byType(PinnedHeaderSliver),
        matching: find.byType(ColoredBox),
      ),
    );
    double scrollOffset(WidgetTester tester) => tester
        .widget<CustomScrollView>(find.byType(CustomScrollView))
        .controller!
        .offset;

    Future<void> pumpLongList(
      WidgetTester tester, {
      MediaQueryData? mediaQueryData,
    }) async {
      await tester.pumpWidget(
        buildSubject(state: longListState(), mediaQueryData: mediaQueryData),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> scrollLanesAway(WidgetTester tester) async {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    /// Drags the list back down by [reveal] px past the touch slop and
    /// leaves the finger on the glass.
    Future<TestGesture> dragBack(WidgetTester tester, double reveal) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(CustomScrollView)),
      );
      // The drag starts where the slop is crossed, so only the second move
      // scrolls.
      await gesture.moveBy(const Offset(0, kTouchSlop + 1));
      await gesture.moveBy(Offset(0, reveal));
      await tester.pump();
      return gesture;
    }

    testWidgets(
      'scrolling down slides the lanes away under the title row, and the '
      'seat hairline moves up to rest under the title',
      (tester) async {
        await pumpLongList(tester);

        final restingTitleBottom = titleBottom(tester);
        expect(chipRect(tester).top, greaterThanOrEqualTo(restingTitleBottom));
        // At rest the hairline closes the lanes, below the chip.
        expect(hairlineRect(tester).top, greaterThan(chipRect(tester).bottom));

        await scrollLanesAway(tester);

        // The lanes are off stage: the viewport paints none of them …
        expect(find.byKey(tabSectionHeaderFiltersKey), findsNothing);
        // … the title row has not moved …
        expect(titleBottom(tester), restingTitleBottom);
        expect(find.text('Tasks').hitTestable(), findsOneWidget);
        // … and the hairline now seats the title against the list.
        expect(hairlineRect(tester).top, restingTitleBottom);
      },
    );

    testWidgets(
      'an upward scroll mid-list brings the lanes back with the finger, and '
      'letting go half-way snaps them fully open over the list',
      (tester) async {
        await pumpLongList(tester);
        final restingChipTop = chipRect(tester).top;
        await scrollLanesAway(tester);

        final gesture = await dragBack(tester, 10);
        // Scroll-linked: only as much of the lanes as the finger travelled.
        expect(chipRect(tester).top, lessThan(restingChipTop));
        expect(hairlineRect(tester).top, greaterThan(titleBottom(tester)));
        expect(
          hairlineRect(tester).top - titleBottom(tester),
          moreOrLessEquals(10, epsilon: 0.5),
        );

        final offsetAtRelease = scrollOffset(tester);
        await gesture.up();
        await tester.pump();
        // Half-way through the 250 ms snap the lanes are still travelling.
        await tester.pump(const Duration(milliseconds: 125));
        expect(chipRect(tester).top, lessThan(restingChipTop));
        await tester.pump(const Duration(milliseconds: 200));

        expect(chipRect(tester).top, restingChipTop);
        expect(
          find.byKey(tabSectionHeaderFiltersKey).hitTestable(),
          findsOneWidget,
        );
        // Overlay snap: the list itself did not move to make room.
        expect(scrollOffset(tester), offsetAtRelease);
        expect(offsetAtRelease, greaterThan(300));
      },
    );

    testWidgets('with reduced motion the released lanes land at once', (
      tester,
    ) async {
      await pumpLongList(
        tester,
        mediaQueryData: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
      );
      final restingChipTop = chipRect(tester).top;
      await scrollLanesAway(tester);

      final gesture = await dragBack(tester, 10);
      expect(chipRect(tester).top, lessThan(restingChipTop));
      await gesture.up();
      await tester.pump();
      await tester.pump();

      expect(chipRect(tester).top, restingChipTop);
    });

    Finder titleSuffix() => find.descendant(
      of: find.byType(TabSectionTitleRow),
      matching: find.textContaining('· '),
    );

    final search = find.byType(DesignSystemSearch);
    final searchToggle = find.byKey(tasksSearchToggleKey);
    double searchOpacity(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(
          find.ancestor(of: search, matching: find.byType(AnimatedOpacity)),
        )
        .opacity;
    bool searchFocused(WidgetTester tester) =>
        tester.widget<DesignSystemSearch>(search).focusNode!.hasFocus;

    Future<void> settleSearch(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets(
      'search stays behind its glyph: absent at rest, glass at the foot of '
      'the pane once tapped, and put away by a second tap',
      (tester) async {
        await pumpLongList(
          tester,
          mediaQueryData: const MediaQueryData(size: Size(390, 844)),
        );

        // At rest the list has its foot to itself.
        expect(searchOpacity(tester), 0);
        expect(find.byType(TextField).hitTestable(), findsNothing);
        expect(
          tester.widget<TabHeaderIconButton>(searchToggle).active,
          isFalse,
        );

        await tester.tap(searchToggle);
        await settleSearch(tester);

        expect(searchFocused(tester), isTrue);
        expect(searchOpacity(tester), 1);
        expect(find.byType(TextField).hitTestable(), findsOneWidget);
        expect(tester.widget<DesignSystemSearch>(search).glass, isTrue);
        // One step above the launcher's row, nowhere near the header.
        final context = tester.element(search);
        expect(
          844 - tester.getRect(search).bottom,
          DesignSystemBottomNavigationBar.occupiedHeight(context) +
              context.designTokens.spacing.step2,
        );
        expect(tester.getRect(search).top, greaterThan(422));

        await tester.enterText(find.byType(TextField), 'needle');
        expect(fakeController.searchStringCalls, contains('needle'));

        await tester.tap(searchToggle);
        await settleSearch(tester);
        expect(searchFocused(tester), isFalse);
        // The fake controller keeps `match` empty, so nothing holds the
        // field open once focus is gone.
        expect(searchOpacity(tester), 0);
        expect(find.byType(TextField).hitTestable(), findsNothing);
      },
    );

    testWidgets('dragging the list puts an empty search field away', (
      tester,
    ) async {
      await pumpLongList(tester);
      await tester.tap(searchToggle);
      await settleSearch(tester);
      expect(searchOpacity(tester), 1);

      await scrollLanesAway(tester);

      expect(searchFocused(tester), isFalse);
      expect(searchOpacity(tester), 0);
    });

    testWidgets(
      'a typed query keeps the field on screen without focus and tints '
      'the glyph',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(state: longListState().copyWith(match: 'needle')),
        );
        await settleSearch(tester);

        expect(searchFocused(tester), isFalse);
        expect(searchOpacity(tester), 1);
        expect(find.text('needle').hitTestable(), findsOneWidget);
        // No clause count beside the title: the search looks past most
        // clauses, so the title would overstate what narrows the list.
        expect(titleSuffix(), findsNothing);
        expect(
          tester.widget<TabHeaderIconButton>(searchToggle).active,
          isTrue,
        );

        // Scrolling does not take a query off the screen.
        final resting = tester.getRect(search);
        await scrollLanesAway(tester);
        expect(searchOpacity(tester), 1);
        expect(tester.getRect(search), resting);

        // Its glyph hands the field focus rather than hiding it.
        await tester.tap(searchToggle);
        await settleSearch(tester);
        expect(searchFocused(tester), isTrue);
      },
    );

    testWidgets('with reduced motion the search field appears at once', (
      tester,
    ) async {
      await pumpLongList(
        tester,
        mediaQueryData: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
      );
      await tester.tap(searchToggle);
      await tester.pump();
      await tester.pump();

      expect(
        tester
            .widget<AnimatedSlide>(
              find.ancestor(of: search, matching: find.byType(AnimatedSlide)),
            )
            .duration,
        Duration.zero,
      );
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
    });

    testWidgets('on desktop the search is always at the foot of the pane, '
        'with no glyph in the title row to open it', (tester) async {
      await tester.pumpWidget(
        buildSubject(state: longListState(), desktop: true),
      );
      await settleSearch(tester);

      expect(searchToggle, findsNothing);
      expect(find.byType(TabHeaderIconButton), findsNothing);
      expect(searchOpacity(tester), 1);
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      expect(searchFocused(tester), isFalse);
      // Typing works without anyone having opened it first.
      await tester.enterText(find.byType(TextField), 'needle');
      expect(fakeController.searchStringCalls, contains('needle'));
    });

    testWidgets('on desktop an empty search stays put when the list is '
        'dragged, where a phone puts it away', (tester) async {
      await tester.pumpWidget(
        buildSubject(state: longListState(), desktop: true),
      );
      await settleSearch(tester);
      await tester.tap(find.byType(TextField));
      await settleSearch(tester);
      expect(searchFocused(tester), isTrue);

      await scrollLanesAway(tester);

      expect(searchOpacity(tester), 1);
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
    });

    testWidgets('on desktop the search stands one step3 above the Add-task '
        'pill', (tester) async {
      await tester.pumpWidget(
        buildSubject(state: longListState(), desktop: true),
      );
      await settleSearch(tester);

      final searchRect = tester.getRect(search);
      final fab = tester.getRect(
        find.byType(DesignSystemFloatingActionButton),
      );
      final tokens = tester
          .element(find.byType(DesignSystemSearch))
          .designTokens;
      expect(fab.top - searchRect.bottom, tokens.spacing.step3);
      // The field starts on the title's own gutter.
      expect(searchRect.left, tester.getRect(find.text('Tasks')).left);
    });

    testWidgets('the last task scrolls clear of the search row on desktop', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(state: longListState(), desktop: true),
      );
      await settleSearch(tester);
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -20000),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester.getRect(find.text('Scrollable task 19')).bottom,
        lessThan(tester.getRect(search).top),
      );
    });

    testWidgets(
      'the last task scrolls clear of the floating search field, also with '
      'an activity island lifting the field above the launcher row',
      (tester) async {
        // A query keeps the field on screen through the drag.
        fakeController = FakeJournalPageController(
          longListState().copyWith(match: 'needle'),
        );
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            // What the shell publishes while a timer floats above the bar.
            const DesignSystemBottomNavigationOverlayHeight(
              height: 120,
              child: TasksTabPage(),
            ),
            mediaQueryData: const MediaQueryData(size: Size(390, 844)),
            overrides: withServiceOverrides(pageOverrides()),
          ),
        );
        await settleSearch(tester);
        final context = tester.element(search);
        expect(
          844 - tester.getRect(search).bottom,
          MobileNavigationLauncher.barHeight(context) +
              120 +
              context.designTokens.spacing.step2,
        );
        expect(searchOpacity(tester), 1);
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -20000),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          tester.getRect(find.text('Scrollable task 19')).bottom,
          lessThan(tester.getRect(find.byType(DesignSystemSearch)).top),
        );
      },
    );

    testWidgets('the title counts ad-hoc clauses, and says nothing on an '
        'unnarrowed list', (tester) async {
      await pumpLongList(tester);
      final messages = AppLocalizations.of(
        tester.element(find.byType(TasksTabPage)),
      )!;
      final count = taskFilterNarrowingClauseCount(
        liveTasksFilterFor(longListState()),
      );
      expect(count, greaterThan(0));
      expect(
        tester.widget<Text>(titleSuffix()).data,
        '· ${messages.tasksCompactFilterCount(count)}',
      );
      // Still there with the lanes off screen — the reason it exists.
      await scrollLanesAway(tester);
      expect(titleSuffix().hitTestable(), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        buildSubject(
          state: JournalPageState(
            match: '',
            showTasks: true,
            pagingController: longListController,
            taskStatuses: const ['OPEN', 'IN PROGRESS'],
            selectedTaskStatuses: defaultSelectedTaskStatuses,
            selectedEntryTypes: const ['Task'],
            fullTextMatches: const <String>{},
          ),
        ),
      );
      await tester.pump();
      expect(titleSuffix(), findsNothing);
    });

    testWidgets(
      'an active saved view puts its NAME in the title, not a clause count',
      (tester) async {
        fakeController = FakeJournalPageController(longListState());
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            const AppCommandHost(
              handlers: {},
              platform: TargetPlatform.windows,
              child: TasksTabPage(),
            ),
            overrides: [
              ...getItServiceOverrides(),
              journalPageScopeProvider.overrideWithValue(true),
              journalPageControllerProvider(
                true,
              ).overrideWith(() => fakeController),
              taskAgentServiceProvider.overrideWithValue(
                MockTaskAgentService(),
              ),
              savedTaskFiltersControllerProvider.overrideWith(
                () => _StubSavedTaskFiltersController(const [
                  SavedTaskFilter(
                    id: 'sv-1',
                    name: 'Deep Work',
                    filter: TasksFilter(),
                  ),
                ]),
              ),
              currentSavedTaskFilterIdProvider.overrideWith((ref) => 'sv-1'),
              tasksFilterHasUnsavedClausesProvider.overrideWith(
                (ref) => false,
              ),
              savedTaskFilterCountsProvider.overrideWith(
                (ref) async => const {'sv-1': 3},
              ),
              allTasksTotalCountProvider.overrideWith((ref) async => 50),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.widget<Text>(titleSuffix()).data, '· Deep Work');
      },
    );
  });

  group('tasks list density toggle', () {
    const toggleKey = Key('tasks_list_density_toggle');

    testWidgets(
      'rides the first section-header line, below the filter lanes',
      (tester) async {
        await tester.pumpWidget(buildSubject(state: state()));
        await tester.pump();

        final toggle = find.byKey(toggleKey);
        expect(toggle, findsOneWidget);

        // Below the filter lanes: the toggle starts under the Filters chip…
        expect(
          tester.getTopLeft(toggle).dy,
          greaterThan(
            tester.getBottomLeft(find.byKey(tabSectionHeaderFiltersKey)).dy,
          ),
        );

        // …and shares the section-header line with the task count instead
        // of costing the header a row of its own.
        final context = tester.element(toggle);
        final countText = find.text(
          context.messages.taskShowcaseTaskCount(2),
        );
        expect(countText, findsOneWidget);
        expect(
          tester.getCenter(toggle).dy,
          closeTo(tester.getCenter(countText).dy, 1),
        );

        // Glyph-only control: dense visual, but the hit area keeps the
        // full design-system tap-target floor.
        final size = tester.getSize(find.byKey(toggleKey));
        expect(size.width, greaterThanOrEqualTo(TapTargets.minimum));
        expect(size.height, greaterThanOrEqualTo(TapTargets.minimum));
      },
    );

    testWidgets(
      'stands a header bleed into the gutter while every card keeps one edge',
      (tester) async {
        await tester.pumpWidget(buildSubject(state: state()));
        await tester.pump();

        final tokens = tester.element(find.byKey(toggleKey)).designTokens;
        final cards = find.byType(TaskBrowseRowShell);
        expect(cards, findsNWidgets(2));
        final cardEdge = tester.getRect(cards.first).right;
        // The first item is laid out wider to host the toggle; its card
        // hands that back, so it does not stick out past the one below.
        expect(tester.getRect(cards.last).right, cardEdge);
        expect(
          tester.getRect(find.byKey(toggleKey)).right,
          cardEdge + tabHeaderTrailingBleed(tokens),
        );
      },
    );

    testWidgets(
      'tapping switches the rows to title-only compact mode and persists it',
      (tester) async {
        await tester.pumpWidget(buildSubject(state: state()));
        await tester.pump();

        // Expanded by default: full cards with their duration labels.
        expect(find.byType(TaskRowContent), findsNWidgets(2));
        expect(find.byType(TaskCompactRowContent), findsNothing);

        await tester.tap(find.byKey(toggleKey));
        await tester.pump();

        // Compact: every row is title-only, the titles stay visible.
        expect(find.byType(TaskCompactRowContent), findsNWidgets(2));
        expect(find.byType(TaskRowContent), findsNothing);
        expect(find.text('Write migration'), findsOneWidget);
        expect(find.text('Validate grouping'), findsOneWidget);

        verify(
          () => getItMocks.settingsDb.saveSettingsItem(
            taskListCompactModeSettingsKey,
            'true',
          ),
        ).called(1);

        // Tapping again restores the full cards.
        await tester.tap(find.byKey(toggleKey));
        await tester.pump();
        expect(find.byType(TaskRowContent), findsNWidgets(2));
        verify(
          () => getItMocks.settingsDb.saveSettingsItem(
            taskListCompactModeSettingsKey,
            'false',
          ),
        ).called(1);
      },
    );

    testWidgets('a persisted compact preference applies on first build', (
      tester,
    ) async {
      when(
        () => getItMocks.settingsDb.itemByKey(taskListCompactModeSettingsKey),
      ).thenAnswer((_) async => 'true');

      await tester.pumpWidget(buildSubject(state: state()));
      await tester.pump();
      await tester.pump();

      expect(find.byType(TaskCompactRowContent), findsNWidgets(2));
      expect(find.byType(TaskRowContent), findsNothing);
    });
  });
}

class _StubSavedTaskFiltersController extends SavedTaskFiltersController {
  new(this._seed);
  final List<SavedTaskFilter> _seed;

  @override
  Future<List<SavedTaskFilter>> build() async => _seed;
}
