part of 'agent_concurrent_resolver.dart';

/// Merges the convergent fields of two **concurrent** versions of one
/// nudge into [winner] (chosen by [resolveConcurrent], possibly after
/// the lifecycle override): the per-host exposure G-counters
/// joined element-wise, the ratings histories unioned, and the
/// observed-event watermarks widened. Whole-row LWW alone would let the
/// losing device's visible-time, impressions and rating-prompt outcomes
/// vanish — and those accumulate across YEARS of activations (ADR 0055's
/// labeled library), so losing one side is permanent damage, not noise.
/// Snooze histories receive the same append-only union. For concurrent quiet
/// choices on the same activation, the later effective deadline wins current
/// visibility state while both interactions remain available for timing
/// analysis.
///
/// Ratings converge to ONE OUTCOME PER ACTIVATION (the ADR 0055
/// contract): the union is sorted by a total order (activation, ratedAt,
/// skipped, rating) and collapsed to the first entry per activation, so
/// two devices rating the same run before syncing keep the EARLIEST
/// outcome on both — deterministic, and a run is never counted twice in
/// reuse means or wear-out trajectories. Pure: same inputs → same result.
NudgeAccumulatorView mergeNudgeAccumulators({
  required NudgeAccumulatorView winner,
  required NudgeAccumulatorView local,
  required NudgeAccumulatorView incoming,
}) {
  // The sort is a TOTAL order over every distinguishing field: replicas
  // build this set local-first, so a comparator tie between distinct
  // records would let them serialize in different orders and diverge
  // permanently under equal-clock sync.
  final ratings = <NudgeRating>{...local.ratings, ...incoming.ratings}.toList()
    ..sort((a, b) {
      final byActivation = a.activation.compareTo(b.activation);
      if (byActivation != 0) return byActivation;
      final byRatedAt = a.ratedAt.compareTo(b.ratedAt);
      if (byRatedAt != 0) return byRatedAt;
      final bySkipped = (a.skipped ? 1 : 0).compareTo(b.skipped ? 1 : 0);
      if (bySkipped != 0) return bySkipped;
      return (a.rating ?? 0).compareTo(b.rating ?? 0);
    });
  final onePerActivation = <NudgeRating>[];
  for (final rating in ratings) {
    if (onePerActivation.isEmpty ||
        onePerActivation.last.activation != rating.activation) {
      onePerActivation.add(rating);
    }
  }
  final snoozes = <NudgeSnooze>[
    ...local.snoozeHistory,
    ...incoming.snoozeHistory,
  ]..sort(_compareNudgeSnoozes);
  final snoozesById = <String, NudgeSnooze>{};
  for (final snooze in snoozes) {
    snoozesById.putIfAbsent(snooze.id, () => snooze);
  }
  final mergedSnoozes = snoozesById.values.toList()
    ..sort((a, b) {
      final byTime = a.snoozedAt.compareTo(b.snoozedAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  final dismissals =
      <NudgeDayDismissal>[
        ...local.dismissalHistory,
        ...incoming.dismissalHistory,
      ]..sort(
        (a, b) {
          // Of two copies of one event, the one that kept its `order` first:
          // an older client drops the field when it rewrites a nudge, and
          // which copy the dedupe keeps must not depend on argument order.
          final byId = a.id.compareTo(b.id);
          if (byId != 0) return byId;
          final byOrder = (b.order ?? -1).compareTo(a.order ?? -1);
          if (byOrder != 0) return byOrder;
          return _dayDismissalOrderKey(a).compareTo(_dayDismissalOrderKey(b));
        },
      );
  final dismissalsById = <String, NudgeDayDismissal>{};
  for (final dismissal in dismissals) {
    dismissalsById.putIfAbsent(dismissal.id, () => dismissal);
  }
  final mergedDismissals = dismissalsById.values.toList()
    ..sort(
      (a, b) =>
          '${a.dismissedAt.toUtc().toIso8601String()}\u0000${a.id}'.compareTo(
            '${b.dismissedAt.toUtc().toIso8601String()}\u0000${b.id}',
          ),
    );
  final sameActivation = local.activationCount == incoming.activationCount;
  final activationCount = local.activationCount > incoming.activationCount
      ? local.activationCount
      : incoming.activationCount;
  // The quiet state and `staleAt` belong to an activation, so the merged
  // row's are those of the activation it ends up with — the newer one —
  // whatever row won the rest: a dismissal of an older activation outranks
  // a rerun (ADR 0055). Taken from such a winner, the row held one
  // activation's count and another's quiet state, and the next merge read
  // them as one (#5239).
  final newer = local.activationCount >= incoming.activationCount
      ? local
      : incoming;
  // A snooze clears a day dismissal and a dismissal clears a snooze, so the
  // later of each field alone brought back what a later event cleared. The
  // quiet events in force decide both: those of the highest Lamport order
  // (an event outranks every one its writer saw), and among them, made
  // concurrently, the later deadline. Rows with no events of the activation
  // (older clients) keep the later of each field, or the newer
  // activation's.
  final inForce = _quietEventInForce(
    mergedSnoozes,
    mergedDismissals,
    activation: activationCount,
  );
  final snoozedUntil = inForce != null
      ? inForce.snooze?.snoozedUntil
      : sameActivation
      ? _latestInstant(local.snoozedUntil, incoming.snoozedUntil)
      : newer.snoozedUntil;
  final dismissedForDayAt = inForce != null
      ? inForce.dismissal?.dismissedAt
      : sameActivation
      ? _latestInstant(local.dismissedForDayAt, incoming.dismissedForDayAt)
      : newer.dismissedForDayAt;
  // The snooze in force, when one is; only a legacy history, with no
  // ordered event, is matched by its deadline. Two snoozes can share a
  // deadline, and the one in force need not be the last recorded.
  var effectiveSnooze = inForce?.snooze;
  if (inForce == null && snoozedUntil != null) {
    for (final event in mergedSnoozes) {
      if (event.snoozedUntil == snoozedUntil) effectiveSnooze = event;
    }
  }
  // The duration the user last chose on this activation, which a day
  // dismissal leaves as it was: the latest snooze of the activation, by the
  // same order as the event in force.
  final lastSnooze =
      effectiveSnooze ??
      _latestSnoozeOf(mergedSnoozes, activation: activationCount);
  final lastSnoozeDuration =
      lastSnooze?.duration ??
      (sameActivation ? winner.lastSnoozeDuration : newer.lastSnoozeDuration);
  final mergedStaleAt = sameActivation
      ? _latestInstant(local.staleAt, incoming.staleAt)
      : newer.staleAt;
  return (
    // The merged row observed BOTH branches, so its clock must be their
    // join: keeping only the winner's clock would let that device's next
    // (pre-merge) write causally dominate and overwrite the other
    // branch's accumulators through the ordinary non-concurrent path.
    vectorClock: VectorClock.merge(local.vectorClock, incoming.vectorClock),
    totalVisibleMs: local.totalVisibleMs.merge(incoming.totalVisibleMs),
    impressionCount: local.impressionCount.merge(incoming.impressionCount),
    ratings: onePerActivation,
    snoozeHistory: mergedSnoozes,
    snoozedUntil: snoozedUntil,
    lastSnoozeDuration: lastSnoozeDuration,
    dismissalHistory: mergedDismissals,
    staleAt: mergedStaleAt,
    dismissedForDayAt: dismissedForDayAt,
    activationCount: activationCount,
    firstShownAt: _earliestInstant(local.firstShownAt, incoming.firstShownAt),
    lastShownAt: _latestInstant(local.lastShownAt, incoming.lastShownAt),
  );
}

/// [mergeNudgeAccumulators] applied to the [GoalNudgeEntity] variant.
GoalNudgeEntity mergeGoalNudgeAccumulators({
  required GoalNudgeEntity winner,
  required GoalNudgeEntity local,
  required GoalNudgeEntity incoming,
}) {
  final merged = mergeNudgeAccumulators(
    winner: _goalNudgeView(winner),
    local: _goalNudgeView(local),
    incoming: _goalNudgeView(incoming),
  );
  return winner.copyWith(
    vectorClock: merged.vectorClock,
    totalVisibleMs: merged.totalVisibleMs,
    impressionCount: merged.impressionCount,
    ratings: merged.ratings,
    snoozeHistory: merged.snoozeHistory,
    snoozedUntil: merged.snoozedUntil,
    lastSnoozeDuration: merged.lastSnoozeDuration,
    dismissalHistory: merged.dismissalHistory,
    staleAt: merged.staleAt,
    dismissedForDayAt: merged.dismissedForDayAt,
    activationCount: merged.activationCount,
    firstShownAt: merged.firstShownAt,
    lastShownAt: merged.lastShownAt,
  );
}

/// [mergeNudgeAccumulators] applied to the [RelationshipNudgeEntity]
/// variant.
RelationshipNudgeEntity mergeRelationshipNudgeAccumulators({
  required RelationshipNudgeEntity winner,
  required RelationshipNudgeEntity local,
  required RelationshipNudgeEntity incoming,
}) {
  final merged = mergeNudgeAccumulators(
    winner: _relationshipNudgeView(winner),
    local: _relationshipNudgeView(local),
    incoming: _relationshipNudgeView(incoming),
  );
  return winner.copyWith(
    vectorClock: merged.vectorClock,
    totalVisibleMs: merged.totalVisibleMs,
    impressionCount: merged.impressionCount,
    ratings: merged.ratings,
    snoozeHistory: merged.snoozeHistory,
    snoozedUntil: merged.snoozedUntil,
    lastSnoozeDuration: merged.lastSnoozeDuration,
    dismissalHistory: merged.dismissalHistory,
    staleAt: merged.staleAt,
    dismissedForDayAt: merged.dismissedForDayAt,
    activationCount: merged.activationCount,
    firstShownAt: merged.firstShownAt,
    lastShownAt: merged.lastShownAt,
  );
}

NudgeAccumulatorView _goalNudgeView(GoalNudgeEntity e) => (
  vectorClock: e.vectorClock,
  activationCount: e.activationCount,
  ratings: e.ratings,
  snoozeHistory: e.snoozeHistory,
  snoozedUntil: e.snoozedUntil,
  lastSnoozeDuration: e.lastSnoozeDuration,
  dismissalHistory: e.dismissalHistory,
  dismissedForDayAt: e.dismissedForDayAt,
  staleAt: e.staleAt,
  totalVisibleMs: e.totalVisibleMs,
  impressionCount: e.impressionCount,
  firstShownAt: e.firstShownAt,
  lastShownAt: e.lastShownAt,
);
NudgeAccumulatorView _relationshipNudgeView(RelationshipNudgeEntity e) => (
  vectorClock: e.vectorClock,
  activationCount: e.activationCount,
  ratings: e.ratings,
  snoozeHistory: e.snoozeHistory,
  snoozedUntil: e.snoozedUntil,
  lastSnoozeDuration: e.lastSnoozeDuration,
  dismissalHistory: e.dismissalHistory,
  dismissedForDayAt: e.dismissedForDayAt,
  staleAt: e.staleAt,
  totalVisibleMs: e.totalVisibleMs,
  impressionCount: e.impressionCount,
  firstShownAt: e.firstShownAt,
  lastShownAt: e.lastShownAt,
);
String _dayDismissalOrderKey(NudgeDayDismissal event) =>
    '${event.id}\u0000'
    '${event.dismissedAt.toUtc().toIso8601String()}\u0000'
    '${event.dismissedUntil.toUtc().toIso8601String()}\u0000'
    '${event.activation.toString().padLeft(10, '0')}\u0000'
    '${event.utcOffsetMinutes.toString().padLeft(5, '0')}';
int _compareNudgeSnoozes(NudgeSnooze a, NudgeSnooze b) {
  final byId = a.id.compareTo(b.id);
  if (byId != 0) return byId;
  // Of two copies of one event, the one that kept its `order` first: an
  // older client drops the field when it rewrites a nudge.
  final byOrder = (b.order ?? -1).compareTo(a.order ?? -1);
  if (byOrder != 0) return byOrder;
  final byStart = a.snoozedAt.compareTo(b.snoozedAt);
  if (byStart != 0) return byStart;
  final byUntil = a.snoozedUntil.compareTo(b.snoozedUntil);
  if (byUntil != 0) return byUntil;
  final byActivation = a.activation.compareTo(b.activation);
  if (byActivation != 0) return byActivation;
  final byDuration = a.duration.index.compareTo(b.duration.index);
  if (byDuration != 0) return byDuration;
  final byMinutes = a.durationMinutes.compareTo(b.durationMinutes);
  if (byMinutes != 0) return byMinutes;
  final byOffset = a.utcOffsetMinutes.compareTo(b.utcOffsetMinutes);
  if (byOffset != 0) return byOffset;
  final byReturnOffsetPresence = (a.returnUtcOffsetMinutes == null ? 1 : 0)
      .compareTo(b.returnUtcOffsetMinutes == null ? 1 : 0);
  if (byReturnOffsetPresence != 0) return byReturnOffsetPresence;
  final byReturnOffset = (a.returnUtcOffsetMinutes ?? a.utcOffsetMinutes)
      .compareTo(b.returnUtcOffsetMinutes ?? b.utcOffsetMinutes);
  if (byReturnOffset != 0) return byReturnOffset;
  // An older client re-serializes an event without the reason it does not
  // know: the copy that still carries one sorts first, so every replica
  // keeps it (ADR 0063).
  final byReasonPresence = (a.reason == null ? 1 : 0).compareTo(
    b.reason == null ? 1 : 0,
  );
  if (byReasonPresence != 0) return byReasonPresence;
  return (a.reason?.index ?? 0).compareTo(b.reason?.index ?? 0);
}

DateTime? _earliestInstant(DateTime? a, DateTime? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a.isBefore(b) ? a : b;
}

DateTime? _latestInstant(DateTime? a, DateTime? b) {
  if (a == null) return b;
  if (b == null) return a;
  return a.isAfter(b) ? a : b;
}

/// The quiet event in force among the ordered [snoozes] and [dismissals] of
/// [activation]: of the highest [NudgeSnooze.order], the one with the later
/// deadline (a snooze's return, a dismissal's end of day), then the greater
/// id. `null` when the activation has no ordered event.
({NudgeSnooze? snooze, NudgeDayDismissal? dismissal})? _quietEventInForce(
  List<NudgeSnooze> snoozes,
  List<NudgeDayDismissal> dismissals, {
  required int activation,
}) {
  // Only events that carry an order compete. A history from before the
  // order holds choices made one after another as well as concurrently,
  // and read as concurrent it would bring back a deadline the user had
  // already changed; without ordered events the caller keeps the fields
  // as they were. A new event is ordered past every unordered one.
  final events = [
    for (final s in snoozes)
      if (s.activation == activation && s.order != null)
        (
          order: s.order ?? 0,
          until: s.snoozedUntil,
          id: s.id,
          snooze: s,
          dismissal: null,
        ),
    for (final d in dismissals)
      if (d.activation == activation && d.order != null)
        (
          order: d.order ?? 0,
          until: d.dismissedUntil,
          id: d.id,
          snooze: null,
          dismissal: d,
        ),
  ];
  if (events.isEmpty) return null;
  final best = events.reduce((a, b) {
    if (a.order != b.order) return a.order > b.order ? a : b;
    final byUntil = a.until.compareTo(b.until);
    if (byUntil != 0) return byUntil > 0 ? a : b;
    return a.id.compareTo(b.id) >= 0 ? a : b;
  });
  // An older client writes its quiet choices without an order. One made
  // after the event in force is the user's later choice, and the fields
  // that client wrote hold it: the caller keeps them, as for a history
  // with no ordered event.
  final bestAt = best.snooze?.snoozedAt ?? best.dismissal!.dismissedAt;
  final laterUnordered =
      snoozes.any(
        (e) =>
            e.activation == activation &&
            e.order == null &&
            e.snoozedAt.isAfter(bestAt),
      ) ||
      dismissals.any(
        (e) =>
            e.activation == activation &&
            e.order == null &&
            e.dismissedAt.isAfter(bestAt),
      );
  if (laterUnordered) return null;
  return (snooze: best.snooze, dismissal: best.dismissal);
}

/// The latest snooze of [activation] among [snoozes], by Lamport order, then
/// time, then id; `null` when there is none.
NudgeSnooze? _latestSnoozeOf(
  List<NudgeSnooze> snoozes, {
  required int activation,
}) {
  NudgeSnooze? latest;
  for (final snooze in snoozes) {
    if (snooze.activation != activation) continue;
    if (latest == null || _snoozeRank(snooze, latest) > 0) latest = snooze;
  }
  return latest;
}

int _snoozeRank(NudgeSnooze a, NudgeSnooze b) {
  final byOrder = (a.order ?? 0).compareTo(b.order ?? 0);
  if (byOrder != 0) return byOrder;
  final byTime = a.snoozedAt.compareTo(b.snoozedAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
