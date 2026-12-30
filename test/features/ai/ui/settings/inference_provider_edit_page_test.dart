import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart'
    show
        geminiModelsRepositoryProvider,
        meliousInferenceRepositoryProvider,
        mistralInferenceRepositoryProvider,
        omlxInferenceRepositoryProvider;
import 'package:lotti/features/ai/repository/ai_config_repository.dart'
    show aiConfigRepositoryProvider;
import 'package:lotti/features/ai/repository/gemini_models_repository.dart'
    show GeminiModelsRepository;
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart'
    show MistralInferenceException;
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_form_edit.dart'
    show AvailableModelsSection;
import 'package:lotti/features/ai/ui/settings/services/connection_verifier_service.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart'
    show categoryRepositoryProvider;
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_controller.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/whats_new/model/whats_new_state.dart';
import 'package:lotti/features/whats_new/state/whats_new_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/settings_urls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';

/// Mock What's New controller that returns no unseen releases
class _MockWhatsNewController extends WhatsNewController {
  @override
  Future<WhatsNewState> build() async => const WhatsNewState();
}

/// Helper to get localized strings from the widget tree.
AppLocalizations l10n(WidgetTester tester) => AppLocalizations.of(
  tester.element(find.byType(InferenceProviderEditPage)),
)!;

class _ErrorAiConfigByTypeController extends AiConfigByTypeController {
  @override
  Stream<List<AiConfig>> build() {
    return Stream.error(Exception('model stream failed'));
  }
}

class _CloseTrackingMeliousInferenceRepository
    extends FakeMeliousInferenceRepository {
  new(super._results);

  int closeCount = 0;

  bool get isClosed => closeCount > 0;

  @override
  void close() {
    closeCount++;
  }
}

class _PopTrackingNavigatorObserver extends NavigatorObserver {
  int popCount = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    popCount++;
    super.didPop(route, previousRoute);
  }
}

/// Sets the test surface size for the duration of the test.
Future<void> _setTestSurface(
  WidgetTester tester, {
  double width = 1024,
  double height = 768,
}) async {
  await tester.binding.setSurfaceSize(Size(width, height));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

/// Overrides the Gemini (dynamic-catalog) repository with one whose `/models`
/// listing returns the curated [geminiModels] ids. Since those ids are in the
/// curated set, the repository maps them straight back to [geminiModels], so
/// the dynamic `AvailableModelsSection` renders the same `_KnownModelTile`s the
/// static catalog used to — letting the shared tile behaviour (Added badge,
/// add button, capability chips, in-flight spinner) stay under test on Gemini.
Override _geminiStaticCatalogOverride() {
  return geminiModelsRepositoryProvider.overrideWithValue(
    GeminiModelsRepository(
      domainLogger: MockDomainLogger(),
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'models': [
              for (final model in geminiModels) {'name': model.providerModelId},
            ],
          }),
          200,
        ),
      ),
    ),
  );
}

