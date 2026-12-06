import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';

/// The steps of an evening planning session, in the order they are asked.
enum EveningPlanStep {
  /// One broad question; the user talks freely or skips to the cards.
  opener,

  /// One decision per item left unfinished today.
  leftovers,

  /// The one item that has to happen.
  mustDo,

  /// Two or three more items.
  furtherItems,

  /// A rough estimate for an item that has none.
  estimates,

  /// What the must-do follows, and its first small step.
  startCue,

  /// The whole plan, read back, waiting for the user's yes.
  confirm,

  /// The plan is confirmed.
  done,
}

/// A fixed appointment on the planned day.
typedef EveningAppointment = ({String title, DateTime start, DateTime end});

/// What a session knows about the planned day beside the plan itself, loaded
/// once before the opener: its fixed [appointments], and the [suggestions] —
/// tasks due soon and goals that need attention — offered as optional chips —
/// and the [workingDay] the free time is counted in.
class EveningPlanContext {
  const new({
    this.appointments = const [],
    this.suggestions = const [],
    this.workingDay,
  });

  final List<EveningAppointment> appointments;
  final List<EveningPlanItem> suggestions;

  /// The working hours of the planned day; null when they cannot be read.
  final ({DateTime start, DateTime end})? workingDay;
}

/// How many optional chips — due tasks and goals — a card offers at most.
const eveningPlanSuggestionLimit = 3;

/// How many spoken or typed answers a session takes before the agent asks
/// whether to go on — each is one model call.
const eveningPlanTurnSoftCap = 20;

/// How many further items a plan holds by default, beside the must-do.
const eveningPlanFurtherItemLimit = 3;

/// The estimates the Estimate card offers, in minutes.
const eveningPlanEstimateChoices = [15, 30, 60, 120];

/// The first step [plan] has not settled — the card the session shows next.
///
/// A step the user's own words already answered is skipped, because its
/// answer is in the plan: that is the whole rule, so resuming a draft and
/// continuing a session are the same computation.
EveningPlanStep eveningPlanStep(EveningPlanData plan) {
  if (plan.isConfirmed) return EveningPlanStep.done;
  if (!plan.openerDone) return EveningPlanStep.opener;
  if (plan.carryOvers.any((carryOver) => !carryOver.isDecided)) {
    return EveningPlanStep.leftovers;
  }
  final mustDo = plan.mustDo;
  if (mustDo == null) return EveningPlanStep.mustDo;
  // The must-do's estimate comes before the further items, so their running
  // total starts from a real number.
  if (mustDo.estimateMinutes == null) return EveningPlanStep.estimates;
  if (!plan.furtherItemsDone) return EveningPlanStep.furtherItems;
  if (plan.items.any((item) => item.estimateMinutes == null)) {
    return EveningPlanStep.estimates;
  }
  if (!mustDo.hasStart) return EveningPlanStep.startCue;
  return EveningPlanStep.confirm;
}

/// The item the Estimate card asks about: the first without an estimate.
EveningPlanItem? eveningPlanItemToEstimate(EveningPlanData plan) =>
    plan.items.firstWhereOrNull((item) => item.estimateMinutes == null);

/// The minutes [plan] has planned: the estimates of its items that were not
/// moved or dropped.
int eveningPlanPlannedMinutes(EveningPlanData plan) => plan.items
    .where(
      (item) =>
          item.outcome == EveningPlanItemOutcome.open ||
          item.outcome == EveningPlanItemOutcome.done,
    )
    .map((item) => item.estimateMinutes ?? 0)
    .sum;

/// Whether [plan] holds more than the day has free. False while the free
/// time is unknown.
bool eveningPlanOverBudget(EveningPlanData plan) {
  final free = plan.freeMinutes;
  return free != null && eveningPlanPlannedMinutes(plan) > free;
}

/// What the must-do and further-item cards offer, in the order the spec
/// names: what the user said in the opener, today's leftovers marked for
/// tomorrow, then [suggestions] — tasks due soon and goals that need
/// attention. Whatever the plan already holds is left out.
List<EveningPlanItem> eveningPlanCandidates(
  EveningPlanData plan, {
  List<EveningPlanItem> suggestions = const [],
}) {
  final taken = <String>{
    for (final item in plan.items) ...item._keys,
  };
  final candidates = <EveningPlanItem>[];
  void offer(EveningPlanItem item) {
    if (item._keys.any(taken.contains)) return;
    taken.addAll(item._keys);
    candidates.add(item);
  }

  plan.candidates.forEach(offer);
  for (final carryOver in plan.carryOvers) {
    if (carryOver.decision == EveningCarryOverDecision.tomorrow) {
      offer(
        EveningPlanItem(
          id: carryOver.id,
          title: carryOver.title,
          taskId: carryOver.taskId,
        ),
      );
    }
  }
  suggestions.forEach(offer);
  return candidates;
}

