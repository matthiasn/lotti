import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final style = TunnelStyle.fromTokens(dsTokensDark);

  test('the scene takes its three hues from tokens', () {
    expect(style.space, TunnelSceneHues.space);
    expect(style.cool, TunnelSceneHues.cool);
    expect(style.warm, TunnelSceneHues.warm);
    expect(style.light, dsTokensDark.colors.text.highEmphasis);
  });

  test('a week is lit cool when weak and warm when strong', () {
    expect(style.ambient(0), style.cool);
    expect(style.ambient(1), style.warm);
    // Full warmth a little before a full level.
    expect(style.ambient(0.87), style.warm);
    final middle = style.ambient(0.4);
    expect(middle.r, inExclusiveRange(style.cool.r, style.warm.r));
    expect(middle.b, inExclusiveRange(style.warm.b, style.cool.b));
    expect(style.ambient(0.4, gain: 2), isNot(middle));
  });

  test('each season has its own walls, blended without going grey', () {
    for (final (season, date) in [
      (0, DateTime(2026, 1, 16)),
      (1, DateTime(2026, 4, 17)),
      (2, DateTime(2026, 7, 17)),
      (3, DateTime(2026, 10, 16)),
    ]) {
      final walls = style.season(date);
      final own = TunnelSceneHues.seasons[season];
      expect(walls.body.r, closeTo(own.body.r, 0.03), reason: '$date');
      expect(walls.body.g, closeTo(own.body.g, 0.03), reason: '$date');
      expect(walls.crest.b, closeTo(own.crest.b, 0.03), reason: '$date');
    }
    var previous = style.season(DateTime(2025, 12, 31));
    for (var day = 0; day < 366; day++) {
      final walls = style.season(DateTime(2026, 1, 1 + day));
      // Clear all year, and with no jump from one day to the next, the turn
      // of the year included.
      expect(HSVColor.fromColor(walls.body).saturation, greaterThan(0.6));
      for (final (a, b) in [
        (walls.body.r, previous.body.r),
        (walls.body.g, previous.body.g),
        (walls.body.b, previous.body.b),
      ]) {
        expect((a - b).abs(), lessThan(0.08), reason: 'day $day');
      }
      previous = walls;
    }
  });

  test('a colour is lifted toward white light', () {
    const pink = Color(0xFFF27DB5);
    expect(style.lifted(pink, 0), pink);
    expect(style.lifted(pink, 1), style.light);
    final half = style.lifted(pink, 0.5);
    expect(half.g, inExclusiveRange(pink.g, style.light.g));
  });
}
