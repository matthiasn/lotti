import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/ui/animation/ai_state_shader_animation.dart';
import 'package:material_ui/material_ui.dart';

import 'ai_state_shader_animation_test_helpers.dart';

void main() {
  group('AI state shader assets', () {
    test('are registered in pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains(AiStateShaderAssets.thinkingLine));
      expect(pubspec, contains('shaders:'));
    });

    testWidgets('compile as Flutter runtime-effect shaders', (tester) async {
      final thinkingProgram = await ui.FragmentProgram.fromAsset(
        AiStateShaderAssets.thinkingLine,
      );

      expect(thinkingProgram, isA<ui.FragmentProgram>());
    });

    testWidgets('cache is reused within a zone but isolated between zones', (
      tester,
    ) async {
      late Future<ui.FragmentProgram> firstZoneThinking;
      late Future<ui.FragmentProgram> secondZoneThinking;

      runZoned(() {
        firstZoneThinking = AiStateShaderProgramCache.loadThinkingLine();
        expect(
          AiStateShaderProgramCache.loadThinkingLine(),
          same(firstZoneThinking),
        );
      });
      runZoned(() {
        secondZoneThinking = AiStateShaderProgramCache.loadThinkingLine();
        expect(
          AiStateShaderProgramCache.loadThinkingLine(),
          same(secondZoneThinking),
        );
      });

      expect(secondZoneThinking, isNot(same(firstZoneThinking)));
      final programs = await Future.wait([
        firstZoneThinking,
        secondZoneThinking,
      ]);
      expect(programs, everyElement(isA<ui.FragmentProgram>()));
    });
  });

  group('AiThinkingLineShader', () {
    test('exposes five horizontal thinking routes', () {
      expect(AiThinkingShaderRoute.values, hasLength(5));
      expect(AiThinkingShaderRoute.values.map((route) => route.label), [
        'Quiet thread',
        'Packet scan',
        'Circuit trace',
        'Probability band',
        'Decoder bars',
      ]);
    });

    testWidgets('renders shader-backed painter when the program loads', (
      tester,
    ) async {
      final program = await ui.FragmentProgram.fromAsset(
        AiStateShaderAssets.thinkingLine,
      );

      await tester.pumpWidget(
        TestSurface(
          child: AiThinkingLineShader(
            width: 320,
            height: 72,
            speed: 2.3,
            amplitude: 0.7,
            randomness: 0.9,
            lineCount: 5,
            pulse: 0.6,
            primaryColor: const Color(0xFF63D7C7),
            secondaryColor: const Color(0xFFE9EEF2),
            backgroundColor: const Color(0x00000000),
            timeOverride: 2,
            programLoader: () async => program,
          ),
        ),
      );
      await tester.pump();

      expect(
        hCustomPaintUnder<AiThinkingLineShader>(tester).painter,
        isA<AiThinkingLineShaderPainter>(),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders a deterministic fallback when shader loading fails', (
      tester,
    ) async {
      await tester.pumpWidget(
        const TestSurface(
          child: AiThinkingLineShader(
            width: 320,
            height: 72,
            speed: 0.9,
            amplitude: 0.6,
            randomness: 0.5,
            pulse: 0.4,
            primaryColor: Color(0xFF63D7C7),
            secondaryColor: Color(0xFFE9EEF2),
            backgroundColor: Color(0x22000000),
            timeOverride: 2,
            programLoader: hFailingProgramLoader,
          ),
        ),
      );
      await tester.pump();

      final customPaint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(AiThinkingLineShader),
          matching: find.byType(CustomPaint),
        ),
      );

      expect(customPaint.painter, isNotNull);
      expect(customPaint.painter, isA<AiThinkingLineFallbackPainter>());
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'reloads programs and stops animation when time override is set',
      (tester) async {
        var loadCount = 0;

        Future<ui.FragmentProgram> firstLoader() {
          loadCount += 1;
          return Future<ui.FragmentProgram>.error(StateError('first'));
        }

        Future<ui.FragmentProgram> secondLoader() {
          loadCount += 1;
          return Future<ui.FragmentProgram>.error(StateError('second'));
        }

        await tester.pumpWidget(
          TestSurface(
            child: AiThinkingLineShader(
              width: 320,
              height: 72,
              primaryColor: const Color(0xFF63D7C7),
              secondaryColor: const Color(0xFFE9EEF2),
              backgroundColor: const Color(0x00000000),
              programLoader: firstLoader,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));

        await tester.pumpWidget(
          TestSurface(
            child: AiThinkingLineShader(
              width: 320,
              height: 72,
              primaryColor: const Color(0xFF63D7C7),
              secondaryColor: const Color(0xFFE9EEF2),
              backgroundColor: const Color(0x00000000),
              timeOverride: 2,
              programLoader: secondLoader,
            ),
          ),
        );
        await tester.pump();

        expect(loadCount, 2);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'does not reload the program when programLoader is unchanged',
      (tester) async {
        var loadCount = 0;

        Future<ui.FragmentProgram> loader() {
          loadCount += 1;
          return Future<ui.FragmentProgram>.error(StateError('loader'));
        }

        Widget build({required double width}) => TestSurface(
          child: AiThinkingLineShader(
            width: width,
            height: 72,
            primaryColor: const Color(0xFF63D7C7),
            secondaryColor: const Color(0xFFE9EEF2),
            backgroundColor: const Color(0x00000000),
            programLoader: loader,
          ),
        );

        await tester.pumpWidget(build(width: 320));
        await tester.pump(const Duration(milliseconds: 16));

        // Same loader identity → didUpdateWidget must reuse the program.
        await tester.pumpWidget(build(width: 280));
        await tester.pump(const Duration(milliseconds: 16));

        expect(loadCount, 1);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
