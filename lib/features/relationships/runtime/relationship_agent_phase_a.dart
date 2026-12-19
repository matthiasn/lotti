import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/notification_producer.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/relationships/model/relationship_calendar.dart';
import 'package:lotti/features/relationships/model/relationship_meetings.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart'
    show checkInTranscriptTimeout;
import 'package:lotti/utils/stored_instant.dart';

/// Local hour at which the daily cadence tick fires — offset from the goal
/// tick (`goalCadenceHour` is 6) so the two families never wake as one
/// morning burst.
const relationshipCadenceHour = 7;

/// The cadence applied when `RelationshipData.checkInCadenceDays` is unset
/// (ADR 0039 Decision 2).
const relationshipDefaultCadenceDays = 30;

/// The interval an enrolled person's reminders run on: the stored one, or
/// [relationshipDefaultCadenceDays] when none is stored. The one place that
/// substitution is written down — the deterministic tier schedules from it,
/// and every "how often" control shows and saves it, so the screen can
/// never disagree with the schedule.
int relationshipShownCadenceDays(int? stored) =>
    stored ?? relationshipDefaultCadenceDays;

/// One deterministic derivation of the cadence facts — shared by
/// [RelationshipAgentPhaseA.execute] (which persists the register and arms
/// the escalation from it) and, in Phase 5, by the LLM tier's facts
/// renderer, so the two tiers can never disagree about what a wake is
/// about.
typedef RelationshipCadenceDerivation = ({
  RelationshipCadenceStatus status,
  RelationshipCadenceStatus? previousStatus,
  int cadenceDays,

  /// The instant the cadence counts from, in UTC: the newest contact's
  /// `dateFrom` — a check-in, or a meeting that happened (ADR 0200) — or the
  /// person's own when there is none, rebuilt from the
  /// stored components and the entry's `utcOffset`
  /// ([storedInstant]) so every device derives the same instant
  /// — see the normalization note in `deriveCadenceFacts`. The same on
  /// every device, but not always the instant the writer meant: the offset
  /// is the entry's latest stamp's (`updateMetadata`), so a touch from
  /// another zone moves this by the zones' difference, once, everywhere.
  /// The register carries it; nothing names a day from it — a day is
  /// [lastCheckInDay], which the offset cannot move.
  DateTime referenceAt,

  /// The newest check-in's instant, in UTC, read like [referenceAt]; null
  /// when there is no check-in.
  DateTime? lastCheckInAt,

  /// The newest check-in's calendar day, as a midnight-UTC day key: the day
  /// its stored `dateFrom` components name ([relationshipCalendarDay]), the
  /// day the writer saw, from which [dueDayUtc] counts. Exact on every
  /// device whatever offset sits beside the entry, so this — never
  /// [lastCheckInAt] — is what a reader names a day from. Null when there is
  /// no check-in.
  DateTime? lastCheckInDay,

  /// When the evidence last changed, as a UTC instant: the newest
  /// `updatedAt` among the person's check-ins and the rest of their timeline
  /// (ADR 0138), reconstructed from its stored
  /// wall-clock value and the entry's own `utcOffset`
  /// ([storedInstant]) so every device derives the same instant.
  /// Null when there is no evidence. A check-in is saved again whenever it gains an
  /// entry or one of its recordings or photos is described, so this moves
  /// for a backdated check-in, a second one on the same day, and a
  /// transcript arriving after the check-in was saved — none of which move
  /// [lastCheckInAt].
  DateTime? lastEvidenceAt,

  /// [lastEvidenceAt]'s identity for the refresh episode: its stored date and
  /// time components ([relationshipEvidenceKey]), which every device reads
  /// identically whatever its zone.
  String? lastEvidenceKey,

  /// The calendar day the cadence lapses, as a midnight-UTC day key: the
  /// newest contact's day on the writer's own calendar
  /// ([relationshipCalendarDay]) plus [cadenceDays]. Zone-free by
  /// construction — it is the episode key every device must agree on (see
  /// `deriveCadenceFacts`).
  DateTime dueDayUtc,

  /// The workspace-key day component (`2026-08-16`) of [dueDayUtc].
  String dueDayKey,
});

