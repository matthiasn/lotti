import 'dart:async';
import 'dart:typed_data';

import 'package:lotti/features/ai/speech/live_transcriber.dart';
import 'package:lotti/features/ai/speech/wav_writer.dart';
import 'package:record/record.dart' as record;

/// Creates the file of a take; `WavWriter.new`, or a test's stand-in.
typedef WavWriterFactory = WavWriter Function(
  String path, {
  required int sampleRate,
  required int channels,
});

/// A take whose sound is written to a WAV file and, on the way, read out as
/// words while it is still being spoken.
///
/// One microphone stream feeds both: a second recorder could take the
/// microphone from the first, as Android gives audio focus to one at a time.
/// The words are only a preview. If they fail, the file goes on. If writing
/// fails the take is over: what was written before stays readable, and
/// [finish] throws.
class ChatStreamedTake {
  new _(
    this._wav,
    this._transcribe,
    this._onWords,
    this._onError,
    this._onCutShort,
  );

  /// Starts [recorder] with [config], whose encoder is replaced by raw PCM.
  /// Throws, leaving a file at [path] to delete, when it cannot stream.
  /// [onError] hears of what the take survives, [onCutShort] that it is over
  /// because its sound can no longer be written.
  static Future<ChatStreamedTake> start({
    required record.AudioRecorder recorder,
    required record.RecordConfig config,
    required String path,
    required LiveTranscriber transcribe,
    required void Function(String words) onWords,
    required void Function(Object error, StackTrace stackTrace) onError,
    required void Function() onCutShort,
    WavWriterFactory createFile = WavWriter.new,
  }) async {
    final take = ChatStreamedTake._(
      createFile(
        path,
        sampleRate: config.sampleRate,
        channels: config.numChannels,
      ),
      transcribe,
      onWords,
      onError,
      onCutShort,
    );
    try {
      await recorder.setOnConfigChanged(take._onConfigChanged);
      final sound = await recorder.startStream(config);
      take._sound = sound.listen(
        take._onSound,
        onError: onError,
        onDone: take._ended.complete,
      );
      return take;
    } catch (_) {
      await take.close();
      rethrow;
    }
  }

  final WavWriter _wav;
  final LiveTranscriber _transcribe;
  final void Function(String) _onWords;
  final void Function(Object, StackTrace) _onError;
  final void Function() _onCutShort;
  final _ended = Completer<void>();

  StreamSubscription<Uint8List>? _sound;
  StreamController<Uint8List>? _spoken;
  StreamSubscription<String>? _words;

  /// Completes when the transcriber has let go of its engine.
  Future<void>? _unfollowed;
  bool _writing = true;
  (Object, StackTrace)? _writeError;
  bool _following = true;

  /// How long the last sound may take to arrive after the recorder stopped,
  /// and the transcriber to end.
  static const _endTimeout = Duration(seconds: 2);

  void _onSound(Uint8List pcm) {
    if (_writing) {
      try {
        _wav.add(pcm);
      } catch (error, stackTrace) {
        // What follows a gap would be out of place, so the file ends here.
        _writing = false;
        _writeError = (error, stackTrace);
        // Nor are words shown that the file does not have.
        _stopFollowing();
        _onCutShort();
      }
    }
    if (!_following) return;
    // Started by the first sound, when the microphone's format is known.
    if (_spoken == null) {
      final spoken = _spoken = StreamController<Uint8List>();
      _words =
          _transcribe(
            spoken.stream,
            sampleRate: _wav.sampleRate,
            channels: _wav.channels,
          ).listen(
            (words) {
              if (_following) _onWords(words);
            },
            onError: (Object error, StackTrace stackTrace) {
              _stopFollowing();
              _onError(error, stackTrace);
            },
          );
    }
    _spoken?.add(pcm);
  }

  /// The microphone gives another format than was asked for. That is known
  /// before its first sound; a later change is of the device alone, as the
  /// recorder converts what the new one gives. The file has one format, so it
  /// keeps the one its first sound had.
  void _onConfigChanged(record.RecordConfig config) {
    if (config.sampleRate == _wav.sampleRate &&
        config.numChannels == _wav.channels) {
      return;
    }
    if (_spoken != null) {
      _onError(
        StateError(
          'The microphone changed format during a take, to '
          '${config.sampleRate} Hz in ${config.numChannels} channels',
        ),
        StackTrace.current,
      );
      return;
    }
    _wav
      ..sampleRate = config.sampleRate
      ..channels = config.numChannels;
  }

  void _stopFollowing() {
    if (!_following) return;
    _following = false;
    _unfollowed = _words?.cancel().catchError(_onError);
  }

  /// Completes the file once the stopped recorder's last sound is in it.
  /// Throws what ended the writing early, with the file complete up to there.
  Future<void> finish() async {
    _stopFollowing();
    await _ended.future.timeout(_endTimeout, onTimeout: () {});
    await close();
    // So its model is out of memory before the finished file is read.
    await _unfollowed?.timeout(_endTimeout, onTimeout: () {});
    if (_writeError case (final error, final stackTrace)?) {
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Lets go of the microphone's sound and the file, without waiting for the
  /// transcriber to end. Safe to call again.
  Future<void> close() async {
    _stopFollowing();
    _writing = false;
    try {
      await _sound?.cancel();
    } finally {
      _wav.close();
    }
  }
}
