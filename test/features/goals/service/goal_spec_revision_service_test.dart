import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/goals/service/goal_revision_apply.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/sync/agent_replica_bench.dart';
import '../../agents/sync/version_heads_conformance.dart';

part 'goal_spec_revision_service_model_conformance.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const agentId = 'goal-1';
  final now = DateTime(2026, 8, 10, 9);
  final fixedClock = Clock.fixed(now);

  const criteria = GoalCriterion.metric(
    criterionId: 'steps',
    dataType: 'cumulative_step_count',
    window: GoalWindow.rollingDays(count: 7),
    aggregation: GoalAggregation.dailySumThenAverage,
    target: 10000,
  );

  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late List<AgentDomainEntity> upserts;
  late GoalSpecRevisionService service;

  AgentIdentityEntity goalIdentity(AgentLifecycle lifecycle) =>
      AgentDomainEntity.agent(
        id: agentId,
        agentId: agentId,
        kind: AgentKinds.goalAgent,
        displayName: 'Steps',
        lifecycle: lifecycle,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: '$agentId:state',
        config: const AgentConfig(),
        createdAt: DateTime(2026, 8),
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ) as AgentIdentityEntity;

  setUp(() {
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    upserts = [];
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getEntity(agentId),
    ).thenAnswer((_) async => goalIdentity(AgentLifecycle.active));
    when(
      () => repository.getEntitiesByAgentId(
        any(),
        type: any(named: 'type'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getEntitiesByAgentIdAndSubtypes(
        any(),
        type: any(named: 'type'),
        subtypes: any(named: 'subtypes'),
      ),
    ).thenAnswer((_) async => []);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    service = GoalSpecRevisionService(
      repository: repository,
      syncService: syncService,
    );
  });

  void stubSpec({int version = 1, bool? checkInsAreSubstance}) {
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v$version',
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    when(() => repository.getEntity('$agentId:spec-v$version')).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v$version',
        agentId: agentId,
        version: version,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Steps',
        statement: 'Average 10,000 steps per day.',
        criteria: criteria,
        createdAt: DateTime(2026, 8),
        vectorClock: null,
        startDate: DateTime(2026, 8),
        checkInsAreSubstance: checkInsAreSubstance,
      ),
    );
  }

  group('linkHabit', () {
    Future<GoalSpecRevisionOutcome?> link({int perWeek = 7}) => withClock(
      fixedClock,
      () => service.linkHabit(
        agentId: agentId,
        habitId: 'pr',
        perWeek: perWeek,
        rationale: 'The user accepted a habit.',
      ),
    );

    test('adds the habit beside what the goal counts, as a new version of '
        'whatever the goal is now', () async {
      stubSpec(version: 4, checkInsAreSubstance: true);

      final minted = (await link())! as GoalSpecRevisionMinted;

      expect(minted.version.version, 5);
      expect(minted.version.diffFromVersionId, '$agentId:spec-v4');
      expect(minted.version.checkInsAreSubstance, isTrue);
      expect(goalCriterionHabitIds(minted.version.criteria), {'pr'});
      expect(goalCriterionMetricDataTypes(minted.version.criteria), {
        'cumulative_step_count',
      });
      expect(
        upserts.whereType<GoalSpecHeadEntity>().single.versionId,
        minted.version.id,
      );
    });

    test('a habit the goal counts that way writes nothing', () async {
      stubSpec();
      when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecVersion(
          id: '$agentId:spec-v1',
          agentId: agentId,
          version: 1,
          status: GoalSpecVersionStatus.active,
          authoredBy: 'user',
          title: 'Ship',
          statement: 'Ship more often.',
          criteria: goalWeeklyHabit('pr', 7),
          createdAt: DateTime(2026, 8),
          vectorClock: null,
        ),
      );

      expect(await link(), isNull);
      expect(upserts, isEmpty);
    });

    test('a habit without a count, and a goal that asks for more than a week '
        'holds, are refused with the reason and nothing written', () async {
      stubSpec();
      final uncounted = await link(perWeek: 0);
      when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecVersion(
          id: '$agentId:spec-v1',
          agentId: agentId,
          version: 1,
          status: GoalSpecVersionStatus.active,
          authoredBy: 'user',
          title: 'Ship',
          statement: 'Ship more often.',
          criteria: goalWeeklyHabit('other', 9),
          createdAt: DateTime(2026, 8),
          vectorClock: null,
        ),
      );
      final impossible = await link();

      expect(
        (uncounted! as GoalSpecRevisionRefused).reason,
        'the habit has no weekly count',
      );
      expect(
        (impossible! as GoalSpecRevisionRefused).reason,
        startsWith('the revised criteria fail validation: habit-other'),
      );
      expect(upserts, isEmpty);
    });

    test('a goal that has not synced can be tried again, one that is not '
        'active cannot', () async {
      final missing = await link();
      when(
        () => repository.getEntity(agentId),
      ).thenAnswer((_) async => goalIdentity(AgentLifecycle.dormant));
      final dormant = await link();

      expect((missing! as GoalSpecRevisionRefused).retryable, isTrue);
      expect((dormant! as GoalSpecRevisionRefused).retryable, isFalse);
      expect(upserts, isEmpty);
    });
  });

  test('an inactive goal refuses a revision before writing anything', () async {
    stubSpec();
    when(
      () => repository.getEntity(agentId),
    ).thenAnswer((_) async => goalIdentity(AgentLifecycle.dormant));

    final outcome = await service.reviseFromProposal(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      changes: {'targetValue': 8000},
      rationale: 'change it',
    );

    expect(outcome, isA<GoalSpecRevisionRefused>());
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      'goal agent is not active',
    );
    expect(upserts, isEmpty);
  });

  test('an approved proposal supersedes v1, mints v2 with provenance, and '
      'moves the head — in one transaction', () async {
    stubSpec();
    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        changes: {'targetValue': 8000},
        rationale: 'user asked to ease off after the injury',
      ),
    );

    expect(outcome, isA<GoalSpecRevisionMinted>());
    final minted = (outcome as GoalSpecRevisionMinted).version;
    expect(minted.id, startsWith('$agentId:spec-v2-'));
    expect(minted.version, 2);
    expect(minted.status, GoalSpecVersionStatus.active);
    expect(minted.authoredBy, AgentKinds.goalAgent);
    expect(minted.diffFromVersionId, '$agentId:spec-v1');
    expect(minted.rationale, 'user asked to ease off after the injury');
    expect((minted.criteria as GoalCriterionMetric).target, 8000);
    expect(
      minted.startDate,
      DateTime(2026, 8),
      reason: 'dates carry over — a revision is not a restart',
    );
    expect(outcome.changeSummaries, ['target: 10000 → 8000']);

    final superseded = upserts.whereType<GoalSpecVersionEntity>().singleWhere(
      (v) => v.id == '$agentId:spec-v1',
    );
    expect(superseded.status, GoalSpecVersionStatus.superseded);
    final head = upserts.whereType<GoalSpecHeadEntity>().single;
    expect(head.id, goalSpecHeadId(agentId));
    expect(head.versionId, minted.id);
    expect(head.updatedAt, now);
  });

  test(
    'an agent proposal mint leaves other pending proposals untouched',
    () async {
      stubSpec();
      final pending = AgentDomainEntity.changeSet(
        id: 'pending-revision',
        agentId: agentId,
        taskId: agentId,
        threadId: 'thread-1',
        runKey: 'run-1',
        status: ChangeSetStatus.pending,
        items: const [
          ChangeItem(
            toolName: GoalAgentToolNames.proposeGoalRevision,
            args: {
              'baseVersionId': '$agentId:spec-v1',
              'changes': {'targetValue': 7000},
            },
            humanSummary: 'Lower the target again',
          ),
        ],
        createdAt: DateTime(2026, 8),
        vectorClock: null,
      ) as ChangeSetEntity;
      when(
        () => repository.getEntitiesByAgentIdAndSubtypes(
          agentId,
          type: AgentEntityTypes.changeSet,
          subtypes: any(named: 'subtypes'),
        ),
      ).thenAnswer((_) async => [pending]);

      final outcome = await withClock(
        fixedClock,
        () => service.reviseFromProposal(
          agentId: agentId,
          baseVersionId: '$agentId:spec-v1',
          changes: {'targetValue': 8000},
          rationale: 'ease off',
        ),
      );

      expect(outcome, isA<GoalSpecRevisionMinted>());
      expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
      verifyNever(
        () => repository.getEntitiesByAgentIdAndSubtypes(
          any(),
          type: any(named: 'type'),
          subtypes: any(named: 'subtypes'),
        ),
      );
    },
  );

  test('an owner edit mints a user-authored version, updates the persona, '
      'and preserves independently authored habit targets', () async {
    stubSpec(version: 3);
    const revisedCriteria = GoalCriterion.allOf(
      criterionId: 'routine',
      criteria: [
        GoalCriterion.habit(
          criterionId: 'habit-gym',
          habitId: 'gym',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 2,
        ),
        GoalCriterion.habit(
          criterionId: 'habit-run',
          habitId: 'run',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 5,
        ),
      ],
    );

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromOwner(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v3',
        displayName: 'Juno',
        title: 'Expedition fitness',
        statement: 'Gym twice and run five times each rolling week.',
        criteria: revisedCriteria,
      ),
    );

    expect(outcome, isA<GoalSpecRevisionMinted>());
    final minted = (outcome as GoalSpecRevisionMinted).version;
    expect(minted.version, 4);
    expect(minted.authoredBy, 'user');
    expect(minted.title, 'Expedition fitness');
    expect(
      minted.statement,
      'Gym twice and run five times each rolling week.',
    );
    expect(minted.criteria, revisedCriteria);
    expect(minted.diffFromVersionId, '$agentId:spec-v3');
    expect(
      upserts.whereType<AgentIdentityEntity>().single.displayName,
      'Juno',
    );
    expect(outcome.changeSummaries, contains('goal criteria updated'));
  });

  test('an owner edit that changes nothing is refused without resetting '
      'goal history', () async {
    stubSpec();

    final outcome = await service.reviseFromOwner(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      displayName: 'Steps',
      title: 'Steps',
      statement: 'Average 10,000 steps per day.',
      criteria: criteria,
    );

    expect(outcome, isA<GoalSpecRevisionRefused>());
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      'the owner edit does not change the goal',
    );
    expect(upserts, isEmpty);
  });

  test('an owner edit that only says the check-ins are the goal itself is a '
      'change of its own (ADR 0151)', () async {
    stubSpec();

    final outcome = await service.reviseFromOwner(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      displayName: 'Steps',
      title: 'Steps',
      statement: 'Average 10,000 steps per day.',
      criteria: criteria,
      checkInsAreSubstance: true,
    );

    expect(outcome, isA<GoalSpecRevisionMinted>());
    expect(
      (outcome as GoalSpecRevisionMinted).version.checkInsAreSubstance,
      isTrue,
    );
    expect(outcome.changeSummaries, ['check-in weight updated']);
  });

  test("an approved proposal keeps the user's say on the check-ins — an "
      'agent never decides what they are', () async {
    stubSpec(checkInsAreSubstance: true);

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        changes: {'targetValue': 8000},
        rationale: 'eased off',
      ),
    );

    expect(
      (outcome as GoalSpecRevisionMinted).version.checkInsAreSubstance,
      isTrue,
    );
  });

  test('an owner edit based on a stale version is refused', () async {
    stubSpec(version: 4);

    final outcome = await service.reviseFromOwner(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v3',
      displayName: 'Juno',
      title: 'Movement',
      statement: 'Move consistently.',
      criteria: criteria,
    );

    expect(outcome, isA<GoalSpecRevisionRefused>());
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      GoalSpecRevisionService.ownerStaleVersionReason,
    );
    expect(upserts, isEmpty);
  });

  test('an owner edit retracts pending goal revision proposals', () async {
    stubSpec();
    final pending = AgentDomainEntity.changeSet(
      id: 'goal-revision-set',
      agentId: agentId,
      taskId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      status: ChangeSetStatus.pending,
      items: const [
        ChangeItem(
          toolName: 'propose_goal_revision',
          args: {
            'changes': {'targetValue': 3},
          },
          humanSummary: 'Lower the target',
        ),
        ChangeItem(
          toolName: 'reply_to_user',
          args: {'message': 'Keep this pending'},
          humanSummary: 'Unrelated proposal',
        ),
        ChangeItem(
          toolName: 'propose_goal_revision',
          args: {
            'changes': {'targetValue': 4},
          },
          humanSummary: 'Already retracted proposal',
          status: ChangeItemStatus.retracted,
        ),
      ],
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as ChangeSetEntity;
    final unrelated = pending.copyWith(
      id: 'unrelated-set',
      items: const [
        ChangeItem(
          toolName: 'reply_to_user',
          args: {'message': 'Still pending'},
          humanSummary: 'Another unrelated proposal',
        ),
      ],
    );
    final fullyMatching = pending.copyWith(
      id: 'fully-matching-set',
      items: [pending.items.first],
    );
    when(
      () => repository.getEntitiesByAgentIdAndSubtypes(
        agentId,
        type: AgentEntityTypes.changeSet,
        subtypes: any(named: 'subtypes'),
      ),
    ).thenAnswer((_) async => [pending, fullyMatching, unrelated]);

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromOwner(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        displayName: 'Juno',
        title: 'Movement',
        statement: 'Move consistently.',
        criteria: criteria,
      ),
    );

    expect(outcome, isA<GoalSpecRevisionMinted>());
    final retired = upserts.whereType<ChangeSetEntity>().toList();
    expect(retired.map((set) => set.id), [pending.id, fullyMatching.id]);
    expect(retired.first.status, ChangeSetStatus.partiallyResolved);
    expect(retired.first.resolvedAt, isNull);
    expect(retired.first.items.first.status, ChangeItemStatus.retracted);
    expect(retired.first.items[1].status, ChangeItemStatus.pending);
    expect(retired.first.items.last.status, ChangeItemStatus.retracted);
    expect(retired.last.status, ChangeSetStatus.resolved);
    expect(retired.last.resolvedAt, now);
    expect(retired.last.items.single.status, ChangeItemStatus.retracted);
  });

  test('an owner edit retracts every pending revision beyond the summary '
      'query limit', () async {
    stubSpec();
    final pending = List<ChangeSetEntity>.generate(
      25,
      (index) => AgentDomainEntity.changeSet(
        id: 'revision-$index',
        agentId: agentId,
        taskId: agentId,
        threadId: 'thread-$index',
        runKey: 'run-$index',
        status: ChangeSetStatus.pending,
        items: const [
          ChangeItem(
            toolName: GoalAgentToolNames.proposeGoalRevision,
            args: {
              'changes': {'targetValue': 3},
            },
            humanSummary: 'Lower the target',
          ),
        ],
        createdAt: DateTime(2026, 8),
        vectorClock: null,
      ) as ChangeSetEntity,
    );
    when(
      () => repository.getEntitiesByAgentIdAndSubtypes(
        agentId,
        type: AgentEntityTypes.changeSet,
        subtypes: any(named: 'subtypes'),
      ),
    ).thenAnswer((_) async => pending);

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromOwner(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        displayName: 'Juno',
        title: 'Movement',
        statement: 'Move consistently.',
        criteria: criteria,
      ),
    );

    expect(outcome, isA<GoalSpecRevisionMinted>());
    final retired = upserts.whereType<ChangeSetEntity>().toList();
    expect(retired, hasLength(25));
    expect(
      retired.every(
        (changeSet) =>
            changeSet.status == ChangeSetStatus.resolved &&
            changeSet.items.single.status == ChangeItemStatus.retracted,
      ),
      isTrue,
    );
  });

  test(
    'a proposal is refused after the immutable base version moves',
    () async {
      stubSpec(version: 4);

      final outcome = await service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v3',
        changes: {'targetValue': 8000},
        rationale: 'ease off',
      );

      expect(outcome, isA<GoalSpecRevisionRefused>());
      expect(
        (outcome as GoalSpecRevisionRefused).reason,
        GoalSpecRevisionService.proposalStaleVersionReason,
      );
      expect(upserts, isEmpty);
    },
  );

  test(
    'an owner edit refuses invalid criteria and a dangling spec head',
    () async {
      const invalid = GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [
          GoalCriterion.habit(
            criterionId: 'duplicate',
            habitId: 'gym',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 2,
          ),
          GoalCriterion.habit(
            criterionId: 'duplicate',
            habitId: 'run',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 3,
          ),
        ],
      );
      var outcome = await service.reviseFromOwner(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        displayName: 'Juno',
        title: 'Movement',
        statement: 'Move consistently.',
        criteria: invalid,
      );
      expect(
        (outcome as GoalSpecRevisionRefused).reason,
        contains('fail validation'),
      );

      when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecHead(
          id: goalSpecHeadId(agentId),
          agentId: agentId,
          versionId: 'missing',
          updatedAt: DateTime(2026, 8),
          vectorClock: null,
        ),
      );
      outcome = await service.reviseFromOwner(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        displayName: 'Juno',
        title: 'Movement',
        statement: 'Move consistently.',
        criteria: criteria,
      );
      expect(
        (outcome as GoalSpecRevisionRefused).reason,
        contains('points at nothing'),
      );
      expect(upserts, isEmpty);
    },
  );

  test('an owner edit refuses a quota no schedule can meet', () async {
    stubSpec();
    final outcome = await service.reviseFromOwner(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      displayName: 'Juno',
      title: 'Movement',
      statement: 'Move consistently.',
      criteria: const GoalCriterion.habit(
        criterionId: 'gym',
        habitId: 'gym',
        window: GoalWindow.calendarWeek(),
        targetCount: 8,
      ),
    );
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      contains('targetCount 8 exceeds the 7 days the window can credit'),
    );
    expect(upserts, isEmpty);
  });

  test(
    'an owner edit reconciles a revision committed before sync failed',
    () async {
      stubSpec();
      final failing = (MockAgentSyncService()
        ..transactionDelegate = commitThenThrowTransaction);
      when(() => failing.upsertEntity(any())).thenAnswer((invocation) async {
        upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
      });
      final ownerService = GoalSpecRevisionService(
        repository: repository,
        syncService: failing,
      );
      when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
        (_) async =>
            upserts.whereType<GoalSpecHeadEntity>().lastOrNull ??
            AgentDomainEntity.goalSpecHead(
              id: goalSpecHeadId(agentId),
              agentId: agentId,
              versionId: '$agentId:spec-v1',
              updatedAt: DateTime(2026, 8),
              vectorClock: null,
            ),
      );
      when(
        () => repository.getEntity(any(that: startsWith('$agentId:spec-v2'))),
      ).thenAnswer(
        (invocation) async => upserts
            .whereType<GoalSpecVersionEntity>()
            .where(
              (version) => version.id == invocation.positionalArguments.first,
            )
            .lastOrNull,
      );

      final outcome = await withClock(
        fixedClock,
        () => ownerService.reviseFromOwner(
          agentId: agentId,
          baseVersionId: '$agentId:spec-v1',
          displayName: 'Juno',
          title: 'Move daily',
          statement: 'Average 10,000 steps every day.',
          criteria: criteria,
        ),
      );

      expect(outcome, isA<GoalSpecRevisionMinted>());
      expect(
        (outcome as GoalSpecRevisionMinted).changeSummaries,
        ['(committed before a sync error)'],
      );
      expect(outcome.version.authoredBy, 'user');
    },
  );

  test('a revision preserves banners that arrive before their spec', () async {
    stubSpec();
    final current = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final twin = current!.copyWith(id: '$agentId:spec-v1-twin');
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalSpecVersion'),
    ).thenAnswer((_) async => [twin]);
    GoalNudgeEntity nudgeRow(String id, NudgeStatus status, [String? origin]) =>
        AgentDomainEntity.goalNudge(
          id: id,
          agentId: agentId,
          status: status,
          provenance: {'specVersionId': ?origin},
          brief: const NudgeBrief(
            headline: 'h',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-$id',
          createdAt: DateTime(2026, 8, 9),
          updatedAt: DateTime(2026, 8, 9),
          vectorClock: null,
        ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer(
      (_) async => [
        nudgeRow('ad-active', NudgeStatus.active, current.id),
        nudgeRow('ad-twin', NudgeStatus.active, twin.id),
        nudgeRow('ad-incoming', NudgeStatus.active, '$agentId:spec-v2-peer'),
        nudgeRow('ad-incoming-retired', NudgeStatus.retired, 'unseen'),
        nudgeRow('ad-ready', NudgeStatus.ready),
        nudgeRow('ad-dismissed', NudgeStatus.dismissed),
        nudgeRow('ad-retired', NudgeStatus.retired),
      ],
    );

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        changes: {'targetValue': 8000},
        rationale: 'ease off',
      ),
    );
    expect(outcome, isA<GoalSpecRevisionMinted>());

    final nudgeWrites = upserts.whereType<GoalNudgeEntity>().toList();
    expect(
      {for (final n in nudgeWrites) n.id: n.status},
      {
        'ad-active': NudgeStatus.superseded,
        'ad-twin': NudgeStatus.superseded,
        'ad-ready': NudgeStatus.superseded,
        // Retired rows are the reuse library — a top-rated old-goal ad
        // must not be re-activated beside the revised statement.
        'ad-retired': NudgeStatus.superseded,
      },
      reason:
          'only superseded versions and legacy rows move. A dismissal '
          'and banners from an unseen version must survive.',
    );
  });

  test('a revision supersedes every active version, not only the head — '
      'VersionHeads SettlesAfterCleanEdit', () async {
    stubSpec(version: 2);
    // Two devices each approved a v2 offline; the head resolver kept this
    // one, and the other still says active.
    GoalSpecVersionEntity version(
      String id,
      int number,
      GoalSpecVersionStatus status,
    ) => AgentDomainEntity.goalSpecVersion(
      id: id,
      agentId: agentId,
      version: number,
      status: status,
      authoredBy: 'user',
      title: 'Steps',
      statement: 'Average 10,000 steps per day.',
      criteria: criteria,
      createdAt: DateTime(2026, 8),
      vectorClock: null,
      startDate: DateTime(2026, 8),
    ) as GoalSpecVersionEntity;
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalSpecVersion'),
    ).thenAnswer(
      (_) async => [
        version('$agentId:spec-v1', 1, GoalSpecVersionStatus.superseded),
        version('$agentId:spec-v2', 2, GoalSpecVersionStatus.active),
        version('$agentId:spec-v2-twin', 2, GoalSpecVersionStatus.active),
        version(
          '$agentId:spec-v2-gone',
          2,
          GoalSpecVersionStatus.active,
        ).copyWith(deletedAt: DateTime(2026, 8, 2)),
      ],
    );

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v2',
        changes: {'targetValue': 8000},
        rationale: 'ease off',
      ),
    );
    expect(outcome, isA<GoalSpecRevisionMinted>());
    final minted = (outcome as GoalSpecRevisionMinted).version;

    final statuses = {
      for (final v in upserts.whereType<GoalSpecVersionEntity>())
        v.id: v.status,
    };
    expect(statuses, {
      '$agentId:spec-v2': GoalSpecVersionStatus.superseded,
      '$agentId:spec-v2-twin': GoalSpecVersionStatus.superseded,
      minted.id: GoalSpecVersionStatus.active,
    });
  });

  test('approval consumes pending old-spec escalations — a stale wake '
      'must not later spend inference against the revised register', () async {
    stubSpec();
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'scheduledWake'),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.scheduledWake(
          id: 'scheduled_wake:$agentId:goal-escalation:2026-08-10',
          agentId: agentId,
          scheduledAt: DateTime(2026, 8, 10, 9),
          status: ScheduledWakeStatus.pending,
          reason: 'scheduled',
          updatedAt: DateTime(2026, 8, 10),
          vectorClock: null,
          workspaceKey: 'goal-escalation:2026-08-10',
        ) as ScheduledWakeEntity,
        AgentDomainEntity.scheduledWake(
          id: 'scheduled_wake:$agentId:goal-cadence',
          agentId: agentId,
          scheduledAt: DateTime(2026, 8, 11, 6),
          status: ScheduledWakeStatus.pending,
          reason: 'scheduled',
          updatedAt: DateTime(2026, 8, 10),
          vectorClock: null,
          workspaceKey: 'goal-cadence',
        ) as ScheduledWakeEntity,
      ],
    );
    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        changes: {'targetValue': 8000},
        rationale: 'ease off',
      ),
    );
    expect(outcome, isA<GoalSpecRevisionMinted>());
    final consumed = upserts.whereType<ScheduledWakeEntity>().toList();
    expect(consumed, hasLength(1));
    expect(consumed.single.workspaceKey, 'goal-escalation:2026-08-10');
    expect(consumed.single.status, ScheduledWakeStatus.consumed);
  });

  test('refusals: missing head, dangling head, inapplicable changes — '
      'nothing is written', () async {
    // No head at all.
    var outcome = await service.reviseFromProposal(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      changes: {'targetValue': 8000},
      rationale: 'r',
    );
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      contains('no spec head'),
    );
    expect(outcome.retryable, isTrue);

    // Dangling head.
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: 'missing',
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    outcome = await service.reviseFromProposal(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      changes: {'targetValue': 8000},
      rationale: 'r',
    );
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      contains('points at nothing'),
    );
    expect(outcome.retryable, isTrue);

    // Inapplicable proposal.
    stubSpec();
    outcome = await service.reviseFromProposal(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      changes: {'successCriteria': 'be happier'},
      rationale: 'r',
    );
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      contains('no applicable structural change'),
    );
    expect(outcome.retryable, isFalse);

    expect(upserts, isEmpty, reason: 'a refusal must write nothing');
  });

  test('a revision over an already-corrupt tree fails validation and '
      'refuses to mint', () async {
    // Duplicate criterionIds on two OTHER leaves (e.g. a bad sync from an
    // old peer): the target change on the unique steps leaf is a REAL
    // structural change, so the apply step succeeds — proving it is the
    // validator, not an apply no-op, that vetoes the mint.
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v1',
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v1',
        agentId: agentId,
        version: 1,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Steps',
        statement: 'x',
        criteria: const GoalCriterion.allOf(
          criterionId: 'root',
          criteria: [
            criteria,
            GoalCriterion.habit(
              criterionId: 'dup',
              habitId: 'gym-a',
              window: GoalWindow.calendarWeek(),
              targetCount: 3,
            ),
            GoalCriterion.habit(
              criterionId: 'dup',
              habitId: 'gym-b',
              window: GoalWindow.calendarWeek(),
              targetCount: 2,
            ),
          ],
        ),
        createdAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    final outcome = await service.reviseFromProposal(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      changes: {'metric': 'steps', 'targetValue': 8000},
      rationale: 'r',
    );
    expect(
      (outcome as GoalSpecRevisionRefused).reason,
      contains('fail validation'),
    );
    expect(upserts, isEmpty);
  });

  test('version numbers keep counting past v2', () async {
    stubSpec(version: 4);
    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v4',
        changes: {'period': 'rolling 14 days'},
        rationale: 'longer horizon',
      ),
    );
    expect(
      (outcome as GoalSpecRevisionMinted).version.id,
      startsWith('$agentId:spec-v5-'),
    );
    expect(outcome.version.version, 5);
  });

  test('reads happen INSIDE the transaction, and successor ids carry a '
      'collision-proof suffix', () async {
    final order = <String>[];
    final txnSyncService = _OrderRecordingSyncService(order);
    when(() => txnSyncService.upsertEntity(any())).thenAnswer((
      invocation,
    ) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    final txnService = GoalSpecRevisionService(
      repository: repository,
      syncService: txnSyncService,
    );
    stubSpec();
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer((
      _,
    ) async {
      order.add('read-head');
      return AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v1',
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      );
    });
    final outcome = await txnService.reviseFromProposal(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      changes: {'targetValue': 8000},
      rationale: 'r',
    );
    expect(outcome, isA<GoalSpecRevisionMinted>());
    expect(
      order.first,
      'transaction',
      reason: 'the head read must be serialized by the transaction',
    );
    // Successor ids carry a random suffix: two disconnected replicas
    // minting the same version NUMBER can never collide on the row id,
    // so neither user-approved revision is swallowed by LWW.
    expect(
      (outcome as GoalSpecRevisionMinted).version.id,
      startsWith('$agentId:spec-v2-'),
    );
  });

  test('owner revisions carry an owner-priority version id marker', () async {
    stubSpec();

    final outcome = await service.reviseFromOwner(
      agentId: agentId,
      baseVersionId: '$agentId:spec-v1',
      displayName: 'Steps',
      title: 'Gentler steps',
      statement: 'Average 8,000 steps per day.',
      criteria: criteria,
    );

    expect(outcome, isA<GoalSpecRevisionMinted>());
    expect(
      (outcome as GoalSpecRevisionMinted).version.id,
      startsWith('$agentId:spec-v2-owner-'),
    );
  });

  test('a post-commit sync failure is reconciled: the head already moved '
      'to the minted version, so the approval is reported as committed — '
      'a retry must not mint twice', () async {
    stubSpec();
    final failing = (MockAgentSyncService()
      ..transactionDelegate = commitThenThrowTransaction);
    when(() => failing.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    final service = GoalSpecRevisionService(
      repository: repository,
      syncService: failing,
    );
    // After the (durable) writes, the repository serves the moved head.
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async =>
          upserts.whereType<GoalSpecHeadEntity>().lastOrNull ??
          AgentDomainEntity.goalSpecHead(
            id: goalSpecHeadId(agentId),
            agentId: agentId,
            versionId: '$agentId:spec-v1',
            updatedAt: DateTime(2026, 8),
            vectorClock: null,
          ) as GoalSpecHeadEntity,
    );
    when(
      () => repository.getEntity(
        any(that: startsWith('$agentId:spec-v2')),
      ),
    ).thenAnswer(
      (invocation) async => upserts
          .whereType<GoalSpecVersionEntity>()
          .where((v) => v.id == invocation.positionalArguments.first)
          .lastOrNull,
    );

    final outcome = await withClock(
      fixedClock,
      () => service.reviseFromProposal(
        agentId: agentId,
        baseVersionId: '$agentId:spec-v1',
        changes: {'targetValue': 8000},
        rationale: 'r',
      ),
    );
    expect(outcome, isA<GoalSpecRevisionMinted>());
    expect(
      (outcome as GoalSpecRevisionMinted).version.id,
      startsWith('$agentId:spec-v2-'),
    );
  });

  _registerGoalSpecVersionHeadsConformance();
}

class _OrderRecordingSyncService extends MockAgentSyncService {
  new(this.order);

  final List<String> order;

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) {
    order.add('transaction');
    return action();
  }
}

/// Runs the transaction body (writes land) and THEN throws — the durable
/// commit + failed outbox flush shape.
