import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/repository/cloud_inference_generate_more.dart';
import 'package:lotti/features/ai/repository/cloud_inference_request_helpers.dart';
import 'package:lotti/features/ai/repository/gemini_inference_repository.dart'
    show GeneratedImage;
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_transcription_repository.dart';
import 'package:lotti/features/ai/repository/ollama_inference_repository.dart'
    show OllamaPullProgress;
import 'package:lotti/features/ai/repository/omlx_transcription_repository.dart';
import 'package:lotti/features/ai/repository/openai_transcription_repository.dart';
import 'package:lotti/features/ai/repository/voxtral_inference_repository.dart';
import 'package:lotti/features/ai/repository/whisper_inference_repository.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart' hide GeneratedImage;

import '../../../mocks/mocks.dart';

class _ClientHelpers extends CloudInferenceRequestHelpers {
  const new(this.client);

  final OpenAIClient client;

  @override
  OpenAIClient createClient({
    required String baseUrl,
    required String apiKey,
  }) => client;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(Uri.parse('http://example.com'));
    registerFallbackValue(FakeBaseRequest());
    registerFallbackValue(FakeChatCompletionCreateRequest());
    registerFallbackValue(FakeAiConfigInferenceProvider());
  });

  late MockSherpaTranscriptionRepository sherpaRepo;
  late MockTinyAsrTranscriptionRepository tinyAsrRepo;
  late MockHttpClient httpClient;
  late MockOllamaInferenceRepository ollamaRepo;
  late MockGeminiInferenceRepository geminiRepo;
  late MockDashScopeInferenceRepository dashScopeRepo;
  late MistralInferenceRepository mistralRepo;
  late MeliousInferenceRepository meliousRepo;
  late MistralTranscriptionRepository mistralTranscriptionRepo;
  late WhisperInferenceRepository whisperRepo;
  late OmlxTranscriptionRepository omlxTranscriptionRepo;
  late VoxtralInferenceRepository voxtralRepo;
  late OpenAiTranscriptionRepository openAiTranscriptionRepo;
  late ProviderContainer container;
  late CloudInferenceGenerateMore generateMore;
  late MockDomainLogger domainLogger;

  const baseUrl = 'http://localhost:8084';
  const model = 'gpt-4';
  const prompt = 'transcribe this';

  AiConfigInferenceProvider providerOfType(InferenceProviderType type) {
    return AiConfig.inferenceProvider(
      id: 'provider-$type',
      name: 'Provider',
      baseUrl: baseUrl,
      apiKey: 'key',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: type,
    ) as AiConfigInferenceProvider;
  }

  CloudInferenceGenerateMore createGenerateMore({
    CloudInferenceRequestHelpers helpers = const CloudInferenceRequestHelpers(),
    MeliousInferenceRepository? meliousRepository,
    MistralInferenceRepository? mistralRepository,
    OmlxTranscriptionRepository? omlxRepository,
    OpenAiTranscriptionRepository? openAiTranscriptionRepository,
  }) {
    return CloudInferenceGenerateMore(
      sherpaRepository: () => sherpaRepo,
      tinyAsrRepository: () => tinyAsrRepo,
      ollamaRepository: ollamaRepo,
      geminiRepository: geminiRepo,
      dashScopeRepository: dashScopeRepo,
      mistralRepository: mistralRepository ?? mistralRepo,
      meliousRepository: meliousRepository ?? meliousRepo,
      mistralTranscriptionRepository: mistralTranscriptionRepo,
      whisperRepository: whisperRepo,
      omlxTranscriptionRepository: omlxRepository ?? omlxTranscriptionRepo,
      voxtralRepository: voxtralRepo,
      openAiTranscriptionRepository:
          openAiTranscriptionRepository ?? openAiTranscriptionRepo,
      helpers: helpers,
      domainLogger: domainLogger,
    );
  }

  for (final type in [
    InferenceProviderType.sherpa,
    InferenceProviderType.tinyAsr,
  ]) {
    test('${type.name} rejects chat history rather than selecting the HTTP '
        'route', () {
      expect(
        () => generateMore.generateWithMessages(
          messages: [
            const UserMessage(content: UserTextContent('private prompt')),
          ],
          model: 'local',
          temperature: null,
          provider: providerOfType(type),
        ),
        throwsUnsupportedError,
      );
      verifyNever(() => httpClient.send(any()));
    });

    test('${type.name} audio routes to its own runner without HTTP', () async {
      ChatStreamEvent chunk(String content) => ChatStreamEvent(
        id: content,
        object: 'chat.completion.chunk',
        created: 0,
        choices: [
          ChatStreamChoice(index: 0, delta: ChatDelta(content: content)),
        ],
      );
      when(
        () => sherpaRepo.transcribeAudio(model: 'local', audioBase64: 'audio'),
      ).thenAnswer((_) => Stream.value(chunk('sherpa')));
      when(
        () => tinyAsrRepo.transcribeAudio(model: 'local', audioBase64: 'audio'),
      ).thenAnswer((_) => Stream.value(chunk('tinyAsr')));
      final result = await generateMore
          .generateWithAudio(
            'transcribe',
            model: 'local',
            audioBase64: 'audio',
            baseUrl: '',
            apiKey: '',
            provider: providerOfType(type),
            speechDictionaryTerms: ['Lotti'],
          )
          .toList();
      expect(result.map((event) => event.id), [type.name]);
      verifyNever(() => httpClient.send(any()));
    });
  }

  setUp(() {
    domainLogger = MockDomainLogger();
    sherpaRepo = MockSherpaTranscriptionRepository();
    tinyAsrRepo = MockTinyAsrTranscriptionRepository();
    httpClient = MockHttpClient();
    ollamaRepo = MockOllamaInferenceRepository();
    geminiRepo = MockGeminiInferenceRepository();
    dashScopeRepo = MockDashScopeInferenceRepository();
    mistralRepo = MistralInferenceRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    meliousRepo = MeliousInferenceRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    mistralTranscriptionRepo = MistralTranscriptionRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    whisperRepo = WhisperInferenceRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    omlxTranscriptionRepo = OmlxTranscriptionRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    voxtralRepo = VoxtralInferenceRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    openAiTranscriptionRepo = OpenAiTranscriptionRepository(
      domainLogger: MockDomainLogger(),
      httpClient: httpClient,
    );
    container = ProviderContainer();
    generateMore = createGenerateMore();
  });

  tearDown(() {
    httpClient.close();
    container.dispose();
  });

  group('generateWithAudio routing', () {
    for (final type in [
      InferenceProviderType.mistral,
      InferenceProviderType.lotti,
    ]) {
      test(
        "${type.name}: hands on when Mistral's transcription says each part was spoken, "
        'and takes a transcript without it',
        () async {
          Future<(String?, List<AudioTimedSegment>?)> transcribe(
            Map<String, Object?> answer,
          ) async {
            when(() => httpClient.send(any())).thenAnswer(
              (_) async => http.StreamedResponse(
                Stream.value(utf8.encode(jsonEncode(answer))),
                200,
              ),
            );
            List<AudioTimedSegment>? heard;
            final events = await generateMore
                .generateWithAudio(
                  prompt,
                  model: 'voxtral-mini-transcribe-2602',
                  audioBase64: base64Encode([1, 2, 3]),
                  baseUrl: baseUrl,
                  apiKey: 'key',
                  provider: providerOfType(type),
                  onSegments: (segments) => heard = segments,
                )
                .toList();
            return (events.single.textDelta, heard);
          }

          final (words, heard) = await transcribe({
            'text': 'It snowed.',
            'segments': [
              {'text': 'It snowed.', 'start': 0, 'end': 1.5},
            ],
          });
          expect(words, 'It snowed.');
          expect(heard, const [
            AudioTimedSegment(
              text: 'It snowed.',
              startMilliseconds: 0,
              endMilliseconds: 1500,
            ),
          ]);
          expect(await transcribe({'text': 'It snowed.'}), (
            'It snowed.',
            null,
          ));
        },
      );
    }

    for (final type in [
      InferenceProviderType.mistral,
      InferenceProviderType.lotti,
    ]) {
      test(
        '${type.name}: routes Mistral instruction-following Voxtral through MP3 chat audio',
        () async {
          final mistralRepository = _FakeMistralInferenceRepository();
          addTearDown(mistralRepository.close);
          final mistralGenerateMore = createGenerateMore(
            mistralRepository: mistralRepository,
          );
          final mistralProvider = providerOfType(
            type,
          );

          final chunks = await mistralGenerateMore
              .generateWithAudio(
                prompt,
                model: 'voxtral-small-latest',
                audioBase64: 'mistral-audio',
                baseUrl: mistralProvider.baseUrl,
                apiKey: mistralProvider.apiKey,
                provider: mistralProvider,
                maxCompletionTokens: 768,
                speechDictionaryTerms: const ['Lotti', 'Voxtral'],
              )
              .toList();

          expect(chunks.single.id, 'mistral-voxtral-chat');
          expect(
            chunks.single.choices?.single.delta.content,
            'mistral voxtral chat text',
          );
          final request = mistralRepository.chatAudioCalls.single;
          expect(request.model, 'voxtral-small-latest');
          expect(request.audioBase64, 'mistral-audio');
          expect(request.baseUrl, baseUrl);
          expect(request.apiKey, 'key');
          expect(request.maxCompletionTokens, 768);
          expect(request.prompt, contains('SPEECH DICTIONARY'));
          expect(request.prompt, contains('"Lotti"'));
          expect(request.prompt, contains('"Voxtral"'));
        },
      );
    }

    test(
      'requests usage for OpenAI chat audio at the actual request URL',
      () async {
        final client = MockOpenAIClient();
        when(() => client.chatCompletions.createStream(any())).thenAnswer(
          (_) => const Stream.empty(),
        );
        await generateMore
            .generateWithAudio(
              prompt,
              model: 'gpt-audio',
              audioBase64: 'openai-audio',
              baseUrl: 'https://api.openai.com/v1',
              apiKey: 'key',
              provider: providerOfType(InferenceProviderType.openAi),
              overrideClient: client,
            )
            .drain<void>();
        final request =
            verify(() => client.chatCompletions.createStream(captureAny()))
                    .captured
                    .single
                as ChatCompletionCreateRequest;
        expect(request.toJson()['stream_options'], {'include_usage': true});
      },
    );

    test(
      'gives OpenAI transcription models the speech dictionary in their '
      'prompt',
      () async {
        final openAi = _FakeOpenAiTranscriptionRepository();
        final openAiProvider = providerOfType(InferenceProviderType.openAi);

        await createGenerateMore(openAiTranscriptionRepository: openAi)
            .generateWithAudio(
              prompt,
              model: 'gpt-4o-transcribe',
              audioBase64: 'openai-audio',
              baseUrl: openAiProvider.baseUrl,
              apiKey: openAiProvider.apiKey,
              provider: openAiProvider,
              speechDictionaryTerms: const ['Frida Kjellsen', 'Wanja'],
            )
            .drain<void>();

        final sent = openAi.prompts.single!;
        expect(sent, startsWith(prompt));
        expect(sent, contains('"Frida Kjellsen"'));
        expect(sent, contains('"Wanja"'));
      },
    );

    test(
      'routes Whisper provider through the transcription endpoint',
      () async {
        const audioBase64 = 'audio-base64';
        const transcript = 'the whisper transcript';
        final whisperProvider = providerOfType(InferenceProviderType.whisper);

        when(
          () => httpClient.post(
            Uri.parse('$baseUrl/v1/audio/transcriptions'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'model': model, 'audio': audioBase64}),
          ),
        ).thenAnswer(
          (_) async => http.Response(jsonEncode({'text': transcript}), 200),
        );

        final response = await generateMore
            .generateWithAudio(
              prompt,
              model: model,
              audioBase64: audioBase64,
              baseUrl: whisperProvider.baseUrl,
              apiKey: whisperProvider.apiKey,
              provider: whisperProvider,
            )
            .first;

        expect(response.id, startsWith('whisper-'));
        expect(response.choices?.single.delta.content, transcript);
        verify(
          () => httpClient.post(
            Uri.parse('$baseUrl/v1/audio/transcriptions'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'model': model, 'audio': audioBase64}),
          ),
        ).called(1);
      },
    );

    test(
      'routes oMLX Whisper through the OpenAI-compatible transcription endpoint',
      () async {
        const audioBase64 = 'audio-base64';
        const transcript = 'the oMLX whisper transcript';
        final omlxProvider = providerOfType(
          InferenceProviderType.omlx,
        ).copyWith(baseUrl: 'http://127.0.0.1:8003/v1');

        when(() => httpClient.send(any())).thenAnswer((_) async {
          return http.StreamedResponse(
            Stream.value(utf8.encode(jsonEncode({'text': transcript}))),
            200,
          );
        });

        final response = await generateMore
            .generateWithAudio(
              prompt,
              model: omlxWhisperLargeV3ModelId,
              audioBase64: audioBase64,
              baseUrl: omlxProvider.baseUrl,
              apiKey: omlxProvider.apiKey,
              provider: omlxProvider,
            )
            .first;

        expect(response.id, startsWith('omlx-transcription-'));
        expect(response.choices?.single.delta.content, transcript);

        final captured = verify(
          () => httpClient.send(captureAny()),
        ).captured;
        expect(captured, hasLength(1));
        final request = captured.single as http.MultipartRequest;
        expect(
          request.url.toString(),
          equals('http://127.0.0.1:8003/v1/audio/transcriptions'),
        );
        expect(request.headers['Authorization'], equals('Bearer key'));
        expect(request.fields['model'], equals(omlxWhisperLargeV3ModelId));
      },
    );

    test(
      'routes Melious transcription models through Melious repository',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);

        final chunks = await meliousGenerateMore
            .generateWithAudio(
              prompt,
              model: 'openai/whisper-large-v3',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              speechDictionaryTerms: const ['Lotti', 'Voxtral'],
            )
            .toList();

        expect(chunks.single.id, 'melious-transcription');
        expect(chunks.single.choices?.single.delta.content, 'melious text');
        expect(meliousRepository.audioCalls, hasLength(1));
        expect(
          meliousRepository.audioCalls.single,
          (
            model: 'openai/whisper-large-v3',
            audioBase64: 'melious-audio',
            baseUrl: baseUrl,
            apiKey: 'key',
            contextBiasTerms: const ['Lotti', 'Voxtral'],
            impactCollector: null,
          ),
        );
      },
    );

    test(
      'hands the impact collector to Melious transcription models',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);
        final impactCollector = InferenceImpactCollector();

        await meliousGenerateMore
            .generateWithAudio(
              prompt,
              model: 'openai/whisper-large-v3',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              impactCollector: impactCollector,
            )
            .drain<void>();

        // Without this the collector reaches the router and is dropped on the
        // transcription branch, so a transcription's cost and environmental
        // impact are never recorded.
        expect(
          meliousRepository.audioCalls.single.impactCollector,
          same(impactCollector),
        );
      },
    );

    test(
      'routes Melious Voxtral chat-audio models through chat completions',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);

        final chunks = await meliousGenerateMore
            .generateWithAudio(
              prompt,
              model: 'voxtral-small-24b-2507',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              speechDictionaryTerms: const ['Lotti', 'Voxtral'],
            )
            .toList();

        expect(chunks.single.id, 'melious-voxtral-chat');
        expect(
          chunks.single.choices?.single.delta.content,
          'melious voxtral chat text',
        );
        expect(
          meliousRepository.audioCalls,
          isEmpty,
          reason:
              'Bare Voxtral ids are Melious chat-audio models; routing them '
              'through /audio/transcriptions drops usage and impact metadata.',
        );
        final request = meliousRepository.chatAudioCalls.single;
        expect(request.model, 'voxtral-small-24b-2507');
        expect(request.audioBase64, 'melious-audio');
        expect(request.baseUrl, meliousProvider.baseUrl);
        expect(request.apiKey, meliousProvider.apiKey);
        expect(request.prompt, contains('SPEECH DICTIONARY'));
        expect(request.prompt, contains('"Lotti"'));
        expect(request.prompt, contains('"Voxtral"'));
      },
    );

    test(
      'does not add a speech dictionary to chat audio without terms',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);

        await meliousGenerateMore
            .generateWithAudio(
              prompt,
              model: 'voxtral-small-24b-2507',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
            )
            .toList();

        final request = meliousRepository.chatAudioCalls.single;
        expect(request.prompt, prompt);
        expect(request.prompt, isNot(contains('SPEECH DICTIONARY')));
      },
    );

    test(
      'does not duplicate an existing speech dictionary in chat audio prompts',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);
        const promptWithDictionary =
            'Transcribe this.\n\nIMPORTANT - SPEECH DICTIONARY (MUST USE):\n'
            'Required spellings: ["Existing"]';

        await meliousGenerateMore
            .generateWithAudio(
              promptWithDictionary,
              model: 'voxtral-small-24b-2507',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              speechDictionaryTerms: const ['  Lotti  ', '', '  '],
            )
            .toList();

        final request = meliousRepository.chatAudioCalls.single;
        expect(request.prompt, contains('"Existing"'));
        expect(request.prompt, isNot(contains('"Lotti"')));
      },
    );

    test(
      'detects existing speech dictionaries case-insensitively',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);
        const promptWithDictionary =
            'Transcribe this.\n\nimportant - speech dictionary (must use):\n'
            'Required spellings: ["Existing"]';

        await meliousGenerateMore
            .generateWithAudio(
              promptWithDictionary,
              model: 'voxtral-small-24b-2507',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              speechDictionaryTerms: const ['Lotti'],
            )
            .toList();

        final request = meliousRepository.chatAudioCalls.single;
        expect(request.prompt, contains('"Existing"'));
        expect(request.prompt, isNot(contains('"Lotti"')));
      },
    );

    test(
      'uses only the speech dictionary for blank chat audio prompts',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);

        await meliousGenerateMore
            .generateWithAudio(
              ' \n ',
              model: 'voxtral-small-24b-2507',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              speechDictionaryTerms: const ['Lotti'],
            )
            .toList();

        final request = meliousRepository.chatAudioCalls.single;
        expect(request.prompt, contains('IMPORTANT - SPEECH DICTIONARY'));
        expect(request.prompt, contains('"Lotti"'));
        expect(request.prompt, isNot(contains(' \n \n\nIMPORTANT')));
      },
    );

    test(
      'caps chat audio speech dictionary terms at 100',
      () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        final meliousGenerateMore = createGenerateMore(
          meliousRepository: meliousRepository,
        );
        final meliousProvider = providerOfType(InferenceProviderType.melious);

        await meliousGenerateMore
            .generateWithAudio(
              prompt,
              model: 'voxtral-small-24b-2507',
              audioBase64: 'melious-audio',
              baseUrl: meliousProvider.baseUrl,
              apiKey: meliousProvider.apiKey,
              provider: meliousProvider,
              speechDictionaryTerms: [
                for (var i = 0; i < 101; i++) 'Term$i',
              ],
            )
            .toList();

        final request = meliousRepository.chatAudioCalls.single;
        expect(request.prompt, contains('"Term0"'));
        expect(request.prompt, contains('"Term99"'));
        expect(request.prompt, isNot(contains('"Term100"')));
      },
    );
  });

  test('requests usage only on the official OpenAI chat endpoint', () async {
    final client = MockOpenAIClient();
    final router = createGenerateMore(helpers: _ClientHelpers(client));
    when(() => client.chatCompletions.createStream(any())).thenAnswer(
      (_) => Stream.value(
        const ChatStreamEvent(
          id: 'usage',
          created: 1,
          choices: [],
          usage: Usage(promptTokens: 10, completionTokens: 3, totalTokens: 13),
        ),
      ),
    );
    Future<Map<String, dynamic>> send(String url) async {
      final result = await router
          .generateWithMessages(
            messages: [ChatMessage.user('hello')],
            model: model,
            temperature: 0.3,
            provider: providerOfType(InferenceProviderType.openAi)
                .copyWith(baseUrl: url),
          )
          .toList();
      expect(result.single.usage?.totalTokens, 13);
      final request =
          verify(() => client.chatCompletions.createStream(captureAny()))
                  .captured
                  .single
              as ChatCompletionCreateRequest;
      return request.toJson();
    }

    final custom = await send('https://api.openai.com.example/v1');
    expect(custom, isNot(contains('stream_options')));
    expect(await send('https://api.openai.com/v1/'), {
      ...custom,
      'stream_options': {'include_usage': true},
    });
  });

  group('generateWithMessages routing', () {
    for (final type in [
      InferenceProviderType.mistral,
      InferenceProviderType.lotti,
    ]) {
      test(
        '${type.name}: routes reasoning effort, thinking mode and the prompt cache key '
        'to the Mistral repository',
        () async {
          final fakeMistralRepository = _FakeMistralInferenceRepository();
          addTearDown(fakeMistralRepository.close);
          final mistralGenerateMore = createGenerateMore(
            mistralRepository: fakeMistralRepository,
          );
          final mistralProvider = providerOfType(type);
          const messages = [
            UserMessage(content: UserTextContent('hello')),
          ];

          final chunks = await mistralGenerateMore
              .generateWithMessages(
                messages: messages,
                model: 'mistral-small-latest',
                temperature: 0.2,
                provider: mistralProvider,
                reasoningEffort: ReasoningEffort.high,
                geminiThinkingMode: GeminiThinkingMode.medium,
                promptCacheKey: 'agent-1',
              )
              .toList();

          expect(chunks.single.id, 'mistral-messages');
          expect(fakeMistralRepository.messageCalls, hasLength(1));
          expect(fakeMistralRepository.messageCalls.single.messages, messages);
          expect(
            fakeMistralRepository.messageCalls.single.reasoningEffort,
            ReasoningEffort.high,
          );
          expect(
            fakeMistralRepository.messageCalls.single.thinkingMode,
            GeminiThinkingMode.medium,
          );
          expect(
            fakeMistralRepository.messageCalls.single.promptCacheKey,
            'agent-1',
          );
        },
      );
    }

    test('routes Melious provider to the Melious repository', () async {
      final meliousRepository = _FakeMeliousInferenceRepository();
      final meliousGenerateMore = createGenerateMore(
        meliousRepository: meliousRepository,
      );
      final meliousProvider = providerOfType(InferenceProviderType.melious);
      const messages = [
        SystemMessage(content: 'answer tersely'),
        UserMessage(content: UserTextContent('hello')),
      ];

      final chunks = await meliousGenerateMore
          .generateWithMessages(
            messages: messages,
            model: 'minimax/m2.7',
            temperature: 0.2,
            provider: meliousProvider,
            maxCompletionTokens: 256,
            reasoningEffort: ReasoningEffort.high,
          )
          .toList();

      expect(chunks.single.id, 'melious-messages');
      expect(chunks.single.choices?.single.delta.content, 'melious messages');
      expect(meliousRepository.messageCalls, hasLength(1));
      final call = meliousRepository.messageCalls.single;
      expect(call.messages, same(messages));
      expect(call.model, 'minimax/m2.7');
      expect(call.baseUrl, baseUrl);
      expect(call.apiKey, 'key');
      expect(call.temperature, 0.2);
      expect(call.maxCompletionTokens, 256);
      expect(call.reasoningEffort, ReasoningEffort.high);
    });

    for (final (mode, requested, expected) in [
      (GeminiThinkingMode.low, null, ReasoningEffort.none),
      (GeminiThinkingMode.high, null, null),
      (
        GeminiThinkingMode.low,
        ReasoningEffort.minimal,
        ReasoningEffort.minimal,
      ),
    ]) {
      test('sends Melious DeepSeek V4.1 Flash at level ${mode.name} with '
          'requested $requested as $expected', () async {
        final meliousRepository = _FakeMeliousInferenceRepository();
        await createGenerateMore(meliousRepository: meliousRepository)
            .generateWithMessages(
              messages: const [UserMessage(content: UserTextContent('hi'))],
              model: 'deepseek-v4.1-flash-1017',
              temperature: 0.3,
              provider: providerOfType(InferenceProviderType.melious),
              reasoningEffort: requested,
              geminiThinkingMode: mode,
            )
            .toList();

        expect(meliousRepository.messageCalls.single.reasoningEffort, expected);
      });
    }
  });

  group('generateWithMessages concatenated tool-call arguments', () {
    final ollamaProvider = providerOfType(InferenceProviderType.ollama);
    const messages = [
      UserMessage(content: UserTextContent('hello')),
    ];

    ChatStreamEvent toolCallChunk(String arguments) => ChatStreamEvent(
      id: 'chunk',
      choices: [
        ChatStreamChoice(
          index: 0,
          delta: ChatDelta(
            toolCalls: [
              ToolCallDelta(
                index: 0,
                id: 'tool-1',
                type: 'function',
                function: FunctionCallDelta(
                  name: 'function1',
                  arguments: arguments,
                ),
              ),
            ],
          ),
        ),
      ],
      object: 'chat.completion.chunk',
      created: 0,
    );

    Future<List<ChatStreamEvent>> run(String arguments) {
      when(
        () => ollamaRepo.generateTextWithMessages(
          messages: messages,
          model: 'qwen',
          temperature: 0.7,
          provider: ollamaProvider,
        ),
      ).thenAnswer((_) => Stream.value(toolCallChunk(arguments)));
      return createGenerateMore()
          .generateWithMessages(
            messages: messages,
            model: 'qwen',
            temperature: null,
            provider: ollamaProvider,
          )
          .toList();
    }

    void flagged() => domainLogger.logSampled(
      LogDomain.ai,
      'Concatenated JSON in tool call arguments from provider ollama',
      sampleKey: 'concatenated_tool_call_arguments',
      subDomain: 'CloudInferenceRepository',
      level: InsightLevel.warn,
    );

    test(
      'passes the chunk through and logs it, without the arguments',
      () async {
        final chunks = await run('{"a": 1}{"b": 2}');

        expect(
          chunks
              .single
              .choices
              ?.single
              .delta
              .toolCalls
              ?.single
              .function
              ?.arguments,
          '{"a": 1}{"b": 2}',
        );
        verify(flagged).called(1);
      },
    );

    test('does not log well-formed arguments', () async {
      await run('{"a": 1}');

      verifyNever(flagged);
    });
  });

  group('generateImage routing', () {
    test('routes Alibaba provider to the DashScope repository', () async {
      final alibabaProvider = providerOfType(InferenceProviderType.alibaba);
      when(
        () => dashScopeRepo.generateImage(
          prompt: any(named: 'prompt'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
          referenceImages: any(named: 'referenceImages'),
        ),
      ).thenAnswer(
        (_) async => const GeneratedImage(
          bytes: [1, 2, 3],
          mimeType: 'image/png',
        ),
      );

      final image = await generateMore.generateImage(
        prompt: 'a cat',
        model: 'wan2.6-image',
        provider: alibabaProvider,
      );

      expect(image.bytes, const [1, 2, 3]);
      expect(image.mimeType, 'image/png');
      verify(
        () => dashScopeRepo.generateImage(
          prompt: 'a cat',
          model: 'wan2.6-image',
          provider: alibabaProvider,
        ),
      ).called(1);
    });

    test('routes Melious provider to the Melious repository', () async {
      final meliousRepository = _FakeMeliousInferenceRepository();
      final meliousGenerateMore = createGenerateMore(
        meliousRepository: meliousRepository,
      );
      final meliousProvider = providerOfType(InferenceProviderType.melious);

      final image = await meliousGenerateMore.generateImage(
        prompt: 'a solar-powered tram',
        model: 'black-forest-labs/flux-2-klein',
        provider: meliousProvider,
      );

      expect(image.bytes, const [9, 8, 7]);
      expect(image.mimeType, 'image/png');
      expect(meliousRepository.imageCalls, hasLength(1));
      expect(
        meliousRepository.imageCalls.single,
        (
          prompt: 'a solar-powered tram',
          model: 'black-forest-labs/flux-2-klein',
          provider: meliousProvider,
        ),
      );
    });

    test('throws UnsupportedError for providers without image generation', () {
      for (final type in [
        InferenceProviderType.openAi,
        InferenceProviderType.elevenLabs,
      ]) {
        expect(
          () => generateMore.generateImage(
            prompt: 'x',
            model: model,
            provider: providerOfType(type),
          ),
          throwsA(isA<UnsupportedError>()),
          reason: '$type',
        );
      }
    });
  });

  group('installModel', () {
    test('delegates to the Ollama repository', () {
      final progress = Stream.fromIterable([
        const OllamaPullProgress(status: 'pulling', progress: 0.5),
      ]);
      when(
        () => ollamaRepo.installModel('llama3', baseUrl),
      ).thenAnswer((_) => progress);

      final result = generateMore.installModel('llama3', baseUrl);

      expect(result, same(progress));
      verify(() => ollamaRepo.installModel('llama3', baseUrl)).called(1);
    });
  });
}

