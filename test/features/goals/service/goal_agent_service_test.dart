import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_reader.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/entity_factories.dart';

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(
      AgentSubscription(id: 'f', agentId: 'f', matchEntityIds: const {}),
    );
  });

  const agentId = 'goal-agent-1';
  const criteria = GoalCriterion.habit(
    criterionId: 'gym',
    habitId: 'gym-habit',
    window: GoalWindow.calendarWeek(),
    targetCount: 3,
  );

  late MockAgentService agentService;
  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late MockWakeOrchestrator orchestrator;
  late MockUpdateNotifications updateNotifications;
  late GoalAgentService service;
  late List<AgentDomainEntity> upserts;

  setUp(() {
    agentService = MockAgentService();
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    orchestrator = MockWakeOrchestrator();
    updateNotifications = MockUpdateNotifications();
    when(() => updateNotifications.notifyUiOnly(any())).thenReturn(null);
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(() => repository.getAgentState(any())).thenAnswer((_) async => null);
    service = GoalAgentService(
      agentService: agentService,
      repository: repository,
      syncService: syncService,
      orchestrator: orchestrator,
      updateNotifications: updateNotifications,
    );
    upserts = [];
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    when(() => orchestrator.addSubscription(any())).thenReturn(null);
    when(() => orchestrator.clearThrottle(any())).thenReturn(null);
    when(
      () => orchestrator.cancelPendingWakes(
        any(),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    ).thenReturn(const []);
    when(
      () => orchestrator.enqueueDeferredAutomaticWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    ).thenAnswer((_) async => 'run-deferred');
    when(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
      ),
    ).thenReturn('run-initial');
    when(
      () => agentService.createAgent(
        kind: any(named: 'kind'),
        displayName: any(named: 'displayName'),
        config: any(named: 'config'),
        agentId: any(named: 'agentId'),
      ),
    ).thenAnswer(
      (_) async => AgentDomainEntity.agent(
        id: agentId,
        agentId: agentId,
        kind: AgentKinds.goalAgent,
        displayName: 'Gym 3×/week',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: '$agentId:state',
        config: const AgentConfig(),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        vectorClock: null,
      ) as AgentIdentityEntity,
    );
  });

  test('invalid criteria never reach persistence', () async {
    const doomed = GoalCriterion.allOf(criterionId: 'root', criteria: []);
    await expectLater(
      () => service.createGoalAgent(
        title: 'Broken',
        statement: 'x',
        criteria: doomed,
      ),
      throwsArgumentError,
    );
    verifyNever(
      () => agentService.createAgent(
        kind: any(named: 'kind'),
        displayName: any(named: 'displayName'),
        config: any(named: 'config'),
        agentId: any(named: 'agentId'),
      ),
    );
    expect(upserts, isEmpty);
  });

  test('an unmeetable quota is refused before anything is written', () async {
    // Structurally sound, but ten successes cannot fit in seven days of at
    // most one each.
    const unmeetable = GoalCriterion.habit(
      criterionId: 'gym',
      habitId: 'gym-habit',
      window: GoalWindow.rollingDays(count: 7),
      targetCount: 10,
    );
    await expectLater(
      () => service.createGoalAgent(
        title: 'Gym',
        statement: 'x',
        criteria: unmeetable,
      ),
      throwsA(
        isA<ArgumentError>().having(
          (error) => '${error.message}',
          'message',
          contains('unsatisfiable'),
        ),
      ),
    );
    verifyNever(
      () => agentService.createAgent(
        kind: any(named: 'kind'),
        displayName: any(named: 'displayName'),
        config: any(named: 'config'),
        agentId: any(named: 'agentId'),
      ),
    );
    expect(upserts, isEmpty);
  });

  test("creation keeps the user's say on whether the check-ins are the "
      'goal itself on spec v1', () async {
    await service.createGoalAgent(
      title: 'Journal',
      statement: 'Write in my journal every evening.',
      criteria: criteria,
      agentId: agentId,
      checkInsAreSubstance: true,
    );

    expect(
      upserts.whereType<GoalSpecVersionEntity>().single.checkInsAreSubstance,
      isTrue,
    );
  });

  test('a goal reports on its own unless it is created not to', () async {
    Future<bool?> createdWith({bool? automaticUpdates}) async {
      clearInteractions(agentService);
      await (automaticUpdates == null
          ? service.createGoalAgent(
              title: 'Journal',
              statement: 'x',
              criteria: criteria,
            )
          : service.createGoalAgent(
              title: 'Journal',
              statement: 'x',
              criteria: criteria,
              automaticUpdatesEnabled: automaticUpdates,
            ));
      final config =
          verify(
                () => agentService.createAgent(
                  kind: any(named: 'kind'),
                  displayName: any(named: 'displayName'),
                  config: captureAny(named: 'config'),
                  agentId: any(named: 'agentId'),
                ),
              ).captured.single
              as AgentConfig;
      return config.automaticUpdatesEnabled;
    }

    expect(await createdWith(), isTrue);
    expect(await createdWith(automaticUpdates: false), isFalse);
  });

  test('creation writes spec v1 + head + first cadence tick, then '
      'subscribes to the goal signals', () async {
    final identity = await service.createGoalAgent(
      title: 'Gym 3×/week',
      displayName: 'Juno',
      statement: 'Train at the station gym three times per week.',
      criteria: criteria,
      agentId: agentId,
    );
    expect(identity.kind, AgentKinds.goalAgent);

    final version = upserts.whereType<GoalSpecVersionEntity>().single;
    expect(version.version, 1);
    expect(version.status, GoalSpecVersionStatus.active);
    expect(version.authoredBy, 'user');
    expect(version.criteria, criteria);
    // Nobody said otherwise: the goal follows its criteria.
    expect(version.checkInsAreSubstance, isNull);

    final head = upserts.whereType<GoalSpecHeadEntity>().single;
    expect(head.id, goalSpecHeadId(agentId));
    expect(head.versionId, version.id);

    final cadence = upserts.whereType<ScheduledWakeEntity>().single;
    expect(cadence.workspaceKey, goalCadenceWorkspaceKey);

    // The just-created goal is evaluated immediately — no day-long blank
    // health while waiting for the next cadence tick.
    verify(
      () => orchestrator.enqueueManualWake(
        agentId: agentId,
        reason: any(named: 'reason'),
      ),
    ).called(1);

    final subscription =
        verify(() => orchestrator.addSubscription(captureAny())).captured.single
            as AgentSubscription;
    expect(subscription.id, goalSignalSubscriptionId(agentId));
    expect(subscription.agentId, agentId);
    expect(subscription.matchEntityIds, {'gym-habit'});
    // A habit check-off is atomic evidence and Phase A is €0: the wake
    // dispatches immediately instead of sitting behind the task-agent
    // 120-second coalescing window (the user's tap must be acknowledged
    // in seconds).
    expect(subscription.drainImmediately, isTrue);
    verify(
      () => agentService.createAgent(
        kind: AgentKinds.goalAgent,
        displayName: 'Juno',
        config: const AgentConfig(automaticUpdatesEnabled: true),
        agentId: agentId,
      ),
    ).called(1);
  });

  group('a goal filed in a category', () {
    late MockGoalMirrorService mirror;
    late List<String> looked;

    GoalAgentService filing({required String? profile}) => GoalAgentService(
      agentService: agentService,
      repository: repository,
      syncService: syncService,
      orchestrator: orchestrator,
      goalMirrorService: mirror,
      categoryProfileLookup: (id) async {
        looked.add(id);
        return profile;
      },
    );

    setUp(() {
      looked = [];
      mirror = MockGoalMirrorService();
      when(
        () => mirror.mirrorSpec(
          version: any(named: 'version'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((_) async => null);
      // The mirror reads back what the create wrote.
      when(() => repository.getEntity(any())).thenAnswer(
        (invocation) async => upserts
            .where((e) => e.id == invocation.positionalArguments.first)
            .lastOrNull,
      );
    });

    Future<AgentConfig> created(GoalAgentService service) async {
      await service.createGoalAgent(
        title: 'Gym 3×/week',
        displayName: 'Juno',
        statement: 'Train at the station gym three times per week.',
        criteria: criteria,
        agentId: agentId,
        categoryId: 'fitness',
      );
      return verify(
            () => agentService.createAgent(
              kind: AgentKinds.goalAgent,
              displayName: 'Juno',
              config: captureAny(named: 'config'),
              agentId: agentId,
            ),
          ).captured.single
          as AgentConfig;
    }

    test('its journal row is written in the category, so every check-in '
        'recorded against it is too', () async {
      await created(filing(profile: null));

      final version =
          verify(
                () => mirror.mirrorSpec(
                  version: captureAny(named: 'version'),
                  categoryId: 'fitness',
                ),
              ).captured.single
              as GoalSpecVersionEntity;
      expect(version.version, 1);
    });

    test('its agent starts on the profile the category names now, as a '
        "task's agent does", () async {
      final config = await created(filing(profile: 'profile-coach'));

      expect(looked, ['fitness']);
      final setup = config.inferenceSetup!;
      expect(setup.mode, AgentInferenceSetupMode.configured);
      expect(setup.origin, AgentInferenceSetupOrigin.categorySnapshot);
      expect(setup.baseProfileId, 'profile-coach');
      expect(setup.originEntityId, 'fitness');
      expect(config.profileId, 'profile-coach');
      expect(config.automaticUpdatesEnabled, isTrue);
    });

    test('a category naming no profile gives the agent a running setup that '
        'follows the category', () async {
      final config = await created(filing(profile: null));

      expect(config.inferenceSetup!.mode, AgentInferenceSetupMode.configured);
      expect(config.inferenceSetup!.followsCategory, isTrue);
      expect(config.inferenceSetup!.baseProfileId, isNull);
      expect(config.automaticUpdatesEnabled, isTrue);
    });
  });

  test('removeSignalSubscriptions drops the agent from the orchestrator', () {
    when(() => orchestrator.removeSubscriptions(any())).thenReturn(null);
    service.removeSignalSubscriptions(agentId);
    verify(() => orchestrator.removeSubscriptions(agentId)).called(1);
  });

  test('legacy goal configs keep automatic refreshes enabled', () {
    final legacy = AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      displayName: 'Goal',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: const AgentConfig(),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;

    expect(GoalAgentService.automaticUpdatesEnabled(legacy), isTrue);
    expect(
      GoalAgentService.automaticUpdatesEnabled(
        legacy.copyWith(
          config: const AgentConfig(automaticUpdatesEnabled: false),
        ),
      ),
      isFalse,
    );
  });

  test('an active automatic goal queues the deferred Phase A arm', () async {
    final identity = AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      displayName: 'Goal',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: const AgentConfig(automaticUpdatesEnabled: true),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;
    when(() => repository.getEntity(agentId)).thenAnswer((_) async => identity);

    await service.scheduleAutomaticReportRefresh(agentId);

    verify(
      () => orchestrator.enqueueDeferredAutomaticWake(
        agentId: agentId,
        reason: WakeReason.subscription.name,
        triggerTokens: const {goalDeferredReportRefreshTriggerToken},
        workspaceKey: goalReportRefreshTriggerToken,
      ),
    ).called(1);
  });

  test('a disabled or dormant goal never queues automatic inference', () async {
    AgentIdentityEntity identity({
      bool enabled = false,
      AgentLifecycle lifecycle = AgentLifecycle.active,
    }) => AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      displayName: 'Goal',
      lifecycle: lifecycle,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: AgentConfig(automaticUpdatesEnabled: enabled),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;
    when(
      () => repository.getEntity(agentId),
    ).thenAnswer((_) async => identity());
    await service.scheduleAutomaticReportRefresh(agentId);

    when(
      () => repository.getEntity(agentId),
    ).thenAnswer(
      (_) async => identity(enabled: true, lifecycle: AgentLifecycle.dormant),
    );
    await service.scheduleAutomaticReportRefresh(agentId);

    verifyNever(
      () => orchestrator.enqueueDeferredAutomaticWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    );
  });

  test('turning automatic refreshes off persists the preference and cancels '
      'only pending work', () async {
    final identity = AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      displayName: 'Goal',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: const AgentConfig(automaticUpdatesEnabled: true),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;
    when(() => repository.getEntity(agentId)).thenAnswer((_) async => identity);
    await service.updateAutomaticUpdates(agentId: agentId, enabled: false);

    final written = upserts.whereType<AgentIdentityEntity>().single;
    expect(written.config.automaticUpdatesEnabled, isFalse);
    verify(() => orchestrator.clearThrottle(agentId)).called(1);
    verify(
      () => orchestrator.cancelPendingWakes(
        agentId,
        workspaceKey: goalReportRefreshTriggerToken,
      ),
    ).called(1);
    verifyNever(
      () => orchestrator.enqueueDeferredAutomaticWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    );
  });

  test(
    'toggling automatic refreshes pings the UI in both directions',
    () async {
      // The identity write goes through the sync service, which does not
      // notify on its own — without this ping the switch keeps rendering the
      // old value until its provider is rebuilt from scratch.
      AgentIdentityEntity identity({required bool enabled}) =>
          AgentDomainEntity.agent(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.goalAgent,
            displayName: 'Goal',
            lifecycle: AgentLifecycle.active,
            mode: AgentInteractionMode.autonomous,
            allowedCategoryIds: const {},
            currentStateId: '$agentId:state',
            config: AgentConfig(automaticUpdatesEnabled: enabled),
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
            vectorClock: null,
          ) as AgentIdentityEntity;
      when(
        () => repository.getEntity(agentId),
      ).thenAnswer((_) async => identity(enabled: false));
      when(() => repository.getAgentState(agentId)).thenAnswer(
        (_) async => AgentDomainEntity.agentState(
          id: '$agentId:state',
          agentId: agentId,
          slots: const AgentSlots(),
          updatedAt: DateTime(2026, 8, 13, 12),
          vectorClock: null,
        ) as AgentStateEntity,
      );

      await service.updateAutomaticUpdates(agentId: agentId, enabled: true);

      final enabling =
          verify(
                () => updateNotifications.notifyUiOnly(captureAny()),
              ).captured.single
              as Set<String>;
      expect(enabling, containsAll(<String>{agentId, agentNotification}));

      // The disable path returns early into skipPendingReportRefresh, so it
      // has to ping before that early return.
      when(
        () => repository.getEntity(agentId),
      ).thenAnswer((_) async => identity(enabled: true));
      await service.updateAutomaticUpdates(agentId: agentId, enabled: false);

      final disabling =
          verify(
                () => updateNotifications.notifyUiOnly(captureAny()),
              ).captured.single
              as Set<String>;
      expect(disabling, containsAll(<String>{agentId, agentNotification}));
    },
  );

  test('a rejected toggle never pings the UI', () async {
    await expectLater(
      service.updateAutomaticUpdates(agentId: agentId, enabled: false),
      throwsA(isA<StateError>()),
    );

    verifyNever(() => updateNotifications.notifyUiOnly(any()));
  });

  test('changing automatic refreshes rejects a missing goal agent', () async {
    await expectLater(
      service.updateAutomaticUpdates(agentId: agentId, enabled: false),
      throwsA(isA<StateError>()),
    );

    expect(upserts, isEmpty);
    verifyNever(() => orchestrator.clearThrottle(agentId));
    verifyNever(
      () => orchestrator.cancelPendingWakes(
        agentId,
        workspaceKey: goalReportRefreshTriggerToken,
      ),
    );
  });

  group('updateBriefingLanguage', () {
    AgentIdentityEntity goal({
      String? languageCode,
      String kind = AgentKinds.goalAgent,
    }) => AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: kind,
      displayName: 'Goal',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: AgentConfig(
        automaticUpdatesEnabled: true,
        languageCode: languageCode,
      ),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;

    test('stores the picked language on the identity, keeping the rest of '
        'its config, and pings the UI', () async {
      when(
        () => repository.getEntity(agentId),
      ).thenAnswer((_) async => goal());

      final changed = await withClock(
        Clock.fixed(DateTime(2026, 9, 1, 8)),
        () => service.updateBriefingLanguage(
          agentId: agentId,
          languageCode: 'de',
        ),
      );

      expect(changed, isTrue);
      final written = upserts.single as AgentIdentityEntity;
      expect(written.config.languageCode, 'de');
      expect(written.config.automaticUpdatesEnabled, isTrue);
      expect(written.updatedAt, DateTime(2026, 9, 1, 8));
      final pinged =
          verify(
                () => updateNotifications.notifyUiOnly(captureAny()),
              ).captured.single
              as Set<String>;
      expect(pinged, containsAll(<String>{agentId, agentNotification}));
    });

    test("a language is the agent's setting: it mints no spec version and "
        "leaves the goal's banners alone", () async {
      when(
        () => repository.getEntity(agentId),
      ).thenAnswer((_) async => goal());

      await service.updateBriefingLanguage(
        agentId: agentId,
        languageCode: 'fr',
      );

      expect(upserts, hasLength(1));
      expect(upserts.single, isA<AgentIdentityEntity>());
    });

    test('null returns the goal to following its journal', () async {
      when(
        () => repository.getEntity(agentId),
      ).thenAnswer((_) async => goal(languageCode: 'de'));

      expect(
        await service.updateBriefingLanguage(
          agentId: agentId,
          languageCode: null,
        ),
        isTrue,
      );
      expect(
        (upserts.single as AgentIdentityEntity).config.languageCode,
        isNull,
      );
    });

    test(
      'the language already stored writes nothing and pings nobody',
      () async {
        when(
          () => repository.getEntity(agentId),
        ).thenAnswer((_) async => goal(languageCode: 'de'));

        expect(
          await service.updateBriefingLanguage(
            agentId: agentId,
            languageCode: 'de',
          ),
          isFalse,
        );
        expect(upserts, isEmpty);
        verifyNever(() => updateNotifications.notifyUiOnly(any()));
      },
    );

    test('an unsupported code is refused before anything is read', () async {
      await expectLater(
        service.updateBriefingLanguage(agentId: agentId, languageCode: 'xx'),
        throwsArgumentError,
      );
      expect(upserts, isEmpty);
      verifyNever(() => repository.getEntity(any()));
    });

    test(
      'a missing goal agent, or another kind of agent, is refused',
      () async {
        await expectLater(
          service.updateBriefingLanguage(agentId: agentId, languageCode: 'de'),
          throwsA(isA<StateError>()),
        );
        when(
          () => repository.getEntity(agentId),
        ).thenAnswer((_) async => goal(kind: AgentKinds.taskAgent));
        await expectLater(
          service.updateBriefingLanguage(agentId: agentId, languageCode: 'de'),
          throwsA(isA<StateError>()),
        );
        expect(upserts, isEmpty);
        verifyNever(() => updateNotifications.notifyUiOnly(any()));
      },
    );
  });

  test('turning automatic refreshes on queues one catch-up for a stale '
      'report', () async {
    AgentIdentityEntity identity({required bool enabled}) =>
        AgentDomainEntity.agent(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.goalAgent,
          displayName: 'Goal',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: '$agentId:state',
          config: AgentConfig(automaticUpdatesEnabled: enabled),
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          vectorClock: null,
        ) as AgentIdentityEntity;
    var reads = 0;
    when(() => repository.getEntity(agentId)).thenAnswer((_) async {
      reads++;
      return identity(enabled: reads > 1);
    });
    when(() => repository.getAgentState(agentId)).thenAnswer(
      (_) async => AgentDomainEntity.agentState(
        id: '$agentId:state',
        agentId: agentId,
        slots: const AgentSlots(),
        updatedAt: DateTime(2026, 8, 13, 12),
        vectorClock: null,
        reportFreshAt: DateTime(2026, 8, 13, 10),
        reportStaleAt: DateTime(2026, 8, 13, 11),
      ) as AgentStateEntity,
    );

    await service.updateAutomaticUpdates(agentId: agentId, enabled: true);

    expect(
      upserts
          .whereType<AgentIdentityEntity>()
          .single
          .config
          .automaticUpdatesEnabled,
      isTrue,
    );
    verify(
      () => orchestrator.enqueueDeferredAutomaticWake(
        agentId: agentId,
        reason: WakeReason.subscription.name,
        triggerTokens: const {goalDeferredReportRefreshTriggerToken},
        workspaceKey: goalReportRefreshTriggerToken,
      ),
    ).called(1);
  });

  test('restoring a countdown reconstructs its goal-specific trigger', () {
    final identity = AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      displayName: 'Goal',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: const AgentConfig(automaticUpdatesEnabled: true),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;
    final dueAt = DateTime(2026, 8, 13, 12, 2);
    final state = AgentDomainEntity.agentState(
      id: '$agentId:state',
      agentId: agentId,
      slots: const AgentSlots(),
      updatedAt: DateTime(2026, 8, 13, 12),
      vectorClock: null,
      nextWakeAt: dueAt,
    ) as AgentStateEntity;
    when(
      () => orchestrator.restorePendingWake(
        agentId: any(named: 'agentId'),
        dueAt: any(named: 'dueAt'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
        reasonId: any(named: 'reasonId'),
      ),
    ).thenReturn(null);

    service.restorePendingReportRefresh(identity: identity, state: state);

    verify(
      () => orchestrator.restorePendingWake(
        agentId: agentId,
        dueAt: dueAt,
        triggerTokens: const {goalDeferredReportRefreshTriggerToken},
        workspaceKey: goalReportRefreshTriggerToken,
        reasonId: goalDeferredReportRefreshTriggerToken,
      ),
    ).called(1);
  });

  test('a disabled goal clears a restored local countdown', () {
    final identity = AgentDomainEntity.agent(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      displayName: 'Goal',
      lifecycle: AgentLifecycle.active,
      mode: AgentInteractionMode.autonomous,
      allowedCategoryIds: const {},
      currentStateId: '$agentId:state',
      config: const AgentConfig(automaticUpdatesEnabled: false),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      vectorClock: null,
    ) as AgentIdentityEntity;
    final state = AgentDomainEntity.agentState(
      id: '$agentId:state',
      agentId: agentId,
      slots: const AgentSlots(),
      updatedAt: DateTime(2026, 8, 13, 12),
      vectorClock: null,
      nextWakeAt: DateTime(2026, 8, 13, 12, 2),
    ) as AgentStateEntity;

    service.restorePendingReportRefresh(identity: identity, state: state);

    verify(() => orchestrator.clearThrottle(agentId)).called(1);
    verify(
      () => orchestrator.cancelPendingWakes(
        agentId,
        workspaceKey: goalReportRefreshTriggerToken,
      ),
    ).called(1);
  });

  test('category time marks the report stale while bounded signals wake', () {
    const categoryTime = GoalCriterion.categoryTime(
      criterionId: 'coding-time',
      categoryId: 'coding',
      window: GoalWindow.rollingDays(count: 7),
      targetHours: 10,
      aggregation: GoalAggregation.sum,
    );
    const mixed = GoalCriterion.allOf(
      criterionId: 'balanced',
      criteria: [criteria, categoryTime],
    );

    service.registerSignalSubscription(
      agentId,
      makeTestGoalSpecVersion(criteria: mixed),
    );

    final subscriptions = verify(
      () => orchestrator.addSubscription(captureAny()),
    ).captured.cast<AgentSubscription>();
    final immediate = subscriptions.singleWhere(
      (subscription) => subscription.id == goalSignalSubscriptionId(agentId),
    );
    expect(immediate.matchEntityIds, {'gym-habit'});
    expect(immediate.drainImmediately, isTrue);
    expect(immediate.reportStaleOnly, isFalse);

    final stale = subscriptions.singleWhere(
      (subscription) =>
          subscription.id == goalStaleSignalSubscriptionId(agentId),
    );
    expect(stale.matchEntityIds, goalStaleSignalTriggerTokens(categoryTime));
    expect(stale.drainImmediately, isFalse);
    expect(stale.reportStaleOnly, isTrue);
    verify(() => orchestrator.removeSubscriptions(agentId)).called(1);
  });

  group('check-in time', () {
    const reflect = GoalCriterion.checkInTime(
      criterionId: 'reflect',
      window: GoalWindow.day(),
      aggregation: GoalAggregation.sum,
      targetMinutes: 3,
    );

    GoalAgentService withGoalRows() => GoalAgentService(
      agentService: agentService,
      repository: repository,
      syncService: syncService,
      orchestrator: orchestrator,
      updateNotifications: updateNotifications,
      goalEntryIdFor: (agentId) => 'goal-row-of-$agentId',
    );

    test('a goal measuring check-in time watches its own journal row, so '
        'every linked check-in evaluates at once', () {
      withGoalRows().registerSignalSubscription(
        agentId,
        makeTestGoalSpecVersion(
          criteria: const GoalCriterion.allOf(
            criterionId: 'mindful',
            criteria: [criteria, reflect],
          ),
        ),
      );

      final immediate = verify(() => orchestrator.addSubscription(captureAny()))
          .captured
          .cast<AgentSubscription>()
          .singleWhere(
            (subscription) =>
                subscription.id == goalSignalSubscriptionId(agentId),
          );
      expect(immediate.matchEntityIds, {'gym-habit', 'goal-row-of-$agentId'});
      expect(immediate.drainImmediately, isTrue);
    });

    Set<String> immediateTokens() =>
        verify(() => orchestrator.addSubscription(captureAny())).captured
            .cast<AgentSubscription>()
            .singleWhere(
              (subscription) =>
                  subscription.id == goalSignalSubscriptionId(agentId),
            )
            .matchEntityIds;

    test('a goal whose check-ins are its substance watches its own row even '
        'when no criterion counts their minutes', () {
      withGoalRows().registerSignalSubscription(
        agentId,
        makeTestGoalSpecVersion(criteria: criteria, checkInsAreSubstance: true),
      );

      expect(immediateTokens(), {'gym-habit', 'goal-row-of-$agentId'});
    });

    test('a photo linked to the goal wakes nothing; a check-in or a habit '
        'done beside it does', () {
      withGoalRows().registerSignalSubscription(
        agentId,
        makeTestGoalSpecVersion(criteria: criteria, checkInsAreSubstance: true),
      );
      final wakes = verify(() => orchestrator.addSubscription(captureAny()))
          .captured
          .cast<AgentSubscription>()
          .singleWhere(
            (subscription) =>
                subscription.id == goalSignalSubscriptionId(agentId),
          )
          .predicate!;
      final photo = {
        'goal-row-of-$agentId',
        'photo-1',
        imageNotification,
        linkedPhotoNotification('goal-row-of-$agentId'),
      };

      expect(wakes(photo), isFalse);
      expect(wakes({...photo, audioNotification}), isTrue);
      expect(wakes({...photo, 'gym-habit'}), isTrue);

      final waiting = {
        'goal-row-of-$agentId',
        'recording-1',
        audioNotification,
        linkedUnconfirmedNotification('goal-row-of-$agentId'),
      };
      expect(wakes(waiting), isFalse);
      expect(wakes({...waiting, textEntryNotification}), isTrue);
      expect(wakes({'goal-row-of-$agentId', 'recording-1'}), isTrue);
    });

    test('a check-in time goal the user says is not a journal still watches '
        'its row, because the minutes are a criterion', () {
      withGoalRows().registerSignalSubscription(
        agentId,
        makeTestGoalSpecVersion(
          criteria: reflect,
          checkInsAreSubstance: false,
        ),
      );

      expect(immediateTokens(), {'goal-row-of-$agentId'});
    });

    test('a goal that does not measure it never wakes on its check-ins', () {
      withGoalRows().registerSignalSubscription(
        agentId,
        makeTestGoalSpecVersion(criteria: criteria),
      );

      final immediate = verify(() => orchestrator.addSubscription(captureAny()))
          .captured
          .cast<AgentSubscription>()
          .singleWhere(
            (subscription) =>
                subscription.id == goalSignalSubscriptionId(agentId),
          );
      // Check-ins only mark its report stale, through the check-in notifier.
      expect(immediate.matchEntityIds, {'gym-habit'});
    });
  });

  test('health samples both evaluate and mark exact report evidence stale', () {
    const weight = GoalCriterion.metric(
      criterionId: 'weight',
      dataType: GoalHealthDataTypes.weight,
      window: GoalWindow.rollingDays(count: 7),
      aggregation: GoalAggregation.dailySumThenAverage,
      target: 88,
      direction: GoalDirection.atMost,
    );

    service.registerSignalSubscription(
      agentId,
      makeTestGoalSpecVersion(criteria: weight),
    );

    final subscriptions = verify(
      () => orchestrator.addSubscription(captureAny()),
    ).captured.cast<AgentSubscription>();
    final immediate = subscriptions.singleWhere(
      (subscription) => subscription.id == goalSignalSubscriptionId(agentId),
    );
    final stale = subscriptions.singleWhere(
      (subscription) =>
          subscription.id == goalStaleSignalSubscriptionId(agentId),
    );
    expect(immediate.matchEntityIds, {GoalHealthDataTypes.weight});
    expect(immediate.drainImmediately, isTrue);
    expect(stale.matchEntityIds, {GoalHealthDataTypes.weight});
    expect(stale.reportStaleOnly, isTrue);
  });

  test('refreshAfterRevision re-registers changed signals and wakes the goal '
      'immediately', () {
    const revised = GoalCriterion.habit(
      criterionId: 'run',
      habitId: 'run-habit',
      window: GoalWindow.rollingDays(count: 7),
      targetCount: 5,
    );

    service.refreshAfterRevision(
      agentId: agentId,
      spec: makeTestGoalSpecVersion(criteria: revised),
    );

    final subscription =
        verify(() => orchestrator.addSubscription(captureAny())).captured.single
            as AgentSubscription;
    expect(subscription.matchEntityIds, {'run-habit'});
    verify(
      () => orchestrator.enqueueManualWake(
        agentId: agentId,
        reason: 'goal revised',
      ),
    ).called(1);
  });

  test(
    'a repeated create for an existing goal refuses to rewrite spec v1, '
    'and the guard runs INSIDE the creation transaction',
    () async {
      // Two concurrent creates for the same id must serialize on the
      // transaction — a preflight read outside it would let both pass and
      // the loser rewrite the immutable spec v1.
      final order = <String>[];
      final txnSyncService = _OrderRecordingSyncService(order);
      when(() => txnSyncService.upsertEntity(any())).thenAnswer(
        (invocation) async {
          upserts.add(
            invocation.positionalArguments.first as AgentDomainEntity,
          );
        },
      );
      final txnService = GoalAgentService(
        agentService: agentService,
        repository: repository,
        syncService: txnSyncService,
        orchestrator: orchestrator,
      );
      when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
        (_) async {
          order.add('guard');
          return AgentDomainEntity.goalSpecHead(
            id: goalSpecHeadId(agentId),
            agentId: agentId,
            versionId: '$agentId:spec-v1',
            updatedAt: DateTime(2026),
            vectorClock: null,
          );
        },
      );
      await expectLater(
        () => txnService.createGoalAgent(
          title: 'Gym 3×/week',
          statement: 'x',
          criteria: criteria,
          agentId: agentId,
        ),
        throwsStateError,
      );
      expect(order, ['transaction', 'guard']);
      expect(upserts, isEmpty);
      verifyNever(
        () => agentService.createAgent(
          kind: any(named: 'kind'),
          displayName: any(named: 'displayName'),
          config: any(named: 'config'),
          agentId: any(named: 'agentId'),
        ),
      );
    },
  );
  test('a post-commit sync failure is reconciled: the goal is durable, so '
      'the creation reports success instead of inviting a duplicate '
      'retry', () async {
    final failing = (MockAgentSyncService()
      ..transactionDelegate = commitThenThrowTransaction);
    final failUpserts = <AgentDomainEntity>[];
    when(() => failing.upsertEntity(any())).thenAnswer((invocation) async {
      failUpserts.add(
        invocation.positionalArguments.first as AgentDomainEntity,
      );
    });
    final reconciling = GoalAgentService(
      agentService: agentService,
      repository: repository,
      syncService: failing,
      orchestrator: orchestrator,
    );
    // After the durable writes, the repository serves the committed rows.
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => failUpserts.whereType<GoalSpecHeadEntity>().lastOrNull,
    );
    when(
      () => repository.getEntity('$agentId:spec-v1'),
    ).thenAnswer(
      (_) async => failUpserts.whereType<GoalSpecVersionEntity>().lastOrNull,
    );

    final identity = await reconciling.createGoalAgent(
      title: 'Gym 3×/week',
      statement: 'x',
      criteria: criteria,
      agentId: agentId,
    );
    expect(identity.agentId, agentId);
    expect(
      failUpserts.whereType<GoalSpecHeadEntity>(),
      hasLength(1),
      reason: 'exactly one goal exists — no duplicate mint on retry',
    );
  });

  group('deleteGoalAgent', () {
    test('retires the goal through the shared destroyed lifecycle', () async {
      when(() => agentService.cancelPendingWake(agentId)).thenReturn(null);
      when(() => agentService.abortRunningWake(agentId)).thenReturn(true);
      when(() => orchestrator.removeSubscriptions(agentId)).thenReturn(null);
      when(
        () => agentService.destroyAgent(agentId),
      ).thenAnswer((_) async => true);

      expect(await service.deleteGoalAgent(agentId), isTrue);

      verify(() => agentService.cancelPendingWake(agentId)).called(1);
      verify(() => agentService.abortRunningWake(agentId)).called(1);
      verify(() => orchestrator.removeSubscriptions(agentId)).called(1);
      verify(() => agentService.destroyAgent(agentId)).called(1);
    });

    test('clears the armed off-track alert as the last leg', () async {
      // Destroying the agent is what stops the ticks, so no later tick can
      // retract an alert armed weeks ago — the cascade has to.
      final alerts = MockGoalOffTrackSink();
      when(() => alerts.clearFor(any())).thenAnswer((_) async {});
      when(() => agentService.cancelPendingWake(agentId)).thenReturn(null);
      when(() => agentService.abortRunningWake(agentId)).thenReturn(true);
      when(() => orchestrator.removeSubscriptions(agentId)).thenReturn(null);
      when(
        () => agentService.destroyAgent(agentId),
      ).thenAnswer((_) async => true);
      final wired = GoalAgentService(
        agentService: agentService,
        repository: repository,
        syncService: syncService,
        orchestrator: orchestrator,
        offTrackAlerts: alerts,
      );

      expect(await wired.deleteGoalAgent(agentId), isTrue);

      verify(() => alerts.clearFor(agentId)).called(1);
    });

    test('leaves the alert alone when nothing was destroyed', () async {
      final alerts = MockGoalOffTrackSink();
      when(
        () => agentService.destroyAgent('missing'),
      ).thenAnswer((_) async => false);
      final wired = GoalAgentService(
        agentService: agentService,
        repository: repository,
        syncService: syncService,
        orchestrator: orchestrator,
        offTrackAlerts: alerts,
      );

      expect(await wired.deleteGoalAgent('missing'), isFalse);

      verifyNever(() => alerts.clearFor(any()));
    });

    test('reports when no goal matched the id', () async {
      when(
        () => agentService.destroyAgent('missing'),
      ).thenAnswer((_) async => false);

      expect(await service.deleteGoalAgent('missing'), isFalse);

      verify(() => agentService.destroyAgent('missing')).called(1);
      verifyNever(() => agentService.cancelPendingWake('missing'));
      verifyNever(() => agentService.abortRunningWake('missing'));
      verifyNever(() => orchestrator.removeSubscriptions('missing'));
    });

    test('preserves the live runtime when the lifecycle write throws', () {
      when(
        () => agentService.destroyAgent('goal-live'),
      ).thenThrow(StateError('sync write failed'));

      expect(
        () => service.deleteGoalAgent('goal-live'),
        throwsA(isA<StateError>()),
      );
      verifyNever(() => agentService.cancelPendingWake('goal-live'));
      verifyNever(() => agentService.abortRunningWake('goal-live'));
      verifyNever(() => orchestrator.removeSubscriptions('goal-live'));
    });
  });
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
