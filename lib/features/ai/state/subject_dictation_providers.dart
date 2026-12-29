import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/util/inference_provider_resolver.dart';
import 'package:lotti/features/ai/util/speech_to_text_route.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider;
import 'package:lotti/services/domain_logging.dart';

const _logTag = 'SubjectDictation';

/// Dictation for a surface that takes the words back instead of keeping a
/// recording — a goal's or a person's agent chat, a goal's charter sheet —
/// on the profile that subject's recordings transcribe through.
///
/// Both halves follow `ProfileAutomationResolver.resolveTranscriptionProfile`
/// for the subject: its agent's profile, its own, its category's, else the
/// device's Settings default — whichever first can transcribe, the same
/// profile the subject's recordings transcribe through. No model is chosen here,
/// and none is discovered: a subject whose profiles cannot transcribe gets
/// the chat's "no audio model" error rather than a model the user never
/// picked.
class SubjectDictation {
  const new({
    required this.resolveTarget,
    required this.proposeCorrections,
    required this.dictionaryCategory,
  });

  /// Dictation for a subject that cannot be named yet: every take fails as
  /// "no audio model" — never a discovered one — and nothing is proposed.
  new unavailable()
    : resolveTarget = (() async => throw _unavailable()),
      proposeCorrections = ((_, _) async => const []),
      dictionaryCategory = (() async => null);

  /// The transcription slot's provider and model, resolved when a take
  /// stops. Throws a [TranscriptionException] when nothing can transcribe.
  final Future<ResolvedInferenceProvider> Function() resolveTarget;

  /// The corrections proposed for the words `heardBy` produced: by sound and
  /// spelling, and — for a speech-to-text engine only, since a multimodal
  /// model spelled the dictionary's terms as given — by the profile's
  /// post-processing model, the step a check-in's recording gets. Never
  /// throws; anything that fails proposes nothing.
  final Future<List<TranscriptCorrection>> Function(
    String transcript,
    ResolvedInferenceProvider heardBy,
  )
  proposeCorrections;

  /// The category whose speech dictionary the transcription request carries
  /// — the subject's — so a multimodal model reads its terms in the prompt
  /// and a speech-to-text engine gets them as a hint. Null for a subject in
  /// no category: the terms that apply everywhere still reach it.
  final Future<String?> Function() dictionaryCategory;
}

/// The [SubjectDictation] for the subject `subjectId` (a goal's journal
/// entry, a person). Everything is read when a take needs it, not when a
/// chat builds: a category or a profile changed meanwhile is the one that
/// runs, and a surface that is never dictated into resolves nothing.
final ProviderFamily<SubjectDictation, String> subjectDictationProvider =
    Provider.family<SubjectDictation, String>(
      (ref, subjectId) => _dictation(
        ref,
        id: subjectId,
        subjectId: subjectId,
        categoryOf: () => ref
            .read(profileAutomationResolverProvider)
            .categoryOfSubject(subjectId),
      ),
      name: 'subjectDictationProvider',
    );

/// The [SubjectDictation] for a surface about a whole category: its profile,
/// else the Settings default.
final ProviderFamily<SubjectDictation, String> categoryDictationProvider =
    Provider.family<SubjectDictation, String>(
      (ref, categoryId) =>
          _dictation(ref, id: categoryId, categoryOf: () async => categoryId),
      name: 'categoryDictationProvider',
    );

