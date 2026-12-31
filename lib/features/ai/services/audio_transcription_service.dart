import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_enums.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_transcription_repository.dart';
import 'package:lotti/features/ai/repository/tool_call_accumulator.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/skills/recording_summary_tool.dart';
import 'package:lotti/features/ai/skills/transcript_correction_tool.dart';
import 'package:lotti/features/ai/skills/transcript_name_correction_tool.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/speech_dictionary/domain/speech_dictionary_terms.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart' show journalDbProvider;
import 'package:lotti/utils/transcript_term_corrector.dart';
import 'package:openai_dart/openai_dart.dart';

const _kDefaultAudioModel = 'gemini-2.5-flash';

const _kTranscriptionPrompt = 'Transcribe the audio to natural text.';

/// Whether a failed attributed transcription definitely published its single
/// provider interaction or has an uncertain publication outcome.
enum TranscriptionEvidenceState { recorded, uncertain }

/// Failure from an attributed provider call with explicit evidence state.
class AttributedTranscriptionException implements Exception {
  const new({
    required this.cause,
    required this.evidenceState,
  });

  final Object cause;
  final TranscriptionEvidenceState evidenceState;

  @override
  String toString() => cause.toString();
}

class _ProviderTranscriptionFailure implements Exception {
  const new(this.cause);

  final Object cause;
}

/// Service that transcribes a local audio file to text using the
/// configured inference provider and selected audio-capable model.
///
/// It serves the callers that take the words back rather than leaving them
/// on a recording — Daily OS capture, onboarding, chat voice input — so the
/// speech dictionary reaches them here: its terms are sent to the engine as
/// a vocabulary hint, and [proposeCorrections] says where the words may have
/// been misheard. The words themselves always come back as heard: the user
/// decides on each proposal.
class AudioTranscriptionService {
  /// Creates an [AudioTranscriptionService] backed by Riverpod [Ref].
  new(this.ref);

  final Ref ref;

  /// Records each provider call this service makes, when the ledger runs.
  AiInteractionCapture? get _capture =>
      getIt.isRegistered<AiInteractionCapture>()
      ? getIt<AiInteractionCapture>()
      : null;

  /// The speech dictionary entries that reach [categoryId], led by the
  /// names of the people filed there ([withCategoryPeople]) — with no
  /// category, the entries that apply to every category. Empty when the
  /// dictionary cannot be read: it improves the words, and must never cost
  /// them.
  Future<List<SpeechDictionaryEntry>> _dictionaryEntries(
    String? categoryId,
  ) async {
    try {
      final db = ref.read(journalDbProvider);
      return await withCategoryPeople(
        entriesForCategory(
          await db.getAllSpeechDictionaryEntries(),
          categoryId,
        ),
        journalDb: db,
        categoryId: categoryId,
      );
    } catch (_) {
      return const [];
    }
  }

