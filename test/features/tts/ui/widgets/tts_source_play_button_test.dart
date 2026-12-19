import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_play_button.dart';
import 'package:lotti/features/tts/ui/widgets/tts_source_play_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

class _Playback extends TtsPlaybackController {
  new(this.initial);

  final TtsPlaybackState initial;
  int stops = 0;

  /// Holds a stop open until completed, when set.
  Completer<void>? stopGate;

  @override
  TtsPlaybackState build() => initial;

  @override
  Future<void> stop({String? sourceId}) async {
    stops++;
    await stopGate?.future;
  }
}

void main() {
  late _Playback playback;
  late List<TtsPlaybackController> played;

  Future<TtsPlayButton> pump(
    WidgetTester tester,
    TtsPlaybackState state, {
    String? playLabel,
    IconData? idleIcon,
  }) async {
    played = [];
    await tester.pumpWidget(
      makeTestableWidget(
        TtsSourcePlayButton(
          sourceId: 'mine',
          onPlay: played.add,
          playLabel: playLabel,
          idleIcon: idleIcon,
        ),
        overrides: [
          ttsPlaybackControllerProvider.overrideWith(
            () => playback = _Playback(state),
          ),
        ],
      ),
    );
    return tester.widget<TtsPlayButton>(find.byType(TtsPlayButton));
  }

  testWidgets('idle, a tap hands the playback controller to onPlay', (
    tester,
  ) async {
    final button = await pump(tester, const TtsPlaybackState());
    expect(button.mode, TtsButtonMode.idle);
    expect(button.playLabel, isNull);
    button.onPlay();
    expect(played, [playback]);
    expect(playback.stops, 0);
  });

  testWidgets("passes the host's play label on", (tester) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(),
      playLabel: 'Say it again',
    );
    expect(button.playLabel, 'Say it again');
  });

  testWidgets("passes the host's idle glyph on", (tester) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(),
      idleIcon: LottiIcons.replay,
    );
    expect(button.idleIcon, LottiIcons.replay);
  });

  testWidgets('its own utterance shows progress and a tap stops it', (
    tester,
  ) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'mine',
        duration: Duration(seconds: 8),
        position: Duration(seconds: 2),
      ),
    );
    expect(button.mode, TtsButtonMode.playing);
    expect(button.progress, 0.25);
    button.onStop();
    expect(playback.stops, 1);
  });

  testWidgets('its own utterance paused elsewhere still shows, and a tap '
      'stops it', (tester) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(
        status: TtsPlaybackStatus.paused,
        sourceId: 'mine',
        duration: Duration(seconds: 8),
        position: Duration(seconds: 2),
      ),
    );
    expect(button.mode, TtsButtonMode.playing);
    expect(button.progress, 0.25);
    button.onStop();
    expect(playback.stops, 1);
  });

  testWidgets("another source's utterance leaves it idle", (tester) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(
        status: TtsPlaybackStatus.synthesizing,
        sourceId: 'theirs',
      ),
    );
    expect(button.mode, TtsButtonMode.idle);
    expect(button.progress, isNull);
  });

  testWidgets('a tap takes the voice over from another source', (
    tester,
  ) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'theirs',
      ),
    );
    button.onPlay();
    await tester.pump();

    expect(playback.stops, 1);
    expect(played, [playback]);
  });

  testWidgets('a surface closed while the voice stops plays nothing', (
    tester,
  ) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'theirs',
      ),
    );
    final gate = playback.stopGate = Completer<void>();
    button.onPlay();
    await tester.pumpWidget(const SizedBox());

    gate.complete();
    await tester.pump();

    expect(playback.stops, 1);
    expect(played, isEmpty);
  });

  testWidgets('preparing its own utterance has no progress yet', (
    tester,
  ) async {
    final button = await pump(
      tester,
      const TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'mine',
      ),
    );
    // Playing before the duration is known: no arc to draw.
    expect(button.progress, isNull);
  });
}
