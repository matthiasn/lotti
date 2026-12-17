import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_enums.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/skills/entry_summary_tool.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai_consumption/test_utils.dart';
import 'chat_stream_test_helper.dart';

class _ChatStreamProbe {
  new({required this.content});

  final String content;
  final requests = <ChatCompletionCreateRequest>[];
  final baseUrls = <String>[];
  final apiKeys = <String>[];

  Stream<ChatStreamEvent> call({
    required String baseUrl,
    required String apiKey,
    required ChatCompletionCreateRequest request,
  }) {
    baseUrls.add(baseUrl);
    apiKeys.add(apiKey);
    requests.add(request);

    return Stream.value(
      ChatStreamEvent(
        id: 'chatcmpl-melious-test',
        choices: [
          ChatStreamChoice(
            delta: ChatDelta(content: content),
            index: 0,
          ),
        ],
        object: 'chat.completion.chunk',
        created: DateTime(2024, 3, 15).millisecondsSinceEpoch ~/ 1000,
      ),
    );
  }
}

http.Response _voxtralChatResponse({
  Object? id = 'chatcmpl-voxtral',
  Object? model = 'voxtral-small-24b-2507',
  Object? created = 123,
  Map<String, Object>? environmentImpact,
  Map<String, Object>? billingCost,
}) => http.Response(
  jsonEncode({
    'id': ?id,
    'model': ?model,
    'created': ?created,
    'choices': [
      {
        'index': 0,
        'message': {
          'role': 'assistant',
          'content': 'Lotti uses Voxtral.',
        },
        'finish_reason': 'stop',
      },
    ],
    'usage': {
      'prompt_tokens': 11,
      'completion_tokens': 4,
      'total_tokens': 15,
    },
    'environment_impact': ?environmentImpact,
    'billing_cost': ?billingCost,
  }),
  200,
);

var _temporaryMp3Sequence = 0;

File _temporaryMp3File([List<int> bytes = const [0x49, 0x44, 0x33]]) {
  final file = File(
    '${Directory.systemTemp.path}/lotti_melious_test_${pid}_'
    '${_temporaryMp3Sequence++}.mp3',
  )..writeAsBytesSync(bytes);
  addTearDown(() {
    if (file.existsSync()) file.deleteSync();
  });
  return file;
}

