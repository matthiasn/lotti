import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/design_system/components/navigation/desktop_detail_empty_state.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/state/pane_width_controller.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/journal/state/journal_page_scope.dart';
import 'package:lotti/features/journal/ui/pages/infinite_journal_page.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/ui/app_command_controller.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/tasks/ui/header/task_meta_column.dart';
import 'package:lotti/features/tasks/ui/pages/task_details_page.dart';
import 'package:lotti/features/tasks/ui/pages/tasks_root_page.dart';
import 'package:lotti/features/tasks/ui/pages/tasks_tab_page.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart' show BackWidget;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/fake_journal_page_controller.dart';
import '../../../../widget_test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeJournalPageController fakeController;
  late ValueNotifier<({String taskId, String documentId})?> desktopDocument;
  late ValueNotifier<({String taskId, String documentId, String versionId})?>
  reviewRequest;

  setUp(() async {
    desktopDocument = ValueNotifier(null);
    reviewRequest = ValueNotifier(null);
    addTearDown(desktopDocument.dispose);
    addTearDown(reviewRequest.dispose);
    await setUpTestGetIt(
      additionalSetup: () {
        final mockUserActivityService = MockUserActivityService();
        when(mockUserActivityService.updateActivity).thenReturn(null);
        getIt.registerSingleton<UserActivityService>(mockUserActivityService);
        final mockNavService = MockNavService();
        when(() => mockNavService.isDesktopMode).thenReturn(false);
        when(
          () => mockNavService.desktopSelectedTaskId,
        ).thenReturn(ValueNotifier<String?>(null));
        when(
          () => mockNavService.desktopTaskDetailStack,
        ).thenReturn(ValueNotifier<List<String>>(const <String>[]));
        when(
          () => mockNavService.desktopTaskDocument,
        ).thenReturn(desktopDocument);
        when(
          () => mockNavService.taskDocumentReviewRequest,
        ).thenReturn(reviewRequest);
        when(() => mockNavService.closeDesktopTaskDocument(any())).thenAnswer(
          (_) => desktopDocument.value = null,
        );
        getIt
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<EntitiesCacheService>(
            MockEntitiesCacheService(),
          );
      },
    );
    // `_TasksTabActiveFilters` reads `getVisibleProjects` from JournalDb to
    // resolve selected project chips. Stub to an empty list so the
    // FutureProvider resolves cleanly.
    when(
      () => (getIt<JournalDb>() as MockJournalDb).getVisibleProjects(),
    ).thenAnswer((_) async => const []);
  });

  tearDown(tearDownTestGetIt);

  /// Enters focus mode the way the relocated control does: the hide toggle now
  /// lives in the task detail header (see [TaskDetailHideListButton]), which
  /// these tests do not render because their task never resolves. The split
  /// controller's `hideListPane` is what that button calls, and the pane
  /// controller is where it lands.
  Future<void> hideListPane(WidgetTester tester) async {
    final splitController = ListDetailFocusTraversal.maybeOf(
      tester.element(find.byType(TaskDetailsPage)),
    );
    splitController!.hideListPane();
    await tester.pump();
    await tester.pump();
  }

  JournalPageState state() => const JournalPageState(
    showTasks: true,
    taskStatuses: ['OPEN'],
    selectedTaskStatuses: {'OPEN'},
    selectedEntryTypes: ['Task'],
  );

  testWidgets('renders TasksTabPage', (tester) async {
    fakeController = FakeJournalPageController(state());

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const TasksRootPage(),
        overrides: [
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(TasksTabPage), findsOneWidget);
    expect(find.byType(InfiniteJournalPage), findsNothing);
    // Content, not just the type: the mobile layout shows the tab page
    // full-bleed — no desktop split chrome.
    expect(find.byType(ResizableDivider), findsNothing);
    expect(find.byType(DesktopDetailEmptyState), findsNothing);
  });

  testWidgets('renders desktop split layout with empty detail pane', (
    tester,
  ) async {
    fakeController = FakeJournalPageController(state());

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const TasksRootPage(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(TasksTabPage), findsOneWidget);
    expect(find.byType(ListDetailFocusTraversal), findsOneWidget);
    expect(find.byType(DesktopDetailEmptyState), findsOneWidget);
    // Content, not just the type: the empty pane shows the localized
    // "select a task" prompt and its touch glyph.
    final emptyState = tester.widget<DesktopDetailEmptyState>(
      find.byType(DesktopDetailEmptyState),
    );
    expect(emptyState.message, 'Select a task to view details');
    expect(emptyState.icon, LottiIcons.touch);
    expect(find.text('Select a task to view details'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.width == 432,
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders desktop split layout with selected task detail', (
    tester,
  ) async {
    fakeController = FakeJournalPageController(state());

    final navService = getIt<NavService>() as MockNavService;
    final stackNotifier = ValueNotifier<List<String>>(<String>['task-42']);
    when(
      () => navService.desktopTaskDetailStack,
    ).thenReturn(stackNotifier);

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const TasksRootPage(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(TasksTabPage), findsOneWidget);
    expect(find.byType(DesktopDetailEmptyState), findsNothing);
    expect(find.byType(TaskDetailsPage), findsOneWidget);
    expect(
      tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
      'task-42',
    );

    // Dispose the widget tree and flush pending timers from
    // flutter_animate inside the detail page.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
    'a document opened over the selected task covers it in the pane, the task '
    'kept mounted beneath, and closing it shows the task again',
    (tester) async {
      fakeController = FakeJournalPageController(state());
      final navService = getIt<NavService>() as MockNavService;
      when(() => navService.desktopTaskDetailStack).thenReturn(
        ValueNotifier<List<String>>(<String>['task-42']),
      );
      const key = (taskId: 'task-42', documentId: 'doc-1');
      desktopDocument.value = key;
      // Too narrow for the two side by side, with or without the list.
      await tester.binding.setSurfaceSize(const Size(960, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(960, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
            taskDocumentProvider(key).overrideWith(
              (ref) => taskDocumentEntry(clock: {'a': 1}, id: 'doc-1'),
            ),
            taskDocumentCurrentVersionProvider(
              key,
            ).overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(TaskDocumentPage), findsOneWidget);
      expect(find.byType(TaskDetailsPage), findsNothing);
      expect(
        find.byType(TaskDetailsPage, skipOffstage: false),
        findsOneWidget,
      );
      final detailState = tester.state(
        find.byType(TaskDetailsPage, skipOffstage: false),
      );

      tester.widget<TaskDocumentPage>(find.byType(TaskDocumentPage)).onClose!();
      await tester.pump();

      // Closed through the service, which also takes a route that named the
      // document back to its task.
      verify(
        () => getIt<NavService>().closeDesktopTaskDocument(key.taskId),
      ).called(1);
      expect(desktopDocument.value, isNull);
      expect(find.byType(TaskDocumentPage), findsNothing);
      expect(find.byType(TaskDetailsPage), findsOneWidget);
      // The same page, not a rebuilt one: its scroll position survived.
      expect(tester.state(find.byType(TaskDetailsPage)), same(detailState));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a document of another task leaves the selected task showing', (
    tester,
  ) async {
    fakeController = FakeJournalPageController(state());
    final navService = getIt<NavService>() as MockNavService;
    when(() => navService.desktopTaskDetailStack).thenReturn(
      ValueNotifier<List<String>>(<String>['task-42']),
    );
    desktopDocument.value = (taskId: 'task-other', documentId: 'doc-1');

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const TasksRootPage(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(TaskDocumentPage), findsNothing);
    expect(find.byType(TaskDetailsPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  group('the persistent details column', () {
    Future<void> pumpFocused(
      WidgetTester tester, {
      required double paneWidth,
    }) async {
      fakeController = FakeJournalPageController(state());

      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(<String>['task-42']);
      addTearDown(stackNotifier.dispose);
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      // The real surface, not just a MediaQuery value: the column is gated
      // on the pane's layout constraints.
      await tester.binding.setSurfaceSize(Size(paneWidth, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          // Window stays wide (desktop layout); the *pane* is what
          // narrows — exactly the shape a collapsed navigation sidebar or a
          // small window puts the task page in.
          mediaQueryData: const MediaQueryData(size: Size(1600, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();

      // Collapse the list — the column is the focus-mode layout.
      await hideListPane(tester);
    }

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }

    testWidgets('mounts beside a focused task on a wide enough pane', (
      tester,
    ) async {
      await pumpFocused(tester, paneWidth: 1400);

      expect(find.byType(TaskMetaColumn), findsOneWidget);
      // The task column pays for it: it keeps the rest of the pane, exactly.
      expect(
        tester.getSize(find.byType(TaskMetaColumn)).width,
        kTaskMetaColumnWidth,
      );
      expect(
        tester.getSize(find.byType(TaskDetailsPage)).width,
        1400 - kTaskMetaColumnWidth,
      );
      await disposeTree(tester);
    });

    testWidgets('falls back to the fly-out below the breakpoint', (
      tester,
    ) async {
      await pumpFocused(tester, paneWidth: kTaskMetaColumnMinHostWidth - 1);

      expect(find.byType(TaskMetaColumn), findsNothing);
      // Nothing else changes: the task still owns the whole pane.
      expect(
        tester.getSize(find.byType(TaskDetailsPage)).width,
        kTaskMetaColumnMinHostWidth - 1,
      );
      await disposeTree(tester);
    });

    testWidgets('stays away while the task list is visible', (tester) async {
      fakeController = FakeJournalPageController(state());

      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(<String>['task-42']);
      addTearDown(stackNotifier.dispose);
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1600, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();

      // Browsing: list, divider and task. Three columns, not four.
      expect(find.byType(TasksTabPage), findsOneWidget);
      expect(find.byType(TaskMetaColumn), findsNothing);
      await disposeTree(tester);
    });
  });

  testWidgets(
    'chat temporarily yields list space and restores the mounted list on close',
    (tester) async {
      fakeController = FakeJournalPageController(state());
      final stack = ValueNotifier<List<String>>(['task-42']);
      addTearDown(stack.dispose);
      when(
        () => (getIt<NavService>() as MockNavService).desktopTaskDetailStack,
      ).thenReturn(stack);
      await tester.binding.setSurfaceSize(const Size(1100, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1600, 900)),
          overrides: [
            queryChatEnabledProvider.overrideWithValue(true),
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();
      final list = tester.element(find.byType(TasksTabPage));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TasksRootPage)),
      );
      const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-42');
      final widths = container.read(paneWidthControllerProvider);
      container.read(queryPaneOpenProvider(scope).notifier).open = true;
      await tester.pump();
      expect(find.byType(TasksTabPage), findsNothing);
      expect(
        tester.element(find.byType(TasksTabPage, skipOffstage: false)),
        same(list),
      );
      expect(find.byType(TaskMetaColumn), findsNothing);
      expect(container.read(paneWidthControllerProvider), widths);
      container.read(queryPaneOpenProvider(scope).notifier).open = false;
      await tester.pump();
      expect(tester.element(find.byType(TasksTabPage)), same(list));
      expect(container.read(paneWidthControllerProvider), widths);
      // Explicit Show list must also win over a day panel that would return
      // on close and immediately starve the list again.
      container.read(paneWidthControllerProvider.notifier).showDayViewPanel();
      container.read(queryPaneOpenProvider(scope).notifier).open = true;
      await tester.pump();
      ListDetailFocusTraversal.maybeOf(
        tester.element(find.byType(TaskDetailsPage)),
      )!.showListPane();
      await tester.pump();
      expect(container.read(queryPaneOpenProvider(scope)), isFalse);
      expect(
        container.read(paneWidthControllerProvider).dayViewPanelHidden,
        isTrue,
      );
      expect(tester.element(find.byType(TasksTabPage)), same(list));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  const document = (taskId: 'task-42', documentId: 'doc-1');
  const version = (
    taskId: 'task-42',
    documentId: 'doc-1',
    versionId: 'version-2',
  );

  /// The task split at [width], with document-1 open over task-42;
  /// returns the container.
  Future<ProviderContainer> pumpSplit(
    WidgetTester tester, {
    required double width,
    bool documentOpen = true,
    double textScale = 1,
  }) async {
    fakeController = FakeJournalPageController(state());
    final stack = ValueNotifier<List<String>>(['task-42']);
    addTearDown(stack.dispose);
    when(
      () => (getIt<NavService>() as MockNavService).desktopTaskDetailStack,
    ).thenReturn(stack);
    desktopDocument.value = documentOpen ? document : null;
    await tester.binding.setSurfaceSize(Size(width, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const AppCommandHost(
          handlers: {},
          platform: TargetPlatform.windows,
          child: TasksRootPage(),
        ),
        mediaQueryData: MediaQueryData(
          size: Size(width, 900),
          textScaler: TextScaler.linear(textScale),
        ),
        overrides: [
          queryChatEnabledProvider.overrideWithValue(true),
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
          taskDocumentProvider(document).overrideWith(
            (ref) => taskDocumentEntry(clock: {'a': 1}, id: 'doc-1'),
          ),
          taskDocumentCurrentVersionProvider(
            document,
          ).overrideWith((ref) async => null),
          // The rows themselves are the view's business, not the split's:
          // the review stays on its first load.
          documentReviewSnapshotProvider(version).overrideWith(
            (ref) => Completer<DocumentReviewSnapshot?>().future,
          ),
        ],
      ),
    );
    await tester.pump();
    // The document slides in.
    await tester.pump(MotionDurations.short4);
    return ProviderScope.containerOf(
      tester.element(find.byType(TasksRootPage)),
    );
  }

  Future<void> tearDownTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }

  group('an open document', () {
    final show = find.byKey(const ValueKey('tasks-show-list-pane'));
    final closeButton = find.byKey(TaskDocumentPageKeys.close);
    // The document's own; a task page can have one too.
    final back = find.descendant(
      of: find.byType(TaskDocumentPage),
      matching: find.byType(BackWidget),
    );
    const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-42');

    Future<void> open(WidgetTester tester) async {
      desktopDocument.value = document;
      await tester.pump();
      await tester.pump(MotionDurations.short4);
      await tester.pump();
    }

    /// The document stands beside the task: both on screen, sharing the pane
    /// without overlapping.
    void expectBeside(WidgetTester tester) {
      final task = tester.getRect(find.byType(TaskDetailsPage));
      final page = tester.getRect(find.byType(TaskDocumentPage));
      expect(page.left, task.right + ResizableDivider.layoutWidth);
      expect(task.width, greaterThanOrEqualTo(kActionListContentMaxWidth));
      expect(page.width, greaterThanOrEqualTo(kDocumentPaneMinWidth));
      expect(closeButton, findsOneWidget);
      expect(back, findsNothing);
    }

    void expectCovers(WidgetTester tester) {
      expect(find.byType(TaskDocumentPage), findsOneWidget);
      expect(find.byType(TaskDetailsPage), findsNothing);
      expect(closeButton, findsNothing);
      expect(back, findsOneWidget);
    }

    testWidgets('stands beside its task, the list stepping aside for the two, '
        'and closing it brings back the same list and task, settings '
        'untouched', (tester) async {
      final container = await pumpSplit(
        tester,
        width: 1181,
        documentOpen: false,
      );
      final list = tester.element(find.byType(TasksTabPage));
      final task = tester.state(find.byType(TaskDetailsPage));
      final widths = container.read(paneWidthControllerProvider);

      await open(tester);

      expect(find.byType(TasksTabPage), findsNothing);
      expectBeside(tester);
      // Its reading measure and margins: 600 and two of 16.
      expect(tester.getSize(find.byType(TaskDocumentPage)).width, 632);
      expect(tester.state(find.byType(TaskDetailsPage)), same(task));

      await tester.tap(closeButton);
      await tester.pump();

      expect(desktopDocument.value, isNull);
      expect(tester.element(find.byType(TasksTabPage)), same(list));
      expect(tester.state(find.byType(TaskDetailsPage)), same(task));
      expect(container.read(paneWidthControllerProvider), widths);
      await tearDownTree(tester);
    });

    // List 432 and divider 3, task 520, divider 3, document 440.
    for (final (width, listStays) in [(1398.0, true), (1397.0, false)]) {
      testWidgets('at $width ${listStays ? 'leaves' : 'takes'} the list '
          '${listStays ? 'where all three fit' : 'the width it lacks'}', (
        tester,
      ) async {
        await pumpSplit(tester, width: width);

        expectBeside(tester);
        expect(
          find.byType(TasksTabPage),
          listStays ? findsOneWidget : findsNothing,
        );
        await tearDownTree(tester);
      });
    }

    testWidgets('covers the task where the pane could not hold both even '
        'without the list, which then stays', (tester) async {
      await pumpSplit(tester, width: 962);

      expectCovers(tester);
      expect(find.byType(TasksTabPage), findsOneWidget);
      await tearDownTree(tester);
    });

    testWidgets('covers the task at a text size that needs more width', (
      tester,
    ) async {
      await pumpSplit(tester, width: 1181, textScale: 1.5);

      expectCovers(tester);
      expect(find.byType(TasksTabPage), findsOneWidget);
      await tearDownTree(tester);
    });

    testWidgets('makes way when the list is asked for: it covers the task '
        'until it closes, and stands beside it when opened again', (
      tester,
    ) async {
      final container = await pumpSplit(tester, width: 1181);
      expectBeside(tester);

      await tester.tap(show);
      await tester.pump();

      expect(find.byType(TasksTabPage), findsOneWidget);
      expectCovers(tester);
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isFalse,
      );

      desktopDocument.value = null;
      await tester.pump();
      await open(tester);
      expectBeside(tester);
      expect(find.byType(TasksTabPage), findsNothing);
      await tearDownTree(tester);
    });

    testWidgets('covers the task while chat is open, and stands beside it '
        'again after', (tester) async {
      final container = await pumpSplit(tester, width: 1181);
      final page = tester.state(find.byType(TaskDocumentPage));

      container.read(queryPaneOpenProvider(scope).notifier).open = true;
      await tester.pump();
      expectCovers(tester);

      container.read(queryPaneOpenProvider(scope).notifier).open = false;
      await tester.pump();
      expectBeside(tester);
      expect(tester.state(find.byType(TaskDocumentPage)), same(page));
      await tearDownTree(tester);
    });

    testWidgets('covers the task for a review, whose back arrow the button '
        'for the list stands clear of', (tester) async {
      final container = await pumpSplit(tester, width: 1181);
      final review = container.read(
        documentReviewOpenProvider('task-42').notifier,
      )..open(version);
      await tester.pump();

      expectCovers(tester);
      expect(
        tester.getRect(show).left,
        greaterThanOrEqualTo(tester.getRect(back).right),
      );

      review.close();
      await tester.pump();
      expectBeside(tester);
      await tearDownTree(tester);
    });

    testWidgets("takes the metadata column's place while the list is "
        'collapsed', (tester) async {
      final container = await pumpSplit(
        tester,
        width: 1600,
        documentOpen: false,
      );
      container.read(paneWidthControllerProvider.notifier).collapseListPane();
      await tester.pump();
      expect(find.byType(TaskMetaColumn), findsOneWidget);

      await open(tester);
      expect(find.byType(TaskMetaColumn), findsNothing);
      expectBeside(tester);
      await tearDownTree(tester);
    });

    testWidgets('is resized by the divider between the least each of the two '
        'needs, and keeps its width for the next document', (tester) async {
      await pumpSplit(tester, width: 1181);
      double width() => tester.getSize(find.byType(TaskDocumentPage)).width;
      final divider = find.byType(ResizableDivider);

      await tester.drag(divider, const Offset(100, 0));
      await tester.pump();
      final dragged = width();
      expect(dragged, lessThan(632));
      expect(dragged, greaterThan(kDocumentPaneMinWidth));
      expectBeside(tester);

      desktopDocument.value = null;
      await tester.pump();
      await open(tester);
      expect(width(), dragged);

      await tester.drag(divider, const Offset(900, 0));
      await tester.pump();
      expect(width(), kDocumentPaneMinWidth);

      await tester.drag(divider, const Offset(-900, 0));
      await tester.pump();
      expect(
        tester.getSize(find.byType(TaskDetailsPage)).width,
        kActionListContentMaxWidth,
      );
      await tearDownTree(tester);
    });

    testWidgets('that a link opened together with its task closes on Escape '
        'at once', (tester) async {
      await pumpSplit(tester, width: 1181);
      expectBeside(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(desktopDocument.value, isNull);
      await tearDownTree(tester);
    });

    /// Focuses a control of the task, as the reader does who opens a row.
    Future<FocusNode> focusInTask(WidgetTester tester) async {
      final node =
          FocusManager.instance.rootScope.traversalDescendants.firstWhere(
            (node) =>
                node.context
                    ?.findAncestorWidgetOfExactType<TaskDetailsPage>() !=
                null,
          )..requestFocus();
      await tester.pump();
      return node;
    }

    // With the list stepping aside, and with room for all three.
    for (final width in [1181.0, 1500.0]) {
      testWidgets('at $width takes the focus as it opens, closes on Escape, '
          'and gives the focus back to the task', (tester) async {
        await pumpSplit(tester, width: width, documentOpen: false);
        final inTask = await focusInTask(tester);
        expect(inTask.hasFocus, isTrue);

        await open(tester);
        expect(inTask.hasFocus, isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump();

        expect(desktopDocument.value, isNull);
        expect(find.byType(TaskDocumentPage), findsNothing);
        expect(find.byType(TasksTabPage), findsOneWidget);
        expect(inTask.hasFocus, isTrue);
        await tearDownTree(tester);
      });
    }

    testWidgets('closing it leaves the focus where the reader has moved '
        'it since', (tester) async {
      await pumpSplit(tester, width: 1500, documentOpen: false);
      final search = tester
          .widget<TextField>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is TextField &&
                  widget.focusNode?.debugLabel == 'tasks-search',
            ),
          )
          .focusNode!;
      await focusInTask(tester);
      await open(tester);
      search.requestFocus();
      await tester.pump();

      await tester.tap(closeButton);
      await tester.pump();
      await tester.pump();

      expect(search.hasFocus, isTrue);
      await tearDownTree(tester);
    });
  });

  group('a document review on screen', () {
    testWidgets('hides the list where two columns would not fit beside it, '
        'and closing the review brings the same list back, settings '
        'untouched', (tester) async {
      final container = await pumpSplit(
        tester,
        width: 1100,
        documentOpen: false,
      );
      final list = tester.element(find.byType(TasksTabPage));
      final widths = container.read(paneWidthControllerProvider);
      desktopDocument.value = document;
      await tester.pump();

      container
          .read(documentReviewOpenProvider('task-42').notifier)
          .open(
            version,
          );
      await tester.pump();

      expect(find.byType(TasksTabPage), findsNothing);
      expect(
        tester.element(find.byType(TasksTabPage, skipOffstage: false)),
        same(list),
      );
      expect(container.read(paneWidthControllerProvider), widths);

      // The document it was of now stands beside its task; the list is back
      // once that closes too.
      container.read(documentReviewOpenProvider('task-42').notifier).close();
      await tester.pump();
      expect(find.byType(TasksTabPage), findsNothing);
      desktopDocument.value = null;
      await tester.pump();

      expect(tester.element(find.byType(TasksTabPage)), same(list));
      expect(container.read(paneWidthControllerProvider), widths);
      await tearDownTree(tester);
    });

    testWidgets('the review route opens the version it names, once: the '
        'request is cleared when the review is open', (tester) async {
      reviewRequest.value = version;
      final container = await pumpSplit(tester, width: 1100);
      await tester.pump();

      expect(container.read(documentReviewOpenProvider('task-42')), version);
      expect(reviewRequest.value, isNull);
      expect(find.byType(TasksTabPage), findsNothing);

      // A later link to a version of the document already open opens it too.
      container.read(documentReviewOpenProvider('task-42').notifier).close();
      await tester.pump();
      reviewRequest.value = version;
      await tester.pump();
      await tester.pump();

      expect(container.read(documentReviewOpenProvider('task-42')), version);
      await tearDownTree(tester);
    });

    testWidgets('keeps the list where there is room for both', (tester) async {
      final container = await pumpSplit(tester, width: 2400);

      container
          .read(documentReviewOpenProvider('task-42').notifier)
          .open(
            version,
          );
      await tester.pump();

      expect(find.byType(TasksTabPage), findsOneWidget);
      await tearDownTree(tester);
    });

    testWidgets('asking for the list while the review holds its width '
        'closes the review', (tester) async {
      final container = await pumpSplit(tester, width: 1100);
      container
          .read(documentReviewOpenProvider('task-42').notifier)
          .open(
            version,
          );
      await tester.pump();

      ListDetailFocusTraversal.maybeOf(
        tester.element(find.byType(TaskDocumentPage)),
      )!.showListPane();
      await tester.pump();

      expect(container.read(documentReviewOpenProvider('task-42')), isNull);
      expect(find.byType(TasksTabPage), findsOneWidget);
      await tearDownTree(tester);
    });

    testWidgets('a list the user had collapsed stays collapsed after the '
        'review closes', (tester) async {
      final container = await pumpSplit(tester, width: 1100);
      container.read(paneWidthControllerProvider.notifier).collapseListPane();
      await tester.pump();
      final review = container.read(
        documentReviewOpenProvider('task-42').notifier,
      )..open(version);
      await tester.pump();
      review.close();
      await tester.pump();

      expect(find.byType(TasksTabPage), findsNothing);
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isTrue,
      );
      await tearDownTree(tester);
    });
  });

  group('day-view column starving the split', () {
    /// Pumps the split with a task open in a content region [regionWidth]
    /// wide, on a desktop-layout window (MediaQuery stays at 1600), and
    /// returns the pane-width controller so a test can bring the day-view
    /// column up or read the persisted flags.
    Future<ProviderContainer> pumpWithTask(
      WidgetTester tester, {
      required double regionWidth,
    }) async {
      fakeController = FakeJournalPageController(state());
      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(<String>['task-42']);
      addTearDown(stackNotifier.dispose);
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      await tester.binding.setSurfaceSize(Size(regionWidth, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1600, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();
      return ProviderScope.containerOf(
        tester.element(find.byType(TasksRootPage)),
      );
    }

    Future<void> showDayViewColumn(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      container.read(paneWidthControllerProvider.notifier).showDayViewPanel();
      await tester.pump();
      await tester.pump();
    }

    testWidgets(
      'gives the open task the whole region while the column is up on a '
      'region below the desktop breakpoint, without touching the collapse '
      'flag',
      (tester) async {
        final container = await pumpWithTask(tester, regionWidth: 900);
        expect(find.byType(TasksTabPage), findsOneWidget);

        await showDayViewColumn(tester, container);

        expect(find.byType(TasksTabPage), findsNothing);
        expect(
          find.byType(TasksTabPage, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.byType(ResizableDivider), findsNothing);
        expect(find.byType(TaskDetailsPage), findsOneWidget);
        expect(
          find.byKey(const ValueKey('tasks-show-list-pane')),
          findsOneWidget,
        );
        // Forced by geometry, not chosen: the persisted flag stays clear so
        // the list returns on its own once there is room again.
        expect(
          container.read(paneWidthControllerProvider).listPaneCollapsed,
          isFalse,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'asking for the list back yields the day-view column instead of '
      'flipping a flag that changes nothing',
      (tester) async {
        final container = await pumpWithTask(tester, regionWidth: 900);
        await showDayViewColumn(tester, container);
        expect(find.byType(TasksTabPage), findsNothing);

        await tester.tap(find.byKey(const ValueKey('tasks-show-list-pane')));
        await tester.pump();
        await tester.pump();

        expect(
          container.read(paneWidthControllerProvider).dayViewPanelHidden,
          isTrue,
        );
        expect(find.byType(TasksTabPage), findsOneWidget);
        expect(find.byType(ResizableDivider), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'keeps the list beside the task while the column is hidden, even on a '
      'narrow region',
      (tester) async {
        final container = await pumpWithTask(tester, regionWidth: 900);
        expect(
          container.read(paneWidthControllerProvider).dayViewPanelHidden,
          isTrue,
        );

        expect(find.byType(TasksTabPage), findsOneWidget);
        expect(find.byType(ResizableDivider), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'keeps the list beside the task while the column is up on a region '
      'wide enough for both',
      (tester) async {
        final container = await pumpWithTask(tester, regionWidth: 1400);
        await showDayViewColumn(tester, container);

        expect(find.byType(TasksTabPage), findsOneWidget);
        expect(find.byType(ResizableDivider), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets(
    'focus mode hides and restores the selected task list while preserving it',
    (tester) async {
      fakeController = FakeJournalPageController(state());

      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(<String>['task-42']);
      addTearDown(stackNotifier.dispose);
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();

      // The list header no longer carries the toggle: it moved to the task
      // detail header, so selecting a task can never shift the list title
      // sideways to make room for it.
      expect(
        find.descendant(
          of: find.byType(TasksTabPage),
          matching: find.byKey(const ValueKey('tasks-hide-list-pane')),
        ),
        findsNothing,
      );
      final detailElement = tester.element(find.byType(TaskDetailsPage));
      await hideListPane(tester);

      expect(find.byType(TasksTabPage), findsNothing);
      expect(
        find.byType(TasksTabPage, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(ResizableDivider), findsNothing);
      expect(find.byType(TaskDetailsPage), findsOneWidget);
      expect(tester.element(find.byType(TaskDetailsPage)), detailElement);
      expect(
        find.byKey(const ValueKey('tasks-show-list-pane')),
        findsOneWidget,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TasksRootPage)),
      );
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isTrue,
      );

      await tester.tap(find.byKey(const ValueKey('tasks-show-list-pane')));
      await tester.pump();
      await tester.pump();

      expect(find.byType(TasksTabPage), findsOneWidget);
      expect(find.byType(ResizableDivider), findsOneWidget);
      expect(tester.element(find.byType(TaskDetailsPage)), detailElement);
      expect(
        container.read(paneWidthControllerProvider).listPaneCollapsed,
        isFalse,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('focus-search restores a hidden task list before focusing', (
    tester,
  ) async {
    fakeController = FakeJournalPageController(state());

    final navService = getIt<NavService>() as MockNavService;
    final stackNotifier = ValueNotifier<List<String>>(<String>['task-42']);
    addTearDown(stackNotifier.dispose);
    when(
      () => navService.desktopTaskDetailStack,
    ).thenReturn(stackNotifier);

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const AppCommandHost(
          handlers: {},
          platform: TargetPlatform.windows,
          child: TasksRootPage(),
        ),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          queryChatEnabledProvider.overrideWithValue(true),
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    await hideListPane(tester);

    final taskSearch = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.focusNode?.debugLabel == 'tasks-search',
      skipOffstage: false,
    );
    expect(taskSearch, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.focusNode?.debugLabel == 'tasks-search',
      ),
      findsNothing,
    );

    final detailContext = tester.element(find.byType(TaskDetailsPage));
    final commandController = AppCommandControllerProvider.of(detailContext);
    expect(
      await commandController.invoke(detailContext, AppCommandId.focusSearch),
      isTrue,
    );
    await tester.pump();
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TasksRootPage)),
    );
    expect(
      container.read(paneWidthControllerProvider).listPaneCollapsed,
      isFalse,
    );
    expect(tester.widget<TextField>(taskSearch).focusNode?.hasFocus, isTrue);
    const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-42');
    container.read(queryPaneOpenProvider(scope).notifier).open = true;
    await tester.pump();
    expect(find.byType(TasksTabPage), findsNothing);
    expect(
      await commandController.invoke(detailContext, AppCommandId.focusSearch),
      isTrue,
    );
    await tester.pump();
    await tester.pump();
    expect(container.read(queryPaneOpenProvider(scope)), isFalse);
    expect(find.byType(TasksTabPage), findsOneWidget);
    expect(tester.widget<TextField>(taskSearch).focusNode?.hasFocus, isTrue);
  });

  testWidgets(
    'wraps detail pane in AnimatedSwitcher and crossfades between tasks',
    (tester) async {
      fakeController = FakeJournalPageController(state());

      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(<String>['task-a']);
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(TaskDetailsPage), findsOneWidget);
      expect(
        tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
        'task-a',
      );

      // Replace base task — mid-transition both pages coexist.
      stackNotifier.value = <String>['task-b'];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(TaskDetailsPage), findsNWidgets(2));
      final outgoingTask = find.byWidgetPredicate(
        (widget) => widget is TaskDetailsPage && widget.taskId == 'task-a',
      );
      final outgoingFocusGuard = find.ancestor(
        of: outgoingTask,
        matching: find.byType(ExcludeFocus),
      );
      expect(
        tester
            .widgetList<ExcludeFocus>(outgoingFocusGuard)
            .where((guard) => guard.excluding),
        hasLength(1),
      );

      // After the 480ms fade, only the new task remains.
      await tester.pump(const Duration(milliseconds: 360));
      expect(find.byType(TaskDetailsPage), findsOneWidget);
      expect(
        tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
        'task-b',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'pushing onto the stack swaps to the linked task and crossfades',
    (tester) async {
      fakeController = FakeJournalPageController(state());

      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(<String>['base-task']);
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();

      expect(
        tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
        'base-task',
      );

      // Simulate pushing a linked task onto the desktop stack.
      stackNotifier.value = <String>['base-task', 'linked-task'];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(TaskDetailsPage), findsOneWidget);
      expect(
        tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
        'linked-task',
      );

      // Pop returns to the base task.
      stackNotifier.value = <String>['base-task'];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(
        tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
        'base-task',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'does not animate when the stack stays the same',
    (tester) async {
      fakeController = FakeJournalPageController(state());

      final navService = getIt<NavService>() as MockNavService;
      final stackNotifier = ValueNotifier<List<String>>(
        <String>['task-stable'],
      );
      when(
        () => navService.desktopTaskDetailStack,
      ).thenReturn(stackNotifier);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const TasksRootPage(),
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
          overrides: [
            journalPageScopeProvider.overrideWithValue(true),
            journalPageControllerProvider(
              true,
            ).overrideWith(() => fakeController),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(TaskDetailsPage), findsOneWidget);

      // Re-emit the same stack — simulates a data-reload code path that
      // happens to rebuild the outer ValueListenableBuilder.
      stackNotifier.notifyListeners();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Still exactly one TaskDetailsPage — no crossfade in flight.
      expect(find.byType(TaskDetailsPage), findsOneWidget);
      expect(
        tester.widget<TaskDetailsPage>(find.byType(TaskDetailsPage)).taskId,
        'task-stable',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('dragging divider updates list pane width', (tester) async {
    fakeController = FakeJournalPageController(state());

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const TasksRootPage(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(ResizableDivider), findsOneWidget);

    final dividerCenter = tester.getCenter(find.byType(ResizableDivider));
    await tester.dragFrom(dividerCenter, const Offset(50, 0));
    await tester.pump();

    final sizedBox = tester.widget<SizedBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.width == defaultListPaneWidth + 50,
      ),
    );
    expect(sizedBox.width, defaultListPaneWidth + 50);
  });

  testWidgets('dragging the ResizableDivider widens the list pane', (
    tester,
  ) async {
    fakeController = FakeJournalPageController(state());

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const TasksRootPage(),
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        overrides: [
          journalPageScopeProvider.overrideWithValue(true),
          journalPageControllerProvider(
            true,
          ).overrideWith(() => fakeController),
        ],
      ),
    );
    await tester.pump();

    double listPaneWidth() => tester
        .widget<SizedBox>(
          find.ancestor(
            of: find.byType(TasksTabPage),
            matching: find.byType(SizedBox),
          ),
        )
        .width!;

    final before = listPaneWidth();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TasksRootPage)),
    );
    container.read(paneWidthControllerProvider.notifier).collapseListPane();
    await tester.pump();

    expect(find.byType(ResizableDivider), findsOneWidget);
    expect(
      container.read(paneWidthControllerProvider).listPaneCollapsed,
      isTrue,
    );

    await tester.drag(
      find.byType(ResizableDivider),
      const Offset(80, 0),
    );
    await tester.pump();

    expect(listPaneWidth(), greaterThan(before));
    // The width delta is forwarded to the pane controller, not just local
    // layout: the divider's onDrag updates paneWidthControllerProvider.
    expect(listPaneWidth(), before + 80);
    expect(
      container.read(paneWidthControllerProvider).listPaneCollapsed,
      isTrue,
    );
    await tester.pump(persistDebounce);
  });
}
