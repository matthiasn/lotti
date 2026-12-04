import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/notifications_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_sync_sender.dart';
import 'package:lotti/features/ai_consumption/repository/consumption_repository.dart';
import 'package:lotti/features/sync/embedding_vectors/embedding_vectors_sync.dart';
import 'package:lotti/features/sync/onboarding/onboarding_sync_service.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/features/sync/state/backfill_config_controller.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:meta/meta.dart';

part 'backfill_response_builders.dart';
part 'backfill_response_handler_internals.dart';

/// How [BackfillResponseHandler.settleOwnCounter] left an own-host counter.
enum OwnCounterSettlement {
  /// Its named payload covers it: bound to that payload and resent.
  bound,

  /// No payload carries it: burned, and the room was told so.
  burned,

  /// Not decidable yet: a live write may still land it, its reservation does
  /// not name the payload, or the payload's store is not wired yet.
  deferred,

  /// Already bound or burned, possibly by the resend's outbox writer.
  alreadySettled,
}

/// Handler for incoming backfill requests and responses.
/// Responds to backfill requests from other devices by looking up entries
/// in the sequence log and sending them (or a "deleted" response if purged).
///
/// Includes a per-counter response cooldown to prevent the same counter from
/// being responded to repeatedly across multiple request cycles (N-device
/// amplification prevention).
class BackfillResponseHandler {
  BackfillResponseHandler({
    required this._journalDb,
    required this._sequenceLogService,
    required this._outboxService,
    required this._loggingService,
    required this._vectorClockService,
    this._domainLogger,
    this._notificationsDb,
    this._onboardingSyncService,
    @visibleForTesting Duration? responseCooldown,
  }) : _responseCooldown =
           responseCooldown ?? SyncTuning.backfillResponseCooldown;

  final JournalDb _journalDb;
  final SyncSequenceLogService _sequenceLogService;

  /// Observes a peer's settled sequence head independently of response limits.
  /// The periodic request pass decides when to materialize and repair gaps.
  void Function(String hostId, int counter)? onSequenceHead;
  final OutboxService _outboxService;
  final DomainLogger _loggingService;
  final VectorClockService _vectorClockService;
  final DomainLogger? _domainLogger;
  final NotificationsDb? _notificationsDb;
  final OnboardingSyncService? _onboardingSyncService;
  final Duration _responseCooldown;

  /// Agent repository, injected after construction to avoid circular
  /// dependency. When set, backfill can look up agent entities and links.
  ///
  /// Own counters whose settlement waited for this store are settled again
  /// once it is wired.
  AgentRepository? get agentRepository => _agentRepository;
  set agentRepository(AgentRepository? repository) {
    _agentRepository = repository;
    _retrySettlementAwaitingStore();
  }

  AgentRepository? _agentRepository;

  /// Consumption repository, injected after construction (same rationale as
  /// [agentRepository]). When set, backfill can look up consumption events.
  ConsumptionRepository? get consumptionRepository => _consumptionRepository;
  set consumptionRepository(ConsumptionRepository? repository) {
    _consumptionRepository = repository;
    _retrySettlementAwaitingStore();
  }

  ConsumptionRepository? _consumptionRepository;

  /// AI configuration repository, injected after construction (same
  /// rationale as [agentRepository]). When set, backfill answers a counter of
  /// an AI configuration with the version or deletion held now (ADR 0136).
  AiConfigRepository? get aiConfigRepository => _aiConfigRepository;
  set aiConfigRepository(AiConfigRepository? repository) {
    _aiConfigRepository = repository;
    _retrySettlementAwaitingStore();
  }

  AiConfigRepository? _aiConfigRepository;

  /// The embedding-vectors register (ADR 0150), injected after the
  /// embedding pipeline is up. When set, backfill answers a counter of a
  /// vectors register with the version held now.
  EmbeddingVectorsSync? get embeddingVectors => _embeddingVectors;
  set embeddingVectors(EmbeddingVectorsSync? vectors) {
    _embeddingVectors = vectors;
    _retrySettlementAwaitingStore();
  }

  EmbeddingVectorsSync? _embeddingVectors;

