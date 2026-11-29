import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_queue_gateway.dart';
import 'package:lotti/features/sync/queue/inbound_queue_settlement.dart';

/// The queue owner without the isolate boundary: leases and settles on the
/// given queue itself, with the same calls the sync isolate's worker answers a
/// lease and a settlement with (`peekBatchReady`, [InboundQueueSettlement]).
/// Lets `InboundWorker` tests and the two-device harness drain a queue
/// without spawning a worker.
class LocalInboundQueueGateway implements InboundQueueGateway {
  LocalInboundQueueGateway(
    this._queue, {
    Duration initialBackoff = const Duration(milliseconds: 500),
    Duration maxBackoff = const Duration(seconds: 30),
    int maxAttempts = 10,
  }) : _settlement = InboundQueueSettlement(
         queue: _queue,
         initialBackoff: initialBackoff,
         maxBackoff: maxBackoff,
         maxAttempts: maxAttempts,
       );

  final InboundQueue _queue;
  final InboundQueueSettlement _settlement;

  @override
  Future<List<InboundQueueEntry>> lease({required int maxBatch}) =>
      _queue.peekBatchReady(maxBatch: maxBatch);

  @override
  Future<int> settle(List<InboundEntryOutcome> outcomes) =>
      _settlement.settle(outcomes);

  @override
  Future<int?> earliestReadyAt() => _queue.earliestReadyAt();

  @override
  Stream<void> get changes => _queue.depthChanges;
}
