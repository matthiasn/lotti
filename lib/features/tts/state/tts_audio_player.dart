import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/tts/state/tts_audio_focus.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:media_kit/media_kit.dart';

/// Plays a synthesized WAV file and exposes position / duration / completion
/// so the playback controller can drive progress and transition to stopped.
///
/// Behind an interface so the playback orchestration is fully testable with a
/// fake — the real `media_kit` player needs native bindings and can't run in
/// unit tests.
abstract interface class TtsAudioPlayer {
  /// Opens [file] and starts playback at [speed]× (1.0 = natural), from
  /// [from] into it — for a file that was still being written when the
  /// player reached the end of what was there.
  ///
  /// A [growing] file is still being written: the player waits at the end of
  /// what is there for more rather than ending.
  Future<void> play(
    File file, {
    required double speed,
    Duration from = Duration.zero,
    bool growing = false,
  });

  /// Changes the rate of the clip that is playing, without restarting it.
  Future<void> setSpeed(double speed);

  /// Holds the clip where it is, letting go of the phone's audio session so
  /// other apps' sound comes back while it waits.
  Future<void> pause();

  /// Plays on from where [pause] held the clip, taking the session again.
  Future<void> resume();

  /// Moves the playhead of the open clip to [position].
  Future<void> seek(Duration position);

  /// Halts playback; the controller treats this as the end of the utterance.
  Future<void> stop();

  /// Current playhead position, emitted continuously during playback.
  Stream<Duration> get positionStream;

  /// Total clip length, emitted once the file is opened.
  Stream<Duration> get durationStream;

  /// Emits once each time playback reaches the end.
  Stream<void> get completedStream;

  /// Completes once the player has let go of the phone's audio session — a
  /// release at the end of a clip may still be under way — so the recorder
  /// can take the session after it.
  Future<void> get settled;

  Future<void> dispose();
}

/// `media_kit`-backed [TtsAudioPlayer], mirroring the recordings player's use
/// of the same `Player` API.
///
/// It holds the phone's audio focus ([TtsAudioFocus]) from the moment it
/// starts playing until it stops, finishes or is disposed, so the voice
/// keeps speaking while its listener is in another app.
class MediaKitTtsAudioPlayer implements TtsAudioPlayer {
  new([Player? player, TtsAudioFocus? focus])
    // The native player needs media_kit's bindings, which a unit test has
    // not; tests hand in a mock.
    : _player = player ?? Player(), // coverage:ignore-line
      _focus = focus ?? platformTtsAudioFocus() {
    _finished = _player.stream.completed
        .where((done) => done)
        .listen((_) => _focus.release());
  }

  final Player _player;
  final TtsAudioFocus _focus;
  late final StreamSubscription<bool> _finished;
  int _generation = 0;

  /// The rate every clip is handed to the audio output at. Some outputs play
  /// whatever they are given at the device's own rate, without resampling:
  /// a 24 kHz cloud voice (Mistral, ElevenLabs) then speaks twice as fast on
  /// a 48 kHz device. mpv resamples to this rate itself, so the output always
  /// gets the rate devices run at.
  static const String outputSampleRate = '48000';

  /// mpv's prefix for a local file that is still being written: at its end
  /// mpv waits up to 2 s for more instead of ending. Without it mpv follows
  /// the file only if it sees it grow, and with media_kit's cache it reads
  /// to the end at once — between two bursts of a cloud voice it then ends
  /// at what was there when it opened (reproduced on mpv 0.37 with
  /// media_kit's options, 2026-11-15).
  static const String appendingScheme = 'appending://';

  @override
  Future<void> play(
    File file, {
    required double speed,
    Duration from = Duration.zero,
    bool growing = false,
  }) async {
    // A resume waits for this play to settle, so it never plays before an
    // open that would pause the clip again.
    final settled = Completer<void>();
    _opening = settled.future;
    try {
      await _play(file, speed: speed, from: from, growing: growing);
    } finally {
      settled.complete();
    }
  }