  /// Set when an orphaned own counter could not be settled because its
  /// payload store was not wired yet.
  bool _settlementAwaitsStore = false;

  /// Tracks recently-responded (hostId, counter) pairs with their timestamp
  /// to prevent duplicate responses across request cycles.
  @visibleForTesting
  final recentlyResponded = <String, DateTime>{};

  /// Track total responses in the current time window for rate limiting.
  @visibleForTesting
  int responsesInWindow = 0;
  @visibleForTesting
  DateTime? windowStart;

  /// Settle an own-host counter that nothing has bound yet: no row, a
  /// `reserved` row, or a released (`burnPending`) one. This is the single
  /// decision every own-counter path uses — the backfill responder, the VC
  /// release handler and startup reconciliation — and it is what
  /// `specs/tla/SyncSequence.tla` model-checks as `Settle` and `Respond`:
  ///
  /// 1. If the reservation names its payload (on the row, in the settings
  ///    database record kept when the row insert failed, or in the live
  ///    process's pending map) and that payload's own-host clock covers the
  ///    counter, the write landed — or a later write of the same payload
  ///    superseded it. Bind the counter and resend the payload.
  /// 2. Otherwise, if this process may still land the counter, or the
  ///    payload's store is not wired yet, defer.
  /// 3. Otherwise, if a `reserved` row does not name its payload, nothing can
  ///    prove it either way: defer.
  /// 4. Otherwise no payload carries the counter: burn it authoritatively.
  ///
  /// Whether the counter is pending is read before the payload clock. A
  /// counter that is not pending cannot become pending again, so its payload
  /// cannot land between the two reads and turn a burn into a false one.
  ///
  /// Settlement always durably resends the current payload before binding.
  /// A previous batch response may have failed silently or sent an older version.
  Future<OwnCounterSettlement> settleOwnCounter({
    required String hostId,
    required int counter,
  }) async => _settleOwnCounter(
    hostId: hostId,
    counter: counter,
    row: await _sequenceLogService.getEntryByHostAndCounter(hostId, counter),
  );

