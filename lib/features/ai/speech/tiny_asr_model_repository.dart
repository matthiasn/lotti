import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';

export 'package:lotti/features/ai/speech/tiny_asr_model.dart';

/// The TinyASR files on this device, in `tinyasr_models/`.
class TinyAsrModelRepository extends SpeechModelRepository<TinyAsrModel> {
  new({
    super.client,
    super.supportDirectory,
    super.models = const [tinyAsrModel],
  }) : super(folder: 'tinyasr_models');
}

final tinyAsrModelRepositoryProvider = Provider<TinyAsrModelRepository>((ref) {
  final repository = TinyAsrModelRepository();
  ref.onDispose(repository.close);
  return repository;
});
