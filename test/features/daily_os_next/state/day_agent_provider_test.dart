import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    hide dayAgentProvider;
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/real_day_agent.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/entity_factories.dart';
import '../test_doubles/mock_day_agent.dart';

void main() {
  // Default to an empty agent-update stream so providers that watch
  // `agentUpdateStreamProvider(...)` don't try to reach for `UpdateNotifications`
  // from GetIt at test time.
  final silenceAgentUpdates = agentUpdateStreamProvider.overrideWith(
    (ref, agentId) => const Stream<Set<String>>.empty(),
  );

  group('dayAgentProvider factory', () {
    ({
      RealDayAgent agent,
      MockDayAgentCaptureService captureService,
      MockDayAgentPlanService planService,
      MockDayAgentService dayAgentService,
      MockDayAgentShutdownService shutdownService,
      MockJournalDb journalDb,
      MockDayProcessingOutboxRepository outbox,
      MockDayProcessingRuntime runtime,
    })
    makeAgent() {
      final captureService = MockDayAgentCaptureService();
      final planService = MockDayAgentPlanService();
      final dayAgentService = MockDayAgentService();
      final shutdownService = MockDayAgentShutdownService();
      final journalDb = MockJournalDb();
      final outbox = MockDayProcessingOutboxRepository();
      final runtime = MockDayProcessingRuntime();
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          dayAgentCaptureServiceProvider.overrideWithValue(captureService),
          dayAgentPlanServiceProvider.overrideWithValue(planService),
          dayAgentServiceProvider.overrideWithValue(dayAgentService),
          dayAgentShutdownServiceProvider.overrideWithValue(shutdownService),
          journalDbProvider.overrideWithValue(journalDb),
          dayProcessingOutboxRepositoryProvider.overrideWithValue(outbox),
          dayProcessingRuntimeProvider.overrideWithValue(runtime),
          silenceAgentUpdates,
        ]),
      );
      addTearDown(container.dispose);

      return (
        agent: container.read(dayAgentProvider) as RealDayAgent,
        captureService: captureService,
        planService: planService,
        dayAgentService: dayAgentService,
        shutdownService: shutdownService,
        journalDb: journalDb,
        outbox: outbox,
        runtime: runtime,
      );
    }

    test(
      'constructs a RealDayAgent wired to the upstream service providers',
      () {
        final fixture = makeAgent();

        expect(fixture.agent.planService, same(fixture.planService));
        expect(fixture.agent.dayAgentService, same(fixture.dayAgentService));
        expect(fixture.agent.journalDb, same(fixture.journalDb));
        expect(fixture.agent.shutdownService, same(fixture.shutdownService));
      },
    );
  });

  group('currentDraftPlanProvider', () {
    final asOf = DateTime(2026, 5, 25);

    MockDayAgent freshAgent() => MockDayAgent(
      pendingLatency: Duration.zero,
      triageLatency: Duration.zero,
      draftLatency: Duration.zero,
      summarizeLatency: Duration.zero,
    );

    ProviderContainer makeContainer(DayAgentInterface agent) {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          dayAgentProvider.overrideWithValue(agent),
          silenceAgentUpdates,
        ]),
      )..listen(currentDraftPlanProvider(asOf), (_, _) {});
      addTearDown(container.dispose);
      return container;
    }

    test('returns null when the agent has no plan for the date', () async {
      // MockDayAgent.currentPlanForDate is hard-wired to return null.
      final plan = await makeContainer(
        freshAgent(),
      ).read(currentDraftPlanProvider(asOf).future);
      expect(plan, isNull);
    });

    test('returns the projected plan when the agent supplies one and forwards '
        'the requested date', () async {
      final agent = _PlanProvidingAgent();
      final plan = await makeContainer(
        agent,
      ).read(currentDraftPlanProvider(asOf).future);
      expect(plan, isNotNull);
      expect(plan!.dayDate, asOf);
      expect(agent.requestedDates, [asOf]);
    });
  });

  test('pendingPlanDiffsProvider asks the agent for the given day', () async {
    final asOf = DateTime(2026, 5, 25);
    final agent = _DiffProvidingAgent();
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        dayAgentProvider.overrideWithValue(agent),
        silenceAgentUpdates,
      ]),
    )..listen(pendingPlanDiffsProvider(asOf), (_, _) {});
    addTearDown(container.dispose);

    final diffs = await container.read(pendingPlanDiffsProvider(asOf).future);

    expect(diffs.single.id, 'diff-1');
    expect(agent.requestedDates, [asOf]);
  });

  group('dailyOsPlanDaysProvider', () {
    late MockAgentRepository agentRepository;

    setUp(() {
      agentRepository = MockAgentRepository();
    });

    ProviderContainer makeContainer() {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          agentRepositoryProvider.overrideWithValue(agentRepository),
          silenceAgentUpdates,
        ]),
      );
      addTearDown(container.dispose);
      return container;
    }

    DayPlanEntity makePlan(DateTime day, {DateTime? deletedAt}) {
      final dayId = dayAgentIdForDate(day);
      return AgentDomainEntity.dayPlan(
        id: dayAgentPlanEntityId(dayId),
        agentId: 'day-agent-001',
        dayId: dayId,
        planDate: day,
        data: DayPlanData(
          planDate: day,
          status: const DayPlanStatus.draft(),
        ),
        createdAt: day,
        updatedAt: day,
        deletedAt: deletedAt,
        vectorClock: null,
      ) as DayPlanEntity;
    }

    test('requests one id per day of the month and returns only days with a '
        'live plan', () async {
      final may13 = DateTime(2026, 5, 13);
      final may20 = DateTime(2026, 5, 20);
      when(() => agentRepository.getEntitiesByIds(any())).thenAnswer((
        invocation,
      ) async {
        final ids = invocation.positionalArguments.first as Iterable<String>;
        // One deterministic id per day in May 2026.
        expect(ids, hasLength(31));
        expect(ids, contains(dayAgentPlanEntityId(dayAgentIdForDate(may13))));
        return {
          dayAgentPlanEntityId(dayAgentIdForDate(may13)): makePlan(may13),
          // Soft-deleted plans must not produce a dot.
          dayAgentPlanEntityId(dayAgentIdForDate(may20)): makePlan(
            may20,
            deletedAt: DateTime(2026, 5, 21),
          ),
        };
      });

      final days = await makeContainer().read(
        dailyOsPlanDaysProvider(DateTime(2026, 5)).future,
      );

      expect(days, {may13});
    });

    test('returns the empty set when no plans exist in the month', () async {
      when(
        () => agentRepository.getEntitiesByIds(any()),
      ).thenAnswer((_) async => const {});

      final days = await makeContainer().read(
        dailyOsPlanDaysProvider(DateTime(2026, 6)).future,
      );

      expect(days, isEmpty);
    });
  });

  group('capturesForDateProvider', () {
    final forDate = DateTime(2026, 5, 25, 9);
    final dayAt = DateTime(2026, 5, 25);

    late MockDayAgentService dayAgentService;
    late MockAgentRepository agentRepository;
    setUp(() {
      dayAgentService = MockDayAgentService();
      agentRepository = MockAgentRepository();
      // The provider unions the resolved owner with the coordinator
      // (ADR 0032); default the coordinator leg to empty so owner-focused
      // tests stay unchanged. Specific stubs registered later win.
      when(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          any(),
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => const <AgentDomainEntity>[]);
    });

    ProviderContainer makeContainer() {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          dayAgentServiceProvider.overrideWithValue(dayAgentService),
          agentRepositoryProvider.overrideWithValue(agentRepository),
          silenceAgentUpdates,
        ]),
      )..listen(capturesForDateProvider(forDate), (_, _) {});
      addTearDown(container.dispose);
      return container;
    }

    CaptureEntity makeCapture({
      required String id,
      required String agentId,
      DateTime? capturedAt,
      DateTime? deletedAt,
    }) {
      return AgentDomainEntity.capture(
        id: id,
        agentId: agentId,
        transcript: 'tx-$id',
        capturedAt: capturedAt ?? forDate,
        createdAt: capturedAt ?? forDate,
        vectorClock: null,
        deletedAt: deletedAt,
      ) as CaptureEntity;
    }

    test('returns empty when no day agent exists for the date', () async {
      when(
        () => dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);

      final captures = await makeContainer().read(
        capturesForDateProvider(forDate).future,
      );

      expect(captures, isEmpty);
      verifyNever(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          any(),
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      );
    });

    test('queries the agent repo with the day-agent id and the capture entity '
        'type', () async {
      const agentId = 'day-agent-001';
      when(() => dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: AgentEntityTypes.capture,
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => const <AgentDomainEntity>[]);

      await makeContainer().read(capturesForDateProvider(forDate).future);

      // The provider re-derives the day-agent id from the supplied date.
      verify(() => dayAgentService.getDayAgentForDate(forDate)).called(1);
      verify(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: AgentEntityTypes.capture,
          subtype: any(named: 'subtype'),
        ),
      ).called(1);
    });

    test('filters out soft-deleted captures', () async {
      const agentId = 'day-agent-002';
      when(() => dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      final live = makeCapture(id: 'cap-live', agentId: agentId);
      final tombstone = makeCapture(
        id: 'cap-deleted',
        agentId: agentId,
        deletedAt: dayAt,
      );
      when(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: AgentEntityTypes.capture,
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => [live, tombstone]);
      final rows = await makeContainer().read(
        capturesForDateProvider(forDate).future,
      );

      expect(rows, hasLength(1));
      expect(rows.single.id, 'cap-live');
    });

    test(
      'returns only captures for the selected day under one planner (ADR 0022)',
      () async {
        // Simulate the post-flip world: one identity owns captures for several
        // days. The provider must surface only the selected date's workspace.
        const agentId = 'daily_os_planner';
        when(() => dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        final today = AgentDomainEntity.capture(
          id: 'cap-today',
          agentId: agentId,
          transcript: 'today',
          capturedAt: forDate,
          createdAt: forDate,
          vectorClock: null,
          dayId: 'dayplan-2026-05-25',
        ) as CaptureEntity;
        final otherDay = AgentDomainEntity.capture(
          id: 'cap-other',
          agentId: agentId,
          transcript: 'other day',
          capturedAt: DateTime(2026, 5, 26, 9),
          createdAt: DateTime(2026, 5, 26, 9),
          vectorClock: null,
          dayId: 'dayplan-2026-05-26',
        ) as CaptureEntity;
        when(
          () => agentRepository.getEntitiesByAgentIdAndSubtype(
            agentId,
            type: AgentEntityTypes.capture,
            subtype: any(named: 'subtype'),
          ),
        ).thenAnswer((_) async => [today, otherDay]);

        final rows = await makeContainer().read(
          capturesForDateProvider(forDate).future,
        );

        expect(rows.map((r) => r.id), ['cap-today']);
      },
    );

    test('unions coordinator captures with the per-day owner and dedupes by id '
        '(ADR 0032)', () async {
      // A per-day agent owns the day, but a pre-cutover capture synced in
      // under the coordinator — both must surface, shared ids only once.
      final ownerId = perDayAgentId('dayplan-2026-05-25');
      when(() => dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: ownerId,
          agentId: ownerId,
          kind: AgentKinds.dayAgent,
        ),
      );
      final ownCapture = makeCapture(id: 'cap-own', agentId: ownerId);
      final sharedOwn = makeCapture(id: 'cap-shared', agentId: ownerId);
      final plannerCapture = makeCapture(
        id: 'cap-planner',
        agentId: dailyOsPlannerAgentId,
      );
      final sharedPlanner = makeCapture(
        id: 'cap-shared',
        agentId: dailyOsPlannerAgentId,
      );
      when(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          ownerId,
          type: AgentEntityTypes.capture,
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => [ownCapture, sharedOwn]);
      when(
        () => agentRepository.getEntitiesByAgentIdAndSubtype(
          dailyOsPlannerAgentId,
          type: AgentEntityTypes.capture,
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => [plannerCapture, sharedPlanner]);

      final rows = await makeContainer().read(
        capturesForDateProvider(forDate).future,
      );

      expect(rows.map((r) => r.id).toSet(), {
        'cap-own',
        'cap-shared',
        'cap-planner',
      });
      expect(rows, hasLength(3));
    });
  });

  group('dayAgentIsRunningProvider', () {
    final date = DateTime(2026, 5, 25, 9);

    /// [perDayRunningIds] drives the per-day-agent check; [coordinatorWorkspaceKey]
    /// (when non-null) is the single `day:<dayId>` workspace the coordinator
    /// is currently running a wake for — `null` means the coordinator isn't
    /// running at all.
    ProviderContainer runningContainer({
      Set<String> perDayRunningIds = const {},
      String? coordinatorWorkspaceKey,
    }) {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          agentIsRunningProvider.overrideWith(
            (ref, agentId) => Stream.value(perDayRunningIds.contains(agentId)),
          ),
          agentIsRunningInWorkspaceProvider.overrideWith((ref, key) {
            final (agentId, workspaceKey) = key;
            final matches =
                agentId == dailyOsPlannerAgentId &&
                coordinatorWorkspaceKey != null &&
                workspaceKey == coordinatorWorkspaceKey;
            return Stream.value(matches);
          }),
        ]),
      );
      addTearDown(container.dispose);
      return container;
    }

    Future<bool> read(ProviderContainer container) async {
      container.listen(dayAgentIsRunningProvider(date), (_, _) {});
      // Let the underlying agentIsRunningProvider streams emit.
      await pumpEventQueue();
      return container.read(dayAgentIsRunningProvider(date));
    }

    test('true while the per-day agent for the date is running', () async {
      final container = runningContainer(
        perDayRunningIds: {perDayAgentIdForDate(date)},
      );
      expect(await read(container), isTrue);
    });

    test('true while the coordinator is running (pre-cutover days)', () async {
      final container = runningContainer(
        coordinatorWorkspaceKey: dayAgentWorkspaceKey(dayAgentIdForDate(date)),
      );
      expect(await read(container), isTrue);
    });

    test("false when only a different day's agent is running", () async {
      final container = runningContainer(
        perDayRunningIds: {perDayAgentIdForDate(DateTime(2026, 5, 26))},
      );
      expect(await read(container), isFalse);
    });

    test("false when the coordinator is running a wake for a different day's "
        'workspace', () async {
      final container = runningContainer(
        coordinatorWorkspaceKey: dayAgentWorkspaceKey(
          dayAgentIdForDate(DateTime(2026, 5, 26)),
        ),
      );
      expect(await read(container), isFalse);
    });

    test('false when nothing is running', () async {
      final container = runningContainer();
      expect(await read(container), isFalse);
    });
  });
}

