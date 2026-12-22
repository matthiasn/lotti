import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_progress_models.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_reader.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_today_portion.dart';
import 'package:lotti/features/goals/runtime/goal_agent_phase_a.dart';
import 'package:lotti/features/goals/runtime/goal_wake_facts.dart';
import 'package:lotti/features/goals/workflow/goal_question.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

class _FakeSignalReader extends GoalSignalReader {
  new(this.window) : super(journalDb: MockJournalDb());

  final GoalSignalWindow window;

  /// The goal row every read was asked for — check-in time reads its
  /// check-ins through it.
  final goalEntryIds = <String?>[];

  @override
  Future<GoalSignalWindow> read({
    required GoalCriterion criteria,
    required DateTime reference,
    int shortTermDays = 3,
    bool includeTimeEntryEvidence = true,
    DateTime? timeEntryEvidenceStart,
    DateTime? timeEntryEndExclusive,
    String? goalEntryId,
  }) async {
    goalEntryIds.add(goalEntryId);
    return window;
  }
}

/// Records every read and holds the first one until [release].
class _GatedSignalReader extends GoalSignalReader {
  new(this.window, this.reads) : super(journalDb: MockJournalDb());

  final GoalSignalWindow window;
  final List<String> reads;
  final _gate = Completer<void>();
  var _held = false;

  void release() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<GoalSignalWindow> read({
    required GoalCriterion criteria,
    required DateTime reference,
    int shortTermDays = 3,
    bool includeTimeEntryEvidence = true,
    DateTime? timeEntryEvidenceStart,
    DateTime? timeEntryEndExclusive,
    String? goalEntryId,
  }) async {
    reads.add('read');
    if (!_held) {
      _held = true;
      await _gate.future;
    }
    return window;
  }
}