  /// [play]'s steps, each giving way to a stop, a newer clip or a pause.
  Future<void> _play(
    File file, {
    required double speed,
    required Duration from,
    required bool growing,
  }) async {
    final generation = ++_generation;
    final resuming = _resuming;
    final native = _player.platform;
    if (native is NativePlayer) {
      await native.setProperty('audio-samplerate', outputSampleRate);
    }
    if (generation != _generation) return;
    await _player.open(
      Media(
        growing ? '$appendingScheme${file.path}' : file.path,
        start: from == Duration.zero ? null : from,
      ),
      play: false,
    );
    if (generation != _generation) return;
    await _player.setRate(speed);
    // A pause meanwhile leaves the clip open where it starts, for a resume
    // to play.
    if (generation != _generation || resuming != _resuming) return;
    // A stop or a pause while the focus is being taken releases it after
    // this claim — the focus runs claims and releases in turn — so a
    // cancelled play never releases on its own: by then a newer play may
    // hold the focus.
    await _focus.acquire();
    if (generation != _generation || resuming != _resuming) return;
    try {
      await _player.play();
    } on Object {
      // A clip that cannot start gives the session straight back, so other
      // apps are not left ducked under a voice that never spoke.
      await _focus.release();
      rethrow;
    }
  }

  /// The play under way, for [resume] to wait out.
  Future<void> _opening = Future<void>.value();

  @override
  Future<void> setSpeed(double speed) => _player.setRate(speed);

  @override
  Future<void> pause() async {
    // A play or resume still taking the session loses to this pause.
    _resuming++;
    // Queued before the native pause is awaited, as for a stop, so it lands
    // before the claim of any resume that follows.
    final released = _focus.release();
    await _player.pause();
    await released;
  }

  /// Counts pauses, so a resume waiting for the session knows one came
  /// after it.
  int _resuming = 0;

  @override
  Future<void> resume() async {
    final generation = _generation;
    final resuming = _resuming;
    await _opening;
    // Given way to while it waited: no claim that nothing would release.
    if (generation != _generation || resuming != _resuming) return;
    await _focus.acquire();
    // A stop, a new clip or a pause while the session was being taken wins;
    // its own release follows this claim, so nothing is left held.
    if (generation != _generation || resuming != _resuming) return;
    try {
      await _player.play();
    } on Object {
      // As for a clip that cannot start: other apps are not left ducked.
      await _focus.release();
      rethrow;
    }
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    _generation++;
    // The release is queued at once, before the native stop is awaited: a
    // play started meanwhile then claims after it, and this stale release
    // never deactivates the new clip's session.
    final released = _focus.release();
    try {
      await _player.stop();
    } finally {
      await released;
    }
  }

  @override
  Stream<Duration> get positionStream => _player.stream.position;

  @override
  Stream<Duration> get durationStream => _player.stream.duration;

  @override
  Future<void> get settled => _focus.settled;

  @override
  Stream<void> get completedStream =>
      _player.stream.completed.where((done) => done).map((_) {});

  @override
  Future<void> dispose() async {
    _generation++;
    try {
      await _finished.cancel();
      await _player.dispose();
    } finally {
      await _focus.release();
    }
  }
}

// Constructs the real media_kit Player, so it is exercised at runtime rather
// than in unit tests (MediaKitTtsAudioPlayer itself is tested with a mock
// Player). The blank line below the directive is deliberate: it keeps the
// coverage directive out of the doc comment the riverpod generator copies onto
// the generated provider — otherwise an unmatched directive lands in the
// .g.dart and crashes coverage collection.
// coverage:ignore-start

/// App-wide [TtsAudioPlayer]. Overridden with a fake in tests.
final ttsAudioPlayerProvider = Provider<TtsAudioPlayer>(
  ttsAudioPlayer,
  name: 'ttsAudioPlayerProvider',
);
TtsAudioPlayer ttsAudioPlayer(Ref ref) {
  final player = MediaKitTtsAudioPlayer(
    null,
    platformTtsAudioFocus(logger: ref.read(domainLoggerProvider)),
  );
  ref.onDispose(() => unawaited(player.dispose()));
  return player;
}

// coverage:ignore-end