/// The OS-reminder seam (ADR 0039, plan v2 phase 8): the shared producer
/// contract, bound to this kind's subject and verdict.
///
/// Named here, next to the derivation it consumes, so the dependency runs one
/// way: `RelationshipReminderService` implements this and imports Phase A,
/// while Phase A stays unaware of `features/notifications` entirely — the
/// contract itself lives in `lib/classes` (ADR 0072). Phase A decides *when*
/// a person is due; what that means for the OS notification layer is not its
/// concern. `arm` is called only for a person who passed the eligibility
/// gate; `clearFor` for one who should no longer be nudged.
typedef RelationshipReminderSink =
    NotificationEpisodeSink<RelationshipEntry, RelationshipCadenceDerivation>;

/// Phase A of the relationship-agent wake (ADR 0059 Decision 2, the
/// ADR 0054 deterministic tier): model-free, idempotent, €0 — the tier that
/// runs on every tick, on every device.
///
/// One execution: resolve the watched relationship via the agent link →
/// stop for good when the person is gone → re-arm the daily cadence tick →
/// gate on eligibility (`important`, `active` — the ADR 0039 consent rule) →
/// derive the cadence facts → recompute the ONE `relationshipHealth`
/// register row → arm the per-episode, lease-elected escalation when the
/// cadence NEWLY lapsed. Every write is skipped when it would change
/// nothing, so an uneventful tick is a true no-write no-op.
class RelationshipAgentPhaseA {
  const new({
    required this._repository,
    required this._syncService,
    required this._relationshipRepository,
    this._onEscalationArmed,
    this._reminders,
  });

  final AgentRepository _repository;
  final AgentSyncService _syncService;
  final RelationshipRepository _relationshipRepository;

  /// The OS-reminder projection of the cadence verdict, or null where
  /// reminders are not wired (tests, and any host without a notification
  /// stack). Every call is best-effort by contract.
  final RelationshipReminderSink? _reminders;

  /// Nudges the scheduled-wake manager after an escalation is armed, so a
  /// local transition is processed promptly instead of waiting out the
  /// hourly poll. Sync-received records still ride the poll (by design).
  final void Function()? _onEscalationArmed;

