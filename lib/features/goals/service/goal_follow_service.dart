import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/providers/agent_repository_providers.dart';

/// Id of the link that makes one goal follow another. Derived from the pair,
/// so two devices that set the same follow write the same row.
String goalFollowsLinkId({
  required String followerAgentId,
  required String followedAgentId,
}) => 'goal_follows:$followerAgentId:$followedAgentId';

/// One goal following another: the day the followed goal's part is done is a
/// wake for the follower's agent, which then decides what that means for it.
///
/// The follow is an [AgentLink.goalFollows] from the follower's agent to the
/// followed goal's agent. A goal follows at most one other goal.
class GoalFollowService {
  const new({
    required this._repository,
    required this._syncService,
    required this._orchestrator,
  });

  final AgentRepository _repository;
  final AgentSyncService _syncService;
  final WakeOrchestrator _orchestrator;

  /// The agent of the goal [followerAgentId] follows, or null.
  Future<String?> followedGoal(String followerAgentId) async {
    final links = await _repository.getLinksFrom(
      followerAgentId,
      type: AgentLinkTypes.goalFollows,
    );
    final live = links.where((link) => link.deletedAt == null).toList();
    return live.isEmpty ? null : live.selectPrimary().toId;
  }

  /// Makes [followerAgentId] follow [followedAgentId] and nothing else; null
  /// ends the follow.
  ///
  /// Throws an [ArgumentError] for a follow that would close a circle: goals
  /// in a circle, all done, would wake each other without end.
  Future<void> follow({
    required String followerAgentId,
    required String? followedAgentId,
  }) async {
    final now = clock.now();
    await _syncService.runInTransaction(() async {
      // A goal follows at most one other, so the chain is a single walk.
      final visited = <String>{};
      for (
        var at = followedAgentId;
        at != null && visited.add(at);
        at = await followedGoal(at)
      ) {
        if (at == followerAgentId) {
          throw ArgumentError.value(
            followedAgentId,
            'followedAgentId',
            'already follows $followerAgentId, directly or through others',
          );
        }
      }
      final links = await _repository.getLinksFrom(
        followerAgentId,
        type: AgentLinkTypes.goalFollows,
      );
      var kept = false;
      for (final link in links) {
        if (link.deletedAt != null) continue;
        if (link.toId == followedAgentId) {
          kept = true;
        } else {
          await _syncService.upsertLink(link.softDeleted(now));
        }
      }
      if (followedAgentId == null || kept) return;
      await _syncService.upsertLink(
        AgentLink.goalFollows(
          id: goalFollowsLinkId(
            followerAgentId: followerAgentId,
            followedAgentId: followedAgentId,
          ),
          fromId: followerAgentId,
          toId: followedAgentId,
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
        ),
      );
    });
  }

  /// Wakes every goal that follows [followedAgentId], naming it in the wake's
  /// trigger tokens ([goalFollowedDoneTriggerToken]).
  Future<void> wakeFollowers(String followedAgentId) async {
    final links = await _repository.getLinksTo(
      followedAgentId,
      type: AgentLinkTypes.goalFollows,
    );
    for (final link in links) {
      if (link.deletedAt != null) continue;
      _orchestrator.enqueueManualWake(
        agentId: link.fromId,
        reason: 'followed goal done',
        // Beside the follower's own pending wakes, never in their place.
        supersede: false,
        initiator: WakeInitiator.automation,
        triggerTokens: {goalFollowedDoneTriggerToken(followedAgentId)},
      );
    }
  }
}

final goalFollowServiceProvider = Provider<GoalFollowService>(
  (ref) => GoalFollowService(
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    orchestrator: ref.watch(wakeOrchestratorProvider),
  ),
  name: 'goalFollowServiceProvider',
);

/// What a goal does when a goal it follows is done for the day and its own
/// part of today is still open. Null — the default — does nothing; the
/// composition root registers the features that react (the evening plan).
typedef GoalFollowedDoneHandler = Future<void> Function(
  String agentId,
  String followedAgentId,
);

final goalFollowedDoneHandlerProvider = Provider<GoalFollowedDoneHandler?>(
  (ref) => null,
  name: 'goalFollowedDoneHandlerProvider',
);
