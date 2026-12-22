import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  final style = TunnelStyle.fromTokens(dsTokensDark);

  test('the scene takes its three hues and its type from tokens', () {
    expect(style.space, TunnelSceneHues.space);
    expect(style.cool, TunnelSceneHues.cool);
    expect(style.warm, TunnelSceneHues.warm);
    expect(style.light, dsTokensDark.colors.text.highEmphasis);
    final caption = dsTokensDark.typography.styles.others.caption;
    expect(style.nameStyle.fontSize, caption.fontSize);
    expect(style.nameStyle.fontWeight, dsTokensDark.typography.weight.semiBold);
    // A dark halo keeps a name readable over its own ribbon.
    expect(style.nameStyle.shadows, hasLength(2));
    expect(style.monthStyle.color, dsTokensDark.colors.text.mediumEmphasis);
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

  group('TunnelLabels', () {
    final scene = TunnelScene(
      penguinTunnelYear(),
      freeMomentColor: style.light,
    );

    test('lays out a name per month and per current', () {
      final labels = tunnelTestLabels(scene, style);
      addTearDown(labels.dispose);
      expect(labels.months, hasLength(scene.monthStarts.length));
      expect(labels.stripMonths, hasLength(scene.monthStarts.length));
      expect(labels.months.first.text!.toPlainText(), 'M12');
      expect(labels.stripMonths.first.text!.toPlainText(), 'm12');
      expect(labels.months.first.text!.style, style.monthStyle);
      expect(labels.names.keys, scene.paths.keys);
      final pebble = labels.names['pebble']!;
      expect(pebble.text!.toPlainText(), 'Pebble');
      // Each name is in the colour of its current.
      expect(pebble.text!.style!.color, scene.paths['pebble']!.current.color);
      expect(pebble.width, greaterThan(0));
      expect(pebble.maxLines, 1);
    });

    test('follows the text scale of the device', () {
      final plain = tunnelTestLabels(scene, style);
      final large = TunnelLabels(
        scene: scene,
        style: style,
        formatMonth: (month) => 'M${month.month}',
        formatStripMonth: (month) => 'm${month.month}',
        textScaler: const TextScaler.linear(2),
        textDirection: TextDirection.ltr,
      );
      addTearDown(plain.dispose);
      addTearDown(large.dispose);
      expect(
        large.names['pebble']!.height,
        greaterThan(plain.names['pebble']!.height * 1.5),
      );
    });

    test('releases every painter when disposed', () {
      final labels = tunnelTestLabels(scene, style)..dispose();
      for (final painter in [
        ...labels.months,
        ...labels.stripMonths,
        ...labels.names.values,
      ]) {
        expect(painter.debugDisposed, isTrue);
      }
    });
  });
}
