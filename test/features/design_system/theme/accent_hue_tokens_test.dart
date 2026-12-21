import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/accent_hue_tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PersonaAccentHues.forId', () {
    test('gives a person the same hue on every device and visit', () {
      for (final brightness in Brightness.values) {
        final ramp = PersonaAccentHues.ramp(brightness);
        for (final id in ['pebble', 'flaps', 'krill', '']) {
          final hue = PersonaAccentHues.forId(id, brightness);
          expect(ramp, contains(hue), reason: id);
          expect(PersonaAccentHues.forId(id, brightness), hue);
        }
      }
      // Pinned: FNV-1a of the id, not the platform's own string hash.
      final dark = PersonaAccentHues.ramp(Brightness.dark);
      expect(
        PersonaAccentHues.forId('pebble', Brightness.dark),
        dark[0x0e4af7dd % dark.length],
      );
    });

    test('spreads people over the ramp', () {
      final hues = {
        for (var i = 0; i < 40; i++)
          PersonaAccentHues.forId('person-$i', Brightness.dark),
      };
      expect(hues.length, greaterThan(3));
    });
  });

  test('the tunnel scene has a dark of space and a cool and a warm light', () {
    expect(TunnelSceneHues.space.computeLuminance(), lessThan(0.01));
    // Cool leans blue, warm leans red.
    expect(TunnelSceneHues.cool.b, greaterThan(TunnelSceneHues.cool.r));
    expect(TunnelSceneHues.warm.r, greaterThan(TunnelSceneHues.warm.b));
    expect(
      TunnelSceneHues.warm.computeLuminance(),
      greaterThan(TunnelSceneHues.cool.computeLuminance()),
    );
  });
}
