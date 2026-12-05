part of 'queue_pipeline_coordinator.dart';

/// Start / stop lifecycle of [QueuePipelineCoordinator]. Extracted
/// into a part-file extension to keep the coordinator under the size limit;
/// the class keeps thin public delegators so mocks keep intercepting them.
extension QueueLifecycle on QueuePipelineCoordinator {
  /// Implementation of [QueuePipelineCoordinator.start]; see [QueueLifecycle].
  Future<void> startImpl() async {
    if (_started) return;

    final roomId = _roomManager.currentRoomId;
    if (roomId != null) {
      // Seed + prune are best-effort one-shots. If they throw (e.g. a
      // transient SQLite error) the worker + bridge should still come
      // up — next call to `start()` re-runs seed/prune, and a future
      // session sweep can catch up. A throw that aborts `start()`
      // would leave `_started = false` and every subsequent caller
      // would get the same behaviour; swallow-and-log keeps the
      // pipeline from being dead-in-the-water.
      try {
        await _seeder.seedIfAbsent(roomId);
        await _queue.pruneStrandedEntries(roomId);
      } catch (error, stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.start.seed',
        );
      }
      // Claim what arrived while the app was down before the live
      // subscription and the worker start: a live event applied ahead of
      // the startup bridge would otherwise move the anchor past it. A
      // claim whose marker read or floor write fails stays retained and is
      // resolved before the first queue insert.
      try {
        await _claimCatchUpRange(roomId);
      } catch (error, stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.start.claim',
        );
      }
    } else {
      _logging.log(
        LogDomain.sync,
        'queue.coordinator.start.noRoom',
        subDomain: _logSub,
      );
    }

    // Flip `_started` only after the live subscription and the bridge are
    // fully attached. A throw from any of them — or from [onStarted],
    // which runs after the flip — leaves the coordinator "not started" so
    // a caller can retry `start()`; the unwind catch below mops up
    // whatever did come up before the failure.
    try {
      _liveSub = _sessionManager.timelineEvents
          .asyncMap(_handleTrackedLiveEvent)
          .listen(
            (_) {},
            onError: (Object error, StackTrace stackTrace) {
              _logging.error(
                LogDomain.sync,
                error,
                stackTrace: stackTrace,
                subDomain: '$_logSub.liveSub',
              );
            },
          );
      // Admit each response's payloads only after claiming its limited gap.
      // This also un-partials the current room via `room.postLoad()` the
      // first time we see it. Without
      // this, Matrix SDK skips `RoomMember` state events on partial
      // rooms — so `_trackedUserIds` never grows to include new
      // joiners, `updateUserDeviceKeys` never queries their keys,
      // and SAS / E2EE cannot discover them. The legacy signal
      // binder relied on `room.getTimeline(onNewEvent: …)` for this
      // side effect; the queue pipeline replicates the un-partial
      // step on its own, independent of timeline subscriptions.
      _syncSub = _sessionManager.client.onSync.stream.listen(
        _admitSyncResponse,
        onError: (Object error, StackTrace stackTrace) {
          _logging.error(
            LogDomain.sync,
            error,
            stackTrace: stackTrace,
            subDomain: '$_logSub.syncSub',
          );
        },
      );
      _bridge.start();
      // An event this build could not decode before may decode now —
      // the app was updated since it arrived — so each start gives the
      // skipped ones another pass. The resurrection cap bounds an event
      // that never decodes.
      try {
        await _queue.resurrectByReason(undecodableReason);
      } catch (error, stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.resurrectUndecodable',
        );
      }
      // Likewise an event held because its device was not trusted yet:
      // the device's keys may have arrived, or it was verified, since.
      try {
        final roomId = _roomManager.currentRoomId;
        await _queue.readmitUntrusted(
          roomId == null
              ? null
              : _sessionManager.client.getRoomById(RoomId(roomId)),
        );
      } catch (error, stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.readmitUntrusted',
        );
      }
      // Signal-driven resurrection of abandoned ledger rows: an attachment
      // JSON landing becomes a `resurrect*` call so a row retired by the
      // apply loop's retry cap becomes drainable again the instant its
      // blocking dependency is available. Journal writes arrive from the
      // UI isolate as `SyncIsolateJournalChanged` instead (ADR 0142).
      _attachmentPathSub = _attachmentIndex?.pathRecorded.listen(
        _onAttachmentPathRecorded,
        onError: (Object error, StackTrace stackTrace) {
          _logging.error(
            LogDomain.sync,
            error,
            stackTrace: stackTrace,
            subDomain: '$_logSub.pathRecorded',
          );
        },
      );
      _started = true;
      onStarted?.call();
      // Phase-2 equivalent of the legacy pipeline's 300 ms startup
      // `forceRescan`. `connect()` runs before `_maybeStartQueuePipeline`
      // in `MatrixService.init`, so events delivered during the login
      // round trip land on a coordinator that was not yet subscribed.
      // The bridge otherwise only fires on organic `limited=true` syncs;
      // on reconnects where the server does not flag the timeline as
      // limited, those events would be silently missed. Fire-and-forget
      // so `start()` does not block on a slow /messages walk.
      if (roomId != null) {
        unawaited(_safeStartupBridge());
      }
    } catch (error, stackTrace) {
      _started = false;
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: '$_logSub.start',
      );
      await _liveSub?.cancel();
      _liveSub = null;
      await _syncSub?.cancel();
      _syncSub = null;
      await _attachmentPathSub?.cancel();
      _attachmentPathSub = null;
      _attachmentPathFlushTimer?.cancel();
      _attachmentPathFlushTimer = null;
      _pendingPathResurrections.clear();
      // Wait for any flush already in flight before tearing the
      // queue down further — `resurrectByPaths` opens a writer
      // transaction and we must not race it against `_queue` disposal on
      // the error path.
      final pendingFlush = _attachmentPathFlushInFlight;
      _attachmentPathFlushInFlight = null;
      if (pendingFlush != null) {
        try {
          await pendingFlush;
        } catch (_) {
          // Already logged on the flush side.
        }
      }
      // A complete response may already be admitting payloads while startup
      // fails. Drain those writes after cancelling producers and before
      // stopping the bridge, just as normal shutdown does.
      try {
        await Future.wait(_inFlightEnqueues.toList());
      } catch (admissionError, admissionStack) {
        _logging.error(
          LogDomain.sync,
          admissionError,
          stackTrace: admissionStack,
          subDomain: '$_logSub.start.inFlightEnqueues',
        );
      }
      try {
        await _bridge.stop();
      } catch (_) {
        // Already logged on the bridge side; no recovery available.
      }
      rethrow;
    }

    _logging.log(
      LogDomain.sync,
      'queue.coordinator.started roomId=${roomId ?? 'null'}',
      subDomain: _logSub,
    );
  }

  /// Implementation of [QueuePipelineCoordinator.stop]; see [QueueLifecycle].
  /// Stops every collaborator in the reverse order they were started.
  ///
  /// Every teardown step is wrapped in its own try/catch so a throw from
  /// one stage, logged, cannot orphan the stages that follow: teardown is
  /// best effort. `_started` clears once every stage has run, whatever
  /// failed, so the coordinator can be started again and a second `stop()`
  /// is a no-op — a stage that failed is not retried.
  Future<void> stopImpl() async {
    if (!_started) return;

    Future<void> tryRun(
      String stage,
      Future<void> Function() action,
    ) async {
      try {
        await action();
      } catch (error, stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: '$_logSub.stop.$stage',
        );
      }
    }

    try {
      await tryRun('liveSub', () async {
        await _liveSub?.cancel();
        _liveSub = null;
      });
      await tryRun('syncSub', () async {
        await _syncSub?.cancel();
        _syncSub = null;
      });
      await tryRun('attachmentPathSub', () async {
        await _attachmentPathSub?.cancel();
        _attachmentPathSub = null;
        // Cancel the debounce timer so no new flush is scheduled, and
        // drop the still-pending accumulator since the subscription is
        // gone. Any flush *already in flight* is awaited below so its
        // `resurrectByPaths` writer transaction settles before
        // `_queue` disposal — otherwise teardown can race
        // a flush still mid-transaction and trip drift's "used after
        // close" guard.
        _attachmentPathFlushTimer?.cancel();
        _attachmentPathFlushTimer = null;
        _pendingPathResurrections.clear();
      });
      final pendingPathFlush = _attachmentPathFlushInFlight;
      _attachmentPathFlushInFlight = null;
      if (pendingPathFlush != null) {
        await tryRun(
          'attachmentPathFlush',
          () async => pendingPathFlush,
        );
      }
      // Wait for fire-and-forget enqueues spawned from the now-
      // cancelled subscription before we tear the queue down.
      if (_inFlightEnqueues.isNotEmpty) {
        await tryRun(
          'inFlightEnqueues',
          () async => Future.wait(_inFlightEnqueues.toList()),
        );
      }
      await tryRun('bridge', _bridge.stop);

      final gapRecovery = _gapRecoveryInFlight;
      if (gapRecovery != null) {
        await tryRun('gapRecovery', () async => gapRecovery);
      }

      await tryRun('queue', _queue.dispose);
    } finally {
      _started = false;
    }

    _logging.log(
      LogDomain.sync,
      'queue.coordinator.stopped',
      subDomain: _logSub,
    );
  }
}
