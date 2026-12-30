import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/providers/gemini_inference_repository_provider.dart';
import 'package:lotti/features/ai/providers/ollama_inference_repository_provider.dart';
import 'package:lotti/features/ai/repository/cloud_inference_generate.dart';
import 'package:lotti/features/ai/repository/cloud_inference_generate_more.dart';
import 'package:lotti/features/ai/repository/cloud_inference_request_helpers.dart';
import 'package:lotti/features/ai/repository/dashscope_inference_repository.dart';
import 'package:lotti/features/ai/repository/gemini_inference_repository.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_ocr_repository.dart';
import 'package:lotti/features/ai/repository/mistral_transcription_repository.dart';
import 'package:lotti/features/ai/repository/ollama_inference_repository.dart';
import 'package:lotti/features/ai/repository/omlx_transcription_repository.dart';
import 'package:lotti/features/ai/repository/openai_transcription_repository.dart';
import 'package:lotti/features/ai/repository/voxtral_inference_repository.dart';
import 'package:lotti/features/ai/repository/whisper_inference_repository.dart';
import 'package:lotti/features/ai/speech/sherpa_transcription_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_transcription_repository.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:openai_dart/openai_dart.dart' hide GeneratedImage;

/// Facade over the cloud-inference generate collaborators.
///
/// Owns a [Ref] plus the provider-/HTTP-backed sub-repositories and wires them
/// into two stateless collaborators — [CloudInferenceGenerate] (text/image
/// prompts) and [CloudInferenceGenerateMore] (audio, multi-turn, image
/// generation, model install, cleanup) — sharing a single
/// [CloudInferenceRequestHelpers]. Every public method delegates to the owning
/// collaborator so the mockable surface and all call sites stay unchanged.
class CloudInferenceRepository {
  new(this.ref, {http.Client? httpClient}) {
    final domainLogger = ref.read(domainLoggerProvider);
    final ollamaRepository = ref.read(ollamaInferenceRepositoryProvider);
    final geminiRepository = ref.read(geminiInferenceRepositoryProvider);
    final dashScopeRepository = ref.read(dashScopeInferenceRepositoryProvider);
    final meliousRepository = MeliousInferenceRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    final mistralRepository = MistralInferenceRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    final mistralTranscriptionRepository = MistralTranscriptionRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    _mistralOcrRepository = MistralOcrRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    final whisperRepository = WhisperInferenceRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    final omlxTranscriptionRepository = OmlxTranscriptionRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    final voxtralRepository = VoxtralInferenceRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );
    final openAiTranscriptionRepository = OpenAiTranscriptionRepository(
      domainLogger: domainLogger,
      httpClient: httpClient,
    );

    const helpers = CloudInferenceRequestHelpers();

    _generate = CloudInferenceGenerate(
      ollamaRepository: ollamaRepository,
      geminiRepository: geminiRepository,
      meliousRepository: meliousRepository,
      mistralRepository: mistralRepository,
      mistralOcrRepository: _mistralOcrRepository,
      helpers: helpers,
      domainLogger: domainLogger,
    );

