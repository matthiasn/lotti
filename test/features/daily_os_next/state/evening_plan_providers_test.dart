import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/tools/evening_plan_turn_tool.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_service.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_providers.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/test_get_it.dart';
import '../../../mocks/mocks.dart';
import '../../agents/agent_test_device.dart';
import '../../agents/test_data/entity_factories.dart';

final _suggestions = Provider<Future<List<EveningPlanItem>> Function()>(
  (ref) =>
      () => eveningPlanGoalSuggestions(ref),
);

GoalAgentHealth _health(GoalTrackStatus? status) => (
  trackStatus: status,
  attainment: null,
  reportOneLiner: null,
  pendingProposals: 0,
  spec: null,
  direction: null,
  deficit: null,
  buffer: null,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  group('the turn model', () {
    late MockCloudInferenceRepository inference;

    final provider = AiConfig.inferenceProvider(
      id: 'provider-1',
      baseUrl: 'https://inference.example.com',
      apiKey: 'key',
      name: 'Provider',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: InferenceProviderType.genericOpenAi,
    ) as AiConfigInferenceProvider;

    Stream<CreateChatCompletionStreamResponse> generateCall() =>
        inference.generate(
          any(),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: any(named: 'tools'),
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        );

    setUp(() async {
      inference = MockCloudInferenceRepository();
      await setUpTestGetIt();
      when(generateCall).thenAnswer(
        (_) => Stream.value(
          CreateChatCompletionStreamResponse(
            id: 'chunk',
            object: 'chat.completion.chunk',
            created: 0,
            choices: [
              ChatCompletionStreamResponseChoice(
                index: 0,
                delta: ChatCompletionStreamResponseDelta(
                  toolCalls: [
                    ChatCompletionStreamMessageToolCallChunk(
                      index: 0,
                      id: 'call-1',
                      type:
                          ChatCompletionStreamMessageToolCallChunkType.function,
                      function: ChatCompletionStreamMessageFunctionCall(
                        name: eveningPlanTurnToolName,
                        arguments: jsonEncode({'reply': 'Noted.'}),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });

    tearDown(tearDownTestGetIt);

    ProviderContainer world(ResolvedProfile? profile) {
      final container = ProviderContainer(
        overrides: [
          dayAgentProfileProvider.overrideWith((ref) async => profile),
          cloudInferenceRepositoryProvider.overrideWithValue(inference),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('is one capped call on the planner model that offers only the turn '
        'tool, with thinking turned down', () async {
      final generate = world(
        ResolvedProfile(
          thinkingModelId: 'planner-model',
          thinkingProvider: provider,
        ),
      ).read(eveningPlanTurnGeneratorProvider);

      final calls = await generate(
        prompt: 'the prompt',
        sessionId: 'session-1',
      );

      expect(calls.single.function.name, eveningPlanTurnToolName);
      expect(jsonDecode(calls.single.function.arguments), {'reply': 'Noted.'});
      verify(
        () => inference.generate(
          'the prompt',
          model: 'planner-model',
          temperature: 0.2,
          baseUrl: any(named: 'baseUrl'),
          apiKey: 'key',
          systemMessage: eveningPlanTurnSystemMessage,
          maxCompletionTokens: eveningPlanTurnMaxTokens,
          provider: provider,
          tools: const [eveningPlanTurnTool],
          toolChoice: eveningPlanTurnToolChoiceFor('planner-model'),
          geminiThinkingMode: GeminiThinkingMode.minimal,
          reasoningEffort: ReasoningEffort.minimal,
          impactCollector: any(named: 'impactCollector'),
        ),
      ).called(1);
    });

    test('says so when the planner has no model, and calls nothing', () async {
      final generate = world(null).read(eveningPlanTurnGeneratorProvider);

      await expectLater(
        generate(prompt: 'the prompt', sessionId: 'session-1'),
        throwsA(isA<EveningPlanUnavailableException>()),
      );
      verifyNever(generateCall);
    });
  });

  group('eveningPlanGoalSuggestions', () {
    test('offers the goals that are behind, by their own titles, and never '
        'the planning goal', () async {
      final goals = [
        makeTestIdentity(id: 'run', agentId: 'run', displayName: 'Run'),
        makeTestIdentity(id: 'read', agentId: 'read', displayName: 'Read'),
        makeTestIdentity(id: 'sleep', agentId: 'sleep', displayName: 'Sleep'),
        makeTestIdentity(id: 'new', agentId: 'new', displayName: 'New goal'),
        makeTestIdentity(
          id: eveningPlanningGoalAgentId,
          agentId: eveningPlanningGoalAgentId,
          displayName: 'Tomorrow is planned',
        ),
      ];
      final statuses = {
        'run': GoalTrackStatus.offTrack,
        'read': GoalTrackStatus.atRisk,
        'sleep': GoalTrackStatus.onTrack,
        'new': null,
        eveningPlanningGoalAgentId: GoalTrackStatus.offTrack,
      };
      final container = ProviderContainer(
        overrides: [
          activeGoalAgentsProvider.overrideWith((ref) async => goals),
          goalAgentHealthProvider.overrideWith(
            (ref, agentId) async => _health(statuses[agentId]),
          ),
        ],
      );
      addTearDown(container.dispose);

      final items = await container.read(_suggestions)();

      expect(
        [for (final item in items) (item.id, item.title, item.goalId)],
        [('goal:run', 'Run', 'run'), ('goal:read', 'Read', 'read')],
      );
    });
  });

  group('the wiring', () {
    late AgentTestDevice device;
    late MockUpdateNotifications notifications;
    late ProviderContainer container;

    final planDay = DateTime(2024, 3, 16);
    final evening = DateTime(2024, 3, 15, 21);

    setUp(() {
      device = AgentTestDevice('local');
      addTearDown(device.close);
      notifications = MockUpdateNotifications();
      container = ProviderContainer(
        overrides: [
          agentRepositoryProvider.overrideWithValue(device.repository),
          agentSyncServiceProvider.overrideWithValue(device.sync),
          journalDbProvider.overrideWithValue(MockJournalDb()),
          persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
          dayAgentShutdownServiceProvider.overrideWithValue(
            MockDayAgentShutdownService(),
          ),
          goalAgentServiceProvider.overrideWithValue(MockGoalAgentService()),
          goalHabitCompletionServiceProvider.overrideWithValue(
            MockGoalHabitCompletionService(),
          ),
          updateNotificationsProvider.overrideWithValue(notifications),
        ],
      );
      addTearDown(container.dispose);
    });

    test('a stored draft tells the UI, and nothing else happens', () async {
      await withClock(
        Clock.fixed(evening),
        () => container
            .read(eveningPlanServiceProvider)
            .save(EveningPlanData(planDate: planDay)),
      );

      verify(
        () => notifications.notifyUiOnly({eveningPlanNotification}),
      ).called(1);
      expect(await eveningPlanNudges(device.repository), isEmpty);
    });

    test('a confirmed plan puts up the plan day banner in the words the '
        'device speaks', () async {
      await withClock(
        Clock.fixed(evening),
        () => container
            .read(eveningPlanServiceProvider)
            .confirm(
              EveningPlanData(
                planDate: planDay,
                items: const [
                  EveningPlanItem(
                    id: 'tax',
                    title: 'Tax return',
                    estimateMinutes: 60,
                    startCue: 'After coffee',
                    firstStep: 'Open the folder',
                  ),
                ],
              ),
            ),
      );

      final stored =
          (await device.repository.getEntity(
                eveningPlanEntityId(dayAgentIdForDate(planDay)),
              ))!
              as EveningPlanEntity;
      expect(stored.data.confirmedAt, evening);
      final banner = (await eveningPlanNudges(device.repository)).single;
      expect(banner.status, NudgeStatus.active);
      expect(banner.brief.headline, 'Your first step today');
      expect(banner.brief.cta, 'Open plan');
      expect(banner.agentId, dailyOsPlannerAgentId);
    });
  });
}
