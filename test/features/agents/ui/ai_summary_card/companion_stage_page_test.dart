import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/model/companion_customization.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/model/companion_mood.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/companion_customization_controller.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/companion/ui/companion_view.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/ui/widgets/tts_transport.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../tts/test_utils.dart';

/// She ticks for as long as she is mounted: pump frames, never settle.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  /// Lotti's outfits, in order: what the stage's palette steps through.
  final companionOutfits = CompanionLook.of(CompanionSpecies.grandma);

  Future<void> openStage(
    WidgetTester tester, {
    CompanionMood? mood,
    GestureName? holding,
    bool readAloud = true,
    bool engineSupported = true,
    Stream<bool>? readAloudFlag,
    String? dressedFor,
    bool surprise = false,
    String spokenText = 'Two items left.',
    // A phone: the full-screen stage. A wide window opens the dialog.
    Size window = const Size(400, 800),
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => mood == null
                ? openCompanionStage(
                    context,
                    sourceId: 'task-1',
                    spokenText: spokenText,
                    dressedFor: dressedFor,
                  )
                : openCompanionStage(
                    context,
                    sourceId: 'task-1',
                    spokenText: spokenText,
                    mood: mood,
                    holding: holding,
                  ),
            child: const Text('open'),
          ),
        ),
        overrides: [
          configFlagProvider.overrideWith(
            (ref, flagName) => flagName != enableAiSummaryTtsFlag
                ? Stream.value(false)
                : readAloudFlag ?? Stream.value(readAloud),
          ),
          ttsEngineProvider.overrideWithValue(
            FakeTtsEngine(supported: engineSupported),
          ),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) => Completer<MouthTrack>().future,
          ),
          if (surprise) ...[
            companionOutfitSeedProvider.overrideWithValue(7),
            companionCustomizationProvider.overrideWithBuild(
              (ref, notifier) => const CompanionCustomization(),
            ),
          ] else
            ...companionLookOverrides(outfit: companionOutfits.first),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await _pumpFrames(tester);
    // The page route's own entrance.
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('without words stands her head to toe on her stage, the width '
      "of the screen, speaking this summary's utterance", (tester) async {
    await openStage(tester, spokenText: '');

    expect(find.byType(CompanionStagePage), findsOneWidget);
    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.sourceId, 'task-1');
    expect(speaker.framing, CompanionFraming.full);
    expect(speaker.stage, isTrue);
    final page = tester.getRect(find.byType(CompanionStagePage));
    final figure = tester.getRect(find.byType(CompanionView));
    expect(figure.width, page.width);
    expect(figure.top, page.top);
    expect(find.byType(SummaryReadAloudTransport), findsNothing);
  });

  group('on a phone', () {
    final summary = find.byKey(const ValueKey('companionStageSummary'));
    final bust = find.byKey(const ValueKey('companionStageBust'));
    const longText =
        '# Plan\n\nFirst sentence here. Second sentence here.\n\n'
        '- One item.\n- Two items.\n\n'
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do '
        'eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim '
        'ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut '
        'aliquip ex ea commodo consequat. Duis aute irure dolor in '
        'reprehenderit in voluptate velit esse cillum dolore eu fugiat '
        'nulla pariatur.\n\nExcepteur sint occaecat cupidatat non proident. '
        'Sunt in culpa qui officia deserunt mollit anim id est laborum. '
        'Curabitur pretium tincidunt lacus. Nulla gravida orci a odio. '
        'Nullam varius, turpis et commodo pharetra, est eros bibendum elit. '
        'Nec luctus magna felis sollicitudin mauris. Integer in mauris eu '
        'nibh euismod gravida. Duis ac tellus et risus vulputate vehicula.';

    testWidgets('puts her bust over the words to read along, the whole '
        'passage without its Markdown, and the controls at the bottom', (
      tester,
    ) async {
      await openStage(tester, spokenText: longText);

      expect(find.byType(Dialog), findsNothing);
      final speaker = tester.widget<CompanionSpeaker>(
        find.byType(CompanionSpeaker),
      );
      expect(speaker.sourceId, 'task-1');
      expect(speaker.framing, CompanionFraming.bust);
      expect(tester.getSize(bust), const Size.square(ControlSizes.avatarHero));
      expect(
        find.descendant(
          of: summary,
          matching: find.textContaining(
            'First sentence here.',
            findRichText: true,
          ),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('# Plan', findRichText: true), findsNothing);
      expect(
        tester.getRect(find.byType(SummaryReadAloudTransport)).top,
        greaterThanOrEqualTo(tester.getRect(summary).bottom),
      );
      expect(
        tester.getRect(summary).top,
        greaterThanOrEqualTo(tester.getRect(bust).bottom),
      );
    });

    testWidgets('folds her bust small once the reader scrolls, and back '
        'at the top', (tester) async {
      await openStage(tester, spokenText: longText);

      await tester.drag(summary, const Offset(0, -200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.getSize(bust),
        const Size.square(ControlSizes.avatarCompact),
      );

      await tester.drag(summary, const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getSize(bust), const Size.square(ControlSizes.avatarHero));
    });
  });

  testWidgets('stands calm and at ready unless the host poses her', (
    tester,
  ) async {
    await openStage(tester);

    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.mood, CompanionMood.calm);
    expect(speaker.holding, isNull);
  });

  testWidgets("keeps the host's pose, so she stands up as she was tapped", (
    tester,
  ) async {
    await openStage(
      tester,
      mood: CompanionMood.busy,
      holding: GestureName.think,
    );

    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.mood, CompanionMood.busy);
    expect(speaker.holding, GestureName.think);
  });

  testWidgets('offers the read-aloud control for the words the card showed', (
    tester,
  ) async {
    await openStage(tester);

    final readAloud = tester.widget<SummaryReadAloudTransport>(
      find.byType(SummaryReadAloudTransport),
    );
    expect(readAloud.sourceId, 'task-1');
    expect(readAloud.text, 'Two items left.');
    expect(readAloud.layout, TtsTransportLayout.dock);
    // At the bottom, below the close control.
    expect(
      tester.getCenter(find.byType(SummaryReadAloudTransport)).dy,
      greaterThan(tester.getCenter(find.byTooltip('Close')).dy),
    );
  });

  for (final (readAloud, engineSupported, why) in [
    (false, true, 'read-aloud is off'),
    (true, false, 'the device has no voice'),
  ]) {
    testWidgets('offers no read-aloud control while $why', (tester) async {
      await openStage(
        tester,
        readAloud: readAloud,
        engineSupported: engineSupported,
      );

      expect(find.byType(CompanionStagePage), findsOneWidget);
      expect(find.byType(SummaryReadAloudTransport), findsNothing);
    });
  }

  testWidgets('takes the control away when read-aloud is turned off while '
      'she is open, as a synced change does', (tester) async {
    final flag = StreamController<bool>();
    addTearDown(flag.close);
    flag.add(true);
    await openStage(tester, readAloudFlag: flag.stream);
    expect(find.byType(SummaryReadAloudTransport), findsOneWidget);

    flag.add(false);
    await _pumpFrames(tester);

    expect(find.byType(CompanionStagePage), findsOneWidget);
    expect(find.byType(SummaryReadAloudTransport), findsNothing);
  });

  testWidgets('names itself to a screen reader as it opens', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStage(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Companion, full screen')),
      matchesSemantics(
        label: 'Companion, full screen',
        scopesRoute: true,
        namesRoute: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('keeps the system bars light over her dark stage', (
    tester,
  ) async {
    await openStage(tester);

    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find
          .descendant(
            of: find.byType(CompanionStagePage),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .first,
    );
    expect(region.value, SystemUiOverlayStyle.light);
  });

  testWidgets('the outfit control changes her into her next outfit, and '
      'back round to the first', (tester) async {
    await openStage(tester);
    String worn() =>
        tester.widget<CompanionView>(find.byType(CompanionView)).look.id;
    expect(worn(), companionOutfits.first.id);

    final outfit = find.byKey(const ValueKey('companionStageOutfit'));
    expect(find.bySemanticsLabel('Change outfit'), findsOneWidget);
    await tester.tap(outfit);
    await tester.pump();
    expect(worn(), companionOutfits[1].id);

    for (var i = 1; i < companionOutfits.length; i++) {
      await tester.tap(outfit);
      await tester.pump();
    }
    expect(worn(), companionOutfits.first.id);
  });

  group('her outfit', () {
    CompanionSpeaker speaker(WidgetTester tester) =>
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker));

    testWidgets('is drawn for the summary she speaks, as on its card', (
      tester,
    ) async {
      await openStage(tester);
      expect(
        tester
            .widget<CompanionStagePage>(find.byType(CompanionStagePage))
            .dressedFor,
        'task-1',
      );
      expect(speaker(tester).dressedFor, 'task-1');
    });

    testWidgets('is drawn for the subject a host names instead', (
      tester,
    ) async {
      await openStage(tester, dressedFor: 'front-chat');
      expect(speaker(tester).sourceId, 'task-1');
      expect(speaker(tester).dressedFor, 'front-chat');
    });

    testWidgets('on "Surprise me" the control steps on from the outfit she '
        'is shown in', (tester) async {
      await openStage(tester, surprise: true);
      final roll = CompanionLookRoll(
        customization: const CompanionCustomization(),
        picked: null,
        seed: 7,
      );
      final shown = roll.outfitFor('task-1');
      String worn() =>
          tester.widget<CompanionView>(find.byType(CompanionView)).look.id;
      expect(worn(), shown.id);

      await tester.tap(find.byKey(const ValueKey('companionStageOutfit')));
      await tester.pump();
      final at = companionOutfits.indexOf(shown);
      expect(
        worn(),
        companionOutfits[(at + 1) % companionOutfits.length].id,
      );
    });
  });

  group('on a wide window', () {
    const desktop = Size(1600, 1000);
    final summary = find.byKey(const ValueKey('companionStageSummary'));

    testWidgets('opens as a dialog no larger than its cap, her figure large '
        'and undistorted beside the words she speaks', (tester) async {
      await openStage(tester, window: desktop);

      expect(find.byType(Dialog), findsOneWidget);
      final page = tester.getRect(find.byType(CompanionStagePage));
      expect(page.width, ControlSizes.companionStageDialogWidth);
      expect(page.height, ControlSizes.companionStageDialogHeight);
      expect(page.center, const Offset(800, 500));

      // She takes the leading half, far taller than on the card, so her
      // mouth shapes read; the painter scales her uniformly into it.
      final figure = tester.getRect(find.byType(CompanionView));
      expect(figure.width, page.width / 2);
      expect(figure.top, page.top);
      expect(figure.height, greaterThan(3 * ControlSizes.companionCard));
      // The summary takes the trailing half, beside her and not over her.
      expect(tester.getRect(summary).left, figure.right);
      expect(
        find.descendant(
          of: summary,
          matching: find.textContaining('Two items left.', findRichText: true),
        ),
        findsOneWidget,
      );
      // Still speaking this summary's utterance.
      expect(
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker)).sourceId,
        'task-1',
      );
      // One stage under both halves, its light on her: she paints no
      // ground of her own, so no seam runs between her and the words.
      final stage = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is CompanionStageGround,
        ),
      );
      final ground = stage.painter! as CompanionStageGround;
      expect(ground.figureWidth, page.width / 2);
      expect(ground.vignette, isTrue);
      expect(tester.getRect(find.byWidget(stage)), page);
      expect(
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker)).ground,
        isFalse,
      );
    });

    testWidgets('shrinks to a window smaller than its cap', (tester) async {
      await openStage(tester, window: const Size(700, 500));

      final page = tester.getRect(find.byType(CompanionStagePage));
      expect(page.width, lessThan(700));
      expect(page.height, lessThan(500));
      expect(
        const Rect.fromLTWH(0, 0, 700, 500).contains(page.topLeft),
        isTrue,
      );
      expect(
        tester.getRect(summary).left,
        greaterThanOrEqualTo(page.center.dx),
      );
    });

    testWidgets('shows no summary pane when there are no words', (
      tester,
    ) async {
      await openStage(tester, window: desktop, spokenText: '');

      expect(find.byType(Dialog), findsOneWidget);
      expect(summary, findsNothing);
      final page = tester.getRect(find.byType(CompanionStagePage));
      expect(tester.getRect(find.byType(CompanionView)).width, page.width);
      // Alone, she stands on her own stage.
      expect(
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker)).ground,
        isTrue,
      );
    });

    Future<void> expectClosed(WidgetTester tester) async {
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));
      // Gone with her ticker: nothing of her is left mounted to animate.
      expect(find.byType(CompanionStagePage), findsNothing);
      expect(find.byType(CompanionView), findsNothing);
      expect(find.text('open'), findsOneWidget);
    }

    testWidgets('Escape closes it', (tester) async {
      await openStage(tester, window: desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await expectClosed(tester);
    });

    testWidgets('a click outside it closes it', (tester) async {
      await openStage(tester, window: desktop);
      await tester.tapAt(const Offset(20, 20));
      await expectClosed(tester);
    });

    testWidgets('the close control closes it', (tester) async {
      await openStage(tester, window: desktop);
      await tester.tap(find.byTooltip('Close'));
      await expectClosed(tester);
    });

    testWidgets('opens again after closing, her figure mounted afresh', (
      tester,
    ) async {
      await openStage(tester, window: desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await expectClosed(tester);

      await tester.tap(find.text('open'));
      await _pumpFrames(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CompanionView), findsOneWidget);
    });
  });

  testWidgets('the close control takes her back to the card', (tester) async {
    await openStage(tester);

    await tester.tap(find.byTooltip('Close'));
    await _pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CompanionStagePage), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
