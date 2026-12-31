/// Production screenshot harness for the Onboarding manual.
///
/// Captures the real Settings entry and drives the real welcome flow through
/// provider selection to the areas, where the modal's part ends. The first
/// task is made on the real task page, so its captures — the page with the
/// guide on it — come from the Tasks harness
/// (`test/features/tasks/ui/widgets/task_manual_screenshots_test.dart`).
/// The account cases show a build with an account service: the welcome that
/// offers it, signing in, and the Settings page.
/// Every case is rendered at mobile and desktop size in light and dark mode.
///
/// Opt in with:
/// `LOTTI_SCREENSHOT_DIR=/tmp/onboarding fvm flutter test \
///   test/features/onboarding/ui/onboarding_manual_screenshots_test.dart`
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_validators/localization/l10n.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/beamer/beamer_delegates.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/database/onboarding_metrics_db.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/account/state/account_sign_in_controller.dart';
import 'package:lotti/features/account/ui/account_settings_page.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/ui/settings/services/connection_verifier_service.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/onboarding/ui/onboarding_settings_panel.dart';
import 'package:lotti/features/onboarding/ui/onboarding_welcome_modal.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/settings/ui/pages/settings_root_page.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/repositories/onboarding_metrics_repository.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../helpers/target_platform.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../account/test_utils.dart';
import '../../daily_os_next/screenshot_harness.dart';

AppLocalizations _messages(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

class _FakeProbe extends ConnectionProbe {
  new(this.result);

  final ConnectionCheckState result;

  @override
  Future<ConnectionCheckState> probe({
    required Uri baseUri,
    required String apiKey,
    required Duration timeout,
    required http.Client client,
  }) async => result;
}

class _OnboardingLaunchHost extends StatefulWidget {
  const new();

  @override
  State<_OnboardingLaunchHost> createState() => _OnboardingLaunchHostState();
}

class _OnboardingLaunchHostState extends State<_OnboardingLaunchHost> {
  var _launched = false;

  @override
  Widget build(BuildContext context) {
    if (!_launched) {
      _launched = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          OnboardingWelcomeModal.show(
            context,
            onDismiss: () {},
            onCompleted: () {},
          ),
        );
      });
    }
    return const SettingsRootPage();
  }
}

Widget _app({
  required Widget home,
  required Brightness brightness,
  required Size size,
  required List<Override> overrides,
}) {
  return RepaintBoundary(
    key: screenshotBoundaryKey,
    child: ProviderScope(
      overrides: withServiceOverrides(overrides),
      child: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: true),
        child: MaterialApp(
          builder: LegacyMaterialBridge.builder,
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            FormBuilderLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: manualScreenshotLocale,
          home: home,
        ),
      ),
    ),
  );
}

enum _OnboardingCase {
  settings,
  welcome,
  providers,
  apiKey,
  categories,
  accountWelcome,
  accountEmail,
  accountCode,
  accountReady,
  accountSignIn,
  accountSettings,
  accountAiReady,
  accountAiSettings,
  accountAiUsedUp,
  accountAiFailed;

  /// Shown only by a build with an account service.
  bool get withAccount => index >= accountWelcome.index;

  /// Of the month's AI, where the account has any; null where it has none.
  int? get aiUsedPercent => switch (this) {
    accountAiReady => 0,
    accountAiSettings => 37,
    accountAiUsedUp => 100,
    _ => null,
  };

  /// A page of Settings rather than a step of the welcome.
  String? get settingsPath => switch (this) {
    settings => '/settings/onboarding',
    accountSignIn ||
    accountSettings ||
    accountAiSettings ||
    accountAiUsedUp ||
    accountAiFailed => '/settings/account',
    _ => null,
  };
}