class _FakeOpenAiTranscriptionRepository extends OpenAiTranscriptionRepository {
  new() : super(domainLogger: MockDomainLogger());

  final prompts = <String?>[];

  @override
  Stream<ChatStreamEvent> transcribeAudio({
    required String model,
    required String audioBase64,
    required String apiKey,
    String? prompt,
    Duration? timeout,
  }) {
    prompts.add(prompt);
    return const Stream.empty();
  }
}

class _FakeMistralInferenceRepository extends MistralInferenceRepository {
  new() : super(domainLogger: MockDomainLogger());

  final chatAudioCalls =
      <
        ({
          String model,
          String audioBase64,
          String baseUrl,
          String apiKey,
          String prompt,
          int? maxCompletionTokens,
        })
      >[];
  final messageCalls =
      <
        ({
          List<ChatMessage> messages,
          ReasoningEffort? reasoningEffort,
          GeminiThinkingMode? thinkingMode,
          String? promptCacheKey,
        })
      >[];

  @override
  Stream<ChatStreamEvent> transcribeChatAudio({
    required String model,
    required String audioBase64,
    required String baseUrl,
    required String apiKey,
    required String prompt,
    InferenceImpactCollector? impactCollector,
    int? maxCompletionTokens,
    Duration timeout = const Duration(minutes: 15),
  }) {
    chatAudioCalls.add((
      model: model,
      audioBase64: audioBase64,
      baseUrl: baseUrl,
      apiKey: apiKey,
      prompt: prompt,
      maxCompletionTokens: maxCompletionTokens,
    ));
    return Stream.value(
      _FakeMeliousInferenceRepository._chunk(
        id: 'mistral-voxtral-chat',
        content: 'mistral voxtral chat text',
      ),
    );
  }

