import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/home_widget/service/companion_portrait.dart';

Future<(ui.Image, ByteData)> _decode(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  addTearDown(codec.dispose);
  final image = (await codec.getNextFrame()).image;
  addTearDown(image.dispose);
  return (image, (await image.toByteData())!);
}

int _alpha((ui.Image, ByteData) decoded, int x, int y) =>
    decoded.$2.getUint8((y * decoded.$1.width + x) * 4 + 3);

void main() {
  test('her plain portrait is a square on a clear background', () async {
    final decoded = await _decode(
      await renderCompanionPortrait(CompanionLook.grandma, pixels: 64),
    );

    expect((decoded.$1.width, decoded.$1.height), (64, 64));
    // A corner is empty, her face in the middle is painted.
    expect(_alpha(decoded, 0, 0), 0);
    expect(_alpha(decoded, 32, 32), 255);
  });

  test('a capture portrait is taller, with the tool above her', () async {
    final seen = <String>{};
    for (final portrait in CompanionPortrait.values.skip(1)) {
      final decoded = await _decode(
        await renderCompanionPortrait(
          CompanionLook.grandma,
          portrait: portrait,
          pixels: 100,
        ),
      );

      expect((decoded.$1.width, decoded.$1.height), (100, 135));
      // The corner stays clear; her face is low on the left and the tool
      // stands above it, in the upper half.
      expect(_alpha(decoded, 3, 3), 0, reason: portrait.name);
      expect(_alpha(decoded, 35, 102), 255, reason: portrait.name);
      expect(
        [for (var y = 15; y < 65; y++) _alpha(decoded, 62, y)],
        contains(255),
        reason: portrait.name,
      );
      seen.add(decoded.$2.buffer.asUint8List().join(','));
    }

    // Each button shows its own tool.
    expect(seen, hasLength(4));
  });
}