  /// The `AgentWakeRunner`-shaped entry point.
  Future<WakeResult> execute({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
  }) async {
    final agentId = agentIdentity.agentId;
    final now = clock.now();

    final relationshipId = await watchedRelationshipId(agentId);
    if (relationshipId == null) {
      // No link yet: creation writes the link before the first wake can
      // fire, so this is a benign race, not an error.
      return const WakeResult(success: true);
    }

    // Unfiltered: a private person's agent must derive the same register on
    // every device, whatever each one's private-entry display preference is.
    final relationship = await _relationshipRepository
        .getRelationshipByIdUnfiltered(relationshipId);
    if (relationship == null || relationship.meta.deletedAt != null) {
      // Terminal: the person is gone. Re-arming here would keep the orphaned
      // agent waking forever when the teardown never ran — a delete through
      // the generic journal path, or one whose best-effort agent leg failed.
      // `RelationshipRuntimeMaintenance.beforeWakeScan` reaps the identity.
      //
      // The OS alarm is retracted here as well, not only on the delete
      // surfaces: this wake may be the only code that ever notices a failed
      // teardown leg, and an alarm armed weeks ago would otherwise still
      // fire, naming someone the user deleted. Best-effort and idempotent.
      await _reminders?.clearFor(relationshipId);
      return const WakeResult(success: true);
    }

    await _rearmCadence(agentId, now);

    if (!relationship.data.important ||
        relationship.data.status is! RelationshipActive) {
      // Not tracked: `important` is the single consent switch for
      // proactive behavior, and dormant/archived people are deliberately
      // excluded (ADR 0039 Decision 2). The cadence tick above keeps
      // checking, so flipping the switch needs no re-wiring.
      //
      // Withdrawing consent has to reach the banner already on the dock,
      // though. The render side filters on the agent and the person
      // existing, not on eligibility, and the sweep below is downstream of
      // this return — so without this a banner kept nudging about someone
      // the user had just un-marked, until its own staleAt ran out.
      await _retireNudgesOnIneligibility(agentId, now);
      // Withdrawing consent has to reach the OS too: an alarm armed while
      // the person was important would otherwise still fire days after the
      // user un-marked or archived them.
      await _reminders?.clearFor(relationshipId);
      return const WakeResult(success: true);
    }

    final derivation = await deriveCadenceFacts(
      agentId: agentId,
      relationship: relationship,
      now: now,
    );

    // The briefing is stale when evidence arrived after it was written —
    // one of the escalation facts (ADR 0059 Decision 2: "check-in saved
    // since last report"). Per-episode idempotence bounds this to one
    // briefing per due day: each check-in moves the due day, minting a
    // fresh episode.
    final report = await _repository.getLatestReport(
      agentId,
      AgentReportScopes.current,
    );
    final reportStale = relationshipEvidenceNewerThan(derivation, report);

    // Whether this tick armed a NEW escalation record. Read after the
    // transaction: the nudge below must not fire from inside it.
    var armed = false;
    await _syncService.runInTransaction(() async {
      await _sweepNudges(agentId, derivation, now);
      await _upsertRegister(
        agentId: agentId,
        relationshipId: relationshipId,
        derivation: derivation,
        now: now,
      );
      final newlyDue =
          derivation.status == RelationshipCadenceStatus.due &&
          derivation.previousStatus != RelationshipCadenceStatus.due;
      if (newlyDue) {
        // Per-episode idempotence is the deliberate anti-nag ceiling
        // (ADR 0039): one escalation — one briefing, at most one banner —
        // per due day. An ignored banner expires and the agent stays quiet
        // until a check-in moves the due day and mints a fresh episode.
        armed = await _armEscalation(
          relationshipEscalationWake(agentId, derivation, updatedAt: now),
        );
      } else if (reportStale) {
        // A lapse escalation regenerates the briefing anyway, so the
        // refresh episode arms only when no lapse is arming this tick. Its
        // own episode key: consuming the lapse key early would let
        // per-episode idempotence suppress the real lapse escalation.
        armed = await _armEscalation(
          relationshipReportRefreshEscalationWake(
            agentId,
            derivation,
            updatedAt: now,
            notBefore: await _pendingTranscriptDeadline(
              relationshipId,
              since: report?.createdAt,
            ),
          ),
        );
      }
    });

    // Deliberately AFTER the transaction, not inside it. The nudge starts an
    // un-awaited scan pass on the scheduled-wake manager, and a pass started
    // inside this zone would have every one of its agent-database queries
    // routed by drift to THIS transaction's executor — which is closed by the
    // time the pass reaches them. That is the "transaction was used after
    // being closed" StateError burst across every before-scan maintenance
    // hook, not a database fault. The record is durable once the transaction
    // has committed, so nudging afterwards is also the correct ordering.
    if (armed) _onEscalationArmed?.call();

    // Deliberately AFTER the transaction, not inside it. The reminder row
    // lives in `notifications.sqlite` behind its own vector-clock scope and
    // outbox enqueue; running that inside the agent database's transaction
    // zone would buffer a notification's sync messages against the commit of
    // an unrelated store. The reminder is a projection of state this
    // transaction just made durable, so deriving it afterwards is also the
    // correct ordering.
    await _reminders?.arm(subject: relationship, derivation: derivation);

    return const WakeResult(success: true);
  }

  /// Retires every still-active banner for a person who is no longer
  /// eligible — un-marked as important, moved to dormant/archived, or
  /// deleted.
  ///
  /// Retire rather than expire: expiry is the clock's verdict on a banner
  /// that outlived its deadline, and this is the user's verdict on the
  /// person. Runs in its own transaction because the eligible path's
  /// transaction is never reached from here.
  Future<void> _retireNudgesOnIneligibility(
    String agentId,
    DateTime now,
  ) async {
    final nudges =
        (await _repository.getEntitiesByAgentId(
          agentId,
          type: AgentEntityTypes.relationshipNudge,
        )).whereType<RelationshipNudgeEntity>().where(
          (nudge) =>
              nudge.deletedAt == null && nudge.status == NudgeStatus.active,
        );
    if (nudges.isEmpty) return;

    await _syncService.runInTransaction(() async {
      for (final nudge in nudges) {
        await _syncService.upsertEntity(
          nudge.copyWith(
            status: NudgeStatus.retired,
            retiredAt: now.toUtc(),
            updatedAt: now,
          ),
        );
      }
    });
  }

