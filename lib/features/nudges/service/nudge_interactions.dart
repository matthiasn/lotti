import 'package:clock/clock.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:uuid/uuid.dart';

/// The user's side of the banner contract (ADR 0055, generalized by
/// ADR 0059): temporary visibility choices, the per-activation rating
/// prompt, and exposure accounting — for every nudge variant.
///
/// All writes go through the sync service so peers converge; the exposure
/// counters are per-host G-counters incremented under this device's host
/// key, and the rating history is append-only — the concurrent resolver
/// unions it, so nothing recorded here is ever lost to LWW.
class NudgeInteractions {
  NudgeInteractions({
    required this._repository,
    required this._syncService,
    String Function()? newId,
  }) : _newId = newId ?? (() => const Uuid().v4());

  final AgentRepository _repository;
  final AgentSyncService _syncService;
  final String Function() _newId;

  /// The host key is immutable for the install — cached so the exposure
  /// read-modify-write has NO await between reading the row and writing
  /// it back (a sync application landing in such a window would be
  /// overwritten by the stale snapshot, resurrecting a dismissed banner).
  String? _hostCache;

  Future<String> _localHost() async =>
      _hostCache ??= await _syncService.localHost();

  /// Per-nudge write queue: every mutation here is a read-modify-write of
  /// the whole row, and the exposure flushes are fire-and-forget — two
  /// overlapping calls would both read the same snapshot and the later
  /// upsert would silently drop the earlier increment (or a dismissal).
  /// Each queued mutation additionally reads and writes inside ONE
  /// database transaction, so incoming sync applications serialize
  /// against it instead of landing between read and write.
  final Map<String, Future<void>> _writeTail = {};

  Future<void> _serialized(String nudgeId, Future<void> Function() write) {
    final tail = (_writeTail[nudgeId] ?? Future<void>.value()).then(
      (_) => write(),
    );
    // The stored tail must never fail, or every later write would rethrow
    // the same error; the caller's future still carries it.
    _writeTail[nudgeId] = tail.catchError((Object _) {});
    return tail;
  }

  /// The stored nudge behind [nudgeId], or null when the row is missing or
  /// not a nudge variant.
  Future<NudgeEntityView?> _nudge(String nudgeId) async {
    final entity = await _repository.getEntity(nudgeId);
    return entity == null ? null : NudgeEntityView.of(entity);
  }

  /// Whether the rating prompt is due: exactly one outcome per activation
  /// (a skip counts — the prompt never nags twice for the same run).
  static bool ratingDue(NudgeEntityView nudge) =>
      nudge.status == NudgeStatus.active &&
      !nudge.ratings.any((r) => r.activation == nudge.activationCount);

  /// Temporarily hides an active banner and appends the timing choice used by
  /// future agent wakes to learn better initial display windows. [reason]
  /// marks a pause the user did not choose as such — the tap that opened a
  /// relationship reminder.
  Future<DateTime?> snooze(
    String nudgeId, {
    required NudgeBannerSnoozeDuration duration,
    int? forActivation,
    NudgeSnoozeReason? reason,
  }) async {
    final exactDuration = duration.duration;
    if (exactDuration == null) {
      throw ArgumentError.value(
        duration,
        'duration',
        'the UI action requires a fixed snooze preset',
      );
    }
    final eventId = _newId();
    DateTime? persistedUntil;
    await _serialized(nudgeId, () async {
      try {
        await _syncService.runInTransaction(() async {
          final nudge = await _nudge(nudgeId);
          if (nudge == null) return;
          if (nudge.status != NudgeStatus.active) return;
          if (forActivation != null && forActivation != nudge.activationCount) {
            return;
          }
          final now = clock.now();
          final updated = snoozeNudgeBannerEntity(
            nudge: nudge,
            now: now,
            until: now.add(exactDuration),
            eventId: eventId,
            reason: reason,
          );
          await _syncService.upsertEntity(updated);
          persistedUntil = NudgeEntityView.of(updated)!.snoozedUntil;
        });
      } catch (error) {
        final fresh = await _nudge(nudgeId);
        if (fresh != null &&
            fresh.snoozeHistory.any((event) => event.id == eventId)) {
          persistedUntil = fresh.snoozeHistory
              .firstWhere((event) => event.id == eventId)
              .snoozedUntil;
          return;
        }
        rethrow;
      }
    });
    return persistedUntil;
  }