void main() {
  late MockAiConfigRepository mockRepository;
  late MockCategoryRepository mockCategoryRepository;
  late SettingsDb settingsDb;
  late AiConfig testProvider;

  setUpAll(() {
    registerFallbackValue(
      AiConfig.inferenceProvider(
        id: 'fallback-id',
        name: 'Fallback Provider',
        baseUrl: 'https://fallback.example.com',
        apiKey: 'fallback-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.openAi,
      ),
    );
    registerFallbackValue(
      CategoryDefinition(
        id: 'fallback-category-id',
        name: 'Fallback Category',
        color: '#FF0000',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
        private: false,
        active: true,
      ),
    );
  });

  setUp(() async {
    mockRepository = MockAiConfigRepository();
    mockCategoryRepository = MockCategoryRepository();

    // Use in-memory database for tests
    settingsDb = SettingsDb(inMemoryDatabase: true);

    // Per-test scope: registrations (including the in-test DomainLogger
    // ones below) are shadowed here and popped in tearDown.
    getIt
      ..pushNewScope()
      ..registerSingleton<SettingsDb>(settingsDb);

    testProvider = AiConfig.inferenceProvider(
      id: 'test-provider-id',
      name: 'Test Provider',
      baseUrl: 'https://api.test.com',
      apiKey: 'test-key-123',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: InferenceProviderType.openAi,
    );

    // Default mock responses
    when(() => mockRepository.saveConfig(any())).thenAnswer((_) async {});
    when(
      () => mockRepository.getConfigById(
        'test-provider-id',
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => testProvider);
    when(
      () => mockRepository.getConfigsByType(
        AiConfigType.model,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => mockRepository.getConfigsByType(
        AiConfigType.prompt,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => []);
    // Saving a new provider runs a profile-upgrade pass after model
    // prepopulation, which reads the existing inference profiles.
    when(
      () => mockRepository.getConfigsByType(
        AiConfigType.inferenceProfile,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => []);

    // Default category mock responses
    when(
      () => mockCategoryRepository.createCategory(
        name: any(named: 'name'),
        color: any(named: 'color'),
        icon: any(named: 'icon'),
        defaultProfileId: any(named: 'defaultProfileId'),
        defaultTemplateId: any(named: 'defaultTemplateId'),
      ),
    ).thenAnswer(
      (invocation) async => CategoryDefinition(
        id: 'test-category-id',
        name: invocation.namedArguments[#name] as String,
        color: invocation.namedArguments[#color] as String,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
        private: false,
        active: true,
      ),
    );
    when(() => mockCategoryRepository.updateCategory(any())).thenAnswer((
      invocation,
    ) async {
      return invocation.positionalArguments[0] as CategoryDefinition;
    });
    when(
      () => mockCategoryRepository.getAllCategories(),
    ).thenAnswer((_) async => []);
    when(
      () => mockRepository.getConfigsByType(
        AiConfigType.inferenceProvider,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => []);
  });

  tearDown(() async {
    await settingsDb.close();
    await getIt.popScope();
  });

  Widget buildTestWidget({
    String? configId,
    InferenceProviderType? preselectedType,
    List<AiConfig>? existingProviders,
    bool focusApiKey = false,
    bool openFromRoute = false,
    List<NavigatorObserver> navigatorObservers = const [],
    List<Override> additionalOverrides = const [],
  }) {
    // Set up provider count mock if existingProviders is provided
    if (existingProviders != null) {
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => existingProviders);
    }

    final editor = AppCommandHost(
      handlers: const <AppCommandId, AppCommandHandler>{},
      platform: TargetPlatform.windows,
      child: InferenceProviderEditPage(
        configId: configId,
        preselectedType: preselectedType,
        focusApiKey: focusApiKey,
      ),
    );

    return ProviderScope(
      overrides: withServiceOverrides([
        aiConfigRepositoryProvider.overrideWithValue(mockRepository),
        categoryRepositoryProvider.overrideWithValue(mockCategoryRepository),
        whatsNewControllerProvider.overrideWith(_MockWhatsNewController.new),
        ...additionalOverrides,
      ]),
      child: MaterialApp(
        builder: LegacyMaterialBridge.builder,
        theme: ThemeData(
          useMaterial3: true,
          extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          extensions: const <ThemeExtension<dynamic>>[dsTokensDark],
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: navigatorObservers,
        home: openFromRoute
            ? Builder(
                builder: (context) => Center(
                  child: FilledButton(
                    key: const ValueKey('open-provider-editor'),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(builder: (_) => editor),
                    ),
                    child: const Text('Open editor'),
                  ),
                ),
              )
            : editor,
      ),
    );
  }

  Future<void> pumpInferenceProviderPage(
    WidgetTester tester,
    Widget widget,
  ) async {
    await tester.pumpWidget(widget);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> pumpInferenceProviderPageQuick(
    WidgetTester tester,
    Widget widget,
  ) async {
    await tester.pumpWidget(widget);
    await tester.pump();
  }

  group('InferenceProviderEditPage', () {
    test(
      'meliousInferenceRepositoryProvider wires the real reusable repository',
      () async {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        addTearDown(container.dispose);

        final repository = container.read(meliousInferenceRepositoryProvider);
        expect(
          container.read(meliousInferenceRepositoryProvider),
          same(repository),
        );
        await expectLater(
          repository.listModels(baseUrl: '', apiKey: 'sk-mel-test'),
          throwsA(isA<ArgumentError>()),
        );
      },
    );

    test(
      'mistralInferenceRepositoryProvider wires the real reusable repository',
      () async {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        addTearDown(container.dispose);

        final repository = container.read(mistralInferenceRepositoryProvider);
        expect(
          container.read(mistralInferenceRepositoryProvider),
          same(repository),
        );
        await expectLater(
          repository.listModels(baseUrl: '', apiKey: 'sk-mistral-test'),
          throwsA(isA<MistralInferenceException>()),
        );
      },
    );

    testWidgets('displays correct title for new provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      await pumpInferenceProviderPageQuick(tester, buildTestWidget());

      // The legacy SliverAppBar title "Add Provider" is gone in the
      // create flow. Instead the chrome rendered above the form
      // surfaces the localised "Connect <provider name>" header card
      // for the default `genericOpenAi` selection.
      final strings = l10n(tester);
      expect(find.text('Add Provider'), findsNothing);
      expect(
        find.text(
          strings.aiProviderConnectPageTitle(
            strings.aiProviderGenericOpenAiName,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays correct title for existing provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      await pumpInferenceProviderPageQuick(
        tester,
        buildTestWidget(configId: 'test-provider-id'),
      );

      expect(find.text('Edit Provider'), findsOneWidget);
    });

    testWidgets('loads and displays existing provider data', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      await pumpInferenceProviderPageQuick(
        tester,
        buildTestWidget(configId: 'test-provider-id'),
      );

      // Check that the form is populated with existing data
      expect(find.text('Test Provider'), findsOneWidget);
      expect(find.text('https://api.test.com'), findsOneWidget);
    });

    testWidgets('shows form sections with proper labels', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      // Use existing provider that requires API key to show Authentication section
      await pumpInferenceProviderPageQuick(
        tester,
        buildTestWidget(configId: 'test-provider-id'),
      );

      // Check section headers
      expect(find.text('Provider Configuration'), findsOneWidget);
      expect(find.text('Authentication'), findsOneWidget);

      // Check field labels
      expect(find.text('Provider Type'), findsOneWidget);
      expect(find.text('Display Name'), findsOneWidget);
      expect(find.text('Base URL'), findsOneWidget);
      expect(find.text('API Key'), findsOneWidget);
    });

    testWidgets('enables save button when required fields are filled', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      await pumpInferenceProviderPage(tester, buildTestWidget());

      // The create-mode footer surfaces the new "Save & continue"
      // primary action; "Save" is gone from this branch.
      final strings = l10n(tester);
      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      expect(saveButton, findsOneWidget);

      // Fill in required fields (genericOpenAi now requires API key)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'My New Provider',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'https://api.example.com'),
        'https://api.myservice.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your API key'),
        'sk-test-api-key-12345',
      );
      await tester.pump();

      // Scroll to make save button visible
      await tester.ensureVisible(saveButton);
      await tester.pump();

      // Try to tap save button
      await tester.tap(saveButton);
      await tester.pump();

      // Verify save was called (may be called multiple times for provider + models)
      verify(() => mockRepository.saveConfig(any())).called(greaterThan(0));
    });

    testWidgets('opens provider type selection modal when field is tapped', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      // The in-form provider-type picker only exists in EDIT mode in the
      // v5 layout (in CREATE mode the user picks the type via
      // `AiPickProviderModal` BEFORE the form opens, and the form is
      // pre-seeded). Exercise the picker through the edit-flow seed
      // (`configId: 'test-provider-id'`) so `_ProviderTypeField` and
      // its tap-to-open-modal behavior are present.
      await tester.pumpWidget(
        buildTestWidget(configId: 'test-provider-id'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Tap the InkWell that wraps the dropdown caret in
      // `_ProviderTypeField` — that is the only tap target that
      // actually opens the picker.
      await tester.tap(
        find.ancestor(
          of: find.byIcon(LottiIcons.chevronDown),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify modal appears with provider options
      expect(find.text('Select Provider Type'), findsOneWidget);
      expect(find.text('OpenAI'), findsAtLeastNWidgets(1));
      expect(find.text('Anthropic Claude'), findsAtLeastNWidgets(1));
    });

    testWidgets('toggles API key visibility', (WidgetTester tester) async {
      await _setTestSurface(tester);

      // Use existing provider that requires API key to show API key field
      await tester.pumpWidget(buildTestWidget(configId: 'test-provider-id'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Find visibility toggle button
      final visibilityToggle = find.byIcon(LottiIcons.visible);
      expect(visibilityToggle, findsOneWidget);

      // Tap to show API key
      await tester.tap(visibilityToggle);
      await tester.pump();

      // Should now show hide icon
      expect(find.byIcon(LottiIcons.hidden), findsOneWidget);
    });

    testWidgets('has back, save-as-draft and save-and-continue buttons', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // The legacy two-button FormBottomBar (Cancel + Save) is gone
      // from the create flow. The new `_AddProviderFooterBar` renders
      // three DesignSystemButtons: Back to providers / Save as draft /
      // Save & continue.
      final strings = l10n(tester);
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Save'), findsNothing);
      expect(
        find.text(strings.aiProviderConnectBackToProviders),
        findsOneWidget,
      );
      expect(find.text(strings.aiProviderConnectSaveAsDraft), findsOneWidget);
      expect(
        find.text(strings.aiProviderConnectSaveAndContinue),
        findsOneWidget,
      );
    });

    testWidgets('shows error state when loading fails', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      // Setup repository to throw error
      when(
        () => mockRepository.getConfigById(
          'error-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenThrow(Exception('Failed to load'));

      await tester.pumpWidget(buildTestWidget(configId: 'error-id'));
      // Genuine settle: the throwing provider only surfaces its error state
      // through settle-style pumping (riverpod retry scheduling).
      await tester.pumpAndSettle();

      // Check error UI
      expect(find.text('Failed to load API key configuration'), findsOneWidget);
      expect(find.text('Please try again or contact support'), findsOneWidget);
      expect(find.text('Go Back'), findsOneWidget);
    });

    testWidgets('validates form fields with valid and invalid data', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Test name validation - too short
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'AB',
      );
      await tester.pump();
      expect(find.text('Must be at least 3 characters'), findsOneWidget);

      // Test URL validation - invalid format
      await tester.enterText(
        find.widgetWithText(TextFormField, 'https://api.example.com'),
        'not-a-url',
      );
      await tester.pump();
      expect(find.text('Please enter a valid URL'), findsOneWidget);

      // Enter valid data to verify errors disappear
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'Valid Name',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'https://api.example.com'),
        'https://valid.url.com',
      );
      await tester.pump();
      expect(find.text('Must be at least 3 characters'), findsNothing);
      expect(find.text('Please enter a valid URL'), findsNothing);
    });

    testWidgets('pre-fills form when changing provider type', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      // The in-form provider-type picker (and its `_ProviderTypeField`
      // tap target) only exists in EDIT mode in the v5 layout. Seed an
      // existing OpenAI-Compatible provider so we can switch its type
      // and verify the URL is re-seeded.
      final genericProvider = AiConfig.inferenceProvider(
        id: 'generic-provider-id',
        name: 'Generic',
        baseUrl: 'https://api.example.com',
        apiKey: 'k',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );
      when(
        () => mockRepository.getConfigById(
          'generic-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => genericProvider);

      await tester.pumpWidget(
        buildTestWidget(configId: 'generic-provider-id'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Open provider type modal via the dropdown caret InkWell — the
      // styled box is wrapped in an InkWell now (not GestureDetector).
      await tester.tap(
        find.ancestor(
          of: find.byIcon(LottiIcons.chevronDown),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Select OpenAI from the modal options. The unified
      // AiPickProviderModal is a select-then-confirm picker (unlike
      // the legacy modal which popped on tile tap), so we have to
      // tap the tile AND the Continue button.
      final openAiOption = find.text('OpenAI').first;
      await tester.ensureVisible(openAiOption);
      await tester.pump();
      await tester.tap(openAiOption);
      await tester.pump();
      // The all-types picker renders every InferenceProviderType.
      // Production wraps the modal in a WoltModalSheetPage which
      // scrolls its child, so the Continue button is always
      // reachable on small viewports. The flutter_test surface
      // does NOT auto-scroll, so we call ensureVisible to mirror
      // that scroll. Localized lookup keeps the assertion in sync
      // with the live ARB files.
      await tester.ensureVisible(
        find.text(l10n(tester).aiPickProviderContinueButton),
      );
      await tester.pump();
      await tester.tap(
        find.text(l10n(tester).aiPickProviderContinueButton),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Check that form was pre-filled
      expect(find.text('OpenAI'), findsAtLeastNWidgets(1));
      expect(find.text('https://api.openai.com/v1'), findsOneWidget);
    });

    testWidgets('saves modified provider data', (WidgetTester tester) async {
      await _setTestSurface(tester, height: 1200);

      await tester.pumpWidget(buildTestWidget(configId: 'test-provider-id'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Modify a field
      final nameField = find.widgetWithText(TextFormField, 'Test Provider');
      await tester.enterText(nameField, 'Updated Provider Name');
      await tester.pump();

      // Scroll to make save button visible
      final saveButton = find.text('Save');
      await tester.ensureVisible(saveButton);
      await tester.pump();

      // Save
      await tester.tap(saveButton);
      await tester.pump();

      // Verify save was called with updated data
      verify(() => mockRepository.saveConfig(any())).called(1);
    });

    testWidgets(
      'incomplete form keeps the shared save command unavailable',
      (WidgetTester tester) async {
        await _setTestSurface(tester);

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Partial input is not enough to enable the guarded save command.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter a friendly name'),
          'Test Provider',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'https://api.example.com'),
          'https://test.com',
        );
        await tester.pump();

        final pageContext = tester.element(
          find.byType(InferenceProviderEditPage),
        );
        final controller = AppCommandControllerProvider.of(pageContext);
        expect(controller.isAvailable(pageContext, AppCommandId.save), isFalse);
      },
    );
  });

  group('API Key Field Visibility for Different Providers', () {
    testWidgets(
      'loads existing Ollama provider without showing API key field',
      (WidgetTester tester) async {
        await _setTestSurface(tester);

        // Create an Ollama provider
        final ollamaProvider = AiConfig.inferenceProvider(
          id: 'ollama-id',
          name: 'My Ollama',
          baseUrl: 'http://localhost:11434/v1',
          apiKey: '', // Empty API key for Ollama
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        when(
          () => mockRepository.getConfigById(
            'ollama-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => ollamaProvider);

        await tester.pumpWidget(buildTestWidget(configId: 'ollama-id'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Verify form loads with Ollama data
        expect(find.text('My Ollama'), findsOneWidget);
        expect(find.text('http://localhost:11434/v1'), findsOneWidget);

        // API key field should not be visible
        expect(find.text('Authentication'), findsNothing);
        expect(find.text('API Key'), findsNothing);
        expect(find.byIcon(LottiIcons.key), findsNothing);
      },
    );

    testWidgets(
      'shows API key field for OpenAI provider — v5 flow preselects the '
      'provider type via the pick-provider modal, so the harness lands '
      'directly in create-mode form with the flat-field API key row',
      (WidgetTester tester) async {
        await _setTestSurface(tester);

        await tester.pumpWidget(
          buildTestWidget(preselectedType: InferenceProviderType.openAi),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // The flat-field layout surfaces "API KEY" as the FlatField
        // caption (uppercased localised label) and the field's hint
        // text inside the TextFormField. The legacy `Authentication`
        // section header is gone in create mode by design.
        final strings = l10n(tester);
        expect(
          find.text(strings.apiKeyInputLabel.toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextFormField, strings.apiKeyInputHint),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows API key field for Anthropic provider — same harness pattern: '
      'preselectedType in the constructor mirrors how the production '
      'pick-provider modal hands a chosen tile to the connect form',
      (WidgetTester tester) async {
        await _setTestSurface(tester);

        await tester.pumpWidget(
          buildTestWidget(preselectedType: InferenceProviderType.anthropic),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        expect(
          find.text(strings.apiKeyInputLabel.toUpperCase()),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextFormField, strings.apiKeyInputHint),
          findsOneWidget,
        );
        // The provider hero card renders "Connect Anthropic Claude" via
        // the localised connect-page-title template.
        expect(
          find.text(
            strings.aiProviderConnectPageTitle(
              strings.aiProviderAnthropicName,
            ),
          ),
          findsOneWidget,
        );
      },
    );

    for (final (type, description) in [
      (
        InferenceProviderType.sherpa,
        (AppLocalizations strings) => strings.sherpaProviderDescription,
      ),
      (
        InferenceProviderType.tinyAsr,
        (AppLocalizations strings) => strings.tinyAsrProviderDescription,
      ),
    ]) {
      testWidgets(
        '${type.name} setup saves without an endpoint or credentials',
        (
          tester,
        ) async {
          await _setTestSurface(tester);
          await tester.pumpWidget(
            buildTestWidget(preselectedType: type),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          final strings = l10n(tester);
          expect(
            find.widgetWithText(TextFormField, strings.apiKeyInputHint),
            findsNothing,
          );
          expect(
            find.widgetWithText(
              TextFormField,
              strings.aiProviderConnectFieldBaseUrlPlaceholder,
            ),
            findsNothing,
          );
          expect(find.text(description(strings)), findsOneWidget);
          final save = find.text(strings.aiProviderConnectSaveAndContinue);
          await tester.ensureVisible(save);
          await tester.tap(save);
          await tester.pump();
          final saved = verify(
            () => mockRepository.saveConfig(captureAny()),
          ).captured.whereType<AiConfigInferenceProvider>().single;
          expect(saved.inferenceProviderType, type);
          expect(saved.apiKey, isEmpty);
          expect(saved.baseUrl, isEmpty);
        },
      );
    }

    testWidgets('API key field visibility changes when switching providers', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester);

      // Start with a provider that requires API key
      await tester.pumpWidget(buildTestWidget(configId: 'test-provider-id'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Initially with OpenAI, API key should be visible
      expect(find.text('API Key'), findsOneWidget);

      // Switch to Ollama (no API key required)
      await tester.tap(
        find.ancestor(
          of: find.text('OpenAI'),
          matching: find.byType(GestureDetector),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Ensure Ollama option is visible before tapping. Unified
      // picker = tile-select followed by Continue, unlike the
      // legacy modal which popped on tile tap.
      final ollamaOption = find.text('Ollama');
      await tester.ensureVisible(ollamaOption);
      await tester.pump();
      await tester.tap(ollamaOption);
      await tester.pump();
      // WoltModalSheetPage scrolls its child in production; the
      // flutter_test surface does not, so ensureVisible mirrors the
      // production scroll. Localized lookup keeps the assertion in
      // sync with the live ARB files.
      await tester.ensureVisible(
        find.text(l10n(tester).aiPickProviderContinueButton),
      );
      await tester.pump();
      await tester.tap(
        find.text(l10n(tester).aiPickProviderContinueButton),
      );

      // Wait for modal to close
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Force multiple pump cycles to ensure state propagates
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // API key should be hidden
      expect(find.text('API Key'), findsNothing);

      // Switch back to OpenAI - tap on the provider type field (which now shows "Ollama")
      await tester.tap(
        find
            .ancestor(
              of: find.text('Provider Type'),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Ensure OpenAI option is visible before tapping. Unified
      // picker = tile-select followed by Continue.
      final openAiOption = find.text('OpenAI').first;
      await tester.ensureVisible(openAiOption);
      await tester.pump();
      await tester.tap(openAiOption);
      await tester.pump();
      // The all-types picker renders every InferenceProviderType.
      // Production wraps the modal in a WoltModalSheetPage which
      // scrolls its child, so the Continue button is always
      // reachable on small viewports. The flutter_test surface
      // does NOT auto-scroll, so we call ensureVisible to mirror
      // that scroll. Localized lookup keeps the assertion in sync
      // with the live ARB files.
      await tester.ensureVisible(
        find.text(l10n(tester).aiPickProviderContinueButton),
      );
      await tester.pump();
      await tester.tap(
        find.text(l10n(tester).aiPickProviderContinueButton),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // API key should be visible again
      expect(find.text('API Key'), findsOneWidget);
    });

    testWidgets('can save Ollama provider without API key', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // v5 flow: the pick-provider modal sends preselectedType into
      // the form. Seed `ollama` directly to land in create-mode form
      // pre-pointed at the Ollama config (no in-form provider picker
      // tap, which no longer exists).
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.ollama),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Fill only name (no API key needed for Ollama).
      final strings = l10n(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
        'My Local Ollama',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();
      await tester.tap(saveButton);
      await tester.pump();

      // Verify save was called (may be called multiple times due to
      // model pre-population).
      verify(() => mockRepository.saveConfig(any())).called(greaterThan(0));
    });

    testWidgets('validates form correctly for different provider types', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // v5: the in-form provider switcher is gone in create mode.
      // This test split into two preselected harnesses — the OpenAI
      // case (API key required) is covered above by "shows API key
      // field for OpenAI provider". Here we only assert the Ollama
      // arm of the original test: a preselected-Ollama create form
      // saves without an API key.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.ollama),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
        'My Ollama',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();
      await tester.tap(saveButton);
      await tester.pump();

      verify(() => mockRepository.saveConfig(any())).called(greaterThan(0));
    });
  });

  group('Gemini Prompt Setup Integration', () {
    testWidgets('shows prompt setup dialog after saving new Gemini provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // Track saved configs to return dynamically created models
      final savedConfigs = <AiConfig>[];
      when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
        savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
        return Future.value();
      });
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.model,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
      );

      // V5 create flow: the provider type is picked in the
      // `AiPickProviderModal` BEFORE the form opens, so the form is
      // seeded via `preselectedType` and the in-form picker no longer
      // exists. Seed Gemini directly instead of trying to switch types
      // via a GestureDetector that the create-mode chrome doesn't
      // render.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.gemini),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Fill required fields
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'My Gemini',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your API key'),
        'test-gemini-key',
      );
      await tester.pump();

      // Scroll to save button and tap. Create-mode now exposes
      // "Save & continue" as the FTUE-firing primary action.
      final strings = l10n(tester);
      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();

      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Prepopulation seeds all known Gemini models when the provider is
      // added, so every FTUE preset row is already present and the
      // preview modal short-circuits straight to the result modal.
      expect(find.textContaining('Gemini is connected'), findsOneWidget);
      expect(find.text('Start using AI'), findsOneWidget);
    });

    testWidgets(
      'does not show prompt setup dialog for providers without FTUE support',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1200);

        // OpenRouter is the only truly unsupported provider — Anthropic
        // and Ollama both wire FTUE end-to-end as of the redesigned
        // modals. V5 seeds the provider type via the pick-provider
        // modal, so the create form takes its type via `preselectedType`
        // instead of letting the user switch in-form.
        await tester.pumpWidget(
          buildTestWidget(preselectedType: InferenceProviderType.openRouter),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Fill required fields
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter a friendly name'),
          'My OpenRouter',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter your API key'),
          'test-openrouter-key',
        );
        await tester.pump();

        // Scroll to save button and tap (create-mode footer label).
        final strings = l10n(tester);
        final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
        await tester.ensureVisible(saveButton);
        await tester.pump();

        await tester.tap(saveButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // No FTUE preview modal for unsupported providers.
        expect(find.text('Accept & finish'), findsNothing);
      },
    );

    testWidgets(
      'does not show prompt setup dialog when editing existing provider',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1200);

        // Setup existing Gemini provider
        final existingGemini = AiConfig.inferenceProvider(
          id: 'existing-gemini-id',
          name: 'Existing Gemini',
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
          apiKey: 'existing-key',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        when(
          () => mockRepository.getConfigById(
            'existing-gemini-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => existingGemini);

        await tester.pumpWidget(
          buildTestWidget(configId: 'existing-gemini-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Modify a field
        final nameField = find.widgetWithText(TextFormField, 'Existing Gemini');
        await tester.enterText(nameField, 'Updated Gemini');
        await tester.pump();

        // Scroll to save button and tap
        final saveButton = find.text('Save');
        await tester.ensureVisible(saveButton);
        await tester.pump();

        await tester.tap(saveButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // No FTUE preview modal on edits.
        expect(find.text('Accept & finish'), findsNothing);
      },
    );

    testWidgets('creates models when user confirms in setup dialog', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // Track saved configs to return dynamically created models
      final savedConfigs = <AiConfig>[];
      when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
        savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
        return Future.value();
      });
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.model,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
      );

      // V5 create flow seeds Gemini via `preselectedType` instead of
      // letting the user switch in-form — see the equivalent seed pattern
      // in the "shows prompt setup dialog after saving new Gemini
      // provider" test for the rationale.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.gemini),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Fill fields
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'My Gemini',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your API key'),
        'test-key',
      );
      await tester.pump();

      // Save (create-mode footer label).
      final strings = l10n(tester);
      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();

      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Prepopulation seeds every known Gemini model on addConfig, so
      // the FTUE preview is skipped and the result modal opens directly.
      // Tap "Start using AI" to dismiss it.
      expect(find.text('Start using AI'), findsOneWidget);
      await tester.tap(find.text('Start using AI'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify models were created and no prompts
      final modelsCreated = savedConfigs.whereType<AiConfigModel>().length;
      expect(modelsCreated, equals(geminiModels.length));
      final promptsCreated = savedConfigs.whereType<AiConfigPrompt>().length;
      expect(promptsCreated, equals(0));
    });

    testWidgets('skips prompt creation when user declines', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // Track saved configs to return dynamically created models
      final savedConfigs = <AiConfig>[];
      when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
        savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
        return Future.value();
      });
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.model,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
      );

      // V5 create flow seeds Gemini via `preselectedType`.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.gemini),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Fill fields
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'My Gemini',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your API key'),
        'test-key',
      );
      await tester.pump();

      // Save (create-mode footer label).
      final strings = l10n(tester);
      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();

      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Prepopulation skips the preview; the result modal opens directly.
      // Dismiss via "Start using AI" — neither path creates any prompt rows.
      expect(find.text('Start using AI'), findsOneWidget);
      await tester.tap(find.text('Start using AI'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Modal closes, no prompts ever get created.
      expect(find.text('Start using AI'), findsNothing);
      final promptsCreated = savedConfigs.whereType<AiConfigPrompt>().length;
      expect(promptsCreated, equals(0));
    });
  });

  group('Available Models Section', () {
    testWidgets('shows Available Models section for existing provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // Use a static-catalog provider (Nebius) so the section renders the
      // curated `knownModelsByProvider` list. Gemini and OpenAI now use the
      // dynamic live-catalog section instead (covered by their repository
      // tests and the dynamic-section widget tests below).
      final nebiusProvider = AiConfig.inferenceProvider(
        id: 'nebius-provider-id',
        name: 'My Nebius',
        baseUrl: 'https://api.studio.nebius.com/v1',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.nebiusAiStudio,
      );

      when(
        () => mockRepository.getConfigById(
          'nebius-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => nebiusProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(buildTestWidget(configId: 'nebius-provider-id'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Scroll to find Available Models section
      final availableModelsSection = find.text('Available Models');
      if (availableModelsSection.evaluate().isNotEmpty) {
        await tester.ensureVisible(availableModelsSection);
        await tester.pump();
      }

      // Should show Available Models section
      expect(find.text('Available Models'), findsOneWidget);
      expect(
        find.text('Quick-add preconfigured models for this provider'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a static catalog whose configured models fail to load shows no '
      'quick-add list rather than a spinner',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            // Riverpod retries a failing stream and reports loading
            // meanwhile; the error branch only renders without retries.
            retry: (_, _) => null,
            overrides: withServiceOverrides([
              aiConfigByTypeControllerProvider(
                AiConfigType.model,
              ).overrideWith(_ErrorAiConfigByTypeController.new),
            ]),
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: ThemeData(
                useMaterial3: true,
                extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
              ),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: AvailableModelsSection(
                  providerId: 'nebius-provider-id',
                  providerType: InferenceProviderType.nebiusAiStudio,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Available Models'), findsNothing);
        expect(
          tester.getSize(find.byType(AvailableModelsSection)),
          Size.zero,
        );
      },
    );

    testWidgets('does not show Available Models section for new provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Should not show Available Models section for new provider
      expect(find.text('Available Models'), findsNothing);
    });

    testWidgets('renders dynamic Melious models and existing Added state', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final meliousProvider = AiConfig.inferenceProvider(
        id: 'melious-provider-id',
        name: 'Melious.ai',
        baseUrl: '',
        apiKey: 'sk-mel-test',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.melious,
      );
      final existingModel = AiConfig.model(
        id: 'existing-whisper-model',
        name: 'Whisper Large v3',
        providerModelId: 'openai/whisper-large-v3',
        inferenceProviderId: 'melious-provider-id',
        createdAt: DateTime(2024, 3, 15),
        inputModalities: [Modality.audio],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );
      final fakeMeliousRepository = FakeMeliousInferenceRepository([
        () async => const [
          KnownModel(
            providerModelId: 'qwen/qwen3-vl-plus',
            name: 'Qwen3 VL Plus',
            inputModalities: [Modality.text, Modality.image],
            outputModalities: [Modality.text],
            isReasoningModel: true,
            supportsFunctionCalling: true,
            description: 'Vision reasoning model.',
          ),
          KnownModel(
            providerModelId: 'openai/whisper-large-v3',
            name: 'Whisper Large v3',
            inputModalities: [Modality.audio],
            outputModalities: [Modality.text],
            isReasoningModel: false,
            description: 'Audio transcription model.',
          ),
        ],
      ]);

      when(
        () => mockRepository.getConfigById(
          'melious-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => meliousProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([existingModel]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'melious-provider-id',
          additionalOverrides: [
            meliousInferenceRepositoryProvider.overrideWithValue(
              fakeMeliousRepository,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.ensureVisible(find.text('Available Models'));
      await tester.pump();

      expect(find.text('Qwen3 VL Plus'), findsOneWidget);
      expect(find.text('Whisper Large v3'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      expect(fakeMeliousRepository.calls, hasLength(1));
      expect(
        fakeMeliousRepository.calls.single.baseUrl,
        'https://api.melious.ai/v1',
      );
      expect(fakeMeliousRepository.calls.single.apiKey, 'sk-mel-test');
    });

    testWidgets(
      'keeps the Melious repository alive while catalog loading is pending',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1600);

        final catalogCompleter = Completer<List<KnownModel>>();
        final fakeMeliousRepository = _CloseTrackingMeliousInferenceRepository([
          () => catalogCompleter.future,
        ]);
        final meliousProvider = AiConfig.inferenceProvider(
          id: 'melious-provider-id',
          name: 'Melious.ai',
          baseUrl: 'https://api.melious.ai/v1',
          apiKey: 'sk-mel-test',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.melious,
        );

        when(
          () => mockRepository.getConfigById(
            'melious-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => meliousProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'melious-provider-id',
            additionalOverrides: [
              meliousInferenceRepositoryProvider.overrideWith((ref) {
                ref.onDispose(fakeMeliousRepository.close);
                return fakeMeliousRepository;
              }),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        await tester.ensureVisible(find.text('Available Models'));
        await tester.pump();

        expect(fakeMeliousRepository.calls, hasLength(1));
        expect(
          fakeMeliousRepository.isClosed,
          isFalse,
          reason:
              'The dynamic catalog provider must keep the repository watched '
              'while listModels is pending; otherwise the HTTP client can be '
              'closed and cancel the socket.',
        );
        expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));

        catalogCompleter.complete(const <KnownModel>[]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(fakeMeliousRepository.isClosed, isFalse);
        expect(l10n(tester).aiConfigNoModelsAvailable, isNotEmpty);
        expect(
          find.text(l10n(tester).aiConfigNoModelsAvailable),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        expect(fakeMeliousRepository.closeCount, 1);
      },
    );

    testWidgets(
      'filters large dynamic Melious catalogs with a bounded search list',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1600);

        final catalogModels = [
          for (var index = 0; index < 10; index++)
            KnownModel(
              providerModelId: 'catalog-model-$index',
              name: 'Catalog Model $index',
              inputModalities: const [Modality.text],
              outputModalities: const [Modality.text],
              isReasoningModel: false,
              description: 'General catalog model.',
            ),
          const KnownModel(
            providerModelId: 'needle-model',
            name: 'Needle Vision Model',
            inputModalities: [Modality.text, Modality.image],
            outputModalities: [Modality.text],
            isReasoningModel: true,
            supportsFunctionCalling: true,
            description: 'The model this test searches for.',
          ),
        ];
        final fakeMeliousRepository = FakeMeliousInferenceRepository([
          () async => catalogModels,
        ]);
        final meliousProvider = AiConfig.inferenceProvider(
          id: 'melious-provider-id',
          name: 'Melious.ai',
          baseUrl: 'https://api.melious.ai/v1',
          apiKey: 'sk-mel-test',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.melious,
        );

        when(
          () => mockRepository.getConfigById(
            'melious-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => meliousProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'melious-provider-id',
            additionalOverrides: [
              meliousInferenceRepositoryProvider.overrideWithValue(
                fakeMeliousRepository,
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        await tester.ensureVisible(find.text('Available Models'));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('dynamic-model-catalog-scrollable-list')),
          findsOneWidget,
        );
        expect(find.text('Needle Vision Model'), findsNothing);

        final searchField = find.descendant(
          of: find.byKey(const ValueKey('dynamic-model-catalog-search')),
          matching: find.byType(TextField),
        );
        expect(searchField, findsOneWidget);
        await tester.enterText(searchField, 'needle');
        await tester.pump();

        expect(
          find.byKey(const ValueKey('dynamic-model-catalog-scrollable-list')),
          findsNothing,
        );
        expect(find.text('Needle Vision Model'), findsOneWidget);
        expect(find.text('Catalog Model 0'), findsNothing);

        await tester.enterText(searchField, 'does-not-exist');
        await tester.pump();

        expect(
          find.text(l10n(tester).filterSelectionNoMatches),
          findsOneWidget,
        );
        expect(find.text('Needle Vision Model'), findsNothing);
      },
    );

    testWidgets('renders dynamic oMLX models and existing Added state', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final omlxProvider = AiConfig.inferenceProvider(
        id: 'omlx-provider-id',
        name: 'oMLX',
        baseUrl: '',
        apiKey: 'local-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.omlx,
      );
      final existingModel = AiConfig.model(
        id: 'existing-omlx-whisper',
        name: 'Whisper Large v3 Turbo (oMLX)',
        providerModelId: omlxWhisperLargeV3TurboModelId,
        inferenceProviderId: 'omlx-provider-id',
        createdAt: DateTime(2024, 3, 15),
        inputModalities: [Modality.audio],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );
      final fakeOmlxRepository = FakeOmlxInferenceRepository([
        () async => const [
          KnownModel(
            providerModelId: omlxQwen36A35bA3b4BitModelId,
            name: 'Qwen 3.6 35B-A3B (oMLX 4-bit)',
            inputModalities: [Modality.text, Modality.image],
            outputModalities: [Modality.text],
            isReasoningModel: true,
            supportsFunctionCalling: true,
            description: 'Local multimodal thinking model.',
          ),
          KnownModel(
            providerModelId: omlxWhisperLargeV3TurboModelId,
            name: 'Whisper Large v3 Turbo (oMLX)',
            inputModalities: [Modality.audio],
            outputModalities: [Modality.text],
            isReasoningModel: false,
            description: 'Local audio transcription model.',
          ),
        ],
      ]);

      when(
        () => mockRepository.getConfigById(
          'omlx-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => omlxProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([existingModel]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'omlx-provider-id',
          additionalOverrides: [
            omlxInferenceRepositoryProvider.overrideWithValue(
              fakeOmlxRepository,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.ensureVisible(find.text('Available Models'));
      await tester.pump();

      expect(find.text('Qwen 3.6 35B-A3B (oMLX 4-bit)'), findsOneWidget);
      expect(find.text('Whisper Large v3 Turbo (oMLX)'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      expect(fakeOmlxRepository.calls, hasLength(1));
      expect(
        fakeOmlxRepository.calls.single.baseUrl,
        'http://127.0.0.1:8003/v1',
      );
      expect(fakeOmlxRepository.calls.single.apiKey, 'local-key');
    });

    testWidgets('shows loading state while Melious catalog is pending', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final catalogCompleter = Completer<List<KnownModel>>();
      final fakeMeliousRepository = FakeMeliousInferenceRepository([
        () => catalogCompleter.future,
      ]);
      final meliousProvider = AiConfig.inferenceProvider(
        id: 'melious-provider-id',
        name: 'Melious.ai',
        baseUrl: 'https://proxy.example/v1',
        apiKey: 'sk-mel-test',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.melious,
      );

      when(
        () => mockRepository.getConfigById(
          'melious-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => meliousProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'melious-provider-id',
          additionalOverrides: [
            meliousInferenceRepositoryProvider.overrideWithValue(
              fakeMeliousRepository,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.ensureVisible(find.text('Available Models'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));

      catalogCompleter.complete(const [
        KnownModel(
          providerModelId: 'openai/whisper-large-v3',
          name: 'Whisper Large v3',
          inputModalities: [Modality.audio],
          outputModalities: [Modality.text],
          isReasoningModel: false,
          description: 'Audio transcription model.',
        ),
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Whisper Large v3'), findsOneWidget);
      expect(
        fakeMeliousRepository.calls.single.baseUrl,
        'https://proxy.example/v1',
      );
    });

    testWidgets('shows empty state when Melious catalog has no models', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final fakeMeliousRepository = FakeMeliousInferenceRepository([
        () async => const <KnownModel>[],
      ]);
      final meliousProvider = AiConfig.inferenceProvider(
        id: 'melious-provider-id',
        name: 'Melious.ai',
        baseUrl: 'https://api.melious.ai/v1',
        apiKey: 'sk-mel-test',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.melious,
      );

      when(
        () => mockRepository.getConfigById(
          'melious-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => meliousProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'melious-provider-id',
          additionalOverrides: [
            meliousInferenceRepositoryProvider.overrideWithValue(
              fakeMeliousRepository,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);
      await tester.ensureVisible(find.text('Available Models'));
      await tester.pump();

      expect(find.text(strings.aiConfigNoModelsAvailable), findsOneWidget);
    });

    testWidgets('shows Melious catalog error and retries after refresh', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final fakeMeliousRepository = FakeMeliousInferenceRepository([
        () async => throw const InferenceHttpException(
          provider: 'Melious',
          'first failure',
        ),
        () async => const [
          KnownModel(
            providerModelId: 'openai/whisper-large-v3',
            name: 'Whisper Large v3',
            inputModalities: [Modality.audio],
            outputModalities: [Modality.text],
            isReasoningModel: false,
            description: 'Audio transcription model.',
          ),
        ],
      ]);
      final meliousProvider = AiConfig.inferenceProvider(
        id: 'melious-provider-id',
        name: 'Melious.ai',
        baseUrl: 'https://api.melious.ai/v1',
        apiKey: 'sk-mel-test',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.melious,
      );

      when(
        () => mockRepository.getConfigById(
          'melious-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => meliousProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'melious-provider-id',
          additionalOverrides: [
            meliousInferenceRepositoryProvider.overrideWithValue(
              fakeMeliousRepository,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);
      await tester.ensureVisible(find.text('Available Models'));
      await tester.pump();
      await tester.pump();

      expect(
        find.textContaining(strings.aiConfigFailedToLoadModelsGeneric),
        findsOneWidget,
      );
      expect(find.textContaining('first failure'), findsOneWidget);

      await tester.tap(find.byIcon(LottiIcons.refresh));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(fakeMeliousRepository.calls, hasLength(2));
      expect(find.text('Whisper Large v3'), findsOneWidget);
    });

    testWidgets(
      'Melious dynamic catalog returns empty for a stale non-Melious config id',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1200);

        final fakeMeliousRepository = FakeMeliousInferenceRepository([
          () async => const [
            KnownModel(
              providerModelId: 'deepseek-v4-pro',
              name: 'DeepSeek V4 Pro',
              inputModalities: [Modality.text],
              outputModalities: [Modality.text],
              isReasoningModel: true,
              description: 'Advanced reasoning model.',
            ),
          ],
        ]);

        // A saved config whose type is NOT a dynamic-catalog provider (Anthropic
        // has no `/models` catalog wired), so the dynamic provider returns empty
        // for this mismatched id without attempting any live fetch.
        final staleProvider = AiConfig.inferenceProvider(
          id: 'stale-provider-id',
          name: 'Stale Anthropic',
          baseUrl: 'https://api.anthropic.com/v1',
          apiKey: 'sk-stale',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.anthropic,
        );
        when(
          () => mockRepository.getConfigById(
            'stale-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => staleProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              aiConfigRepositoryProvider.overrideWithValue(mockRepository),
              meliousInferenceRepositoryProvider.overrideWithValue(
                fakeMeliousRepository,
              ),
            ]),
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: ThemeData(
                useMaterial3: true,
                extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
              ),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: AvailableModelsSection(
                  providerId: 'stale-provider-id',
                  providerType: InferenceProviderType.melious,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = AppLocalizations.of(
          tester.element(find.byType(AvailableModelsSection)),
        )!;
        expect(find.text(strings.aiConfigNoModelsAvailable), findsOneWidget);
        expect(find.text('DeepSeek V4 Pro'), findsNothing);
        expect(fakeMeliousRepository.calls, isEmpty);
      },
    );

    testWidgets(
      'Melious dynamic catalog hides rows when configured models fail to load',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1200);

        final fakeMeliousRepository = FakeMeliousInferenceRepository([
          () async => const [
            KnownModel(
              providerModelId: 'deepseek-v4-pro',
              name: 'DeepSeek V4 Pro',
              inputModalities: [Modality.text],
              outputModalities: [Modality.text],
              isReasoningModel: true,
              description: 'Advanced reasoning model.',
            ),
          ],
        ]);
        final meliousProvider = AiConfig.inferenceProvider(
          id: 'melious-provider-id',
          name: 'Melious.ai',
          baseUrl: 'https://api.melious.ai/v1',
          apiKey: 'sk-mel-test',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.melious,
        );

        when(
          () => mockRepository.getConfigById(
            'melious-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => meliousProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.error(Exception('model stream failed')));

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              aiConfigRepositoryProvider.overrideWithValue(mockRepository),
              aiConfigByTypeControllerProvider(
                AiConfigType.model,
              ).overrideWith(_ErrorAiConfigByTypeController.new),
              meliousInferenceRepositoryProvider.overrideWithValue(
                fakeMeliousRepository,
              ),
            ]),
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: ThemeData(
                useMaterial3: true,
                extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
              ),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: AvailableModelsSection(
                  providerId: 'melious-provider-id',
                  providerType: InferenceProviderType.melious,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = AppLocalizations.of(
          tester.element(find.byType(AvailableModelsSection)),
        )!;
        expect(find.text(strings.apiKeyAvailableModelsTitle), findsOneWidget);
        expect(find.text('DeepSeek V4 Pro'), findsNothing);
        expect(find.text(strings.aiConfigNoModelsAvailable), findsNothing);
        expect(
          find.text(strings.aiConfigFailedToLoadModelsGeneric),
          findsNothing,
        );
      },
    );

    testWidgets('displays known models for Gemini provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          additionalOverrides: [_geminiStaticCatalogOverride()],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Scroll to find Available Models section
      final availableModelsSection = find.text('Available Models');
      await tester.ensureVisible(availableModelsSection);
      await tester.pump();

      // Should show Gemini known models (from known_models.dart)
      // Nano Banana Pro is the first model for Gemini
      expect(
        find.textContaining('Gemini 3 Pro Image'),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('shows Added indicator for already configured models', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      // Create an existing model that matches one of the known models
      final existingModel = AiConfig.model(
        id: 'existing-model-id',
        name: 'Gemini 3 Pro Image (Nano Banana Pro)',
        providerModelId: 'models/gemini-3-pro-image-preview',
        inferenceProviderId: 'gemini-provider-id',
        createdAt: DateTime(2024, 3, 15),
        inputModalities: [Modality.text, Modality.image],
        outputModalities: [Modality.text, Modality.image],
        isReasoningModel: false,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([existingModel]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          additionalOverrides: [_geminiStaticCatalogOverride()],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Scroll to find Available Models section
      final availableModelsSection = find.text('Available Models');
      await tester.ensureVisible(availableModelsSection);
      await tester.pump();

      // Should show "Added" badge for the already configured model
      expect(find.text('Added'), findsAtLeastNWidgets(1));
    });

    testWidgets('can add a known model by tapping add button', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          additionalOverrides: [_geminiStaticCatalogOverride()],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Scroll to find Available Models section
      final availableModelsSection = find.text('Available Models');
      await tester.ensureVisible(availableModelsSection);
      await tester.pump();

      // Find and tap an add button (the circular button with add icon)
      final addButton = find.byIcon(LottiIcons.add).first;
      await tester.ensureVisible(addButton);
      await tester.pump();

      await tester.tap(addButton);
      await tester.pump();

      // Verify saveConfig was called with a new model
      verify(
        () => mockRepository.saveConfig(
          any(
            that: isA<AiConfigModel>().having(
              (m) => m.inferenceProviderId,
              'inferenceProviderId',
              'gemini-provider-id',
            ),
          ),
        ),
      ).called(1);
    });

    testWidgets(
      'renders the in-flight spinner inside the add button while saveConfig '
      'is still pending — covers the `_isAdding` branch of `_KnownModelTile` '
      'that the existing happy-path test skips by completing saveConfig '
      'synchronously',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1600);

        final geminiProvider = AiConfig.inferenceProvider(
          id: 'gemini-provider-id',
          name: 'My Gemini',
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
          apiKey: 'test-key',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        when(
          () => mockRepository.getConfigById(
            'gemini-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => geminiProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));

        // Hold saveConfig open so the tile stays in `_isAdding = true`
        // long enough for the spinner branch to render.
        final saveCompleter = Completer<void>();
        when(
          () => mockRepository.saveConfig(any()),
        ).thenAnswer((_) => saveCompleter.future);

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'gemini-provider-id',
            additionalOverrides: [_geminiStaticCatalogOverride()],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        await tester.ensureVisible(find.text('Available Models'));
        await tester.pump();

        final addButton = find.byIcon(LottiIcons.add).first;
        await tester.ensureVisible(addButton);
        await tester.pump();
        await tester.tap(addButton);
        // One pump to flush the setState that flips `_isAdding` to true.
        // The pending `saveConfig` future keeps `_isAdding` latched until
        // we complete it below, so a CircularProgressIndicator must be
        // visible somewhere in the tree at this point.
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));

        // Drain the pending future so the finally arm flips `_isAdding`
        // back to false and the spinner unmounts; otherwise the pending
        // Future would trip the framework's leak guard on teardown.
        saveCompleter.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      },
    );

    testWidgets('shows capability chips for known models', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          additionalOverrides: [_geminiStaticCatalogOverride()],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Scroll to find Available Models section
      final availableModelsSection = find.text('Available Models');
      await tester.ensureVisible(availableModelsSection);
      await tester.pump();

      // Catalog rows use the SAME capability vocabulary as installed model
      // cards (Thinking / Image recognition / Transcription) rather than the
      // old "In:/Out:" modality language — Gemini's multimodal reasoning
      // models surface all three.
      final strings = l10n(tester);
      expect(
        find.text(strings.aiCapabilityChipImageRecognition),
        findsAtLeastNWidgets(1),
      );
      expect(
        find.text(strings.aiCapabilityChipThinking),
        findsAtLeastNWidgets(1),
      );
      expect(find.textContaining('In:'), findsNothing);
    });

    testWidgets(
      'does not show Available Models for providers without known models',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1200);

        // `genericOpenAi` represents an arbitrary OpenAI-compatible
        // endpoint with no curated catalog, so it is intentionally
        // absent from `knownModelsByProvider`. The Available Models
        // section must hide entirely in that case — there's nothing
        // to quick-add.
        final customProvider = AiConfig.inferenceProvider(
          id: 'custom-provider-id',
          name: 'Custom Provider',
          baseUrl: 'https://api.custom.com',
          apiKey: 'test-key',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );

        when(
          () => mockRepository.getConfigById(
            'custom-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => customProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));

        await tester.pumpWidget(
          buildTestWidget(configId: 'custom-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Available Models'), findsNothing);
      },
    );

    // Renders AvailableModelsSection directly so the dynamic catalog can be
    // driven into specific error/data states via the fake repositories.
    Future<AppLocalizations> pumpDynamicCatalog(
      WidgetTester tester, {
      required InferenceProviderType providerType,
      required Future<List<KnownModel>> Function() result,
      List<Override> additionalOverrides = const [],
    }) async {
      await _setTestSurface(tester, height: 1200);

      final provider = AiConfig.inferenceProvider(
        id: 'dynamic-provider-id',
        name: 'Dynamic Provider',
        baseUrl: 'https://api.example/v1',
        apiKey: 'sk-dynamic-test',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: providerType,
      );

      when(
        () => mockRepository.getConfigById(
          'dynamic-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => provider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value(<AiConfig>[]));

      // Override both repositories so the override list keeps a constant shape
      // across re-pumps within a single test; only the one matching
      // [providerType] is exercised by the dynamic catalog provider.
      final isOmlx = providerType == InferenceProviderType.omlx;
      Future<List<KnownModel>> empty() async => const <KnownModel>[];

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            aiConfigRepositoryProvider.overrideWithValue(mockRepository),
            meliousInferenceRepositoryProvider.overrideWithValue(
              FakeMeliousInferenceRepository([
                if (isOmlx) empty else result,
              ]),
            ),
            omlxInferenceRepositoryProvider.overrideWithValue(
              FakeOmlxInferenceRepository([
                if (isOmlx) result else empty,
              ]),
            ),
            ...additionalOverrides,
          ]),
          child: MaterialApp(
            builder: LegacyMaterialBridge.builder,
            theme: ThemeData(
              useMaterial3: true,
              extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AvailableModelsSection(
                providerId: 'dynamic-provider-id',
                providerType: providerType,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      return AppLocalizations.of(
        tester.element(find.byType(AvailableModelsSection)),
      )!;
    }

    testWidgets(
      'a Gemini catalog failure shows the provider message, not an exception '
      'type',
      (WidgetTester tester) async {
        // Every catalog provider now reports through InferenceHttpException,
        // so Gemini gets the same readable detail Melious and oMLX always had.
        await _setTestSurface(tester, height: 1200);
        final provider = AiConfig.inferenceProvider(
          id: 'gemini-provider-id',
          name: 'Gemini',
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
          apiKey: 'test-key',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.gemini,
        );
        when(
          () => mockRepository.getConfigById(
            'gemini-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => provider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value(<AiConfig>[]));

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              aiConfigRepositoryProvider.overrideWithValue(mockRepository),
              geminiModelsRepositoryProvider.overrideWithValue(
                GeminiModelsRepository(
                  domainLogger: MockDomainLogger(),
                  httpClient: MockClient(
                    (_) async => http.Response(
                      jsonEncode({
                        'error': {'message': 'Gemini is down'},
                      }),
                      503,
                    ),
                  ),
                ),
              ),
            ]),
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: ThemeData(
                useMaterial3: true,
                extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
              ),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: AvailableModelsSection(
                  providerId: 'gemini-provider-id',
                  providerType: InferenceProviderType.gemini,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.textContaining('Gemini is down (HTTP 503)'),
          findsOneWidget,
        );
        expect(find.textContaining('InferenceHttpException'), findsNothing);
      },
    );

    testWidgets('dynamic catalog renders the detail for each error shape', (
      WidgetTester tester,
    ) async {
      final cases =
          <
            ({
              InferenceProviderType type,
              Future<List<KnownModel>> Function() result,
              String expected,
            })
          >[
            (
              type: InferenceProviderType.melious,
              result: () async => throw const InferenceHttpException(
                provider: 'Melious',
                'Rate limited',
                statusCode: 429,
              ),
              expected: 'Rate limited (HTTP 429)',
            ),
            (
              type: InferenceProviderType.omlx,
              result: () async => throw const InferenceHttpException(
                provider: 'oMLX',
                'oMLX is down',
                statusCode: 503,
              ),
              expected: 'oMLX is down (HTTP 503)',
            ),
            (
              type: InferenceProviderType.melious,
              result: () async => throw ArgumentError('bad base url'),
              expected: 'bad base url',
            ),
            (
              type: InferenceProviderType.melious,
              result: () async => throw StateError('unexpected state'),
              expected: 'unexpected state',
            ),
          ];

      for (final testCase in cases) {
        final strings = await pumpDynamicCatalog(
          tester,
          providerType: testCase.type,
          result: testCase.result,
        );

        expect(
          find.textContaining(strings.aiConfigFailedToLoadModelsGeneric),
          findsOneWidget,
        );
        expect(find.textContaining(testCase.expected), findsOneWidget);
      }
    });

    testWidgets('dynamic catalog badges exactly the models the watch holds '
        'as new', (WidgetTester tester) async {
      KnownModel listed(String id, String name) => KnownModel(
        providerModelId: id,
        name: name,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        description: '',
      );
      WatchedModel watched(String id, {required bool isNew}) => WatchedModel(
        id: id,
        name: id,
        firstSeenAt: DateTime(2026, 3),
        isNew: isNew,
      );
      final watchDb = MockSettingsDb();
      when(() => watchDb.itemByKey(modelWatchSettingsKey)).thenAnswer(
        (_) async => encodeModelWatchState({
          'dynamic-provider-id': ProviderModelWatch(
            lastCheckedAt: DateTime(2026, 3, 20),
            models: {
              'seen-model': watched('seen-model', isNew: false),
              'fresh-model': watched('fresh-model', isNew: true),
            },
          ),
          // Another provider's new model of the same id marks nothing here.
          'other-provider-id': ProviderModelWatch(
            lastCheckedAt: DateTime(2026, 3, 20),
            models: {'seen-model': watched('seen-model', isNew: true)},
          ),
        }),
      );

      final strings = await pumpDynamicCatalog(
        tester,
        providerType: InferenceProviderType.melious,
        result: () async => [
          listed('seen-model', 'Seen Model'),
          listed('fresh-model', 'Fresh Model'),
          listed('unrecorded-model', 'Unrecorded Model'),
        ],
        additionalOverrides: [settingsDbProvider.overrideWithValue(watchDb)],
      );

      expect(find.text('Seen Model'), findsOneWidget);
      expect(find.text('Unrecorded Model'), findsOneWidget);
      final badge = find.text(strings.aiModelWatchNewBadge);
      expect(badge, findsOneWidget);
      // On the fresh model's own title line.
      expect(
        tester.getCenter(badge).dy,
        moreOrLessEquals(
          tester.getCenter(find.text('Fresh Model')).dy,
          epsilon: 4,
        ),
      );
    });

    testWidgets('dynamic catalog shows no New badge while nothing is watched', (
      WidgetTester tester,
    ) async {
      final strings = await pumpDynamicCatalog(
        tester,
        providerType: InferenceProviderType.melious,
        result: () async => const [
          KnownModel(
            providerModelId: 'any-model',
            name: 'Any Model',
            inputModalities: [Modality.text],
            outputModalities: [Modality.text],
            isReasoningModel: false,
            description: '',
          ),
        ],
      );

      expect(find.text('Any Model'), findsOneWidget);
      expect(find.text(strings.aiModelWatchNewBadge), findsNothing);
    });

    testWidgets('dynamic catalog clips very long error details', (
      WidgetTester tester,
    ) async {
      await pumpDynamicCatalog(
        tester,
        providerType: InferenceProviderType.melious,
        result: () async =>
            throw InferenceHttpException(provider: 'Melious', 'x' * 400),
      );

      expect(find.textContaining('${'x' * 280}...'), findsOneWidget);
      expect(find.textContaining('x' * 281), findsNothing);
    });

    testWidgets('clearing the dynamic catalog search restores all models', (
      WidgetTester tester,
    ) async {
      await pumpDynamicCatalog(
        tester,
        providerType: InferenceProviderType.melious,
        result: () async => const [
          KnownModel(
            providerModelId: 'alpha-model',
            name: 'Alpha Model',
            inputModalities: [Modality.text],
            outputModalities: [Modality.text],
            isReasoningModel: false,
            description: 'First model.',
          ),
          KnownModel(
            providerModelId: 'beta-model',
            name: 'Beta Model',
            inputModalities: [Modality.text],
            outputModalities: [Modality.text],
            isReasoningModel: false,
            description: 'Second model.',
          ),
        ],
      );

      expect(find.text('Alpha Model'), findsOneWidget);
      expect(find.text('Beta Model'), findsOneWidget);

      final searchField = find.descendant(
        of: find.byKey(const ValueKey('dynamic-model-catalog-search')),
        matching: find.byType(TextField),
      );
      await tester.enterText(searchField, 'alpha');
      await tester.pump();

      expect(find.text('Alpha Model'), findsOneWidget);
      expect(find.text('Beta Model'), findsNothing);

      await tester.tap(find.byIcon(LottiIcons.closeCircled));
      await tester.pump();

      expect(find.text('Alpha Model'), findsOneWidget);
      expect(find.text('Beta Model'), findsOneWidget);
    });
  });

  group('AI Setup Wizard Section', () {
    testWidgets('shows AI Setup Wizard section for existing Gemini provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [geminiProvider]);

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          existingProviders: [geminiProvider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Scroll to find AI Setup Wizard section
      final aiSetupSection = find.text(strings.aiSetupWizardTitle);
      await tester.ensureVisible(aiSetupSection);
      await tester.pump();

      // Should show AI Setup Wizard section
      expect(find.text(strings.aiSetupWizardTitle), findsOneWidget);
      expect(
        find.text(
          strings.aiSetupWizardDescription(strings.aiProviderGeminiName),
        ),
        findsOneWidget,
      );
      expect(find.text(strings.aiSetupWizardRunLabel), findsOneWidget);
      expect(
        find.text(strings.aiSetupWizardCreatesOptimized),
        findsOneWidget,
      );
      expect(
        find.text(strings.aiSetupWizardSafeToRunMultiple),
        findsOneWidget,
      );
      expect(find.text(strings.aiSetupWizardRunButton), findsOneWidget);
    });

    testWidgets('shows AI Setup Wizard section for existing OpenAI provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final openAiProvider = AiConfig.inferenceProvider(
        id: 'openai-provider-id',
        name: 'My OpenAI',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.openAi,
      );

      when(
        () => mockRepository.getConfigById(
          'openai-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => openAiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [openAiProvider]);

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'openai-provider-id',
          existingProviders: [openAiProvider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Scroll to find AI Setup Wizard section
      final aiSetupSection = find.text(strings.aiSetupWizardTitle);
      await tester.ensureVisible(aiSetupSection);
      await tester.pump();

      // Should show AI Setup Wizard section for OpenAI
      expect(find.text(strings.aiSetupWizardTitle), findsOneWidget);
      expect(
        find.text(
          strings.aiSetupWizardDescription(strings.aiProviderOpenAiName),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows AI Setup Wizard section for existing Mistral provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final mistralProvider = AiConfig.inferenceProvider(
        id: 'mistral-provider-id',
        name: 'My Mistral',
        baseUrl: 'https://api.mistral.ai/v1',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.mistral,
      );

      when(
        () => mockRepository.getConfigById(
          'mistral-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => mistralProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [mistralProvider]);

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'mistral-provider-id',
          existingProviders: [mistralProvider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Scroll to find AI Setup Wizard section
      final aiSetupSection = find.text(strings.aiSetupWizardTitle);
      await tester.ensureVisible(aiSetupSection);
      await tester.pump();

      // Should show AI Setup Wizard section for Mistral
      expect(find.text(strings.aiSetupWizardTitle), findsOneWidget);
      expect(
        find.text(
          strings.aiSetupWizardDescription(strings.aiProviderMistralName),
        ),
        findsOneWidget,
      );
    });

    testWidgets('does not show AI Setup Wizard for unsupported providers', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      // OpenRouter is not in ftueSupportedProviderTypes (Ollama and
      // Anthropic now are), so it stays the truly-unsupported case.
      final openRouterProvider = AiConfig.inferenceProvider(
        id: 'openrouter-provider-id',
        name: 'My OpenRouter',
        baseUrl: 'https://openrouter.ai/api/v1',
        apiKey: 'test-openrouter-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.openRouter,
      );

      when(
        () => mockRepository.getConfigById(
          'openrouter-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => openRouterProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [openRouterProvider]);

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'openrouter-provider-id',
          existingProviders: [openRouterProvider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Should NOT show AI Setup Wizard section for OpenRouter
      expect(find.text(strings.aiSetupWizardTitle), findsNothing);
    });

    testWidgets('does not show AI Setup Wizard for new provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Should NOT show AI Setup Wizard section for new provider
      expect(find.text(strings.aiSetupWizardTitle), findsNothing);
    });

    testWidgets('Run Setup button shows confirmation dialog when tapped', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [geminiProvider]);

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          existingProviders: [geminiProvider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Scroll to find Run Setup button
      final runSetupButton = find.text(strings.aiSetupWizardRunButton);
      await tester.ensureVisible(runSetupButton);
      await tester.pump();

      // Tap the Run Setup button. The new preview modal opens via a
      // wolt-modal-sheet; pump explicitly to drive its route transition
      // since the sheet's barrier animation never settles fully.
      await tester.tap(runSetupButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // The redesigned preview modal opens with the connected banner.
      expect(find.textContaining('Gemini connected'), findsOneWidget);
      expect(find.text('Accept & finish'), findsOneWidget);
    });

    testWidgets(
      'Run Setup -> Accept & finish -> Start using AI runs the full FTUE '
      'workflow, persists models and clears the running spinner',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1600);

        final geminiProvider = AiConfig.inferenceProvider(
          id: 'gemini-provider-id',
          name: 'My Gemini',
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
          apiKey: 'test-key',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        // Capture every persisted config so we can assert the FTUE
        // workflow (driven via the `_AiSetupSection` Run Setup button)
        // actually wrote models to the repository.
        final savedConfigs = <AiConfig>[];
        when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
          savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
          return Future.value();
        });
        when(
          () => mockRepository.getConfigById(
            'gemini-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => geminiProvider);
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));
        when(
          () => mockRepository.getConfigsByType(
            AiConfigType.model,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
        );
        when(
          () => mockRepository.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => [geminiProvider]);

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'gemini-provider-id',
            existingProviders: [geminiProvider],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);

        // Open the FTUE preview from the `_AiSetupSection` Run Setup button.
        final runSetupButton = find.text(strings.aiSetupWizardRunButton);
        await tester.ensureVisible(runSetupButton);
        await tester.pump();
        await tester.tap(runSetupButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // Confirm the preview -> drives `runFtueSetupForType` -> result modal.
        // The sheet's barrier animation never settles fully, so pump the
        // route transition explicitly instead of `pumpAndSettle`.
        expect(find.text('Accept & finish'), findsOneWidget);
        await tester.tap(find.text('Accept & finish'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // Result modal lands on the "Start using AI" CTA.
        expect(find.text('Start using AI'), findsOneWidget);

        // Tapping it returns `AiProviderSetupResultAction.startUsingAi`,
        // which exits the workflow (popAiSettingsDetail is a no-op on the
        // root MaterialApp.home test surface) and runs the `finally`
        // block that clears `_isRunning`.
        await tester.tap(find.text('Start using AI'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // The workflow actually created Gemini models in the repository.
        final modelsCreated = savedConfigs.whereType<AiConfigModel>().length;
        expect(modelsCreated, greaterThan(0));

        // The result modal is gone and the spinner is cleared: the button
        // is back to its idle "Run Setup" label, not "Running…".
        expect(find.text('Start using AI'), findsNothing);
        expect(find.text(strings.aiSetupWizardRunButton), findsOneWidget);
        expect(find.text(strings.aiSetupWizardRunningButton), findsNothing);
      },
    );

    // Note: a separate 'displays all localized strings correctly' test was
    // removed — it pumped the identical Gemini provider with the same mocks
    // and asserted the same wizard strings as 'shows AI Setup Wizard section
    // for existing Gemini provider' above. Its one unique assertion
    // (aiSetupWizardCreatesOptimized) was folded into that test.

    testWidgets('shows Running state while setup is in progress', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1600);

      final geminiProvider = AiConfig.inferenceProvider(
        id: 'gemini-provider-id',
        name: 'My Gemini',
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
        apiKey: 'test-key',
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      when(
        () => mockRepository.getConfigById(
          'gemini-provider-id',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => geminiProvider);
      when(
        () => mockRepository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [geminiProvider]);

      await tester.pumpWidget(
        buildTestWidget(
          configId: 'gemini-provider-id',
          existingProviders: [geminiProvider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final strings = l10n(tester);

      // Scroll to find Run Setup button and verify initial state
      final runSetupButton = find.text(strings.aiSetupWizardRunButton);
      await tester.ensureVisible(runSetupButton);
      await tester.pump();

      // Button should show "Run Setup" initially
      expect(find.text(strings.aiSetupWizardRunButton), findsOneWidget);
      expect(find.text(strings.aiSetupWizardRunningButton), findsNothing);
    });
  });

  group('AI Setup Wizard failure', () {
    testWidgets(
      'a failing provider lookup surfaces an error toast and returns the '
      'Run Setup button to idle instead of escaping the tap handler',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1600);
        final geminiProvider = AiConfig.inferenceProvider(
          id: 'gemini-provider-id',
          name: 'My Gemini',
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
          apiKey: 'test-key',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.gemini,
        );
        var lookupFails = false;
        when(
          () => mockRepository.getConfigById(
            'gemini-provider-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async {
          if (lookupFails) throw StateError('database closed');
          return geminiProvider;
        });
        when(
          () => mockRepository.watchConfigsByType(AiConfigType.model),
        ).thenAnswer((_) => Stream.value([]));

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'gemini-provider-id',
            existingProviders: [geminiProvider],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        final runSetupButton = find.text(strings.aiSetupWizardRunButton);
        await tester.ensureVisible(runSetupButton);
        await tester.pump();

        lookupFails = true;
        await tester.tap(runSetupButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.text(strings.commonError), findsOneWidget);
        expect(find.textContaining('Gemini connected'), findsNothing);
        expect(find.text(strings.aiSetupWizardRunButton), findsOneWidget);
        expect(find.text(strings.aiSetupWizardRunningButton), findsNothing);
      },
    );
  });

  group('New Provider FTUE Flow', () {
    testWidgets('shows prompt setup dialog after saving new OpenAI provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // Track saved configs to return dynamically created models
      final savedConfigs = <AiConfig>[];
      when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
        savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
        return Future.value();
      });
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.model,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
      );

      // V5 create flow seeds OpenAI via `preselectedType`.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.openAi),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Fill required fields
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'My OpenAI',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your API key'),
        'test-openai-key',
      );
      await tester.pump();

      // Scroll to save button and tap (create-mode footer label).
      final strings = l10n(tester);
      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();

      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Prepopulation seeds every known OpenAI model on addConfig, so
      // the FTUE preview is skipped and the result modal opens directly.
      expect(find.textContaining('OpenAI is connected'), findsOneWidget);
      expect(find.text('Start using AI'), findsOneWidget);
    });

    testWidgets('shows prompt setup dialog after saving new Mistral provider', (
      WidgetTester tester,
    ) async {
      await _setTestSurface(tester, height: 1200);

      // Track saved configs to return dynamically created models
      final savedConfigs = <AiConfig>[];
      when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
        savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
        return Future.value();
      });
      when(
        () => mockRepository.getConfigsByType(
          AiConfigType.model,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
      );

      // V5 create flow seeds Mistral via `preselectedType`.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.mistral),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Fill required fields
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter a friendly name'),
        'My Mistral',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your API key'),
        'test-mistral-key',
      );
      await tester.pump();

      // Scroll to save button and tap (create-mode footer label).
      final strings = l10n(tester);
      final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
      await tester.ensureVisible(saveButton);
      await tester.pump();

      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Prepopulation seeds every known Mistral model on addConfig, so
      // the FTUE preview is skipped and the result modal opens directly.
      expect(find.textContaining('Mistral is connected'), findsOneWidget);
      expect(find.text('Start using AI'), findsOneWidget);
    });

    testWidgets(
      'creates models for OpenAI when user confirms in setup dialog',
      (WidgetTester tester) async {
        await _setTestSurface(tester, height: 1200);

        // Track saved configs to return dynamically created models
        final savedConfigs = <AiConfig>[];
        when(() => mockRepository.saveConfig(any())).thenAnswer((invocation) {
          savedConfigs.add(invocation.positionalArguments[0] as AiConfig);
          return Future.value();
        });
        when(
          () => mockRepository.getConfigsByType(
            AiConfigType.model,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => savedConfigs.whereType<AiConfigModel>().toList(),
        );

        // V5 create flow seeds OpenAI via `preselectedType`.
        await tester.pumpWidget(
          buildTestWidget(preselectedType: InferenceProviderType.openAi),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Fill fields
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter a friendly name'),
          'My OpenAI',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter your API key'),
          'test-key',
        );
        await tester.pump();

        // Save (create-mode footer label).
        final strings = l10n(tester);
        final saveButton = find.text(strings.aiProviderConnectSaveAndContinue);
        await tester.ensureVisible(saveButton);
        await tester.pump();

        await tester.tap(saveButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Prepopulation seeds every known OpenAI model on addConfig, so
        // the FTUE preview is skipped and the result modal opens directly.
        expect(find.text('Start using AI'), findsOneWidget);
        await tester.tap(find.text('Start using AI'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Verify models were created and no prompts
        final modelsCreated = savedConfigs.whereType<AiConfigModel>().length;
        expect(modelsCreated, equals(openaiModels.length));
        final promptsCreated = savedConfigs.whereType<AiConfigPrompt>().length;
        expect(promptsCreated, equals(0));
      },
    );
  });

  /// Modular coverage for the save-error toast branch added to
  /// `handleSave`. Before this branch landed, a thrown
  /// `addConfig` / `updateConfig` would silently snap the spinner off
  /// without telling the user anything went wrong.
  group('Save error handling', () {
    testWidgets(
      'surfaces the localised commonError toast and clears the saving '
      'spinner when saveConfig throws on a NEW provider — covers the '
      'try/catch branch in handleSave',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        when(
          () => mockRepository.saveConfig(any()),
        ).thenThrow(Exception('write failed'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Make a valid OpenAI provider so the form is dirty + valid.
        final strings = l10n(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
          'My Provider',
        );
        await tester.pump();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'https://api.example.com'),
          'https://api.example.com/v1',
        );
        await tester.pump();
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyInputHint),
          'sk-secret',
        );
        await tester.pump();

        // Create-mode primary action is "Save & continue" — wired
        // straight to `handleSave`, the same entry point the legacy
        // FormBottomBar used. Tapping it must still surface the
        // commonError toast on a write failure.
        final saveLabel = find.text(strings.aiProviderConnectSaveAndContinue);
        await tester.ensureVisible(saveLabel);
        await tester.tap(saveLabel);
        await tester.pump();
        // Drain the awaited future so the catch + finally fire.
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Toast text comes from `commonError` — assert it landed in
        // the tree. Different toast implementations expose the title
        // through SemanticsNode or as a Text widget; checking by text
        // is sufficient because the bench fakes the messenger.
        expect(find.text(strings.commonError), findsAtLeastNWidgets(1));
        // The form is back to "not saving" (the spinner cleared).
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'surfaces the localised commonError toast when updateConfig throws '
      'on an EXISTING provider — covers the same catch arm via the '
      'edit-flow branch (configId != null)',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        when(
          () => mockRepository.saveConfig(any()),
        ).thenThrow(Exception('update failed'));

        await tester.pumpWidget(
          buildTestWidget(configId: 'test-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        // Dirty the existing provider so save becomes enabled.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Test Provider'),
          'Renamed Provider',
        );
        await tester.pump();

        await tester.ensureVisible(find.text('Save'));
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text(strings.commonError), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'forwards the failure to LoggingService.captureException with the '
      '`.add` subDomain on a NEW provider — covers the inner try arm '
      '(success path through the LoggingService call) that the existing '
      'save-error tests skip because they leave LoggingService '
      'unregistered',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        final mockDomainLogger = MockDomainLogger();
        // Registered into the per-test scope pushed in setUp.
        getIt.registerSingleton<DomainLogger>(mockDomainLogger);

        when(
          () => mockRepository.saveConfig(any()),
        ).thenThrow(Exception('boom'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
          'My Provider',
        );
        await tester.pump();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'https://api.example.com'),
          'https://api.example.com/v1',
        );
        await tester.pump();
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyInputHint),
          'sk-secret',
        );
        await tester.pump();

        // Create-mode primary action label.
        final saveLabel = find.text(strings.aiProviderConnectSaveAndContinue);
        await tester.ensureVisible(saveLabel);
        await tester.tap(saveLabel);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'INFERENCE_PROVIDER_EDIT_PAGE.handleSave.add',
          ),
        ).called(1);
      },
    );

    testWidgets(
      'forwards the failure to LoggingService.captureException with the '
      '`.update` subDomain on an EXISTING provider — same ternary branch, '
      'opposite arm',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        final mockDomainLogger = MockDomainLogger();
        // Registered into the per-test scope pushed in setUp.
        getIt.registerSingleton<DomainLogger>(mockDomainLogger);

        when(
          () => mockRepository.saveConfig(any()),
        ).thenThrow(Exception('boom'));

        await tester.pumpWidget(
          buildTestWidget(configId: 'test-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Test Provider'),
          'Renamed Provider',
        );
        await tester.pump();

        await tester.ensureVisible(find.text('Save'));
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'INFERENCE_PROVIDER_EDIT_PAGE.handleSave.update',
          ),
        ).called(1);
      },
    );
  });

  /// Modular coverage for the read-only `_ProviderTypeField` widget
  /// added to fix the per-build `TextEditingController` leak. The field
  /// is private, so we exercise it through the public form: tapping the
  /// read-only field has to open the provider-type modal, the rendered
  /// value has to track the form state's localised display name, and
  /// the field has to expose a Semantics button (no
  /// `TextEditingController` is used internally).
  group('Provider type read-only field', () {
    testWidgets(
      'tapping the field opens the provider type selection modal — the '
      'GestureDetector wrap was replaced with an InkWell on the styled '
      'box, but the tap behavior must remain identical. `_ProviderTypeField` '
      'is only rendered in EDIT mode (v5 create-flow commits to the type '
      'picked in the pick-provider modal), so the harness seeds `configId` '
      'to exercise the edit-mode chrome where the field still lives.',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        await tester.pumpWidget(
          buildTestWidget(configId: 'test-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Tap the field's dropdown caret — the only tap target inside
        // `_ProviderTypeField` that opens the picker.
        await tester.tap(
          find.ancestor(
            of: find.byIcon(LottiIcons.chevronDown),
            matching: find.byType(InkWell),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // The provider-type selection modal exposes "Anthropic Claude"
        // (the localised display name) as a list row that is only
        // present when the modal is open. Picked rather than OpenAI
        // because the seeded test provider is OpenAI — the OpenAI row
        // would otherwise be ambiguous with the field's current value.
        final strings = l10n(tester);
        expect(
          find.text(strings.aiProviderAnthropicName),
          findsAtLeastNWidgets(1),
        );
      },
    );

    testWidgets(
      'renders the localised provider type display name as the field '
      'value and the matching provider icon as the leading affordance',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        await tester.pumpWidget(
          buildTestWidget(configId: 'test-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        // Field label (caption) and value (provider display name).
        expect(find.text(strings.apiKeyProviderTypeLabel), findsOneWidget);
        expect(
          find.text(strings.aiProviderOpenAiName),
          findsAtLeastNWidgets(1),
        );
      },
    );

    testWidgets(
      'surfaces a Semantics button for the field so accessibility tools '
      'can announce + activate the type picker — the InkWell-based '
      'replacement must not regress on a11y. Edit mode (configId set) is '
      'where `_ProviderTypeField` still renders after the v5 create-mode '
      'rewrite.',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        await tester.pumpWidget(
          buildTestWidget(configId: 'test-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        // The field annotates itself with `Semantics(button: true,
        // label: <Provider Type>, value: <display name>)` so screen
        // readers can announce + activate the type picker. We assert
        // the field's Semantics widget is in the tree with the right
        // properties.
        final semanticsWidgets = tester
            .widgetList<Semantics>(find.byType(Semantics))
            .where(
              (s) =>
                  s.properties.label == strings.apiKeyProviderTypeLabel &&
                  s.properties.button == true,
            )
            .toList();
        expect(semanticsWidgets, hasLength(1));
        // The seeded `testProvider` is openAi → the field's value is
        // the localised OpenAI name.
        expect(
          semanticsWidgets.first.properties.value,
          strings.aiProviderOpenAiName,
        );
      },
    );

    testWidgets(
      'does NOT allocate a TextEditingController per build — the field is '
      'a styled InkWell, not an AbsorbPointer(AiTextField(controller: '
      'TextEditingController(...))) — exercising the prior leaky pattern '
      'would surface as a TextField widget in the tree, so this guard '
      'asserts no TextField appears inside the field. Runs in EDIT mode '
      'because `_ProviderTypeField` is no longer rendered in the v5 '
      'create chrome.',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        await tester.pumpWidget(
          buildTestWidget(configId: 'test-provider-id'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        // The provider-type label sits inside the field, so we walk up
        // to its enclosing Semantics widget and assert the descendants
        // do not contain a Material `TextField` — the leaky pattern.
        final fieldRoot = find.ancestor(
          of: find.text(strings.apiKeyProviderTypeLabel),
          matching: find.byType(Semantics),
        );
        expect(fieldRoot, findsAtLeastNWidgets(1));
        expect(
          find.descendant(
            of: fieldRoot.first,
            matching: find.byType(TextField),
          ),
          findsNothing,
        );
      },
    );
  });

  /// Coverage for the create-mode draft path. `handleSaveDraft` is a
  /// separate branch from `handleSave` — it persists a partially-filled
  /// config (display name + preselected provider type), surfaces a
  /// success toast, and skips the FTUE workflow. The error arm reuses
  /// the same try/catch shape as `handleSave` and must surface the
  /// localised common-error toast when `addConfig` throws.
  group('Save as draft', () {
    testWidgets(
      'persists the draft config and surfaces the success toast when '
      'the user fills the display name and taps Save as draft',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
          'Draft Provider',
        );
        await tester.pump();

        final draftButton = find.text(strings.aiProviderConnectSaveAsDraft);
        await tester.ensureVisible(draftButton);
        await tester.tap(draftButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Draft path must reach the repository at least once (one call
        // for the provider, additional calls for any pre-populated
        // known models — we only assert "at least once" so future
        // pre-population changes don't churn this test).
        verify(() => mockRepository.saveConfig(any())).called(greaterThan(0));
        expect(
          find.text(strings.aiProviderConnectSavedAsDraftToast),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'surfaces the localised commonError toast when addConfig throws — '
      'covers the try/catch arm in handleSaveDraft, mirroring the '
      'existing handleSave error tests',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        when(
          () => mockRepository.saveConfig(any()),
        ).thenThrow(Exception('draft boom'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
          'Draft Provider',
        );
        await tester.pump();

        final draftButton = find.text(strings.aiProviderConnectSaveAsDraft);
        await tester.ensureVisible(draftButton);
        await tester.tap(draftButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text(strings.commonError), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'forwards the failure to LoggingService.captureException with the '
      '`handleSaveDraft` subDomain when addConfig throws — covers the '
      'logging arm distinct from `handleSave.add`/`handleSave.update`',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        final mockDomainLogger = MockDomainLogger();
        // Registered into the per-test scope pushed in setUp.
        getIt.registerSingleton<DomainLogger>(mockDomainLogger);

        when(
          () => mockRepository.saveConfig(any()),
        ).thenThrow(Exception('draft boom'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, strings.apiKeyDisplayNameHint),
          'Draft Provider',
        );
        await tester.pump();

        final draftButton = find.text(strings.aiProviderConnectSaveAsDraft);
        await tester.ensureVisible(draftButton);
        await tester.tap(draftButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'INFERENCE_PROVIDER_EDIT_PAGE.handleSaveDraft',
          ),
        ).called(1);
      },
    );
  });

  /// Every create-mode back affordance pops a pushed editor or routes a
  /// desktop detail slot back to the provider list when there is no stack.
  group('Create-mode back affordances', () {
    final targets = <String, Finder Function(AppLocalizations)>{
      'app bar chevron': (_) => find.byIcon(LottiIcons.chevronLeft),
      'Back to providers': (strings) =>
          find.text(strings.aiProviderConnectBackToProviders),
      'Choose provider': (strings) => find.ancestor(
        of: find.text(strings.aiProviderConnectStepChoose),
        matching: find.byType(InkWell),
      ),
    };
    for (final target in targets.entries) {
      for (final pushed in [true, false]) {
        testWidgets(
          '${target.key} ${pushed ? 'pops to the previous route' : 'beams to the provider list'}',
          (tester) async {
            await _setTestSurface(tester, height: 1200);
            final observer = _PopTrackingNavigatorObserver();
            final beamedPaths = <String>[];
            nav_service.beamToNamedOverride = beamedPaths.add;
            addTearDown(() => nav_service.beamToNamedOverride = null);

            await tester.pumpWidget(
              buildTestWidget(
                openFromRoute: pushed,
                navigatorObservers: [observer],
              ),
            );
            if (pushed) {
              await tester.tap(
                find.byKey(const ValueKey('open-provider-editor')),
              );
            }
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pump(const Duration(milliseconds: 100));
            expect(observer.popCount, 0);
            expect(beamedPaths, isEmpty);

            final back = target.value(l10n(tester));
            await tester.ensureVisible(back);
            await tester.tap(back);
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
            await tester.pump();

            expect(observer.popCount, pushed ? 1 : 0);
            expect(beamedPaths, pushed ? isEmpty : [aiSettingsParentRoute]);
            if (pushed) {
              expect(find.byType(InferenceProviderEditPage), findsNothing);
              expect(
                find.byKey(const ValueKey('open-provider-editor')),
                findsOneWidget,
              );
            }
          },
        );
      }
    }

    testWidgets(
      'narrow viewports drop the breadcrumb row and still render the '
      'Choose provider step — the mobile branch of '
      '_AddProviderStepIndicator that renders the step as plain text '
      '(the wide test exercises the InkWell branch)',
      (tester) async {
        // `setSurfaceSize` alone sets physical size; we also need to
        // pin `devicePixelRatio` to 1 so `MediaQuery.sizeOf` reports
        // logical width 400 (otherwise the default 3.0 ratio surfaces
        // 1200 logical px and the wide branch is mistakenly entered).
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        expect(
          find.text(strings.aiProviderConnectStepChoose),
          findsOneWidget,
        );
        // Breadcrumbs row is hidden on narrow surfaces — the settings
        // root crumb must be absent so the build skips the wide-only
        // breadcrumb subtree.
        expect(
          find.text(strings.settingsTreeRootCrumb),
          findsNothing,
        );
      },
    );

    testWidgets(
      "error state surfaces the localised 'Go Back' button and tapping "
      "it does not crash — covers _buildErrorState's DesignSystemButton "
      'onPressed callback',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        when(
          () => mockRepository.getConfigById(
            'error-id',
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenThrow(Exception('Failed to load'));

        await tester.pumpWidget(buildTestWidget(configId: 'error-id'));
        // Genuine settle: the throwing provider only surfaces its error
        // state through settle-style pumping (riverpod retry scheduling).
        await tester.pumpAndSettle();

        final goBack = find.text('Go Back');
        expect(goBack, findsOneWidget);

        // The page is the home root (canPop == false), so the back
        // affordance must fall through to the beam path — capture it.
        final beamedPaths = <String>[];
        nav_service.beamToNamedOverride = beamedPaths.add;
        addTearDown(() => nav_service.beamToNamedOverride = null);

        await tester.tap(goBack);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(beamedPaths, [aiSettingsParentRoute]);
        expect(find.byType(InferenceProviderEditPage), findsOneWidget);
      },
    );
  });

  /// Coverage for the API-key hint link launcher added to `_FlatField`.
  /// The console-URL hint is rendered as a `Semantics(link: true)`
  /// `InkWell` whose tap invokes `url_launcher` with the provider's
  /// console URL — `aiProviderKeyConsoleUrl` stores bare hosts, so the
  /// launcher prepends `https://` before opening. The pick-provider
  /// modal must commit an OpenAI selection so the API-key hint with the
  /// `platform.openai.com` URL is rendered (genericOpenAi has no
  /// console URL).
  group('API key hint link launch', () {
    late MockUrlLauncher mockUrlLauncher;
    late UrlLauncherPlatform originalInstance;

    setUp(() {
      originalInstance = UrlLauncherPlatform.instance;
      mockUrlLauncher = MockUrlLauncher();
      UrlLauncherPlatform.instance = mockUrlLauncher;
      registerFallbackValue(const LaunchOptions());
    });

    tearDown(() {
      UrlLauncherPlatform.instance = originalInstance;
    });

    Future<void> pumpWithOpenAiSelection(WidgetTester tester) async {
      await _setTestSurface(tester, height: 1200);

      // Seed an OpenAI provider so the form lands in EDIT mode where the
      // provider-type modal can be opened to retarget the create flow.
      // We use the create flow directly via preselectedType so the
      // API-key console hint is rendered with the OpenAI URL.
      await tester.pumpWidget(
        buildTestWidget(preselectedType: InferenceProviderType.openAi),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets(
      'tapping the API-key console hint launches the provider URL with '
      '`https://` prepended via the platform interface',
      (tester) async {
        when(
          () => mockUrlLauncher.launchUrl(any(), any()),
        ).thenAnswer((_) async => true);

        await pumpWithOpenAiSelection(tester);

        final strings = l10n(tester);
        final hint = find.text(
          strings.aiProviderConnectKeyHelperLink('platform.openai.com'),
        );
        expect(hint, findsOneWidget);

        // The hint Text is wrapped in an InkWell — that's the tap target
        // bound to the URL launcher. Drilling to the ancestor InkWell so
        // the test reflects the production hit-region.
        await tester.tap(
          find.ancestor(of: hint, matching: find.byType(InkWell)).first,
        );
        await tester.pump();

        verify(
          () => mockUrlLauncher.launchUrl('https://platform.openai.com', any()),
        ).called(1);
      },
    );

    testWidgets(
      'pressing Primary+S invokes the shared save command when the form is '
      'valid',
      (tester) async {
        await _setTestSurface(tester, height: 1200);

        when(
          () => mockUrlLauncher.launchUrl(any(), any()),
        ).thenAnswer((_) async => true);

        await tester.pumpWidget(buildTestWidget(configId: 'test-provider-id'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Dirty the field so the form remains valid + dirty after the
        // shortcut fires (the save handler short-circuits when the form
        // isn't valid).
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Test Provider'),
          'Renamed Provider',
        );
        await tester.pump();

        final fieldContext = tester.element(
          find.widgetWithText(TextFormField, 'Renamed Provider'),
        );
        final controller = AppCommandControllerProvider.of(fieldContext);
        expect(controller.isAvailable(fieldContext, AppCommandId.save), isTrue);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        verify(() => mockRepository.saveConfig(any())).called(greaterThan(0));
      },
    );

    testWidgets(
      'focusApiKey: true gives the API key field primary focus',
      (tester) async {
        await _setTestSurface(tester, height: 600);

        when(
          () => mockUrlLauncher.launchUrl(any(), any()),
        ).thenAnswer((_) async => true);

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'test-provider-id',
            focusApiKey: true,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final apiKeyField = find.widgetWithText(TextFormField, 'test-key-123');
        expect(apiKeyField, findsOneWidget);

        final editable = find.descendant(
          of: apiKeyField,
          matching: find.byType(EditableText),
        );
        expect(editable, findsOneWidget);
        expect(
          tester.widget<EditableText>(editable).focusNode.hasPrimaryFocus,
          isTrue,
        );
      },
    );

    testWidgets(
      'edit-mode Cancel returns to the previous route',
      (tester) async {
        await _setTestSurface(tester, height: 1200);
        final navigatorObserver = _PopTrackingNavigatorObserver();

        await tester.pumpWidget(
          buildTestWidget(
            configId: 'test-provider-id',
            openFromRoute: true,
            navigatorObservers: [navigatorObserver],
          ),
        );
        await tester.tap(find.byKey(const ValueKey('open-provider-editor')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(InferenceProviderEditPage), findsOneWidget);

        final cancel = find.text('Cancel');
        expect(cancel, findsOneWidget);
        await tester.tap(cancel);
        await tester.pump();
        expect(navigatorObserver.popCount, 1);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();

        expect(find.byType(InferenceProviderEditPage), findsNothing);
        expect(
          find.byKey(const ValueKey('open-provider-editor')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'the link hint exposes Semantics(link: true) so screen readers '
      'announce it as a link, not a plain caption',
      (tester) async {
        when(
          () => mockUrlLauncher.launchUrl(any(), any()),
        ).thenAnswer((_) async => true);

        await pumpWithOpenAiSelection(tester);

        final strings = l10n(tester);
        final hint = find.text(
          strings.aiProviderConnectKeyHelperLink('platform.openai.com'),
        );
        expect(hint, findsOneWidget);

        final linkSemantics = tester
            .widgetList<Semantics>(
              find.ancestor(of: hint, matching: find.byType(Semantics)),
            )
            .where((s) => s.properties.link == true)
            .toList();
        expect(linkSemantics, isNotEmpty);
      },
    );
  });

  group('Live connection verifier — strip rendering + wiring', () {
    // Override the verifier's probe registry so we never touch the
    // network. Each test seeds the probe with the state it wants the
    // strip to render — verified / failed http / failed network /
    // checking (delayed) — and the controller's real `verify()` lands
    // the canned state in Riverpod.
    List<Override> verifierOverridesFor({required _RecordingProbe probe}) =>
        withServiceOverrides([
          connectionProbeRegistryProvider.overrideWithValue(
            <InferenceProviderType, ConnectionProbe>{
              InferenceProviderType.openAi: probe,
            },
          ),
          // Cheap MockClient — never invoked because the fake probe
          // short-circuits before reaching it, but the verifier
          // requires *some* client factory.
          connectionVerifierClientProvider.overrideWithValue(_NoopClient.new),
          connectionVerifierTimeoutProvider.overrideWithValue(
            const Duration(milliseconds: 200),
          ),
        ]);

    // Drive the page to a state where the API-key field is rendered
    // (create mode with a preselected type) and type a key so the
    // debounce timer schedules a probe.
    Future<void> typeApiKeyAndFlushDebounce(
      WidgetTester tester, {
      String key = 'sk-test',
    }) async {
      // The API-key field is the second TextField in the create chrome
      // (after Display name). The hint text is the only stable handle
      // since both fields share the same Material layout.
      final strings = l10n(tester);
      final apiKeyField = find.widgetWithText(
        TextField,
        strings.apiKeyInputHint,
      );
      expect(apiKeyField, findsOneWidget);
      await tester.enterText(apiKeyField, key);
      // Advance past the 600 ms debounce so the verifier fires.
      await tester.pump(const Duration(milliseconds: 700));
      // Let the probe future complete + the rebuild settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets(
      'Checking state renders a spinner + the localised checking '
      'label — proves the strip dispatches to the in-flight branch '
      'while the probe is awaiting',
      (tester) async {
        // A probe that never completes leaves the controller in
        // Checking. We pump just past the debounce but NOT through
        // the probe's future so the Checking state is visible.
        final probe = _RecordingProbe.delayed();
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final strings = l10n(tester);
        final apiKeyField = find.widgetWithText(
          TextField,
          strings.apiKeyInputHint,
        );
        await tester.enterText(apiKeyField, 'sk-test');
        // Past the debounce, before the (forever-pending) probe future
        // resolves.
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump();
        expect(probe.calls, 1);
        expect(
          find.text(strings.aiProviderConnectionCheckingLabel),
          findsOneWidget,
        );
        expect(find.byType(CircularProgressIndicator), findsWidgets);
        // Resolve so the test tear-down doesn't trip on pending timers.
        probe.completeWith(const ConnectionCheckIdle());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Idle renders SizedBox.shrink — the strip vanishes entirely.
        expect(
          find.text(strings.aiProviderConnectionCheckingLabel),
          findsNothing,
        );
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'Verified state renders the success title + a model-count + '
      'latency subtitle so the user can see at a glance that the key '
      'works AND how snappy the provider is',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckVerified(
            modelCount: 12,
            latency: Duration(milliseconds: 42),
          ),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);

        final strings = l10n(tester);
        expect(probe.calls, 1);
        expect(
          find.text(strings.aiProviderConnectionVerifiedTitle),
          findsOneWidget,
        );
        // The subtitle is a plural template — assert on the rendered
        // text rather than the raw template so the assertion stays
        // honest about what the user actually sees.
        expect(
          find.text(strings.aiProviderConnectionVerifiedSubtitle(12, 42)),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FailedHttp state renders the localised failure title with the '
      'provider display name interpolated AND the HTTP status + '
      'provider message in the detail subtitle',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckFailedHttp(
            status: 401,
            message: 'Invalid API key',
          ),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);

        final strings = l10n(tester);
        expect(
          find.text(
            strings.aiProviderConnectionFailedTitle(
              strings.aiProviderOpenAiName,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            strings.aiProviderConnectionFailedHttpDetail(
              401,
              'Invalid API key',
            ),
          ),
          findsOneWidget,
        );
        // The retry button is rendered (separate from the verified
        // strip's Re-test button).
        expect(
          find.text(strings.aiProviderConnectionRetryButton),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FailedNetwork state renders the same failure title shape, with '
      'the network error message interpolated into the detail row '
      '(no HTTP code, since there was no response)',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckFailedNetwork(message: 'Request timed out'),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);

        final strings = l10n(tester);
        expect(
          find.text(
            strings.aiProviderConnectionFailedTitle(
              strings.aiProviderOpenAiName,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            strings.aiProviderConnectionFailedNetworkDetail(
              'Request timed out',
            ),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FailedNetwork.timeout renders the localized "Request timed out" '
      'detail — covers the timeout arm of the failure-code switch in '
      '_ConnectionStatusStrip (distinct from the raw-network arm)',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckFailedNetwork(
            message: '',
            code: ConnectionFailureCode.timeout,
          ),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);

        final strings = l10n(tester);
        expect(
          find.text(strings.aiProviderConnectionFailedTimeoutDetail),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FailedNetwork.invalidBaseUrl renders the localized invalid-URL '
      'hint — covers the invalidBaseUrl switch arm so the user sees the '
      'shape-explaining line instead of a raw FormatException message',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckFailedNetwork(
            message: '',
            code: ConnectionFailureCode.invalidBaseUrl,
          ),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);

        final strings = l10n(tester);
        expect(
          find.text(strings.aiProviderConnectionFailedInvalidBaseUrlDetail),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FailedNetwork.badResponseShape renders the localized "Unexpected '
      'response shape: {type}" detail with the runtime type interpolated '
      '— covers the badResponseShape switch arm',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckFailedNetwork(
            message: 'String',
            code: ConnectionFailureCode.badResponseShape,
          ),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);

        final strings = l10n(tester);
        expect(
          find.text(
            strings.aiProviderConnectionFailedBadResponseDetail('String'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'typing in the API-key field debounces the probe — the first '
      'keystroke does NOT fire immediately, only after the 600 ms '
      'debounce window elapses without a fresh keystroke',
      (tester) async {
        final probe = _RecordingProbe.fixed(const ConnectionCheckIdle());
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final strings = l10n(tester);
        final apiKeyField = find.widgetWithText(
          TextField,
          strings.apiKeyInputHint,
        );
        await tester.enterText(apiKeyField, 'sk-');
        // 300 ms in: still inside the debounce window, no probe yet.
        await tester.pump(const Duration(milliseconds: 300));
        expect(probe.calls, 0);
        // Cross the 600 ms threshold.
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(probe.calls, 1);
      },
    );

    testWidgets(
      'tapping Re-test on a failed strip fires the verifier '
      'immediately (no debounce) — the user has explicitly asked, so '
      'the spinner snaps back on right away',
      (tester) async {
        final probe = _RecordingProbe.fixed(
          const ConnectionCheckFailedNetwork(message: 'Request timed out'),
        );
        await tester.pumpWidget(
          buildTestWidget(
            preselectedType: InferenceProviderType.openAi,
            additionalOverrides: verifierOverridesFor(probe: probe),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await typeApiKeyAndFlushDebounce(tester);
        expect(probe.calls, 1);

        final strings = l10n(tester);
        final retry = find.text(strings.aiProviderConnectionRetryButton);
        await tester.ensureVisible(retry);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(retry);
        // Process the tap WITHOUT advancing time — the retry handler
        // must fire the probe synchronously, no 600 ms debounce wait.
        await tester.pump();
        expect(probe.calls, 2);
        // And critically: no extra probe should fire later (would
        // signal an accidental debounce reintroduction).
        await tester.pump(const Duration(milliseconds: 700));
        expect(probe.calls, 2);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      },
    );
  });
}

/// Fake `ConnectionProbe` for widget tests — records call counts and
/// either returns a canned state synchronously (`.fixed`) or holds the
/// future open until `completeWith` is called (`.delayed`, for the
/// Checking-state test that needs to observe the in-flight branch).

class _RecordingProbe implements ConnectionProbe {
  new _({this.fixedResult, this.delayed = false});

  new fixed(ConnectionCheckState result) : this._(fixedResult: result);

  new delayed() : this._(delayed: true);

  final ConnectionCheckState? fixedResult;
  final bool delayed;
  int calls = 0;
  Completer<ConnectionCheckState>? _pending;

  @override
  Future<ConnectionCheckState> probe({
    required Uri baseUri,
    required String apiKey,
    required Duration timeout,
    required http.Client client,
  }) {
    calls++;
    if (fixedResult != null) {
      return Future.syncValue(fixedResult!);
    }
    _pending = Completer<ConnectionCheckState>();
    return _pending!.future;
  }

  void completeWith(ConnectionCheckState state) {
    _pending?.complete(state);
  }
}

/// Trivial `http.Client` placeholder so the verifier's client-factory
/// dependency resolves. The fake probe short-circuits before this is
/// ever invoked.
class _NoopClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    throw UnimplementedError('_NoopClient.send should not be invoked');
  }
}
