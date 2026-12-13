import 'dart:async';
import 'dart:convert';

import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:meta/meta.dart';

/// Requester half of media self-healing: turns "this entry's blob is missing
/// locally" into a broadcast [SyncMediaRequest] that peers answer with the
/// blob.
///
/// The signal comes from `SmartJournalEntityLoader.onMissingMedia`, which
/// fires whenever an image or audio entry is applied or loaded and its file is
/// absent. That is deliberately non-fatal — the JSON is the authoritative
/// state and the entry must apply regardless — so without this service the
/// miss is observed and then dropped, leaving an entry that can never render
/// and nothing anywhere trying to fix it.
///
/// Three bounds keep a device that is missing a lot of media from flooding the
/// room:
///
/// - **Debounce** ([SyncTuning.mediaRepairDebounce]) — a catch-up reports its
///   misses in a burst; they coalesce into one request rather than one per
///   photo.
/// - **Batch cap** ([SyncTuning.mediaRepairMaxBatchSize]) — surplus ids wait
///   for the next request instead of growing one envelope without bound.
/// - **Attempt cap** ([SyncTuning.mediaRepairMaxAttemptsPerEntry]) — an entry
///   nobody can answer for (a blob deleted on every device) is abandoned
///   instead of being asked for forever. The counts are kept in [SettingsDb]
///   when one is given, so a restart does not reset the cap and send the
///   same unanswerable requests on every launch (ADR 0135).
///
/// A repaired blob simply arrives as an attachment event and is written by the
/// inbound attachment pipeline; there is no response envelope to wait for and
/// nothing to re-apply. The service therefore never learns that a request
/// succeeded — it stops asking because the file now exists, so the loader
/// stops reporting it missing.
class MediaRepairService {
  new({
    required OutboxService outboxService,
    required VectorClockService vectorClockService,
    required DomainLogger loggingService,
    SettingsDb? settingsDb,
    Duration? debounce,
    int? maxBatchSize,
    int? maxAttemptsPerEntry,
    int? maxTrackedEntries,
    this._likelyHolder,
  }) : _outbox = outboxService,
       _vectorClock = vectorClockService,
       _logging = loggingService,
       _settings = settingsDb,
       _debounce = debounce ?? SyncTuning.mediaRepairDebounce,
       _maxBatchSize = maxBatchSize ?? SyncTuning.mediaRepairMaxBatchSize,
       _maxAttempts =
           maxAttemptsPerEntry ?? SyncTuning.mediaRepairMaxAttemptsPerEntry,
       _maxTracked =
           maxTrackedEntries ?? SyncTuning.mediaRepairMaxTrackedEntries {
    _loaded = _loadAttempts();
  }

  final OutboxService _outbox;
  final VectorClockService _vectorClock;
  final DomainLogger _logging;
  final SettingsDb? _settings;

  /// The host likeliest to hold an entry's blob, other than this one; null
  /// when none is known. A first request for an entry is addressed to it, so
  /// one device answers instead of every holder. Without it every request is
  /// broadcast.
  final Future<String?> Function(String entryId, String ownHost)? _likelyHolder;

  /// The [SettingsDb] key holding the attempt counts, as a JSON object.
  static const attemptsSettingsKey = 'mediaRepairAttempts';

  /// The stored attempt counts, read once before the first request and
  /// merged under the counts this process has already kept.
  late final Future<void> _loaded;
  final Duration _debounce;
  final int _maxBatchSize;
  final int _maxAttempts;
  final int _maxTracked;

  /// Entry ids waiting to be requested. Insertion-ordered, so a burst is
  /// requested roughly in the order the misses were observed.
  final Set<String> _pending = <String>{};

  /// Requests already sent per entry id, including entries no longer pending.
  /// Insertion-ordered so the oldest tracked entries can be evicted first.
  final Map<String, int> _attempts = <String, int>{};

  Timer? _timer;
  bool _disposed = false;

  /// Entry ids currently waiting for their next request — test seam.
  Set<String> get debugPending => Set.unmodifiable(_pending);

  /// Number of retained attempt counters — lifecycle test seam.
  @visibleForTesting
  int get debugAttemptedEntryCount => _attempts.length;

  /// Cancels the debounce and sends the currently pending batch.
  ///
  /// Integration tests use this seam after observing the expected missing
  /// entries so their network assertions do not depend on a real timer.
  @visibleForTesting
  Future<void> flushPendingForTesting() {
    _timer?.cancel();
    _timer = null;
    _queueFlush();
    return _flushTail;
  }

  /// Records that [entryId]'s media file is missing locally and schedules a
  /// request for it. Safe to call repeatedly for the same entry: duplicates
  /// coalesce, and an entry that has exhausted its attempts is ignored.
  ///
  /// [relativePath] is used only for diagnostics — the request travels by
  /// entry id so the responder never resolves a wire-supplied path against
  /// its own filesystem.
  void reportMissing({required String entryId, required String relativePath}) {
    if (_disposed) return;

    final attempts = _attempts[entryId] ?? 0;
    if (attempts >= _maxAttempts) {
      _logging.log(
        LogDomain.sync,
        'mediaRepair.giveUp id=$entryId path=$relativePath '
        'attempts=$attempts',
        subDomain: 'mediaRepair.giveUp',
      );
      return;
    }

    if (!_pending.add(entryId)) {
      // A host lookup may have left this id pending without a timer.
      _scheduleFlush();
      return;
    }

    _logging.log(
      LogDomain.sync,
      'mediaRepair.missing id=$entryId path=$relativePath '
      'pending=${_pending.length}',
      subDomain: 'mediaRepair.missing',
    );

    _evictIfOverCapacity();
    _scheduleFlush();
  }

