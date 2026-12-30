/// Known model configurations for different inference providers.
///
/// This file contains predefined model configurations that are automatically
/// populated when a new inference provider is created. Each model includes
/// its provider-specific ID, capabilities, and a brief description.
///
/// The models are organized by provider:
/// - Gemini: Google's models with multi-modal capabilities
/// - Nebius: High-performance models for text and image tasks
/// - oMLX: Local OpenAI-compatible Qwen, Gemma, and Whisper models served via MLX
/// - Ollama: Local models for text processing
/// - OpenAI: Advanced language and multimodal models
library;

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/util/known_models_data.dart';

export 'package:lotti/features/ai/util/known_models_data.dart';
export 'package:lotti/features/ai/util/known_models_ftue.dart';

/// Represents a known model configuration that can be automatically
/// populated when creating a new inference provider.
class KnownModel {
  const new({
    required this.providerModelId,
    required this.name,
    required this.inputModalities,
    required this.outputModalities,
    required this.isReasoningModel,
    required this.description,
    this.publisher,
    this.supportsFunctionCalling = false,
    this.maxCompletionTokens,
  });

  final String providerModelId;
  final String name;
  final List<Modality> inputModalities;
  final List<Modality> outputModalities;
  final bool isReasoningModel;
  final String description;
  final String? publisher;
  final bool supportsFunctionCalling;
  final int? maxCompletionTokens;

  /// Creates an AiConfigModel from this known model configuration
  AiConfigModel toAiConfigModel({
    required String id,
    required String inferenceProviderId,
  }) {
    return AiConfigModel(
      id: id,
      name: name,
      providerModelId: providerModelId,
      inferenceProviderId: inferenceProviderId,
      createdAt: DateTime.now(),
      inputModalities: inputModalities,
      outputModalities: outputModalities,
      isReasoningModel: isReasoningModel,
      publisher: publisher ?? publisherForCuratedModel(providerModelId),
      supportsFunctionCalling: supportsFunctionCalling,
      description: description,
      maxCompletionTokens: maxCompletionTokens,
    );
  }
}

/// Publisher metadata for curated model IDs, applied when the model row is
/// created. This is deliberately seed/import-time metadata; UI never guesses
/// a publisher from a mutable display name.
String? publisherForCuratedModel(String providerModelId) {
  final id = providerModelId.toLowerCase();
  final modelId = id.split('/').last;
  if (id.contains('gemini') || id.contains('gemma')) return 'Google';
  if (id.contains('qwen') || id.contains('wan')) return 'Alibaba';
  if (id.contains('llama')) return 'Meta';
  if (id.contains('mistral') ||
      id.contains('ministral') ||
      id.contains('voxtral')) {
    return 'Mistral AI';
  }
  if (id.contains('glm')) return 'Zhipu AI';
  if (id.contains('kimi') || id.contains('moonshot')) return 'Moonshot AI';
  if (id.contains('deepseek')) return 'DeepSeek';
  if (id.contains('claude')) return 'Anthropic';
  if (id.contains('minimax')) return 'MiniMax';
  if (id.contains('flux')) return 'Black Forest Labs';
  if (modelId.startsWith('eleven_')) return 'ElevenLabs';
  if (id.contains('whisper') ||
      modelId.startsWith('gpt-') ||
      modelId.startsWith('o1') ||
      modelId.startsWith('o3') ||
      modelId.startsWith('o4')) {
    return 'OpenAI';
  }
  return null;
}

/// The one provider row a Lotti account's AI has, the same on every device,
/// so a synced profile finds it wherever the user is signed in.
const String lottiAiProviderId = 'lotti-account-ai';

/// What a Lotti account may use: Mistral's models, short of the ones the
/// service refuses (see `allowedModels` in its `airequest.go`).
final List<KnownModel> lottiAiModels = [
  for (final model in mistralModels)
    if (_lottiAiModelIds.contains(model.providerModelId)) model,
];

const Set<String> _lottiAiModelIds = {
  mistralDeepseekV41Flash1017ModelId,
  mistralLarge4ModelId,
  mistral5FlashModelId,
  mistral5NanoModelId,
  mistralVoxtralMiniTranscribe3ModelId,
  mistralVoxtralTtsModelId,
};

