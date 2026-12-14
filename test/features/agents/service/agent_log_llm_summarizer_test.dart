import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/features/agents/projection/compaction_summary.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai/benchmark/offline_request.dart';
import '../../ai/benchmark/request_prefix.dart';
import '../../ai_consumption/test_utils.dart';
import '../test_data/ai_config_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockCloudInferenceRepository inference;
  late List<OfflineRequest> requests;
  late List<String> prompts;
  late List<List<String>> scriptedOutputs;
  late bool cutNext;

  final provider = testInferenceProvider(apiKey: 'k-123');

  Stream<ChatStreamEvent> streamOf(
    List<String> parts, {
    bool cutOff = false,
  }) => Stream.fromIterable([
    if (cutOff)
      const ChatStreamEvent(
        id: 'cut',
        object: 'chat.completion.chunk',
        created: 0,
        choices: [
          ChatStreamChoice(
            index: 0,
            delta: ChatDelta(),
            finishReason: FinishReason.length,
          ),
        ],
      ),
    // An empty-choices chunk first — the collector must tolerate it.
    const ChatStreamEvent(
      id: 'keepalive',
      object: 'chat.completion.chunk',
      created: 0,
      choices: [],
    ),
    for (final part in parts)
      ChatStreamEvent(
        id: 'chunk',
        object: 'chat.completion.chunk',
        created: 0,
        choices: [
          ChatStreamChoice(
            index: 0,
            delta: ChatDelta(content: part),
          ),
        ],
      ),
  ]);

  setUp(() {
    inference = MockCloudInferenceRepository();
    requests = [];
    prompts = [];
    scriptedOutputs = [];
    cutNext = false;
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
      ),
    ).thenAnswer((invocation) {
      prompts.add(invocation.positionalArguments.first as String);
      final args = invocation.namedArguments;
      requests.add(
        OfflineRequest(
          messages: [
            ChatMessage.system(args[#systemMessage]! as String),
            ChatMessage.user(prompts.last),
          ],
          temperature: args[#temperature]! as double,
          maxOutput: args[#maxCompletionTokens] as int?,
        ),
      );
      final cut = cutNext;
      cutNext = false;
      return streamOf(scriptedOutputs.removeAt(0), cutOff: cut);
    });
  });

  AgentLogLlmSummarizer summarizer({int maxInputTokensPerCall = 12000}) =>
      AgentLogLlmSummarizer(
        inferenceRepository: inference,
        maxInputTokensPerCall: maxInputTokensPerCall,
      );

  RenderedSource src(String entryId, String text, {int day = 10}) =>
      RenderedSource(
        contentEntryId: entryId,
        sourceCreatedAt: DateTime.utc(2024, 3, day),
        content: {'entryType': 'text', 'text': text},
      );

  test(
    'a prior summary that cannot fit prevents a partial checkpoint',
    () async {
      scriptedOutputs = [
        ['must not run'],
      ];
      await expectLater(
        summarizer().summarize(
          sources: [src('new', 'keep the deadline')],
          priorSummary: 'x' * 500000,
          model: 'ministral-3b-2512',
          provider: provider.copyWith(
            inferenceProviderType: InferenceProviderType.mistral,
            baseUrl: 'https://api.mistral.ai/v1',
          ),
        ),
        throwsA(isA<ContextBudgetExceeded>()),
      );
      expect(prompts, isEmpty);
    },
  );

  test(
    'distills sources with the wake model + provider, oldest first',
    () async {
      scriptedOutputs = [
        ['Distilled', ' summary.'],
      ];
      final sources = [src('e1', 'first note'), src('e2', 'second note')];

      final result = await summarizer().summarize(
        sources: sources,
        model: 'models/test-flash',
        provider: provider,
      );

      expect(result, 'Distilled summary.');
      // The fold input is byte-identical to the prompt's own tail rendering.
      for (final source in sources) {
        expect(prompts.single, contains(renderCompactedSourceLine(source)));
      }
      expect(prompts.single, contains('(none yet)'));
      verify(
        () => inference.generate(
          any(),
          model: 'models/test-flash',
          temperature: any(named: 'temperature'),
          baseUrl: provider.baseUrl,
          apiKey: 'k-123',
          systemMessage: any(
            named: 'systemMessage',
            that: contains('working memory'),
          ),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: provider,
        ),
      ).called(1);
    },
  );

  test('folds the prior summary into the prompt (rolling)', () async {
    scriptedOutputs = [
      ['Updated.'],
    ];
    await summarizer().summarize(
      sources: [src('e1', 'note')],
      model: 'm',
      provider: provider,
      priorSummary: 'EARLIER WORK',
    );
    expect(prompts.single, contains('Running summary so far:\nEARLIER WORK'));
    expect(prompts.single, isNot(contains('(none yet)')));
  });

  test('one oversized transcript is folded in order with provenance', () async {
    scriptedOutputs = [
      for (var i = 0; i < 80; i++) ['updated'],
    ];
    await summarizer(maxInputTokensPerCall: 50).summarize(
      sources: [src('e1', 'first ${'雪' * 500} last')],
      model: 'm',
      provider: provider,
    );
    expect(prompts.length, greaterThan(1));
    expect(prompts.first, contains('first '));
    expect(prompts.first, isNot(contains(' last')));
    expect(prompts.last, contains(' last'));
    expect(prompts, everyElement(contains('id: e1')));
    expect(prompts.last, contains('Running summary so far:\nupdated'));
  });

  test('chunks an oversized fold set and rolls the summary through', () async {
    scriptedOutputs = [
      ['S1'],
      ['S2'],
    ];
    // Enough for either entry with its provenance, but not both.
    final result = await summarizer(maxInputTokensPerCall: 20).summarize(
      sources: [src('e1', 'alpha'), src('e2', 'beta', day: 11)],
      model: 'm',
      provider: provider,
    );

    expect(result, 'S2');
    expect(prompts, hasLength(2));
    expect(prompts.first, contains('alpha'));
    expect(prompts.first, isNot(contains('beta')));
    // The second call folds the first chunk's output as the running summary.
    expect(prompts.last, contains('Running summary so far:\nS1'));
    final first = requests.first.openAI();
    final pair = requests.last.openAI().compare(first, RequestPhase.fold);
    reportPrefix(PrefixScenario.fold, pair);
    expect(pair.firstChanged, RequestSection.messages);
    final system = pair.sections[RequestSection.system]!;
    expect(system.sharedBytes, system.bytes);
    expect(prompts.last, contains('beta'));
  });

  test(
    'automatic compaction records its owner and detailed token usage',
    () async {
      final attribution = AiInteractionCaptureTestBench.create()..register();
      addTearDown(attribution.unregister);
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
          impactCollector: any(named: 'impactCollector'),
        ),
      ).thenAnswer(
        (_) => Stream.fromIterable([
          const ChatStreamEvent(
            id: 'content',
            object: 'chat.completion.chunk',
            created: 0,
            choices: [
              ChatStreamChoice(
                index: 0,
                delta: ChatDelta(
                  content: 'Compacted memory',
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
        ]),
      );

      final result = await summarizer().summarize(
        sources: [src('e1', 'important note')],
        model: 'models/test-flash',
        provider: provider,
      );

      expect(result, 'Compacted memory');
      final start =
          verify(
                () => attribution.service.begin(captureAny()),
              ).captured.single
              as AiAttributionStart;
      expect(start.initiator.type, AiActorType.automation);
      expect(start.initiator.id, 'automation:agent-log-compaction');
      final event =
          verify(
                () => attribution.service.recordInteraction(
                  attributionId: any(named: 'attributionId'),
                  event: captureAny(named: 'event'),
                ),
              ).captured.single
              as AiConsumptionEvent;
      expect(event.inputTokens, 60);
      expect(event.outputTokens, 15);
      expect(event.cachedInputTokens, 10);
      expect(event.thoughtsTokens, 4);
      expect(event.totalTokens, 75);
    },
  );

  test('throws on an empty model response instead of erasing memory', () async {
    scriptedOutputs = [
      ['   '],
    ];
    expect(
      () => summarizer().summarize(
        sources: [src('e1', 'note')],
        model: 'm',
        provider: provider,
      ),
      throwsStateError,
    );
  });

  test('a summary the provider cut at its token limit is refused, not '
      'stored as the whole history', () async {
    scriptedOutputs = [
      ['The colony moved to the nor'],
    ];
    cutNext = true;

    await expectLater(
      summarizer().summarize(
        sources: [src('e1', 'note')],
        model: 'm',
        provider: provider,
        priorSummary: 'The colony moved to the north ridge.',
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('cut off'),
        ),
      ),
    );
  });

  test(
    'a fold that comes back at under half of what it was given has '
    'dropped history and is refused; an ordinary tightening is kept',
    () async {
      final prior = List.filled(100, 'fact').join(' ');
      scriptedOutputs = [
        [List.filled(49, 'fact').join(' ')],
      ];
      await expectLater(
        summarizer().summarize(
          sources: [src('e1', 'note')],
          model: 'm',
          provider: provider,
          priorSummary: prior,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'summary collapsed from 100 to 49 words',
          ),
        ),
      );

      final tighter = List.filled(50, 'fact').join(' ');
      scriptedOutputs = [
        [tighter],
      ];
      expect(
        await summarizer().summarize(
          sources: [src('e1', 'note')],
          model: 'm',
          provider: provider,
          priorSummary: prior,
        ),
        tighter,
      );
    },
  );

  test('a first summary has nothing to collapse from', () async {
    scriptedOutputs = [
      ['Short.'],
    ];

    expect(
      await summarizer().summarize(
        sources: [src('e1', List.filled(400, 'word').join(' '))],
        model: 'm',
        provider: provider,
      ),
      'Short.',
    );
  });

  test('the completion cap leaves a reasoning model room to think', () {
    expect(summarizer().maxSummaryTokens, 8000);
  });

  test('an empty fold set with no prior summary throws', () async {
    expect(
      () => summarizer().summarize(
        sources: const [],
        model: 'm',
        provider: provider,
      ),
      throwsStateError,
    );
    verifyNever(
      () => inference.generate(
        any(),
        model: any(named: 'model'),
        temperature: any(named: 'temperature'),
        baseUrl: any(named: 'baseUrl'),
        apiKey: any(named: 'apiKey'),
        systemMessage: any(named: 'systemMessage'),
        maxCompletionTokens: any(named: 'maxCompletionTokens'),
        provider: any(named: 'provider'),
      ),
    );
  });
}