  @override
  Stream<ChatStreamEvent> generateTextWithMessages({
    required List<ChatMessage> messages,
    required String model,
    required String baseUrl,
    required String apiKey,
    double? temperature,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    ReasoningEffort? reasoningEffort,
    GeminiThinkingMode? thinkingMode,
    String? promptCacheKey,
  }) {
    messageCalls.add((
      messages: messages,
      reasoningEffort: reasoningEffort,
      thinkingMode: thinkingMode,
      promptCacheKey: promptCacheKey,
    ));
    return Stream.value(
      _FakeMeliousInferenceRepository._chunk(
        id: 'mistral-messages',
        content: 'mistral messages',
      ),
    );
  }
}

class _FakeMeliousInferenceRepository extends MeliousInferenceRepository {
  new() : super(domainLogger: MockDomainLogger());

  final audioCalls =
      <
        ({
          String model,
          String audioBase64,
          String baseUrl,
          String apiKey,
          List<String>? contextBiasTerms,
          InferenceImpactCollector? impactCollector,
        })
      >[];
  final chatAudioCalls =
      <
        ({
          String model,
          String audioBase64,
          String baseUrl,
          String apiKey,
          String prompt,
          int? maxCompletionTokens,
        })
      >[];
  final messageCalls =
      <
        ({
          List<ChatMessage> messages,
          String model,
          String baseUrl,
          String apiKey,
          double? temperature,
          int? maxCompletionTokens,
          ReasoningEffort? reasoningEffort,
        })
      >[];
  final imageCalls =
      <
        ({
          String prompt,
          String model,
          AiConfigInferenceProvider provider,
        })
      >[];