    _generateMore = CloudInferenceGenerateMore(
      sherpaRepository: () => ref.read(sherpaTranscriptionRepositoryProvider),
      tinyAsrRepository: () => ref.read(tinyAsrTranscriptionRepositoryProvider),
      ollamaRepository: ollamaRepository,
      geminiRepository: geminiRepository,
      dashScopeRepository: dashScopeRepository,
      mistralRepository: mistralRepository,
      meliousRepository: meliousRepository,
      mistralTranscriptionRepository: mistralTranscriptionRepository,
      whisperRepository: whisperRepository,
      omlxTranscriptionRepository: omlxTranscriptionRepository,
      voxtralRepository: voxtralRepository,
      openAiTranscriptionRepository: openAiTranscriptionRepository,
      helpers: helpers,
      domainLogger: domainLogger,
    );
  }

  final Ref ref;
  late final CloudInferenceGenerate _generate;
  late final CloudInferenceGenerateMore _generateMore;
  late final MistralOcrRepository _mistralOcrRepository;

  Stream<ChatStreamEvent> generate(
    String prompt, {
    required String model,
    required double? temperature,
    required String baseUrl,
    required String apiKey,
    String? systemMessage,
    int? maxCompletionTokens,
    OpenAIClient? overrideClient,
    AiConfigInferenceProvider? provider,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    GeminiThinkingMode? geminiThinkingMode,
    ReasoningEffort? reasoningEffort,
    InferenceImpactCollector? impactCollector,
    bool preferStreaming = false,
  }) => _generate.generate(
    prompt,
    model: model,
    temperature: temperature,
    baseUrl: baseUrl,
    apiKey: apiKey,
    systemMessage: systemMessage,
    maxCompletionTokens: maxCompletionTokens,
    overrideClient: overrideClient,
    provider: provider,
    tools: tools,
    toolChoice: toolChoice,
    geminiThinkingMode: geminiThinkingMode,
    reasoningEffort: reasoningEffort,
    impactCollector: impactCollector,
    preferStreaming: preferStreaming,
  );

  Stream<ChatStreamEvent> generateWithImages(
    String prompt, {
    required String baseUrl,
    required String apiKey,
    required String model,
    required double? temperature,
    required List<String> images,
    int? maxCompletionTokens,
    OpenAIClient? overrideClient,
    AiConfigInferenceProvider? provider,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    String? systemMessage,
    GeminiThinkingMode? geminiThinkingMode,
    InferenceImpactCollector? impactCollector,
  }) => _generate.generateWithImages(
    prompt,
    baseUrl: baseUrl,
    apiKey: apiKey,
    model: model,
    temperature: temperature,
    images: images,
    maxCompletionTokens: maxCompletionTokens,
    overrideClient: overrideClient,
    provider: provider,
    tools: tools,
    toolChoice: toolChoice,
    systemMessage: systemMessage,
    geminiThinkingMode: geminiThinkingMode,
    impactCollector: impactCollector,
  );

  Stream<ChatStreamEvent> generateWithAudio(
    String prompt, {
    required String model,
    required String audioBase64,
    required String baseUrl,
    required String apiKey,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    OpenAIClient? overrideClient,
    List<Tool>? tools,
    bool stream = true,
    AudioFormat audioFormat = AudioFormat.mp3,
    List<String>? speechDictionaryTerms,
    String? systemMessage,
    GeminiThinkingMode? geminiThinkingMode,
    InferenceImpactCollector? impactCollector,
    void Function(List<AudioTimedSegment>)? onSegments,
  }) => _generateMore.generateWithAudio(
    prompt,
    model: model,
    audioBase64: audioBase64,
    baseUrl: baseUrl,
    apiKey: apiKey,
    provider: provider,
    maxCompletionTokens: maxCompletionTokens,
    overrideClient: overrideClient,
    tools: tools,
    stream: stream,
    audioFormat: audioFormat,
    speechDictionaryTerms: speechDictionaryTerms,
    systemMessage: systemMessage,
    geminiThinkingMode: geminiThinkingMode,
    impactCollector: impactCollector,
    onSegments: onSegments,
  );

  Stream<ChatStreamEvent> generateWithMessages({
    required List<ChatMessage> messages,
    required String model,
    required double? temperature,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    Map<String, String>? thoughtSignatures,
    ThoughtSignatureCollector? signatureCollector,
    int? turnIndex,
    GeminiThinkingMode? geminiThinkingMode,
    ReasoningEffort? reasoningEffort,
    InferenceImpactCollector? impactCollector,
    String? promptCacheKey,
  }) => _generateMore.generateWithMessages(
    messages: messages,
    model: model,
    temperature: temperature,
    provider: provider,
    maxCompletionTokens: maxCompletionTokens,
    tools: tools,
    toolChoice: toolChoice,
    thoughtSignatures: thoughtSignatures,
    signatureCollector: signatureCollector,
    turnIndex: turnIndex,
    geminiThinkingMode: geminiThinkingMode,
    reasoningEffort: reasoningEffort,
    impactCollector: impactCollector,
    promptCacheKey: promptCacheKey,
  );

  /// Install a model in Ollama with progress tracking
  Stream<OllamaPullProgress> installModel(String modelName, String baseUrl) =>
      _generateMore.installModel(modelName, baseUrl);

  /// Generates an image using a provider-specific image generation API.
  Future<GeneratedImage> generateImage({
    required String prompt,
    required String model,
    required AiConfigInferenceProvider provider,
    String? systemMessage,
    List<ProcessedReferenceImage>? referenceImages,
    InferenceImpactCollector? impactCollector,
  }) => _generateMore.generateImage(
    prompt: prompt,
    model: model,
    provider: provider,
    systemMessage: systemMessage,
    referenceImages: referenceImages,
    impactCollector: impactCollector,
  );

  /// Closes HTTP clients held by sub-repositories that this instance owns.
  void close() {
    _mistralOcrRepository.close();
    _generateMore.close();
  }
}

final Provider<CloudInferenceRepository> cloudInferenceRepositoryProvider =
    Provider.autoDispose<CloudInferenceRepository>(
      cloudInferenceRepository,
      name: 'cloudInferenceRepositoryProvider',
    );
CloudInferenceRepository cloudInferenceRepository(Ref ref) {
  final repo = CloudInferenceRepository(ref);
  ref.onDispose(repo.close);
  return repo;
}