  void _scheduleFlush() {
    _timer ??= Timer(_debounce, () {
      _timer = null;
      _queueFlush();
    });
  }

  /// Sends the pending ids as one request, up to the batch cap. Surplus ids
  /// stay pending and a fresh debounce window is armed for them, so a large
  /// backlog drains in successive requests instead of one oversized envelope.
  /// Disposal during an await must not send or restore cleared retry state.
  ///
  /// Flushes run one at a time, each through its enqueue and save: an older
  /// flush finishing last would otherwise store its older snapshot over the
  /// counts a newer one saved.
  void _queueFlush() {
    _flushTail = _flushTail.then((_) => _flushOnce()).catchError(
      (Object error, StackTrace stackTrace) {
        _logging.error(
          LogDomain.sync,
          error,
          stackTrace: stackTrace,
          subDomain: 'mediaRepair.flush',
        );
      },
    );
  }

  Future<void> _flushTail = Future<void>.value();

  Future<void> _flushOnce() async {
    if (_disposed || _pending.isEmpty) return;
    await _loaded;
    if (_disposed) return;
    // A stored count may have reached the cap since the miss was reported.
    _pending.removeWhere((id) => (_attempts[id] ?? 0) >= _maxAttempts);
    if (_pending.isEmpty) return;

    final batch = _pending.take(_maxBatchSize).toList();
    final requesterId = await _vectorClock.getHost();
    if (_disposed) return;
    if (requesterId == null) {
      // No host id yet (first run, before the vector clock is initialised).
      // Keep the ids pending and try again on the next miss rather than
      // sending a request nobody can attribute.
      _logging.log(
        LogDomain.sync,
        'mediaRepair.noHost pending=${_pending.length}',
        subDomain: 'mediaRepair.send',
      );
      return;
    }

    // A first attempt is addressed to the likely holder; a retry asks
    // everyone, in case that guess was wrong or its device is away. A guess
    // that fails is no guess: the entry is broadcast.
    final holders = <String, String>{};
    final guess = _likelyHolder;
    if (guess != null) {
      for (final id in batch) {
        if ((_attempts[id] ?? 0) > 0) continue;
        try {
          final holder = await guess(id, requesterId);
          if (holder != null) holders[id] = holder;
        } catch (error, stackTrace) {
          _logging.error(
            LogDomain.sync,
            error,
            stackTrace: stackTrace,
            subDomain: 'mediaRepair.holder',
          );
        }
      }
      if (_disposed) return;
    }

    _pending.removeAll(batch);
    for (final id in batch) {
      _attempts[id] = (_attempts[id] ?? 0) + 1;
    }
    // New counters count against the cap too; without this a run of flushes
    // with no later miss would keep more than the cap indefinitely.
    _evictIfOverCapacity();
    // Persisted only once the request is queued: a failed enqueue rolls the
    // counts back in memory and leaves the stored ones untouched, and the
    // snapshot survives a disposal (which clears the map) during the send.
    final sentAttempts = jsonEncode(_attempts);

    try {
      await _outbox.enqueueMessage(
        SyncMessage.mediaRequest(
          entryIds: batch,
          requesterId: requesterId,
          holders: holders.isEmpty ? null : holders,
        ),
      );
      await _saveAttempts(sentAttempts);
      _logging.log(
        LogDomain.sync,
        'mediaRepair.requested count=${batch.length} '
        'remaining=${_pending.length}',
        subDomain: 'mediaRepair.send',
      );
    } catch (error, stackTrace) {
      if (_disposed) return;
      // Put the batch back so a transient enqueue failure does not burn the
      // entries' attempt budget for nothing.
      _pending.addAll(batch);
      for (final id in batch) {
        _attempts[id] = (_attempts[id] ?? 1) - 1;
      }
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: 'mediaRepair.send',
      );
    }

    if (_pending.isNotEmpty) _scheduleFlush();
  }

  Future<void> _loadAttempts() async {
    final settings = _settings;
    if (settings == null) return;
    try {
      final stored = await settings.itemByKey(attemptsSettingsKey);
      if (_disposed || stored == null) return;
      final decoded = jsonDecode(stored) as Map<String, dynamic>;
      for (final MapEntry(key: id, value: count) in decoded.entries) {
        if (count is int) _attempts.putIfAbsent(id, () => count);
      }
      _evictIfOverCapacity();
    } catch (error, stackTrace) {
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: 'mediaRepair.load',
      );
    }
  }

  Future<void> _saveAttempts(String encodedAttempts) async {
    final settings = _settings;
    if (settings == null) return;
    try {
      await settings.saveSettingsItem(attemptsSettingsKey, encodedAttempts);
    } catch (error, stackTrace) {
      _logging.error(
        LogDomain.sync,
        error,
        stackTrace: stackTrace,
        subDomain: 'mediaRepair.save',
      );
    }
  }

  /// Drops the oldest tracked entries once the set exceeds its cap, so a
  /// device missing tens of thousands of blobs cannot grow this unbounded.
  /// Dropped entries are not lost permanently — the next time one of them is
  /// loaded, the loader reports it missing again.
  void _evictIfOverCapacity() {
    while (_pending.length > _maxTracked) {
      _pending.remove(_pending.first);
    }
    while (_attempts.length > _maxTracked) {
      _attempts.remove(_attempts.keys.first);
    }
  }

  /// Keep settings and the outbox open through a send and its attempt save.
  Future<void> stopAndDrain() async {
    dispose();
    await Future.wait<void>([_loaded, _flushTail]);
  }

  /// Cancel the pending debounce and prevent further requests.
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _pending.clear();
    _attempts.clear();
  }
}
