import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/speech/embedded_transcription_repository.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/speech/sherpa_worker.dart';

/// Transcribes with a downloaded sherpa-onnx model.
class SherpaTranscriptionRepository extends EmbeddedTranscriptionRepository {
  new({
    required this.models,
    this.decode = runSherpaWorker,
    super.convert,
    super.temporaryDirectory,
  });

  @override
  final SherpaModelRepository models;
  final Stream<String> Function(SherpaWorkerRequest) decode;

  @override
  String get engine => 'sherpa-onnx';

  @override
  Stream<String> decodeWav({
    required String wavPath,
    required String modelDirectory,
    required String modelId,
  }) => decode(
    SherpaWorkerRequest(
      wavPath: wavPath,
      modelDirectory: modelDirectory,
      modelId: modelId,
    ),
  );
}

final sherpaTranscriptionRepositoryProvider =
    Provider<SherpaTranscriptionRepository>((ref) {
      return SherpaTranscriptionRepository(
        models: ref.watch(sherpaModelRepositoryProvider),
      );
    });