/// Known models for each inference provider type
final Map<InferenceProviderType, List<KnownModel>> knownModelsByProvider = {
  InferenceProviderType.sherpa: sherpaSpeechModels,
  InferenceProviderType.tinyAsr: tinyAsrSpeechModels,
  InferenceProviderType.alibaba: alibabaModels,
  InferenceProviderType.gemini: geminiModels,
  InferenceProviderType.lotti: lottiAiModels,
  InferenceProviderType.melious: meliousModels,
  InferenceProviderType.mistral: mistralModels,
  InferenceProviderType.nebiusAiStudio: nebiusModels,
  InferenceProviderType.omlx: omlxModels,
  InferenceProviderType.ollama: ollamaModels,
  InferenceProviderType.openAi: openaiModels,
  InferenceProviderType.anthropic: anthropicModels,
  InferenceProviderType.elevenLabs: elevenLabsModels,
  InferenceProviderType.openRouter: openRouterModels,
  InferenceProviderType.whisper: whisperModels,
  InferenceProviderType.voxtral: voxtralModels,
};

/// Canonical Melious.ai model identifiers used by the curated default setup.
///
/// Melious also exposes a live `/models?include_meta=true` catalog. These IDs
/// are the small default set seeded immediately when a Melious provider is
/// added, so transcription and profile slots are usable before browsing the
/// full remote catalog.
const String meliousDeepseekV4ProModelId = 'deepseek-v4-pro';
const String meliousGlm52ModelId = 'glm-5.2';
const String meliousGemma426bA4bModelId = 'gemma-4-26b-a4b';
const String meliousMinimaxM27ModelId = 'minimax-m2.7';
const String meliousMistralSmall4119BInstructModelId =
    'mistral-small-4-119b-instruct';

/// The dated snapshot, not the bare `deepseek-v4-flash` alias.
///
/// Melious lists both, and the alias is not servable: it returns "The model
/// provider encountered an error" on every request, consistently, while the
/// snapshot answers normally. The catalog shipped the alias, so choosing
/// "DeepSeek V4 Flash" in settings could only ever fail.
const String meliousDeepseekV4FlashModelId = 'deepseek-v4-flash-0731';
const String meliousQwen35122BA10BModelId = 'qwen3.5-122b-a10b';

/// Flash candidates with explicitly evaluated task-agent prompt profiles.
const String meliousDeepseekV41FlashModelId = 'deepseek-v4.1-flash';

/// The dated DeepSeek V4.1 Flash snapshot behind the `Melious.ai (Flash)`
/// profile's thinking slot, pinned so the profile keeps the model it was
/// seeded with.
const String meliousDeepseekV41Flash1017ModelId = 'deepseek-v4.1-flash-1017';
const String meliousGlm53FlashModelId = 'glm-5.3-flash';

/// Qwen 3.8 flagships.
///
/// Both reject a chat completion unless `reasoning_effort` is present, and
/// both reject `high`. `MeliousInferenceRepository.resolveReasoningEffort`
/// supplies and clamps it; without that they answer `400` with the misleading
/// "the request was rejected as malformed".
const String meliousQwen38MaxModelId = 'qwen3.8-max';
const String meliousQwen3827BModelId = 'qwen3.8-27b';

const String meliousKimiK3ModelId = 'kimi-k3';
const String meliousVoxtralSmall24B2507ModelId = 'voxtral-small-24b-2507';
const String meliousWhisperLargeV3ModelId = 'whisper-large-v3';
const String meliousWhisperLargeV3TurboModelId = 'whisper-large-v3-turbo';
const String meliousFlux2Klein9BModelId = 'flux-2-klein-9b';

/// Canonical oMLX model identifiers used by the local OpenAI-compatible
/// server profile.
const String omlxQwen36A35bA3bTurboQuantMlx4BitModelId =
    'Qwen3.6-35B-A3B-TurboQuant-MLX-4bit';
