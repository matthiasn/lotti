part of 'outbox_service.dart';

/// Send/runner/backoff pipeline of [OutboxService]. Extracted into a
/// part-file mixin to keep the service file under the size limit; shared
/// state is reached through the [_OutboxServiceBase] accessors that the
/// concrete service satisfies with its own fields.
mixin _OutboxSend on _OutboxServiceBase {
  // Backoff gate + coalesced-log state — private to the send pipeline.
  DateTime? _nextSendAllowedAt;
  DateTime? _backoffScheduledAt;
  String? _lastLoggedSendNextState;
  DateTime? _lastLoggedSendNextStateAt;

  Future<void>? _activePrune;
  Future<void>? _activeWatchdog;

  void _startRunner() {
    _clientRunner = ClientRunner<int>(
      callback: (event) async {
        // clock.now() so fakeAsync-driven tests can advance the measured
        // wait deterministically (fake_async patches package:clock).
        final started = clock.now();
        await _activityGate.waitUntilIdle();
        final waitedMs = clock.now().difference(started).inMilliseconds;
        if (waitedMs > 50) {
          // Light instrumentation to correlate potential stalls.
          _loggingService.log(
            LogDomain.sync,
            'activityGate.wait ms=$waitedMs',
            subDomain: 'activityGate',
          );
        }
        await sendNext();
      },
    );

    // Prune `sent` outbox rows older than [SyncTuning.outboxSentRetention]
    // on startup (after a short grace window so it doesn't race init) and
    // then at [SyncTuning.outboxPruneInterval]. Error rows are kept forever
    // for forensic inspection. Without this, sent rows accumulate
    // indefinitely (observed: 395k on desktop, 265k on mobile) and slow
    // every outbox enqueue / dedup lookup.
    _pruneTimer?.cancel();
    Future<void> runPrune() async {
      if (_isDisposed) return;
      try {
        // Chunked DELETE so the writer lock is released between batches.
        // The unbounded variant held the writer for many seconds on
        // devices where the table had grown to hundreds of thousands of
        // sent rows (observed up to ~1M), stalling concurrent enqueue
        // and claim work for the duration of the delete. VACUUM is
        // skipped here because it rewrites the whole DB file on every
        // run and the periodic prune typically only releases a day's
        // worth of rows; the user-triggered Maintenance action enables
        // VACUUM for one-shot cleanup of large backlogs.
        final deleted = await _repository.pruneSentOutboxItemsChunked(
          retention: SyncTuning.outboxSentRetention,
        );
        if (deleted > 0) {
          _loggingService.log(
            LogDomain.sync,
            'prune.sent removed=$deleted '
            'retentionDays=${SyncTuning.outboxSentRetention.inDays}',
            subDomain: 'prune',
          );
        }
      } catch (e, st) {
        _loggingService.error(
          LogDomain.sync,
          e,
          stackTrace: st,
          subDomain: 'prune',
        );
      }
    }

    void requestPrune() {
      _activePrune ??= runPrune().whenComplete(() {
        _activePrune = null;
      });
    }

    // Kickoff once on startup. Delay so init and first-send paths do
    // not contend with the DELETE. Stored in a field so `dispose()` can
    // cancel it if the service is torn down before the 30s elapses —
    // otherwise the one-shot callback would pin the service instance
    // past disposal (retained by the Timer) and, without the internal
    // `_isDisposed` short-circuit, would race a closed DB.
    _startupPruneTimer?.cancel();
    _startupPruneTimer = Timer(const Duration(seconds: 30), () {
      _startupPruneTimer = null;
      requestPrune();
    });
    _pruneTimer = Timer.periodic(SyncTuning.outboxPruneInterval, (_) {
      requestPrune();
    });

    // Safety watchdog: if there are pending items and we appear idle (no
    // queued work), periodically nudge the runner. This recovers from missed
    // signals or platform-specific timer quirks after reconnects/resumes.
    Future<void> checkQueue() async {
      if (_isDisposed) return;
      try {
        final loggedIn = _matrixService?.isLoggedIn() ?? true;
        if (!loggedIn) {
          _loggingService.log(
            LogDomain.sync,
            'watchdog.skip notLoggedIn',
            subDomain: 'watchdog',
          );
          return;
        }
        final hasPending = (await _repository.fetchPending(
          limit: 1,
        )).isNotEmpty;
        if (_isDisposed) return;
        final idleQueue = _clientRunner.queueSize == 0;
        // A drained pass gives rows failed a window ago one more attempt
        // (OutboxProcessor), so failed rows never wait for the next write.
        final reason = !idleQueue
            ? null
            : hasPending
            ? 'watchdog: pending+loggedIn idleQueue → enqueue'
            : await _failedRecheckDue()
            ? 'watchdog: failed rows → drained pass'
            : null;
        if (!_isDisposed && reason != null) {
          _loggingService.log(LogDomain.sync, reason, subDomain: 'watchdog');
          enqueueNextSendRequest(delay: Duration.zero);
        }
      } catch (e, st) {
        _loggingService.error(
          LogDomain.sync,
          e,
          stackTrace: st,
          subDomain: 'watchdog',
        );
      }
    }

    _watchdogTimer?.cancel();
    _watchdogTimer = Timer.periodic(SyncTuning.outboxWatchdogInterval, (_) {
      _activeWatchdog ??= checkQueue().whenComplete(() {
        _activeWatchdog = null;
      });
    });
  }

  /// Whether a row that ran out of retries has waited a full window, so a
  /// drained pass would requeue it. Read from the rows themselves, so each
  /// is due one window after its own failure.
  Future<bool> _failedRecheckDue() async {
    final oldest = await _repository.oldestRequeueableFailure();
    return oldest != null &&
        clock.now().difference(oldest) >= SyncTuning.outboxFailedRequeueAfter;
  }

  /// Test seam for [_recordBackoff] — drives the zero/negative
  /// short-circuit and the monotonic-candidate logic directly.
  @visibleForTesting
  void debugRecordBackoff(Duration delay) => _recordBackoff(delay);

  /// Test seam pinning the backoff gate so [computeEnqueueDelay]'s
  /// past/future branches can be exercised without real waiting.
  @visibleForTesting
  DateTime? get debugNextSendAllowedAt => _nextSendAllowedAt;

  @visibleForTesting
  set debugNextSendAllowedAt(DateTime? value) => _nextSendAllowedAt = value;

  void _recordBackoff(Duration delay) {
    if (delay <= Duration.zero) return;
    final now = DateTime.now();
    _nextSendAllowedAt = extendBackoffGate(
      delay: delay,
      current: _nextSendAllowedAt,
      now: now,
    );
    _scheduleBackoffAt(_nextSendAllowedAt!);
  }

  void _scheduleBackoffAt(DateTime when) {
    if (_isDisposed) return;
    final scheduled = _backoffScheduledAt;
    if (scheduled != null && !when.isAfter(scheduled)) {
      return;
    }
    _backoffScheduledAt = when;
    final delay = when.difference(DateTime.now());
    enqueueNextSendRequest(
      delay: delay.isNegative ? Duration.zero : delay,
    );
  }

  @visibleForTesting
  Duration computeEnqueueDelay(Duration delay) => resolveEnqueueDelay(
    requested: delay,
    nextAllowedAt: _nextSendAllowedAt,
    now: DateTime.now(),
  );

  Future<bool> _drainOutbox() async {
    for (var pass = 0; pass < _maxDrainPasses; pass++) {
      if (_isDisposed) return false;
      if (!_activityGate.canProcess) {
        _loggingService.log(
          LogDomain.sync,
          'drain.paused activityGate.canProcess=false',
          subDomain: 'activityGate',
        );
        _recordBackoff(SyncTuning.outboxRetryDelay);
        return false;
      }
      final result = await _processor.processQueue();
      if (!result.shouldSchedule) {
        // Queue appears drained for now.
        return true;
      }
      final delay = result.nextDelay ?? Duration.zero;
      if (delay == Duration.zero) {
        // Immediate continue to the next item.
        continue;
      }
      // Non-zero delay indicates retry/error backoff; schedule and exit.
      _recordBackoff(delay);
      return false;
    }

    // Reached pass cap; proactively schedule an immediate continuation to avoid
    // stalling large backlogs on environments where external nudges are rare.
    // We attempt to check for pending items for observability, but schedule the
    // follow-up regardless as a safety net.
    try {
      final stillPending = (await _repository.fetchPending(
        limit: 1,
      )).isNotEmpty;
      _loggingService.log(
        LogDomain.sync,
        'drain.passCap stillPending=$stillPending → enqueueImmediate',
        subDomain: 'drain',
      );
    } catch (_) {
      // best-effort logging only
    }
    enqueueNextSendRequest(delay: Duration.zero);
    return false;
  }

  /// Single runner-callback entry point that drains the outbox.
  ///
  /// Short-circuits when Matrix sync is disabled or the session is logged out
  /// (notifying not-logged-in gate listeners when pending work is stranded),
  /// and honours the backoff gate set by failed sends. On a clear
  /// path it drains via [_drainOutbox], waits a short settle window so bursty
  /// enqueues coalesce into the next bundle, then drains once more. Never
  /// throws: any failure is logged and converted into a 15s backoff.
  ///
  /// Calls run one at a time, whoever makes them: each waits for the one
  /// before it. The release of orphaned claims at the start of a drain is
  /// only sound with no other drain of this service in flight, so this is
  /// enforced here rather than left to the ClientRunner. Does nothing once the
  /// service is disposed; [_activeSend] is the tail of the chain, which
  /// dispose awaits (ADR 0085).
  Future<void> sendNext() {
    if (_isDisposed) return Future<void>.value();
    final previous = _activeSend;
    late final Future<void> tracked;
    tracked = _sendNextAfter(previous).whenComplete(() {
      if (identical(_activeSend, tracked)) _activeSend = null;
    });
    _activeSend = tracked;
    return tracked;
  }

  Future<void> _sendNextAfter(Future<void>? previous) async {
    if (previous != null) await previous;
    if (_isDisposed) return;
    await _sendNext();
  }

  /// The last drain [sendNext] queued, if it has not finished. Every earlier
  /// one finishes before it, so awaiting it waits for them all. Dispose
  /// awaits it: a drain that outlived its service could still land a send
  /// after the next generation released that row and sent newer ones.
  Future<void>? _activeSend;

  /// Waits for the last queued send and any maintenance still using the DB.
  Future<void> _quiesceRunner() async {
    await Future.wait<void>([?_activeSend, ?_activePrune, ?_activeWatchdog]);
  }

  Future<void> _sendNext() async {
    try {
      final enableMatrix = await _journalDb.getConfigFlag(
        enableMatrixFlag,
      );

      if (!enableMatrix) {
        return;
      }

      // State snapshot to aid debugging of stuck outbox scenarios. Only
      // log when the tuple changes (transitions matter, steady state does
      // not), or after a long quiet period so the line does not disappear
      // entirely when the state is stable. The `pending` probe is a DB
      // query, so skip it entirely on ticks where the cheaper
      // (loggedIn, canProc) pair is unchanged and the quiet window has
      // not elapsed.
      try {
        // When no Matrix service is wired (a custom `messageSender` was
        // injected instead), `sendNext` can still deliver, so treat the
        // absence as "logged in" for this diagnostic line. The actual
        // login-gate short-circuit below still uses the strict check.
        final loggedIn = _matrixService?.isLoggedIn() ?? true;
        final canProc = _activityGate.canProcess;
        final partialKey = 'li=$loggedIn cp=$canProc';
        final now = DateTime.now();
        final lastAt = _lastLoggedSendNextStateAt;
        final lastState = _lastLoggedSendNextState;
        final partialChanged =
            lastState == null || !lastState.startsWith('$partialKey ');
        final elapsedOk =
            lastAt == null ||
            now.difference(lastAt) >= _coalescedLogMinInterval;
        if (partialChanged || elapsedOk) {
          final hasPending = (await _repository.fetchPending(
            limit: 1,
          )).isNotEmpty;
          _lastLoggedSendNextState = '$partialKey p=$hasPending';
          _lastLoggedSendNextStateAt = now;
          _loggingService.log(
            LogDomain.sync,
            'sendNext.state loggedIn=$loggedIn canProcess=$canProc pending=$hasPending',
            subDomain: 'sendNext',
          );
        }
      } catch (_) {
        // best-effort only
      }

      // Pause processing while not logged in. Do not schedule immediate retries
      // from here to avoid spin while logged out. Normal triggers (enqueue,
      // connectivity regain, UI actions) will re-nudge the outbox after login.
      if (_matrixService != null && !_matrixService.isLoggedIn()) {
        _loggingService.log(
          LogDomain.sync,
          'sendNext.loginGate.notLoggedIn',
          subDomain: 'sendNext',
        );
        // Notify listeners only when meaningful and outside startup grace:
        // - There are pending outbox items
        // - We are past the initial startup window
        final withinGrace =
            clock.now().difference(_createdAt) < _loginGateStartupGrace;
        if (!withinGrace && !_loginGateEventsController.isClosed) {
          final hasPending = (await _repository.fetchPending(
            limit: 1,
          )).isNotEmpty;
          if (hasPending) {
            _loginGateEventsController.add(null);
          }
        }
        return;
      }

      final nextAllowed = _nextSendAllowedAt;
      final now = DateTime.now();
      if (nextAllowed != null) {
        if (now.isBefore(nextAllowed)) {
          _scheduleBackoffAt(nextAllowed);
          return;
        }
        _nextSendAllowedAt = null;
        _backoffScheduledAt = null;
      }

      // sendNext runs one drain at a time and only a drain claims, so no
      // claim of ours is in flight: a `sending` row is an orphan of a
      // claim that ended without a mark. Release it before claiming, so it
      // goes out in its turn instead of after newer rows of the same entity
      // once its lease runs out (ADR 0085).
      final released = await _repository.releaseOrphanedClaims();
      if (released > 0) {
        _loggingService.log(
          LogDomain.sync,
          'released orphaned claims count=$released',
          subDomain: 'sendNext.release',
        );
      }

      // Drain the outbox in a single runner callback to avoid leaving the
      // latest item unsent (which can manifest as receivers being one behind).
      final firstDrained = await _drainOutbox();
      if (!firstDrained) return;

      // Allow recent enqueues to settle then attempt one more drain.
      await Future<void>.delayed(_postDrainSettle);
      if (_isDisposed) return;
      if (!_activityGate.canProcess) {
        _loggingService.log(
          LogDomain.sync,
          'sendNext.postSettle.paused activityGate.canProcess=false',
          subDomain: 'activityGate',
        );
        _recordBackoff(SyncTuning.outboxRetryDelay);
        return;
      }
      await _drainOutbox();
    } catch (exception, stackTrace) {
      _loggingService.error(
        LogDomain.sync,
        exception,
        stackTrace: stackTrace,
        subDomain: 'sendNext',
      );
      _recordBackoff(const Duration(seconds: 15));
    }
  }

  final _sendTimers = <Timer>{};

  void _cancelSendRequests() {
    for (final timer in _sendTimers) {
      timer.cancel();
    }
    _sendTimers.clear();
  }

  /// Schedules a [sendNext] pass after [delay], respecting the backoff gate.
  /// Each trigger owns a separate deadline, including the staggered reconnect
  /// retries. Disposal cancels all remaining timers before closing the runner.
  void enqueueNextSendRequest({
    Duration delay = const Duration(milliseconds: 1),
  }) {
    if (_isDisposed) return;
    late final Timer timer;
    timer = Timer(computeEnqueueDelay(delay), () {
      _sendTimers.remove(timer);
      _clientRunner.enqueueRequest(DateTime.now().millisecondsSinceEpoch);
    });
    _sendTimers.add(timer);
  }
}

/// Max number of drain passes in a single sendNext before yielding.
const int _maxDrainPasses = 2000;

/// Startup grace before the not-logged-in gate notifies listeners.
const Duration _loginGateStartupGrace = Duration(seconds: 5);

/// Minimum interval between repeated coalesced observability logs.
const Duration _coalescedLogMinInterval = Duration(seconds: 30);