/// The free minutes of a working day of [workingMinutes] starting at
/// [workingStart], after the fixed [appointments] inside it. Overlapping
/// appointments count once.
int eveningPlanFreeMinutes({
  required DateTime workingStart,
  required int workingMinutes,
  required Iterable<({DateTime start, DateTime end})> appointments,
}) {
  final workingEnd = workingStart.add(Duration(minutes: workingMinutes));
  final inside = [
    for (final appointment in appointments)
      if (appointment.end.isAfter(workingStart) &&
          appointment.start.isBefore(workingEnd))
        (
          start: appointment.start.isBefore(workingStart)
              ? workingStart
              : appointment.start,
          end: appointment.end.isAfter(workingEnd)
              ? workingEnd
              : appointment.end,
        ),
  ]..sort((a, b) => a.start.compareTo(b.start));
  var busy = 0;
  DateTime? coveredUntil;
  for (final span in inside) {
    final from = coveredUntil != null && coveredUntil.isAfter(span.start)
        ? coveredUntil
        : span.start;
    if (span.end.isAfter(from)) {
      busy += span.end.difference(from).inMinutes;
      coveredUntil = span.end;
    }
  }
  return math.max(0, workingMinutes - busy);
}

extension EveningCarryOverDecided on EveningCarryOver {
  /// A move is only decided once its day is picked.
  bool get isDecided =>
      decision != null &&
      (decision != EveningCarryOverDecision.move || movedTo != null);
}

extension EveningPlanItemStart on EveningPlanItem {
  /// Whether the item has both its start cue and its first step.
  bool get hasStart =>
      (startCue?.trim().isNotEmpty ?? false) &&
      (firstStep?.trim().isNotEmpty ?? false);

  /// What makes two items the same thing: the id, and the task or goal they
  /// stand for.
  Set<String> get _keys => {
    id,
    if (taskId != null) 'task:$taskId',
    if (goalId != null) 'goal:$goalId',
  };
}

/// The session's edits, each returning the changed plan. Every edit of a
/// confirmed plan is the caller's to stamp as a new confirmed revision.
extension EveningPlanEdits on EveningPlanData {
  /// Records the decision on the leftover [id].
  EveningPlanData decideCarryOver(
    String id,
    EveningCarryOverDecision decision, {
    DateTime? movedTo,
  }) => copyWith(
    carryOvers: [
      for (final carryOver in carryOvers)
        // Only a task has a date to move: an item in the user's own words
        // moved to a day would be on no plan at all.
        if (carryOver.id == id &&
            !(decision == EveningCarryOverDecision.move &&
                carryOver.taskId == null))
          carryOver.copyWith(
            decision: decision,
            movedTo: decision == EveningCarryOverDecision.move ? movedTo : null,
          )
        else
          carryOver,
    ],
  );

  /// Makes [item] the must-do. A must-do it replaces goes back among the
  /// candidates, so changing the answer loses nothing.
  EveningPlanData chooseMustDo(EveningPlanItem item) {
    final previous = mustDo;
    if (previous != null && previous.id == item.id) return this;
    return copyWith(
      items: [
        item,
        for (final other in items.skip(1))
          if (other.id != item.id) other,
      ],
      candidates: [
        if (previous != null)
          previous.copyWith(startCue: null, firstStep: null),
        for (final candidate in candidates)
          if (candidate.id != item.id) candidate,
      ],
    );
  }

  /// Sets the items beside the must-do to [further] and closes the step.
  /// Items it drops go back among the candidates.
  EveningPlanData chooseFurtherItems(List<EveningPlanItem> further) {
    final first = mustDo;
    if (first == null) return this;
    // Each once, and no more than the plan holds: a model turn may name an
    // item twice, or five of them.
    final seen = {first.id};
    final distinct = [
      for (final item in further)
        if (seen.add(item.id)) item,
    ];
    final chosen = distinct.take(eveningPlanFurtherItemLimit).toList();
    final keptIds = {first.id, for (final item in chosen) item.id};
    final offered = <String>{};
    return copyWith(
      items: [first, ...chosen],
      candidates: [
        for (final item in [
          ...candidates,
          ...items.skip(1),
          // What did not fit stays on offer.
          ...distinct.skip(eveningPlanFurtherItemLimit),
        ])
          if (!keptIds.contains(item.id) && offered.add(item.id)) item,
      ],
      furtherItemsDone: true,
    );
  }

