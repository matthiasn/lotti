import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/matrix/pipeline/matrix_event_classifier.dart';
import 'package:lotti/features/sync/matrix/sync_event_trust.dart';
import 'package:lotti/features/sync/queue/inbound_queue_models.dart';
import 'package:lotti/features/sync/queue/inbound_queue_resurrection.dart';
import 'package:lotti/features/sync/queue/queue_depth_emitter.dart';
import 'package:lotti/features/sync/queue/queue_marker_advancer.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/matrix.dart';

export 'package:lotti/database/sync_db.dart' show InboundEventProducer;
export 'package:lotti/features/sync/queue/inbound_queue_models.dart';

const _logSubEnqueue = 'queue.enqueue';
const _logSubCommit = 'queue.commit';
const _logSubRetry = 'queue.retry';
const _logSubSkip = 'queue.skip';
const _logSubPrune = 'queue.prune';
const _peekableStatusPredicate = "status IN ('enqueued', 'retrying', 'leased')";
const _depthStatusPredicate =
    "status IN ('enqueued', 'leased', 'retrying', 'abandoned')";

/// Durable inbound queue for Matrix sync events. See §3 of
/// `docs/sync/2026-04-21_inbound_event_queue_implementation_plan.md`.
class InboundQueue {
  new({
    required this._db,
    required this._logging,
    required this._trust,
    Duration? leaseDuration,
  }) : _leaseDuration = leaseDuration ?? SyncTuning.inboundWorkerLeaseDuration;

  final SyncDatabase _db;
  final DomainLogger _logging;

  /// Admits only payloads encrypted by a device this one shares keys with
  /// (F8). Every producer reaches the queue through [enqueueBatch], so no
  /// path can apply an untrusted event.
  final SyncEventTrust _trust;
  final Duration _leaseDuration;

  late final QueueDepthEmitter _depthEmitter = QueueDepthEmitter(
    loadStats: _depthStats,
  );

  late final QueueMarkerAdvancer _markerAdvancer = QueueMarkerAdvancer(_db);
  late final InboundQueueResurrection _resurrection = InboundQueueResurrection(
    db: _db,
    logging: _logging,
    onDepthChanged: _depthEmitter.schedule,
  );

  /// Records that ciphertext for [roomId] at [originTs] is outstanding, so a
  /// later bootstrap cannot anchor past it. See
  /// `queue_markers.resume_floor_ts`.
  Future<void> lowerResumeFloor({
    required String roomId,
    required int originTs,
  }) => _markerAdvancer.lowerResumeFloor(roomId: roomId, originTs: originTs);

  /// Records ciphertext found by a bootstrap walk without invalidating that
  /// walk's floor-reconciliation revision.
  Future<void> lowerResumeFloorFromWalk({
    required String roomId,
    required int originTs,
  }) => _markerAdvancer.lowerResumeFloorFromWalk(
    roomId: roomId,
    originTs: originTs,
  );

  /// Replaces the floor revision observed at walk start after a completed
  /// bootstrap with the oldest ciphertext seen during that walk, or clears it
  /// when none remains. A floor observed concurrently is preserved.
  Future<void> completeResumeWalk({
    required String roomId,
    required int walkStartedAtFloorRevision,
    required int? unresolvedFloorTs,
  }) => _markerAdvancer.completeResumeWalk(
    roomId: roomId,
    walkStartedAtFloorRevision: walkStartedAtFloorRevision,
    unresolvedFloorTs: unresolvedFloorTs,
  );

  /// Claims everything above [roomId]'s applied marker for the next
  /// catch-up. See [QueueMarkerAdvancer.claimAboveMarker].
  Future<void> claimAboveMarker({
    required String roomId,
    required Future<int?> Function() readAppliedTs,
    bool walkLocal = false,
  }) => _markerAdvancer.claimAboveMarker(
    roomId: roomId,
    readAppliedTs: readAppliedTs,
    walkLocal: walkLocal,
  );

  /// Raises an in-flight forward walk's floor to the events it has
  /// captured so far. See [QueueMarkerAdvancer.checkpointResumeWalk].
  Future<void> checkpointResumeWalk({
    required String roomId,
    required int coveredThroughTs,
    required int? unresolvedFloorTs,
  }) => _markerAdvancer.checkpointResumeWalk(
    roomId: roomId,
    coveredThroughTs: coveredThroughTs,
    unresolvedFloorTs: unresolvedFloorTs,
  );

