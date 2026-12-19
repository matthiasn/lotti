import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/relationships/model/relationship_calendar.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_briefing_card.dart'
    show RelationshipAgentCardState, relationshipAgentCardStateOf;
import 'package:lotti/features/relationships/workflow/relationship_agent_workflow.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/utils/stored_instant.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/sync/agent_replica_bench.dart';
import '../../agents/test_data/entity_factories.dart';

part 'relationship_cadence_model_conformance.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  setUpAll(tz_data.initializeTimeZones);

  const agentId = 'relationship_agent:person-1';
  const relationshipId = 'person-1';
  final testDate = DateTime(2026, 8, 1, 9);
  final now = DateTime(2026, 8, 16, 12);

  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late MockRelationshipRepository relationshipRepository;
  late List<AgentDomainEntity> upserts;
  late int escalationCallbacks;
  late _RecordingReminderSink reminders;

  /// Every agent write and every reminder call, in the order they happened.
  /// The reminder projection must land *after* the transaction commits — it
  /// writes to a different database behind its own vector-clock scope.
  late List<String> events;
  late RelationshipAgentPhaseA phaseA;

  AgentIdentityEntity identity() => AgentDomainEntity.agent(
    id: agentId,
    agentId: agentId,
    kind: AgentKinds.relationshipAgent,
    displayName: 'Anna',
    lifecycle: AgentLifecycle.active,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: const {},
    currentStateId: '$agentId:state',
    config: const AgentConfig(),
    createdAt: testDate,
    updatedAt: testDate,
    vectorClock: null,
  ) as AgentIdentityEntity;

  Metadata meta(
    String id, {
    DateTime? dateFrom,
    DateTime? deletedAt,
    DateTime? updatedAt,
    int? utcOffset,
  }) => Metadata(
    id: id,
    createdAt: testDate,
    updatedAt: updatedAt ?? testDate,
    dateFrom: dateFrom ?? testDate,
    dateTo: dateFrom ?? testDate,
    deletedAt: deletedAt,
    utcOffset: utcOffset,
  );

  RelationshipEntry relationship({
    bool important = true,
    int? cadenceDays = 7,
    RelationshipStatus? status,
    DateTime? trackingStart,
    DateTime? deletedAt,
    int? utcOffset,
  }) => RelationshipEntry(
    meta: meta(
      relationshipId,
      dateFrom: trackingStart,
      deletedAt: deletedAt,
      utcOffset: utcOffset,
    ),
    data: RelationshipData(
      title: 'Anna',
      important: important,
      checkInCadenceDays: cadenceDays,
      status:
          status ??
          RelationshipStatus.active(
            id: 'status-1',
            createdAt: testDate,
            utcOffset: 0,
          ),
    ),
  );

  /// A check-in that happened at [at] and — unless [savedAt] says it was
  /// logged later, or gained an entry since — was last saved then, by a
  /// device at [utcOffset] minutes from UTC.
  CheckInEntry checkIn(
    String id,
    DateTime at, {
    DateTime? savedAt,
    int? utcOffset,
  }) => CheckInEntry(
    meta: meta(
      id,
      dateFrom: at,
      updatedAt: savedAt ?? at,
      utcOffset: utcOffset,
    ),
    data: const CheckInData(
      relationshipId: relationshipId,
      interactionType: CheckInInteractionType.call,
    ),
  );

  Future<WakeResult> run() async => phaseA.execute(
    agentIdentity: identity(),
    runKey: 'run-1',
    triggerTokens: const {},
    threadId: 'thread-1',
  );

  setUp(() {
    repository = MockAgentRepository();
    upserts = [];
    escalationCallbacks = 0;
    events = [];
    syncService = _TransactionRecordingSyncService(events);
    relationshipRepository = MockRelationshipRepository();
    when(
      () => relationshipRepository.getAllTimelineEntries(any()),
    ).thenAnswer((_) async => []);
    when(
      () => relationshipRepository.getTimelineLinksChangedAt(any()),
    ).thenAnswer((_) async => null);
    reminders = _RecordingReminderSink(events);
    phaseA = RelationshipAgentPhaseA(
      repository: repository,
      syncService: syncService,
      relationshipRepository: relationshipRepository,
      onEscalationArmed: () {
        escalationCallbacks++;
        events.add('escalation:armed');
      },
      reminders: reminders,
    );
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => relationshipRepository.getAllEntriesForCheckIns(any()),
    ).thenAnswer((_) async => const {});
    when(
      () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getLinksFrom(
        agentId,
        type: AgentLinkTypes.agentRelationship,
      ),
    ).thenAnswer(
      (_) async => [
        AgentLink.agentRelationship(
          id: relationshipAgentLinkId(agentId),
          fromId: agentId,
          toId: relationshipId,
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
        ),
      ],
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      upserts.add(entity);
      events.add('upsert:${entity.runtimeType}');
    });
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer((_) async => relationship());
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => []);
  });

  AgentReportEntity freshReport(DateTime createdAt) =>
      AgentDomainEntity.agentReport(
        id: 'report-1',
        agentId: agentId,
        scope: AgentReportScopes.current,
        createdAt: createdAt,
        vectorClock: null,
        content: 'briefing',
        tldr: 'briefing',
      ) as AgentReportEntity;

  RelationshipHealthEntity? writtenRegister() =>
      upserts.whereType<RelationshipHealthEntity>().singleOrNull;
  List<ScheduledWakeEntity> writtenWakes() =>
      upserts.whereType<ScheduledWakeEntity>().toList();

  test('no agent link: succeeds and writes nothing', () async {
    when(
      () => repository.getLinksFrom(
        agentId,
        type: AgentLinkTypes.agentRelationship,
      ),
    ).thenAnswer((_) async => []);
    final result = await withClock(Clock.fixed(now), run);
    expect(result.success, isTrue);
    expect(upserts, isEmpty);
  });

  test('ineligible relationships re-arm the cadence but never produce a '
      'register — important is the single consent switch (ADR 0039), and '
      'flipping it back on must need no re-wiring', () async {
    final ineligible = [
      relationship(important: false),
      relationship(
        status: RelationshipStatus.dormant(
          id: 'status-1',
          createdAt: testDate,
          utcOffset: 0,
        ),
      ),
    ];
    for (final entry in ineligible) {
      upserts.clear();
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer((_) async => entry);
      final result = await withClock(Clock.fixed(now), run);
      expect(result.success, isTrue);
      expect(writtenRegister(), isNull, reason: '${entry.data.status}');
      expect(
        writtenWakes().single.workspaceKey,
        relationshipCadenceWorkspaceKey,
      );
    }
  });

  test(
    'a deleted person stops the agent for good: NOTHING is written, the '
    'cadence tick included — re-arming here is what kept an orphaned '
    'agent (deleted through the generic journal path) waking forever',
    () async {
      for (final gone in <RelationshipEntry?>[
        relationship(deletedAt: testDate),
        null,
      ]) {
        upserts.clear();
        when(
          () => relationshipRepository.getRelationshipByIdUnfiltered(
            relationshipId,
          ),
        ).thenAnswer((_) async => gone);
        final result = await withClock(Clock.fixed(now), run);
        expect(result.success, isTrue);
        expect(upserts, isEmpty, reason: 'gone: ${gone?.meta.deletedAt}');
      }
    },
  );

  test('the relationship read is UNFILTERED — a private person must derive '
      'the same register on a device that hides private entries as on one '
      'that shows them', () async {
    await withClock(Clock.fixed(now), run);
    verify(
      () => relationshipRepository.getRelationshipByIdUnfiltered(
        relationshipId,
      ),
    ).called(1);
    verifyNever(() => relationshipRepository.getRelationshipById(any()));
  });

  test('inside the cadence: register says ok with the check-in as the '
      'reference; no escalation, no callback', () async {
    final lastCheckIn = DateTime(2026, 8, 14, 20);
    // The briefing already covers the newest check-in — nothing is stale.
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15)));
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer(
      (_) async => [
        checkIn('c-old', DateTime(2026, 8, 2, 18)),
        checkIn('c-new', lastCheckIn),
      ],
    );
    await withClock(Clock.fixed(now), run);

    final register = writtenRegister()!;
    expect(register.id, relationshipHealthId(agentId));
    expect(register.status, RelationshipCadenceStatus.ok);
    expect(register.relationshipId, relationshipId);
    expect(register.cadenceDays, 7);
    expect(register.referenceAt, lastCheckIn.toUtc());
    expect(register.lastCheckInAt, lastCheckIn.toUtc());
    // 2026-08-14 + 7 days, as a UTC day key.
    expect(register.dueAt, DateTime.utc(2026, 8, 21));
    expect(
      writtenWakes().map((w) => w.workspaceKey),
      [relationshipCadenceWorkspaceKey],
      reason: 'an ok cadence must not spend an escalation',
    );
    expect(escalationCallbacks, 0);
  });

  test('the newest check-in wins regardless of list order', () async {
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer(
      (_) async => [
        checkIn('c-mid', DateTime(2026, 8, 10)),
        checkIn('c-newest', DateTime(2026, 8, 15)),
        checkIn('c-oldest', DateTime(2026, 8, 2)),
      ],
    );
    await withClock(Clock.fixed(now), run);
    expect(writtenRegister()!.referenceAt, DateTime(2026, 8, 15).toUtc());
  });

  test('no check-ins yet: the baseline is tracking start and the default '
      'cadence applies — the first reminder is never suppressed', () async {
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer(
      (_) async => relationship(
        cadenceDays: null,
        trackingStart: DateTime(2026, 8, 10, 15),
      ),
    );
    await withClock(Clock.fixed(now), run);

    final register = writtenRegister()!;
    expect(register.lastCheckInAt, isNull);
    expect(register.referenceAt, DateTime(2026, 8, 10, 15).toUtc());
    expect(register.cadenceDays, relationshipDefaultCadenceDays);
    expect(register.dueAt, DateTime.utc(2026, 9, 9));
    expect(register.status, RelationshipCadenceStatus.ok);
  });

  group('the episode key is zone-free', () {
    // The due day IS the episode key: `_upsertRegister` compares `dueAt` and
    // `relationshipEscalationWake` mints its workspace key from `dueDayKey`.
    // Deriving either through the device's zone makes two devices in
    // different timezones disagree about the same check-in — they then
    // rewrite the register at each other forever, and pay for the same lapse
    // twice.
    //
    // A single process has one zone, and CI's is UTC, where a stored value's
    // components are its UTC components and nothing can disagree. A
    // `TZDateTime` carries its own zone, so the same stored components as
    // Berlin and as Tokyo parse them exist side by side here: what a
    // check-in serialized without an offset becomes on each device.
    test("the check-in's calendar day drives the due day, read the same by "
        'a device in Berlin and one in Tokyo', () async {
      // Saved in Berlin at 02:00 on the 18th: 00:00 UTC, so the 18th on
      // the writer's calendar and in UTC. Tokyo parses the same components
      // as 17:00 UTC on the 17th — through `.toUtc()`, a day earlier.
      final berlin = tz.getLocation('Europe/Berlin');
      final tokyo = tz.getLocation('Asia/Tokyo');
      final asWritten = tz.TZDateTime(berlin, 2026, 8, 18, 2);
      final asTokyoReads = tz.TZDateTime(tokyo, 2026, 8, 18, 2);
      expect(
        GoalWindow.dayUtc(asTokyoReads.toUtc()),
        DateTime.utc(2026, 8, 17),
      );
      final clockAt = Clock.fixed(DateTime.utc(2026, 8, 20, 12));

      for (final parsed in [asWritten, asTokyoReads]) {
        upserts.clear();
        when(
          () => relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ),
        ).thenAnswer(
          (_) async => [checkIn('c-1', parsed, utcOffset: 120)],
        );
        await withClock(clockAt, run);

        final register = writtenRegister()!;
        expect(register.dueAt, DateTime.utc(2026, 8, 25), reason: '$parsed');
        expect(register.dueAt.isUtc, isTrue);
        // The instants, too, are the writer's: the stored components back
        // through the stored offset, not through the reader's zone.
        expect(
          register.referenceAt,
          DateTime.utc(2026, 8, 18),
          reason: '$parsed',
        );
        expect(
          register.lastCheckInAt,
          DateTime.utc(2026, 8, 18),
          reason: '$parsed',
        );
      }
    });

    test('the tracking start is read the same way when there is no '
        'check-in yet', () async {
      // Created in Tokyo at 00:30 on the 10th: the 10th on the writer's
      // calendar, the 9th in UTC. Berlin parses the same components as the
      // 9th at 22:30 UTC — the same calendar day, a different instant.
      final tokyo = tz.getLocation('Asia/Tokyo');
      final berlin = tz.getLocation('Europe/Berlin');
      for (final parsed in [
        tz.TZDateTime(tokyo, 2026, 8, 10, 0, 30),
        tz.TZDateTime(berlin, 2026, 8, 10, 0, 30),
      ]) {
        upserts.clear();
        when(
          () => relationshipRepository.getRelationshipByIdUnfiltered(
            relationshipId,
          ),
        ).thenAnswer(
          (_) async => relationship(trackingStart: parsed, utcOffset: 540),
        );
        await withClock(Clock.fixed(now), run);

        final register = writtenRegister()!;
        expect(register.lastCheckInAt, isNull);
        expect(register.referenceAt, DateTime.utc(2026, 8, 9, 15, 30));
        expect(register.cadenceDays, 7);
        expect(register.dueAt, DateTime.utc(2026, 8, 17), reason: '$parsed');
      }
    });

    test("the derivation names the check-in's calendar day beside its "
        'instant — the day key a reader names a day from, which the offset '
        'beside the entry cannot move', () async {
      // Saved at 00:30 on the 18th and since touched from Tokyo, so the
      // entry carries +09:00 beside components written at +02:00
      // (`updateMetadata` stamps the toucher's offset): the instant shifts
      // with the offset, the day does not — and neither depends on the
      // zone that parsed the components.
      final berlin = tz.getLocation('Europe/Berlin');
      final tokyo = tz.getLocation('Asia/Tokyo');
      for (final parsed in [
        tz.TZDateTime(berlin, 2026, 8, 18, 0, 30),
        tz.TZDateTime(tokyo, 2026, 8, 18, 0, 30),
      ]) {
        when(
          () => relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ),
        ).thenAnswer(
          (_) async => [checkIn('c-1', parsed, utcOffset: 540)],
        );

        final derivation = await phaseA.deriveCadenceFacts(
          agentId: agentId,
          relationship: relationship(),
          now: DateTime.utc(2026, 8, 20, 12),
        );

        expect(
          derivation.lastCheckInDay,
          DateTime.utc(2026, 8, 18),
          reason: '$parsed',
        );
        expect(derivation.lastCheckInAt, DateTime.utc(2026, 8, 17, 15, 30));
        expect(derivation.dueDayUtc, DateTime.utc(2026, 8, 25));
      }

      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => []);
      final none = await phaseA.deriveCadenceFacts(
        agentId: agentId,
        relationship: relationship(),
        now: DateTime.utc(2026, 8, 20, 12),
      );
      expect(none.lastCheckInDay, isNull);
      expect(none.lastCheckInAt, isNull);
    });

    // ADR 0138 decision 6: a note on the person's timeline is evidence the
    // briefing reads, so writing one makes the briefing out of date — but it
    // is not contact, so the cadence still counts from the last check-in.
    test('a timeline note newer than every check-in moves the evidence, not '
        'the cadence', () async {
      final call = DateTime.utc(2026, 8, 10, 9);
      final noted = DateTime.utc(2026, 8, 18, 20);
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-1', call)]);
      when(
        () => relationshipRepository.getAllTimelineEntries(relationshipId),
      ).thenAnswer(
        (_) async => [
          JournalEntity.journalEntry(
            meta: meta('note-1', dateFrom: noted, updatedAt: noted),
            entryText: const EntryText(plainText: 'Gift: a scarf.'),
          ),
        ],
      );

      final derivation = await phaseA.deriveCadenceFacts(
        agentId: agentId,
        relationship: relationship(),
        now: DateTime.utc(2026, 8, 20, 12),
      );

      expect(derivation.lastEvidenceAt, noted);
      expect(derivation.lastCheckInAt, call);
      expect(derivation.lastCheckInDay, DateTime.utc(2026, 8, 10));
    });

    // ADR 0200: an event with the person that took place is contact — time
    // together — so the cadence counts from it exactly as from a check-in.
    group('an event on the timeline', () {
      final call = DateTime.utc(2026, 8, 10, 9);
      final now = DateTime.utc(2026, 8, 20, 12);

      JournalEntity event(
        String id,
        DateTime at, {
        EventStatus status = EventStatus.completed,
      }) => JournalEntity.event(
        meta: meta(id, dateFrom: at, updatedAt: at),
        data: EventData(title: 'Ice garden', stars: 0, status: status),
      );

      Future<RelationshipCadenceDerivation> derive(
        List<JournalEntity> timeline,
      ) async {
        when(
          () => relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ),
        ).thenAnswer((_) async => [checkIn('c-1', call)]);
        when(
          () => relationshipRepository.getAllTimelineEntries(relationshipId),
        ).thenAnswer((_) async => timeline);
        return phaseA.deriveCadenceFacts(
          agentId: agentId,
          relationship: relationship(),
          now: now,
        );
      }

      test('that took place after the last check-in restarts the cadence '
          'from its day', () async {
        final met = DateTime.utc(2026, 8, 18, 20);

        final derivation = await derive([event('e-1', met)]);

        expect(derivation.referenceAt, met);
        expect(derivation.dueDayUtc, DateTime.utc(2026, 8, 25));
        expect(derivation.status, RelationshipCadenceStatus.ok);
        // The check-in facts stay the check-in's own.
        expect(derivation.lastCheckInAt, call);
      });

      test('called off, not begun yet, or older than the last check-in, '
          'leaves the cadence on the check-in', () async {
        final derivation = await derive([
          event(
            'cancelled',
            DateTime.utc(2026, 8, 18),
            status: EventStatus.cancelled,
          ),
          event(
            'missed',
            DateTime.utc(2026, 8, 18),
            status: EventStatus.missed,
          ),
          event('ahead', DateTime.utc(2026, 8, 21)),
          event('older', DateTime.utc(2026, 8, 5)),
        ]);

        expect(derivation.referenceAt, call);
        expect(derivation.dueDayUtc, DateTime.utc(2026, 8, 17));
        expect(derivation.status, RelationshipCadenceStatus.due);
      });
    });

    // Linking an older note, or taking an entry off, changes what the
    // briefing reads while no entry's own `updatedAt` moves: the link write
    // is the evidence.
    test(
      'a timeline link written after every entry moves the evidence',
      () async {
        final call = DateTime.utc(2026, 8, 10, 9);
        final linked = DateTime.utc(2026, 8, 19, 7);
        when(
          () => relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ),
        ).thenAnswer((_) async => [checkIn('c-1', call)]);
        when(
          () =>
              relationshipRepository.getTimelineLinksChangedAt(relationshipId),
        ).thenAnswer((_) async => linked);

        final derivation = await phaseA.deriveCadenceFacts(
          agentId: agentId,
          relationship: relationship(),
          now: DateTime.utc(2026, 8, 20, 12),
        );

        expect(derivation.lastEvidenceAt, linked);
        expect(derivation.lastCheckInAt, call);
      },
    );

    test('the escalation workspace key and its deadline are minted from the '
        'same UTC day, across a month boundary', () async {
      final reference = DateTime.utc(2026, 8, 28, 22);
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer(
        (_) async => relationship(cadenceDays: 5, trackingStart: reference),
      );

      // Well past 2026-09-02, so the cadence has lapsed and an episode arms.
      await withClock(Clock.fixed(DateTime.utc(2026, 9, 20, 12)), run);

      final escalation = writtenWakes().singleWhere(
        (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
      );
      expect(
        escalation.workspaceKey,
        relationshipEscalationWorkspaceKey('2026-09-02'),
      );
      expect(escalation.scheduledAt, DateTime.utc(2026, 9, 2));
      expect(writtenRegister()!.dueAt, DateTime.utc(2026, 9, 2));
    });

    test('the register row round-trips through JSON persistence intact — '
        'referenceAt and lastCheckInAt are UTC, so they serialize '
        'zone-suffixed and a peer in any timezone parses the same instants '
        '(a LOCAL instant serializes without an offset and would shift, '
        'failing the unchanged-check and rewriting the register on every '
        'sync)', () async {
      final lastCheckIn = DateTime(2026, 8, 14, 20);
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-1', lastCheckIn)]);
      when(
        () => repository.getLatestReport(any(), any()),
      ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15)));
      await withClock(Clock.fixed(now), run);

      final register = writtenRegister()!;
      expect(register.referenceAt.isUtc, isTrue);
      expect(register.lastCheckInAt!.isUtc, isTrue);
      expect(register.dueAt.isUtc, isTrue);

      final decoded = AgentDomainEntity.fromJson(
        jsonDecode(jsonEncode(register.toJson())) as Map<String, dynamic>,
      ) as RelationshipHealthEntity;
      expect(decoded.referenceAt, register.referenceAt);
      expect(decoded.referenceAt.isUtc, isTrue);
      expect(decoded.lastCheckInAt, register.lastCheckInAt);
      expect(decoded.lastCheckInAt!.isUtc, isTrue);
      expect(decoded.dueAt, register.dueAt);
    });
  });

  group('a lapsed cadence', () {
    setUp(() {
      // Last check-in 2026-08-01, cadence 7 → due day 2026-08-08, now the
      // 16th: overdue.
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 1, 18))]);
    });

    test('with a previous ok register arms EXACTLY one lease-elected '
        'escalation carrying the baseline token', () async {
      when(
        () => repository.getEntity(relationshipHealthId(agentId)),
      ).thenAnswer(
        (_) async => AgentDomainEntity.relationshipHealth(
          id: relationshipHealthId(agentId),
          agentId: agentId,
          relationshipId: relationshipId,
          status: RelationshipCadenceStatus.ok,
          cadenceDays: 7,
          referenceAt: DateTime(2026, 8, 1, 18),
          dueAt: DateTime.utc(2026, 8, 8),
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
          lastCheckInAt: DateTime(2026, 8, 1, 18),
        ),
      );
      await withClock(Clock.fixed(now), run);

      expect(writtenRegister()!.status, RelationshipCadenceStatus.due);
      final escalation = writtenWakes().singleWhere(
        (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
      );
      expect(
        escalation.workspaceKey,
        relationshipEscalationWorkspaceKey('2026-08-08'),
      );
      expect(escalation.scheduledAt, DateTime.utc(2026, 8, 8));
      expect(
        escalation.triggerTokens,
        containsAll([
          relationshipEscalationWorkspaceKey('2026-08-08'),
          relationshipEscalationBaselineToken('ok'),
        ]),
      );
      expect(escalationCallbacks, 1);
    });

    test('the escalation nudge fires AFTER the transaction has committed — '
        "the manager's scan pass runs un-awaited across many queries, and "
        'one started inside the transaction zone would have them routed to '
        'the closed transaction (the 01:29 StateError burst)', () async {
      await withClock(Clock.fixed(now), run);

      expect(events, contains('escalation:armed'));
      expect(
        events.indexOf('escalation:armed'),
        greaterThan(events.lastIndexOf('tx:commit')),
        reason: 'nudge before commit — the pass would run in the tx zone',
      );
      // The escalation record itself is still part of the atomic write (the
      // cadence tick re-armed before the transaction is also a wake record,
      // hence the LAST one).
      final wake = events.lastIndexWhere(
        (e) => e.startsWith('upsert:') && e.contains('ScheduledWake'),
      );
      expect(wake, greaterThan(events.lastIndexOf('tx:begin')));
      expect(wake, lessThan(events.lastIndexOf('tx:commit')));
    });

    test('with no previous register the escalation carries no baseline '
        'token — a first evaluation has no pre-transition state', () async {
      await withClock(Clock.fixed(now), run);
      final escalation = writtenWakes().singleWhere(
        (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
      );
      expect(
        escalation.triggerTokens.where(
          (t) => t.startsWith(relationshipEscalationBaselinePrefix),
        ),
        isEmpty,
      );
    });

    test('still due (previous register already says due): no second '
        'escalation, no callback', () async {
      // The briefing already covers the newest check-in — a still-due day
      // with nothing new must stay quiet (only NEWLY due or fresh
      // evidence spends the LLM tier).
      when(
        () => repository.getLatestReport(any(), any()),
      ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 2)));
      when(
        () => repository.getEntity(relationshipHealthId(agentId)),
      ).thenAnswer(
        (_) async => AgentDomainEntity.relationshipHealth(
          id: relationshipHealthId(agentId),
          agentId: agentId,
          relationshipId: relationshipId,
          status: RelationshipCadenceStatus.due,
          cadenceDays: 7,
          referenceAt: DateTime(2026, 8, 1, 18),
          dueAt: DateTime.utc(2026, 8, 8),
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
          lastCheckInAt: DateTime(2026, 8, 1, 18),
        ),
      );
      await withClock(Clock.fixed(now), run);
      expect(
        writtenWakes().where(
          (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
        ),
        isEmpty,
      );
      expect(escalationCallbacks, 0);
    });

    test(
      'an episode already armed (synced from a peer, whatever its '
      'status) is never re-armed — arming is idempotent per due day',
      () async {
        when(
          () => repository.getEntity(
            scheduledWakeRecordId(
              agentId,
              workspaceKey: relationshipEscalationWorkspaceKey('2026-08-08'),
            ),
          ),
        ).thenAnswer(
          (_) async => AgentDomainEntity.scheduledWake(
            id: scheduledWakeRecordId(
              agentId,
              workspaceKey: relationshipEscalationWorkspaceKey('2026-08-08'),
            ),
            agentId: agentId,
            scheduledAt: DateTime.utc(2026, 8, 8),
            status: ScheduledWakeStatus.consumed,
            reason: WakeReason.scheduled.name,
            updatedAt: testDate,
            vectorClock: null,
            workspaceKey: relationshipEscalationWorkspaceKey('2026-08-08'),
          ),
        );
        await withClock(Clock.fixed(now), run);
        expect(
          writtenWakes().where(
            (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
          ),
          isEmpty,
        );
        expect(escalationCallbacks, 0);
      },
    );
  });

  test('an unchanged derivation writes NOTHING — the €0 no-op the plan '
      'demands', () async {
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 14, 20))]);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15)));

    await withClock(Clock.fixed(now), run);
    final firstRegister = writtenRegister()!;
    final firstWake = writtenWakes().single;

    // Second tick: everything Phase A wrote is now what it reads back.
    when(
      () => repository.getEntity(relationshipHealthId(agentId)),
    ).thenAnswer((_) async => firstRegister);
    when(
      () => repository.getEntity(firstWake.id),
    ).thenAnswer((_) async => firstWake);
    upserts.clear();

    await withClock(Clock.fixed(now), run);
    expect(upserts, isEmpty);
  });

  test('two devices deriving the same facts write identical register '
      'content — recompute-never-accumulate convergence', () async {
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 1, 18))]);

    await withClock(Clock.fixed(now), run);
    final deviceA = writtenRegister()!;

    upserts.clear();
    escalationCallbacks = 0;
    await withClock(Clock.fixed(now), run);
    final deviceB = writtenRegister()!;

    expect(deviceB, deviceA);
    final wakesA = writtenWakes();
    expect(
      wakesA.map((w) => w.id).toSet(),
      hasLength(wakesA.length),
      reason: 'per-episode ids: both devices write the SAME records',
    );
  });

  test('a check-in newer than the briefing arms a report-refresh escalation '
      'even inside the cadence — "check-in saved since last report" is a '
      'spend-worthy fact (ADR 0059), and it must be due IMMEDIATELY, not on '
      'the next due day', () async {
    final checkInAt = DateTime(2026, 8, 14, 20);
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-1', checkInAt)]);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 10)));
    await withClock(Clock.fixed(now), run);

    final escalation = writtenWakes().singleWhere(
      (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
    );
    // Its OWN episode family, keyed to the instant the evidence changed —
    // consuming the lapse episode's key (2026-08-21) early would suppress
    // the real lapse escalation when that day arrives.
    expect(
      escalation.workspaceKey,
      relationshipReportRefreshEscalationWorkspaceKey(
        relationshipEvidenceKey(checkInAt),
      ),
    );
    // The deadline is the evidence instant plus the settle delay:
    // deterministic across devices AND already past, so the briefing
    // refresh fires now instead of waiting out the rest of the cadence.
    expect(
      escalation.scheduledAt,
      checkInAt.toUtc().add(relationshipEvidenceSettle),
    );
    expect(escalation.scheduledAt.isBefore(now.toUtc()), isTrue);
    expect(escalationCallbacks, 1);
    // No previous register on a first evaluation, so no baseline token.
    expect(
      escalation.triggerTokens.where(
        (t) => t.startsWith(relationshipEscalationBaselinePrefix),
      ),
      isEmpty,
    );
  });

  test('the refresh deadline is the instant the writer meant, read from '
      "the check-in's own offset — not the reading device's zone", () async {
    // Saved at 20:00 by a device five hours behind UTC: 01:00 UTC the next
    // day, whatever zone this test runs in.
    final stored = DateTime(2026, 8, 14, 20);
    final saved = checkIn('c-1', stored);
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer(
      (_) async => [
        saved.copyWith(meta: saved.meta.copyWith(utcOffset: -300)),
      ],
    );
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 10)));
    await withClock(Clock.fixed(now), run);

    final escalation = writtenWakes().singleWhere(
      (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
    );
    expect(
      escalation.scheduledAt,
      DateTime.utc(2026, 8, 15, 1).add(relationshipEvidenceSettle),
    );
    expect(
      escalation.workspaceKey,
      relationshipReportRefreshEscalationWorkspaceKey('20260814T200000000'),
    );
  });

  test('a report-refresh escalation carries the baseline token when a '
      'register already exists — Phase B tells "newly ok" from "still ok" '
      'from the token, never from storage', () async {
    final checkInAt = DateTime(2026, 8, 14, 20);
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-1', checkInAt)]);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 10)));
    // A previous register — the case the first-evaluation test above cannot
    // reach, because Phase A's own register write hides the pre-transition
    // status from any later re-derivation.
    when(() => repository.getEntity(relationshipHealthId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.relationshipHealth(
        id: relationshipHealthId(agentId),
        agentId: agentId,
        relationshipId: relationshipId,
        status: RelationshipCadenceStatus.due,
        cadenceDays: 7,
        referenceAt: testDate,
        dueAt: DateTime.utc(2026, 8, 8),
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
      ) as RelationshipHealthEntity,
    );

    await withClock(Clock.fixed(now), run);

    final escalation = writtenWakes().singleWhere(
      (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
    );
    expect(
      relationshipEscalationBaselineFromTriggerTokens(
        escalation.triggerTokens.toSet(),
      ),
      RelationshipCadenceStatus.due.name,
    );
  });

  // The latent bug the evidence signal fixes: yesterday's call, logged
  // after this morning's briefing, happened before it — its date never made
  // the briefing stale.
  test('a check-in logged after the briefing re-briefs even when it is '
      'dated before it', () async {
    final happenedAt = DateTime(2026, 8, 14, 18);
    final loggedAt = DateTime(2026, 8, 15, 9);
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer(
      (_) async => [checkIn('c-1', happenedAt, savedAt: loggedAt)],
    );
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15, 6)));

    await withClock(Clock.fixed(now), run);

    final escalation = writtenWakes().singleWhere(
      (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
    );
    expect(
      escalation.workspaceKey,
      relationshipReportRefreshEscalationWorkspaceKey(
        relationshipEvidenceKey(loggedAt),
      ),
    );
  });

  test('a check-in that gained an entry after the briefing is a new episode '
      'of its own', () async {
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15, 6)));
    final keys = <String?>{};
    for (final savedAt in [
      DateTime(2026, 8, 15, 9),
      DateTime(2026, 8, 15, 9, 20),
    ]) {
      upserts.clear();
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer(
        (_) async => [
          checkIn('c-1', DateTime(2026, 8, 14, 18), savedAt: savedAt),
        ],
      );
      await withClock(Clock.fixed(now), run);
      keys.add(
        writtenWakes()
            .singleWhere(
              (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
            )
            .workspaceKey,
      );
    }

    expect(keys, hasLength(2), reason: 'each change is briefed once');
  });

  // Codex review on #4347: journal times are stored as wall-clock values
  // without an offset, so a peer in another zone reads a different instant;
  // the episode key must come from the components every device reads alike.
  group('relationshipEvidenceKey', () {
    test('is built from the stored date and time, not the instant', () {
      expect(
        relationshipEvidenceKey(DateTime(2026, 8, 15, 9, 3, 7, 45)),
        '20260815T090307045',
      );
      expect(
        relationshipEvidenceKey(DateTime.utc(2026, 8, 15, 9, 3, 7, 45)),
        '20260815T090307045Z',
      );
    });
  });

  // The window is the whole bound on refresh spend: a refresh is a
  // *scheduled* wake, so it bypasses WakeOrchestrator.throttleWindow, the
  // gate that coalesces bursty edits for every subscription-triggered wake.
  // At thirty seconds it did not cover the burst it names — opening the
  // picker and choosing a photo outlasts it — so adding a photo to a
  // check-in just written bought a second briefing.
  group('the settle window bounds what a burst costs', () {
    RelationshipCadenceDerivation at(DateTime evidenceAt) => (
      status: RelationshipCadenceStatus.ok,
      previousStatus: null,
      cadenceDays: 7,
      referenceAt: DateTime.utc(2026, 8, 15),
      lastCheckInAt: DateTime.utc(2026, 8, 15),
      lastCheckInDay: DateTime.utc(2026, 8, 15),
      lastEvidenceAt: evidenceAt,
      lastEvidenceKey: relationshipEvidenceKey(evidenceAt),
      dueDayUtc: DateTime.utc(2026, 8, 22),
      dueDayKey: '2026-08-22',
    );

    final written = DateTime.utc(2026, 8, 15, 9, 20);

    test('it is long enough for a photo to be picked', () {
      expect(
        relationshipEvidenceSettle,
        greaterThanOrEqualTo(const Duration(seconds: 90)),
        reason:
            'the burst it names — dictate, photograph, comment — takes '
            'longer than the seconds a save does',
      );
    });

    test('evidence inside the window supersedes the wake already armed', () {
      final first = at(written);
      final second = at(written.add(const Duration(seconds: 45)));

      // The wake armed for the first change stands down once the second
      // arrives, so the burst ends at one briefing rather than two.
      expect(
        relationshipRefreshSuperseded(
          'refresh-${first.lastEvidenceKey}',
          second,
        ),
        isTrue,
      );
      // And the second's own wake waits for the window to pass.
      final wake = relationshipReportRefreshEscalationWake(
        'agent-1',
        second,
        updatedAt: written,
      ) as ScheduledWakeEntity;
      expect(
        wake.scheduledAt,
        second.lastEvidenceAt!.add(relationshipEvidenceSettle),
      );
    });

    test('evidence past the window is its own episode, and pays again', () {
      final first = at(written);
      final later = at(
        written.add(relationshipEvidenceSettle).add(const Duration(minutes: 5)),
      );

      expect(
        relationshipRefreshSuperseded(
          'refresh-${first.lastEvidenceKey}',
          later,
        ),
        isTrue,
        reason:
            'the older wake still stands down — it is the deadline, not '
            'the supersession, that separates the two briefings',
      );
      expect(
        relationshipReportRefreshEscalationWake(
          'agent-1',
          later,
          updatedAt: written,
        ).mapOrNull(scheduledWake: (wake) => wake.scheduledAt),
        later.lastEvidenceAt!.add(relationshipEvidenceSettle),
      );
    });
  });

  group('relationshipRefreshSuperseded', () {
    final derivation = (
      status: RelationshipCadenceStatus.ok,
      previousStatus: null,
      cadenceDays: 7,
      referenceAt: DateTime.utc(2026, 8, 15),
      lastCheckInAt: DateTime.utc(2026, 8, 15),
      lastCheckInDay: DateTime.utc(2026, 8, 15),
      lastEvidenceAt: DateTime.utc(2026, 8, 15, 7, 20),
      lastEvidenceKey: '20260815T092000000',
      dueDayUtc: DateTime.utc(2026, 8, 22),
      dueDayKey: '2026-08-22',
    );

    for (final (label, key, superseded) in [
      ('the current change', 'refresh-20260815T092000000', false),
      ('an earlier change', 'refresh-20260815T090000000', true),
      ('a cadence lapse', '2026-08-22', false),
      ('no escalation at all', null, false),
    ]) {
      test('a wake armed for $label is superseded: $superseded', () {
        expect(relationshipRefreshSuperseded(key, derivation), superseded);
      });
    }
  });

  test('with two recordings still on their way, the refresh waits for the '
      'later one', () async {
    final savedAt = now.subtract(const Duration(minutes: 1));
    final first = now.subtract(const Duration(minutes: 4));
    final second = now.subtract(const Duration(minutes: 2));
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-1', first, savedAt: savedAt)]);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 10)));
    JournalAudio take(String id, DateTime at) => testAudioEntry.copyWith(
      meta: testAudioEntry.meta.copyWith(id: id, createdAt: at),
      entryText: null,
    );
    when(
      () => relationshipRepository.getAllEntriesForCheckIns({'c-1'}),
    ).thenAnswer(
      (_) async => {
        'c-1': [take('take-1', first), take('take-2', second)],
      },
    );

    await withClock(Clock.fixed(now), run);

    expect(
      writtenWakes()
          .singleWhere((w) => isRelationshipEscalationWorkspace(w.workspaceKey))
          .scheduledAt,
      second.add(checkInTranscriptTimeout).toUtc(),
    );
  });

  // Briefing before the words arrive is the "agent looks broken" failure:
  // the refresh waits for the transcript, or for its timeout.
  for (final (label, transcript, expectDeferred) in [
    ('waits for a transcript still on its way', null, true),
    ('does not wait for one that has landed', 'We talked krill.', false),
  ]) {
    test('the refresh $label', () async {
      final savedAt = now.subtract(const Duration(minutes: 1));
      final recordedAt = now.subtract(const Duration(minutes: 2));
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer(
        (_) async => [checkIn('c-1', recordedAt, savedAt: savedAt)],
      );
      when(
        () => repository.getLatestReport(any(), any()),
      ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 10)));
      when(
        () => relationshipRepository.getAllEntriesForCheckIns({'c-1'}),
      ).thenAnswer(
        (_) async => {
          'c-1': [
            testAudioEntry.copyWith(
              meta: testAudioEntry.meta.copyWith(
                id: 'take-1',
                createdAt: recordedAt,
              ),
              entryText: transcript == null
                  ? null
                  : EntryText(plainText: transcript),
            ),
          ],
        },
      );

      await withClock(Clock.fixed(now), run);

      final escalation = writtenWakes().singleWhere(
        (w) => isRelationshipEscalationWorkspace(w.workspaceKey),
      );
      expect(
        escalation.scheduledAt,
        expectDeferred
            ? recordedAt.add(checkInTranscriptTimeout).toUtc()
            : savedAt.toUtc().add(relationshipEvidenceSettle),
      );
    });
  }

  test('when the cadence newly lapses AND the briefing is stale, only the '
      'lapse episode arms — its run regenerates the briefing anyway', () async {
    // Check-in on 8/1 with a 7-day cadence → due day 8/8, well past `now`
    // (8/16) and newly due (no previous register); the briefing predates
    // the check-in, so both facts hold at once.
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 1, 18))]);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => freshReport(DateTime(2026, 7, 30)));
    await withClock(Clock.fixed(now), run);

    final escalations = writtenWakes()
        .where((w) => isRelationshipEscalationWorkspace(w.workspaceKey))
        .toList();
    expect(escalations, hasLength(1));
    expect(
      escalations.single.workspaceKey,
      relationshipEscalationWorkspaceKey('2026-08-08'),
    );
    expect(escalations.single.workspaceKey, isNot(contains('refresh')));
  });

  group('the deterministic nudge sweep', () {
    RelationshipNudgeEntity nudge({
      required String id,
      DateTime? staleAt,
    }) => AgentDomainEntity.relationshipNudge(
      id: id,
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Check in with Anna.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: id,
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
      staleAt: staleAt,
    ) as RelationshipNudgeEntity;

    // `important` is the consent switch (ADR 0037/0039). Withdrawing it has
    // to reach the banner already on the dock: the render side filters on
    // the agent and the person existing, not on eligibility, so before this
    // an un-marked person kept nudging until the banner's own staleAt.
    test('withdrawing eligibility RETIRES the live banner', () async {
      final ineligible = [
        relationship(important: false),
        relationship(
          status: RelationshipStatus.dormant(
            id: 'status-1',
            createdAt: testDate,
            utcOffset: 0,
          ),
        ),
      ];

      for (final entry in ineligible) {
        upserts.clear();
        when(
          () => relationshipRepository.getRelationshipByIdUnfiltered(
            relationshipId,
          ),
        ).thenAnswer((_) async => entry);
        when(
          () =>
              repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
        ).thenAnswer((_) async => [nudge(id: 'ad-live')]);

        await withClock(Clock.fixed(now), run);

        final retired = upserts.whereType<RelationshipNudgeEntity>().single;
        expect(retired.status, NudgeStatus.retired, reason: '$entry');
        expect(retired.retiredAt, now.toUtc());
      }
    });

    test('an ineligible person with no live banner writes nothing', () async {
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer((_) async => relationship(important: false));
      when(
        () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => []);

      await withClock(Clock.fixed(now), run);

      expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
    });

    test('an active banner past its deadline is terminally EXPIRED with '
        'the deterministic deadline timestamp', () async {
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 1, 18))]);
      when(
        () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
      ).thenAnswer(
        (_) async => [nudge(id: 'ad-old', staleAt: DateTime.utc(2026, 8, 10))],
      );
      await withClock(Clock.fixed(now), run);

      final swept = upserts.whereType<RelationshipNudgeEntity>().single;
      expect(swept.status, NudgeStatus.expired);
      expect(swept.expiredAt, DateTime.utc(2026, 8, 10));
    });

    test(
      'a satisfied cadence RETIRES the still-active banner — the agent '
      'takes back an obsolete chide instead of running out its clock',
      () async {
        when(
          () => relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ),
        ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 14, 20))]);
        when(
          () => repository.getLatestReport(any(), any()),
        ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15)));
        when(
          () =>
              repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
        ).thenAnswer(
          (_) async => [
            nudge(id: 'ad-live', staleAt: DateTime.utc(2026, 8, 20)),
          ],
        );
        await withClock(Clock.fixed(now), run);

        final swept = upserts.whereType<RelationshipNudgeEntity>().single;
        expect(swept.status, NudgeStatus.retired);
        expect(swept.retiredAt, now.toUtc());
      },
    );

    test('a due cadence leaves the active banner alone — it is still the '
        'right message', () async {
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 1, 18))]);
      when(
        () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
      ).thenAnswer(
        (_) async => [
          nudge(id: 'ad-live', staleAt: DateTime.utc(2026, 8, 20)),
        ],
      );
      await withClock(Clock.fixed(now), run);
      expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
    });
  });

  group('relationshipCadenceWake', () {
    test('before the cadence hour it targets today, after it tomorrow — '
        'calendar components, not durations — and the deadline is the '
        'instant in UTC, which every zone reads alike', () {
      final early = relationshipCadenceWake(
        agentId,
        DateTime(2026, 8, 16, 5),
      );
      expect(
        (early as ScheduledWakeEntity).scheduledAt,
        DateTime(2026, 8, 16, relationshipCadenceHour).toUtc(),
      );
      expect(early.scheduledAt.isUtc, isTrue);
      final late_ = relationshipCadenceWake(
        agentId,
        DateTime(2026, 8, 16, 12),
      );
      expect(
        (late_ as ScheduledWakeEntity).scheduledAt,
        DateTime(2026, 8, 17, relationshipCadenceHour).toUtc(),
      );
      expect(late_.workspaceKey, relationshipCadenceWorkspaceKey);
    });

    test('a consumed or missing cadence record is rewritten; a pending one '
        'for the same instant is left alone', () async {
      // Keep the cadence healthy so the ONLY wake in play is the cadence
      // tick itself (an overdue or stale fixture would also arm an
      // escalation).
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-1', DateTime(2026, 8, 14, 20))]);
      when(
        () => repository.getLatestReport(any(), any()),
      ).thenAnswer((_) async => freshReport(DateTime(2026, 8, 15)));
      // Default stubs: no existing record → the run writes one.
      await withClock(Clock.fixed(now), run);
      final wake = writtenWakes().single;
      expect(wake.status, ScheduledWakeStatus.pending);

      // Same pending record present → no rewrite.
      when(() => repository.getEntity(wake.id)).thenAnswer((_) async => wake);
      upserts.clear();
      await withClock(Clock.fixed(now), run);
      expect(writtenWakes(), isEmpty);

      // Consumed record → rewritten to the next tick.
      when(() => repository.getEntity(wake.id)).thenAnswer(
        (_) async => wake.copyWith(status: ScheduledWakeStatus.consumed),
      );
      upserts.clear();
      await withClock(Clock.fixed(now), run);
      expect(writtenWakes().single.status, ScheduledWakeStatus.pending);
    });
  });

  // The OS-reminder projection (ADR 0039, plan v2 phase 8). Phase A decides
  // when a person is due; the sink turns that into a durable row and an alarm.
  group('OS reminder projection', () {
    // A check-in on 2026-08-16 at 18:00, then a wake at noon the day before
    // the cadence lapses and another at noon on the due day itself.
    for (final (label, cadenceDays) in [
      ('daily', 1),
      ('weekly', 7),
      ('monthly', 30),
    ]) {
      test('$label: nothing fires the day before the due day — the alarm '
          'waits for the due day, which escalates', () async {
        final contacted = DateTime(2026, 8, 16, 18);
        final dueDay = DateTime.utc(2026, 8, 16 + cadenceDays);
        when(
          () => relationshipRepository.getRelationshipByIdUnfiltered(
            relationshipId,
          ),
        ).thenAnswer((_) async => relationship(cadenceDays: cadenceDays));
        when(
          () => relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ),
        ).thenAnswer((_) async => [checkIn('c-1', contacted)]);
        bool escalated() => writtenWakes().any(
          (wake) =>
              wake.workspaceKey ==
              relationshipEscalationWorkspaceKey(
                const GoalWindow.day().periodKey(dueDay),
              ),
        );

        // The day before (for a daily cadence that is the contact day
        // itself): within the cadence, so no escalation, and the alarm is
        // armed for the due day, still ahead.
        final dayBefore = DateTime(2026, 8, 16 + cadenceDays - 1, 12);
        await withClock(Clock.fixed(dayBefore), run);
        expect(writtenRegister()!.status, RelationshipCadenceStatus.ok);
        expect(escalated(), isFalse);
        expect(reminders.armed.single.derivation.dueDayUtc, dueDay);

        upserts.clear();
        reminders.armed.clear();
        await withClock(
          Clock.fixed(DateTime(2026, 8, 16 + cadenceDays, 12)),
          run,
        );
        expect(writtenRegister()!.status, RelationshipCadenceStatus.due);
        expect(escalated(), isTrue);
        // Same episode: the alarm armed the day before is the one that
        // fires, never a second one.
        expect(reminders.armed.single.derivation.dueDayUtc, dueDay);
      });
    }

    test('arms the reminder from the same derivation as the register', () async {
      await withClock(Clock.fixed(now), run);

      expect(reminders.cleared, isEmpty);
      final armed = reminders.armed.single;
      expect(armed.relationshipId, relationshipId);
      // The register and the alarm must agree about the due day, or the banner
      // and the notification would nudge on different dates.
      expect(armed.derivation.dueDayUtc, writtenRegister()!.dueAt);
      expect(armed.derivation.dueDayKey, '2026-08-08');
    });

    test('arms only after the agent transaction has committed', () async {
      await withClock(Clock.fixed(now), run);

      // The reminder row lives in notifications.sqlite behind its own
      // vector-clock scope and outbox enqueue; running it inside the agent
      // database's transaction zone would buffer its sync messages against an
      // unrelated commit.
      //
      // Asserting `events.last == 'arm'` would NOT catch that: the shared
      // mock runs the transaction body inline, so an arm moved inside it
      // still lands last. The begin/commit markers are what make the two
      // positions distinguishable.
      expect(events, contains('tx:commit'));
      expect(
        events.indexOf('arm'),
        greaterThan(events.lastIndexOf('tx:commit')),
      );
      // ...and the register really was written inside that transaction, so the
      // assertion above is comparing against a boundary that means something.
      final register = events.indexWhere(
        (e) => e.startsWith('upsert:') && e.contains('RelationshipHealth'),
      );
      expect(register, greaterThan(events.indexOf('tx:begin')));
      expect(register, lessThan(events.lastIndexOf('tx:commit')));
    });

    test(
      'a person who stops being eligible has their alarm cancelled',
      () async {
        // Un-marking important, going dormant or being deleted all withdraw
        // consent. An alarm armed weeks ago would otherwise still fire.
        final ineligible = <String, RelationshipEntry>{
          'not important': relationship(important: false),
          'dormant': relationship(
            status: RelationshipStatus.dormant(
              id: 'status-1',
              createdAt: testDate,
              utcOffset: 0,
            ),
          ),
          'deleted': relationship(deletedAt: testDate),
        };

        for (final entry in ineligible.entries) {
          reminders.reset();
          when(
            () => relationshipRepository.getRelationshipByIdUnfiltered(
              relationshipId,
            ),
          ).thenAnswer((_) async => entry.value);

          await withClock(Clock.fixed(now), run);

          expect(reminders.cleared, [relationshipId], reason: entry.key);
          expect(reminders.armed, isEmpty, reason: entry.key);
        }
      },
    );

    test('a relationship that no longer resolves is cleared too', () async {
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer((_) async => null);

      await withClock(Clock.fixed(now), run);

      expect(reminders.cleared, [relationshipId]);
      expect(reminders.armed, isEmpty);
    });

    test('an agent with no link touches neither path', () async {
      when(
        () => repository.getLinksFrom(
          agentId,
          type: AgentLinkTypes.agentRelationship,
        ),
      ).thenAnswer((_) async => []);

      await withClock(Clock.fixed(now), run);

      expect(reminders.armed, isEmpty);
      expect(reminders.cleared, isEmpty);
    });

    test('a wake still succeeds when the sink is not wired at all', () async {
      // Reminders are optional: hosts without a notification stack, and every
      // test that does not care, pass null.
      final bare = RelationshipAgentPhaseA(
        repository: repository,
        syncService: syncService,
        relationshipRepository: relationshipRepository,
      );

      final result = await withClock(
        Clock.fixed(now),
        () => bare.execute(
          agentIdentity: identity(),
          runKey: 'run-1',
          triggerTokens: const {},
          threadId: 'thread-1',
        ),
      );

      expect(result.success, isTrue);
      expect(writtenRegister(), isNotNull);
    });
  });

  _registerRelationshipCadenceConformance();
}

