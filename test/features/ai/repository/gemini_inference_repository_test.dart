// ignore_for_file: cascade_invocations

import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/repository/gemini_inference_repository.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart' show MockDomainLogger;
import 'gemini_test_clients.dart';

void main() {
  group('GeminiInferenceRepository streaming', () {
    test('surfaces thinking block then text', () async {
      final line = jsonEncode({
        'candidates': [
          {
            'content': {
              'role': 'model',
              'parts': [
                // Gemini thinking parts include a boolean flag and text
                {'text': 'Consider tasks... ', 'thought': true},
                {'text': 'Check dates.', 'thought': true},
                {'text': 'Here are your tasks.'},
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [line]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final stream = repo.generateText(
        prompt: 'Summarize tasks',
        model: 'gemini-2.5-pro',
        temperature: 0.7,
        thinkingConfig: const GeminiThinkingConfig(
          thinkingBudget: 1024,
          includeThoughts: true,
        ),
        provider: provider,
      );

      final events = await stream.toList();
      expect(events.length, 2);
      // First is thinking block
      final firstContent = events[0].choices!.first.delta.content!;
      expect(firstContent.startsWith('<think>'), isTrue);
      expect(firstContent.contains('Consider tasks...'), isTrue);
      expect(firstContent.contains('Check dates.'), isTrue);
      // Second is regular text
      final secondContent = events[1].choices!.first.delta.content!;
      expect(secondContent, 'Here are your tasks.');
    });

    test(
      'skips malformed JSON object and continues with next valid one',
      () async {
        // Malformed object with unquoted keys should be dropped; subsequent valid
        // object should still be parsed and emitted.
        const malformed = '{a:b}';
        final valid = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'OK'},
                ],
              },
            },
          ],
        });

        final client = FakeStreamClient(200, [malformed, valid]);
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );

        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        final events = await repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
              provider: provider,
            )
            .toList();
        expect(events.length, 1);
        expect(events.first.choices!.first.delta.content, 'OK');
      },
    );

    test('fallback emits thinking, then text, then aggregated tools', () async {
      // Streaming yields empty parts to trigger fallback
      final streamLine = jsonEncode({
        'candidates': [
          {
            'content': {'role': 'model', 'parts': <Object?>[]},
          },
        ],
      });

      // Fallback contains thinking + visible text + two tool calls
      final fallback = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Reason A', 'thought': true},
                {'text': 'Visible'},
                {
                  'functionCall': {
                    'name': 'a',
                    'args': {'x': 1},
                  },
                },
                {
                  'functionCall': {
                    'name': 'b',
                    'args': {'y': 2},
                  },
                },
              ],
            },
          },
        ],
      });

      final client = RoutingFakeClient(
        streamLines: [streamLine],
        fallbackBody: fallback,
      );
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'sentinel-secret-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(
              thinkingBudget: 64,
              includeThoughts: true,
            ),
            provider: provider,
          )
          .toList();

      // Expect three events: thinking, text, then aggregated tools
      expect(events.length, 3);
      final thinkDelta = events[0].choices!.first.delta;
      expect(thinkDelta.content, isNotNull);
      // includes <thinking> wrapper
      expect(thinkDelta.content!.contains('Reason A'), isTrue);

      final textDelta = events[1].choices!.first.delta;
      expect(textDelta.content, 'Visible');

      final toolsDelta = events[2].choices!.first.delta;
      expect(toolsDelta.toolCalls, isNotNull);
      expect(toolsDelta.toolCalls!.length, 2);
      expect(toolsDelta.toolCalls![0].id, 'tool_turn0_0');
      expect(toolsDelta.toolCalls![1].id, 'tool_turn0_1');
      expect(client.requests, hasLength(2));
      for (final request in client.requests) {
        expect(request.url.queryParameters, isEmpty);
        expect(request.url.toString(), isNot(contains(provider.apiKey)));
        expect(request.headers['x-goog-api-key'], provider.apiKey);
      }
    });

    test('maps functionCall to tool call chunk', () async {
      final line = jsonEncode({
        'candidates': [
          {
            'content': {
              'role': 'model',
              'parts': [
                {
                  'functionCall': {
                    'name': 'get_task_summaries',
                    'args': {
                      'start_date': '2024-01-01',
                      'end_date': '2024-01-02',
                    },
                  },
                },
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [line]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final stream = repo.generateText(
        prompt: 'Summarize tasks',
        model: 'gemini-2.5-flash',
        temperature: 0.7,
        thinkingConfig: const GeminiThinkingConfig(
          thinkingBudget: 1024,
        ),
        provider: provider,
      );

      final events = await stream.toList();
      expect(events.length, 1);
      final delta = events.first.choices!.first.delta;
      expect(delta.toolCalls, isNotNull);
      expect(delta.toolCalls!.length, 1);
      final call = delta.toolCalls!.first;
      expect(call.function!.name, 'get_task_summaries');
      expect(call.function!.arguments, contains('start_date'));
    });

    test(
      'emits unique tool IDs and indices for multiple function calls',
      () async {
        final line = jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {
                    'functionCall': {
                      'name': 'a',
                      'args': {'x': 1},
                    },
                  },
                  {
                    'functionCall': {
                      'name': 'b',
                      'args': {'y': 2},
                    },
                  },
                ],
              },
            },
          ],
        });

        final client = FakeStreamClient(200, [line]);
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );

        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'test',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        final events = await repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.5-flash',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 64),
              provider: provider,
            )
            .toList();

        // We expect two tool-call events
        expect(events.length, 2);
        final call0 = events[0].choices!.first.delta.toolCalls!.first;
        final call1 = events[1].choices!.first.delta.toolCalls!.first;
        expect(call0.id, 'tool_turn0_0');
        expect(call0.index, 0);
        expect(call1.id, 'tool_turn0_1');
        expect(call1.index, 1);
      },
    );

    test(
      'fallback aggregates multiple tool calls into single response',
      () async {
        // Streaming yields nothing useful -> triggers fallback
        final streamLine = jsonEncode({
          'candidates': [
            {
              'content': {'role': 'model', 'parts': <Object?>[]},
            },
          ],
        });

        final fallback = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'hello'},
                  {
                    'functionCall': {
                      'name': 'a',
                      'args': {'x': 1},
                    },
                  },
                  {
                    'functionCall': {
                      'name': 'b',
                      'args': {'y': 2},
                    },
                  },
                ],
              },
            },
          ],
        });

        final client = RoutingFakeClient(
          streamLines: [streamLine],
          fallbackBody: fallback,
        );
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );

        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'key',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        final events = await repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.0-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 64),
              provider: provider,
            )
            .toList();

        // Expect two events: one for content text, one for aggregated tools
        expect(events.length, 2);
        final textDelta = events[0].choices!.first.delta;
        expect(textDelta.content, 'hello');
        final toolsDelta = events[1].choices!.first.delta;
        expect(toolsDelta.toolCalls, isNotNull);
        expect(toolsDelta.toolCalls!.length, 2);
        expect(toolsDelta.toolCalls![0].id, 'tool_turn0_0');
        expect(toolsDelta.toolCalls![1].id, 'tool_turn0_1');
      },
    );

    test('throws for non-2xx streaming status codes', () async {
      final client = FakeStreamClient(500, ['{"error":"x"}']);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );
      expect(
        () => repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.0-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 64),
              provider: provider,
            )
            .toList(),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'emits thinking for flash models when includeThoughts is true',
      () async {
        final line = jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'internal chain', 'thought': true},
                  {'text': 'Visible answer.'},
                ],
              },
            },
          ],
        });

        final client = FakeStreamClient(200, [line]);
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );

        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        final events = await repo
            .generateText(
              prompt: 'p',
              // Gemini 2.5+ Flash supports thinking
              model: 'gemini-2.5-flash',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(
                thinkingBudget: 64,
                includeThoughts: true,
              ),
              provider: provider,
            )
            .toList();

        // Expect thinking block + visible answer
        expect(events.length, 2);
        expect(
          events[0].choices!.first.delta.content,
          '<think>\ninternal chain\n</think>\n',
        );
        expect(events[1].choices!.first.delta.content, 'Visible answer.');
      },
    );

    test('flushes trailing thinking block at end of stream', () async {
      final line = jsonEncode({
        'candidates': [
          {
            'content': {
              'role': 'model',
              'parts': [
                {'text': 'reason...', 'thought': true},
                {'text': 'more...', 'thought': true},
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [line]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(
              thinkingBudget: 64,
              includeThoughts: true,
            ),
            provider: provider,
          )
          .toList();

      expect(events.length, 1);
      final content = events.first.choices!.first.delta.content!;
      expect(content.startsWith('<think>'), isTrue);
      expect(content, contains('reason...'));
      expect(content, contains('more...'));
    });

    test('handles SSE data: lines and array framing in stream', () async {
      final sse =
          'data: ${jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'A'},
                  ],
                },
              },
            ],
          })}';

      // Prepend an opening bracket to test array framing removal
      final client = FakeStreamClient(200, ['[', sse]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();

      expect(events.length, 1);
      expect(events.first.choices!.first.delta.content, 'A');
    });

    test('parses JSON object across multiple chunks', () async {
      // Break the JSON across chunks outside of strings to simulate partial frames
      const part1 = '{"candidates":[{"content":{"parts":[';
      const part2 = '{"text":"Hello"}]}}]}';
      final client = FakeStreamClient(200, const [part1, part2]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();
      expect(events.length, 1);
      expect(events.first.choices!.first.delta.content, 'Hello');
    });

    test('fallback non-streaming failure yields no events', () async {
      final emptyParts = jsonEncode({
        'candidates': [
          {
            'content': {'parts': <Object?>[]},
          },
        ],
      });
      final client = RoutingErrorClient(streamLines: [emptyParts]);
      final logger = MockDomainLogger();
      final repo = GeminiInferenceRepository(
        domainLogger: logger,
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );
      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.1,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();
      expect(events, isEmpty);
      // The failure is logged by status and body size; the body stays out.
      verify(
        () => logger.error(
          LogDomain.ai,
          'Gemini non-stream fallback failed: HTTP 500',
          subDomain: 'GeminiInferenceRepository',
          message: any<String?>(
            named: 'message',
            that: allOf(contains('16 chars'), isNot(contains('boom'))),
          ),
        ),
      ).called(1);
    });

    test(
      'does not perform fallback when streaming emitted any content',
      () async {
        final streamLine = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'from stream'},
                ],
              },
            },
          ],
        });
        final fallback = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'from fallback'},
                ],
              },
            },
          ],
        });
        final client = RoutingCountingClient(
          streamLines: [streamLine],
          fallbackBody: fallback,
        );
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );
        final events = await repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.5-pro',
              temperature: 0.2,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
              provider: provider,
            )
            .toList();
        expect(events.length, 1);
        expect(events.first.choices!.first.delta.content, 'from stream');
        expect(client.streamCalls, 1);
        expect(client.fallbackCalls, 0);
      },
    );

    test('the finish is that of the completion that supplied the text: a '
        'stream that only hit its limit does not mark a whole fallback as '
        'cut, and a cut fallback says so', () {
      // The fallback call arms a timeout, so the clients and the repository
      // are built inside the fake zone and drained there.
      fakeAsync((async) {
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );
        // The stream spends its limit and emits nothing, so the fallback
        // runs.
        final spentStream = jsonEncode({
          'candidates': [
            {
              'content': {'parts': <Object?>[]},
              'finishReason': 'MAX_TOKENS',
            },
          ],
        });
        List<FinishReason?> finishes(String fallbackFinish) {
          final client = RoutingFakeClient(
            streamLines: [spentStream],
            fallbackBody: jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'text': 'Fallback response'},
                    ],
                  },
                  'finishReason': fallbackFinish,
                },
              ],
            }),
          );
          List<ChatStreamEvent>? events;
          GeminiInferenceRepository(
                domainLogger: MockDomainLogger(),
                httpClient: client,
              )
              .generateText(
                prompt: 'p',
                model: 'gemini-2.5-flash',
                temperature: 0.5,
                thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
                provider: provider,
              )
              .toList()
              .then((e) => events = e);
          async.flushMicrotasks();

          expect(events, isNotNull);
          // The text is the fallback's: the stream emitted none.
          expect(
            events!.map((e) => e.textDelta).nonNulls,
            ['Fallback response'],
          );
          return [
            for (final event in events!) ?event.firstChoice?.finishReason,
          ];
        }

        expect(finishes('STOP'), isEmpty);
        expect(finishes('MAX_TOKENS'), [FinishReason.length]);
      });
    });

    void checkFallbackUsage({
      int? streamPrompt,
      int? streamCached,
      int? fallbackCached,
      int? expectedCached,
      bool cancel = false,
    }) {
      fakeAsync((async) {
        // Streaming yields empty parts to trigger fallback
        final streamLine = jsonEncode({
          if (streamPrompt != null)
            'usageMetadata': {
              'promptTokenCount': streamPrompt,
              'candidatesTokenCount': 3,
              'cachedContentTokenCount': ?streamCached,
            },
          'candidates': [
            {
              'content': {'parts': <Object?>[]},
            },
          ],
        });

        // Fallback response includes usageMetadata
        final fallback = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Fallback response'},
                ],
              },
            },
          ],
          'usageMetadata': {
            'promptTokenCount': 50,
            'cachedContentTokenCount': ?fallbackCached,
            'candidatesTokenCount': 20,
            'thoughtsTokenCount': 10,
          },
        });

        final pending = Completer<http.Response>();
        final requests = <String>[];
        final client = MockClient((request) async {
          requests.add(request.url.path.split(':').last);
          if (request.url.path.endsWith(':streamGenerateContent')) {
            return http.Response('$streamLine\n', 200);
          }
          return pending.future;
        });
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        final events = <ChatStreamEvent>[];
        final subscription = repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.5-flash',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .listen(events.add);
        async.flushMicrotasks();
        expect(requests, ['streamGenerateContent', 'generateContent']);
        if (streamPrompt != null) {
          final snapshot = events.single;
          expect(snapshot.choices, isEmpty);
          expect(snapshot.usage?.promptTokens, streamPrompt);
          expect(
            snapshot.usage?.promptTokensDetails?.cachedTokens,
            streamCached,
          );
        } else {
          expect(events, isEmpty);
        }
        var cancelled = false;
        if (cancel) {
          unawaited(subscription.cancel().then((_) => cancelled = true));
          async.flushMicrotasks();
        }
        pending.complete(http.Response(fallback, 200));
        async.flushMicrotasks();
        expect(async.nonPeriodicTimerCount, 0);
        if (cancel) {
          expect(cancelled, isTrue);
          expect(events.single.usage?.promptTokens, streamPrompt);
          return;
        }
        expect(events, hasLength(streamPrompt == null ? 2 : 3));
        expect(events.map((e) => e.textDelta).nonNulls, ['Fallback response']);
        final usage = events.last.usage!;
        expect(usage.promptTokens, 50 + (streamPrompt ?? 0));
        expect(usage.completionTokens, streamPrompt == null ? 20 : 23);
        expect(usage.promptTokensDetails?.cachedTokens, expectedCached);
        expect(usage.completionTokensDetails?.reasoningTokens, 10);
      });
    }

    test(
      'cancellation during fallback keeps the billed stream measurement',
      () {
        checkFallbackUsage(streamPrompt: 40, streamCached: 6, cancel: true);
      },
    );

    test('fallback emits usage from non-streaming response', () {
      checkFallbackUsage(fallbackCached: 8, expectedCached: 8);
    });

    test(
      'an empty but billed stream and its fallback contribute once',
      () {
        checkFallbackUsage(
          streamPrompt: 40,
          streamCached: 6,
          fallbackCached: 8,
          expectedCached: 14,
        );
      },
    );

    test('partial cache measurements stay unknown across fallback', () {
      checkFallbackUsage(streamPrompt: 40, streamCached: 6);
      checkFallbackUsage(streamPrompt: 40, fallbackCached: 8);
    });

    test('a candidate stopped at the output-token limit ends the stream '
        'with a length finish; one that ran to its end does not', () {
      fakeAsync((async) {
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );
        List<FinishReason?> finishes(String finishReason) {
          final repo = GeminiInferenceRepository(
            domainLogger: MockDomainLogger(),
            httpClient: FakeStreamClient(200, [
              jsonEncode({
                'candidates': [
                  {
                    'content': {
                      'parts': [
                        {'text': 'The colony moved to the nor'},
                      ],
                    },
                    'finishReason': finishReason,
                  },
                ],
              }),
            ]),
          );
          List<ChatStreamEvent>? events;
          repo
              .generateText(
                prompt: 'p',
                model: 'gemini-2.5-pro',
                temperature: 0.5,
                thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
                provider: provider,
              )
              .toList()
              .then((e) => events = e);
          async.flushMicrotasks();

          expect(events, isNotNull);
          expect(
            events!.first.choices!.first.delta.content,
            'The colony moved to the nor',
          );
          return [
            for (final event in events!)
              if (event.firstChoice case final choice?) choice.finishReason,
          ];
        }

        expect(finishes('MAX_TOKENS'), [
          null,
          FinishReason.length,
        ]);
        expect(finishes('STOP'), [null]);
      });
    });

    test('parses usageMetadata and emits in final chunk', () async {
      final responseWithUsage = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Hello world'},
              ],
            },
          },
        ],
        'usageMetadata': {
          'promptTokenCount': 100,
          'candidatesTokenCount': 50,
          'thoughtsTokenCount': 25,
          'cachedContentTokenCount': 10,
        },
      });

      final client = FakeStreamClient(200, [responseWithUsage]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();

      // Should have content event + usage event
      expect(events.length, 2);

      // First event is content
      expect(events[0].choices!.first.delta.content, 'Hello world');

      // Last event contains usage
      final usageEvent = events.last;
      expect(usageEvent.usage, isNotNull);
      expect(usageEvent.usage!.promptTokens, 100);
      expect(usageEvent.usage!.completionTokens, 50);
      expect(usageEvent.usage!.promptTokensDetails?.cachedTokens, 10);
      expect(usageEvent.usage!.totalTokens, 150);
      expect(usageEvent.usage!.completionTokensDetails?.reasoningTokens, 25);
    });

    test('accumulates usageMetadata across multiple chunks', () async {
      // First chunk has partial usage
      final chunk1 = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Hello'},
              ],
            },
          },
        ],
        'usageMetadata': {
          'cachedContentTokenCount': 0,
          'promptTokenCount': 100,
        },
      });

      // Second chunk has more usage data
      final chunk2 = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': ' world'},
              ],
            },
          },
        ],
        'usageMetadata': {
          'promptTokenCount': 100,
          'candidatesTokenCount': 50,
          'thoughtsTokenCount': 25,
        },
      });

      final client = FakeStreamClient(200, [chunk1, chunk2]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();

      // Should have 2 content events + 1 usage event
      expect(events.length, 3);

      // Last event contains accumulated usage
      final usageEvent = events.last;
      expect(usageEvent.usage, isNotNull);
      expect(usageEvent.usage!.promptTokens, 100);
      expect(usageEvent.usage!.promptTokensDetails?.cachedTokens, 0);
      expect(usageEvent.usage!.completionTokens, 50);
      expect(usageEvent.usage!.completionTokensDetails?.reasoningTokens, 25);
    });

    test('emits no usage event when usageMetadata is absent', () async {
      final responseNoUsage = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'No usage data'},
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [responseNoUsage]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();

      // Should only have content event, no usage event
      expect(events.length, 1);
      expect(events.first.choices!.first.delta.content, 'No usage data');
      expect(events.first.usage, isNull);
    });

    test('parses function call with thoughtSignature', () async {
      final responseWithFunctionCall = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'functionCall': {
                    'name': 'test_function',
                    'args': {'arg1': 'value1'},
                    'thoughtSignature': 'sig-abc123-encrypted',
                  },
                },
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [responseWithFunctionCall]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-3-flash-preview',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();

      expect(events.length, 1);
      final toolCalls = events.first.choices!.first.delta.toolCalls;
      expect(toolCalls, isNotNull);
      expect(toolCalls!.length, 1);
      expect(toolCalls.first.function!.name, 'test_function');
      expect(toolCalls.first.function!.arguments, '{"arg1":"value1"}');
      // Note: thoughtSignature is logged but not exposed in OpenAI-compat types
    });

    test('handles multiple function calls in single response', () async {
      final responseWithMultipleFunctionCalls = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'functionCall': {
                    'name': 'function_one',
                    'args': {'a': 1},
                  },
                },
                {
                  'functionCall': {
                    'name': 'function_two',
                    'args': {'b': 2},
                  },
                },
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [
        responseWithMultipleFunctionCalls,
      ]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-3.1-pro-preview',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
          )
          .toList();

      expect(events.length, 2);

      // First function call
      final firstToolCalls = events[0].choices!.first.delta.toolCalls;
      expect(firstToolCalls, isNotNull);
      expect(firstToolCalls!.first.function!.name, 'function_one');

      // Second function call
      final secondToolCalls = events[1].choices!.first.delta.toolCalls;
      expect(secondToolCalls, isNotNull);
      expect(secondToolCalls!.first.function!.name, 'function_two');
    });
  });

  group('Rate limit backoff', () {
    test('retries on 429 and succeeds on subsequent attempt', () {
      fakeAsync((async) {
        var attemptCount = 0;
        final client = _RetryTestClient(
          statusCodes: [429, 200],
          responses: [
            '{"error": "rate limited"}',
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'role': 'model',
                    'parts': [
                      {'text': 'Success after retry'},
                    ],
                  },
                },
              ],
            }),
          ],
          onRequest: () => attemptCount++,
        );

        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        List<ChatStreamEvent>? events;
        repo
            .generateText(
              prompt: 'test',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList()
            .then((e) => events = e);

        // First request: gets 429, schedules 500ms backoff
        async.flushMicrotasks();
        // Elapse past backoff
        async.elapse(const Duration(milliseconds: 500));
        async.flushMicrotasks();

        expect(attemptCount, 2);
        expect(events, isNotNull);
        expect(events!.length, 1);
        expect(
          events!.first.choices!.first.delta.content,
          'Success after retry',
        );
      });
    });

    test('retries on 503 service unavailable', () {
      fakeAsync((async) {
        var attemptCount = 0;
        final client = _RetryTestClient(
          statusCodes: [503, 200],
          responses: [
            '{"error": "service unavailable"}',
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'role': 'model',
                    'parts': [
                      {'text': 'Back online'},
                    ],
                  },
                },
              ],
            }),
          ],
          onRequest: () => attemptCount++,
        );

        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        List<ChatStreamEvent>? events;
        repo
            .generateText(
              prompt: 'test',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList()
            .then((e) => events = e);

        // First request: gets 503, schedules 500ms backoff
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 500));
        async.flushMicrotasks();

        expect(attemptCount, 2);
        expect(events, isNotNull);
        expect(events!.first.choices!.first.delta.content, 'Back online');
      });
    });

    test('gives up after max retries and throws', () {
      fakeAsync((async) {
        var attemptCount = 0;
        final client = _RetryTestClient(
          statusCodes: [429, 429, 429, 429], // Always 429
          responses: List.filled(4, '{"error": "still rate limited"}'),
          onRequest: () => attemptCount++,
        );

        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        Object? caughtError;
        repo
            .generateText(
              prompt: 'test',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList()
            .catchError((Object e) {
              caughtError = e;
              return <ChatStreamEvent>[];
            });

        // Attempt 1: gets 429, schedules 500ms backoff
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 500));
        async.flushMicrotasks();
        // Attempt 2: gets 429, schedules 1s backoff
        async.elapse(const Duration(seconds: 1));
        async.flushMicrotasks();
        // Attempt 3: gets 429, schedules 2s backoff
        async.elapse(const Duration(seconds: 2));
        async.flushMicrotasks();
        // Attempt 4: gets 429, exceeds maxRetries, throws

        expect(caughtError, isNotNull);
        expect(
          caughtError.toString(),
          contains('429'),
        );
        // Default max retries is 3, so 4 attempts total (1 initial + 3 retries)
        expect(attemptCount, 4);
      });
    });
  });

  group('Request headers and body verification', () {
    test('sends correct Content-Type and Accept headers', () async {
      http.BaseRequest? capturedRequest;
      final client = _RequestCapturingClient(
        onRequest: (req) => capturedRequest = req,
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Hello'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateText(
            prompt: 'Hello',
            model: 'gemini-2.5-pro',
            temperature: 0.7,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 8192),
            provider: provider,
          )
          .toList();

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.headers['Content-Type'], 'application/json');
      expect(
        capturedRequest!.headers['Accept'],
        'application/x-ndjson, application/json, text/event-stream',
      );
    });

    test('sends correct request body structure', () async {
      String? capturedBody;
      final client = _RequestCapturingClient(
        onRequest: (req) {
          if (req is http.Request) {
            capturedBody = req.body;
          }
        },
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Response'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateText(
            prompt: 'Test prompt',
            model: 'gemini-2.5-pro',
            temperature: 0.8,
            thinkingConfig: const GeminiThinkingConfig(
              thinkingBudget: 4096,
              includeThoughts: true,
            ),
            provider: provider,
            systemMessage: 'You are helpful.',
            maxCompletionTokens: 1000,
          )
          .toList();

      expect(capturedBody, isNotNull);
      final body = jsonDecode(capturedBody!) as Map<String, dynamic>;

      // Verify contents array
      expect(body['contents'], isA<List<dynamic>>());
      final contents = body['contents'] as List<dynamic>;
      expect(contents.length, 1);
      final firstContent = contents[0] as Map<String, dynamic>;
      final firstPart =
          (firstContent['parts'] as List<dynamic>)[0] as Map<String, dynamic>;
      expect(firstPart['text'], 'Test prompt');

      // Verify generation config
      expect(body['generationConfig'], isA<Map<String, dynamic>>());
      final genConfig = body['generationConfig'] as Map<String, dynamic>;
      expect(genConfig['temperature'], 0.8);
      expect(genConfig['maxOutputTokens'], 1000);

      // Verify thinking config
      expect(genConfig['thinkingConfig'], isA<Map<String, dynamic>>());
      final thinkingConfig =
          genConfig['thinkingConfig'] as Map<String, dynamic>;
      expect(thinkingConfig['thinkingBudget'], 4096);
      expect(thinkingConfig['includeThoughts'], true);

      // Verify system instruction
      expect(body['systemInstruction'], isA<Map<String, dynamic>>());
      final sysInstruction = body['systemInstruction'] as Map<String, dynamic>;
      final sysParts = sysInstruction['parts'] as List<dynamic>;
      final sysFirstPart = sysParts[0] as Map<String, dynamic>;
      expect(sysFirstPart['text'], 'You are helpful.');
    });

    test(
      'authenticates streaming via header without exposing the key',
      () async {
        const sentinelApiKey = 'sentinel-secret-key';
        http.BaseRequest? capturedRequest;
        final client = _RequestCapturingClient(
          onRequest: (req) => capturedRequest = req,
          response: jsonEncode({
            'candidates': [
              {
                'content': {
                  'role': 'model',
                  'parts': [
                    {'text': 'Hi'},
                  ],
                },
              },
            ],
          }),
        );

        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: sentinelApiKey,
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        await repo
            .generateText(
              prompt: 'Hi',
              model: 'gemini-2.5-flash',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList();

        expect(capturedRequest, isNotNull);
        expect(capturedRequest!.url.queryParameters, isEmpty);
        expect(
          capturedRequest!.url.toString(),
          isNot(contains(sentinelApiKey)),
        );
        expect(capturedRequest!.headers['x-goog-api-key'], sentinelApiKey);
      },
    );

    test(
      'network exceptions cannot echo the API key through the URI',
      () async {
        const sentinelApiKey = 'sentinel-secret-key';
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: _UriEchoingFailureClient(),
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: sentinelApiKey,
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        await expectLater(
          repo
              .generateText(
                prompt: 'Hi',
                model: 'gemini-2.5-flash',
                temperature: 0.5,
                thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
                provider: provider,
              )
              .toList(),
          throwsA(
            isA<http.ClientException>().having(
              (error) => error.toString(),
              'message',
              isNot(contains(sentinelApiKey)),
            ),
          ),
        );
      },
    );

    test('constructs correct streaming endpoint URL', () async {
      http.BaseRequest? capturedRequest;
      final client = _RequestCapturingClient(
        onRequest: (req) => capturedRequest = req,
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'OK'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateText(
            prompt: 'Test',
            model: 'gemini-2.5-flash',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
          )
          .toList();

      expect(capturedRequest, isNotNull);
      expect(
        capturedRequest!.url.path,
        '/v1beta/models/gemini-2.5-flash:streamGenerateContent',
      );
    });

    test('includes tools in request body when provided', () async {
      String? capturedBody;
      final client = _RequestCapturingClient(
        onRequest: (req) {
          if (req is http.Request) {
            capturedBody = req.body;
          }
        },
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Using tool'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateText(
            prompt: 'Call a function',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
            tools: [
              const Tool(
                type: 'function',
                function: FunctionDefinition(
                  name: 'get_weather',
                  description: 'Get weather for a location',
                  parameters: {
                    'type': 'object',
                    'properties': {
                      'location': {'type': 'string'},
                    },
                    'required': ['location'],
                  },
                ),
              ),
            ],
          )
          .toList();

      expect(capturedBody, isNotNull);
      final body = jsonDecode(capturedBody!) as Map<String, dynamic>;

      expect(body['tools'], isA<List<dynamic>>());
      final tools = body['tools'] as List<dynamic>;
      expect(tools.length, 1);

      final tool = tools[0] as Map<String, dynamic>;
      expect(tool['functionDeclarations'], isA<List<dynamic>>());
      final funcDecls = tool['functionDeclarations'] as List<dynamic>;
      expect(funcDecls.length, 1);
      final firstFuncDecl = funcDecls[0] as Map<String, dynamic>;
      expect(firstFuncDecl['name'], 'get_weather');
      expect(firstFuncDecl['description'], 'Get weather for a location');
    });
  });

  group('Character cap enforcement', () {
    test('truncates thinking content at character cap', () async {
      // Create a response with very long thinking content
      final longThinking = 'x' * 50000; // 50k chars
      final line = jsonEncode({
        'candidates': [
          {
            'content': {
              'role': 'model',
              'parts': [
                {'text': longThinking, 'thought': true},
                {'text': 'Short answer'},
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [line]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'Test',
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(
              thinkingBudget: 8192,
              includeThoughts: true,
            ),
            provider: provider,
          )
          .toList();

      // Should have thinking block + answer
      expect(events.length, 2);

      // Thinking should be captured (may be truncated at very high limits)
      final thinkingContent = events[0].choices!.first.delta.content!;
      expect(thinkingContent.startsWith('<think>'), isTrue);
      expect(thinkingContent.endsWith('</think>\n'), isTrue);

      // Answer should be present
      expect(events[1].choices!.first.delta.content, 'Short answer');
    });
  });

  group('ThoughtSignatureCollector', () {
    test('collects signatures and provides access', () {
      final collector = ThoughtSignatureCollector();

      expect(collector.hasSignatures, isFalse);
      expect(collector.signatures, isEmpty);

      collector.addSignature('tool_0', 'sig-abc123');
      collector.addSignature('tool_1', 'sig-def456');

      expect(collector.hasSignatures, isTrue);
      expect(collector.signatures.length, 2);
      expect(collector.signatures['tool_0'], 'sig-abc123');
      expect(collector.signatures['tool_1'], 'sig-def456');
      expect(collector.signatures['tool_2'], isNull);
    });

    test('signatures map is unmodifiable', () {
      final collector = ThoughtSignatureCollector();
      collector.addSignature('tool_0', 'sig-abc123');

      expect(
        () => collector.signatures['tool_1'] = 'bad',
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('Signature capture from streaming', () {
    test('captures thought signatures in collector during streaming', () async {
      // According to Gemini docs, thoughtSignature is a sibling of functionCall
      // at the part level, not inside functionCall. For parallel function calls,
      // only the first call receives a signature.
      final responseWithSignature = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'functionCall': {
                    'name': 'add_checklist_item',
                    'args': {'title': 'Buy milk'},
                  },
                  // thoughtSignature is at part level, sibling of functionCall
                  'thoughtSignature': 'encrypted-sig-12345',
                },
                {
                  'functionCall': {
                    'name': 'add_checklist_item',
                    'args': {'title': 'Buy bread'},
                  },
                  // Second parallel call also gets signature in test
                  // (in practice, only first may have it)
                  'thoughtSignature': 'encrypted-sig-67890',
                },
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [responseWithSignature]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final collector = ThoughtSignatureCollector();

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-3-flash',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
            provider: provider,
            signatureCollector: collector,
          )
          .toList();

      // Should have 2 tool call events
      expect(events.length, 2);

      // Collector should have both signatures
      expect(collector.hasSignatures, isTrue);
      expect(collector.signatures.length, 2);
      expect(collector.signatures['tool_turn0_0'], 'encrypted-sig-12345');
      expect(collector.signatures['tool_turn0_1'], 'encrypted-sig-67890');
    });

    test('handles function calls without signatures', () async {
      final responseNoSignature = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'functionCall': {
                    'name': 'add_checklist_item',
                    'args': {'title': 'Buy milk'},
                    // No thoughtSignature field
                  },
                },
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [responseNoSignature]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final collector = ThoughtSignatureCollector();

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-2.5-flash',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
            signatureCollector: collector,
          )
          .toList();

      // No signatures should be captured
      expect(collector.hasSignatures, isFalse);
    });

    test('captures signatures from fallback path', () async {
      // Streaming yields empty parts to trigger fallback
      final streamLine = jsonEncode({
        'candidates': [
          {
            'content': {'parts': <Object?>[]},
          },
        ],
      });

      // Fallback has function calls with signatures at part level
      final fallback = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'functionCall': {
                    'name': 'set_task_language',
                    'args': {'languageCode': 'de'},
                  },
                  // thoughtSignature is at part level, sibling of functionCall
                  'thoughtSignature': 'fallback-sig-abc',
                },
              ],
            },
          },
        ],
      });

      final client = RoutingFakeClient(
        streamLines: [streamLine],
        fallbackBody: fallback,
      );
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final collector = ThoughtSignatureCollector();

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'k',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateText(
            prompt: 'p',
            model: 'gemini-3-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
            signatureCollector: collector,
          )
          .toList();

      // Signature should be captured from fallback
      expect(collector.hasSignatures, isTrue);
      expect(collector.signatures['tool_turn0_0'], 'fallback-sig-abc');
    });
  });

  group('generateTextWithMessages (multi-turn)', () {
    test('sends multi-turn request with conversation history', () async {
      String? capturedBody;
      final client = _RequestCapturingClient(
        onRequest: (req) {
          if (req is http.Request) {
            capturedBody = req.body;
          }
        },
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Multi-turn response'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final messages = [
        const UserMessage(content: UserTextContent('Hello')),
        const AssistantMessage(content: 'Hi there!'),
        const UserMessage(content: UserTextContent('How are you?')),
      ];

      final events = await repo
          .generateTextWithMessages(
            messages: messages,
            model: 'gemini-2.5-pro',
            temperature: 0.7,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
          )
          .toList();

      expect(events.length, 1);
      expect(events.first.choices!.first.delta.content, 'Multi-turn response');

      // Verify body contains messages array (multi-turn format)
      expect(capturedBody, isNotNull);
      final body = jsonDecode(capturedBody!) as Map<String, dynamic>;
      expect(body['contents'], isA<List<dynamic>>());
      final contents = body['contents'] as List<dynamic>;
      expect(contents.length, 3); // 3 messages converted
    });

    test('includes thought signatures in multi-turn request', () async {
      String? capturedBody;
      final client = _RequestCapturingClient(
        onRequest: (req) {
          if (req is http.Request) {
            capturedBody = req.body;
          }
        },
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Continuing conversation'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final messages = [
        const UserMessage(content: UserTextContent('Add items')),
        const AssistantMessage(
          toolCalls: [
            ToolCall(
              id: 'call-123',
              type: 'function',
              function: FunctionCall(
                name: 'add_item',
                arguments: '{"title":"Buy milk"}',
              ),
            ),
          ],
        ),
        const ToolMessage(
          toolCallId: 'call-123',
          content: 'Item added successfully',
        ),
      ];

      await repo
          .generateTextWithMessages(
            messages: messages,
            model: 'gemini-3-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
            thoughtSignatures: {'call-123': 'sig-encrypted-abc'},
          )
          .toList();

      expect(capturedBody, isNotNull);
      final body = jsonDecode(capturedBody!) as Map<String, dynamic>;
      final contents = body['contents'] as List<dynamic>;

      // Find the model message with function call and verify signature
      final modelMessage = contents.firstWhere(
        (dynamic c) => (c as Map<String, dynamic>)['role'] == 'model',
        orElse: () => <String, dynamic>{},
      ) as Map<String, dynamic>;

      expect(modelMessage, isNotEmpty);
      final parts = modelMessage['parts'] as List<dynamic>;
      expect(parts, isNotEmpty);

      // Check that signature is at part level (sibling of functionCall)
      final functionPart = parts.first as Map<String, dynamic>;
      expect(functionPart['functionCall'], isNotNull);
      expect(functionPart['thoughtSignature'], 'sig-encrypted-abc');
    });

    test('captures signatures from multi-turn response', () async {
      final response = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'functionCall': {
                    'name': 'add_item',
                    'args': {'title': 'New item'},
                  },
                  'thoughtSignature': 'new-sig-xyz',
                },
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [response]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final collector = ThoughtSignatureCollector();

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Add item')),
            ],
            model: 'gemini-3-flash',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
            signatureCollector: collector,
          )
          .toList();

      expect(collector.hasSignatures, isTrue);
      expect(collector.signatures['tool_turn0_0'], 'new-sig-xyz');
    });

    test('emits thinking block in multi-turn mode', () async {
      final response = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Let me think about this...', 'thought': true},
                {'text': 'Here is my response'},
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [response]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Think hard')),
            ],
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(
              thinkingBudget: 1024,
              includeThoughts: true,
            ),
            provider: provider,
          )
          .toList();

      expect(events.length, 2);
      expect(events[0].choices!.first.delta.content, contains('<think>'));
      expect(
        events[0].choices!.first.delta.content,
        contains('Let me think about this...'),
      );
      expect(events[1].choices!.first.delta.content, 'Here is my response');
    });

    test('emits usage in multi-turn response', () async {
      final response = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Response with usage'},
              ],
            },
          },
        ],
        'usageMetadata': {
          'promptTokenCount': 200,
          'candidatesTokenCount': 100,
          'thoughtsTokenCount': 50,
        },
      });

      final client = FakeStreamClient(200, [response]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Hello')),
            ],
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
          )
          .toList();

      // Content + usage events
      expect(events.length, 2);
      expect(events.last.usage, isNotNull);
      expect(events.last.usage!.promptTokens, 200);
      expect(events.last.usage!.completionTokens, 100);
      expect(events.last.usage!.completionTokensDetails?.reasoningTokens, 50);
    });

    test('throws on non-2xx status in multi-turn mode', () async {
      final client = FakeStreamClient(500, ['{"error":"internal"}']);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      expect(
        () => repo
            .generateTextWithMessages(
              messages: const [
                UserMessage(content: UserTextContent('Hello')),
              ],
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList(),
        throwsA(isA<Exception>()),
      );
    });

    test('flushes trailing thinking in multi-turn', () async {
      final response = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Still thinking...', 'thought': true},
              ],
            },
          },
        ],
      });

      final client = FakeStreamClient(200, [response]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Think')),
            ],
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(
              thinkingBudget: 1024,
              includeThoughts: true,
            ),
            provider: provider,
          )
          .toList();

      expect(events.length, 1);
      expect(events.first.choices!.first.delta.content, contains('<think>'));
      expect(
        events.first.choices!.first.delta.content,
        contains('Still thinking...'),
      );
    });

    test('handles empty stream in multi-turn (no fallback)', () async {
      final response = jsonEncode({
        'candidates': [
          {
            'content': {'parts': <Object?>[]},
          },
        ],
      });

      final client = FakeStreamClient(200, [response]);
      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );

      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final events = await repo
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Hi')),
            ],
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
          )
          .toList();

      // Multi-turn has no fallback, should just emit nothing
      expect(events, isEmpty);
    });

    test('includes system message in multi-turn request', () async {
      String? capturedBody;
      final client = _RequestCapturingClient(
        onRequest: (req) {
          if (req is http.Request) {
            capturedBody = req.body;
          }
        },
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'role': 'model',
                'parts': [
                  {'text': 'Following system instructions'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo
          .generateTextWithMessages(
            messages: const [
              UserMessage(content: UserTextContent('Do something')),
            ],
            model: 'gemini-2.5-pro',
            temperature: 0.5,
            thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
            provider: provider,
            systemMessage: 'You are a helpful assistant.',
          )
          .toList();

      expect(capturedBody, isNotNull);
      final body = jsonDecode(capturedBody!) as Map<String, dynamic>;
      expect(body['systemInstruction'], isNotNull);
      final sysInstruction = body['systemInstruction'] as Map<String, dynamic>;
      final parts = sysInstruction['parts'] as List<dynamic>;
      expect(
        (parts.first as Map<String, dynamic>)['text'],
        'You are a helpful assistant.',
      );
    });
  });

  group('Rate limit with Retry-After header', () {
    test('respects Retry-After header when present', () {
      fakeAsync((async) {
        var attemptCount = 0;
        final client = _RetryWithHeaderClient(
          statusCodes: [429, 200],
          responses: [
            '{"error": "rate limited"}',
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'role': 'model',
                    'parts': [
                      {'text': 'Success'},
                    ],
                  },
                },
              ],
            }),
          ],
          retryAfterSeconds: 1,
          onRequest: () => attemptCount++,
        );

        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        List<ChatStreamEvent>? events;
        repo
            .generateText(
              prompt: 'test',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList()
            .then((e) => events = e);

        // First request: gets 429 with Retry-After: 1, schedules 1s delay
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 1));
        async.flushMicrotasks();

        expect(attemptCount, 2);
        expect(events, isNotNull);
        expect(events!.first.choices!.first.delta.content, 'Success');
      });
    });
  });

  group('generateImage', () {
    test('successfully generates an image from prompt', () async {
      // Base64 encoded minimal PNG (1x1 transparent pixel)
      const base64Png =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      final client = _SimpleResponseClient(
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'inlineData': {
                      'mimeType': 'image/png',
                      'data': base64Png,
                    },
                  },
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final result = await repo.generateImage(
        prompt: 'Generate a test image',
        model: 'models/gemini-3-pro-image-preview',
        provider: provider,
      );

      expect(result.mimeType, 'image/png');
      expect(result.bytes, isNotEmpty);
    });

    test('handles snake_case response format', () async {
      const base64Png =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      final client = _SimpleResponseClient(
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'inline_data': {
                      'mime_type': 'image/jpeg',
                      'data': base64Png,
                    },
                  },
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final result = await repo.generateImage(
        prompt: 'Generate a test image',
        model: 'models/gemini-3-pro-image-preview',
        provider: provider,
      );

      expect(result.mimeType, 'image/jpeg');
    });

    test('throws exception when no candidates', () async {
      final client = _SimpleResponseClient(
        response: jsonEncode({'candidates': <Map<String, dynamic>>[]}),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      expect(
        () => repo.generateImage(
          prompt: 'test',
          model: 'models/gemini-3-pro-image-preview',
          provider: provider,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('No candidates'),
          ),
        ),
      );
    });

    test('throws exception when no image data in response', () async {
      final client = _SimpleResponseClient(
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'No image here'},
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      expect(
        () => repo.generateImage(
          prompt: 'test',
          model: 'models/gemini-3-pro-image-preview',
          provider: provider,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('No image data'),
          ),
        ),
      );
    });

    test('throws exception on HTTP error', () async {
      final client = _ErrorClient(
        statusCode: 400,
        body: '{"error": "Bad request"}',
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      expect(
        () => repo.generateImage(
          prompt: 'test',
          model: 'models/gemini-3-pro-image-preview',
          provider: provider,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('400'),
          ),
        ),
      );
    });

    test('includes system message when provided', () async {
      const base64Png =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      http.BaseRequest? capturedRequest;
      final client = _RequestCapturingClient(
        onRequest: (req) => capturedRequest = req,
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'inlineData': {
                      'mimeType': 'image/png',
                      'data': base64Png,
                    },
                  },
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await repo.generateImage(
        prompt: 'Generate a test image',
        model: 'models/gemini-3-pro-image-preview',
        provider: provider,
        systemMessage: 'You are an artist',
      );

      expect(capturedRequest, isNotNull);
      final body = (capturedRequest! as http.Request).body;
      expect(body, contains('You are an artist'));
      expect(body, contains('systemInstruction'));
    });

    test('default MIME type when not specified', () async {
      const base64Png =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      final client = _SimpleResponseClient(
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {
                    'inlineData': {
                      'data': base64Png,
                    },
                  },
                ],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      final result = await repo.generateImage(
        prompt: 'test',
        model: 'models/gemini-3-pro-image-preview',
        provider: provider,
      );

      // Defaults to image/png when not specified
      expect(result.mimeType, 'image/png');
    });
  });

  group('Default constructor', () {
    test('creates repository using default http.Client when none provided', () {
      // Verifies the `?? http.Client()` branch in the constructor.
      // We cannot send real HTTP calls, but we can verify the object is created
      // and is a GeminiInferenceRepository.
      final repo = GeminiInferenceRepository(domainLogger: MockDomainLogger());
      expect(repo, isA<GeminiInferenceRepository>());
    });
  });

  group('Max streaming char cap', () {
    test(
      'terminates stream early when totalCharsEmitted reaches kMaxStreamingChars',
      () async {
        // kMaxStreamingChars is 1,000,000. Emit a chunk of exactly that size to
        // trigger the early-return path on line 324.
        final largeText = 'x' * GeminiInferenceRepository.kMaxStreamingChars;
        final line = jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': largeText},
                  {'text': 'should never appear'},
                ],
              },
            },
          ],
        });

        final client = FakeStreamClient(200, [line]);
        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        final events = await repo
            .generateText(
              prompt: 'p',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 1),
              provider: provider,
            )
            .toList();

        // Only the large text chunk should be emitted; stream terminates early
        // before "should never appear".
        expect(events.length, 1);
        expect(events.first.choices!.first.delta.content, largeText);
      },
    );
  });

  group('Non-numeric Retry-After header', () {
    test(
      'falls back to exponential backoff when Retry-After is non-numeric',
      () {
        fakeAsync((async) {
          var attemptCount = 0;
          // Returns a Retry-After header with a non-numeric value like "soon".
          final client = _RetryWithHeaderClient(
            statusCodes: [429, 200],
            responses: [
              '{"error": "rate limited"}',
              jsonEncode({
                'candidates': [
                  {
                    'content': {
                      'role': 'model',
                      'parts': [
                        {'text': 'Done after fallback backoff'},
                      ],
                    },
                  },
                ],
              }),
            ],
            // A non-numeric Retry-After; client will set 'retry-after': 'soon'
            // ignore: avoid_redundant_argument_values
            retryAfterSeconds: null,
            onRequest: () => attemptCount++,
          );

          // Manually override the retry-after header to a non-numeric value
          final wrappedClient = _NonNumericRetryAfterClient(inner: client);

          final repo = GeminiInferenceRepository(
            domainLogger: MockDomainLogger(),
            httpClient: wrappedClient,
          );
          final provider = AiConfigInferenceProvider(
            id: 'prov',
            baseUrl: 'https://generativelanguage.googleapis.com',
            apiKey: 'k',
            name: 'Gemini',
            createdAt: DateTime(2024),
            inferenceProviderType: InferenceProviderType.gemini,
          );

          List<ChatStreamEvent>? events;
          repo
              .generateText(
                prompt: 'test',
                model: 'gemini-2.5-pro',
                temperature: 0.5,
                thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
                provider: provider,
              )
              .toList()
              .then((e) => events = e);

          // First request: gets 429 with non-numeric Retry-After, falls back to
          // 500ms base delay (attempt 1, shift 0 = 500ms).
          async.flushMicrotasks();
          async.elapse(const Duration(milliseconds: 500));
          async.flushMicrotasks();

          expect(attemptCount, 2);
          expect(events, isNotNull);
          expect(
            events!.first.choices!.first.delta.content,
            'Done after fallback backoff',
          );
        });
      },
    );
  });

  group('TimeoutException handling', () {
    test(
      'retries after TimeoutException and succeeds on subsequent attempt',
      () {
        fakeAsync((async) {
          var attemptCount = 0;
          final client = _TimeoutThenSuccessClient(
            timeoutAttempts: 1,
            successResponse: jsonEncode({
              'candidates': [
                {
                  'content': {
                    'role': 'model',
                    'parts': [
                      {'text': 'Response after timeout'},
                    ],
                  },
                },
              ],
            }),
            onRequest: () => attemptCount++,
          );

          final repo = GeminiInferenceRepository(
            domainLogger: MockDomainLogger(),
            httpClient: client,
          );
          final provider = AiConfigInferenceProvider(
            id: 'prov',
            baseUrl: 'https://generativelanguage.googleapis.com',
            apiKey: 'k',
            name: 'Gemini',
            createdAt: DateTime(2024),
            inferenceProviderType: InferenceProviderType.gemini,
          );

          List<ChatStreamEvent>? events;
          repo
              .generateText(
                prompt: 'test',
                model: 'gemini-2.5-pro',
                temperature: 0.5,
                thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
                provider: provider,
              )
              .toList()
              .then((e) => events = e);

          // First attempt throws TimeoutException, schedules 500ms backoff.
          async.flushMicrotasks();
          async.elapse(const Duration(milliseconds: 500));
          async.flushMicrotasks();

          expect(attemptCount, 2);
          expect(events, isNotNull);
          expect(
            events!.first.choices!.first.delta.content,
            'Response after timeout',
          );
        });
      },
    );

    test('rethrows TimeoutException after exhausting all retries', () {
      fakeAsync((async) {
        var attemptCount = 0;
        // Always timeout — never succeeds.
        final client = _AlwaysTimeoutClient(onRequest: () => attemptCount++);

        final repo = GeminiInferenceRepository(
          domainLogger: MockDomainLogger(),
          httpClient: client,
        );
        final provider = AiConfigInferenceProvider(
          id: 'prov',
          baseUrl: 'https://generativelanguage.googleapis.com',
          apiKey: 'k',
          name: 'Gemini',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.gemini,
        );

        Object? caughtError;
        repo
            .generateText(
              prompt: 'test',
              model: 'gemini-2.5-pro',
              temperature: 0.5,
              thinkingConfig: const GeminiThinkingConfig(thinkingBudget: 0),
              provider: provider,
            )
            .toList()
            .catchError((Object e) {
              caughtError = e;
              return <ChatStreamEvent>[];
            });

        // Attempt 1 times out, schedules 500ms delay.
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 500));
        async.flushMicrotasks();
        // Attempt 2 times out, schedules 1s delay.
        async.elapse(const Duration(seconds: 1));
        async.flushMicrotasks();
        // Attempt 3 times out, schedules 2s delay.
        async.elapse(const Duration(seconds: 2));
        async.flushMicrotasks();
        // Attempt 4 times out, exceeds maxRetries, rethrows.

        expect(caughtError, isA<TimeoutException>());
        // kMaxRetries = 3, so 4 total attempts.
        expect(attemptCount, 4);
      });
    });
  });

  group('_extractImageFromResponse error branches', () {
    test('throws when candidate content is not a map', () async {
      // Candidate exists but its content field is a plain string, not a Map.
      final client = _SimpleResponseClient(
        response: jsonEncode({
          'candidates': [
            {
              'content': 'not-a-map',
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      expect(
        () => repo.generateImage(
          prompt: 'test',
          model: 'models/gemini-3-pro-image-preview',
          provider: provider,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('No content in image generation response'),
          ),
        ),
      );
    });

    test('throws when candidate parts list is empty', () async {
      // Candidate has a valid content map but parts is an empty list.
      final client = _SimpleResponseClient(
        response: jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': <dynamic>[],
              },
            },
          ],
        }),
      );

      final repo = GeminiInferenceRepository(
        domainLogger: MockDomainLogger(),
        httpClient: client,
      );
      final provider = AiConfigInferenceProvider(
        id: 'prov',
        baseUrl: 'https://generativelanguage.googleapis.com',
        apiKey: 'test-key',
        name: 'Gemini',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      expect(
        () => repo.generateImage(
          prompt: 'test',
          model: 'models/gemini-3-pro-image-preview',
          provider: provider,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('No parts in image generation response'),
          ),
        ),
      );
    });
  });
}

