/// Deterministic manual screenshots for the production AI settings surfaces.
///
/// The fixture uses the shared Intergalactic Penguin Logistics demo world so
/// provider, model, profile, picker, and usage views describe the same Project
/// Waddle workspace as Tasks, Daily OS, categories, and dashboards.
///
/// Desktop captures render the production desktop settings tree/detail shell.
/// Mobile captures render the production full-screen pages. Generated PNGs
/// are staging inputs for the R2 manual catalog and are never committed to this repo.
///
/// Opt in with:
/// `LOTTI_SCREENSHOT_DIR=/tmp/lotti_ai_manual fvm flutter test \
///   test/features/ai/ui/settings/ai_settings_manual_screenshots_test.dart`
library;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_validators/localization/l10n.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/agents/state/ritual_review_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/paired_sync_nodes_provider.dart';
import 'package:lotti/features/ai/ui/inference_profile_detail_page.dart';
import 'package:lotti/features/ai/ui/inference_profile_page.dart';
import 'package:lotti/features/ai/ui/settings/ai_settings_filter_state.dart';
import 'package:lotti/features/ai/ui/settings/ai_settings_page.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/inference_model_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_detail_page.dart';
import 'package:lotti/features/ai/ui/widgets/profile_pinning_selector.dart';
import 'package:lotti/features/ai_consumption/logic/consumption_formatting.dart';
import 'package:lotti/features/ai_consumption/model/consumption_aggregation_models.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/impact_analysis_page.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/settings/routing/settings_routes.dart';
import 'package:lotti/features/settings/state/settings_tree_controller.dart';
import 'package:lotti/features/settings/ui/pages/settings_desktop_page.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/manual_demo_world.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/target_platform.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../daily_os_next/screenshot_harness.dart';

