import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import 'day_agent_pipeline_harness.dart';
import 'scripted_conversation_repository.dart';

final _day = DateTime(2026, 6, 8);
final String _dayId = dayAgentIdForDate(_day);

void main() {
  setUpAll(registerAllFallbackValues);

  late ScriptedConversationRepository model;
  late DayAgentPipelineHarness harness;
  late DayPlannerChatService chat;

  setUp(() {
    model = ScriptedConversationRepository();
    harness = DayAgentPipelineHarness.create(
      now: _day,
      conversationRepository: model,
      cloudInferenceRepository: MockCloudInferenceRepository(),
      profile: AiConfigInferenceProfile(
        id: 'profile',
        name: 'Profile',
        thinkingModelId: 'model',
        createdAt: _day,
      ),
      model: AiConfig.model(
        id: 'model-row',
        name: 'Model',
        providerModelId: 'model',
        inferenceProviderId: 'provider',
        createdAt: _day,
        inputModalities: const [],
        outputModalities: const [],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel,
      provider: AiConfig.inferenceProvider(
        id: 'provider',
        baseUrl: 'https://example.invalid',
        apiKey: 'key',
        name: 'Provider',
        createdAt: _day,
        inferenceProviderType: InferenceProviderType.mistral,
      ) as AiConfigInferenceProvider,
    );
    final notifications = MockUpdateNotifications();
    when(() => notifications.notifyUiOnly(any())).thenReturn(null);
    chat = DayPlannerChatService(
      dayAgentService: harness.dayAgentService,
      syncService: harness.syncService,
      orchestrator: harness.orchestrator,
      notifications: notifications,
    );
  });

  tearDown(() => harness.dispose());

  Map<String, Object?> draft(String title) => {
    'dayId': _dayId,
    'askedFor': 'named',
    'blocks': [
      {
        'title': title,
        'start': '2026-06-08T10:00:00',
        'end': '2026-06-08T11:00:00',
        'type': 'manual',
        'reason': 'Asked for.',
        'userWords': title,
        'categoryId': 'cat-personal',
      },
    ],
  };

  /// The coordinator's morning wake for the day, as it was asked for with
  /// `set_next_wake` in the digest before it.
  Future<void> coordinatorWakesForTheDay() async {
    final coordinator = await harness.dayAgentService.getOrCreatePlannerAgent();
    model.script([
      scriptedToolCall(
        id: 'wake',
        name: 'set_next_wake',
        args: {'at': '2026-06-08T07:30:00', 'reason': 'Look at the day'},
      ),
    ]);
    final digest = await withClock(
      Clock.fixed(DateTime(2026, 6, 8, 6)),
      () => harness.dayWorkflow.execute(
        agentIdentity: coordinator,
        runKey: 'digest',
        threadId: 'digest',
        triggerTokens: {dayAgentDigestToken(_dayId)},
      ),
    );
    expect(digest.success, isTrue, reason: digest.error);
    final record = harness.agentRepository.entities
        .whereType<ScheduledWakeEntity>()
        .singleWhere(
          (wake) =>
              wake.triggerTokens.contains(dayAgentPlanningDayToken(_dayId)),
        );
    expect(record.agentId, dailyOsPlannerAgentId);

    // A model that calls the tool although it is not offered: the day must
    // survive that too, as it must a plan from an older app version.
    model.script([
      scriptedToolCall(
        id: 'draft',
        name: 'draft_day_plan',
        args: draft('Count the sardines'),
      ),
    ]);
    final morning = await withClock(
      Clock.fixed(DateTime(2026, 6, 8, 7, 30)),
      () => harness.dayWorkflow.execute(
        agentIdentity: coordinator,
        runKey: 'morning',
        threadId: 'morning',
        triggerTokens: record.triggerTokens.toSet(),
      ),
    );
    expect(morning.success, isTrue, reason: morning.error);
    expect(model.toolNamesBySend.last, isNot(contains('draft_day_plan')));
    expect(
      harness.agentRepository.entities
          .whereType<DayPlanEntity>()
          .single
          .agentId,
      dailyOsPlannerAgentId,
    );
  }

  test('a day the coordinator planned can still be planned in its chat, and '
      'its plan changed or deleted', () async {
    await coordinatorWakesForTheDay();

    await withClock(Clock.fixed(DateTime(2026, 6, 8, 8)), () async {
      model.script([
        scriptedToolCall(
          id: 'replan',
          name: 'propose_plan_diff',
          args: {
            'dayId': _dayId,
            'changes': [
              {
                'action': 'added',
                'reason': 'Asked for.',
                'to': {
                  'title': 'Polish the ice floe',
                  'categoryId': 'cat-personal',
                  'type': 'manual',
                  'start': '2026-06-08T13:00:00',
                  'end': '2026-06-08T14:00:00',
                  'reason': 'Asked for.',
                },
              },
            ],
          },
        ),
        scriptedToolCall(
          id: 'reply',
          name: 'reply_to_user',
          args: {'message': 'Drafted.'},
        ),
      ]);
      await chat.send(day: _day, text: 'Polish the ice floe');
      expect(
        await chat.chatAgentIdFor(_day),
        perDayAgentIdForDate(_day),
      );

      final waiting = (await harness.realDayAgent.pendingDiffsForDate(_day))
          .single;
      await harness.realDayAgent.saveDiff(waiting);
      final saved = await harness.realDayAgent.currentPlanForDate(_day);
      expect(
        saved!.blocks.map((block) => block.title),
        ['Count the sardines', 'Polish the ice floe'],
      );

      when(
        () => harness.agentRepository.getLinksTo(
          any(),
          type: any(named: 'type'),
        ),
      ).thenAnswer((_) async => const []);
      await harness.realDayAgent.deletePlanForDate(_day);
      expect(await harness.realDayAgent.currentPlanForDate(_day), isNull);
    });
  });

  test('once the day is over it stays with the coordinator', () async {
    await coordinatorWakesForTheDay();

    await withClock(Clock.fixed(DateTime(2026, 6, 9, 8)), () async {
      await expectLater(
        chat.send(day: _day, text: 'Plan it'),
        throwsA(
          isA<DayChatTurnException>().having(
            (e) => e.cause,
            'cause',
            isA<DayHasNoChatException>(),
          ),
        ),
      );
    });
  });
}