const String omlxQwen36A35bA3b4BitModelId = 'Qwen3.6-35B-A3B-4bit';
const String omlxQwen36A35bA3bUdMlx4BitModelId =
    'unsloth/Qwen3.6-35B-A3B-UD-MLX-4bit';
const String omlxQwen36A35bA3bMlx8BitModelId = 'Qwen3.6-35B-A3B-MLX-8bit';
const String omlxGemma426BA4BItQatMlx4BitModelId =
    'gemma-4-26B-A4B-it-QAT-MLX-4bit';
const String omlxRecommendedMultimodalModelId = omlxQwen36A35bA3b4BitModelId;
const String omlxWhisperLargeV3ModelId = 'openai/whisper-large-v3';
const String omlxWhisperLargeV3MlxModelId = 'whisper-large-v3-mlx';
const String omlxWhisperLargeV3TurboModelId = 'whisper-large-v3-turbo';

/// Canonical Mistral model identifiers bound by the `Mistral (EU)` profile and
/// installed by the Mistral FTUE, checked against the live `/v1/models`
/// catalog on 2026-10-31. Each is the pinned `-x-y` release id, not a moving
/// alias, so a seeded profile keeps the model it was seeded with.
///
/// DeepSeek V4.1 Flash is served by Mistral itself, with reasoning and
/// vision, so one model covers the thinking and image-recognition slots.
const String mistralDeepseekV41Flash1017ModelId = 'deepseek-v4-1-flash-1017';
const String mistralLarge4ModelId = 'mistral-large-4-0';

/// Mistral 5 Nano (95B, 7B active) and Flash (422B, 24B active), previews
/// announced 2026-12-17, pinned release ids from the live catalog on
/// 2026-12-18. Curated but not bound by any profile.
const String mistral5NanoModelId = 'mistral-5-0-nano';
const String mistral5FlashModelId = 'mistral-5-0-flash';
const String mistralVoxtralMiniTranscribe3ModelId =
    'voxtral-mini-transcribe-3-0';

/// The Mistral profile's read-aloud model. Mistral documents no `-latest`
/// alias for it, so the release id is pinned.
const String mistralVoxtralTtsModelId = 'voxtral-mini-tts-3-0';

/// ElevenLabs' read-aloud models: v4 Turbo, the expressive v4 voice at
/// real-time speed (its first audio 130–200 ms after the request when
/// streamed, measured 2026-11-14 with `tool/benchmarks/tts_latency.dart`);
/// the API's default, the most natural of the v2 voices; and the
/// low-latency one at half the price. `eleven_v3` is not curated: it takes
/// 5,000 characters per request, and a long report is sent whole, so it
/// would fail where these (10k, 10k and 40k) do not; it also starts about
/// three times later than v4 Turbo. It and `eleven_v4` can still be added by hand.
const String elevenLabsV4TurboModelId = 'eleven_v4_turbo';
const String elevenLabsMultilingualV2ModelId = 'eleven_multilingual_v2';
const String elevenLabsFlashV25ModelId = 'eleven_flash_v2_5';

/// Whether [providerModelId] identifies Mistral's dedicated OCR endpoint.
bool isMistralOcrModelId(String providerModelId) =>
    providerModelId.trim().toLowerCase().startsWith('mistral-ocr');

/// Mistral models that take `reasoning_effort` on chat completions, as listed
/// in Mistral's reasoning docs on 2026-10-28; other Mistral models are not
/// documented to take the parameter. Each accepts only some values, see
/// [mistralGradedReasoningModelIds]. DeepSeek V4.1 Flash takes `none` and
/// `high` (probed 2026-12-17) and does not reason unless asked.
const Set<String> mistralAdjustableReasoningModelIds = {
  'mistral-small-latest',
  'mistral-medium-3-5',
  mistralLarge4ModelId,
  mistralDeepseekV41Flash1017ModelId,
  ...mistralAlwaysReasoningModelIds,
};

