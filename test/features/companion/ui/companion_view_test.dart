import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/companion/animation/text_lip_sync.dart';
import 'package:lotti/features/companion/animation/tone_track.dart';
import 'package:lotti/features/companion/model/companion_flourish.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/model/companion_mood.dart';
import 'package:lotti/features/companion/model/companion_pose.dart';
import 'package:lotti/features/companion/model/companion_reaction.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/rig/supersampled_painter.dart';
import 'package:lotti/features/companion/ui/companion_view.dart';

import '../../../widget_test_utils.dart';

Widget _host(Widget view) => makeTestableWidgetNoScroll(
  Center(child: SizedBox(width: 200, height: 300, child: view)),
);

/// The layer she is painted on, the stage aside.
SupersampledPainter _outer(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(CompanionView),
                matching: find.byWidgetPredicate(
                  (w) => w is CustomPaint && w.painter is SupersampledPainter,
                ),
              ),
            )
            .painter!
        as SupersampledPainter;

/// The stage's layer around hers, if any.
Finder _stage() => find.descendant(
  of: find.byType(CompanionView),
  matching: find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is CompanionStageGround,
  ),
);

CompanionPainter _painter(WidgetTester tester) =>
    _outer(tester).inner as CompanionPainter;

CompanionPose _pose(WidgetTester tester) => _painter(tester).pose;

/// Pumps [seconds] of frames at 60 fps, collecting the pose of each.
Future<List<CompanionPose>> _frames(WidgetTester tester, double seconds) async {
  final out = <CompanionPose>[];
  for (var i = 0; i < (seconds * 60).round(); i++) {
    await tester.pump(const Duration(microseconds: 16667));
    out.add(_pose(tester));
  }
  return out;
}

Duration _ms(int ms) => Duration(milliseconds: ms);