  /// [settleOwnCounter] for a caller that has already read the counter's
  /// sequence [row]. Successful resends extend [sentPayloads] for ordinary
  /// batch responses; existing keys never suppress a settlement enqueue.
  Future<OwnCounterSettlement> _settleOwnCounter({
    required String hostId,
    required int counter,
    required SyncSequenceLogItem? row,
    Set<VcPayloadRef>? sentPayloads,
  }) async {
    final status = row == null ? null : SyncSequenceStatus.values[row.status];
    if (status != null &&
        status != SyncSequenceStatus.reserved &&
        status != SyncSequenceStatus.burnPending) {
      return OwnCounterSettlement.alreadySettled;
    }

    final pending = _vectorClockService.isPending(
      hostId: hostId,
      counter: counter,
    );
    // A reservation whose sequence-log insert failed lives in the settings
    // database until recovery migrates it; it counts as a `reserved` row.
    final fallback = row == null
        ? await _vectorClockService.unrecordedReservation(
            hostId: hostId,
            counter: counter,
          )
        : null;
    if (row == null && fallback == null) {
      // Recovery migration inserts the sequence row before removing the settings
      // fallback. It can run between our two reads, so two misses do not prove
      // there was no intent. Re-read the destination after the fallback miss.
      final migratedRow = await _sequenceLogService.getEntryByHostAndCounter(
        hostId,
        counter,
      );
      if (migratedRow != null) {
        // A non-null row skips the fallback lookup, bounding this retry to once.
        return _settleOwnCounter(
          hostId: hostId,
          counter: counter,
          row: migratedRow,
          sentPayloads: sentPayloads,
        );
      }
    }
    final reserved = status == SyncSequenceStatus.reserved || fallback != null;
    final rowEntryId = row?.entryId;
    final payload = rowEntryId != null
        ? (
            id: rowEntryId,
            type: SyncSequencePayloadType.values[row!.payloadType],
          )
        : fallback?.payload ??
              _vectorClockService.pendingPayload(
                hostId: hostId,
                counter: counter,
              );

    if (payload != null) {
      if (!_payloadStoreWired(payload.type)) {
        _settlementAwaitsStore = true;
        _trace(
          'settleOwnCounter deferred: ${payload.type.name} store not wired '
          'hostId=$hostId counter=$counter',
          subDomain: 'backfill.settle',
        );
        return OwnCounterSettlement.deferred;
      }
      final state = await _loadPayloadClockState(
        payloadId: payload.id,
        payloadType: payload.type,
      );
      final ownCounter = state.vectorClock?.vclock[hostId];
      if (state.exists && ownCounter != null && ownCounter >= counter) {
        // Resend first, bind after: the row stays unsettled until the payload
        // is durably queued, so a failed or interrupted resend is retried by
        // the next request or startup instead of hiding behind `received`.
        // A crash in between at worst sends the payload twice.
        final now = clock.now();
        final durablePayloads = <VcPayloadRef>{};
        await _answerFromEntry(
          hostId: hostId,
          counter: counter,
          entry: SyncSequenceLogItem(
            hostId: hostId,
            counter: counter,
            entryId: payload.id,
            payloadType: payload.type.index,
            originatingHostId: hostId,
            status: SyncSequenceStatus.received.index,
            createdAt: now,
            updatedAt: now,
            requestCount: 0,
          ),
          // Batch deduplication is only evidence of an attempted resend. Even
          // an earlier durable resend may predate the payload version we bind.
          sentPayloads: durablePayloads,
          durable: true,
        );
        // The outbox can bind the row itself. If our guarded bind then loses,
        // the ordinary response path must not enqueue this payload again.
        sentPayloads?.addAll(durablePayloads);
        final bound = await _sequenceLogService.bindOwnCounter(
          hostId: hostId,
          counter: counter,
          entryId: payload.id,
          payloadType: payload.type,
        );
        _trace(
          'settleOwnCounter resent hostId=$hostId counter=$counter '
          'payloadId=${payload.id} type=${payload.type.name} '
          'payloadCounter=$ownCounter bound=$bound',
          subDomain: 'backfill.settle',
        );
        return bound
            ? OwnCounterSettlement.bound
            : OwnCounterSettlement.alreadySettled;
      }
    }

    if (pending) {
      _trace(
        'settleOwnCounter deferred: reservation still live '
        'hostId=$hostId counter=$counter',
        subDomain: 'backfill.settle',
      );
      return OwnCounterSettlement.deferred;
    }
    if (reserved && payload == null) {
      _trace(
        'settleOwnCounter deferred: reservation names no payload '
        'hostId=$hostId counter=$counter',
        subDomain: 'backfill.settle',
      );
      return OwnCounterSettlement.deferred;
    }

    await _sendUnresolvableResponse(
      hostId: hostId,
      counter: counter,
      payloadType: payload?.type,
    );
    return OwnCounterSettlement.burned;
  }

  /// Startup and periodic reconciliation of unsettled own counters: released
  /// reservations still `burnPending`, and `reserved` rows naming a payload.
  /// Live pending writes stay deferred; finished scopes and crashed writers
  /// can be settled on any pass.
  /// Resends this device's own write at counter 0, if it made one.
  ///
  /// Builds before ADR 0080 gave a new host counter 0 first. Gap detection
  /// starts at counter 1, so if that write's message was lost no peer ever
  /// asks for it. The host still holds it, so it sends the payload's
  /// current version once, through the ordinary backfill answer, and the
  /// peers receive a version that covers the lost write. A host without a
  /// row at counter 0 — every host a later build created — sends nothing:
  /// settling a counter it never issued would burn it. Returns whether
  /// anything was sent. The resend is durable: a failure to queue it throws,
  /// so the caller does not record the resend as done and tries again.
  Future<bool> resendOwnCounterZero() async {
    await _vectorClockService.initialized;
    final host = await _vectorClockService.getHost();
    if (host == null) return false;
    final row = await _sequenceLogService.getEntryByHostAndCounter(host, 0);
    if (row == null) return false;
    // An agent payload's store is attached after startup; resending before
    // then would answer nothing, and the caller would record it as done.
    final type = SyncSequencePayloadType.values[row.payloadType];
    if (!_payloadStoreWired(type)) {
      throw StateError('the ${type.name} store is not attached yet');
    }
    return _processBackfillEntry(
      hostId: host,
      counter: 0,
      sentPayloads: <VcPayloadRef>{},
      durable: true,
    );
  }