const String _subdir = 'ai_settings';
String _t(String en, String de) => manualScreenshotText(en: en, de: de);
AppLocalizations _messages(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

enum _AiSurface {
  providers,
  models,
  profiles,
  usage,
  providerDetail,
  modelEditor,
  profileEditor,
  skills,
  skillEditor,
  legacyProfiles,
}

/// The penguin world's writing skills: its meeting summary rewritten for the
/// colony's huddles, writing with Waddle Command, and a skill of its own.
final List<AiConfig> _manualSkills = [
  findDocumentSkillDefault(documentSkillMeetingSummaryId)!.copyWith(
    id: documentSkillCustomizationId(documentSkillMeetingSummaryId),
    name: _t('Huddle recap', 'Huddle-Rückblick'),
    description: _t(
      'After a colony huddle: who keeps the eggs warm, and the fish count.',
      'Nach einem Kolonie-Huddle: wer die Eier wärmt, und die Fischzählung.',
    ),
    preferredModelId: manualWaddleCommandModelId,
    isPreconfigured: false,
  ),
  findDocumentSkillDefault(documentSkillGeneralId)!.copyWith(
    id: 'document-skill-fish-supply-memo',
    name: _t('Fish supply memo', 'Fischvorrat-Memo'),
    description: _t(
      'A short memo to the supply penguins about stock and routes.',
      'Ein kurzes Memo an die Vorratspinguine zu Bestand und Routen.',
    ),
    systemInstructions: _t(
      'Write a memo for the supply penguins. Lead with what changes on the '
          'ice this week, then the stock per fishing hole.',
      'Schreib ein Memo für die Vorratspinguine. Beginne damit, was sich '
          'diese Woche auf dem Eis ändert, dann der Bestand je Fischloch.',
    ),
    isPreconfigured: false,
  ),
];

final CategoryDefinition _missionControlCategory = CategoryDefinition(
  id: 'manual-mission-control',
  name: _t('Mission Control', 'Missionskontrolle'),
  color: '#4F9DDE',
  createdAt: manualDemoNow.subtract(const Duration(days: 120)),
  updatedAt: manualDemoNow,
  vectorClock: null,
  private: true,
  active: true,
  favorite: true,
);

final List<ConsumptionMetricRow> _usageRows = [
  _usageRow(
    day: 8,
    categoryId: manualDemoCategoryId,
    modelId: manualWaddleCommandModelId,
    providerModelId: 'meta-llama/llama-3.3-70b-instruct',
    credits: 0.42,
    energyKwh: 0.018,
    carbonGCo2: 3.4,
    totalTokens: 18400,
    dataCenter: 'FI-HEL1',
    renewablePercent: 100,
  ),
  _usageRow(
    day: 11,
    categoryId: 'manual-mission-control',
    modelId: manualEmperorReasoningModelId,
    providerModelId: 'anthropic/claude-sonnet-4.5',
    credits: 0.61,
    energyKwh: 0.026,
    carbonGCo2: 4.8,
    totalTokens: 9200,
    dataCenter: 'SE-STO1',
    renewablePercent: 92,
  ),
  _usageRow(
    day: 16,
    categoryId: manualDemoCategoryId,
    modelId: manualPenguinBriefingsModelId,
    providerModelId: 'voxtral-mini-latest',
    credits: 0.17,
    energyKwh: 0.009,
    carbonGCo2: 1.8,
    totalTokens: 6400,
    dataCenter: 'Habitat Audio Bay',
    renewablePercent: 100,
  ),
  // Prior-month baseline so the KPI row can render meaningful deltas.
  ConsumptionMetricRow(
    createdAt: DateTime(2026, 6, 14, 10),
    categoryId: manualDemoCategoryId,
    modelId: manualWaddleCommandModelId,
    providerModelId: 'meta-llama/llama-3.3-70b-instruct',
    metrics: const ConsumptionMetrics(
      callCount: 1,
      totalTokens: 14000,
      credits: 0.74,
      energyKwh: 0.03,
      carbonGCo2: 6.1,
    ),
    dataCenter: 'FI-HEL1',
    renewablePercent: 100,
  ),
];

ConsumptionMetricRow _usageRow({
  required int day,
  required String categoryId,
  required String modelId,
  required String providerModelId,
  required double credits,
  required double energyKwh,
  required double carbonGCo2,
  required int totalTokens,
  required String dataCenter,
  required double renewablePercent,
}) {
  return ConsumptionMetricRow(
    createdAt: DateTime(2026, 7, day, 10),
    categoryId: categoryId,
    modelId: modelId,
    providerModelId: providerModelId,
    metrics: ConsumptionMetrics(
      callCount: 1,
      totalTokens: totalTokens,
      credits: credits,
      energyKwh: energyKwh,
      carbonGCo2: carbonGCo2,
    ),
    dataCenter: dataCenter,
    renewablePercent: renewablePercent,
  );
}

Widget _app({
  required Widget home,
  required Brightness brightness,
  required ScreenshotDevice device,
  required List<Override> overrides,
}) {
  return RepaintBoundary(
    key: screenshotBoundaryKey,
    child: ProviderScope(
      overrides: withServiceOverrides(overrides),
      child: MediaQuery(
        data: MediaQueryData(size: device.size),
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
          home: AppCommandHost(
            handlers: const <AppCommandId, AppCommandHandler>{},
            platform: device.isPhone
                ? TargetPlatform.android
                : TargetPlatform.linux,
            child: home,
          ),
        ),
      ),
    ),
  );
}

Widget _mobilePage(_AiSurface surface) => switch (surface) {
  _AiSurface.providers => const AiSettingsPage(
    initialTab: AiSettingsTab.providers,
  ),
  _AiSurface.models => const AiSettingsPage(initialTab: AiSettingsTab.models),
  _AiSurface.profiles => const AiSettingsPage(
    initialTab: AiSettingsTab.profiles,
  ),
  _AiSurface.usage => const ImpactAnalysisPage(),
  _AiSurface.providerDetail => const AiProviderDetailPage(
    providerId: manualMissionControlProviderId,
  ),
  _AiSurface.modelEditor => const InferenceModelEditPage(
    configId: manualWaddleCommandModelId,
  ),
  _AiSurface.profileEditor => const InferenceProfileDetailPage(
    profileId: manualProjectWaddleProfileId,
  ),
  _AiSurface.skills => const AiSettingsPage(initialTab: AiSettingsTab.skills),
  _AiSurface.skillEditor => const DocumentSkillEditPage(
    skillId: documentSkillMeetingSummaryId,
  ),
  _AiSurface.legacyProfiles => const InferenceProfilePage(),
};

