import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/ai/util/inference_provider_resolver.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider;
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';

void main() {
  late MockProfileAutomationResolver resolver;
  late MockAudioTranscriptionService transcriber;
  late MockSherpaModelRepository embeddedModels;
  late MockDomainLogger logger;
  late ProviderContainer container;

  const subjectId = 'goal-entry';

  AiConfigModel speechModel({
    String providerModelId = 'whisper-1',
    List<Modality> output = const [Modality.text],
  }) => testAiModel(providerModelId: providerModelId).copyWith(
    inputModalities: const [Modality.audio],
    outputModalities: output,
  );

  final whisper = testInferenceProvider(
    id: 'whisper',
    inferenceProviderType: InferenceProviderType.whisper,
  );
  final editor = testAiModel(
    id: 'editor',
    providerModelId: 'editor-native',
  ).copyWith(supportsFunctionCalling: true);

  ResolvedProfile profile({
    AiConfigInferenceProvider? provider,
    AiConfigModel? model,
    AiConfigModel? postProcessing,
  }) => ResolvedProfile(
    profileId: 'goals-profile',
    thinkingModelId: 'thinking',
    thinkingProvider: testInferenceProvider(),
    transcriptionModelId: (model ?? speechModel()).providerModelId,
    transcriptionProvider: provider ?? whisper,
    transcriptionModel: model ?? speechModel(),
    audioPostProcessingModelId: postProcessing?.providerModelId,
    audioPostProcessingProvider: postProcessing == null
        ? null
        : testInferenceProvider(id: 'editor-provider'),
    audioPostProcessingModel: postProcessing,
  );

  void stubCategory(String? categoryId) => when(
    () => resolver.categoryOfSubject(subjectId),
  ).thenAnswer((_) async => categoryId);

  void stubProfile(ResolvedProfile? value) => when(
    () => resolver.resolveTranscriptionProfile(
      categoryId: any(named: 'categoryId'),
      subjectId: any(named: 'subjectId'),
    ),
  ).thenAnswer((_) async => value);

  SubjectDictation dictation() =>
      container.read(subjectDictationProvider(subjectId));

  setUpAll(registerAllFallbackValues);

  setUp(() {
    resolver = MockProfileAutomationResolver();
    transcriber = MockAudioTranscriptionService();
    embeddedModels = MockSherpaModelRepository();
    logger = MockDomainLogger();
    when(() => embeddedModels.isAvailable(any())).thenAnswer((_) async => true);
    stubCategory('goals');
    stubProfile(profile());
    container = ProviderContainer(
      overrides: [
        profileAutomationResolverProvider.overrideWithValue(resolver),
        audioTranscriptionServiceProvider.overrideWithValue(transcriber),
        sherpaModelRepositoryProvider.overrideWithValue(embeddedModels),
        domainLoggerProvider.overrideWithValue(logger),
      ],
    );
    addTearDown(container.dispose);
  });

  group('resolveTarget', () {
    test(
      'is the transcription slot of the profile the rule picks for the '
      "subject — its agent's first — and the subject's category",
      () async {
        final target = await dictation().resolveTarget();

        expect(target.provider, same(whisper));
        expect(target.model.providerModelId, 'whisper-1');
        verify(
          () => resolver.resolveTranscriptionProfile(
            subjectId: subjectId,
            categoryId: 'goals',
          ),
        ).called(1);
        // Once per take: which profile the dictation goes through.
        verify(
          () => logger.log(
            LogDomain.speech,
            'dictation about ${DomainLogger.sanitizeId(subjectId)} through '
            'profile ${DomainLogger.sanitizeId('goals-profile')} (category '
            '${DomainLogger.sanitizeId('goals')})',
            subDomain: 'SubjectDictation',
          ),
        ).called(1);
      },
    );

    test(
      'a subject in no category is still asked for by id, so its agent can '
      'answer before the default',
      () async {
        stubCategory(null);

        await dictation().resolveTarget();

        verify(
          () => resolver.resolveTranscriptionProfile(subjectId: subjectId),
        ).called(1);
      },
    );

    final unusable = <String, void Function()>{
      'no profile can transcribe': () => stubProfile(null),
      'the slot names no model row': () => stubProfile(
        ResolvedProfile(
          thinkingModelId: 'thinking',
          thinkingProvider: testInferenceProvider(),
          transcriptionModelId: 'whisper-1',
          transcriptionProvider: whisper,
        ),
      ),
      'the model does not take audio': () =>
          stubProfile(profile(model: testAiModel())),
      'the model does not answer in text': () => stubProfile(
        profile(model: speechModel(output: const [Modality.audio])),
      ),
      'the model serves only the realtime API': () => stubProfile(
        profile(
          provider: testInferenceProvider(
            inferenceProviderType: InferenceProviderType.mistral,
          ),
          model: speechModel(
            providerModelId: 'voxtral-mini-transcribe-realtime-2602',
          ),
        ),
      ),
      'the embedded model is not installed here': () {
        when(
          () => embeddedModels.isAvailable('whisper-1'),
        ).thenAnswer((_) async => false);
        stubProfile(
          profile(
            provider: testInferenceProvider(
              inferenceProviderType: InferenceProviderType.sherpa,
            ),
          ),
        );
      },
    };
    for (final MapEntry(key: name, value: arrange) in unusable.entries) {
      test('fails as "no audio model" when $name — never a discovered '
          'model', () async {
        arrange();

        await expectLater(
          dictation().resolveTarget(),
          throwsA(
            isA<TranscriptionException>().having(
              (e) => e.message,
              'message',
              contains('No audio-capable models'),
            ),
          ),
        );
        verifyNever(() => transcriber.discoverTarget());
      });
    }
  });

  group('settingsDefaultDictationTargetProvider', () {
    test("is the Settings default's transcription slot, logged once, with "
        'no category asked and nothing discovered or proposed', () async {
      final mistral = testInferenceProvider(
        id: 'mistral',
        inferenceProviderType: InferenceProviderType.mistral,
      );
      stubProfile(
        profile(
          provider: mistral,
          model: speechModel(providerModelId: 'voxtral-mini-latest'),
          postProcessing: editor,
        ),
      );

      final target = await container.read(
        settingsDefaultDictationTargetProvider,
      )();

      expect(target.provider, same(mistral));
      expect(target.model.providerModelId, 'voxtral-mini-latest');
      // The default tier alone: no category narrows it.
      verify(() => resolver.resolveTranscriptionProfile()).called(1);
      verifyNever(() => resolver.categoryOfSubject(any()));
      verify(
        () => logger.log(
          LogDomain.speech,
          'dictation through the Settings default profile '
          '${DomainLogger.sanitizeId('goals-profile')}',
          subDomain: 'SubjectDictation',
        ),
      ).called(1);
      verifyNever(() => transcriber.discoverTarget());
      verifyNever(
        () => transcriber.proposeCorrections(
          any(),
          target: any(named: 'target'),
          dictionaryCategoryId: any(named: 'dictionaryCategoryId'),
        ),
      );
    });

    test('fails as "no audio model" without a default that can transcribe '
        '— never a discovered on-device engine', () async {
      stubProfile(null);

      await expectLater(
        container.read(settingsDefaultDictationTargetProvider)(),
        throwsA(
          isA<TranscriptionException>().having(
            (e) => e.message,
            'message',
            contains('No audio-capable models'),
          ),
        ),
      );
      verify(
        () => logger.log(
          LogDomain.speech,
          'no Settings default transcription profile for dictation',
          subDomain: 'SubjectDictation',
        ),
      ).called(1);
      verifyNever(() => transcriber.discoverTarget());
    });
  });

  test("dictionaryCategory is the subject's category", () async {
    expect(await dictation().dictionaryCategory(), 'goals');
    stubCategory(null);
    expect(await dictation().dictionaryCategory(), isNull);
  });

  test('a whole category dictates through its own profile, and has no '
      'subject to ask for', () async {
    final ofCategory = container.read(categoryDictationProvider('habitats'));

    expect((await ofCategory.resolveTarget()).provider, same(whisper));
    expect(await ofCategory.dictionaryCategory(), 'habitats');
    verify(
      () => resolver.resolveTranscriptionProfile(categoryId: 'habitats'),
    ).called(1);
    verifyNever(() => resolver.categoryOfSubject(any()));
  });

  test('the unavailable dictation refuses every take and proposes '
      'nothing', () async {
    final unavailable = SubjectDictation.unavailable();

    await expectLater(
      unavailable.resolveTarget(),
      throwsA(
        isA<TranscriptionException>().having(
          (e) => e.message,
          'message',
          contains('No audio-capable models'),
        ),
      ),
    );
    expect(
      await unavailable.proposeCorrections('Pip', (
        provider: whisper,
        model: speechModel(),
      )),
      isEmpty,
    );
    expect(await unavailable.dictionaryCategory(), isNull);
  });

  group('proposeCorrections', () {
    final heardByWhisper = (provider: whisper, model: speechModel());

    const pip = TranscriptCorrection(
      id: 'c1',
      heard: 'Pip',
      term: 'Kip',
      offsets: [0],
    );

    void stubCorrection() => when(
      () => transcriber.proposeCorrections(
        any(),
        target: any(named: 'target'),
        dictionaryCategoryId: any(named: 'dictionaryCategoryId'),
      ),
    ).thenAnswer((_) async => [pip]);

    test(
      "checks a speech-to-text engine's words on the profile's "
      'post-processing model, against the category dictionary',
      () async {
        stubProfile(profile(postProcessing: editor));
        stubCorrection();

        final proposed = await dictation().proposeCorrections(
          'Pip',
          heardByWhisper,
        );

        expect(proposed, [pip]);
        final target =
            verify(
                  () => transcriber.proposeCorrections(
                    'Pip',
                    target: captureAny(named: 'target'),
                    dictionaryCategoryId: 'goals',
                  ),
                ).captured.single
                as ResolvedInferenceProvider;
        expect(target.model, same(editor));
      },
    );

    test(
      'checks a multimodal model by sound alone: it read the dictionary '
      'itself',
      () async {
        stubProfile(profile(postProcessing: editor));
        stubCorrection();
        final proposed = await dictation().proposeCorrections('Pip', (
          provider: testInferenceProvider(),
          model: testAiModel(),
        ));

        expect(proposed, [pip]);
        verify(
          () => transcriber.proposeCorrections(
            'Pip',
            // ignore: avoid_redundant_argument_values
            target: null,
            dictionaryCategoryId: 'goals',
          ),
        ).called(1);
      },
    );

    test(
      'checks by sound alone when no model can call the correction tool',
      () async {
        // The thinking fallback has no model row, so none can be asked.
        stubCorrection();
        final proposed = await dictation().proposeCorrections(
          'Pip',
          heardByWhisper,
        );

        expect(proposed, [pip]);
        verify(
          () => transcriber.proposeCorrections(
            'Pip',
            // ignore: avoid_redundant_argument_values
            target: null,
            dictionaryCategoryId: 'goals',
          ),
        ).called(1);
      },
    );

    test('a check that fails is logged and proposes nothing', () async {
      stubProfile(profile(postProcessing: editor));
      when(
        () => transcriber.proposeCorrections(
          any(),
          target: any(named: 'target'),
          dictionaryCategoryId: any(named: 'dictionaryCategoryId'),
        ),
      ).thenThrow(StateError('offline'));

      final proposed = await dictation().proposeCorrections(
        'Pip',
        heardByWhisper,
      );

      expect(proposed, isEmpty);
      verify(
        () => logger.error(
          LogDomain.speech,
          any<Object>(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'SubjectDictation',
          message:
              'Could not check dictation for '
              '${DomainLogger.sanitizeId(subjectId)}',
        ),
      ).called(1);
    });
  });
}