extension on _OnboardingCase {
  String get fileName => switch (this) {
    _OnboardingCase.settings => 'settings',
    _OnboardingCase.welcome => 'welcome',
    _OnboardingCase.providers => 'providers',
    _OnboardingCase.apiKey => 'api_key',
    _OnboardingCase.categories => 'categories',
    _OnboardingCase.accountWelcome => 'account_welcome',
    _OnboardingCase.accountEmail => 'account_email',
    _OnboardingCase.accountCode => 'account_code',
    _OnboardingCase.accountReady => 'account_ready',
    _OnboardingCase.accountSignIn => 'account_sign_in',
    _OnboardingCase.accountSettings => 'account_settings',
    _OnboardingCase.accountAiReady => 'account_ai_ready',
    _OnboardingCase.accountAiSettings => 'account_ai_settings',
    _OnboardingCase.accountAiUsedUp => 'account_ai_used_up',
    _OnboardingCase.accountAiFailed => 'account_ai_failed',
  };
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'onboarding screenshot harness (opt-in)',
      () {},
      skip:
          'Manual screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(() async {
    registerAllFallbackValues();
    await loadScreenshotFonts();
  });

  late OnboardingMetricsDb metricsDb;
  late OnboardingMetricsRepository metricsRepository;
  late MockAiConfigRepository aiRepository;
  late MockCategoryRepository categoryRepository;
  late NavService navService;

  setUp(() async {
    await setUpTestGetIt();

    metricsDb = OnboardingMetricsDb(inMemoryDatabase: true);
    var eventId = 0;
    metricsRepository = OnboardingMetricsRepository(
      db: metricsDb,
      clock: () => DateTime.utc(2026, 7, 17, 9, eventId),
      idGenerator: () => 'manual-event-${eventId++}',
      currentPlatform: () => 'manual',
    );
    await metricsRepository.recordEvent(OnboardingEventName.appFirstSeen);
    await metricsRepository.recordEvent(
      OnboardingEventName.providerConnected,
      provider: 'Ollama',
    );
    await metricsRepository.recordEvent(
      OnboardingEventName.realAha,
      provider: 'Ollama',
    );
    getIt
      ..registerSingleton<OnboardingMetricsRepository>(metricsRepository)
      ..registerSingleton<UserActivityService>(UserActivityService());

    aiRepository = MockAiConfigRepository();
    when(aiRepository.getDefaultProfileId).thenAnswer((_) async => 'chosen');
    when(() => aiRepository.saveConfig(any())).thenAnswer((_) async {});
    // Connecting revives the provider's bundled profile before FTUE seeding;
    // an unstubbed call would throw into _connect's catch and strand the
    // wizard on the API-key step instead of reaching the areas.
    when(() => aiRepository.restoreConfig(any())).thenAnswer((_) async {});

    categoryRepository = MockCategoryRepository();
    when(
      categoryRepository.getAllCategoriesIncludingHidden,
    ).thenAnswer((_) async => <CategoryDefinition>[]);
    navService = NavService(
      tabDelegates: appTabDelegates,
    );
    getIt.registerSingleton<NavService>(navService);
    beamToNamedOverride = (_) {};
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await navService.dispose();
    await metricsDb.close();
    await tearDownTestGetIt();
  });

  FakeAccountService serviceFor(_OnboardingCase scenario) {
    final service = FakeAccountService();
    if (scenario.aiUsedPercent case final used?) {
      service.offerAi(usedPercent: used);
    }
    if (scenario == _OnboardingCase.accountAiFailed) {
      service.answers[FakeAccountService.usage] = () =>
          accountError(500, 'internal');
    }
    return service;
  }

  List<Override> overrides(_OnboardingCase scenario) => withServiceOverrides([
    if (scenario.withAccount)
      ...accountOverrides(
        service: serviceFor(scenario),
        keystore:
            const {
              _OnboardingCase.accountSettings,
              _OnboardingCase.accountAiSettings,
              _OnboardingCase.accountAiUsedUp,
              _OnboardingCase.accountAiFailed,
            }.contains(scenario)
            ? FakeAccountKeystore.signedIn()
            : FakeAccountKeystore(),
      ),
    // One outfit across every capture: each case is its own app, which
    // would otherwise roll its own.
    companionOutfitSeedProvider.overrideWithValue(7),
    aiConfigRepositoryProvider.overrideWithValue(aiRepository),
    categoryRepositoryProvider.overrideWithValue(categoryRepository),
    connectionVerifierClientProvider.overrideWith(
      (ref) =>
          () => MockClient((_) async => http.Response('', 200)),
    ),
    connectionProbeRegistryProvider.overrideWith(
      (ref) => {
        InferenceProviderType.ollama: _FakeProbe(
          const ConnectionCheckVerified(
            modelCount: 4,
            latency: Duration(milliseconds: 7),
          ),
        ),
      },
    ),
    for (final flag in [
      enableHabitsPageFlag,
      enableDashboardsPageFlag,
      enableMatrixFlag,
      enableWhatsNewFlag,
      enableAiSummaryTtsFlag,
    ])
      configFlagProvider(flag).overrideWith((ref) => Stream.value(false)),
  ]);

  Future<void> tapText(
    WidgetTester tester,
    String text, {
    int frames = 8,
  }) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target, warnIfMissed: false);
    await settleFrames(tester, frames);
  }

  Future<void> driveToProviders(WidgetTester tester) async {
    await tapText(tester, _messages(tester).onboardingWelcomeOneKeyButton);
    expect(
      find.text(_messages(tester).onboardingConnectRecommended),
      findsOneWidget,
    );
  }

  Future<void> driveToOtherProviders(WidgetTester tester) async {
    await driveToProviders(tester);
    await tapText(tester, _messages(tester).onboardingConnectOtherProviders);
    expect(find.text('Ollama'), findsOneWidget);
  }

  Future<void> driveToApiKey(WidgetTester tester) async {
    await driveToOtherProviders(tester);
    // A card chooses the provider; the main button goes on with it.
    await tapText(tester, 'Ollama');
    await tapText(
      tester,
      _messages(tester).onboardingConnectContinueWith('Ollama'),
    );

    await tester.pump(const Duration(milliseconds: 1100));
    await settleFrames(tester, 4);
    expect(
      find.text(_messages(tester).aiProviderConnectionVerifiedTitle),
      findsOneWidget,
    );
  }

  Future<void> driveToCategories(WidgetTester tester) async {
    await driveToApiKey(tester);
    final messages = _messages(tester);
    await tapText(tester, messages.onboardingConnectContinueWith('Ollama'));
    expect(
      find.text(messages.onboardingCategoryTitle),
      findsOneWidget,
    );
  }

  Future<void> driveToEmail(WidgetTester tester) async {
    await tapText(tester, _messages(tester).onboardingWelcomeEmailButton);
    await tester.enterText(find.byType(TextField), testAccount.email);
    await settleFrames(tester, 4);
    expect(find.text(_messages(tester).accountEmailTitle), findsOneWidget);
  }

  Future<void> driveToCode(WidgetTester tester) async {
    await driveToEmail(tester);
    await tapText(tester, _messages(tester).accountSendCodeButton);
    await tester.enterText(find.byType(TextField), '4829137');
    await settleFrames(tester, 4);
    expect(find.text(_messages(tester).accountCodeTitle), findsOneWidget);
  }

  Future<void> driveToReady(WidgetTester tester) async {
    await driveToCode(tester);
    // The last digit sends it.
    await tester.enterText(find.byType(TextField), '48291375');
    await tester.pump(AccountSignInController.checkingAtLeast);
    // Out of the fade, and her thumb up.
    await settleFrames(tester, 12);
    expect(
      find.text(_messages(tester).onboardingAccountReadyTitle),
      findsOneWidget,
    );
  }

  Future<void> pumpCase(
    WidgetTester tester, {
    required _OnboardingCase scenario,
    required ScreenshotDevice device,
    required Brightness brightness,
  }) => withTargetPlatform(
    device.isPhone ? TargetPlatform.android : TargetPlatform.linux,
    () async {
      applyScreenshotDevice(tester, device);
      navService.isDesktopMode = !device.isPhone;
      navService.desktopSelectedSettingsRoute.value =
          scenario.settingsPath != null && !device.isPhone
          ? (
              path: scenario.settingsPath!,
              pathParameters: const <String, String>{},
              queryParameters: const <String, String>{},
            )
          : null;

      final home = switch (scenario.settingsPath) {
        null => const _OnboardingLaunchHost(),
        _ when !device.isPhone => const SettingsRootPage(),
        '/settings/account' => const AccountSettingsPage(),
        _ => const OnboardingSettingsPage(),
      };

      await tester.pumpWidget(
        _app(
          home: home,
          brightness: brightness,
          size: device.size,
          overrides: overrides(scenario),
        ),
      );
      await settleFrames(tester, 18);

      switch (scenario) {
        case _OnboardingCase.settings:
          expect(
            find.text(_messages(tester).settingsOnboardingStatusActivated),
            findsOneWidget,
          );
        case _OnboardingCase.welcome:
          expect(
            find.text(_messages(tester).onboardingCompanionGreeting),
            findsOneWidget,
          );
        case _OnboardingCase.providers:
          await driveToProviders(tester);
        case _OnboardingCase.apiKey:
          await driveToApiKey(tester);
        case _OnboardingCase.categories:
          await driveToCategories(tester);
        case _OnboardingCase.accountWelcome:
          expect(
            find.text(_messages(tester).onboardingWelcomeEmailButton),
            findsOneWidget,
          );
        case _OnboardingCase.accountEmail:
          await driveToEmail(tester);
        case _OnboardingCase.accountCode:
          await driveToCode(tester);
        case _OnboardingCase.accountReady || _OnboardingCase.accountAiReady:
          await driveToReady(tester);
        case _OnboardingCase.accountSignIn:
          expect(
            find.text(_messages(tester).accountSendCodeButton),
            findsOneWidget,
          );
        case _OnboardingCase.accountSettings ||
            _OnboardingCase.accountAiSettings ||
            _OnboardingCase.accountAiUsedUp ||
            _OnboardingCase.accountAiFailed:
          expect(find.text(testAccount.email), findsOneWidget);
      }
    },
  );

  for (final (viewport, device) in [
    ('mobile', miniDevice),
    ('desktop', desktopDevice),
  ]) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = brightness.name;
      for (final scenario in _OnboardingCase.values) {
        testWidgets(
          '${scenario.name} $viewport manual — $theme',
          (tester) async {
            await pumpCase(
              tester,
              scenario: scenario,
              device: device,
              brightness: brightness,
            );

            // She leads the welcome, the one-key step and the areas.
            if (const {
              _OnboardingCase.welcome,
              _OnboardingCase.providers,
              _OnboardingCase.categories,
            }.contains(scenario)) {
              expect(find.byType(OnboardingCompanion), findsOneWidget);
            }
            expect(tester.takeException(), isNull);
            await captureScreenshot(
              tester,
              'onboarding_${scenario.fileName}_${viewport}_$theme',
              subdir: 'onboarding',
            );
          },
        );
      }
    }
  }
}
