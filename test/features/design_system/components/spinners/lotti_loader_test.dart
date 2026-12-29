import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/spinners/lotti_loader.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Always picks [kind].
class _Picks implements math.Random {
  new(this.kind);

  final LottiLoaderKind kind;

  @override
  int nextInt(int max) => kind.index;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The dot of the i, or the clock's drop.
bool _oval(Symbol method, List<dynamic> arguments) => method == #drawOval;

void main() {
  setUp(LottiLoader.reset);
  tearDown(LottiLoader.reset);

  const frame = Duration(milliseconds: 20);

  // No MaterialApp: the profile switch's splash has none either.
  Widget host(Widget child, {bool reducedMotion = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: reducedMotion),
    child: Center(child: child),
  );

  Widget loader(LottiLoaderKind picks, {Key? key}) =>
      LottiLoader(key: key, tokens: dsTokensDark, random: _Picks(picks));

  (LottiLoaderKind, double) shown(WidgetTester tester) {
    final painter = tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(LottiLoader),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter;
    return switch (painter) {
      LottiIconPainter(:final seconds) => (LottiLoaderKind.icon, seconds.value),
      LottiMeltingClockPainter(:final seconds) => (
        LottiLoaderKind.clock,
        seconds.value,
      ),
      _ => throw StateError('unexpected painter $painter'),
    };
  }

  group('LottiLoader', () {
    for (final kind in LottiLoaderKind.values) {
      testWidgets('shows the ${kind.name} when that is picked, and loops it '
          'without errors', (tester) async {
        await tester.pumpWidget(host(loader(kind)));
        expect(shown(tester), (kind, 0));

        await tester.pump(frame);
        expect(shown(tester).$2, closeTo(0.02, 1e-9));

        // One whole loop later it is back at the same moment.
        final frames = (kind.period * 50).round();
        for (var i = 0; i < frames; i++) {
          await tester.pump(frame);
          expect(shown(tester).$2, inInclusiveRange(0, kind.period));
        }
        expect(shown(tester).$2, closeTo(0.02, 1e-6));
      });
    }

    testWidgets('picks between both drawings by itself', (tester) async {
      final seen = <LottiLoaderKind>{};
      for (var seed = 0; seed < 20; seed++) {
        await tester.pumpWidget(const SizedBox());
        LottiLoader.reset();
        await tester.pumpWidget(
          host(
            LottiLoader(
              key: ValueKey(seed),
              tokens: dsTokensDark,
              random: math.Random(seed),
            ),
          ),
        );
        seen.add(shown(tester).$1);
      }
      expect(seen, LottiLoaderKind.values.toSet());
    });

    testWidgets('a second loader in the same wait carries on where the first '
        'was', (tester) async {
      await tester.pumpWidget(
        host(loader(LottiLoaderKind.clock, key: const ValueKey('first'))),
      );
      for (var i = 0; i < 30; i++) {
        await tester.pump(frame);
      }
      final before = shown(tester);
      expect(before.$2, closeTo(0.6, 1e-6));

      await tester.pumpWidget(
        host(loader(LottiLoaderKind.icon, key: const ValueKey('second'))),
      );
      expect(shown(tester), before);
    });

    testWidgets('a later wait picks again and starts from the beginning', (
      tester,
    ) async {
      await tester.pumpWidget(host(loader(LottiLoaderKind.clock)));
      await tester.pump(frame);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(LottiLoader.handover);

      await tester.pumpWidget(host(loader(LottiLoaderKind.icon)));
      expect(shown(tester), (LottiLoaderKind.icon, 0));
    });

    testWidgets('a stalled frame holds the drawing instead of making it jump', (
      tester,
    ) async {
      await tester.pumpWidget(host(loader(LottiLoaderKind.icon)));
      await tester.pump(frame);
      await tester.pump(const Duration(seconds: 2));
      expect(shown(tester).$2, closeTo(0.07, 1e-9));
    });

    testWidgets('holds a still frame under reduced motion and moves again '
        'without it', (tester) async {
      await tester.pumpWidget(
        host(loader(LottiLoaderKind.icon), reducedMotion: true),
      );
      await tester.pump(frame);
      final still = LottiLoaderKind.icon.still;
      expect(shown(tester), (LottiLoaderKind.icon, still));
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.pumpWidget(host(loader(LottiLoaderKind.icon)));
      await tester.pump(frame);
      await tester.pump(frame);
      expect(shown(tester).$2, greaterThan(still));

      await tester.pumpWidget(
        host(loader(LottiLoaderKind.icon), reducedMotion: true),
      );
      expect(shown(tester).$2, still);
    });

    testWidgets('a long wait under reduced motion keeps its drawing in the '
        'second loader', (tester) async {
      await tester.pumpWidget(
        host(
          loader(LottiLoaderKind.clock, key: const ValueKey('first')),
          reducedMotion: true,
        ),
      );
      await tester.pump(LottiLoader.handover * 3);

      await tester.pumpWidget(
        host(
          loader(LottiLoaderKind.icon, key: const ValueKey('second')),
          reducedMotion: true,
        ),
      );
      expect(shown(tester), (
        LottiLoaderKind.clock,
        LottiLoaderKind.clock.still,
      ));
    });

    testWidgets('stops asking for frames once it is gone', (tester) async {
      await tester.pumpWidget(host(loader(LottiLoaderKind.clock)));
      await tester.pump(frame);
      expect(tester.binding.transientCallbackCount, 1);

      await tester.pumpWidget(const SizedBox());
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });

  // What is on the canvas at a moment of the loop, in the drawing's own units.
  Future<RenderObject> paintedAt(
    WidgetTester tester,
    CustomPainter Function(ValueNotifier<double>) painter,
    double seconds,
  ) async {
    final moment = ValueNotifier(seconds);
    addTearDown(moment.dispose);
    await tester.pumpWidget(
      Center(
        child: CustomPaint(
          size: const Size.square(LottiLoader.size),
          painter: painter(moment),
        ),
      ),
    );
    return tester.renderObject(find.byType(CustomPaint));
  }

  group('LottiIconPainter', () {
    LottiIconPainter icon(ValueNotifier<double> at) =>
        LottiIconPainter(at, dsTokensLight.colors);
    final colors = dsTokensLight.colors;

    testWidgets('writes the name on the bar, dot of the i included', (
      tester,
    ) async {
      final complete = await paintedAt(tester, icon, 2.4);
      expect(
        complete,
        paints
          ..path(includes: const [Offset(500, 450)])
          // The L, from the top of its stem to the end of its foot.
          ..path(color: colors.text.onInteractiveAlert, strokeWidth: 48)
          ..something(_oval)
          ..rrect(color: colors.decorative.level02)
          ..path(color: colors.interactive.enabled),
      );
    });

    testWidgets('has an empty bar before the first letter', (tester) async {
      final early = await paintedAt(tester, icon, 0.4);
      expect(early, isNot(paints..path(strokeWidth: 48)));
      expect(early, isNot(paints..something(_oval)));
      // The outline is there from the first frame on.
      expect(early, paints..rrect(color: colors.decorative.level02));
    });

    testWidgets('the bright stretch wraps past the start of the outline', (
      tester,
    ) async {
      final accent = colors.interactive.enabled;
      final late = await paintedAt(tester, icon, 3.5);
      expect(
        late,
        paints
          ..rrect()
          ..path(color: accent)
          ..path(color: accent),
      );
      final middle = await paintedAt(tester, icon, 1.8);
      expect(
        middle,
        isNot(
          paints
            ..rrect()
            ..path(color: accent)
            ..path(color: accent),
        ),
      );
    });
  });

  group('LottiMeltingClockPainter', () {
    LottiMeltingClockPainter dial(ValueNotifier<double> at) =>
        LottiMeltingClockPainter(at, dsTokensDark.colors);

    // Well below the round dial, whose radius is 78.
    const running = Offset(22, 102);

    testWidgets('starts as a round dial and then runs down', (tester) async {
      expect(
        await paintedAt(tester, dial, 0),
        paints..path(
          includes: const [Offset(0, 75), Offset(0, -75)],
          excludes: const [running],
        ),
      );
      expect(
        await paintedAt(tester, dial, 2.49),
        paints..path(includes: const [running]),
      );
    });

    testWidgets('lets one drop go as the dial springs back', (tester) async {
      expect(await paintedAt(tester, dial, 1), isNot(paints..something(_oval)));
      expect(await paintedAt(tester, dial, 2.7), paints..something(_oval));
      expect(
        await paintedAt(tester, dial, 3.5),
        isNot(paints..something(_oval)),
      );
      expect(
        await paintedAt(tester, dial, 3.9),
        paints..path(excludes: const [running]),
      );
    });
  });

  test('painters repaint for new colours only', () {
    final at = ValueNotifier<double>(0);
    addTearDown(at.dispose);
    final dark = dsTokensDark.colors;
    final light = dsTokensLight.colors;
    final icon = LottiIconPainter(at, dark);
    expect(icon.shouldRepaint(LottiIconPainter(at, dark)), isFalse);
    expect(icon.shouldRepaint(LottiIconPainter(at, light)), isTrue);
    final dial = LottiMeltingClockPainter(at, dark);
    expect(dial.shouldRepaint(LottiMeltingClockPainter(at, dark)), isFalse);
    expect(dial.shouldRepaint(LottiMeltingClockPainter(at, light)), isTrue);
  });
}
