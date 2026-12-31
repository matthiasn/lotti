import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/ai_response_type.dart';

part 'ai_config.freezed.dart';
part 'ai_config.g.dart';

/// The vendor / backend an [AiConfigInferenceProvider] talks to.
///
/// Drives request shaping (auth, base URL defaults, payload quirks), the
/// provider picker chrome, and FTUE presets. Most entries are OpenAI-compatible
/// cloud APIs; [ollama] and [omlx] connect to local services, and
/// [elevenLabs] only speaks — its models fill a profile's read-aloud slot.
/// [lotti] is the AI that comes with a Lotti account: it speaks Mistral's API
/// ([InferenceProviderTypeApi.speaksMistral]), and its credential is this
/// device's sign-in, which never leaves the device.
/// The value is persisted as the enum name, so order can change freely but
/// names must not.
enum InferenceProviderType {
  alibaba,
  anthropic,
  elevenLabs,
  gemini,
  genericOpenAi,
  lotti,
  melious,
  mistral,
  nebiusAiStudio,
  omlx,
  openAi,
  openRouter,
  ollama,
  voxtral,
  whisper,
  sherpa,
  tinyAsr;

  /// Whether this provider is an engine inside the app: it has no server and
  /// no key, only transcribes, and works on a device once its model files
  /// were downloaded there.
  bool get isEmbedded => this == sherpa || this == tinyAsr;
}

/// The API a provider type is called through.
extension InferenceProviderTypeApi on InferenceProviderType {
  /// Whether requests take the shape of Mistral's API: Mistral itself, and
  /// the Lotti account's AI, which passes them on to it.
  bool get speaksMistral =>
      this == InferenceProviderType.mistral ||
      this == InferenceProviderType.lotti;
}

/// A kind of content a model can take as input or emit as output.
///
/// Stored on [AiConfigModel] as `inputModalities` / `outputModalities` and
/// used to match models to skills (e.g. a transcription skill needs an
/// audio-input, text-output model) and to render capability chips.
enum Modality {
  text,
  audio,
  image,
}

/// User-facing reasoning effort levels for Gemini model rows.
///
/// Gemini 3 accepts these values directly as `thinkingLevel`; non-Gemini-3
/// request builders map them to the closest `thinkingBudget` value.
enum GeminiThinkingMode {
  minimal,
  low,
  medium,
  high,
}

/// The model slots of an inference profile that carry a thinking level of
/// their own, see `AiConfigInferenceProfile.thinkingLevels`.
enum ProfileThinkingSlot {
  thinking,
  chat,
  thinkingHighEnd,
  imageRecognition,
  audioPostProcessing,
}

/// Defines the types of additional input data a prompt might require.
enum InputDataType {
  task,
  tasksList,
  audioFiles,
  images,
}

@Freezed(toStringOverride: false)
sealed class AiConfig with _$AiConfig {
  const factory inferenceProvider({
    required String id,
    required String baseUrl,

    /// Credential is included in E2EE sync JSON, but stripped by the local
    /// database writer before persistence.
    required String apiKey,
    required String name,
    required DateTime createdAt,
    required InferenceProviderType inferenceProviderType,

    /// Local secure-storage reference. This identifier is harmless to sync.
    String? apiKeyStorageKey,
    DateTime? updatedAt,
    String? description,

    /// When set, the user deleted this config. The row is kept so the deletion
    /// replicates through the normal config sync path — a hard delete would
    /// leave every peer free to re-seed a bundled default it never saw removed
    /// — and so the seeding passes can tell "deleted" apart from "missing".
    /// Reads hide these rows unless a caller explicitly asks for them.
    DateTime? deletedAt,

    /// The user removed the key in this very version. A received provider
    /// without a key otherwise keeps the key the receiving device holds,
    /// because an empty key on the wire usually means the sender's keychain
    /// read came back empty; with this set, the receiver removes its key too.
    /// A version written with a key clears it again.
    @Default(false) bool apiKeyCleared,

    /// The user wants to be told when this provider lists a model it did not
    /// list before. The choice is part of the provider and travels with it;
    /// which models each device has seen, and what it shows as new, does not.
    @Default(false) bool watchNewModels,
  }) = AiConfigInferenceProvider;

