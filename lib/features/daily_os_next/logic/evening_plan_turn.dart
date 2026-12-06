import 'package:collection/collection.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';

/// What one spoken or typed answer came to: the plan with every card it
/// filled, and what the agent says or does beside it.
class EveningPlanTurnResult {
  const new({
    required this.plan,
    this.say,
    this.parts = const [],
    this.note,
    this.confirm = false,
    this.stop = false,
  });

  final EveningPlanData plan;

  /// The agent's words back to the user, or null.
  final String? say;

  /// The planning cards the agent shows under its words, checked against
  /// the plan: each a part of the planning catalog.
  final List<Map<String, Object?>> parts;

  /// Something off the plan the user said, to be kept as a note.
  final String? note;

  /// The user confirmed the plan in words.
  final bool confirm;

  /// The user wants to stop for now.
  final bool stop;
}

/// The argument names of the planning turn's one tool call.
abstract final class EveningPlanTurnArgs {
  static const say = 'say';
  static const show = 'show';
  static const itemsNamed = 'items_named';
  static const carryOvers = 'carry_overs';
  static const mustDo = 'must_do';
  static const furtherItems = 'further_items';
  static const estimates = 'estimates';
  static const startCue = 'start_cue';
  static const firstStep = 'first_step';
  static const outcomes = 'outcomes';
  static const removeItems = 'remove_items';
  static const note = 'note';
  static const confirm = 'confirm';
  static const stop = 'stop';

  static const id = 'id';
  static const title = 'title';
  static const item = 'item';
  static const minutes = 'minutes';
  static const decision = 'decision';
  static const movedTo = 'moved_to';
  static const outcome = 'outcome';
  static const component = 'component';
  static const options = 'options';
}

/// Applies the model's reading of what the user said — the [args] of its one
/// tool call — to [plan].
///
/// The model names things; nothing it names is trusted further than the plan
/// can check. An item reference resolves against the plan's items, the
/// candidates and [suggestions], by id first and then by title; one that
/// resolves to nothing is taken as a new item only where the user can have
/// named one (the must-do, the further items) and is dropped everywhere
/// else. Malformed parts are skipped one by one, so one bad field never
/// costs the user the rest of what they said.
///
/// [newItemId] mints the id of an item the user named in their own words.
EveningPlanTurnResult applyEveningPlanTurn({
  required EveningPlanData plan,
  required Map<String, Object?> args,
  required String Function() newItemId,
  List<EveningPlanItem> suggestions = const [],
}) {
  var next = plan;

  // Named items first: later fields may refer to them by title.
  for (final named in _maps(args[EveningPlanTurnArgs.itemsNamed])) {
    final title = _text(named[EveningPlanTurnArgs.title]);
    if (title == null) continue;
    final known = _resolve(next, title, suggestions);
    final minutes = _minutes(named[EveningPlanTurnArgs.minutes]);
    if (known != null) {
      if (minutes != null) next = _estimate(next, known.id, minutes);
      continue;
    }
    next = next.copyWith(
      candidates: [
        ...next.candidates,
        EveningPlanItem(
          id: newItemId(),
          title: title,
          estimateMinutes: minutes,
        ),
      ],
    );
  }

  for (final decided in _maps(args[EveningPlanTurnArgs.carryOvers])) {
    final id = _text(decided[EveningPlanTurnArgs.id]);
    final decision =
        EveningCarryOverDecision.values.asNameMap()[_text(
          decided[EveningPlanTurnArgs.decision],
        )];
    if (id == null || decision == null) continue;
    final carryOver = next.carryOvers.firstWhereOrNull(
      (carryOver) => carryOver.id == id || _sameTitle(carryOver.title, id),
    );
    if (carryOver == null) continue;
    next = next.decideCarryOver(
      carryOver.id,
      decision,
      movedTo: DateTime.tryParse(
        _text(decided[EveningPlanTurnArgs.movedTo]) ?? '',
      ),
    );
  }

  // Something new that the model names twice is one item, not two.
  final created = <String, EveningPlanItem>{};
  EveningPlanItem itemFor(String reference) =>
      _resolve(next, reference, suggestions) ??
      created.putIfAbsent(
        reference.toLowerCase(),
        () => EveningPlanItem(id: newItemId(), title: reference),
      );

  final mustDo = _text(args[EveningPlanTurnArgs.mustDo]);
  if (mustDo != null) next = next.chooseMustDo(itemFor(mustDo));

  final further = args[EveningPlanTurnArgs.furtherItems];
  if (further is List && next.mustDo != null) {
    next = next.chooseFurtherItems([
      for (final reference in further.map(_text).nonNulls) itemFor(reference),
    ]);
  }

  for (final estimate in _maps(args[EveningPlanTurnArgs.estimates])) {
    final reference = _text(estimate[EveningPlanTurnArgs.item]);
    final minutes = _minutes(estimate[EveningPlanTurnArgs.minutes]);
    if (reference == null || minutes == null) continue;
    final item = _resolve(next, reference, const []);
    if (item != null) next = _estimate(next, item.id, minutes);
  }

  final startCue = _text(args[EveningPlanTurnArgs.startCue]);
  final firstStep = _text(args[EveningPlanTurnArgs.firstStep]);
  final first = next.mustDo;
  if (first != null && (startCue != null || firstStep != null)) {
    next = next.updateItem(
      first.copyWith(
        startCue: startCue ?? first.startCue,
        firstStep: firstStep ?? first.firstStep,
      ),
    );
  }

  for (final outcome in _maps(args[EveningPlanTurnArgs.outcomes])) {
    final item = _planItem(next, _text(outcome[EveningPlanTurnArgs.item]));
    final value =
        EveningPlanItemOutcome.values.asNameMap()[_text(
          outcome[EveningPlanTurnArgs.outcome],
        )];
    if (item == null || value == null) continue;
    next = next.updateItem(item.copyWith(outcome: value));
  }

  final removals = args[EveningPlanTurnArgs.removeItems];
  if (removals is List) {
    for (final reference in removals.map(_text).nonNulls) {
      final item = _planItem(next, reference);
      if (item != null) next = next.removeItem(item.id);
    }
  }

  return EveningPlanTurnResult(
    plan: next,
    say: _text(args[EveningPlanTurnArgs.say]),
    parts: _parts(next, args[EveningPlanTurnArgs.show]),
    note: _text(args[EveningPlanTurnArgs.note]),
    // Only a plan that is ready to confirm can be confirmed in words: "yes"
    // said to an earlier card is that card's answer, not the plan's.
    confirm:
        args[EveningPlanTurnArgs.confirm] == true &&
        eveningPlanStep(next) == EveningPlanStep.confirm,
    stop: args[EveningPlanTurnArgs.stop] == true,
  );
}

