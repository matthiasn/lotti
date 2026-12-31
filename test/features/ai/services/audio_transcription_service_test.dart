import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart';
import 'package:lotti/features/ai/skills/transcript_correction_tool.dart';
import 'package:lotti/features/ai/skills/transcript_name_correction_tool.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/speech_dictionary/repository/speech_dictionary_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/transcript_corrections.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../ai_consumption/test_utils.dart';
import '../../speech_dictionary/test_people.dart';

// Provider IDs used across batch guard tests
const _pMistral = 'p-mistral-guard';
const _pGemini = 'p-gemini-guard';

final _createdAt = DateTime(2024, 3, 15, 10, 30);

AiConfig _provider({
  required String id,
  InferenceProviderType type = InferenceProviderType.gemini,
  String name = 'Gemini',
  String baseUrl = 'http://localhost:1234',
  String apiKey = 'k',
}) {
  return AiConfig.inferenceProvider(
    id: id,
    baseUrl: baseUrl,
    apiKey: apiKey,
    name: name,
    createdAt: _createdAt,
    inferenceProviderType: type,
  );
}

AiConfig _audioModel({
  required String id,
  required String providerId,
  String name = 'gemini-2.5-flash',
  String providerModelId = 'gemini-2.5-flash',
  bool isReasoningModel = false,
  GeminiThinkingMode? geminiThinkingMode,
}) {
  return AiConfig.model(
    id: id,
    name: name,
    providerModelId: providerModelId,
    inferenceProviderId: providerId,
    createdAt: _createdAt,
    inputModalities: const [Modality.audio],
    outputModalities: const [Modality.text],
    isReasoningModel: isReasoningModel,
    geminiThinkingMode: geminiThinkingMode ?? GeminiThinkingMode.low,
  );
}

ChatStreamEvent _contentChunk(
  String content, {
  Usage? usage,
}) {
  return ChatStreamEvent(
    id: '0',
    object: 'chat.completion.chunk',
    created: 0,
    choices: [
      ChatStreamChoice(
        index: 0,
        delta: ChatDelta(content: content),
      ),
    ],
    usage: usage,
  );
}

/// Stubs `generateWithAudio` with a freshly built stream per invocation.
void _stubGenerateWithAudioStream(
  MockCloudInferenceRepository mock,
  Stream<ChatStreamEvent> Function() stream,
) {
  when(
    () => mock.generateWithAudio(
      any(),
      model: any(named: 'model'),
      audioBase64: any(named: 'audioBase64'),
      baseUrl: any(named: 'baseUrl'),
      apiKey: any(named: 'apiKey'),
      provider: any(named: 'provider'),
      maxCompletionTokens: any(named: 'maxCompletionTokens'),
      overrideClient: any(named: 'overrideClient'),
      tools: any(named: 'tools'),
      speechDictionaryTerms: any(named: 'speechDictionaryTerms'),
      geminiThinkingMode: any(named: 'geminiThinkingMode'),
      impactCollector: any(named: 'impactCollector'),
    ),
  ).thenAnswer((_) => stream());
}

/// Stubs `generateWithAudio` to emit one content chunk per string.
void _stubGenerateWithAudio(
  MockCloudInferenceRepository mock,
  List<String> contents,
) {
  _stubGenerateWithAudioStream(
    mock,
    () => Stream.fromIterable(contents.map(_contentChunk)),
  );
}

/// Verifies a single `generateWithAudio` call and returns the captured
/// `model` and `speechDictionaryTerms` arguments.
({Object? model, Object? speechDictionaryTerms}) _verifyGenerateWithAudio(
  MockCloudInferenceRepository mock,
) {
  final captured = verify(
    () => mock.generateWithAudio(
      any(),
      model: captureAny(named: 'model'),
      audioBase64: any(named: 'audioBase64'),
      baseUrl: any(named: 'baseUrl'),
      apiKey: any(named: 'apiKey'),
      provider: any(named: 'provider'),
      maxCompletionTokens: any(named: 'maxCompletionTokens'),
      overrideClient: any(named: 'overrideClient'),
      tools: any(named: 'tools'),
      speechDictionaryTerms: captureAny(named: 'speechDictionaryTerms'),
      geminiThinkingMode: any(named: 'geminiThinkingMode'),
      impactCollector: any(named: 'impactCollector'),
    ),
  ).captured;
  return (model: captured[0], speechDictionaryTerms: captured[1]);
}

