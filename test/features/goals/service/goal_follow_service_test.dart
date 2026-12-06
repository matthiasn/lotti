import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/agent_test_device.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late AgentTestDevice device;
  late MockWakeOrchestrator orchestrator;
  late GoalFollowService service;

  setUp(() {
    device = AgentTestDevice('local');
    addTearDown(device.close);
    orchestrator = MockWakeOrchestrator();
    when(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        supersede: any(named: 'supersede'),
        initiator: any(named: 'initiator'),
      ),
    ).thenReturn('run-key');
    service = GoalFollowService(
      repository: device.repository,
      syncService: device.sync,
      orchestrator: orchestrator,
    );
  });

  Future<T> at<T>(DateTime now, Future<T> Function() body) =>
      withClock(Clock.fixed(now), body);

  Future<void> follow(String follower, String? followed) => at(
    DateTime(2026, 12, 4, 20),
    () => service.follow(followerAgentId: follower, followedAgentId: followed),
  );

  test(
    'the link id is derived from the pair, so two devices write one row',
    () {
      expect(
        goalFollowsLinkId(followerAgentId: 'plan', followedAgentId: 'journal'),
        'goal_follows:plan:journal',
      );
    },
  );

  test('a goal follows the goal it was told to, as a synced link', () async {
    expect(await service.followedGoal('plan'), isNull);

    await follow('plan', 'journal');

    expect(await service.followedGoal('plan'), 'journal');
    final link = (await device.repository.getLinksFrom(
      'plan',
      type: AgentLinkTypes.goalFollows,
    )).single;
    expect(link.id, 'goal_follows:plan:journal');
    expect(link.toId, 'journal');
    expect(device.sent, hasLength(1));
  });

  test('following the same goal again writes nothing', () async {
    await follow('plan', 'journal');
    final sent = device.sent.length;

    await follow('plan', 'journal');

    expect(device.sent, hasLength(sent));
    expect(await service.followedGoal('plan'), 'journal');
  });

  test(
    'a goal follows one goal at a time: a new one replaces the old',
    () async {
      await follow('plan', 'journal');
      await follow('plan', 'gym');

      expect(await service.followedGoal('plan'), 'gym');
      final links = await device.repository.getLinksFrom(
        'plan',
        type: AgentLinkTypes.goalFollows,
      );
      expect(
        [
          for (final link in links)
            if (link.deletedAt == null) link.toId,
        ],
        ['gym'],
      );
    },
  );

  test('a follow that would close a circle is refused and writes '
      'nothing: itself, back, or round through a third', () async {
    await follow('plan', 'journal');
    await follow('journal', 'run');

    for (final (follower, followed) in [
      ('plan', 'plan'),
      ('journal', 'plan'),
      ('run', 'plan'),
    ]) {
      await expectLater(
        follow(follower, followed),
        throwsArgumentError,
        reason: '$follower -> $followed',
      );
    }

    expect(await service.followedGoal('plan'), 'journal');
    expect(await service.followedGoal('journal'), 'run');
    expect(await service.followedGoal('run'), isNull);
  });

  test('following nothing ends the follow, and it can start again', () async {
    await follow('plan', 'journal');
    await follow('plan', null);
    expect(await service.followedGoal('plan'), isNull);

    await follow('plan', 'journal');
    expect(await service.followedGoal('plan'), 'journal');
  });

  test('a done goal wakes exactly the goals that follow it now, naming '
      'itself and leaving their pending wakes alone', () async {
    await follow('plan', 'journal');
    await follow('review', 'journal');
    await follow('stretch', 'gym');
    await follow('former', 'journal');
    await follow('former', null);

    await service.wakeFollowers('journal');

    final woken = verify(
      () => orchestrator.enqueueManualWake(
        agentId: captureAny(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: {goalFollowedDoneTriggerToken('journal')},
        supersede: false,
        initiator: WakeInitiator.automation,
      ),
    ).captured;
    expect(woken.toSet(), {'plan', 'review'});
    expect(woken, hasLength(2));
  });

  test("the app's service reads the app's own rows, and nothing reacts to "
      'a followed goal until a feature registers', () async {
    final container = ProviderContainer(
      overrides: [
        agentRepositoryProvider.overrideWithValue(device.repository),
        agentSyncServiceProvider.overrideWithValue(device.sync),
        wakeOrchestratorProvider.overrideWithValue(orchestrator),
      ],
    );
    addTearDown(container.dispose);
    await follow('plan', 'journal');

    expect(
      await container.read(goalFollowServiceProvider).followedGoal('plan'),
      'journal',
    );
    expect(container.read(goalFollowedDoneHandlerProvider), isNull);
  });

  test('a goal nobody follows wakes nobody', () async {
    await follow('plan', 'journal');

    await service.wakeFollowers('gym');

    verifyNever(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        supersede: any(named: 'supersede'),
        initiator: any(named: 'initiator'),
      ),
    );
  });
}
