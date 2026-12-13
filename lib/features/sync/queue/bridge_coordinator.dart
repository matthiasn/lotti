import 'dart:async';

import 'package:lotti/features/sync/instrumentation/sync_cost_meter.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/matrix.dart';

/// Snapshot of the per-room queue marker the bridge reads at the
/// start of each pass. Bundles both fields together so future
/// additions (e.g. a persisted `prev_batch` token) need one new
/// field here, not a second getter on the coordinator.
class BridgeMarker {
  const new({
    required this.lastAppliedTs,
    required this.lastAppliedEventId,
    this.resumeFloorTs,
  });

  /// Highest `originServerTs` the worker has applied. Null on a
  /// fresh client. When non-null, receivers that don't have an
  /// anchor event id can still use this as a timestamp floor.
  final int? lastAppliedTs;

  /// Matrix event id (`$...`) of the last applied event. Null on a
  /// fresh client or when the last applied event was a placeholder
  /// id that never reached the server (defensive; should not
  /// happen in practice). When present, the bootstrap runner uses
  /// it to anchor a forward-walk via
  /// `CatchUpStrategy.collectForwardForBootstrap` — the
  /// Matrix-canonical way to close a post-offline gap that doesn't
  /// depend on whether the SDK's cached backward timeline happens
  /// to span the gap window.
  final String? lastAppliedEventId;

  /// `queue_markers.resume_floor_ts`: the oldest event this device received
  /// but never resolved because it was still encrypted. Null when nothing is
  /// outstanding.
  ///
  /// A forward walk anchored on [lastAppliedEventId] emits "only events that
  /// sort strictly after the anchor", so when this sits behind the anchor the
  /// forward walk would step over the gap and the event would be lost for
  /// good. [anchorIsSafe] is the guard.
  final int? resumeFloorTs;

  /// Whether a forward walk from [lastAppliedEventId] can be trusted to cover
  /// everything outstanding.
  ///
  /// False when a resume floor sits at or below the applied timestamp: the
  /// anchor is ahead of known-missing work, so the walk has to start from the
  /// floor instead.
  bool get anchorIsSafe {
    final floor = resumeFloorTs;
    if (floor == null) return true;
    final applied = lastAppliedTs;
    if (applied == null) return false;
    return floor > applied;
  }

  /// Lower bound of a backward walk: the millisecond below the floor, or
  /// the applied timestamp when that is lower, or whichever is known. The
  /// walk covers the bound's whole millisecond, so it reaches every event
  /// that shares it.
  ///
  /// A catch-up claim sets the floor one millisecond above the applied
  /// timestamp, and events in that applied millisecond that come after the
  /// anchor in timeline order can still be missing. Once a newer event
  /// applies, the applied timestamp no longer covers them, so the bound
  /// steps below the floor rather than stopping at it. For a floor that
  /// records ciphertext or a checkpoint, the extra millisecond is
  /// re-fetched and deduplicated by the queue's `event_id` constraint
  /// (`WalkBelowFloor` in `specs/tla/InboundQueue.tla`).
  int? get backwardWalkBound {
    final floor = resumeFloorTs;
    final applied = lastAppliedTs;
    if (floor == null) return applied;
    final belowFloor = floor > 0 ? floor - 1 : 0;
    if (applied == null) return belowFloor;
    return belowFloor < applied ? belowFloor : applied;
  }
}

/// Durably claims everything newer than a room's applied marker for the
/// next catch-up walk, by lowering the room's resume floor to one above
/// the marker. Owned by `QueuePipelineCoordinator`.
typedef CatchUpRangeClaim = Future<void> Function(String roomId);

/// Callback owned by `QueuePipelineCoordinator` that streams the room's
/// catch-up events through a `BootstrapSink` with back-pressure.
///
/// The bridge calls this for every catch-up trigger. The coordinator
/// decides, based on [marker], whether to run a backward walk from
/// the room tip (fresh client or unresolved resume floor) or a forward walk
/// anchored at `marker.lastAppliedEventId` (reconnect with a safe anchor).
///
/// Returns `true` when the walk reached the server's tip. Returns
/// `false` when it stopped early (budget tripped, error,
/// back-pressure timeout, user cancelled) — the bridge treats that
/// as incomplete and retries, backing off, until a walk completes.
typedef BootstrapRunner = Future<bool> Function({
  required Room room,
  required BridgeMarker marker,
});

const _logSub = 'queue.bridge';