  const factory model({
    required String id,
    required String name,
    required String providerModelId,
    required String inferenceProviderId,
    required DateTime createdAt,
    required List<Modality> inputModalities,
    required List<Modality> outputModalities,
    required bool isReasoningModel,

    /// Structured model publisher/developer identity (for example Google,
    /// Meta, Alibaba, Zhipu, or Mistral). Null when the catalog cannot provide
    /// this authoritatively; UI must not infer it from an arbitrary name.
    String? publisher,
    @Default(false) bool supportsFunctionCalling,
    @Default(GeminiThinkingMode.low) GeminiThinkingMode geminiThinkingMode,
    DateTime? updatedAt,
    String? description,
    int? maxCompletionTokens,

    /// When set, the user deleted this config. The row is kept so the deletion
    /// replicates through the normal config sync path — a hard delete would
    /// leave every peer free to re-seed a bundled default it never saw removed
    /// — and so the seeding passes can tell "deleted" apart from "missing".
    /// Reads hide these rows unless a caller explicitly asks for them.
    DateTime? deletedAt,
  }) = AiConfigModel;

  const factory prompt({
    required String id,
    required String name,
    required String systemMessage,
    required String userMessage,
    required String defaultModelId,
    required List<String> modelIds,
    required DateTime createdAt,
    required bool useReasoning,
    required List<InputDataType> requiredInputData,
    required AiResponseType aiResponseType,
    String? comment,
    DateTime? updatedAt,
    String? description,
    Map<String, String>? defaultVariables,
    String? category,
    @Default(false) bool archived,
    @Default(false) bool trackPreconfigured,
    String? preconfiguredPromptId,

    /// When set, the user deleted this config. The row is kept so the deletion
    /// replicates through the normal config sync path — a hard delete would
    /// leave every peer free to re-seed a bundled default it never saw removed
    /// — and so the seeding passes can tell "deleted" apart from "missing".
    /// Reads hide these rows unless a caller explicitly asks for them.
    DateTime? deletedAt,
  }) = AiConfigPrompt;