  /// Resends, and rebinds, every own counter recorded as a non-event that a
  /// payload in fact carries.
  ///
  /// Before ADR 0077 a create could reserve a counter under one id and write
  /// the entry under another; the reservation was then burned, so peers
  /// recorded the counter as a non-event and never asked for the write it
  /// carried. A payload whose clock holds exactly that own counter proves it
  /// was written. Each is resent first, durably, then its row rebound to the
  /// payload, as a settlement resends before it binds; a failure propagates,
  /// so the caller tries again. Journal entries and entry links are swept:
  /// ADR 0077 found the misnamed reservations in journal creates only.
  /// Returns how many counters were resent.
  Future<int> resendBurnedOwnCountersCarried() async {
    await _vectorClockService.initialized;
    final host = await _vectorClockService.getHost();
    if (host == null) return 0;
    final burned = await _sequenceLogService.burnedOwnCountersWithoutPayload(
      host,
    );
    if (burned.isEmpty) return 0;
    var resent = 0;
    Future<void> sweep(
      Stream<List<({String id, Map<String, int>? vectorClock})>> pages,
      SyncSequencePayloadType payloadType,
    ) async {
      await for (final page in pages) {
        for (final (:id, :vectorClock) in page) {
          final counter = vectorClock?[host];
          if (counter == null || !burned.remove(counter)) continue;
          final now = clock.now();
          await _answerFromEntry(
            hostId: host,
            counter: counter,
            entry: SyncSequenceLogItem(
              hostId: host,
              counter: counter,
              entryId: id,
              payloadType: payloadType.index,
              originatingHostId: host,
              status: SyncSequenceStatus.received.index,
              createdAt: now,
              updatedAt: now,
              requestCount: 0,
            ),
            sentPayloads: <VcPayloadRef>{},
            durable: true,
          );
          await _sequenceLogService.rebindBurnedOwnCounter(
            hostId: host,
            counter: counter,
            entryId: id,
            payloadType: payloadType,
          );
          resent++;
        }
        if (burned.isEmpty) return;
      }
    }

    await sweep(
      _journalDb.streamEntriesWithVectorClock(),
      SyncSequencePayloadType.journalEntity,
    );
    if (burned.isNotEmpty) {
      await sweep(
        _journalDb.streamEntryLinksWithVectorClock(),
        SyncSequencePayloadType.entryLink,
      );
    }
    return resent;
  }

  Future<void> settleOrphanedOwnCounters() async {
    await _vectorClockService.initialized;
    final hostId = await _vectorClockService.getHost();
    if (hostId == null) return;
    _settlementAwaitsStore = false;
    final counters = await _sequenceLogService.settleableOwnCountersForHost(
      hostId: hostId,
    );
    if (counters.isEmpty) return;

    final outcomes = <OwnCounterSettlement, int>{};
    for (final counter in counters) {
      try {
        final outcome = await settleOwnCounter(
          hostId: hostId,
          counter: counter,
        );
        outcomes[outcome] = (outcomes[outcome] ?? 0) + 1;
      } catch (error, stackTrace) {
        _loggingService.error(
          LogDomain.sync,
          error,
          message:
              'own counter settlement failed host=$hostId counter=$counter; '
              'periodic recovery will retry',
          stackTrace: stackTrace,
          subDomain: 'backfill.settle',
        );
      }
    }
    _loggingService.log(
      LogDomain.sync,
      'settleOrphanedOwnCounters host=$hostId attempted=${counters.length} '
      '${[for (final e in outcomes.entries) '${e.key.name}=${e.value}'].join(' ')}',
      subDomain: 'backfill.settle',
    );
  }

