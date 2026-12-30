import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/speech/sherpa_model_catalog.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';

export 'package:lotti/features/ai/speech/sherpa_model_catalog.dart';

/// The sherpa-onnx models on this device, in `sherpa_models/`.
class SherpaModelRepository extends SpeechModelRepository<SherpaModel> {
  new({
    super.client,
    super.supportDirectory,
    super.models = sherpaModels,
  }) : super(folder: 'sherpa_models');
}

final sherpaModelRepositoryProvider = Provider<SherpaModelRepository>((ref) {
  final repository = SherpaModelRepository();
  ref.onDispose(repository.close);
  return repository;
});
