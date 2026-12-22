import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

void main() {
  final year = TunnelYear(
    now: DateTime(2026, 12, 22),
    weeks: const [],
    currents: const [],
    moments: const [],
  );

  test('weeksBack counts fractional weeks before now', () {
    expect(year.weeksBack(DateTime(2026, 12, 22)), 0);
    expect(year.weeksBack(DateTime(2026, 12, 15)), 1);
    expect(year.weeksBack(DateTime(2026, 12, 18, 12)), 0.5);
    // The future is negative, so callers can tell it apart.
    expect(year.weeksBack(DateTime(2026, 12, 29)), -1);
  });

  test('dateAt is the inverse of weeksBack', () {
    expect(year.dateAt(0), DateTime(2026, 12, 22));
    expect(year.dateAt(2), DateTime(2026, 12, 8));
    for (final at in [DateTime(2026, 7, 4, 9, 30), DateTime(2026, 1, 2, 23)]) {
      expect(year.dateAt(year.weeksBack(at)), at);
    }
  });

  test('dayAt is the calendar day, and the newest is the one now ends', () {
    expect(year.dayAt(0), DateTime(2026, 12, 21));
    for (final at in [
      DateTime(2026, 12, 21),
      DateTime(2026, 7, 4),
      DateTime(2026, 7, 4, 23, 59),
      DateTime(2026, 3, 29, 12),
    ]) {
      // Not even a rounding error away from midnight.
      expect(
        year.dayAt(year.weeksBack(at) + 1e-12),
        DateTime(at.year, at.month, at.day),
      );
    }
  });

  test('a moment defaults to an unmarked event that floats free', () {
    final moment = TunnelMoment(
      id: 'm',
      at: DateTime(2026, 12),
      title: 'Lift-off',
      cue: 'Every pod reached the cold ring.',
      weight: 0.5,
    );
    expect(moment.mark, TunnelMark.none);
    expect(moment.isSummary, isFalse);
    expect(moment.currentId, isNull);
  });

  test('a current defaults to no light, contacts or joins', () {
    const current = TunnelCurrent(
      id: 'c',
      name: 'Pebble',
      kind: TunnelCurrentKind.person,
      color: Color(0xFF62E0B8),
      home: Offset(80, 120),
    );
    expect(current.intensity, isEmpty);
    expect(current.contacts, isEmpty);
    expect(current.joins, isEmpty);
    expect(
      TunnelJoin(
        hostId: 'h',
        from: DateTime(2026),
        to: DateTime(2026, 2),
      ).strength,
      1,
    );
  });
}