  /// Deterministic banner maintenance (the goal Phase A sweep, ADR 0055):
  /// an active banner past its staleAt is terminally EXPIRED (the
  /// render-side filter already hides it, but the row must record the
  /// clock's verdict or every later wake re-reads it as live), and when
  /// the cadence is satisfied again — a check-in landed — the agent
  /// RETIRES its still-active banners rather than letting an obsolete
  /// "check in" chide run out its deadline. Idempotent; read and write in
  /// the caller's transaction so a concurrent dismissal is never clobbered.
  Future<void> _sweepNudges(
    String agentId,
    RelationshipCadenceDerivation derivation,
    DateTime now,
  ) async {
    final nudges = (await _repository.getEntitiesByAgentId(
      agentId,
      type: AgentEntityTypes.relationshipNudge,
    )).whereType<RelationshipNudgeEntity>();
    for (final nudge in nudges) {
      if (nudge.deletedAt != null || nudge.status != NudgeStatus.active) {
        continue;
      }
      final staleAt = nudge.staleAt;
      if (staleAt != null && !staleAt.isAfter(now)) {
        await _syncService.upsertEntity(
          nudge.copyWith(
            status: NudgeStatus.expired,
            // The deterministic deadline, not this device's wall clock —
            // concurrent sweeps converge (terminal dominance does the rest).
            expiredAt: staleAt.toUtc(),
            updatedAt: now,
          ),
        );
      } else if (derivation.status == RelationshipCadenceStatus.ok) {
        await _syncService.upsertEntity(
          nudge.copyWith(
            status: NudgeStatus.retired,
            retiredAt: now.toUtc(),
            updatedAt: now,
          ),
        );
      }
    }
  }

  /// The relationship this agent watches, via its `agentRelationship` link.
  Future<String?> watchedRelationshipId(String agentId) async {
    final links = await _repository.getLinksFrom(
      agentId,
      type: AgentLinkTypes.agentRelationship,
    );
    return links.isEmpty ? null : links.first.toId;
  }

