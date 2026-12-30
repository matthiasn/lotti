import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/agents/wake/wake_audit.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/entity_factories.dart';

const _agentId = 'day_agent:dayplan-2026-06-08';
final _day = DateTime(2026, 6, 8);

void main() {
  late MockDayAgentService dayAgentService;
  late MockAgentSyncService syncService;
  late MockWakeOrchestrator orchestrator;
  late MockUpdateNotifications notifications;
  late StreamController<WakeRunCompletion> completions;
  late DayPlannerChatService service;
  final written = <AgentDomainEntity>[];

  setUpAll(registerAllFallbackValues);

  setUp(() {
    written.clear();
    dayAgentService = MockDayAgentService();
    syncService = MockAgentSyncService();
    orchestrator = MockWakeOrchestrator();
    notifications = MockUpdateNotifications();
    completions = StreamController<WakeRunCompletion>.broadcast(sync: true);
    service = DayPlannerChatService(
      dayAgentService: dayAgentService,
      syncService: syncService,
      orchestrator: orchestrator,
      notifications: notifications,
    );
    when(() => dayAgentService.getOrCreateDayAgentForDate(_day)).thenAnswer(
      (_) async => makeTestIdentity(id: _agentId, agentId: _agentId),
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    when(() => orchestrator.runCompletions).thenAnswer(
      (_) => completions.stream,
    );
  });

  tearDown(() => completions.close());

  /// The wake answers with [status] right after it is enqueued.
  void wakeFinishes(WakeRunStatus status, {Object? error}) {
    when(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
        supersede: any(named: 'supersede'),
        initiator: any(named: 'initiator'),
      ),
    ).thenAnswer((_) {
      scheduleMicrotask(() {
        // Another run finishing first is not this turn's answer.
        completions
          ..add(
            const WakeRunCompletion(
              runKey: 'other',
              status: WakeRunStatus.failed,
            ),
          )
          ..add(
            WakeRunCompletion(runKey: 'run-1', status: status, error: error),
          );
      });
      return 'run-1';
    });
  }

  test("stores the words as a turn of the day's chat, shows it, and wakes "
      "that day's planner to answer it", () async {
    wakeFinishes(WakeRunStatus.completed);

    await service.send(day: _day, text: '  Plan the launch  ');

    final payload = written.whereType<AgentMessagePayloadEntity>().single;
    final message = written.whereType<AgentMessageEntity>().single;
    expect(payload.agentId, _agentId);
    expect(payload.content, {'text': 'Plan the launch'});
    expect(message.kind, AgentMessageKind.user);
    expect(message.contentEntryId, payload.id);
    expect(message.threadId, message.id);
    verify(
      () => notifications.notifyUiOnly({_agentId, agentNotification}),
    ).called(1);

    final dayId = dayAgentIdForDate(_day);
    final wake = verify(
      () => orchestrator.enqueueManualWake(
        agentId: _agentId,
        reason: WakeReason.userMessage.name,
        triggerTokens: captureAny(named: 'triggerTokens'),
        workspaceKey: dayAgentWorkspaceKey(dayId),
        supersede: false,
        initiator: WakeInitiator.user,
      ),
    )..called(1);
    expect(wake.captured.single, {
      dayAgentChatMessageToken(message.id),
      dayAgentPlanningDayToken(dayId),
    });
  });

  test('blank words store nothing and wake no one', () async {
    await service.send(day: _day, text: '   ');

    expect(written, isEmpty);
    verifyNever(() => dayAgentService.getOrCreateDayAgentForDate(any()));
  });

  test('a failed wake throws with the stored turn and its cause, so Retry '
      'can answer it', () async {
    wakeFinishes(
      WakeRunStatus.failed,
      error: const WakeFailedException(
        kind: 'day',
        reason: 'model refused',
        cause: 'provider words',
      ),
    );

    final error = await service
        .send(day: _day, text: 'Move lunch')
        .then<DayChatTurnException?>((_) => null)
        .catchError((Object e) => e as DayChatTurnException);

    final message = written.whereType<AgentMessageEntity>().single;
    expect(error, isNotNull);
    expect(error!.messageId, message.id);
    expect(error.cause, 'provider words');
    expect(error.message, contains('model refused'));
    expect(error.toString(), startsWith('DayChatTurnException('));
  });

  for (final (label, error, cause) in <(String, Object, Object?)>[
    (
      'a refused wake',
      const WakeRefusedError(WakeDecisionCause.agentInactive),
      isA<WakeRefusedError>(),
    ),
    (
      'a run that hit its cap',
      TimeoutException('timeout'),
      isA<TimeoutException>(),
    ),
    (
      'a workflow error with no exception behind it',
      const WakeFailedException(kind: 'day', reason: 'internal words'),
      isNull,
    ),
  ]) {
    test('$label says why it failed', () async {
      wakeFinishes(WakeRunStatus.failed, error: error);

      await expectLater(
        service.answer(day: _day, agentId: _agentId, messageId: 'msg-1'),
        throwsA(
          isA<DayChatTurnException>().having((e) => e.cause, 'cause', cause),
        ),
      );
    });
  }

  test('answer waits for its own run, and stops listening after', () async {
    wakeFinishes(WakeRunStatus.completed);

    await service.answer(day: _day, agentId: _agentId, messageId: 'msg-1');

    expect(completions.hasListener, isFalse);
  });

  test('a day still kept by the coordinator has no chat', () async {
    when(() => dayAgentService.getOrCreateDayAgentForDate(_day)).thenAnswer(
      (_) async => makeTestIdentity(
        id: dailyOsPlannerAgentId,
        agentId: dailyOsPlannerAgentId,
      ),
    );

    await expectLater(
      service.chatAgentIdFor(_day),
      throwsA(
        isA<DayChatTurnException>().having(
          (e) => e.cause,
          'cause',
          isA<DayHasNoChatException>(),
        ),
      ),
    );
  });
}