/// The cards the agent asked to [show], as parts of the planning catalog.
/// A card it may not show, an estimate of no plan item and quick replies
/// without words are left out one by one; its words stand without them.
/// Quick replies beside a step card are left out too: the card already
/// answers, for free, what they would send to the model.
List<Map<String, Object?>> _parts(EveningPlanData plan, Object? show) {
  final parts = _shownParts(plan, show);
  final asksCard = parts.any(
    (part) => EveningPlanParts.stepCards.contains(part['component']),
  );
  return [
    for (final part in parts)
      if (!asksCard || part['component'] != EveningPlanParts.quickReplies) part,
  ];
}

List<Map<String, Object?>> _shownParts(
  EveningPlanData plan,
  Object? show,
) => [
  for (final part in _maps(show))
    if (_text(part[EveningPlanTurnArgs.component]) case final name?
        when eveningPlanShowableNames.contains(name))
      ?switch (name) {
        EveningPlanParts.estimate => switch (_planItem(
          plan,
          _text(part[EveningPlanTurnArgs.item]),
        )) {
          final item? => eveningPlanPart(name, {
            EveningPlanParts.itemProp: item.id,
          }),
          null => null,
        },
        EveningPlanParts.quickReplies => switch ([
          for (final option
              in (part[EveningPlanTurnArgs.options] is List
                  ? part[EveningPlanTurnArgs.options]! as List
                  : const <Object?>[]))
            ?_text(option),
        ].take(eveningPlanQuickRepliesMax).toList()) {
          final options when options.isNotEmpty => eveningPlanPart(name, {
            EveningPlanParts.optionsProp: options,
          }),
          _ => null,
        },
        _ => eveningPlanPart(name),
      },
];

Iterable<Map<String, Object?>> _maps(Object? value) => value is List
    ? value.whereType<Map<Object?, Object?>>().map(
        (map) => map.cast<String, Object?>(),
      )
    : const [];

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// A whole, positive number of minutes; a model that writes `45.0` means 45.
int? _minutes(Object? value) {
  final minutes = value is num ? value.round() : null;
  return minutes != null && minutes > 0 ? minutes : null;
}

bool _sameTitle(String a, String b) =>
    a.trim().toLowerCase() == b.trim().toLowerCase();

/// Sets the estimate of the item or candidate with [id]: said of a
/// candidate, it is there when the candidate is chosen.
EveningPlanData _estimate(EveningPlanData plan, String id, int minutes) {
  EveningPlanItem sized(EveningPlanItem item) =>
      item.id == id ? item.copyWith(estimateMinutes: minutes) : item;
  return plan.copyWith(
    items: plan.items.map(sized).toList(),
    candidates: plan.candidates.map(sized).toList(),
  );
}

EveningPlanItem? _planItem(EveningPlanData plan, String? reference) =>
    reference == null
    ? null
    : plan.items.firstWhereOrNull((item) => item.id == reference) ??
          plan.items.firstWhereOrNull(
            (item) => _sameTitle(item.title, reference),
          );

EveningPlanItem? _resolve(
  EveningPlanData plan,
  String reference,
  List<EveningPlanItem> suggestions,
) {
  final known = [
    ...plan.items,
    ...eveningPlanCandidates(plan, suggestions: suggestions),
  ];
  return known.firstWhereOrNull((item) => item.id == reference) ??
      known.firstWhereOrNull((item) => _sameTitle(item.title, reference));
}
