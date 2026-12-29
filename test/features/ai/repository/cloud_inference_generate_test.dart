import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/cloud_inference_generate.dart';
import 'package:lotti/features/ai/repository/cloud_inference_request_helpers.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_ocr_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart';
import 'chat_stream_test_helper.dart';

class _FakeChatCompletionCreateRequest extends Fake
    implements ChatCompletionCreateRequest;

class _FakeGeminiThinkingConfig extends Fake implements GeminiThinkingConfig;

class _FakeMeliousInferenceRepository extends MeliousInferenceRepository {
  new() : super(domainLogger: MockDomainLogger());

  final textCalls =
      <
        ({
          String prompt,
          String model,
          String baseUrl,
          ReasoningEffort? reasoningEffort,
          bool preferStreaming,
        })
      >[];
  final imageCalls =
      <({String prompt, String model, String baseUrl, List<String> images})>[];

  @override
  Stream<ChatStreamEvent> generateText({
    required String prompt,
    required String model,
    required String baseUrl,
    required String apiKey,
    String? systemMessage,
    double? temperature,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    ReasoningEffort? reasoningEffort,
    InferenceImpactCollector? impactCollector,
    bool preferStreaming = false,
  }) {
    textCalls.add((
      prompt: prompt,
      model: model,
      baseUrl: baseUrl,
      reasoningEffort: reasoningEffort,
      preferStreaming: preferStreaming,
    ));
    return Stream.value(_chunk('melious text'));
  }

  @override
  Stream<ChatStreamEvent> generateWithImages({
    required String prompt,
    required String model,
    required String baseUrl,
    required String apiKey,
    required List<String> images,
    String? systemMessage,
    double? temperature,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    InferenceImpactCollector? impactCollector,
  }) {
    imageCalls.add((
      prompt: prompt,
      model: model,
      baseUrl: baseUrl,
      images: images,
    ));
    return Stream.value(_chunk('melious vision'));
  }

  static ChatStreamEvent _chunk(String content) {
    return ChatStreamEvent(
      id: 'melious-response-id',
      choices: [
        ChatStreamChoice(
          delta: ChatDelta(content: content),
          index: 0,
        ),
      ],
      object: 'chat.completion.chunk',
      created: DateTime(2024, 3, 15).millisecondsSinceEpoch ~/ 1000,
    );
  }
}

class _FakeMistralInferenceRepository extends MistralInferenceRepository {
  new() : super(domainLogger: MockDomainLogger());

  final textCalls =
      <
        ({
          String prompt,
          String model,
          ReasoningEffort? reasoningEffort,
          GeminiThinkingMode? thinkingMode,
        })
      >[];

  @override
  Stream<ChatStreamEvent> generateText({
    required String prompt,
    required String model,
    required String baseUrl,
    required String apiKey,
    String? systemMessage,
    double? temperature,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    ReasoningEffort? reasoningEffort,
    GeminiThinkingMode? thinkingMode,
  }) {
    textCalls.add((
      prompt: prompt,
      model: model,
      reasoningEffort: reasoningEffort,
      thinkingMode: thinkingMode,
    ));
    return Stream.value(_FakeMeliousInferenceRepository._chunk('mistral text'));
  }

  final imageCalls =
      <
        ({
          String prompt,
          List<String> images,
          String model,
          String baseUrl,
          String? systemMessage,
          List<Tool>? tools,
          GeminiThinkingMode? thinkingMode,
        })
      >[];

  @override
  Stream<ChatStreamEvent> generateWithImages({
    required String prompt,
    required List<String> images,
    required String model,
    required String baseUrl,
    required String apiKey,
    String? systemMessage,
    double? temperature,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    GeminiThinkingMode? thinkingMode,
  }) {
    imageCalls.add((
      prompt: prompt,
      images: images,
      model: model,
      baseUrl: baseUrl,
      systemMessage: systemMessage,
      tools: tools,
      thinkingMode: thinkingMode,
    ));
    return Stream.value(
      _FakeMeliousInferenceRepository._chunk('mistral vision'),
    );
  }
}

class _FakeMistralOcrRepository extends MistralOcrRepository {
  new() : super(domainLogger: MockDomainLogger());