/// Dictation about [id] — a subject when [subjectId] names it — filed under
/// what [categoryOf] reads.
SubjectDictation _dictation(
  Ref ref, {
  required String id,
  required Future<String?> Function() categoryOf,
  String? subjectId,
}) {
  Future<({ResolvedProfile? profile, String? categoryId})> resolve() async {
    final resolver = ref.read(profileAutomationResolverProvider);
    final categoryId = await categoryOf();
    return (
      profile: await resolver.resolveTranscriptionProfile(
        subjectId: subjectId,
        categoryId: categoryId,
      ),
      categoryId: categoryId,
    );
  }

  return SubjectDictation(
    dictionaryCategory: categoryOf,
    resolveTarget: () async {
      final (:profile, :categoryId) = await resolve();
      // Once per take: which profile a dictation goes through, by
      // sanitized id only.
      ref
          .read(domainLoggerProvider)
          .log(
            LogDomain.speech,
            profile == null
                ? 'no transcription profile for dictation about '
                      '${DomainLogger.sanitizeId(id)}'
                : 'dictation about ${DomainLogger.sanitizeId(id)} '
                      'through profile '
                      '${DomainLogger.sanitizeId(profile.profileId ?? '')} '
                      '(${categoryId == null ? 'no category' : 'category ${DomainLogger.sanitizeId(categoryId)}'})',
            subDomain: _logTag,
          );
      return _transcriptionSlotOf(ref, profile);
    },
    proposeCorrections: (transcript, heardBy) async {
      try {
        final (:profile, :categoryId) = await resolve();
        final speechToText = routesToSpeechToText(
          heardBy.provider,
          heardBy.model.providerModelId,
        );
        return await ref
            .read(audioTranscriptionServiceProvider)
            .proposeCorrections(
              transcript,
              target: speechToText ? profile?.transcriptCorrectionRoute : null,
              dictionaryCategoryId: categoryId,
            );
      } catch (error, stackTrace) {
        ref
            .read(domainLoggerProvider)
            .error(
              LogDomain.speech,
              error,
              stackTrace: stackTrace,
              subDomain: _logTag,
              message:
                  'Could not check dictation for '
                  '${DomainLogger.sanitizeId(id)}',
            );
        return const [];
      }
    },
  );
}

/// Dictation into a surface no category owns — the companion's chat — on
/// the Settings default profile's transcription slot, resolved when a take
/// stops.
///
/// The words come back as the engine heard them: no model corrects them
/// afterwards, so a short question is in the composer as soon as the
/// engine — Voxtral on the shipped defaults — has heard it. No model is
/// discovered either: without a default that can transcribe, a take fails
/// as "no audio model" rather than landing on an on-device engine the user
/// never picked for this.
final Provider<Future<ResolvedInferenceProvider> Function()>
settingsDefaultDictationTargetProvider =
    Provider<Future<ResolvedInferenceProvider> Function()>((ref) {
      return () async {
        final profile = await ref
            .read(profileAutomationResolverProvider)
            .resolveTranscriptionProfile();
        // Once per take: which profile a dictation goes through, by
        // sanitized id only.
        ref
            .read(domainLoggerProvider)
            .log(
              LogDomain.speech,
              profile == null
                  ? 'no Settings default transcription profile for dictation'
                  : 'dictation through the Settings default profile '
                        '${DomainLogger.sanitizeId(profile.profileId ?? '')}',
              subDomain: _logTag,
            );
        return _transcriptionSlotOf(ref, profile);
      };
    }, name: 'settingsDefaultDictationTargetProvider');

/// [profile]'s transcription slot when it can batch-transcribe here — an
/// audio-in, text-out model that is not realtime-only, and an on-device one
/// only once downloaded — else the chat's "no audio model" error.
Future<ResolvedInferenceProvider> _transcriptionSlotOf(
  Ref ref,
  ResolvedProfile? profile,
) async {
  final provider = profile?.transcriptionProvider;
  final model = profile?.transcriptionModel;
  if (provider == null ||
      model == null ||
      !model.inputModalities.contains(Modality.audio) ||
      !model.outputModalities.contains(Modality.text) ||
      (provider.inferenceProviderType == InferenceProviderType.mistral &&
          isRealtimeOnlyTranscriptionModel(model.providerModelId))) {
    throw _unavailable();
  }
  if (provider.inferenceProviderType == InferenceProviderType.sherpa &&
      !await ref
          .read(sherpaModelRepositoryProvider)
          .isAvailable(model.providerModelId)) {
    throw _unavailable();
  }
  return (model: model, provider: provider);
}

// The chat recorder reads "No audio-capable models" as its no-model error.
TranscriptionException _unavailable() => TranscriptionException(
  'No audio-capable models configured for this transcription',
);