  /// One deterministic derivation pass over the journal-side truth.
  ///
  /// The check-in read is deliberately NOT display-filtered: a private
  /// check-in still resets the cadence, both because hiding an entry is a
  /// display preference (not a request to be nagged) and because devices
  /// with different display settings must converge on the same register.
  ///
  /// Every stored time is read the way [relationshipCalendarDay] and
  /// [storedInstant] read it, for the same convergence reason —
  /// see the comment on the due-day arithmetic below.
  Future<RelationshipCadenceDerivation> deriveCadenceFacts({
    required String agentId,
    required RelationshipEntry relationship,
    required DateTime now,
  }) async {
    final checkIns = await _relationshipRepository
        .getAllCheckInsForRelationship(relationship.meta.id);
    CheckInEntry? newest;
    DateTime? lastEvidenceAt;
    String? lastEvidenceKey;
    for (final checkIn in checkIns) {
      // The newest by `dateFrom` as stored: every check-in a device holds
      // parses in that device's one zone, so this is the order of the
      // stored components, the same on every device.
      if (newest == null ||
          checkIn.meta.dateFrom.isAfter(newest.meta.dateFrom)) {
        newest = checkIn;
      }
      final changed = storedInstant(
        checkIn.meta.updatedAt,
        checkIn.meta.utcOffset,
      );
      if (lastEvidenceAt == null || changed.isAfter(lastEvidenceAt)) {
        lastEvidenceAt = changed;
        lastEvidenceKey = relationshipEvidenceKey(checkIn.meta.updatedAt);
      }
    }
    // A note, voice note, photo or meeting on the person's timeline is
    // evidence the briefing reads too (ADR 0138 decision 6): writing or
    // editing one moves the watermark exactly as a touched check-in does.
    // Of these only a meeting that happened is contact (ADR 0200), below.
    final timelineEntries = await _relationshipRepository.getAllTimelineEntries(
      relationship.meta.id,
    );
    for (final entry in timelineEntries) {
      final changed = storedInstant(
        entry.meta.updatedAt,
        entry.meta.utcOffset,
      );
      if (lastEvidenceAt == null || changed.isAfter(lastEvidenceAt)) {
        lastEvidenceAt = changed;
        lastEvidenceKey = relationshipEvidenceKey(entry.meta.updatedAt);
      }
    }
    // Putting an older note on the timeline, or taking an entry off it,
    // changes what the briefing reads without touching any entry: the link
    // write is the change.
    final linksChangedAt = await _relationshipRepository
        .getTimelineLinksChangedAt(relationship.meta.id);
    if (linksChangedAt != null) {
      final changed = linksChangedAt.toUtc();
      if (lastEvidenceAt == null || changed.isAfter(lastEvidenceAt)) {
        lastEvidenceAt = changed;
        lastEvidenceKey = relationshipEvidenceKey(linksChangedAt);
      }
    }
    // Baseline: the newest contact — a check-in, or a meeting with the
    // person that has begun and took place (ADR 0200), whichever is later
    // by its stored `dateFrom`, as check-ins are compared above — or
    // tracking start (ADR 0039 — the first reminder fires one cadence after
    // marking, never suppressed waiting for a first check-in). The person's
    // own `dateFrom` stands in for the tracking start; the plan's R-10 asks
    // whether `importantSince` should instead.
    final meeting = relationshipLastMeeting(timelineEntries, now)?.meta;
    final contact =
        meeting != null &&
            (newest == null || meeting.dateFrom.isAfter(newest.meta.dateFrom))
        ? meeting
        : newest?.meta;
    final reference = contact ?? relationship.meta;
    final cadenceDays = relationshipShownCadenceDays(
      relationship.data.checkInCadenceDays,
    );

    // The due day is the reference's calendar day plus the cadence — the
    // day the writer saw on their own calendar, read off the stored
    // components (`relationshipCalendarDay`), never through `.toUtc()`,
    // which parses the components in THIS device's zone and so names a
    // different day east and west of the writer for a check-in near
    // midnight. The due day IS the episode key: two devices deriving a
    // different one is not cosmetic — `_upsertRegister` sees a changed
    // `dueAt` on every sync and the two rewrite the register at each other
    // for as long as that check-in is the newest, while
    // `relationshipEscalationWake` mints one episode per zone and pays for
    // the same lapse twice (`specs/tla/RelationshipCadence.tla`,
    // `DayFromWallClock`). Component arithmetic, never Duration math: day
    // keys have no DST, so `day + cadenceDays` is exactly that many days
    // later. The lapse is detected at UTC midnight of the due day
    // (`GoalWindow.dayUtc(now.toUtc())`) — one instant for every device,
    // which is what keeps the register's status convergent.
    final dueDayUtc = relationshipDueDay(reference.dateFrom, cadenceDays);
    final status = GoalWindow.dayUtc(now.toUtc()).isBefore(dueDayUtc)
        ? RelationshipCadenceStatus.ok
        : RelationshipCadenceStatus.due;

    final existing = await _repository.getEntity(relationshipHealthId(agentId));
    // UTC instants, normalized HERE rather than at the write site: the
    // register row rides sync, and a local instant serializes without an
    // offset (`toIso8601String` drops the zone), so a peer would parse a
    // shifted instant. The instants are the ones the writers meant,
    // rebuilt from the stored components and each entry's own `utcOffset`
    // (`storedInstant`) rather than `.toUtc()`, so every device
    // derives the same values and `_upsertRegister`'s unchanged-check
    // compares like against like — a round-tripped row and a fresh
    // derivation carry the same instants and the same isUtc flag.
    return (
      status: status,
      previousStatus: existing is RelationshipHealthEntity
          ? existing.status
          : null,
      cadenceDays: cadenceDays,
      referenceAt: storedInstant(
        reference.dateFrom,
        reference.utcOffset,
      ),
      lastCheckInAt: newest == null
          ? null
          : storedInstant(
              newest.meta.dateFrom,
              newest.meta.utcOffset,
            ),
      lastCheckInDay: newest == null
          ? null
          : relationshipCalendarDay(newest.meta.dateFrom),
      lastEvidenceAt: lastEvidenceAt,
      lastEvidenceKey: lastEvidenceKey,
      dueDayUtc: dueDayUtc,
      dueDayKey: const GoalWindow.day().periodKey(dueDayUtc),
    );
  }