/// Simple response client for non-streaming tests
class _SimpleResponseClient extends http.BaseClient {
  new({required this.response});

  final String response;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bytes = utf8.encode(response);
    final stream = Stream<List<int>>.fromIterable([bytes]);
    return http.StreamedResponse(
      stream,
      200,
      headers: {
        'content-type': 'application/json',
      },
    );
  }
}

/// Error client for testing error handling
class _ErrorClient extends http.BaseClient {
  new({required this.statusCode, required this.body});

  final int statusCode;
  final String body;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bytes = utf8.encode(body);
    final stream = Stream<List<int>>.fromIterable([bytes]);
    return http.StreamedResponse(
      stream,
      statusCode,
      headers: {
        'content-type': 'application/json',
      },
    );
  }
}

/// Test client with Retry-After header support
class _RetryWithHeaderClient extends http.BaseClient {
  new({
    required this.statusCodes,
    required this.responses,
    this.retryAfterSeconds,
    this.onRequest,
  });

  final List<int> statusCodes;
  final List<String> responses;
  final int? retryAfterSeconds;
  final void Function()? onRequest;
  int _callCount = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    onRequest?.call();
    final idx = _callCount < statusCodes.length
        ? _callCount
        : statusCodes.length - 1;
    _callCount++;

    final body = responses[idx < responses.length ? idx : responses.length - 1];
    final bytes = utf8.encode(body);
    final stream = Stream<List<int>>.fromIterable([bytes]);

