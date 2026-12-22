import 'dart:ui';

import 'package:lotti/classes/entity_definitions.dart';

/// The home spots of the threads, in design units around the path, best
/// spread first. The lower right belongs to the people.
const List<Offset> _places = [
  Offset(-95, -150),
  Offset(100, -140),
  Offset(-120, 50),
  Offset(0, -205),
  Offset(-85, 165),
  Offset(125, -40),
  Offset(-140, -55),
  Offset(20, 215),
  Offset(-45, -95),
  Offset(60, -85),
  Offset(-60, 95),
  Offset(130, -180),
];

/// Where the thread with the stored [place] runs. Past the last spot the
/// round starts again, a little further in.
Offset tunnelThreadHome(int place) {
  final round = place ~/ _places.length;
  final spot = _places[place % _places.length];
  return round == 0 ? spot : spot * (1 - 0.18 * (round % 4));
}

/// The place of every one of [categories], by id. A stored place is kept; a
/// category without one takes the lowest that is free. When two devices gave
/// the same place away, the older category keeps it.
Map<String, int> tunnelPlaces(Iterable<CategoryDefinition> categories) {
  final byAge = [...categories]
    ..sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  final places = <String, int>{};
  final taken = <int>{};
  for (final category in byAge) {
    final stored = category.tunnelPlace;
    if (stored != null && stored >= 0 && taken.add(stored)) {
      places[category.id] = stored;
    }
  }
  var next = 0;
  for (final category in byAge) {
    if (places.containsKey(category.id)) continue;
    while (!taken.add(next)) {
      next++;
    }
    places[category.id] = next;
  }
  return places;
}