  /// The names of the user's categories, which words spoken to the app name
  /// more than any others — "overdue in Lotti" — and no engine knows: every
  /// live, active one that is not private, as a private name is never sent
  /// to an engine as a hint. Empty when they cannot be read, as the
  /// dictionary is.
  Future<List<String>> _categoryNames() async {
    try {
      return [
        for (final category
            in await ref.read(journalDbProvider).getAllCategories())
          if (category.active &&
              !category.private &&
              category.deletedAt == null)
            category.name,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Transcribes audio from a local file at [filePath] to natural text.
  ///
  /// Returns the full transcription as a single concatenated string by
  /// consuming [transcribeStream]. Tests rely on this convenience entry
  /// point; UI code uses the streaming variant directly.
  Future<String> transcribe(
    String filePath, {
    List<String> knownTerms = const [],
    String? dictionaryCategoryId,
    AiAttributionSession? attributionSession,
    bool terminalizeAttributionFailure = true,
    ({AiConfigInferenceProvider provider, AiConfigModel model})? target,
  }) => transcribeStream(
    filePath,
    knownTerms: knownTerms,
    dictionaryCategoryId: dictionaryCategoryId,
    attributionSession: attributionSession,
    terminalizeAttributionFailure: terminalizeAttributionFailure,
    target: target,
  ).join();

  /// The provider and model a request without an explicit target runs on.
  ///
  /// Deterministic for one configuration, so a caller that let a request
  /// discover its model can ask afterwards which kind of engine heard the
  /// words. Throws when no audio-capable model can be used.
  Future<({AiConfigInferenceProvider provider, AiConfigModel model})>
  discoverTarget() async {
    final aiRepo = ref.read(aiConfigRepositoryProvider);
    // Fetch models and providers in parallel to reduce I/O latency
    final modelsFuture = aiRepo.getConfigsByType(AiConfigType.model);
    final providersFuture = aiRepo.getConfigsByType(
      AiConfigType.inferenceProvider,
    );
    final models = await modelsFuture;
    final providers = await providersFuture;

    // Find all audio-capable models, excluding realtime-only models —
    // they require WebSocket streaming, which this app does not use.
    final allProviders = providers.whereType<AiConfigInferenceProvider>();
    final audioModels = models
        .whereType<AiConfigModel>()
        .where(
          (m) => m.inputModalities.contains(Modality.audio),
        )
        .where((m) {
          final candidate = allProviders
              .where((p) => p.id == m.inferenceProviderId)
              .firstOrNull;
          if (candidate == null) return true; // keep orphans, fail later
          // The account's AI stays listed while signed out, so its models
          // come and go with the sign-in rather than with their rows.
          if (candidate.inferenceProviderType == InferenceProviderType.lotti &&
              !candidate.isUsable) {
            return false;
          }
          return !(candidate.inferenceProviderType ==
                  InferenceProviderType.mistral &&
              isRealtimeOnlyTranscriptionModel(m.providerModelId));
        })
        .toList();

    for (final candidate in audioModels.toList()) {
      final candidateProvider = allProviders.firstWhereOrNull(
        (provider) => provider.id == candidate.inferenceProviderId,
      );
      if (candidateProvider != null &&
          !await ref.read(speechModelRunsHereProvider)(
            candidateProvider.inferenceProviderType,
            candidate.providerModelId,
          )) {
        audioModels.remove(candidate);
      }
    }
    if (audioModels.isEmpty) {
      throw Exception('No audio-capable models configured');
    }

    // Among TinyASR's languages, the one its profile was set to.
    final tinyAsrProfile = audioModels.length > 1
        ? await aiRepo.getConfigById(profileTinyAsrId)
        : null;
    final model = _selectBatchAudioModel(
      audioModels,
      allProviders,
      tinyAsrChoice: tinyAsrProfile is AiConfigInferenceProfile
          ? tinyAsrProfile.transcriptionModelId
          : null,
    );
    return (
      provider: allProviders.firstWhere(
        (p) => p.id == model.inferenceProviderId,
        orElse: () => throw Exception('Provider not found for audio model'),
      ),
      model: model,
    );
  }

  /// Transcribes audio from a local file at [filePath] with streaming output.
  ///
  /// Yields each transcribed chunk as it's received from the inference provider,
  /// allowing the UI to display progressive transcription results.
  ///
  /// For providers that support chunk-by-chunk streaming (like Voxtral),
  /// each yield represents a portion of the audio (e.g., 60-second segments).
  /// For other providers, the entire transcription may come as a single chunk.
  ///
  /// [knownTerms] — words the caller expects — and the names of the user's
  /// categories ([_categoryNames]) lead the speech dictionary
  /// entries that reach [dictionaryCategoryId] (with none, those that apply
  /// to every category). Together they are the engine's vocabulary hint; the
  /// words are yielded as the engine heard them. [onSegments] receives when
  /// each part was spoken, from a provider that says so.
  Stream<String> transcribeStream(
    String filePath, {
    List<String> knownTerms = const [],
    String? dictionaryCategoryId,
    AiAttributionSession? attributionSession,
    bool terminalizeAttributionFailure = true,
    ({AiConfigInferenceProvider provider, AiConfigModel model})? target,
    void Function(List<AudioTimedSegment>)? onSegments,
  }) async* {
    // An explicit target (e.g. the caller's inference-profile transcription
    // slot) skips discovery entirely.
    final (:provider, :model) = target ?? await discoverTarget();

    final bytes = await File(filePath).readAsBytes();
    final audioBase64 = base64Encode(bytes);
    final (entries, categoryNames) = await (
      _dictionaryEntries(dictionaryCategoryId),
      _categoryNames(),
    ).wait;
    // The category names lead the dictionary, so a provider's cap on the
    // hint never drops one.
    final speechDictionaryTerms = mergeSpeechTerms(
      [...knownTerms, ...categoryNames],
      [for (final entry in entries) entry.term],
    );

    final cloud = ref.read(cloudInferenceRepositoryProvider);
    final impactCollector =
        provider.inferenceProviderType == InferenceProviderType.melious
        ? InferenceImpactCollector()
        : null;
    final useGeminiThinkingMode =
        provider.inferenceProviderType == InferenceProviderType.gemini &&
        GeminiThinkingConfig.isGemini3(model.providerModelId);
    Stream<ChatStreamEvent> invoke() async* {
      var receivedTranscript = false;
      try {
        await for (final chunk in cloud.generateWithAudio(
          _kTranscriptionPrompt,
          model: model.providerModelId,
          audioBase64: audioBase64,
          baseUrl: provider.baseUrl,
          apiKey: provider.apiKey,
          provider: provider,
          maxCompletionTokens: model.maxCompletionTokens,
          speechDictionaryTerms: speechDictionaryTerms,
          geminiThinkingMode: useGeminiThinkingMode
              ? model.geminiThinkingMode
              : null,
          impactCollector: impactCollector,
          onSegments: onSegments,
        )) {
          final content = chunk.textDelta ?? '';
          if (content.trim().isNotEmpty) {
            receivedTranscript = true;
          }
          yield chunk;
        }
        if (!receivedTranscript) {
          throw TranscriptionException(
            '${provider.name} returned no transcript for '
            '${model.providerModelId}. The request completed without any text.',
            provider: provider.name,
          );
        }
      } catch (error) {
        throw _ProviderTranscriptionFailure(error);
      }
    }

    final capture = _capture;
    final stream = capture == null
        ? invoke()
        : capture.captureStream(
            workType: AiWorkType.audioTranscription,
            interactionKind: AiInteractionKind.audioTranscription,
            responseType: AiConsumptionResponseType.audioTranscription,
            providerType: provider.inferenceProviderType,
            modelId: model.providerModelId,
            requestText: '$_kTranscriptionPrompt|audioBytes:${bytes.length}',
            invoke: invoke,
            responseText: (chunk) => chunk.textDelta ?? '',
            usageForChunk: (chunk) {
              final usage = chunk.usage;
              if (usage == null) return null;
              return AiCapturedUsage(
                inputTokens: usage.promptTokens,
                outputTokens: usage.completionTokens,
                cachedInputTokens: usage.promptTokensDetails?.cachedTokens,
                thoughtsTokens: usage.completionTokensDetails?.reasoningTokens,
                totalTokens: usage.totalTokens,
              );
            },
            impact: () => impactCollector?.impact,
            existingSession: attributionSession,
            terminalizeSuccess: attributionSession == null,
            terminalizeFailure: terminalizeAttributionFailure,
            taskId: attributionSession?.taskId,
            categoryId: attributionSession?.categoryId,
          );

    try {
      await for (final chunk in stream) {
        final content = chunk.textDelta ?? '';
        if (content.isNotEmpty) yield content;
      }
    } on _ProviderTranscriptionFailure catch (failure) {
      if (capture == null) {
        final cause = failure.cause;
        if (cause is StateError) throw cause;
        if (cause is Exception) throw cause;
        throw Exception(cause.toString());
      }
      throw AttributedTranscriptionException(
        cause: failure.cause,
        evidenceState: TranscriptionEvidenceState.recorded,
      );
    } catch (error) {
      throw AttributedTranscriptionException(
        cause: error,
        evidenceState: TranscriptionEvidenceState.uncertain,
      );
    }
  }

  /// The corrections proposed for [transcript], for the user to decide on:
  /// words that sound and are spelled like one of the terms
  /// [transcribeStream] hinted ([proposeTermCorrections]), and, with a
  /// [target] — a model that can call tools — what one pinned tool call
  /// reports misheard.
  ///
  /// The entries are those that reach [dictionaryCategoryId] (with none,
  /// those that apply to every category). The model reports quoted edits
  /// ([proposeRecordingCorrections]), never a rewritten text. A call that
  /// fails proposes nothing: a correction improves the words, and must never
  /// cost them.
  ///
  /// With [attributionSession] — the transcription's own — the call is
  /// recorded as part of that work, on its task and category, and left for
  /// the caller to finalize with the transcript; its cost then sits beside
  /// the transcription's instead of in a work item of its own.
  Future<List<TranscriptCorrection>> proposeCorrections(
    String transcript, {
    ({AiConfigInferenceProvider provider, AiConfigModel model})? target,
    String? dictionaryCategoryId,
    AiAttributionSession? attributionSession,
  }) async {
    if (transcript.trim().isEmpty) return const [];
    final (entries, categoryNames) = await (
      _dictionaryEntries(dictionaryCategoryId),
      _categoryNames(),
    ).wait;
    final bySound = proposeTermCorrections(
      transcript,
      mergeSpeechTerms(categoryNames, [for (final e in entries) e.term]),
    );
    if (target == null || entries.isEmpty) return bySound;

    final messages = transcriptCorrectionMessages(
      transcript: transcript,
      entries: entries,
    );
    final modelId = target.model.providerModelId;
    final provider = target.provider;
    final impactCollector =
        provider.inferenceProviderType == InferenceProviderType.melious
        ? InferenceImpactCollector()
        : null;
    Stream<ChatStreamEvent> invoke() => ref
        .read(cloudInferenceRepositoryProvider)
        .generate(
          messages.user,
          model: modelId,
          temperature: null,
          baseUrl: provider.baseUrl,
          apiKey: provider.apiKey,
          provider: provider,
          systemMessage: messages.system,
          tools: const [transcriptCorrectionTool],
          toolChoice: transcriptCorrectionToolChoiceFor(modelId),
          impactCollector: impactCollector,
        );
    final capture = _capture;
    try {
      final chunks =
          await (capture == null
                  ? invoke()
                  : capture.captureStream(
                      workType: AiWorkType.audioTranscription,
                      interactionKind: AiInteractionKind.textGeneration,
                      responseType:
                          AiConsumptionResponseType.audioTranscription,
                      providerType: provider.inferenceProviderType,
                      modelId: modelId,
                      requestText: '${messages.system}\n${messages.user}',
                      invoke: invoke,
                      responseText: (chunk) => [
                        for (final call
                            in chunk.firstChoice?.delta.toolCalls ??
                                const <ToolCallDelta>[])
                          call.function?.arguments ?? '',
                      ].join(),
                      usageForChunk: (chunk) => switch (chunk.usage) {
                        final usage? => AiCapturedUsage(
                          inputTokens: usage.promptTokens,
                          outputTokens: usage.completionTokens,
                          totalTokens: usage.totalTokens,
                        ),
                        null => null,
                      },
                      impact: () => impactCollector?.impact,
                      existingSession: attributionSession,
                      terminalizeSuccess: attributionSession == null,
                      terminalizeFailure: attributionSession == null,
                      taskId: attributionSession?.taskId,
                      categoryId: attributionSession?.categoryId,
                    ))
              .toList();
      return mergeCorrections(
        bySound,
        proposeRecordingCorrections(
          transcript,
          parseTranscriptNameCorrections(
            _toolCallsOf(chunks),
            toolName: transcriptCorrectionToolName,
          ),
          entries,
        ),
      );
    } catch (_) {
      return bySound;
    }
  }
}

/// The tool calls [chunks] stream, reassembled — a provider sends one call's
/// arguments across many chunks.
List<ToolCall> _toolCallsOf(
  List<ChatStreamEvent> chunks,
) {
  final accumulator = ToolCallAccumulator();
  for (final chunk in chunks) {
    accumulator.processChunk(chunk.firstChoice?.delta);
  }
  return accumulator.toToolCalls();
}

AiConfigModel _selectBatchAudioModel(
  List<AiConfigModel> candidates,
  Iterable<AiConfigInferenceProvider> providers, {
  required String? tinyAsrChoice,
}) {
  final providersById = {
    for (final provider in providers) provider.id: provider,
  };
  // What the user set up themself goes first: signing in to an account must not
  // move their recordings to another service. One without its key, as after
  // syncing to a new device, can't take them, so the account's AI does.
  final working = candidates
      .where(
        (model) => providersById[model.inferenceProviderId]?.isUsable ?? false,
      )
      .toList();
  final own = working
      .where(
        (model) =>
            providersById[model.inferenceProviderId]?.inferenceProviderType !=
            InferenceProviderType.lotti,
      )
      .toList();
  final audioModels = own.isNotEmpty
      ? own
      : working.isNotEmpty
      ? working
      : candidates;

  bool hasProviderType(AiConfigModel model, InferenceProviderType type) {
    return providersById[model.inferenceProviderId]?.inferenceProviderType ==
        type;
  }

  bool speaksMistral(AiConfigModel model) =>
      providersById[model.inferenceProviderId]
          ?.inferenceProviderType
          .speaksMistral ??
      false;

  final embedded =
      audioModels
          .where(
            (model) => hasProviderType(model, InferenceProviderType.sherpa),
          )
          .toList()
        ..sort((left, right) => left.name.compareTo(right.name));
  if (embedded.isNotEmpty) return embedded.first;

  // TinyASR writes down whatever it hears in one language. Nobody chose it
  // here, so any model that recognizes the language spoken goes first.
  final multilingual = audioModels
      .whereNot(
        (model) => hasProviderType(model, InferenceProviderType.tinyAsr),
      )
      .toList();
  if (multilingual.isEmpty) {
    return audioModels.firstWhereOrNull(
          (model) =>
              model.id == tinyAsrChoice ||
              model.providerModelId == tinyAsrChoice,
        ) ??
        audioModels.first;
  }

  final mistralChatAudio = multilingual.firstWhereOrNull(
    (model) =>
        speaksMistral(model) &&
        MistralInferenceRepository.isMistralChatAudioModel(
          model.providerModelId,
        ),
  );
  if (mistralChatAudio != null) {
    return mistralChatAudio;
  }

  final mistralTranscription = multilingual.firstWhereOrNull(
    (model) =>
        speaksMistral(model) &&
        MistralTranscriptionRepository.isMistralTranscriptionModel(
          model.providerModelId,
        ),
  );
  if (mistralTranscription != null) {
    return mistralTranscription;
  }

  final mistralBatch = multilingual.firstWhereOrNull(
    speaksMistral,
  );
  if (mistralBatch != null) {
    return mistralBatch;
  }

  // Discovery must agree with the seeded Melious profile default, which
  // transcribes with Whisper Large v3 through `/audio/transcriptions` since
  // seed generation 2. Surfaces without an explicit target — onboarding's
  // first capture, Daily OS capture before a planner profile is bound — land
  // here, and preferring the Voxtral chat path would put them on the very
  // model the profile moved off.
  final meliousWhisperDefault = multilingual.firstWhereOrNull(
    (model) =>
        hasProviderType(model, InferenceProviderType.melious) &&
        model.providerModelId == meliousWhisperLargeV3ModelId,
  );
  if (meliousWhisperDefault != null) {
    return meliousWhisperDefault;
  }

  final meliousTranscription = multilingual.firstWhereOrNull(
    (model) =>
        hasProviderType(model, InferenceProviderType.melious) &&
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          model.providerModelId,
        ),
  );
  if (meliousTranscription != null) {
    return meliousTranscription;
  }

  final meliousChatAudio = multilingual.firstWhereOrNull(
    (model) =>
        hasProviderType(model, InferenceProviderType.melious) &&
        MeliousInferenceRepository.isMeliousChatAudioModel(
          model.providerModelId,
        ),
  );
  if (meliousChatAudio != null) {
    return meliousChatAudio;
  }

  return multilingual.firstWhere(
    (model) => model.providerModelId.contains(_kDefaultAudioModel),
    orElse: () => multilingual.first,
  );
}

final Provider<AudioTranscriptionService> audioTranscriptionServiceProvider =
    Provider<AudioTranscriptionService>((ref) {
      return AudioTranscriptionService(ref);
    });

/// Matches Mistral model IDs that only serve the WebSocket realtime API
/// (e.g. `voxtral-mini-transcribe-realtime-2602`); they cannot batch-​transcribe.
bool isRealtimeOnlyTranscriptionModel(String model) =>
    model.contains('transcribe-realtime');
