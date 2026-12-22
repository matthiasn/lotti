import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_threads.dart';

import '../../categories/test_utils.dart';

CategoryDefinition _category(String id, int day, [int? place]) =>
    CategoryTestUtils.createTestCategory(
      id: id,
      createdAt: DateTime(2026, 1, day),
    ).copyWith(tunnelPlace: place);

void main() {
  group('tunnelPlaces', () {
    test('gives the places away by age, whatever order they come in', () {
      final categories = [
        _category('c', 3),
        _category('a', 1),
        _category('b', 2),
      ];
      expect(tunnelPlaces(categories), {'a': 0, 'b': 1, 'c': 2});
      expect(tunnelPlaces(categories.reversed), tunnelPlaces(categories));
    });

    test('a stored place is kept, and a new category takes a free one', () {
      expect(
        tunnelPlaces([
          _category('old', 1, 2),
          _category('older', 2, 0),
          _category('new', 3),
          _category('newer', 4),
        ]),
        {'old': 2, 'older': 0, 'new': 1, 'newer': 3},
      );
    });

    test('a place given away twice stays with the older category', () {
      expect(
        tunnelPlaces([_category('late', 5, 0), _category('early', 1, 0)]),
        {'early': 0, 'late': 1},
      );
    });

    test('a place that cannot be is given anew', () {
      expect(tunnelPlaces([_category('a', 1, -4)]), {'a': 0});
      expect(tunnelPlaces(const []), isEmpty);
    });
  });

  test('every home is its own, on a phone and off the middle', () {
    final homes = [
      for (var place = 0; place < 24; place++) tunnelThreadHome(place),
    ];
    expect(homes.toSet(), hasLength(24));
    for (final home in homes) {
      expect(home.distance, inInclusiveRange(60, 230));
      expect(home.dx.abs(), lessThan(165));
    }
    // However many there are, one always has a home.
    expect(tunnelThreadHome(500).distance, greaterThan(40));
  });
}