/// Owns the "limited=true" bridge call for the queue-based pipeline.
/// Subscribes to [Client.onSync], filters to the current room, and
/// (when the sync response arrives with `timeline.limited == true`)
/// invokes the [BootstrapRunner] to stream catch-up events into the
/// queue via a page-by-page bootstrap sink.
///
/// Single-flight: a second limited-sync that fires while a bridge
/// call is still in-flight is coalesced. The coordinator remembers
/// that another trigger arrived and, once the current bridge
/// completes, re-runs exactly once. This mirrors the legacy
/// pipeline's `_catchUpInFlight` semantics without using a mutable
/// flag stored across three collaborators.
class BridgeCoordinator {
  new({
    required this._client,
    required this._currentRoomId,
    required this._resolveRoom,
    required this._readMarker,
    required this._bootstrapRunner,
    required this._logging,
    this._claimGap,
    this._incompleteRetryDelay = const Duration(seconds: 10),
    this._maxIncompleteRetries = 3,
    this._maxIncompleteRetryDelay = const Duration(minutes: 5),
    SyncCostMeter? costMeter,
  }) : _costMeter = costMeter ?? SyncCostMeter.inert();

  final Client _client;
  final SyncCostMeter _costMeter;
  final String? Function() _currentRoomId;
  final Future<Room?> Function() _resolveRoom;
  final Future<BridgeMarker> Function() _readMarker;

  final BootstrapRunner _bootstrapRunner;
  final DomainLogger _logging;

  /// Claims the range above the marker when a limited sync reveals a gap,
  /// before the bridge pass is requested. A pass that has to wait for an
  /// in-flight walk re-reads the marker only when it starts, and by then
  /// the worker may have applied the post-gap slice and moved the anchor
  /// past the gap; the claim keeps the gap in the durable floor instead
  /// (`ClaimOnGap` in `specs/tla/InboundQueue.tla`).
  final CatchUpRangeClaim? _claimGap;
  final Duration _incompleteRetryDelay;

  /// How many retries run at [_incompleteRetryDelay] while the backfill
  /// completion hook waits for them; later ones back off and let it run.
  final int _maxIncompleteRetries;

  /// The longest wait between two retries of an incomplete walk.
  final Duration _maxIncompleteRetryDelay;

  StreamSubscription<SyncUpdate>? _sub;
  Future<void>? _inFlightBridge;
  final _triggers = <Future<void>>{};
  bool _pendingRerun = false;
  String? _pendingRerunRoomId;
  bool _stopped = false;
  int _consecutiveIncomplete = 0;
  Timer? _incompleteRetryTimer;

  /// True while a forward-walk timeline pass is in flight. Used by the
  /// backfill request service to suppress analysis+dispatch while we
  /// are still reading the latest events from the room — any gap
  /// observed mid-walk may be closed by an event still in the pipe.
  bool get isBridgeInFlight => _inFlightBridge != null;

  /// Fires exactly once per terminal bridge pass (i.e. after any
  /// single-flight rerun cascade has drained). Wired to
  /// `BackfillRequestService.nudge` so the service re-analyses the
  /// sequence log and dispatches a request for whatever is still
  /// missing once the walk has settled — without this, consumers
  /// would wait up to the periodic-timer interval before learning
  /// the walk is done.
  void Function()? onBridgeCompleted;

  /// Fires when a walk starts, the counterpart of [onBridgeCompleted]:
  /// the sync isolate reports [isBridgeInFlight] to the UI isolate as it
  /// changes rather than being asked (ADR 0142).
  void Function()? onBridgeStarted;

