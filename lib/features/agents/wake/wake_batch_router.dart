part of 'wake_orchestrator.dart';

/// Notification-batch routing of [WakeOrchestrator]: token matching,
/// suppression checks, and the awaiting-content gate.
extension WakeBatchRouter on WakeOrchestrator {
  void _onBatch(Set<String> tokens) {
    if (_subscriptions.isEmpty) {
      _log(
        'batch: ${tokens.length} token(s), 0 subscriptions — ignoring',
        subDomain: 'onBatch',
      );
      return;
    }
    // Immediate drains are collected and dispatched ONCE after the whole
    // batch is routed: a mid-loop processNext() would dequeue the first
    // immediate subscription's job synchronously, so a second subscription
    // matching the same batch would find nothing to merge into and enqueue
    // a duplicate — the agent would evaluate the same batch twice.
    //
    // Deadline arming is deferred to the same point: a deferred subscription
    // whose tokens merged into a sibling's immediate job must not arm a
    // deadline — the job dispatches this pass and leaves the queue empty, so
    // nothing would ever clear that countdown. Deciding after the loop makes
    // the outcome independent of subscription registration order.
    var immediateDrainRequested = false;
    final immediateDrainAgents = <String>{};
    final deadlineRequests = <String, DateTime>{};
    for (final sub in _subscriptions) {
      // 1. Check whether any token matches the subscription's entity IDs.
      //    A "direct" match means the agent's own entity was edited
      //    (token in tokens AND propagated::token NOT in tokens). A
      //    "propagated" match means the token only arrived via parent
      //    fan-out or a link side-effect (propagated::token in tokens).
      //    Pure-propagated matches can opt into daily-digest deferral; any
      //    direct match, and task-agent subscriptions that disable the
      //    propagated deferral policy, keep the existing fast-throttle
      //    behaviour.
      final matched = tokens.intersection(sub.matchEntityIds);
      final propagatedMatched = sub.matchEntityIds
          .where((id) => tokens.contains(propagatedNotification(id)))
          .toSet();
      // The same id present in both raw and wrapped form means the raw
      // emission was just bookkeeping for legacy listeners — treat the
      // match as propagated for the agent's deferral decision.
      final trueDirect = matched.difference(propagatedMatched);
      // Markers name the entity they concern, so a marker arriving in a
      // later batch than its write still reaches the agent watching it.
      final flushMatched = sub.matchEntityIds
          .where((id) => tokens.contains(wakeFlushNotification(id)))
          .toSet();
      final imageMatched = sub.matchEntityIds
          .where((id) => tokens.contains(imageAnalysisNotification(id)))
          .toSet();
      final allMatched = matched
          .union(propagatedMatched)
          .union(flushMatched)
          .union(imageMatched);
      if (allMatched.isEmpty) continue;

      _log(
        'matched ${allMatched.length} token(s) for '
        '${DomainLogger.sanitizeId(sub.agentId)} '
        '(sub: ${DomainLogger.sanitizeId(sub.id)}, '
        'direct=${trueDirect.length}, '
        'propagated=${propagatedMatched.length})',
        subDomain: 'onBatch',
      );

      // 2. Apply post-execution self-notification suppression. Only the
      //    agent's own echo is suppressed: a change made by anyone else to an
      //    entity the agent also wrote is news to it.
      final hasExternalChange = _hasExternalChange(tokens, allMatched);
      if (!hasExternalChange && _isSuppressed(sub.agentId, allMatched)) {
        _log(
          'suppressed self-notification for '
          '${DomainLogger.sanitizeId(sub.agentId)} '
          'matched=${allMatched.map(DomainLogger.sanitizeId)}',
          subDomain: 'suppression',
        );
        _auditRouted(sub, allMatched, WakeDecisionCause.selfNotification);
        continue;
      }
      _log(
        'not suppressed for ${DomainLogger.sanitizeId(sub.agentId)} '
        'matched=${allMatched.map(DomainLogger.sanitizeId)} '
        'suppression=${_suppression.debugState(sub.agentId)}',
        subDomain: 'suppression',
      );

      // 3. Apply optional fine-grained predicate before any queueing path.
      final predicate = sub.predicate;
      if (predicate != null && !predicate(allMatched)) continue;

      if (sub.reportStaleOnly) {
        _auditRouted(sub, allMatched, WakeDecisionCause.markedStaleOnly);
        _scheduleReportStale(sub.agentId, clock.now());
        _log(
          'marked report stale without scheduling a wake for '
          '${DomainLogger.sanitizeId(sub.agentId)}',
          subDomain: 'stale',
        );
        continue;
      }

      // Automatic inference is opt-in, but observation is not. Disabled task
      // agents keep their subscriptions and persist a stale watermark instead
      // of queueing a wake. While a manual wake is running, retain the existing
      // pre-registered suppression behavior so the agent's own writes do not
      // immediately make its freshly-produced report look stale.
      if (_automaticUpdatesDisabledAgents.contains(sub.agentId)) {
        final preRegisteredSelfNotification =
            !hasExternalChange &&
            runner.isRunning(sub.agentId) &&
            _isPreRegisteredSuppressed(sub.agentId, allMatched);
        if (preRegisteredSelfNotification) {
          _log(
            'suppressed in-flight self-notification for disabled automation '
            '${DomainLogger.sanitizeId(sub.agentId)}',
            subDomain: 'stale',
          );
          _auditRouted(sub, allMatched, WakeDecisionCause.selfNotification);
          continue;
        }
        _auditRouted(sub, allMatched, WakeDecisionCause.automaticUpdatesOff);
        _scheduleReportStale(sub.agentId, clock.now());
        _log(
          'marked report stale instead of scheduling automatic inference for '
          '${DomainLogger.sanitizeId(sub.agentId)}',
          subDomain: 'stale',
        );
        continue;
      }

      // A task agent's cadence decides how soon a change runs. Agents
      // without one (every non-task agent) keep the standard window and
      // ignore the markers, which only task-side actions emit.
      final cadence = wakeCadenceFor(sub.agentId);
      if (cadence != null && cadence.coalescingWindow == null) {
        // "Only after recordings": a change alone never starts a run. The
        // transcript path wakes the agent directly (requestContentWake).
        _auditRouted(sub, allMatched, WakeDecisionCause.markedStaleOnly);
        _scheduleReportStale(sub.agentId, clock.now());
        _log(
          'marked report stale for ${DomainLogger.sanitizeId(sub.agentId)}: '
          'its cadence waits for a recording',
          subDomain: 'cadence',
        );
        continue;
      }
      // Finished work (a stopped timer, a task marked done) takes every
      // pending change with it now, instead of waiting out the cadence.
      final drainNow =
          sub.drainImmediately ||
          (flushMatched.isNotEmpty &&
              (cadence?.flushesOnFinishedWork ?? false));
      // An image analysis brings the next run to within a minute, so a few
      // images taken in a row share one run soon after the last of them.
      final pullsForwardForImage =
          imageMatched.isNotEmpty &&
          (cadence?.respondsToImageAnalysis ?? false);

      // The fast-drain bit drives both the queued job's [hasDirectMatch] flag
      // and the throttle-gate escalation below. Task-agent subscriptions
      // deliberately treat propagated child updates as fast-drain updates so
      // task titles/summaries do not wait until the next daily digest slot.
      final usesFastThrottle =
          trueDirect.isNotEmpty ||
          flushMatched.isNotEmpty ||
          !sub.deferPropagatedMatches;

      // 4. During-execution gate: when the agent is actively executing,
      //    silently queue the notification for the drain re-check instead
      //    of going through the throttle/defer path. The drain re-check
      //    uses _isPreRegisteredSuppressed (with actual subscription IDs)
      //    and _isSuppressed (with actual mutation records) to distinguish
      //    the agent's own writes from legitimate external changes.
      //    This avoids creating spurious countdown timers and prevents
      //    the double-run race where the safety-net dequeues a job during
      //    its async gap.
      if (runner.isRunning(sub.agentId)) {
        final merged = queue.mergeTokens(
          sub.agentId,
          allMatched,
          isDirect: usesFastThrottle,
          markImmediate: drainNow,
          isExternal: hasExternalChange,
        );
        if (!merged) {
          final counter = _wakeCounters[sub.agentId] ?? 0;
          _wakeCounters[sub.agentId] = counter + 1;
          queue.enqueue(
            WakeJob(
              runKey: RunKeyFactory.forSubscription(
                agentId: sub.agentId,
                subscriptionId: sub.id,
                batchTokens: allMatched,
                wakeCounter: counter,
                timestamp: clock.now(),
              ),
              agentId: sub.agentId,
              reason: WakeReason.subscription.name,
              triggerTokens: Set<String>.from(allMatched),
              reasonId: sub.id,
              createdAt: clock.now(),
              hasDirectMatch: usesFastThrottle,
              drainImmediately: drainNow,
              hasExternalChange: hasExternalChange,
            ),
          );
        }
        _log(
          '${DomainLogger.sanitizeId(sub.agentId)} executing — '
          '${merged ? 'merged tokens into queued job' : 'queued for drain re-check'} '
          '(fastThrottle=$usesFastThrottle)',
          subDomain: 'running',
        );
        continue;
      }

      // 5. Throttle gate: when the agent is throttled (but not executing),
      //    merge tokens into the queued job or enqueue a new one so the
      //    deferred drain timer can pick it up. Immediate-drain
      //    subscriptions clear the deadline instead — the only way one
      //    exists for them is hydration of a pre-policy `nextWakeAt`, and
      //    honouring it would defer exactly the wake this policy exists to
      //    dispatch (the drain re-check also skips throttled agents, so a
      //    stale deadline would strand the job).
      if (drainNow && _isThrottled(sub.agentId)) {
        clearThrottle(sub.agentId);
      } else if (_isThrottled(sub.agentId)) {
        final deadline = _throttle.deadlineFor(sub.agentId);
        final merged = queue.mergeTokens(
          sub.agentId,
          allMatched,
          isDirect: usesFastThrottle,
          isExternal: hasExternalChange,
        );
        // Escalate the deadline when a direct match arrives on top of a
        // morning-deferred slot — leaving the user's edit waiting until
        // 06:00 because earlier propagation already armed a long timer
        // would defeat the entire policy. The same pull applies to an image
        // analysis inside an hour-long window. A deadline only ever moves
        // earlier: an image never extends a countdown already running.
        if (usesFastThrottle && deadline != null) {
          final pulled = _requestedDeadline(
            sub.agentId,
            clock.now(),
            pullsForwardForImage: pullsForwardForImage,
          );
          if (pulled.isBefore(deadline)) {
            _log(
              'escalating ${DomainLogger.sanitizeId(sub.agentId)} '
              'deadline from $deadline to $pulled '
              '(${pullsForwardForImage ? 'image analysis' : 'fast-throttle match during propagated deferral'})',
              subDomain: 'throttle',
            );
            unawaited(
              _setThrottleDeadline(sub.agentId, customDeadline: pulled),
            );
          }
        }
        _log(
          '${DomainLogger.sanitizeId(sub.agentId)} throttled until $deadline — '
          '${merged ? 'merged tokens' : 'enqueuing for deferred drain'}',
          subDomain: 'throttle',
        );
        if (merged) continue;
        // Fall through to enqueue a new job for the deferred drain.
      }

      // 6. Derive a deterministic run key and enqueue.
      final counter = _wakeCounters[sub.agentId] ?? 0;
      _wakeCounters[sub.agentId] = counter + 1;

      final now = clock.now();
      final runKey = RunKeyFactory.forSubscription(
        agentId: sub.agentId,
        subscriptionId: sub.id,
        batchTokens: allMatched,
        wakeCounter: counter,
        timestamp: now,
      );

      final job = WakeJob(
        runKey: runKey,
        agentId: sub.agentId,
        reason: WakeReason.subscription.name,
        triggerTokens: Set<String>.from(allMatched),
        reasonId: sub.id,
        createdAt: clock.now(),
        hasDirectMatch: usesFastThrottle,
        drainImmediately: drainNow,
        hasExternalChange: hasExternalChange,
      );

      // Attempt to merge tokens into an existing queued job for this agent
      // before enqueuing a new one; this coalesces rapid-fire notifications.
      if (!queue.mergeTokens(
        sub.agentId,
        allMatched,
        isDirect: usesFastThrottle,
        markImmediate: drainNow,
        isExternal: hasExternalChange,
      )) {
        queue.enqueue(job);
      }

      // Immediate-drain subscriptions — and finished work — dispatch after
      // the batch finishes routing: no deadline, no countdown. See
      // [AgentSubscription.drainImmediately].
      if (drainNow) {
        _log(
          'immediate drain for ${DomainLogger.sanitizeId(sub.agentId)}: '
          'dispatching without throttle deadline, '
          'triggers=${allMatched.map(DomainLogger.sanitizeId).join(',')}',
          subDomain: 'defer',
        );
        immediateDrainRequested = true;
        immediateDrainAgents.add(sub.agentId);
        continue;
      }

      // Awaiting-content agents (newly-created task agents on blank tasks)
      // do not get a throttle deadline — surfacing a 2-minute countdown for
      // a task with nothing to analyze is just noise. The job stays in the
      // queue and the content gate will skip it until real content arrives.
      // Once content does arrive, _shouldSkipForAwaitingContent clears the
      // flag and from then on the normal throttle applies.
      if (isAwaitingContent(sub.agentId)) {
        _log(
          'skipping throttle deadline for '
          '${DomainLogger.sanitizeId(sub.agentId)} '
          '(awaiting content, no countdown surfaced)',
          subDomain: 'awaitContent',
        );
        continue;
      }

      // Defer-first: instead of dispatching immediately, set a throttle
      // deadline and schedule a deferred drain. Fast-throttle matches use the
      // agent's coalescing window (two minutes, or its cadence's); an image
      // analysis caps that at a minute; pure-propagated matches from
      // subscriptions that opted into digest deferral use the next 06:00 so
      // project agents do not burn LLM tokens on every incidental fan-out.
      final requested = usesFastThrottle
          ? _requestedDeadline(
              sub.agentId,
              now,
              pullsForwardForImage: pullsForwardForImage,
            )
          : nextOccurrenceOf(
              now,
              hour: AgentSchedules.projectDailyDigestHour,
            );
      // Recorded, not armed — the decision happens after the loop. The
      // fastest request wins when several subscriptions defer the same
      // agent.
      deadlineRequests.update(
        sub.agentId,
        (existing) => requested.isBefore(existing) ? requested : existing,
        ifAbsent: () => requested,
      );

      _log(
        'deferred wake for ${DomainLogger.sanitizeId(sub.agentId)}: '
        'drain requested at $requested'
        '${usesFastThrottle ? '' : ' (morning)'}, '
        'reason=subscription, '
        'sub=${DomainLogger.sanitizeId(sub.id)}, '
        'triggers=${allMatched.map(DomainLogger.sanitizeId).join(',')}',
        subDomain: 'defer',
      );
    }
    // Arm the deferred deadlines first so other agents' queued jobs are
    // throttled before the dispatch below can reach them — then one
    // dispatch for the whole batch (see the loop-head comment).
    deadlineRequests.forEach((agentId, customDeadline) {
      if (immediateDrainAgents.contains(agentId)) {
        _log(
          'skipping deadline for ${DomainLogger.sanitizeId(agentId)}: '
          'its tokens merged into an immediate job dispatching this batch — '
          'arming would leave a countdown with no work behind it',
          subDomain: 'defer',
        );
        return;
      }
      unawaited(_setThrottleDeadline(agentId, customDeadline: customDeadline));
    });
    if (immediateDrainRequested) _requestDrain();
  }