  @override
  Stream<ChatStreamEvent> transcribeAudio({
    required String model,
    required String audioBase64,
    required String baseUrl,
    required String apiKey,
    String responseFormat = 'json',
    List<String>? contextBiasTerms,
    Duration? timeout,
    InferenceImpactCollector? impactCollector,
    void Function(List<AudioTimedSegment>)? onSegments,
  }) {
    audioCalls.add(
      (
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        contextBiasTerms: contextBiasTerms,
        impactCollector: impactCollector,
      ),
    );
    return Stream.value(
      _chunk(id: 'melious-transcription', content: 'melious text'),
    );
  }

  @override
  Stream<ChatStreamEvent> transcribeChatAudio({
    required String model,
    required String audioBase64,
    required String baseUrl,
    required String apiKey,
    required String prompt,
    InferenceImpactCollector? impactCollector,
    int? maxCompletionTokens,
    Duration timeout = const Duration(seconds: 60),
  }) {
    chatAudioCalls.add(
      (
        model: model,
        audioBase64: audioBase64,
        baseUrl: baseUrl,
        apiKey: apiKey,
        prompt: prompt,
        maxCompletionTokens: maxCompletionTokens,
      ),
    );
    return Stream.value(
      _chunk(
        id: 'melious-voxtral-chat',
        content: 'melious voxtral chat text',
      ),
    );
  }