void main() {
  setUpAll(registerAllFallbackValues);

  // Saturday 2026-08-08, 14:30 local.
  final now = DateTime(2026, 8, 8, 14, 30);
  final fixedClock = Clock.fixed(now);
  const agentId = 'goal-agent-1';

  const criteria = GoalCriterion.metric(
    criterionId: 'steps',
    dataType: 'cumulative_step_count',
    window: GoalWindow.rollingDays(count: 7),
    aggregation: GoalAggregation.dailySumThenAverage,
    target: 10000,
  );

  final identity = AgentDomainEntity.agent(
    id: agentId,
    agentId: agentId,
    kind: AgentKinds.goalAgent,
    displayName: 'Daily steps',
    lifecycle: AgentLifecycle.active,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: const {},
    currentStateId: '$agentId:state',
    config: const AgentConfig(),
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    vectorClock: null,
  ) as AgentIdentityEntity;

  final specVersion = AgentDomainEntity.goalSpecVersion(
    id: '$agentId:spec-v1',
    agentId: agentId,
    version: 1,
    status: GoalSpecVersionStatus.active,
    authoredBy: 'user',
    title: 'Daily steps',
    statement: 'Average 10,000 steps a day.',
    criteria: criteria,
    createdAt: DateTime(2026),
    vectorClock: null,
  );

  final specHead = AgentDomainEntity.goalSpecHead(
    id: goalSpecHeadId(agentId),
    agentId: agentId,
    versionId: '$agentId:spec-v1',
    updatedAt: DateTime(2026),
    vectorClock: null,
  );

  GoalSignalWindow onTrackSignals() => GoalSignalWindow(
    quantitativeDailySums: {
      'cumulative_step_count': {
        for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 11000,
      },
    },
  );

  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late List<AgentDomainEntity> upserts;
  late List<String> refreshRequests;

  /// What the tick did, in order: transaction boundaries and alert calls.
  late List<String> events;
  late _RecordingOffTrackSink alerts;

  GoalAgentPhaseA phaseA(GoalSignalWindow signals) => GoalAgentPhaseA(
    repository: repository,
    syncService: syncService,
    signalReader: _FakeSignalReader(signals),
    onReportRefreshNeeded: (id) async => refreshRequests.add(id),
    offTrackAlerts: alerts,
  );

  setUp(() {
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    upserts = [];
    refreshRequests = [];
    events = [];
    alerts = _RecordingOffTrackSink(events);
    syncService.transactionDelegate = <T>(action) async {
      events.add('tx:begin');
      final result = await action();
      events.add('tx:commit');
      return result;
    };
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => repository.getEntitiesByAgentId(
        any(),
        type: any(named: 'type'),
      ),
    ).thenAnswer((_) async => []);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
  });

  /// The escalation wakes this test's runs armed, in write order.
  List<ScheduledWakeEntity> escalations() => upserts
      .whereType<ScheduledWakeEntity>()
      .where((wake) => isGoalEscalationWorkspace(wake.workspaceKey))
      .toList();

  void stubSpec() {
    when(
      () => repository.getEntity(goalSpecHeadId(agentId)),
    ).thenAnswer((_) async => specHead);
    when(
      () => repository.getEntity('$agentId:spec-v1'),
    ).thenAnswer((_) async => specVersion);
  }

  Future<WakeResult> run(GoalSignalWindow signals) => withClock(
    fixedClock,
    () => phaseA(signals).execute(
      agentIdentity: identity,
      runKey: 'run-1',
      triggerTokens: const {'cumulative_step_count'},
      threadId: 'thread-1',
    ),
  );

  GoalNudgeEntity staleNudge() => AgentDomainEntity.goalNudge(
    id: 'ad-overdue',
    agentId: agentId,
    status: NudgeStatus.active,
    brief: const NudgeBrief(
      headline: 'Old copy',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    ),
    briefDigest: 'old-copy',
    createdAt: DateTime(2026, 8, 5),
    updatedAt: DateTime(2026, 8, 5),
    vectorClock: null,
    staleAt: DateTime(2026, 8, 7, 9),
  ) as GoalNudgeEntity;

  test(
    'wake facts retain tracked-time evidence for model pattern analysis',
    () async {
      stubSpec();
      final session = GoalCategoryTimeSession(
        categoryId: 'vibe-coding',
        dateFrom: DateTime(2026, 8, 7, 23),
        dateTo: DateTime(2026, 8, 8, 1),
      );
      final labelEvidence = GoalLabelTimeEntryEvidence(
        entryId: 'entry-1',
        labelId: 'content',
        dateFrom: DateTime(2026, 8, 8, 9),
        dateTo: DateTime(2026, 8, 8, 9, 45),
        markdown: 'Drafted **three** sections.',
      );
      final signals = GoalSignalWindow(
        quantitativeDailySums: onTrackSignals().quantitativeDailySums,
        quantitativeObservationsByType: {
          'cumulative_step_count': [
            GoalMetricObservation(
              recordedAt: DateTime(2026, 8, 8, 8),
              value: 10680,
            ),
          ],
        },
        categoryTimeSessionsByCategory: {
          'vibe-coding': [session],
        },
        categoryTimeEvidenceStart: DateTime(2026, 8, 2),
        categoryTimeEvidenceEnd: DateTime(2026, 8, 9),
        labelTimeEntriesByCriterion: {
          'daily-content': [labelEvidence],
        },
        labelTimeEvidenceStart: DateTime(2026, 8, 2),
        labelTimeEvidenceEnd: DateTime(2026, 8, 9),
      );

      final derivation = await withClock(
        fixedClock,
        () => phaseA(signals).deriveWakeFacts(
          agentId: agentId,
          version: specVersion as GoalSpecVersionEntity,
          now: now,
          timeEntryEvidenceStart: DateTime(2026, 8, 2),
        ),
      );

      expect(
        derivation.facts.categoryTimeSessionsByCategory['vibe-coding']?.single,
        session,
      );
      expect(derivation.facts.categoryTimeEvidenceStart, DateTime(2026, 8, 2));
      expect(derivation.facts.categoryTimeEvidenceEnd, DateTime(2026, 8, 9));
      expect(
        derivation.facts.labelTimeEntriesByCriterion['daily-content']?.single,
        labelEvidence,
      );
      expect(derivation.facts.labelTimeEvidenceStart, DateTime(2026, 8, 2));
      expect(derivation.facts.labelTimeEvidenceEnd, DateTime(2026, 8, 9));
      expect(
        derivation
            .facts
            .quantitativeObservationsByType['cumulative_step_count']
            ?.single
            .value,
        10680,
      );
    },
  );

  test(
    "wake facts read the goal's own row, where its check-ins live",
    () async {
      stubSpec();
      final reader = _FakeSignalReader(const GoalSignalWindow());

      await withClock(
        fixedClock,
        () =>
            GoalAgentPhaseA(
              repository: repository,
              syncService: syncService,
              signalReader: reader,
              goalEntryIdFor: (id) => 'goal-row-of-$id',
            ).deriveWakeFacts(
              agentId: agentId,
              version: specVersion as GoalSpecVersionEntity,
              now: now,
            ),
      );

      expect(reader.goalEntryIds, ['goal-row-of-$agentId']);
    },
  );

  GoalProgressEntity progressRow({
    required String periodKey,
    required GoalTrackStatus status,
    required double attainment,
  }) => AgentDomainEntity.goalProgress(
    id: goalProgressId(agentId, periodKey),
    agentId: agentId,
    periodKey: periodKey,
    trackStatus: status,
    attainment: attainment,
    dataCoverage: 1,
    satisfied: status == GoalTrackStatus.onTrack,
    specVersionId: '$agentId:spec-v1',
    createdAt: DateTime.parse('${periodKey}T06:00:00'),
    updatedAt: DateTime.parse('${periodKey}T06:00:00'),
    vectorClock: null,
  ) as GoalProgressEntity;

  test('an active ad past its staleAt is expired by the wake — the '
      "clock's verdict lands on the row, stamped with the deadline", () async {
    stubSpec();
    GoalNudgeEntity nudgeRow(String id, {DateTime? staleAt}) =>
        AgentDomainEntity.goalNudge(
          id: id,
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'h',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-$id',
          createdAt: DateTime(2026, 8, 5),
          updatedAt: DateTime(2026, 8, 5),
          vectorClock: null,
          staleAt: staleAt,
        ) as GoalNudgeEntity;
    final deadline = DateTime(2026, 8, 7, 9);
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer(
      (_) async => [
        nudgeRow('ad-overdue', staleAt: deadline),
        nudgeRow('ad-fresh', staleAt: DateTime(2026, 8, 20)),
        nudgeRow('ad-open-ended'),
      ],
    );

    await run(onTrackSignals());

    final swept = {
      for (final nudge in upserts.whereType<GoalNudgeEntity>()) nudge.id: nudge,
    };
    expect(swept.keys, {'ad-overdue', 'ad-fresh', 'ad-open-ended'});
    final expired = swept['ad-overdue']!;
    expect(
      expired.status,
      NudgeStatus.expired,
      reason:
          "the clock's verdict outranks today's: an overdue banner is "
          'expired even on a day whose part is done',
    );
    expect(
      expired.expiredAt,
      deadline.toUtc(),
      reason:
          'the deadline itself, not this device wall clock — '
          'every sweeping device writes the identical verdict',
    );
    // Eleven thousand steps today: today's part is done, so the banners
    // still inside their lifetime stand down rather than chide on.
    for (final id in ['ad-fresh', 'ad-open-ended']) {
      expect(swept[id]!.status, NudgeStatus.retired);
      expect(swept[id]!.retiredAt, now.toUtc());
    }
  });

  test('an expired banner re-arms Phase B when an unchanged off-track goal '
      'still qualifies for automatic copy', () async {
    stubSpec();
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer((_) async => [staleNudge()]);
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => progressRow(
        periodKey: '2026-08-08',
        status: GoalTrackStatus.offTrack,
        attainment: 0.6,
      ),
    );
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
    ).thenAnswer(
      (_) async => progressRow(
        periodKey: '2026-08-07',
        status: GoalTrackStatus.offTrack,
        attainment: 0.6,
      ),
    );
    final badWeek = GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 6000,
        },
      },
    );

    await run(badWeek);

    expect(
      upserts.whereType<GoalNudgeEntity>().single.status,
      NudgeStatus.expired,
    );
    expect(
      escalations(),
      hasLength(1),
      reason: 'the replacement is armed with the register, not deferred',
    );
    expect(refreshRequests, isEmpty);
  });

  test('an expired banner stays a €0 maintenance event when unchanged '
      'health no longer permits automatic copy', () async {
    stubSpec();
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer((_) async => [staleNudge()]);
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => progressRow(
        periodKey: '2026-08-08',
        status: GoalTrackStatus.onTrack,
        attainment: 1,
      ),
    );

    await run(onTrackSignals());

    expect(
      upserts.whereType<GoalNudgeEntity>().single.status,
      NudgeStatus.expired,
    );
    expect(
      upserts.whereType<ScheduledWakeEntity>().where(
        (wake) => isGoalEscalationWorkspace(wake.workspaceKey),
      ),
      isEmpty,
    );
  });

  group('the daily briefing', () {
    // An unchanged on-track day: nothing transitions, so nothing else would
    // escalate.
    void stubUnchangedDay() {
      stubSpec();
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
      ).thenAnswer(
        (_) async => progressRow(
          periodKey: '2026-08-08',
          status: GoalTrackStatus.onTrack,
          attainment: 1,
        ),
      );
    }

    Future<void> tick(
      Set<String> tokens, {
      AgentIdentityEntity? agent,
    }) => withClock(
      fixedClock,
      () => phaseA(onTrackSignals()).execute(
        agentIdentity: agent ?? identity,
        runKey: 'run-1',
        triggerTokens: tokens,
        threadId: 'thread-1',
      ),
    );

    test("the day's cadence tick arms today's briefing when no report "
        'covers the day', () async {
      stubUnchangedDay();

      await tick(const {goalCadenceWorkspaceKey});

      expect(escalations(), hasLength(1));
      expect(
        escalations().single.workspaceKey,
        goalEscalationWorkspaceKey('2026-08-08'),
      );
    });

    test('a day that already has its report is not briefed twice', () async {
      stubUnchangedDay();
      when(
        () => repository.getLatestReport(agentId, AgentReportScopes.current),
      ).thenAnswer(
        (_) async => AgentDomainEntity.agentReport(
          id: 'report-today',
          agentId: agentId,
          scope: AgentReportScopes.current,
          createdAt: now,
          vectorClock: null,
          content: 'On track.',
          provenance: {
            'periodKey': '2026-08-08',
            'specVersionId': specVersion.id,
            'trackStatus': GoalTrackStatus.onTrack.name,
          },
        ) as AgentReportEntity,
      );

      await tick(const {goalCadenceWorkspaceKey});

      expect(escalations(), isEmpty);
    });

    test("a signal wake never asks for the briefing — only the day's "
        'first look does', () async {
      stubUnchangedDay();

      await tick(const {'cumulative_step_count'});

      expect(escalations(), isEmpty);
    });

    test('with automatic updates off, no briefing is written', () async {
      stubUnchangedDay();

      await tick(
        const {goalCadenceWorkspaceKey},
        agent: identity.copyWith(
          config: identity.config.copyWith(automaticUpdatesEnabled: false),
        ),
      );

      expect(escalations(), isEmpty);
    });

    test('the re-armed cadence record names itself as the tick', () async {
      stubUnchangedDay();

      await tick(const {goalCadenceWorkspaceKey});

      final cadence = upserts.whereType<ScheduledWakeEntity>().singleWhere(
        (wake) => wake.workspaceKey == goalCadenceWorkspaceKey,
      );
      expect(cadence.triggerTokens, [goalCadenceWorkspaceKey]);
      expect(goalCadenceTickRequested(cadence.triggerTokens.toSet()), isTrue);
    });
  });

  GoalNudgeEntity stampedNudge({
    required String factsDigest,
    required DateTime activatedAt,
  }) => AgentDomainEntity.goalNudge(
    id: 'ad-stamped',
    agentId: agentId,
    status: NudgeStatus.active,
    brief: const NudgeBrief(
      headline: 'Your blood pressure is 129/94',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    ),
    briefDigest: 'stamped',
    createdAt: activatedAt,
    updatedAt: activatedAt,
    vectorClock: null,
    activatedAt: activatedAt,
    staleAt: DateTime(2026, 8, 20),
    provenance: {
      'specVersionId': '$agentId:spec-v1',
      'factsDigest': factsDigest,
    },
  ) as GoalNudgeEntity;

  GoalSignalWindow badWeek() => GoalSignalWindow(
    quantitativeDailySums: {
      'cumulative_step_count': {
        for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 6000,
      },
    },
  );

  void stubOffTrackRegisters() {
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => progressRow(
        periodKey: '2026-08-08',
        status: GoalTrackStatus.offTrack,
        attainment: 0.6,
      ),
    );
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
    ).thenAnswer(
      (_) async => progressRow(
        periodKey: '2026-08-07',
        status: GoalTrackStatus.offTrack,
        attainment: 0.6,
      ),
    );
  }

  test('an active banner from an earlier day whose stamped facts digest no '
      'longer matches the derivation is expired as data-stale and its '
      'replacement escalation armed', () async {
    stubSpec();
    stubOffTrackRegisters();
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer(
      (_) async => [
        stampedNudge(
          factsDigest: 'evidence-before-the-new-reading',
          activatedAt: DateTime(2026, 8, 7, 10),
        ),
      ],
    );

    await run(badWeek());

    final expired = upserts.whereType<GoalNudgeEntity>().single;
    expect(expired.status, NudgeStatus.expired);
    expect(
      expired.expiredAt,
      now.toUtc(),
      reason: 'data-stale expiry records the sweep that observed the change',
    );
    expect(
      escalations(),
      hasLength(1),
      reason: 'the re-mint from changed evidence is armed with the register',
    );
    expect(refreshRequests, isEmpty);
  });

  test('a banner minted today is exempt from digest expiry — one automatic '
      'banner per day', () async {
    stubSpec();
    stubOffTrackRegisters();
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer(
      (_) async => [
        stampedNudge(
          factsDigest: 'evidence-before-the-new-reading',
          activatedAt: DateTime(2026, 8, 8, 9),
        ),
      ],
    );

    await run(badWeek());

    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
    expect(
      upserts.whereType<ScheduledWakeEntity>().where(
        (wake) => isGoalEscalationWorkspace(wake.workspaceKey),
      ),
      isEmpty,
    );
  });

  test('a digest mismatch is ignored when the goal no longer qualifies for '
      'automatic copy — no silent banner strip', () async {
    stubSpec();
    // At risk on one prior point is no worsening trend, so no automatic
    // copy — and today's 8,500 steps leave today's part undone, so nothing
    // retires the banner either.
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
    ).thenAnswer(
      (_) async => progressRow(
        periodKey: '2026-08-07',
        status: GoalTrackStatus.onTrack,
        attainment: 1,
      ),
    );
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer(
      (_) async => [
        stampedNudge(
          factsDigest: 'evidence-before-the-new-reading',
          activatedAt: DateTime(2026, 8, 7, 10),
        ),
      ],
    );

    await run(
      GoalSignalWindow(
        quantitativeDailySums: {
          'cumulative_step_count': {
            for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 8500,
          },
        },
      ),
    );

    expect(
      upserts.whereType<GoalProgressEntity>().single.trackStatus,
      GoalTrackStatus.atRisk,
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
  });

  Future<WakeResult> runWithStaleCallback(
    GoalSignalWindow signals,
    List<String> staleCalls,
  ) => withClock(
    fixedClock,
    () =>
        GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeSignalReader(signals),
          onReportStale: (id) async => staleCalls.add(id),
        ).execute(
          agentIdentity: identity,
          runKey: 'run-1',
          triggerTokens: const {'cumulative_step_count'},
          threadId: 'thread-1',
        ),
  );

  test("new evidence after today's earlier tick advances the report-stale "
      'watermark', () async {
    stubSpec();
    stubOffTrackRegisters();
    final staleCalls = <String>[];

    // The persisted register carries no criterion results, the fresh
    // derivation does — the report describes outdated evidence.
    await runWithStaleCallback(badWeek(), staleCalls);

    expect(staleCalls, [agentId]);
  });

  test('a first tick that needs a report marks it stale before the deferred '
      'refresh', () async {
    stubSpec();
    final staleCalls = <String>[];

    await runWithStaleCallback(badWeek(), staleCalls);

    expect(staleCalls, [agentId]);
  });

  group('a goal in its first week', () {
    Future<GoalTrackStatus> statusOf({
      required DateTime createdAt,
      DateTime? startDate,
    }) async {
      stubSpec();
      when(() => repository.getEntity(agentId)).thenAnswer(
        (_) async => identity.copyWith(createdAt: createdAt),
      );
      final derivation = await withClock(
        fixedClock,
        () => phaseA(badWeek()).deriveWakeFacts(
          agentId: agentId,
          version: (specVersion as GoalSpecVersionEntity).copyWith(
            startDate: startDate,
          ),
          now: now,
        ),
      );
      return derivation.facts.trackStatus;
    }

    test('is not judged on the days before it, and is from the eighth day '
        'on', () async {
      expect(
        await statusOf(createdAt: DateTime(2026, 8, 2, 20)),
        GoalTrackStatus.insufficientData,
      );
      expect(
        await statusOf(createdAt: DateTime(2026, 8, 1, 20)),
        isNot(GoalTrackStatus.insufficientData),
      );
    });

    test('counts from its start day when that is later', () async {
      expect(
        await statusOf(
          createdAt: DateTime(2026),
          startDate: DateTime(2026, 8, 6),
        ),
        GoalTrackStatus.insufficientData,
      );
    });
  });

  test('an identical recomputation leaves the report fresh', () async {
    stubSpec();
    final derivation = await withClock(
      fixedClock,
      () => phaseA(badWeek()).deriveWakeFacts(
        agentId: agentId,
        version: specVersion as GoalSpecVersionEntity,
        now: now,
        includeTimeEntryEvidence: false,
      ),
    );
    final matchingRow = AgentDomainEntity.goalProgress(
      id: goalProgressId(agentId, '2026-08-08'),
      agentId: agentId,
      periodKey: '2026-08-08',
      trackStatus: derivation.facts.trackStatus,
      attainment: derivation.facts.evaluation.attainment,
      dataCoverage: derivation.facts.evaluation.dataCoverage,
      satisfied: derivation.facts.evaluation.satisfied,
      specVersionId: '$agentId:spec-v1',
      createdAt: DateTime(2026, 8, 8, 6),
      updatedAt: DateTime(2026, 8, 8, 6),
      vectorClock: null,
      criterionResults: [
        for (final result in derivation.facts.evaluation.results.values)
          GoalCriterionProgress(
            criterionId: result.criterionId,
            actual: result.actual,
            target: result.target,
            ratio: result.ratio,
            satisfied: result.satisfied,
            sampleCount: result.sampleCount,
            paceFeasible: result.paceFeasible,
          ),
      ],
    ) as GoalProgressEntity;
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer((_) async => matchingRow);
    final staleCalls = <String>[];

    await runWithStaleCallback(badWeek(), staleCalls);

    expect(staleCalls, isEmpty);
  });

  group("a write to the goal's own row", () {
    const goalRow = 'goal-row';
    final journalVersion = (specVersion as GoalSpecVersionEntity).copyWith(
      criteria: const GoalCriterion.checkInTime(
        criterionId: 'journal',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.sum,
        targetMinutes: 70,
      ),
    );
    final journalSignals = GoalSignalWindow(
      checkInDailyMinutes: {
        for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 12,
      },
    );

    /// Runs one tick over a register that already states exactly what this
    /// tick derives — nothing numeric changed, as when a transcript lands
    /// after the recording's minutes were counted.
    Future<({List<String> refreshes, List<String> stale})> tick({
      required GoalSpecVersionEntity version,
      required Set<String> triggerTokens,
    }) async {
      when(
        () => repository.getEntity(goalSpecHeadId(agentId)),
      ).thenAnswer((_) async => specHead);
      when(
        () => repository.getEntity('$agentId:spec-v1'),
      ).thenAnswer((_) async => version);
      final tier = GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeSignalReader(journalSignals),
        goalEntryIdFor: (_) => goalRow,
        onReportRefreshNeeded: (id) async => refreshRequests.add(id),
        onReportStale: (id) async => events.add('stale:$id'),
      );
      final derivation = await withClock(
        fixedClock,
        () => tier.deriveWakeFacts(
          agentId: agentId,
          version: version,
          now: now,
          includeTimeEntryEvidence: false,
        ),
      );
      final facts = derivation.facts;
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-08'),
          agentId: agentId,
          periodKey: '2026-08-08',
          trackStatus: facts.trackStatus,
          attainment: facts.evaluation.attainment,
          dataCoverage: facts.evaluation.dataCoverage,
          satisfied: facts.evaluation.satisfied,
          specVersionId: '$agentId:spec-v1',
          createdAt: DateTime(2026, 8, 8, 6),
          updatedAt: DateTime(2026, 8, 8, 6),
          vectorClock: null,
          criterionResults: [
            for (final result in facts.evaluation.results.values)
              GoalCriterionProgress(
                criterionId: result.criterionId,
                actual: result.actual,
                target: result.target,
                ratio: result.ratio,
                satisfied: result.satisfied,
                sampleCount: result.sampleCount,
                paceFeasible: result.paceFeasible,
              ),
          ],
        ),
      );
      await withClock(
        fixedClock,
        () => tier.execute(
          agentIdentity: identity,
          runKey: 'run-1',
          triggerTokens: triggerTokens,
          threadId: 'thread-1',
        ),
      );
      return (
        refreshes: [...refreshRequests],
        stale: [
          for (final event in events)
            if (event.startsWith('stale:')) event,
        ],
      );
    }

    test('on a goal measured by its check-ins refreshes the report even when '
        'no number moved — the words are the substance', () async {
      final result = await tick(
        version: journalVersion,
        triggerTokens: const {goalRow},
      );

      expect(result.refreshes, [agentId]);
      expect(result.stale, ['stale:$agentId']);
    });

    test('is the €0 no-op it always was without the row in the trigger, or '
        'on a goal not measured by check-ins', () async {
      for (final (version, tokens) in [
        (journalVersion, const {'other'}),
        (specVersion, const {goalRow}),
      ]) {
        final result = await tick(version: version, triggerTokens: tokens);
        expect(result.refreshes, isEmpty);
        expect(result.stale, isEmpty);
      }
    });

    test('follows what the user said the check-ins are, not only the '
        'criteria (ADR 0151)', () async {
      // A journal tracked by a habit tick: the words are still the point.
      final habitJournal = await tick(
        version: specVersion.copyWith(
          checkInsAreSubstance: true,
        ),
        triggerTokens: const {goalRow},
      );
      expect(habitJournal.refreshes, [agentId]);

      refreshRequests.clear();
      events.clear();
      // Minutes counted, words not the goal: the row is a number again.
      final countedOnly = await tick(
        version: journalVersion.copyWith(checkInsAreSubstance: false),
        triggerTokens: const {goalRow},
      );
      expect(countedOnly.refreshes, isEmpty);
      expect(countedOnly.stale, isEmpty);
    });

    test('on a goal that counts a habit refreshes the report at once too: '
        '"I walked yesterday" is a day to offer to mark done, and the '
        'offer is no use a day later (ADR 0201)', () async {
      const walk = GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'habit-walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 5,
      );
      final habitVersion = specVersion.copyWith(criteria: walk);

      final told = await tick(
        version: habitVersion,
        triggerTokens: const {goalRow},
      );
      expect(told.refreshes, [agentId]);
      expect(told.stale, ['stale:$agentId']);

      refreshRequests.clear();
      events.clear();
      // Anything else that wakes the tick is still the no-op it was.
      final other = await tick(
        version: habitVersion,
        triggerTokens: const {'other'},
      );
      expect(other.refreshes, isEmpty);
      expect(other.stale, isEmpty);
    });
  });

  test('a goal holding a criterion this build cannot read is never judged '
      'here: no register, no escalation, no refresh (ADR 0145)', () async {
    when(
      () => repository.getEntity(goalSpecHeadId(agentId)),
    ).thenAnswer((_) async => specHead);
    when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
      (_) async => (specVersion as GoalSpecVersionEntity).copyWith(
        criteria: const GoalCriterion.allOf(
          criterionId: 'root',
          criteria: [
            GoalCriterion.unsupported(criterionId: 'from-a-newer-build'),
          ],
        ),
      ),
    );

    final result = await run(badWeek());

    expect(result.success, isTrue);
    expect(upserts.whereType<GoalProgressEntity>(), isEmpty);
    expect(escalations(), isEmpty);
    expect(refreshRequests, isEmpty);
  });

  test('a revision landing mid-wake fences the register AND the '
      'escalation — no v1 row overwrites the day under v2', () async {
    stubSpec();
    // First head read (wake start) serves v1; the in-transaction
    // re-read sees the revision's v2.
    var headReads = 0;
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer((
      _,
    ) async {
      headReads++;
      return AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: headReads == 1 ? '$agentId:spec-v1' : '$agentId:spec-v2',
        updatedAt: DateTime(2026),
        vectorClock: null,
      );
    });

    final result = await run(onTrackSignals());
    expect(result.success, isTrue);
    expect(
      upserts.whereType<GoalProgressEntity>(),
      isEmpty,
      reason: 'the fenced transaction must write neither register…',
    );
    expect(
      upserts.whereType<ScheduledWakeEntity>().where(
        (w) => w.workspaceKey?.startsWith('goal-escalation') ?? false,
      ),
      isEmpty,
      reason: '…nor escalation (the spec-agnostic cadence re-arm may stay)',
    );
  });

  test('a late-synced banner from a superseded spec is swept to '
      'superseded on the next wake — but only when its origin version is '
      'PRESENT and terminal', () async {
    stubSpec();
    when(() => repository.getEntity('$agentId:spec-v0')).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v0',
        agentId: agentId,
        version: 0,
        status: GoalSpecVersionStatus.superseded,
        authoredBy: 'user',
        title: 'Old',
        statement: 'x',
        criteria: const GoalCriterion.metric(
          criterionId: 'steps',
          dataType: 'cumulative_step_count',
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 9000,
        ),
        createdAt: DateTime(2026, 7),
        vectorClock: null,
      ),
    );
    when(
      () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.goalNudge(
          id: 'ad-foreign-spec',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'h',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          createdAt: DateTime(2026, 8, 5),
          updatedAt: DateTime(2026, 8, 5),
          vectorClock: null,
          provenance: const {'specVersionId': '$agentId:spec-v0'},
        ) as GoalNudgeEntity,
      ],
    );

    await run(onTrackSignals());

    final swept = upserts.whereType<GoalNudgeEntity>().single;
    expect(swept.id, 'ad-foreign-spec');
    expect(swept.status, NudgeStatus.superseded);

    // Partial sync: a NEW spec's banner arriving before that spec's head
    // (origin version unresolvable) is left alone, not destroyed.
    upserts.clear();
    when(
      () => repository.getEntity('$agentId:spec-v0'),
    ).thenAnswer((_) async => null);
    await run(onTrackSignals());
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
  });

  test('a second run of the same goal waits for the first to commit before '
      'it reads the journal; another goal does not wait', () async {
    // GoalRegister.tla, Lock = "none": a run that read the journal before a
    // check-off committed after a later run that saw it, and its stale row
    // dominated on every device. Runs of one goal now take turns.
    stubSpec();
    final reads = <String>[];
    final reader = _GatedSignalReader(onTrackSignals(), reads);
    // Never leave the goal's turn held for the tests after this one.
    addTearDown(reader.release);
    final gated = GoalAgentPhaseA(
      repository: repository,
      syncService: syncService,
      signalReader: reader,
    );
    Future<WakeResult> start(AgentIdentityEntity agent) => withClock(
      fixedClock,
      () => gated.execute(
        agentIdentity: agent,
        runKey: 'run',
        triggerTokens: const {'cumulative_step_count'},
        threadId: 'thread',
      ),
    );

    final first = start(identity);
    await pumpEventQueue();
    expect(reads, ['read'], reason: 'the first run is held in its read');

    final second = start(identity);
    await pumpEventQueue();
    expect(reads, ['read'], reason: 'the same goal waits its turn');

    // Another goal (here one without a spec yet) runs to completion while
    // the first goal's run is still held.
    var otherDone = false;
    unawaited(
      start(
        identity.copyWith(agentId: 'goal-agent-2'),
      ).then((_) => otherDone = true),
    );
    await pumpEventQueue();
    expect(otherDone, isTrue, reason: 'another goal does not wait');

    reader.release();
    await first;
    await second;
    expect(reads, ['read', 'read']);
    final registerWrites = upserts.whereType<GoalProgressEntity>().length;
    expect(registerWrites, greaterThanOrEqualTo(2));
  });

  test('a run that would reproduce the persisted rows writes nothing '
      'synced; a changed signal still writes', () async {
    // GoalRegister.tla, OnSynced = "recompute": peers recompute on a synced
    // agent change, so a no-op run must not answer with a write of its own.
    stubSpec();
    await run(onTrackSignals());
    final register = upserts.whereType<GoalProgressEntity>().single;
    final cadence = upserts.whereType<ScheduledWakeEntity>().singleWhere(
      (wake) => wake.workspaceKey == goalCadenceWorkspaceKey,
    );
    when(
      () => repository.getEntity(register.id),
    ).thenAnswer((_) async => register);
    when(
      () => repository.getEntity(cadence.id),
    ).thenAnswer((_) async => cadence);
    upserts.clear();

    await run(onTrackSignals());
    expect(upserts, isEmpty);

    final fewerSteps = GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 10500,
        },
      },
    );
    await run(fewerSteps);
    final rewritten = upserts.whereType<GoalProgressEntity>().single;
    expect(rewritten.vectorClock, register.vectorClock);
    expect(rewritten.criterionResults.single.actual, 10500);
    expect(upserts.whereType<ScheduledWakeEntity>(), isEmpty);
  });

  test('a register that moved under the run is derived again, and the write '
      'builds on the row it read', () async {
    // GoalRegister.tla, Validate = "rederive": the write carries the clock
    // of the row it re-reads, so a derivation that read the journal before
    // a peer's row synced in would otherwise replace that row with an older
    // picture and dominate it on every device.
    stubSpec();
    final peerRow = progressRow(
      periodKey: '2026-08-08',
      status: GoalTrackStatus.atRisk,
      attainment: 0.85,
    ).copyWith(vectorClock: const VectorClock({'peer': 3}));
    var rowReads = 0;
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer((_) async => rowReads++ == 0 ? null : peerRow);
    final reads = <String>[];
    final reader = _GatedSignalReader(onTrackSignals(), reads)..release();

    await withClock(
      fixedClock,
      () =>
          GoalAgentPhaseA(
            repository: repository,
            syncService: syncService,
            signalReader: reader,
          ).execute(
            agentIdentity: identity,
            runKey: 'run-1',
            triggerTokens: const {'cumulative_step_count'},
            threadId: 'thread-1',
          ),
    );

    expect(reads, hasLength(2), reason: 'the stale derivation was redone');
    final written = upserts.whereType<GoalProgressEntity>().single;
    expect(written.vectorClock, peerRow.vectorClock);
    expect(written.trackStatus, GoalTrackStatus.onTrack);
  });

  test('a goal without a spec head is a clean no-op', () async {
    final result = await run(onTrackSignals());
    expect(result.success, isTrue);
    expect(upserts, isEmpty);
  });

  test('a dangling head is a failed wake, not a silent one', () async {
    when(
      () => repository.getEntity(goalSpecHeadId(agentId)),
    ).thenAnswer((_) async => specHead);
    final result = await run(onTrackSignals());
    expect(result.success, isFalse);
    expect(result.error, contains('spec-v1'));
  });

  test(
    'a tick evaluates, re-arms the cadence, and writes the register',
    () async {
      stubSpec();
      final result = await run(onTrackSignals());
      expect(result.success, isTrue);

      final cadence = upserts.whereType<ScheduledWakeEntity>().singleWhere(
        (w) => w.workspaceKey == goalCadenceWorkspaceKey,
      );
      // 14:30 is past today's 06:00 tick → tomorrow 06:00.
      expect(cadence.scheduledAt, DateTime(2026, 8, 9, goalCadenceHour));
      expect(cadence.status, ScheduledWakeStatus.pending);

      final register = upserts.whereType<GoalProgressEntity>().single;
      expect(register.id, goalProgressId(agentId, '2026-08-08'));
      expect(register.periodKey, '2026-08-08');
      expect(register.trackStatus, GoalTrackStatus.onTrack);
      expect(register.attainment, 1.0);
      expect(register.satisfied, isTrue);
      expect(register.specVersionId, '$agentId:spec-v1');
      expect(register.criterionResults.single.criterionId, 'steps');
    },
  );

  test(
    'the first-ever evaluation arms its escalation with the register — no '
    'device-local countdown a dying device could take along',
    () async {
      // GoalRegister.tla, ArmAt = "commit".
      stubSpec();
      await run(onTrackSignals());
      expect(refreshRequests, isEmpty);
      final wake = escalations().single;
      expect(wake.triggerTokens, contains(goalReportRefreshTriggerToken));
      expect(
        upserts.indexOf(wake),
        greaterThan(upserts.indexWhere((e) => e is GoalProgressEntity)),
        reason: 'armed in the same write sequence as the register',
      );
    },
  );

  test(
    'with automatic updates off, a transition arms nothing and leaves the '
    'refresh to the countdown, which honours the setting',
    () async {
      stubSpec();
      await withClock(
        fixedClock,
        () => phaseA(onTrackSignals()).execute(
          agentIdentity: identity.copyWith(
            config: const AgentConfig(automaticUpdatesEnabled: false),
          ),
          runKey: 'run-1',
          triggerTokens: const {'cumulative_step_count'},
          threadId: 'thread-1',
        ),
      );
      expect(escalations(), isEmpty);
      expect(refreshRequests, [agentId]);
    },
  );

  group('a report for today that states another status', () {
    // GoalRegister.tla, Escalate = "contradicted": a lagging device's Phase B
    // can report a status the day no longer has, and the device that sees
    // the day as it is compares against the synced register, which already
    // carries that status — no transition, and the stale report stands.
    AgentReportEntity report({
      required String periodKey,
      required GoalTrackStatus status,
      String specVersionId = '$agentId:spec-v1',
    }) => AgentDomainEntity.agentReport(
      id: 'report-1',
      agentId: agentId,
      scope: AgentReportScopes.current,
      createdAt: DateTime(2026, 8, 8, 9),
      vectorClock: null,
      provenance: {
        'trackStatus': status.name,
        'periodKey': periodKey,
        'specVersionId': specVersionId,
      },
    ) as AgentReportEntity;

    void stubToday(GoalTrackStatus status) {
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
      ).thenAnswer(
        (_) async => progressRow(
          periodKey: '2026-08-08',
          status: status,
          attainment: 1.1,
        ),
      );
    }

    test('is escalated even though the register shows no transition', () async {
      stubSpec();
      stubToday(GoalTrackStatus.onTrack);
      when(
        () => repository.getLatestReport(agentId, AgentReportScopes.current),
      ).thenAnswer(
        (_) async =>
            report(periodKey: '2026-08-08', status: GoalTrackStatus.atRisk),
      );
      await run(onTrackSignals());
      expect(escalations(), hasLength(1));
    });

    test('published between the derivation and its commit, it is seen: the '
        'run derives again and escalates', () async {
      // Review of #4479: the commit validated only the register row, so a
      // run that read no report committed without the escalation a report
      // landing meanwhile demands — and a synced report triggers nothing.
      stubSpec();
      stubToday(GoalTrackStatus.onTrack);
      var reportReads = 0;
      when(
        () => repository.getLatestReport(agentId, AgentReportScopes.current),
      ).thenAnswer(
        (_) async => reportReads++ == 0
            ? null
            : report(periodKey: '2026-08-08', status: GoalTrackStatus.atRisk),
      );
      final reads = <String>[];
      final reader = _GatedSignalReader(onTrackSignals(), reads)..release();

      await withClock(
        fixedClock,
        () =>
            GoalAgentPhaseA(
              repository: repository,
              syncService: syncService,
              signalReader: reader,
            ).execute(
              agentIdentity: identity,
              runKey: 'run-1',
              triggerTokens: const {'cumulative_step_count'},
              threadId: 'thread-1',
            ),
      );

      expect(reads, hasLength(2), reason: 'the stale derivation was redone');
      expect(escalations(), hasLength(1));
    });

    test('is not escalated when it agrees, is from another day, or judged '
        'another spec', () async {
      stubSpec();
      stubToday(GoalTrackStatus.onTrack);
      for (final standing in [
        report(periodKey: '2026-08-08', status: GoalTrackStatus.onTrack),
        report(periodKey: '2026-08-07', status: GoalTrackStatus.atRisk),
        report(
          periodKey: '2026-08-08',
          status: GoalTrackStatus.atRisk,
          specVersionId: '$agentId:spec-v0',
        ),
      ]) {
        when(
          () => repository.getLatestReport(agentId, AgentReportScopes.current),
        ).thenAnswer((_) async => standing);
        await run(onTrackSignals());
        expect(escalations(), isEmpty, reason: '${standing.provenance}');
      }
    });
  });

  test('an unchanged status is the €0 no-op: no escalation armed', () async {
    stubSpec();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-07'),
        agentId: agentId,
        periodKey: '2026-08-07',
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1,
        dataCoverage: 1,
        satisfied: true,
        specVersionId: '$agentId:spec-v1',
        createdAt: DateTime(2026, 8, 7),
        updatedAt: DateTime(2026, 8, 7),
        vectorClock: null,
      ),
    );
    await run(onTrackSignals());
    expect(
      upserts.whereType<ScheduledWakeEntity>().where(
        (w) => isGoalEscalationWorkspace(w.workspaceKey),
      ),
      isEmpty,
    );
    expect(refreshRequests, isEmpty);
  });

  // The OS alert is a projection of the register this tick writes: a slip
  // arms it once per slip, anything else clears it, and nothing happens on a
  // tick whose status did not change. Eligibility is the banner's predicate.
  group("today's part done", () {
    // The audio goal: three minutes of spoken check-ins a day, averaged over
    // a rolling week.
    final checkInVersion = (specVersion as GoalSpecVersionEntity).copyWith(
      criteria: const GoalCriterion.checkInTime(
        criterionId: 'check-ins',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        targetMinutes: 3,
      ),
    );

    /// Today's recordings and nothing before them: the zero-filled week
    /// stays far behind whatever today holds.
    GoalSignalWindow recordedToday(num minutes) => GoalSignalWindow(
      checkInDailyMinutes: {DateTime.utc(2026, 8, 8): minutes},
    );

    GoalNudgeEntity banner(
      String id, {
      DateTime? staleAt,
      Map<String, String> provenance = const {},
    }) => AgentDomainEntity.goalNudge(
      id: id,
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Two minutes before the day ends?',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-$id',
      createdAt: DateTime(2026, 8, 8, 7),
      updatedAt: DateTime(2026, 8, 8, 7),
      vectorClock: null,
      activatedAt: DateTime(2026, 8, 8, 7),
      staleAt: staleAt ?? DateTime(2026, 8, 11, 7),
      provenance: {'specVersionId': '$agentId:spec-v1', ...provenance},
    ) as GoalNudgeEntity;

    void stubGoal({required List<GoalNudgeEntity> banners}) {
      when(
        () => repository.getEntity(goalSpecHeadId(agentId)),
      ).thenAnswer((_) async => specHead);
      when(
        () => repository.getEntity('$agentId:spec-v1'),
      ).thenAnswer((_) async => checkInVersion);
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
      ).thenAnswer(
        (_) async => progressRow(
          periodKey: '2026-08-07',
          status: GoalTrackStatus.offTrack,
          attainment: 0.1,
        ),
      );
      when(
        () => repository.getEntitiesByAgentId(agentId, type: 'goalNudge'),
      ).thenAnswer((_) async => banners);
    }

    test('two recordings that meet the day retire the status banner while '
        'the week is still behind', () async {
      stubGoal(
        banners: [
          banner('ad-today'),
          banner(
            'ad-question',
            provenance: {goalNudgeTriggerKey: goalNudgeQuestionTrigger},
          ),
        ],
      );

      // 1.5 + 2 minutes recorded today.
      await run(recordedToday(3.5));

      expect(
        upserts.whereType<GoalProgressEntity>().single.trackStatus,
        GoalTrackStatus.offTrack,
        reason: "the goal's status stays window-driven",
      );
      final retired = upserts.whereType<GoalNudgeEntity>().single;
      expect(retired.id, 'ad-today');
      expect(retired.status, NudgeStatus.retired);
      expect(retired.retiredAt, now.toUtc());
      expect(
        retired.provenance['retireReason'],
        goalTodayPortionMetRetireReason,
      );
      expect(
        retired.provenance['specVersionId'],
        '$agentId:spec-v1',
        reason: 'the rest of the provenance is kept',
      );
      // A question asks something else; it waits for its answer (ADR 0146).
      // A retirement asks for no replacement, so Phase B is not woken.
      expect(escalations(), isEmpty);
      // The OS alert stands down with the banner, after the commit.
      expect(alerts.cleared, [agentId]);
      expect(alerts.armed, isEmpty);
      expect(
        events.indexOf('clear'),
        greaterThan(events.lastIndexOf('tx:commit')),
      );
    });

    test('a day not yet done leaves the banner and the alert up', () async {
      stubGoal(banners: [banner('ad-today')]);

      await run(recordedToday(2));

      expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
      expect(alerts.cleared, isEmpty);
    });

    test('the banner stays down for the day: its expiry on a done day asks '
        'for no replacement', () async {
      // Off track yesterday and today, banner past its deadline: without
      // today's part this re-arms Phase B for fresh copy (see "an expired
      // banner re-arms Phase B" above).
      stubGoal(
        banners: [banner('ad-overdue', staleAt: DateTime(2026, 8, 8, 9))],
      );

      await run(recordedToday(3.5));

      expect(
        upserts.whereType<GoalNudgeEntity>().single.status,
        NudgeStatus.expired,
      );
      expect(escalations(), isEmpty);
    });

    test('no tier may raise a banner over a done day, and the next day opens '
        'a fresh part', () async {
      stubGoal(banners: const []);
      final tier = phaseA(recordedToday(3.5));

      final today = await withClock(
        fixedClock,
        () => tier.deriveWakeFacts(
          agentId: agentId,
          version: checkInVersion,
          now: now,
        ),
      );
      expect(today.facts.trackStatus, GoalTrackStatus.offTrack);
      expect(today.facts.todayPortionMet, isTrue);
      expect(automaticGoalAdEligible(today.facts, today.priors), isFalse);

      final tomorrow = now.add(const Duration(days: 1));
      final nextDay = await withClock(
        Clock.fixed(tomorrow),
        () => tier.deriveWakeFacts(
          agentId: agentId,
          version: checkInVersion,
          now: tomorrow,
        ),
      );
      expect(nextDay.facts.todayPortionMet, isFalse);
      expect(automaticGoalAdEligible(nextDay.facts, nextDay.priors), isTrue);
    });

    // One goal's day done is a wake for the goals that follow it.
    Future<({List<String> done, List<(String, String)> followed})> runHooks(
      GoalSignalWindow signals, {
      Set<String> triggerTokens = const {'check-in'},
    }) async {
      final done = <String>[];
      final followed = <(String, String)>[];
      await withClock(
        fixedClock,
        () =>
            GoalAgentPhaseA(
              repository: repository,
              syncService: syncService,
              signalReader: _FakeSignalReader(signals),
              onTodayPortionMet: (id) async => done.add(id),
              onFollowedGoalDone: (id, followedId) async =>
                  followed.add((id, followedId)),
            ).execute(
              agentIdentity: identity,
              runKey: 'run-1',
              triggerTokens: triggerTokens,
              threadId: 'thread-1',
            ),
      );
      return (done: done, followed: followed);
    }

    test('a done day is announced to the goals that follow, an open day is '
        'not', () async {
      stubGoal(banners: const []);

      expect((await runHooks(recordedToday(3.5))).done, [agentId]);
      expect((await runHooks(recordedToday(2))).done, isEmpty);
    });

    test('a tick woken by a followed goal announces nothing, so goals in a '
        'circle of follows do not wake each other without end', () async {
      stubGoal(banners: const []);

      final hooks = await runHooks(
        recordedToday(3.5),
        triggerTokens: {goalFollowedDoneTriggerToken('journal-goal')},
      );

      expect(hooks.done, isEmpty);
    });

    test('a goal woken by a followed goal reacts only while its own day is '
        'open, and only to that wake', () async {
      stubGoal(banners: const []);
      final woken = {goalFollowedDoneTriggerToken('journal-goal')};

      expect(
        (await runHooks(recordedToday(2), triggerTokens: woken)).followed,
        [(agentId, 'journal-goal')],
      );
      // Its own day already done: nothing left to offer.
      expect(
        (await runHooks(recordedToday(3.5), triggerTokens: woken)).followed,
        isEmpty,
      );
      // Any other wake is not a followed goal's.
      expect((await runHooks(recordedToday(2))).followed, isEmpty);
    });
  });

  group('the OS alert projection', () {
    GoalSignalWindow badWeek() => GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 6000,
        },
      },
    );

    void stubYesterday(GoalTrackStatus status, double attainment) {
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
      ).thenAnswer(
        (_) async => progressRow(
          periodKey: '2026-08-07',
          status: status,
          attainment: attainment,
        ),
      );
    }

    test(
      'a first-ever slipping evaluation arms the alert after the transaction '
      'commits',
      () async {
        stubSpec();

        await run(badWeek());

        // No priors: at risk qualifies on its first evaluation, the banner's
        // own rule, so the alert channel agrees with the dock.
        final armed = alerts.armed.single;
        expect(armed.agentId, agentId);
        expect(armed.goalTitle, 'Daily steps');
        expect(armed.derivation.periodKey, '2026-08-08');
        expect(armed.derivation.facts.trackStatus, GoalTrackStatus.atRisk);
        expect(alerts.cleared, isEmpty);
        // After the register's transaction, never inside it: the alert row
        // lives in another store behind its own vector-clock scope.
        expect(events, contains('tx:commit'));
        expect(
          events.indexOf('arm'),
          greaterThan(events.lastIndexOf('tx:commit')),
        );
      },
    );

    test(
      'a transition into off track arms the alert, keyed by the day',
      () async {
        stubSpec();
        stubYesterday(GoalTrackStatus.atRisk, 0.62);

        await run(badWeek());

        final armed = alerts.armed.single;
        expect(armed.derivation.facts.trackStatus, GoalTrackStatus.offTrack);
        expect(armed.derivation.periodKey, '2026-08-08');
        expect(alerts.cleared, isEmpty);
      },
    );

    test('a goal that stays behind is not alerted again', () async {
      stubSpec();
      stubYesterday(GoalTrackStatus.offTrack, 0.6);

      await run(badWeek());

      // Off track yesterday, off track today: no transition, no new episode
      // — the anti-nag ceiling is one alert per slip.
      expect(alerts.armed, isEmpty);
      expect(alerts.cleared, isEmpty);
    });

    test('a goal back on track clears its alert', () async {
      stubSpec();
      stubYesterday(GoalTrackStatus.offTrack, 0.6);

      await run(onTrackSignals());

      expect(alerts.cleared, [agentId]);
      expect(alerts.armed, isEmpty);
      expect(
        events.indexOf('clear'),
        greaterThan(events.lastIndexOf('tx:commit')),
      );
    });

    test('at risk without a worsening trend is not a slip', () async {
      stubSpec();
      stubYesterday(GoalTrackStatus.onTrack, 1);
      final softWeek = GoalSignalWindow(
        quantitativeDailySums: {
          'cumulative_step_count': {
            for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 8500,
          },
        },
      );

      await run(softWeek);

      // 0.85 is at risk, but one prior point is no trend, so the banner
      // would not run either — and a transition that is not a slip clears.
      expect(
        upserts.whereType<GoalProgressEntity>().single.trackStatus,
        GoalTrackStatus.atRisk,
      );
      expect(alerts.armed, isEmpty);
      expect(alerts.cleared, [agentId]);
    });

    test('a fenced write projects nothing', () async {
      stubSpec();
      var headReads = 0;
      when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer((
        _,
      ) async {
        headReads++;
        return AgentDomainEntity.goalSpecHead(
          id: goalSpecHeadId(agentId),
          agentId: agentId,
          versionId: headReads == 1 ? '$agentId:spec-v1' : '$agentId:spec-v2',
          updatedAt: DateTime(2026),
          vectorClock: null,
        );
      });

      await run(badWeek());

      // The revision's own tick will judge again; projecting a verdict the
      // register never recorded would alert about a spec that is gone.
      expect(alerts.armed, isEmpty);
      expect(alerts.cleared, isEmpty);
    });

    test('a tier without a sink runs unchanged', () async {
      stubSpec();
      final unwired = GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeSignalReader(badWeek()),
      );

      final result = await withClock(
        fixedClock,
        () => unwired.execute(
          agentIdentity: identity,
          runKey: 'run-1',
          triggerTokens: const {'cumulative_step_count'},
          threadId: 'thread-1',
        ),
      );

      expect(result.success, isTrue);
      expect(upserts.whereType<GoalProgressEntity>(), hasLength(1));
      expect(alerts.armed, isEmpty);
    });
  });

  test('prior bad register rows feed the grace check into offTrack', () async {
    stubSpec();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-07'),
        agentId: agentId,
        periodKey: '2026-08-07',
        trackStatus: GoalTrackStatus.atRisk,
        attainment: 0.62,
        dataCoverage: 1,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: DateTime(2026, 8, 7),
        updatedAt: DateTime(2026, 8, 7),
        vectorClock: null,
      ),
    );
    final badWeek = GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 6000,
        },
      },
    );
    await run(badWeek);
    final register = upserts.whereType<GoalProgressEntity>().single;
    // 0.6 attainment with a bad prior period → grace exhausted.
    expect(register.trackStatus, GoalTrackStatus.offTrack);
  });

  test(
    'a passed target date resolves to achieved for a satisfied goal',
    () async {
      when(
        () => repository.getEntity(goalSpecHeadId(agentId)),
      ).thenAnswer((_) async => specHead);
      when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecVersion(
          id: '$agentId:spec-v1',
          agentId: agentId,
          version: 1,
          status: GoalSpecVersionStatus.active,
          authoredBy: 'user',
          title: 'Daily steps',
          statement: 'Average 10,000 steps a day.',
          criteria: criteria,
          createdAt: DateTime(2026),
          vectorClock: null,
          targetDate: DateTime(2026, 8),
        ),
      );
      await run(onTrackSignals());
      final register = upserts.whereType<GoalProgressEntity>().single;
      expect(register.trackStatus, GoalTrackStatus.achieved);
    },
  );

  test('the register recompute builds on the row as it is when it writes — a '
      "same-ordinal twin's row that synced in after the derivation does not "
      'take the day back (ADR 0068 addendum)', () async {
    stubSpec();
    // A disconnected device minted its own v1-ordinal spec and evaluated the
    // day under it; its row lands between this derivation and the write.
    final twinRow = AgentDomainEntity.goalProgress(
      id: goalProgressId(agentId, '2026-08-08'),
      agentId: agentId,
      periodKey: '2026-08-08',
      trackStatus: GoalTrackStatus.offTrack,
      attainment: 0.2,
      dataCoverage: 1,
      satisfied: false,
      specVersionId: '$agentId:spec-v1-zzzzzzzz',
      createdAt: DateTime(2026, 8, 8, 6),
      updatedAt: DateTime(2026, 8, 8, 6),
      vectorClock: const VectorClock({'peer': 3}),
    ) as GoalProgressEntity;
    var reads = 0;
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer((_) async => reads++ == 0 ? null : twinRow);

    await run(onTrackSignals());

    final register = upserts.whereType<GoalProgressEntity>().single;
    // What AgentSyncService persists for this write over the twin's row.
    final resolved = resolveLocalAgentWrite(
      persisted: twinRow,
      write: register,
    ) as GoalProgressEntity;
    expect(resolved.specVersionId, '$agentId:spec-v1');
    expect(resolved.trackStatus, register.trackStatus);
  });

  test('the register recompute does not build on a row computed under a '
      'NEWER spec — the next spec arriving before its head keeps the day '
      '(ADR 0068 addendum)', () async {
    stubSpec();
    final newerRow = AgentDomainEntity.goalProgress(
      id: goalProgressId(agentId, '2026-08-08'),
      agentId: agentId,
      periodKey: '2026-08-08',
      trackStatus: GoalTrackStatus.offTrack,
      attainment: 0.2,
      dataCoverage: 1,
      satisfied: false,
      specVersionId: '$agentId:spec-v2-aaaaaaaa',
      createdAt: DateTime(2026, 8, 8, 6),
      updatedAt: DateTime(2026, 8, 8, 6),
      vectorClock: const VectorClock({'peer': 3}),
    ) as GoalProgressEntity;
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer((_) async => newerRow);

    await run(onTrackSignals());

    final register = upserts.whereType<GoalProgressEntity>().single;
    expect(register.specVersionId, '$agentId:spec-v1');
    expect(register.vectorClock, isNull);
    // What AgentSyncService persists for this write over the v2 row.
    final resolved = resolveLocalAgentWrite(
      persisted: newerRow,
      write: register,
    ) as GoalProgressEntity;
    expect(resolved.specVersionId, '$agentId:spec-v2-aaaaaaaa');
    expect(resolved.trackStatus, GoalTrackStatus.offTrack);
  });

  test('re-running the SAME day with an unchanged status is a no-op — the '
      'escalation wake cannot re-arm itself forever', () async {
    stubSpec();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1,
        dataCoverage: 1,
        satisfied: true,
        specVersionId: '$agentId:spec-v1',
        createdAt: DateTime(2026, 8, 8, 6),
        updatedAt: DateTime(2026, 8, 8, 6),
        vectorClock: null,
      ),
    );
    // No yesterday row at all: without the today-row comparison this
    // would look like a first evaluation and escalate again.
    await run(onTrackSignals());
    expect(
      upserts.whereType<ScheduledWakeEntity>().where(
        (w) => isGoalEscalationWorkspace(w.workspaceKey),
      ),
      isEmpty,
    );
  });

  test('escalation wakes are period-scoped, lease-recognizable, and carry '
      'a UTC deadline', () async {
    stubSpec();
    await withClock(
      fixedClock,
      () => phaseA(onTrackSignals()).execute(
        agentIdentity: identity,
        runKey: 'run-deferred',
        triggerTokens: const {goalDeferredReportRefreshTriggerToken},
        threadId: 'thread-1',
      ),
    );
    final escalation = upserts.whereType<ScheduledWakeEntity>().singleWhere(
      (w) => isGoalEscalationWorkspace(w.workspaceKey),
    );
    expect(escalation.workspaceKey, 'goal-escalation:2026-08-08');
    expect(escalation.scheduledAt.isUtc, isTrue);
    // Period-derived, never wall-clock: every device arming this logical
    // escalation must write the IDENTICAL deadline, or the concurrent
    // resolver's later-deadline preference resurrects consumed wakes.
    expect(escalation.scheduledAt, DateTime.utc(2026, 8, 8));
    // The wake-runner signature has no workspaceKey, so the router keys
    // Phase B entry on this token (the day agent's digest: precedent).
    // First-ever evaluation: no baseline token (nothing preceded it).
    expect(
      escalation.triggerTokens,
      ['goal-escalation:2026-08-08', goalReportRefreshTriggerToken],
    );
  });

  // ScheduledWakeLease.tla's trace: host-b ran the day's first escalation,
  // host-a re-arms the period. A row rebuilt from a null clock at the
  // period's fixed instant was concurrent with host-b's consumed copy and
  // lost to it there, so the second escalation ran on host-a alone — and on
  // no device at all if host-a died.
  group('a second escalation of the same period (ADR 0069)', () {
    final escalationId = scheduledWakeRecordId(
      agentId,
      workspaceKey: goalEscalationWorkspaceKey('2026-08-08'),
    );
    const consumedClock = VectorClock({'host-a': 4, 'host-b': 7});

    ScheduledWakeEntity firstWindow(ScheduledWakeStatus status) =>
        AgentDomainEntity.scheduledWake(
          id: escalationId,
          agentId: agentId,
          scheduledAt: DateTime.utc(2026, 8, 8),
          status: status,
          reason: WakeReason.scheduled.name,
          updatedAt: DateTime(2026, 8, 8, 9),
          vectorClock: consumedClock,
          workspaceKey: goalEscalationWorkspaceKey('2026-08-08'),
          triggerTokens: [
            goalEscalationWorkspaceKey('2026-08-08'),
            goalEscalationBaselineToken('atRisk'),
            goalReportRefreshTriggerToken,
          ],
          leaseHostId: 'host-b',
          leaseUntil: DateTime.utc(2026, 8, 8, 7, 30),
        ) as ScheduledWakeEntity;

    Future<void> runDeferred() => withClock(
      fixedClock,
      () => phaseA(onTrackSignals()).execute(
        agentIdentity: identity,
        runKey: 'run-deferred',
        triggerTokens: const {goalDeferredReportRefreshTriggerToken},
        threadId: 'thread-1',
      ),
    );

    test('over a consumed first window, it causally follows the consumption '
        'and is due just after it', () async {
      stubSpec();
      final consumed = firstWindow(ScheduledWakeStatus.consumed);
      when(
        () => repository.getEntity(escalationId),
      ).thenAnswer((_) async => consumed);

      await runDeferred();

      final rearmed = upserts.whereType<ScheduledWakeEntity>().singleWhere(
        (w) => w.id == escalationId,
      );
      expect(rearmed.status, ScheduledWakeStatus.pending);
      expect(rearmed.vectorClock, consumedClock);
      expect(
        rearmed.scheduledAt,
        DateTime.utc(2026, 8, 8).add(goalEscalationWindowStep),
      );
      expect(rearmed.leaseHostId, isNull);
      expect(rearmed.leaseUntil, isNull);

      // Stamped locally from the carried clock, the re-arm dominates the
      // consumed copy every peer holds, so each of them applies it and may
      // take it over.
      final stamped = rearmed.copyWith(
        vectorClock: const VectorClock({'host-a': 8, 'host-b': 7}),
      );
      expect(
        VectorClock.compare(consumedClock, stamped.vectorClock!),
        VclockStatus.b_gt_a,
      );
      // And a peer's late takeover claim of the FIRST window — concurrent
      // with the re-arm — loses to it on the later deadline, instead of
      // resurrecting a window that already ran.
      final lateClaim = firstWindow(ScheduledWakeStatus.pending).copyWith(
        vectorClock: const VectorClock({'host-a': 4, 'host-b': 9}),
        leaseHostId: 'host-b',
        updatedAt: DateTime(2026, 8, 8, 23),
      );
      expect(
        resolveConcurrentAgentEntityOverride(
          local: stamped,
          incoming: lateClaim,
        ),
        ConcurrentWinner.local,
      );

      // The local write path resolves a write against the persisted row
      // (ADR 0068). The re-arm saw the consumed row, so it is written as
      // given; the pre-0069 row, rebuilt from a null clock at the period's
      // instant, would be resolved into the consumed row and never pend.
      final written = resolveLocalAgentWrite(
        persisted: consumed,
        write: rearmed,
      );
      expect(written, isA<ScheduledWakeEntity>());
      expect(
        (written as ScheduledWakeEntity).status,
        ScheduledWakeStatus.pending,
      );
      expect(written.scheduledAt, rearmed.scheduledAt);
      final nullClockRearm = rearmed.copyWith(
        vectorClock: null,
        scheduledAt: consumed.scheduledAt,
      );
      expect(
        (resolveLocalAgentWrite(
          persisted: consumed,
          write: nullClockRearm,
        ) as ScheduledWakeEntity).status,
        ScheduledWakeStatus.consumed,
      );
    });

    test('over a pending first window, it joins it and writes nothing — the '
        "peer's claim and the original baseline stay", () async {
      stubSpec();
      when(
        () => repository.getEntity(escalationId),
      ).thenAnswer((_) async => firstWindow(ScheduledWakeStatus.pending));

      await runDeferred();

      expect(
        upserts.whereType<ScheduledWakeEntity>().where(
          (w) => w.id == escalationId,
        ),
        isEmpty,
      );
    });
  });

  // The cadence re-arm keeps its null clock: once a tick fired, the next
  // one is due at a strictly later instant, which outranks the consumed
  // tick on the resolver's later-deadline rule — including on the local
  // write path that resolves a write against the persisted row (ADR 0068).
  test('the next cadence tick stays pending over the consumed one it '
      'follows', () {
    final consumedTick =
        (goalCadenceWake(
          agentId,
          DateTime(2026, 8, 8, 5),
        ) as ScheduledWakeEntity).copyWith(
          status: ScheduledWakeStatus.consumed,
          vectorClock: const VectorClock({'host-b': 9}),
        );
    expect(consumedTick.scheduledAt, DateTime(2026, 8, 8, goalCadenceHour));

    final next = goalCadenceWake(agentId, now) as ScheduledWakeEntity;
    final written = resolveLocalAgentWrite(
      persisted: consumedTick,
      write: next,
    ) as ScheduledWakeEntity;

    expect(written.status, ScheduledWakeStatus.pending);
    expect(written.scheduledAt, DateTime(2026, 8, 9, goalCadenceHour));
  });

  test(
    'a transition escalation encodes the PRE-transition status as a '
    'baseline token — the register write hides it from re-derivation',
    () async {
      stubSpec();
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-07'),
          agentId: agentId,
          periodKey: '2026-08-07',
          trackStatus: GoalTrackStatus.atRisk,
          attainment: 0.62,
          dataCoverage: 1,
          satisfied: false,
          specVersionId: '$agentId:spec-v1',
          createdAt: DateTime(2026, 8, 7),
          updatedAt: DateTime(2026, 8, 7),
          vectorClock: null,
        ),
      );
      await withClock(
        fixedClock,
        () => phaseA(onTrackSignals()).execute(
          agentIdentity: identity,
          runKey: 'run-deferred',
          triggerTokens: const {goalDeferredReportRefreshTriggerToken},
          threadId: 'thread-1',
        ),
      );
      final escalation = upserts.whereType<ScheduledWakeEntity>().singleWhere(
        (w) => isGoalEscalationWorkspace(w.workspaceKey),
      );
      expect(escalation.triggerTokens, contains('goal-baseline:atRisk'));
    },
  );

  test(
    'the register and its escalation land in ONE transaction — a '
    'transition acknowledged without escalation would be permanent',
    () async {
      stubSpec();
      final order = <String>[];
      final txnSyncService = _OrderRecordingSyncService(order);
      when(() => txnSyncService.upsertEntity(any())).thenAnswer(
        (invocation) async {
          final entity =
              invocation.positionalArguments.first as AgentDomainEntity;
          if (entity is GoalProgressEntity) order.add('register');
          if (entity is ScheduledWakeEntity &&
              isGoalEscalationWorkspace(entity.workspaceKey)) {
            order.add('escalation');
          }
        },
      );
      final atomic = GoalAgentPhaseA(
        repository: repository,
        syncService: txnSyncService,
        signalReader: _FakeSignalReader(onTrackSignals()),
      );
      await withClock(
        fixedClock,
        () => atomic.execute(
          agentIdentity: identity,
          runKey: 'run-1',
          triggerTokens: const {goalDeferredReportRefreshTriggerToken},
          threadId: 'thread-1',
        ),
      );
      expect(
        order,
        // The first transaction is the (empty) staleness sweep; the deferred
        // arm writes the register and escalation together in the SECOND.
        ['transaction', 'transaction', 'register', 'escalation'],
        reason: 'both writes must happen inside the same transaction',
      );
    },
  );

  test('the escalation callback nudges the wake manager exactly when an '
      'escalation is armed', () async {
    stubSpec();
    var nudges = 0;
    final nudging = GoalAgentPhaseA(
      repository: repository,
      syncService: syncService,
      signalReader: _FakeSignalReader(onTrackSignals()),
      onEscalationArmed: () => nudges++,
    );
    await withClock(
      fixedClock,
      () => nudging.execute(
        agentIdentity: identity,
        runKey: 'run-1',
        triggerTokens: const {goalDeferredReportRefreshTriggerToken},
        threadId: 'thread-1',
      ),
    );
    expect(nudges, 1);
  });

  test('a gap in the register history breaks the grace streak', () async {
    stubSpec();
    // Two days ago was bad, but YESTERDAY is missing: the old bad day
    // must not compact forward into "the immediately preceding period".
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-06')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-06'),
        agentId: agentId,
        periodKey: '2026-08-06',
        trackStatus: GoalTrackStatus.atRisk,
        attainment: 0.5,
        dataCoverage: 1,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: DateTime(2026, 8, 6),
        updatedAt: DateTime(2026, 8, 6),
        vectorClock: null,
      ),
    );
    final badWeek = GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 6000,
        },
      },
    );
    await run(badWeek);
    final register = upserts.whereType<GoalProgressEntity>().single;
    // First bad period as far as the CONSECUTIVE streak knows → grace.
    expect(register.trackStatus, GoalTrackStatus.atRisk);
  });

  test('rows from a superseded spec version do not exhaust grace', () async {
    stubSpec();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-07')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-07'),
        agentId: agentId,
        periodKey: '2026-08-07',
        trackStatus: GoalTrackStatus.offTrack,
        attainment: 0.3,
        dataCoverage: 1,
        satisfied: false,
        specVersionId: '$agentId:spec-v0-old',
        createdAt: DateTime(2026, 8, 7),
        updatedAt: DateTime(2026, 8, 7),
        vectorClock: null,
      ),
    );
    final badWeek = GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 2; day <= 8; day++) DateTime.utc(2026, 8, day): 6000,
        },
      },
    );
    await run(badWeek);
    final register = upserts.whereType<GoalProgressEntity>().single;
    // A revised goal starts its grace history fresh.
    expect(register.trackStatus, GoalTrackStatus.atRisk);
  });

  test(
    'a goal that has not started yet writes nothing but keeps ticking',
    () async {
      when(
        () => repository.getEntity(goalSpecHeadId(agentId)),
      ).thenAnswer((_) async => specHead);
      when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecVersion(
          id: '$agentId:spec-v1',
          agentId: agentId,
          version: 1,
          status: GoalSpecVersionStatus.active,
          authoredBy: 'user',
          title: 'Daily steps',
          statement: 'Average 10,000 steps a day.',
          criteria: criteria,
          createdAt: DateTime(2026),
          vectorClock: null,
          startDate: DateTime(2026, 9),
        ),
      );
      final result = await run(onTrackSignals());
      expect(result.success, isTrue);
      expect(upserts.whereType<GoalProgressEntity>(), isEmpty);
      // The cadence tick still re-arms, so the start day is not missed.
      expect(
        upserts.whereType<ScheduledWakeEntity>().where(
          (w) => w.workspaceKey == goalCadenceWorkspaceKey,
        ),
        hasLength(1),
      );
    },
  );

  test('recomputing over a synced register carries its vector clock', () async {
    stubSpec();
    const peerClock = VectorClock({'peer-host': 7});
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1,
        dataCoverage: 1,
        satisfied: true,
        specVersionId: '$agentId:spec-v1',
        createdAt: DateTime(2026, 8, 8, 6),
        updatedAt: DateTime(2026, 8, 8, 6),
        vectorClock: peerClock,
      ),
    );
    await run(onTrackSignals());
    final register = upserts.whereType<GoalProgressEntity>().single;
    // Dropping it would make this write causally concurrent with the row
    // it is based on, letting wall-clock LWW revert fresh progress.
    expect(register.vectorClock, peerClock);
  });

  test('re-running the same day preserves the register createdAt', () async {
    stubSpec();
    final created = DateTime(2026, 8, 8, 6);
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1,
        dataCoverage: 1,
        satisfied: true,
        specVersionId: '$agentId:spec-v1',
        createdAt: created,
        updatedAt: created,
        vectorClock: null,
      ),
    );
    await run(onTrackSignals());
    final register = upserts.whereType<GoalProgressEntity>().single;
    expect(register.createdAt, created);
    expect(register.updatedAt, now);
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

/// Records what Phase A projected onto the alert channel, and when.
///
/// A hand-rolled fake rather than a mock: the assertions are about call
/// *ordering* relative to the agent transaction, which a shared `events`
/// list expresses directly (the relationship Phase A suite's pattern).
class _RecordingOffTrackSink implements GoalOffTrackSink {
  new(this._events);

  final List<String> _events;
  final List<
    ({String agentId, String goalTitle, GoalWakeDerivation derivation})
  >
  armed = [];
  final List<String> cleared = [];

  @override
  Future<void> arm({
    required GoalOffTrackSubject subject,
    required GoalWakeDerivation derivation,
  }) async {
    armed.add(
      (
        agentId: subject.agentId,
        goalTitle: subject.goalTitle,
        derivation: derivation,
      ),
    );
    _events.add('arm');
  }

  /// Phase A never re-words: the seam belongs to Phase B (ADR 0074), so a
  /// call landing here would be a wrong-tier defect.
  @override
  Future<void> restate(
    String subjectId, {
    required String title,
    String? body,
  }) async {
    throw StateError('Phase A must not restate ($subjectId)');
  }

  @override
  Future<void> clearFor(String subjectId) async {
    cleared.add(subjectId);
    _events.add('clear');
  }
}