Future<void> _selectDesktopSurface(
  WidgetTester tester, {
  required _AiSurface surface,
  required ValueNotifier<DesktopSettingsRoute?> route,
}) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(SettingsDesktopPage)),
    listen: false,
  );
  final tree = container.read(settingsTreePathProvider.notifier)
    ..syncFromPath(beamUrlToPath('/settings/ai'));

  switch (surface) {
    case _AiSurface.providers:
      tree.onNodeTap('ai/providers', depth: 1, hasChildren: false);
    case _AiSurface.models:
      tree.onNodeTap('ai/models', depth: 1, hasChildren: false);
    case _AiSurface.profiles:
      tree.onNodeTap('ai/profiles', depth: 1, hasChildren: false);
    case _AiSurface.usage:
      tree.onNodeTap('ai/usage', depth: 1, hasChildren: false);
    case _AiSurface.providerDetail:
      route.value = (
        path: '/settings/ai/provider/$manualMissionControlProviderId',
        pathParameters: const {
          'providerId': manualMissionControlProviderId,
        },
        queryParameters: const <String, String>{},
      );
    case _AiSurface.modelEditor:
      route.value = (
        path: '/settings/ai/model/$manualWaddleCommandModelId',
        pathParameters: const {'modelId': manualWaddleCommandModelId},
        queryParameters: const <String, String>{},
      );
    case _AiSurface.profileEditor:
      route.value = (
        path: '/settings/ai/profile/$manualProjectWaddleProfileId',
        pathParameters: const {'profileId': manualProjectWaddleProfileId},
        queryParameters: const <String, String>{},
      );
    case _AiSurface.skills:
      tree.onNodeTap('ai/skills', depth: 1, hasChildren: false);
    case _AiSurface.skillEditor:
      route.value = (
        path: '/settings/ai/skill/$documentSkillMeetingSummaryId',
        pathParameters: const {'skillId': documentSkillMeetingSummaryId},
        queryParameters: const <String, String>{},
      );
    case _AiSurface.legacyProfiles:
      throw StateError(
        'Legacy profiles do not use the desktop settings panel.',
      );
  }
  await settleFrames(tester, 8);
}

Future<void> _withDevicePlatform(
  ScreenshotDevice device,
  Future<void> Function() body,
) => withTargetPlatform(
  device.isPhone ? TargetPlatform.android : TargetPlatform.linux,
  body,
);

