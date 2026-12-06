import 'package:collection/collection.dart';
import 'package:lotti/classes/evening_plan.dart';

/// The planning chat's A2UI catalog: what a turn's cards are stored as and
/// drawn from.
const eveningPlanCatalogId = 'https://lotti.app/catalogs/evening_plan.json';

/// The A2UI protocol version a turn's surface is written in.
const eveningPlanProtocolVersion = '1.0';

/// The most quick replies one turn offers.
const eveningPlanQuickRepliesMax = 3;

/// The components of the planning catalog and their few properties. A part
/// carries no data: every card draws the plan as it stands, so a card shown
/// earlier in the chat never shows a stale plan.
abstract final class EveningPlanParts {
  /// The root, holding the turn's parts top to bottom.
  static const parts = 'Parts';

  // The step cards: each settles one step of the session.
  static const opener = 'Opener';
  static const leftovers = 'Leftovers';
  static const mustDo = 'MustDo';
  static const moreItems = 'MoreItems';
  static const estimate = 'Estimate';
  static const startCue = 'StartCue';
  static const review = 'Review';

  // What the agent shows beside them.
  static const dayShape = 'DayShape';
  static const budget = 'Budget';
  static const planSoFar = 'PlanSoFar';
  static const quickReplies = 'QuickReplies';

  /// The plan item an [estimate] sizes.
  static const itemProp = 'item';

  /// The words a [quickReplies] offers, each sent as the user's answer.
  static const optionsProp = 'options';

  static const Set<String> stepCards = {
    opener,
    leftovers,
    mustDo,
    moreItems,
    estimate,
    startCue,
    review,
  };
}

/// The parts the agent may show: every one but the opener, which is the
/// app's own first question.
const List<String> eveningPlanShowableNames = [
  EveningPlanParts.leftovers,
  EveningPlanParts.mustDo,
  EveningPlanParts.moreItems,
  EveningPlanParts.estimate,
  EveningPlanParts.startCue,
  EveningPlanParts.review,
  EveningPlanParts.dayShape,
  EveningPlanParts.budget,
  EveningPlanParts.planSoFar,
  EveningPlanParts.quickReplies,
];

/// One part of a turn: the component [name] with its [props].
Map<String, Object?> eveningPlanPart(
  String name, [
  Map<String, Object?> props = const {},
]) => {'component': name, ...props};

/// The surface id of the turn at [index] of the chat.
String eveningPlanSurfaceId(int index) => 'turn-$index';

/// The A2UI v1.0 `createSurface` message of surface [surfaceId], showing
/// [parts] top to bottom under one root.
Map<String, Object?> composeEveningPlanSurface(
  String surfaceId,
  List<Map<String, Object?>> parts,
) => {
  'version': eveningPlanProtocolVersion,
  'createSurface': {
    'surfaceId': surfaceId,
    'catalogId': eveningPlanCatalogId,
    'components': [
      {
        'id': 'root',
        'component': EveningPlanParts.parts,
        'children': [for (var i = 0; i < parts.length; i++) 'p$i'],
      },
      for (final (i, part) in parts.indexed) {...part, 'id': 'p$i'},
    ],
  },
};

/// The parts of a stored [surface], top to bottom, without the root; empty
/// for a turn of words alone or a surface this build cannot read.
List<Map<String, Object?>> eveningPlanSurfaceParts(
  Map<String, Object?>? surface,
) {
  final create = surface?['createSurface'];
  if (create is! Map || create['catalogId'] != eveningPlanCatalogId) {
    return const [];
  }
  final components = create['components'];
  if (components is! List) return const [];
  return [
    for (final component in components.whereType<Map<Object?, Object?>>())
      if (component['component'] != EveningPlanParts.parts)
        component.cast<String, Object?>(),
  ];
}

/// Which card [part] is, for telling two showings of one card apart: the
/// component name, and for an estimate the item it sizes; null for a part
/// that settles no step.
String? eveningPlanCardKey(Map<String, Object?> part) {
  final name = part['component'];
  if (name is! String || !EveningPlanParts.stepCards.contains(name)) {
    return null;
  }
  return name == EveningPlanParts.estimate
      ? '$name:${part[EveningPlanParts.itemProp]}'
      : name;
}

/// The last card shown in [turns], or null when none was.
String? eveningPlanLastCardKey(List<EveningPlanTurn> turns) => turns.reversed
    .expand((turn) => eveningPlanSurfaceParts(turn.surface).reversed)
    .map(eveningPlanCardKey)
    .firstWhereOrNull((key) => key != null);

/// The index of the last turn in [turns] that shows card [key], or null.
/// Only that showing is live: an earlier one reads as answered.
int? eveningPlanLatestShowing(List<EveningPlanTurn> turns, String key) {
  for (var index = turns.length - 1; index >= 0; index--) {
    final parts = eveningPlanSurfaceParts(turns[index].surface);
    if (parts.any((part) => eveningPlanCardKey(part) == key)) return index;
  }
  return null;
}