    final headers = <String, String>{'content-type': 'application/json'};
    if (statusCodes[idx] == 429 && retryAfterSeconds != null) {
      headers['retry-after'] = retryAfterSeconds.toString();
    }

    return http.StreamedResponse(
      stream,
      statusCodes[idx],
      headers: headers,
    );
  }
}

/// Test client that allows controlling retry behavior
class _RetryTestClient extends http.BaseClient {
  new({
    required this.statusCodes,
    required this.responses,
    this.onRequest,
  });

  final List<int> statusCodes;
  final List<String> responses;
  final void Function()? onRequest;
  int _callCount = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    onRequest?.call();
    final idx = _callCount < statusCodes.length
        ? _callCount
        : statusCodes.length - 1;
    _callCount++;

    final body = responses[idx < responses.length ? idx : responses.length - 1];
    final bytes = utf8.encode(body);
    final stream = Stream<List<int>>.fromIterable([bytes]);

    return http.StreamedResponse(
      stream,
      statusCodes[idx],
      headers: {'content-type': 'application/json'},
    );
  }
}

/// Test client that captures request details for verification
class _RequestCapturingClient extends http.BaseClient {
  new({
    required this.onRequest,
    required this.response,
  });

  final void Function(http.BaseRequest) onRequest;
  final String response;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    onRequest(request);
    final bytes = utf8.encode(response);
    final stream = Stream<List<int>>.fromIterable([bytes]);
    return http.StreamedResponse(
      stream,
      200,
      headers: {
        'content-type': 'application/json',
      },
    );
  }
}

