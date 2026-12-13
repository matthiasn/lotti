import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/features/sync/deep_backfill/deep_backfill_service.dart';
import 'package:lotti/features/sync/embedding_vectors/embedding_vectors_sync.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/get_it.dart';

/// Records of each synced type on this device, deletions included, or null
/// where no sync stack runs (a demo world). Kept current only while the page
/// is on screen: a desktop tab the user switched away from stays mounted
/// offstage, and a backgrounded app keeps its retained routes, so either
/// keeps this provider alive — Riverpod pauses the page's subscription for
/// the first (`TickerMode`), the app lifecycle reports the second, and
/// neither may keep counting. On return it counts at once. A count that
/// fails surfaces as an error without ending the polling, so the next
/// successful count replaces it.
final StreamProvider<Map<SyncSequencePayloadType, int>?>
deepBackfillRecordCountsProvider =
    StreamProvider.autoDispose<Map<SyncSequencePayloadType, int>?>(
      (ref) {
        if (!getIt.isRegistered<DeepBackfillService>()) {
          return Stream.value(null);
        }
        final poller = _RecordCountsPoller(getIt<DeepBackfillService>());
        ref
          ..onCancel(poller.pause)
          ..onResume(poller.resume);
        return poller.counts;
      },
      name: 'deepBackfillRecordCountsProvider',
    );

/// Embedding versions this device received but holds until its own text
/// hashes the same — the entry, report or label is not here yet, or differs.
/// Their receipts are recorded, so the sequence log never counts them
/// missing; a count that stays above zero is why this device shows fewer
/// embeddings than its peers. `0` without the embedding pipeline.
final StreamProvider<int> heldEmbeddingVersionsCountProvider =
    StreamProvider.autoDispose<int>(
      (ref) =>
          ref.watch(embeddingVectorsSyncProvider)?.watchHeldVersionCount() ??
          Stream.value(0),
      name: 'heldEmbeddingVersionsCountProvider',
    );

/// Counts every type at once, then every
/// [SyncTuning.recordCountsRefreshInterval] re-counts only the types whose
/// table the database reported written to, and every
/// [SyncTuning.recordCountsFullRecountInterval] all of them, for the writes
/// it does not report. A full `COUNT(*)` of a large table each second was
/// the top source of slow queries while the page stayed mounted on a
/// background tab. Nothing is counted while the page is off screen or the
/// app hidden — changes keep being recorded, and a full count runs on
/// return; a tick that finds the previous count still running is skipped,
/// so slow counts never pile up.
class _RecordCountsPoller {
  new(this._service) {
    _lifecycle = AppLifecycleListener(
      onShow: () => _setActive(appVisible: true),
      onHide: () => _setActive(appVisible: false),
    );
    _changes = _service.recordChanges.listen(_changed.add);
    _controller.onCancel = _dispose;
    _start();
  }

  /// The page's subscription was paused: it is mounted but off screen.
  void pause() => _setActive(listened: false);

  /// The page is on screen again.
  void resume() => _setActive(listened: true);

  /// Ticks between two full counts.
  static final int _ticksPerFullCount =
      SyncTuning.recordCountsFullRecountInterval.inMicroseconds ~/
      SyncTuning.recordCountsRefreshInterval.inMicroseconds;

  final DeepBackfillService _service;
  final _controller = StreamController<Map<SyncSequencePayloadType, int>>();
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<SyncSequencePayloadType> _changes;
  final _changed = <SyncSequencePayloadType>{};
  Map<SyncSequencePayloadType, int> _last = const {};
  Timer? _timer;
  Future<void>? _inFlight;
  bool _refreshOnReturn = false;
  bool _disposed = false;

  /// Every type needs counting: none has been yet, the last full count
  /// failed, or a full interval has passed since.
  bool _fullDue = true;
  int _ticksSinceFull = 0;
  bool _listened = true;
  bool _appVisible = true;

  bool get _active => !_disposed && _listened && _appVisible;