/// The [mistralAdjustableReasoningModelIds] that always reason: Mistral 5
/// Nano and Flash, by pinned id or alias. Probed on the live API on
/// 2026-12-18, they take `reasoning_effort` `low`, `high` and `max` (`none`,
/// `minimal` and `medium` are a 400), and any temperature but 1.0 is a 400
/// ("temperature is controlled by reasoning_effort").
const Set<String> mistralAlwaysReasoningModelIds = {
  mistral5NanoModelId,
  mistral5FlashModelId,
  'mistral-5-nano',
  'mistral-5-flash',
};

/// The [mistralAdjustableReasoningModelIds] that take graded effort (`low`,
/// `medium`, `high`) instead of the others' `none` and `high`. Probed on the
/// live API on 2026-10-31: Large 4 answers `none` and `minimal` with a 400,
/// and Small and Medium answer `low` and `medium` with one.
const Set<String> mistralGradedReasoningModelIds = {mistralLarge4ModelId};

/// Whether [providerModelId] is a Mistral model with adjustable reasoning.
/// Whether [providerModelId] is one of [mistralAlwaysReasoningModelIds],
/// whose lowest effort still reasons.
bool isMistralAlwaysReasoningModelId(String providerModelId) =>
    mistralAlwaysReasoningModelIds.contains(
      providerModelId.trim().toLowerCase(),
    );

bool isMistralAdjustableReasoningModelId(String providerModelId) =>
    mistralAdjustableReasoningModelIds.contains(
      providerModelId.trim().toLowerCase(),
    );

/// Whether [providerModelId] is DeepSeek V4.1 Flash on Melious: the alias or
/// a dated snapshot such as `deepseek-v4.1-flash-1017`. Melious lets it
/// reason on every turn unless `reasoning_effort` says `none`, which made a
/// task-agent wake three to five times slower than on Mistral.
bool isMeliousDeepseekV41FlashModelId(String providerModelId) =>
    providerModelId.trim().toLowerCase().startsWith(
      meliousDeepseekV41FlashModelId,
    );

/// Whether [providerModelId] takes graded `reasoning_effort`, see
/// [mistralGradedReasoningModelIds].
bool isMistralGradedReasoningModelId(String providerModelId) =>
    mistralGradedReasoningModelIds.contains(
      providerModelId.trim().toLowerCase(),
    );

/// The temperature to send Mistral for [providerModelId]: [temperature], or
/// null to leave it out and take the server's default.
///
/// The [mistralGradedReasoningModelIds] always reason (they refuse
/// `reasoning_effort: none`), and the API refuses greedy sampling while a
/// model reasons: temperature 0 on Large 4 is an HTTP 400
/// `invalid_request_greedy_sampling` (code 3054), seen live on 2026-11-02.
/// So 0 is left out for them; any other value goes through. The
/// [mistralAlwaysReasoningModelIds] refuse every temperature but 1.0, so
/// theirs is always left out.
double? mistralRequestTemperature(
  String providerModelId,
  double? temperature,
) =>
    isMistralAlwaysReasoningModelId(providerModelId) ||
        (temperature == 0 && isMistralGradedReasoningModelId(providerModelId))
    ? null
    : temperature;

/// Whether [model] can receive instruction-following chat requests.
///
/// Mistral OCR models advertise text and image modalities, but they accept
/// documents on `/v1/ocr` rather than prompts on `/v1/chat/completions`.
bool supportsChatCompletions({
  required AiConfigModel model,
  required AiConfigInferenceProvider? provider,
}) {
  return provider?.inferenceProviderType != InferenceProviderType.mistral ||
      !isMistralOcrModelId(model.providerModelId);
}

/// Whether [model] can receive images as part of a chat request.
bool supportsChatImageInput({
  required AiConfigModel model,
  required AiConfigInferenceProvider? provider,
}) {
  return model.inputModalities.contains(Modality.image) &&
      supportsChatCompletions(model: model, provider: provider);
}

/// Generates a unique model ID based on provider ID and model ID
String generateModelId(String inferenceProviderId, String providerModelId) {
  // Create a deterministic ID by combining provider and model IDs
  final combined = '${inferenceProviderId}_$providerModelId';
  // Replace problematic characters for IDs
  return combined.replaceAll(RegExp(r'[/:\-.]'), '_').toLowerCase();
}
