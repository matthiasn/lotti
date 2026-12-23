import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';

void main() {
  test('a way in says what it narrows to, whatever is in the id', () {
    for (final kind in TunnelFilterKind.values) {
      final filter = TunnelFilter(kind, 'a b&c=d');
      expect(tunnelViewOf(Uri.parse(tunnelFilterPath(filter))), (
        filter: filter,
        eventId: null,
      ));
    }
    expect(tunnelViewOf(Uri.parse(tunnelEventPath('feast'))), (
      filter: null,
      eventId: 'feast',
    ));
  });

  test('the tab itself, or a way in without an id, shows the whole year', () {
    for (final route in [tunnelRootPath, '/tunnel?person=', '/tunnel?x=y']) {
      expect(tunnelViewOf(Uri.parse(route)), (filter: null, eventId: null));
    }
  });
}