  /// Stops counting once the page is off screen or the app hidden, and
  /// counts every type at once when both hold again.
  void _setActive({bool? listened, bool? appVisible}) {
    final wasActive = _active;
    _listened = listened ?? _listened;
    _appVisible = appVisible ?? _appVisible;
    if (_active == wasActive) return;
    if (_active) {
      _start();
    } else {
      _stop();
    }
  }

  Stream<Map<SyncSequencePayloadType, int>> get counts => _controller.stream;

  void _start() {
    _timer ??= Timer.periodic(SyncTuning.recordCountsRefreshInterval, (_) {
      if (++_ticksSinceFull >= _ticksPerFullCount) _fullDue = true;
      if (_fullDue || _changed.isNotEmpty) _requestCount();
    });
    _fullDue = true;
    if (_inFlight != null) {
      // A scan started before the page went off screen. Refresh once as
      // soon as it settles, even if the user switched tabs several times.
      _refreshOnReturn = true;
    } else {
      _requestCount();
    }
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _refreshOnReturn = false;
  }

  void _requestCount() {
    _inFlight ??= _count(only: _fullDue ? null : {..._changed})
        .whenComplete(() {
          _inFlight = null;
          if (_refreshOnReturn && _active) {
            _refreshOnReturn = false;
            _requestCount();
          }
        });
  }

  /// Counts [only] those types (every type when null), publishes them over
  /// the last counts, and clears what it counted from the pending work. A
  /// change that lands while the count runs stays pending; what a failed
  /// count covered stays pending too, so the next tick retries it.
  Future<void> _count({Set<SyncSequencePayloadType>? only}) async {
    if (only == null) {
      _fullDue = false;
      _ticksSinceFull = 0;
      _changed.clear();
    } else {
      _changed.removeAll(only);
    }
    try {
      final counts = await _service.recordCounts(only: only);
      _last = only == null ? counts : {..._last, ...counts};
      if (!_disposed) _controller.add(_last);
    } catch (error, stackTrace) {
      if (only == null) {
        _fullDue = true;
      } else {
        _changed.addAll(only);
      }
      if (!_disposed) _controller.addError(error, stackTrace);
    }
  }

  Future<void> _dispose() async {
    _disposed = true;
    _stop();
    _lifecycle.dispose();
    await Future.wait<void>([_changes.cancel(), ?_inFlight]);
  }
}

final deepBackfillControllerProvider =
    NotifierProvider<DeepBackfillController, DeepBackfillState>(
      DeepBackfillController.new,
    );

/// UI state of a manual deep-backfill round: how many records have been
/// advertised out of the round's [total], whether it is still running, and
/// the error that stopped it.
class DeepBackfillState {
  const new({
    this.isRunning = false,
    this.isDone = false,
    this.advertised = 0,
    this.total = 0,
    this.error,
  });

  final bool isRunning;

  /// The round finished: every batch is in the outbox.
  final bool isDone;
  final int advertised;
  final int total;
  final String? error;

  /// Share of the round advertised so far, 0 to 1; 1 for an empty round.
  double get progress => total == 0 ? (isDone ? 1 : 0) : advertised / total;
}

/// Runs one deep-backfill round from the sync maintenance page. The round
/// only advertises this device's records; the requests and pushes it sets
/// off arrive while sync runs, long after the modal has closed.
class DeepBackfillController extends Notifier<DeepBackfillState> {
  @override
  DeepBackfillState build() => const DeepBackfillState();

  /// Starts a round, unless one is already running: the modal can be
  /// dismissed and reopened while a round is still enqueueing its batches.
  Future<void> runRound() async {
    if (state.isRunning) return;
    state = const DeepBackfillState(isRunning: true);
    try {
      final summary = await getIt<DeepBackfillService>().runRound(
        onProgress: (progress) {
          state = DeepBackfillState(
            isRunning: true,
            advertised: progress.records,
            total: progress.total,
          );
        },
      );
      state = DeepBackfillState(
        isDone: true,
        advertised: summary.records,
        total: summary.records,
      );
    } catch (error) {
      state = DeepBackfillState(error: error.toString());
    }
  }
}