  /// The durable floor for [roomId], or null when nothing is outstanding.
  Future<int?> resumeFloorTs(String roomId) =>
      _markerAdvancer.resumeFloorTs(roomId);

  /// Revision used by completed walks to preserve concurrent floor writes.
  int resumeFloorRevision(String roomId) =>
      _markerAdvancer.resumeFloorRevision(roomId);

  Stream<QueueDepthSignal> get depthChanges => _depthEmitter.changes;

  /// Tells [depthChanges] subscribers that another connection — the sync
  /// isolate's, which owns leases and settlements (ADR 0142) — changed
  /// the queue, so they re-read.
  void noteExternalChange() => _depthEmitter.schedule();

  Future<void> dispose() => _depthEmitter.dispose();

  /// Lightweight active-depth snapshot for UI seed values.
  ///
  /// Unlike [stats], this deliberately skips the applied ledger and
  /// ready-now count. Those diagnostics require additional queue scans and
  /// were showing up in slow-query logs when depth-only surfaces seeded their
  /// first value.
  Future<QueueStats> depthSnapshot() => _depthStats();

  /// Runs [body] inside a single `sync_db` transaction so a batch of
  /// `commitApplied` / `scheduleRetry` / `markSkipped` calls coalesce
  /// into one write transaction instead of one per entry. Drift nests
  /// internal per-method transactions as savepoints when the outermost
  /// caller has already opened a transaction — the coalescing happens
  /// transparently.
  ///
  /// While the body runs, intermediate depth emissions are held back
  /// by [QueueDepthEmitter.holdDuring]: firing them unawaited inside
  /// the transaction zone captures the transaction's executor, which
  /// is invalid after commit and trips drift's "transaction used after
  /// being closed" guard. A single post-commit emission fires if
  /// anything inside the body would have emitted.
  Future<T> runInTransaction<T>(Future<T> Function() body) =>
      _depthEmitter.holdDuring(() => _db.transaction(body));

  // ---------------------------------------------------------------- enqueue

  Future<EnqueueResult> enqueueLive(Event event) =>
      enqueueBatch([event], producer: InboundEventProducer.live);