/// [MockAgentSyncService] with the transaction boundary made observable.
///
/// The shared mock runs the transaction body inline, which leaves "inside the
/// transaction" and "just after it" indistinguishable in a plain call log — an
/// ordering assertion against it passes whichever side the call is on. These
/// markers are what give that assertion teeth.
class _TransactionRecordingSyncService extends MockAgentSyncService {
  new(this._events);

  final List<String> _events;

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) async {
    _events.add('tx:begin');
    try {
      return await action();
    } finally {
      _events.add('tx:commit');
    }
  }
}

/// Records what Phase A projected onto the reminder layer, and when.
///
/// A hand-rolled fake rather than a mock: the assertions here are about call
/// *ordering* relative to the agent transaction, which a shared `events` list
/// expresses directly.
class _RecordingReminderSink implements RelationshipReminderSink {
  new(this._events);

  final List<String> _events;
  final List<
    ({String relationshipId, RelationshipCadenceDerivation derivation})
  >
  armed = [];
  final List<String> cleared = [];

  void reset() {
    armed.clear();
    cleared.clear();
    _events.clear();
  }

  @override
  Future<void> arm({
    required RelationshipEntry subject,
    required RelationshipCadenceDerivation derivation,
  }) async {
    armed.add((relationshipId: subject.meta.id, derivation: derivation));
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
  Future<void> clearFor(String relationshipId) async {
    cleared.add(relationshipId);
    _events.add('clear');
  }
}
