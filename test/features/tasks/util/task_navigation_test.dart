import 'package:beamer/beamer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/history/domain/history_entry.dart';
import 'package:lotti/features/history/state/history_providers.dart';
import 'package:lotti/features/tasks/ui/pages/task_details_page.dart';
import 'package:lotti/features/tasks/util/task_navigation.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

class _PushTrackingObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route);
  }
}

void main() {
  setUpAll(registerAllFallbackValues);

  late MockNavService mockNavService;

  setUp(() async {
    mockNavService = MockNavService();
    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<NavService>(mockNavService);
      },
    );
  });

  tearDown(tearDownTestGetIt);

  /// Pumps a button that calls [openLinkedTaskDetail] on a surface of
  /// [width] logical pixels, returning the navigator observer.
  Future<_PushTrackingObserver> pumpLauncher(
    WidgetTester tester, {
    required double width,
    bool focusSuggestions = false,
    ProviderContainer? container,
    bool overTunnel = false,
  }) async {
    final observer = _PushTrackingObserver();
    final page = Builder(
      builder: (context) => TextButton(
        onPressed: () => openLinkedTaskDetail(
          context: context,
          taskId: 'task-9',
          focusSuggestions: focusSuggestions,
        ),
        child: const Text('open'),
      ),
    );
    final app = MaterialApp(
      builder: LegacyMaterialBridge.builder,
      navigatorObservers: [if (!overTunnel) observer],
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: overTunnel
            ? Navigator(
                observers: [observer],
                pages: [
                  BeamPage(
                    key: const ValueKey('task'),
                    popToNamed: '/tunnel',
                    child: page,
                  ),
                ],
                onDidRemovePage: (_) {},
              )
            : page,
      ),
    );

    await tester.pumpWidget(
      container != null
          ? UncontrolledProviderScope(container: container, child: app)
          : ProviderScope(child: app),
    );
    // Clear the initial route push so assertions only see ours.
    observer.pushedRoutes.clear();
    return observer;
  }

  group('openLinkedTaskDetail', () {
    testWidgets('desktop widths push onto the NavService detail stack', (
      tester,
    ) async {
      final observer = await pumpLauncher(tester, width: 1280);

      await tester.tap(find.text('open'));

      verify(() => mockNavService.pushDesktopTaskDetail('task-9')).called(1);
      // No navigator route was pushed — the list pane stays visible.
      expect(observer.pushedRoutes, isEmpty);
    });

    testWidgets('over the time tunnel a desktop pushes a page too, as the '
        'split is not there', (tester) async {
      final observer = await pumpLauncher(
        tester,
        width: 1280,
        overTunnel: true,
      );
      await tester.tap(find.text('open'));

      verifyNever(() => mockNavService.pushDesktopTaskDetail(any()));
      expect(observer.pushedRoutes, hasLength(1));
      observer.pushedRoutes.single.navigator!.pop();
      await tester.pump();
    });

    testWidgets('mobile widths push a MaterialPageRoute instead', (
      tester,
    ) async {
      final observer = await pumpLauncher(tester, width: 400);

      await tester.tap(find.text('open'));

      verifyNever(() => mockNavService.pushDesktopTaskDetail(any()));
      final route = observer.pushedRoutes
          .whereType<MaterialPageRoute<void>>()
          .single;
      // The route's page is the linked task's detail page. Invoke the
      // builder directly rather than letting it build the full page.
      final page = route.builder(tester.element(find.text('open')));
      expect(
        page,
        isA<TaskDetailsPage>().having((p) => p.taskId, 'taskId', 'task-9'),
      );

      // Pop before the pushed route ever builds: TaskDetailsPage needs the
      // full app environment, which is out of scope for a routing test.
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
    });

    testWidgets('mobile widths record the linked task in history by id', (
      tester,
    ) async {
      final recorder = MockHistoryRecorder();
      when(() => recorder.recordVisit(any())).thenAnswer((_) async {});
      final container = ProviderContainer(
        overrides: [historyRecorderProvider.overrideWithValue(recorder)],
      );
      addTearDown(container.dispose);
      await pumpLauncher(tester, width: 400, container: container);

      await tester.tap(find.text('open'));

      verify(
        () => recorder.recordVisit(
          const HistoryTarget(
            kind: HistoryEntityKind.task,
            entityId: 'task-9',
            route: '/tasks/task-9',
          ),
        ),
      ).called(1);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
    });

    testWidgets('desktop widths leave recording to the selection', (
      tester,
    ) async {
      final recorder = MockHistoryRecorder();
      final container = ProviderContainer(
        overrides: [historyRecorderProvider.overrideWithValue(recorder)],
      );
      addTearDown(container.dispose);
      await pumpLauncher(tester, width: 1280, container: container);

      await tester.tap(find.text('open'));

      verifyNever(() => recorder.recordVisit(any()));
    });

    testWidgets('focusSuggestions publishes a focus intent before navigating', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen(
        taskFocusControllerProvider('task-9'),
        (_, _) {},
      );
      addTearDown(sub.close);

      await pumpLauncher(
        tester,
        width: 1280,
        focusSuggestions: true,
        container: container,
      );

      await tester.tap(find.text('open'));

      final intent = container.read(taskFocusControllerProvider('task-9'));
      expect(intent, isNotNull);
      expect(intent!.taskId, 'task-9');
      verify(() => mockNavService.pushDesktopTaskDetail('task-9')).called(1);
    });
  });

  group('pushTaskDetailPage', () {
    testWidgets('rootNavigator pushes above a nested navigator — as above a '
        'dialog — and records the visit by id', (tester) async {
      final recorder = MockHistoryRecorder();
      when(() => recorder.recordVisit(any())).thenAnswer((_) async {});
      final root = _PushTrackingObserver();
      final nested = _PushTrackingObserver();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Navigator(
            observers: [nested],
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => TextButton(
                onPressed: () => pushTaskDetailPage(
                  context,
                  'task-9',
                  rootNavigator: true,
                ),
                child: const Text('open'),
              ),
            ),
          ),
          navigatorObservers: [root],
          overrides: [historyRecorderProvider.overrideWithValue(recorder)],
        ),
      );
      root.pushedRoutes.clear();
      nested.pushedRoutes.clear();

      await tester.tap(find.text('open'));

      expect(nested.pushedRoutes, isEmpty);
      final route = root.pushedRoutes
          .whereType<MaterialPageRoute<void>>()
          .single;
      expect(
        route.builder(tester.element(find.text('open'))),
        isA<TaskDetailsPage>().having((p) => p.taskId, 'taskId', 'task-9'),
      );
      verify(
        () => recorder.recordVisit(
          const HistoryTarget(
            kind: HistoryEntityKind.task,
            entityId: 'task-9',
            route: '/tasks/task-9',
          ),
        ),
      ).called(1);
      // Popped before it builds: TaskDetailsPage needs the whole app.
      route.navigator!.pop();
      await tester.pump();
    });
  });

  group('openLinkedTaskDetail from a pushed task page', () {
    testWidgets('a desktop width layers the linked task on the pushed page, '
        'never on the split pane hidden beneath it', (tester) async {
      final observer = _PushTrackingObserver();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => TextButton(
                    onPressed: () => openLinkedTaskDetail(
                      context: context,
                      taskId: 'task-9',
                    ),
                    child: const Text('linked'),
                  ),
                ),
              ),
              child: const Text('origin'),
            ),
          ),
          navigatorObservers: [observer],
          mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
        ),
      );
      await tester.tap(find.text('origin'));
      await tester.pumpAndSettle();
      observer.pushedRoutes.clear();

      await tester.tap(find.text('linked'));

      verifyNever(() => mockNavService.pushDesktopTaskDetail(any()));
      final route = observer.pushedRoutes
          .whereType<MaterialPageRoute<void>>()
          .single;
      expect(
        route.builder(tester.element(find.text('linked'))),
        isA<TaskDetailsPage>().having((p) => p.taskId, 'taskId', 'task-9'),
      );
      route.navigator!.pop();
      await tester.pump();
    });
  });
}