  /// When a fast match for [agentId] at [now] asks to run: after the agent's
  /// coalescing window, or — for an image analysis — after at most
  /// [imageAnalysisWindow].
  DateTime _requestedDeadline(
    String agentId,
    DateTime now, {
    required bool pullsForwardForImage,
  }) {
    final window = _coalescingWindowFor(agentId);
    return now.add(
      pullsForwardForImage && imageAnalysisWindow < window
          ? imageAnalysisWindow
          : window,
    );
  }

  /// Whether anything but an agent's run announced a change to one of
  /// [matchedIds] in the batch [tokens].
  bool _hasExternalChange(Set<String> tokens, Set<String> matchedIds) =>
      matchedIds
          .expand(
            (id) => [
              id,
              propagatedNotification(id),
              wakeFlushNotification(id),
              imageAnalysisNotification(id),
            ],
          )
          .any(
            (token) =>
                tokens.contains(token) &&
                !tokens.contains(agentWriteNotification(token)),
          );

  /// Returns `true` when all [matchedTokens] are covered by the agent's
  /// recently mutated entries (i.e., the agent wrote those entities itself)
  /// and the mutation record has not expired.
  bool _isSuppressed(String agentId, Set<String> matchedTokens) {
    return _suppression.isSuppressed(agentId, matchedTokens);
  }