void main() {
  setUpAll(registerAllFallbackValues);
  group('DeepSeek V4.1 forced tool compatibility', () {
    const model = 'deepseek-v4.1-flash';
    const tools = [entrySummaryTool];
    const otherTool = Tool(
      type: 'function',
      function: FunctionDefinition(name: 'other_tool'),
    );

    for (final buffered in [false, true]) {
      for (final path in ['text', 'messages', 'images']) {
        test(
          '$path buffered=$buffered sends auto with the sole tool',
          () async {
            final probe = _ChatStreamProbe(content: 'Analysis');
            Map<String, dynamic>? body;
            final repository = MeliousInferenceRepository(
              domainLogger: MockDomainLogger(),
              chatCompletionStreamFactory: probe.call,
              httpClient: MockClient((request) async {
                body = jsonDecode(request.body) as Map<String, dynamic>;
                return http.Response(
                  jsonEncode({
                    'choices': [
                      {
                        'finish_reason': 'tool_calls',
                        'message': {
                          'tool_calls': [
                            {
                              'id': 'summary-call',
                              'type': 'function',
                              'function': {
                                'name': entrySummaryToolName,
                                'arguments': jsonEncode({
                                  'oneLiner': 'A penguin on ice.',
                                  'tldr': 'A penguin stands on an ice floe.',
                                  'summary': '## Image\nA penguin on ice.',
                                }),
                              },
                            },
                          ],
                        },
                      },
                    ],
                  }),
                  200,
                );
              }),
            );
            addTearDown(repository.close);
            final collector = buffered ? InferenceImpactCollector() : null;
            final stream = switch (path) {
              'text' => repository.generateText(
                prompt: 'Summarize the penguin.',
                model: model,
                baseUrl: 'https://api.melious.ai/v1',
                apiKey: 'test-key',
                tools: tools,
                toolChoice: entrySummaryToolChoiceFor('glm-5.3-flash'),
                impactCollector: collector,
              ),
              'messages' => repository.generateTextWithMessages(
                messages: const [
                  UserMessage(
                    content: UserTextContent('Summarize the penguin.'),
                  ),
                ],
                model: model,
                baseUrl: 'https://api.melious.ai/v1',
                apiKey: 'test-key',
                tools: tools,
                toolChoice: entrySummaryToolChoiceFor('glm-5.3-flash'),
                impactCollector: collector,
              ),
              _ => repository.generateWithImages(
                prompt: 'Summarize the penguin.',
                images: const ['cGVuZ3Vpbg=='],
                model: model,
                baseUrl: 'https://api.melious.ai/v1',
                apiKey: 'test-key',
                tools: tools,
                toolChoice: entrySummaryToolChoiceFor('glm-5.3-flash'),
                impactCollector: collector,
              ),
            };
            final chunks = await stream.toList();
            final request = body ?? probe.requests.single.toJson();
            expect(request['tool_choice'], 'auto');
            expect(request['tools'], [entrySummaryTool.toJson()]);
            // A streamed call goes through createStream, which sets it.
            if (buffered) expect(request['stream'], isFalse);
            expect(request['model'], model);
            if (buffered) {
              final call =
                  chunks.single.choices!.single.delta.toolCalls!.single;
              expect(call.function!.name, entrySummaryToolName);
              expect(jsonDecode(call.function!.arguments!), {
                'oneLiner': 'A penguin on ice.',
                'tldr': 'A penguin stands on an ice floe.',
                'summary': '## Image\nA penguin on ice.',
              });
            }
          },
        );
      }
    }

    test('does not relax other models, modes, or ambiguous tool lists', () {
      const auto = ToolChoiceAuto();
      const required = ToolChoiceRequired();
      const none = ToolChoiceNone();
      for (final candidate in ['deepseek-v4-flash-0731', 'gemma-4-26b-a4b']) {
        expect(
          MeliousInferenceRepository.resolveToolChoice(
            candidate,
            tools,
            entrySummaryToolChoiceFor('glm-5.3-flash'),
          ),
          entrySummaryToolChoiceFor('glm-5.3-flash'),
        );
      }
      for (final choice in [null, auto, required, none]) {
        expect(
          MeliousInferenceRepository.resolveToolChoice(model, tools, choice),
          choice,
        );
      }
      for (final offered in <List<Tool>?>[
        null,
        [],
        [otherTool],
        [entrySummaryTool, otherTool],
      ]) {
        expect(
          MeliousInferenceRepository.resolveToolChoice(
            model,
            offered,
            entrySummaryToolChoiceFor('glm-5.3-flash'),
          ),
          entrySummaryToolChoiceFor('glm-5.3-flash'),
        );
      }
    });
  });

  group('MeliousInferenceRepository', () {
    const baseUrl = 'https://api.melious.ai/v1';
    const apiKey = 'sk-mel-test';

    AiConfigInferenceProvider meliousProvider() {
      return AiConfig.inferenceProvider(
        id: 'provider-melious',
        name: 'Melious.ai',
        baseUrl: baseUrl,
        apiKey: apiKey,
        createdAt: DateTime(2024, 3, 15),
        inferenceProviderType: InferenceProviderType.melious,
      ) as AiConfigInferenceProvider;
    }

    test('listModels fetches include_meta and maps capabilities', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((request) async {
          expect(request.method, equals('GET'));
          expect(request.url.path, equals('/v1/models'));
          expect(request.url.queryParameters['include_meta'], equals('true'));
          expect(
            request.headers['authorization'],
            equals('Bearer $apiKey'),
          );

          return http.Response(
            jsonEncode({
              'object': 'list',
              'data': [
                {
                  'id': 'qwen/qwen3-vl-plus',
                  'object': 'model',
                  'created': 1710460800,
                  'owned_by': 'qwen',
                  '_meta': {
                    'type': 'chat',
                    'input_modalities': ['text'],
                    'output_modalities': ['text'],
                    'context_length': 131072,
                    'capabilities': {
                      'streaming': true,
                      'function_calling': true,
                      'vision': true,
                      'reasoning': true,
                    },
                  },
                },
                {
                  'id': 'openai/whisper-large-v3',
                  'object': 'model',
                  'created': 1710460800,
                  'owned_by': 'openai',
                  '_meta': {
                    'type': 'audio',
                    'input_modalities': ['audio'],
                    'output_modalities': ['text'],
                    'capabilities': {'streaming': false},
                  },
                },
                {
                  'id': 'black-forest-labs/flux-2-klein',
                  'object': 'model',
                  'created': 1710460800,
                  'owned_by': 'black-forest-labs',
                  '_meta': {
                    'type': 'image',
                    'input_modalities': ['text'],
                    'output_modalities': ['image'],
                    'capabilities': {'streaming': false},
                  },
                },
                {
                  'id': 'baai/bge-m3',
                  'object': 'model',
                  'created': 1710460800,
                  'owned_by': 'baai',
                  '_meta': {
                    'type': 'embeddings',
                    'input_modalities': ['text'],
                    'output_modalities': <String>[],
                    'capabilities': <String, Object?>{},
                  },
                },
                {
                  'id': 'bge-reranker-v2-m3',
                  'object': 'model',
                  'created': 1710460800,
                  'owned_by': 'baai',
                  '_meta': {
                    'type': 'rerank',
                    'input_modalities': ['text'],
                    'output_modalities': <String>[],
                    'capabilities': <String, Object?>{},
                  },
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(repository.close);

      final models = await repository.listModels(
        baseUrl: baseUrl,
        apiKey: apiKey,
      );

      expect(models, hasLength(5));

      final vision = models[0];
      expect(vision.providerModelId, equals('qwen/qwen3-vl-plus'));
      expect(vision.name, equals('Qwen3 VL Plus'));
      expect(
        vision.inputModalities,
        containsAll([Modality.text, Modality.image]),
      );
      expect(vision.outputModalities, contains(Modality.text));
      expect(vision.isReasoningModel, isTrue);
      expect(vision.supportsFunctionCalling, isTrue);
      expect(vision.description, contains('Context: 131072 tokens'));
      expect(vision.description, contains('vision'));
      expect(vision.description, contains('tools'));

      final audio = models[1];
      expect(audio.inputModalities, contains(Modality.audio));
      expect(audio.outputModalities, contains(Modality.text));

      final image = models[2];
      expect(image.inputModalities, contains(Modality.text));
      expect(image.outputModalities, contains(Modality.image));

      for (final nonChat in models.skip(3)) {
        expect(nonChat.inputModalities, contains(Modality.text));
        expect(nonChat.outputModalities, contains(Modality.text));
      }
      expect(models[3].description, contains('embeddings model'));
      expect(models[4].description, contains('rerank model'));
    });

    test(
      'listModels accepts top-level arrays and plain string model IDs',
      () async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((request) async {
            expect(request.url.path, equals('/v1/models'));
            expect(request.url.queryParameters['include_meta'], equals('true'));

            return http.Response(
              jsonEncode([
                'deepseek-v4-pro',
                {
                  'id': 'gemma-4-26b-a4b',
                  'owned_by': 'google',
                  '_meta': {
                    'capabilities': {'vision': true, 'reasoning': true},
                  },
                },
              ]),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        final models = await repository.listModels(
          baseUrl: baseUrl,
          apiKey: apiKey,
        );

        expect(models, hasLength(2));
        expect(models.first.providerModelId, 'deepseek-v4-pro');
        expect(models.first.name, 'DeepSeek V4 Pro');
        expect(models.first.inputModalities, [Modality.text]);
        expect(models.first.outputModalities, [Modality.text]);
        expect(models.first.isReasoningModel, isTrue);
        expect(models.first.supportsFunctionCalling, isTrue);

        expect(models.last.providerModelId, 'gemma-4-26b-a4b');
        expect(models.last.inputModalities, contains(Modality.image));
        expect(models.last.isReasoningModel, isTrue);
      },
    );

    test(
      'listModels reads reasoning from the Melious reasoning_type field',
      () async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((request) async {
            // The shape Melious returned on 2026-12-17: reasoning sits in
            // `reasoning_type`, never in `capabilities`.
            Map<String, dynamic> entry(String id, String reasoningType) => {
              'id': id,
              '_meta': {
                'type': 'chat',
                'capabilities': {'streaming': true, 'function_calling': true},
                'reasoning_type': reasoningType,
              },
            };
            return http.Response(
              jsonEncode({
                'object': 'list',
                'data': [
                  entry('deepseek-v4.1-flash-1214', 'reasoning'),
                  entry('deepseek-v4.1-flash', 'hybrid'),
                  entry('clef-flash', 'non_reasoning'),
                ],
              }),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        final models = await repository.listModels(
          baseUrl: baseUrl,
          apiKey: apiKey,
        );

        expect(
          {for (final m in models) m.providerModelId: m.isReasoningModel},
          {
            'deepseek-v4.1-flash-1214': true,
            'deepseek-v4.1-flash': true,
            'clef-flash': false,
          },
        );
      },
    );

    test(
      'listModels merges live Melious metadata with curated capabilities',
      () async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((request) async {
            expect(request.url.queryParameters['include_meta'], equals('true'));

            return http.Response(
              jsonEncode({
                'object': 'list',
                'data': [
                  {
                    'id': 'deepseek-v4-pro',
                    'object': 'model',
                    'owned_by': 'melious',
                    '_meta': {
                      'type': 'chat',
                      'input_modalities': ['text'],
                      'output_modalities': ['text'],
                      'capabilities': {
                        'streaming': true,
                        'json_schema': true,
                        'function_calling': true,
                        'structured_output': true,
                      },
                      'context_length': 1000000,
                    },
                  },
                  {
                    'id': 'flux-2-klein-9b',
                    'object': 'model',
                    'owned_by': 'melious',
                    '_meta': {
                      'type': 'image',
                      'input_modalities': ['text', 'image'],
                      'output_modalities': ['image'],
                      'capabilities': {
                        'text_to_image': true,
                        'image_to_image': true,
                      },
                    },
                  },
                  {
                    'id': 'voxtral-small-24b-2507',
                    'object': 'model',
                    'owned_by': 'melious',
                    '_meta': {
                      'type': 'chat',
                      'input_modalities': ['text', 'audio'],
                      'output_modalities': ['text'],
                      'capabilities': {
                        'supports_audio': true,
                        'vision': true,
                      },
                    },
                  },
                  {
                    'id': 'whisper-large-v3-turbo',
                    'object': 'model',
                    'owned_by': 'melious',
                    '_meta': {
                      'type': 'audio',
                      'input_modalities': ['audio'],
                      'output_modalities': ['text'],
                      'capabilities': {
                        'transcription': true,
                        'translation': true,
                      },
                    },
                  },
                  {
                    'id': 'qwen3-next-80b-a3b-thinking',
                    'object': 'model',
                    'owned_by': 'melious',
                    '_meta': {
                      'type': 'chat',
                      'input_modalities': ['text'],
                      'output_modalities': ['text'],
                      'capabilities': {
                        'function_calling': true,
                      },
                    },
                  },
                ],
              }),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        final models = await repository.listModels(
          baseUrl: baseUrl,
          apiKey: apiKey,
        );

        final deepseek = models.singleWhere(
          (model) => model.providerModelId == 'deepseek-v4-pro',
        );
        expect(deepseek.name, 'DeepSeek V4 Pro');
        expect(
          deepseek.isReasoningModel,
          isTrue,
          reason:
              'The live catalog currently omits a reasoning flag for this '
              'known Melious default, so curated capabilities must be merged.',
        );
        expect(deepseek.supportsFunctionCalling, isTrue);
        expect(deepseek.description, contains('Context: 1000000 tokens'));

        final image = models.singleWhere(
          (model) => model.providerModelId == 'flux-2-klein-9b',
        );
        expect(
          image.inputModalities,
          containsAll([Modality.text, Modality.image]),
        );
        expect(image.outputModalities, contains(Modality.image));
        expect(image.description, contains('text to image'));
        expect(image.description, contains('image to image'));

        final audioChat = models.singleWhere(
          (model) => model.providerModelId == 'voxtral-small-24b-2507',
        );
        expect(
          audioChat.inputModalities,
          containsAll([Modality.text, Modality.audio, Modality.image]),
        );
        expect(audioChat.outputModalities, contains(Modality.text));

        final whisper = models.singleWhere(
          (model) => model.providerModelId == 'whisper-large-v3-turbo',
        );
        expect(whisper.name, 'Whisper Large v3 Turbo');
        expect(whisper.inputModalities, contains(Modality.audio));
        expect(whisper.outputModalities, contains(Modality.text));
        expect(whisper.description, contains('transcription'));
        expect(whisper.description, contains('translation'));

        final namedThinkingModel = models.singleWhere(
          (model) => model.providerModelId == 'qwen3-next-80b-a3b-thinking',
        );
        expect(namedThinkingModel.isReasoningModel, isTrue);
      },
    );

    test(
      'listModels falls back to plain /models when include_meta fails',
      () async {
        var call = 0;
        final logger = MockDomainLogger();
        final repository = MeliousInferenceRepository(
          domainLogger: logger,
          httpClient: MockClient((request) async {
            call++;
            if (call == 1) {
              expect(
                request.url.queryParameters['include_meta'],
                equals('true'),
              );
              return http.Response(
                jsonEncode({
                  'error': {'message': 'include_meta is not supported'},
                }),
                400,
              );
            }

            expect(
              request.url.queryParameters,
              isNot(contains('include_meta')),
            );
            return http.Response(
              jsonEncode({
                'data': ['deepseek-v4-pro'],
              }),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        // Credentials in the configured URL must never reach a log line.
        final models = await repository.listModels(
          baseUrl: baseUrl.replaceFirst('://', '://user:secret@'),
          apiKey: apiKey,
        );

        expect(call, 2);
        expect(models, hasLength(1));
        expect(models.single.providerModelId, 'deepseek-v4-pro');
        expect(models.single.isReasoningModel, isTrue);

        // The planned fallback is a warning, not an error.
        verify(
          () => logger.log(
            LogDomain.ai,
            'Melious metadata catalog failed (HTTP 400); retrying plain '
            '/models as degraded fallback',
            subDomain: any(named: 'subDomain'),
            level: InsightLevel.warn,
          ),
        ).called(1);
        verifyNever(
          () => logger.error(
            any(),
            any<Object>(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
            message: any(named: 'message'),
            errorType: any(named: 'errorType'),
          ),
        );
        final lines = verify(
          () => logger.log(
            LogDomain.ai,
            captureAny(),
            subDomain: any(named: 'subDomain'),
            level: any(named: 'level'),
          ),
        ).captured.cast<String>();
        expect(
          lines.where((l) => l.contains('Fetching Melious')),
          hasLength(2),
        );
        expect(lines, everyElement(isNot(contains('secret'))));
        expect(lines, everyElement(isNot(contains('include_meta=true'))));
      },
    );

    test(
      'preferred streaming retains collector and cancels before first token',
      () async {
        var stopped = false;
        ChatCompletionCreateRequest? sent;
        final source = StreamController<ChatStreamEvent>(
          onCancel: () => stopped = true,
        );
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient(
            (_) async => http.Response('{"choices":[]}', 200),
          ),
          chatCompletionStreamFactory:
              ({required baseUrl, required apiKey, required request}) {
                sent = request;
                return source.stream;
              },
        );
        addTearDown(repository.close);
        final impact = InferenceImpactCollector();
        final subscription = repository
            .generateText(
              prompt: 'synthetic',
              model: 'deepseek-v4.1-flash',
              baseUrl: baseUrl,
              apiKey: apiKey,
              preferStreaming: true,
              impactCollector: impact,
            )
            .listen((_) {});
        expect(sent?.streamOptions?.includeUsage, isTrue);
        await subscription.cancel();
        expect(stopped, isTrue);
        expect(impact.impact, isNull);
        await source.close();
      },
    );

    test(
      'explicit stream rejection falls back with the identical model',
      () async {
        final requests = <Map<String, dynamic>>[];
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((request) async {
            requests.add(jsonDecode(request.body) as Map<String, dynamic>);
            return http.Response(
              jsonEncode({
                'choices': [
                  {
                    'message': {'content': 'Recorded [1]'},
                  },
                ],
              }),
              200,
            );
          }),
          chatCompletionStreamFactory:
              ({required baseUrl, required apiKey, required request}) =>
                  Stream.error(
                    const ApiException(
                      message: 'unsupported',
                      statusCode: 400,
                      param: 'stream',
                    ),
                  ),
        );
        addTearDown(repository.close);
        final chunks = await repository
            .generateText(
              prompt: 'synthetic',
              model: 'glm-5.3-flash',
              baseUrl: baseUrl,
              apiKey: apiKey,
              preferStreaming: true,
            )
            .toList();
        expect(chunks.first.choices?.first.delta.content, 'Recorded [1]');
        expect(requests.single['model'], 'glm-5.3-flash');
        expect(requests.single['stream'], isFalse);
      },
    );

    for (final shape in [
      'overload',
      'other parameter',
      'invalid body',
      'no detail',
      'partial',
      'sync error',
    ]) {
      test('stream failure $shape never silently reruns inference', () async {
        var bufferedCalls = 0;
        final error = shape == 'sync error'
            ? StateError('synthetic failure')
            : ApiException(
                message: 'synthetic failure',
                statusCode: shape == 'overload' ? 503 : 400,
                param: switch (shape) {
                  'other parameter' => 'model',
                  'invalid body' || 'no detail' => null,
                  _ => 'stream',
                },
              );
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async {
            bufferedCalls++;
            return http.Response('{}', 200);
          }),
          chatCompletionStreamFactory:
              ({required baseUrl, required apiKey, required request}) {
                if (error is StateError) throw error;
                return Stream.multi((controller) {
                  if (shape == 'partial') {
                    controller.add(
                      const ChatStreamEvent(
                        id: 'partial',
                        object: 'chat.completion.chunk',
                        created: 0,
                        choices: [],
                      ),
                    );
                  }
                  controller
                    ..addError(error)
                    ..close();
                });
              },
        );
        addTearDown(repository.close);
        await expectLater(
          repository
              .generateText(
                prompt: 'synthetic',
                model: 'deepseek-v4.1-flash',
                baseUrl: baseUrl,
                apiKey: apiKey,
                preferStreaming: true,
                impactCollector: InferenceImpactCollector(),
              )
              .toList(),
          throwsA(same(error)),
        );
        expect(bufferedCalls, 0);
      });
    }

    test(
      'default SDK streaming decodes text and usage through the HTTP boundary',
      () async {
        final sent = <Map<String, dynamic>>[];
        final transport = MockClient((request) async {
          sent.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(
            'data: ${jsonEncode({
              'id': 'synthetic-stream',
              'object': 'chat.completion.chunk',
              'created': 0,
              'model': 'glm-5.3',
              'choices': [
                {
                  'index': 0,
                  'delta': {'content': 'Recorded penguins'},
                },
              ],
            })}\n\n'
            'data: ${jsonEncode({
              'id': 'synthetic-stream',
              'object': 'chat.completion.chunk',
              'created': 0,
              'model': 'glm-5.3',
              'choices': <Object?>[],
              'usage': {'prompt_tokens': 8, 'completion_tokens': 2, 'total_tokens': 10},
            })}\n\ndata: [DONE]\n\n',
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        });
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: transport,
        );
        addTearDown(repository.close);
        final sdkClient = MockHttpClient();
        when(() => sdkClient.send(any())).thenAnswer(
          (call) => transport.send(
            call.positionalArguments.single as http.BaseRequest,
          ),
        );
        final chunks = await http.runWithClient(
          () => repository
              .generateText(
                prompt: 'Synthetic penguin question',
                model: 'glm-5.3',
                baseUrl: baseUrl,
                apiKey: apiKey,
                preferStreaming: true,
                impactCollector: InferenceImpactCollector(),
              )
              .toList(),
          () => sdkClient,
        );
        expect(
          chunks.first.choices?.single.delta.content,
          'Recorded penguins',
        );
        expect(chunks.last.usage?.totalTokens, 10);
        expect(sent.single['stream'], isTrue);
        expect(sent.single['stream_options'], {'include_usage': true});
        expect(sent.single['model'], 'glm-5.3');
        verify(sdkClient.close).called(1);
      },
    );

    test('generateText streams text and sends prompt request body', () async {
      final probe = _ChatStreamProbe(content: 'melious response');
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        chatCompletionStreamFactory: probe.call,
      );
      addTearDown(repository.close);

      final chunks = await repository
          .generateText(
            prompt: 'Say hello',
            model: 'minimax-m2.7',
            baseUrl: baseUrl,
            apiKey: apiKey,
            systemMessage: 'Be concise.',
            temperature: 0.2,
            maxCompletionTokens: 128,
          )
          .toList();

      expect(chunks.single.choices?.single.delta.content, 'melious response');

      expect(probe.baseUrls.single, baseUrl);
      expect(probe.apiKeys.single, apiKey);
      final request = probe.requests.single;
      expect(request.model, contains('minimax-m2.7'));
      expect(request.streamOptions, isNull);
      expect(request.temperature, 0.2);
      expect(request.maxCompletionTokens, 128);
      expect(request.messages, hasLength(2));
      expect(request.messages.first.role, 'system');
      expect(request.messages.last.role, 'user');
      expect(jsonEncode(request.toJson()), contains('Say hello'));
      expect(jsonEncode(request.toJson()), contains('Be concise.'));
    });

    test(
      'generateTextWithMessages forwards conversation history to Melious',
      () async {
        final probe = _ChatStreamProbe(content: 'history response');
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          chatCompletionStreamFactory: probe.call,
        );
        addTearDown(repository.close);

        final chunks = await repository
            .generateTextWithMessages(
              messages: [
                const SystemMessage(content: 'System context.'),
                const UserMessage(
                  content: UserTextContent('Previous user turn'),
                ),
              ],
              model: 'deepseek-v4-pro',
              baseUrl: baseUrl,
              apiKey: apiKey,
              maxCompletionTokens: 256,
            )
            .toList();

        expect(
          chunks.single.choices?.single.delta.content,
          'history response',
        );

        expect(probe.baseUrls.single, baseUrl);
        expect(probe.apiKeys.single, apiKey);
        final request = probe.requests.single;
        expect(request.model, contains('deepseek-v4-pro'));
        expect(request.maxCompletionTokens, 256);
        expect(request.messages, hasLength(2));
        expect(request.messages.first.role, 'system');
        expect(request.messages.last.role, 'user');
        expect(jsonEncode(request.toJson()), contains('Previous user turn'));
      },
    );

    test('generateWithImages sends multimodal message parts', () async {
      final probe = _ChatStreamProbe(content: 'vision response');
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        chatCompletionStreamFactory: probe.call,
      );
      addTearDown(repository.close);

      final chunks = await repository
          .generateWithImages(
            prompt: 'Describe this image',
            model: 'gemma-4-26b-a4b',
            baseUrl: baseUrl,
            apiKey: apiKey,
            images: const ['abc123'],
            systemMessage: 'Use visual evidence only.',
          )
          .toList();

      expect(chunks.single.choices?.single.delta.content, 'vision response');

      expect(probe.baseUrls.single, baseUrl);
      expect(probe.apiKeys.single, apiKey);
      final request = probe.requests.single;
      expect(request.model, contains('gemma-4-26b-a4b'));
      expect(request.messages, hasLength(2));
      expect(request.messages.first.role, 'system');
      expect(request.messages.last.role, 'user');
      final requestString = jsonEncode(request.toJson());
      expect(requestString, contains('Describe this image'));
      expect(requestString, contains('Use visual evidence only.'));
      expect(requestString, contains('data:image/jpeg;base64,abc123'));
    });

    test(
      'the default Melious client shares one authenticated chat stream',
      () async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
        );
        addTearDown(repository.close);

        final body = await captureChatRequest(
          () => repository.generateText(
            prompt: 'Say hello',
            model: 'minimax-m2.7',
            baseUrl: baseUrl,
            apiKey: apiKey,
            systemMessage: 'Be concise.',
            maxCompletionTokens: 128,
          ),
          baseUrl: baseUrl,
          apiKey: apiKey,
          model: 'minimax-m2.7',
        );
        expect(body['messages'], [
          {'role': 'system', 'content': 'Be concise.'},
          {'role': 'user', 'content': 'Say hello'},
        ]);
        expect(body['max_completion_tokens'], 128);
        expect(body, isNot(contains('stream_options')));
      },
    );

    test('listModels surfaces provider error messages', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'error': {'message': 'Invalid Melious API key'},
            }),
            401,
          );
        }),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
        throwsA(
          isA<InferenceHttpException>()
              .having((e) => e.message, 'message', 'Invalid Melious API key')
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('listModels validates required request parameters', () {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
      );
      addTearDown(repository.close);

      expect(
        () => repository.listModels(baseUrl: '', apiKey: apiKey),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => repository.listModels(baseUrl: baseUrl, apiKey: ''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('listModels wraps malformed JSON responses', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async => http.Response('{', 200)),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            contains('Melious model list response was not valid JSON'),
          ),
        ),
      );
    });

    test('listModels rejects malformed catalog payloads', () async {
      Future<void> expectMessage({
        required Object payload,
        required String message,
      }) async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async {
            return http.Response(jsonEncode(payload), 200);
          }),
        );
        addTearDown(repository.close);

        await expectLater(
          repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
          throwsA(
            isA<InferenceHttpException>().having(
              (e) => e.message,
              'message',
              contains(message),
            ),
          ),
        );
      }

      await expectMessage(
        payload: 'not-a-list',
        message:
            'Melious model list response must be a JSON object with '
            'data[] or a JSON array',
      );
      await expectMessage(
        payload: const <String, Object?>{},
        message:
            'Melious model list response must be a JSON object with '
            'data[] or a JSON array',
      );
      await expectMessage(
        payload: const {
          'data': [42],
        },
        message: 'Melious model entry must be a JSON object or string id',
      );
      await expectMessage(
        payload: const {
          'data': [
            {'object': 'model'},
          ],
        },
        message: 'Melious model entry is missing a string id',
      );
    });

    test(
      'listModels coerces modality aliases and truthy metadata values',
      () async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 'custom/speech-json-model',
                    'owned_by': 'custom',
                    '_meta': {
                      'type': 'unexpected-kind',
                      'input_modalities': ['speech', 'vision'],
                      'output_modalities': ['text'],
                      'context_length': '4096',
                      'capabilities': {
                        'audio_input': 'true',
                        'function_calling': 1,
                        'reasoning': 'true',
                        'structured_output': true,
                        'json_schema': true,
                        'diarization': 'TRUE',
                        'code_generation': 2,
                        'computer_use': true,
                        'lora': 0,
                        'streaming': 'false',
                      },
                    },
                  },
                ],
              }),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        final models = await repository.listModels(
          baseUrl: '$baseUrl?existing=1',
          apiKey: apiKey,
        );

        expect(models, hasLength(1));
        final model = models.single;
        expect(model.name, 'Speech JSON Model');
        expect(
          model.inputModalities,
          containsAll([Modality.audio, Modality.image, Modality.text]),
        );
        expect(model.outputModalities, equals([Modality.text]));
        expect(model.isReasoningModel, isTrue);
        expect(model.supportsFunctionCalling, isTrue);
        expect(model.description, contains('Context: 4096 tokens'));
        // Truthy flags are labelled in the catalog's fixed order; falsy ones
        // (0, "false") are left out.
        expect(
          model.description,
          contains(
            'Features: audio input, diarization, reasoning, tools, '
            'structured output, JSON schema, code generation, computer use.',
          ),
        );
      },
    );

    test(
      'listModels handles sparse metadata and direct error messages',
      () async {
        var call = 0;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async {
            call++;
            if (call == 1) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 'openai/gpt-4.1-mini',
                      'owned_by': '   ',
                      '_meta': {
                        'type': 'embedding',
                        'input_modalities': 'text',
                        'output_modalities': null,
                        'context_length': 2048.5,
                        'capabilities': {
                          'streaming': 0,
                          'function_calling': false,
                          'reasoning': 'false',
                        },
                      },
                    },
                  ],
                }),
                200,
              );
            }

            return http.Response(
              jsonEncode({'message': 'top-level Melious failure'}),
              429,
            );
          }),
        );
        addTearDown(repository.close);

        final models = await repository.listModels(
          baseUrl: baseUrl,
          apiKey: apiKey,
        );

        expect(models.single.name, 'GPT 4.1 Mini');
        expect(models.single.description, contains('embeddings model'));
        expect(models.single.description, contains('Context: 2048 tokens'));
        expect(models.single.isReasoningModel, isFalse);
        expect(models.single.supportsFunctionCalling, isFalse);

        await expectLater(
          repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
          throwsA(
            isA<InferenceHttpException>().having(
              (e) => e.message,
              'message',
              contains('top-level Melious failure'),
            ),
          ),
        );
      },
    );

    test('listModels wraps timeout and transport failures', () async {
      var timeoutCalls = 0;
      final timeoutRepository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) {
          timeoutCalls++;
          return Completer<http.Response>().future;
        }),
      );
      addTearDown(timeoutRepository.close);

      await expectLater(
        timeoutRepository.listModels(
          baseUrl: baseUrl,
          apiKey: apiKey,
          timeout: Duration.zero,
        ),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            contains('Melious model list request timed out'),
          ),
        ),
      );
      expect(timeoutCalls, 1);

      var failingCalls = 0;
      final failingRepository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          failingCalls++;
          throw Exception('socket closed');
        }),
      );
      addTearDown(failingRepository.close);

      await expectLater(
        failingRepository.listModels(baseUrl: baseUrl, apiKey: apiKey),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            contains('Failed to fetch Melious models'),
          ),
        ),
      );
      expect(failingCalls, 1);
    });

    test('listModels clips raw non-JSON error bodies', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          return http.Response('x' * 260, 500);
        }),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
        throwsA(
          isA<InferenceHttpException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having(
                (e) => e.message,
                'message prefix',
                startsWith('include_meta failed:'),
              )
              .having(
                (e) => e.message,
                'raw body is clipped',
                contains('${'x' * 240}...'),
              )
              .having(
                (e) => e.message,
                'plain fallback failure',
                contains('plain /models failed:'),
              ),
        ),
      );
    });

    test(
      'transcribeAudio sends multipart request and returns transcript',
      () async {
        http.BaseRequest? captured;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming((request, _) async {
            captured = request;
            return http.StreamedResponse(
              Stream.value(utf8.encode(jsonEncode({'text': 'bonjour'}))),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        final chunks = await repository
            .transcribeAudio(
              model: 'openai/whisper-large-v3',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
            )
            .toList();

        expect(chunks.single.id, startsWith('melious-transcription-'));
        expect(chunks.single.choices?.single.delta.content, 'bonjour');
        expect(captured, isA<http.MultipartRequest>());
        final request = captured! as http.MultipartRequest;
        expect(request.url.toString(), '$baseUrl/audio/transcriptions');
        expect(request.headers['Authorization'], 'Bearer $apiKey');
        expect(request.fields['model'], 'openai/whisper-large-v3');
        expect(request.fields['response_format'], 'json');
        // No dictionary terms -> no bias prompt field at all.
        expect(request.fields.containsKey('prompt'), isFalse);
        expect(request.files.single.filename, 'audio.m4a');
      },
    );

    test('transcription timeout includes a stalled response body', () {
      fakeAsync((async) {
        final body = StreamController<List<int>>();
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming(
            (_, _) async => http.StreamedResponse(body.stream, 200),
          ),
        );
        Object? failure;
        final subscription = repository
            .transcribeAudio(
              model: 'whisper-large-v3',
              audioBase64: base64Encode([1]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              timeout: const Duration(seconds: 1),
            )
            .listen(
              (_) => fail('A stalled body must not yield a transcript'),
              onError: (Object error) => failure = error,
            );
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 1));
        expect(
          failure,
          isA<TranscriptionException>().having(
            (e) => e.statusCode,
            'status',
            408,
          ),
        );
        unawaited(subscription.cancel());
        unawaited(body.close());
        async.flushMicrotasks();
        repository.close();
      });
    });

    group('oversized transcription', () {
      late Directory directory;
      late String audio;
      var prepared = 0;
      var cleaned = 0;

      setUpAll(() {
        audio = base64Encode(
          Uint8List(MeliousInferenceRepository.maxTranscriptionUploadBytes + 1),
        );
      });
      setUp(() {
        directory = Directory.systemTemp.createTempSync(
          'lotti_audio_segments_',
        );
        prepared = 0;
        cleaned = 0;
      });
      tearDown(() => directory.deleteSync(recursive: true));

      Stream<File> segments(Uint8List bytes) async* {
        expect(
          bytes.length,
          MeliousInferenceRepository.maxTranscriptionUploadBytes + 1,
        );
        for (var index = 1; index <= 3; index++) {
          final file = File('${directory.path}/$index.mp3')
            ..writeAsBytesSync([index]);
          prepared++;
          try {
            yield file;
          } finally {
            file.deleteSync();
            cleaned++;
          }
        }
      }

      test(
        'timed uploads restore recording offsets after every part succeeds',
        () async {
          var calls = 0;
          List<AudioTimedSegment>? timing;
          final repository = MeliousInferenceRepository(
            domainLogger: MockDomainLogger(),
            audioSegmentEncoder: segments,
            httpClient: MockClient.streaming((request, _) async {
              calls++;
              expect(
                (request as http.MultipartRequest).fields['response_format'],
                'verbose_json',
              );
              expect(timing, isNull, reason: 'No partial timing is exposed');
              return http.StreamedResponse(
                Stream.value(
                  utf8.encode(
                    jsonEncode({
                      'text': 'Part $calls',
                      'segments': [
                        {'text': 'Part $calls', 'start': 10.25, 'end': 11.5},
                      ],
                    }),
                  ),
                ),
                200,
              );
            }),
          );
          addTearDown(repository.close);
          final result = await repository
              .transcribeAudio(
                model: 'whisper-large-v3',
                audioBase64: audio,
                baseUrl: baseUrl,
                apiKey: apiKey,
                onSegments: (value) => timing = value,
              )
              .single;
          expect(timing!.map((s) => s.startMilliseconds), [
            10250,
            1210250,
            2410250,
          ]);
          expect(timing!.map((s) => s.endMilliseconds), [
            11500,
            1211500,
            2411500,
          ]);
          expect(
            result.choices!.single.delta.content,
            'Part 1\n\nPart 2\n\nPart 3',
          );
          expect(calls, 3);
          expect(cleaned, 3);
        },
      );

      for (final invalid in ['missing', 'outside part']) {
        test(
          '$invalid timing discards every part and stops later uploads',
          () async {
            var calls = 0;
            var callbacks = 0;
            final repository = MeliousInferenceRepository(
              domainLogger: MockDomainLogger(),
              audioSegmentEncoder: segments,
              httpClient: MockClient((_) async {
                calls++;
                return http.Response(
                  jsonEncode({
                    'text': 'Part $calls',
                    'segments': calls == 2 && invalid == 'missing'
                        ? null
                        : [
                            {
                              'text': 'Part $calls',
                              'start': 1,
                              'end': calls == 2 ? 1201 : 2,
                            },
                          ],
                  }),
                  200,
                );
              }),
            );
            addTearDown(repository.close);
            await expectLater(
              repository
                  .transcribeAudio(
                    model: 'whisper-large-v3',
                    audioBase64: audio,
                    baseUrl: baseUrl,
                    apiKey: apiKey,
                    onSegments: (_) => callbacks++,
                  )
                  .toList(),
              throwsA(isA<TranscriptionException>()),
            );
            expect(calls, 2);
            expect(callbacks, 0);
            expect(cleaned, 2);
          },
        );
      }

      test(
        'uploads sequential MP3 parts and combines text, usage and impact',
        () async {
          var calls = 0;
          final collector = InferenceImpactCollector();
          final repository = MeliousInferenceRepository(
            domainLogger: MockDomainLogger(),
            audioSegmentEncoder: segments,
            httpClient: MockClient.streaming((request, _) async {
              calls++;
              expect(prepared, calls);
              expect(cleaned, calls - 1);
              final multipart = request as http.MultipartRequest;
              expect(multipart.files.single.filename, 'audio.mp3');
              expect(multipart.files.single.length, 1);
              expect(multipart.fields['prompt'], 'Penguin');
              return http.StreamedResponse(
                Stream.value(
                  utf8.encode(
                    jsonEncode({
                      'text': 'Part $calls',
                      'usage': {
                        'prompt_tokens': calls,
                        'completion_tokens': 2,
                        'total_tokens': calls + 2,
                      },
                      'billing_cost': {'credits': calls},
                      'environment_impact': {'energy_kwh': calls},
                    }),
                  ),
                ),
                200,
              );
            }),
          );
          addTearDown(repository.close);
          final result = await repository
              .transcribeAudio(
                model: 'whisper-large-v3',
                audioBase64: audio,
                baseUrl: baseUrl,
                apiKey: apiKey,
                contextBiasTerms: ['Penguin'],
                impactCollector: collector,
              )
              .single;
          expect(
            result.choices?.single.delta.content,
            'Part 1\n\nPart 2\n\nPart 3',
          );
          expect(result.usage?.promptTokens, 6);
          expect(result.usage?.completionTokens, 6);
          expect(result.usage?.totalTokens, 12);
          expect(collector.impact?.costCredits, 6);
          expect(collector.impact?.energyKwh, 6);
          expect(collector.impact?.costCreditsDecimal, isNull);
          expect(calls, 3);
          expect(cleaned, 3);
          expect(directory.listSync(), isEmpty);
        },
      );

      test('rejects an oversized encoded part before uploading it', () async {
        var calls = 0;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          audioSegmentEncoder: segments,
          temporaryFileReader: (_) async => Uint8List(
            MeliousInferenceRepository.maxTranscriptionUploadBytes + 1,
          ),
          httpClient: MockClient.streaming((request, _) async {
            calls++;
            throw StateError('Oversized audio must not be uploaded');
          }),
        );
        addTearDown(repository.close);
        await expectLater(
          repository
              .transcribeAudio(
                model: 'whisper-large-v3',
                audioBase64: audio,
                baseUrl: baseUrl,
                apiKey: apiKey,
              )
              .toList(),
          throwsA(
            isA<TranscriptionException>().having(
              (e) => e.statusCode,
              'status',
              413,
            ),
          ),
        );
        expect(calls, 0);
        expect(prepared, 1);
        expect(cleaned, 1);
        expect(directory.listSync(), isEmpty);
      });

      for (final empty in [true, false]) {
        test('audio preparation failure is typed (empty=$empty)', () async {
          final repository = MeliousInferenceRepository(
            domainLogger: MockDomainLogger(),
            audioSegmentEncoder: (_) => empty
                ? const Stream<File>.empty()
                : Stream<File>.error(
                    const FormatException('Synthetic decoder failure'),
                  ),
            httpClient: MockClient.streaming(
              (_, _) async => throw StateError('No upload is possible'),
            ),
          );
          addTearDown(repository.close);
          await expectLater(
            repository
                .transcribeAudio(
                  model: 'whisper-large-v3',
                  audioBase64: audio,
                  baseUrl: baseUrl,
                  apiKey: apiKey,
                )
                .toList(),
            throwsA(
              isA<TranscriptionException>().having(
                (e) => e.originalError,
                'cause',
                isA<FormatException>(),
              ),
            ),
          );
        });
      }

      test('canceling aborts the upload and cleans its segment', () async {
        final started = Completer<void>();
        final finished = Completer<void>();
        final response = Completer<http.StreamedResponse>();
        final aborted = Completer<void>();
        Stream<File> cancelableSegments(Uint8List bytes) async* {
          try {
            yield* segments(bytes);
          } finally {
            finished.complete();
          }
        }

        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          audioSegmentEncoder: cancelableSegments,
          httpClient: MockClient.streaming((request, _) async {
            if (!started.isCompleted) started.complete();
            unawaited(
              (request as http.AbortableMultipartRequest).abortTrigger!.then((
                _,
              ) {
                if (!aborted.isCompleted) aborted.complete();
              }),
            );
            return response.future;
          }),
        );
        addTearDown(repository.close);
        final results = <ChatStreamEvent>[];
        final subscription = repository
            .transcribeAudio(
              model: 'whisper-large-v3',
              audioBase64: audio,
              baseUrl: baseUrl,
              apiKey: apiKey,
            )
            .listen(results.add);
        await started.future;
        await subscription.cancel();
        await aborted.future;
        // A transport may win the cancellation race and return success.
        response.complete(
          http.StreamedResponse(
            Stream.value(utf8.encode('{"text":"Late result"}')),
            200,
          ),
        );
        await finished.future;
        expect(prepared, 1);
        expect(cleaned, 1);
        expect(results, isEmpty);
        expect(directory.listSync(), isEmpty);
      });

      test(
        'a failed part cleans files and never returns a partial transcript',
        () async {
          var calls = 0;
          final repository = MeliousInferenceRepository(
            domainLogger: MockDomainLogger(),
            audioSegmentEncoder: segments,
            httpClient: MockClient.streaming((request, _) async {
              calls++;
              return http.StreamedResponse(
                Stream.value(
                  utf8.encode(
                    jsonEncode(
                      calls == 1
                          ? {
                              'text': 'First part',
                              'usage': {
                                'prompt_tokens': 10,
                                'completion_tokens': 5,
                                'total_tokens': 15,
                              },
                              'billing_cost': {'credits': 2},
                            }
                          : {
                              'error': {'message': 'Unavailable'},
                            },
                    ),
                  ),
                ),
                calls == 1 ? 200 : 503,
              );
            }),
          );
          addTearDown(repository.close);
          final received = <ChatStreamEvent>[];
          await expectLater(
            repository
                .transcribeAudio(
                  model: 'whisper-large-v3',
                  audioBase64: audio,
                  baseUrl: baseUrl,
                  apiKey: apiKey,
                )
                .forEach(received.add),
            throwsA(
              isA<TranscriptionException>()
                  .having(
                    (e) => e.statusCode,
                    'status',
                    503,
                  )
                  .having((e) => e.completedSegments, 'completedSegments', 1)
                  .having(
                    (e) => e.partialUsage?.totalTokens,
                    'partial tokens',
                    15,
                  )
                  .having(
                    (e) => e.partialImpact?.costCredits,
                    'partial credits',
                    2,
                  ),
            ),
          );
          expect(received, isEmpty);
          expect(calls, 2);
          expect(prepared, 2);
          expect(cleaned, 2);
          expect(directory.listSync(), isEmpty);
        },
      );
    });

    test(
      'transcribeAudio captures Melious billing and impact data',
      () async {
        final impactCollector = InferenceImpactCollector();
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming(
            (_, _) async => http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  jsonEncode({
                    'text': 'bonjour',
                    'environment_impact': {
                      'energy_kwh': 0.0031,
                      'carbon_g_co2': 0.93,
                      'water_liters': 0.12,
                      'renewable_percent': 87.5,
                      'pue': 1.2,
                      'location': 'FI',
                      'provider_id': 'upstream-whisper',
                    },
                    'billing_cost': {'credits': '0.0007'},
                  }),
                ),
              ),
              200,
            ),
          ),
        );
        addTearDown(repository.close);

        await repository
            .transcribeAudio(
              model: 'openai/whisper-large-v3',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              impactCollector: impactCollector,
            )
            .drain<void>();

        expect(
          impactCollector.impact,
          const MeliousCallImpact(
            energyKwh: 0.0031,
            carbonGCo2: 0.93,
            waterLiters: 0.12,
            renewablePercent: 87.5,
            pue: 1.2,
            dataCenter: 'FI',
            providerId: 'upstream-whisper',
            costCredits: 0.0007,
            costCreditsDecimal: '0.0007',
          ),
        );
      },
    );

    test(
      'transcribeAudio leaves the collector empty when Melious reports no '
      'impact',
      () async {
        final impactCollector = InferenceImpactCollector();
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming(
            (_, _) async => http.StreamedResponse(
              Stream.value(utf8.encode(jsonEncode({'text': 'bonjour'}))),
              200,
            ),
          ),
        );
        addTearDown(repository.close);

        final chunks = await repository
            .transcribeAudio(
              model: 'openai/whisper-large-v3',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              impactCollector: impactCollector,
            )
            .toList();

        // The transcript still arrives — a response without impact fields is
        // normal, not an error.
        expect(chunks.single.choices?.single.delta.content, 'bonjour');
        expect(impactCollector.impact, isNull);
      },
    );

    test(
      'transcribeChatAudio sends temporary MP3 and deletes it after success',
      () async {
        http.Request? captured;
        const mp3Bytes = [0x49, 0x44, 0x33, 0x04];
        late File temporaryMp3;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((request) async {
            captured = request;
            return _voxtralChatResponse(
              id: 42,
              model: 42,
              created: 'not-an-integer',
            );
          }),
          audioToTemporaryMp3Encoder: (sourceBytes) async {
            expect(sourceBytes, [1, 2, 3]);
            return temporaryMp3 = _temporaryMp3File(mp3Bytes);
          },
        );
        addTearDown(repository.close);

        final chunks = await repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe exactly. Required spelling: Lotti.',
              maxCompletionTokens: 321,
            )
            .toList();

        expect(chunks.single.id, startsWith('melious-audio-'));
        expect(chunks.single.created, 0);
        expect(chunks.single.model, 'voxtral-small-24b-2507');
        expect(captured?.url.toString(), '$baseUrl/chat/completions');
        expect(captured?.headers['Accept'], 'application/json');
        final body = jsonDecode(captured!.body) as Map<String, dynamic>;
        expect(body['stream'], isFalse);
        final messages = body['messages']! as List<dynamic>;
        final content =
            (messages.single as Map<String, dynamic>)['content']!
                as List<dynamic>;
        expect(content.first, {
          'type': 'input_audio',
          'input_audio': {
            'data': base64Encode(mp3Bytes),
            'format': 'mp3',
          },
        });
        expect(content.last, {
          'type': 'text',
          'text': 'Transcribe exactly. Required spelling: Lotti.',
        });
        expect(body['max_tokens'], 321);
        expect(temporaryMp3.existsSync(), isFalse);
      },
    );

    test(
      'transcribeChatAudio captures Melious billing and impact data',
      () async {
        final impactCollector = InferenceImpactCollector();
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient(
            (_) async => _voxtralChatResponse(
              environmentImpact: {
                'energy_kwh': 0.0125,
                'carbon_g_co2': 3.75,
                'water_liters': 0.5,
                'renewable_percent': 87.5,
                'pue': 1.2,
                'location': 'FI',
                'provider_id': 'upstream-voxtral',
              },
              billingCost: {'credits': '0.0042'},
            ),
          ),
          audioToTemporaryMp3Encoder: (_) async => _temporaryMp3File(),
        );
        addTearDown(repository.close);

        await repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
              impactCollector: impactCollector,
            )
            .drain<void>();

        expect(
          impactCollector.impact,
          const MeliousCallImpact(
            energyKwh: 0.0125,
            carbonGCo2: 3.75,
            waterLiters: 0.5,
            renewablePercent: 87.5,
            pue: 1.2,
            dataCenter: 'FI',
            providerId: 'upstream-voxtral',
            costCredits: 0.0042,
            costCreditsDecimal: '0.0042',
          ),
        );
      },
    );

    test(
      'transcribeChatAudio passes source audio to the MP3 encoder',
      () async {
        final wavBytes = base64Decode('UklGRgAAAABXQVZF');
        Uint8List? encodedSource;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async => _voxtralChatResponse()),
          audioToTemporaryMp3Encoder: (bytes) async {
            encodedSource = bytes;
            return _temporaryMp3File();
          },
        );
        addTearDown(repository.close);

        final chunks = await repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode(wavBytes),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
            )
            .toList();

        expect(chunks.single.id, 'chatcmpl-voxtral');
        expect(encodedSource, wavBytes);
      },
    );

    test('transcribeChatAudio surfaces native conversion failures', () async {
      var requestSent = false;
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          requestSent = true;
          return _voxtralChatResponse();
        }),
        audioToTemporaryMp3Encoder: (_) async =>
            throw Exception('GStreamer AAC decoder unavailable'),
      );
      addTearDown(repository.close);

      await expectLater(
        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe exactly. Required spelling: Lotti.',
            )
            .toList(),
        throwsA(
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('GStreamer AAC decoder unavailable'),
              contains('request melious-audio-'),
            ),
          ),
        ),
      );
      expect(requestSent, isFalse);
    });

    test('transcribeChatAudio rejects and removes an empty MP3', () async {
      var requestSent = false;
      late File temporaryMp3;
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          requestSent = true;
          return _voxtralChatResponse();
        }),
        audioToTemporaryMp3Encoder: (_) async {
          return temporaryMp3 = _temporaryMp3File([]);
        },
      );
      addTearDown(repository.close);

      await expectLater(
        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
            )
            .toList(),
        throwsA(
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            contains('Temporary MP3 encoder produced an empty file'),
          ),
        ),
      );

      expect(requestSent, isFalse);
      expect(temporaryMp3.existsSync(), isFalse);
    });

    test(
      'transcribeChatAudio preserves structured provider error detail',
      () async {
        late File temporaryMp3;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'error': {
                  'code': 'INFERENCE_3103',
                  'message': 'All Voxtral providers failed',
                },
              }),
              503,
            ),
          ),
          audioToTemporaryMp3Encoder: (_) async {
            return temporaryMp3 = _temporaryMp3File();
          },
        );
        addTearDown(repository.close);

        await expectLater(
          repository
              .transcribeChatAudio(
                model: 'voxtral-small-24b-2507',
                audioBase64: base64Encode([1, 2, 3]),
                baseUrl: baseUrl,
                apiKey: apiKey,
                prompt: 'Transcribe.',
              )
              .toList(),
          throwsA(
            isA<TranscriptionException>()
                .having((error) => error.statusCode, 'statusCode', 503)
                .having(
                  (error) => error.message,
                  'message',
                  contains('All Voxtral providers failed'),
                )
                .having(
                  (error) => error.message,
                  'HTTP detail',
                  contains('HTTP 503'),
                ),
          ),
        );
        expect(temporaryMp3.existsSync(), isFalse);
      },
    );

    test('transcribeChatAudio times out with a request id', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) => Completer<http.Response>().future),
        audioToTemporaryMp3Encoder: (_) async => _temporaryMp3File(),
      );
      addTearDown(repository.close);

      await expectLater(
        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
              timeout: Duration.zero,
            )
            .toList(),
        throwsA(
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('timed out'),
              contains('preparing the temporary MP3'),
              contains('request melious-audio-'),
            ),
          ),
        ),
      );
    });

    test('transcribeChatAudio bounds MP3 encoding time', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        audioToTemporaryMp3Encoder: (_) => Completer<File>().future,
      );
      addTearDown(repository.close);

      await expectLater(
        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
              timeout: Duration.zero,
            )
            .toList(),
        throwsA(
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            allOf(contains('timed out'), contains('request melious-audio-')),
          ),
        ),
      );
    });

    test(
      'transcribeChatAudio default permits preparation longer than 60 seconds',
      () async {
        final startedAt = DateTime(2024, 3, 15, 12);
        var currentTime = startedAt;
        var requestSent = false;
        late File temporaryMp3;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          clockSource: Clock(() => currentTime),
          httpClient: MockClient((_) async {
            requestSent = true;
            return _voxtralChatResponse();
          }),
          audioToTemporaryMp3Encoder: (_) async {
            currentTime = startedAt.add(const Duration(seconds: 61));
            return temporaryMp3 = _temporaryMp3File();
          },
        );
        addTearDown(repository.close);

        final responses = await repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
            )
            .toList();

        expect(requestSent, isTrue);
        expect(
          responses.single.choices?.single.delta.content,
          'Lotti uses Voxtral.',
        );
        expect(temporaryMp3.existsSync(), isFalse);
      },
    );

    test('transcribeChatAudio shares an explicit timeout across stages', () {
      fakeAsync((async) {
        final startedAt = DateTime(2024, 3, 15, 12);
        var currentTime = startedAt;
        late File temporaryMp3;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          clockSource: Clock(() => currentTime),
          httpClient: MockClient((_) => Completer<http.Response>().future),
          audioToTemporaryMp3Encoder: (_) async {
            currentTime = startedAt.add(const Duration(seconds: 40));
            return temporaryMp3 = _temporaryMp3File();
          },
          temporaryFileReader: (file) async => file.readAsBytesSync(),
        );
        Object? failure;
        var completed = false;

        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
              timeout: const Duration(seconds: 60),
            )
            .toList()
            .then<void>(
              (_) {
                completed = true;
              },
              onError: (Object error, StackTrace _) {
                failure = error;
                completed = true;
              },
            );
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 19));
        expect(completed, isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(completed, isTrue);
        expect(
          failure,
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('timed out'),
              contains('waiting for the Voxtral response'),
              contains('request melious-audio-'),
            ),
          ),
        );
        expect(temporaryMp3.existsSync(), isFalse);
        repository.close();
      });
    });

    test(
      'transcribeChatAudio skips HTTP after MP3 encoding exhausts timeout',
      () {
        fakeAsync((async) {
          final startedAt = DateTime(2024, 3, 15, 12);
          var currentTime = startedAt;
          var requestSent = false;
          late File temporaryMp3;
          final repository = MeliousInferenceRepository(
            domainLogger: MockDomainLogger(),
            clockSource: Clock(() => currentTime),
            httpClient: MockClient((_) async {
              requestSent = true;
              return _voxtralChatResponse();
            }),
            audioToTemporaryMp3Encoder: (_) async {
              currentTime = startedAt.add(const Duration(seconds: 60));
              return temporaryMp3 = _temporaryMp3File();
            },
          );
          Object? failure;

          repository
              .transcribeChatAudio(
                model: 'voxtral-small-24b-2507',
                audioBase64: base64Encode([1, 2, 3]),
                baseUrl: baseUrl,
                apiKey: apiKey,
                prompt: 'Transcribe.',
                timeout: const Duration(seconds: 60),
              )
              .toList()
              .then<void>(
                (_) {},
                onError: (Object error, StackTrace _) {
                  failure = error;
                },
              );
          async.flushMicrotasks();

          expect(requestSent, isFalse);
          expect(
            failure,
            isA<TranscriptionException>().having(
              (error) => error.message,
              'message',
              allOf(contains('timed out'), contains('request melious-audio-')),
            ),
          );
          expect(temporaryMp3.existsSync(), isFalse);
          repository.close();
        });
      },
    );

    test('transcribeChatAudio prefixes conversion status detail', () {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        audioToTemporaryMp3Encoder: (_) async => throw TranscriptionException(
          'Native audio decoder rejected the recording',
          provider: 'audio_decoder',
          statusCode: 422,
        ),
      );
      addTearDown(repository.close);

      expect(
        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
            )
            .toList(),
        throwsA(
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            allOf(
              startsWith('HTTP 422: Native audio decoder'),
              contains('request melious-audio-'),
            ),
          ),
        ),
      );
    });

    final malformedChatCases =
        <({String description, http.Response response, String message})>[
          (
            description: 'rejects non-JSON chat responses',
            response: http.Response('not-json', 200),
            message: 'not valid JSON',
          ),
          (
            description: 'rejects non-object chat responses',
            response: http.Response('[]', 200),
            message: 'invalid chat-audio response',
          ),
          (
            description: 'rejects chat responses without transcript text',
            response: http.Response(jsonEncode({'choices': <Object>[]}), 200),
            message: 'returned no transcript',
          ),
        ];
    for (final testCase in malformedChatCases) {
      test('transcribeChatAudio ${testCase.description}', () {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async => testCase.response),
          audioToTemporaryMp3Encoder: (_) async => _temporaryMp3File(),
        );
        addTearDown(repository.close);

        expect(
          repository
              .transcribeChatAudio(
                model: 'voxtral-small-24b-2507',
                audioBase64: base64Encode([1, 2, 3]),
                baseUrl: baseUrl,
                apiKey: apiKey,
                prompt: 'Transcribe.',
              )
              .toList(),
          throwsA(
            isA<TranscriptionException>().having(
              (error) => error.message,
              'message',
              contains(testCase.message),
            ),
          ),
        );
      });
    }

    test('transcribeChatAudio wraps transport failures', () {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async => throw Exception('network down')),
        audioToTemporaryMp3Encoder: (_) async => _temporaryMp3File(),
      );
      addTearDown(repository.close);

      expect(
        repository
            .transcribeChatAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              prompt: 'Transcribe.',
            )
            .toList(),
        throwsA(
          isA<TranscriptionException>().having(
            (error) => error.message,
            'message',
            allOf(contains('request failed'), contains('network down')),
          ),
        ),
      );
    });

    final invalidChatArguments =
        <({String model, String audio, String baseUrl, String apiKey})>[
          (model: ' ', audio: 'audio', baseUrl: baseUrl, apiKey: apiKey),
          (model: 'voxtral', audio: '', baseUrl: baseUrl, apiKey: apiKey),
          (model: 'voxtral', audio: 'audio', baseUrl: ' ', apiKey: apiKey),
          (model: 'voxtral', audio: 'audio', baseUrl: baseUrl, apiKey: ' '),
        ];
    for (final arguments in invalidChatArguments) {
      test('transcribeChatAudio validates required arguments $arguments', () {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
        );
        addTearDown(repository.close);

        expect(
          repository
              .transcribeChatAudio(
                model: arguments.model,
                audioBase64: arguments.audio,
                baseUrl: arguments.baseUrl,
                apiKey: arguments.apiKey,
                prompt: 'Transcribe.',
              )
              .toList(),
          throwsArgumentError,
        );
      });
    }

    test(
      'transcribeAudio forwards speech-dictionary terms as the OpenAI '
      'prompt field, trimmed, de-blanked, and capped at 100 terms',
      () async {
        http.BaseRequest? captured;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming((request, _) async {
            captured = request;
            return http.StreamedResponse(
              Stream.value(utf8.encode(jsonEncode({'text': 'hallo'}))),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        await repository
            .transcribeAudio(
              model: 'voxtral-small-24b-2507',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              contextBiasTerms: [
                '  Lotti ',
                '',
                'Voxtral',
                for (var i = 0; i < 120; i++) 'term-$i',
              ],
            )
            .toList();

        final request = captured! as http.MultipartRequest;
        final prompt = request.fields['prompt']!;
        final terms = prompt.split(', ');
        expect(terms.length, 100);
        expect(terms.first, 'Lotti');
        expect(terms[1], 'Voxtral');
        expect(terms, isNot(contains('')));
        expect(terms, contains('term-0'));
        // Terms beyond the 100-term cap are dropped from the tail.
        expect(terms, isNot(contains('term-99')));
      },
    );

    test(
      'transcribeAudio supports custom response format and timeout',
      () async {
        http.BaseRequest? captured;
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming((request, _) async {
            captured = request;
            return http.StreamedResponse(
              Stream.value(utf8.encode(jsonEncode({'text': 'ciao'}))),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        await repository
            .transcribeAudio(
              model: 'openai/whisper-large-v3',
              audioBase64: base64Encode([1, 2, 3]),
              baseUrl: baseUrl,
              apiKey: apiKey,
              responseFormat: 'verbose_json',
            )
            .toList();

        final request = captured! as http.MultipartRequest;
        expect(request.fields['response_format'], 'verbose_json');

        final timeoutRepository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient.streaming((_, _) {
            return Completer<http.StreamedResponse>().future;
          }),
        );
        addTearDown(timeoutRepository.close);

        await expectLater(
          timeoutRepository
              .transcribeAudio(
                model: 'openai/whisper-large-v3',
                audioBase64: base64Encode([1, 2, 3]),
                baseUrl: baseUrl,
                apiKey: apiKey,
                timeout: Duration.zero,
              )
              .toList(),
          throwsA(
            isA<TranscriptionException>()
                .having(
                  (e) => e.provider,
                  'provider',
                  'MeliousInferenceRepository',
                )
                .having((e) => e.statusCode, 'statusCode', 408),
          ),
        );
      },
    );

    test('transcribeAudio validates required request parameters', () {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
      );
      addTearDown(repository.close);

      expect(
        () => repository.transcribeAudio(
          model: '',
          audioBase64: 'abc',
          baseUrl: baseUrl,
          apiKey: apiKey,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => repository.transcribeAudio(
          model: 'openai/whisper-large-v3',
          audioBase64: '',
          baseUrl: baseUrl,
          apiKey: apiKey,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => repository.transcribeAudio(
          model: 'openai/whisper-large-v3',
          audioBase64: 'abc',
          baseUrl: '',
          apiKey: apiKey,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => repository.transcribeAudio(
          model: 'openai/whisper-large-v3',
          audioBase64: 'abc',
          baseUrl: baseUrl,
          apiKey: '',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('generateImage decodes base64 image responses', () async {
      const pngBytes = [137, 80, 78, 71];
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((request) async {
          expect(request.method, equals('POST'));
          expect(request.url.path, equals('/v1/images/generations'));
          expect(
            request.headers['authorization'],
            equals('Bearer $apiKey'),
          );

          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['model'], equals('flux-2-klein'));
          expect(body['prompt'], equals('a quiet lake'));
          expect(body.containsKey('size'), isFalse);
          expect(body['width'], equals(1792));
          expect(body['height'], equals(1008));
          expect(body['response_format'], equals('b64_json'));

          return http.Response(
            jsonEncode({
              'data': [
                {'b64_json': base64Encode(pngBytes)},
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(repository.close);

      final image = await repository.generateImage(
        prompt: 'a quiet lake',
        model: 'flux-2-klein',
        provider: meliousProvider(),
      );

      expect(image.bytes, equals(pngBytes));
      expect(image.mimeType, equals('image/png'));
    });

    test('generateImage decodes data-uri MIME types', () async {
      const webpBytes = [82, 73, 70, 70];
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'b64_json':
                      'data:image/webp;base64,${base64Encode(webpBytes)}',
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(repository.close);

      final image = await repository.generateImage(
        prompt: 'a quiet lake',
        model: 'flux-2-klein',
        provider: meliousProvider(),
      );

      expect(image.bytes, equals(webpBytes));
      expect(image.mimeType, equals('image/webp'));
    });

    test(
      'generateImage records impact only when the response carries data',
      () async {
        const pngBytes = [137, 80, 78, 71];
        http.Response imageResponse({required bool withImpact}) {
          return http.Response(
            jsonEncode({
              'data': [
                {'b64_json': base64Encode(pngBytes)},
              ],
              if (withImpact) ...{
                'environment_impact': {
                  'energy_kwh': 0.004,
                  'carbon_g_co2': 1.5,
                  'location': 'SE',
                },
                'billing_cost': {'credits': 0.05},
              },
            }),
            200,
          );
        }

        final impactRepository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient(
            (_) async => imageResponse(withImpact: true),
          ),
        );
        addTearDown(impactRepository.close);

        final collectorWithImpact = InferenceImpactCollector();
        await impactRepository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
          impactCollector: collectorWithImpact,
        );

        expect(collectorWithImpact.impact, isNotNull);
        expect(collectorWithImpact.impact!.energyKwh, 0.004);
        expect(collectorWithImpact.impact!.carbonGCo2, 1.5);
        expect(collectorWithImpact.impact!.dataCenter, 'SE');
        expect(collectorWithImpact.impact!.costCredits, 0.05);

        final plainRepository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient(
            (_) async => imageResponse(withImpact: false),
          ),
        );
        addTearDown(plainRepository.close);

        final collectorWithoutImpact = InferenceImpactCollector();
        await plainRepository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
          impactCollector: collectorWithoutImpact,
        );

        expect(
          collectorWithoutImpact.impact,
          isNull,
          reason:
              'a response without impact data must not touch the '
              'collector',
        );
      },
    );

    test('generateImage rejects reference images explicitly', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
          referenceImages: const [
            ProcessedReferenceImage(
              base64Data: 'abc',
              mimeType: 'image/jpeg',
            ),
          ],
        ),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('generateImage surfaces provider error messages', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({'error': 'image model unavailable'}),
            503,
          );
        }),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
        ),
        throwsA(
          isA<InferenceHttpException>()
              .having((e) => e.statusCode, 'statusCode', 503)
              .having((e) => e.message, 'message', 'image model unavailable'),
        ),
      );
    });

    test('generateImage wraps malformed JSON and transport failures', () async {
      final malformedRepository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async => http.Response('{', 200)),
      );
      addTearDown(malformedRepository.close);

      await expectLater(
        malformedRepository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
        ),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            'Melious image generation response was not valid JSON',
          ),
        ),
      );

      final timeoutRepository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) => Completer<http.Response>().future),
      );
      addTearDown(timeoutRepository.close);

      await expectLater(
        timeoutRepository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
          timeout: Duration.zero,
        ),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            'Melious image generation request timed out',
          ),
        ),
      );

      final failingRepository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient((_) async {
          throw Exception('connection reset');
        }),
      );
      addTearDown(failingRepository.close);

      await expectLater(
        failingRepository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider(),
        ),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            contains('Failed to generate Melious image'),
          ),
        ),
      );
    });

    test('generateImage rejects malformed image payloads', () async {
      final cases = <Object>[
        const [],
        const <String, Object?>{'data': []},
        const {
          'data': ['not-an-object'],
        },
        const {
          'data': [
            {'url': 'https://example.com/image.png'},
          ],
        },
      ];

      for (final payload in cases) {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async {
            return http.Response(jsonEncode(payload), 200);
          }),
        );
        addTearDown(repository.close);

        await expectLater(
          repository.generateImage(
            prompt: 'a quiet lake',
            model: 'flux-2-klein',
            provider: meliousProvider(),
          ),
          throwsA(isA<InferenceHttpException>()),
        );
      }
    });

    test('generateImage validates required parameters', () async {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.generateImage(
          prompt: '',
          model: 'flux-2-klein',
          provider: meliousProvider(),
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        repository.generateImage(
          prompt: 'a quiet lake',
          model: '',
          provider: meliousProvider(),
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        repository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider().copyWith(baseUrl: ''),
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        repository.generateImage(
          prompt: 'a quiet lake',
          model: 'flux-2-klein',
          provider: meliousProvider().copyWith(apiKey: ''),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('isMeliousTranscriptionModel matches speech-to-text model IDs', () {
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'openai/whisper-large-v3',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'mistral/voxtral-small-latest',
        ),
        isFalse,
        reason:
            'Melious Voxtral catalog rows are chat models with audio input; '
            'the chat endpoint reports usage and impact metadata.',
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'mistral/voxtral-mini-transcribe',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel('qwen3-asr'),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'custom/transcription-fast',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'custom-transcribe-model',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'custom-stt-model',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousTranscriptionModel(
          'qwen/qwen3-vl-plus',
        ),
        isFalse,
      );
    });

    test('isMeliousChatAudioModel matches Voxtral model IDs', () {
      expect(
        MeliousInferenceRepository.isMeliousChatAudioModel(
          'voxtral-small-24b-2507',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousChatAudioModel(
          'MISTRAL/VOXTRAL-SMALL-LATEST',
        ),
        isTrue,
      );
      expect(
        MeliousInferenceRepository.isMeliousChatAudioModel(
          'openai/whisper-large-v3',
        ),
        isFalse,
      );
      expect(
        MeliousInferenceRepository.isMeliousChatAudioModel(
          'mistral/voxtral-mini-transcribe',
        ),
        isFalse,
      );
    });

    test(
      'listModels falls back to top-level capabilities and metadata key',
      () async {
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: MockClient((_) async {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 'custom-metadata-model',
                    'owned_by': 'custom',
                    // Top-level capabilities with no capabilities inside
                    // `metadata` forces the capability fallback path.
                    'capabilities': {
                      'function_calling': true,
                      'reasoning': true,
                    },
                    // `metadata` (not `_meta`) forces the alternate metadata key
                    // in both the model mapping and the description builder.
                    'metadata': {
                      'type': 'chat',
                      'input_modalities': ['text'],
                      'output_modalities': ['text'],
                      'context_length': 8192,
                    },
                  },
                ],
              }),
              200,
            );
          }),
        );
        addTearDown(repository.close);

        final model = (await repository.listModels(
          baseUrl: baseUrl,
          apiKey: apiKey,
        )).single;

        expect(model.providerModelId, 'custom-metadata-model');
        expect(model.supportsFunctionCalling, isTrue);
        expect(model.isReasoningModel, isTrue);
        expect(model.description, contains('Context: 8192 tokens'));
      },
    );

    test('listModels logs key-only summaries for malformed rows', () async {
      // A row that throws (no string id) but still carries `_meta.capabilities`
      // exercises the metaKeys/capabilityKeys branches of the catalog-row
      // error summary, which names keys and never the row's values.
      final logger = MockDomainLogger();
      final repository = MeliousInferenceRepository(
        domainLogger: logger,
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'object': 'model',
                  '_meta': {
                    'capabilities': {
                      'padding': 'x' * 900,
                    },
                  },
                },
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
        throwsA(
          isA<InferenceHttpException>().having(
            (e) => e.message,
            'message',
            contains('Melious model entry is missing a string id'),
          ),
        ),
      );
      verify(
        () => logger.error(
          LogDomain.ai,
          any<Object>(that: isA<InferenceHttpException>()),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'MeliousInferenceRepository',
          message: any<String?>(
            named: 'message',
            that: allOf(
              contains(
                'id=<missing>; keys=object,_meta; metaKeys=capabilities',
              ),
              contains('capabilityKeys=padding'),
              isNot(contains('xxx')),
            ),
          ),
        ),
      ).called(1);
    });
  });

  group('non-streaming impact path', () {
    const baseUrl = 'https://api.melious.ai/v1';
    const apiKey = 'key';

    test(
      'completed response impact survives cancellation without late text',
      () {
        fakeAsync((async) {
          final pending = Completer<http.Response>();
          var requested = false;
          final repository = MeliousInferenceRepository(
            domainLogger: MockDomainLogger(),
            httpClient: MockClient((_) {
              requested = true;
              // A response already in flight can win the HTTP abort race.
              return pending.future;
            }),
          );
          addTearDown(repository.close);
          final collector = InferenceImpactCollector();
          final received = <ChatStreamEvent>[];
          final subscription = repository
              .generateText(
                prompt: 'synthetic question',
                model: 'deepseek-v4.1-flash',
                baseUrl: baseUrl,
                apiKey: apiKey,
                impactCollector: collector,
              )
              .listen(received.add);
          async.flushMicrotasks();
          expect(requested, isTrue);
          unawaited(subscription.cancel());
          pending.complete(
            http.Response(
              jsonEncode({
                'choices': [
                  {
                    'message': {'content': 'Do not emit after cancellation'},
                  },
                ],
                'billing_cost': {'credits': '0.0007'},
                'environment_impact': {'energy_kwh': 0.0031},
              }),
              200,
            ),
          );
          async.flushMicrotasks();
          expect(received, isEmpty);
          expect(collector.impact?.costCreditsDecimal, '0.0007');
          expect(collector.impact?.energyKwh, 0.0031);
        });
      },
    );

    for (final deadline in [false, true]) {
      test(
        'query cancellation deadline=$deadline aborts only its HTTP call',
        () async {
          late FakeAsync fakeClock;
          late Future<Object?> outcome;
          late Future<String> sibling;
          fakeAsync((async) {
            fakeClock = async;
            final pending = <Completer<http.StreamedResponse>>[];
            final aborted = <bool>[];
            final repository = MeliousInferenceRepository(
              domainLogger: MockDomainLogger(),
              httpClient: MockClient.streaming((request, _) {
                final index = pending.length;
                final response = Completer<http.StreamedResponse>();
                pending.add(response);
                aborted.add(false);
                if (request is http.AbortableRequest) {
                  unawaited(
                    request.abortTrigger!.then((_) {
                      aborted[index] = true;
                      if (!response.isCompleted) {
                        response.completeError(
                          http.RequestAbortedException(request.url),
                        );
                      }
                    }),
                  );
                }
                return response.future;
              }),
            );
            addTearDown(repository.close);
            final accounting = AiInteractionCaptureTestBench.create();
            Stream<ChatStreamEvent> raw() => repository.generateText(
              prompt: 'synthetic question',
              model: 'deepseek-v4.1-flash',
              baseUrl: baseUrl,
              apiKey: apiKey,
              impactCollector: InferenceImpactCollector(),
            );
            Stream<String> generate() => accounting.capture
                .captureStream(
                  workType: AiWorkType.textGeneration,
                  interactionKind: AiInteractionKind.chatCompletion,
                  responseType: AiConsumptionResponseType.textGeneration,
                  providerType: InferenceProviderType.melious,
                  modelId: 'deepseek-v4.1-flash',
                  requestText: 'synthetic question',
                  invoke: raw,
                  responseText: (chunk) => chunk.textDelta ?? '',
                )
                .map(
                  (chunk) => chunk.textDelta ?? '',
                );
            final cancellation = QueryCancellation();
            outcome = cancellation
                .collect(generate())
                .then<Object?>(
                  (_) => fail('Cancelled query must not return an answer'),
                  onError: (Object error) => error,
                );
            sibling = generate().join();
            async.flushMicrotasks();
            try {
              expect(pending, hasLength(2));
              if (deadline) {
                async.elapse(const Duration(minutes: 2));
              } else {
                cancellation.cancel();
              }
              async.flushMicrotasks();
              expect(aborted, [true, false]);
              pending[1].complete(
                http.StreamedResponse(
                  Stream.value(
                    utf8.encode(
                      '{"choices":[{"message":{"content":"sibling answer"}}]}',
                    ),
                  ),
                  200,
                ),
              );
              async.flushMicrotasks();
            } finally {
              for (final response in pending) {
                if (!response.isCompleted) {
                  response.complete(
                    http.StreamedResponse(
                      Stream.value(utf8.encode('{"choices":[]}')),
                      200,
                    ),
                  );
                }
              }
              async.flushMicrotasks();
            }
          });
          // Cancellation may return Dart's shared root-zone null future.
          // Drain both microtask queues without advancing real or fake time.
          Object? failure;
          String? siblingAnswer;
          unawaited(outcome.then<void>((value) => failure = value));
          unawaited(sibling.then<void>((value) => siblingAnswer = value));
          for (
            var turn = 0;
            turn < 20 && (failure == null || siblingAnswer == null);
            turn++
          ) {
            await Future<void>.value();
            fakeClock.flushMicrotasks();
          }
          expect(
            failure,
            deadline ? isA<TimeoutException>() : isA<QueryCancelled>(),
          );
          expect(siblingAnswer, 'sibling answer');
        },
      );
    }

    MeliousInferenceRepository repositoryWith(MockClientHandler handler) {
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: MockClient(handler),
      );
      addTearDown(repository.close);
      return repository;
    }

    Future<List<ChatStreamEvent>> collectChat(
      MeliousInferenceRepository repository,
      InferenceImpactCollector collector, {
      String model = 'glm-5.2',
      ReasoningEffort? reasoningEffort,
    }) {
      return repository
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('hi')),
            ],
            model: model,
            baseUrl: baseUrl,
            apiKey: apiKey,
            reasoningEffort: reasoningEffort,
            impactCollector: collector,
          )
          .toList();
    }

    String contentOf(List<ChatStreamEvent> chunks) {
      return chunks
          .expand(
            (c) => c.choices ?? const <ChatStreamChoice>[],
          )
          .map((ch) => ch.delta.content ?? '')
          .join();
    }

    List<ToolCallDelta> toolCallsOf(
      List<ChatStreamEvent> chunks,
    ) {
      return chunks
          .expand(
            (c) => c.choices ?? const <ChatStreamChoice>[],
          )
          .expand(
            (ch) => ch.delta.toolCalls ?? const <ToolCallDelta>[],
          )
          .toList();
    }

    test(
      'generateTextWithMessages with a collector issues a non-streaming '
      'request, returns a synthetic chunk, and records impact',
      () async {
        late http.Request captured;
        final repo = repositoryWith((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'Hello world'},
                  'finish_reason': 'stop',
                },
              ],
              'usage': {
                'prompt_tokens': 1000,
                'completion_tokens': 500,
                'total_tokens': 1500,
                'cached_tokens': 100,
                'completion_tokens_details': {'reasoning_tokens': 250},
              },
              'environment_impact': {
                'energy_kwh': 0.0003,
                'carbon_g_co2': 0.12,
                'water_liters': 0.01,
                'location': 'FI',
                'provider_id': 'nebius',
                'renewable_percent': 100,
                'pue': 1.1,
              },
              'billing_cost': {'credits': 0.002},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final collector = InferenceImpactCollector();
        final chunks = await collectChat(
          repo,
          collector,
          reasoningEffort: ReasoningEffort.high,
        );

        // A non-streaming POST to /chat/completions was issued.
        expect(captured.url.path, endsWith('/chat/completions'));
        final requestBody = jsonDecode(captured.body) as Map<String, dynamic>;
        expect(requestBody['stream'], false);
        expect(requestBody['reasoning_effort'], 'high');

        // Content is assembled from the delta; usage rides the trailing chunk.
        expect(contentOf(chunks), 'Hello world');
        final usage = chunks.firstWhere((c) => c.usage != null).usage!;
        expect(usage.promptTokens, 1000);
        expect(usage.completionTokens, 500);
        expect(usage.promptTokensDetails?.cachedTokens, 100);
        expect(usage.completionTokensDetails?.reasoningTokens, 250);

        // Impact surfaced via the side-channel.
        expect(collector.impact, isNotNull);
        expect(collector.impact!.energyKwh, 0.0003);
        expect(collector.impact!.costCredits, 0.002);
        expect(collector.impact!.dataCenter, 'FI');
        expect(collector.impact!.renewablePercent, 100);
      },
    );

    test('parses tool calls into the synthetic chunk', () async {
      final repo = repositoryWith((request) async {
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': null,
                  'tool_calls': [
                    {
                      'id': 'call_1',
                      'type': 'function',
                      'function': {
                        'name': 'do_thing',
                        'arguments': '{"x":1}',
                      },
                    },
                  ],
                },
                'finish_reason': 'tool_calls',
              },
            ],
            'usage': {'prompt_tokens': 10, 'completion_tokens': 5},
          }),
          200,
        );
      });

      final collector = InferenceImpactCollector();
      final chunks = await collectChat(repo, collector, model: 'm');

      final toolCalls = toolCallsOf(chunks);
      expect(toolCalls, hasLength(1));
      expect(toolCalls.first.id, 'call_1');
      expect(toolCalls.first.function?.name, 'do_thing');
      expect(toolCalls.first.function?.arguments, '{"x":1}');
      // No impact block in the response → collector stays empty.
      expect(collector.impact, isNull);
    });

    test('folds nameless tool-call fragments into the call they continue, '
        'as Melious-hosted DeepSeek returns them', () async {
      const fragments = [
        '{"one_liner": "Penguins',
        ' waddle",',
        ' "tldr": "Ice',
        ' floes",',
        ' "summary": "Colony"',
        ', "corrections": []}',
      ];
      final repo = repositoryWith((request) async {
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': null,
                  'tool_calls': [
                    {
                      'id': 'call_summary',
                      'type': 'function',
                      'function': {
                        'name': 'publish_recording_summary',
                        'arguments': '',
                      },
                    },
                    for (final fragment in fragments)
                      {
                        'id': null,
                        'type': 'function',
                        'function': {'name': null, 'arguments': fragment},
                      },
                  ],
                },
                'finish_reason': 'tool_calls',
              },
            ],
          }),
          200,
        );
      });

      final chunks = await collectChat(
        repo,
        InferenceImpactCollector(),
        model: meliousDeepseekV4FlashModelId,
      );

      final toolCall = toolCallsOf(chunks).single;
      expect(toolCall.id, 'call_summary');
      expect(toolCall.function?.name, 'publish_recording_summary');
      expect(toolCall.function?.arguments, fragments.join());
      expect(jsonDecode(toolCall.function!.arguments!), {
        'one_liner': 'Penguins waddle',
        'tldr': 'Ice floes',
        'summary': 'Colony',
        'corrections': <Object?>[],
      });
    });

    test('appends an indexed fragment to the call with that provider index, '
        'and drops entries that are not objects', () async {
      final repo = repositoryWith((request) async {
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'tool_calls': [
                    {
                      'index': 0,
                      'id': 'call_a',
                      'function': {'name': 'count_eggs', 'arguments': '{"n"'},
                    },
                    {
                      'index': 1,
                      'id': 'call_b',
                      'function': {'name': 'count_fish', 'arguments': '{"n"'},
                    },
                    'not a call',
                    {
                      'index': 0,
                      'function': {'name': '', 'arguments': ': 2}'},
                    },
                    {
                      'index': 1,
                      'function': {'arguments': ': 9}'},
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final chunks = await collectChat(repo, InferenceImpactCollector());

      final toolCalls = toolCallsOf(chunks);
      expect(
        [
          for (final call in toolCalls)
            (
              call.index,
              call.id,
              call.function?.name,
              call.function?.arguments,
            ),
        ],
        [
          (0, 'call_a', 'count_eggs', '{"n": 2}'),
          (1, 'call_b', 'count_fish', '{"n": 9}'),
        ],
      );
    });

    test('preserves a length finish reason in the synthetic chunk', () async {
      final repo = repositoryWith((request) async {
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 'partial'},
                'finish_reason': 'length',
              },
            ],
            'usage': {'prompt_tokens': 10, 'completion_tokens': 5},
          }),
          200,
        );
      });

      final chunks = await collectChat(repo, InferenceImpactCollector());

      expect(
        chunks.first.choices!.single.finishReason,
        FinishReason.length,
      );
    });

    test(
      'generateText with a collector routes through the non-streaming path',
      () async {
        late http.Request captured;
        final repo = repositoryWith((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'non-streaming reply'},
                },
              ],
            }),
            200,
          );
        });

        final chunks = await repo
            .generateText(
              prompt: 'Say hello',
              model: 'glm-5.2',
              baseUrl: baseUrl,
              apiKey: apiKey,
              systemMessage: 'Be concise.',
              impactCollector: InferenceImpactCollector(),
            )
            .toList();

        expect(captured.url.path, endsWith('/chat/completions'));
        final body = jsonDecode(captured.body) as Map<String, dynamic>;
        expect(body['stream'], false);
        final messages = body['messages'] as List<dynamic>;
        expect(messages, hasLength(2));
        expect((messages.first as Map)['role'], 'system');
        expect((messages.last as Map)['role'], 'user');

        expect(contentOf(chunks), 'non-streaming reply');
        expect(chunks.single.id, startsWith('melious-chat-'));
        expect(
          chunks.single.usage,
          isNull,
          reason: 'no usage in the response → no trailing usage chunk',
        );
      },
    );

    test(
      'generateWithImages with a collector routes through the '
      'non-streaming path',
      () async {
        late http.Request captured;
        final repo = repositoryWith((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'vision reply'},
                },
              ],
            }),
            200,
          );
        });

        final chunks = await repo
            .generateWithImages(
              prompt: 'Describe this image',
              model: 'gemma-4-26b-a4b',
              baseUrl: baseUrl,
              apiKey: apiKey,
              images: const ['abc123'],
              tools: [entrySummaryTool],
              toolChoice: entrySummaryToolChoiceFor('glm-5.3-flash'),
              impactCollector: InferenceImpactCollector(),
            )
            .toList();

        final body = jsonDecode(captured.body) as Map<String, dynamic>;
        expect(body['stream'], false);
        expect(body['tool_choice'], {
          'type': 'function',
          'function': {'name': entrySummaryToolName},
        });
        expect(captured.body, contains('data:image/jpeg;base64,abc123'));
        expect(contentOf(chunks), 'vision reply');
      },
    );

    test(
      'generateWithImages labels a PNG screenshot image/png — Kimi K3 '
      'rejects a PNG sent as image/jpeg as a malformed request',
      () async {
        late http.Request captured;
        final repo = repositoryWith((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'vision reply'},
                },
              ],
            }),
            200,
          );
        });
        final png = base64Encode(
          const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13],
        );

        await repo
            .generateWithImages(
              prompt: 'Describe this screenshot',
              model: meliousKimiK3ModelId,
              baseUrl: baseUrl,
              apiKey: apiKey,
              images: [png],
              tools: [entrySummaryTool],
              toolChoice: entrySummaryToolChoiceFor(meliousKimiK3ModelId),
              impactCollector: InferenceImpactCollector(),
            )
            .toList();

        final body = jsonDecode(captured.body) as Map<String, dynamic>;
        final parts =
            ((body['messages'] as List).single as Map)['content'] as List;
        final imagePart = parts.cast<Map<String, dynamic>>().singleWhere(
          (part) => part['type'] == 'image_url',
        );
        expect(
          (imagePart['image_url'] as Map)['url'],
          'data:image/png;base64,$png',
        );
      },
    );

    test(
      'wraps an HTTP timeout in a InferenceHttpException without '
      'real waiting',
      () async {
        var calls = 0;
        final repo = repositoryWith((_) async {
          calls++;
          throw TimeoutException('simulated hang');
        });

        await expectLater(
          collectChat(repo, InferenceImpactCollector()),
          throwsA(
            isA<InferenceHttpException>()
                .having(
                  (e) => e.message,
                  'message',
                  'Melious chat completion request timed out',
                )
                .having(
                  (e) => e.originalError,
                  'originalError',
                  isA<TimeoutException>(),
                )
                .having((e) => e.statusCode, 'statusCode', isNull),
          ),
        );
        expect(calls, 1);
      },
    );

    test(
      'surfaces provider error messages with the HTTP status code',
      () async {
        final repo = repositoryWith((_) async {
          return http.Response(
            jsonEncode({
              'error': {'message': 'model overloaded'},
            }),
            503,
          );
        });

        await expectLater(
          collectChat(repo, InferenceImpactCollector()),
          throwsA(
            isA<InferenceHttpException>()
                .having((e) => e.message, 'message', 'model overloaded')
                .having((e) => e.statusCode, 'statusCode', 503),
          ),
        );
      },
    );

    test(
      'wraps malformed, non-object, and transport-failure responses',
      () async {
        final malformed = repositoryWith((_) async => http.Response('{', 200));
        await expectLater(
          collectChat(malformed, InferenceImpactCollector()),
          throwsA(
            isA<InferenceHttpException>().having(
              (e) => e.message,
              'message',
              'Melious chat completion response was not valid JSON',
            ),
          ),
        );

        final nonObject = repositoryWith(
          (_) async => http.Response(jsonEncode([1, 2, 3]), 200),
        );
        await expectLater(
          collectChat(nonObject, InferenceImpactCollector()),
          throwsA(
            isA<InferenceHttpException>().having(
              (e) => e.message,
              'message',
              'Melious chat completion response must be a JSON object',
            ),
          ),
        );

        final failing = repositoryWith(
          (_) async => throw Exception('connection reset'),
        );
        await expectLater(
          collectChat(failing, InferenceImpactCollector()),
          throwsA(
            isA<InferenceHttpException>().having(
              (e) => e.message,
              'message',
              contains('Failed to complete Melious chat'),
            ),
          ),
        );
      },
    );

    test('coerces malformed tool calls and string token counts', () async {
      final repo = repositoryWith((_) async {
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'tool_calls': [
                    'not-a-map',
                    {'type': 'function'},
                    {
                      'id': 7,
                      'function': {'name': 99, 'arguments': 42},
                    },
                  ],
                },
              },
            ],
            'usage': {
              'prompt_tokens': '12',
              'completion_tokens': 8.9,
              'cached_tokens': 'not-a-number',
            },
          }),
          200,
        );
      });

      final chunks = await collectChat(repo, InferenceImpactCollector());

      final toolCalls = toolCallsOf(chunks);
      final toolCall = toolCalls.single;
      expect(
        toolCall.index,
        1,
        reason: 'skipped entries keep their slot in the index sequence',
      );
      expect(toolCall.id, 'tool_1');
      expect(toolCall.function?.name, isNull);
      expect(
        toolCall.function?.arguments,
        '',
        reason:
            'the nameless last entry continues the first, and its '
            'non-string arguments add nothing',
      );

      final usage = chunks.firstWhere((c) => c.usage != null).usage!;
      expect(usage.promptTokens, 12, reason: 'string counts are coerced');
      expect(
        usage.completionTokens,
        8,
        reason: 'fractional counts are truncated',
      );
      expect(
        usage.totalTokens,
        20,
        reason: 'missing total falls back to prompt + completion',
      );
      expect(
        usage.promptTokensDetails,
        isNull,
        reason: 'unparseable cached_tokens yields no details block',
      );
    });

    test(
      'yields an empty synthetic chunk for responses without usable choices',
      () async {
        final payloads = <Map<String, Object?>>[
          <String, Object?>{},
          {'choices': <Object?>[]},
          {
            'choices': ['not-a-map'],
          },
          {
            'choices': [
              {'message': 'not-a-map'},
            ],
          },
          {
            'choices': [
              {
                'message': {'content': 42},
              },
            ],
          },
        ];

        for (final payload in payloads) {
          final repo = repositoryWith(
            (_) async => http.Response(jsonEncode(payload), 200),
          );
          final chunks = await collectChat(repo, InferenceImpactCollector());

          expect(
            chunks,
            hasLength(1),
            reason: 'no usage → no trailing chunk for $payload',
          );
          final delta = chunks.single.choices!.single.delta;
          expect(delta.content, isNull, reason: 'payload: $payload');
          expect(delta.toolCalls, isNull, reason: 'payload: $payload');
        }
      },
    );
  });

  group('thinkingSwitchEffort', () {
    // Melious lets DeepSeek V4.1 Flash reason on every turn unless told
    // `none`, which made a task-agent wake several times slower than on
    // Mistral, where the same model does not reason unless asked.
    test('turns DeepSeek V4.1 Flash thinking off with none', () {
      for (final mode in [GeminiThinkingMode.minimal, GeminiThinkingMode.low]) {
        expect(
          MeliousInferenceRepository.thinkingSwitchEffort(
            'deepseek-v4.1-flash-1017',
            mode,
          ),
          ReasoningEffort.none,
          reason: '$mode',
        );
      }
    });

    test("leaves thinking on to Melious' default", () {
      for (final mode in [
        GeminiThinkingMode.medium,
        GeminiThinkingMode.high,
        null,
      ]) {
        expect(
          MeliousInferenceRepository.thinkingSwitchEffort(
            'deepseek-v4.1-flash-1214',
            mode,
          ),
          isNull,
          reason: '$mode',
        );
      }
    });

    test('leaves every other model alone', () {
      expect(
        MeliousInferenceRepository.thinkingSwitchEffort(
          'glm-5.2',
          GeminiThinkingMode.low,
        ),
        isNull,
      );
    });
  });

  group('reasoning_effort quirk for Qwen 3.8 models', () {
    // Melious rejects a chat request for these two models with
    // `400 invalid_request_error` unless `reasoning_effort` is present, and
    // rejects `high` outright. See the table on
    // MeliousInferenceRepository.modelsRequiringReasoningEffort.
    const quirkedModel = 'qwen3.8-27b';
    const unaffectedModel = 'glm-5.2';
    const baseUrl = 'https://api.melious.ai/v1';
    const apiKey = 'sk-mel-test';

    test('supplies a default effort for a model that demands one', () {
      expect(
        MeliousInferenceRepository.resolveReasoningEffort(quirkedModel, null),
        ReasoningEffort.low,
      );
    });

    test('clamps high, which these models reject, down to medium', () {
      for (final model
          in MeliousInferenceRepository.modelsRequiringReasoningEffort) {
        expect(
          MeliousInferenceRepository.resolveReasoningEffort(
            model,
            ReasoningEffort.high,
          ),
          ReasoningEffort.medium,
          reason: '$model rejects high; medium is the nearest it accepts',
        );
      }
    });

    test('never resolves to a value the live API rejects', () {
      // The property that actually matters: whatever a caller asks for, what
      // goes on the wire must be something the model answers 200 for.
      // Measured accepted set for both models, over every value
      // ReasoningEffort can express.
      const accepted = {
        ReasoningEffort.minimal,
        ReasoningEffort.low,
        ReasoningEffort.medium,
      };
      for (final model
          in MeliousInferenceRepository.modelsRequiringReasoningEffort) {
        for (final requested in <ReasoningEffort?>[
          null,
          ...ReasoningEffort.values,
        ]) {
          expect(
            accepted,
            contains(
              MeliousInferenceRepository.resolveReasoningEffort(
                model,
                requested,
              ),
            ),
            reason:
                'resolving $requested for $model produced a value the '
                'API answers 400 for',
          );
        }
      }
    });

    test('passes an already-supported effort through untouched', () {
      for (final effort in [
        ReasoningEffort.minimal,
        ReasoningEffort.low,
        ReasoningEffort.medium,
      ]) {
        expect(
          MeliousInferenceRepository.resolveReasoningEffort(
            quirkedModel,
            effort,
          ),
          effort,
          reason: '$effort is accepted by $quirkedModel and must not change',
        );
      }
    });

    test('leaves models without the quirk completely alone', () {
      // The blast radius matters: forcing an effort on a model that does not
      // need one would silently change its thinking budget and its cost.
      expect(
        MeliousInferenceRepository.resolveReasoningEffort(
          unaffectedModel,
          null,
        ),
        isNull,
      );
      expect(
        MeliousInferenceRepository.resolveReasoningEffort(
          unaffectedModel,
          ReasoningEffort.high,
        ),
        ReasoningEffort.high,
      );
    });

    test('is idempotent, so applying it twice on one path is safe', () {
      const once = MeliousInferenceRepository.resolveReasoningEffort;
      for (final model in [quirkedModel, unaffectedModel]) {
        for (final effort in [null, ...ReasoningEffort.values]) {
          expect(
            once(model, once(model, effort)),
            once(model, effort),
            reason: 'resolving $effort twice for $model must not drift',
          );
        }
      }
    });

    test('tolerates surrounding whitespace in the model id', () {
      expect(
        MeliousInferenceRepository.resolveReasoningEffort(
          '  $quirkedModel  ',
          null,
        ),
        ReasoningEffort.low,
      );
    });

    test('generateText sends reasoning_effort for a quirked model', () async {
      final probe = _ChatStreamProbe(content: 'ok');
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        chatCompletionStreamFactory: probe.call,
      );
      addTearDown(repository.close);

      await repository
          .generateText(
            prompt: 'Say hello',
            model: quirkedModel,
            baseUrl: baseUrl,
            apiKey: apiKey,
          )
          .toList();

      // Assert on the serialised body, because that is what the provider
      // parses — a non-null Dart field that failed to encode would still 400.
      final json = probe.requests.single.toJson();
      expect(
        json['reasoning_effort'],
        'low',
        reason:
            'omitting this field is exactly what makes Melious answer '
            '400 "the request was rejected as malformed"',
      );
    });

    test(
      'generateText omits reasoning_effort for an unaffected model',
      () async {
        final probe = _ChatStreamProbe(content: 'ok');
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          chatCompletionStreamFactory: probe.call,
        );
        addTearDown(repository.close);

        await repository
            .generateText(
              prompt: 'Say hello',
              model: unaffectedModel,
              baseUrl: baseUrl,
              apiKey: apiKey,
            )
            .toList();

        expect(
          probe.requests.single.toJson().containsKey('reasoning_effort'),
          isFalse,
        );
      },
    );

    test(
      'generateWithImages sends reasoning_effort for a quirked model',
      () async {
        // This path has no reasoningEffort parameter at all, so before the fix
        // it could never have satisfied the requirement.
        final probe = _ChatStreamProbe(content: 'ok');
        final repository = MeliousInferenceRepository(
          domainLogger: MockDomainLogger(),
          chatCompletionStreamFactory: probe.call,
        );
        addTearDown(repository.close);

        await repository
            .generateWithImages(
              prompt: 'What is in this image?',
              model: quirkedModel,
              baseUrl: baseUrl,
              apiKey: apiKey,
              images: const ['aGVsbG8='],
            )
            .toList();

        expect(probe.requests.single.toJson()['reasoning_effort'], 'low');
      },
    );

    test('generateTextWithMessages clamps a caller-supplied high', () async {
      final probe = _ChatStreamProbe(content: 'ok');
      final repository = MeliousInferenceRepository(
        domainLogger: MockDomainLogger(),
        chatCompletionStreamFactory: probe.call,
      );
      addTearDown(repository.close);

      await repository
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Hi')),
            ],
            model: quirkedModel,
            baseUrl: baseUrl,
            apiKey: apiKey,
            reasoningEffort: ReasoningEffort.high,
          )
          .toList();

      expect(probe.requests.single.toJson()['reasoning_effort'], 'medium');
    });
  });
}
