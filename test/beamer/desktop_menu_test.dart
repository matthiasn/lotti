import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/desktop_menu.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/agents/test_data/entity_factories.dart';
import '../features/categories/test_utils.dart';
import '../helpers/fallbacks.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';
import '../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  group('DesktopMenuWrapper', () {
    // The zoom callbacks the wrapper holds are the closures that get wired
    // into the macOS View-menu `onSelected` handlers. PlatformMenuBar items
    // are dispatched to the platform channel and are not tappable widgets in
    // tests, so we verify the wiring by exercising the closures the widget
    // exposes — invoking each one fires its distinct side effect, proving the
    // wrapper forwards the exact callbacks it was given (not a shared/dropped
    // reference).
    test('exposes the three zoom callbacks and invokes each independently', () {
      var zoomInCalled = 0;
      var zoomOutCalled = 0;
      var zoomResetCalled = 0;

      final wrapper = DesktopMenuWrapper(
        onZoomIn: () => zoomInCalled++,
        onZoomOut: () => zoomOutCalled++,
        onZoomReset: () => zoomResetCalled++,
        child: const SizedBox.shrink(),
      );

      wrapper.onZoomIn!();
      expect((zoomInCalled, zoomOutCalled, zoomResetCalled), (1, 0, 0));

      wrapper.onZoomOut!();
      expect((zoomInCalled, zoomOutCalled, zoomResetCalled), (1, 1, 0));

      wrapper.onZoomReset!();
      expect((zoomInCalled, zoomOutCalled, zoomResetCalled), (1, 1, 1));
    });

    // The wrapper gates on `defaultTargetPlatform`, not the host OS, so both
    // branches are exercised deterministically on every runner by overriding
    // the target platform. The override is reset in a `finally` so it is
    // cleared before the test body returns (Flutter's
    // `debugAssertAllFoundationVarsUnset` invariant runs before tearDowns) and
    // even if an expectation throws.
    group('build', () {
      testWidgets(
        'returns the child directly without a PlatformMenuBar off macOS',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.android;
          try {
            await tester.pumpWidget(
              makeTestableWidget(
                const DesktopMenuWrapper(child: Text('Direct Child')),
              ),
            );
            await tester.pump();

            expect(find.text('Direct Child'), findsOneWidget);
            expect(find.byType(PlatformMenuBar), findsNothing);
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );

      testWidgets(
        'wraps the child in a PlatformMenuBar on macOS',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          try {
            await tester.pumpWidget(
              makeTestableWidget(
                const DesktopMenuWrapper(child: Text('Menu Child')),
              ),
            );
            await tester.pump();

            expect(find.byType(PlatformMenuBar), findsOneWidget);
            expect(find.text('Menu Child'), findsOneWidget);
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );

      testWidgets(
        'preserves Flutter Quill localization from the app scope on macOS',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          try {
            const childKey = ValueKey('localized-menu-child');
            await tester.pumpWidget(
              const MaterialApp(
                builder: LegacyMaterialBridge.builder,
                localizationsDelegates: [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                  FlutterQuillLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: DesktopMenuWrapper(
                  child: SizedBox(key: childKey),
                ),
              ),
            );
            await tester.pump();

            final childContext = tester.element(find.byKey(childKey));
            expect(
              FlutterQuillLocalizations.of(childContext),
              isNotNull,
              reason: 'The desktop menu must not shadow app-level delegates',
            );
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );

      testWidgets(
        'File menu creates a linked task in the current scope without a command host',
        (tester) async {
          const id = '123e4567-e89b-12d3-a456-426614174000';
          final nav = MockNavService();
          when(() => nav.beamerDelegates).thenReturn([]);
          when(() => nav.index).thenReturn(0);
          when(nav.getSavedRoute).thenAnswer((_) async => '/journal/$id');
          await setUpTestGetIt(
            additionalSetup: () => getIt.registerSingleton<NavService>(nav),
          );
          addTearDown(tearDownTestGetIt);
          final persistence = MockPersistenceLogic();
          when(
            () => persistence.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: id,
            ),
          ).thenAnswer((_) async => null);
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          try {
            await tester.pumpWidget(
              makeTestableWidget(
                const DesktopMenuWrapper(child: SizedBox.shrink()),
                overrides: [
                  persistenceLogicProvider.overrideWithValue(persistence),
                  projectRepositoryProvider.overrideWithValue(
                    MockProjectRepository(),
                  ),
                  taskAgentServiceProvider.overrideWithValue(
                    MockTaskAgentService(),
                  ),
                ],
              ),
            );
            await tester.pump();
            final bar = tester.widget<PlatformMenuBar>(
              find.byType(PlatformMenuBar),
            );
            final file = bar.menus.whereType<PlatformMenu>().singleWhere(
              (menu) => menu.label == 'File',
            );
            final create = file.menus.whereType<PlatformMenu>().single;
            create.menus
                .singleWhere((item) => item.label == 'Task')
                .onSelected!();
            await tester.pump();
            verify(
              () => persistence.createTaskEntry(
                data: any(named: 'data'),
                entryText: any(named: 'entryText'),
                linkedId: id,
              ),
            ).called(1);
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );

      testWidgets(
        "File menu's new task gets the default agent of the category it "
        'lands in',
        (tester) async {
          const id = '123e4567-e89b-12d3-a456-426614174000';
          final nav = MockNavService();
          when(() => nav.beamerDelegates).thenReturn([]);
          when(() => nav.index).thenReturn(0);
          when(nav.getSavedRoute).thenAnswer((_) async => '/journal/$id');
          final cache = MockEntitiesCacheService();
          when(() => cache.getCategoryById(any())).thenReturn(
            CategoryTestUtils.createTestCategory(
              id: 'cat-crew',
              defaultTemplateId: 'template-crew',
            ),
          );
          await setUpTestGetIt(
            additionalSetup: () => getIt
              ..registerSingleton<NavService>(nav)
              ..registerSingleton<EntitiesCacheService>(cache),
          );
          addTearDown(tearDownTestGetIt);
          // Linked to an entry in the crew's category, the task lands there —
          // in the stored copy; creation hands back the task as built.
          final task = testTask;
          when(() => getIt<JournalDb>().journalEntityById(task.meta.id))
              .thenAnswer(
                (_) async => task.copyWith(
                  meta: task.meta.copyWith(categoryId: 'cat-crew'),
                ),
              );
          final persistence = MockPersistenceLogic();
          when(
            () => persistence.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: id,
            ),
          ).thenAnswer((_) async => task);
          final agents = MockTaskAgentService();
          when(
            () => agents.getTaskAgentForTask(any()),
          ).thenAnswer((_) async => null);
          when(
            () => agents.createTaskAgent(
              taskId: any(named: 'taskId'),
              allowedCategoryIds: any(named: 'allowedCategoryIds'),
              templateId: any(named: 'templateId'),
              profileId: any(named: 'profileId'),
              setupOrigin: any(named: 'setupOrigin'),
              setupOriginEntityId: any(named: 'setupOriginEntityId'),
              awaitContent: any(named: 'awaitContent'),
              automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
            ),
          ).thenAnswer((_) async => makeTestIdentity());
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          try {
            await tester.pumpWidget(
              makeTestableWidget(
                const DesktopMenuWrapper(child: SizedBox.shrink()),
                overrides: [
                  persistenceLogicProvider.overrideWithValue(persistence),
                  projectRepositoryProvider.overrideWithValue(
                    MockProjectRepository(),
                  ),
                  taskAgentServiceProvider.overrideWithValue(agents),
                ],
              ),
            );
            await tester.pump();
            final bar = tester.widget<PlatformMenuBar>(
              find.byType(PlatformMenuBar),
            );
            final file = bar.menus.whereType<PlatformMenu>().singleWhere(
              (menu) => menu.label == 'File',
            );
            final create = file.menus.whereType<PlatformMenu>().single;
            create.menus
                .singleWhere((item) => item.label == 'Task')
                .onSelected!();
            await tester.pump();
            verify(
              () => agents.createTaskAgent(
                taskId: task.meta.id,
                allowedCategoryIds: {'cat-crew'},
                templateId: 'template-crew',
                profileId: any(named: 'profileId'),
                setupOrigin: any(named: 'setupOrigin'),
                setupOriginEntityId: 'cat-crew',
                awaitContent: any(named: 'awaitContent'),
                automaticUpdatesEnabled: any(
                  named: 'automaticUpdatesEnabled',
                ),
              ),
            ).called(1);
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );

      testWidgets('Go menu dispatches through the shared command handler', (
        tester,
      ) async {
        var taskNavigations = 0;
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          await tester.pumpWidget(
            makeTestableWidget(
              AppCommandHost(
                handlers: {
                  AppCommandId.navigateTasks: AppCommandHandler(
                    invoke: (_) => taskNavigations++,
                  ),
                },
                child: const DesktopMenuWrapper(child: Text('Menu Child')),
              ),
            ),
          );
          await tester.pump();

          final menuBar = tester.widget<PlatformMenuBar>(
            find.byType(PlatformMenuBar),
          );
          final goMenu = menuBar.menus.whereType<PlatformMenu>().singleWhere(
            (menu) => menu.label == 'Go',
          );
          final tasksItem = goMenu.menus
              .whereType<PlatformMenuItem>()
              .singleWhere((item) => item.label == 'Go to Tasks');

          expect(tasksItem.onSelected, isNotNull);
          tasksItem.onSelected!();
          await tester.pump();
          expect(taskNavigations, 1);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

      testWidgets('View menu offers History under Cmd+Y', (tester) async {
        var historyOpenings = 0;
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          await tester.pumpWidget(
            makeTestableWidget(
              AppCommandHost(
                handlers: {
                  AppCommandId.openHistory: AppCommandHandler(
                    invoke: (_) => historyOpenings++,
                  ),
                },
                child: const DesktopMenuWrapper(child: Text('Menu Child')),
              ),
            ),
          );
          await tester.pump();

          final menuBar = tester.widget<PlatformMenuBar>(
            find.byType(PlatformMenuBar),
          );
          final viewMenu = menuBar.menus.whereType<PlatformMenu>().singleWhere(
            (menu) => menu.label == 'View',
          );
          final historyItem = viewMenu.menus
              .whereType<PlatformMenuItem>()
              .singleWhere((item) => item.label == 'History');

          final shortcut = historyItem.shortcut! as SingleActivator;
          expect(
            (shortcut.trigger, shortcut.meta, shortcut.control),
            (LogicalKeyboardKey.keyY, true, false),
          );
          historyItem.onSelected!();
          await tester.pump();
          expect(historyOpenings, 1);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

      testWidgets('Help menu invokes the Manual callback', (tester) async {
        var manualOpenings = 0;
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          await tester.pumpWidget(
            makeTestableWidget(
              DesktopMenuWrapper(
                onOpenManual: () => manualOpenings++,
                child: const Text('Menu Child'),
              ),
            ),
          );
          await tester.pump();

          final menuBar = tester.widget<PlatformMenuBar>(
            find.byType(PlatformMenuBar),
          );
          final helpMenu = menuBar.menus.whereType<PlatformMenu>().singleWhere(
            (menu) => menu.label == 'Help',
          );
          final manualItem = helpMenu.menus
              .whereType<PlatformMenuItem>()
              .singleWhere((item) => item.label == 'Manual');

          expect(manualItem.onSelected, isNotNull);
          manualItem.onSelected!();
          expect(manualOpenings, 1);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

      testWidgets('a quit disables every menu item until it ends', (
        tester,
      ) async {
        final closing = ValueNotifier(false);
        addTearDown(closing.dispose);
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          await tester.pumpWidget(
            makeTestableWidget(
              AppCommandHost(
                handlers: {
                  AppCommandId.navigateTasks: AppCommandHandler(
                    invoke: (_) {},
                  ),
                },
                child: DesktopMenuWrapper(
                  onOpenManual: () {},
                  onZoomIn: () {},
                  closing: closing,
                  child: const Text('Menu Child'),
                ),
              ),
            ),
          );
          await tester.pump();

          List<PlatformMenuItem> actionableItems() {
            Iterable<PlatformMenuItem> walk(
              List<PlatformMenuItem> items,
            ) sync* {
              for (final item in items) {
                if (item is PlatformMenu) {
                  yield* walk(item.menus);
                } else if (item is PlatformMenuItemGroup) {
                  yield* walk(item.members);
                } else if (item is! PlatformProvidedMenuItem) {
                  yield item;
                }
              }
            }

            final menuBar = tester.widget<PlatformMenuBar>(
              find.byType(PlatformMenuBar),
            );
            return walk(menuBar.menus).toList();
          }

          final labelsBefore = [
            for (final item in actionableItems())
              if (item.onSelected != null) item.label,
          ];
          expect(labelsBefore, containsAll(['Go to Tasks', 'Manual']));

          closing.value = true;
          await tester.pump();

          // Native key equivalents bypass the overlay, so no item may act.
          final items = actionableItems();
          expect(items, isNotEmpty);
          expect(
            [
              for (final item in items)
                if (item.onSelected != null) item.label,
            ],
            isEmpty,
          );
          expect(find.text('Menu Child'), findsOneWidget);

          closing.value = false;
          await tester.pump();
          expect(
            [
              for (final item in actionableItems())
                if (item.onSelected != null) item.label,
            ],
            labelsBefore,
          );
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

      testWidgets('unavailable shared commands do not use direct fallbacks', (
        tester,
      ) async {
        var fallbackZooms = 0;
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          await tester.pumpWidget(
            makeTestableWidget(
              AppCommandHost(
                handlers: {
                  AppCommandId.zoomIn: AppCommandHandler(
                    isEnabled: () => false,
                    invoke: (_) => fail('disabled command invoked'),
                  ),
                },
                child: DesktopMenuWrapper(
                  onZoomIn: () => fallbackZooms++,
                  child: const Text('Menu Child'),
                ),
              ),
            ),
          );
          await tester.pump();

          final menuBar = tester.widget<PlatformMenuBar>(
            find.byType(PlatformMenuBar),
          );
          final viewMenu = menuBar.menus.whereType<PlatformMenu>().singleWhere(
            (menu) => menu.label == 'View',
          );
          final zoomInItem = viewMenu.menus.whereType<PlatformMenuItem>().first;

          expect(zoomInItem.onSelected, isNull);
          expect(fallbackZooms, 0);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    });
  });
}