  Future<EnqueueResult> enqueueBatch(
    List<Event> events, {
    required InboundEventProducer producer,
  }) async {
    if (events.isEmpty) return EnqueueResult.empty;

    // A failed ciphertext-floor write remains process-local and must become
    // durable before any later payload can enter the queue and advance the
    // applied marker past it.
    for (final roomId in {for (final event in events) event.roomId ?? ''}) {
      await _markerAdvancer.ensureResumeFloorPersisted(roomId);
    }

    var accepted = 0;
    var duplicates = 0;
    var filteredOut = 0;
    var deferred = 0;
    var untrusted = 0;
    final nowMs = clock.now().millisecondsSinceEpoch;

    final toInsert = <InboundEventQueueCompanion>[];
    final held = <InboundEventQueueCompanion>[];
    for (final event in events) {
      // F3 must run before F4. A real `m.room.encrypted` event has
      // ciphertext-only content with no visible `msgtype`, so the
      // classifier would report it as a non-payload event and drop it
      // as `filteredOutByType`. Deferring it preserves an explicit diagnostic
      // if a producer violates the contract: producers lower the durable
      // resume floor and skip ciphertext before calling the queue.
      if (event.type == EventTypes.Encrypted) {
        deferred++;
        continue;
      }
      // F4: drop non-payload events at the boundary.
      if (!MatrixEventClassifier.isSyncPayloadEvent(event)) {
        filteredOut++;
        continue;
      }
      // F8: drop payloads not encrypted by a device this one would share
      // its own keys with; the marker may pass them like any other
      // non-payload event. One from a device that is only not verified yet,
      // or whose keys have not arrived, is held as an abandoned row instead:
      // once the device is verified, [readmitUntrusted] applies it.
      final verdict = await _trust.evaluate(event);
      if (verdict != SyncEventTrustVerdict.trusted) {
        untrusted++;
        _trust.logRejection(event, verdict, subDomain: _logSubEnqueue);
        if (verdict == SyncEventTrustVerdict.untrustedDevice ||
            verdict == SyncEventTrustVerdict.unknownDevice) {
          held.add(
            InboundEventQueueCompanion.insert(
              eventId: event.eventId,
              roomId: event.roomId ?? '',
              originTs: event.originServerTs.millisecondsSinceEpoch,
              producer: producer.name,
              rawJson: jsonEncode(event.toJson()),
              enqueuedAt: nowMs,
              status: const Value(InboundQueueStatuses.abandoned),
              abandonedAt: Value(nowMs),
              lastErrorReason: const Value(untrustedReason),
              jsonPath: Value(extractJsonPath(event)),
            ),
          );
        }
        continue;
      }

      final ts = event.originServerTs.millisecondsSinceEpoch;
      toInsert.add(
        InboundEventQueueCompanion.insert(
          eventId: event.eventId,
          roomId: event.roomId ?? '',
          originTs: ts,
          producer: producer.name,
          rawJson: jsonEncode(event.toJson()),
          enqueuedAt: nowMs,
          // Enqueue in the drainable state; `peekBatchReady` will
          // flip it to `leased` atomically.
          status: const Value(InboundQueueStatuses.enqueued),
          // Populate `json_path` from the Lotti sync payload when
          // present so `AttachmentIndex.pathRecorded` can match the
          // abandoned row later and resurrect it.
          jsonPath: Value(extractJsonPath(event)),
        ),
      );
    }

    if (toInsert.isNotEmpty || held.isNotEmpty) {
      await _db.transaction(() async {
        for (final row in held) {
          await _db
              .into(_db.inboundEventQueue)
              .insert(row, mode: InsertMode.insertOrIgnore);
        }
        for (final candidate in toInsert) {
          final inserted = await _db
              .into(_db.inboundEventQueue)
              .insertReturningOrNull(
                candidate,
                mode: InsertMode.insertOrIgnore,
              );
          if (inserted == null) {
            duplicates++;
          } else {
            accepted++;
          }
        }
      });
    }

    _logging.log(
      LogDomain.sync,
      'queue.enqueue producer=${producer.name} '
      'accepted=$accepted dupes=$duplicates '
      'filteredOutByType=$filteredOut '
      'deferredPendingDecryption=$deferred '
      'rejectedUntrusted=$untrusted',
      subDomain: _logSubEnqueue,
    );

    if (accepted > 0) {
      _depthEmitter.schedule();
    }

    return EnqueueResult(
      accepted: accepted,
      duplicatesDropped: duplicates,
      filteredOutByType: filteredOut,
      deferredPendingDecryption: deferred,
      rejectedUntrusted: untrusted,
    );
  }

  /// Bootstrap producers write one page at a time through this entry
  /// point so the caller's back-pressure loop can await
  /// [waitForDrainAtMostTo] between pages.
  Future<EnqueueResult> appendBootstrapPage(List<Event> events) =>
      enqueueBatch(events, producer: InboundEventProducer.bootstrap);

  /// Completes when the queue depth drops to [depth] or below. Checked
  /// against the live [depthChanges] stream; completes immediately if
  /// the current depth already satisfies the condition.
  Future<void> waitForDrainAtMostTo(int depth, {Duration? timeout}) async {
    // Subscribe before counting so a depth signal that lands between the
    // initial count and the listener attachment cannot be missed.
    final completer = Completer<void>();
    final sub = depthChanges.listen((signal) {
      if (signal.total <= depth && !completer.isCompleted) {
        completer.complete();
      }
    });
    try {
      final current = await _countTotal();
      if (current <= depth) return;
      if (timeout != null) {
        await completer.future.timeout(timeout);
      } else {
        await completer.future;
      }
    } finally {
      await sub.cancel();
    }
  }

  Future<int> _countTotal() async {
    final table = _db.inboundEventQueue;
    final count = table.queueId.count();
    final row =
        await (_db.selectOnly(table)
              ..addColumns([count])
              ..where(table.status.isIn(InboundQueueStatuses.active)))
            .getSingle();
    return row.read(count) ?? 0;
  }

  // ------------------------------------------------------------------ peek