/// Wraps another client and injects a non-numeric "retry-after" header on the
/// first 429 response. Used to cover the `int.tryParse` fallback path.
class _NonNumericRetryAfterClient extends http.BaseClient {
  new({required this.inner});

  final http.BaseClient inner;
  var _injected = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final resp = await inner.send(request);
    if (!_injected && resp.statusCode == 429) {
      _injected = true;
      // Rebuild the response with a non-numeric Retry-After header.
      final bytes = await resp.stream.toBytes();
      final stream = Stream<List<int>>.fromIterable([bytes]);
      return http.StreamedResponse(
        stream,
        resp.statusCode,
        headers: {
          ...resp.headers,
          'retry-after': 'soon', // non-numeric — triggers the fallback branch
        },
      );
    }
    return resp;
  }
}

/// Client that throws [TimeoutException] for the first N attempts, then
/// returns a successful response.
class _TimeoutThenSuccessClient extends http.BaseClient {
  new({
    required this.timeoutAttempts,
    required this.successResponse,
    this.onRequest,
  });

  final int timeoutAttempts;
  final String successResponse;
  final void Function()? onRequest;
  int _callCount = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    onRequest?.call();
    _callCount++;
    if (_callCount <= timeoutAttempts) {
      throw TimeoutException('Simulated timeout', const Duration(seconds: 30));
    }
    final bytes = utf8.encode(successResponse);
    final stream = Stream<List<int>>.fromIterable([bytes]);
    return http.StreamedResponse(
      stream,
      200,
      headers: {'content-type': 'application/json'},
    );
  }
}

/// Client that always throws [TimeoutException]. Used to exhaust max retries.
class _AlwaysTimeoutClient extends http.BaseClient {
  new({this.onRequest});

  final void Function()? onRequest;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    onRequest?.call();
    throw TimeoutException('Simulated timeout', const Duration(seconds: 30));
  }
}

/// Simulates a transport failure whose diagnostic includes the request URI.
class _UriEchoingFailureClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    throw http.ClientException('network unavailable', request.url);
  }
}