/// The settings header (search, wake concurrency, default wake cadence) can
/// push a tab's later rows beyond the lazy list's built range on a phone.
/// Scrolls [target] into reach to prove it renders, then returns to the top,
/// where the capture is taken.
Future<void> _expectReachableThenTop(WidgetTester tester, Finder target) async {
  final scrollable = find
      .descendant(
        of: find.byType(AiSettingsPage),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(target, 200, scrollable: scrollable);
  await settleFrames(tester, 4);
  expect(target.hitTestable(), findsOneWidget);
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await settleFrames(tester, 4);
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'AI settings manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  setUpAll(() async {
    registerAllFallbackValues();
    await loadScreenshotFonts();
  });

  late MockAiConfigRepository aiRepository;
  late MockConsumptionRepository consumptionRepository;
  late MockNavService navService;
  late TestGetItMocks mocks;
  late ValueNotifier<DesktopSettingsRoute?> desktopRoute;
  late bool desktopMode;

  setUp(() async {
    aiRepository = MockAiConfigRepository();
    consumptionRepository = MockConsumptionRepository();
    navService = MockNavService();
    desktopRoute = ValueNotifier<DesktopSettingsRoute?>(null);
    desktopMode = false;

    when(() => navService.desktopSelectedSettingsRoute).thenReturn(
      desktopRoute,
    );
    when(() => navService.isDesktopMode).thenAnswer((_) => desktopMode);
    when(() => navService.beamToNamed(any())).thenReturn(null);

    mocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<NavService>(navService);
      },
    );

    when(() => mocks.journalDb.watchConfigFlag(any())).thenAnswer(
      (_) => Stream.value(false),
    );
    when(() => mocks.settingsDb.itemByKey(any())).thenAnswer(
      (_) async => '2',
    );

    when(
      () => aiRepository.watchConfigsByType(
        AiConfigType.inferenceProvider,
      ),
    ).thenAnswer((_) => Stream.value(manualDemoAiProviders));
    when(
      () => aiRepository.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value(manualDemoAiModels));
    when(
      () => aiRepository.watchConfigsByType(AiConfigType.inferenceProfile),
    ).thenAnswer((_) => Stream.value(manualDemoAiProfiles));
    when(
      () => aiRepository.watchConfigsByType(AiConfigType.skill),
    ).thenAnswer((_) => Stream.value(_manualSkills));
    when(aiRepository.watchProfiles).thenAnswer(
      (_) => Stream.value(manualDemoAiProfiles),
    );
    when(
      () => aiRepository.getConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) async => manualDemoAiProviders);
    when(
      () => aiRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => manualDemoAiModels);
    when(
      () => aiRepository.getConfigsByType(AiConfigType.inferenceProfile),
    ).thenAnswer((_) async => manualDemoAiProfiles);
    when(() => aiRepository.getConfigById(any())).thenAnswer((
      invocation,
    ) async {
      final id = invocation.positionalArguments.single as String;
      return <AiConfig>[
        ...manualDemoAiProviders,
        ...manualDemoAiModels,
        ...manualDemoAiProfiles,
      ].where((config) => config.id == id).firstOrNull;
    });
    when(() => aiRepository.saveConfig(any())).thenAnswer((_) async {});

    when(
      () => consumptionRepository.metricRowsInRange(
        start: any(named: 'start'),
        end: any(named: 'end'),
      ),
    ).thenAnswer((_) async => _usageRows);
    when(
      () => consumptionRepository.newestEventsInRange(
        start: any(named: 'start'),
        end: any(named: 'end'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => []);
  });

  tearDown(() async {
    desktopRoute.dispose();
    await tearDownTestGetIt();
  });

  List<Override> overrides(ManualDemoWorld world) => withServiceOverrides([
    journalDbProvider.overrideWithValue(mocks.journalDb),
    aiConfigRepositoryProvider.overrideWithValue(aiRepository),
    templatesPendingReviewProvider.overrideWith((ref) async => <String>{}),
    pairedSyncNodesProvider.overrideWith((ref) => const Stream.empty()),
    localVectorClockHostIdProvider.overrideWith((ref) async => null),
    consumptionRepositoryProvider.overrideWithValue(consumptionRepository),
    consumptionRefetchThrottleProvider.overrideWithValue(null),
    maybeUpdateNotificationsProvider.overrideWith((ref) => null),
    categoriesStreamProvider.overrideWith(
      (ref) => Stream.value([world.category, _missionControlCategory]),
    ),
    firstDayOfWeekIndexProvider.overrideWith(
      (ref) => DateTime.monday % 7,
    ),
  ]);

  Future<void> pumpSurface(
    WidgetTester tester, {
    required _AiSurface surface,
    required ScreenshotDevice device,
    required Brightness brightness,
    required ManualDemoWorld world,
  }) async {
    desktopMode = !device.isPhone;
    applyScreenshotDevice(tester, device);
    final directLegacy = surface == _AiSurface.legacyProfiles;
    await tester.pumpWidget(
      _app(
        home: device.isPhone || directLegacy
            ? _mobilePage(surface)
            : SettingsDesktopPage(beamToReplacementNamed: (_, _) {}),
        brightness: brightness,
        device: device,
        overrides: withServiceOverrides(overrides(world)),
      ),
    );
    await settleFrames(tester, 8);
    if (!device.isPhone && !directLegacy) {
      await _selectDesktopSurface(
        tester,
        surface: surface,
        route: desktopRoute,
      );
    }
  }

  for (final device in [proMaxDevice, desktopDevice]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = brightness.name;

      testWidgets('$viewport AI providers — $theme', (tester) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.providers,
            device: device,
            brightness: brightness,
            world: world,
          );
          expect(
            find.text(_t('Mission Control Router', 'Missionskontroll-Router')),
            findsOneWidget,
          );
          expect(
            find.text(_t('Habitat Local Lab', 'Lokales Habitat-Labor')),
            findsOneWidget,
          );
          // Longer translations (French) push this row below a phone's fold.
          await _expectReachableThenTop(
            tester,
            find.text(_t('Orbital Vision', 'Orbitaler Blick')),
          );
          await _expectReachableThenTop(
            tester,
            find.text(_t('Penguin Audio Bay', 'Pinguin-Audiobucht')),
          );
          await captureScreenshot(
            tester,
            'ai_providers_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI models — $theme', (tester) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.models,
            device: device,
            brightness: brightness,
            world: world,
          );
          expect(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
            findsOneWidget,
          );
          expect(
            find.text(_t('Sardine Logistics 14B', 'Sardinenlogistik 14B')),
            findsOneWidget,
          );
          final coverArtist = find.text(
            _t('Project Waddle Cover Artist', 'Project-Waddle-Titelkünstler'),
          );
          await _expectReachableThenTop(tester, coverArtist);
          expect(
            find
                .text(_t('Waddle Command 70B', 'Watschelkommando 70B'))
                .hitTestable(),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'ai_models_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI profiles — $theme', (tester) async {
        await _withDevicePlatform(device, () async {
          // An independently selected Chat route on the shared penguin fixture.
          final profiles = [
            for (final profile in manualDemoAiProfiles)
              if (profile.id == manualProjectWaddleProfileId)
                profile.copyWith(chatModelId: manualSardineLogisticsModelId)
              else
                profile,
          ];
          when(aiRepository.watchProfiles).thenAnswer(
            (_) => Stream.value(profiles),
          );
          when(
            () =>
                aiRepository.watchConfigsByType(AiConfigType.inferenceProfile),
          ).thenAnswer((_) => Stream.value(profiles));
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.profiles,
            device: device,
            brightness: brightness,
            world: world,
          );
          expect(
            find.text(
              _t('Project Waddle Command', 'Project-Waddle-Kommando'),
            ),
            findsOneWidget,
          );
          expect(
            find.text(_t('Habitat Local-First', 'Habitat zuerst lokal')),
            findsOneWidget,
          );
          await _expectReachableThenTop(
            tester,
            find.text(_t('Fish Diplomacy', 'Fischdiplomatie')),
          );
          await captureScreenshot(
            tester,
            'ai_profiles_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI writing skills — $theme', (tester) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.skills,
            device: device,
            brightness: brightness,
            world: world,
          );
          final messages = _messages(tester);
          expect(
            find.text(messages.documentSkillDefaultCodingName),
            findsOneWidget,
          );
          // The customized meeting summary sits below the fold on a phone.
          await _expectReachableThenTop(
            tester,
            find.text(_t('Huddle recap', 'Huddle-Rückblick')),
          );
          await captureScreenshot(
            tester,
            'ai_skills_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI writing skill editor — $theme', (
        tester,
      ) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.skillEditor,
            device: device,
            brightness: brightness,
            world: world,
          );
          final messages = _messages(tester);
          expect(find.text(messages.documentSkillEditTitle), findsOneWidget);
          expect(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'ai_skill_editor_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI provider detail and editor — $theme', (
        tester,
      ) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.providerDetail,
            device: device,
            brightness: brightness,
            world: world,
          );
          final messages = _messages(tester);
          expect(
            find.text(_t('Mission Control Router', 'Missionskontroll-Router')),
            findsWidgets,
          );
          expect(
            find.text(messages.aiProviderDetailConnectionTitle),
            findsOneWidget,
          );
          expect(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
            findsAtLeastNWidgets(1),
          );
          expect(
            find.text(_t('Emperor Reasoning XL', 'Kaiserpinguin-Denken XL')),
            findsAtLeastNWidgets(1),
          );
          await captureScreenshot(
            tester,
            'ai_provider_detail_${viewport}_$theme',
            subdir: _subdir,
          );

          if (device.isPhone) {
            await tester.pumpWidget(
              _app(
                home: const InferenceProviderEditPage(
                  configId: manualMissionControlProviderId,
                ),
                brightness: brightness,
                device: device,
                overrides: withServiceOverrides(overrides(world)),
              ),
            );
          } else {
            await tester.tap(
              find.text(messages.aiProviderDetailEditButton).first,
            );
          }
          await settleFrames(tester, 8);
          expect(
            find.text(_t('Mission Control Router', 'Missionskontroll-Router')),
            findsWidgets,
          );
          expect(
            find.text(messages.apiKeyProviderTypeLabel),
            findsOneWidget,
          );
          expect(find.text(messages.apiKeyInputLabel), findsOneWidget);
          await captureScreenshot(
            tester,
            'ai_provider_editor_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI model editor — $theme', (tester) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.modelEditor,
            device: device,
            brightness: brightness,
            world: world,
          );
          final messages = _messages(tester);
          expect(
            find.text(messages.modelEditPageTitle),
            findsOneWidget,
          );
          expect(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
            findsWidgets,
          );
          expect(
            find.text(_t('Mission Control Router', 'Missionskontroll-Router')),
            findsWidgets,
          );
          expect(
            find.text(messages.modelEditSectionCapabilities),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'ai_model_editor_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI profile editor and model picker — $theme', (
        tester,
      ) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.profileEditor,
            device: device,
            brightness: brightness,
            world: world,
          );
          final messages = _messages(tester);
          expect(
            find.text(messages.inferenceProfileEditTitle),
            findsOneWidget,
          );
          expect(
            find.text(
              _t('Project Waddle Command', 'Project-Waddle-Kommando'),
            ),
            findsOneWidget,
          );
          expect(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'ai_profile_editor_${viewport}_$theme',
            subdir: _subdir,
          );

          final thinkingField = find.text(
            '${messages.inferenceProfileThinking} *',
          );
          expect(thinkingField, findsOneWidget);
          await tester.tap(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
          );
          await settleFrames(tester, 6);
          expect(
            find.text(messages.inferenceProfileChooseModelTitle),
            findsOneWidget,
          );
          expect(
            find.text(_t('Waddle Command 70B', 'Watschelkommando 70B')),
            findsOneWidget,
          );
          expect(
            find.text(_t('Mission Control Router', 'Missionskontroll-Router')),
            findsOneWidget,
          );
          expect(
            find.text(_t('Habitat Local Lab', 'Lokales Habitat-Labor')),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'ai_model_picker_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });

      testWidgets('$viewport AI usage — $theme', (tester) async {
        await _withDevicePlatform(device, () async {
          await withClock(Clock.fixed(manualDemoNow), () async {
            final world = ManualDemoWorld.penguinLogistics();
            await pumpSurface(
              tester,
              surface: _AiSurface.usage,
              device: device,
              brightness: brightness,
              world: world,
            );
            final messages = _messages(tester);
            // The phone page draws its own title; on desktop the detail
            // pane's breadcrumb names the panel instead.
            expect(
              find.text(messages.aiImpactTitle),
              device.isPhone ? findsOneWidget : findsNothing,
            );
            expect(find.text(formatCredits(1.2)), findsOneWidget);
            expect(
              find.text(messages.aiImpactBreakdownCategory),
              findsWidgets,
            );
            await captureScreenshot(
              tester,
              'ai_usage_${viewport}_$theme',
              subdir: _subdir,
            );
          });
        });
      });

      testWidgets('$viewport legacy inference profiles — $theme', (
        tester,
      ) async {
        await _withDevicePlatform(device, () async {
          final world = ManualDemoWorld.penguinLogistics();
          await pumpSurface(
            tester,
            surface: _AiSurface.legacyProfiles,
            device: device,
            brightness: brightness,
            world: world,
          );
          final messages = _messages(tester);
          expect(
            find.text(messages.inferenceProfilesTitle),
            findsOneWidget,
          );
          expect(
            find.text(
              _t('Project Waddle Command', 'Project-Waddle-Kommando'),
            ),
            findsOneWidget,
          );
          expect(
            find.text(_t('Habitat Local-First', 'Habitat zuerst lokal')),
            findsOneWidget,
          );
          await captureScreenshot(
            tester,
            'ai_legacy_profiles_${viewport}_$theme',
            subdir: _subdir,
          );
        });
      });
    }
  }
}