  /// Returns up to [maxBatch] entries ready now (origin_ts ascending,
  /// queue_id ascending on tie), stamping a durable lease so concurrent
  /// drainers cannot double-apply. Only `enqueued` / `retrying` rows
  /// are eligible — `applied` and `abandoned` rows stay put as the
  /// ledger history and the resurrection target, respectively.
  ///
  /// An entry that [InboundQueueEntry.leasesAlone] is a batch of its own, so
  /// the batch ends before it, or holds nothing else.
  ///
  /// The default is [SyncTuning.peekBatchReadyDefault] (a generic upper
  /// bound for ad-hoc peek calls and tests). The InboundWorker passes
  /// its own `SyncTuning.inboundWorkerBatchSize` explicitly so the
  /// generic peek limit and the worker-specific drain policy can move
  /// independently.
  Future<List<InboundQueueEntry>> peekBatchReady({
    int maxBatch = SyncTuning.peekBatchReadyDefault,
  }) async {
    final nowMs = clock.now().millisecondsSinceEpoch;

    // Probe outside any transaction first. The idle worker fires this
    // every wake-up and the common case (queue fully drained) returns
    // empty — opening a sync_db transaction just to discover that
    // burns a BEGIN/COMMIT round trip per tick. Wrapping the SELECT in
    // a transaction was load-bearing only for the SELECT-then-UPDATE
    // atomicity below; with a single drainer (the worker), nothing
    // races against a no-op probe.
    //
    // Phrased as an `EXISTS`-style lookup (one column, `LIMIT 1`, no
    // ORDER BY): the partial index `idx_inbound_event_queue_ready` is
    // keyed on `(next_due_at, origin_ts, queue_id)`, so this becomes a
    // tight index seek that touches at most one entry. Selecting full
    // rows here would double the read cost on the active path because
    // the transaction below re-reads the same `maxBatch` rows.
    final probeTable = _db.inboundEventQueue;
    final probe = _db.selectOnly(probeTable)
      ..addColumns([probeTable.queueId])
      ..where(
        const CustomExpression<bool>(_peekableStatusPredicate) &
            probeTable.nextDueAt.isSmallerOrEqualValue(nowMs) &
            probeTable.leaseUntil.isSmallerOrEqualValue(nowMs),
      )
      ..limit(1);
    final probeRow = await probe.getSingleOrNull();
    if (probeRow == null) return const <InboundQueueEntry>[];

    final leaseUntilMs = nowMs + _leaseDuration.inMilliseconds;
    return _db.transaction(() async {
      final query = _db.select(_db.inboundEventQueue)
        ..where(
          (t) =>
              const CustomExpression<bool>(_peekableStatusPredicate) &
              t.nextDueAt.isSmallerOrEqualValue(nowMs) &
              t.leaseUntil.isSmallerOrEqualValue(nowMs),
        )
        ..orderBy([
          (t) => OrderingTerm.asc(t.originTs),
          (t) => OrderingTerm.asc(t.queueId),
        ])
        ..limit(maxBatch);
      final ready = [
        for (final row in await query.get()) InboundQueueEntry.fromRow(row),
      ];
      if (ready.isEmpty) return const <InboundQueueEntry>[];
      final leased = ready.first.leasesAlone
          ? [ready.first]
          : ready.takeWhile((entry) => !entry.leasesAlone).toList();
      final ids = leased.map((entry) => entry.queueId).toList();
      // Flip status to `leased` in the same transaction so a
      // concurrent peeker (should one exist) cannot double-claim the
      // rows; the lease timestamp is the crash-recovery fence.
      await (_db.update(
        _db.inboundEventQueue,
      )..where((t) => t.queueId.isIn(ids))).write(
        InboundEventQueueCompanion(
          leaseUntil: Value(leaseUntilMs),
          status: const Value(InboundQueueStatuses.leased),
        ),
      );
      return leased;
    });
  }

