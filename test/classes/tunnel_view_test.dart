import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';

void main() {
  test('a way in says what it narrows to, whatever is in the id', () {
    for (final kind in TunnelFilterKind.values) {
      if (kind == TunnelFilterKind.month) continue;
      final filter = TunnelFilter(kind, 'a b&c=d');
      expect(tunnelViewOf(Uri.parse(tunnelFilterPath(filter))), (
        filter: filter,
        months: null,
      ));
    }
  });

  test('two filters for the same thing are one', () {
    final filters = {
      for (final id in ['krill', 'krill', 'pebble'])
        TunnelFilter(TunnelFilterKind.person, id),
      const TunnelFilter(TunnelFilterKind.project, 'krill'),
    };
    expect(filters, hasLength(3));
  });

  test('a month says its day one, whatever its number and the day asked '
      'with', () {
    for (final month in [DateTime(2026, 11), DateTime(2027)]) {
      final filter = TunnelFilter.month(
        month.add(const Duration(days: 20)),
      );
      expect(filter.asMonth, month);
      expect(tunnelViewOf(Uri.parse(tunnelFilterPath(filter))).filter, filter);
    }
    expect(
      tunnelFilterPath(TunnelFilter.month(DateTime(2027, 1, 20))),
      '/tunnel?month=2027-01',
    );
    expect(
      const TunnelFilter(TunnelFilterKind.person, '2026-11').asMonth,
      isNull,
    );
  });

  test('the way to all months of a year, and to the page of one', () {
    for (final (months, path) in [
      ((year: 2026, month: null), '/tunnel?months=2026'),
      ((year: 2027, month: 1), '/tunnel?months=2027-01'),
    ]) {
      expect(tunnelMonthsPath(months), path);
      expect(tunnelViewOf(Uri.parse(path)), (filter: null, months: months));
    }
  });

  test('the notes on a month are known by their id, and nothing else is', () {
    final id = tunnelMonthNotesId(DateTime(2027, 1, 20));
    expect(id, 'tunnel-month-2027-01');
    expect(isTunnelMonthNotesId(id), isTrue);
    for (final other in ['dayplan-2027-01-20', '', 'month-2027-01']) {
      expect(isTunnelMonthNotesId(other), isFalse);
    }
  });

  test('the tab itself, or a way in that says nothing, shows the whole '
      'year', () {
    for (final route in [
      tunnelRootPath,
      '/tunnel?person=',
      '/tunnel?x=y',
      '/tunnel?month=2026-13',
      '/tunnel?month=November',
      '/tunnel?months=',
      '/tunnel?months=2026-13',
      '/tunnel?months=lately',
    ]) {
      expect(tunnelViewOf(Uri.parse(route)), (
        filter: null,
        months: null,
      ));
    }
  });
}
