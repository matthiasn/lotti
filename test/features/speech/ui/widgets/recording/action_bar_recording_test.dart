import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/chrome/recording_strip_shell.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/state/recording_homes.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_controls.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip_layer.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip_leading.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../widget_test_utils.dart';
import 'strip/strip_test_bench.dart';

const Key _micKey = ValueKey('test-mic');
const Key _trackKey = ValueKey('test-track');

/// A bar's actions as a task bar lays them out: a wide pill, the mic when
/// it is the bar's, and a round button.
Widget actions(BuildContext context, Widget? mic) => Row(
  mainAxisSize: MainAxisSize.min,
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    const SizedBox(key: _trackKey, width: 120, height: 48),
    ?mic,
    const SizedBox(width: 48, height: 48),
  ],
);

/// Actions that never place the mic.
Widget noMic(BuildContext context, Widget? mic) =>
    const SizedBox(key: _trackKey, width: 120, height: 48);

void main() {
  late StripBench bench;

  setUp(() => bench = StripBench(route: stripSubjectRoute));
  tearDown(() => bench.dispose());

  Widget bar({
    String? linkedId,
    Key? key,
    ActionBarActionsBuilder builder = actions,
    Widget? above,
  }) => ActionBarRecording(
    key: key,
    linkedId: linkedId ?? stripSubjectId,
    mic: const SizedBox.square(key: _micKey, dimension: 48),
    actions: builder,
    above: above,
  );

  /// The bar over the strip's layer, as a task page sits over the shell;
  /// [showBar] false takes the page away, [onScreen] false mutes it, as the
  /// shell does with a page behind another tab.
  Widget host({
    String? linkedId,
    bool showBar = true,
    bool onScreen = true,
    ActionBarActionsBuilder builder = actions,
    Widget? above,
  }) => SizedBox(
    width: 390,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showBar)
          TickerMode(
            enabled: onScreen,
            child: bar(linkedId: linkedId, builder: builder, above: above),
          ),
        const RecordingStripLayer(),
      ],
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    String? linkedId,
    MediaQueryData mediaQueryData = phoneMediaQueryData,
    ActionBarActionsBuilder builder = actions,
    Widget? above,
  }) => bench.pump(
    tester,
    host(linkedId: linkedId, builder: builder, above: above),
    mediaQueryData: mediaQueryData,
  );

  Finder band() => find.byKey(ActionBarRecording.bandKey);
  Finder mic() => find.byKey(_micKey);
  Finder stop() => find.byKey(ActionBarRecording.stopKey);
  Finder flight() => find.byKey(ActionBarRecording.flightKey);
  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(RecordingStripLayer)),
  );
  bool home(WidgetTester tester) => container(
    tester,
  ).read(recordingHomesProvider).containsKey(stripSubjectId);

  /// Lets a flight run out: a frame to lay out where it lands, one to
  /// launch, then frames until the disc has landed and cleared.
  Future<void> land(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    for (var i = 0; i < 10 && flight().evaluate().isNotEmpty; i++) {
      await tester.pump(ActionBarRecording.flight ~/ 4);
    }
    await tester.pump();
  }

  group('at rest', () {
    testWidgets('the mic is among the actions, no row shows, and the page '
        "is its subject's home", (tester) async {
      await pump(tester);
      expect(mic(), findsOneWidget);
      expect(band(), findsNothing);
      expect(home(tester), isTrue);
    });
    testWidgets('with no navigation wired up — a story, a test bench — '
        "the bar counts as on screen: its subject's home, the mic in "
        'place', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Material(child: SizedBox(width: 390, child: bar())),
          overrides: [
            audioRecorderControllerProvider.overrideWith(() => bench.recorder),
          ],
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(mic(), findsOneWidget);
      expect(
        ProviderScope.containerOf(
          tester.element(find.byType(ActionBarRecording)),
        ).read(recordingHomesProvider),
        {stripSubjectId: 1},
      );
    });
  });

  group("while this page's take runs", () {
    testWidgets('the mic leaves the actions for the row under them: the '
        'dot, the level, the time as words, pause and a round Stop', (
      tester,
    ) async {
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);

      expect(mic(), findsNothing);
      expect(band(), findsOneWidget);
      expect(find.byType(RecordingStripBars), findsOneWidget);
      expect(find.byKey(ActionBarRecording.pauseKey), findsOneWidget);
      expect(tester.widget(stop()), isA<RecordingStopButton>());
      final time = find.byKey(ActionBarRecording.timeKey);
      expect(tester.widget<Text>(time).data, '00:00');
      // Left to right: the time, pause, then Stop at the row's end.
      expect(
        tester.getRect(time).right,
        lessThan(tester.getRect(find.byKey(ActionBarRecording.pauseKey)).left),
      );
      expect(
        tester.getRect(find.byKey(ActionBarRecording.pauseKey)).right,
        lessThan(tester.getRect(stop()).left),
      );
      expect(
        tester.getRect(band()).top,
        greaterThanOrEqualTo(tester.getRect(find.byKey(_trackKey)).bottom),
      );
    });

    testWidgets('the strip never shows the take, not even for a frame', (
      tester,
    ) async {
      await pump(tester);
      await bench.recorder.record(linkedId: stripSubjectId);
      await tester.pump();
      expect(find.byType(RecordingStrip), findsNothing);
      await land(tester);
      expect(find.byType(RecordingStrip), findsNothing);
    });

    testWidgets('the time follows the take in whole seconds; Stop carries '
        'it for a screen reader, the words only for the eye', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);
      bench.recorder.tick(progress: const Duration(seconds: 7));
      await tester.pump();

      expect(
        tester.widget<Text>(find.byKey(ActionBarRecording.timeKey)).data,
        '00:07',
      );
      final node = tester.getSemantics(stop());
      expect(node.label, 'Stop');
      expect(node.value, '7 seconds');
      expect(find.bySemanticsLabel('00:07'), findsNothing);
      semantics.dispose();
    });

    testWidgets('Stop saves the take; nothing takes the place of the strip '
        'the bar never showed, so the page is not pushed up', (tester) async {
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);
      bench.recorder.stopGate = Completer<void>();
      await tester.tap(stop());
      await tester.pump();

      // Mid-save: no held strip under a bar that drew the take itself.
      final shell = container(tester);
      expect(
        shell.read(recordingStripContentProvider),
        RecordingStripContent.none,
      );
      bench.recorder.stopGate!.complete();
      await tester.pump();
      await tester.pump();

      expect(bench.recorder.stopCalls, 1);
      expect(
        shell.read(recordingStripContentProvider),
        RecordingStripContent.none,
      );
    });

    testWidgets('paused, Stop steps back to the neutral fill', (
      tester,
    ) async {
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);
      await bench.recorder.pause();
      await tester.pump();
      expect(tester.widget<RecordingStopButton>(stop()).paused, isTrue);
    });
  });

  testWidgets("a take for another subject is not this bar's: the mic "
      'stays, no row, and the strip carries it', (tester) async {
    await pump(tester, linkedId: 'another-task');
    await bench.startTake(tester);
    await land(tester);

    expect(mic(), findsOneWidget);
    expect(band(), findsNothing);
    expect(find.byType(RecordingStrip), findsOneWidget);
  });

  testWidgets('a take for the task started on another page is not drawn '
      "until the task's page is on screen", (tester) async {
    bench.route = '/projects/p1';
    await bench.pump(tester, host(onScreen: false));
    await bench.startTake(tester);
    await land(tester);
    expect(band(), findsNothing);
    expect(home(tester), isFalse);
    expect(find.byType(RecordingStrip), findsOneWidget);
  });

  // A linked task in the desktop detail pane, or a task inside the time
  // tunnel, is on screen under a URL that is not its own.
  for (final (window, size, showsTake, inline) in [
    ('a desktop window', const Size(1440, 900), false, true),
    ('a phone', const Size(390, 844), true, false),
  ]) {
    group('one tap on the mic on $window, under a URL that is not the '
        "task's own", () {
      Future<void> tapMic(WidgetTester tester) async {
        bench.route = '/tasks/the-task-below';
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await bench.pump(
          tester,
          RecordingStripShell(
            omitAudio: false,
            showsTake: showsTake,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Consumer(
                builder: (context, ref, _) => ActionBarRecording(
                  linkedId: stripSubjectId,
                  mic: GlassRecordButton(
                    key: _micKey,
                    linkedId: stripSubjectId,
                    onPressed: () => ref
                        .read(recordingSessionProvider)
                        .start(linkedId: stripSubjectId),
                  ),
                  actions: actions,
                ),
              ),
            ),
          ),
          mediaQueryData: MediaQueryData(size: size),
        );
        await tester.tap(mic());
        await land(tester);
      }

      testWidgets('opens the recorder in the bar at once, '
          '${inline ? 'beside' : 'under'} the actions, with its dot, level, '
          'time, pause and Stop, and nothing floats', (
        tester,
      ) async {
        await tapMic(tester);

        expect(bench.recorder.recordCalls, hasLength(1));
        final row = tester.getRect(band());
        final track = tester.getRect(find.byKey(_trackKey));
        if (inline) {
          expect(row.left, greaterThan(track.right));
          expect(row.center.dy, moreOrLessEquals(track.center.dy, epsilon: 1));
        } else {
          expect(row.top, greaterThanOrEqualTo(track.bottom));
        }
        // The mic became Stop: there is nothing left to tap twice.
        expect(mic(), findsNothing);
        // The dot, not a way back to the page the user is on.
        expect(find.byType(RecordingStripLeading), findsOneWidget);
        expect(find.byKey(RecordingStripLeading.backKey), findsNothing);
        expect(find.byType(RecordingStrip), findsNothing);
        expect(find.text('Recording here'), findsNothing);

        bench.recorder.tick(progress: const Duration(seconds: 21), dBFS: -12);
        await tester.pump();
        expect(find.text('00:21'), findsOneWidget);
        final line = tester.widget<RecordingLevelLine>(
          find.descendant(
            of: band(),
            matching: find.byType(RecordingLevelLine),
          ),
        );
        expect(line.state.dBFS, -12);
      });

      testWidgets('asking again for the running take floats nothing over the '
          'page', (tester) async {
        await tapMic(tester);
        container(tester)
            .read(recordingSessionProvider)
            .start(linkedId: stripSubjectId)
            .ignore();
        await tester.pump(RecordingStripLayer.motion);

        expect(bench.recorder.recordCalls, hasLength(1));
        expect(band(), findsOneWidget);
      });

      testWidgets('pauses, resumes and stops from the row, and Stop gives '
          'the mic back', (tester) async {
        await tapMic(tester);
        final pause = find.byKey(ActionBarRecording.pauseKey);

        await tester.tap(pause);
        await tester.pump();
        expect(bench.recorder.pauseCalls, 1);
        await tester.tap(pause);
        await tester.pump();
        expect(bench.recorder.resumeCalls, 1);
        expect(band(), findsOneWidget);

        await tester.tap(stop());
        await land(tester);
        expect(bench.recorder.stopCalls, 1);
        expect(
          container(tester).read(audioRecorderControllerProvider).status,
          AudioRecorderStatus.stopped,
        );
        expect(band(), findsNothing);
        expect(mic(), findsOneWidget);
      });
    });
  }

  testWidgets('a take started under another URL of the task shows the live dot '
      'in its bar, not a way back', (tester) async {
    bench.route = '/tunnel$stripSubjectRoute';
    await pump(tester);
    await bench.startTake(tester);
    await land(tester);
    expect(band(), findsOneWidget);
    expect(find.byKey(RecordingStripLeading.backKey), findsNothing);
  });

  group('the flight', () {
    testWidgets('the mic flies from its place down into Stop, which shows '
        'once it lands', (tester) async {
      await pump(tester);
      final from = tester.getRect(mic());
      await bench.recorder.record(linkedId: stripSubjectId);
      // One frame lays the row out; the next launches from the mic.
      await tester.pump();
      await tester.pump();
      expect(flight(), findsOneWidget);
      // It leaves from the mic's place; the bar has grown upward by the
      // row since, so only across and in size is it where the mic was.
      expect(tester.getRect(flight()).left, from.left);
      expect(tester.getRect(flight()).size, from.size);
      expect(tester.widget<Opacity>(_opacityOver(stop())).opacity, 0);

      await tester.pump(ActionBarRecording.flight ~/ 2);
      final mid = tester.getRect(flight());
      final to = tester.getRect(stop());
      expect(mid.left, greaterThan(from.left));
      expect(mid.left, lessThan(to.left));
      expect(mid.top, greaterThan(tester.getRect(find.byKey(_trackKey)).top));

      await tester.pump(ActionBarRecording.flight);
      await tester.pump();
      expect(flight(), findsNothing);
      expect(tester.widget<Opacity>(_opacityOver(stop())).opacity, 1);
    });

    testWidgets('Stop flies back up into the mic when the take ends, the '
        'row staying until it has', (tester) async {
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);
      final from = tester.getRect(stop());

      await bench.recorder.stop();
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(flight(), findsOneWidget);
      expect(tester.getRect(flight()), from);
      expect(band(), findsOneWidget);
      expect(tester.widget<Opacity>(_opacityOver(mic())).opacity, 0);

      await tester.pump(ActionBarRecording.flight ~/ 3);
      final mid = tester.getRect(flight());
      expect(mid.left, lessThan(from.left));
      await tester.pump(ActionBarRecording.flight);
      await tester.pump();
      expect(flight(), findsNothing);
      expect(band(), findsNothing);
      expect(tester.widget<Opacity>(_opacityOver(mic())).opacity, 1);
    });

    testWidgets('Stop flies home from a take the page opened on, which '
        'never flew down', (tester) async {
      await pump(tester, builder: noMic);
      await bench.startTake(tester);
      await pump(tester);
      expect(band(), findsOneWidget);
      expect(flight(), findsNothing);

      await bench.recorder.stop();
      await tester.pump();
      await tester.pump();
      await tester.pump(ActionBarRecording.flight ~/ 2);
      expect(flight(), findsOneWidget);
      expect(band(), findsOneWidget);

      await land(tester);
      expect(flight(), findsNothing);
      expect(band(), findsNothing);
    });

    testWidgets('holds what sits above the actions while Stop flies home, '
        'and only then', (tester) async {
      final holds = <bool>[];
      await pump(
        tester,
        above: Builder(
          builder: (context) {
            holds.add(AiRunningHold.of(context));
            return const SizedBox(height: 8);
          },
        ),
      );
      await bench.startTake(tester);
      await land(tester);
      expect(holds, isNotEmpty);
      expect(holds, everyElement(isFalse), reason: 'the flight down');

      await bench.recorder.stop();
      await tester.pump();
      expect(holds.last, isTrue);
      await tester.pump();
      await tester.pump(ActionBarRecording.flight ~/ 2);
      expect(flight(), findsOneWidget);
      expect(holds.last, isTrue);

      await land(tester);
      expect(flight(), findsNothing);
      expect(holds.last, isFalse);
    });

    testWidgets('the AI bars a stop sets off grow in only once Stop has '
        'landed', (tester) async {
      const bars = ValueKey('bars');
      final running = ValueNotifier(false);
      addTearDown(running.dispose);
      await pump(
        tester,
        above: ValueListenableBuilder<bool>(
          valueListenable: running,
          builder: (context, isRunning, _) => AiThinkingShaderPresence(
            isRunning: isRunning,
            indicatorKey: bars,
          ),
        ),
      );
      await bench.startTake(tester);
      await land(tester);

      // The stop starts the take's transcription in the same frame.
      await bench.recorder.stop();
      running.value = true;
      await tester.pump();
      await tester.pump();
      await tester.pump(ActionBarRecording.flight ~/ 2);
      expect(flight(), findsOneWidget);
      expect(find.byKey(bars), findsNothing);

      await land(tester);
      expect(flight(), findsNothing);
      await tester.pump(AiRunningDecoderBars.transitionDuration);
      expect(find.byKey(bars), findsOneWidget);
    });

    testWidgets('does not fly under reduced motion', (tester) async {
      await pump(
        tester,
        mediaQueryData: phoneMediaQueryData.copyWith(disableAnimations: true),
      );
      await bench.startTake(tester);
      expect(flight(), findsNothing);
      expect(tester.widget<Opacity>(_opacityOver(stop())).opacity, 1);
    });

    testWidgets('does not fly where the bar has no mic to leave from or land '
        'on', (tester) async {
      await pump(tester, builder: noMic);
      await bench.startTake(tester);
      expect(flight(), findsNothing);
      expect(band(), findsOneWidget);

      await bench.recorder.stop();
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(flight(), findsNothing);
      expect(band(), findsNothing);
    });
  });

  group("the subject's home", () {
    testWidgets('the page kept mounted behind another tab leaves it: the '
        'strip carries the take; back on the page, the row does', (
      tester,
    ) async {
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);

      bench.route = '/calendar';
      await bench.pump(tester, host(onScreen: false));
      await land(tester);
      expect(home(tester), isFalse);
      expect(band(), findsNothing);
      expect(find.byType(RecordingStrip), findsOneWidget);

      bench.route = stripSubjectRoute;
      await bench.pump(tester, host());
      await land(tester);
      expect(home(tester), isTrue);
      expect(band(), findsOneWidget);
    });

    testWidgets('a page closed mid-take hands the take to the strip', (
      tester,
    ) async {
      await pump(tester);
      await bench.startTake(tester);
      await land(tester);

      await bench.pump(tester, host(showBar: false));
      await tester.pump(RecordingStripLayer.motion);
      expect(tester.takeException(), isNull);
      expect(home(tester), isFalse);
      expect(find.byType(RecordingStrip), findsOneWidget);
    });

    testWidgets('one of two bars for the subject leaving keeps the home '
        'with the one that stays', (tester) async {
      Widget twoBars({required bool both}) => SizedBox(
        width: 390,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            bar(key: const ValueKey('a')),
            if (both) bar(key: const ValueKey('b')),
            const RecordingStripLayer(),
          ],
        ),
      );
      await bench.pump(tester, twoBars(both: true));
      await bench.startTake(tester);
      await bench.pump(tester, twoBars(both: false));
      await tester.pump(RecordingStripLayer.motion);
      expect(home(tester), isTrue);
      expect(find.byType(RecordingStrip), findsNothing);
    });
  });
}

/// The [Opacity] right around [finder]'s widget.
Finder _opacityOver(Finder finder) =>
    find.ancestor(of: finder, matching: find.byType(Opacity)).first;
