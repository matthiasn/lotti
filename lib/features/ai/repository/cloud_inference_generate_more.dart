import 'dart:async';

import 'package:collection/collection.dart';
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/helpers/prompt_placeholder_formatting.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/model/inference_provider_extensions.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart'
    show CloudInferenceRepository;
import 'package:lotti/features/ai/repository/cloud_inference_request_helpers.dart';
import 'package:lotti/features/ai/repository/dashscope_inference_repository.dart';
import 'package:lotti/features/ai/repository/gemini_inference_repository.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_transcription_repository.dart';
import 'package:lotti/features/ai/repository/ollama_inference_repository.dart';
import 'package:lotti/features/ai/repository/omlx_transcription_repository.dart';
import 'package:lotti/features/ai/repository/openai_transcription_repository.dart';
import 'package:lotti/features/ai/repository/voxtral_inference_repository.dart';
import 'package:lotti/features/ai/repository/whisper_inference_repository.dart';
import 'package:lotti/features/ai/speech/sherpa_transcription_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_transcription_repository.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart' hide GeneratedImage;

/// Audio transcription, multi-turn, image generation, model install, and
/// resource cleanup paths for [CloudInferenceRepository].
///
/// Routes `generateWithAudio` to contextual chat-audio, dedicated
/// transcription repositories (Whisper, Voxtral, OpenAI, Mistral, Melious),
/// oMLX, and device-local sherpa; `generateWithMessages` to the
/// provider-specific multi-turn implementations; and `generateImage` to the
/// Gemini/DashScope image APIs. Owns the HTTP-backed sub-repositories so
/// [close] can dispose them.
class CloudInferenceGenerateMore {
  new({
    required this._ollamaRepository,
    required this._geminiRepository,
    required this._dashScopeRepository,
    required this._mistralRepository,
    required this._meliousRepository,
    required this._mistralTranscriptionRepository,
    required this._whisperRepository,
    required this._omlxTranscriptionRepository,
    required this._voxtralRepository,
    required this._openAiTranscriptionRepository,
    required this._helpers,
    required this._sherpaRepository,
    required this._tinyAsrRepository,
    required this._domainLogger,
  });

  final OllamaInferenceRepository _ollamaRepository;
  final GeminiInferenceRepository _geminiRepository;
  final DashScopeInferenceRepository _dashScopeRepository;
  final MistralInferenceRepository _mistralRepository;
  final MeliousInferenceRepository _meliousRepository;
  final MistralTranscriptionRepository _mistralTranscriptionRepository;
  final WhisperInferenceRepository _whisperRepository;
  final OmlxTranscriptionRepository _omlxTranscriptionRepository;
  final VoxtralInferenceRepository _voxtralRepository;
  final OpenAiTranscriptionRepository _openAiTranscriptionRepository;
  final CloudInferenceRequestHelpers _helpers;
  final SherpaTranscriptionRepository Function() _sherpaRepository;
  final TinyAsrTranscriptionRepository Function() _tinyAsrRepository;
  final DomainLogger _domainLogger;

  static const _logTag = 'CloudInferenceRepository';