void main() {
  late AiConfigDb sharedDb;
  late AiConfigRepository sharedRepo;
  late Directory sharedTempDir;
  var audioFileIndex = 0;

  /// Writes a small audio fixture into the shared temp dir.
  Future<File> audioFile() async {
    final file = File('${sharedTempDir.path}/audio_${audioFileIndex++}.m4a');
    await file.writeAsBytes([1, 2, 3, 4]);
    return file;
  }

  /// A fresh in-memory config repository for tests whose model selection
  /// depends on the *absence* of other rows (the shared DB accumulates).
  AiConfigRepository isolatedRepo() {
    final db = AiConfigDb(inMemoryDatabase: true);
    addTearDown(db.close);
    return AiConfigRepository(db);
  }

  /// Builds the service with the standard repo/cloud overrides.
  AudioTranscriptionService buildService({
    required AiConfigRepository repo,
    MockCloudInferenceRepository? cloud,
    MockSherpaModelRepository? embedded,
    MockTinyAsrModelRepository? tinyAsr,
    MockJournalDb? journalDb,
    MockSpeechDictionaryRepository? dictionary,
  }) {
    final container = ProviderContainer(
      overrides: [
        aiConfigRepositoryProvider.overrideWith((_) => repo),
        if (journalDb != null) journalDbProvider.overrideWithValue(journalDb),
        if (dictionary != null)
          speechDictionaryRepositoryProvider.overrideWithValue(dictionary),
        if (embedded != null)
          sherpaModelRepositoryProvider.overrideWithValue(embedded),
        if (tinyAsr != null)
          tinyAsrModelRepositoryProvider.overrideWithValue(tinyAsr),
        if (cloud != null)
          cloudInferenceRepositoryProvider.overrideWith((_) => cloud),
      ],
    );
    addTearDown(container.dispose);
    return container.read(audioTranscriptionServiceProvider);
  }

  AiInteractionCaptureTestBench registerInteractionCapture() {
    final bench = AiInteractionCaptureTestBench.create()..register();
    addTearDown(bench.unregister);
    return bench;
  }

  List<AiConsumptionEvent> capturedEvents(
    AiInteractionCaptureTestBench bench,
  ) => verify(
    () => bench.service.recordInteraction(
      attributionId: any(named: 'attributionId'),
      event: captureAny(named: 'event'),
    ),
  ).captured.cast<AiConsumptionEvent>();

  for (final installed in [false, true]) {
    test('discovery selects sherpa only when installed ($installed)', () async {
      final repo = isolatedRepo();
      await repo.saveConfig(_provider(id: 'cloud'), fromSync: true);
      await repo.saveConfig(
        _audioModel(id: 'cloud-model', providerId: 'cloud'),
        fromSync: true,
      );
      await repo.saveConfig(
        _provider(
          id: 'embedded',
          type: InferenceProviderType.sherpa,
          apiKey: '',
          baseUrl: '',
        ),
        fromSync: true,
      );
      await repo.saveConfig(
        _audioModel(
          id: 'embedded-model',
          providerId: 'embedded',
          providerModelId: 'tiny',
        ),
        fromSync: true,
      );
      final embedded = MockSherpaModelRepository();
      when(
        () => embedded.isAvailable('tiny'),
      ).thenAnswer((_) async => installed);
      final cloud = MockCloudInferenceRepository();
      _stubGenerateWithAudio(cloud, ['transcript']);
      final service = buildService(
        repo: repo,
        cloud: cloud,
        embedded: embedded,
      );
      expect(await service.transcribe((await audioFile()).path), 'transcript');
      expect(
        _verifyGenerateWithAudio(cloud).model,
        installed ? 'tiny' : 'gemini-2.5-flash',
      );
    });
  }

  for (final (:withCloud, :installed, :expected) in [
    (withCloud: true, installed: true, expected: 'gemini-2.5-flash'),
    (withCloud: false, installed: true, expected: 'tinyasr'),
    (withCloud: false, installed: false, expected: null),
  ]) {
    test('discovery takes single-language TinyASR as a last resort '
        '(cloud=$withCloud, installed=$installed)', () async {
      final repo = isolatedRepo();
      await repo.saveConfig(
        _provider(
          id: 'tiny',
          type: InferenceProviderType.tinyAsr,
          apiKey: '',
          baseUrl: '',
        ),
        fromSync: true,
      );
      await repo.saveConfig(
        _audioModel(
          id: 'tiny-model',
          providerId: 'tiny',
          providerModelId: 'tinyasr',
        ),
        fromSync: true,
      );
      if (withCloud) {
        await repo.saveConfig(_provider(id: 'cloud'), fromSync: true);
        await repo.saveConfig(
          _audioModel(id: 'cloud-model', providerId: 'cloud'),
          fromSync: true,
        );
      }
      final tinyAsr = MockTinyAsrModelRepository();
      when(
        () => tinyAsr.isAvailable('tinyasr'),
      ).thenAnswer((_) async => installed);
      final service = buildService(repo: repo, tinyAsr: tinyAsr);
      if (expected == null) {
        await expectLater(service.discoverTarget(), throwsException);
      } else {
        final target = await service.discoverTarget();
        expect(target.model.providerModelId, expected);
      }
    });
  }

  test('among TinyASR languages discovery takes the one its profile has, '
      'or else the first', () async {
    final repo = isolatedRepo();
    await repo.saveConfig(
      _provider(
        id: 'tiny',
        type: InferenceProviderType.tinyAsr,
        apiKey: '',
        baseUrl: '',
      ),
      fromSync: true,
    );
    for (final (id, modelId) in [('a', 'tinyasr'), ('b', 'tinyasr-de')]) {
      await repo.saveConfig(
        _audioModel(id: id, providerId: 'tiny', providerModelId: modelId),
        fromSync: true,
      );
    }
    final tinyAsr = MockTinyAsrModelRepository();
    when(() => tinyAsr.isAvailable(any())).thenAnswer((_) async => true);
    final service = buildService(repo: repo, tinyAsr: tinyAsr);
    final first = (await service.discoverTarget()).model.id;
    final other = first == 'a' ? 'b' : 'a';

    final otherModelId = other == 'a' ? 'tinyasr' : 'tinyasr-de';
    for (final slot in [other, otherModelId]) {
      await repo.saveConfig(
        AiConfigInferenceProfile(
          id: profileTinyAsrId,
          name: 'TinyASR',
          thinkingModelId: first,
          transcriptionModelId: slot,
          createdAt: DateTime(2024, 3, 15),
        ),
        fromSync: true,
      );
      expect((await service.discoverTarget()).model.id, other, reason: slot);
    }
  });

  setUpAll(() async {
    registerAllFallbackValues();
    // One shared in-memory DB pre-populated with the standard Gemini
    // provider + flash model pair, and one shared temp dir for fixtures.
    sharedDb = AiConfigDb(inMemoryDatabase: true);
    sharedRepo = AiConfigRepository(sharedDb);
    await sharedRepo.saveConfig(_provider(id: 'p1'), fromSync: true);
    await sharedRepo.saveConfig(
      _audioModel(id: 'm1', providerId: 'p1'),
      fromSync: true,
    );
    sharedTempDir = await Directory.systemTemp.createTemp('svc_test_');

    registerFallbackValue(
      _provider(id: 'p-fallback', baseUrl: 'http://localhost')
          as AiConfigInferenceProvider,
    );
  });

  tearDownAll(() async {
    await sharedDb.close();
    await sharedTempDir.delete(recursive: true);
  });

  test(
    'discoverTarget names the provider and model a request without a target '
    'runs on',
    () async {
      final aiRepo = isolatedRepo();
      await aiRepo.saveConfig(
        _provider(id: 'p-discover', name: 'Discovered'),
        fromSync: true,
      );
      await aiRepo.saveConfig(
        _audioModel(
          id: 'm-discover',
          providerId: 'p-discover',
          providerModelId: 'discovered-model',
        ),
        fromSync: true,
      );
      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudio(mockCloud, ['text']);
      final svc = buildService(repo: aiRepo, cloud: mockCloud);

      final discovered = await svc.discoverTarget();
      await svc.transcribe(file.path);

      expect(discovered.provider.id, 'p-discover');
      expect(discovered.model.id, 'm-discover');
      expect(
        _verifyGenerateWithAudio(mockCloud).model,
        discovered.model.providerModelId,
      );
      await expectLater(
        buildService(repo: isolatedRepo()).discoverTarget(),
        throwsException,
      );
    },
  );

  test('an explicit target bypasses model discovery entirely', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['profile', ' text']);
    final svc = buildService(repo: sharedRepo, cloud: mockCloud);
    // The target's provider/model are deliberately absent from the config
    // repo — resolution must not touch discovery at all.
    final provider = _provider(
      id: 'p-profile',
      name: 'Profile Provider',
    ) as AiConfigInferenceProvider;
    final model = _audioModel(
      id: 'm-profile',
      providerId: 'p-profile',
      providerModelId: 'profile-model',
    ) as AiConfigModel;

    final transcript = await svc.transcribe(
      file.path,
      target: (provider: provider, model: model),
    );

    expect(transcript, 'profile text');
    expect(_verifyGenerateWithAudio(mockCloud).model, 'profile-model');
  });

  test('aggregates stream chunks into a single transcript', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['foo', 'bar']);

    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    expect(await svc.transcribe(file.path), 'foobar');
  });

  test('attributed cloud transcription records streamed token usage', () async {
    final attribution = registerInteractionCapture();
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudioStream(
      mockCloud,
      () => Stream.value(
        _contentChunk(
          'attributed transcript',
          usage: const Usage(
            promptTokens: 21,
            completionTokens: 8,
            totalTokens: 29,
            promptTokensDetails: PromptTokensDetails(cachedTokens: 5),
            completionTokensDetails: CompletionTokensDetails(
              reasoningTokens: 3,
            ),
          ),
        ),
      ),
    );

    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    expect(await svc.transcribe(file.path), 'attributed transcript');
    final event = capturedEvents(attribution).single;
    expect(event.inputTokens, 21);
    expect(event.outputTokens, 8);
    expect(event.cachedInputTokens, 5);
    expect(event.thoughtsTokens, 3);
    expect(event.totalTokens, 29);
    expect(event.requestDigest, isNotEmpty);
    expect(event.responseDigest, isNotEmpty);
  });

  test(
    "a transcription recorded into the caller's work carries its task and "
    'category',
    () async {
      final bench = registerInteractionCapture();
      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudio(mockCloud, ['heard']);
      final svc = buildService(repo: sharedRepo, cloud: mockCloud);

      await svc.transcribe(
        file.path,
        attributionSession: AiAttributionSession(
          id: 'transcript-work',
          workType: AiWorkType.audioTranscription,
          initiator: makeAiActor(),
          trigger: const AiTriggerSnapshot(type: AiTriggerType.manual),
          startedAt: DateTime.utc(2026, 7, 19, 10),
          taskId: 'task-1',
          categoryId: 'category-1',
        ),
      );

      final event = capturedEvents(bench).single;
      expect(event.taskId, 'task-1');
      expect(event.categoryId, 'category-1');
    },
  );

  test(
    'attributed cloud provider failure reports recorded evidence',
    () async {
      final attribution = registerInteractionCapture();
      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudioStream(
        mockCloud,
        () => Stream.error(StateError('cloud failed')),
      );
      final svc = buildService(repo: sharedRepo, cloud: mockCloud);

      await expectLater(
        svc.transcribe(
          file.path,
          attributionSession: AiAttributionSession(
            id: 'existing-attribution',
            workType: AiWorkType.audioTranscription,
            initiator: makeAiActor(),
            trigger: const AiTriggerSnapshot(type: AiTriggerType.manual),
            startedAt: DateTime.utc(2026, 7, 19, 10),
          ),
          terminalizeAttributionFailure: false,
        ),
        throwsA(
          isA<AttributedTranscriptionException>()
              .having(
                (error) => error.evidenceState,
                'evidenceState',
                TranscriptionEvidenceState.recorded,
              )
              .having((error) => error.cause, 'cause', isA<StateError>()),
        ),
      );
      expect(
        capturedEvents(attribution).single.interactionStatus,
        AiInteractionStatus.failed,
      );
    },
  );

  test('capture startup failure reports uncertain evidence', () async {
    final attribution = registerInteractionCapture();
    when(() => attribution.service.begin(any())).thenThrow(
      StateError('capture unavailable'),
    );
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['unused']);
    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    await expectLater(
      svc.transcribe(file.path),
      throwsA(
        isA<AttributedTranscriptionException>()
            .having(
              (error) => error.evidenceState,
              'evidenceState',
              TranscriptionEvidenceState.uncertain,
            )
            .having(
              (error) => error.toString(),
              'toString',
              contains('capture unavailable'),
            ),
      ),
    );
  });

  test(
    'forwards the model row thinking mode for Gemini 3 audio models',
    () async {
      // Isolated DB: the shared instance carries a 'gemini-2.5-flash' row,
      // which would win the batch-model selection over the Gemini 3 row
      // under test.
      final aiRepo = isolatedRepo();
      await aiRepo.saveConfig(_provider(id: 'p-g3'), fromSync: true);
      await aiRepo.saveConfig(
        _audioModel(
          id: 'm-g3',
          providerId: 'p-g3',
          name: 'gemini-3-flash',
          providerModelId: 'gemini-3-flash-preview',
          isReasoningModel: true,
          geminiThinkingMode: GeminiThinkingMode.medium,
        ),
        fromSync: true,
      );

      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudio(mockCloud, ['hi']);

      final svc = buildService(repo: aiRepo, cloud: mockCloud);
      final result = await svc.transcribe(file.path);

      expect(result, 'hi');
      // The Gemini 3 row's saved thinking mode reaches the cloud call.
      verify(
        () => mockCloud.generateWithAudio(
          any(),
          model: 'gemini-3-flash-preview',
          audioBase64: any(named: 'audioBase64'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          provider: any(named: 'provider'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          speechDictionaryTerms: any(named: 'speechDictionaryTerms'),
          geminiThinkingMode: GeminiThinkingMode.medium,
        ),
      ).called(1);
    },
  );

  test('fallbacks to first audio-capable model when flash not found', () async {
    // Isolated DB: the fallback only triggers when no flash row exists.
    final aiRepo = isolatedRepo();
    await aiRepo.saveConfig(_provider(id: 'p1'), fromSync: true);
    await aiRepo.saveConfig(
      _audioModel(
        id: 'm2',
        providerId: 'p1',
        name: 'gemini-other',
        providerModelId: 'gemini-audio',
      ),
      fromSync: true,
    );

    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['ok']);

    final svc = buildService(repo: aiRepo, cloud: mockCloud);

    expect(await svc.transcribe(file.path), 'ok');
    // The fallback model — not a flash model — was actually used.
    expect(_verifyGenerateWithAudio(mockCloud).model, 'gemini-audio');
  });

  test('throws when no audio-capable model is configured', () async {
    // Isolated DB: must contain no audio-capable model at all.
    final aiRepo = isolatedRepo();
    await aiRepo.saveConfig(_provider(id: 'p1'), fromSync: true);

    final svc = buildService(repo: aiRepo);

    expect(
      () => svc.transcribe('/tmp/does-not-matter.m4a'),
      throwsA(isA<Exception>()),
    );
  });

  test('throws when provider for selected audio model is missing', () async {
    // Isolated DB: only a model whose provider row does not exist.
    final aiRepo = isolatedRepo();
    await aiRepo.saveConfig(
      _audioModel(id: 'm1', providerId: 'prov-missing'),
      fromSync: true,
    );

    final svc = buildService(repo: aiRepo);

    await expectLater(
      () => svc.transcribe('/tmp/file.m4a'),
      throwsA(predicate((e) => e.toString().contains('Provider not found'))),
    );
  });

  test('ignores empty content chunks from cloud stream', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['', 'ok']);

    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    expect(await svc.transcribe(file.path), 'ok');
  });

  test(
    'throws a detailed error when the provider returns no transcript',
    () async {
      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudio(mockCloud, ['', '   ']);

      final svc = buildService(repo: sharedRepo, cloud: mockCloud);

      await expectLater(
        svc.transcribe(file.path),
        throwsA(
          isA<TranscriptionException>()
              .having(
                (error) => error.message,
                'message',
                contains('gemini-2.5-flash'),
              )
              .having(
                (error) => error.message,
                'message',
                contains('Gemini'),
              ),
        ),
      );
    },
  );

  test('transcribeStream hands on when each part was spoken', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    const segments = [
      AudioTimedSegment(
        text: 'It snowed.',
        startMilliseconds: 0,
        endMilliseconds: 1500,
      ),
    ];
    when(
      () => mockCloud.generateWithAudio(
        any(),
        model: any(named: 'model'),
        audioBase64: any(named: 'audioBase64'),
        baseUrl: any(named: 'baseUrl'),
        apiKey: any(named: 'apiKey'),
        provider: any(named: 'provider'),
        maxCompletionTokens: any(named: 'maxCompletionTokens'),
        speechDictionaryTerms: any(named: 'speechDictionaryTerms'),
        geminiThinkingMode: any(named: 'geminiThinkingMode'),
        impactCollector: any(named: 'impactCollector'),
        onSegments: any(named: 'onSegments'),
      ),
    ).thenAnswer((invocation) {
      (invocation.namedArguments[#onSegments]
          as void Function(List<AudioTimedSegment>))(segments);
      return Stream.value(_contentChunk('It snowed.'));
    });

    List<AudioTimedSegment>? heard;
    final words = await buildService(
      repo: sharedRepo,
      cloud: mockCloud,
    ).transcribeStream(file.path, onSegments: (it) => heard = it).join();

    expect(words, 'It snowed.');
    expect(heard, segments);
  });

  test('transcribeStream yields chunks progressively', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['First ', 'Second ', 'Third']);

    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    final chunks = <String>[];
    await svc.transcribeStream(file.path).forEach(chunks.add);

    // Chunks arrive progressively and concatenate to the full transcript.
    expect(chunks, ['First ', 'Second ', 'Third']);
    expect(chunks.join(), 'First Second Third');
  });

  test(
    'transcribeStream propagates a mid-stream cloud error after partial '
    'chunks',
    () async {
      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudioStream(mockCloud, () async* {
        yield _contentChunk('partial ');
        throw StateError('stream interrupted');
      });

      final svc = buildService(repo: sharedRepo, cloud: mockCloud);

      final chunks = <String>[];
      await expectLater(
        svc.transcribeStream(file.path).forEach(chunks.add),
        throwsStateError,
      );
      // The chunks yielded before the failure made it out.
      expect(chunks, ['partial ']);
    },
  );

  test(
    'an unattributed provider failure that is neither an Exception nor a '
    'StateError surfaces as an Exception carrying its description',
    () async {
      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudioStream(
        mockCloud,
        () => Stream.error(ArgumentError('bad audio frame')),
      );

      final svc = buildService(repo: sharedRepo, cloud: mockCloud);

      await expectLater(
        svc.transcribeStream(file.path).drain<void>(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('bad audio frame'),
          ),
        ),
      );
    },
  );

  /// Which model hears a take where the account's AI has [apiKey] and the user
  /// set up [own] with [ownKey] before it.
  Future<String> heardBy({
    required String apiKey,
    InferenceProviderType? own,
    String ownKey = 'own-key',
  }) async {
    final aiRepo = isolatedRepo();
    final day = DateTime(2024, 3, 15);
    for (final (id, type, key, model, createdAt) in [
      if (own != null) ('p-own', own, ownKey, 'own-model', day),
      (
        lottiAiProviderId,
        InferenceProviderType.lotti,
        apiKey,
        'voxtral-mini-transcribe-3-0',
        day.add(const Duration(days: 1)),
      ),
    ]) {
      await aiRepo.saveConfig(
        AiConfig.inferenceProvider(
          id: id,
          baseUrl: 'https://$id.example.com/v1',
          apiKey: key,
          name: id,
          createdAt: createdAt,
          inferenceProviderType: type,
        ),
      );
      await aiRepo.saveConfig(
        AiConfig.model(
          id: 'm-$id',
          name: model,
          providerModelId: model,
          inferenceProviderId: id,
          createdAt: createdAt,
          inputModalities: const [Modality.audio],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        ),
      );
    }
    final file = await audioFile();
    final cloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(cloud, ['ok']);
    final tinyAsr = MockTinyAsrModelRepository();
    when(() => tinyAsr.isAvailable('own-model')).thenAnswer((_) async => true);
    await buildService(
      repo: aiRepo,
      cloud: cloud,
      tinyAsr: tinyAsr,
    ).transcribe(file.path);
    return _verifyGenerateWithAudio(cloud).model! as String;
  }

  // Regression: signing in moved recordings from the user's own Mistral key to
  // the account.
  for (final own in [
    InferenceProviderType.mistral,
    InferenceProviderType.gemini,
  ]) {
    for (final apiKey in ['token', '']) {
      test('an own ${own.name} key goes on hearing, signed '
          '${apiKey.isEmpty ? 'out' : 'in'}', () async {
        expect(await heardBy(apiKey: apiKey, own: own), 'own-model');
      });
    }
  }

  // The last resort among the user's own models, but still theirs: signing in
  // must not start sending recordings off the device.
  test('an installed TinyASR goes on hearing, signed in', () async {
    expect(
      await heardBy(
        apiKey: 'token',
        own: InferenceProviderType.tinyAsr,
        ownKey: '',
      ),
      'own-model',
    );
  });

  // AI settings sync without their key.
  test("the account's AI hears where an own provider has no key", () async {
    expect(
      await heardBy(
        apiKey: 'token',
        own: InferenceProviderType.mistral,
        ownKey: '',
      ),
      'voxtral-mini-transcribe-3-0',
    );
  });

  test("the account's AI hears where there is nothing else", () async {
    expect(await heardBy(apiKey: 'token'), 'voxtral-mini-transcribe-3-0');
  });

  test("signed out, the account's AI hears nothing", () async {
    await expectLater(
      heardBy(apiKey: ''),
      throwsA(
        isA<Exception>().having(
          (e) => '$e',
          'message',
          contains('No audio-capable models'),
        ),
      ),
    );
  });

  group('batch guard: excludes realtime models', () {
    /// Saves a Mistral provider plus the listed audio models on an isolated
    /// repo, transcribes, and returns the model id the service actually
    /// selected for the cloud call. Isolated so the shared flash row never
    /// shadows the model under test.
    Future<String?> selectedBatchModel({
      required List<AiConfig> models,
      bool addGeminiProvider = false,
    }) async {
      final aiRepo = isolatedRepo();
      await aiRepo.saveConfig(
        _provider(
          id: _pMistral,
          type: InferenceProviderType.mistral,
          name: 'Mistral',
          baseUrl: 'https://api.mistral.ai/v1',
        ),
        fromSync: true,
      );
      if (addGeminiProvider) {
        await aiRepo.saveConfig(
          _provider(id: _pGemini, baseUrl: 'https://api.gemini.test'),
          fromSync: true,
        );
      }
      for (final model in models) {
        await aiRepo.saveConfig(model, fromSync: true);
      }

      final file = await audioFile();
      final mockCloud = MockCloudInferenceRepository();
      _stubGenerateWithAudio(mockCloud, ['ok']);

      final svc = buildService(repo: aiRepo, cloud: mockCloud);
      expect(await svc.transcribe(file.path), 'ok');
      return _verifyGenerateWithAudio(mockCloud).model as String?;
    }

    final realtimeModel = _audioModel(
      id: 'm-realtime',
      providerId: _pMistral,
      name: 'Voxtral Realtime',
      providerModelId: 'voxtral-mini-transcribe-realtime-2602',
    );

    test(
      'excludes Mistral realtime model, selects the Gemini batch model',
      () async {
        // Realtime Mistral + batch Gemini: the realtime model is filtered out and
        // the Gemini batch model wins.
        final selected = await selectedBatchModel(
          addGeminiProvider: true,
          models: [
            realtimeModel,
            _audioModel(id: 'm-batch', providerId: _pGemini),
          ],
        );
        expect(selected, 'gemini-2.5-flash');
      },
    );

    test('keeps a non-realtime Mistral model for batch', () async {
      // Only a non-realtime Mistral model exists, so it must be the selection.
      final selected = await selectedBatchModel(
        models: [
          _audioModel(
            id: 'm-mistral-batch',
            providerId: _pMistral,
            name: 'Mistral Batch Audio',
            providerModelId: 'mistral-large-audio',
          ),
        ],
      );
      expect(selected, 'mistral-large-audio');
    });

    test('throws when only realtime models exist (all excluded)', () async {
      final aiRepo = isolatedRepo();
      await aiRepo.saveConfig(
        _provider(
          id: _pMistral,
          type: InferenceProviderType.mistral,
          name: 'Mistral',
          baseUrl: 'https://api.mistral.ai/v1',
        ),
        fromSync: true,
      );
      await aiRepo.saveConfig(realtimeModel, fromSync: true);

      final svc = buildService(repo: aiRepo);

      expect(
        () => svc.transcribe('/tmp/test.m4a'),
        throwsA(isA<Exception>()),
      );
    });
  });

  test('transcribeStream handles null choices in response chunk', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudioStream(
      mockCloud,
      () => Stream.fromIterable([
        // Chunk with null choices
        const ChatStreamEvent(
          id: '1',
          object: 'chat.completion.chunk',
          created: 0,
        ),
        // Chunk with empty choices list
        const ChatStreamEvent(
          id: '2',
          object: 'chat.completion.chunk',
          created: 0,
          choices: [],
        ),
        // Chunk with null delta content
        const ChatStreamEvent(
          id: '3',
          object: 'chat.completion.chunk',
          created: 0,
          choices: [
            ChatStreamChoice(
              index: 0,
              delta: ChatDelta(),
            ),
          ],
        ),
        // Normal chunk with content
        _contentChunk('hello'),
      ]),
    );

    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    final chunks = <String>[];
    await svc.transcribeStream(file.path).forEach(chunks.add);

    // Only the valid chunk should be yielded
    expect(chunks, ['hello']);
  });

  test('transcribeStream skips empty chunks', () async {
    final file = await audioFile();
    final mockCloud = MockCloudInferenceRepository();
    _stubGenerateWithAudio(mockCloud, ['', 'content', '']);

    final svc = buildService(repo: sharedRepo, cloud: mockCloud);

    final chunks = <String>[];
    await svc.transcribeStream(file.path).forEach(chunks.add);

    // Should only yield non-empty chunks
    expect(chunks, ['content']);
  });

  group('context-capable model selection', () {
    /// A Melious provider plus one audio model row per [providerModelIds]
    /// entry, in an isolated repository.
    Future<AiConfigRepository> meliousRepo(
      List<String> providerModelIds,
    ) async {
      final aiRepo = isolatedRepo();
      await aiRepo.saveConfig(
        _provider(
          id: 'p-melious-choice',
          type: InferenceProviderType.melious,
          name: 'Melious.ai',
          baseUrl: 'https://api.melious.ai/v1',
          apiKey: 'melious-key',
        ),
        fromSync: true,
      );
      for (final providerModelId in providerModelIds) {
        await aiRepo.saveConfig(
          _audioModel(
            id: 'm-melious-$providerModelId',
            providerId: 'p-melious-choice',
            name: providerModelId,
            providerModelId: providerModelId,
          ),
          fromSync: true,
        );
      }
      return aiRepo;
    }

    // Since Melious seed generation 2 the bundled profile transcribes with
    // Whisper Large v3; discovery must agree, or every surface without an
    // explicit target (onboarding's first capture included) keeps landing on
    // the Voxtral chat path the profile moved off.
    test(
      'prefers the seeded Whisper Large v3 default over Voxtral chat audio',
      () async {
        final aiRepo = await meliousRepo([
          meliousVoxtralSmall24B2507ModelId,
          meliousWhisperLargeV3ModelId,
          meliousWhisperLargeV3TurboModelId,
        ]);

        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['whisper default']);

        final svc = buildService(repo: aiRepo, cloud: mockCloud);
        final result = await svc.transcribe(file.path);

        expect(result, 'whisper default');
        expect(
          _verifyGenerateWithAudio(mockCloud).model,
          meliousWhisperLargeV3ModelId,
        );
      },
    );

    test(
      'falls back to another Melious transcription model without Whisper v3',
      () async {
        final aiRepo = await meliousRepo([
          meliousVoxtralSmall24B2507ModelId,
          meliousWhisperLargeV3TurboModelId,
        ]);

        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['whisper turbo']);

        final svc = buildService(repo: aiRepo, cloud: mockCloud);
        final result = await svc.transcribe(file.path);

        expect(result, 'whisper turbo');
        expect(
          _verifyGenerateWithAudio(mockCloud).model,
          meliousWhisperLargeV3TurboModelId,
        );
      },
    );

    test(
      'still uses Voxtral chat audio when no transcription model exists',
      () async {
        final aiRepo = await meliousRepo([
          meliousVoxtralSmall24B2507ModelId,
        ]);

        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['voxtral fallback']);

        final svc = buildService(repo: aiRepo, cloud: mockCloud);
        final result = await svc.transcribe(file.path);

        expect(result, 'voxtral fallback');
        expect(
          _verifyGenerateWithAudio(mockCloud).model,
          meliousVoxtralSmall24B2507ModelId,
        );
      },
    );

    test(
      'forwards dictionary terms to Mistral chat audio when Qwen is unavailable',
      () async {
        final aiRepo = isolatedRepo();
        await aiRepo.saveConfig(
          _provider(
            id: 'p-gemini-mistral-choice',
            baseUrl: 'https://api.gemini.test',
          ),
          fromSync: true,
        );
        await aiRepo.saveConfig(
          _audioModel(
            id: 'm-gemini-mistral-choice',
            providerId: 'p-gemini-mistral-choice',
          ),
          fromSync: true,
        );
        await aiRepo.saveConfig(
          _provider(
            id: 'p-mistral-offline-choice',
            type: InferenceProviderType.mistral,
            name: 'Mistral',
            baseUrl: 'https://api.mistral.ai/v1',
            apiKey: 'mistral-key',
          ),
          fromSync: true,
        );
        await aiRepo.saveConfig(
          _audioModel(
            id: 'm-mistral-offline-choice',
            providerId: 'p-mistral-offline-choice',
            name: 'Voxtral Mini Transcribe',
            providerModelId: 'voxtral-mini-latest',
          ),
          fromSync: true,
        );

        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['mistral biased']);

        final svc = buildService(repo: aiRepo, cloud: mockCloud);
        final result = await svc.transcribe(
          file.path,
          knownTerms: const ['Claude Code', 'macOS'],
        );

        expect(result, 'mistral biased');
        final args = _verifyGenerateWithAudio(mockCloud);
        expect(args.model, 'voxtral-mini-latest');
        expect(args.speechDictionaryTerms, ['Claude Code', 'macOS']);
      },
    );
  });

  group('speech dictionary', () {
    final provider = _provider(
      id: 'p-dict',
      name: 'Dictionary Provider',
    ) as AiConfigInferenceProvider;
    final model = _audioModel(
      id: 'm-dict',
      providerId: 'p-dict',
      providerModelId: 'dict-model',
    ) as AiConfigModel;

    SpeechDictionaryEntry entry(
      String term, {
      List<String>? categoryIds,
      List<String>? misheardAs,
    }) => SpeechDictionaryEntry(
      id: 'entry-$term',
      createdAt: _createdAt,
      updatedAt: _createdAt,
      term: term,
      vectorClock: null,
      categoryIds: categoryIds,
      misheardAs: misheardAs,
    );

    MockJournalDb dictionaryOf(List<SpeechDictionaryEntry> entries) {
      final db = MockJournalDb();
      when(db.getAllSpeechDictionaryEntries).thenAnswer((_) async => entries);
      return db;
    }

    test(
      'hints the engine with the expected words, then the entries that '
      'reach the category, and yields the words as it heard them',
      () async {
        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['Vanja met ', 'Frieda Kellsen.']);
        final svc = buildService(
          repo: sharedRepo,
          cloud: mockCloud,
          journalDb: dictionaryOf([
            entry('Frida Kjellsen'),
            entry('Floe Survey', categoryIds: ['cat-ice']),
            entry('Penguin Parliament', categoryIds: ['cat-other']),
          ]),
        );

        final chunks = await svc
            .transcribeStream(
              file.path,
              knownTerms: const ['Wanja'],
              dictionaryCategoryId: 'cat-ice',
              target: (provider: provider, model: model),
            )
            .toList();

        expect(
          _verifyGenerateWithAudio(mockCloud).speechDictionaryTerms,
          ['Wanja', 'Frida Kjellsen', 'Floe Survey'],
        );
        expect(chunks, ['Vanja met ', 'Frieda Kellsen.']);
      },
    );

    test(
      'hints the engine with the names of the people filed in the category, '
      'ahead of its dictionary entries',
      () async {
        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['Pip waddled in.']);
        final db = dictionaryOf([
          entry('Floe Survey', categoryIds: ['cat-ice']),
        ]);
        when(db.getRelationships).thenAnswer(
          (_) async => [
            testPerson('pip', 'Commander Pip Frostbeak', categoryId: 'cat-ice'),
            testPerson('rockhop', 'Captain Rockhop', categoryId: 'cat-other'),
          ],
        );
        final svc = buildService(
          repo: sharedRepo,
          cloud: mockCloud,
          journalDb: db,
        );

        await svc
            .transcribeStream(
              file.path,
              dictionaryCategoryId: 'cat-ice',
              target: (provider: provider, model: model),
            )
            .toList();

        expect(
          _verifyGenerateWithAudio(mockCloud).speechDictionaryTerms,
          ['Commander Pip Frostbeak', 'Floe Survey'],
        );
      },
    );

    test(
      'hints and proposes the names of the categories too, before the '
      'dictionary — never a private or inactive one',
      () async {
        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['What is overdue in Lotty?']);
        final db = dictionaryOf([entry('Waddle')]);
        when(db.getAllCategories).thenAnswer(
          (_) async => [
            categoryMindfulness.copyWith(id: 'c-1', name: 'Lotti'),
            categoryMindfulness.copyWith(
              id: 'c-2',
              name: 'Secret',
              private: true,
            ),
            categoryMindfulness.copyWith(
              id: 'c-3',
              name: 'Retired',
              active: false,
            ),
          ],
        );
        final svc = buildService(
          repo: sharedRepo,
          cloud: mockCloud,
          journalDb: db,
        );

        final words = await svc.transcribe(
          file.path,
          target: (provider: provider, model: model),
        );

        expect(
          _verifyGenerateWithAudio(mockCloud).speechDictionaryTerms,
          ['Lotti', 'Waddle'],
        );
        expect(words, 'What is overdue in Lotty?');
        final proposed = await svc.proposeCorrections(words);
        expect(proposalsOf(proposed), [(heard: 'Lotty', term: 'Lotti')]);
        expect(proposed.single.isPending, isTrue);
      },
    );

    test(
      'without a category only the entries for every category reach it, and '
      'an unreadable dictionary costs the hint, never the words',
      () async {
        final file = await audioFile();
        final mockCloud = MockCloudInferenceRepository();
        _stubGenerateWithAudio(mockCloud, ['Vanja.']);
        final globalOnly = buildService(
          repo: sharedRepo,
          cloud: mockCloud,
          journalDb: dictionaryOf([
            entry('Waddle'),
            entry('Floe Survey', categoryIds: ['cat-ice']),
          ]),
        );

        await globalOnly.transcribe(
          file.path,
          target: (provider: provider, model: model),
        );
        expect(
          _verifyGenerateWithAudio(mockCloud).speechDictionaryTerms,
          ['Waddle'],
        );

        final broken = MockJournalDb();
        when(
          broken.getAllSpeechDictionaryEntries,
        ).thenThrow(StateError('db closed'));
        final unreadable = buildService(
          repo: sharedRepo,
          cloud: mockCloud,
          journalDb: broken,
        );
        expect(
          await unreadable.transcribe(
            file.path,
            target: (provider: provider, model: model),
          ),
          'Vanja.',
          reason: 'no terms, so no hint',
        );
        expect(
          _verifyGenerateWithAudio(mockCloud).speechDictionaryTerms,
          isEmpty,
        );
      },
    );

    group('proposeCorrections', () {
      final editor = (_audioModel(
        id: 'm-editor',
        providerId: 'p-dict',
        providerModelId: 'editor-model',
      ) as AiConfigModel).copyWith(supportsFunctionCalling: true);

      /// Streams the correction call's arguments in two fragments, the way
      /// providers send them.
      void stubCorrection(
        MockCloudInferenceRepository cloud,
        List<Map<String, String>> corrections, {
        String toolName = transcriptCorrectionToolName,
      }) {
        final arguments = jsonEncode({
          TranscriptNameCorrectionToolArgs.corrections: corrections,
        });
        final half = arguments.length ~/ 2;
        ChatStreamEvent fragment(
          String text, {
          bool first = false,
        }) => ChatStreamEvent(
          id: 'resp',
          object: 'chat.completion.chunk',
          created: 0,
          choices: [
            ChatStreamChoice(
              index: 0,
              delta: ChatDelta(
                toolCalls: [
                  ToolCallDelta(
                    index: 0,
                    id: first ? 'call-1' : null,
                    function: FunctionCallDelta(
                      name: first ? toolName : null,
                      arguments: text,
                    ),
                  ),
                ],
              ),
            ),
          ],
          usage: first
              ? null
              : const Usage(
                  promptTokens: 30,
                  completionTokens: 6,
                  totalTokens: 36,
                ),
        );
        when(
          () => cloud.generate(
            any(),
            model: any(named: 'model'),
            temperature: any(named: 'temperature'),
            baseUrl: any(named: 'baseUrl'),
            apiKey: any(named: 'apiKey'),
            provider: any(named: 'provider'),
            systemMessage: any(named: 'systemMessage'),
            tools: any(named: 'tools'),
            toolChoice: any(named: 'toolChoice'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).thenAnswer(
          (_) => Stream.fromIterable([
            fragment(arguments.substring(0, half), first: true),
            fragment(arguments.substring(half)),
          ]),
        );
      }

      const heard = 'We moved the build to Cuban Eddies today.';
      const kubernetesCorrection = {
        'heard': 'Cuban Eddies',
        'term': 'Kubernetes',
        'context': 'to Cuban Eddies today',
      };

      test(
        'answers with the quoted corrections as proposals, learns nothing, '
        'and records the call with the transcription spend',
        () async {
          final bench = registerInteractionCapture();
          final mockCloud = MockCloudInferenceRepository();
          stubCorrection(mockCloud, [kubernetesCorrection]);
          final dictionary = MockSpeechDictionaryRepository();
          final svc = buildService(
            repo: sharedRepo,
            cloud: mockCloud,
            journalDb: dictionaryOf([entry('Kubernetes')]),
            dictionary: dictionary,
          );

          final proposed = await svc.proposeCorrections(
            heard,
            target: (provider: provider, model: editor),
          );

          expect(proposalsOf(proposed), [
            (heard: 'Cuban Eddies', term: 'Kubernetes'),
          ]);
          expect(proposed.single.isPending, isTrue);
          expect(
            acceptingAll(heard, proposed),
            'We moved the build to Kubernetes today.',
          );
          verifyZeroInteractions(dictionary);
          final sent =
              verify(
                    () => mockCloud.generate(
                      captureAny(),
                      model: 'editor-model',
                      temperature: any(named: 'temperature'),
                      baseUrl: any(named: 'baseUrl'),
                      apiKey: any(named: 'apiKey'),
                      provider: any(named: 'provider'),
                      systemMessage: any(named: 'systemMessage'),
                      tools: [transcriptCorrectionTool],
                      toolChoice: any(named: 'toolChoice'),
                      impactCollector: any(named: 'impactCollector'),
                    ),
                  ).captured.single
                  as String;
          expect(sent, contains('**Entry Notes:**\n$heard'));
          expect(sent, contains('- Kubernetes'));
          final events = capturedEvents(bench);
          expect(
            events.single.interactionKind,
            AiInteractionKind.textGeneration,
          );
          expect(events.single.inputTokens, 30);
        },
      );

      test(
        'proposes a misheard name of a person in the category even when the '
        'category has no dictionary entries',
        () async {
          final mockCloud = MockCloudInferenceRepository();
          stubCorrection(mockCloud, [
            {
              'heard': 'Frost Peak',
              'term': 'Frostbeak',
              'context': 'Pip Frost Peak called',
            },
          ]);
          final db = dictionaryOf(const []);
          when(db.getRelationships).thenAnswer(
            (_) async => [
              testPerson(
                'pip',
                'Commander Pip Frostbeak',
                categoryId: 'cat-ice',
              ),
            ],
          );
          final svc = buildService(
            repo: sharedRepo,
            cloud: mockCloud,
            journalDb: db,
          );

          final proposed = await svc.proposeCorrections(
            'Commander Pip Frost Peak called.',
            target: (provider: provider, model: editor),
            dictionaryCategoryId: 'cat-ice',
          );

          expect(proposalsOf(proposed), [
            (heard: 'Frost Peak', term: 'Frostbeak'),
          ]);
        },
      );

      test(
        'proposes nothing when no entry reaches the words, the text is '
        'empty, the call fails, or the model reports nothing usable',
        () async {
          final mockCloud = MockCloudInferenceRepository();
          final empty = buildService(
            repo: sharedRepo,
            cloud: mockCloud,
            journalDb: dictionaryOf([
              entry('Kubernetes', categoryIds: ['cat-other']),
            ]),
          );
          expect(
            await empty.proposeCorrections(
              heard,
              target: (provider: provider, model: editor),
            ),
            isEmpty,
          );
          verifyZeroInteractions(mockCloud);

          final svc = buildService(
            repo: sharedRepo,
            cloud: mockCloud,
            journalDb: dictionaryOf([entry('Kubernetes')]),
          );
          expect(
            await svc.proposeCorrections(
              '  ',
              target: (provider: provider, model: editor),
            ),
            isEmpty,
          );
          verifyZeroInteractions(mockCloud);

          // A proposal the code refuses: the quoted context is not there.
          stubCorrection(mockCloud, [
            {...kubernetesCorrection, 'context': 'not in the transcript'},
          ]);
          expect(
            await svc.proposeCorrections(
              heard,
              target: (provider: provider, model: editor),
            ),
            isEmpty,
          );

          when(
            () => mockCloud.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: any(named: 'provider'),
              systemMessage: any(named: 'systemMessage'),
              tools: any(named: 'tools'),
              toolChoice: any(named: 'toolChoice'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).thenAnswer((_) => Stream.error(Exception('offline')));
          expect(
            await svc.proposeCorrections(
              heard,
              target: (provider: provider, model: editor),
            ),
            isEmpty,
          );
        },
      );

      test(
        "a Melious correction model's impact is collected with the call",
        () async {
          final melious = _provider(
            id: 'p-melious-editor',
            type: InferenceProviderType.melious,
            name: 'Melious',
          ) as AiConfigInferenceProvider;
          final mockCloud = MockCloudInferenceRepository();
          stubCorrection(mockCloud, [kubernetesCorrection]);
          final svc = buildService(
            repo: sharedRepo,
            cloud: mockCloud,
            journalDb: dictionaryOf([entry('Kubernetes')]),
          );

          expect(
            await svc.proposeCorrections(
              heard,
              target: (provider: melious, model: editor),
            ),
            hasLength(1),
          );
          verify(
            () => mockCloud.generate(
              any(),
              model: any(named: 'model'),
              temperature: any(named: 'temperature'),
              baseUrl: any(named: 'baseUrl'),
              apiKey: any(named: 'apiKey'),
              provider: melious,
              systemMessage: any(named: 'systemMessage'),
              tools: any(named: 'tools'),
              toolChoice: any(named: 'toolChoice'),
              impactCollector: any(named: 'impactCollector', that: isNotNull),
            ),
          ).called(1);
        },
      );

      test(
        "joins the transcription's work: its attribution, task and "
        'category, left open for the caller to finalize',
        () async {
          final bench = registerInteractionCapture();
          final mockCloud = MockCloudInferenceRepository();
          stubCorrection(mockCloud, [kubernetesCorrection]);
          final svc = buildService(
            repo: sharedRepo,
            cloud: mockCloud,
            journalDb: dictionaryOf([entry('Kubernetes')]),
          );

          await svc.proposeCorrections(
            heard,
            target: (provider: provider, model: editor),
            attributionSession: AiAttributionSession(
              id: 'transcript-work',
              workType: AiWorkType.audioTranscription,
              initiator: makeAiActor(),
              trigger: const AiTriggerSnapshot(type: AiTriggerType.manual),
              startedAt: DateTime.utc(2026, 7, 19, 10),
              taskId: 'task-1',
              categoryId: 'category-1',
            ),
          );

          final recorded = verify(
            () => bench.service.recordInteraction(
              attributionId: captureAny(named: 'attributionId'),
              event: captureAny(named: 'event'),
            ),
          ).captured;
          expect(recorded[0], 'transcript-work');
          final event = recorded[1] as AiConsumptionEvent;
          expect(event.taskId, 'task-1');
          expect(event.categoryId, 'category-1');
          verifyNever(() => bench.service.begin(any()));
          verifyNever(
            () => bench.service.prepareCompletion(
              attributionId: any(named: 'attributionId'),
              outputs: any(named: 'outputs'),
              status: any(named: 'status'),
              errorCode: any(named: 'errorCode'),
              errorSummary: any(named: 'errorSummary'),
            ),
          );
        },
      );

      test('without a model, sound and spelling still propose', () async {
        final mockCloud = MockCloudInferenceRepository();
        final svc = buildService(
          repo: sharedRepo,
          cloud: mockCloud,
          journalDb: dictionaryOf([entry('Frida Kjellsen')]),
        );

        expect(
          proposalsOf(await svc.proposeCorrections('Mit Frieda Kellsen.')),
          [
            (heard: 'Frieda', term: 'Frida'),
            (heard: 'Kellsen', term: 'Kjellsen'),
          ],
        );
        verifyZeroInteractions(mockCloud);
      });
    });
  });
}
