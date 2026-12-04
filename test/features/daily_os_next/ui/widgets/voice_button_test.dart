import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/state/capture_controller.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/voice_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_helper.dart';

void main() {
  Future<void> pumpVoiceButton(
    WidgetTester tester, {
    CapturePhase phase = CapturePhase.idle,
    double size = 132,
    double dbfs = CaptureState.defaultDbfs,
    double dbfsFloor = CaptureState.defaultDbfs,
    Color? listeningCoreColor,
    VoidCallback? onTap,
  }) async {
    await tester.pumpWidget(
      WidgetTestBench(
        child: Center(
          child: VoiceButton(
            phase: phase,
            dbfs: dbfs,
            dbfsFloor: dbfsFloor,
            size: size,
            semanticLabel: 'Record voice',
            listeningCoreColor: listeningCoreColor,
            onTap: onTap ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('idle state renders the mic button inside its resting frame', (
    tester,
  ) async {
    await pumpVoiceButton(tester);

    expect(find.byKey(VoiceButton.listeningFrameKey), findsNothing);
    expect(find.byKey(VoiceButton.restingFrameKey), findsOneWidget);
    expect(find.byIcon(LottiIcons.mic), findsOneWidget);
    expect(
      tester.getSize(find.byKey(VoiceButton.restingFrameKey)),
      Size.square(VoiceButton.restingFrameSizeFor(132)),
    );
    expect(
      tester.getSize(find.byKey(VoiceButton.fieldKey)),
      Size.square(VoiceButton.fieldSizeFor(132)),
    );
    expect(
      tester.getSize(find.byKey(VoiceButton.coreButtonKey)),
      const Size.square(132),
    );
  });

  testWidgets('listening state frames the button and drops the resting frame', (
    tester,
  ) async {
    const buttonSize = 88.0;

    await pumpVoiceButton(
      tester,
      phase: CapturePhase.listening,
      size: buttonSize,
      dbfs: -18,
      dbfsFloor: -72,
    );

    // −18 dBFS over the −72 floor → norm 0.75: the ring sits at the same
    // share of its full size as the core does of its fullest swell.
    expect(
      tester.getSize(find.byKey(VoiceButton.listeningFrameKey)).width,
      closeTo(
        VoiceButton.listeningFrameSizeFor(buttonSize) *
            (VoiceButton.listeningCoreScale +
                VoiceButton.listeningSwellSpan * 0.75) /
            (VoiceButton.listeningCoreScale + VoiceButton.listeningSwellSpan),
        0.01,
      ),
    );
    expect(find.byKey(VoiceButton.restingFrameKey), findsNothing);
    expect(
      tester.getSize(find.byKey(VoiceButton.fieldKey)),
      Size.square(VoiceButton.fieldSizeFor(buttonSize)),
    );
    expect(
      VoiceButton.fieldSizeFor(buttonSize),
      greaterThan(VoiceButton.listeningFrameSizeFor(buttonSize)),
      reason: 'the layout field leaves clearance around the frame',
    );
    // While listening the core rests back inside the frame and swells with
    // the voice: −18 dBFS over the −72 floor → norm 0.75.
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.getSize(find.byKey(VoiceButton.coreButtonKey)).width,
      closeTo(
        buttonSize *
            (VoiceButton.listeningCoreScale +
                VoiceButton.listeningSwellSpan * 0.75),
        0.01,
      ),
    );
  });

  testWidgets('listening state accepts a host-provided center surface', (
    tester,
  ) async {
    const surface = Color(0xFFF1F4F3);
    await pumpVoiceButton(
      tester,
      phase: CapturePhase.listening,
      listeningCoreColor: surface,
    );

    final ink = tester.widget<Ink>(
      find.ancestor(
        of: find.byKey(VoiceButton.coreButtonKey),
        matching: find.byType(Ink),
      ),
    );
    expect((ink.decoration! as BoxDecoration).color, surface);
  });

  testWidgets(
    'listening state shows the stop glyph (tap = stop recording)',
    (tester) async {
      await pumpVoiceButton(tester, phase: CapturePhase.listening);

      expect(find.byIcon(LottiIcons.stop), findsOneWidget);
      expect(find.byIcon(LottiIcons.mic), findsNothing);
    },
  );

  testWidgets(
    'listening inverts the stop mark: teal glyph, no filled disc',
    (tester) async {
      await pumpVoiceButton(tester, phase: CapturePhase.listening);

      final tokens = tester.element(find.byType(VoiceButton)).designTokens;
      final teal = tokens.colors.interactive.enabled;

      // The stop square is drawn in the button's own teal (inverted), not the
      // light on-interactive color it used to punch out of the disc, and
      // larger than the mic glyph since there is no disc to sit inside.
      final stopIcon = tester.widget<Icon>(find.byIcon(LottiIcons.stop));
      expect(stopIcon.color, teal);
      expect(stopIcon.color, isNot(tokens.colors.text.onInteractiveAlert));
      expect(stopIcon.size, 132 * 0.57);

      // The filled disc is gone: the core decoration has no fill and no
      // shadow while listening — just the teal square sits in its frame.
      final decoration =
          tester
                  .widget<Ink>(
                    find.ancestor(
                      of: find.byKey(VoiceButton.coreButtonKey),
                      matching: find.byType(Ink),
                    ),
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.color, isNull);
      expect(decoration.boxShadow, isNull);

      // Idle keeps the solid teal disc, so the inversion is scoped to
      // listening rather than flattening the button everywhere.
      await pumpVoiceButton(tester);
      final idleDecoration =
          tester
                  .widget<Ink>(
                    find.ancestor(
                      of: find.byKey(VoiceButton.coreButtonKey),
                      matching: find.byType(Ink),
                    ),
                  )
                  .decoration!
              as BoxDecoration;
      expect(idleDecoration.color, teal);
    },
  );

  testWidgets(
    'captured state returns to the mic glyph and drops both frames',
    (tester) async {
      await pumpVoiceButton(tester, phase: CapturePhase.captured);

      expect(find.byKey(VoiceButton.listeningFrameKey), findsNothing);
      expect(find.byKey(VoiceButton.restingFrameKey), findsNothing);
      // Tap re-records, so the glyph advertises talking — not "stop".
      expect(find.byIcon(LottiIcons.mic), findsOneWidget);
      expect(find.byIcon(LottiIcons.stop), findsNothing);
      expect(
        tester.getSize(find.byKey(VoiceButton.fieldKey)),
        Size.square(VoiceButton.fieldSizeFor(132)),
      );
    },
  );

  testWidgets('transcribing state dims the core button', (tester) async {
    await pumpVoiceButton(tester, phase: CapturePhase.transcribing);

    final opacity = tester.widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.byKey(VoiceButton.coreButtonKey),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(opacity.opacity, lessThan(1));
  });

  testWidgets('tap delegates to the supplied callback', (tester) async {
    var taps = 0;

    await pumpVoiceButton(
      tester,
      onTap: () => taps += 1,
    );
    await tester.tap(find.byType(InkWell));

    expect(taps, 1);
  });

  testWidgets('press feedback scales the core down and back up', (
    tester,
  ) async {
    await pumpVoiceButton(tester);

    double scaleTarget() => tester
        .widget<TweenAnimationBuilder<double>>(
          find.byKey(VoiceButton.pressScaleKey),
        )
        .tween
        .end!;

    expect(scaleTarget(), 1.0);

    final gesture = await tester.press(
      find.byKey(VoiceButton.coreButtonKey),
    );
    await tester.pump();
    expect(scaleTarget(), VoiceButton.pressedScale);

    await gesture.up();
    await tester.pump();
    expect(scaleTarget(), 1.0);
    // Let the release animation (with overshoot) finish cleanly.
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('cancelled press restores the core scale without a tap', (
    tester,
  ) async {
    var taps = 0;
    await pumpVoiceButton(tester, onTap: () => taps += 1);

    double scaleTarget() => tester
        .widget<TweenAnimationBuilder<double>>(
          find.byKey(VoiceButton.pressScaleKey),
        )
        .tween
        .end!;

    final gesture = await tester.press(find.byKey(VoiceButton.coreButtonKey));
    await tester.pump();
    expect(scaleTarget(), VoiceButton.pressedScale);

    await gesture.cancel();
    await tester.pump();

    expect(scaleTarget(), 1);
    expect(taps, 0);
    await tester.pump(const Duration(milliseconds: 300));
  });

  group('listening core scale follows the voice level', () {
    double scaleTarget(WidgetTester tester) => tester
        .widget<TweenAnimationBuilder<double>>(
          find.byKey(VoiceButton.pressScaleKey),
        )
        .tween
        .end!;

    testWidgets('rests at the listening scale at silence', (tester) async {
      await pumpVoiceButton(tester, phase: CapturePhase.listening);

      expect(scaleTarget(tester), VoiceButton.listeningCoreScale);
    });

    testWidgets('swells in proportion to dBFS over the floor', (tester) async {
      // -8 dBFS over the -80 floor → norm 0.9.
      await pumpVoiceButton(tester, phase: CapturePhase.listening, dbfs: -8);

      expect(
        scaleTarget(tester),
        closeTo(
          VoiceButton.listeningCoreScale + VoiceButton.listeningSwellSpan * 0.9,
          1e-9,
        ),
      );
    });

    testWidgets('clamps a level above 0 dBFS to the full swell', (
      tester,
    ) async {
      await pumpVoiceButton(tester, phase: CapturePhase.listening, dbfs: 6);

      expect(
        scaleTarget(tester),
        closeTo(
          VoiceButton.listeningCoreScale + VoiceButton.listeningSwellSpan,
          1e-9,
        ),
      );
    });

    testWidgets('clamps a level below the floor to the resting scale', (
      tester,
    ) async {
      await pumpVoiceButton(
        tester,
        phase: CapturePhase.listening,
        dbfs: -90,
        dbfsFloor: -60,
      );

      expect(scaleTarget(tester), VoiceButton.listeningCoreScale);
    });

    testWidgets('ignores a floor at or above 0 dBFS', (tester) async {
      await pumpVoiceButton(
        tester,
        phase: CapturePhase.listening,
        dbfs: -10,
        dbfsFloor: 0,
      );

      expect(scaleTarget(tester), VoiceButton.listeningCoreScale);
    });

    testWidgets('is full size in every other phase', (tester) async {
      await pumpVoiceButton(tester, phase: CapturePhase.captured, dbfs: -8);

      expect(scaleTarget(tester), 1.0);
    });

    testWidgets('keeps tracking the level when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        WidgetTestBench(
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(800, 600),
              disableAnimations: true,
            ),
            child: Center(
              child: VoiceButton(
                phase: CapturePhase.listening,
                dbfs: -8,
                size: 132,
                semanticLabel: 'Record voice',
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      // Nothing runs perpetually, so this settles instead of timing out.
      await tester.pumpAndSettle();

      expect(find.byKey(VoiceButton.listeningFrameKey), findsOneWidget);
      expect(
        scaleTarget(tester),
        closeTo(
          VoiceButton.listeningCoreScale + VoiceButton.listeningSwellSpan * 0.9,
          1e-9,
        ),
      );
    });
  });

  group('listening ring follows the voice level', () {
    double ringWidth(WidgetTester tester) =>
        tester.getSize(find.byKey(VoiceButton.listeningFrameKey)).width;

    testWidgets('is at its smallest at silence and full size at the top', (
      tester,
    ) async {
      await pumpVoiceButton(tester, phase: CapturePhase.listening);
      final quiet = ringWidth(tester);

      await pumpVoiceButton(tester, phase: CapturePhase.listening, dbfs: 0);
      await tester.pump(const Duration(milliseconds: 300));
      final loud = ringWidth(tester);

      expect(loud, closeTo(VoiceButton.listeningFrameSizeFor(132), 0.01));
      expect(quiet, lessThan(loud));
    });

    testWidgets('eases toward a new level instead of jumping', (
      tester,
    ) async {
      await pumpVoiceButton(tester, phase: CapturePhase.listening);
      final quiet = ringWidth(tester);

      await pumpVoiceButton(tester, phase: CapturePhase.listening, dbfs: 0);
      await tester.pump(const Duration(milliseconds: 40));
      final midway = ringWidth(tester);
      await tester.pump(const Duration(milliseconds: 300));
      final settled = ringWidth(tester);

      expect(midway, greaterThan(quiet));
      expect(midway, lessThan(settled));
    });
  });

  testWidgets('error phase shows the mic glyph in the resting frame', (
    tester,
  ) async {
    await pumpVoiceButton(tester, phase: CapturePhase.error);

    expect(find.byIcon(LottiIcons.mic), findsOneWidget);
    expect(find.byKey(VoiceButton.restingFrameKey), findsOneWidget);
    expect(find.byKey(VoiceButton.listeningFrameKey), findsNothing);
  });

  testWidgets('captured phase is demoted to a teal outline', (tester) async {
    await pumpVoiceButton(tester, phase: CapturePhase.captured);

    final tokens = tester.element(find.byType(VoiceButton)).designTokens;
    final teal = tokens.colors.interactive.enabled;
    final decoration =
        tester
                .widget<Ink>(
                  find.ancestor(
                    of: find.byKey(VoiceButton.coreButtonKey),
                    matching: find.byType(Ink),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(decoration.color, teal.withValues(alpha: 0.08));
    expect(decoration.border, isNotNull);
    expect(tester.widget<Icon>(find.byIcon(LottiIcons.mic)).color, teal);
  });

  testWidgets('without onTap the button is disabled and ignores presses', (
    tester,
  ) async {
    await tester.pumpWidget(
      const WidgetTestBench(
        child: Center(
          child: VoiceButton(
            phase: CapturePhase.idle,
            onTap: null,
            semanticLabel: 'Record voice',
          ),
        ),
      ),
    );

    final inkWell = tester.widget<InkWell>(
      find.byKey(VoiceButton.coreButtonKey),
    );
    expect(inkWell.onTap, isNull);
    expect(inkWell.onTapDown, isNull);
    expect(inkWell.onTapUp, isNull);
    expect(inkWell.onTapCancel, isNull);
  });

  testWidgets('ink ripple is configured above the gradient surface', (
    tester,
  ) async {
    await pumpVoiceButton(tester);

    final inkWell = tester.widget<InkWell>(
      find.byKey(VoiceButton.coreButtonKey),
    );
    // The splash must be explicit and visible — the old design painted the
    // ripple beneath an opaque gradient container, which read as a dead
    // button.
    expect(inkWell.splashColor, isNotNull);
    expect(inkWell.splashColor!.a, greaterThan(0));
    final ink = tester.widget<Ink>(
      find.ancestor(
        of: find.byKey(VoiceButton.coreButtonKey),
        matching: find.byType(Ink),
      ),
    );
    expect(ink.decoration, isA<BoxDecoration>());
  });
}