  /// Returns `true` when all [matchedTokens] are covered by the agent's
  /// pre-registered suppression (conservative over-approximation set before
  /// execution starts).
  ///
  /// Only used during the drain re-check, NOT during `_onBatch`.
  ///
  /// No TTL — the suppression is explicitly cleared in [_executeJob] after
  /// the executor returns (both success and failure paths). Using a TTL would
  /// cause the suppression to expire mid-execution for long-running agents,
  /// allowing their own writes to trigger spurious follow-up wakes.
  bool _isPreRegisteredSuppressed(
    String agentId,
    Set<String> matchedTokens,
  ) {
    return _suppression.isPreRegisteredSuppressed(agentId, matchedTokens);
  }

  void _scheduleReportStale(String agentId, DateTime occurredAt) {
    final pending = _pendingReportStaleAt[agentId];
    if (pending == null || occurredAt.isAfter(pending)) {
      _pendingReportStaleAt[agentId] = occurredAt;
    }
    if (!_reportStaleWritesInProgress.add(agentId)) return;
    unawaited(
      _serializeFreshnessWrite(
        agentId,
        () => _flushReportStaleWrites(agentId),
      ),
    );
  }

  /// Drains every stale watermark queued for [agentId], including ones
  /// queued while a write was in flight. [_persistReportStale] never throws,
  /// so the loop only ends once the queue is empty.
  Future<void> _flushReportStaleWrites(String agentId) async {
    try {
      while (true) {
        final occurredAt = _pendingReportStaleAt.remove(agentId);
        if (occurredAt == null) return;
        await _persistReportStale(agentId, occurredAt);
      }
    } finally {
      _reportStaleWritesInProgress.remove(agentId);
    }
  }

