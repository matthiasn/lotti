import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/speech/embedded_transcription_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_worker.dart';

/// Transcribes with a downloaded TinyASR model, in its language.
class TinyAsrTranscriptionRepository extends EmbeddedTranscriptionRepository {
  new({
    required this.models,
    this.decode = runTinyAsrWorker,
    super.convert,
    super.temporaryDirectory,
  });

  @override
  final TinyAsrModelRepository models;
  final Stream<String> Function(TinyAsrWorkerRequest) decode;

  @override
  String get engine => 'tinyasr';

  @override
  Stream<String> decodeWav({
    required String wavPath,
    required String modelDirectory,
    required String modelId,
  }) => decode(
    TinyAsrWorkerRequest(
      wavPath: wavPath,
      modelDirectory: modelDirectory,
      model: models.model(modelId),
    ),
  );
}

final tinyAsrTranscriptionRepositoryProvider =
    Provider<TinyAsrTranscriptionRepository>((ref) {
      return TinyAsrTranscriptionRepository(
        models: ref.watch(tinyAsrModelRepositoryProvider),
      );
    });