  /// Recompute-never-accumulate: the ONE register row is rewritten
  /// wholesale, so N devices deriving the same facts converge on identical
  /// content — and an unchanged derivation writes nothing at all.
  Future<void> _upsertRegister({
    required String agentId,
    required String relationshipId,
    required RelationshipCadenceDerivation derivation,
    required DateTime now,
  }) async {
    final id = relationshipHealthId(agentId);
    final existing = await _repository.getEntity(id);
    final current = existing is RelationshipHealthEntity ? existing : null;
    final unchanged =
        current != null &&
        current.deletedAt == null &&
        current.relationshipId == relationshipId &&
        current.status == derivation.status &&
        current.cadenceDays == derivation.cadenceDays &&
        current.referenceAt == derivation.referenceAt &&
        current.dueAt == derivation.dueDayUtc &&
        current.lastCheckInAt == derivation.lastCheckInAt;
    if (unchanged) return;
    await _syncService.upsertEntity(
      AgentDomainEntity.relationshipHealth(
        id: id,
        agentId: agentId,
        relationshipId: relationshipId,
        status: derivation.status,
        cadenceDays: derivation.cadenceDays,
        referenceAt: derivation.referenceAt,
        dueAt: derivation.dueDayUtc,
        createdAt: current?.createdAt ?? now,
        updatedAt: now,
        // Carry the row we read: dropping it would make this recompute
        // causally CONCURRENT with the peer value it is based on, letting
        // wall-clock LWW revert fresh state.
        vectorClock: current?.vectorClock,
        lastCheckInAt: derivation.lastCheckInAt,
      ),
    );
  }

  /// Recurrence by re-arm: every run schedules the next cadence tick (and
  /// `RelationshipRuntimeMaintenance.beforeWakeScan` self-heals a missing
  /// record). Skipped when the pending record already targets the same
  /// instant, so an uneventful tick stays write-free.
  Future<void> _rearmCadence(String agentId, DateTime now) async {
    final next = relationshipCadenceWake(agentId, now);
    final existing = await _repository.getEntity(next.id);
    if (existing is ScheduledWakeEntity &&
        existing.status == ScheduledWakeStatus.pending &&
        existing.scheduledAt == (next as ScheduledWakeEntity).scheduledAt) {
      return;
    }
    await _syncService.upsertEntity(next);
  }

  /// An escalation is a scheduled wake due immediately: the manager's lease
  /// election guarantees exactly one device runs it, and an armer that
  /// dies is picked up remotely within the hourly poll (ADR 0054). The
  /// per-episode id makes arming idempotent — a consumed episode is never
  /// re-armed by a later tick of the same episode. Returns whether a new
  /// record was written.
  /// The latest instant a recording in a check-in changed since [since] may
  /// still be waiting for its transcript, or null when none is.
  ///
  /// A refresh armed while words are still arriving would brief on a
  /// check-in that says nothing yet — the "agent looks broken" failure — so
  /// the refresh waits for the transcript, or for its timeout when it never
  /// comes. A transcript that does land saves the check-in again, which
  /// mints a new, earlier-due refresh; this one then finds the briefing
  /// fresh and ends at €0. The timeout counts from the recording's
  /// `createdAt`, read through the offset of the entry's latest stamp:
  /// exact until a wordless recording is touched from another zone, which
  /// moves the deadline by the zones' difference — a bound on the wait,
  /// the same on every device, not a disagreement.
  Future<DateTime?> _pendingTranscriptDeadline(
    String relationshipId, {
    required DateTime? since,
  }) async {
    final changed = [
      for (final checkIn
          in await _relationshipRepository.getAllCheckInsForRelationship(
            relationshipId,
          ))
        if (since == null ||
            storedInstant(
              checkIn.meta.updatedAt,
              checkIn.meta.utcOffset,
            ).isAfter(since))
          checkIn.id,
    ];
    if (changed.isEmpty) return null;
    final entries = await _relationshipRepository.getAllEntriesForCheckIns(
      changed.toSet(),
    );
    DateTime? deadline;
    for (final entry in entries.values.expand((e) => e)) {
      if (entry is! JournalAudio) continue;
      final words = entry.entryText?.plainText.trim() ?? '';
      if (words.isNotEmpty) continue;
      final until = storedInstant(
        entry.meta.createdAt,
        entry.meta.utcOffset,
      ).add(checkInTranscriptTimeout);
      if (deadline == null || until.isAfter(deadline)) deadline = until;
    }
    return deadline;
  }