  /// Persists [occurredAt] as the report's stale watermark. Never throws:
  /// every failure is logged and swallowed.
  Future<void> _persistReportStale(
    String agentId,
    DateTime occurredAt,
  ) async {
    try {
      final stateUpdater = syncAgentStateUpdater;
      if (stateUpdater != null) {
        final changed = await stateUpdater(agentId, (state) {
          final persisted = state.reportStaleAt;
          if (persisted != null && !occurredAt.isAfter(persisted)) return null;
          return state.copyWith(
            reportStaleAt: occurredAt,
            updatedAt: clock.now(),
          );
        });
        if (changed) onPersistedStateChanged?.call(agentId);
        return;
      }

      final state = await repository.getAgentState(agentId);
      if (state == null) return;
      final persisted = state.reportStaleAt;
      if (persisted != null && !occurredAt.isAfter(persisted)) return;

      final updated = state.copyWith(
        reportStaleAt: occurredAt,
        updatedAt: clock.now(),
      );
      final writer = syncEntityWriter;
      if (writer != null) {
        await writer(updated);
      } else {
        await repository.upsertEntity(updated);
      }
      onPersistedStateChanged?.call(agentId);
    } catch (error, stackTrace) {
      logError(
        'failed to persist stale report watermark for '
        '${DomainLogger.sanitizeId(agentId)}',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // ── Content-gating ────────────────────────────────────────────────────────

  /// Returns `true` if the job should be skipped because the agent is in
  /// content-awaiting mode and its subject entity doesn't have content yet.
  ///
  /// When content IS found, clears the `awaitingContent` flag on the agent
  /// state so subsequent wakes proceed normally.
  ///
  /// Whenever this method returns `false` because the persisted state shows
  /// the agent is no longer awaiting content (state missing, flag already
  /// cleared, or no active entity slot to gate on), the in-memory mirror is
  /// dropped so it cannot stay falsely `true` and silence countdowns
  /// indefinitely. Truly indeterminate paths (no content checker for the
  /// active slot, exceptions) leave the mirror untouched — they fail open
  /// without lying about state.
  ///
  /// Dispatch is per-slot: a task slot routes to [taskContentChecker], an event
  /// slot to [eventContentChecker]. There is no cross-slot fallback, so an
  /// event id can never be handed to the task checker (or vice versa).
  Future<bool> _shouldSkipForAwaitingContent(WakeJob job) async {
    try {
      final state = await repository.getAgentState(job.agentId);
      if (state == null || !state.awaitingContent) {
        // Persisted state says not awaiting — drop any stale mirror entry
        // so future notifications surface the normal countdown.
        _agentsAwaitingContent.remove(job.agentId);
        return false;
      }

      // Each agent kind links only its own entity type, so exactly one active
      // slot is populated; the task-first ordering below is never exercised for
      // a real event agent. If both were ever set, task wins and the wake still
      // fails open — it can never starve a working agent.
      final slots = state.slots;
      final String? entityId;
      final AgentContentChecker? checker;
      if (slots.activeTaskId != null) {
        entityId = slots.activeTaskId;
        checker = taskContentChecker;
      } else if (slots.activeEventId != null) {
        entityId = slots.activeEventId;
        checker = eventContentChecker;
      } else {
        entityId = null;
        checker = null;
      }

      if (entityId == null) {
        // Awaiting flag is set but there is no gated entity. The agent is
        // about to run; drop the mirror so subsequent notifications use the
        // normal throttle.
        _agentsAwaitingContent.remove(job.agentId);
        return false;
      }

      if (checker == null) {
        // Indeterminate — we can't verify content state. Fail open and
        // leave the mirror as-is so the persisted flag still drives the
        // countdown suppression.
        return false;
      }

      final hasContent = await checker(entityId);
      if (!hasContent) {
        _log(
          'content-gate: skipping wake for '
          '${DomainLogger.sanitizeId(job.agentId)} '
          '(no content yet)',
          subDomain: 'contentGate',
        );
        return true;
      }

      // Content found — clear the flag and let the wake proceed.
      // Use syncEntityWriter so the transition propagates to other devices.
      _log(
        'content-gate: activating '
        '${DomainLogger.sanitizeId(job.agentId)} '
        '(content present)',
        subDomain: 'contentGate',
      );
      final cleared = state.copyWith(
        awaitingContent: false,
        updatedAt: clock.now(),
      );
      final writer = syncEntityWriter;
      if (writer != null) {
        await writer(cleared);
      } else {
        await repository.upsertEntity(cleared);
      }
      // Drop the in-memory mirror so subsequent subscription notifications
      // get the normal throttle countdown.
      _agentsAwaitingContent.remove(job.agentId);
      return false;
    } catch (e, s) {
      // Don't let content-check errors block the wake — proceed normally.
      // Mirror is intentionally left untouched: we don't know whether the
      // persisted flag still applies, so we fail open without rewriting
      // local state.
      logError(
        'content-gate: error checking content for '
        '${DomainLogger.sanitizeId(job.agentId)}',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }
}
