import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai_consumption/test_utils.dart';
import '../test_data/ai_config_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  for (final (minutes, offset) in [
    (120, '+02:00'),
    (345, '+05:45'),
    (-210, '-03:30'),
  ]) {
    test(
      'current clock preserves device wall date and offset $offset',
      () async {
        final location = tz.Location('test', [], [], [
          tz.TimeZone(
            Duration(minutes: minutes),
            isDst: false,
            abbreviation: 'test',
          ),
        ]);
        final now = tz.TZDateTime(location, 2026, 9, 13, 0, 5, 6);
        await withClock(Clock.fixed(now), () async {
          final input = <String, Object?>{
            'sources': [
              {'date': '2025-01-01', 'text': 'Old 🐧 report'},
            ],
            'currentTime': {'localDate': '2024-01-01'},
          };
          final original = jsonEncode(input);
          final measured = QueryTextInference.requestBytes('Inspect', input);
          final inference = QueryTextInference(
            generate: (system, prompt) {
              final supplied = jsonDecode(prompt) as Map<String, dynamic>;
              expect(supplied['currentTime'], {
                'localDate': '2026-09-13',
                'localTimestamp': '2026-09-13T00:05:06$offset',
              });
              expect(supplied['sources'], input['sources']);
              expect(supplied.keys.last, 'currentTime');
              expect(system, contains('never use them as the current date'));
              expect(
                measured,
                utf8.encode(system).length + utf8.encode(prompt).length,
              );
              return Stream.value('{}');
            },
          );
          await inference.complete(
            system: 'Inspect',
            input: input,
            cancellation: QueryCancellation(),
          );
          expect(
            jsonEncode(input),
            original,
            reason: 'Clock injection must not mutate caller context',
          );
        });
      },
    );
  }

  test(
    'reused inference refreshes today across midnight for both routes',
    () async {
      var now = DateTime.utc(2026, 9, 12, 23, 59, 59);
      final calls = <Map<String, dynamic>>[];
      final systems = <String>[];
      Stream<String> generate(String system, String prompt) {
        calls.add(jsonDecode(prompt) as Map<String, dynamic>);
        systems.add(system);
        return Stream.value('{"answer":"done"}');
      }

      final inference = QueryTextInference(
        generate: generate,
        generateSynthesis: generate,
      );
      await withClock(Clock(() => now), () async {
        for (final synthesis in [false, true]) {
          await inference.complete(
            system: 'Answer',
            input: const {},
            cancellation: QueryCancellation(),
            onAnswerText: synthesis ? (_) {} : null,
          );
          now = now.add(const Duration(seconds: 2));
        }
      });
      expect(calls.map((c) => (c['currentTime'] as Map)['localDate']), [
        '2026-09-12',
        '2026-09-13',
      ]);
      expect(
        (calls.last['currentTime'] as Map)['localTimestamp'],
        '2026-09-13T00:00:01+00:00',
      );
      expect(
        systems.first,
        systems.last,
        reason: 'Clock must not churn the system prefix',
      );
    },
  );

  for (final fenced in [false, true]) {
    test('synthesis decodes character-sized escapes fenced=$fenced', () async {
      const answer = 'Line\n"quoted" 🐧 [1]';
      final json = jsonEncode({'answer': answer, 'conclusion': 'hidden'});
      final raw = fenced ? '```json\n$json\n```' : json;
      final shown = <String>[];
      var firstTokens = 0;
      final inference = QueryTextInference(
        generate: (_, _) => Stream.fromIterable(raw.split('')),
      );
      final result = await inference.complete(
        system: 'answer',
        input: {},
        cancellation: QueryCancellation(),
        onAnswerText: shown.add,
        onFirstToken: () => firstTokens++,
      );
      expect(firstTokens, 1);
      expect(result['answer'], answer);
      expect(shown.last, answer);
      expect(shown.length, greaterThan(1));
      expect(shown.every(answer.startsWith), isTrue);
      expect(shown, isNot(contains('hidden')));
    });
  }

  test('duplicate answer cannot rewrite already displayed text', () async {
    final shown = <String>[];
    final inference = QueryTextInference(
      generate: (_, _) => Stream.fromIterable([
        '{"answer":"first',
        '","answer":"different"}',
      ]),
    );
    await expectLater(
      inference.complete(
        system: 'answer',
        input: {},
        cancellation: QueryCancellation(),
        onAnswerText: shown.add,
      ),
      throwsFormatException,
    );
    expect(shown, ['first']);
  });
  group('model JSON with an invalid escape', () {
    // Verbatim shape from a glm-5.3-flash LottiGym run: a markdown list dash
    // escaped inside a string value failed the whole query preparation.
    const escaped =
        r'{"answer":"Verified after two hours of searching.\n\- Awaiting '
        r're-report from the swapped unit. Path C:\\logs stays."}';

    test('still decodes, keeping the character and valid escapes', () async {
      final result =
          await QueryTextInference(
            generate: (_, _) => Stream.value(escaped),
          ).complete(
            system: 'answer',
            input: {},
            cancellation: QueryCancellation(),
          );
      expect(
        result['answer'],
        'Verified after two hours of searching.\n- Awaiting re-report from '
        r'the swapped unit. Path C:\logs stays.',
      );
    });

    test('streams the same answer text while it arrives', () async {
      final shown = <String>[];
      final result =
          await QueryTextInference(
            generate: (_, _) => Stream.fromIterable([
              escaped.substring(0, 60),
              escaped.substring(60),
            ]),
          ).complete(
            system: 'answer',
            input: {},
            cancellation: QueryCancellation(),
            onAnswerText: shown.add,
          );
      expect(shown, isNotEmpty);
      expect(shown.every((text) => text.isNotEmpty), isTrue);
      expect(shown.last, result['answer']);
    });

    test(
      'a stray backslash before u without hex digits is dropped too',
      () async {
        final result =
            await QueryTextInference(
              generate: (_, _) => Stream.value(
                r'{"answer":"Logs in C:\users\penguin, \u00e9 kept."}',
              ),
            ).complete(
              system: 'answer',
              input: {},
              cancellation: QueryCancellation(),
            );
        expect(result['answer'], 'Logs in C:userspenguin, é kept.');
      },
    );

    test('a raw newline inside a string value is escaped, not fatal', () async {
      // From a glm-5.3:speed LottiGym run: `FormatException: Control
      // character in string`, which lost the whole query answer.
      final result =
          await QueryTextInference(
            generate: (_, _) => Stream.value(
              '{\n "answer": "First line\nsecond line\tafter a tab"\n}',
            ),
          ).complete(
            system: 'answer',
            input: {},
            cancellation: QueryCancellation(),
          );
      expect(result['answer'], 'First line\nsecond line\tafter a tab');
    });

    test(
      'a raw control character after a stray backslash is escaped',
      () async {
        // The two malformations in one place: dropping the backslash used to
        // write the newline straight through, so the repaired payload still
        // threw `Control character in string` and lost the whole answer.
        final result =
            await QueryTextInference(
              generate: (_, _) =>
                  Stream.value('{"answer":"first\\\nsecond\\\u0001third"}'),
            ).complete(
              system: 'answer',
              input: {},
              cancellation: QueryCancellation(),
            );
        expect(result['answer'], 'first\nsecond\u0001third');
      },
    );

    test(
      'a control character outside n, r and t gets a unicode escape',
      () async {
        final result =
            await QueryTextInference(
              generate: (_, _) =>
                  Stream.value('{"answer":"bell\u0007 and vtab\u000b"}'),
            ).complete(
              system: 'answer',
              input: {},
              cancellation: QueryCancellation(),
            );
        expect(result['answer'], 'bell\u0007 and vtab\u000b');
      },
    );

    test('a payload that is broken beyond escapes still throws', () async {
      await expectLater(
        QueryTextInference(
          generate: (_, _) => Stream.value(r'{"answer": "a\- b"'),
        ).complete(
          system: 'answer',
          input: {},
          cancellation: QueryCancellation(),
        ),
        throwsFormatException,
      );
    });
  });

  test('synthesis reveals stable answer text before completion', () async {
    final source = StreamController<String>();
    final shown = <String>[];
    var inspected = 0;
    final inference = QueryTextInference(
      generate: (_, _) {
        inspected++;
        return Stream.value('{"passages":[]}');
      },
      generateSynthesis: (_, _) => source.stream,
    );
    final token = QueryCancellation();
    final future = inference.complete(
      system: 'synthesis',
      input: {},
      cancellation: token,
      onAnswerText: shown.add,
    );
    addTearDown(() async {
      token.cancel();
      try {
        await future;
      } catch (_) {}
      await source.close();
    });
    source.add('<think>private reasoning');
    await Future<void>.value();
    expect(shown, isEmpty);
    source.add('</think>{"answer":"Penguins: ');
    await Future<void>.value();
    expect(shown, ['Penguins: ']);
    source.add(r'\uD83D');
    await Future<void>.value();
    expect(shown.last, 'Penguins: ');
    source.add(r'\uDC27 [1]","conclusion":"never rendered"}');
    await source.close();
    final result = await future;
    expect(shown.last, 'Penguins: 🐧 [1]');
    expect(shown.last, result['answer']);
    expect(shown.join(), isNot(contains('never rendered')));
    expect(inspected, 0);
    await inference.complete(
      system: 'inspect',
      input: {},
      cancellation: QueryCancellation(),
    );
    expect(inspected, 1);
  });

  test('other field order buffers without showing conclusion', () async {
    final shown = <String>[];
    final inference = QueryTextInference(
      generate: (_, _) => Stream.fromIterable([
        '{"conclusion":"secret",',
        '"answer":"Recorded [1]"}',
      ]),
    );
    final result = await inference.complete(
      system: 'answer',
      input: {},
      cancellation: QueryCancellation(),
      onAnswerText: shown.add,
    );
    expect(shown, ['Recorded [1]']);
    expect(result['answer'], shown.single);
  });

  test('draft callback failure cancels the provider stream', () async {
    var cancelled = false;
    final source = StreamController<String>(onCancel: () => cancelled = true);
    final inference = QueryTextInference(generate: (_, _) => source.stream);
    final future = inference.complete(
      system: 'answer',
      input: {},
      cancellation: QueryCancellation(),
      onAnswerText: (_) => throw StateError('no access'),
    );
    final assertion = expectLater(future, throwsStateError);
    addTearDown(source.close);
    source.add('{"answer":"must be removed"}');
    await Future<void>.value();
    expect(cancelled, isTrue);
    await source.close();
    await assertion;
    expect(cancelled, isTrue);
    await source.close();
  });
  test(
    'owned resources cancel immediately and can detach after completion',
    () {
      final token = QueryCancellation();
      var closed = 0;
      final detach = token.onCancel(() => closed++);
      detach();
      token
        ..onCancel(() => closed += 10)
        ..cancel();
      expect(closed, 10);
      token.onCancel(() => closed += 100);
      expect(closed, 110);
    },
  );
  test(
    'each sub-query sends only its supplied context and parses streamed JSON',
    () async {
      final inputs = <Map<String, dynamic>>[];
      final inference = QueryTextInference(
        generate: (system, prompt) {
          inputs.add(jsonDecode(prompt) as Map<String, dynamic>);
          return Stream.fromIterable([
            '<think>checking</think>```json\n',
            '{"quote":',
            '"Keep the feeder."}',
            '\n```',
          ]);
        },
      );
      final first = await inference.complete(
        system: 'inspect',
        input: {'source': 'first'},
        cancellation: QueryCancellation(),
      );
      await inference.complete(
        system: 'inspect',
        input: {'source': 'second'},
        cancellation: QueryCancellation(),
      );
      expect(first['quote'], 'Keep the feeder.');
      expect(inputs.map((input) => input['source']), ['first', 'second']);
      for (final input in inputs) {
        expect(input.keys, unorderedEquals(['source', 'currentTime']));
      }
    },
  );

  test(
    'cancellation stops an idle stream without affecting another request',
    () async {
      var stopped = false;
      final controller = StreamController<String>(
        onCancel: () {
          stopped = true;
        },
      );
      final token = QueryCancellation();
      final response = token.collect(controller.stream);
      final assertion = expectLater(response, throwsA(isA<QueryCancelled>()));
      token.cancel();
      await assertion;
      await controller.close();
      expect(stopped, isTrue);
      expect(token.isCancelled, isTrue);
      expect(
        await QueryCancellation().collect(Stream.value('other chat')),
        'other chat',
      );
    },
  );

  test('cancellation during listen detaches even an idle stream', () {
    fakeAsync((async) {
      final token = QueryCancellation();
      final source = StreamController<String>(
        onListen: token.cancel,
        onCancel: Future<void>.value,
      );
      Object? failure;
      unawaited(
        token
            .collect(source.stream)
            .then<void>(
              (_) => fail('Unexpected response'),
              onError: (Object error) => failure = error,
            ),
      );
      async.flushMicrotasks();
      expect(failure, isA<QueryCancelled>());
      expect(source.hasListener, isFalse);
      unawaited(source.close());
    });
  });

  test('cancellation before sending prevents the backend call', () async {
    var calls = 0;
    final inference = QueryTextInference(
      generate: (_, _) {
        calls++;
        return Stream.value('{}');
      },
    );
    final token = QueryCancellation()..cancel();
    await expectLater(
      inference.complete(system: 'inspect', input: {}, cancellation: token),
      throwsA(isA<QueryCancelled>()),
    );
    expect(calls, 0);
  });

  test(
    'malformed output fails instead of becoming an unverified answer',
    () async {
      final inference = QueryTextInference(
        generate: (_, _) => Stream.value('probably yes'),
      );
      await expectLater(
        inference.complete(
          system: 'inspect',
          input: {},
          cancellation: QueryCancellation(),
        ),
        throwsFormatException,
      );
    },
  );

  test('says which model answers: the chat model where one is selected', () {
    String? modelOf({String? chat}) => QueryTextInference.forProfile(
      cloud: MockCloudInferenceRepository(),
      profile: ResolvedProfile(
        thinkingModelId: 'agent-model',
        thinkingProvider: testInferenceProvider(),
        chatModelId: chat,
        chatProvider: chat == null ? null : testInferenceProvider(),
      ),
      agentId: 'agent',
      chatId: 'chat',
    ).modelId;
    expect(modelOf(), 'agent-model');
    expect(modelOf(chat: 'chat-model'), 'chat-model');
  });

  test('an unavailable selected chat model never invokes thinking', () {
    final cloud = MockCloudInferenceRepository();
    expect(
      () => QueryTextInference.forProfile(
        cloud: cloud,
        profile: ResolvedProfile(
          thinkingModelId: 'agent-model',
          thinkingProvider: testInferenceProvider(),
          chatModelUnavailable: true,
        ),
        agentId: 'agent',
        chatId: 'chat',
      ),
      throwsStateError,
    );
    verifyZeroInteractions(cloud);
  });

  for (final (synthesis, chat) in [
    (false, false),
    (true, false),
    (false, true),
    (true, true),
  ]) {
    test(
      'profile routing records usage with synthesis=$synthesis chat=$chat',
      () async {
        final cloud = MockCloudInferenceRepository();
        final provider = testInferenceProvider(
          id: chat ? 'chat-provider' : 'thinking-provider',
        );
        final model = testAiModel(
          id: 'query-config',
        ).copyWith(maxCompletionTokens: 321);
        final attribution = AiInteractionCaptureTestBench.create();
        final prompts = <String>[];
        when(
          () => cloud.generate(
            any(),
            model: 'query-model',
            temperature: 0.2,
            baseUrl: provider.baseUrl,
            apiKey: provider.apiKey,
            provider: provider,
            systemMessage: any(named: 'systemMessage'),
            maxCompletionTokens: 321,
            geminiThinkingMode: any(named: 'geminiThinkingMode'),
            impactCollector: any(named: 'impactCollector'),
            preferStreaming: synthesis,
          ),
        ).thenAnswer((call) {
          prompts.add(call.positionalArguments.first as String);
          return Stream.fromIterable([
            const ChatStreamEvent(
              id: 'chunk',
              object: 'chat.completion.chunk',
              created: 0,
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    content: '{"passages":[]}',
                  ),
                ),
              ],
            ),
            const ChatStreamEvent(
              id: 'usage',
              object: 'chat.completion.chunk',
              created: 0,
              choices: [],
              usage: Usage(
                promptTokens: 60,
                completionTokens: 15,
                totalTokens: 75,
                promptTokensDetails: PromptTokensDetails(cachedTokens: 10),
                completionTokensDetails: CompletionTokensDetails(
                  reasoningTokens: 4,
                ),
              ),
            ),
          ]);
        });
        final inference = QueryTextInference.forProfile(
          cloud: cloud,
          profile: ResolvedProfile(
            thinkingModelId: chat ? 'agent-model' : 'query-model',
            thinkingProvider: chat
                ? testInferenceProvider(id: 'agent-provider')
                : provider,
            thinkingModel: chat
                ? testAiModel(
                    id: 'agent-config',
                  ).copyWith(maxCompletionTokens: 64)
                : model,
            chatModelId: chat ? 'query-model' : null,
            chatProvider: chat ? provider : null,
            chatModel: chat ? model : null,
          ),
          agentId: 'agent',
          chatId: 'chat',
          taskId: 'task',
          categoryId: 'category',
          capture: attribution.capture,
        );
        expect(
          await inference.complete(
            system: 'inspect',
            input: {'source': 'Only this meeting'},
            cancellation: QueryCancellation(),
            onAnswerText: synthesis ? (_) {} : null,
          ),
          {'passages': <Object>[]},
        );
        expect(prompts, hasLength(1));
        final supplied = jsonDecode(prompts.single) as Map<String, dynamic>;
        expect(supplied['source'], 'Only this meeting');
        expect(supplied['currentTime'], isA<Map<String, dynamic>>());
        final event = attribution.recordedInteractions.single;
        expect(event.providerModelId, 'query-model');
        expect(event.configId, provider.id);
        expect(event.modelId, 'query-config');
        expect(event.agentId, 'agent');
        expect(event.threadId, 'chat');
        expect(event.inputTokens, 60);
        expect(event.outputTokens, 15);
        expect(event.cachedInputTokens, 10);
        expect(event.thoughtsTokens, 4);
      },
    );
  }
  test(
    'oversized and failed streams reject the response and release subscriptions',
    () async {
      await expectLater(
        QueryCancellation().collect(Stream.value('x' * 64001)),
        throwsFormatException,
      );
      final error = StateError('inference disconnected');
      await expectLater(
        QueryCancellation().collect(Stream.error(error)),
        throwsA(same(error)),
      );
      await expectLater(
        QueryTextInference(generate: (_, _) => Stream.value('[]')).complete(
          system: 'inspect',
          input: {},
          cancellation: QueryCancellation(),
        ),
        throwsFormatException,
      );
    },
  );

  test('a silent backend times out and cancels its subscription', () {
    fakeAsync((async) {
      var cancelled = false;
      final cleanup = Completer<void>();
      final stream = StreamController<String>(
        onCancel: () {
          cancelled = true;
          return cleanup.future;
        },
      );
      Object? failure;
      QueryCancellation()
          .collect(stream.stream)
          .then<void>(
            (_) => fail('A silent backend must not produce a reply'),
            onError: (Object error) {
              failure = error;
            },
          );
      async
        ..flushMicrotasks()
        ..elapse(const Duration(minutes: 2))
        ..flushMicrotasks();
      expect(cancelled, isTrue);
      expect(failure, isNull, reason: 'The request awaits stream cleanup');
      cleanup.complete();
      async.flushMicrotasks();
      expect(failure, isA<TimeoutException>());
      unawaited(stream.close());
      async.flushMicrotasks();
    });
  });
}
