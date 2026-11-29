import 'dart:async';

import 'package:async/async.dart' show StreamGroup;
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/isolate/isolate_apply_loop.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_queue_gateway.dart';
import 'package:lotti/features/sync/queue/inbound_worker.dart';
import 'package:lotti/features/sync/queue/queue_apply_adapter.dart';
import 'package:lotti/features/sync/queue/queue_pipeline_coordinator.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/features/user_activity/state/user_activity_gate.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';

import '../../test/features/sync/queue/local_inbound_queue_gateway.dart';

/// The UI isolate's apply loop for a device whose Matrix stack runs in the
/// test's own isolate, so a suite can reach the SDK client and the
/// coordinator directly.
///
/// The stack is the producer-only one the sync isolate composes
/// (`SyncIsolateStack`); this is `IsolateApplyLoop` with the port collapsed:
/// an `InboundWorker` built the same way, leasing and settling on the
/// coordinator's queue with the worker's settlement rules, handed nothing
/// before the coordinator has started (the worker's `acceptsLeases`), and
/// relaying journal writes as the missing-base re-arm the worker runs for
/// `SyncIsolateJournalChanged`.
class PortlessApplyLoop {
  PortlessApplyLoop({
    required QueuePipelineCoordinator coordinator,
    required SyncEventProcessor processor,
    required JournalDb journalDb,
    required SyncSequenceLogService sequenceLogService,
    required DomainLogger logging,
    this._updateNotifications,
    UserActivityGate? activityGate,
  }) : _queue = coordinator.queue {
    final gateway = _StartedQueueGateway(coordinator);
    final adapter = QueueApplyAdapter(
      processor: processor,
      journalDb: journalDb,
      logging: logging,
      hasOlderActiveEntry: _queue.hasOlderActiveEntry,
    );
    _worker = InboundWorker(
      gateway: gateway,
      sequenceLogService: sequenceLogService,
      apply: adapter.bind(),
      prepareBatch: adapter.bindPrepareBatch(),
      logging: logging,
      activityGate: activityGate,
    );
  }

  final InboundQueue _queue;
  final UpdateNotifications? _updateNotifications;
  late final InboundWorker _worker;
  StreamSubscription<Set<String>>? _journalSubscription;
  Timer? _journalDebounce;

  Future<void> start() async {
    _journalSubscription ??= _updateNotifications?.updateStream.listen((_) {
      _journalDebounce?.cancel();
      _journalDebounce = Timer(IsolateApplyLoop.journalChangedDebounce, () {
        _journalDebounce = null;
        unawaited(_queue.resurrectByReason('missingBase'));
      });
    });
    await _worker.start();
  }

  /// Stops the loop. Call before the stack is disposed: the coordinator
  /// disposes the queue this loop leases from.
  Future<void> stop() async {
    _journalDebounce?.cancel();
    _journalDebounce = null;
    await _journalSubscription?.cancel();
    _journalSubscription = null;
    await _worker.stop();
  }
}

/// The queue's owner as the sync isolate answers it: nothing is leased, and
/// no ready time reported, until the coordinator has started and pruned what
/// an earlier room left; its start wakes the loop.
class _StartedQueueGateway implements InboundQueueGateway {
  _StartedQueueGateway(this._coordinator)
    : _local = LocalInboundQueueGateway(_coordinator.queue) {
    _coordinator.onStarted = () => _started.add(null);
  }

  final QueuePipelineCoordinator _coordinator;
  final LocalInboundQueueGateway _local;
  final _started = StreamController<void>.broadcast();

  @override
  Future<List<InboundQueueEntry>> lease({required int maxBatch}) async =>
      _coordinator.isRunning
      ? _local.lease(maxBatch: maxBatch)
      : const <InboundQueueEntry>[];

  @override
  Future<int> settle(List<InboundEntryOutcome> outcomes) =>
      _local.settle(outcomes);

  @override
  Future<int?> earliestReadyAt() async =>
      _coordinator.isRunning ? _local.earliestReadyAt() : null;

  @override
  Stream<void> get changes =>
      StreamGroup.mergeBroadcast<void>([_local.changes, _started.stream]);
}