  /// Subscribes to the client's `onSync` stream so each Matrix sync triggers a
  /// forward-walk bridge pass. Idempotent — a second call while already running
  /// is a no-op.
  void start() {
    _stopped = false;
    _sub ??= _client.onSync.stream.listen(
      _handle,
      onError: (Object error, StackTrace stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.subscription',
        );
      },
    );
  }

  /// Cancels the `onSync` subscription, clears pending rerun/retry state, and
  /// awaits any in-flight bridge so no enqueue/capture lands on a disposed
  /// queue after shutdown is considered complete.
  Future<void> stop() async {
    _stopped = true;
    _pendingRerun = false;
    _incompleteRetryTimer?.cancel();
    _incompleteRetryTimer = null;
    _consecutiveIncomplete = 0;
    final cancellation = _sub?.cancel();
    _sub = null;
    await Future.wait<void>([
      ?cancellation,
      ?_inFlightBridge,
      ..._triggers,
    ]);
  }

  // Gap claims and marker reads can overlap an active walk. Track them
  // separately so stop() also joins work that has not reached _bridge yet.
  void _trackTrigger(Future<void> work) {
    late final Future<void> trigger;
    trigger = work.whenComplete(() {
      _triggers.remove(trigger);
    });
    _triggers.add(trigger);
  }

  /// Runs a bridge pass explicitly, bypassing the onSync listener, and waits
  /// for any single-flight rerun coalesced onto that pass.
  ///
  /// Used by `MatrixService.forceRescan(includeCatchUp: true)` and by tests.
  /// A completed future means the current bridge cascade is idle; bounded
  /// retries scheduled for a later timeout remain asynchronous.
  Future<void> bridgeNow() async {
    await _bridge(_currentRoomId());
    await _waitUntilIdle();
  }

  Future<void> _waitUntilIdle() async {
    while (true) {
      final inFlight = _inFlightBridge;
      if (inFlight == null) return;
      await inFlight;
    }
  }

  void _handle(SyncUpdate sync) {
    if (_stopped) return;
    final roomId = _currentRoomId();
    if (roomId == null) return;
    final joined = sync.rooms?.join?[roomId];
    if (joined?.timeline?.limited == true) {
      // Carry the room id that triggered this limited-sync through the
      // async bridge pass: if the user switches sync rooms (or a
      // settings flip changes `_currentRoomId`) between the trigger and
      // `_runBridgeOnce` resolving a Room, we must not end up running a
      // catch-up against the wrong room.
      _trackTrigger(_claimGapThenBridge(roomId));
      return;
    }
    // The Matrix SDK processes to-device events before publishing onSync.
    // When one contains a late Megolm key, SDK-owned timeline ciphertext may
    // now decrypt. The raw sync event can itself be Olm-encrypted, so the
    // outer type is not a reliable room-key discriminator; while a durable
    // floor exists, any to-device traffic is a cheap and safe retry signal.
    if (sync.toDevice?.isNotEmpty ?? false) {
      _trackTrigger(_bridgeIfResumeFloor(roomId));
    }
  }

  Future<void> _claimGapThenBridge(String roomId) async {
    final claim = _claimGap;
    if (claim != null) {
      try {
        await claim(roomId);
      } catch (error, stackTrace) {
        // A claim whose marker read or floor write failed stays retained
        // in the queue and is resolved before the next queue insert, so
        // the pass still runs.
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.claimGap',
        );
      }
    }
    await _bridge(roomId);
  }

  Future<void> _bridgeIfResumeFloor(String roomId) async {
    try {
      final marker = await _readMarker();
      if (_stopped || marker.resumeFloorTs == null) return;
      await _bridge(roomId);
    } catch (error, stackTrace) {
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: '$_logSub.keyTrigger',
      );
    }
  }

  Future<void> _bridge(String? expectedRoomId) async {
    if (_stopped) return;
    if (_inFlightBridge != null) {
      _pendingRerun = true;
      // Remember the room id of the most recent trigger so the rerun
      // after the in-flight pass completes targets the latest room,
      // not a stale one captured on an earlier iteration.
      _pendingRerunRoomId = expectedRoomId;
      return;
    }
    final completer = Completer<void>();
    _inFlightBridge = completer.future;
    try {
      onBridgeStarted?.call();
      await _costMeter.measure(
        SyncCostSection.bridgeWalk,
        () => _runBridgeOnce(expectedRoomId),
      );
    } catch (error, stackTrace) {
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: '$_logSub.run',
      );
    } finally {
      _inFlightBridge = null;
      completer.complete();
      if (_pendingRerun && !_stopped) {
        _pendingRerun = false;
        final rerunRoomId = _pendingRerunRoomId;
        _pendingRerunRoomId = null;
        await _bridge(rerunRoomId);
      } else {
        _pendingRerun = false;
        _pendingRerunRoomId = null;
        // Terminal completion — no rerun cascade to follow. Invoke the
        // completion hook so the backfill service can re-analyse the
        // sequence log and dispatch requests for whatever is still
        // missing now that the walk has settled. Suppress while an
        // incomplete-retry timer is queued: the bounded retry is
        // expected to close the gap imminently, and firing
        // onBridgeCompleted here would let the backfill service
        // dispatch ~100-entry requests ahead of a retry that is
        // about to arrive. Once the quick retries are spent the walk
        // keeps retrying with back-off, and the hook runs meanwhile, so
        // a catch-up that keeps failing does not hold backfill back too.
        if (!_stopped &&
            (_incompleteRetryTimer == null ||
                _consecutiveIncomplete > _maxIncompleteRetries)) {
          try {
            onBridgeCompleted?.call();
          } catch (error, stackTrace) {
            _logging.error(
              LogDomain.sync,
              error,
              stackTrace: stackTrace,
              subDomain: '$_logSub.onCompleted',
            );
          }
        }
      }
    }
  }

  Future<void> _runBridgeOnce(String? expectedRoomId) async {
    final room = await _resolveRoom();
    if (room == null) {
      _logging.log(
        LogDomain.sync,
        'queue.bridge.skip reason=noRoom',
        subDomain: _logSub,
      );
      return;
    }
    if (expectedRoomId != null && room.id != expectedRoomId) {
      // The selected sync room changed between the trigger and now;
      // abandon this pass rather than running catch-up against a
      // different room than the one whose `limited=true` sync
      // scheduled the work.
      _logging.log(
        LogDomain.sync,
        'queue.bridge.skip reason=roomChanged '
        'expectedRoomId=$expectedRoomId actualRoomId=${room.id}',
        subDomain: _logSub,
      );
      return;
    }
    final marker = await _readMarker();
    // Reconnect catch-up anchors a forward-walk on the last-applied
    // event id whenever one is known; the coordinator falls back to
    // a timestamp-bounded backward walk only for fresh clients (no
    // anchor). See `BridgeMarker` and
    // `CatchUpStrategy.collectForwardForBootstrap` for the
    // rationale — a backward walk against the SDK's cached timeline
    // cannot close gaps in the recent `[lastAppliedTs, now]` window
    // once the cache's oldest event predates the window.
    // A forward walk emits only events strictly after its anchor, so it may
    // not be used while the durable floor says something older is still
    // unresolved — that is precisely how held ciphertext used to be skipped
    // for good. Fall back to the timestamp-bounded backward walk, which
    // starts from the floor rather than the anchor.
    final mode = marker.lastAppliedEventId != null && marker.anchorIsSafe
        ? 'reconnect.forward'
        : marker.lastAppliedTs != null || marker.resumeFloorTs != null
        ? 'reconnect.backward'
        : 'fresh';

    _logging.log(
      LogDomain.sync,
      'queue.bridge.start '
      'mode=$mode '
      'lastAppliedTs=${marker.lastAppliedTs} '
      'lastAppliedEventId=${marker.lastAppliedEventId} '
      'resumeFloorTs=${marker.resumeFloorTs}',
      subDomain: _logSub,
    );

    bool completed;
    try {
      completed = await _bootstrapRunner(
        room: room,
        marker: marker,
      );
    } catch (error, stackTrace) {
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: '$_logSub.bootstrap',
      );
      completed = false;
    }

    _logging.log(
      LogDomain.sync,
      'queue.bridge.done completed=$completed',
      subDomain: _logSub,
    );

    _handleIncompleteFollowUp(
      incomplete: !completed,
      expectedRoomId: expectedRoomId,
    );
  }

  /// Schedules a retry when the bootstrap runner reports an incomplete
  /// walk (error, timeout, back-pressure cancellation), and keeps
  /// retrying until one completes. Without this, recovery would depend
  /// on another limited-sync happening to arrive, which can leave gaps
  /// indefinitely on a quiet room.
  ///
  /// The first [_maxIncompleteRetries] retries wait
  /// [_incompleteRetryDelay]; each later one waits twice as long as the
  /// last, up to [_maxIncompleteRetryDelay]. A walk that gave up after a
  /// few passes left the gap until the next trigger, which on a quiet
  /// room might not come.
  ///
  /// The retry targets the room that triggered the original bridge so
  /// a sync-room change during the retry delay cannot redirect the
  /// catch-up to a different room.
  void _handleIncompleteFollowUp({
    required bool incomplete,
    required String? expectedRoomId,
  }) {
    if (_stopped) return;
    if (!incomplete) {
      _consecutiveIncomplete = 0;
      _incompleteRetryTimer?.cancel();
      _incompleteRetryTimer = null;
      return;
    }
    _consecutiveIncomplete++;
    final delay = _incompleteRetryDelayFor(_consecutiveIncomplete);
    if (_consecutiveIncomplete > _maxIncompleteRetries) {
      _logging.log(
        LogDomain.sync,
        'queue.bridge.incomplete.backoff '
        'retries=$_consecutiveIncomplete delayMs=${delay.inMilliseconds}',
        subDomain: _logSub,
      );
    }
    _incompleteRetryTimer?.cancel();
    _incompleteRetryTimer = Timer(delay, () {
      _incompleteRetryTimer = null;
      if (_stopped) return;
      _logging.log(
        LogDomain.sync,
        'queue.bridge.incomplete.retry '
        'attempt=$_consecutiveIncomplete',
        subDomain: _logSub,
      );
      _trackTrigger(_bridge(expectedRoomId));
    });
  }

  /// The wait before the [attempt]th retry of an incomplete walk.
  Duration _incompleteRetryDelayFor(int attempt) {
    final doublings = attempt - _maxIncompleteRetries;
    if (doublings <= 0) return _incompleteRetryDelay;
    final cap = _maxIncompleteRetryDelay.inMicroseconds;
    var micros = _incompleteRetryDelay.inMicroseconds;
    for (var i = 0; i < doublings && micros < cap; i++) {
      micros *= 2;
    }
    return Duration(microseconds: micros < cap ? micros : cap);
  }
}