  /// Routes audio to the selected provider. Embedded sherpa transcription does
  /// not apply [speechDictionaryTerms] or task-context prompts: its current
  /// Whisper bindings do not expose prompt conditioning.
  ///
  /// [onSegments] receives when each part was spoken, from the providers that
  /// say so with every transcript: Mistral's transcription models today. It is
  /// never a reason for a transcript to fail.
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
  }) {
    final embedded = switch (provider.inferenceProviderType) {
      InferenceProviderType.sherpa => _sherpaRepository(),
      InferenceProviderType.tinyAsr => _tinyAsrRepository(),
      _ => null,
    };
    if (embedded != null) {
      return embedded.transcribeAudio(model: model, audioBase64: audioBase64);
    }
    // For Whisper, use the dedicated repository
    if (provider.inferenceProviderType == InferenceProviderType.whisper) {
      return _whisperRepository.transcribeAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        prompt: prompt, // Optional parameter
        maxCompletionTokens: maxCompletionTokens,
      );
    }

    final client =
        overrideClient ??
        _helpers.createClient(baseUrl: baseUrl, apiKey: apiKey);

    // For Voxtral, use the dedicated repository
    if (provider.inferenceProviderType == InferenceProviderType.voxtral) {
      return _voxtralRepository.transcribeAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        prompt: prompt,
        maxCompletionTokens: maxCompletionTokens,
        stream: stream,
      );
    }

    // For OpenAI transcription models (gpt-4o-transcribe), use the dedicated
    // transcription repository. These models require the /v1/audio/transcriptions
    // endpoint, not chat completions. The app records in M4A format which OpenAI
    // accepts directly - no conversion needed.
    if (provider.inferenceProviderType == InferenceProviderType.openAi &&
        OpenAiTranscriptionRepository.isOpenAiTranscriptionModel(model)) {
      _domainLogger.log(
        LogDomain.ai,
        'Using OpenAI transcription endpoint for model: $model',
        subDomain: _logTag,
      );
      return _openAiTranscriptionRepository.transcribeAudio(
        model: model,
        audioBase64: audioBase64,
        apiKey: apiKey,
        prompt: _promptWithSpeechDictionary(prompt, speechDictionaryTerms),
      );
    }

    // Instruction-following Mistral Voxtral models use contextual chat audio.
    // The repository converts the archived M4A to a temporary MP3 and applies
    // Mistral's provider-specific input_audio JSON shape.
    if (provider.inferenceProviderType == InferenceProviderType.mistral &&
        MistralInferenceRepository.isMistralChatAudioModel(model)) {
      _domainLogger.log(
        LogDomain.ai,
        'Using Mistral chat-audio endpoint for model: $model',
        subDomain: _logTag,
      );
      return _mistralRepository.transcribeChatAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        prompt: _promptWithSpeechDictionary(
          prompt,
          speechDictionaryTerms,
        ),
        maxCompletionTokens: maxCompletionTokens,
      );
    }

    // Transcription-only Mistral Voxtral models keep their dedicated endpoint,
    // which provides diarization, timestamps, and context_bias.
    if (provider.inferenceProviderType == InferenceProviderType.mistral &&
        MistralTranscriptionRepository.isMistralTranscriptionModel(model)) {
      _domainLogger.log(
        LogDomain.ai,
        'Using Mistral transcription endpoint for model: $model',
        subDomain: _logTag,
      );
      return _mistralTranscriptionRepository.transcribeAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        contextBias: speechDictionaryTerms,
        onSegments: onSegments,
        segmentsOptional: true,
      );
    }

    if (provider.inferenceProviderType == InferenceProviderType.melious &&
        MeliousInferenceRepository.isMeliousTranscriptionModel(model)) {
      _domainLogger.log(
        LogDomain.ai,
        'Using Melious transcription endpoint for model: $model',
        subDomain: _logTag,
      );
      return _meliousRepository.transcribeAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        contextBiasTerms: speechDictionaryTerms,
        impactCollector: impactCollector,
      );
    }

    if (provider.inferenceProviderType == InferenceProviderType.melious &&
        MeliousInferenceRepository.isMeliousChatAudioModel(model)) {
      _domainLogger.log(
        LogDomain.ai,
        'Using Melious chat-audio endpoint for model: $model',
        subDomain: _logTag,
      );
      return _meliousRepository.transcribeChatAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        prompt: _promptWithSpeechDictionary(
          prompt,
          speechDictionaryTerms,
        ),
        maxCompletionTokens: maxCompletionTokens,
        impactCollector: impactCollector,
      );
    }

    if (provider.inferenceProviderType == InferenceProviderType.omlx &&
        OmlxTranscriptionRepository.isOmlxTranscriptionModel(model)) {
      _domainLogger.log(
        LogDomain.ai,
        'Using oMLX transcription endpoint for model: $model',
        subDomain: _logTag,
      );
      return _omlxTranscriptionRepository.transcribeAudio(
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        prompt: prompt,
      );
    }

    // For all other providers (OpenAI chat models, Gemini, etc.), use the standard
    // OpenAI-compatible chat completions format with audio content parts.
    if (tools != null && tools.isNotEmpty) {
      _domainLogger.log(
        LogDomain.ai,
        'Passing ${tools.length} tools to audio API: '
        '${tools.map((t) => t.function.name).join(', ')}',
        subDomain: _logTag,
      );
    }

    final effectiveAudioBase64 =
        provider.inferenceProviderType.requiresDataUriForAudio
        ? 'data:;base64,$audioBase64'
        : audioBase64;
    final reasoningEffort =
        provider.inferenceProviderType == InferenceProviderType.gemini &&
            GeminiThinkingConfig.isGemini3(model)
        ? _helpers.geminiReasoningEffort(
            model,
            geminiThinkingMode ?? GeminiThinkingMode.low,
          )
        : null;

    final promptWithDictionary = _promptWithSpeechDictionary(
      prompt,
      speechDictionaryTerms,
    );

    return client.chat.completions
        .createStream(
          _helpers.createBaseRequest(
            streamingBaseUrl: baseUrl,
            messages: [
              if (systemMessage != null) ChatMessage.system(systemMessage),
              ChatMessage.user(
                UserMessageContent.parts(
                  [
                    ContentPart.text(
                      promptWithDictionary,
                    ),
                    ContentPart.inputAudio(
                      data: effectiveAudioBase64,
                      format: audioFormat,
                    ),
                  ],
                ),
              ),
            ],
            model: model,
            maxCompletionTokens: maxCompletionTokens,
            tools: tools,
            reasoningEffort: reasoningEffort,
          ),
        )
        .asBroadcastStream();
  }

  String _promptWithSpeechDictionary(
    String prompt,
    List<String>? speechDictionaryTerms,
  ) {
    final terms = speechDictionaryTerms
        ?.map((term) => term.trim())
        .where((term) => term.isNotEmpty)
        .take(100)
        .toList();
    if (terms == null || terms.isEmpty) {
      return prompt;
    }

    final trimmedPrompt = prompt.trim();
    if (trimmedPrompt.toUpperCase().contains('IMPORTANT - SPEECH DICTIONARY')) {
      return prompt;
    }

    final dictionaryPrompt = formatSpeechDictionaryPrompt(terms);
    if (trimmedPrompt.isEmpty) {
      return dictionaryPrompt;
    }

    return '$trimmedPrompt\n\n$dictionaryPrompt';
  }

  /// Generate with full conversation history for multi-turn interactions.
  ///
  /// This method properly routes to provider-specific multi-turn implementations:
  /// - Gemini: Uses native Gemini API with thought signature support
  /// - Others: Fall back to single-prompt mode (conversation flattened)
  ///
  /// Every provider's stream passes through [_flagConcatenatedToolArguments],
  /// which logs malformed (concatenated) tool-call arguments.
  ///
  /// Parameters:
  /// - [messages]: Full conversation history
  /// - [model]: Model ID
  /// - [temperature]: Sampling temperature
  /// - [provider]: Provider configuration
  /// - [tools]: Optional function declarations
  /// - [toolChoice]: Optional override of the tool-selection policy. When
  ///   provided, it replaces the default `auto` behavior — useful for forcing
  ///   a terminal tool call (e.g. `update_report`) when a weaker model failed
  ///   to emit it on its own. Honored by Gemini and the OpenAI-compatible
  ///   branch; Ollama ignores it.
  /// - [thoughtSignatures]: Optional signatures from previous turns (Gemini only)
  /// - [signatureCollector]: Optional collector for new signatures (Gemini only)
  /// - [turnIndex]: Current turn number for unique tool call ID generation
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
  }) {
    if (provider.inferenceProviderType.isEmbedded) {
      throw UnsupportedError(
        'On-device speech models support audio transcription only',
      );
    }

    _domainLogger.log(
      LogDomain.ai,
      'generateWithMessages: model=$model, '
      'provider=${provider.inferenceProviderType.name}, '
      'messages=${messages.length}, tools=${tools?.length ?? 0}, '
      'hasSignatures=${thoughtSignatures?.isNotEmpty ?? false}, '
      'turnIndex=$turnIndex, forcedToolChoice=${toolChoice != null}',
      subDomain: _logTag,
    );

    return _flagConcatenatedToolArguments(
      _routeWithMessages(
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
      ),
      provider,
    );
  }

  /// Passes [stream] through unchanged, logging (sampled) every chunk whose
  /// tool-call arguments hold concatenated JSON objects (`}{`) — the sign of
  /// a provider returning malformed tool calls. Never logs the arguments.
  Stream<ChatStreamEvent> _flagConcatenatedToolArguments(
    Stream<ChatStreamEvent> stream,
    AiConfigInferenceProvider provider,
  ) => stream.map((chunk) {
    final toolCalls = chunk.firstChoice?.delta.toolCalls;
    final concatenated =
        toolCalls?.any(
          (call) => call.function?.arguments?.contains('}{') ?? false,
        ) ??
        false;
    if (concatenated) {
      _domainLogger.logSampled(
        LogDomain.ai,
        'Concatenated JSON in tool call arguments from provider '
        '${provider.inferenceProviderType.name}',
        sampleKey: 'concatenated_tool_call_arguments',
        subDomain: _logTag,
        level: InsightLevel.warn,
      );
    }
    return chunk;
  });

  /// Routes a [generateWithMessages] call to the provider's implementation.
  Stream<ChatStreamEvent> _routeWithMessages({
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
  }) {
    // For Gemini, use the native multi-turn API with signature support
    if (provider.inferenceProviderType == InferenceProviderType.gemini) {
      final finalThinking = _helpers.resolveGeminiThinkingConfig(
        mode: geminiThinkingMode,
      );

      // Extract system message from messages if present
      final systemMessage = messages
          .whereType<SystemMessage>()
          .firstOrNull
          ?.content;

      return _geminiRepository.generateTextWithMessages(
        messages: messages,
        model: model,
        temperature: temperature ?? 0.7, // Default if not specified
        thinkingConfig: finalThinking,
        provider: provider,
        thoughtSignatures: thoughtSignatures,
        systemMessage: systemMessage,
        maxCompletionTokens: maxCompletionTokens,
        tools: tools,
        toolChoice: toolChoice,
        signatureCollector: signatureCollector,
        turnIndex: turnIndex,
      );
    }

    // For Ollama, use the dedicated repository
    if (provider.inferenceProviderType == InferenceProviderType.ollama) {
      return _ollamaRepository.generateTextWithMessages(
        messages: messages,
        model: model,
        temperature: temperature ?? 0.7, // Default if not specified
        provider: provider,
        maxCompletionTokens: maxCompletionTokens,
        tools: tools,
      );
    }

    // For Mistral, use the dedicated repository to handle streaming format differences
    if (provider.inferenceProviderType == InferenceProviderType.mistral) {
      return _mistralRepository.generateTextWithMessages(
        messages: messages,
        model: model,
        baseUrl: provider.baseUrl,
        apiKey: provider.apiKey,
        temperature: temperature,
        maxCompletionTokens: maxCompletionTokens,
        tools: tools,
        toolChoice: toolChoice,
        reasoningEffort: reasoningEffort,
        thinkingMode: geminiThinkingMode,
        promptCacheKey: promptCacheKey,
      );
    }

    if (provider.inferenceProviderType == InferenceProviderType.melious) {
      return _meliousRepository.generateTextWithMessages(
        messages: messages,
        model: model,
        baseUrl: provider.baseUrl,
        apiKey: provider.apiKey,
        temperature: temperature,
        maxCompletionTokens: maxCompletionTokens,
        tools: tools,
        toolChoice: toolChoice,
        reasoningEffort:
            reasoningEffort ??
            MeliousInferenceRepository.thinkingSwitchEffort(
              model,
              geminiThinkingMode,
            ),
        impactCollector: impactCollector,
      );
    }

    // For other providers (OpenAI, OpenRouter, Anthropic), use full message history
    final client = _helpers.createClient(
      baseUrl: provider.baseUrl,
      apiKey: provider.apiKey,
    );

    if (tools != null && tools.isNotEmpty) {
      _domainLogger.log(
        LogDomain.ai,
        'Passing ${tools.length} tools to multi-turn API: '
        '${tools.map((t) => t.function.name).join(', ')}',
        subDomain: _logTag,
      );
    }

    final res = client.chat.completions.createStream(
      _helpers.createBaseRequest(
        streamingBaseUrl: provider.baseUrl,
        messages: messages,
        model: model,
        temperature: temperature,
        maxCompletionTokens: maxCompletionTokens,
        tools: tools,
        toolChoice: toolChoice,
        reasoningEffort: reasoningEffort,
      ),
    );

    return _helpers.filterAnthropicPings(res).asBroadcastStream();
  }

  // Delegate Ollama-specific methods to OllamaInferenceRepository

  /// Install a model in Ollama with progress tracking
  Stream<OllamaPullProgress> installModel(String modelName, String baseUrl) =>
      _ollamaRepository.installModel(modelName, baseUrl);

  // -------------------------------------------------------------------------
  // Image generation
  // -------------------------------------------------------------------------

  /// Generates an image using a provider-specific image generation API.
  ///
  /// Supported providers:
  /// - **Gemini**: Uses Gemini's native image generation API
  /// - **Alibaba**: Uses DashScope's native SSE streaming API (Wan models)
  /// - **Melious**: Uses OpenAI-compatible base64 image generation
  ///
  /// Parameters:
  /// - [prompt]: The text prompt describing the image to generate.
  /// - [model]: The model ID (e.g., 'models/gemini-3-pro-image-preview').
  /// - [provider]: The inference provider configuration.
  /// - [systemMessage]: Optional system instruction for guiding generation.
  /// - [referenceImages]: Optional list of reference images for visual context.
  ///
  /// Returns a [GeneratedImage] containing the image bytes and MIME type.
  /// Throws an exception if the provider doesn't support image generation.
  Future<GeneratedImage> generateImage({
    required String prompt,
    required String model,
    required AiConfigInferenceProvider provider,
    String? systemMessage,
    List<ProcessedReferenceImage>? referenceImages,
    InferenceImpactCollector? impactCollector,
  }) async {
    _domainLogger.log(
      LogDomain.ai,
      'generateImage: model=$model, '
      'provider=${provider.inferenceProviderType.name}, '
      'promptLength=${prompt.length}, '
      'referenceImages=${referenceImages?.length ?? 0}',
      subDomain: _logTag,
    );

    switch (provider.inferenceProviderType) {
      case InferenceProviderType.gemini:
        return _geminiRepository.generateImage(
          prompt: prompt,
          model: model,
          provider: provider,
          systemMessage: systemMessage,
          referenceImages: referenceImages,
        );
      case InferenceProviderType.alibaba:
        // Note: DashScope's Wan model does not support systemMessage.
        // It supports at most one reference image in interleave mode.
        return _dashScopeRepository.generateImage(
          prompt: prompt,
          model: model,
          provider: provider,
          referenceImages: referenceImages,
        );
      case InferenceProviderType.melious:
        return _meliousRepository.generateImage(
          prompt: prompt,
          model: model,
          provider: provider,
          referenceImages: referenceImages,
          impactCollector: impactCollector,
        );
      case InferenceProviderType.anthropic:
      case InferenceProviderType.elevenLabs:
      case InferenceProviderType.genericOpenAi:
      case InferenceProviderType.mistral:
      case InferenceProviderType.nebiusAiStudio:
      case InferenceProviderType.omlx:
      case InferenceProviderType.openAi:
      case InferenceProviderType.openRouter:
      case InferenceProviderType.ollama:
      case InferenceProviderType.voxtral:
      case InferenceProviderType.whisper:
      case InferenceProviderType.sherpa:
      case InferenceProviderType.tinyAsr:
        throw UnsupportedError(
          'Image generation is not supported for '
          '${provider.inferenceProviderType} providers',
        );
    }
  }

  /// Closes HTTP clients held by sub-repositories that this instance owns.
  ///
  /// Ollama/Gemini/DashScope are sourced from their own providers and are
  /// closed by their own `ref.onDispose` hooks.
  void close() {
    _mistralRepository.close();
    _meliousRepository.close();
    _mistralTranscriptionRepository.close();
    _whisperRepository.close();
    _omlxTranscriptionRepository.close();
    _voxtralRepository.close();
    _openAiTranscriptionRepository.close();
  }
}