  Future<bool> _armEscalation(AgentDomainEntity wake) async {
    if (await _repository.getEntity(wake.id) != null) return false;
    await _syncService.upsertEntity(wake);
    return true;
  }
}

/// The next cadence tick for [agentId] as of [now]: today at
/// [relationshipCadenceHour] local if still ahead, else tomorrow.
/// Deterministic id → re-arming overwrites (LWW) instead of accumulating.
///
/// The deadline is written in UTC. The record syncs, and a local 07:00
/// serialized without an offset is read as 07:00 in every zone, so the one
/// shared record named a different instant on every device and each tick
/// rewrote it in its own zone. As an instant it is the same everywhere:
/// concurrent re-arms are decided by the later deadline, and a causal
/// re-arm by whichever device ran the tick replaces it with that device's
/// own 07:00 — so the one deadline may move between zones, and a day may
/// see a tick from each. Harmless: the tick is free, and the escalation it
/// arms is keyed by episode, so a second tick of the same day arms nothing
/// twice. Which hour the €0 tick runs at does not matter; that every
/// device reads one deadline alike does.
AgentDomainEntity relationshipCadenceWake(String agentId, DateTime now) {
  final today = DateTime(now.year, now.month, now.day, relationshipCadenceHour);
  // Calendar components, not a Duration: adding 24 elapsed hours across a
  // DST transition would shift the fixed local cadence hour.
  final next = now.isBefore(today)
      ? today
      : DateTime(now.year, now.month, now.day + 1, relationshipCadenceHour);
  return AgentDomainEntity.scheduledWake(
    id: scheduledWakeRecordId(
      agentId,
      workspaceKey: relationshipCadenceWorkspaceKey,
    ),
    agentId: agentId,
    scheduledAt: next.toUtc(),
    status: ScheduledWakeStatus.pending,
    reason: WakeReason.scheduled.name,
    updatedAt: now,
    vectorClock: null,
    workspaceKey: relationshipCadenceWorkspaceKey,
  );
}

/// The cadence-lapse escalation wake, due immediately, scoped to its
/// episode.
///
/// The deadline is DERIVED FROM THE EPISODE (the due day's UTC key), not
/// from the arming instant: every device arming the same logical
/// `(agentId, dueDayKey)` escalation must write an identical deadline, or
/// the scheduled-wake resolver would let a partitioned peer's later copy
/// resurrect an escalation another device already consumed (the goal
/// precedent). Armed only on the newly-due transition, so the due day is
/// never in the future and the wake is immediately due — a stale briefing
/// inside the cadence arms [relationshipReportRefreshEscalationWake]
/// instead.
AgentDomainEntity relationshipEscalationWake(
  String agentId,
  RelationshipCadenceDerivation derivation, {
  required DateTime updatedAt,
}) => AgentDomainEntity.scheduledWake(
  id: scheduledWakeRecordId(
    agentId,
    workspaceKey: relationshipEscalationWorkspaceKey(derivation.dueDayKey),
  ),
  agentId: agentId,
  scheduledAt: derivation.dueDayUtc,
  status: ScheduledWakeStatus.pending,
  reason: WakeReason.scheduled.name,
  updatedAt: updatedAt,
  vectorClock: null,
  workspaceKey: relationshipEscalationWorkspaceKey(derivation.dueDayKey),
  // The workspace key doubles as a trigger token: the runner signature
  // carries no workspaceKey, so this token is how the wake router will
  // enter the LLM tier (Phase 5). The baseline token carries the
  // PRE-transition status — Phase A's own register write hides it from
  // any later re-derivation.
  triggerTokens: [
    relationshipEscalationWorkspaceKey(derivation.dueDayKey),
    if (derivation.previousStatus != null)
      relationshipEscalationBaselineToken(derivation.previousStatus!.name),
  ],
);

