import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/progress_bars/audio_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/icon_tokens_filled.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/model/tts_settings.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/state/tts_settings_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_transport.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

/// Settings at [speed] that record each speed set instead of saving it.
class _Settings extends TtsSettingsController {
  new(this.speed);

  final double speed;
  final List<double> set = <double>[];

  @override
  TtsSettings build() => TtsSettings(speed: speed);

  @override
  Future<void> setSpeed(double speed) async {
    set.add(speed);
    state = state.copyWith(speed: speed);
  }
}

void main() {
  late FixedTtsPlayback playback;
  late _Settings settings;
  late List<String> played;

  Future<void> pump(
    WidgetTester tester,
    TtsPlaybackState state, {
    TtsTransportLayout layout = TtsTransportLayout.edge,
    bool showsSpeed = true,
    double speed = 1,
  }) async {
    played = <String>[];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        TtsTransport(
          sourceId: 'task-1',
          layout: layout,
          showsSpeed: showsSpeed,
          estimate: const Duration(seconds: 130),
          onPlay: (_) => played.add('play'),
        ),
        overrides: [
          ttsPlaybackControllerProvider.overrideWith(
            () => playback = FixedTtsPlayback(state),
          ),
          ttsSettingsControllerProvider.overrideWith(
            () => settings = _Settings(speed),
          ),
        ],
      ),
    );
    await tester.pump();
  }

  const playing = TtsPlaybackState(
    status: TtsPlaybackStatus.playing,
    sourceId: 'task-1',
    position: Duration(seconds: 42),
    duration: Duration(seconds: 130),
  );

  group('idle on the edge', () {
    testWidgets('says how long the reading runs and starts it', (
      tester,
    ) async {
      await pump(tester, const TtsPlaybackState());

      expect(find.text('3 min'), findsOneWidget);
      expect(find.byIcon(LottiIcons.volume), findsOneWidget);
      expect(find.bySemanticsLabel('Back 15 seconds'), findsNothing);
      await tester.tap(find.text('3 min'));
      await tester.pump();
      expect(played, ['play']);
    });

    testWidgets('right after the reading finished, offers it again', (
      tester,
    ) async {
      await pump(
        tester,
        const TtsPlaybackState(
          status: TtsPlaybackStatus.stopped,
          finishedSourceId: 'task-1',
        ),
      );

      expect(find.byIcon(LottiIcons.replay), findsOneWidget);
      expect(find.byIcon(LottiIcons.volume), findsNothing);
      expect(find.bySemanticsLabel('Play again'), findsOneWidget);
    });

    testWidgets('takes the voice over from another source, stopping it '
        'first', (tester) async {
      await pump(
        tester,
        playing.copyWith(sourceId: 'task-2'),
      );

      await tester.tap(find.text('3 min'));
      await tester.pump();
      expect(playback.events, ['tts.stop']);
      expect(played, ['play']);
    });
  });

  group('playing on the edge', () {
    testWidgets('pauses, skips back and forward, and shows the time and '
        'progress', (tester) async {
      await pump(tester, playing);

      expect(find.text('0:42 / 2:10'), findsOneWidget);
      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, closeTo(42 / 130, 1e-9));

      await tester.tap(find.bySemanticsLabel('Pause reading'));
      await tester.tap(find.bySemanticsLabel('Back 15 seconds'));
      await tester.tap(find.bySemanticsLabel('Forward 15 seconds'));
      await tester.pump();
      expect(playback.events, [
        'tts.pause',
        'tts.skip ${-ttsSkipStep}',
        'tts.skip $ttsSkipStep',
      ]);
    });

    testWidgets('marks a length that is still a guess', (tester) async {
      await pump(
        tester,
        playing.copyWith(available: const Duration(seconds: 50)),
      );

      expect(find.text('0:42 / ~2:10'), findsOneWidget);
    });

    testWidgets('a paused reading continues', (tester) async {
      await pump(
        tester,
        playing.copyWith(status: TtsPlaybackStatus.paused),
      );

      await tester.tap(find.bySemanticsLabel('Continue reading'));
      await tester.pump();
      expect(playback.events, ['tts.resume']);
    });

    testWidgets('while the reading is made, it cannot skip, and its main '
        'control cancels', (tester) async {
      await pump(
        tester,
        const TtsPlaybackState(
          status: TtsPlaybackStatus.synthesizing,
          sourceId: 'task-1',
        ),
      );

      await tester.tap(find.bySemanticsLabel('Back 15 seconds'));
      await tester.tap(find.bySemanticsLabel('Preparing audio'));
      await tester.pump();
      expect(playback.events, ['tts.stop']);
      expect(find.text('…'), findsOneWidget);
    });
  });

  testWidgets('on the edge, a time that gains a digit keeps its width', (
    tester,
  ) async {
    TtsPlaybackState at(Duration position) => playing.copyWith(
      position: position,
      duration: const Duration(minutes: 12),
    );
    await pump(tester, at(const Duration(minutes: 9, seconds: 59)));
    final before = tester.getSize(find.byType(TtsTransport));

    playback.next = at(const Duration(minutes: 10));
    await tester.pump();
    expect(find.text('10:00 / 12:00'), findsOneWidget);
    expect(tester.getSize(find.byType(TtsTransport)), before);
  });

  testWidgets('an edge without room for it leaves the speed out', (
    tester,
  ) async {
    await pump(tester, playing);
    final full = tester.getSize(find.byType(TtsTransport));
    expect(find.text('1×'), findsOneWidget);

    await pump(tester, playing, showsSpeed: false);
    expect(find.text('1×'), findsNothing);
    expect(find.text('0:42 / 2:10'), findsOneWidget);
    expect(
      tester.getSize(find.byType(TtsTransport)).width,
      lessThan(full.width),
    );
  });

  testWidgets('the speed steps on through the sequence and wraps round', (
    tester,
  ) async {
    await pump(tester, playing, speed: 1.75);

    expect(find.text('1.75×'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Reading speed 1.75×'));
    await tester.pump();
    expect(find.text('2×'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Reading speed 2×'));
    await tester.pump();
    expect(settings.set, [2, kTtsSpeedSequence.first]);
  });

  group('with a screen reader', () {
    testWidgets('every control on the dock can be pressed', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, playing, layout: TtsTransportLayout.dock);

      for (final label in [
        'Pause reading',
        'Back 15 seconds',
        'Forward 15 seconds',
        'Reading speed 1×',
      ]) {
        tester.semantics.tap(find.semantics.byLabel(label));
      }
      await tester.pump();
      expect(playback.events, [
        'tts.pause',
        'tts.skip ${-ttsSkipStep}',
        'tts.skip $ttsSkipStep',
      ]);
      expect(settings.set, [1.25]);
      handle.dispose();
    });

    testWidgets('the start pill can be pressed', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, const TtsPlaybackState());

      tester.semantics.tap(find.semantics.byLabel('Listen · about 3 min'));
      await tester.pump();
      expect(played, ['play']);
      handle.dispose();
    });

    testWidgets('a skip that cannot move cannot be pressed', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        const TtsPlaybackState(
          status: TtsPlaybackStatus.synthesizing,
          sourceId: 'task-1',
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Back 15 seconds')),
        isSemantics(
          label: 'Back 15 seconds',
          isButton: true,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });
  });

  group('docked on the stage', () {
    testWidgets('scrubs, and says how far it is and how much is left', (
      tester,
    ) async {
      await pump(tester, playing, layout: TtsTransportLayout.dock);

      expect(find.text('0:42'), findsOneWidget);
      expect(find.text('−1:28'), findsOneWidget);
      final bar = tester.widget<AudioProgressBar>(
        find.byType(AudioProgressBar),
      );
      expect(bar.enabled, isTrue);
      expect(bar.total, const Duration(seconds: 130));
      expect(bar.buffered, const Duration(seconds: 130));
      bar.onSeek(const Duration(seconds: 7));
      expect(playback.events, ['tts.seek ${const Duration(seconds: 7)}']);
    });

    testWidgets('playing, shows progress on the bar alone, with solid '
        'marks and the speed between the times', (tester) async {
      await pump(tester, playing, layout: TtsTransportLayout.dock);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(LottiIconsFilled.pause), findsOneWidget);
      final speed = tester.getCenter(find.text('1×'));
      expect(speed.dx, greaterThan(tester.getCenter(find.text('0:42')).dx));
      expect(speed.dx, lessThan(tester.getCenter(find.text('−1:28')).dx));
      expect(speed.dy, tester.getCenter(find.text('0:42')).dy);
    });

    testWidgets('while the reading is made, the ring spins around a stop', (
      tester,
    ) async {
      await pump(
        tester,
        const TtsPlaybackState(
          status: TtsPlaybackStatus.synthesizing,
          sourceId: 'task-1',
        ),
        layout: TtsTransportLayout.dock,
      );

      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, isNull);
      expect(find.byIcon(LottiIconsFilled.square), findsOneWidget);
    });

    testWidgets('a time that gains a digit moves nothing beside it', (
      tester,
    ) async {
      TtsPlaybackState at(Duration position) => playing.copyWith(
        position: position,
        duration: const Duration(minutes: 12),
      );
      await pump(
        tester,
        at(const Duration(minutes: 9, seconds: 59)),
        layout: TtsTransportLayout.dock,
      );
      final before = tester.getRect(find.text('1×'));

      playback.next = at(const Duration(minutes: 10));
      await tester.pump();
      expect(find.text('10:00'), findsOneWidget);
      expect(tester.getRect(find.text('1×')), before);
    });

    testWidgets('while the clip grows, buffers what exists and marks the '
        'remaining time a guess', (tester) async {
      await pump(
        tester,
        playing.copyWith(available: const Duration(seconds: 50)),
        layout: TtsTransportLayout.dock,
      );

      final bar = tester.widget<AudioProgressBar>(
        find.byType(AudioProgressBar),
      );
      expect(bar.buffered, const Duration(seconds: 50));
      expect(find.text('−~1:28'), findsOneWidget);
    });

    testWidgets('right after the reading finished, its main control plays it '
        'again', (tester) async {
      await pump(
        tester,
        const TtsPlaybackState(
          status: TtsPlaybackStatus.stopped,
          finishedSourceId: 'task-1',
        ),
        layout: TtsTransportLayout.dock,
      );

      await tester.tap(find.bySemanticsLabel('Play again'));
      await tester.pump();
      expect(played, ['play']);
    });

    testWidgets('past an hour, counts the hours too', (tester) async {
      await pump(
        tester,
        playing.copyWith(
          position: const Duration(hours: 1, minutes: 2, seconds: 3),
          duration: const Duration(hours: 2),
        ),
        layout: TtsTransportLayout.dock,
      );

      expect(find.text('1:02:03'), findsOneWidget);
    });

    testWidgets('idle, starts the reading from its main control and shows '
        'the estimate', (tester) async {
      await pump(
        tester,
        const TtsPlaybackState(),
        layout: TtsTransportLayout.dock,
      );

      expect(find.text('~2:10'), findsOneWidget);
      expect(
        tester.widget<AudioProgressBar>(find.byType(AudioProgressBar)).enabled,
        isFalse,
      );
      await tester.tap(find.bySemanticsLabel('Play summary'));
      await tester.pump();
      expect(played, ['play']);
    });
  });
}
