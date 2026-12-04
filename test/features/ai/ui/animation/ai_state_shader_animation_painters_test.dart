import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/ai/ui/animation/ai_state_shader_animation.dart';
import 'package:material_ui/material_ui.dart';

import 'ai_state_shader_animation_test_helpers.dart';

void main() {
  group('AI state shader painters', () {
    // One shared load per program instead of per-test asset reads.
    late ui.FragmentProgram thinkingProgram;

    setUpAll(() async {
      thinkingProgram = await ui.FragmentProgram.fromAsset(
        AiStateShaderAssets.thinkingLine,
      );
    });

    testWidgets('paint thinking shader and compare repaint inputs', (
      _,
    ) async {
      final painter = AiThinkingLineShaderPainter(
        program: thinkingProgram,
        time: 2,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 5,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x00000000),
      );
      final samePainter = AiThinkingLineShaderPainter(
        program: thinkingProgram,
        time: 2,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 5,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x00000000),
      );
      final changedPainter = AiThinkingLineShaderPainter(
        program: thinkingProgram,
        time: 3,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 5,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x00000000),
      );
      final changedOpacityPainter = AiThinkingLineShaderPainter(
        program: thinkingProgram,
        time: 2,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 5,
        pulse: 0.6,
        opacity: 0.5,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x00000000),
      );

      hPaintWith(painter, const Size(320, 72));

      expect(samePainter.shouldRepaint(painter), isFalse);
      expect(changedPainter.shouldRepaint(painter), isTrue);
      expect(changedOpacityPainter.shouldRepaint(painter), isTrue);
    });

    testWidgets('changing only the thinking shader route forces a repaint', (
      _,
    ) async {
      // The route selects a different visual program branch inside the
      // thinking shader, so changing only that input must repaint.
      AiThinkingLineShaderPainter thinking(AiThinkingShaderRoute route) =>
          AiThinkingLineShaderPainter(
            program: thinkingProgram,
            time: 2,
            speed: 2.3,
            amplitude: 0.7,
            randomness: 0.9,
            lineCount: 5,
            pulse: 0.6,
            route: route,
            primaryColor: const Color(0xFF63D7C7),
            secondaryColor: const Color(0xFFE9EEF2),
            backgroundColor: const Color(0x00000000),
          );

      for (final route in AiThinkingShaderRoute.values) {
        final other = AiThinkingShaderRoute
            .values[(route.index + 1) % AiThinkingShaderRoute.values.length];
        expect(
          thinking(route).shouldRepaint(thinking(other)),
          isTrue,
          reason: 'thinking $route vs $other must repaint',
        );
        expect(
          thinking(route).shouldRepaint(thinking(route)),
          isFalse,
          reason: 'thinking $route vs itself must not repaint',
        );
      }
    });

    test('paint fallback painters and compare repaint inputs', () {
      final thinkingPainter = AiThinkingLineFallbackPainter(
        time: 1.4,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 9,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x11000000),
      );
      final singleLineThinkingPainter = AiThinkingLineFallbackPainter(
        time: 1.4,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 1,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x00000000),
      );
      final sameThinkingPainter = AiThinkingLineFallbackPainter(
        time: 1.4,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 9,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x11000000),
      );
      final changedThinkingPainter = AiThinkingLineFallbackPainter(
        time: 1.4,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.5,
        lineCount: 9,
        pulse: 0.6,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x11000000),
      );
      final changedOpacityThinkingPainter = AiThinkingLineFallbackPainter(
        time: 1.4,
        speed: 2.3,
        amplitude: 0.7,
        randomness: 0.9,
        lineCount: 9,
        pulse: 0.6,
        opacity: 0.5,
        route: AiThinkingShaderRoute.decoderBars,
        primaryColor: const Color(0xFF63D7C7),
        secondaryColor: const Color(0xFFE9EEF2),
        backgroundColor: const Color(0x11000000),
      );

      hPaintWith(thinkingPainter, const Size(320, 72));
      hPaintWith(singleLineThinkingPainter, const Size(320, 72));

      expect(sameThinkingPainter.shouldRepaint(thinkingPainter), isFalse);
      expect(changedThinkingPainter.shouldRepaint(thinkingPainter), isTrue);
      expect(
        changedOpacityThinkingPainter.shouldRepaint(thinkingPainter),
        isTrue,
      );
    });
  });

  group('shouldRepaint properties', () {
    late ui.FragmentProgram thinkingProgram;

    setUpAll(() async {
      thinkingProgram = await ui.FragmentProgram.fromAsset(
        AiStateShaderAssets.thinkingLine,
      );
    });

    AiThinkingLineShaderPainter thinkingPainter({
      required int seed,
      int? bumpField,
    }) {
      double f(int i) => (seed % 89) + i + (bumpField == i ? 0.5 : 0.0);
      Color c(int i) => Color(
        0xFF000000 |
            ((((seed + i) * 2654435761) & 0x00FFFFFF) ^
                (bumpField == i ? 1 : 0)),
      );
      return AiThinkingLineShaderPainter(
        program: thinkingProgram,
        time: f(0),
        speed: f(1),
        amplitude: f(2),
        randomness: f(3),
        lineCount: (seed % 7) + 1 + (bumpField == 4 ? 1 : 0),
        pulse: f(5),
        opacity: (seed.isEven ? 0.5 : 1.0) - (bumpField == 6 ? 0.1 : 0.0),
        route:
            AiThinkingShaderRoute.values[(seed + (bumpField == 7 ? 1 : 0)) %
                AiThinkingShaderRoute.values.length],
        primaryColor: c(8),
        secondaryColor: c(9),
        backgroundColor: c(10),
      );
    }

    glados.Glados2<int, int>(
      glados.IntAnys(glados.any).intInRange(0, 1 << 16),
      glados.IntAnys(glados.any).intInRange(0, 11),
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'thinking painter repaints iff any field differs',
      (seed, field) {
        final base = thinkingPainter(seed: seed);
        final equal = thinkingPainter(seed: seed);
        expect(
          base.shouldRepaint(equal),
          isFalse,
          reason: 'identical fields must not repaint (seed=$seed)',
        );

        final bumped = thinkingPainter(seed: seed, bumpField: field);
        expect(
          base.shouldRepaint(bumped),
          isTrue,
          reason: 'field $field changed (seed=$seed)',
        );
      },
      tags: 'glados',
    );
  });
}
