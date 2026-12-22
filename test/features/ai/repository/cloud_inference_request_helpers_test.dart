import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/cloud_inference_request_helpers.dart';
import 'package:openai_dart/openai_dart.dart';

void main() {
  const helpers = CloudInferenceRequestHelpers();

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

  group('createBaseRequest tool-choice resolution', () {
    test('buffered and unknown routes omit stream options', () {
      for (final url in [
        null,
        'https://proxy.example/v1',
        'http://api.openai.com/v1',
        'https://api.openai.com/v1/proxy',
      ]) {
        final request = helpers.createBaseRequest(
          messages: const [],
          model: 'test',
          streamingBaseUrl: url,
        );
        expect(
          request.toJson(),
          isNot(contains('stream_options')),
          reason: url,
        );
      }
    });

    test('explicit toolChoice is forwarded verbatim', () {
      const explicit = ToolChoiceNone();
      final request = helpers.createBaseRequest(
        messages: const [],
        model: 'gpt-4',
        toolChoice: explicit,
      );
      expect(request.toolChoice, explicit);
    });

    test('non-empty tools without explicit choice defaults to auto', () {
      final request = helpers.createBaseRequest(
        messages: const [],
        model: 'gpt-4',
        tools: const [
          Tool(
            type: 'function',
            function: FunctionDefinition(name: 'do_thing'),
          ),
        ],
      );
      expect(
        request.toolChoice,
        const ToolChoiceAuto(),
      );
    });

    test('empty tools list leaves toolChoice null', () {
      final request = helpers.createBaseRequest(
        messages: const [],
        model: 'gpt-4',
        tools: const [],
      );
      expect(request.toolChoice, isNull);
    });

    test('forwards scalar request fields and default stream flag', () {
      final request = helpers.createBaseRequest(
        messages: const [],
        model: 'gpt-4o',
        temperature: 0.3,
        maxCompletionTokens: 128,
        maxTokens: 256,
        reasoningEffort: ReasoningEffort.high,
      );
      expect(request.model, contains('gpt-4o'));
      expect(request.temperature, 0.3);
      expect(request.maxCompletionTokens, 128);
      expect(request.maxTokens, 256);
      expect(request.reasoningEffort, ReasoningEffort.high);
    });
  });

  test('minimal effort is left out for the models that refuse it', () {
    ReasoningEffort? sent(String model, ReasoningEffort effort) => helpers
        .createBaseRequest(
          messages: [ChatMessage.user('Hi')],
          model: model,
          reasoningEffort: effort,
        )
        .reasoningEffort;

    for (final model in ['gpt-5.1', 'gpt-5.2', 'openai/gpt-5.2-pro']) {
      expect(sent(model, ReasoningEffort.minimal), isNull, reason: model);
      expect(sent(model, ReasoningEffort.high), ReasoningEffort.high);
    }
    for (final model in ['gpt-5-nano', 'deepseek-v4.1-flash-1214']) {
      expect(
        sent(model, ReasoningEffort.minimal),
        ReasoningEffort.minimal,
        reason: model,
      );
    }
  });

  group('geminiReasoningEffort', () {
    test('maps modes directly for Gemini 3 Flash (no collapsing)', () {
      const flash = 'models/gemini-3-flash-preview';
      expect(
        helpers.geminiReasoningEffort(flash, GeminiThinkingMode.minimal),
        ReasoningEffort.minimal,
      );
      expect(
        helpers.geminiReasoningEffort(flash, GeminiThinkingMode.medium),
        ReasoningEffort.medium,
      );
    });

    test('collapses unsupported modes for non-Flash Gemini 3 Pro', () {
      const pro = 'models/gemini-3.1-pro-preview';
      // Pro only accepts low/high; minimal collapses to low, medium to high.
      expect(
        helpers.geminiReasoningEffort(pro, GeminiThinkingMode.minimal),
        ReasoningEffort.low,
      );
      expect(
        helpers.geminiReasoningEffort(pro, GeminiThinkingMode.medium),
        ReasoningEffort.high,
      );
    });
  });

  group('resolveGeminiThinkingConfig', () {
    test('captures thoughts when the resolved budget is non-zero', () {
      final config = helpers.resolveGeminiThinkingConfig(
        mode: GeminiThinkingMode.high,
      );
      expect(config.thinkingBudget, isNot(0));
      expect(config.includeThoughts, isTrue);
    });

    test('does not capture thoughts when budget is zero (minimal mode)', () {
      final config = helpers.resolveGeminiThinkingConfig(
        mode: GeminiThinkingMode.minimal,
      );
      // minimal maps to a zero thinking budget, which disables thought capture.
      expect(config.thinkingBudget, 0);
      expect(config.includeThoughts, isFalse);
    });
  });

  group('filterAnthropicPings', () {
    test('pause and resume reach the upstream subscription', () async {
      var paused = false;
      var resumed = false;
      final source = StreamController<ChatStreamEvent>(
        onPause: () => paused = true,
        onResume: () => resumed = true,
      );
      final received = Completer<ChatStreamEvent>();
      final subscription =
          helpers.filterAnthropicPings(source.stream).listen(received.complete)
            ..pause();
      expect(paused, isTrue);
      source.add(chunk('resumed answer'));
      expect(received.isCompleted, isFalse);
      subscription.resume();
      expect(
        (await received.future).choices?.single.delta.content,
        'resumed answer',
      );
      expect(resumed, isTrue);
      await subscription.cancel();
      await source.close();
    });

    test('listens lazily and cancels the owned idle source', () async {
      var listened = false;
      var cancelled = false;
      var closed = 0;
      final source = StreamController<ChatStreamEvent>(
        onListen: () => listened = true,
        onCancel: () => cancelled = true,
      );
      final stream = helpers.filterAnthropicPings(
        source.stream,
        onClose: () => closed++,
      );
      expect(listened, isFalse);
      final subscription = stream.listen((_) {});
      expect(listened, isTrue);
      await subscription.cancel();
      expect(cancelled, isTrue);
      expect(closed, 1);
      await source.close();
    });
    test('drops Anthropic pings and keeps content and usage chunks', () async {
      // openai_dart parses `{"type": "ping"}` into an event with neither
      // choices nor usage.
      final source = Stream<ChatStreamEvent>.fromIterable([
        chunk('first'),
        ChatStreamEvent.fromJson(const {'type': 'ping'}),
        chunk('second'),
        const ChatStreamEvent(
          usage: Usage(promptTokens: 3, completionTokens: 2, totalTokens: 5),
        ),
      ]);

      final result = await helpers.filterAnthropicPings(source).toList();

      expect(result.map((event) => event.textDelta), [
        'first',
        'second',
        null,
      ]);
      expect(result.last.usage?.totalTokens, 5);
    });

    test('propagates non-Anthropic errors downstream', () {
      final source = Stream<ChatStreamEvent>.multi((c) {
        c
          ..add(chunk('only'))
          ..addError('Network error: Connection refused')
          ..close();
      });

      expect(
        helpers.filterAnthropicPings(source).toList(),
        throwsA(equals('Network error: Connection refused')),
      );
    });
  });
}