  @override
  Stream<ChatStreamEvent> generateTextWithMessages({
    required List<ChatMessage> messages,
    required String model,
    required String baseUrl,
    required String apiKey,
    double? temperature,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    ReasoningEffort? reasoningEffort,
    InferenceImpactCollector? impactCollector,
  }) {
    messageCalls.add(
      (
        messages: messages,
        model: model,
        baseUrl: baseUrl,
        apiKey: apiKey,
        temperature: temperature,
        maxCompletionTokens: maxCompletionTokens,
        reasoningEffort: reasoningEffort,
      ),
    );
    return Stream.value(
      _chunk(id: 'melious-messages', content: 'melious messages'),
    );
  }

  @override
  Future<GeneratedImage> generateImage({
    required String prompt,
    required String model,
    required AiConfigInferenceProvider provider,
    List<ProcessedReferenceImage>? referenceImages,
    Duration timeout = const Duration(seconds: 180),
    InferenceImpactCollector? impactCollector,
  }) async {
    imageCalls.add((prompt: prompt, model: model, provider: provider));
    return const GeneratedImage(bytes: [9, 8, 7], mimeType: 'image/png');
  }

  static ChatStreamEvent _chunk({
    required String id,
    required String content,
  }) {
    return ChatStreamEvent(
      id: id,
      choices: [
        ChatStreamChoice(
          delta: ChatDelta(content: content),
          index: 0,
        ),
      ],
      object: 'chat.completion.chunk',
      created: 0,
    );
  }
}