  /// Replaces the item with [item]'s id by [item].
  EveningPlanData updateItem(EveningPlanItem item) => copyWith(
    items: [
      for (final existing in items)
        if (existing.id == item.id) item else existing,
    ],
  );

  /// Takes the item [id] out of the plan.
  EveningPlanData removeItem(String id) => copyWith(
    items: [
      for (final item in items)
        if (item.id != id) item,
    ],
  );

  /// Adds one turn to the chat: [parts] are the planning cards shown under
  /// it, stored as the turn's A2UI surface.
  EveningPlanData addTurn({
    required EveningPlanStep step,
    required String text,
    required bool fromUser,
    bool fromApp = false,
    List<Map<String, Object?>> parts = const [],
  }) => copyWith(
    turns: [
      ...turns,
      EveningPlanTurn(
        step: step.name,
        text: text,
        fromUser: fromUser,
        fromApp: fromApp,
        surface: parts.isEmpty
            ? null
            : composeEveningPlanSurface(
                eveningPlanSurfaceId(turns.length),
                parts,
              ),
      ),
    ],
  );

  /// Asks the open card when the chat has not shown it yet: after a tap, or
  /// after a model turn that left it out. The app's own question needs no
  /// model, so a tap stays free, and no session can end without the card
  /// that settles its step. A saved plan is asked nothing.
  EveningPlanData askOpenCard() {
    if (isConfirmed) return this;
    final step = eveningPlanStep(this);
    final card = _openCardParts(
      step,
    ).map(eveningPlanCardKey).nonNulls.lastOrNull;
    if (card == null || card == eveningPlanLastCardKey(turns)) return this;
    return askCard(step);
  }

  /// Asks the card of [step] at the end of the chat, as the app's own turn.
  EveningPlanData askCard(EveningPlanStep step) {
    final parts = _openCardParts(step);
    return parts.isEmpty
        ? this
        : addTurn(
            step: step,
            text: '',
            fromUser: false,
            fromApp: true,
            parts: parts,
          );
  }

  /// Whether the chat shows the card of [step] anywhere.
  bool showsCard(EveningPlanStep step) =>
      _openCardParts(step)
          .map(eveningPlanCardKey)
          .nonNulls
          .any((card) => eveningPlanLatestShowing(turns, card) != null);

  /// What the app shows when it asks [step] itself.
  List<Map<String, Object?>> _openCardParts(EveningPlanStep step) =>
      switch (step) {
        EveningPlanStep.opener => [eveningPlanPart(EveningPlanParts.opener)],
        EveningPlanStep.leftovers => [
          eveningPlanPart(EveningPlanParts.leftovers),
        ],
        EveningPlanStep.mustDo => [
          eveningPlanPart(EveningPlanParts.dayShape),
          eveningPlanPart(EveningPlanParts.mustDo),
        ],
        EveningPlanStep.furtherItems => [
          eveningPlanPart(EveningPlanParts.moreItems),
        ],
        EveningPlanStep.estimates => [
          if (eveningPlanItemToEstimate(this) case final item?)
            eveningPlanPart(EveningPlanParts.estimate, {
              EveningPlanParts.itemProp: item.id,
            }),
        ],
        EveningPlanStep.startCue => [
          eveningPlanPart(EveningPlanParts.startCue),
        ],
        EveningPlanStep.confirm => [eveningPlanPart(EveningPlanParts.review)],
        EveningPlanStep.done => const [],
      };

  /// How many spoken or typed answers the session has taken so far.
  int get answersTaken => turns.where((turn) => turn.fromUser).length;
}

/// The hour a planning evening ends: before it, "tonight" is still the
/// evening of the day before.
const eveningPlanEveningEndHour = 4;

/// The day an evening planning session at [now] plans: tomorrow, or today
/// when the evening has run past midnight.
DateTime eveningPlanDateFor(DateTime now) => DateTime(
  now.year,
  now.month,
  now.hour < eveningPlanEveningEndHour ? now.day : now.day + 1,
);