  /// Handle an incoming batched backfill request from another device.
  /// Iterates over all requested entries and for each:
  /// - If we have the entry: re-send it via normal sync
  /// - If the entry was deleted/purged: send a deleted response
  /// - If we don't have it in our log: ignore (another device may have it)
  ///
  /// Note: If backfill is disabled, requests are silently ignored to conserve
  /// bandwidth on metered/slow networks.
  Future<void> handleBackfillRequest(SyncBackfillRequest request) async {
    try {
      // Skip our own backfill requests — they echo back via the Matrix room
      // after the SentEventRegistry TTL expires. Without this guard, we'd
      // process our own requests in a hot-loop.
      await _vectorClockService.initialized;
      final myHost = await _vectorClockService.getHost();
      if (myHost != null && request.requesterId == myHost) {
        _trace(
          'skipping own request (${request.entries.length} entries)',
          subDomain: 'backfill.skipSelf',
        );
        return;
      }

      // Check if backfill is enabled
      final enabled = await isBackfillEnabled();
      if (!enabled) {
        _trace(
          'backfill disabled, ignoring ${request.entries.length} entries from=${request.requesterId}',
          subDomain: 'backfill.disabled',
        );
        return;
      }

      final head = request.requesterSequenceHead;
      if (head != null && head > 0 && request.requesterId.isNotEmpty) {
        onSequenceHead?.call(request.requesterId, head);
      }

      // Clean expired cooldown entries at the start of each batch
      _cleanExpiredCooldowns();

      // Check rate limit before processing
      if (_isRateLimited()) {
        _trace(
          'rate limited, ignoring ${request.entries.length} entries from=${request.requesterId} ($responsesInWindow responses in current window)',
          subDomain: 'backfill.rateLimited',
        );
        return;
      }

      final onboardingCoverage = await _onboardingSyncService
          ?.activeOutboundCoverageForRequester(request.requesterId);
      final coverageFilteredEntries = onboardingCoverage == null
          ? request.entries
          : request.entries
                .where(
                  (entry) =>
                      entry.counter > (onboardingCoverage[entry.hostId] ?? -1),
                )
                .toList();
      // Covered stale requests must not consume the response cap and hide a
      // genuine uncovered request later in the same event.
      final entriesToProcess =
          coverageFilteredEntries.length >
              SyncTuning.maxBackfillResponseBatchSize
          ? coverageFilteredEntries
                .take(SyncTuning.maxBackfillResponseBatchSize)
                .toList()
          : coverageFilteredEntries;

      final truncated =
          coverageFilteredEntries.length >
          SyncTuning.maxBackfillResponseBatchSize;

      _trace(
        'handleRequest: processing ${entriesToProcess.length} of ${request.entries.length} entries from=${request.requesterId}${truncated ? ' (truncated)' : ''} cooldownCache=${recentlyResponded.length}',
        subDomain: 'backfill.request',
      );

      var responded = 0;
      var skipped = 0;
      var cooldownSkipped = 0;
      var rateLimitSkipped = 0;
      // Track payloads already sent in this batch to avoid sending the same
      // entry multiple times when multiple counters map to the same payload.
      final sentPayloads = <VcPayloadRef>{};

      for (final entry in entriesToProcess) {
        // Skip if recently responded to this (hostId, counter)
        if (_isRecentlyResponded(entry.hostId, entry.counter)) {
          cooldownSkipped++;
          _trace(
            'cooldown skip hostId=${entry.hostId} counter=${entry.counter}',
            subDomain: 'backfill.cooldownSkip',
          );
          continue;
        }

        // Stop if rate limit reached mid-batch
        if (_isRateLimited()) {
          rateLimitSkipped =
              entriesToProcess.length - responded - skipped - cooldownSkipped;
          _trace(
            'rate limited, stopping batch. rateLimitSkipped=$rateLimitSkipped',
            subDomain: 'backfill.rateLimitStop',
          );
          break;
        }

        final result = await _processBackfillEntry(
          hostId: entry.hostId,
          counter: entry.counter,
          sentPayloads: sentPayloads,
        );
        if (result) {
          responded++;
          _recordResponse(entry.hostId, entry.counter);
          responsesInWindow++;
        } else {
          skipped++;
        }
      }

      _trace(
        'handleRequest: responded=$responded skipped=$skipped cooldownSkipped=$cooldownSkipped rateLimitSkipped=$rateLimitSkipped of ${request.entries.length} dedupedPayloads=${sentPayloads.length}',
        subDomain: 'backfill.request',
      );
    } catch (e, st) {
      _loggingService.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'handleRequest',
      );
    }
  }

  /// Handle an incoming backfill response from another device.
  ///
  /// For deleted responses: marks the entry as deleted (cannot be backfilled).
  ///
  /// For non-deleted responses: stores the entryId as a "hint", then verifies
  /// the entry exists locally and its VC covers the requested (hostId, counter)
  /// before marking as backfilled. This ensures we don't mark entries as
  /// backfilled until we actually have the data.
  Future<void> handleBackfillResponse(SyncBackfillResponse response) async {
    try {
      final payloadType =
          response.payloadType ?? SyncSequencePayloadType.journalEntity;
      final payloadId = response.payloadId ?? response.entryId;

      _trace(
        'handleResponse hostId=${response.hostId} counter=${response.counter} deleted=${response.deleted} unresolvable=${response.unresolvable} payloadType=$payloadType payloadId=$payloadId entryId=${response.entryId}',
        subDomain: 'backfill.response',
      );

      // First, store the hint (or mark as deleted/unresolvable for those responses)
      await _sequenceLogService.handleBackfillResponse(
        hostId: response.hostId,
        counter: response.counter,
        deleted: response.deleted,
        unresolvable: response.unresolvable ?? false,
        entryId: payloadId,
        payloadType: payloadType,
      );

      // For non-deleted, non-unresolvable responses, verify the entry exists
      // locally before marking as backfilled
      if (!response.deleted &&
          !(response.unresolvable ?? false) &&
          payloadId != null) {
        switch (payloadType) {
          case SyncSequencePayloadType.journalEntity:
            await _tryVerifyAndMarkBackfilled(
              hostId: response.hostId,
              counter: response.counter,
              payloadId: payloadId,
              payloadType: payloadType,
              loadPayload: () =>
                  _journalDb.journalEntityByIdIncludingDeleted(payloadId),
              getVectorClock: (entry) => entry.meta.vectorClock,
              payloadTypeName: 'journal entry',
            );
          case SyncSequencePayloadType.entryLink:
            await _tryVerifyAndMarkBackfilled(
              hostId: response.hostId,
              counter: response.counter,
              payloadId: payloadId,
              payloadType: payloadType,
              loadPayload: () => _journalDb.entryLinkById(payloadId),
              getVectorClock: (link) => link.vectorClock,
              payloadTypeName: 'entryLink',
            );
          case SyncSequencePayloadType.agentEntity:
            if (agentRepository != null) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () =>
                    agentRepository!.getEntityIncludingDeleted(payloadId),
                getVectorClock: (entity) => entity.vectorClock,
                payloadTypeName: 'agentEntity',
              );
            }
          case SyncSequencePayloadType.agentLink:
            if (agentRepository != null) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () =>
                    agentRepository!.getLinkByIdIncludingDeleted(payloadId),
                getVectorClock: (link) => link.vectorClock,
                payloadTypeName: 'agentLink',
              );
            }
          case SyncSequencePayloadType.notification:
            if (_notificationsDb != null) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () => _notificationsDb.notificationById(
                  payloadId,
                ),
                getVectorClock: (notification) => notification.meta.vectorClock,
                payloadTypeName: 'notification',
              );
            }
          case SyncSequencePayloadType.notificationStateUpdate:
            if (_notificationsDb != null) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () => _notificationsDb.notificationById(
                  payloadId,
                ),
                getVectorClock: (notification) => notification.meta.vectorClock,
                payloadTypeName: 'notificationStateUpdate',
              );
            }
          case SyncSequencePayloadType.consumptionEvent:
            if (consumptionRepository != null) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () => consumptionRepository!.getEvent(payloadId),
                getVectorClock: (event) => event.vectorClock,
                payloadTypeName: 'consumptionEvent',
              );
            }
          case SyncSequencePayloadType.entityDefinition:
            await _tryVerifyAndMarkBackfilled(
              hostId: response.hostId,
              counter: response.counter,
              payloadId: payloadId,
              payloadType: payloadType,
              loadPayload: () => _journalDb.definitionById(payloadId),
              getVectorClock: (definition) => definition.vectorClock,
              payloadTypeName: 'entityDefinition',
            );
          case SyncSequencePayloadType.aiConfig:
            if (aiConfigRepository != null) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () => aiConfigRepository!.heldVersion(payloadId),
                getVectorClock: (held) => held.vectorClock,
                payloadTypeName: 'aiConfig',
              );
            }
          case SyncSequencePayloadType.embeddingVectors:
            if (_embeddingVectors case final vectors?) {
              await _tryVerifyAndMarkBackfilled(
                hostId: response.hostId,
                counter: response.counter,
                payloadId: payloadId,
                payloadType: payloadType,
                loadPayload: () => vectors.heldVersion(payloadId),
                getVectorClock: (held) => held.vectorClock,
                payloadTypeName: 'embeddingVectors',
              );
            }
        }
      }
    } catch (e, st) {
      _loggingService.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'handleResponse',
      );
    }
  }

  /// Process a single backfill entry request.
  /// Returns true if we responded, false if skipped.
  ///
  /// [sentPayloads] tracks payloads already sent in this batch to avoid
  /// sending the same entry multiple times when multiple counters map to
  /// the same payload family and ID. Different families sharing an ID must
  /// each send their payload.
  Future<bool> _processBackfillEntry({
    required String hostId,
    required int counter,
    required Set<VcPayloadRef> sentPayloads,
    bool durable = false,
  }) async {
    // Look up in our sequence log
    var logEntry = await _sequenceLogService.getEntryByHostAndCounter(
      hostId,
      counter,
    );

    // Own-host requests can ONLY be answered from a direct exact-match row
    // whose payload VC currently covers the requested counter. Covering by a
    // later entity is unsound for own-host burns: a burnt counter has no
    // recorded entity, so any "covering" candidate is necessarily a
    // DIFFERENT entity and its payload does not carry whatever the burnt
    // write would have mutated. Attributing that payload to the burnt
    // counter silently mis-maps state on the requester's side. An own counter
    // nothing has bound yet — no row, a reservation, or a released
    // reservation — is settled from its own named payload instead; see
    // [settleOwnCounter].
    final myHost = await _vectorClockService.getHost();
    final isOwnHost = myHost != null && hostId == myHost;

    final ownRowUnsettled =
        logEntry == null ||
        logEntry.status == SyncSequenceStatus.reserved.index ||
        logEntry.status == SyncSequenceStatus.burnPending.index;
    if (isOwnHost && ownRowUnsettled) {
      final OwnCounterSettlement outcome;
      try {
        outcome = await _settleOwnCounter(
          hostId: hostId,
          counter: counter,
          row: logEntry,
          sentPayloads: sentPayloads,
        );
      } catch (error, stackTrace) {
        // The row stays unsettled; the requester asks again.
        _loggingService.error(
          LogDomain.sync,
          error,
          message:
              'own counter settlement failed hostId=$hostId '
              'counter=$counter; left unsettled for a later request',
          stackTrace: stackTrace,
          subDomain: 'backfill.settle',
        );
        if (durable) rethrow;
        return false;
      }
      if (outcome != OwnCounterSettlement.alreadySettled) {
        return outcome != OwnCounterSettlement.deferred;
      }
      // Settled concurrently: answer from the row as it now stands.
      logEntry = await _sequenceLogService.getEntryByHostAndCounter(
        hostId,
        counter,
      );
    }

    if (logEntry != null && logEntry.entryId != null) {
      final payloadType = SyncSequencePayloadType.values.elementAt(
        logEntry.payloadType,
      );
      final payloadState = await _loadPayloadClockState(
        payloadId: logEntry.entryId!,
        payloadType: payloadType,
      );
      final vcCounter = payloadState.vectorClock?.vclock[hostId];

      // An exact row is only safe to answer from when the current payload VC
      // still covers the requested counter. A payload that exists without a
      // vector clock proves no counter at all. Missing/deleted payloads stay on
      // the per-type path below so they produce a deleted response instead.
      if (payloadState.exists && (vcCounter == null || vcCounter < counter)) {
        _trace(
          'exact entry VC does not cover counter, rejecting '
          'hostId=$hostId requestedCounter=$counter '
          'logCounter=${logEntry.counter} payloadId=${logEntry.entryId} '
          'vcCounter=$vcCounter',
          subDomain: 'backfill.exactRejected',
        );
        if (isOwnHost) {
          // Own-host: do not attempt covering. The stale row means the VC
          // regressed or the payload is orphaned — either way, the
          // counter is unresolvable from our authoritative position.
          await _sendUnresolvableResponse(
            hostId: hostId,
            counter: counter,
            payloadType: payloadType,
          );
          return true;
        }
        // Foreign-host: a relay answers only from the entity the counter
        // was spent on. A later entry of the same host that covers the
        // counter is usually another entity, and the requester would record
        // the counter as received while that entity's change never arrives.
        return false;
      }
    }

    if (logEntry == null || logEntry.entryId == null) {
      final payloadType = logEntry == null
          ? null
          : SyncSequencePayloadType.values.elementAt(logEntry.payloadType);
      _trace(
        'directLookup miss hostId=$hostId counter=$counter '
        'exists=${logEntry != null} entryId=${logEntry?.entryId} '
        'status=${logEntry?.status} payloadType=$payloadType',
        subDomain: 'backfill.directLookup',
      );

      if (isOwnHost) {
        // An own counter whose row carries no payload, and which settlement
        // above left alone: it is already burned. Covering by a later
        // (necessarily different) entity would misattribute unrelated state
        // to this counter on the requester's side — always wrong for
        // own-host burns. Repeat the authoritative unresolvable marker.
        _trace(
          'own-host miss → unresolvable (no covering attempted) '
          'hostId=$hostId counter=$counter payloadType=$payloadType',
          subDomain: 'backfill.unresolvable',
        );
        await _sendUnresolvableResponse(
          hostId: hostId,
          counter: counter,
          payloadType: payloadType,
        );
        return true;
      }

      // Foreign-host counter we hold no payload row for: we are only a
      // relay and do not know which entity the counter was spent on. A
      // later entry of the same host whose clock covers the counter is
      // usually another entity; answered as a hint, the requester recorded
      // the counter as received and never asked again, so the entity's
      // change was lost (`SyncPipeline.tla`, `VerifyHint`, checks the
      // counter's own entity). The originator answers its own counters.
      _trace(
        'foreign-host counter not found, skipping '
        'hostId=$hostId counter=$counter myHost=$myHost',
        subDomain: 'backfill.notFound',
      );
      return false;
    }

    return _answerFromEntry(
      hostId: hostId,
      counter: counter,
      entry: logEntry,
      sentPayloads: sentPayloads,
      durable: durable,
    );
  }

  /// Enqueue a payload resend; see [_answerFromEntry] for [durable].
  Future<void> _enqueuePayload(
    SyncMessage message, {
    required bool durable,
  }) => durable
      ? _outboxService.enqueueMessageOrThrow(message)
      : _outboxService.enqueueMessage(message);

  /// Shared helper for processing agent entity/link backfill entries.
  /// Follows the same pattern as journalEntity/entryLink cases.
  Future<bool> _processAgentBackfillEntry<T>({
    required String hostId,
    required int counter,
    required String payloadId,
    required SyncSequencePayloadType payloadType,
    required String originatingHostId,
    required Set<VcPayloadRef> sentPayloads,
    required Future<T?> Function() loadPayload,
    required VectorClock? Function(T) getVectorClock,
    required SyncMessage Function(T) buildSyncMessage,
    required String typeName,
    bool durable = false,
  }) async {
    final payload = await loadPayload();

    if (payload == null) {
      await _sendDeletedResponse(
        hostId: hostId,
        counter: counter,
        payloadType: payloadType,
      );
      return true;
    }

    if (!sentPayloads.contains((type: payloadType, id: payloadId))) {
      await _enqueuePayload(durable: durable, buildSyncMessage(payload));
      sentPayloads.add((type: payloadType, id: payloadId));
    }

    final vc = getVectorClock(payload);
    final vcCounter = vc?.vclock[hostId];
    final vcContainsCounter = vcCounter != null && vcCounter == counter;

    if (!vcContainsCounter) {
      await _sendHintOrUnresolvable(
        hostId: hostId,
        counter: counter,
        payloadId: payloadId,
        payloadType: payloadType,
        vcCounter: vcCounter,
      );
    }

    return true;
  }
}