  final calls =
      <({String model, String baseUrl, String apiKey, List<String> images})>[];

  @override
  Stream<ChatStreamEvent> extractText({
    required String model,
    required List<String> images,
    required String baseUrl,
    required String apiKey,
    Duration timeout = MistralOcrRepository.defaultTimeout,
  }) {
    calls.add((
      model: model,
      baseUrl: baseUrl,
      apiKey: apiKey,
      images: images,
    ));
    return Stream.value(
      const ChatStreamEvent(
        id: 'mistral-ocr-response-id',
        choices: [
          ChatStreamChoice(
            delta: ChatDelta(content: 'ocr markdown'),
            index: 0,
          ),
        ],
        object: 'chat.completion.chunk',
        created: 0,
      ),
    );
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeChatCompletionCreateRequest());
    registerFallbackValue(FakeAiConfigInferenceProvider());
    registerFallbackValue(_FakeGeminiThinkingConfig());
    registerFallbackValue(<Tool>[]);
  });

  late MockOllamaInferenceRepository ollamaRepo;
  late MockGeminiInferenceRepository geminiRepo;
  late MeliousInferenceRepository meliousRepo;
  late MistralInferenceRepository mistralRepo;
  late MistralOcrRepository mistralOcrRepo;
  late MockOpenAIClient client;
  late CloudInferenceGenerate generate;

  const baseUrl = 'https://api.openai.com/v1';
  const apiKey = 'test-api-key';
  const model = 'gpt-4';
  const prompt = 'Hello, AI!';

  AiConfigInferenceProvider providerOfType(InferenceProviderType type) {
    return AiConfig.inferenceProvider(
      id: 'provider-$type',
      name: 'Provider',
      baseUrl: baseUrl,
      apiKey: apiKey,
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: type,
    ) as AiConfigInferenceProvider;
  }

  ChatStreamEvent chunk(String content) {
    return ChatStreamEvent(
      id: 'response-id',
      choices: [
        ChatStreamChoice(
          delta: ChatDelta(content: content),
          index: 0,
        ),
      ],
      object: 'chat.completion.chunk',
      created: DateTime(2024, 3, 15).millisecondsSinceEpoch ~/ 1000,
    );
  }

  setUp(() {
    ollamaRepo = MockOllamaInferenceRepository();
    geminiRepo = MockGeminiInferenceRepository();
    meliousRepo = MeliousInferenceRepository(domainLogger: MockDomainLogger());
    mistralRepo = MistralInferenceRepository(domainLogger: MockDomainLogger());
    mistralOcrRepo = MistralOcrRepository(domainLogger: MockDomainLogger());
    client = MockOpenAIClient();
    generate = CloudInferenceGenerate(
      ollamaRepository: ollamaRepo,
      geminiRepository: geminiRepo,
      meliousRepository: meliousRepo,
      mistralRepository: mistralRepo,
      mistralOcrRepository: mistralOcrRepo,
      helpers: const CloudInferenceRequestHelpers(),
      domainLogger: MockDomainLogger(),
    );
  });

  tearDown(() {
    meliousRepo.close();
    mistralRepo.close();
    mistralOcrRepo.close();
  });

  test(
    'sherpa rejects text and image input without invoking an HTTP client',
    () {
      final provider = providerOfType(InferenceProviderType.sherpa);
      expect(
        () => generate.generate(
          prompt,
          model: 'tiny',
          temperature: null,
          baseUrl: baseUrl,
          apiKey: apiKey,
          provider: provider,
          overrideClient: client,
        ),
        throwsUnsupportedError,
      );
      expect(
        () => generate.generateWithImages(
          prompt,
          model: 'tiny',
          temperature: null,
          baseUrl: baseUrl,
          apiKey: apiKey,
          images: ['image'],
          provider: provider,
          overrideClient: client,
        ),
        throwsUnsupportedError,
      );
      verifyNever(
        () => client.chatCompletions.createStream(any()),
      );
    },
  );

  group('generate', () {
    test(
      'OpenAI-compatible path builds a user request and filters pings into a '
      'broadcast stream',
      () async {
        when(
          () => client.chatCompletions.createStream(
            any(),
          ),
        ).thenAnswer((_) => Stream.fromIterable([chunk('hi')]));

        final stream = generate.generate(
          prompt,
          model: model,
          temperature: 0.7,
          baseUrl: baseUrl,
          apiKey: apiKey,
          systemMessage: 'be brief',
          overrideClient: client,
        );

        expect(stream.isBroadcast, isTrue);
        final responses = await stream.toList();
        expect(responses.single.choices?.first.delta.content, 'hi');

        final request =
            verify(
                  () => client.chatCompletions.createStream(
                    captureAny(),
                  ),
                ).captured.single
                as ChatCompletionCreateRequest;
        // system + user message, temperature forwarded, streaming on.
        expect(request.messages, hasLength(2));
        expect(request.messages.first.role, 'system');
        expect(request.messages.last.role, 'user');
        expect(request.temperature, 0.7);
        expect(request.toJson()['stream_options'], {'include_usage': true});
        expect(jsonEncode(request.toJson()), contains(prompt));
      },
    );

    test('routes Gemini provider to the Gemini repository', () {
      final geminiProvider = providerOfType(InferenceProviderType.gemini);
      when(
        () => geminiRepo.generateText(
          prompt: any(named: 'prompt'),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: any(named: 'tools'),
          toolChoice: any(named: 'toolChoice'),
          thinkingConfig: any(named: 'thinkingConfig'),
        ),
      ).thenAnswer((_) => Stream.fromIterable([chunk('gemini')]));

      generate.generate(
        prompt,
        model: model,
        temperature: null,
        baseUrl: baseUrl,
        apiKey: apiKey,
        provider: geminiProvider,
      );

      // Null temperature must be defaulted to 0.7 by the routing layer.
      verify(
        () => geminiRepo.generateText(
          prompt: prompt,
          model: model,
          temperature: 0.7,
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: geminiProvider,
          tools: any(named: 'tools'),
          toolChoice: any(named: 'toolChoice'),
          thinkingConfig: any(named: 'thinkingConfig'),
        ),
      ).called(1);
      verifyNever(
        () => client.chatCompletions.createStream(
          any(),
        ),
      );
    });

    test('routes Melious provider to the Melious repository', () async {
      final fakeMeliousRepo = _FakeMeliousInferenceRepository();
      generate = CloudInferenceGenerate(
        ollamaRepository: ollamaRepo,
        geminiRepository: geminiRepo,
        meliousRepository: fakeMeliousRepo,
        mistralRepository: mistralRepo,
        mistralOcrRepository: mistralOcrRepo,
        helpers: const CloudInferenceRequestHelpers(),
        domainLogger: MockDomainLogger(),
      );
      final meliousProvider = providerOfType(InferenceProviderType.melious);

      final chunks = await generate
          .generate(
            prompt,
            model: 'qwen/qwen3-vl-plus',
            temperature: 0.2,
            baseUrl: 'https://api.melious.ai/v1',
            apiKey: 'sk-mel-test',
            provider: meliousProvider,
            systemMessage: 'be brief',
            maxCompletionTokens: 512,
            reasoningEffort: ReasoningEffort.high,
            preferStreaming: true,
          )
          .toList();

      expect(chunks.single.choices?.single.delta.content, 'melious text');
      expect(fakeMeliousRepo.textCalls, hasLength(1));
      expect(fakeMeliousRepo.textCalls.single.preferStreaming, isTrue);
      expect(fakeMeliousRepo.textCalls.single.prompt, prompt);
      expect(fakeMeliousRepo.textCalls.single.model, 'qwen/qwen3-vl-plus');
      expect(
        fakeMeliousRepo.textCalls.single.reasoningEffort,
        ReasoningEffort.high,
      );
      expect(
        fakeMeliousRepo.textCalls.single.baseUrl,
        'https://api.melious.ai/v1',
      );
      verifyNever(
        () => client.chatCompletions.createStream(
          any(),
        ),
      );
    });

    test('turns Melious DeepSeek V4.1 Flash thinking off with none at a '
        'low level', () async {
      final fakeMeliousRepo = _FakeMeliousInferenceRepository();
      generate = CloudInferenceGenerate(
        ollamaRepository: ollamaRepo,
        geminiRepository: geminiRepo,
        meliousRepository: fakeMeliousRepo,
        mistralRepository: mistralRepo,
        mistralOcrRepository: mistralOcrRepo,
        helpers: const CloudInferenceRequestHelpers(),
        domainLogger: MockDomainLogger(),
      );

      await generate
          .generate(
            prompt,
            model: 'deepseek-v4.1-flash-1017',
            temperature: 0.2,
            baseUrl: 'https://api.melious.ai/v1',
            apiKey: 'sk-mel-test',
            provider: providerOfType(InferenceProviderType.melious),
            geminiThinkingMode: GeminiThinkingMode.low,
          )
          .toList();

      expect(
        fakeMeliousRepo.textCalls.single.reasoningEffort,
        ReasoningEffort.none,
      );
    });

    for (final type in [
      InferenceProviderType.mistral,
      InferenceProviderType.lotti,
    ]) {
      test(
        '${type.name}: routes reasoning effort and thinking mode to the Mistral '
        'repository',
        () async {
          final fakeMistralRepo = _FakeMistralInferenceRepository();
          addTearDown(fakeMistralRepo.close);
          generate = CloudInferenceGenerate(
            ollamaRepository: ollamaRepo,
            geminiRepository: geminiRepo,
            meliousRepository: meliousRepo,
            mistralRepository: fakeMistralRepo,
            mistralOcrRepository: mistralOcrRepo,
            helpers: const CloudInferenceRequestHelpers(),
            domainLogger: MockDomainLogger(),
          );

          final chunks = await generate
              .generate(
                prompt,
                model: 'mistral-small-latest',
                temperature: 0.2,
                baseUrl: 'https://api.mistral.ai/v1',
                apiKey: 'sk-mistral-test',
                provider: providerOfType(type),
                reasoningEffort: ReasoningEffort.high,
                geminiThinkingMode: GeminiThinkingMode.medium,
              )
              .toList();

          expect(chunks.single.choices?.single.delta.content, 'mistral text');
          expect(fakeMistralRepo.textCalls, hasLength(1));
          expect(fakeMistralRepo.textCalls.single.prompt, prompt);
          expect(
            fakeMistralRepo.textCalls.single.reasoningEffort,
            ReasoningEffort.high,
          );
          expect(
            fakeMistralRepo.textCalls.single.thinkingMode,
            GeminiThinkingMode.medium,
          );
        },
      );
    }
  });

  group('generateWithImages', () {
    test(
      'maps Gemini 3 thinking mode to reasoning effort on the OpenAI path',
      () async {
        final geminiProvider = providerOfType(InferenceProviderType.gemini);
        when(
          () => client.chatCompletions.createStream(
            any(),
          ),
        ).thenAnswer((_) => const Stream.empty());

        await generate
            .generateWithImages(
              prompt,
              baseUrl: baseUrl,
              apiKey: apiKey,
              model: 'gemini-3-flash-preview',
              temperature: null,
              images: const ['base64-image'],
              provider: geminiProvider,
              overrideClient: client,
              geminiThinkingMode: GeminiThinkingMode.high,
            )
            .toList();

        final request =
            verify(
                  () => client.chatCompletions.createStream(
                    captureAny(),
                  ),
                ).captured.single
                as ChatCompletionCreateRequest;
        expect(request.reasoningEffort, ReasoningEffort.high);
        // Image content is encoded as a data URI in the request payload.
        expect(
          jsonEncode(request.toJson()),
          contains('data:image/jpeg;base64,'),
        );
      },
    );

    test(
      'labels a PNG image/png on the OpenAI-compatible path',
      () async {
        when(
          () => client.chatCompletions.createStream(
            any(),
          ),
        ).thenAnswer((_) => const Stream.empty());
        final png = base64Encode(
          const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13],
        );

        await generate
            .generateWithImages(
              prompt,
              baseUrl: baseUrl,
              apiKey: apiKey,
              model: 'gpt-5',
              temperature: null,
              images: [png],
              provider: providerOfType(InferenceProviderType.openAi),
              overrideClient: client,
            )
            .toList();

        final request =
            verify(
                  () => client.chatCompletions.createStream(
                    captureAny(),
                  ),
                ).captured.single
                as ChatCompletionCreateRequest;
        expect(request.toJson()['stream_options'], {'include_usage': true});
        final parts =
            (((jsonDecode(jsonEncode(request)) as Map)['messages'] as List)
                        .single
                    as Map)['content']
                as List;
        final imagePart = parts.cast<Map<String, dynamic>>().singleWhere(
          (part) => part['type'] == 'image_url',
        );
        expect(
          (imagePart['image_url'] as Map)['url'],
          'data:image/png;base64,$png',
        );
      },
    );

    test('routes Ollama provider to the Ollama repository', () {
      final ollamaProvider = providerOfType(InferenceProviderType.ollama);
      when(
        () => ollamaRepo.generateWithImages(
          prompt: any(named: 'prompt'),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          images: any(named: 'images'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          systemMessage: any(named: 'systemMessage'),
        ),
      ).thenAnswer((_) => Stream.fromIterable([chunk('ollama')]));

      generate.generateWithImages(
        prompt,
        baseUrl: baseUrl,
        apiKey: apiKey,
        model: model,
        temperature: 0.5,
        images: const ['img'],
        provider: ollamaProvider,
        overrideClient: client,
      );

      verify(
        () => ollamaRepo.generateWithImages(
          prompt: prompt,
          model: model,
          temperature: 0.5,
          images: const ['img'],
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: ollamaProvider,
          systemMessage: any(named: 'systemMessage'),
        ),
      ).called(1);
      verifyNever(
        () => client.chatCompletions.createStream(
          any(),
        ),
      );
    });

    test('routes Melious provider to the Melious vision repository', () async {
      final fakeMeliousRepo = _FakeMeliousInferenceRepository();
      generate = CloudInferenceGenerate(
        ollamaRepository: ollamaRepo,
        geminiRepository: geminiRepo,
        meliousRepository: fakeMeliousRepo,
        mistralRepository: mistralRepo,
        mistralOcrRepository: mistralOcrRepo,
        helpers: const CloudInferenceRequestHelpers(),
        domainLogger: MockDomainLogger(),
      );
      final meliousProvider = providerOfType(InferenceProviderType.melious);

      final chunks = await generate
          .generateWithImages(
            prompt,
            baseUrl: 'https://api.melious.ai/v1',
            apiKey: 'sk-mel-test',
            model: 'qwen/qwen3-vl-plus',
            temperature: 0.5,
            images: const ['image-a', 'image-b'],
            provider: meliousProvider,
            overrideClient: client,
          )
          .toList();

      expect(chunks.single.choices?.single.delta.content, 'melious vision');
      expect(fakeMeliousRepo.imageCalls, hasLength(1));
      expect(fakeMeliousRepo.imageCalls.single.prompt, prompt);
      expect(fakeMeliousRepo.imageCalls.single.model, 'qwen/qwen3-vl-plus');
      expect(
        fakeMeliousRepo.imageCalls.single.images,
        const ['image-a', 'image-b'],
      );
      verifyNever(
        () => client.chatCompletions.createStream(
          any(),
        ),
      );
    });

    test(
      'routes a Mistral OCR model to the OCR endpoint, not chat completions',
      () async {
        final fakeOcrRepo = _FakeMistralOcrRepository();
        generate = CloudInferenceGenerate(
          ollamaRepository: ollamaRepo,
          geminiRepository: geminiRepo,
          meliousRepository: meliousRepo,
          mistralRepository: mistralRepo,
          mistralOcrRepository: fakeOcrRepo,
          helpers: const CloudInferenceRequestHelpers(),
          domainLogger: MockDomainLogger(),
        );
        final mistralProvider = providerOfType(InferenceProviderType.mistral);

        final chunks = await generate
            .generateWithImages(
              prompt,
              baseUrl: 'https://api.mistral.ai/v1',
              apiKey: apiKey,
              model: 'mistral-ocr-2512',
              temperature: null,
              images: const ['letter-scan'],
              provider: mistralProvider,
            )
            .toList();

        expect(chunks.single.choices?.single.delta.content, 'ocr markdown');
        expect(fakeOcrRepo.calls, hasLength(1));
        expect(fakeOcrRepo.calls.single.model, 'mistral-ocr-2512');
        expect(fakeOcrRepo.calls.single.images, const ['letter-scan']);
        expect(fakeOcrRepo.calls.single.baseUrl, 'https://api.mistral.ai/v1');
        // Crucially, the OCR model must NOT hit chat completions.
        verifyNever(
          () => client.chatCompletions.createStream(
            any(),
          ),
        );
      },
    );

    test(
      'custom vision endpoints receive the image, token limit and no OpenAI-only options',
      () async {
        final fakeMistralRepo = _FakeMistralInferenceRepository();
        generate = CloudInferenceGenerate(
          ollamaRepository: ollamaRepo,
          geminiRepository: geminiRepo,
          meliousRepository: meliousRepo,
          mistralRepository: fakeMistralRepo,
          mistralOcrRepository: _FakeMistralOcrRepository(),
          helpers: const CloudInferenceRequestHelpers(),
          domainLogger: MockDomainLogger(),
        );

        const url = 'https://vision.example/v1';
        const image = 'iVBORw0KGgo=';
        final body = await captureChatRequest(
          () => generate.generateWithImages(
            prompt,
            baseUrl: url,
            apiKey: apiKey,
            model: 'gpt-5-mini',
            maxCompletionTokens: 123,
            temperature: null,
            images: const [image],
            provider: providerOfType(InferenceProviderType.openAi)
                .copyWith(baseUrl: url),
          ),
          baseUrl: url,
          apiKey: apiKey,
          model: 'gpt-5-mini',
        );
        expect(body, isNot(contains('stream_options')));
        expect(body, isNot(contains('temperature')));
        expect(body['max_tokens'], 123);
        expect(body['messages'], [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/png;base64,$image'},
              },
            ],
          },
        ]);
        expect(fakeMistralRepo.imageCalls, isEmpty);
        verifyZeroInteractions(ollamaRepo);
        verifyZeroInteractions(geminiRepo);
      },
    );

    for (final type in [
      InferenceProviderType.mistral,
      InferenceProviderType.lotti,
    ]) {
      test(
        '${type.name}: routes a non-OCR Mistral vision model to the Mistral repository, '
        'never openai_dart, whose String cast rejects list-shaped content',
        () async {
          final fakeOcrRepo = _FakeMistralOcrRepository();
          final fakeMistralRepo = _FakeMistralInferenceRepository();
          generate = CloudInferenceGenerate(
            ollamaRepository: ollamaRepo,
            geminiRepository: geminiRepo,
            meliousRepository: meliousRepo,
            mistralRepository: fakeMistralRepo,
            mistralOcrRepository: fakeOcrRepo,
            helpers: const CloudInferenceRequestHelpers(),
            domainLogger: MockDomainLogger(),
          );
          const tool = Tool(
            type: 'function',
            function: FunctionDefinition(name: 'publish_entry_summary'),
          );

          final chunks = await generate
              .generateWithImages(
                prompt,
                baseUrl: 'https://api.mistral.ai/v1',
                apiKey: apiKey,
                model: 'mistral-large-4-0',
                temperature: null,
                images: const ['photo'],
                provider: providerOfType(type),
                overrideClient: client,
                systemMessage: 'You analyze images.',
                tools: const [tool],
                geminiThinkingMode: GeminiThinkingMode.high,
              )
              .toList();

          expect(chunks.single.choices?.single.delta.content, 'mistral vision');
          final call = fakeMistralRepo.imageCalls.single;
          expect(call.prompt, prompt);
          expect(call.images, const ['photo']);
          expect(call.model, 'mistral-large-4-0');
          expect(call.baseUrl, 'https://api.mistral.ai/v1');
          expect(call.systemMessage, 'You analyze images.');
          expect(call.tools, const [tool]);
          expect(call.thinkingMode, GeminiThinkingMode.high);
          expect(fakeOcrRepo.calls, isEmpty);
          verifyNever(
            () => client.chatCompletions.createStream(
              any(),
            ),
          );
        },
      );
    }
  });
}
