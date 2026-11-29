import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ollama_api_client.dart';
import 'package:lotti/features/ai/repository/ollama_inference_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart';

class MockStreamedResponse extends Mock implements http.StreamedResponse {}

void main() {
  late OllamaInferenceRepository repository;
  late MockHttpClient mockHttpClient;

  setUpAll(() {
    registerFallbackValue(FakeRequest());
    registerFallbackValue(Uri.parse('http://localhost:11434'));
    // Use zero retry delay across this file to avoid real-time backoffs
    OllamaApiClient.retryBaseDelay = Duration.zero;
  });

  tearDownAll(() {
    // Restore default for other suites
    OllamaApiClient.retryBaseDelay = const Duration(seconds: 2);
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    repository = OllamaInferenceRepository(
      domainLogger: MockDomainLogger(),
      httpClient: mockHttpClient,
    );
  });

  group('OllamaInferenceRepository', () {
    group('generateText', () {
      final provider = AiConfigInferenceProvider(
        id: 'ollama-provider',
        name: 'Ollama',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      test(
        'should use /api/chat endpoint even when no tools provided',
        () async {
          // Arrange
          const prompt = 'Test prompt';
          const model = 'llama2';
          const temperature = 0.7;
          const systemMessage = 'System message';

          final mockResponse = MockStreamedResponse();
          when(() => mockResponse.statusCode).thenReturn(200);
          when(() => mockResponse.stream).thenAnswer(
            (_) => http.ByteStream(
              Stream.value(
                utf8.encode(
                  '{"message":{"content":"Test response"},"done":true}\n',
                ),
              ),
            ),
          );

          when(
            () => mockHttpClient.send(any()),
          ).thenAnswer((_) async => mockResponse);

          // Act
          final stream = repository.generateText(
            prompt: prompt,
            model: model,
            temperature: temperature,
            systemMessage: systemMessage,
            provider: provider,
          );

          final result = await stream.first;

          // Assert
          expect(result.choices?.first.delta?.content, equals('Test response'));

          // Verify the correct endpoint was called
          final captured = verify(
            () => mockHttpClient.send(captureAny()),
          ).captured;
          final request = captured[0] as http.Request;
          expect(request.url.toString(), contains('/api/chat'));
        },
      );

      test('should use /api/chat endpoint when tools are provided', () async {
        // Arrange
        const prompt = 'Test prompt';
        const model = 'qwen3.5:9b';
        const temperature = 0.7;

        final tools = [
          const ChatCompletionTool(
            type: ChatCompletionToolType.function,
            function: FunctionObject(
              name: 'test_function',
              description: 'Test function',
            ),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.value(
              utf8.encode(
                '{"message":{"content":"Test response"},"done":true}\n',
              ),
            ),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        // Act
        final stream = repository.generateText(
          prompt: prompt,
          model: model,
          temperature: temperature,
          systemMessage: null,
          provider: provider,
          tools: tools,
        );

        final results = await stream.toList();

        // Assert
        expect(results, isNotEmpty);
        expect(
          results.first.choices?.first.delta?.content,
          equals('Test response'),
        );

        // Verify the correct endpoint was called
        final captured = verify(
          () => mockHttpClient.send(captureAny()),
        ).captured;
        final request = captured[0] as http.Request;
        expect(request.url.toString(), contains('/api/chat'));
      });

      test('should handle tool calls in chat response', () async {
        // Arrange
        const prompt = 'Test prompt';
        const model = 'qwen3.5:9b';
        const temperature = 0.7;

        final tools = [
          const ChatCompletionTool(
            type: ChatCompletionToolType.function,
            function: FunctionObject(
              name: 'get_weather',
              description: 'Get weather information',
            ),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.value(
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'id': 'call_123',
                        'function': {
                          'name': 'get_weather',
                          'arguments': {'city': 'Tokyo'},
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n${jsonEncode({'done': true})}\n',
              ),
            ),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        // Act
        final stream = repository.generateText(
          prompt: prompt,
          model: model,
          temperature: temperature,
          systemMessage: null,
          provider: provider,
          tools: tools,
        );

        final results = await stream.toList();

        // Assert
        expect(results, isNotEmpty);
        final toolCallsResponse = results.first;
        expect(toolCallsResponse.choices?.first.delta?.toolCalls, isNotNull);
      });

      test('should retry on timeout', () async {
        // Arrange
        const prompt = 'Test prompt';
        const model = 'llama2';
        const temperature = 0.7;

        var attempts = 0;
        when(() => mockHttpClient.send(any())).thenAnswer((_) async {
          attempts++;
          if (attempts < 3) {
            throw TimeoutException('Request timeout');
          }
          final mockResponse = MockStreamedResponse();
          when(() => mockResponse.statusCode).thenReturn(200);
          when(() => mockResponse.stream).thenAnswer(
            (_) => http.ByteStream(
              Stream.value(
                utf8.encode(
                  '{"message":{"content":"Success after retry"},"done":true}\n',
                ),
              ),
            ),
          );
          return mockResponse;
        });

        // Act
        final stream = repository.generateText(
          prompt: prompt,
          model: model,
          temperature: temperature,
          systemMessage: null,
          provider: provider,
        );

        final result = await stream.first;

        // Assert
        expect(
          result.choices?.first.delta?.content,
          equals('Success after retry'),
        );
        expect(attempts, equals(3));
      });

      test(
        'should throw ModelNotInstalledException for 404 with model not found',
        () async {
          // Arrange
          const prompt = 'Test prompt';
          const model = 'nonexistent-model';
          const temperature = 0.7;

          final mockResponse = MockStreamedResponse();
          when(() => mockResponse.statusCode).thenReturn(404);
          when(() => mockResponse.stream).thenAnswer(
            (_) => http.ByteStream(
              Stream.value(
                utf8.encode('model "nonexistent-model" not found\n'),
              ),
            ),
          );

          when(
            () => mockHttpClient.send(any()),
          ).thenAnswer((_) async => mockResponse);

          // Act & Assert
          expect(
            () => repository
                .generateText(
                  prompt: prompt,
                  model: model,
                  temperature: temperature,
                  systemMessage: null,
                  provider: provider,
                )
                .first,
            throwsA(isA<ModelNotInstalledException>()),
          );
        },
      );

      test('should validate request parameters', () {
        // Test empty prompt
        expect(
          () => repository.generateText(
            prompt: '',
            model: 'llama2',
            temperature: 0.7,
            systemMessage: null,
            provider: provider,
          ),
          throwsException,
        );

        // Test empty model
        expect(
          () => repository.generateText(
            prompt: 'Test',
            model: '',
            temperature: 0.7,
            systemMessage: null,
            provider: provider,
          ),
          throwsException,
        );

        // Test invalid temperature
        expect(
          () => repository.generateText(
            prompt: 'Test',
            model: 'llama2',
            temperature: -1,
            systemMessage: null,
            provider: provider,
          ),
          throwsException,
        );
      });
    });

    group('generateWithImages', () {
      final provider = AiConfigInferenceProvider(
        id: 'ollama-provider',
        name: 'Ollama',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      test('should generate response with images', () async {
        // Arrange
        const prompt = 'Describe this image';
        const model = 'llava';
        const temperature = 0.7;
        final images = ['base64encodedimage'];

        // Mock warmUpModel
        when(
          () => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => http.Response(
            '{"response": "Hello"}',
            200,
          ),
        );

        // Mock generateWithImages stream response
        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.value(
              utf8.encode(
                '{"message":{"content":"This is an image description"},"done":true}\n',
              ),
            ),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        // Act
        final stream = repository.generateWithImages(
          prompt: prompt,
          model: model,
          temperature: temperature,
          images: images,
          provider: provider,
        );

        final result = await stream.first;

        // Assert
        expect(
          result.choices?.first.delta?.content,
          equals('This is an image description'),
        );

        // Verify warmUpModel was called
        verify(
          () => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).called(1);

        // Verify streaming request was made for generateWithImages
        final captured = verify(
          () => mockHttpClient.send(captureAny()),
        ).captured;
        expect(captured.length, 1);

        final request = captured[0] as http.Request;
        expect(request.url.toString(), contains('/api/chat'));

        final requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        expect(requestBody['messages'], isA<List<dynamic>>());
        final messages = requestBody['messages'] as List<dynamic>;
        expect(messages.length, 1);
        expect((messages[0] as Map<String, dynamic>)['images'], equals(images));
      });

      test('should throw exception for empty images list', () {
        expect(
          () => repository.generateWithImages(
            prompt: 'Test',
            model: 'llava',
            temperature: 0.7,
            images: [],
            provider: provider,
          ),
          throwsException,
        );
      });
    });

    group('installModel', () {
      test('should stream installation progress', () async {
        // Arrange
        const modelName = 'llama2';
        const baseUrl = 'http://localhost:11434';

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable(
              [
                '{"status":"pulling manifest","total":0,"completed":0}\n',
                '{"status":"downloading","total":1000,"completed":500}\n',
                '{"status":"downloading","total":1000,"completed":1000}\n',
                '{"status":"success","total":1000,"completed":1000}\n',
              ].map((s) => utf8.encode(s)),
            ),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        // Act
        final progressStream = repository.installModel(modelName, baseUrl);
        final progressList = await progressStream.toList();

        // Assert
        expect(progressList.length, equals(4));
        expect(progressList[0].status, equals('pulling manifest'));
        expect(progressList[1].progress, equals(0.5));
        expect(progressList[2].progress, equals(1.0));
        expect(progressList[3].status, equals('success'));
      });

      test('should handle installation errors', () async {
        // Arrange
        const modelName = 'nonexistent';
        const baseUrl = 'http://localhost:11434';

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.value(
              utf8.encode('{"error":"model not found"}\n'),
            ),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        // Act & Assert
        expect(
          repository.installModel(modelName, baseUrl).toList(),
          throwsException,
        );
      });
    });

    group('OllamaPullProgress', () {
      test('should have correct status and progress', () {
        const progress = OllamaPullProgress(
          status: 'downloading',
          progress: 0.5,
        );

        expect(progress.status, equals('downloading'));
        expect(progress.progress, equals(0.5));
      });
    });
  });

  group('Content Extraction from ChatCompletionUserMessageContent', () {
    late OllamaInferenceRepository repository;
    late MockHttpClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockHttpClient();
      repository = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockHttpClient,
      );
    });

    test('should extract text from list of content parts', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.parts([
            ChatCompletionMessageContentPart.text(text: 'Hello'),
            ChatCompletionMessageContentPart.text(text: ' world'),
          ]),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final jsonMessages = jsonBody['messages'] as List<dynamic>;
      final firstMessage = jsonMessages[0] as Map<String, dynamic>;
      expect(firstMessage['content'], 'Hello world');
    });

    test('should handle string content directly', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string(
            'Direct string content',
          ),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final jsonMessages = jsonBody['messages'] as List<dynamic>;
      final firstMessage = jsonMessages[0] as Map<String, dynamic>;
      expect(firstMessage['content'], 'Direct string content');
    });

    test('should capture thinking content wrapped in think tags', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final chunks = [
        '{"message": {"thinking": "Internal thoughts..."}}',
        '{"message": {"content": "Actual response"}}',
        '{"done": true}',
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable(chunks.map((c) => utf8.encode('$c\n'))),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      final events = await stream.toList();
      final allContent = events
          .map((e) => e.choices?.first.delta?.content ?? '')
          .join();

      // Thinking content is wrapped in <think> tags
      expect(allContent, contains('<think>Internal thoughts...</think>'));
      expect(allContent, contains('Actual response'));
    });

    test('null or empty thinking fields add no think tags', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      // One chunk with thinking explicitly null, one with an empty string —
      // neither may open a <think> block.
      final chunks = [
        '{"message": {"thinking": null, "content": "First"}}',
        '{"message": {"thinking": "", "content": " second"}}',
        '{"done": true}',
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable(chunks.map((c) => utf8.encode('$c\n'))),
        ),
      );
      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final events = await repository
          .generateTextWithMessages(
            messages: messages,
            model: 'test-model',
            temperature: 0.7,
            provider: provider,
          )
          .toList();
      final allContent = events
          .map((e) => e.choices?.first.delta?.content ?? '')
          .join();

      expect(allContent, 'First second');
      expect(allContent, isNot(contains('<think>')));
      expect(allContent, isNot(contains('</think>')));
    });

    test('should handle tool messages correctly', () async {
      final messages = [
        const ChatCompletionMessage.tool(
          toolCallId: 'tool-123',
          content: 'Tool execution result',
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final jsonMessages = jsonBody['messages'] as List<dynamic>;
      final firstMessage = jsonMessages[0] as Map<String, dynamic>;
      expect(firstMessage['role'], 'tool');
      expect(firstMessage['content'], 'Tool execution result');
    });

    test('should handle messages with null content', () async {
      final messages = [
        const ChatCompletionMessage.assistant(
          toolCalls: [
            ChatCompletionMessageToolCall(
              id: 'tool-1',
              type: ChatCompletionMessageToolCallType.function,
              function: ChatCompletionMessageFunctionCall(
                name: 'test_function',
                arguments: '{}',
              ),
            ),
          ],
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final jsonMessages = jsonBody['messages'] as List<dynamic>;
      final firstMessage = jsonMessages[0] as Map<String, dynamic>;
      expect(firstMessage['content'], '');
    });

    test('should handle content that cannot be JSON encoded', () async {
      // Create a message with standard content
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('test content'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final jsonMessages = jsonBody['messages'] as List<dynamic>;
      final firstMessage = jsonMessages[0] as Map<String, dynamic>;
      // Should have the standard content
      expect(firstMessage['content'], 'test content');
    });

    test('should include maxCompletionTokens in options', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
        maxCompletionTokens: 500,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final options = jsonBody['options'] as Map<String, dynamic>;
      expect(options['num_predict'], 500);
    });

    test('should handle empty text parts in content', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.parts([
            ChatCompletionMessageContentPart.text(text: ''),
            ChatCompletionMessageContentPart.text(
              text: '  ',
            ), // Only whitespace
            ChatCompletionMessageContentPart.text(text: 'Valid text'),
          ]),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      await stream.toList();

      final captured = verify(() => mockHttpClient.send(captureAny())).captured;
      final request = captured.first as http.Request;
      final body = request.body;
      final jsonBody = jsonDecode(body) as Map<String, dynamic>;

      final jsonMessages = jsonBody['messages'] as List<dynamic>;
      final firstMessage = jsonMessages[0] as Map<String, dynamic>;
      // Should only contain the valid text
      expect(firstMessage['content'], 'Valid text');
    });
  });

  group('Additional Error handling and retries', () {
    late OllamaInferenceRepository repository;
    late MockHttpClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockHttpClient();
      repository = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockHttpClient,
      );
    });

    test('should handle malformed JSON in stream', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('invalid json\n{"done": true}')),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      // Should handle the error gracefully and continue
      final responses = await stream.toList();
      expect(responses, isEmpty);
    });

    test('should retry on SocketException', () async {
      var attemptCount = 0;
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(utf8.encode('{"response": "test", "done": true}')),
        ),
      );

      when(() => mockHttpClient.send(any())).thenAnswer((_) async {
        attemptCount++;
        if (attemptCount < 2) {
          throw const SocketException('Connection failed');
        }
        return mockResponse;
      });

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateText(
        prompt: 'Test prompt',
        model: 'test-model',
        temperature: 0.7,
        systemMessage: null,
        provider: provider,
      );

      await stream.toList();

      // Should have retried
      expect(attemptCount, 2);
    });

    test('should throw after max retries on SocketException', () async {
      when(() => mockHttpClient.send(any())).thenThrow(
        const SocketException('Connection failed'),
      );

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateText(
        prompt: 'Test prompt',
        model: 'test-model',
        temperature: 0.7,
        systemMessage: null,
        provider: provider,
      );

      expect(
        stream.toList(),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Network error'),
          ),
        ),
      );
    });

    test('should rethrow non-retryable exceptions immediately', () async {
      when(() => mockHttpClient.send(any())).thenThrow(
        Exception('Some other error'),
      );

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateText(
        prompt: 'Test prompt',
        model: 'test-model',
        temperature: 0.7,
        systemMessage: null,
        provider: provider,
      );

      await expectLater(
        stream.toList(),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Some other error'),
          ),
        ),
      );

      // Should not retry
      verify(() => mockHttpClient.send(any())).called(1);
    });

    test('should detect model not found in error message', () async {
      final mockResponse = MockStreamedResponse();
      // Model not found should return 404
      when(() => mockResponse.statusCode).thenReturn(404);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(
            utf8.encode(
              '{"error": "model \'missing-model\' not found, try pulling it first"}',
            ),
          ),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateText(
        prompt: 'Test prompt',
        model: 'missing-model',
        temperature: 0.7,
        systemMessage: null,
        provider: provider,
      );

      await expectLater(
        stream.toList(),
        throwsA(isA<ModelNotInstalledException>()),
      );
    });
  });

  group('Additional Tool call handling', () {
    late OllamaInferenceRepository repository;
    late MockHttpClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockHttpClient();
      repository = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockHttpClient,
      );
    });

    test('should handle tool calls with existing ID in stream', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);

      // Stream that sends tool call in multiple chunks
      final streamController = StreamController<List<int>>();
      when(
        () => mockResponse.stream,
      ).thenAnswer((_) => http.ByteStream(streamController.stream));

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
        tools: [
          const ChatCompletionTool(
            type: ChatCompletionToolType.function,
            function: FunctionObject(
              name: 'test_function',
              description: 'Test function',
            ),
          ),
        ],
      );

      final futureList = stream.toList();

      // Send tool call response
      streamController
        ..add(
          utf8.encode(
            '${jsonEncode({
              'message': {
                'tool_calls': [
                  {
                    'id': 'tool-1',
                    'function': {
                      'name': 'test_function',
                      'arguments': '{"partial": true}',
                    },
                  },
                ],
              },
              'done': false,
            })}\n',
          ),
        )
        // Send completion
        ..add(
          utf8.encode(
            '${jsonEncode({
              'done': true,
            })}\n',
          ),
        );

      await streamController.close();

      final responses = await futureList;
      expect(responses.length, 1);
      expect(responses.first.choices?.first.delta?.toolCalls, isNotNull);
      expect(responses.first.choices?.first.delta?.toolCalls?.length, 1);
    });

    test(
      'preserves distinct indices for tool calls in separate chunks',
      () async {
        // Regression test: Ollama streams each tool call as a separate chunk.
        // The repository must use the response's index (not the loop variable)
        // so the downstream accumulator treats them as separate calls.
        final messages = [
          const ChatCompletionMessage.user(
            content: ChatCompletionUserMessageContent.string('Test'),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);

        final streamController = StreamController<List<int>>();
        when(
          () => mockResponse.stream,
        ).thenAnswer((_) => http.ByteStream(streamController.stream));

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final stream = repository.generateTextWithMessages(
          messages: messages,
          model: 'qwen3.5:9b',
          temperature: 0.7,
          provider: provider,
          tools: [
            const ChatCompletionTool(
              type: ChatCompletionToolType.function,
              function: FunctionObject(
                name: 'set_task_title',
                description: 'Set title',
              ),
            ),
            const ChatCompletionTool(
              type: ChatCompletionToolType.function,
              function: FunctionObject(
                name: 'set_task_language',
                description: 'Set language',
              ),
            ),
          ],
        );

        final futureList = stream.toList();

        // Chunk 1: first tool call with index at tool-call level
        streamController
          ..add(
            utf8.encode(
              '${jsonEncode({
                'message': {
                  'tool_calls': [
                    {
                      'index': 0,
                      'id': 'call_abc',
                      'function': {
                        'name': 'set_task_title',
                        'arguments': {'title': 'Test'},
                      },
                    },
                  ],
                },
                'done': false,
              })}\n',
            ),
          )
          // Chunk 2: second tool call with index at tool-call level
          ..add(
            utf8.encode(
              '${jsonEncode({
                'message': {
                  'tool_calls': [
                    {
                      'index': 1,
                      'id': 'call_def',
                      'function': {
                        'name': 'set_task_language',
                        'arguments': {'languageCode': 'en'},
                      },
                    },
                  ],
                },
                'done': false,
              })}\n',
            ),
          )
          // Done
          ..add(
            utf8.encode('${jsonEncode({'done': true})}\n'),
          );

        await streamController.close();

        final responses = await futureList;
        expect(responses.length, 2);

        // First response should have index 0
        final firstToolCalls = responses[0].choices!.first.delta!.toolCalls!;
        expect(firstToolCalls.length, 1);
        expect(firstToolCalls.first.index, 0);
        expect(firstToolCalls.first.function?.name, 'set_task_title');

        // Second response should have index 1 (not 0!)
        final secondToolCalls = responses[1].choices!.first.delta!.toolCalls!;
        expect(secondToolCalls.length, 1);
        expect(secondToolCalls.first.index, 1);
        expect(secondToolCalls.first.function?.name, 'set_task_language');
      },
    );

    test('falls back to loop index when response has no index field', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);

      // Two tool calls without index field — verifies the loop index
      // is used (not a hardcoded 0).
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode(
              '${jsonEncode({
                'message': {
                  'tool_calls': [
                    {
                      'id': 'call_xyz',
                      'function': {
                        'name': 'test_fn',
                        'arguments': {'key': 'value'},
                      },
                    },
                    {
                      'id': 'call_abc',
                      'function': {
                        'name': 'test_fn',
                        'arguments': {'other': 'value'},
                      },
                    },
                  ],
                },
                'done': false,
              })}\n',
            ),
            utf8.encode('${jsonEncode({'done': true})}\n'),
          ]),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final responses = await repository
          .generateTextWithMessages(
            messages: messages,
            model: 'test-model',
            temperature: 0.7,
            provider: provider,
            tools: [
              const ChatCompletionTool(
                type: ChatCompletionToolType.function,
                function: FunctionObject(
                  name: 'test_fn',
                  description: 'Test',
                ),
              ),
            ],
          )
          .toList();

      expect(responses.length, 1);
      final toolCalls = responses.first.choices!.first.delta!.toolCalls!;
      expect(toolCalls.length, 2);
      // Falls back to loop indices 0 and 1
      expect(toolCalls[0].index, 0);
      expect(toolCalls[1].index, 1);
    });

    test(
      'assigns distinct indices for tool calls across separate chunks',
      () async {
        // Two separate stream chunks each with one tool call, both missing
        // id and index. The counter must assign 0 and 1, not 0 and 0.
        final messages = [
          const ChatCompletionMessage.user(
            content: ChatCompletionUserMessageContent.string('Test'),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);

        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'function': {
                          'name': 'fn_a',
                          'arguments': {'a': 1},
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n',
              ),
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'function': {
                          'name': 'fn_b',
                          'arguments': {'b': 2},
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n',
              ),
              utf8.encode('${jsonEncode({'done': true})}\n'),
            ]),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final responses = await repository
            .generateTextWithMessages(
              messages: messages,
              model: 'test-model',
              temperature: 0.7,
              provider: provider,
              tools: [
                const ChatCompletionTool(
                  type: ChatCompletionToolType.function,
                  function: FunctionObject(
                    name: 'fn_a',
                    description: 'Test A',
                  ),
                ),
                const ChatCompletionTool(
                  type: ChatCompletionToolType.function,
                  function: FunctionObject(
                    name: 'fn_b',
                    description: 'Test B',
                  ),
                ),
              ],
            )
            .toList();

        // Two separate chunks → two separate responses
        expect(responses.length, 2);
        final firstToolCalls = responses[0].choices!.first.delta!.toolCalls!;
        final secondToolCalls = responses[1].choices!.first.delta!.toolCalls!;
        expect(firstToolCalls.first.index, 0);
        expect(secondToolCalls.first.index, 1);
      },
    );

    test(
      'continuation chunk without index merges with initial chunk by id',
      () async {
        // First chunk has id + index, second chunk has same id but no index.
        // Both should get the same dense index so they merge downstream.
        final messages = [
          const ChatCompletionMessage.user(
            content: ChatCompletionUserMessageContent.string('Test'),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);

        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              // Initial chunk with index 3 and id
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'index': 3,
                        'id': 'call_cont',
                        'function': {
                          'name': 'fn_a',
                          'arguments': '{"key":',
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n',
              ),
              // Continuation chunk: same id, no index
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'id': 'call_cont',
                        'function': {
                          'name': 'fn_a',
                          'arguments': '"value"}',
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n',
              ),
              utf8.encode('${jsonEncode({'done': true})}\n'),
            ]),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final responses = await repository
            .generateTextWithMessages(
              messages: messages,
              model: 'test-model',
              temperature: 0.7,
              provider: provider,
              tools: [
                const ChatCompletionTool(
                  type: ChatCompletionToolType.function,
                  function: FunctionObject(
                    name: 'fn_a',
                    description: 'A',
                  ),
                ),
              ],
            )
            .toList();

        // Two chunks emitted
        expect(responses.length, 2);
        final firstIndex =
            responses[0].choices!.first.delta!.toolCalls!.first.index;
        final secondIndex =
            responses[1].choices!.first.delta!.toolCalls!.first.index;
        // Both should have the same dense index (0) for merging
        expect(firstIndex, 0);
        expect(secondIndex, 0);
      },
    );

    test(
      'remaps sparse Ollama indices to dense 0-based sequence',
      () async {
        final messages = [
          const ChatCompletionMessage.user(
            content: ChatCompletionUserMessageContent.string('Test'),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);

        // Ollama returns sparse indices 5 and 7 in a single chunk.
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'index': 5,
                        'id': 'call_a',
                        'function': {
                          'name': 'fn_a',
                          'arguments': {'a': 1},
                        },
                      },
                      {
                        'index': 7,
                        'id': 'call_b',
                        'function': {
                          'name': 'fn_b',
                          'arguments': {'b': 2},
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n',
              ),
              utf8.encode('${jsonEncode({'done': true})}\n'),
            ]),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final responses = await repository
            .generateTextWithMessages(
              messages: messages,
              model: 'test-model',
              temperature: 0.7,
              provider: provider,
              tools: [
                const ChatCompletionTool(
                  type: ChatCompletionToolType.function,
                  function: FunctionObject(
                    name: 'fn_a',
                    description: 'A',
                  ),
                ),
                const ChatCompletionTool(
                  type: ChatCompletionToolType.function,
                  function: FunctionObject(
                    name: 'fn_b',
                    description: 'B',
                  ),
                ),
              ],
            )
            .toList();

        expect(responses.length, 1);
        final toolCalls = responses.first.choices!.first.delta!.toolCalls!;
        expect(toolCalls.length, 2);
        // Sparse 5,7 → dense 0,1
        expect(toolCalls[0].index, 0);
        expect(toolCalls[1].index, 1);
      },
    );

    test(
      'reads index from function sub-object as secondary fallback',
      () async {
        // Some Ollama versions put index inside the function object rather
        // than at the tool-call level. The parser should handle both.
        final messages = [
          const ChatCompletionMessage.user(
            content: ChatCompletionUserMessageContent.string('Test'),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);

        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              utf8.encode(
                '${jsonEncode({
                  'message': {
                    'tool_calls': [
                      {
                        'id': 'call_xyz',
                        'function': {
                          'index': 5,
                          'name': 'test_fn',
                          'arguments': {'key': 'value'},
                        },
                      },
                    ],
                  },
                  'done': false,
                })}\n',
              ),
              utf8.encode('${jsonEncode({'done': true})}\n'),
            ]),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final responses = await repository
            .generateTextWithMessages(
              messages: messages,
              model: 'test-model',
              temperature: 0.7,
              provider: provider,
              tools: [
                const ChatCompletionTool(
                  type: ChatCompletionToolType.function,
                  function: FunctionObject(
                    name: 'test_fn',
                    description: 'Test',
                  ),
                ),
              ],
            )
            .toList();

        expect(responses.length, 1);
        final toolCalls = responses.first.choices!.first.delta!.toolCalls!;
        expect(toolCalls.length, 1);
        // Raw index 5 from function sub-object is remapped to dense 0
        expect(toolCalls.first.index, 0);
      },
    );

    test('should handle tool calls with pre-encoded arguments', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(
            utf8.encode(
              jsonEncode({
                'message': {
                  'tool_calls': [
                    {
                      'id': 'tool-1',
                      'function': {
                        'name': 'test_function',
                        'arguments':
                            '{"already": "encoded"}', // Already a string
                      },
                    },
                  ],
                },
                'done': true,
              }),
            ),
          ),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
        tools: [
          const ChatCompletionTool(
            type: ChatCompletionToolType.function,
            function: FunctionObject(
              name: 'test_function',
              description: 'Test function',
            ),
          ),
        ],
      );

      final responses = await stream.toList();
      expect(responses.length, 1);
      final toolCall = responses.first.choices?.first.delta?.toolCalls?.first;
      expect(toolCall?.function?.arguments, '{"already": "encoded"}');
    });

    test('should generate tool call ID if missing', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Test'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.value(
            utf8.encode(
              jsonEncode({
                'message': {
                  'tool_calls': [
                    {
                      // No ID provided
                      'function': {
                        'name': 'test_function',
                        'arguments': {'test': 'args'},
                      },
                    },
                  ],
                },
                'done': true,
              }),
            ),
          ),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
        tools: [
          const ChatCompletionTool(
            type: ChatCompletionToolType.function,
            function: FunctionObject(
              name: 'test_function',
              description: 'Test function',
            ),
          ),
        ],
      );

      final responses = await stream.toList();
      expect(responses.length, 1);
      final toolCall = responses.first.choices?.first.delta?.toolCalls?.first;
      // When Ollama omits the ID, we preserve null so that
      // ToolCallAccumulator can merge continuation chunks by index.
      expect(toolCall?.id, isNull);
    });

    test(
      'should throw exception on non-200 status with generic error',
      () async {
        final messages = [
          const ChatCompletionMessage.user(
            content: ChatCompletionUserMessageContent.string('Hello'),
          ),
        ];

        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(500);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.value(utf8.encode('Internal server error')),
          ),
        );

        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final stream = repository.generateTextWithMessages(
          messages: messages,
          model: 'test-model',
          temperature: 0.7,
          provider: provider,
        );

        expect(
          stream.toList(),
          throwsA(
            predicate(
              (e) =>
                  e is Exception &&
                  e.toString().contains('failed with status 500'),
            ),
          ),
        );
      },
    );

    test('should handle malformed JSON in stream gracefully', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Hello'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      // Return malformed JSON followed by valid JSON
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode('not valid json\n'),
            utf8.encode('{"message":{"content":"test"},"done":true}\n'),
          ]),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      // Should still produce responses despite malformed JSON
      final responses = await stream.toList();
      expect(responses, isNotEmpty);
    });

    test('should handle empty stream lines', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Hello'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      // Return empty lines mixed with valid JSON
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode('\n'),
            utf8.encode('   \n'),
            utf8.encode('{"message":{"content":"test"},"done":true}\n'),
          ]),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      final responses = await stream.toList();
      expect(responses, hasLength(1));
    });

    test('should capture thinking content from response', () async {
      final messages = [
        const ChatCompletionMessage.user(
          content: ChatCompletionUserMessageContent.string('Hello'),
        ),
      ];

      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode(
              '{"message":{"thinking":"processing..."},"done":false}\n',
            ),
            utf8.encode(
              '{"message":{"content":"final response"},"done":true}\n',
            ),
          ]),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final stream = repository.generateTextWithMessages(
        messages: messages,
        model: 'test-model',
        temperature: 0.7,
        provider: provider,
      );

      final responses = await stream.toList();
      // Should have 3 responses: thinking (with <think> prefix),
      // </think> closing tag, and final content
      expect(responses, hasLength(3));
      final allContent = responses
          .map((e) => e.choices?.first.delta?.content ?? '')
          .join();
      expect(allContent, contains('<think>processing...</think>'));
      expect(allContent, contains('final response'));
    });
  });

  group('installModel error handling', () {
    test('should handle malformed progress JSON during install', () async {
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode('not valid json\n'),
            utf8.encode('{"status":"success"}\n'),
          ]),
        ),
      );

      when(
        () => mockHttpClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final progressList = <OllamaPullProgress>[];

      await repository
          .installModel('llama2', 'http://localhost:11434')
          .forEach(progressList.add);

      // Should not throw, handles malformed JSON gracefully
      expect(progressList, isNotEmpty);
    });
  });

  group('shouldEnableThinking', () {
    test('returns true for Gemma 4 models', () {
      expect(
        OllamaApiClient.shouldEnableThinking('gemma4:e4b'),
        isTrue,
      );
      expect(
        OllamaApiClient.shouldEnableThinking('gemma4:26b'),
        isTrue,
      );
      expect(
        OllamaApiClient.shouldEnableThinking('gemma4:31b'),
        isTrue,
      );
      expect(
        OllamaApiClient.shouldEnableThinking(
          'gemma4:26b-a4b-it-q4_K_M',
        ),
        isTrue,
      );
    });

    test('returns false for non-Gemma 4 models', () {
      expect(
        OllamaApiClient.shouldEnableThinking('qwen3.5:9b'),
        isFalse,
      );
      expect(
        OllamaApiClient.shouldEnableThinking('qwen3.5:27b'),
        isFalse,
      );
      expect(
        OllamaApiClient.shouldEnableThinking('gemma3:12b'),
        isFalse,
      );
      expect(
        OllamaApiClient.shouldEnableThinking('llama3:8b'),
        isFalse,
      );
      expect(
        OllamaApiClient.shouldEnableThinking('mxbai-embed-large'),
        isFalse,
      );
    });
  });

  group('Thinking mode request body', () {
    late OllamaInferenceRepository thinkingRepo;
    late MockHttpClient thinkingMockClient;

    setUp(() {
      thinkingMockClient = MockHttpClient();
      thinkingRepo = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: thinkingMockClient,
      );
    });

    test('adds think:true for gemma4 models', () async {
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode('{"message":{"content":"hi"},"done":true}\n'),
          ]),
        ),
      );

      http.BaseRequest? capturedRequest;
      when(
        () => thinkingMockClient.send(any()),
      ).thenAnswer((invocation) async {
        capturedRequest = invocation.positionalArguments[0] as http.BaseRequest;
        return mockResponse;
      });

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      await thinkingRepo
          .generateText(
            prompt: 'Hello',
            model: 'gemma4:26b',
            temperature: 0.7,
            systemMessage: null,
            provider: provider,
          )
          .toList();

      expect(capturedRequest, isNotNull);
      final body =
          jsonDecode((capturedRequest! as http.Request).body)
              as Map<String, dynamic>;
      expect(body['think'], isTrue);
    });

    test('does not add think for non-gemma4 models', () async {
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode('{"message":{"content":"hi"},"done":true}\n'),
          ]),
        ),
      );

      http.BaseRequest? capturedRequest;
      when(
        () => thinkingMockClient.send(any()),
      ).thenAnswer((invocation) async {
        capturedRequest = invocation.positionalArguments[0] as http.BaseRequest;
        return mockResponse;
      });

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      await thinkingRepo
          .generateText(
            prompt: 'Hello',
            model: 'qwen3.5:9b',
            temperature: 0.7,
            systemMessage: null,
            provider: provider,
          )
          .toList();

      expect(capturedRequest, isNotNull);
      final body =
          jsonDecode((capturedRequest! as http.Request).body)
              as Map<String, dynamic>;
      expect(body.containsKey('think'), isFalse);
    });

    test('closes thinking block on done when thinking was not followed by '
        'content', () async {
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode(
              '{"message":{"thinking":"deep thought"},"done":false}\n',
            ),
            utf8.encode('{"done":true}\n'),
          ]),
        ),
      );

      when(
        () => thinkingMockClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final events = await thinkingRepo
          .generateTextWithMessages(
            messages: [
              const ChatCompletionMessage.user(
                content: ChatCompletionUserMessageContent.string('Hi'),
              ),
            ],
            model: 'gemma4:26b',
            temperature: 0.7,
            provider: provider,
          )
          .toList();

      final allContent = events
          .map((e) => e.choices?.first.delta?.content ?? '')
          .join();
      expect(allContent, contains('<think>deep thought</think>'));
    });

    test('metadata-only chunks between thinking chunks do not close the '
        'block prematurely', () async {
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            utf8.encode('{"message":{"thinking":"part one "},"done":false}\n'),
            // Metadata-only chunk: a `message` payload that contains
            // neither `thinking`, nor `content`, nor `tool_calls`.
            // Ollama can emit such chunks for intermediate state, and
            // they must not flip `inThinking` off.
            utf8.encode('{"message":{"role":"assistant"},"done":false}\n'),
            utf8.encode('{"message":{"thinking":"part two"},"done":false}\n'),
            utf8.encode(
              '{"message":{"content":"final answer"},"done":true}\n',
            ),
          ]),
        ),
      );

      when(
        () => thinkingMockClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final events = await thinkingRepo
          .generateTextWithMessages(
            messages: [
              const ChatCompletionMessage.user(
                content: ChatCompletionUserMessageContent.string('Hi'),
              ),
            ],
            model: 'gemma4:26b',
            temperature: 0.7,
            provider: provider,
          )
          .toList();

      final allContent = events
          .map((e) => e.choices?.first.delta?.content ?? '')
          .join();

      // Exactly one `<think>` opener and one `</think>` closer should
      // appear — no premature close before "part two".
      expect('<think>'.allMatches(allContent), hasLength(1));
      expect('</think>'.allMatches(allContent), hasLength(1));
      expect(allContent, contains('<think>part one part two</think>'));
      expect(allContent, contains('final answer'));
    });

    test(
      'extracts usage when thinking and done arrive in the same chunk',
      () async {
        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              // Single chunk carries both `thinking` and `done: true`
              // together with usage counters. A bare `continue` after
              // emitting thinking would skip the usage-extraction branch
              // entirely, dropping the token counts.
              utf8.encode(
                '{"message":{"thinking":"final thoughts"},'
                ' "done":true,'
                ' "prompt_eval_count":7,'
                ' "eval_count":11}\n',
              ),
            ]),
          ),
        );

        when(
          () => thinkingMockClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final events = await thinkingRepo
            .generateTextWithMessages(
              messages: [
                const ChatCompletionMessage.user(
                  content: ChatCompletionUserMessageContent.string('Hi'),
                ),
              ],
              model: 'gemma4:26b',
              temperature: 0.7,
              provider: provider,
            )
            .toList();

        final allContent = events
            .map((e) => e.choices?.firstOrNull?.delta?.content ?? '')
            .join();
        expect(allContent, contains('<think>final thoughts</think>'));

        // The terminal chunk's usage must still be reported.
        final usage = events.lastWhere((e) => e.usage != null).usage!;
        expect(usage.promptTokens, 7);
        expect(usage.completionTokens, 11);
        expect(usage.totalTokens, 18);
      },
    );

    test('a response Ollama stopped at its token limit ends with a length '
        'finish; one that ran to its end does not', () async {
      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );
      Future<List<ChatCompletionFinishReason?>> finishes(
        String doneReason,
      ) async {
        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              utf8.encode(
                '{"message":{"content":"The colony moved to the nor"},'
                ' "done":false}\n',
              ),
              utf8.encode('{"done":true, "done_reason":"$doneReason"}\n'),
            ]),
          ),
        );
        when(
          () => thinkingMockClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final events = await thinkingRepo
            .generateTextWithMessages(
              messages: [
                const ChatCompletionMessage.user(
                  content: ChatCompletionUserMessageContent.string('Hi'),
                ),
              ],
              model: 'gemma4:26b',
              temperature: 0.7,
              provider: provider,
            )
            .toList();
        return [
          for (final event in events)
            if (event.choices?.firstOrNull case final choice?)
              choice.finishReason,
        ];
      }

      expect(await finishes('length'), [
        null,
        ChatCompletionFinishReason.length,
      ]);
      expect(await finishes('stop'), [null]);
    });

    test(
      'closes thinking and yields content when both arrive in one chunk',
      () async {
        final mockResponse = MockStreamedResponse();
        when(() => mockResponse.statusCode).thenReturn(200);
        when(() => mockResponse.stream).thenAnswer(
          (_) => http.ByteStream(
            Stream.fromIterable([
              // Single chunk carries `thinking` and `content` together.
              // A bare `continue` after thinking would drop the content.
              utf8.encode(
                '{"message":{"thinking":"reason","content":"answer"},'
                ' "done":false}\n',
              ),
              utf8.encode('{"done":true}\n'),
            ]),
          ),
        );

        when(
          () => thinkingMockClient.send(any()),
        ).thenAnswer((_) async => mockResponse);

        final provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2026, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        final events = await thinkingRepo
            .generateTextWithMessages(
              messages: [
                const ChatCompletionMessage.user(
                  content: ChatCompletionUserMessageContent.string('Hi'),
                ),
              ],
              model: 'gemma4:26b',
              temperature: 0.7,
              provider: provider,
            )
            .toList();

        final allContent = events
            .map((e) => e.choices?.first.delta?.content ?? '')
            .join();
        expect(allContent, contains('<think>reason</think>'));
        expect(allContent, contains('answer'));
        // Ordering: thinking closes before the visible content is emitted.
        expect(
          allContent.indexOf('</think>'),
          lessThan(allContent.indexOf('answer')),
        );
      },
    );

    test('handles non-string thinking payload without crashing', () async {
      final mockResponse = MockStreamedResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.stream).thenAnswer(
        (_) => http.ByteStream(
          Stream.fromIterable([
            // `thinking` is a number — older defensive casts would crash
            // here. The repository must tolerate this and stringify it.
            utf8.encode('{"message":{"thinking":42},"done":false}\n'),
            utf8.encode('{"message":{"content":"done"},"done":true}\n'),
          ]),
        ),
      );

      when(
        () => thinkingMockClient.send(any()),
      ).thenAnswer((_) async => mockResponse);

      final provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2026, 3, 15),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      final events = await thinkingRepo
          .generateTextWithMessages(
            messages: [
              const ChatCompletionMessage.user(
                content: ChatCompletionUserMessageContent.string('Hi'),
              ),
            ],
            model: 'gemma4:26b',
            temperature: 0.7,
            provider: provider,
          )
          .toList();

      final allContent = events
          .map((e) => e.choices?.first.delta?.content ?? '')
          .join();
      expect(allContent, contains('<think>42</think>'));
      expect(allContent, contains('done'));
    });
  });

  // ---------------------------------------------------------------------------
  // New targeted tests for previously uncovered branches
  // ---------------------------------------------------------------------------

  group('default http.Client constructor path', () {
    test(
      'constructs without explicit httpClient and exposes functional instance',
      () {
        // Line 23: exercises the `?? http.Client()` default branch.
        // We cannot call a real server, but the object should be created.
        final repo = OllamaInferenceRepository(
          domainLogger: MockDomainLogger(),
        );
        expect(repo, isA<OllamaInferenceRepository>());
      },
    );
  });

  group('generateTextWithMessages – content encoding branches', () {
    late OllamaInferenceRepository repo;
    late MockHttpClient mockClient;

    AiConfigInferenceProvider makeProvider() => AiConfigInferenceProvider(
      id: 'test-provider',
      name: 'Test',
      baseUrl: 'http://localhost:11434',
      apiKey: '',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: InferenceProviderType.ollama,
    );

    MockStreamedResponse okStreamResponse(String line) {
      final resp = MockStreamedResponse();
      when(() => resp.statusCode).thenReturn(200);
      when(
        () => resp.stream,
      ).thenAnswer(
        (_) => http.ByteStream(Stream.value(utf8.encode(line))),
      );
      return resp;
    }

    setUp(() {
      mockClient = MockHttpClient();
      repo = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockClient,
      );
    });

    test(
      'developer message with parts content falls into jsonEncode branch '
      '(line 139)',
      () async {
        // ChatCompletionDeveloperMessageContent is NOT a String and NOT a
        // ChatCompletionUserMessageContent, so it hits the `else if` branch
        // at line 136–142 and jsonEncode is called.
        final messages = [
          const ChatCompletionMessage.developer(
            content: ChatCompletionDeveloperMessageContent.parts([
              ChatCompletionMessageContentPart.text(
                text: 'You are helpful',
              ),
            ]),
          ),
        ];

        when(
          () => mockClient.send(any()),
        ).thenAnswer(
          (_) async => okStreamResponse(
            '{"message":{"content":"ok"},"done":true}\n',
          ),
        );

        await repo
            .generateTextWithMessages(
              messages: messages,
              model: 'test-model',
              temperature: 0.7,
              provider: makeProvider(),
            )
            .toList();

        final captured = verify(() => mockClient.send(captureAny())).captured;
        final request = captured.first as http.Request;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final jsonMessages = body['messages'] as List<dynamic>;
        final firstMsg = jsonMessages[0] as Map<String, dynamic>;
        // The content should have been JSON-encoded (not null or empty).
        expect(firstMsg['content'], isNotEmpty);
      },
    );
  });

  group('generateWithImages – maxCompletionTokens and warmUpModel call', () {
    late OllamaInferenceRepository repo;
    late MockHttpClient mockClient;

    AiConfigInferenceProvider makeImgProvider() => AiConfigInferenceProvider(
      id: 'img-provider',
      name: 'Test',
      baseUrl: 'http://localhost:11434',
      apiKey: '',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: InferenceProviderType.ollama,
    );

    setUp(() {
      mockClient = MockHttpClient();
      repo = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockClient,
      );
    });

    test(
      'includes systemMessage in messages when provided (line 249 warmUp + '
      'line 266 num_predict)',
      () async {
        // warmUpModel (line 249) + request body with num_predict (line 266).
        when(
          () => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenAnswer((_) async => http.Response('{"response":"ok"}', 200));

        final streamResp = MockStreamedResponse();
        when(() => streamResp.statusCode).thenReturn(200);
        when(
          () => streamResp.stream,
        ).thenAnswer(
          (_) => http.ByteStream(
            Stream.value(
              utf8.encode(
                '{"message":{"content":"described"},"done":true}\n',
              ),
            ),
          ),
        );
        when(
          () => mockClient.send(any()),
        ).thenAnswer((_) async => streamResp);

        final results = await repo
            .generateWithImages(
              prompt: 'describe',
              model: 'llava',
              temperature: 0.5,
              images: ['base64img'],
              provider: makeImgProvider(),
              maxCompletionTokens: 256,
              systemMessage: 'You are a vision model.',
            )
            .toList();

        expect(results, isNotEmpty);
        expect(results.first.choices?.first.delta?.content, 'described');

        // Verify warmUpModel was called (line 249).
        verify(
          () => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).called(1);

        // Verify request body contains system message and num_predict.
        final captured = verify(() => mockClient.send(captureAny())).captured;
        final request = captured.first as http.Request;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final msgs = body['messages'] as List<dynamic>;
        // systemMessage is the first message.
        expect(
          (msgs[0] as Map<String, dynamic>)['role'],
          'system',
        );
        expect(
          (msgs[0] as Map<String, dynamic>)['content'],
          'You are a vision model.',
        );
        // num_predict should be present (line 266).
        final options = body['options'] as Map<String, dynamic>;
        expect(options['num_predict'], 256);
      },
    );
  });

  group('_streamChatRequest – model-not-found rethrow via error message '
      '(lines 629-631)', () {
    late OllamaInferenceRepository repo;
    late MockHttpClient mockClient;

    setUp(() {
      mockClient = MockHttpClient();
      repo = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockClient,
      );
    });

    test(
      'wraps "model not found" error message into ModelNotInstalledException',
      () async {
        // The outer catch block (line 625-634) detects 'not found' and
        // 'model' in the exception message and throws
        // ModelNotInstalledException. Trigger this by having the HTTP client
        // throw an exception whose message contains both keywords.
        when(
          () => mockClient.send(any()),
        ).thenThrow(Exception("model 'missing-llm' not found"));

        final provider = AiConfigInferenceProvider(
          id: 'p',
          name: 'Test',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2024, 3, 15),
          inferenceProviderType: InferenceProviderType.ollama,
        );

        await expectLater(
          repo
              .generateText(
                prompt: 'Hello',
                model: 'missing-llm',
                temperature: 0.7,
                systemMessage: null,
                provider: provider,
              )
              .toList(),
          throwsA(
            isA<ModelNotInstalledException>().having(
              (e) => e.modelName,
              'modelName',
              'missing-llm',
            ),
          ),
        );
      },
    );
  });

  group('_validateOllamaRequest – maxCompletionTokens <= 0 (line 702)', () {
    late OllamaInferenceRepository repo;
    late MockHttpClient mockClient;

    setUp(() {
      mockClient = MockHttpClient();
      repo = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockClient,
      );
    });

    final provider = AiConfigInferenceProvider(
      id: 'p',
      name: 'Test',
      baseUrl: 'http://localhost:11434',
      apiKey: '',
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: InferenceProviderType.ollama,
    );

    test('throws when maxCompletionTokens is zero', () {
      expect(
        () => repo.generateText(
          prompt: 'Test',
          model: 'llama2',
          temperature: 0.7,
          systemMessage: null,
          provider: provider,
          maxCompletionTokens: 0,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('maxCompletionTokens must be positive'),
          ),
        ),
      );
    });

    test('throws when maxCompletionTokens is negative', () {
      expect(
        () => repo.generateText(
          prompt: 'Test',
          model: 'llama2',
          temperature: 0.7,
          systemMessage: null,
          provider: provider,
          maxCompletionTokens: -5,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('maxCompletionTokens must be positive'),
          ),
        ),
      );
    });
  });

  group('installModel failures carry a kind, not a sentence', () {
    late OllamaInferenceRepository repo;
    late MockHttpClient mockClient;

    const baseUrl = 'http://localhost:11434';

    setUp(() {
      mockClient = MockHttpClient();
      repo = OllamaInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: mockClient,
      );
    });

    void stubInstallStream(String responseBody) {
      final resp = MockStreamedResponse();
      when(() => resp.statusCode).thenReturn(200);
      when(
        () => resp.stream,
      ).thenAnswer(
        (_) => http.ByteStream(Stream.value(utf8.encode(responseBody))),
      );
      when(
        () => mockClient.send(any()),
      ).thenAnswer((_) async => resp);
    }

    Matcher failsWith(OllamaInstallFailure failure, {int? statusCode}) =>
        throwsA(
          isA<OllamaInstallException>()
              .having((e) => e.failure, 'failure', failure)
              .having((e) => e.statusCode, 'statusCode', statusCode),
        );

    for (final (error, failure) in [
      ('model nope not found', OllamaInstallFailure.modelNotFound),
      ('disk full – cannot write more', OllamaInstallFailure.diskFull),
      ('connection refused to server', OllamaInstallFailure.serverUnreachable),
      ('unexpected failure XYZ', OllamaInstallFailure.failed),
    ]) {
      test('"$error" in the pull stream is ${failure.name}', () async {
        stubInstallStream('{"error":"$error"}\n');

        await expectLater(
          repo.installModel('some-model', baseUrl).toList(),
          failsWith(failure),
        );
      });
    }

    test('a refused start carries its HTTP status', () async {
      final resp = MockStreamedResponse();
      when(() => resp.statusCode).thenReturn(500);
      when(() => resp.stream).thenAnswer(
        (_) => http.ByteStream(Stream.value(utf8.encode('Server error'))),
      );
      when(() => mockClient.send(any())).thenAnswer((_) async => resp);

      await expectLater(
        repo.installModel('llama2', baseUrl).toList(),
        failsWith(OllamaInstallFailure.startFailed, statusCode: 500),
      );
    });

    test('a server that never answers is unreachable', () async {
      when(
        () => mockClient.send(any()),
      ).thenThrow(const SocketException('Connection failed'));

      await expectLater(
        repo.installModel('llama2', baseUrl).toList(),
        failsWith(OllamaInstallFailure.serverUnreachable),
      );
    });

    // Ollama accepted the pull and progress is streaming in when the
    // connection fails: that is still the server becoming unreachable, or the
    // download stalling, not an unknown error.
    for (final (error, failure) in [
      (
        const SocketException('Connection reset by peer'),
        OllamaInstallFailure.serverUnreachable,
      ),
      (
        http.ClientException('Connection closed while receiving data'),
        OllamaInstallFailure.serverUnreachable,
      ),
      (TimeoutException('stalled'), OllamaInstallFailure.timedOut),
    ]) {
      test('${error.runtimeType} mid-download is ${failure.name}', () async {
        final resp = MockStreamedResponse();
        when(() => resp.statusCode).thenReturn(200);
        when(() => resp.stream).thenAnswer(
          (_) => http.ByteStream(() async* {
            yield utf8.encode(
              '{"status":"pulling","total":10,"completed":2}\n',
            );
            throw error;
          }()),
        );
        when(() => mockClient.send(any())).thenAnswer((_) async => resp);

        final progress = <OllamaPullProgress>[];
        await expectLater(
          repo.installModel('llama2', baseUrl).forEach(progress.add),
          failsWith(failure),
        );
        // The progress before the failure still reached the caller.
        expect(progress.single.progress, 0.2);
      });
    }

    test('a download that keeps timing out is timedOut', () async {
      when(
        () => mockClient.send(any()),
      ).thenThrow(TimeoutException('slow'));

      await expectLater(
        repo.installModel('llama2', baseUrl).toList(),
        failsWith(OllamaInstallFailure.timedOut),
      );
    });
  });
}

// Test helper classes