  /// Hides an active banner for the rest of the current local calendar day.
  /// The nudge stays active so it becomes eligible again after midnight.
  Future<DateTime?> dismissForDay(
    String nudgeId, {
    int? forActivation,
  }) async {
    final eventId = _newId();
    DateTime? persistedUntil;
    await _serialized(nudgeId, () async {
      try {
        await _syncService.runInTransaction(() async {
          final nudge = await _nudge(nudgeId);
          if (nudge == null || nudge.status != NudgeStatus.active) {
            return;
          }
          if (forActivation != null && forActivation != nudge.activationCount) {
            return;
          }
          final now = clock.now();
          final updated = dismissNudgeBannerForDayEntity(
            nudge: nudge,
            now: now,
            eventId: eventId,
          );
          await _syncService.upsertEntity(updated);
          persistedUntil = NudgeEntityView.of(
            updated,
          )!.dismissalHistory.last.dismissedUntil;
        });
      } catch (error) {
        final fresh = await _nudge(nudgeId);
        if (fresh != null &&
            fresh.dismissalHistory.any((event) => event.id == eventId)) {
          persistedUntil = fresh.dismissalHistory
              .firstWhere((event) => event.id == eventId)
              .dismissedUntil;
          return;
        }
        rethrow;
      }
    });
    return persistedUntil;
  }

  /// Records the rating-prompt outcome — [rating] 1..5, or a skip — for
  /// [forActivation] (the activation the user actually SAW; defaults to
  /// the current one). If the persisted activation moved on while the
  /// sheet was open (a synced re-run), the outcome is discarded rather
  /// than mis-attributed to a run the user never looked at. A second
  /// outcome for the same activation is refused silently: the history is
  /// one entry per run, and re-runs re-prompt by incrementing the count.
  Future<void> recordRating(
    String nudgeId, {
    int? rating,
    bool skipped = false,
    int? forActivation,
  }) {
    assert(
      skipped != (rating != null),
      'exactly one of rating/skipped per outcome',
    );
    if (rating != null && (rating < 1 || rating > 5)) {
      throw ArgumentError.value(rating, 'rating', 'must be 1..5');
    }
    return _serialized(nudgeId, () async {
      try {
        await _syncService.runInTransaction(() async {
          final nudge = await _nudge(nudgeId);
          if (nudge == null) return;
          final activation = forActivation ?? nudge.activationCount;
          if (activation != nudge.activationCount) return;
          if (nudge.ratings.any((r) => r.activation == activation)) return;
          await _syncService.upsertEntity(
            nudge.copyWith(
              ratings: [
                ...nudge.ratings,
                NudgeRating(
                  activation: activation,
                  ratedAt: clock.now().toUtc(),
                  rating: rating,
                  skipped: skipped,
                ),
              ],
              updatedAt: clock.now(),
            ),
          );
        });
      } catch (error) {
        // Same durable-commit shape as dismissal: an outcome already on
        // the row is success, and "please try again" would prompt a
        // duplicate attempt the one-per-activation guard silently drops.
        final fresh = await _nudge(nudgeId);
        if (fresh != null &&
            forActivation != null &&
            fresh.ratings.any((r) => r.activation == forActivation)) {
          return;
        }
        rethrow;
      }
    });
  }

  /// Accounts one visibility episode: [visibleFor] accumulates into this
  /// host's grow-only counter, one impression is counted, and the
  /// first/last-shown watermarks widen. Called when a banner leaves the
  /// viewport (or the page), not per frame.
  Future<void> recordExposure(
    String nudgeId, {
    required Duration visibleFor,
  }) {
    if (visibleFor <= Duration.zero) return Future.value();
    return _serialized(nudgeId, () async {
      // Host outside the transaction (cached, immutable per install)…
      final host = await _localHost();
      // …then read and write INSIDE one database transaction: the
      // vector-clock stamping in upsertEntity awaits before the actual
      // write, so without the transaction a synced terminal state could
      // land in that gap and be clobbered by this bookkeeping upsert
      // (with a newer clock — unrecoverable by the resolver).
      await _syncService.runInTransaction(() async {
        final nudge = await _nudge(nudgeId);
        if (nudge == null) return;
        final now = clock.now();
        // The flush arrives at the END of the episode; the banner became
        // visible one episode-length earlier. Stamping `now` would push
        // firstShownAt past a dismissal that raced the disposal flush and
        // corrupt time-to-dismiss metrics.
        final shownAt = now.subtract(visibleFor);
        // Never earlier than the last time it was recorded: a device whose
        // clock is behind would move it back, and the merge, which keeps the
        // later time, would then disagree with this successor (#5239).
        final lastShown = nudge.lastShownAt;
        final lastShownAt = lastShown != null && lastShown.isAfter(now.toUtc())
            ? lastShown
            : now.toUtc();
        await _syncService.upsertEntity(
          nudge.copyWith(
            totalVisibleMs: nudge.totalVisibleMs.increment(
              host,
              visibleFor.inMilliseconds,
            ),
            impressionCount: nudge.impressionCount.increment(host),
            firstShownAt: nudge.firstShownAt ?? shownAt.toUtc(),
            lastShownAt: lastShownAt,
            updatedAt: now,
          ),
        );
      });
    });
  }
}