void main() {
  testWidgets('she is alive: the pose changes frame to frame', (tester) async {
    await tester.pumpWidget(_host(const CompanionView()));
    final poses = await _frames(tester, 3);
    expect(poses.map((p) => p.breath).toSet().length, greaterThan(100));
    expect(poses.any((p) => p.blink > 0.95), isTrue);
    expect(poses.every((p) => p.mouth.open == 0), isTrue);
  });

  testWidgets('with reduced motion she holds still, and moves again once '
      'it is lifted', (tester) async {
    Widget host({required bool still}) => _host(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: const CompanionView(),
        ),
      ),
    );
    await tester.pumpWidget(host(still: true));
    final held = await _frames(tester, 1);
    expect(held.map((p) => p.breath).toSet(), hasLength(1));
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(host(still: false));
    final moving = await _frames(tester, 1);
    expect(moving.map((p) => p.breath).toSet().length, greaterThan(30));
  });

  testWidgets('paints in the look and framing it is given', (tester) async {
    await tester.pumpWidget(
      _host(
        const CompanionView(
          look: CompanionLook.grandmaRock,
          framing: CompanionFraming.bust,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(_painter(tester).look, CompanionLook.grandmaRock);
    expect(_painter(tester).framing, CompanionFraming.bust);
  });

  group('smoothing', () {
    testWidgets(
      'none by default where the renderer anti-aliases',
      (tester) async {
        await tester.pumpWidget(_host(const CompanionView()));
        expect(_outer(tester).factor, 1);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.windows,
      }),
    );

    testWidgets(
      '4 samples per pixel by default on Linux',
      (tester) async {
        await tester.pumpWidget(_host(const CompanionView()));
        expect(_outer(tester).factor, 4);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );

    testWidgets(
      'an explicit factor wins over the platform default',
      (tester) async {
        await tester.pumpWidget(_host(const CompanionView(supersample: 2)));
        expect(_outer(tester).factor, 2);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );
  });

  group('the stage', () {
    testWidgets('is painted around her layer, not in the supersampled pass', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const CompanionView(stage: true, framing: CompanionFraming.bust),
        ),
      );
      final stage = tester.widget<CustomPaint>(_stage());
      expect(
        (stage.painter! as CompanionStageGround).framing,
        CompanionFraming.bust,
      );
      expect(stage.foregroundPainter, isA<CompanionStageVignette>());
      // Her own layer sits inside the stage's, and only casts the shadow.
      expect(
        find.descendant(
          of: _stage(),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is SupersampledPainter,
          ),
        ),
        findsOneWidget,
      );
      expect(_painter(tester).stage, isTrue);
    });

    testWidgets('is left to a host that paints it under more than her, her '
        'floor shadow kept', (tester) async {
      await tester.pumpWidget(
        _host(const CompanionView(stage: true, ground: false)),
      );
      expect(_stage(), findsNothing);
      expect(_painter(tester).stage, isTrue);
    });

    testWidgets('is left out without one', (tester) async {
      await tester.pumpWidget(_host(const CompanionView()));
      expect(_stage(), findsNothing);
      expect(_painter(tester).stage, isFalse);
    });
  });

  testWidgets('talks while the playhead is inside the track', (tester) async {
    final track = TextLipSync('Four things today, the big one at ten.');
    Duration? position;
    await tester.pumpWidget(
      _host(
        CompanionView(
          track: track,
          playhead: () => position,
          autoGestures: false,
        ),
      ),
    );
    await _frames(tester, 0.2);
    expect(_pose(tester).mouth.open, 0);

    final talking = <double>[];
    for (var i = 0; i < 60; i++) {
      position = Duration(milliseconds: i * 16);
      await tester.pump(const Duration(milliseconds: 16));
      talking.add(_pose(tester).mouth.open);
    }
    expect(talking.reduce((a, b) => a > b ? a : b), greaterThan(5));

    position = null;
    await tester.pump(const Duration(milliseconds: 16));
    expect(_pose(tester).mouth.open, 0);
  });

  group('her face follows the words', () {
    const line =
        'Four things today. You finished the migration, well done! '
        'The review is overdue.';
    final mouth = TextLipSync(line);
    final tone = ToneTrack.read(line, mouth);
    final praise = mouth.timeOf(line.indexOf(' You')) + _ms(50);
    final concern = mouth.timeOf(line.indexOf(' The review')) + _ms(50);

    Future<CompanionController> speak(
      WidgetTester tester,
      Duration? Function() playhead, {
      CompanionSass sass = CompanionSass.warm,
    }) async {
      final controller = CompanionController();
      await tester.pumpWidget(
        _host(
          CompanionView(
            track: mouth,
            tone: tone,
            sass: sass,
            playhead: playhead,
            controller: controller,
            autoGestures: false,
          ),
        ),
      );
      return controller;
    }

    testWidgets('praise cues its reaction once, and its face holds', (
      tester,
    ) async {
      final warmTop = companionReaction(3);
      expect(tone.approvalAt(praise), 3);
      final controller = await speak(tester, () => praise);
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.gesture, warmTop.gesture);

      final poses = await _frames(tester, 3);
      // The gesture let go after its hold and was not cued again: the tone
      // did not change.
      expect(controller.gesture, isNull);
      // Her face is the reaction's: bright smiles, her calm talking smile
      // is 0.3.
      expect(poses.last.smile, greaterThan(0.3 + warmTop.mood.smile - 0.05));
    });

    testWidgets('a turn to what needs work changes her face and cues again', (
      tester,
    ) async {
      var at = praise;
      final controller = await speak(tester, () => at);
      final pleased = (await _frames(tester, 2)).last;

      at = concern;
      await tester.pump(const Duration(milliseconds: 16));
      final reaction = companionReaction(tone.approvalAt(concern)!);
      expect(controller.gesture, reaction.gesture);
      final concerned = (await _frames(tester, 2)).last;
      expect(concerned.smile, lessThan(pleased.smile - 0.3));
      expect(concerned.browTilt, greaterThan(pleased.browTilt));
    });

    testWidgets('the host sass picks the reaction', (tester) async {
      final controller = await speak(
        tester,
        () => concern,
        sass: CompanionSass.cheeky,
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        controller.gesture,
        companionReaction(
          tone.approvalAt(concern)!,
          sass: CompanionSass.cheeky,
        ).gesture,
      );
    });

    testWidgets('a neutral sentence leaves her in the host mood', (
      tester,
    ) async {
      final controller = await speak(tester, () => _ms(100));
      final poses = await _frames(tester, 2);
      expect(controller.gesture, isNull);
      expect(poses.last.smile, closeTo(0.3 + CompanionMood.calm.smile, 0.05));
    });

    testWidgets('once she is quiet, the host mood is back', (tester) async {
      Duration? at = concern;
      await speak(tester, () => at);
      final concerned = (await _frames(tester, 2)).last;
      at = null;
      final quiet = (await _frames(tester, 3)).last;
      // Idle and calm, her smile is 0.5.
      expect(quiet.smile, closeTo(0.5, 0.05));
      expect(quiet.smile, greaterThan(concerned.smile));
    });
  });

  group('her sass on the beats', () {
    const line =
        'Four things today. The docs are late again. '
        'The parser finally shipped. Did you look at it?';
    final mouth = TextLipSync(line);
    final tone = ToneTrack.read(line, mouth);
    Duration at(String words) => mouth.timeOf(line.indexOf(words)) + _ms(50);
    // Inside the last word, as the voice is about to finish.
    final finishing = tone.end! - _ms(100);

    Future<CompanionController> speak(
      WidgetTester tester,
      Duration? Function() playhead,
      CompanionSass sass,
    ) async {
      final controller = CompanionController();
      await tester.pumpWidget(
        _host(
          CompanionView(
            track: mouth,
            tone: tone,
            sass: sass,
            playhead: playhead,
            controller: controller,
            autoGestures: false,
          ),
        ),
      );
      return controller;
    }

    testWidgets('each beat pulls its face as the voice reaches it', (
      tester,
    ) async {
      var position = at('Four');
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);

      position = at('again');
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, CompanionFlourish.overTheGlasses);

      position = at('finally');
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        controller.flourishing,
        companionBeat(
          SassBeat.atLast,
          tone.approvalAt(position),
          sass: CompanionSass.sassy,
        ),
      );

      position = at(' Did you');
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, CompanionFlourish.narrow);
    });

    testWidgets('a word beat waits for its word, not the sentence start', (
      tester,
    ) async {
      var position = at(' The docs');
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);

      position = at('again');
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, CompanionFlourish.overTheGlasses);
    });

    testWidgets('a beat pulls its face once, not on every frame', (
      tester,
    ) async {
      final controller = await speak(
        tester,
        () => at('again'),
        CompanionSass.sassy,
      );
      await _frames(tester, 2);
      // Faded, and not pulled again while the voice stays in the sentence.
      expect(controller.flourishing, isNull);
    });

    testWidgets('the face shows: the look over the glasses tips her chin', (
      tester,
    ) async {
      var position = at('Four');
      await speak(tester, () => position, CompanionSass.sassy);
      final before = (await _frames(tester, 0.5)).last;
      position = at('again');
      final during = (await _frames(tester, 0.6)).last;
      expect(during.headPitch, greaterThan(before.headPitch + 0.08));
    });

    testWidgets('once the words are over she has the last word', (
      tester,
    ) async {
      Duration? position = finishing;
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await _frames(tester, 2);
      expect(controller.flourishing, isNull);

      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      // Late docs and a shipped parser: both, so the side-eye.
      expect(controller.flourishing, CompanionFlourish.sideEye);
      await _frames(tester, 2);
      expect(controller.flourishing, isNull);
    });

    testWidgets('a pause mid-read is not the end: no last word yet', (
      tester,
    ) async {
      Duration? position = at('again');
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await _frames(tester, 2);
      expect(controller.flourishing, isNull);

      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);
    });

    testWidgets('a stop in the last sentence is not the end either', (
      tester,
    ) async {
      // The voice is in the last sentence, but its words are not over.
      Duration? position = at(' Did you');
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await _frames(tester, 2);
      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);
    });

    testWidgets('a voice that runs past the words is heard out', (
      tester,
    ) async {
      Duration? position = at(' Did you');
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await _frames(tester, 2);
      // Past the end of the clip, the playhead still reporting.
      position = mouth.length + _ms(200);
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, CompanionFlourish.sideEye);
    });

    testWidgets('a tone without a known end is over at the end of the clip', (
      tester,
    ) async {
      Duration? position = _ms(100);
      final controller = CompanionController();
      await tester.pumpWidget(
        _host(
          CompanionView(
            track: mouth,
            tone: ToneTrack([(start: Duration.zero, approval: 2, beat: null)]),
            sass: CompanionSass.sassy,
            playhead: () => position,
            controller: controller,
            autoGestures: false,
          ),
        ),
      );
      await _frames(tester, 0.2);
      // Short of the clip's end: no last word.
      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);

      position = mouth.length - _ms(100);
      await tester.pump(const Duration(milliseconds: 16));
      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      // All good news, sassy: a smirk.
      expect(controller.flourishing, CompanionFlourish.smirk);
    });

    testWidgets('a resume picks up where she was, without a repeat face', (
      tester,
    ) async {
      Duration? position = at('again');
      final controller = await speak(
        tester,
        () => position,
        CompanionSass.sassy,
      );
      await _frames(tester, 2);
      position = null;
      await tester.pump(const Duration(milliseconds: 16));

      position = at('again');
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);

      // The next beat still lands, and the end still gets its last word.
      position = at(' Did you');
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, CompanionFlourish.narrow);
      await _frames(tester, 2);
      position = finishing;
      await tester.pump(const Duration(milliseconds: 16));
      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, CompanionFlourish.sideEye);
    });

    testWidgets('words that read neither way leave her no last word', (
      tester,
    ) async {
      const plain = 'Four things today. Three meetings.';
      final plainMouth = TextLipSync(plain);
      Duration? position = _ms(100);
      final controller = CompanionController();
      await tester.pumpWidget(
        _host(
          CompanionView(
            track: plainMouth,
            tone: ToneTrack.read(plain, plainMouth),
            sass: CompanionSass.sassy,
            playhead: () => position,
            controller: controller,
            autoGestures: false,
          ),
        ),
      );
      await _frames(tester, 0.5);
      position = plainMouth.length - _ms(100);
      await tester.pump(const Duration(milliseconds: 16));
      position = null;
      await tester.pump(const Duration(milliseconds: 16));
      expect(controller.flourishing, isNull);
    });
  });

  testWidgets('the controller pulls a face, and none while detached', (
    tester,
  ) async {
    final controller = CompanionController()
      ..flourish(CompanionFlourish.wink); // Ignored while detached.
    expect(controller.flourishing, isNull);
    await tester.pumpWidget(_host(CompanionView(controller: controller)));
    controller.flourish(CompanionFlourish.wink);
    final poses = await _frames(tester, 0.3);
    expect(controller.flourishing, CompanionFlourish.wink);
    expect(
      poses.map((p) => p.blinkOf(1) - p.blinkOf(-1)).reduce(math.max),
      greaterThan(0.5),
    );
  });

  testWidgets('the controller cues a gesture and lets go when disposed', (
    tester,
  ) async {
    final controller = CompanionController();
    expect(controller.isAttached, isFalse);
    controller.play(GestureName.wave); // Ignored while detached.

    expect(controller.time, 0);
    expect(controller.gesture, isNull);
    await tester.pumpWidget(_host(CompanionView(controller: controller)));
    expect(controller.isAttached, isTrue);
    controller.play(GestureName.wave);
    final poses = await _frames(tester, 1);
    expect(poses.last.right.wrist.dy, lessThan(-130));
    expect(controller.time, closeTo(1, 0.02));

    await tester.pumpWidget(_host(const SizedBox()));
    expect(controller.isAttached, isFalse);
  });

  testWidgets('a held gesture is kept up past its hold, and let go when '
      'cleared', (tester) async {
    final controller = CompanionController();
    await tester.pumpWidget(
      _host(
        CompanionView(controller: controller, holding: GestureName.listen),
      ),
    );

    // Well past listen's hold: kept in its settled phase.
    await _frames(tester, 4);
    expect(controller.gesture, GestureName.listen);

    await tester.pumpWidget(_host(CompanionView(controller: controller)));
    await _frames(tester, 4);
    expect(controller.gesture, isNull);
  });

  testWidgets('a held verdict bounces once and then stands still', (
    tester,
  ) async {
    // The goal card's on-track pose: a bright face and a raised thumb.
    await tester.pumpWidget(
      _host(
        const CompanionView(
          mood: CompanionMood.bright,
          holding: GestureName.thumbs,
          autoGestures: false,
        ),
      ),
    );
    final landing = await _frames(tester, 1);
    expect(landing.map((p) => p.lift).reduce(math.max), greaterThan(1));

    await _frames(tester, 3);
    final settled = await _frames(tester, 2);
    expect(settled.map((p) => p.lift).reduce(math.max), lessThan(0.05));
  });

  testWidgets('a new held gesture starts at once', (tester) async {
    final controller = CompanionController();
    await tester.pumpWidget(
      _host(
        CompanionView(controller: controller, holding: GestureName.listen),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));

    await tester.pumpWidget(
      _host(CompanionView(controller: controller, holding: GestureName.think)),
    );

    expect(controller.gesture, GestureName.think);
  });

  testWidgets('a manual blink shuts her eyes', (tester) async {
    final controller = CompanionController();
    await tester.pumpWidget(_host(CompanionView(controller: controller)));
    await _frames(tester, 0.3);
    controller.blink();
    final poses = await _frames(tester, 0.15);
    expect(poses.any((p) => p.blink > 0.95), isTrue);
  });

  testWidgets('a new controller takes over from the old one', (tester) async {
    final first = CompanionController();
    final second = CompanionController();
    await tester.pumpWidget(_host(CompanionView(controller: first)));
    await tester.pumpWidget(_host(CompanionView(controller: second)));
    expect(first.isAttached, isFalse);
    expect(second.isAttached, isTrue);
  });

  testWidgets('a view that replaces another under the same controller keeps '
      'it: the old one, torn down after, does not let go of it', (
    tester,
  ) async {
    final controller = CompanionController();
    await tester.pumpWidget(_host(CompanionView(controller: controller)));
    // Elsewhere in the tree, so it is a new view and not the old one moved.
    await tester.pumpWidget(
      _host(
        Padding(
          padding: EdgeInsets.zero,
          child: CompanionView(controller: controller),
        ),
      ),
    );
    expect(controller.isAttached, isTrue);
    controller.play(GestureName.wave);
    await _frames(tester, 0.2);
    expect(controller.gesture, GestureName.wave);
  });

  testWidgets('a long stall moves her one short step, not a jump', (
    tester,
  ) async {
    final controller = CompanionController();
    await tester.pumpWidget(_host(CompanionView(controller: controller)));
    await _frames(tester, 0.5);
    controller.play(GestureName.celebrate);
    final before = _pose(tester).right.wrist;
    await tester.pump(const Duration(seconds: 5));
    final after = _pose(tester).right.wrist;
    // Five seconds of springs would land the hand overhead; one capped
    // step (1/20 s) barely starts it.
    expect((after - before).distance, lessThan(40));
  });
}