  /// Whether [entry] still has an earlier active row in the same room.
  ///
  /// Uses the queue's canonical `(origin_ts, queue_id)` ordering, including
  /// the queue-id tie-break for Matrix events that share a millisecond. This
  /// is the durable protocol-barrier check: retrying and attachment-pending
  /// rows count as active even when their next due time is in the future.
  Future<bool> hasOlderActiveEntry(InboundQueueEntry entry) async {
    final table = _db.inboundEventQueue;
    final query = _db.selectOnly(table)
      ..addColumns([table.queueId])
      ..where(
        table.roomId.equals(entry.roomId) &
            // Literal form keeps this eligible for the active-room partial
            // index; a parameterized `isIn` cannot prove the predicate to
            // SQLite's planner.
            const CustomExpression<bool>(_peekableStatusPredicate) &
            table.queueId.equals(entry.queueId).not() &
            (table.originTs.isSmallerThanValue(entry.originTs) |
                (table.originTs.equals(entry.originTs) &
                    table.queueId.isSmallerThanValue(entry.queueId))),
      )
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  // ---------------------------------------------------------------- commit

  /// Flips [entry] to `status='applied'` (keeping the row as an
  /// append-only ledger entry) and — in the same transaction —
  /// advances `queue_markers` for the room if the candidate
  /// "completeBelow" timestamp beats the stored value. The row is
  /// retained for traceability; retention is owned by a follow-up
  /// pruner, not by the hot path.
  ///
  /// Clamping (the real correctness fix) is owned by
  /// [QueueMarkerAdvancer.advanceIfNewer]: the marker advancement
  /// considers the candidate `entry.originTs` but also the minimum
  /// `origin_ts` across *other* still-active rows for the same room.
  /// If an older row is still `enqueued`/`leased`/`retrying`, the
  /// marker stops just below it, so backfill never crosses a gap we
  /// have not actually applied — the hole closes automatically once
  /// every older active row commits or is abandoned.
  Future<void> commitApplied(InboundQueueEntry entry) async {
    var markerAdvanced = false;
    final nowMs = clock.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await (_db.update(
        _db.inboundEventQueue,
      )..where((t) => t.queueId.equals(entry.queueId))).write(
        InboundEventQueueCompanion(
          status: const Value(InboundQueueStatuses.applied),
          committedAt: Value(nowMs),
          // Drop the lease so the row no longer counts against any
          // concurrent peeker; status already excludes it from peeks.
          leaseUntil: const Value(0),
        ),
      );
      markerAdvanced = await _markerAdvancer.advanceIfNewer(entry);
    });

