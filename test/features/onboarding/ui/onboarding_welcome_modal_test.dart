import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/database/onboarding_metrics_db.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/account/state/account_store.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/ui/settings/services/connection_verifier_service.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/demo/state/demo_mode_gateway.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/services/onboarding_first_task_service.dart';
import 'package:lotti/features/onboarding/ui/onboarding_welcome_modal.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_hero.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_speech_bubble.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_task_guide.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:lotti/features/tts/cloud/cloud_speech_synthesizer.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/logic/repositories/onboarding_metrics_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../account/test_utils.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../ai/test_utils.dart';
import '../../categories/test_utils.dart';
import '../../tts/test_utils.dart';

/// Canned probe so the API-key step's live verification resolves without a
/// network call.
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

void main() {
  late OnboardingMetricsDb db;
  late OnboardingMetricsRepository repo;
  var idSeq = 0;

  // Where the flow navigated: Continue on the areas opens the first task's
  // page, so every test that gets that far would otherwise need a NavService.
  late List<String> beamed;

  // Reduced motion so the looping constellation controller stops and
  // pumpAndSettle can complete.
  // Phone-width, and tall: the panel fills the height and grows past it
  // where a step's text wraps long in the test font, so the surface is tall
  // enough that the main button at its foot is on-screen on every step.
  const mq = MediaQueryData(size: Size(390, 1400), disableAnimations: true);

  setUpAll(registerAllFallbackValues);

  setUp(() {
    idSeq = 0;
    beamed = [];
    beamToNamedOverride = beamed.add;
    db = OnboardingMetricsDb(inMemoryDatabase: true);
    repo = OnboardingMetricsRepository(
      db: db,
      clock: () => DateTime.utc(2026, 7, 1, 9),
      idGenerator: () => 'id-${idSeq++}',
      currentPlatform: () => 'testos',
    );
    // The category step logs a write failure via getIt<LoggingService> before
    // toasting; production registers it at startup, so mirror that here.
    if (!getIt.isRegistered<LoggingService>()) {
      getIt.registerSingleton<LoggingService>(LoggingService());
    }
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await db.close();
    if (getIt.isRegistered<LoggingService>()) {
      await getIt.unregister<LoggingService>();
    }
  });

  Widget host({
    VoidCallback? onDismiss,
    VoidCallback? onCompleted,
    DemoModeGateway? demoGateway,
  }) {
    return Builder(
      builder: (context) => ElevatedButton(
        onPressed: () => OnboardingWelcomeModal.show(
          context,
          metrics: repo,
          onDismiss: onDismiss ?? () {},
          onCompleted: onCompleted,
          demoGateway: demoGateway,
        ),
        child: const Text('open'),
      ),
    );
  }

  test('onboardingSeededProfileId maps surfaced providers to profiles', () {
    expect(
      onboardingSeededProfileId(InferenceProviderType.melious),
      profileMeliousId,
    );
    expect(
      onboardingSeededProfileId(InferenceProviderType.mistral),
      profileMistralEuId,
    );
    expect(
      onboardingSeededProfileId(InferenceProviderType.lotti),
      profileLottiId,
    );
    expect(
      onboardingSeededProfileId(InferenceProviderType.gemini),
      profileGeminiFlashId,
    );
    expect(
      onboardingSeededProfileId(InferenceProviderType.alibaba),
      profileAlibabaId,
    );
    expect(
      onboardingSeededProfileId(InferenceProviderType.tinyAsr),
      profileTinyAsrId,
    );
    expect(onboardingSeededProfileId(InferenceProviderType.whisper), isNull);
  });

  Future<void> openWelcome(
    WidgetTester tester, {
    Widget? child,
    ThemeData? theme,
    List<Override> overrides = const [],
    MediaQueryData mediaQuery = mq,
  }) async {
    final launchHost = child ?? host();
    await tester.pumpWidget(
      theme == null
          ? makeTestableWidget(
              launchHost,
              mediaQueryData: mediaQuery,
              overrides: overrides,
            )
          : makeTestableWidgetNoScroll(
              launchHost,
              mediaQueryData: mediaQuery,
              theme: theme,
            ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// From the welcome to the one-key step: one tap.
  Future<void> toConnect(WidgetTester tester) async {
    await tapVisible(tester, find.text('Get started with one key'));
  }

  testWidgets('shows the welcome promise and records welcomeShown', (
    tester,
  ) async {
    await openWelcome(tester);

    expect(find.text("Hi, I'm Lotti."), findsOneWidget);
    expect(find.text('Get started with one key'), findsOneWidget);
    // She leads onboarding whatever her flag says elsewhere.
    expect(
      tester.widget<OnboardingCompanion>(find.byType(OnboardingCompanion)).beat,
      OnboardingCompanionBeat.welcome,
    );

    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.welcomeShown), isTrue);
  });

  for (final theme in [
    (
      name: 'light',
      data: DesignSystemTheme.light(),
      tokens: dsTokensLight,
    ),
    (
      name: 'dark',
      data: DesignSystemTheme.dark(),
      tokens: dsTokensDark,
    ),
  ]) {
    testWidgets('welcome and provider steps follow the ${theme.name} theme', (
      tester,
    ) async {
      await openWelcome(tester, theme: theme.data);

      final welcomeTitle = tester.widget<Text>(
        find.text("Hi, I'm Lotti."),
      );
      final welcomeSurface = tester.widget<ColoredBox>(
        find.ancestor(
          of: find.text("Hi, I'm Lotti."),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(
        welcomeSurface.color,
        theme.tokens.colors.background.level01,
      );
      expect(
        welcomeTitle.style?.color,
        theme.tokens.colors.text.highEmphasis,
      );
      // She stands in the hero frame in place of the artwork, in either theme.
      expect(find.byType(OnboardingCompanion), findsOneWidget);
      expect(find.byType(OnboardingThinkingBarsHero), findsNothing);

      await toConnect(tester);

      final providerTitle = tester.widget<Text>(
        find.text('One key is all it takes'),
      );
      final providerSurface = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byKey(const ValueKey('onboarding-connect')),
              matching: find.byType(ColoredBox),
            )
            .first,
      );

      expect(
        providerTitle.style?.color,
        theme.tokens.colors.text.highEmphasis,
      );
      expect(
        providerSurface.color,
        theme.tokens.colors.background.level01,
      );
    });
  }

  testWidgets('advancing to connect reveals the primary providers and records '
      'providerModalShown', (tester) async {
    await openWelcome(tester);
    await toConnect(tester);

    // One recommended card; the rest wait behind the disclosure.
    expect(find.text('Mistral'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Gemini'), findsNothing);
    expect(find.text('Other providers'), findsOneWidget);

    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.providerModalShown), isTrue);
  });

  testWidgets(
    'swapping steps crossfades rather than snapping instantly',
    (tester) async {
      await openWelcome(tester);

      await tester.tap(find.text('Get started with one key'));
      await tester.pump(); // start the crossfade (t=0)
      await tester.pump(const Duration(milliseconds: 200)); // mid-fade

      // Mid-transition at least one child sits at a partial opacity — proof
      // the AnimatedSwitcher is actually easing between steps rather than
      // hard-cutting from one to the next.
      final opacities = tester
          .widgetList<FadeTransition>(find.byType(FadeTransition))
          .map((f) => f.opacity.value)
          .toList();
      expect(
        opacities.any((o) => o > 0.0 && o < 1.0),
        isTrue,
        reason: 'expected an in-progress crossfade, got $opacities',
      );

      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'the outgoing step freezes its animations during the crossfade (so two '
    'animated backdrops never paint at once) and unfreezes once settled',
    (tester) async {
      await openWelcome(tester);

      await tester.tap(find.text('Get started with one key'));
      await tester.pump(); // start the crossfade
      await tester.pump(const Duration(milliseconds: 200)); // mid-fade

      // The outgoing welcome step is still mounted (fading out) and wrapped in
      // a disabled TickerMode, halting its looping constellation controller so
      // it stops repainting while the incoming connect backdrop animates in.
      final outgoingWelcome = find.text("Hi, I'm Lotti.");
      expect(outgoingWelcome, findsOneWidget);
      expect(
        find.ancestor(
          of: outgoingWelcome,
          matching: find.byWidgetPredicate(
            (w) => w is TickerMode && !w.enabled,
          ),
        ),
        findsOneWidget,
      );

      // The incoming step is NOT frozen — its animations run.
      final incomingConnect = find.text('One key is all it takes');
      expect(incomingConnect, findsOneWidget);
      expect(
        find.ancestor(
          of: incomingConnect,
          matching: find.byWidgetPredicate(
            (w) => w is TickerMode && !w.enabled,
          ),
        ),
        findsNothing,
      );

      // Once the transition settles the outgoing step (and its disabled
      // TickerMode) are gone, so nothing is left frozen.
      await tester.pumpAndSettle();
      expect(outgoingWelcome, findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is TickerMode && !w.enabled),
        findsNothing,
      );
    },
  );

  testWidgets('back from connect returns to the welcome', (tester) async {
    await openWelcome(tester);
    await toConnect(tester);
    expect(find.text('Mistral'), findsOneWidget);

    await tester.tap(find.byIcon(LottiIcons.back));
    await tester.pumpAndSettle();

    expect(find.text("Hi, I'm Lotti."), findsOneWidget);
    expect(find.text('Mistral'), findsNothing);
  });

  testWidgets('one tap takes the welcome to the one key, with nothing '
      'optional in between', (tester) async {
    await openWelcome(tester);
    var state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.providerModalShown), isFalse);

    await tester.tap(find.text('Get started with one key'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('onboarding-connect')), findsOneWidget);
    expect(find.text('One key is all it takes'), findsOneWidget);
    // Her look and her voices are settings, not steps of the first run.
    expect(find.text('Make me yours'), findsNothing);
    expect(find.text('Hear how I can sound'), findsNothing);
    state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.providerModalShown), isTrue);
  });

  testWidgets('Other providers reveals OpenAI and Ollama', (tester) async {
    await openWelcome(tester);
    await toConnect(tester);

    expect(find.text('OpenAI'), findsNothing);
    await tester.tap(find.text('Other providers'));
    await tester.pumpAndSettle();

    expect(find.text('OpenAI'), findsOneWidget);
    expect(find.text('Ollama'), findsOneWidget);
  });

  testWidgets('selecting a provider opens the API-key step', (tester) async {
    await openWelcome(tester);
    await toConnect(tester);
    await tester.tap(find.text('Mistral'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continue with Mistral'));

    expect(find.text('Paste your API key'), findsOneWidget);
  });

  testWidgets('back from the API-key step returns to the providers', (
    tester,
  ) async {
    await openWelcome(tester);
    await toConnect(tester);
    await tester.tap(find.text('Mistral'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continue with Mistral'));
    expect(find.text('Paste your API key'), findsOneWidget);

    // The key step's back arrow returns to the provider list.
    await tester.tap(find.byIcon(LottiIcons.back));
    await tester.pumpAndSettle();

    expect(find.text('Paste your API key'), findsNothing);
    expect(find.text('Recommended'), findsOneWidget);
  });

  testWidgets('skipping invokes onDismiss and records welcomeSkipped', (
    tester,
  ) async {
    var dismissed = false;
    await openWelcome(tester, child: host(onDismiss: () => dismissed = true));
    // The welcome's way out is the close button in its bar.
    await tester.tap(find.byIcon(LottiIcons.close));
    await tester.pumpAndSettle();

    expect(dismissed, isTrue);
    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.welcomeSkipped), isTrue);
  });

  testWidgets('Escape skips like a tap outside the panel, even with a '
      'control inside it focused', (tester) async {
    var dismissed = false;
    await openWelcome(tester, child: host(onDismiss: () => dismissed = true));
    // Tab into the panel, below its own Scaffold.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<Scaffold>(),
      isNotNull,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(dismissed, isTrue);
    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.welcomeSkipped), isTrue);
  });

  testWidgets('past the welcome, Escape and system back go back one step '
      'like the arrow, and do not close the flow', (tester) async {
    var dismissed = false;
    await openWelcome(tester, child: host(onDismiss: () => dismissed = true));
    await toConnect(tester);
    await tapVisible(tester, find.text('Continue with Mistral'));
    expect(find.text('Paste your API key'), findsOneWidget);

    // Escape from the key step: back to the providers, nothing lost.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Paste your API key'), findsNothing);
    expect(find.byKey(const ValueKey('onboarding-connect')), findsOneWidget);

    // System back from the providers: back to the welcome.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding-welcome')), findsOneWidget);
    expect(dismissed, isFalse);

    // On the welcome, which has no way back, it closes the flow.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding-welcome')), findsNothing);
    expect(dismissed, isTrue);
  });

  testWidgets('Explore with sample data pops the modal, enters the demo, '
      'and records NEITHER completed nor skipped', (tester) async {
    var dismissed = false;
    var completed = false;
    final gateway = MockDemoModeGateway();
    when(gateway.demoMediaBytesAwaitingChoice).thenAnswer((_) async => 0);
    when(
      () => gateway.enterDemo(
        locale: any(named: 'locale'),
        downloadMedia: any(named: 'downloadMedia'),
      ),
    ).thenAnswer((_) async {});

    await openWelcome(
      tester,
      child: host(
        onDismiss: () => dismissed = true,
        onCompleted: () => completed = true,
        demoGateway: gateway,
      ),
    );
    await tester.ensureVisible(find.text('Explore with sample data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore with sample data'));
    // Bounded pumps: the demo-entry progress route's spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    verify(
      () => gateway.enterDemo(
        locale: any(named: 'locale'),
        downloadMedia: any(named: 'downloadMedia'),
      ),
    ).called(1);
    expect(dismissed, isFalse, reason: 'demo entry is not a skip');
    expect(completed, isFalse, reason: 'demo entry is not a completion');
    final state = await repo.funnelState();
    expect(
      state.reached(OnboardingEventName.welcomeSkipped),
      isFalse,
      reason: 'the FTUE auto-show budget must survive a demo detour',
    );
  });

  testWidgets('first-launch demo entry asks before downloading its photos, '
      'showing the size (App Store guideline 4.2.3(ii))', (tester) async {
    final gateway = MockDemoModeGateway();
    when(
      gateway.demoMediaBytesAwaitingChoice,
    ).thenAnswer((_) async => 26544434);
    when(
      () => gateway.enterDemo(
        locale: any(named: 'locale'),
        downloadMedia: any(named: 'downloadMedia'),
      ),
    ).thenAnswer((_) async {});

    await openWelcome(
      tester,
      child: host(onDismiss: () {}, demoGateway: gateway),
    );
    await tester.ensureVisible(find.text('Explore with sample data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore with sample data'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Download the demo photos?'), findsOneWidget);
    expect(find.textContaining('a 26.6 MB download'), findsOneWidget);
    verifyNever(
      () => gateway.enterDemo(
        locale: any(named: 'locale'),
        downloadMedia: any(named: 'downloadMedia'),
      ),
    );

    await tester.tap(find.text('Download (26.6 MB)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    verify(
      () => gateway.enterDemo(
        locale: any(named: 'locale'),
        downloadMedia: true,
      ),
    ).called(1);
  });

  testWidgets('on a phone the panel takes the screen below the status bar, '
      'on every step it is opened on', (tester) async {
    const phone = MediaQueryData(
      size: Size(390, 1400),
      padding: EdgeInsets.only(top: 50),
      disableAnimations: true,
    );
    await openWelcome(tester, mediaQuery: phone);

    Rect panel(String key) => tester.getRect(find.byKey(ValueKey(key)));
    expect(panel('onboarding-welcome'), const Rect.fromLTWH(0, 50, 390, 1350));

    await toConnect(tester);
    expect(panel('onboarding-connect'), const Rect.fromLTWH(0, 50, 390, 1350));
  });

  testWidgets('with the keyboard up on a phone, the room it takes is added '
      'below the panel so the key field can be scrolled clear', (
    tester,
  ) async {
    await openWelcome(
      tester,
      mediaQuery: const MediaQueryData(
        size: Size(390, 1400),
        viewInsets: EdgeInsets.only(bottom: 300),
        disableAnimations: true,
      ),
    );

    final scroll = tester.widget<SingleChildScrollView>(
      find.ancestor(
        of: find.byKey(const ValueKey('onboarding-welcome')),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(scroll.padding, const EdgeInsets.only(bottom: 300));
  });

  testWidgets(
    'in a window, tapping outside the panel closes the flow '
    '(tap-outside-to-dismiss)',
    (tester) async {
      var dismissed = false;
      await openWelcome(
        tester,
        child: host(onDismiss: () => dismissed = true),
        mediaQuery: const MediaQueryData(
          size: Size(1000, 1400),
          disableAnimations: true,
        ),
      );
      expect(find.text('Get started with one key'), findsOneWidget);

      // The panel is a dialog in the middle of the window, with the dimmed
      // app around it. A tap there must close the flow — the route's modal
      // barrier alone never received the tap (the full-screen scroll view sat
      // on top of it), so the scaffold dismisses explicitly.
      final panelLeft = tester
          .getTopLeft(find.byKey(const ValueKey('onboarding-welcome')))
          .dx;
      expect(panelLeft, greaterThan(30));
      await tester.tapAt(Offset(panelLeft - 20, 700));
      await tester.pumpAndSettle();

      expect(find.text('Get started with one key'), findsNothing);
      expect(dismissed, isTrue);
      final state = await repo.funnelState();
      expect(state.reached(OnboardingEventName.welcomeSkipped), isTrue);
    },
  );

  /// The guide standing on a task page, read from the app's own scope.
  TaskPageGuide? shownGuide(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.text('open')),
  ).read(taskPageGuideProvider);

  /// Drives the full flow welcome → connect → Ollama → verified → Connect →
  /// category → Continue, which makes the blank first task and closes the
  /// flow onto its page. Ollama needs no key and its FTUE setup only touches
  /// the category repository, so it's the cheapest provider to drive. Returns
  /// the mocks the caller asserts against.
  Future<
    ({
      MockAiConfigRepository aiRepo,
      MockCategoryRepository catRepo,
      MockOnboardingFirstTaskService firstTasks,
    })
  >
  driveThroughAreas(
    WidgetTester tester, {
    bool firstTaskFails = false,
    bool firstTaskHasAgent = true,
    List<CategoryDefinition> existingCategories = const [],
    bool failCategoryWrites = false,
    VoidCallback? onCompleted,
    Completer<List<CategoryDefinition>>? categoriesGate,
    bool resolution = false,
    String? chosenDefault,
    bool defaultWriteFails = false,
    String provider = 'Ollama',
    List<AiConfig> configs = const [],
  }) async {
    final aiRepo = MockAiConfigRepository();
    // What [chosenDefault] resolves from.
    when(() => aiRepo.getConfigById(any())).thenAnswer(
      (invocation) async => configs
          .where((c) => c.id == invocation.positionalArguments.single)
          .firstOrNull,
    );
    when(() => aiRepo.saveConfig(any())).thenAnswer((_) async {});
    // The Settings default: [chosenDefault], or none chosen yet.
    when(aiRepo.getDefaultProfileId).thenAnswer((_) async => chosenDefault);
    when(() => aiRepo.setDefaultProfileId(any())).thenAnswer((_) async {
      if (defaultWriteFails) throw StateError('settings down');
    });
    // The key step un-deletes this provider's bundled profile before the
    // FTUE setup seeds.
    when(() => aiRepo.restoreConfig(any())).thenAnswer((_) async {});
    when(
      () => aiRepo.getConfigsByType(
        any(),
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer(
      (invocation) async =>
          invocation.positionalArguments.single == AiConfigType.model
          ? configs.whereType<AiConfigModel>().toList()
          : [],
    );
    final speechModels = MockTinyAsrModelRepository();
    when(
      () => speechModels.install(
        'tinyasr',
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async => '/models');
    final catRepo = MockCategoryRepository();
    // The duplicate check consults the unfiltered set (deleted/hidden rows
    // still trip the UNIQUE(name) constraint).
    when(
      catRepo.getAllCategoriesIncludingHidden,
    ).thenAnswer(
      (_) => categoriesGate?.future ?? Future.syncValue(existingCategories),
    );
    // Reused categories are resurrected/rebound through updateCategory;
    // echo back the updated definition like the real repository does.
    when(() => catRepo.updateCategory(any())).thenAnswer(
      (invocation) async =>
          invocation.positionalArguments.first as CategoryDefinition,
    );
    if (failCategoryWrites) {
      when(
        () => catRepo.createCategory(
          name: any(named: 'name'),
          color: any(named: 'color'),
          defaultProfileId: any(named: 'defaultProfileId'),
          defaultTemplateId: any(named: 'defaultTemplateId'),
          automaticInferenceEnabled: any(named: 'automaticInferenceEnabled'),
        ),
      ).thenThrow(Exception('category db down'));
    } else {
      when(
        () => catRepo.createCategory(
          name: any(named: 'name'),
          color: any(named: 'color'),
          defaultProfileId: any(named: 'defaultProfileId'),
          defaultTemplateId: any(named: 'defaultTemplateId'),
          automaticInferenceEnabled: any(named: 'automaticInferenceEnabled'),
        ),
      ).thenAnswer(
        // As the real repository does: the area comes back as it was asked
        // to be made.
        (invocation) async => CategoryTestUtils.createTestCategory(
          id: 'c1',
          name: invocation.namedArguments[#name]! as String,
          automaticInferenceEnabled:
              invocation.namedArguments[#automaticInferenceEnabled] as bool?,
        ),
      );
    }
    final firstTasks = MockOnboardingFirstTaskService();
    when(
      () => firstTasks.createFirstTask(categoryId: any(named: 'categoryId')),
    ).thenAnswer(
      (_) async => firstTaskFails
          ? null
          : (task: MockTask(id: 'task-1'), hasAgent: firstTaskHasAgent),
    );

    await tester.pumpWidget(
      makeTestableWidget(
        host(onCompleted: onCompleted),
        mediaQueryData: mq,
        overrides: [
          aiConfigRepositoryProvider.overrideWithValue(aiRepo),
          categoryRepositoryProvider.overrideWithValue(catRepo),
          tinyAsrModelRepositoryProvider.overrideWithValue(speechModels),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          // Continue on the areas makes the blank first task; the service
          // is the seam, so no journal is written here.
          onboardingFirstTaskServiceProvider.overrideWithValue(firstTasks),
          connectionVerifierClientProvider.overrideWith(
            (ref) =>
                () => MockClient((_) async => http.Response('', 200)),
          ),
          connectionProbeRegistryProvider.overrideWith(
            (ref) => {
              InferenceProviderType.ollama: _FakeProbe(
                const ConnectionCheckVerified(
                  modelCount: 2,
                  latency: Duration(milliseconds: 5),
                ),
              ),
            },
          ),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await toConnect(tester);
    await tester.tap(find.text('Other providers'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(provider));
    await tester.pumpAndSettle();
    await tester.tap(find.text(provider));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continue with $provider'));

    if (provider == 'TinyASR') {
      await tapVisible(tester, find.text('Download TinyASR'));
    } else {
      // Ollama probes reachability on open; let the ≥1s checking dwell
      // elapse.
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
      expect(find.text('Connection verified'), findsOneWidget);

      await tester.tap(find.textContaining('Continue with'));
      await tester.pumpAndSettle();
    }

    // Connect leads straight into the category step: no success screen
    // waits to be tapped away, and her bubble there says the key worked.
    expect(find.text("You're all set"), findsNothing);
    expect(find.text('Get started'), findsNothing);
    expect(find.text('Where should your AI work?'), findsOneWidget);
    expect(find.textContaining("We're connected"), findsOneWidget);
    // The "why areas?" disclosure opens the per-category-AI explanation,
    // then dismisses.
    await tester.tap(find.text('Why areas?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('own AI'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // "Add your own" opens a dialog. Cancelling adds nothing…
    await tester.tap(find.text('Add your own'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Hobbies'), findsNothing);

    // …while a typed name becomes a selected custom area.
    await tester.tap(find.text('Add your own'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hobbies');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Hobbies'), findsOneWidget);

    // Pick a preset area too, then continue with both selected. The flow
    // closes onto the first task's page; stepped with bounded pumps so a
    // test can hold Continue mid-write.
    await tester.tap(find.text('Work'));
    await tester.pump();
    await tester.tap(find.text(resolution ? 'Make a resolution' : 'Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    return (aiRepo: aiRepo, catRepo: catRepo, firstTasks: firstTasks);
  }

  testWidgets('Make a resolution writes the areas, makes no first task and '
      "closes the flow onto the goal's guided setup", (tester) async {
    var completed = 0;
    final mocks = await driveThroughAreas(
      tester,
      resolution: true,
      onCompleted: () => completed++,
    );

    verify(
      () => mocks.catRepo.createCategory(
        name: 'Work',
        color: any(named: 'color'),
        defaultProfileId: profileLocalId,
        defaultTemplateId: lauraTemplateId,
        automaticInferenceEnabled: true,
      ),
    ).called(1);
    verifyNever(
      () => mocks.firstTasks.createFirstTask(
        categoryId: any(named: 'categoryId'),
      ),
    );
    expect(find.text('Where should your AI work?'), findsNothing);
    expect(beamed, [goalSetupPath]);
    expect(completed, 1);
  });

  testWidgets('the profile of the provider just connected becomes the '
      'Settings default while none is chosen, on either way out of the areas', (
    tester,
  ) async {
    for (final resolution in [false, true]) {
      beamed.clear();
      final mocks = await driveThroughAreas(tester, resolution: resolution);
      verify(
        () => mocks.aiRepo.setDefaultProfileId(profileLocalId),
      ).called(1);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('TinyASR sets up the areas and the default profile like any '
      'other provider, but promises no agent', (tester) async {
    final mocks = await driveThroughAreas(tester, provider: 'TinyASR');

    for (final name in ['Work', 'Hobbies']) {
      verify(
        () => mocks.catRepo.createCategory(
          name: name,
          color: any(named: 'color'),
          defaultProfileId: profileTinyAsrId,
          automaticInferenceEnabled: true,
        ),
      ).called(1);
    }
    verify(() => mocks.aiRepo.setDefaultProfileId(profileTinyAsrId)).called(1);
    expect(beamed, ['/tasks/task-1']);
    // Nothing would name the task, so she does not say something will.
    expect(shownGuide(tester), isNull);
    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.providerConnected), isTrue);
  });

  testWidgets('TinyASR leaves an existing area the profile its agents think '
      'with, and gives one without a profile its own', (tester) async {
    for (final profile in ['mine', null]) {
      final mocks = await driveThroughAreas(
        tester,
        provider: 'TinyASR',
        existingCategories: [
          CategoryTestUtils.createTestCategory(
            id: 'existing-work',
            name: 'Work',
            defaultProfileId: profile,
          ),
        ],
      );
      final updated =
          verify(
                () => mocks.catRepo.updateCategory(captureAny()),
              ).captured.single
              as CategoryDefinition;
      expect(updated.defaultProfileId, profile ?? profileTinyAsrId);
      expect(updated.defaultTemplateId, isNull);
      expect(updated.automaticInferenceEnabled, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  for (final thinks in [false, true]) {
    testWidgets(
      thinks
          ? 'a TinyASR default the user gave a thinking model stays'
          : 'a provider that can think takes over a default set for TinyASR '
                'alone',
      (tester) async {
        final mocks = await driveThroughAreas(
          tester,
          chosenDefault: profileTinyAsrId,
          configs: [
            AiTestDataFactory.createTestProfile(
              id: profileTinyAsrId,
              thinkingModelId: 'thinker',
            ),
            AiTestDataFactory.createTestModel(
              id: 'thinker',
              inferenceProviderId: 'provider',
            ),
            AiTestDataFactory.createTestProvider(
              id: 'provider',
              type: thinks
                  ? InferenceProviderType.gemini
                  : InferenceProviderType.tinyAsr,
            ),
          ],
        );

        if (thinks) {
          verifyNever(() => mocks.aiRepo.setDefaultProfileId(any()));
        } else {
          verify(
            () => mocks.aiRepo.setDefaultProfileId(profileLocalId),
          ).called(1);
        }
        expect(beamed, ['/tasks/task-1']);
      },
    );
  }

  testWidgets('back from the TinyASR download returns to the providers', (
    tester,
  ) async {
    await openWelcome(tester);
    await toConnect(tester);
    await tapVisible(tester, find.text('Other providers'));
    await tapVisible(tester, find.text('TinyASR'));
    await tapVisible(tester, find.text('Continue with TinyASR'));
    expect(find.text('Download TinyASR'), findsOne);

    await tester.tap(find.byIcon(LottiIcons.back));
    await tester.pumpAndSettle();
    expect(find.text('Download TinyASR'), findsNothing);
    expect(find.text('Other providers'), findsOne);
  });

  testWidgets('a Settings default the user chose stays', (tester) async {
    final mocks = await driveThroughAreas(tester, chosenDefault: 'mine');

    verifyNever(() => mocks.aiRepo.setDefaultProfileId(any()));
    expect(beamed, ['/tasks/task-1']);
  });

  testWidgets('a default that cannot be stored does not stop the flow: the '
      'areas are written and the resolution opens', (tester) async {
    final mocks = await driveThroughAreas(
      tester,
      resolution: true,
      defaultWriteFails: true,
    );

    verify(() => mocks.aiRepo.setDefaultProfileId(profileLocalId)).called(1);
    expect(beamed, [goalSetupPath]);
    expect(find.text('Error'), findsNothing);
  });

  /// Opens the flow and connects Ollama, landing on the category step. The
  /// profile resolver decides whether the connected provider has a voice.
  Future<void> connectOllama(
    WidgetTester tester, {
    required MockProfileResolver resolver,
    VoidCallback? onCompleted,
  }) async {
    final aiRepo = MockAiConfigRepository();
    when(() => aiRepo.saveConfig(any())).thenAnswer((_) async {});
    when(() => aiRepo.restoreConfig(any())).thenAnswer((_) async {});
    final catRepo = MockCategoryRepository();
    final cloudFile = MockIoFile();
    when(() => cloudFile.path).thenReturn('/tmp/first_words.wav');
    when(cloudFile.existsSync).thenReturn(false);
    await tester.pumpWidget(
      makeTestableWidget(
        host(onCompleted: onCompleted),
        mediaQueryData: mq,
        overrides: [
          aiConfigRepositoryProvider.overrideWithValue(aiRepo),
          categoryRepositoryProvider.overrideWithValue(catRepo),
          profileResolverProvider.overrideWithValue(resolver),
          cloudSpeechSynthesizerProvider.overrideWithValue(
            FakeCloudSpeechSynthesizer()..output = cloudFile,
          ),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) => Completer<MouthTrack>().future,
          ),
          connectionVerifierClientProvider.overrideWith(
            (ref) =>
                () => MockClient((_) async => http.Response('', 200)),
          ),
          connectionProbeRegistryProvider.overrideWith(
            (ref) => {
              InferenceProviderType.ollama: _FakeProbe(
                const ConnectionCheckVerified(
                  modelCount: 2,
                  latency: Duration(milliseconds: 5),
                ),
              ),
            },
          ),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await toConnect(tester);
    await tapVisible(tester, find.text('Other providers'));
    await tapVisible(tester, find.text('Ollama'));
    await tapVisible(tester, find.text('Continue with Ollama'));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(
      tester.widget<OnboardingCompanion>(find.byType(OnboardingCompanion)).beat,
      OnboardingCompanionBeat.keyVerified,
    );
    await tapVisible(tester, find.textContaining('Continue with'));
  }

  const areasExplanation = 'Each area of your life gets its own space.';

  testWidgets('she reacts to the key check and, connected to a provider '
      'without a voice, opens the areas saying she is ready', (tester) async {
    final resolver = MockProfileResolver();
    when(
      () => resolver.resolveByProfileId(profileLocalId),
    ).thenAnswer((_) async => null);

    await connectOllama(tester, resolver: resolver);

    final her = tester.widget<OnboardingCompanion>(
      find.byType(OnboardingCompanion),
    );
    expect(her.beat, OnboardingCompanionBeat.areas);
    expect(her.framing, CompanionFraming.full);
    expect(her.cloudVoice, isNull);
    expect(
      her.line,
      "We're connected, and I'm ready to help. $areasExplanation",
    );
    // Her line is the caption on screen.
    expect(
      tester
          .widget<OnboardingSpeechBubble>(find.byType(OnboardingSpeechBubble))
          .text,
      her.line,
    );
    verify(() => resolver.resolveByProfileId(profileLocalId)).called(1);
  });

  testWidgets('while the connected profile is still being resolved her '
      'bubble shows the line but she does not say it; she says it, in the '
      'cloud voice, once it has', (tester) async {
    final provider = testInferenceProvider(
      id: 'voiced',
      inferenceProviderType: InferenceProviderType.mistral,
    );
    final resolving = Completer<ResolvedProfile?>();
    final resolver = MockProfileResolver();
    when(
      () => resolver.resolveByProfileId(profileLocalId),
    ).thenAnswer((_) => resolving.future);

    await connectOllama(tester, resolver: resolver);

    OnboardingCompanion her() =>
        tester.widget<OnboardingCompanion>(find.byType(OnboardingCompanion));
    String? caption() => tester
        .widget<OnboardingSpeechBubble>(find.byType(OnboardingSpeechBubble))
        .text;
    expect(her().line, isNull);
    expect(her().cloudVoice, isNull);
    expect(
      caption(),
      "We're connected, and I'm ready to help. $areasExplanation",
    );

    resolving.complete(
      ResolvedProfile(
        thinkingModelId: 'thinking',
        thinkingProvider: provider,
        speechModelId: 'voxtral-mini-tts-3-0',
        speechProvider: provider,
        speechModel: testAiModel(
          id: 'voice-row',
          providerModelId: 'voxtral-mini-tts-3-0',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(her().line, 'There, now you can hear me too! $areasExplanation');
    expect(her().cloudVoice?.provider, provider);
    expect(caption(), her().line);
  });

  testWidgets('connected to a provider whose profile names a read-aloud '
      'voice, she opens the areas with her first words in that voice', (
    tester,
  ) async {
    final provider = testInferenceProvider(
      id: 'voiced',
      inferenceProviderType: InferenceProviderType.mistral,
    );
    final resolver = MockProfileResolver();
    when(() => resolver.resolveByProfileId(profileLocalId)).thenAnswer(
      (_) async => ResolvedProfile(
        thinkingModelId: 'thinking',
        thinkingProvider: provider,
        speechModelId: 'voxtral-mini-tts-3-0',
        speechProvider: provider,
        speechModel: testAiModel(
          id: 'voice-row',
          providerModelId: 'voxtral-mini-tts-3-0',
        ),
      ),
    );

    await connectOllama(tester, resolver: resolver);

    final her = tester.widget<OnboardingCompanion>(
      find.byType(OnboardingCompanion),
    );
    expect(her.beat, OnboardingCompanionBeat.areas);
    expect(her.cloudVoice?.provider, provider);
    expect(her.cloudVoice?.model.providerModelId, 'voxtral-mini-tts-3-0');
    expect(her.cloudVoice?.languageCode, 'en');
    expect(her.line, 'There, now you can hear me too! $areasExplanation');
    expect(
      tester
          .widget<OnboardingSpeechBubble>(find.byType(OnboardingSpeechBubble))
          .text,
      her.line,
    );
  });

  testWidgets('Continue on the areas makes the blank first task in the first '
      'area, stands her guide on it and closes the flow onto its page', (
    tester,
  ) async {
    var completedCount = 0;
    final mocks = await driveThroughAreas(
      tester,
      onCompleted: () => completedCount++,
    );

    // Provider creation + FTUE setup ran; both chosen areas became
    // categories bound to the provider's seeded inference profile.
    verify(() => mocks.aiRepo.saveConfig(any())).called(1);
    verify(
      () => mocks.catRepo.createCategory(
        name: 'Work',
        color: any(named: 'color'),
        defaultProfileId: profileLocalId,
        defaultTemplateId: lauraTemplateId,
        // Onboarding is the one caller that opts new areas into automation.
        automaticInferenceEnabled: true,
      ),
    ).called(1);
    verify(
      () => mocks.catRepo.createCategory(
        name: 'Hobbies',
        color: any(named: 'color'),
        defaultProfileId: profileLocalId,
        defaultTemplateId: lauraTemplateId,
        automaticInferenceEnabled: true,
      ),
    ).called(1);

    // One blank task, in the first area; nothing of onboarding's own stands
    // between the areas and its page.
    verify(() => mocks.firstTasks.createFirstTask(categoryId: 'c1')).called(1);
    expect(find.text('Where should your AI work?'), findsNothing);
    expect(beamed, ['/tasks/task-1']);

    // Her guide is on that task's page, and it is onboarding's.
    final guide = shownGuide(tester);
    expect(guide?.taskId, 'task-1');
    final built = guide!.builder(tester.element(find.text('open')));
    expect(
      built,
      isA<OnboardingTaskGuide>().having((g) => g.taskId, 'taskId', 'task-1'),
    );

    // What the guide counts reaches the funnel, tagged with the provider.
    (built as OnboardingTaskGuide).onEvent!(OnboardingEventName.realAha);
    await tester.pump();

    // Connecting a provider drove the flow to completion: onCompleted fires
    // exactly once when the modal pops, so the caller can retire the welcome.
    expect(completedCount, 1);
    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.providerConnected), isTrue);
    expect(state.reached(OnboardingEventName.realAha), isTrue);
  });

  // Nothing would name the task, so she must not stand there promising it.
  testWidgets('a first task whose agent could not be assigned opens as a '
      'plain task, without the guide', (tester) async {
    await driveThroughAreas(tester, firstTaskHasAgent: false);

    expect(beamed, ['/tasks/task-1']);
    expect(shownGuide(tester), isNull);
  });

  testWidgets('a first task that cannot be written finishes onboarding with '
      'the key and the areas kept, no guide and nowhere to go', (tester) async {
    var completedCount = 0;
    await driveThroughAreas(
      tester,
      firstTaskFails: true,
      onCompleted: () => completedCount++,
    );

    expect(find.text('Where should your AI work?'), findsNothing);
    expect(beamed, isEmpty);
    expect(shownGuide(tester), isNull);
    expect(completedCount, 1);
    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.providerConnected), isTrue);
  });

  testWidgets('the category step reuses an existing category with the same '
      'name (case-insensitively) instead of tripping the unique constraint', (
    tester,
  ) async {
    // The user once had a "work" category, since archived and soft-deleted,
    // still bound to a stale profile. Its row keeps the UNIQUE name, so a
    // blind create would throw and Continue used to die silently. The reuse
    // must resurrect it (undelete + reactivate) and rebind the just-seeded
    // profile so the first task's recording can actually be worked on.
    final mocks = await driveThroughAreas(
      tester,
      existingCategories: [
        CategoryTestUtils.createTestCategory(
          id: 'existing-work',
          name: 'work',
          active: false,
          deletedAt: DateTime(2025),
          defaultProfileId: 'stale-profile',
        ),
      ],
    );

    // The flow still went on to the first task…
    expect(find.text('Where should your AI work?'), findsNothing);
    // …"Work" was reused, only the custom "Hobbies" area was created…
    verifyNever(
      () => mocks.catRepo.createCategory(
        name: 'Work',
        color: any(named: 'color'),
        defaultProfileId: any(named: 'defaultProfileId'),
        defaultTemplateId: any(named: 'defaultTemplateId'),
        automaticInferenceEnabled: any(named: 'automaticInferenceEnabled'),
      ),
    );
    verify(
      () => mocks.catRepo.createCategory(
        name: 'Hobbies',
        color: any(named: 'color'),
        defaultProfileId: profileLocalId,
        defaultTemplateId: lauraTemplateId,
        automaticInferenceEnabled: true,
      ),
    ).called(1);

    // …resurrected, reactivated, rebound to the seeded profile, and given
    // Laura as the default task-agent template (it had none of its own).
    final updated =
        verify(
              () => mocks.catRepo.updateCategory(captureAny()),
            ).captured.single
            as CategoryDefinition;
    expect(updated.id, 'existing-work');
    expect(updated.deletedAt, isNull);
    expect(updated.active, isTrue);
    expect(updated.defaultProfileId, profileLocalId);
    expect(updated.defaultTemplateId, lauraTemplateId);
    // A category that never decided gets automation on, like a fresh one.
    expect(updated.automaticInferenceEnabled, isTrue);

    // …and the reused category, chosen first, is where the first task is
    // made: in the user's real existing area.
    verify(
      () => mocks.firstTasks.createFirstTask(categoryId: 'existing-work'),
    ).called(1);
  });

  // Automation is opt-in per category, and onboarding turns it on for the
  // areas it creates. Reuse is the one case where the user may already have
  // answered — and an explicit "off" must survive, or onboarding becomes a
  // back door around the switch.
  testWidgets('reusing a category respects an explicit automation opt-out', (
    tester,
  ) async {
    final mocks = await driveThroughAreas(
      tester,
      existingCategories: [
        CategoryTestUtils.createTestCategory(
          id: 'existing-work',
          name: 'work',
          automaticInferenceEnabled: false,
        ),
      ],
    );

    final updated =
        verify(
              () => mocks.catRepo.updateCategory(captureAny()),
            ).captured.single
            as CategoryDefinition;
    expect(updated.id, 'existing-work');
    // Rebound to the seeded profile like any reused area…
    expect(updated.defaultProfileId, profileLocalId);
    // …but the user's "no" is left standing.
    expect(updated.automaticInferenceEnabled, isFalse);
  });

  // A recording in an opted-out area is never transcribed, so a task there
  // would never get its title and her guide would wait forever.
  testWidgets('the first task skips an area whose automation is switched '
      'off, for the next chosen one that can be guided', (tester) async {
    final mocks = await driveThroughAreas(
      tester,
      existingCategories: [
        CategoryTestUtils.createTestCategory(
          id: 'existing-work',
          name: 'work',
          automaticInferenceEnabled: false,
        ),
      ],
    );

    // "Work" was chosen first, yet the task is made in the created area.
    verify(() => mocks.firstTasks.createFirstTask(categoryId: 'c1')).called(1);
    verifyNever(
      () => mocks.firstTasks.createFirstTask(categoryId: 'existing-work'),
    );
    expect(beamed, ['/tasks/task-1']);
  });

  testWidgets('the first task skips an area whose agent may not act on its '
      'own', (tester) async {
    final mocks = await driveThroughAreas(
      tester,
      existingCategories: [
        CategoryTestUtils.createTestCategory(
          id: 'existing-work',
          name: 'work',
          automaticInferenceEnabled: true,
          automaticAgentWakesEnabled: false,
        ),
      ],
    );

    verify(() => mocks.firstTasks.createFirstTask(categoryId: 'c1')).called(1);
    verifyNever(
      () => mocks.firstTasks.createFirstTask(categoryId: 'existing-work'),
    );
  });

  testWidgets('with no chosen area that can be guided, onboarding ends on '
      'the areas: no task, no guide, the welcome still completed', (
    tester,
  ) async {
    var completed = 0;
    final mocks = await driveThroughAreas(
      tester,
      onCompleted: () => completed++,
      existingCategories: [
        for (final name in ['work', 'hobbies'])
          CategoryTestUtils.createTestCategory(
            id: 'existing-$name',
            name: name,
            automaticInferenceEnabled: false,
          ),
      ],
    );

    verifyNever(
      () => mocks.firstTasks.createFirstTask(
        categoryId: any(named: 'categoryId'),
      ),
    );
    expect(shownGuide(tester), isNull);
    expect(beamed, isEmpty);
    expect(find.text('Where should your AI work?'), findsNothing);
    expect(completed, 1);
  });

  testWidgets('reusing a category preserves a user-chosen default agent '
      'template instead of overwriting it with Laura', (tester) async {
    final mocks = await driveThroughAreas(
      tester,
      existingCategories: [
        CategoryTestUtils.createTestCategory(
          id: 'existing-work',
          name: 'work',
          defaultTemplateId: 'template-tom-001',
        ),
      ],
    );

    final updated =
        verify(
              () => mocks.catRepo.updateCategory(captureAny()),
            ).captured.single
            as CategoryDefinition;
    expect(updated.id, 'existing-work');
    // The profile is rebound (structuring must run), but the user's own
    // template choice survives the reuse.
    expect(updated.defaultProfileId, profileLocalId);
    expect(updated.defaultTemplateId, 'template-tom-001');
  });

  testWidgets('while the areas are being written the close button is off, '
      'and the flow goes on to the first task once they are', (tester) async {
    final gate = Completer<List<CategoryDefinition>>();
    await driveThroughAreas(tester, categoriesGate: gate);

    // Continue is in flight: still on the areas, and no way to close the
    // flow from under the write.
    expect(find.text('Where should your AI work?'), findsOneWidget);
    // The button keeps its place in the bar, disabled.
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, LottiIcons.close))
          .onPressed,
      isNull,
    );

    gate.complete(const []);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Where should your AI work?'), findsNothing);
  });

  testWidgets('a tap outside the panel closes the flow on the welcome only: '
      'past it, one stray click throws nothing away', (tester) async {
    var dismissed = false;
    await openWelcome(
      tester,
      child: host(onDismiss: () => dismissed = true),
      mediaQuery: const MediaQueryData(
        size: Size(1000, 1400),
        disableAnimations: true,
      ),
    );
    await toConnect(tester);

    final left = tester
        .getTopLeft(find.byKey(const ValueKey('onboarding-connect')))
        .dx;
    await tester.tapAt(Offset(left - 20, 700));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding-connect')), findsOneWidget);
    expect(dismissed, isFalse);

    // Back on the welcome, it closes again.
    await tester.tap(find.byIcon(LottiIcons.back));
    await tester.pumpAndSettle();
    await tester.tapAt(Offset(left - 20, 700));
    await tester.pumpAndSettle();
    expect(dismissed, isTrue);
  });

  testWidgets('in a short landscape window the panel scrolls as a whole and '
      'its main button can be reached and pressed', (tester) async {
    await openWelcome(
      tester,
      mediaQuery: const MediaQueryData(
        size: Size(667, 375),
        disableAnimations: true,
      ),
    );
    expect(find.text("Hi, I'm Lotti."), findsOneWidget);

    // The button starts below the window's edge: the panel is taller than
    // the window, so the whole panel has to scroll to bring it into reach.
    final button = find.text('Get started with one key');
    expect(tester.getRect(button).top, greaterThan(375));
    final panelTop = tester
        .getTopLeft(find.byKey(const ValueKey('onboarding-welcome')))
        .dy;
    // A user drags the panel up, as they would.
    await tester.drag(
      find.byKey(const ValueKey('onboarding-welcome')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('onboarding-welcome'))).dy,
      lessThan(panelTop),
    );
    await tester.pumpAndSettle();
    final rect = tester.getRect(button);
    expect(rect.bottom, lessThanOrEqualTo(375));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding-connect')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the close button on the areas ends the flow as completed, '
      'the key kept and no first task made', (tester) async {
    var completed = 0;
    final resolver = MockProfileResolver();
    when(
      () => resolver.resolveByProfileId(any()),
    ).thenAnswer((_) async => null);
    await connectOllama(
      tester,
      resolver: resolver,
      onCompleted: () => completed++,
    );
    expect(find.text('Where should your AI work?'), findsOneWidget);

    await tester.tap(find.byIcon(LottiIcons.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Where should your AI work?'), findsNothing);
    expect(completed, 1);
    expect(beamed, isEmpty);
    expect(shownGuide(tester), isNull);
  });

  testWidgets('on the areas, where the arrow is disabled, system back does '
      'nothing rather than end onboarding', (tester) async {
    var completed = 0;
    final gate = Completer<List<CategoryDefinition>>();
    await driveThroughAreas(
      tester,
      categoriesGate: gate,
      onCompleted: () => completed++,
    );
    // Hold the step on the areas by not letting Continue finish yet.
    expect(find.text('Where should your AI work?'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Where should your AI work?'), findsOneWidget);
    expect(completed, 0);

    gate.complete(const []);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('a category write failure surfaces an error toast and keeps '
      'the category step usable', (tester) async {
    final mocks = await driveThroughAreas(tester, failCategoryWrites: true);

    // Continue failed: no first task was made, the category step is still
    // up for a retry, and the failure surfaced as an error toast instead of
    // dying silently under the button.
    verifyNever(
      () => mocks.firstTasks.createFirstTask(
        categoryId: any(named: 'categoryId'),
      ),
    );
    expect(find.text('Where should your AI work?'), findsOneWidget);
    expect(find.byType(DesignSystemToast), findsOneWidget);
    expect(
      tester.widget<DesignSystemToast>(find.byType(DesignSystemToast)).tone,
      DesignSystemToastTone.error,
    );

    // Let the toast's display timer expire so the test tears down cleanly.
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('falls back to the getIt-registered metrics repo', (
    tester,
  ) async {
    // No `metrics:` argument → show() resolves the repo from getIt.
    getIt.registerSingleton<OnboardingMetricsRepository>(repo);
    addTearDown(() => getIt.unregister<OnboardingMetricsRepository>());

    await tester.pumpWidget(
      makeTestableWidget(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () =>
                OnboardingWelcomeModal.show(context, onDismiss: () {}),
            child: const Text('open'),
          ),
        ),
        mediaQueryData: mq,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text("Hi, I'm Lotti."), findsOneWidget);
    final state = await repo.funnelState();
    expect(state.reached(OnboardingEventName.welcomeShown), isTrue);
  });

  testWidgets('renders the desktop (centred) layout on a wide viewport', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      makeTestableWidget(
        host(),
        mediaQueryData: const MediaQueryData(
          size: Size(1000, 800),
          disableAnimations: true,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // The wide branch of the scaffold renders the centred panel.
    expect(find.text("Hi, I'm Lotti."), findsOneWidget);

    // Tapping a non-interactive area of the panel is swallowed (the panel's
    // opaque no-op tap), so the flow stays open — not dismissed.
    await tester.tap(find.text("Hi, I'm Lotti."));
    await tester.pumpAndSettle();
    expect(find.text("Hi, I'm Lotti."), findsOneWidget);
  });

  test(
    'openOnboardingCreatedTask deep-links through the canonical task route',
    () {
      // The deep link (rather than a bare detail-stack push) also switches to
      // the Tasks destination, so the task is visible even when onboarding was
      // launched from another tab (e.g. Settings → Maintenance).
      openOnboardingCreatedTask('task-9');

      expect(beamed, ['/tasks/task-9']);
    },
  );

  testWidgets('she is the welcome hero with her greeting as her line, '
      'recommends the one key on connect, and greets only once', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      makeTestableWidget(
        host(),
        mediaQueryData: mq,
        overrides: [
          // Her own flag off: onboarding has her regardless.
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(false),
          ),
          ttsPlaybackControllerProvider.overrideWith(
            () => TtsPlaybackController(logger: MockDomainLogger()),
          ),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) => Completer<MouthTrack>().future,
          ),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    // Her ticker never settles: pump frames rather than settle.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    OnboardingCompanion her() =>
        tester.widget<OnboardingCompanion>(find.byType(OnboardingCompanion));
    expect(her().beat, OnboardingCompanionBeat.welcome);
    expect(
      her().line,
      "Hi, I'm Lotti. Tell me what's on your mind and I'll turn it into a "
      'plan. All I need is one key.',
    );

    Future<void> frames() async {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    await tester.tap(find.text('Get started with one key'));
    await frames();
    // On the one-key step she recommends Mistral, standing as on every step.
    expect(her().beat, OnboardingCompanionBeat.recommend);
    expect(
      her().line,
      "I'd go with Mistral: with its one key I can think, transcribe what you "
      'say and read aloud to you.',
    );
    expect(her().framing, CompanionFraming.full);

    // Back on the welcome she waves again, but says the promise only once.
    await tester.tap(find.byIcon(LottiIcons.back));
    await frames();
    expect(her().beat, OnboardingCompanionBeat.welcome);
    expect(her().line, isNull);
  });

  // Regression: the launch opened a second welcome under the one opened from
  // Settings, so finishing the first led back to a welcome.
  testWidgets('opened twice, there is one welcome, and none under it', (
    tester,
  ) async {
    await openWelcome(tester);
    unawaited(
      OnboardingWelcomeModal.show(
        tester.element(find.text('open')),
        metrics: repo,
        onDismiss: () => fail('it never opened'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingCompanion), findsOneWidget);
    expect(
      (await db.select(db.onboardingEvents).get()).where(
        (event) => event.eventName == OnboardingEventName.welcomeShown.name,
      ),
      hasLength(1),
    );

    await tapVisible(tester, find.byIcon(LottiIcons.close));
    expect(find.byType(OnboardingCompanion), findsNothing);

    // Closed, it can be opened again.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingCompanion), findsOneWidget);
  });

  group('with an account on offer', () {
    late FakeAccountService service;
    late FakeAccountKeystore keystore;

    setUp(() {
      service = FakeAccountService();
      keystore = FakeAccountKeystore();
    });

    Future<void> open(
      WidgetTester tester, {
      Widget? child,
      MediaQueryData mediaQuery = mq,
    }) => openWelcome(
      tester,
      child: child,
      mediaQuery: mediaQuery,
      overrides: accountOverrides(service: service, keystore: keystore),
    );

    Future<void> signIn(WidgetTester tester) async {
      await tapVisible(tester, find.text('Continue with email'));
      await tester.enterText(find.byType(TextField), testAccount.email);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Send code'));
      await tester.enterText(find.byType(TextField), '12345678');
      await tester.pumpAndSettle();
      expect(find.text("You're signed in"), findsOneWidget);
    }

    testWidgets('signing in from the welcome goes on to the one key', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Get started with one key'), findsNothing);
      await signIn(tester);
      expect(keystore.value, contains(testSession.token));

      await tapVisible(tester, find.text('Use my own key'));
      expect(find.text('One key is all it takes'), findsOneWidget);
      final state = await repo.funnelState();
      expect(state.reached(OnboardingEventName.providerModalShown), isTrue);

      // Back from it there is nothing left to sign in to.
      await tapVisible(tester, find.byIcon(LottiIcons.back));
      expect(find.text('Continue with email'), findsNothing);
      expect(find.text("You're signed in"), findsOneWidget);
    });

    testWidgets('an account with AI goes straight on to the areas, as a '
        'connected provider', (tester) async {
      service.offerAi();
      final aiConfigs = MockAiConfigRepository();
      when(aiConfigs.getDefaultProfileId).thenAnswer((_) async => 'mine');
      await openWelcome(
        tester,
        overrides: accountOverrides(
          service: service,
          keystore: keystore,
          aiConfigs: aiConfigs,
        ),
      );
      await signIn(tester);
      await tapVisible(tester, find.text('Continue'));

      expect(
        find.text(AppLocalizationsEn().onboardingCategoryTitle),
        findsOneWidget,
      );
      expect(find.text('One key is all it takes'), findsNothing);

      await tapVisible(tester, find.byIcon(LottiIcons.close));
      final state = await repo.funnelState();
      expect(state.reached(OnboardingEventName.providerConnected), isTrue);
      expect(state.reached(OnboardingEventName.welcomeSkipped), isFalse);
      expect(state.reached(OnboardingEventName.providerModalShown), isFalse);
    });

    testWidgets('two asked for while the keystore is still read open '
        'one', (tester) async {
      final answer = Completer<String?>();
      when(
        () => keystore.storage.read(key: accountSessionKey),
      ).thenAnswer((_) => answer.future);
      await open(tester);
      await tester.tap(find.text('open'));
      await tester.pump();
      answer.complete(null);
      await tester.pumpAndSettle();

      await tapVisible(tester, find.byIcon(LottiIcons.close));
      expect(find.byType(OnboardingCompanion), findsNothing);
    });

    testWidgets('leaving once signed in keeps the account', (tester) async {
      var dismissed = 0;
      await open(tester, child: host(onDismiss: () => dismissed++));
      await signIn(tester);
      await tapVisible(tester, find.text('Look around first'));

      expect(find.byType(OnboardingCompanion), findsNothing);
      expect(dismissed, 1);
      expect(keystore.value, contains(testSession.token));
    });

    testWidgets('the own key is still one tap away', (tester) async {
      await open(tester);
      await tapVisible(tester, find.text('Use my own key'));
      expect(find.text('One key is all it takes'), findsOneWidget);
      expect(service.requests, isEmpty);
    });

    testWidgets('back from the address is the welcome, and a tap outside no '
        'longer closes on the way', (tester) async {
      // A window with room around the panel to tap in.
      tester.view
        ..physicalSize = const Size(1000, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(
        tester,
        mediaQuery: const MediaQueryData(
          size: Size(1000, 1400),
          disableAnimations: true,
        ),
      );
      await tapVisible(tester, find.text('Continue with email'));
      expect(find.text("What's your email?"), findsOneWidget);

      final left = tester
          .getTopLeft(find.byKey(const ValueKey('onboarding-account')))
          .dx;
      expect(left, greaterThan(30));
      await tester.tapAt(Offset(left - 20, 700));
      await tester.pumpAndSettle();
      expect(find.text("What's your email?"), findsOneWidget);

      await tapVisible(tester, find.byIcon(LottiIcons.back));
      expect(find.text('Continue with email'), findsOneWidget);
    });

    testWidgets('on a phone a typed code signs in with the button under the '
        'keyboard', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1
        ..viewInsets = const FakeViewPadding(bottom: 336);
      addTearDown(tester.view.reset);
      await open(
        tester,
        mediaQuery: const MediaQueryData(
          size: Size(390, 844),
          viewInsets: EdgeInsets.only(bottom: 336),
          disableAnimations: true,
        ),
      );
      await tapVisible(tester, find.text('Continue with email'));
      await tester.enterText(find.byType(TextField), testAccount.email);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '12345678');
      await tester.pumpAndSettle();
      expect(find.text("You're signed in"), findsOneWidget);
    });

    testWidgets('the welcome waits for the keystore, so the offer never '
        'changes under a finger', (tester) async {
      keystore = FakeAccountKeystore.signedIn();
      final answer = Completer<String?>();
      when(
        () => keystore.storage.read(key: accountSessionKey),
      ).thenAnswer((_) => answer.future);
      await open(tester);
      expect(find.byType(OnboardingCompanion), findsNothing);

      answer.complete(keystore.value);
      await tester.pumpAndSettle();
      expect(find.text('Continue with email'), findsNothing);
      expect(find.text("You're signed in"), findsOneWidget);
    });

    testWidgets('a keystore that never answers does not hold it up for long', (
      tester,
    ) async {
      when(
        () => keystore.storage.read(key: accountSessionKey),
      ).thenAnswer((_) => Completer<String?>().future);
      await open(tester);
      expect(find.byType(OnboardingCompanion), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Continue with email'), findsOneWidget);
    });

    testWidgets('a screen that is gone by then gets no welcome', (
      tester,
    ) async {
      final answer = Completer<String?>();
      when(
        () => keystore.storage.read(key: accountSessionKey),
      ).thenAnswer((_) => answer.future);
      await open(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      answer.complete(null);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      final state = await repo.funnelState();
      expect(state.reached(OnboardingEventName.welcomeShown), isFalse);
    });

    // Regression: they were asked for a key the account makes needless.
    testWidgets('someone signed in goes on with the AI they have', (
      tester,
    ) async {
      keystore = FakeAccountKeystore.signedIn();
      service.offerAi();
      await open(tester);
      expect(find.text('Get started with one key'), findsNothing);
      await tapVisible(tester, find.text('Continue'));
      expect(
        find.text(AppLocalizationsEn().onboardingCategoryTitle),
        findsOneWidget,
      );
    });

    testWidgets('someone signed in without AI is led to the key', (
      tester,
    ) async {
      keystore = FakeAccountKeystore.signedIn();
      await open(tester);
      expect(find.text('Continue with email'), findsNothing);
      await tapVisible(tester, find.text('Use my own key'));
      expect(find.text('One key is all it takes'), findsOneWidget);
    });
  });
}
