import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_follower.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';

/// The words heard so far in 16-bit PCM that is still being recorded. Each
/// event is the whole text, and its end may still change.
typedef LiveTranscriber = Stream<String> Function(
  Stream<Uint8List> pcm, {
  required int sampleRate,
  required int channels,
});

/// Finds the [LiveTranscriber] of a provider's model, or null when it only
/// reads finished recordings. TinyASR, where it is downloaded, is the one that
/// can.
typedef LiveTranscriberLookup = Future<LiveTranscriber?> Function(
  InferenceProviderType type,
  String modelId,
);

/// Whether any model on this device can follow speech. It only looks for
/// files, so it is asked before the slower search for a take's model.
final Provider<Future<bool> Function()> canTranscribeLiveProvider =
    Provider<Future<bool> Function()>((ref) {
      final models = ref.watch(tinyAsrModelRepositoryProvider);
      return models.anyAvailable;
    });

final Provider<LiveTranscriberLookup> liveTranscriberProvider =
    Provider<LiveTranscriberLookup>((ref) {
      final models = ref.watch(tinyAsrModelRepositoryProvider);
      return (type, modelId) async {
        if (type != InferenceProviderType.tinyAsr ||
            !await models.isAvailable(modelId)) {
          return null;
        }
        final directory = await models.modelDirectory(modelId);
        return (
          Stream<Uint8List> pcm, {
          required int sampleRate,
          required int channels,
        }) => runTinyAsrLive(
          TinyAsrLiveRequest(
            modelDirectory: directory,
            model: models.model(modelId),
            sampleRate: sampleRate,
            channels: channels,
          ),
          pcm,
        );
      };
    });
