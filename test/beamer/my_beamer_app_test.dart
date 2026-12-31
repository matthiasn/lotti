import 'dart:async';
import 'dart:io';

import 'package:beamer/beamer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/beamer_app.dart';
import 'package:lotti/beamer/desktop_menu.dart';
import 'package:lotti/beamer/home_widget_host.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/features/demo/ui/demo_exit_sheet.dart';
import 'package:lotti/features/demo/ui/demo_mode_banner.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/events/ui/widgets/moment_notification_host.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/onboarding/state/onboarding_trigger_service.dart';
import 'package:lotti/features/profiles/model/profile.dart' as profiles;
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/repository/profile_registry.dart';
import 'package:lotti/features/profiles/service/profile_switch_chrome.dart';
import 'package:lotti/features/profiles/service/profile_switcher_scope.dart';
import 'package:lotti/features/profiles/state/profile_providers.dart';
import 'package:lotti/features/settings/state/zoom_controller.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/sync/matrix/key_verification_runner.dart';
import 'package:lotti/features/sync/models/sync_login_state.dart';
import 'package:lotti/features/sync/state/matrix_login_controller.dart';
import 'package:lotti/features/sync/state/matrix_service_provider.dart';
import 'package:lotti/features/theming/state/theming_controller.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/features/whats_new/state/whats_new_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/window_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/widgets/app_closing_overlay.dart';
import 'package:lotti/widgets/misc/zoom_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../features/account/test_utils.dart';
import '../helpers/fallbacks.dart';
import '../helpers/service_overrides.dart';
import '../helpers/stub_audio_recorder_controller.dart';
import '../mocks/mocks.dart';
import '../mocks/sync_config_test_mocks.dart';
import '../widget_test_utils.dart';
import '_beamer_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  group('MyBeamerApp theming', () {
    test('loading state has null darkTheme initially', () {
      // When darkTheme is null, MyBeamerApp paints the carried-over
      // ProfileSwitchChrome colour instead of a themed shell.
      const loadingState = ThemingState();
      expect(loadingState.darkTheme, isNull);
      expect(loadingState.lightTheme, isNull);
    });

    test('ThemingState with darkTheme not null is ready to render', () {
      final readyState = ThemingState(
        darkTheme: ThemeData.dark(),
        lightTheme: ThemeData.light(),
      );

      expect(readyState.darkTheme, isNotNull);
      expect(readyState.lightTheme, isNotNull);
      expect(readyState.themeMode, ThemeMode.system);
    });

    test('ThemingState copyWith preserves darkTheme', () {
      final state = ThemingState(
        darkTheme: ThemeData.dark(),
        lightTheme: ThemeData.light(),
        themeMode: ThemeMode.dark,
      );

      final updated = state.copyWith(themeMode: ThemeMode.light);

      expect(updated.darkTheme, state.darkTheme);
      expect(updated.lightTheme, state.lightTheme);
      expect(updated.themeMode, ThemeMode.light);
    });

    testWidgets('TooltipVisibility works with visible true', (tester) async {
      var tooltipFound = false;

      await tester.pumpWidget(
        MaterialApp(
          builder: LegacyMaterialBridge.builder,
          home: TooltipVisibility(
            visible: true,
            child: Tooltip(
              message: 'Test tooltip',
              child: Builder(
                builder: (context) {
                  // Verify we're inside TooltipVisibility with visible=true
                  tooltipFound = true;
                  return const Text('Content');
                },
              ),
            ),
          ),
        ),
      );

      expect(tooltipFound, isTrue);
      expect(find.text('Content'), findsOneWidget);
    });

    testWidgets('TooltipVisibility works with visible false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          builder: LegacyMaterialBridge.builder,
          home: TooltipVisibility(
            visible: false,
            child: Tooltip(
              message: 'Test tooltip',
              child: Text('Content'),
            ),
          ),
        ),
      );

      expect(find.text('Content'), findsOneWidget);
      // Tooltip should be hidden when visible=false
      final tooltipVisibility = tester.widget<TooltipVisibility>(
        find.byType(TooltipVisibility),
      );
      expect(tooltipVisibility.visible, isFalse);
    });

    testWidgets('MaterialApp uses theme from ThemingState', (tester) async {
      final customDarkTheme = ThemeData.dark().copyWith(
        primaryColor: Colors.red,
      );
      final customLightTheme = ThemeData.light().copyWith(
        primaryColor: Colors.blue,
      );

      final state = ThemingState(
        darkTheme: customDarkTheme,
        lightTheme: customLightTheme,
        themeMode: ThemeMode.dark,
      );

      await tester.pumpWidget(
        MaterialApp(
          builder: LegacyMaterialBridge.builder,
          theme: state.lightTheme,
          darkTheme: state.darkTheme,
          themeMode: state.themeMode,
          home: Builder(
            builder: (context) {
              return Text('Theme: ${Theme.of(context).brightness}');
            },
          ),
        ),
      );

      expect(find.text('Theme: Brightness.dark'), findsOneWidget);
    });
  });

  group('MyBeamerApp startup wiring', () {
    testWidgets('starts agent initialization on app startup', (tester) async {
      final mockNavService = MockNavService();
      when(() => mockNavService.currentPath).thenReturn('/');

      var initializationRuns = 0;
      final completer = Completer<void>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            themingControllerProvider.overrideWith(
              _LoadingThemingController.new,
            ),
            dayProcessingRuntimeProvider.overrideWithValue(
              MockDayProcessingRuntime(),
            ),
            agentInitializationProvider.overrideWith((ref) async {
              initializationRuns++;
              await completer.future;
            }),
          ]),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );

      await tester.pump(const Duration(seconds: 1));

      // Initialization started exactly once and remains in progress. The
      // loading branch holds the carried-over switch colour rather than an
      // untheme-able MaterialApp/Scaffold (which would paint white).
      expect(initializationRuns, 1);
      expect(
        tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
        ProfileSwitchChrome.instance.background,
      );

      // Pump again to verify the subscription stays active
      await tester.pump(const Duration(seconds: 2));
      expect(initializationRuns, 1);
      expect(find.byType(ColoredBox), findsOneWidget);

      // Complete initialization to allow clean teardown
      completer.complete();
      await tester.pump();
    });
  });

  group('Listener widget activity tracking', () {
    testWidgets('Listener widget receives pointer events', (tester) async {
      var pointerDownCount = 0;
      var pointerUpCount = 0;
      var pointerMoveCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          builder: LegacyMaterialBridge.builder,
          home: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) => pointerDownCount++,
            onPointerUp: (event) => pointerUpCount++,
            onPointerMove: (event) => pointerMoveCount++,
            child: const SizedBox(
              width: 100,
              height: 100,
            ),
          ),
        ),
      );

      // Simulate pointer down
      final center = tester.getCenter(find.byType(SizedBox));
      final gesture = await tester.startGesture(center);
      expect(pointerDownCount, 1);

      // Simulate pointer move
      await gesture.moveBy(const Offset(10, 10));
      expect(pointerMoveCount, greaterThan(0));

      // Simulate pointer up
      await gesture.up();
      expect(pointerUpCount, 1);
    });
  });

  group('MyBeamerApp zoom wiring', () {
    late MockNavService mockNavService;

    Future<BeamerDelegate> createEmptyDelegate(String path) async {
      final delegate = BeamerDelegate(
        setBrowserTabTitle: false,
        initialPath: path,
        locationBuilder: (routeInformation, _) => EmptyTestLocation(
          routeInformation,
        ),
      );
      await delegate.setNewRoutePath(
        RouteInformation(uri: Uri.parse(path)),
      );
      return delegate;
    }

    Future<void> stubNavService(MockNavService nav) async {
      final delegates = <String, BeamerDelegate>{};
      for (final path in [
        '/tasks',
        '/projects',
        '/calendar',
        '/tunnel',
        '/habits',
        '/dashboards',
        '/journal',
        '/events',
        '/settings',
        '/goals',
        '/people',
      ]) {
        delegates[path] = await createEmptyDelegate(path);
      }

      when(
        () => nav.getIndexStream(),
      ).thenAnswer((_) => const Stream<int>.empty());
      when(() => nav.tasksDelegate).thenReturn(delegates['/tasks']!);
      when(() => nav.projectsDelegate).thenReturn(delegates['/projects']!);
      when(() => nav.calendarDelegate).thenReturn(delegates['/calendar']!);
      when(() => nav.tunnelDelegate).thenReturn(delegates['/tunnel']!);
      when(() => nav.habitsDelegate).thenReturn(delegates['/habits']!);
      when(() => nav.dashboardsDelegate).thenReturn(delegates['/dashboards']!);
      when(() => nav.journalDelegate).thenReturn(delegates['/journal']!);
      when(() => nav.eventsDelegate).thenReturn(delegates['/events']!);
      when(() => nav.settingsDelegate).thenReturn(delegates['/settings']!);
      when(() => nav.goalsDelegate).thenReturn(delegates['/goals']!);
      when(
        () => nav.relationshipsDelegate,
      ).thenReturn(delegates['/people']!);
      when(() => nav.isProjectsPageEnabled).thenReturn(false);
      when(() => nav.isDailyOsPageEnabled).thenReturn(false);
      when(() => nav.isTimeTunnelEnabled).thenReturn(false);
      when(() => nav.isHabitsPageEnabled).thenReturn(false);
      when(() => nav.isDashboardsPageEnabled).thenReturn(false);
      when(() => nav.isEventsPageEnabled).thenReturn(false);
      when(() => nav.tapIndex(any())).thenReturn(null);
      when(() => nav.isDesktopMode).thenReturn(false);
      when(
        () => nav.desktopSelectedTaskId,
      ).thenReturn(ValueNotifier<String?>(null));
      when(() => nav.currentPath).thenReturn('/');
      // The shell seeds its tab from the service so a restored index is on
      // screen from the FIRST frame; an unstubbed int getter returns null.
      when(() => nav.index).thenReturn(0);
    }

    /// The overrides that boot the full shell against mocks: a ready theme,
    /// quiet sync streams and an idle recorder. [extra] adds per-test ones.
    List<Override> shellOverrides({List<Override> extra = const []}) {
      final mockMatrix = MockMatrixService();
      when(
        () => mockMatrix.incomingVerificationRequests,
      ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
      when(
        () => mockMatrix.incomingVerifications,
      ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
      when(
        () => mockMatrix.outgoingVerifications,
      ).thenAnswer((_) => const Stream<SyncVerificationState>.empty());
      final mockOutboxService = MockOutboxService();
      when(
        () => mockOutboxService.notLoggedInGateStream,
      ).thenAnswer((_) => const Stream<void>.empty());
      return withServiceOverrides([
        ...extra,
        themingControllerProvider.overrideWith(ReadyThemingController.new),
        enableTooltipsProvider.overrideWith((ref) => Stream.value(true)),
        zoomControllerProvider.overrideWith(TestZoomController.new),
        agentInitializationProvider.overrideWith((ref) async {}),
        dayProcessingRuntimeProvider.overrideWithValue(
          MockDayProcessingRuntime(),
        ),
        matrixServiceProvider.overrideWithValue(mockMatrix),
        loginStateStreamProvider.overrideWith(
          (ref) => Stream.value(SyncLoginState.loggedIn),
        ),
        outboxServiceProvider.overrideWithValue(mockOutboxService),
        audioRecorderControllerProvider.overrideWith(
          () => StubAudioRecorderController(
            AudioRecorderState(
              status: AudioRecorderStatus.stopped,
              progress: Duration.zero,
              dBFS: -160,
              inlineHostVisible: false,
            ),
          ),
        ),
        shouldAutoShowWhatsNewProvider.overrideWith((ref) async => false),
        // The welcome is owed in these fixtures, and whether it opens before a
        // test looks depends on how warm the process is: in a CI bundle after
        // app_bootstrap_test it does, and its animated companion never lets
        // pumpAndSettle finish. These tests are about the shell, not the FTUE.
        shouldAutoShowOnboardingProvider.overrideWith((ref) async => false),
      ]);
    }

    setUp(() async {
      // Pin a mobile-width surface so MyBeamerApp's AppScreen takes the
      // mobile-shell branch regardless of view-size leakage from earlier
      // tests in a bundled `very_good test` run. Without this, a
      // contaminated view ≥960 px wide routes AppScreen into the desktop
      // sidebar, which mounts SidebarTimerSection and trips on the
      // unstubbed `MockNavService.desktopSelectedTaskId` getter.
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(800, 1200)
        ..devicePixelRatio = 1.0;

      mockNavService = MockNavService();
      when(() => mockNavService.currentPath).thenReturn('/');
      await stubNavService(mockNavService);

      final mockTimeService = MockTimeService();
      when(mockTimeService.getStream).thenAnswer(
        (_) => const Stream<JournalEntity?>.empty(),
      );

      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<NavService>(mockNavService)
            ..registerSingleton<SyncDatabase>(mockSyncDatabaseWithCount(0))
            ..registerSingleton<TimeService>(mockTimeService)
            ..registerSingleton<UserActivityService>(UserActivityService());
        },
      );
    });

    tearDown(() async {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
      await tearDownTestGetIt();
    });

    testWidgets(
      'passes zoom controller to DesktopMenuWrapper and ZoomWrapper',
      (tester) async {
        // Unconditionally drive the macOS PlatformMenuBar path so it is
        // exercised on every host (including Linux/Windows CI), now that
        // DesktopMenuWrapper gates on `defaultTargetPlatform` rather than the
        // host OS. Reset in a `finally` (not `tearDown`): Flutter's
        // `debugAssertAllFoundationVarsUnset` invariant runs at the end of the
        // test body *before* tearDowns, so the override has to be cleared
        // within the body — and the `finally` also clears it if an expectation
        // throws, so a failure can't leak the override into later files in a
        // bundled `very_good test` run.
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        final originalUrlLauncher = UrlLauncherPlatform.instance;
        final manualLauncher = MockUrlLauncher();
        UrlLauncherPlatform.instance = manualLauncher;
        when(
          () => manualLauncher.launchUrl(any(), any()),
        ).thenAnswer((_) async => true);

        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: shellOverrides(
                extra: [
                  manualLanguageControllerProvider.overrideWith(
                    _GermanManualLanguageController.new,
                  ),
                  appVersionProvider.overrideWith((ref) async => '1.1.93'),
                ],
              ),
              child: MyBeamerApp(navService: mockNavService),
            ),
          );
          await tester.pump();
          await tester.pump();

          // Verify zoom widgets are in the tree
          expect(find.byType(DesktopMenuWrapper), findsOneWidget);
          expect(find.byType(ZoomWrapper), findsOneWidget);

          // The same saved selection drives Lotti's UI locale, not only the
          // language used when opening the external Manual.
          final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
          expect(app.locale, const Locale('de'));

          // What a widget or a notification opens has the router's navigator
          // to open on.
          final navigator = tester.state<NavigatorState>(
            find.byType(Navigator).first,
          );
          for (final target in [
            tester
                .widget<HomeWidgetHost>(find.byType(HomeWidgetHost))
                .navigatorContext(),
            tester
                .widget<MomentNotificationHost>(
                  find.byType(MomentNotificationHost),
                )
                .navigatorContext(),
          ]) {
            expect(target, navigator.context);
          }

          // Verify zoom callbacks are wired (non-null)
          final wrapper = tester.widget<DesktopMenuWrapper>(
            find.byType(DesktopMenuWrapper),
          );
          expect(wrapper.onZoomIn, isNotNull);
          expect(wrapper.onZoomOut, isNotNull);
          expect(wrapper.onZoomReset, isNotNull);
          expect(wrapper.onOpenManual, isNotNull);

          wrapper.onOpenManual!();
          // Opening awaits the running version before it launches.
          await tester.pump();
          await tester.pump();
          verify(
            () => manualLauncher.launchUrl(
              'https://matthiasn.github.io/lotti/manual/1.1.93/de/',
              any(),
            ),
          ).called(1);

          // Verify ZoomWrapper receives the scale from the controller
          final zoomWrapper = tester.widget<ZoomWrapper>(
            find.byType(ZoomWrapper),
          );
          expect(zoomWrapper.scale, defaultZoomScale);

          // Clean up — drain pending timers from provider initialization
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
        } finally {
          UrlLauncherPlatform.instance = originalUrlLauncher;
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );

    testWidgets(
      'in a demo world the banner exit opens the exit sheet through a '
      "context INSIDE the router's navigator",
      (tester) async {
        // The exit sheet's candidate load runs against the production
        // getIt path in the active (demo) generation.
        final journalDb = getIt<JournalDb>() as MockJournalDb;
        when(
          () => journalDb.getJournalEntities(
            types: any(named: 'types'),
            starredStatuses: any(named: 'starredStatuses'),
            privateStatuses: any(named: 'privateStatuses'),
            flaggedStatuses: any(named: 'flaggedStatuses'),
            ids: any(named: 'ids'),
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => journalDb.linksForEntryIds(any()),
        ).thenAnswer((_) async => const []);
        final aiRepo = MockAiConfigRepository();
        when(
          () => aiRepo.getConfigsByType(AiConfigType.inferenceProvider),
        ).thenAnswer((_) async => const []);
        final demoRoot = Directory.systemTemp.createTempSync('lotti_beamer_');
        addTearDown(() => demoRoot.delete(recursive: true));
        getIt
          ..registerSingleton<AiConfigRepository>(aiRepo)
          ..registerSingleton<Directory>(demoRoot);

        final guestContext = ProfileContext.forProfile(
          profile: profiles.Profile(
            id: 'demo-guest',
            type: profiles.ProfileType.guest,
            name: 'Demo',
            dirName: 'demo-guest',
            createdAt: DateTime(2026, 8, 5),
          ),
          root: demoRoot,
        );
        final switcher = MockProfileSwitcher();
        when(() => switcher.switchTo(any())).thenAnswer((_) async {});
        final registry = ProfileRegistry(realRoot: demoRoot);
        when(() => switcher.registry).thenReturn(registry);

        await tester.pumpWidget(
          ProfileSwitcherScope(
            switcher: switcher,
            child: ProviderScope(
              overrides: shellOverrides(
                extra: [profileContextProvider.overrideWithValue(guestContext)],
              ),
              child: MyBeamerApp(navService: mockNavService),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(
          find.byType(DemoModeBanner),
          findsOneWidget,
          reason: 'a guest world must carry the persistent demo banner',
        );

        // The banner sits ABOVE the router's navigator; its exit action
        // must still be able to present the sheet (via the sheetContext
        // seam resolving the navigator's own context).
        await tester.tap(
          find.descendant(
            of: find.byType(DemoModeBanner),
            matching: find.byType(DesignSystemButton),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(DemoExitSheetContent),
          findsOneWidget,
          reason: 'the exit sheet must open from the banner',
        );

        // Drain pending timers from provider initialization.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets("sets up a signed-in account's AI from the start", (
      tester,
    ) async {
      final service = FakeAccountService()..offerAi();
      final ai = FakeLottiAiConnection();
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides(
            shellOverrides(
              extra: accountOverrides(
                service: service,
                keystore: FakeAccountKeystore.signedIn(),
                ai: ai,
              ),
            ),
          ),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(ai.token, testSession.token);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets("every route and sheet reads the host's date formats", (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides(shellOverrides()),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );
      await tester.pump();
      await tester.pump();

      // Above the outermost navigator, so a sheet pushed on it is below too.
      expect(
        find.ancestor(
          of: find.byType(Navigator).first,
          matching: find.byType(DeviceFormatsScope),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('without a WindowService the shell has no closing signal', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides(shellOverrides()),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );
      await tester.pump();
      await tester.pump();

      final overlay = tester.widget<AppClosingOverlay>(
        find.byType(AppClosingOverlay),
      );
      expect(overlay.closing, isNull);
      expect(find.byType(AppClosingNotice), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets(
      "a quit covers the shell with the WindowService's closing notice",
      (tester) async {
        final closing = ValueNotifier(false);
        addTearDown(closing.dispose);
        final windowService = MockWindowService();
        when(() => windowService.closing).thenReturn(closing);
        getIt.registerSingleton<WindowService>(windowService);

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides(shellOverrides()),
            child: MyBeamerApp(navService: mockNavService),
          ),
        );
        await tester.pump();
        await tester.pump();

        final overlay = tester.widget<AppClosingOverlay>(
          find.byType(AppClosingOverlay),
        );
        expect(overlay.closing, same(closing));
        // The native menu gets the same signal, since its shortcuts bypass
        // the overlay.
        expect(
          tester
              .widget<DesktopMenuWrapper>(find.byType(DesktopMenuWrapper))
              .closing,
          same(closing),
        );
        expect(find.byType(AppClosingNotice), findsNothing);

        closing.value = true;
        await tester.pump();

        expect(find.text('Closing Lotti…'), findsOneWidget);
        // The notice sits above the router, covering every page and dialog.
        expect(
          find.ancestor(
            of: find.byType(AppClosingNotice),
            matching: find.byType(ZoomWrapper),
          ),
          findsNothing,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets('a failing keyboard command is logged under its command id', (
      tester,
    ) async {
      final logger = MockDomainLogger();
      await getIt.unregister<DomainLogger>();
      getIt.registerSingleton<DomainLogger>(logger);

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides(shellOverrides()),
          child: MyBeamerApp(navService: mockNavService),
        ),
      );
      await tester.pump();
      await tester.pump();

      final error = StateError('command failed');
      final stackTrace = StackTrace.current;
      tester.widget<AppCommandHost>(find.byType(AppCommandHost)).onError!(
        AppCommandId.createTask,
        error,
        stackTrace,
      );

      verify(
        () => logger.error(
          LogDomain.general,
          error,
          stackTrace: stackTrace,
          subDomain: 'keyboardCommand:createTask',
        ),
      ).called(1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });
}

class _LoadingThemingController extends ThemingController {
  @override
  ThemingState build() => const ThemingState();
}

class _GermanManualLanguageController extends ManualLanguageController {
  @override
  ManualLanguage? build() => ManualLanguage.german;
}