/// Mock day agent that records the dates `currentPlanForDate` was called
/// with so we can assert the provider plumbed the right value through. The
/// returned plan is a minimal shape that round-trips the requested date.
class _PlanProvidingAgent extends MockDayAgent {
  new()
    : super(
        pendingLatency: Duration.zero,
        triageLatency: Duration.zero,
        draftLatency: Duration.zero,
        summarizeLatency: Duration.zero,
      );

  final List<DateTime> requestedDates = [];

  @override
  Future<DraftPlan?> currentPlanForDate(DateTime date) async {
    requestedDates.add(date);
    return DraftPlan(
      dayDate: date,
      blocks: const [],
      bands: const [],
      capacityMinutes: 480,
      scheduledMinutes: 0,
    );
  }
}

class _DiffProvidingAgent extends MockDayAgent {
  new()
    : super(
        pendingLatency: Duration.zero,
        triageLatency: Duration.zero,
        draftLatency: Duration.zero,
        summarizeLatency: Duration.zero,
      );

  final requestedDates = <DateTime>[];

  @override
  Future<List<PlanDiff>> pendingDiffsForDate(DateTime date) async {
    requestedDates.add(date);
    return [
      PlanDiff(
        id: 'diff-1',
        changes: const [],
        updatedPlan: DraftPlan.emptyForDay(date),
      ),
    ];
  }
}