/// The report-refresh escalation wake — armed when a check-in landed after
/// the current briefing was written (ADR 0059 Decision 2's "check-in saved
/// since the last report" fact), due immediately.
///
/// The deadline is the newest evidence's own instant plus
/// [relationshipEvidenceSettle]: synced journal truth, so every device
/// arming for the same evidence writes an identical deadline (the same
/// resolver argument as the lapse episode's due-day deadline).
///
/// The episode key is that instant, not its day: each change arms its own
/// episode, and the settle window is what bounds the spend — evidence that
/// lands inside it re-arms a later-settling episode and supersedes this one
/// (see [relationshipRefreshSuperseded]), so a burst is briefed once. This
/// block used to claim the key was scoped to the check-in's UTC day and
/// bounded the spend to one refresh per day; it has not worked that way
/// since the settle window replaced it.
AgentDomainEntity relationshipReportRefreshEscalationWake(
  String agentId,
  RelationshipCadenceDerivation derivation, {
  required DateTime updatedAt,
  DateTime? notBefore,
}) {
  final workspaceKey = relationshipReportRefreshEscalationWorkspaceKey(
    derivation.lastEvidenceKey!,
  );
  final settled = derivation.lastEvidenceAt!.add(relationshipEvidenceSettle);
  return AgentDomainEntity.scheduledWake(
    id: scheduledWakeRecordId(agentId, workspaceKey: workspaceKey),
    agentId: agentId,
    scheduledAt: notBefore != null && notBefore.isAfter(settled)
        ? notBefore.toUtc()
        : settled,
    status: ScheduledWakeStatus.pending,
    reason: WakeReason.scheduled.name,
    updatedAt: updatedAt,
    vectorClock: null,
    workspaceKey: workspaceKey,
    triggerTokens: [
      workspaceKey,
      if (derivation.previousStatus != null)
        relationshipEscalationBaselineToken(derivation.previousStatus!.name),
    ],
  );
}

/// How long a refresh waits after the evidence last changed, so a burst —
/// a dictation, then a photo, then a comment — is briefed once rather than
/// three times.
///
/// Two minutes, matching `WakeOrchestrator.throttleWindow`, which defers a
/// subscription-triggered wake by exactly this much and for exactly this
/// reason ("allowing bursty edits to coalesce"). A refresh is a *scheduled*
/// wake and so bypasses that gate, which is why it needs its own — and why
/// the two should agree rather than each pick a number. Thirty seconds was
/// too short to be the thing it claims to be: opening the picker and
/// choosing a photo outlasts it, so adding a photo to a check-in just
/// written bought a second briefing.
///
/// The cost is that a briefing lands up to two minutes after the last thing
/// the user logged, with the card reading *out of date* until it does.
const relationshipEvidenceSettle = Duration(seconds: 120);

/// Whether [derivation]'s evidence changed after [report] was written (or
/// there is evidence and no report yet) — the "briefing is stale" fact both
/// tiers read.
bool relationshipEvidenceNewerThan(
  RelationshipCadenceDerivation derivation,
  AgentReportEntity? report,
) {
  final evidenceAt = derivation.lastEvidenceAt;
  return evidenceAt != null &&
      (report == null || evidenceAt.isAfter(report.createdAt));
}

/// The refresh episode's key component for evidence that changed at
/// [evidenceAt]: its stored date and time to the millisecond, from the
/// components rather than the instant, so every device arming for the same
/// synced evidence writes the identical record whatever its time zone. Each
/// distinct change is its own episode — at most one briefing per change.
String relationshipEvidenceKey(DateTime evidenceAt) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${evidenceAt.year}${two(evidenceAt.month)}${two(evidenceAt.day)}'
      'T${two(evidenceAt.hour)}${two(evidenceAt.minute)}'
      '${two(evidenceAt.second)}'
      '${evidenceAt.millisecond.toString().padLeft(3, '0')}'
      '${evidenceAt.isUtc ? 'Z' : ''}';
}

/// Whether the refresh episode a wake was armed for, [escalationKey] (the
/// part after `relationship-escalation:`), has been overtaken by newer
/// evidence. A later change arms its own, later-settling episode, so the
/// earlier one must end at €0 rather than brief twice — the settle delay
/// only coalesces a burst if the overtaken wakes stand down.
bool relationshipRefreshSuperseded(
  String? escalationKey,
  RelationshipCadenceDerivation derivation,
) {
  const prefix = 'refresh-';
  if (escalationKey == null || !escalationKey.startsWith(prefix)) {
    return false;
  }
  final current = derivation.lastEvidenceKey;
  return current != null && escalationKey.substring(prefix.length) != current;
}
