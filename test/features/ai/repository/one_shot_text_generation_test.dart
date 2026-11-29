import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../ai_consumption/test_utils.dart';

CreateChatCompletionStreamResponse _chunk(
  String? content, {
  CompletionUsage? usage,
}) => CreateChatCompletionStreamResponse(
  id: 'chunk',
  object: 'chat.completion.chunk',
  created: 0,
  choices: [
    if (content != null)
      ChatCompletionStreamResponseChoice(
        index: 0,
        delta: ChatCompletionStreamResponseDelta(content: content),
      ),
  ],
  usage: usage,
);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockCloudInferenceRepository inference;
  final provider = testInferenceProvider(apiKey: 'k-1');

  When<Stream<CreateChatCompletionStreamResponse>> stubGenerate() => when(
    () => inference.generate(
      any(),
      model: any(named: 'model'),
      temperature: any(named: 'temperature'),
      baseUrl: any(named: 'baseUrl'),
      apiKey: any(named: 'apiKey'),
      systemMessage: any(named: 'systemMessage'),
      maxCompletionTokens: any(named: 'maxCompletionTokens'),
      provider: any(named: 'provider'),
      geminiThinkingMode: any(named: 'geminiThinkingMode'),
      reasoningEffort: any(named: 'reasoningEffort'),
      impactCollector: any(named: 'impactCollector'),
    ),
  );

  const automation = OneShotGenerationAttribution(
    workType: AiWorkType.textGeneration,
    triggerType: AiTriggerType.automatic,
    automationId: 'automation:test',
    automationDisplayName: 'Test',
    interactionContext: AiCapturedContext(agentId: 'agent-1'),
  );

  Future<String> run({
    GeminiThinkingMode? geminiThinkingMode,
    ReasoningEffort? reasoningEffort,
    int? maxCompletionTokens = 64,
    OneShotGenerationAttribution attribution = automation,
  }) => inference.generateText(
    prompt: 'facts',
    systemMessage: 'be brief',
    model: 'model-a',
    provider: provider,
    temperature: 0.2,
    maxCompletionTokens: maxCompletionTokens,
    attribution: attribution,
    geminiThinkingMode: geminiThinkingMode,
    reasoningEffort: reasoningEffort,
  );

  setUp(() => inference = MockCloudInferenceRepository());

  test(
    'joins the streamed text, skipping empty chunks, and trims it',
    () async {
      stubGenerate().thenAnswer(
        (_) => Stream.fromIterable([
          _chunk(null),
          _chunk('  Start '),
          _chunk('here.  '),
        ]),
      );

      expect(await run(), 'Start here.');
      verify(
        () => inference.generate(
          'facts',
          model: 'model-a',
          temperature: 0.2,
          baseUrl: provider.baseUrl,
          apiKey: 'k-1',
          systemMessage: 'be brief',
          maxCompletionTokens: 64,
          provider: provider,
          // Without the capture there is nothing to collect impact for.
          // ignore: avoid_redundant_argument_values
          impactCollector: null,
        ),
      ).called(1);
    },
  );

  test('drops streamed reasoning from the returned text', () async {
    stubGenerate().thenAnswer(
      (_) => Stream.fromIterable([
        _chunk('<think>Weigh '),
        _chunk('the options.</think>'),
        _chunk('Start here.'),
      ]),
    );

    expect(await run(), 'Start here.');
  });

  CreateChatCompletionStreamResponse finished(
    ChatCompletionFinishReason reason, {
    String content = '',
  }) => CreateChatCompletionStreamResponse(
    id: 'chunk',
    object: 'chat.completion.chunk',
    created: 0,
    choices: [
      ChatCompletionStreamResponseChoice(
        index: 0,
        delta: ChatCompletionStreamResponseDelta(content: content),
        finishReason: reason,
      ),
    ],
  );

  Future<({String text, bool cutOff})> checked() =>
      inference.generateTextChecked(
        prompt: 'facts',
        systemMessage: 'be brief',
        model: 'model-a',
        provider: provider,
        temperature: 0.2,
        maxCompletionTokens: 64,
        attribution: automation,
      );

  test('says when the provider cut the completion at its token limit, '
      'with whatever text had arrived', () async {
    stubGenerate().thenAnswer(
      (_) => Stream.fromIterable([
        _chunk('The colony moved to the nor'),
        finished(ChatCompletionFinishReason.length),
      ]),
    );

    expect(await checked(), (
      text: 'The colony moved to the nor',
      cutOff: true,
    ));
  });

  test('a completion that ran to its end is not cut off; nor is one whose '
      'provider reports no finish at all', () async {
    stubGenerate().thenAnswer(
      (_) => Stream.fromIterable([
        _chunk('Done.'),
        finished(ChatCompletionFinishReason.stop),
      ]),
    );
    expect(await checked(), (text: 'Done.', cutOff: false));

    stubGenerate().thenAnswer((_) => Stream.value(_chunk('Done.')));
    expect(await checked(), (text: 'Done.', cutOff: false));
  });

  test(
    'reasoning that spent the whole limit is cut off with no text',
    () async {
      stubGenerate().thenAnswer(
        (_) => Stream.fromIterable([
          _chunk('<think>Still weighing it'),
          finished(ChatCompletionFinishReason.length),
        ]),
      );

      final result = await checked();
      expect(result.cutOff, isTrue);
      expect(result.text, isNot(contains('Still weighing')));
    },
  );

  test('an answer that is only reasoning comes back empty', () async {
    stubGenerate().thenAnswer(
      (_) => Stream.value(_chunk('<think>No answer yet.</think>')),
    );

    expect(await run(), isEmpty);
  });

  test(
    'a tool call comes back assembled from its chunks, with the text beside '
    'it, offered only the given tools under the given pin',
    () async {
      const tool = ChatCompletionTool(
        type: ChatCompletionToolType.function,
        function: FunctionObject(name: 'publish'),
      );
      const pin = ChatCompletionToolChoiceOption.mode(
        ChatCompletionToolChoiceMode.required,
      );
      ChatCompletionStreamResponseDelta call(String? name, String arguments) =>
          ChatCompletionStreamResponseDelta(
            toolCalls: [
              ChatCompletionStreamMessageToolCallChunk(
                index: 0,
                id: name == null ? null : 'call-1',
                type: name == null
                    ? null
                    : ChatCompletionStreamMessageToolCallChunkType.function,
                function: ChatCompletionStreamMessageFunctionCall(
                  name: name,
                  arguments: arguments,
                ),
              ),
            ],
          );
      CreateChatCompletionStreamResponse chunk(
        ChatCompletionStreamResponseDelta delta,
      ) => CreateChatCompletionStreamResponse(
        id: 'chunk',
        object: 'chat.completion.chunk',
        created: 0,
        choices: [ChatCompletionStreamResponseChoice(index: 0, delta: delta)],
      );
      when(
        () => inference.generate(
          any(),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: [tool],
          toolChoice: pin,
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).thenAnswer(
        (_) => Stream.fromIterable([
          _chunk('<think>Which tool?</think> Calling. '),
          chunk(call('publish', '{"a":')),
          chunk(call(null, ' 1}')),
        ]),
      );

      final answer = await inference.generateToolCalls(
        prompt: 'facts',
        systemMessage: 'be brief',
        model: 'model-a',
        provider: provider,
        temperature: 0.2,
        maxCompletionTokens: 64,
        attribution: automation,
        tools: const [tool],
        toolChoice: pin,
      );

      expect(answer.content, 'Calling.');
      expect(answer.toolCalls.single.function.name, 'publish');
      expect(answer.toolCalls.single.function.arguments, '{"a": 1}');
    },
  );

  test('forwards the thinking controls to the provider call', () async {
    stubGenerate().thenAnswer((_) => Stream.value(_chunk('ok')));

    await run(
      geminiThinkingMode: GeminiThinkingMode.minimal,
      reasoningEffort: ReasoningEffort.minimal,
    );

    verify(
      () => inference.generate(
        any(),
        model: any(named: 'model'),
        temperature: any(named: 'temperature'),
        baseUrl: any(named: 'baseUrl'),
        apiKey: any(named: 'apiKey'),
        systemMessage: any(named: 'systemMessage'),
        maxCompletionTokens: any(named: 'maxCompletionTokens'),
        provider: any(named: 'provider'),
        geminiThinkingMode: GeminiThinkingMode.minimal,
        reasoningEffort: ReasoningEffort.minimal,
        impactCollector: any(named: 'impactCollector'),
      ),
    ).called(1);
  });

  test('records the call and its usage under the given attribution', () async {
    final capture = AiInteractionCaptureTestBench.create()..register();
    addTearDown(capture.unregister);
    stubGenerate().thenAnswer(
      (_) => Stream.fromIterable([
        _chunk('Note'),
        _chunk(
          null,
          usage: const CompletionUsage(
            promptTokens: 40,
            completionTokens: 8,
            totalTokens: 48,
            promptTokensDetails: PromptTokensDetails(cachedTokens: 5),
            completionTokensDetails: CompletionTokensDetails(
              reasoningTokens: 2,
            ),
          ),
        ),
      ]),
    );

    expect(await run(), 'Note');

    final start =
        verify(() => capture.service.begin(captureAny())).captured.single
            as AiAttributionStart;
    expect(start.initiator.type, AiActorType.automation);
    expect(start.initiator.id, 'automation:test');
    final event =
        verify(
              () => capture.service.recordInteraction(
                attributionId: any(named: 'attributionId'),
                event: captureAny(named: 'event'),
              ),
            ).captured.single
            as AiConsumptionEvent;
    expect(event.inputTokens, 40);
    expect(event.outputTokens, 8);
    expect(event.cachedInputTokens, 5);
    expect(event.thoughtsTokens, 2);
    expect(event.totalTokens, 48);
  });

  test('attributes the call to the category and task it works for', () async {
    final capture = AiInteractionCaptureTestBench.create()..register();
    addTearDown(capture.unregister);
    stubGenerate().thenAnswer((_) => Stream.value(_chunk('{}')));

    await run(
      attribution: const OneShotGenerationAttribution(
        workType: AiWorkType.textGeneration,
        categoryId: 'category-1',
        taskId: 'task-1',
      ),
    );

    final event =
        verify(
              () => capture.service.recordInteraction(
                attributionId: any(named: 'attributionId'),
                event: captureAny(named: 'event'),
              ),
            ).captured.single
            as AiConsumptionEvent;
    expect(event.categoryId, 'category-1');
    expect(event.taskId, 'task-1');
  });

  test('a model without a token limit leaves it to the provider', () async {
    stubGenerate().thenAnswer((_) => Stream.value(_chunk('ok')));

    await run(maxCompletionTokens: null);

    final named = verify(
      () => inference.generate(
        any(),
        model: any(named: 'model'),
        temperature: any(named: 'temperature'),
        baseUrl: any(named: 'baseUrl'),
        apiKey: any(named: 'apiKey'),
        systemMessage: any(named: 'systemMessage'),
        maxCompletionTokens: captureAny(named: 'maxCompletionTokens'),
        provider: any(named: 'provider'),
        impactCollector: any(named: 'impactCollector'),
      ),
    ).captured;
    expect(named, [null]);
  });
}
