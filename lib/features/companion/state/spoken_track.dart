import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/animation/text_lip_sync.dart';
import 'package:lotti/features/companion/animation/voiced_text_track.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';

/// Builds the mouth for a clip being played: [clipPath] is the WAV, [text]
/// the words it speaks.
typedef SpokenTrackLoader = Future<MouthTrack> Function(
  String clipPath,
  String text,
);

/// The loader `CompanionSpeaker` uses; a test swaps it for one that needs no
/// file.
final spokenTrackLoaderProvider = Provider<SpokenTrackLoader>(
  (ref) => loadSpokenTrack,
  name: 'spokenTrackLoaderProvider',
);

/// The mouth for a clip, loaded once and shared by everything that follows
/// the same utterance — her figure on the card and on her stage, and the
/// read-along beside her — for as long as one of them listens.
final FutureProviderFamily<MouthTrack, TtsClip> spokenTrackProvider =
    FutureProvider.autoDispose.family<MouthTrack, TtsClip>(
      (ref, clip) => ref.watch(spokenTrackLoaderProvider)(clip.path, clip.text),
      name: 'spokenTrackProvider',
    );

/// The mouth for the on-device voice speaking [text] from the WAV at
/// [clipPath]: the words' shapes, timed and gated by the clip's loudness
/// ([VoicedTextTrack]).
///
/// The loudness and brightness, and the pinning of the words to the voice's
/// pauses and sounds, are computed off the UI isolate, because a long summary
/// is minutes of samples. If the clip cannot be read (deleted because playback
/// already ended) or is not the 16-bit PCM the voice writes, the mouth falls
/// back to the words alone ([TextLipSync]). The voice still plays, so she
/// keeps talking, only less exactly in time with it.
Future<MouthTrack> loadSpokenTrack(
  String clipPath,
  String text, {
  Future<Uint8List> Function(String path)? readBytes,
}) async {
  try {
    final bytes = await (readBytes ?? _readFile)(clipPath);
    return await Isolate.run(() => VoicedTextTrack.fromWav(bytes, text));
  } on FileSystemException {
    return TextLipSync(text);
  } on FormatException {
    return TextLipSync(text);
  }
}

Future<Uint8List> _readFile(String path) => File(path).readAsBytes();
