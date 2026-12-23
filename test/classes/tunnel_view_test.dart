import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';

void main() {
  test('a way in says what it narrows to, whatever is in the id', () {
    for (final kind in TunnelFilterKind.values) {
      final filter = TunnelFilter(kind, 'a b&c=d');
      expect(tunnelViewOf(Uri.parse(tunnelFilterPath(filter))), (
        filter: filter,
        eventId: null,
        month: null,
      ));
    }
    expect(tunnelViewOf(Uri.parse(tunnelEventPath('feast'))), (
      filter: null,
      eventId: 'feast',
      month: null,
    ));
  });

  test('two filters for the same thing are one', () {
    final filters = {
      for (final id in ['krill', 'krill', 'pebble'])
        TunnelFilter(TunnelFilterKind.person, id),
      const TunnelFilter(TunnelFilterKind.project, 'krill'),
    };
    expect(filters, hasLength(3));
  });

  test('a way in at a month names it, whatever its number', () {
    for (final month in [DateTime(2026, 11), DateTime(2027)]) {
      expect(tunnelViewOf(Uri.parse(tunnelMonthPath(month))).month, month);
    }
    expect(tunnelMonthPath(DateTime(2027, 1, 20)), '/tunnel?month=2027-01');
  });

  test('the tab itself, or a way in that says nothing, shows the whole '
      'year', () {
    for (final route in [
      tunnelRootPath,
      '/tunnel?person=',
      '/tunnel?x=y',
      '/tunnel?month=2026-13',
      '/tunnel?month=November',
    ]) {
      expect(tunnelViewOf(Uri.parse(route)), (
        filter: null,
        eventId: null,
        month: null,
      ));
    }
  });
}
