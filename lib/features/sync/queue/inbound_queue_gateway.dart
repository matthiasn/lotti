import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_queue_settlement.dart';

/// How the apply side reaches the inbound queue's owner (ADR 0142).
///
/// `InboundWorker` leases the next entries, applies them, and acknowledges
/// each with its outcome; the owner of `inbound_event_queue`, the sync
/// isolate reached through its host, records the result. An entry whose
/// lease expires without an acknowledgement is leased again, so apply stays
/// idempotent.
abstract interface class InboundQueueGateway {
  /// Leases up to [maxBatch] ready entries, oldest first. Empty when nothing
  /// is ready, or when the owner cannot be reached right now.
  Future<List<InboundQueueEntry>> lease({required int maxBatch});

  /// Acknowledges [outcomes]; the owner records each entry's next state.
  /// Returns how many were applied.
  Future<int> settle(List<InboundEntryOutcome> outcomes);

  /// When the earliest active row becomes ready, in epoch milliseconds, or
  /// null when the queue holds nothing to drain.
  Future<int?> earliestReadyAt();

  /// Fires whenever the queue may have work: a row was enqueued, retried,
  /// resurrected — or, across the isolate boundary, the owner became
  /// reachable again.
  Stream<void> get changes;
}