    _logging.log(
      LogDomain.sync,
      'queue.commit pipeline=queue '
      'eventId=${entry.eventId} '
      'originTs=${entry.originTs} '
      'markerAdvanced=$markerAdvanced',
      subDomain: _logSubCommit,
    );
    _depthEmitter.schedule();
  }

  // ----------------------------------------------------------------- retry

  Future<void> scheduleRetry(
    InboundQueueEntry entry,
    Duration backoff, {
    required RetryReason reason,
  }) async {
    final nowMs = clock.now().millisecondsSinceEpoch;
    final nextDueAt = nowMs + backoff.inMilliseconds;
    await (_db.update(
      _db.inboundEventQueue,
    )..where((t) => t.queueId.equals(entry.queueId))).write(
      InboundEventQueueCompanion(
        attempts: Value(entry.attempts + 1),
        descriptorAttempts: reason == RetryReason.pendingDescriptor
            ? Value(entry.descriptorAttempts + 1)
            : const Value.absent(),
        nextDueAt: Value(nextDueAt),
        // Drop the lease so another drain iteration can pick up the
        // entry once the backoff elapses.
        leaseUntil: const Value(0),
        status: const Value(InboundQueueStatuses.retrying),
        lastErrorReason: Value(reason.name),
      ),
    );
    _logging.log(
      LogDomain.sync,
      'queue.retry eventId=${entry.eventId} '
      'reason=${reason.name} '
      'attempts=${entry.attempts + 1} '
      'nextDueAtMs=$nextDueAt',
      subDomain: _logSubRetry,
    );
    // The retrying count is part of `QueueStats` and is observed by
    // diagnostics + tests; without an emit here, a leased→retrying
    // transition is invisible to depth subscribers until the next
    // unrelated mutation. The emitter's schedule is batch-aware, so a
    // retry inside `runInTransaction` defers to the post-commit
    // emission instead of firing mid-transaction.
    _depthEmitter.schedule();
  }

  /// Flips [entry] to `status='abandoned'` when the worker gives up
  /// after exhausting retries. The row is kept as a durable record so
  /// resurrection triggers (attachment signal, journal update,
  /// user-initiated retry) can flip it back to `enqueued`. The marker
  /// advancement clamp ignores abandoned rows, so a single poison
  /// row cannot stall forward progress for every newer event.
  Future<void> markSkipped(
    InboundQueueEntry entry, {
    String? reason,
  }) async {
    var markerAdvanced = false;
    final nowMs = clock.now().millisecondsSinceEpoch;
    final resolvedReason = reason ?? 'unspecified';
    await _db.transaction(() async {
      await (_db.update(
        _db.inboundEventQueue,
      )..where((t) => t.queueId.equals(entry.queueId))).write(
        InboundEventQueueCompanion(
          status: const Value(InboundQueueStatuses.abandoned),
          abandonedAt: Value(nowMs),
          lastErrorReason: Value(resolvedReason),
          leaseUntil: const Value(0),
        ),
      );
      markerAdvanced = await _markerAdvancer.advanceIfNewer(entry);
    });
    _logging.log(
      LogDomain.sync,
      'queue.skip eventId=${entry.eventId} reason=$resolvedReason '
      'markerAdvanced=$markerAdvanced',
      subDomain: _logSubSkip,
    );
    _depthEmitter.schedule();
  }

  // ----------------------------------------------------------- resurrect

  /// See [InboundQueueResurrection.resurrectByPaths].
  Future<int> resurrectByPaths(Iterable<String> paths, {int hardCap = 50}) =>
      _resurrection.resurrectByPaths(paths, hardCap: hardCap);

  /// See [InboundQueueResurrection.resurrectAll].
  Future<int> resurrectAll({int hardCap = 50}) =>
      _resurrection.resurrectAll(hardCap: hardCap);

  /// See [InboundQueueResurrection.resurrectByReason].
  /// Re-checks the events of the current sync [room] held from a device that
  /// was not trusted yet ([untrustedReason]) and re-arms those whose device
  /// this one now shares its keys with, so what such a device sent before
  /// its verification still applies. Every held row of the room is checked,
  /// page by page. Rows of another room stay held: the worker applies
  /// against the current room only, so a room switched away from must not
  /// feed it. Returns how many were re-armed.
  ///
  /// Each page is re-armed on its own, which keeps the id list within
  /// SQLite's variable limit. A room change during the checks stops the
  /// pass: the re-arm asks, inside its transaction, whether [room] is still
  /// the one the last prune named, so a prune either sees the re-armed rows
  /// or finds none re-armed.
  Future<int> readmitUntrusted(Room? room) async {
    if (room == null) return 0;
    bool stillCurrent() => _currentRoomId == null || _currentRoomId == room.id;
    var readmitted = 0;
    var after = 0;
    while (stillCurrent()) {
      final page = await _resurrection.abandonedWithReason(
        untrustedReason,
        roomId: room.id,
        afterQueueId: after,
      );
      final admitted = <int>[];
      for (final row in page) {
        final event = Event.fromJson(
          jsonDecode(row.rawJson) as Map<String, dynamic>,
          room,
        );
        if (await _trust.evaluate(event) == SyncEventTrustVerdict.trusted) {
          admitted.add(row.queueId);
        }
      }
      if (admitted.isNotEmpty) {
        readmitted += await _resurrection.resurrectIds(
          admitted,
          reasonName: untrustedReason,
          stillWanted: stillCurrent,
        );
      }
      if (page.length < _readmitPageSize) break;
      after = page.last.queueId;
    }
    return readmitted;
  }

  static const _readmitPageSize = 500;

  /// The room the last [pruneStrandedEntries] kept, set before its
  /// transaction starts; null until the first prune.
  String? _currentRoomId;

  Future<int> resurrectByReason(String reasonName, {int hardCap = 50}) =>
      _resurrection.resurrectByReason(reasonName, hardCap: hardCap);

  /// Flips every *active* entry belonging to a room other than
  /// [currentRoomId] to `abandoned`, preserving the ledger but
  /// making sure the worker does not drain stale-room rows through
  /// the current session's `resolveRoom()` path. Applied rows stay
  /// untouched so historical-room traces remain readable; abandoned
  /// rows from other rooms stay in place too. Returns the number of
  /// rows transitioned to `abandoned`.
  Future<int> pruneStrandedEntries(String currentRoomId) async {
    _currentRoomId = currentRoomId;
    final nowMs = clock.now().millisecondsSinceEpoch;
    final moved = await _db.transaction(() async {
      return _db.customUpdate(
        'UPDATE inbound_event_queue '
        'SET status = ?, '
        '    abandoned_at = ?, '
        '    last_error_reason = ?, '
        '    lease_until = 0 '
        'WHERE room_id != ? '
        "  AND status IN ('enqueued', 'leased', 'retrying')",
        variables: [
          Variable.withString(InboundQueueStatuses.abandoned),
          Variable.withInt(nowMs),
          Variable.withString('strandedRoom'),
          Variable.withString(currentRoomId),
        ],
        updates: {_db.inboundEventQueue},
      );
    });
    if (moved > 0) {
      _logging.log(
        LogDomain.sync,
        'queue.prune currentRoom=$currentRoomId abandoned=$moved',
        subDomain: _logSubPrune,
      );
      _depthEmitter.schedule();
    }
    return moved;
  }

  // ---------------------------------------------------------------- stats

  /// Aggregate snapshot of queue state. `total` is the *active*
  /// depth (drainable rows); `applied` / `abandoned` / `retrying`
  /// carry the ledger breakdown for UI + diagnostics.
  ///
  /// Implementation note: the active/abandoned/retrying pivot is
  /// deliberately bounded to the statuses that need producer and oldest-row
  /// breakdowns. The applied ledger can grow without bound and does not need
  /// producer bucketing, so it is counted separately through the status index
  /// instead of participating in the `GROUP BY status, producer` aggregate
  /// that appeared in the slow-query logs.
  Future<QueueStats> stats() async {
    final depth = await _depthStats();

    final appliedRow = await _db
        .customSelect(
          'SELECT COUNT(queue_id) AS cnt '
          'FROM inbound_event_queue '
          'INDEXED BY idx_inbound_event_queue_status_enqueued '
          "WHERE status = 'applied'",
          readsFrom: {_db.inboundEventQueue},
        )
        .getSingle();
    final applied = appliedRow.read<int>('cnt');

    return QueueStats(
      total: depth.total,
      byProducer: depth.byProducer,
      oldestEnqueuedAt: depth.oldestEnqueuedAt,
      applied: applied,
      abandoned: depth.abandoned,
      retrying: depth.retrying,
    );
  }

  /// Lightweight active/abandoned/retrying pivot shared by [depthChanges] and
  /// [stats]. Depth emissions expose only active depth, producer breakdown,
  /// oldest active enqueue time, and abandoned count, but [stats] reuses the
  /// retrying count from the same bounded aggregate. The applied ledger and
  /// ready-now probe stay out of this path.
  Future<QueueStats> _depthStats() async {
    final rows = await _db
        .customSelect(
          '''
      SELECT status, producer, COUNT(*) AS cnt, MIN(enqueued_at) AS oldest
      FROM inbound_event_queue
      WHERE $_depthStatusPredicate
      GROUP BY status, producer
      ''',
          readsFrom: {_db.inboundEventQueue},
        )
        .get();

    var total = 0;
    var abandoned = 0;
    var retrying = 0;
    int? oldest;
    final byProducer = <InboundEventProducer, int>{};

    for (final row in rows) {
      final status = row.read<String>('status');
      final cnt = row.read<int>('cnt');
      final rowOldest = row.readNullable<int>('oldest');

      if (status == InboundQueueStatuses.abandoned) {
        abandoned += cnt;
        continue;
      }
      if (status == InboundQueueStatuses.retrying) {
        retrying += cnt;
      }

      total += cnt;
      final producer = producerFromName(row.read<String>('producer'));
      byProducer[producer] = (byProducer[producer] ?? 0) + cnt;
      if (rowOldest != null && (oldest == null || rowOldest < oldest)) {
        oldest = rowOldest;
      }
    }

    return QueueStats(
      total: total,
      byProducer: byProducer,
      oldestEnqueuedAt: oldest,
      abandoned: abandoned,
      retrying: retrying,
    );
  }

  /// Returns the earliest wall-clock instant (ms since epoch) at which
  /// any queued row will become ready for `peekBatchReady`, or `null`
  /// when the queue is empty. "Ready" requires both `nextDueAt <= now`
  /// and `leaseUntil <= now`, so this returns the minimum across rows
  /// of `max(nextDueAt, leaseUntil)`. The worker uses this to compute
  /// an exact sleep duration instead of rounding every retry up to its
  /// `idleTick`.
  Future<int?> earliestReadyAt() async {
    final row = await _db
        .customSelect(
          'SELECT MIN(CASE WHEN next_due_at > lease_until '
          'THEN next_due_at ELSE lease_until END) AS ready_at '
          'FROM inbound_event_queue '
          "WHERE status IN ('enqueued', 'retrying', 'leased')",
        )
        .getSingleOrNull();
    if (row == null) return null;
    final value = row.data['ready_at'];
    return value is int ? value : null;
  }
}
