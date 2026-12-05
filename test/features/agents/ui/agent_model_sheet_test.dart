import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/agent_model_sheet.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/ui/widgets/inference_selection_rows.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_utils/material_ui_finders.dart';
import '../../../widget_test_utils.dart';
import '../../categories/test_utils.dart';
import '../../projects/test_utils.dart';
import '../test_data/entity_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final provider = AiConfigInferenceProvider(
    id: 'provider-1',
    baseUrl: 'https://example.invalid',
    apiKey: 'test-key',
    name: 'Melious.ai',
    createdAt: DateTime(2024),
    inferenceProviderType: InferenceProviderType.melious,
  );
  final model = AiConfigModel(
    id: 'model-1',
    name: 'Qwen 3.5 Plus',
    providerModelId: 'qwen3.5-plus',
    inferenceProviderId: provider.id,
    createdAt: DateTime(2024),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
    publisher: 'Alibaba',
    supportsFunctionCalling: true,
  );
  final secondModel = AiConfigModel(
    id: 'model-2',
    name: 'Qwen 3.5 Max',
    providerModelId: 'qwen3.5-max',
    inferenceProviderId: provider.id,
    createdAt: DateTime(2024),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
    supportsFunctionCalling: true,
  );
  final profile = AiConfigInferenceProfile(
    id: 'profile-1',
    name: 'Saved profile',
    createdAt: DateTime(2024),
    thinkingModelId: model.id,
  );
  final resolved = ResolvedAgentSetup(
    status: AgentSetupResolutionStatus.resolved,
    profile: ResolvedProfile(
      thinkingModelId: model.providerModelId,
      thinkingProvider: provider,
      thinkingModel: model,
    ),
    source: AgentSetupResolutionSource.baseProfile,
    setupOrigin: AgentInferenceSetupOrigin.user,
  );
  final options = TaskAgentSetupOptions(
    profiles: [profile],
    models: [model],
    providers: [provider],
  );

  late MockTaskAgentService service;
  late MockJournalDb journalDb;
  late GlobalKey<ScaffoldMessengerState> taskMessengerKey;

  setUp(() {
    service = MockTaskAgentService();
    journalDb = MockJournalDb();
    taskMessengerKey = GlobalKey<ScaffoldMessengerState>();
    when(
      () => service.updateAgentProfile(
        agentId: any(named: 'agentId'),
        profileId: any(named: 'profileId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => service.updateAgentThinkingModelOverride(
        agentId: any(named: 'agentId'),
        modelConfigId: any(named: 'modelConfigId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => service.updateAgentInferenceSetup(
        agentId: any(named: 'agentId'),
        setup: any(named: 'setup'),
      ),
    ).thenAnswer((_) async {});
  });

  List<Override> overrides({
    bool automaticUpdates = true,
    AgentConfig? config,
    ResolvedAgentSetup? resolvedSetup,
    Future<ResolvedAgentSetup?> Function()? resolveSetup,
    TaskAgentSetupOptions? setupOptions,
    String? kind,
  }) {
    final identity = makeTestIdentity().copyWith(
      kind: kind ?? makeTestIdentity().kind,
      config:
          config ??
          AgentConfig(
            automaticUpdatesEnabled: automaticUpdates,
            profileId: profile.id,
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.user,
              baseProfileId: profile.id,
            ),
          ),
    );
    return withServiceOverrides([
      agentIdentityProvider.overrideWith((ref, id) async => identity),
      taskAgentResolvedSetupProvider.overrideWith(
        (ref, id) =>
            resolveSetup?.call() ?? Future.syncValue(resolvedSetup ?? resolved),
      ),
      taskAgentSetupOptionsProvider.overrideWith(
        (ref) async => setupOptions ?? options,
      ),
      taskAgentServiceProvider.overrideWithValue(service),
      journalDbProvider.overrideWithValue(journalDb),
    ]);
  }

  Future<void> openSheet(
    WidgetTester tester, {
    bool automaticUpdates = true,
    AgentConfig? config,
    ResolvedAgentSetup? resolvedSetup,
    Future<ResolvedAgentSetup?> Function()? resolveSetup,
    TaskAgentSetupOptions? setupOptions,
    String? taskId = 'task-1',
    String? kind,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        ScaffoldMessenger(
          key: taskMessengerKey,
          child: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () => AgentModelSheet.show(
                  context: context,
                  entityId: taskId,
                  agentId: 'agent-1',
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        overrides: withServiceOverrides(
          overrides(
            automaticUpdates: automaticUpdates,
            config: config,
            resolvedSetup: resolvedSetup,
            resolveSetup: resolveSetup,
            setupOptions: setupOptions,
            kind: kind,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openProfilePage(WidgetTester tester) async {
    await tester.ensureVisible(
      find.byKey(const ValueKey('agent-choose-profile')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('agent-choose-profile')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  Future<void> openModelPage(WidgetTester tester) async {
    await tester.ensureVisible(
      find.byKey(const ValueKey('agent-choose-model')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('agent-choose-model')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  Future<void> revealDisableConfirmation(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('agent-disable')));
    await tester.pump();
    await tester.ensureVisible(find.text('Turn off'));
    await tester.pump();
  }

  testWidgets(
    'shows current route, source, and persistent setup actions',
    (
      tester,
    ) async {
      await openSheet(tester);

      expect(find.text('Agent setup'), findsOneWidget);
      expect(
        find.text('Qwen 3.5 Plus · Melious.ai\nProfile default'),
        findsOneWidget,
      );
      expect(find.text('Saved profile'), findsOneWidget);
      expect(find.text('Inference profile'), findsOneWidget);
      expect(find.text('Thinking model'), findsOneWidget);
      expect(
        find.text(
          'Choose a profile for its defaults, or override only the thinking model.',
        ),
        findsOneWidget,
      );
      expect(find.text('Turn off AI for this agent'), findsOneWidget);
      expect(find.byType(DesignSystemGroupedList), findsOneWidget);
      final groupedLists = find.byType(DesignSystemGroupedList);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: groupedLists,
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((box.decoration as BoxDecoration).color, isNull);
      expect(find.byType(Divider), findsNothing);
      expect(find.text('Automatic updates'), findsNothing);

      await openProfilePage(tester);
      expect(find.text('Copy category default'), findsOneWidget);
      expect(
        find.text(
          'Copies the category’s current setup. Later category changes won’t '
          'affect this agent.',
        ),
        findsOneWidget,
      );
      expect(
        find.byType(DesignSystemSelectionRow),
        findsNWidgets(2),
      );
    },
  );

  testWidgets(
    'profile choice waits for persistence, closes, and toasts in task scope',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      final saveCompleter = Completer<void>();
      when(
        () => service.updateAgentProfile(
          agentId: any(named: 'agentId'),
          profileId: any(named: 'profileId'),
        ),
      ).thenAnswer((_) => saveCompleter.future);
      await openSheet(tester);

      await openProfilePage(tester);
      await tester.tap(
        find.byKey(const ValueKey('agent-profile-profile-1')),
      );
      await tester.pump();

      expect(find.text('Choose an inference profile'), findsOneWidget);
      expect(find.byType(DesignSystemToast), findsNothing);
      expect(find.bySemanticsLabel('Saving agent setup'), findsOneWidget);

      saveCompleter.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      verify(
        () => service.updateAgentProfile(
          agentId: 'agent-1',
          profileId: 'profile-1',
        ),
      ).called(1);
      expect(find.text('Agent setup'), findsNothing);
      expect(
        find.text(
          'Using Saved profile for every future agent update until you change it.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(taskMessengerKey),
          matching: find.byType(DesignSystemToast),
        ),
        findsOneWidget,
      );
      semanticsHandle.dispose();
    },
  );

  testWidgets('goal sheet selects a legacy persisted profile', (tester) async {
    await openSheet(
      tester,
      taskId: null,
      config: AgentConfig(profileId: profile.id),
    );

    expect(find.text('Saved profile'), findsOneWidget);
    expect(find.text('No profile selected'), findsNothing);

    await openProfilePage(tester);
    final profileRow = tester.widget<DesignSystemSelectionRow>(
      find.byKey(const ValueKey('agent-profile-profile-1')),
    );
    expect(profileRow.selected, isTrue);
    expect(find.text('Copy category default'), findsNothing);
  });

  ResolvedAgentSetup resolvedOn(String profileId) => ResolvedAgentSetup(
    status: AgentSetupResolutionStatus.resolved,
    profile: ResolvedProfile(
      profileId: profileId,
      profileName: 'Saved profile',
      thinkingModelId: model.providerModelId,
      thinkingProvider: provider,
      thinkingModel: model,
    ),
    source: AgentSetupResolutionSource.baseProfile,
  );

  for (final kind in [AgentKinds.goalAgent, AgentKinds.relationshipAgent]) {
    testWidgets('a $kind opened for its own row still selects its legacy '
        'persisted profile', (tester) async {
      when(
        () => journalDb.journalEntityById(any()),
      ).thenAnswer((_) async => null);
      await openSheet(
        tester,
        taskId: 'subject-row',
        kind: kind,
        config: AgentConfig(profileId: profile.id),
        // A person's agent selects what its chain resolves, which for a
        // legacy profile is that profile.
        resolvedSetup: resolvedOn(profile.id),
      );

      await openProfilePage(tester);
      final profileRow = tester.widget<DesignSystemSelectionRow>(
        find.byKey(const ValueKey('agent-profile-profile-1')),
      );
      expect(profileRow.selected, isTrue);
    });
  }

  testWidgets("a person's agent on a stale category copy selects the profile "
      'its current category resolves to, not the copy', (tester) async {
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);
    await openSheet(
      tester,
      taskId: 'person-1',
      kind: AgentKinds.relationshipAgent,
      config: const AgentConfig(
        profileId: 'profile-stale',
        inferenceSetup: AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.categorySnapshot,
          baseProfileId: 'profile-stale',
        ),
      ),
      resolvedSetup: resolvedOn(profile.id),
    );

    expect(find.text('Saved profile'), findsOneWidget);
    expect(find.text('No profile selected'), findsNothing);
    await openProfilePage(tester);
    expect(
      tester
          .widget<DesignSystemSelectionRow>(
            find.byKey(const ValueKey('agent-profile-profile-1')),
          )
          .selected,
      isTrue,
    );
  });

  testWidgets(
    "a person's agent keeps its selection while its route re-resolves in "
    'the background',
    (tester) async {
      when(
        () => journalDb.journalEntityById(any()),
      ).thenAnswer((_) async => null);
      var resolutions = 0;
      final pending = Completer<ResolvedAgentSetup?>();
      await openSheet(
        tester,
        taskId: 'person-1',
        kind: AgentKinds.relationshipAgent,
        config: const AgentConfig(),
        resolveSetup: () => resolutions++ == 0
            ? Future.syncValue(resolvedOn(profile.id))
            : pending.future,
      );
      await openProfilePage(tester);

      bool selected() => tester
          .widget<DesignSystemSelectionRow>(
            find.byKey(const ValueKey('agent-profile-profile-1')),
          )
          .selected;
      expect(selected(), isTrue);

      // A category notification invalidates the resolution; the new one is
      // still in flight.
      ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('agent-profile-profile-1'))),
      ).invalidate(taskAgentResolvedSetupProvider('agent-1'));
      await tester.pump();

      expect(resolutions, 2);
      expect(selected(), isTrue);
    },
  );

  testWidgets("a person's agent the user set up keeps the profile they chose", (
    tester,
  ) async {
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);
    await openSheet(
      tester,
      taskId: 'person-1',
      kind: AgentKinds.relationshipAgent,
      config: AgentConfig(
        inferenceSetup: AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.user,
          baseProfileId: profile.id,
        ),
      ),
      resolvedSetup: resolvedOn('profile-other'),
    );

    await openProfilePage(tester);
    expect(
      tester
          .widget<DesignSystemSelectionRow>(
            find.byKey(const ValueKey('agent-profile-profile-1')),
          )
          .selected,
      isTrue,
    );
  });

  testWidgets("a task's agent opened for its task reads only the typed setup, "
      'not a legacy profile', (tester) async {
    await openSheet(tester, config: AgentConfig(profileId: profile.id));

    await openProfilePage(tester);
    final profileRow = tester.widget<DesignSystemSelectionRow>(
      find.byKey(const ValueKey('agent-profile-profile-1')),
    );
    expect(profileRow.selected, isFalse);
  });

  testWidgets('model choice responds immediately, persists, and closes', (
    tester,
  ) async {
    final saveCompleter = Completer<void>();
    when(
      () => service.updateAgentThinkingModelOverride(
        agentId: any(named: 'agentId'),
        modelConfigId: any(named: 'modelConfigId'),
      ),
    ).thenAnswer((_) => saveCompleter.future);
    await openSheet(
      tester,
      setupOptions: TaskAgentSetupOptions(
        profiles: [profile],
        models: [model, secondModel],
        providers: [provider],
      ),
    );

    await openModelPage(tester);
    final secondModelFinder = find.descendant(
      of: find.byKey(const ValueKey('agent-model-model-2')),
      matching: find.byType(DesignSystemSelectionRow),
    );
    expect(
      tester.widget<DesignSystemSelectionRow>(secondModelFinder).selected,
      isFalse,
    );
    await tester.tap(find.byKey(const ValueKey('agent-model-model-2')));
    await tester.pump();

    expect(
      tester.widget<DesignSystemSelectionRow>(secondModelFinder).selected,
      isTrue,
    );
    expect(find.bySemanticsLabel('Saving agent setup'), findsOneWidget);
    expect(find.text('Choose thinking model'), findsOneWidget);

    saveCompleter.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verify(
      () => service.updateAgentThinkingModelOverride(
        agentId: 'agent-1',
        modelConfigId: 'model-2',
      ),
    ).called(1);
    expect(find.text('Agent setup'), findsNothing);
    expect(find.textContaining('Using Qwen 3.5 Max'), findsOneWidget);
  });

  testWidgets(
    'pending model save never pops the route beneath a dismissed sheet',
    (
      tester,
    ) async {
      final saveCompleter = Completer<void>();
      when(
        () => service.updateAgentThinkingModelOverride(
          agentId: any(named: 'agentId'),
          modelConfigId: any(named: 'modelConfigId'),
        ),
      ).thenAnswer((_) => saveCompleter.future);
      await openSheet(
        tester,
        setupOptions: TaskAgentSetupOptions(
          profiles: [profile],
          models: [model, secondModel],
          providers: [provider],
        ),
      );

      await openModelPage(tester);
      await tester.tap(find.byKey(const ValueKey('agent-model-model-2')));
      await tester.pump();
      await tester.tap(findMaterialTooltip('Close').last);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Open'), findsOneWidget);

      saveCompleter.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      verify(
        () => service.updateAgentThinkingModelOverride(
          agentId: 'agent-1',
          modelConfigId: 'model-2',
        ),
      ).called(1);
      expect(find.text('Open'), findsOneWidget);
    },
  );

  testWidgets('multiple providers drill down and back within the same modal', (
    tester,
  ) async {
    final secondProvider = AiConfigInferenceProvider(
      id: 'provider-2',
      baseUrl: 'http://localhost:11434',
      apiKey: '',
      name: 'Local Ollama',
      createdAt: DateTime(2024),
      inferenceProviderType: InferenceProviderType.ollama,
    );
    final secondModel = AiConfigModel(
      id: 'model-2',
      name: 'Llama Local',
      providerModelId: 'llama:latest',
      inferenceProviderId: secondProvider.id,
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );
    await openSheet(
      tester,
      config: AgentConfig(
        automaticUpdatesEnabled: true,
        inferenceSetup: AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.user,
          baseProfileId: profile.id,
          thinkingModelOverrideId: secondModel.id,
        ),
      ),
      setupOptions: TaskAgentSetupOptions(
        profiles: [profile],
        models: [model, secondModel],
        providers: [provider, secondProvider],
      ),
    );

    await openModelPage(tester);
    expect(find.text('Choose a provider'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('agent-provider-provider-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('agent-provider-provider-2')),
      findsOneWidget,
    );
    expect(find.byType(InferenceProviderSelectionRow), findsNWidgets(2));
    expect(find.byType(Divider), findsNothing);

    final modelBackButton = tester
        .widgetList<IconButton>(find.byType(IconButton))
        .where((button) => button.tooltip == 'Back')
        .last;
    modelBackButton.onPressed!();
    await tester.pumpAndSettle();
    expect(find.text('Agent setup'), findsOneWidget);

    await openModelPage(tester);
    await tester.tap(
      find.byKey(const ValueKey('agent-provider-provider-2')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Llama Local'), findsOneWidget);
    final selectedRow = tester.widget<DesignSystemSelectionRow>(
      find.descendant(
        of: find.byKey(const ValueKey('agent-model-model-2')),
        matching: find.byType(DesignSystemSelectionRow),
      ),
    );
    expect(selectedRow.selected, isTrue);
    expect(selectedRow.selectedLabel, 'Selected');
    expect(find.byType(InferenceModelSelectionRow), findsOneWidget);

    final selectedModelBackButton = tester
        .widgetList<IconButton>(find.byType(IconButton))
        .where((button) => button.tooltip == 'Back')
        .last;
    selectedModelBackButton.onPressed!();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('agent-provider-provider-2')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('agent-provider-provider-2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('agent-model-model-2')));
    await tester.pump(const Duration(milliseconds: 500));

    verify(
      () => service.updateAgentThinkingModelOverride(
        agentId: 'agent-1',
        modelConfigId: 'model-2',
      ),
    ).called(1);
    expect(find.text('Agent setup'), findsNothing);
  });

  testWidgets('No AI setup requires confirmation and persists disabled mode', (
    tester,
  ) async {
    final semanticsHandle = tester.ensureSemantics();
    await openSheet(tester);

    await revealDisableConfirmation(tester);
    expect(find.text('Turn off AI for this agent?'), findsOneWidget);
    expect(find.byKey(const ValueKey('agent-disable')), findsNothing);
    expect(
      Focus.of(
        tester.element(find.text('Turn off AI for this agent?')),
      ).hasFocus,
      isTrue,
    );
    final confirmationSemantics = tester.getSemantics(
      find.byKey(const ValueKey('agent-disable-confirmation')),
    );
    expect(
      confirmationSemantics.label,
      startsWith('Turn off AI for this agent?'),
    );
    expect(
      confirmationSemantics.label,
      contains('The current report stays visible'),
    );
    await tester.tap(find.text('Turn off'));
    await tester.pump();

    final setup =
        verify(
              () => service.updateAgentInferenceSetup(
                agentId: 'agent-1',
                setup: captureAny(named: 'setup'),
              ),
            ).captured.single
            as AgentInferenceSetup;
    expect(setup.mode, AgentInferenceSetupMode.disabled);
    expect(setup.origin, AgentInferenceSetupOrigin.user);
    semanticsHandle.dispose();
  });

  testWidgets('copying a category without a default hands the agent back to '
      'the category — running, never switched off', (
    tester,
  ) async {
    final saveCompleter = Completer<void>();
    when(
      () => service.updateAgentInferenceSetup(
        agentId: any(named: 'agentId'),
        setup: any(named: 'setup'),
      ),
    ).thenAnswer((_) => saveCompleter.future);
    final task = makeTestTask(id: 'task-1').copyWith(
      meta: makeTestTask(id: 'task-1').meta.copyWith(categoryId: 'category-1'),
    );
    when(
      () => journalDb.journalEntityById('task-1'),
    ).thenAnswer((_) async => task);
    when(
      () => journalDb.getCategoryById('category-1'),
    ).thenAnswer(
      (_) async => CategoryTestUtils.createTestCategory(id: 'category-1'),
    );
    await openSheet(tester);

    await openProfilePage(tester);
    await tester.tap(find.text('Copy category default'));
    await tester.pump();

    expect(find.text('Choose an inference profile'), findsOneWidget);

    saveCompleter.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final setup =
        verify(
              () => service.updateAgentInferenceSetup(
                agentId: 'agent-1',
                setup: captureAny(named: 'setup'),
              ),
            ).captured.single
            as AgentInferenceSetup;
    expect(setup.mode, AgentInferenceSetupMode.configured);
    expect(setup.origin, AgentInferenceSetupOrigin.categorySnapshot);
    expect(setup.originEntityId, 'category-1');
    expect(setup.baseProfileId, isNull);
    expect(setup.followsCategory, isTrue);
    expect(find.text('Agent setup'), findsNothing);
  });

  testWidgets('category default copies its profile and model snapshot', (
    tester,
  ) async {
    final task = makeTestTask(id: 'task-1').copyWith(
      meta: makeTestTask(id: 'task-1').meta.copyWith(categoryId: 'category-1'),
    );
    when(
      () => journalDb.journalEntityById('task-1'),
    ).thenAnswer((_) async => task);
    when(() => journalDb.getCategoryById('category-1')).thenAnswer(
      (_) async => CategoryTestUtils.createTestCategory(
        id: 'category-1',
        defaultProfileId: profile.id,
      ),
    );
    await openSheet(tester);

    await openProfilePage(tester);
    await tester.tap(find.text('Copy category default'));
    await tester.pump();

    final setup =
        verify(
              () => service.updateAgentInferenceSetup(
                agentId: 'agent-1',
                setup: captureAny(named: 'setup'),
              ),
            ).captured.single
            as AgentInferenceSetup;
    expect(setup.mode, AgentInferenceSetupMode.configured);
    expect(setup.baseProfileId, profile.id);
    expect(find.textContaining('Using Saved profile'), findsWidgets);
  });

  testWidgets('project category default keeps inference configured', (
    tester,
  ) async {
    when(() => journalDb.journalEntityById('project-1')).thenAnswer(
      (_) async => makeTestProject(id: 'project-1', categoryId: 'category-1'),
    );
    when(() => journalDb.getCategoryById('category-1')).thenAnswer(
      (_) async => CategoryTestUtils.createTestCategory(
        id: 'category-1',
        defaultProfileId: profile.id,
      ),
    );
    await openSheet(tester, taskId: 'project-1');
    await openProfilePage(tester);
    await tester.tap(find.text('Copy category default'));
    await tester.pump();

    final setup =
        verify(
              () => service.updateAgentInferenceSetup(
                agentId: 'agent-1',
                setup: captureAny(named: 'setup'),
              ),
            ).captured.single
            as AgentInferenceSetup;
    expect(setup.mode, AgentInferenceSetupMode.configured);
    expect(setup.baseProfileId, profile.id);
    expect(setup.originEntityId, 'category-1');
  });

  // A person's and a goal's agent open this sheet with their own entry as
  // the entity. Reading the category only for tasks and projects made the
  // row write a disabled setup for them — switching their agent off.
  final at = DateTime(2026, 8, 2);
  final categorized = Metadata(
    id: 'subject-1',
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
    categoryId: 'category-1',
  );
  for (final (kind, subject) in <(String, JournalEntity)>[
    (
      'person',
      JournalEntity.relationship(
        meta: categorized,
        data: RelationshipData(
          title: 'Pip',
          status: RelationshipStatus.active(
            id: 'status-1',
            createdAt: at,
            utcOffset: 0,
          ),
        ),
      ),
    ),
    (
      'goal',
      JournalEntity.goal(
        meta: categorized,
        data: const GoalData(
          title: 'Waddle daily',
          statement: 'Waddle 2 km every day.',
          criteria: GoalCriterion.allOf(
            criterionId: 'all',
            criteria: <GoalCriterion>[],
          ),
          specVersion: 1,
          specVersionId: 'spec-1',
        ),
      ),
    ),
  ]) {
    testWidgets("a $kind's category default copies its profile, never "
        'switching the agent off', (tester) async {
      when(
        () => journalDb.journalEntityById('subject-1'),
      ).thenAnswer((_) async => subject);
      when(() => journalDb.getCategoryById('category-1')).thenAnswer(
        (_) async => CategoryTestUtils.createTestCategory(
          id: 'category-1',
          defaultProfileId: profile.id,
        ),
      );
      await openSheet(tester, taskId: 'subject-1');
      await openProfilePage(tester);
      await tester.tap(find.text('Copy category default'));
      await tester.pump();

      final setup =
          verify(
                () => service.updateAgentInferenceSetup(
                  agentId: 'agent-1',
                  setup: captureAny(named: 'setup'),
                ),
              ).captured.single
              as AgentInferenceSetup;
      expect(setup.mode, AgentInferenceSetupMode.configured);
      expect(setup.baseProfileId, profile.id);
      expect(setup.origin, AgentInferenceSetupOrigin.categorySnapshot);
      expect(setup.originEntityId, 'category-1');
    });
  }

  testWidgets('broken profile routes and empty model state remain explicit', (
    tester,
  ) async {
    await openSheet(
      tester,
      setupOptions: TaskAgentSetupOptions(
        profiles: [profile],
        models: const [],
        providers: [provider],
      ),
    );
    expect(
      find.text('No compatible thinking models available'),
      findsOneWidget,
    );
    await openProfilePage(tester);
    expect(find.text('Selected AI setup is unavailable'), findsOneWidget);
    await tester.tap(findMaterialTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await openSheet(
      tester,
      setupOptions: TaskAgentSetupOptions(
        profiles: [profile],
        models: [model],
        providers: const [],
      ),
    );
    await openProfilePage(tester);
    expect(find.text('Selected AI setup is unavailable'), findsOneWidget);
    await tester.tap(findMaterialTooltip('Back').last);
    await tester.pumpAndSettle();
    await openModelPage(tester);
    expect(
      find.byKey(const ValueKey('agent-model-model-1')),
      findsOneWidget,
    );
  });

  testWidgets('failed save shows an error and restores interaction', (
    tester,
  ) async {
    when(
      () => service.updateAgentThinkingModelOverride(
        agentId: any(named: 'agentId'),
        modelConfigId: any(named: 'modelConfigId'),
      ),
    ).thenThrow(StateError('save failed'));
    await openSheet(
      tester,
      setupOptions: TaskAgentSetupOptions(
        profiles: [profile],
        models: [model, secondModel],
        providers: [provider],
      ),
    );

    await openModelPage(tester);
    final secondModelFinder = find.descendant(
      of: find.byKey(const ValueKey('agent-model-model-2')),
      matching: find.byType(DesignSystemSelectionRow),
    );
    await tester.tap(find.byKey(const ValueKey('agent-model-model-2')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Error'), findsWidgets);
    expect(
      tester.widget<DesignSystemSelectionRow>(secondModelFinder).selected,
      isFalse,
    );
    expect(
      tester
          .widgetList<AbsorbPointer>(find.byType(AbsorbPointer))
          .any((widget) => !widget.absorbing),
      isTrue,
    );
  });

  testWidgets('cancel keeps AI setup and direct override can be cleared', (
    tester,
  ) async {
    await openSheet(
      tester,
      config: AgentConfig(
        automaticUpdatesEnabled: true,
        inferenceSetup: AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.user,
          baseProfileId: profile.id,
          thinkingModelOverrideId: model.id,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('agent-clear-override')));
    await tester.pump();
    verify(
      () => service.updateAgentThinkingModelOverride(
        agentId: 'agent-1',
        modelConfigId: null,
      ),
    ).called(1);

    await revealDisableConfirmation(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    verifyNever(
      () => service.updateAgentInferenceSetup(
        agentId: any(named: 'agentId'),
        setup: any(named: 'setup'),
      ),
    );
  });

  testWidgets('disabled setup explains remediation in the setup flow', (
    tester,
  ) async {
    await openSheet(
      tester,
      config: const AgentConfig(
        automaticUpdatesEnabled: false,
        inferenceSetup: AgentInferenceSetup(
          mode: AgentInferenceSetupMode.disabled,
          origin: AgentInferenceSetupOrigin.user,
        ),
      ),
      resolvedSetup: const ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.disabled,
      ),
      setupOptions: const TaskAgentSetupOptions(
        profiles: [],
        models: [],
        providers: [],
      ),
    );

    expect(find.text('No AI setup'), findsOneWidget);
    expect(find.text('Automatic updates'), findsNothing);

    await openProfilePage(tester);
    expect(find.text('No profiles available on this device'), findsOneWidget);
  });
}