  /// Inference profile — named bundle of model assignments per capability slot.
  ///
  /// Each slot stores an `AiConfigModel.id` for new writes so profiles can
  /// target a specific saved model row even when multiple rows share the same
  /// provider-native `providerModelId` but differ in settings.
  ///
  /// Legacy profiles may still carry provider-native model ids. Runtime
  /// resolution first treats a slot as `AiConfigModel.id`, then falls back to
  /// the legacy `providerModelId → AiConfigModel → AiConfigInferenceProvider`
  /// chain.
  const factory inferenceProfile({
    required String id,
    required String name,
    required DateTime createdAt,

    /// Model config id for agentic thinking (tool calling, reasoning).
    required String thinkingModelId,

    /// Optional model config id for interactive query chat. When unset,
    /// chat uses the agent's resolved thinking model.
    String? chatModelId,

    /// Model config id for high-end thinking tasks (e.g. coding prompt
    /// generation) where quality matters more than speed/cost.
    /// Falls back to the regular thinking model when not set.
    String? thinkingHighEndModelId,

    /// Model config id for image recognition / vision tasks.
    String? imageRecognitionModelId,

    /// Model config id for audio transcription.
    String? transcriptionModelId,

    /// Optional model config id for audio post-processing: the step after a
    /// transcription that corrects the transcript against the speech
    /// dictionary and writes the recording's one-liner, TLDR and summary.
    /// When unset, the step runs on the thinking model.
    String? audioPostProcessingModelId,

    /// Optional model config id for speech synthesis: the cloud voice, such
    /// as Voxtral TTS, that reads summaries and answers aloud. When unset,
    /// read-aloud uses the on-device voice.
    String? speechModelId,

    /// Model config id for image generation.
    String? imageGenerationModelId,

    /// Whether this is a system-seeded default (non-deletable).
    @Default(false) bool isDefault,

    /// Whether this profile requires a desktop environment (e.g. Ollama).
    @Default(false) bool desktopOnly,

    /// Version of the bundled seed defaults already applied to this profile.
    ///
    /// Persisting the generation makes default migrations one-shot. Once a
    /// profile has been migrated, later user changes to its model slots are
    /// never mistaken for an older bundled default on startup.
    @Default(0) int seedGeneration,

    /// Skills assigned to this profile.
    @Default([]) List<SkillAssignment> skillAssignments,

    /// How hard each slot's model thinks in this profile, so one model row
    /// can think in one profile and answer straight away in another. A slot
    /// without an entry keeps its model row's saved level.
    @Default(<ProfileThinkingSlot, GeminiThinkingMode>{})
    Map<ProfileThinkingSlot, GeminiThinkingMode> thinkingLevels,

    /// Vector-clock host UUID of the device this profile is pinned to.
    ///
    /// When set, the auto-trigger pipeline runs this profile's inference only
    /// on the device whose `VectorClockService.getHost()` matches. Other
    /// devices receiving a synced audio entry that references this profile
    /// skip auto-triggering — preventing duplicate inference races between
    /// multiple capable desktops.
    ///
    /// Null means "no pin" — the auto-trigger does not claim entries for this
    /// profile on any device. Manual inference is unaffected.
    String? pinnedHostId,
    DateTime? updatedAt,
    String? description,

    /// When set, the user deleted this config. The row is kept so the deletion
    /// replicates through the normal config sync path — a hard delete would
    /// leave every peer free to re-seed a bundled default it never saw removed
    /// — and so the seeding passes can tell "deleted" apart from "missing".
    /// Reads hide these rows unless a caller explicitly asks for them.
    DateTime? deletedAt,
  }) = AiConfigInferenceProfile;

  /// A skill — a named capability (e.g. transcription, image analysis) that
  /// defines how to perform a specific AI task, decoupled from which model
  /// to use. The model is assigned by the profile's model slot matching the
  /// skill's type.
  const factory skill({
    required String id,
    required String name,
    required DateTime createdAt,
    required SkillType skillType,
    required List<Modality> requiredInputModalities,

    /// User-editable prose instructions for the system role.
    /// Does NOT contain placeholders — the prompt builder wraps these
    /// with the appropriate context based on `skillType` and
    /// `contextPolicy` at runtime.
    required String systemInstructions,

    /// User-editable prose instructions for the user message.
    /// Same rule: no placeholders, prompt builder handles injection.
    required String userInstructions,

    /// How much task context the prompt builder should inject.
    @Default(ContextPolicy.none) ContextPolicy contextPolicy,

    /// Whether this is a system-seeded skill (non-deletable).
    @Default(false) bool isPreconfigured,

    /// Whether the skill uses reasoning/extended thinking.
    @Default(false) bool useReasoning,
    DateTime? updatedAt,
    String? description,

    /// The model a document skill writes with, an `AiConfigModel.id`; null
    /// uses the task's profile. An older client drops it when it re-saves the
    /// skill, which then falls back to the profile (ADR 0186).
    String? preferredModelId,

    /// When set, the user deleted this config. The row is kept so the deletion
    /// replicates through the normal config sync path — a hard delete would
    /// leave every peer free to re-seed a bundled default it never saw removed
    /// — and so the seeding passes can tell "deleted" apart from "missing".
    /// Reads hide these rows unless a caller explicitly asks for them.
    DateTime? deletedAt,
  }) = AiConfigSkill;

  factory fromJson(Map<String, dynamic> json) => _$AiConfigFromJson(json);
}

/// Discriminator for the [AiConfig] sealed union, one value per factory
/// constructor. Used as the persisted row type and as the filter key when
/// querying configs by kind (see `AiConfigRepository.getConfigsByType`).
enum AiConfigType {
  inferenceProvider,
  prompt,
  model,
  inferenceProfile,
  skill,
}
