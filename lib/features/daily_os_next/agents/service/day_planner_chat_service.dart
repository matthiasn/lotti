import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:uuid/uuid.dart';

/// A turn in a day's planning chat that was not answered.
class DayChatTurnException implements Exception {
  const new(this.message, {this.messageId, this.cause});

  final String? message;

  /// The durable user turn, when it was stored — Retry answers it again.
  final String? messageId;

  /// What the turn failed on, for the failure label.
  final Object? cause;

  @override
  String toString() => 'DayChatTurnException($message)';
}

/// The day has gone by and belongs to the coordinator, so it has no chat.
class DayHasNoChatException implements Exception {
  const new();
}

/// Each day's plan is a conversation with that day's planner agent
/// (ADR 0032's per-day agent): the user's words are durable turns of it, and
/// each one wakes the planner, which answers with `reply_to_user` and writes
/// the day plan with its own tools.
///
/// shortcut: no lease-elected recovery record as the goal chat has
/// (ADR 0069) — a turn whose wake failed shows Retry on the device it was
/// typed on; add one if turns go unanswered across devices.
class DayPlannerChatService {
  new({
    required this.dayAgentService,
    required this.syncService,
    required this.orchestrator,
    required this.notifications,
  });

  final DayAgentService dayAgentService;
  final AgentSyncService syncService;
  final WakeOrchestrator orchestrator;
  final UpdateNotifications notifications;

  static const _uuid = Uuid();

  /// The agent whose conversation is [day]'s planning chat, created when the
  /// day has none yet. Only a day gone by can belong to the coordinator,
  /// whose log spans every day, so it has no chat.
  Future<String> chatAgentIdFor(DateTime day) async {
    final agent = await dayAgentService.getOrCreateDayAgentForDate(day);
    if (agent.agentId == dailyOsPlannerAgentId) {
      throw const DayChatTurnException(
        'this day has no planning chat',
        cause: DayHasNoChatException(),
      );
    }
    return agent.agentId;
  }

  /// Sends [text] in [day]'s planning chat and returns once the planner has
  /// answered. Throws [DayChatTurnException] when it did not.
  Future<void> send({required DateTime day, required String text}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final agentId = await chatAgentIdFor(day);
    final now = clock.now();
    final payloadId = _uuid.v4();
    final messageId = _uuid.v4();
    await syncService.upsertEntity(
      AgentDomainEntity.agentMessagePayload(
        id: payloadId,
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: <String, Object?>{'text': trimmed},
      ),
    );
    await syncService.upsertEntity(
      AgentDomainEntity.agentMessage(
        id: messageId,
        agentId: agentId,
        threadId: messageId,
        kind: AgentMessageKind.user,
        createdAt: now,
        vectorClock: null,
        contentEntryId: payloadId,
        metadata: const AgentMessageMetadata(),
      ),
    );
    // The turn is durable: show it before the planner answers.
    notifications.notifyUiOnly({agentId, agentNotification});
    await answer(day: day, agentId: agentId, messageId: messageId);
  }

  /// Wakes [day]'s planner to answer the stored turn [messageId] and waits
  /// for it. Also Retry's path for a turn whose wake failed.
  Future<void> answer({
    required DateTime day,
    required String agentId,
    required String messageId,
  }) async {
    final dayId = dayAgentIdForDate(day);
    String? runKey;
    final completion = Completer<WakeRunCompletion>();
    final subscription = orchestrator.runCompletions.listen((event) {
      if (event.runKey == runKey && !completion.isCompleted) {
        completion.complete(event);
      }
    });
    try {
      runKey = orchestrator.enqueueManualWake(
        agentId: agentId,
        reason: WakeReason.userMessage.name,
        triggerTokens: {
          dayAgentChatMessageToken(messageId),
          dayAgentPlanningDayToken(dayId),
        },
        workspaceKey: dayAgentWorkspaceKey(dayId),
        supersede: false,
        initiator: WakeInitiator.user,
      );
      final result = await completion.future;
      if (result.status != WakeRunStatus.completed) {
        throw DayChatTurnException(
          result.error?.toString(),
          messageId: messageId,
          // A refused wake, or a run that hit its cap, never got to the
          // workflow: the error itself says why.
          cause: result.error is WakeFailedException
              ? wakeFailureCause(result.error)
              : result.error,
        );
      }
    } finally {
      await subscription.cancel();
    }
  }
}
