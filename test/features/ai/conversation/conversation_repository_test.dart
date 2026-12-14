import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_enums.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/chat_message_text.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai_consumption/test_utils.dart';

// ChatMessage is a sealed class and cannot be faked

class FakeChatCompletionMessageToolCall extends Fake implements ToolCall;

class FakeConversationManager extends Fake implements ConversationManager;

AiInteractionCaptureTestBench _registerInteractionCapture() {
  final bench = AiInteractionCaptureTestBench.create()..register();
  addTearDown(bench.unregister);
  return bench;
}

List<AiConsumptionEvent> _capturedEvents(
  AiInteractionCaptureTestBench bench,
) => verify(
  () => bench.service.recordInteraction(
    attributionId: any(named: 'attributionId'),
    event: captureAny(named: 'event'),
  ),
).captured.cast<AiConsumptionEvent>();

/// Shared 8-argument stub for `generateTextWithMessages`;
/// chain `.thenAnswer(...)` with the stream (or function) the test needs.
When<Stream<ChatStreamEvent>> _stubGenerateText(
  MockOllamaInferenceRepository mock,
) {
  return when(
    () => mock.generateTextWithMessages(
      messages: any(named: 'messages'),
      model: any(named: 'model'),
      provider: any(named: 'provider'),
      tools: any(named: 'tools'),
      temperature: any(named: 'temperature'),
      thoughtSignatures: any(named: 'thoughtSignatures'),
      signatureCollector: any(named: 'signatureCollector'),
      turnIndex: any(named: 'turnIndex'),
      impactCollector: any(named: 'impactCollector'),
    ),
  );
}

/// A strategy that keeps the default for everything it may.
class _PlainStrategy extends ConversationStrategy {
  @override
  Future<ConversationAction> processToolCalls({
    required List<ToolCall> toolCalls,
    required ConversationManager manager,
  }) async => ConversationAction.complete;

  @override
  bool shouldContinue(ConversationManager manager) => false;

  @override
  String? getContinuationPrompt(ConversationManager manager) => null;
}

/// A strategy that records what it is told the model has written.
class _WatchingStrategy extends _PlainStrategy {
  new(this.seen);

  final List<String> seen;

  @override
  void onContent(String content) => seen.add(content);
}

ChatStreamEvent _deltaResponse(
  ChatDelta delta,
) => ChatStreamEvent(
  id: 'loop-response',
  choices: [ChatStreamChoice(index: 0, delta: delta)],
  object: 'chat.completion.chunk',
  created: 1710500000,
);

ChatStreamEvent _contentResponse(String content) =>
    _deltaResponse(ChatDelta(content: content));

/// [count] complete tool calls in one delta without ids, indexed by position
/// as openai_dart fills a missing index: Gemini's style for two or more, one
/// OpenAI-style call without an id for one. Either way the repository
/// synthesizes the ids.
ChatStreamEvent _idlessToolCallsResponse(int count) => _deltaResponse(
  ChatDelta(
    toolCalls: [
      for (var i = 0; i < count; i++)
        ToolCallDelta(
          index: i,
          type: 'function',
          function: FunctionCallDelta(
            name: 'tool_$i',
            arguments: '{"n":$i}',
          ),
        ),
    ],
  ),
);

/// The history of a send whose one tool round nobody ran (no strategy, or
/// one that did not answer): the user turn, the assistant's [calls] as
/// (id, name, arguments), and one [unansweredToolCallResult] per call.
void _expectToolRoundNotRun(
  ConversationManager? manager,
  List<(String, String, String)> calls,
) {
  final messages = manager!.messages;
  expect(messages.map((m) => m.role), [
    'user',
    'assistant',
    for (final _ in calls) 'tool',
  ]);
  expect(
    (messages[1] as AssistantMessage).toolCalls?.map(
      (c) => (c.id, c.function.name, c.function.arguments),
    ),
    calls,
  );
  expect(
    messages
        .skip(2)
        .map((m) => (m is ToolMessage ? (m.toolCallId, m.content) : null)),
    [for (final call in calls) (call.$1, unansweredToolCallResult)],
  );
}

/// What a strict provider rejects in a request's history: the request-time
/// invariants of `specs/tla/ConversationLoop.tla` (`OpensWithUserTurn`,
/// `NoOrphanResult`, `EveryCallAnswered`).
List<String> _protocolFaults(List<ChatMessage> messages) {
  final faults = <String>[];
  final turns = messages.where((message) => message.role != 'system').toList();
  if (turns.isNotEmpty && turns.first.role != 'user') {
    faults.add('opens with ${turns.first.role}');
  }
  var roundIds = <String>{};
  var open = <String>{};
  for (final message in turns) {
    final result = (message is ToolMessage ? message.toolCallId : null);
    if (result != null) {
      if (!roundIds.contains(result)) faults.add('orphan result $result');
      open.remove(result);
      continue;
    }
    if (open.isNotEmpty) faults.add('unanswered $open');
    roundIds = {
      ...?(message is AssistantMessage ? message.toolCalls : null)?.map(
        (call) => call.id,
      ),
    };
    open = {...roundIds};
  }
  if (open.isNotEmpty) faults.add('unanswered $open');
  return faults;
}

/// One adversarial wake: the model calls `callsPerRound[r]` tools in round r
/// (cycling), and the strategy answers every call and always continues, like
/// a task agent that never calls `update_report`. The provider fails every
/// request past [requestCap], so a loop without a working limit ends too.
Future<({List<List<ChatMessage>> requests, List<String> ids})>
_runAdversarialWake({
  required ConversationRepository repository,
  required AiConfigInferenceProvider provider,
  required int maxTurns,
  required List<int> callsPerRound,
  int requestCap = 60,
}) async {
  final requests = <List<ChatMessage>>[];
  final ids = <String>[];
  final inference = MockOllamaInferenceRepository();
  final strategy = MockConversationStrategy();
  _stubGenerateText(inference).thenAnswer((invocation) {
    requests.add(
      invocation.namedArguments[#messages] as List<ChatMessage>,
    );
    if (requests.length > requestCap) {
      return Stream.error(StateError('runaway loop'));
    }
    return Stream.value(
      _idlessToolCallsResponse(
        callsPerRound[(requests.length - 1) % callsPerRound.length],
      ),
    );
  });
  when(
    () => strategy.processToolCalls(
      toolCalls: any(named: 'toolCalls'),
      manager: any(named: 'manager'),
    ),
  ).thenAnswer((invocation) async {
    final manager = invocation.namedArguments[#manager] as ConversationManager;
    for (final call
        in invocation.namedArguments[#toolCalls] as List<ToolCall>) {
      ids.add(call.id);
      manager.addToolResponse(toolCallId: call.id, response: 'ok');
    }
    return ConversationAction.continueConversation;
  });
  when(() => strategy.getContinuationPrompt(any())).thenReturn('Continue.');

  await repository.sendMessage(
    conversationId: repository.createConversation(
      systemMessage: 'system',
      maxTurns: maxTurns,
    ),
    message: 'wake',
    model: 'test-model',
    provider: provider,
    inferenceRepo: inference,
    strategy: strategy,
  );
  return (requests: requests, ids: ids);
}

void main() {
  late ProviderContainer container;
  late ConversationRepository repository;
  late MockOllamaInferenceRepository mockOllamaRepo;
  late MockConversationStrategy mockStrategy;
  late MockDomainLogger mockLogger;

  setUpAll(() {
    registerAllFallbackValues();
    // registerFallbackValue(FakeChatCompletionMessage()); // Not needed as ChatMessage is sealed
    registerFallbackValue(FakeChatCompletionMessageToolCall());
    registerFallbackValue(FakeAiConfigInferenceProvider());
    registerFallbackValue(FakeConversationManager());
    registerFallbackValue(ThoughtSignatureCollector());
    registerFallbackValue(<String, String>{});
    registerFallbackValue(fallbackAiConsumptionEvent);
  });

  setUp(() {
    mockLogger = MockDomainLogger();
    container = ProviderContainer(
      overrides: [domainLoggerProvider.overrideWithValue(mockLogger)],
    );
    repository = container.read(conversationRepositoryProvider.notifier);
    mockOllamaRepo = MockOllamaInferenceRepository();
    mockStrategy = MockConversationStrategy();
  });

  tearDown(() {
    container.dispose();
  });

  group('ConversationRepository', () {
    test('createConversation creates new conversation with unique ID', () {
      final id1 = repository.createConversation();
      final id2 = repository.createConversation();

      expect(id1, isNotEmpty);
      expect(id2, isNotEmpty);
      expect(id1, isNot(equals(id2)));

      final manager1 = repository.getConversation(id1);
      final manager2 = repository.getConversation(id2);

      expect(manager1, isNotNull);
      expect(manager2, isNotNull);
      expect(manager1, isNot(equals(manager2)));
    });

    test('createConversation with system message', () {
      const systemMessage = 'You are a helpful assistant';
      final id = repository.createConversation(systemMessage: systemMessage);
      final manager = repository.getConversation(id);

      expect(manager, isNotNull);
      expect(manager!.messages.length, 1);
      expect(manager.messages.first.role, 'system');
      expect(manager.messages.first.text, systemMessage);
    });

    test('createConversation with custom maxTurns', () {
      final id = repository.createConversation(maxTurns: 5);
      final manager = repository.getConversation(id);

      expect(manager, isNotNull);
      expect(manager!.maxTurns, 5);
    });

    test('getConversation returns null for non-existent ID', () {
      final manager = repository.getConversation('non-existent');
      expect(manager, isNull);
    });

    test('deleteConversation removes conversation', () {
      final id = repository.createConversation();
      var manager = repository.getConversation(id);
      expect(manager, isNotNull);

      repository.deleteConversation(id);
      manager = repository.getConversation(id);
      expect(manager, isNull);
    });

    test('dispose cleans up all conversations', () {
      // Create conversations
      final ids = <String>[];
      for (var i = 0; i < 3; i++) {
        ids.add(repository.createConversation());
      }

      // Dispose container (which calls repository's dispose)
      container.dispose();

      // Create new container
      container = ProviderContainer();
      repository = container.read(conversationRepositoryProvider.notifier);

      // Check all conversations are gone by trying to get each one
      for (final id in ids) {
        expect(repository.getConversation(id), isNull);
      }
    });

    group('sendMessage', () {
      late String conversationId;
      late AiConfigInferenceProvider provider;

      setUp(() {
        conversationId = repository.createConversation();
        provider = AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test Provider',
          baseUrl: 'http://localhost:11434',
          apiKey: '',
          createdAt: DateTime(2024, 3, 15, 10, 30),
          inferenceProviderType: InferenceProviderType.ollama,
        );
      });

      const smallModel = 'ministral-3b-2512';
      AiConfigInferenceProvider mistral() => provider.copyWith(
        inferenceProviderType: InferenceProviderType.mistral,
        baseUrl: 'https://api.mistral.ai/v1',
      );

      test('accepts the exact limit but rejects an extra token and a larger retry schema', () async {
        const inputLimit = 131072 - 16384 - 13108;
        String request(int delta) {
          const prefix = 'Retain this correction. ';
          final size = estimateConversationInput(
            messages: [ChatMessage.user(prefix)],
            tools: null,
            toolChoice: null,
            signatures: const {},
          );
          return prefix + 'x' * (4 * (inputLimit - size + delta));
        }

        var dispatched = 0;
        _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
          dispatched++;
          return Stream.value(_contentResponse('ok'));
        });
        for (final delta in [-1, 0, 1]) {
          final id = repository.createConversation();
          await repository.sendMessage(
            conversationId: id,
            message: request(delta),
            model: smallModel,
            provider: mistral(),
            inferenceRepo: mockOllamaRepo,
          );
          expect(
            repository.getConversation(id)!.lastError,
            delta > 0 ? isNotNull : isNull,
          );
        }
        expect(dispatched, 2);
        await expectLater(
          repository.sendMessage(
            conversationId: conversationId,
            message: request(-1),
            model: smallModel,
            provider: mistral(),
            inferenceRepo: mockOllamaRepo,
            turnBudget: 1,
            rethrowInferenceErrors: true,
            toolChoice: ToolChoice.function('write'),
            tools: const [
              Tool(
                type: 'function',
                function: FunctionDefinition(name: 'write'),
              ),
            ],
          ),
          throwsA(isA<ContextBudgetExceeded>()),
        );
        expect(dispatched, 2);
      });

      test('passes an explicit reserve only on verified routes', () async {
        final cloud = MockCloudInferenceRepository();
        final capped = CloudInferenceWrapper(
          cloudRepository: cloud,
          completionLimit: 3072,
        );
        final caps = <int?>[];
        when(
          () => cloud.generateWithMessages(
            messages: any(named: 'messages'),
            model: any(named: 'model'),
            temperature: any(named: 'temperature'),
            provider: any(named: 'provider'),
            maxCompletionTokens: any(named: 'maxCompletionTokens'),
            thoughtSignatures: any(named: 'thoughtSignatures'),
            signatureCollector: any(named: 'signatureCollector'),
            turnIndex: any(named: 'turnIndex'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).thenAnswer((invocation) {
          caps.add(invocation.namedArguments[#maxCompletionTokens] as int?);
          return Stream.value(_contentResponse('ok'));
        });
        for (final route in [mistral(), provider]) {
          await repository.sendMessage(
            conversationId: conversationId,
            message: 'check',
            model: smallModel,
            provider: route,
            inferenceRepo: capped,
          );
        }
        expect(caps, [3072, null]);
      });

      test('the resolved completion allowance changes admission', () async {
        final cloud = MockCloudInferenceRepository();
        final capped = CloudInferenceWrapper(
          cloudRepository: cloud,
          completionLimit: 120000,
        );
        final result = await repository.sendMessage(
          conversationId: conversationId,
          message: 'do not dispatch',
          model: smallModel,
          provider: mistral(),
          inferenceRepo: capped,
        );
        expect(result, const InferenceUsage.skipped());
        expect(
          repository.getConversation(conversationId)!.lastError,
          contains('reserve=120000'),
        );
        verifyZeroInteractions(cloud);
      });

      test(
        'an unverified endpoint with the same model ID stays observation-only',
        () async {
          _stubGenerateText(mockOllamaRepo)
              .thenAnswer((_) => Stream.value(_contentResponse('ok')));
          await repository.sendMessage(
            conversationId: conversationId,
            message: 'x' * 530000,
            model: smallModel,
            provider: mistral().copyWith(baseUrl: 'http://localhost:9000'),
            inferenceRepo: mockOllamaRepo,
          );
          expect(
            repository.getConversation(conversationId)!.messages.last.text,
            'ok',
          );
        },
      );

      test(
        'refuses oversized input before dispatch even without logging',
        () async {
          when(() => mockLogger.enabledDomains).thenReturn({});
          var dispatched = false;
          _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
            dispatched = true;
            return Stream.value(_contentResponse('unexpected'));
          });
          final usage = await repository.sendMessage(
            conversationId: conversationId,
            message: 'Keep approval pending. ${'x' * 530000}',
            model: smallModel,
            provider: mistral(),
            inferenceRepo: mockOllamaRepo,
          );
          expect(dispatched, isFalse);
          expect(usage, const InferenceUsage.skipped());
          final manager = repository.getConversation(conversationId)!;
          expect(manager.lastError, contains('131072'));
          expect(manager.lastError, isNot(contains('approval')));
          expect(
            manager.messages.single.text,
            startsWith('Keep approval pending.'),
          );
        },
      );

      test(
        'a refused continuation closes standalone attribution before rethrow',
        () async {
          final bench = _registerInteractionCapture();
          _stubGenerateText(mockOllamaRepo)
              .thenAnswer((_) => Stream.value(_idlessToolCallsResponse(1)));
          when(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          ).thenAnswer((invocation) async {
            final manager =
                invocation.namedArguments[#manager] as ConversationManager;
            final calls =
                invocation.namedArguments[#toolCalls] as List<ToolCall>;
            manager.addToolResponse(
              toolCallId: calls.single.id,
              response: 'ok',
            );
            return ConversationAction.continueConversation;
          });
          when(() => mockStrategy.getContinuationPrompt(any()))
              .thenReturn('x' * 480000);
          await expectLater(
            repository.sendMessage(
              conversationId: conversationId,
              message: 'Keep my correction',
              model: smallModel,
              provider: mistral(),
              inferenceRepo: mockOllamaRepo,
              strategy: mockStrategy,
              rethrowInferenceErrors: true,
            ),
            throwsA(isA<ContextBudgetExceeded>()),
          );
          expect(_capturedEvents(bench), hasLength(1));
          verify(
            () => bench.service.prepareCompletion(
              attributionId: any(named: 'attributionId'),
              outputs: const [],
              status: AiWorkStatus.partial,
              errorCode: 'context_budget_exceeded',
            ),
          ).called(1);
          verify(() => bench.service.finalize(any())).called(1);
        },
      );

      test(
        'rechecks tool results, keeps pairs and counts only dispatched usage',
        () async {
          var requests = 0;
          _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
            if (++requests > 1) {
              return Stream.value(_contentResponse('unexpected'));
            }
            return Stream.value(
              _idlessToolCallsResponse(1).copyWith(
                usage: const Usage(
                  promptTokens: 140,
                  completionTokens: 12,
                  totalTokens: 152,
                ),
              ),
            );
          });
          when(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          ).thenAnswer((invocation) async {
            final manager =
                invocation.namedArguments[#manager] as ConversationManager;
            final calls =
                invocation.namedArguments[#toolCalls] as List<ToolCall>;
            expect(remainingToolTokens, greaterThan(90000));
            manager.addToolResponse(
              toolCallId: calls.single.id,
              response: 'x' * 480000,
            );
            return ConversationAction.continueConversation;
          });
          when(() => mockStrategy.getContinuationPrompt(any()))
              .thenReturn('Continue');
          final usage = await repository.sendMessage(
            conversationId: conversationId,
            message: 'Keep the deadline',
            model: smallModel,
            provider: mistral(),
            inferenceRepo: mockOllamaRepo,
            strategy: mockStrategy,
          );
          expect(requests, 1);
          expect(usage?.inputTokens, 140);
          expect(usage?.outputTokens, 12);
          final manager = repository.getConversation(conversationId)!;
          expect(manager.lastError, contains('131072'));
          expect(_protocolFaults(manager.messages), isEmpty);
          expect(manager.messages.map((m) => m.role), [
            'user',
            'assistant',
            'tool',
            'user',
          ]);
        },
      );

      test(
        'a known route logs numeric headroom without exposing content',
        () async {
          when(() => mockLogger.enabledDomains).thenReturn({LogDomain.ai});
          _stubGenerateText(mockOllamaRepo)
              .thenAnswer((_) => Stream.value(_contentResponse('ok')));
          await repository.sendMessage(
            conversationId: conversationId,
            message: 'private correction',
            model: smallModel,
            provider: mistral(),
            inferenceRepo: mockOllamaRepo,
          );
          final line =
              verify(
                    () => mockLogger.log(
                      LogDomain.ai,
                      captureAny(that: contains('estimatedInput=')),
                      subDomain: any(named: 'subDomain'),
                    ),
                  ).captured.single
                  as String;
          expect(line, contains('capacity=131072'));
          expect(line, contains('reserve=16384'));
          expect(line, matches(RegExp(r'remaining=\d+')));
          expect(line, isNot(contains('private correction')));
        },
      );

      test('throws error for non-existent conversation', () async {
        expect(
          () => repository.sendMessage(
            conversationId: 'non-existent',
            message: 'Hello',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
          ),
          throwsArgumentError,
        );
      });

      test('adds user message and gets response', () async {
        when(() => mockLogger.enabledDomains).thenReturn({LogDomain.ai});
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'test-response',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    content: 'Hello, human!',
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        // Start sendMessage in background
        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Hello, AI!',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        final manager = repository.getConversation(conversationId)!;
        expect(manager.messages.length, 2);
        expect(manager.messages[0].role, 'user');
        expect(manager.messages[1].role, 'assistant');
        final diagnostic =
            verify(
                  () => mockLogger.log(
                    LogDomain.ai,
                    captureAny(that: contains('estimatedInput=')),
                    subDomain: any(named: 'subDomain'),
                  ),
                ).captured.single
                as String;
        expect(diagnostic, contains('capacity=unknown'));
        expect(diagnostic, isNot(contains('Hello')));
        expect(manager.messages[1].text, 'Hello, human!');
      });

      test('the strategy is told what the model has written so far, each '
          'time more arrives', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            _contentResponse('Hello'),
            _contentResponse(', human'),
            _contentResponse('!'),
          ]),
        );
        final seen = <String>[];
        final watching = _WatchingStrategy(seen);

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Hello, AI!',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: watching,
        );

        expect(seen, ['Hello', 'Hello, human', 'Hello, human!']);
        // A strategy that does not watch is simply not told.
        expect(() => _PlainStrategy().onContent('Hello'), returnsNormally);
      });

      test('forces temperature 1.0 for OpenAI providers', () async {
        final openAiProvider = AiConfigInferenceProvider(
          id: 'openai-provider',
          name: 'OpenAI',
          baseUrl: 'https://api.openai.com/v1',
          apiKey: 'key',
          createdAt: DateTime(2024, 3, 15, 10, 30),
          inferenceProviderType: InferenceProviderType.openAi,
        );
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'r',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'ok'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Hello',
          model: 'gpt-5',
          provider: openAiProvider,
          inferenceRepo: mockOllamaRepo,
          temperature: 0.2,
        );

        final captured = verify(
          () => mockOllamaRepo.generateTextWithMessages(
            messages: any(named: 'messages'),
            model: any(named: 'model'),
            provider: any(named: 'provider'),
            tools: any(named: 'tools'),
            temperature: captureAny(named: 'temperature'),
            thoughtSignatures: any(named: 'thoughtSignatures'),
            signatureCollector: any(named: 'signatureCollector'),
            turnIndex: any(named: 'turnIndex'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).captured;
        expect(captured.single, 1.0);
      });

      test(
        'passes the caller temperature through for non-OpenAI providers',
        () async {
          _stubGenerateText(mockOllamaRepo).thenAnswer(
            (_) => Stream.fromIterable([
              const ChatStreamEvent(
                id: 'r',
                choices: [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(content: 'ok'),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            ]),
          );

          await repository.sendMessage(
            conversationId: conversationId,
            message: 'Hello',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            temperature: 0.2,
          );

          final captured = verify(
            () => mockOllamaRepo.generateTextWithMessages(
              messages: any(named: 'messages'),
              model: any(named: 'model'),
              provider: any(named: 'provider'),
              tools: any(named: 'tools'),
              temperature: captureAny(named: 'temperature'),
              thoughtSignatures: any(named: 'thoughtSignatures'),
              signatureCollector: any(named: 'signatureCollector'),
              turnIndex: any(named: 'turnIndex'),
              impactCollector: any(named: 'impactCollector'),
            ),
          ).captured;
          expect(captured.single, 0.2);
        },
      );

      test('forwards toolChoice to generateTextWithMessages', () async {
        const toolChoice = ToolChoiceFunction(name: 'update_report');

        when(
          () => mockOllamaRepo.generateTextWithMessages(
            messages: any(named: 'messages'),
            model: any(named: 'model'),
            provider: any(named: 'provider'),
            tools: any(named: 'tools'),
            toolChoice: any(named: 'toolChoice'),
            temperature: any(named: 'temperature'),
            thoughtSignatures: any(named: 'thoughtSignatures'),
            signatureCollector: any(named: 'signatureCollector'),
            turnIndex: any(named: 'turnIndex'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'r',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'done'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Force the report',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          toolChoice: toolChoice,
        );

        final captured = verify(
          () => mockOllamaRepo.generateTextWithMessages(
            messages: any(named: 'messages'),
            model: any(named: 'model'),
            provider: any(named: 'provider'),
            tools: any(named: 'tools'),
            toolChoice: captureAny(named: 'toolChoice'),
            temperature: any(named: 'temperature'),
            thoughtSignatures: any(named: 'thoughtSignatures'),
            signatureCollector: any(named: 'signatureCollector'),
            turnIndex: any(named: 'turnIndex'),
            impactCollector: any(named: 'impactCollector'),
          ),
        ).captured;
        expect(captured.single, toolChoice);
      });

      test(
        'strips <think> blocks from assistant content before persisting',
        () async {
          final streamController = StreamController<ChatStreamEvent>();

          _stubGenerateText(
            mockOllamaRepo,
          ).thenAnswer((_) => streamController.stream);

          final sendFuture = repository.sendMessage(
            conversationId: conversationId,
            message: 'Why is the sky blue?',
            model: 'gemma4:e4b',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
          );

          // Stream chunks the way Ollama emits thinking + content:
          // `<think>...</think>` interleaved with the visible answer.
          for (final chunk in const [
            '<think>',
            'private reasoning the user must never see again',
            '</think>',
            'The sky is blue because of Rayleigh scattering.',
          ]) {
            streamController.add(
              ChatStreamEvent(
                id: 'chunk',
                choices: [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(content: chunk),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            );
          }
          await streamController.close();
          await sendFuture;

          final manager = repository.getConversation(conversationId)!;
          final assistantContent = manager.messages.last.text;
          expect(assistantContent, isNotNull);
          expect(assistantContent, isNot(contains('<think>')));
          expect(assistantContent, isNot(contains('</think>')));
          expect(assistantContent, isNot(contains('private reasoning')));
          expect(
            assistantContent,
            equals('The sky is blue because of Rayleigh scattering.'),
          );
        },
      );

      test('drops assistant content that is only a <think> block', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'chunk',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    content: '<think>private reasoning</think>',
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Think only',
          model: 'gemma4:e4b',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        final manager = repository.getConversation(conversationId)!;
        // The assistant turn is still recorded so turn accounting stays
        // accurate, but its persisted content is null instead of a stale
        // `<think>` payload.
        expect(manager.messages.last.role, 'assistant');
        expect(manager.messages.last.text, isNull);
      });

      test('handles tool calls', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'test-response',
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
                          name: 'test_function',
                          arguments: '{"arg": "value"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        // Start sendMessage
        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Call a function',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        final manager = repository.getConversation(conversationId)!;
        _expectToolRoundNotRun(manager, [
          ('tool-1', 'test_function', '{"arg": "value"}'),
        ]);
      });

      test('handles strategy with continue action', () async {
        final streamController = StreamController<ChatStreamEvent>();

        _stubGenerateText(
          mockOllamaRepo,
        ).thenAnswer((_) => streamController.stream);

        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((_) async => ConversationAction.continueConversation);

        when(
          () => mockStrategy.getContinuationPrompt(any()),
        ).thenReturn('Continue processing');

        // Start sendMessage
        final sendFuture = repository.sendMessage(
          conversationId: conversationId,
          message: 'Process with strategy',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        // First response with tool call
        streamController
          ..add(
            const ChatStreamEvent(
              id: 'test-response-1',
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
                          name: 'test_function',
                          arguments: '{"arg": "value"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          )
          // Second response after continuation
          ..add(
            const ChatStreamEvent(
              id: 'test-response-2',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    content: 'Final response',
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );

        await streamController.close();
        await sendFuture;

        verify(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).called(1);
        verify(() => mockStrategy.getContinuationPrompt(any())).called(1);
      });

      test('an aborted agent wake stops before the next paid turn', () async {
        // The strategy would keep the conversation going for every turn the
        // manager allows. Once the surrounding wake is aborted — cancelled,
        // paused or timed out — no further model call may be made.
        var modelCalls = 0;
        _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
          modelCalls++;
          return Stream.value(
            ChatStreamEvent(
              id: 'turn-$modelCalls',
              choices: const [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    toolCalls: [
                      ToolCallDelta(
                        index: 0,
                        id: 'tool-1',
                        type: 'function',
                        function: FunctionCallDelta(
                          name: 'test_function',
                          arguments: '{}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );
        });
        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((_) async => ConversationAction.continueConversation);
        when(
          () => mockStrategy.getContinuationPrompt(any()),
        ).thenReturn('Continue');

        await runZoned(
          () => repository.sendMessage(
            conversationId: conversationId,
            message: 'Analyse',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            strategy: mockStrategy,
          ),
          // The wake is aborted while the first turn runs.
          zoneValues: {agentWakeAbortedZoneKey: () => modelCalls >= 1},
        );

        expect(modelCalls, 1);
      });

      test(
        'an abort mid-turn leaves a hanging stream and runs none of its '
        'half-streamed tool calls',
        () async {
          // The provider streams a tool call and then never closes — the
          // hung inference the stop button exists for.
          final streamController = StreamController<ChatStreamEvent>();
          var streamCancelled = false;
          streamController.onCancel = () => streamCancelled = true;
          _stubGenerateText(
            mockOllamaRepo,
          ).thenAnswer((_) => streamController.stream);
          var aborted = false;

          final sendFuture = runZoned(
            () => repository.sendMessage(
              conversationId: conversationId,
              message: 'Analyse',
              model: 'test-model',
              provider: provider,
              inferenceRepo: mockOllamaRepo,
              strategy: mockStrategy,
            ),
            zoneValues: {agentWakeAbortedZoneKey: () => aborted},
          );

          ChatStreamChoice toolCallChoice(String args) => ChatStreamChoice(
            index: 0,
            delta: ChatDelta(
              toolCalls: [
                ToolCallDelta(
                  index: 0,
                  id: 'tool-1',
                  type: 'function',
                  function: FunctionCallDelta(
                    name: 'test_function',
                    arguments: args,
                  ),
                ),
              ],
            ),
          );
          streamController.add(
            ChatStreamEvent(
              id: 'chunk-1',
              choices: [toolCallChoice('{"arg": ')],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );
          await pumpEventQueue();
          aborted = true;
          streamController.add(
            ChatStreamEvent(
              id: 'chunk-2',
              choices: [toolCallChoice('"value"}')],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );

          // Returns although the provider stream is still open.
          await sendFuture;

          expect(streamCancelled, isTrue);
          expect(streamController.isClosed, isFalse);
          verifyNever(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          );
          await streamController.close();
        },
      );

      test(
        'a stop after the last chunk but before the stream closes still runs '
        "none of the turn's tool calls",
        () async {
          final streamController = StreamController<ChatStreamEvent>();
          _stubGenerateText(
            mockOllamaRepo,
          ).thenAnswer((_) => streamController.stream);
          var aborted = false;

          final sendFuture = runZoned(
            () => repository.sendMessage(
              conversationId: conversationId,
              message: 'Analyse',
              model: 'test-model',
              provider: provider,
              inferenceRepo: mockOllamaRepo,
              strategy: mockStrategy,
            ),
            zoneValues: {agentWakeAbortedZoneKey: () => aborted},
          );

          // The whole tool call arrives, then the stop, then the close — so
          // the per-chunk check never sees the abort.
          streamController.add(
            const ChatStreamEvent(
              id: 'chunk-1',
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
                          name: 'test_function',
                          arguments: '{"arg": "value"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );
          await pumpEventQueue();
          aborted = true;
          await streamController.close();
          await sendFuture;

          verifyNever(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          );
        },
      );

      test('handles strategy with complete action', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'test-response',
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
                          name: 'test_function',
                          arguments: '{"arg": "value"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((_) async => ConversationAction.complete);

        // Start sendMessage
        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Process and complete',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        verify(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).called(1);
        verifyNever(() => mockStrategy.getContinuationPrompt(any()));
      });

      for (final reason in ['turn limit', 'aborted wake', 'unmeasured call']) {
        test('retry accounting after $reason', () async {
          final id = repository.createConversation(maxTurns: 2);
          var requests = 0;
          _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
            requests++;
            return Stream.value(
              ChatStreamEvent(
                id: 'response-$requests',
                created: 1,
                choices: const [
                  ChatStreamChoice(index: 0, delta: ChatDelta(content: 'Done')),
                ],
                usage: requests == 1
                    ? const Usage(
                        promptTokens: 100,
                        completionTokens: 5,
                        totalTokens: 105,
                        promptTokensDetails: PromptTokensDetails(
                          cachedTokens: 10,
                        ),
                      )
                    : null,
              ),
            );
          });
          Future<InferenceUsage?> send({int? turnBudget}) =>
              repository.sendMessage(
                conversationId: id,
                message: 'Report',
                model: 'test-model',
                provider: provider,
                inferenceRepo: mockOllamaRepo,
                turnBudget: turnBudget,
              );

          final first = await send();
          final retry = await runZoned(
            () => send(turnBudget: reason == 'turn limit' ? null : 1),
            zoneValues: {
              agentWakeAbortedZoneKey: () => reason == 'aborted wake',
            },
          );
          final total = InferenceUsage.sumCalls([first, retry]);
          final dispatched = reason == 'unmeasured call';
          expect(requests, dispatched ? 2 : 1);
          expect(total?.inputTokens, 100);
          expect(total?.outputTokens, 5);
          expect(total?.cachedInputTokens, dispatched ? null : 10);
        });
      }

      test('handles maximum turns limit', () async {
        // Create conversation with low turn limit
        conversationId = repository.createConversation(maxTurns: 2);

        // Mock all three stream responses upfront
        var callCount = 0;
        _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
          callCount++;
          return Stream.value(
            ChatStreamEvent(
              id: 'response-$callCount',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    content: 'Response $callCount',
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );
        });

        // Send three messages
        await repository.sendMessage(
          conversationId: conversationId,
          message: 'First message',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Second message',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        // Third message - check if it even processes
        final manager = repository.getConversation(conversationId)!;

        // After 2 turns, canContinue should be false
        expect(manager.canContinue(), false);

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Third message',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        // Verify that we're at the turn limit (user message may have been added)
        expect(manager.turnCount, lessThanOrEqualTo(3));
        expect(manager.canContinue(), false);
        expect(manager.lastError, 'Maximum conversation turns reached');

        // Verify that the conversation has the expected number of messages
        // 2 turns = 4 messages (2 user + 2 assistant) + possibly 1 more user message
        expect(manager.messages.length, lessThanOrEqualTo(5));
      });

      test(
        'a send with its own turn budget runs after an earlier send used '
        'every turn, and stops at that budget',
        () async {
          conversationId = repository.createConversation(maxTurns: 3);
          var requests = 0;
          _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
            requests++;
            return Stream.value(_idlessToolCallsResponse(1));
          });
          // Like a task agent that never calls `update_report`.
          when(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          ).thenAnswer((invocation) async {
            final manager =
                invocation.namedArguments[#manager] as ConversationManager;
            for (final call
                in invocation.namedArguments[#toolCalls] as List<ToolCall>) {
              manager.addToolResponse(toolCallId: call.id, response: 'ok');
            }
            return ConversationAction.continueConversation;
          });
          when(
            () => mockStrategy.getContinuationPrompt(any()),
          ).thenReturn('Continue.');
          Future<void> send(String message, {int? turnBudget}) =>
              repository.sendMessage(
                conversationId: conversationId,
                message: message,
                model: 'test-model',
                provider: provider,
                inferenceRepo: mockOllamaRepo,
                strategy: mockStrategy,
                turnBudget: turnBudget,
              );

          await send('wake');
          expect(requests, 2);

          // The conversation's turns are used up: a plain send is refused.
          await send('retry');
          expect(requests, 2);
          expect(
            repository.getConversation(conversationId)!.lastError,
            'Maximum conversation turns reached',
          );

          // One with its own budget still runs, and only that far.
          await send('forced retry', turnBudget: 1);
          expect(requests, 3);
        },
      );

      test('handles errors during API call', () async {
        // Use the shared 8-argument stub so the matcher includes `turnIndex`
        // (which `sendMessage` always supplies). An inline stub that omits
        // `turnIndex` would fail to match the real call, so the resulting
        // error would come from an unmatched mock rather than the thrown
        // exception under test.
        // The body a provider error can carry, which may echo the
        // conversation: it must never reach the log.
        _stubGenerateText(
          mockOllamaRepo,
        ).thenThrow(Exception('API Error: echoed user text'));

        final manager = repository.getConversation(conversationId)!;

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'This will fail',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        expect(manager.lastError, contains('API Error'));
        final logged = verify(
          () => mockLogger.error(
            LogDomain.ai,
            captureAny(),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'ConversationRepository',
            message: 'Error during conversation turn',
            errorType: any(named: 'errorType', that: isNotNull),
          ),
        ).captured.single;
        expect(logged.toString(), isNot(contains('echoed user text')));
        expect(logged, '_Exception');
      });

      test(
        'handles tool call arguments accumulation with StringBuffer',
        () async {
          final streamController = StreamController<ChatStreamEvent>();

          _stubGenerateText(
            mockOllamaRepo,
          ).thenAnswer((_) => streamController.stream);

          final sendFuture = repository.sendMessage(
            conversationId: conversationId,
            message: 'Accumulate tool args',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            tools: [
              const Tool(
                type: 'function',
                function: FunctionDefinition(
                  name: 'test_function',
                  description: 'A test function',
                ),
              ),
            ],
          );

          // First chunk with tool call name and partial arguments
          streamController
            ..add(
              const ChatStreamEvent(
                id: 'test-response',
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
                            name: 'test_function',
                            arguments: '{"arg',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            )
            // Second chunk with more arguments
            ..add(
              const ChatStreamEvent(
                id: 'test-response',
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
                            arguments: '": "value"}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            );

          await streamController.close();
          await sendFuture;

          // The fragments reassemble into one call with its complete JSON.
          _expectToolRoundNotRun(repository.getConversation(conversationId), [
            ('tool-1', 'test_function', '{"arg": "value"}'),
          ]);
        },
      );

      test('handles split UTF-8 characters in tool call arguments', () async {
        final streamController = StreamController<ChatStreamEvent>();

        _stubGenerateText(
          mockOllamaRepo,
        ).thenAnswer((_) => streamController.stream);

        final sendFuture = repository.sendMessage(
          conversationId: conversationId,
          message: 'Test UTF-8 splitting',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        // First chunk ending mid-UTF8 character (emoji 😀 = F0 9F 98 80)
        streamController
          ..add(
            const ChatStreamEvent(
              id: 'test-response',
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
                          name: 'test_function',
                          arguments: '{"emoji": "',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          )
          // Second chunk with emoji and rest
          ..add(
            const ChatStreamEvent(
              id: 'test-response',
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
                          arguments: '😀"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );

        await streamController.close();
        await sendFuture;

        // Verify the conversation was updated with proper UTF-8 handling
        final manager = repository.getConversation(conversationId);
        expect(manager, isNotNull);
        _expectToolRoundNotRun(manager, [
          ('tool-1', 'test_function', '{"emoji": "😀"}'),
        ]);
      });

      test('handles invalid tool call with missing function name', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'test-response',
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
                          arguments: '{"arg": "value"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Missing function name test',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        // Tool call should be added with empty function name
        final manager = repository.getConversation(conversationId);
        expect(manager, isNotNull);
        _expectToolRoundNotRun(manager, [('tool-1', '', '{"arg": "value"}')]);
      });

      test('handles empty tool call IDs', () async {
        final streamController = StreamController<ChatStreamEvent>();

        _stubGenerateText(
          mockOllamaRepo,
        ).thenAnswer((_) => streamController.stream);

        final sendFuture = repository.sendMessage(
          conversationId: conversationId,
          message: 'Empty tool call ID',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        // First chunk with empty tool call ID
        streamController
          ..add(
            const ChatStreamEvent(
              id: 'test-response',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    toolCalls: [
                      ToolCallDelta(
                        index: 0,
                        id: '', // Empty ID
                        type: 'function',
                        function: FunctionCallDelta(
                          name: 'test_function',
                          arguments: '{"arg": ',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          )
          // Second chunk completing the arguments
          ..add(
            const ChatStreamEvent(
              id: 'test-response',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(
                    toolCalls: [
                      ToolCallDelta(
                        index: 0,
                        id: '', // Still empty
                        type: 'function',
                        function: FunctionCallDelta(
                          arguments: '"value"}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );

        await streamController.close();
        await sendFuture;

        // Verify the conversation was updated with auto-generated ID
        final manager = repository.getConversation(conversationId);
        expect(manager, isNotNull);
        _expectToolRoundNotRun(manager, [
          ('tool_turn1_0', 'test_function', '{"arg": "value"}'),
        ]);
      });

      test('handles multiple tool calls with separate buffers', () async {
        final streamController = StreamController<ChatStreamEvent>();

        _stubGenerateText(
          mockOllamaRepo,
        ).thenAnswer((_) => streamController.stream);

        final sendFuture = repository.sendMessage(
          conversationId: conversationId,
          message: 'Multiple tool calls',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'function_a',
                description: 'Function A',
              ),
            ),
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'function_b',
                description: 'Function B',
              ),
            ),
          ],
        );

        // First chunk with two tool calls
        streamController
          ..add(
            const ChatStreamEvent(
              id: 'test-response',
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
                          name: 'function_a',
                          arguments: '{"a": ',
                        ),
                      ),
                      ToolCallDelta(
                        index: 1,
                        id: 'tool-2',
                        type: 'function',
                        function: FunctionCallDelta(
                          name: 'function_b',
                          arguments: '{"b": ',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          )
          // Second chunk completing both
          ..add(
            const ChatStreamEvent(
              id: 'test-response',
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
                          arguments: '1}',
                        ),
                      ),
                      ToolCallDelta(
                        index: 1,
                        id: 'tool-2',
                        type: 'function',
                        function: FunctionCallDelta(
                          arguments: '2}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          );

        await streamController.close();
        await sendFuture;

        // Verify both tool calls were accumulated separately
        final manager = repository.getConversation(conversationId);
        expect(manager, isNotNull);
        _expectToolRoundNotRun(manager, [
          ('tool-1', 'function_a', '{"a": 1}'),
          ('tool-2', 'function_b', '{"b": 2}'),
        ]);
      });

      test(
        'handles Gemini-style multiple complete tool calls in one chunk',
        () async {
          _stubGenerateText(mockOllamaRepo).thenAnswer(
            (_) => Stream.fromIterable([
              const ChatStreamEvent(
                id: 'gemini-response',
                choices: [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(
                      toolCalls: [
                        // First tool call - empty ID, positional index,
                        // complete arguments
                        ToolCallDelta(
                          id: '', // Empty ID
                          index: 0,
                          type: 'function',
                          function: FunctionCallDelta(
                            name: 'function_a',
                            arguments: '{"param": "value1"}',
                          ),
                        ),
                        // Second tool call - empty ID, positional index,
                        // complete arguments
                        ToolCallDelta(
                          id: '', // Empty ID
                          index: 1,
                          type: 'function',
                          function: FunctionCallDelta(
                            name: 'function_b',
                            arguments: '{"param": "value2"}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            ]),
          );

          await repository.sendMessage(
            conversationId: conversationId,
            message: 'Gemini-style tool calls',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            tools: [
              const Tool(
                type: 'function',
                function: FunctionDefinition(
                  name: 'function_a',
                  description: 'First function',
                ),
              ),
              const Tool(
                type: 'function',
                function: FunctionDefinition(
                  name: 'function_b',
                  description: 'Second function',
                ),
              ),
            ],
          );

          // Verify both tool calls were detected as Gemini-style and processed
          final manager = repository.getConversation(conversationId);
          expect(manager, isNotNull);
          _expectToolRoundNotRun(manager, [
            ('tool_turn1_0', 'function_a', '{"param": "value1"}'),
            ('tool_turn1_1', 'function_b', '{"param": "value2"}'),
          ]);
        },
      );

      test('handles strategy with wait action', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'test-response',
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
                          name: 'test_function',
                          arguments: '{}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((_) async => ConversationAction.wait);

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Process and wait',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        // Verify strategy was called
        verify(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).called(1);

        // getContinuationPrompt should NOT be called for wait action
        verifyNever(() => mockStrategy.getContinuationPrompt(any()));
      });

      test('handles strategy with null continuation prompt', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'test-response',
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
                          name: 'test_function',
                          arguments: '{}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ]),
        );

        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((_) async => ConversationAction.continueConversation);

        // Return null for continuation prompt - should stop the loop
        when(() => mockStrategy.getContinuationPrompt(any())).thenReturn(null);

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'Continue but no prompt',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
          tools: [
            const Tool(
              type: 'function',
              function: FunctionDefinition(
                name: 'test_function',
                description: 'A test function',
              ),
            ),
          ],
        );

        // Verify strategy was called but loop ended
        verify(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).called(1);
        verify(() => mockStrategy.getContinuationPrompt(any())).called(1);

        // Should only have 2 messages (user + assistant) since loop ended
        final manager = repository.getConversation(conversationId);
        _expectToolRoundNotRun(manager, [('tool-1', 'test_function', '{}')]);
      });
      test('returns accumulated usage from single-turn response', () async {
        final streamController = StreamController<ChatStreamEvent>();

        _stubGenerateText(
          mockOllamaRepo,
        ).thenAnswer((_) => streamController.stream);

        final sendFuture = repository.sendMessage(
          conversationId: conversationId,
          message: 'Hello',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        streamController
          ..add(
            const ChatStreamEvent(
              id: 'resp',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'Hi'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1700000000,
            ),
          )
          ..add(
            const ChatStreamEvent(
              id: 'resp',
              choices: [],
              object: 'chat.completion.chunk',
              created: 1700000000,
              usage: Usage(
                promptTokens: 100,
                completionTokens: 50,
                totalTokens: 150,
              ),
            ),
          );
        await streamController.close();

        final usage = await sendFuture;

        expect(usage, isNotNull);
        expect(usage!.inputTokens, 100);
        expect(usage.outputTokens, 50);
      });

      test(
        'logs each turn separately and returns accumulated usage',
        () async {
          when(() => mockLogger.enabledDomains).thenReturn({LogDomain.ai});
          var callCount = 0;

          _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
            callCount++;
            if (callCount == 1) {
              // First turn: tool call with usage
              return Stream.fromIterable([
                const ChatStreamEvent(
                  id: 'resp-1',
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
                              name: 'test_function',
                              arguments: '{}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  object: 'chat.completion.chunk',
                  created: 1700000000,
                  usage: Usage(
                    promptTokens: 80,
                    promptTokensDetails: PromptTokensDetails(cachedTokens: 10),
                    completionTokens: 20,
                    totalTokens: 100,
                  ),
                ),
              ]);
            } else {
              // Second turn: final response with usage
              return Stream.fromIterable([
                const ChatStreamEvent(
                  id: 'resp-2',
                  choices: [
                    ChatStreamChoice(
                      index: 0,
                      delta: ChatDelta(content: 'Done'),
                    ),
                  ],
                  object: 'chat.completion.chunk',
                  created: 1700000000,
                  usage: Usage(
                    promptTokens: 120,
                    promptTokensDetails: PromptTokensDetails(cachedTokens: 15),
                    completionTokens: 30,
                    totalTokens: 150,
                  ),
                ),
              ]);
            }
          });

          when(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          ).thenAnswer((_) async => ConversationAction.continueConversation);

          when(
            () => mockStrategy.getContinuationPrompt(any()),
          ).thenReturn('Continue');

          final usage = await repository.sendMessage(
            conversationId: conversationId,
            message: 'Multi-turn',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            strategy: mockStrategy,
            tools: [
              const Tool(
                type: 'function',
                function: FunctionDefinition(
                  name: 'test_function',
                  description: 'A test function',
                ),
              ),
            ],
          );

          expect(usage, isNotNull);
          final turns = verify(
            () => mockLogger.log(
              LogDomain.ai,
              captureAny(that: contains('estimatedInput=')),
              subDomain: any(named: 'subDomain'),
            ),
          ).captured.cast<String>();
          expect(turns, [
            contains('reportedInput=80 '),
            contains('reportedInput=120 '),
          ]);
          int estimate(String line) => int.parse(
            RegExp(r'estimatedInput=(\d+)').firstMatch(line)!.group(1)!,
          );
          expect(estimate(turns.last), greaterThan(estimate(turns.first)));
          expect(turns.join(), isNot(contains('Multi-turn')));
          // 80 + 120 = 200 input, 20 + 30 = 50 output
          expect(usage!.inputTokens, 200);
          expect(usage.outputTokens, 50);
          expect(usage.cachedInputTokens, 25);
        },
      );

      test('returns null when no usage data in response', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'resp',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'Hi'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1700000000,
            ),
          ]),
        );

        final usage = await repository.sendMessage(
          conversationId: conversationId,
          message: 'No usage',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        expect(usage, isNull);
      });

      test(
        'stores thought signatures captured during the turn on the manager '
        'for reuse in subsequent turns',
        () async {
          _stubGenerateText(mockOllamaRepo).thenAnswer((invocation) {
            // Simulate a Gemini adapter capturing a signature mid-stream via
            // the collector sendMessage passed down.
            (invocation.namedArguments[#signatureCollector]
                    as ThoughtSignatureCollector?)
                ?.addSignature('tool-1', 'sig-abc');
            return Stream.fromIterable([
              const ChatStreamEvent(
                id: 'resp',
                choices: [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(content: 'Hi'),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            ]);
          });

          await repository.sendMessage(
            conversationId: conversationId,
            message: 'Sign this',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
          );

          final manager = repository.getConversation(conversationId)!;
          expect(
            manager.thoughtSignatures,
            containsPair('tool-1', 'sig-abc'),
          );
        },
      );

      test('captures reasoning and cached tokens from usage details', () async {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.fromIterable([
            const ChatStreamEvent(
              id: 'resp',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'Hi'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1700000000,
              usage: Usage(
                promptTokens: 200,
                completionTokens: 100,
                totalTokens: 300,
                completionTokensDetails: CompletionTokensDetails(
                  reasoningTokens: 40,
                ),
                promptTokensDetails: PromptTokensDetails(
                  cachedTokens: 50,
                ),
              ),
            ),
          ]),
        );

        final usage = await repository.sendMessage(
          conversationId: conversationId,
          message: 'Details',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
        );

        expect(usage, isNotNull);
        expect(usage!.inputTokens, 200);
        expect(usage.outputTokens, 100);
        expect(usage.thoughtsTokens, 40);
        expect(usage.cachedInputTokens, 50);
      });

      test('rethrows inference errors when orchestration requests it', () {
        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.error(StateError('provider unavailable')),
        );

        expect(
          () => repository.sendMessage(
            conversationId: conversationId,
            message: 'Run the wake',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            rethrowInferenceErrors: true,
          ),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'provider unavailable',
            ),
          ),
        );
      });

      test(
        'clears the previous inference error before the next request',
        () async {
          var callCount = 0;
          _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
            callCount++;
            if (callCount == 1) {
              return Stream.error(StateError('temporary provider error'));
            }
            return Stream.value(
              const ChatStreamEvent(
                id: 'recovered',
                choices: [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(content: 'Done'),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
              ),
            );
          });

          await repository.sendMessage(
            conversationId: conversationId,
            message: 'First attempt',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
          );
          final manager = repository.getConversation(conversationId)!;
          expect(manager.lastError, contains('temporary provider error'));

          await repository.sendMessage(
            conversationId: conversationId,
            message: 'Second attempt',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
          );

          expect(manager.lastError, isNull);
          expect(manager.messages.last.text, 'Done');
        },
      );

      test(
        'does not rethrow tool-processing errors after successful inference',
        () async {
          _stubGenerateText(mockOllamaRepo).thenAnswer(
            (_) => Stream.value(
              const ChatStreamEvent(
                id: 'tool-response',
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
                            name: 'test_function',
                            arguments: '{}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
                usage: Usage(
                  promptTokens: 30,
                  completionTokens: 10,
                  totalTokens: 40,
                ),
              ),
            ),
          );
          when(
            () => mockStrategy.processToolCalls(
              toolCalls: any(named: 'toolCalls'),
              manager: any(named: 'manager'),
            ),
          ).thenThrow(StateError('strategy failed'));

          final usage = await repository.sendMessage(
            conversationId: conversationId,
            message: 'Use the tool',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            strategy: mockStrategy,
            rethrowInferenceErrors: true,
          );

          expect(usage?.inputTokens, 30);
          expect(usage?.outputTokens, 10);
          expect(
            repository.getConversation(conversationId)!.lastError,
            contains('strategy failed'),
          );
        },
      );

      group('per-turn consumption recording', () {
        /// Stubs `generateTextWithMessages` with a single content chunk whose
        /// final response carries [usage], optionally writing [impact] into
        /// the `InferenceImpactCollector` that `sendMessage` passes down —
        /// mirroring how the Melious adapter reports cost/energy out of band.
        void stubTurnWithUsage({
          Usage? usage,
          MeliousCallImpact? impact,
        }) {
          _stubGenerateText(mockOllamaRepo).thenAnswer((invocation) {
            if (impact != null) {
              (invocation.namedArguments[#impactCollector]
                          as InferenceImpactCollector?)
                      ?.impact =
                  impact;
            }
            return Stream.fromIterable([
              ChatStreamEvent(
                id: 'resp',
                choices: const [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(content: 'Hi'),
                  ),
                ],
                object: 'chat.completion.chunk',
                created: 1710500000,
                usage: usage,
              ),
            ]);
          });
        }

        /// Sends one message with the full set of consumption owner ids the
        /// agent workflows pass. [agentId] is required so each test states
        /// explicitly whether recording should be active.
        Future<InferenceUsage?> sendWithConsumption({
          required String? agentId,
        }) {
          return repository.sendMessage(
            conversationId: conversationId,
            message: 'Hello',
            model: 'test-model',
            provider: provider,
            inferenceRepo: mockOllamaRepo,
            consumptionAgentId: agentId,
            consumptionTaskId: 'task-1',
            consumptionCategoryId: 'cat-1',
            consumptionWakeRunKey: 'wake-1',
            consumptionThreadId: 'thread-1',
          );
        }

        test('usage-only chunks keep the last known cache count once, without an assistant message', () async {
          final bench = _registerInteractionCapture();
          _stubGenerateText(mockOllamaRepo).thenAnswer(
            (_) => Stream.fromIterable([
              for (final cached in [10, null, 12, null])
                ChatStreamEvent(
                  id: 'usage',
                  created: 1,
                  choices: const [],
                  usage: Usage(
                    promptTokens: 100,
                    completionTokens: 50,
                    totalTokens: 150,
                    promptTokensDetails: cached == null
                        ? null
                        : PromptTokensDetails(cachedTokens: cached),
                  ),
                ),
            ]),
          );
          final usage = await sendWithConsumption(agentId: 'agent-1');
          expect(usage?.cachedInputTokens, 12);
          expect(usage?.totalTokens, 150);
          final event = _capturedEvents(bench).single;
          expect(event.cachedInputTokens, 12);
          expect(event.inputTokens, 100);
          expect(
            repository
                .getConversation(conversationId)!
                .messages
                .whereType<AssistantMessage>(),
            isEmpty,
          );
        });

        test(
          'an interrupted stream records unknown usage and is never replayed',
          () async {
            final bench = _registerInteractionCapture();
            var calls = 0;
            _stubGenerateText(mockOllamaRepo).thenAnswer((_) async* {
              calls++;
              yield const ChatStreamEvent(
                id: 'partial',
                created: 1,
                choices: [
                  ChatStreamChoice(
                    index: 0,
                    delta: ChatDelta(content: 'in progress'),
                  ),
                ],
              );
              throw StateError('interrupted');
            });
            expect(await sendWithConsumption(agentId: 'agent-1'), isNull);
            expect(calls, 1);
            final event = _capturedEvents(bench).single;
            expect(event.inputTokens, isNull);
            expect(event.cachedInputTokens, isNull);
          },
        );

        test(
          'records an agentTurn event with owner ids, tokens, and impact',
          () async {
            final bench = _registerInteractionCapture();
            stubTurnWithUsage(
              usage: const Usage(
                promptTokens: 100,
                completionTokens: 40,
                totalTokens: 140,
                promptTokensDetails: PromptTokensDetails(cachedTokens: 25),
                completionTokensDetails: CompletionTokensDetails(
                  reasoningTokens: 15,
                ),
              ),
              impact: const MeliousCallImpact(
                costCredits: 0.5,
                energyKwh: 0.002,
                carbonGCo2: 1.5,
                waterLiters: 0.3,
                renewablePercent: 80,
                pue: 1.2,
                dataCenter: 'FI',
                providerId: 'upstream-x',
              ),
            );

            await withClock(
              Clock.fixed(DateTime(2024, 3, 15, 10, 30)),
              () => sendWithConsumption(agentId: 'agent-1'),
            );

            final event = _capturedEvents(bench).single;
            expect(event.responseType, AiConsumptionResponseType.agentTurn);
            // The wake run key doubles as the causal parent id.
            expect(event.parentId, 'wake-1');
            expect(event.agentId, 'agent-1');
            expect(event.taskId, 'task-1');
            expect(event.categoryId, 'cat-1');
            expect(event.wakeRunKey, 'wake-1');
            expect(event.threadId, 'thread-1');
            // turnIndex mirrors ConversationManager.turnCount (the number of
            // user messages), captured after the user message was added — so
            // the first turn records index 1.
            expect(event.turnIndex, 1);
            expect(event.providerModelId, 'test-model');
            expect(event.providerType, InferenceProviderType.ollama);
            expect(event.createdAt, DateTime(2024, 3, 15, 10, 30).toUtc());
            expect(event.durationMs, 0);
            expect(event.inputTokens, 100);
            expect(event.outputTokens, 40);
            expect(event.cachedInputTokens, 25);
            expect(event.thoughtsTokens, 15);
            expect(event.totalTokens, 140);
            expect(event.credits, 0.5);
            expect(event.energyKwh, 0.002);
            expect(event.carbonGCo2, 1.5);
            expect(event.waterLiters, 0.3);
            expect(event.renewablePercent, 80);
            expect(event.pue, 1.2);
            expect(event.dataCenter, 'FI');
            expect(event.upstreamProviderId, 'upstream-x');
            expect(
              event.responseDigest,
              sha256.convert(utf8.encode('Hi')).toString(),
            );
          },
        );

        test(
          'records executor and editor models as separate consumption events '
          'under one wake',
          () async {
            final bench = _registerInteractionCapture();
            _stubGenerateText(mockOllamaRepo).thenAnswer((invocation) {
              final model = invocation.namedArguments[#model] as String;
              final isEditor = model == 'qwen3.5-122b-a10b';
              (invocation.namedArguments[#impactCollector]
                      as InferenceImpactCollector?)
                  ?.impact = MeliousCallImpact(
                costCredits: isEditor ? 0.2 : 0.5,
                energyKwh: isEditor ? 0.001 : 0.003,
              );
              return Stream.fromIterable([
                ChatStreamEvent(
                  id: 'response-$model',
                  choices: const [
                    ChatStreamChoice(
                      index: 0,
                      delta: ChatDelta(content: 'Hi'),
                    ),
                  ],
                  object: 'chat.completion.chunk',
                  created: 1710500000,
                  usage: Usage(
                    promptTokens: isEditor ? 40 : 100,
                    completionTokens: isEditor ? 10 : 20,
                    totalTokens: isEditor ? 50 : 120,
                  ),
                ),
              ]);
            });

            Future<void> send({
              required String conversationId,
              required String model,
            }) async {
              await repository.sendMessage(
                conversationId: conversationId,
                message: 'Run $model',
                model: model,
                provider: provider,
                inferenceRepo: mockOllamaRepo,
                consumptionAgentId: 'agent-1',
                consumptionTaskId: 'task-1',
                consumptionCategoryId: 'cat-1',
                consumptionWakeRunKey: 'wake-1',
                consumptionThreadId: 'thread-1',
              );
            }

            await send(
              conversationId: conversationId,
              model: 'mistral-small-4-119b-instruct',
            );
            final editorConversationId = repository.createConversation(
              systemMessage: 'Edit the report.',
            );
            await send(
              conversationId: editorConversationId,
              model: 'qwen3.5-122b-a10b',
            );

            final events = _capturedEvents(bench);
            expect(events, hasLength(2));
            expect(events.map((event) => event.id).toSet(), hasLength(2));
            expect(events.map((event) => event.wakeRunKey).toSet(), {'wake-1'});
            expect(events.map((event) => event.providerModelId), [
              'mistral-small-4-119b-instruct',
              'qwen3.5-122b-a10b',
            ]);
            expect(events.map((event) => event.credits), [0.5, 0.2]);
            expect(events.map((event) => event.energyKwh), [0.003, 0.001]);
          },
        );

        test(
          'increments turnIndex per turn and parents every turn on the '
          'wake run key',
          () async {
            final bench = _registerInteractionCapture();

            var callCount = 0;
            _stubGenerateText(mockOllamaRepo).thenAnswer((_) {
              callCount++;
              if (callCount == 1) {
                return Stream.fromIterable([
                  const ChatStreamEvent(
                    id: 'resp-1',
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
                                name: 'test_function',
                                arguments: '{}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    object: 'chat.completion.chunk',
                    created: 1710500000,
                    usage: Usage(
                      promptTokens: 80,
                      promptTokensDetails: PromptTokensDetails(
                        cachedTokens: 30,
                      ),
                      completionTokens: 20,
                      totalTokens: 100,
                    ),
                  ),
                ]);
              }
              return Stream.fromIterable([
                const ChatStreamEvent(
                  id: 'resp-2',
                  choices: [
                    ChatStreamChoice(
                      index: 0,
                      delta: ChatDelta(
                        content: 'Done',
                      ),
                    ),
                  ],
                  object: 'chat.completion.chunk',
                  created: 1710500000,
                  usage: Usage(
                    promptTokens: 120,
                    completionTokens: 30,
                    totalTokens: 150,
                  ),
                ),
              ]);
            });

            when(
              () => mockStrategy.processToolCalls(
                toolCalls: any(named: 'toolCalls'),
                manager: any(named: 'manager'),
              ),
            ).thenAnswer((_) async => ConversationAction.continueConversation);
            when(
              () => mockStrategy.getContinuationPrompt(any()),
            ).thenReturn('Continue');

            final aggregate = await repository.sendMessage(
              conversationId: conversationId,
              message: 'Multi-turn',
              model: 'test-model',
              provider: provider,
              inferenceRepo: mockOllamaRepo,
              strategy: mockStrategy,
              consumptionAgentId: 'agent-1',
              consumptionTaskId: 'task-1',
              consumptionCategoryId: 'cat-1',
              consumptionWakeRunKey: 'wake-1',
              consumptionThreadId: 'thread-1',
              tools: [
                const Tool(
                  type: 'function',
                  function: FunctionDefinition(
                    name: 'test_function',
                    description: 'A test function',
                  ),
                ),
              ],
            );

            expect(aggregate?.inputTokens, 200);
            expect(aggregate?.cachedInputTokens, isNull);
            final events = _capturedEvents(bench);
            expect(events, hasLength(2));
            // turnIndex mirrors ConversationManager.turnCount (user-message
            // count at request time): 1 for the first turn, 2 after the
            // continuation prompt added a second user message.
            expect(events[0].turnIndex, 1);
            expect(events[0].inputTokens, 80);
            expect(events[0].cachedInputTokens, 30);
            expect(events[1].cachedInputTokens, isNull);
            expect(events[0].outputTokens, 20);
            expect(events[1].turnIndex, 2);
            expect(events[1].inputTokens, 120);
            expect(events[1].outputTokens, 30);
            for (final event in events) {
              expect(event.responseType, AiConsumptionResponseType.agentTurn);
              expect(event.parentId, 'wake-1');
              expect(event.agentId, 'agent-1');
            }
          },
        );

        test(
          'records non-agent calls as text generation without an agent owner',
          () async {
            final bench = _registerInteractionCapture();
            stubTurnWithUsage(
              usage: const Usage(
                promptTokens: 10,
                completionTokens: 5,
                totalTokens: 15,
              ),
            );

            final usage = await sendWithConsumption(agentId: null);

            expect(usage, isNotNull);
            final event = _capturedEvents(bench).single;
            expect(
              event.responseType,
              AiConsumptionResponseType.textGeneration,
            );
            expect(event.agentId, isNull);
          },
        );

        test('terminalizes a failed non-agent stream exactly once', () async {
          final bench = _registerInteractionCapture();
          _stubGenerateText(mockOllamaRepo).thenAnswer(
            (_) => Stream.error(StateError('provider unavailable')),
          );

          final usage = await sendWithConsumption(agentId: null);

          expect(usage, isNull);
          verify(
            () => bench.service.prepareCompletion(
              attributionId: any(named: 'attributionId'),
              outputs: const [],
              status: AiWorkStatus.failed,
              errorCode: 'StateError',
            ),
          ).called(1);
          verify(() => bench.service.finalize(any())).called(1);
        });

        test(
          'completes normally when no interaction capture is registered',
          () async {
            AiInteractionCaptureTestBench.create().unregister();
            stubTurnWithUsage(
              usage: const Usage(
                promptTokens: 100,
                completionTokens: 40,
                totalTokens: 140,
              ),
            );

            final usage = await sendWithConsumption(agentId: 'agent-1');

            // The turn still completes and reports usage; the missing
            // capture is silently skipped.
            expect(usage, isNotNull);
            expect(usage!.inputTokens, 100);
            final manager = repository.getConversation(conversationId)!;
            expect(
              manager.messages.last.role,
              'assistant',
            );
          },
        );

        test(
          'returns usage when consumption recording fails',
          () async {
            final bench = _registerInteractionCapture();
            when(
              () => bench.service.recordInteraction(
                attributionId: any(named: 'attributionId'),
                event: any(named: 'event'),
              ),
            ).thenThrow(StateError('telemetry write failed'));
            stubTurnWithUsage(
              usage: const Usage(
                promptTokens: 100,
                completionTokens: 40,
                totalTokens: 140,
              ),
            );

            final usage = await repository.sendMessage(
              conversationId: conversationId,
              message: 'Hello',
              model: 'test-model',
              provider: provider,
              inferenceRepo: mockOllamaRepo,
              consumptionAgentId: 'agent-1',
              rethrowInferenceErrors: true,
            );

            expect(usage?.inputTokens, 100);
            expect(usage?.outputTokens, 40);
            expect(
              repository.getConversation(conversationId)!.lastError,
              isNull,
            );
          },
        );
      });
    });

    group('tool-call stream helpers', () {
      ToolCallDelta chunk({
        String? id,
        int index = 0,
        String? name,
        String? arguments,
      }) {
        return ToolCallDelta(
          id: id,
          index: index,
          type: 'function',
          function: FunctionCallDelta(
            name: name,
            arguments: arguments,
          ),
        );
      }

      test('isGeminiStyleToolCallDelta detects complete multi-call chunks', () {
        // Two complete named calls without ids → Gemini style.
        expect(
          ConversationRepository.isGeminiStyleToolCallDelta([
            chunk(name: 'a', arguments: '{"x":1}'),
            chunk(name: 'b', arguments: '{"y":2}'),
          ]),
          isTrue,
        );
        // Single chunk is never Gemini style.
        expect(
          ConversationRepository.isGeminiStyleToolCallDelta([
            chunk(name: 'a', arguments: '{"x":1}'),
          ]),
          isFalse,
        );
        // Ids present → OpenAI streaming accumulation.
        expect(
          ConversationRepository.isGeminiStyleToolCallDelta([
            chunk(id: 't1', name: 'a', arguments: '{"x":1}'),
            chunk(id: 't2', name: 'b', arguments: '{"y":2}'),
          ]),
          isFalse,
        );
        // Empty arguments anywhere → not Gemini style.
        expect(
          ConversationRepository.isGeminiStyleToolCallDelta([
            chunk(name: 'a', arguments: '{"x":1}'),
            chunk(name: 'b', arguments: ''),
          ]),
          isFalse,
        );
      });

      test('appendGeminiToolCalls synthesizes turn-scoped unique ids', () {
        final toolCalls = <ToolCall>[];
        ConversationRepository.appendGeminiToolCalls(
          toolCalls: toolCalls,
          chunks: [
            chunk(name: 'first', arguments: '{"a":1}'),
            chunk(name: 'second', arguments: '{"b":2}'),
          ],
          turn: 3,
        );

        expect(toolCalls, hasLength(2));
        expect(toolCalls[0].id, 'tool_turn3_0');
        expect(toolCalls[0].function.name, 'first');
        expect(toolCalls[0].function.arguments, '{"a":1}');
        expect(toolCalls[1].id, 'tool_turn3_1');
        expect(toolCalls[1].function.name, 'second');
        expect(toolCalls[1].function.arguments, '{"b":2}');
      });

      test(
        'accumulateOpenAiToolCallChunks stitches split arguments by id',
        () {
          final toolCalls = <ToolCall>[];
          final buffers = <String, StringBuffer>{};

          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 1,
            chunks: [
              chunk(id: 'tool-1', name: 'fn', arguments: '{"arg'),
            ],
          );
          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 1,
            chunks: [chunk(id: 'tool-1', arguments: '": "value"}')],
          );

          expect(toolCalls, hasLength(1));
          expect(toolCalls.single.id, 'tool-1');
          expect(toolCalls.single.function.name, 'fn');
          expect(toolCalls.single.function.arguments, '{"arg": "value"}');
        },
      );

      test(
        'accumulateOpenAiToolCallChunks rebuilds the buffer from an existing '
        'tool call when no argument buffer exists for it yet',
        () {
          // A tool call can enter the list without a buffer (e.g. appended by
          // the Gemini path); a later OpenAI-style continuation must seed the
          // buffer from the already-accumulated arguments, not drop them.
          final toolCalls = <ToolCall>[
            const ToolCall(
              id: 'tool-pre',
              type: 'function',
              function: FunctionCall(
                name: 'fn',
                arguments: '{"start":',
              ),
            ),
          ];
          final buffers = <String, StringBuffer>{};

          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 1,
            chunks: [chunk(id: 'tool-pre', arguments: 'true}')],
          );

          expect(toolCalls.single.function.arguments, '{"start":true}');
          expect(buffers['tool-pre'].toString(), '{"start":true}');
        },
      );

      test(
        'accumulateOpenAiToolCallChunks matches by index when id is absent '
        'and synthesizes turn-scoped ids for new calls',
        () {
          final toolCalls = <ToolCall>[];
          final buffers = <String, StringBuffer>{};

          // New call without id → synthesized from index.
          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 1,
            chunks: [chunk(name: 'fn', arguments: '{"k')],
          );
          expect(toolCalls.single.id, 'tool_turn1_0');

          // Continuation chunk carries only the index.
          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 1,
            chunks: [chunk(arguments: '":true}')],
          );
          expect(toolCalls.single.function.arguments, '{"k":true}');
        },
      );

      test(
        'accumulateOpenAiToolCallChunks starts a new call for a new id even '
        'when its index is taken',
        () {
          final toolCalls = <ToolCall>[];
          final buffers = <String, StringBuffer>{};

          // A provider that numbers every call 0 but names each one.
          for (final (id, args) in [('a', '{"x":1}'), ('b', '{"y":2}')]) {
            ConversationRepository.accumulateOpenAiToolCallChunks(
              toolCalls: toolCalls,
              argumentBuffers: buffers,
              turn: 1,
              chunks: [
                chunk(id: id, name: 'fn_$id', arguments: args),
              ],
            );
          }

          expect(
            toolCalls.map((c) => (c.id, c.function.name, c.function.arguments)),
            [('a', 'fn_a', '{"x":1}'), ('b', 'fn_b', '{"y":2}')],
          );
        },
      );

      test(
        'accumulateOpenAiToolCallChunks treats an empty id as none, so two '
        'calls share neither an id nor an argument buffer',
        () {
          final toolCalls = <ToolCall>[];
          final buffers = <String, StringBuffer>{};

          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 4,
            chunks: [
              chunk(id: '', name: 'first', arguments: '{"a"'),
              chunk(id: '', index: 1, name: 'second', arguments: '{"b"'),
            ],
          );
          ConversationRepository.accumulateOpenAiToolCallChunks(
            toolCalls: toolCalls,
            argumentBuffers: buffers,
            turn: 4,
            chunks: [
              chunk(id: '', arguments: ':1}'),
              chunk(id: '', index: 1, arguments: ':2}'),
            ],
          );

          expect(
            toolCalls.map((c) => (c.id, c.function.arguments)),
            [('tool_turn4_0', '{"a":1}'), ('tool_turn4_1', '{"b":2}')],
          );
        },
      );

      glados.Glados2<List<int>, bool>(
        glados.ListAnys(glados.any).listWithLengthInRange(
          1,
          5,
          glados.IntAnys(glados.any).intInRange(0, 3 * 40),
        ),
        glados.BoolAny(glados.any).bool,
        glados.ExploreConfig(numRuns: 150),
      ).test(
        'accumulateOpenAiToolCallChunks reassembles any calls streamed in '
        'fragments',
        (seeds, zeroIndices) {
          // seed % 3 picks the id the provider sends (one, none, empty);
          // seed ~/ 3 where the arguments split. A provider may number every
          // call 0 only when it names each one.
          final idKinds = [for (final seed in seeds) seed % 3];
          final numbersAllZero = zeroIndices && idKinds.every((k) => k == 0);
          final toolCalls = <ToolCall>[];
          final buffers = <String, StringBuffer>{};
          final expected = <(String, String, String)>[];

          for (final (i, seed) in seeds.indexed) {
            final args = '{"call":$i,"pad":"${'x' * (seed ~/ 3)}"}';
            final split = (seed ~/ 3) % args.length;
            final id = switch (idKinds[i]) {
              0 => 'call-$i',
              1 => null,
              _ => '',
            };
            final index = numbersAllZero ? 0 : i;
            for (final fragment in [
              chunk(
                id: id,
                index: index,
                name: 'fn$i',
                arguments: args.substring(0, split),
              ),
              chunk(id: id, index: index, arguments: args.substring(split)),
            ]) {
              ConversationRepository.accumulateOpenAiToolCallChunks(
                toolCalls: toolCalls,
                argumentBuffers: buffers,
                turn: 7,
                chunks: [fragment],
              );
            }
            expected.add((
              idKinds[i] == 0 ? 'call-$i' : 'tool_turn7_$i',
              'fn$i',
              args,
            ));
          }

          expect(
            toolCalls.map(
              (c) => (c.id, c.function.name, c.function.arguments),
            ),
            expected,
            reason: 'seeds $seeds, all indices 0: $numbersAllZero',
          );
        },
        tags: 'glados',
      );
    });
  });

  group('per-turn tool exposure', () {
    late AiConfigInferenceProvider provider;

    setUp(() {
      provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test Provider',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inferenceProviderType: InferenceProviderType.ollama,
      );
    });

    test(
      'a strategy narrowing the turn changes what reaches the provider',
      () async {
        final conversationId = repository.createConversation(
          systemMessage: 'system',
        );

        const wide = Tool(
          type: 'function',
          function: FunctionDefinition(name: 'wide_tool'),
        );
        const narrow = Tool(
          type: 'function',
          function: FunctionDefinition(name: 'narrow_tool'),
        );

        when(
          () => mockStrategy.toolsForTurn(
            turnIndex: any(named: 'turnIndex'),
            manager: any(named: 'manager'),
          ),
        ).thenReturn([narrow]);
        when(() => mockStrategy.shouldContinue(any())).thenReturn(false);

        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.value(
            const ChatStreamEvent(
              id: 'r1',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'done'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ),
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'go',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
          tools: [wide],
        );

        final captured =
            verify(
                  () => mockOllamaRepo.generateTextWithMessages(
                    messages: any(named: 'messages'),
                    model: any(named: 'model'),
                    provider: any(named: 'provider'),
                    tools: captureAny(named: 'tools'),
                    temperature: any(named: 'temperature'),
                    thoughtSignatures: any(named: 'thoughtSignatures'),
                    signatureCollector: any(named: 'signatureCollector'),
                    turnIndex: any(named: 'turnIndex'),
                    impactCollector: any(named: 'impactCollector'),
                    toolChoice: any(named: 'toolChoice'),
                  ),
                ).captured.single
                as List<Tool>?;

        // The list passed to sendMessage must NOT be what the provider saw.
        expect(
          captured?.map((tool) => tool.function.name),
          ['narrow_tool'],
          reason: 'the strategy owns the tool surface for the turn',
        );
      },
    );

    test('the first request is the opening turn, index zero', () async {
      // turnCount counts user messages and this turn's is already logged, so a
      // naive read gives 1 on the first request. TaskAgentStagedToolExposure
      // only treats 0 as the opening turn, so an off-by-one here silently
      // restores the full tool list and the staging never happens at all.
      final conversationId = repository.createConversation(
        systemMessage: 'system',
      );

      const wide = Tool(
        type: 'function',
        function: FunctionDefinition(name: 'wide_tool'),
      );

      final seenTurnIndexes = <int>[];
      when(
        () => mockStrategy.toolsForTurn(
          turnIndex: any(named: 'turnIndex'),
          manager: any(named: 'manager'),
        ),
      ).thenAnswer((invocation) {
        seenTurnIndexes.add(
          invocation.namedArguments[const Symbol('turnIndex')] as int,
        );
        return null;
      });
      when(() => mockStrategy.shouldContinue(any())).thenReturn(false);

      _stubGenerateText(mockOllamaRepo).thenAnswer(
        (_) => Stream.value(
          const ChatStreamEvent(
            id: 'r1',
            choices: [
              ChatStreamChoice(
                index: 0,
                delta: ChatDelta(content: 'done'),
              ),
            ],
            object: 'chat.completion.chunk',
            created: 1710500000,
          ),
        ),
      );

      await repository.sendMessage(
        conversationId: conversationId,
        message: 'go',
        model: 'test-model',
        provider: provider,
        inferenceRepo: mockOllamaRepo,
        strategy: mockStrategy,
        tools: [wide],
      );

      expect(
        seenTurnIndexes,
        [0],
        reason: 'the opening request must be turn zero for the strategy',
      );
    });

    test(
      'a forced toolChoice keeps a constrained list constrained',
      () async {
        // The forced report-only retry pairs a one-tool list with a forced
        // toolChoice. A staging strategy widening it back would hand a provider
        // that ignores toolChoice a mutation tool during report recovery.
        final conversationId = repository.createConversation(
          systemMessage: 'system',
        );

        const reportOnly = Tool(
          type: 'function',
          function: FunctionDefinition(name: 'update_report'),
        );
        const mutation = Tool(
          type: 'function',
          function: FunctionDefinition(name: 'set_task_status'),
        );

        when(
          () => mockStrategy.toolsForTurn(
            turnIndex: any(named: 'turnIndex'),
            manager: any(named: 'manager'),
          ),
        ).thenReturn([reportOnly, mutation]);
        when(() => mockStrategy.shouldContinue(any())).thenReturn(false);

        _stubGenerateText(mockOllamaRepo).thenAnswer(
          (_) => Stream.value(
            const ChatStreamEvent(
              id: 'r1',
              choices: [
                ChatStreamChoice(
                  index: 0,
                  delta: ChatDelta(content: 'done'),
                ),
              ],
              object: 'chat.completion.chunk',
              created: 1710500000,
            ),
          ),
        );

        await repository.sendMessage(
          conversationId: conversationId,
          message: 'call update_report now',
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
          tools: [reportOnly],
          // What the forced report-only retry passes.
          toolChoice: const ToolChoiceFunction(name: 'update_report'),
        );

        final captured =
            verify(
                  () => mockOllamaRepo.generateTextWithMessages(
                    messages: any(named: 'messages'),
                    model: any(named: 'model'),
                    provider: any(named: 'provider'),
                    tools: captureAny(named: 'tools'),
                    temperature: any(named: 'temperature'),
                    thoughtSignatures: any(named: 'thoughtSignatures'),
                    signatureCollector: any(named: 'signatureCollector'),
                    turnIndex: any(named: 'turnIndex'),
                    impactCollector: any(named: 'impactCollector'),
                    toolChoice: any(named: 'toolChoice'),
                  ),
                ).captured.single
                as List<Tool>?;

        expect(
          captured?.map((tool) => tool.function.name),
          ['update_report'],
          reason: 'the strategy must not widen a deliberately constrained list',
        );
      },
    );

    test('no override leaves the caller list untouched', () async {
      final conversationId = repository.createConversation(
        systemMessage: 'system',
      );

      const wide = Tool(
        type: 'function',
        function: FunctionDefinition(name: 'wide_tool'),
      );

      // Unstubbed toolsForTurn returns null, which is the shipped behaviour.
      when(
        () => mockStrategy.toolsForTurn(
          turnIndex: any(named: 'turnIndex'),
          manager: any(named: 'manager'),
        ),
      ).thenReturn(null);
      when(() => mockStrategy.shouldContinue(any())).thenReturn(false);

      _stubGenerateText(mockOllamaRepo).thenAnswer(
        (_) => Stream.value(
          const ChatStreamEvent(
            id: 'r1',
            choices: [
              ChatStreamChoice(
                index: 0,
                delta: ChatDelta(content: 'done'),
              ),
            ],
            object: 'chat.completion.chunk',
            created: 1710500000,
          ),
        ),
      );

      await repository.sendMessage(
        conversationId: conversationId,
        message: 'go',
        model: 'test-model',
        provider: provider,
        inferenceRepo: mockOllamaRepo,
        strategy: mockStrategy,
        tools: [wide],
      );

      final captured =
          verify(
                () => mockOllamaRepo.generateTextWithMessages(
                  messages: any(named: 'messages'),
                  model: any(named: 'model'),
                  provider: any(named: 'provider'),
                  tools: captureAny(named: 'tools'),
                  temperature: any(named: 'temperature'),
                  thoughtSignatures: any(named: 'thoughtSignatures'),
                  signatureCollector: any(named: 'signatureCollector'),
                  turnIndex: any(named: 'turnIndex'),
                  impactCollector: any(named: 'impactCollector'),
                  toolChoice: any(named: 'toolChoice'),
                ),
              ).captured.single
              as List<Tool>?;

      expect(captured?.map((tool) => tool.function.name), ['wide_tool']);
    });
  });

  group('the conversation loop (specs/tla/ConversationLoop.tla)', () {
    late AiConfigInferenceProvider provider;

    setUp(() {
      // The provider is auto-dispose: keep it alive while a test pumps the
      // event queue with sends in flight.
      final keepAlive = container.listen(
        conversationRepositoryProvider,
        (_, _) {},
      );
      addTearDown(keepAlive.close);
      provider = AiConfigInferenceProvider(
        id: 'test-provider',
        name: 'Test Provider',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inferenceProviderType: InferenceProviderType.ollama,
      );
    });

    test(
      'a wake calling nine tools a round stops at maxTurnsPerWake although '
      'its history is trimmed (BoundedRounds, Terminates)',
      () async {
        final run = await _runAdversarialWake(
          repository: repository,
          provider: provider,
          maxTurns: 10,
          callsPerRound: [9],
        );

        // The opening message is turn 1; each continuation is the next one.
        expect(run.requests, hasLength(9));
        expect(run.requests.last.length, lessThanOrEqualTo(100));
        expect(run.ids.toSet(), hasLength(run.ids.length));
      },
    );

    test(
      'synthesized tool-call ids never repeat across a trimmed 20-turn '
      'session (UniqueToolCallIds)',
      () async {
        final run = await _runAdversarialWake(
          repository: repository,
          provider: provider,
          maxTurns: 20,
          callsPerRound: [5],
        );

        expect(
          run.ids.toSet(),
          hasLength(run.ids.length),
          reason: run.ids.join(' '),
        );
        expect(
          run.requests.last[1].text,
          contains('truncated'),
          reason: 'seven messages a round outgrow the 100-message history',
        );
        expect(run.requests, hasLength(19));
        expect(run.ids.last, 'tool_turn19_4');
      },
    );

    glados.Glados2<List<int>, int>(
      glados.ListAnys(glados.any).listWithLengthInRange(
        1,
        4,
        glados.IntAnys(glados.any).intInRange(1, 15),
      ),
      glados.IntAnys(glados.any).intInRange(1, 21),
      glados.ExploreConfig(numRuns: 60),
    ).test(
      'any tool calls a round: the loop ends within maxTurns, ids are unique '
      'and every request is one a strict provider accepts',
      (callsPerRound, maxTurns) async {
        final run = await _runAdversarialWake(
          repository: repository,
          provider: provider,
          maxTurns: maxTurns,
          callsPerRound: callsPerRound,
        );
        final scenario = 'calls $callsPerRound, maxTurns $maxTurns';

        expect(run.requests, hasLength(maxTurns - 1), reason: scenario);
        expect(run.ids.toSet(), hasLength(run.ids.length), reason: scenario);
        for (final (i, request) in run.requests.indexed) {
          expect(
            _protocolFaults(request),
            isEmpty,
            reason: '$scenario, request ${i + 1}',
          );
        }
      },
      tags: 'glados',
    );

    test(
      'a message sent during a tool round waits until that send returns '
      '(Serialize)',
      () async {
        final conversationId = repository.createConversation(
          systemMessage: 'system',
        );
        final toolsRun = Completer<void>();
        final requests = <List<ChatMessage>>[];
        _stubGenerateText(mockOllamaRepo).thenAnswer((invocation) {
          requests.add(
            invocation.namedArguments[#messages] as List<ChatMessage>,
          );
          return Stream.value(
            requests.length == 1
                ? _idlessToolCallsResponse(2)
                : _contentResponse('done'),
          );
        });
        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((invocation) async {
          await toolsRun.future;
          final manager =
              invocation.namedArguments[#manager] as ConversationManager;
          for (final call
              in invocation.namedArguments[#toolCalls] as List<ToolCall>) {
            manager.addToolResponse(toolCallId: call.id, response: 'ok');
          }
          return ConversationAction.wait;
        });

        Future<InferenceUsage?> send(String message) => repository.sendMessage(
          conversationId: conversationId,
          message: message,
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
        );
        final first = send('first');
        final second = send('second');
        await pumpEventQueue();

        expect(
          requests,
          hasLength(1),
          reason: 'the second message is not sent while tools run',
        );
        expect(
          repository.getConversation(conversationId)!.messages.last.role,
          'assistant',
        );

        toolsRun.complete();
        await Future.wait([first, second]);

        expect(requests, hasLength(2));
        expect(_protocolFaults(requests.last), isEmpty);
        expect(
          repository
              .getConversation(conversationId)!
              .messages
              .map((m) => m.role),
          [
            'system',
            'user',
            'assistant',
            'tool',
            'tool',
            'user',
            'assistant',
          ],
        );
      },
    );

    test(
      'a strategy that throws mid-round leaves no call unanswered for the '
      'next message (EveryCallAnswered)',
      () async {
        final conversationId = repository.createConversation(
          systemMessage: 'system',
        );
        final requests = <List<ChatMessage>>[];
        _stubGenerateText(mockOllamaRepo).thenAnswer((invocation) {
          requests.add(
            invocation.namedArguments[#messages] as List<ChatMessage>,
          );
          return Stream.value(
            requests.length == 1
                ? _idlessToolCallsResponse(2)
                : _contentResponse('done'),
          );
        });
        when(
          () => mockStrategy.processToolCalls(
            toolCalls: any(named: 'toolCalls'),
            manager: any(named: 'manager'),
          ),
        ).thenAnswer((invocation) async {
          final calls = invocation.namedArguments[#toolCalls] as List<ToolCall>;
          (invocation.namedArguments[#manager] as ConversationManager)
              .addToolResponse(toolCallId: calls.first.id, response: 'ok');
          throw StateError('writing the action log failed');
        });

        Future<InferenceUsage?> send(String message) => repository.sendMessage(
          conversationId: conversationId,
          message: message,
          model: 'test-model',
          provider: provider,
          inferenceRepo: mockOllamaRepo,
          strategy: mockStrategy,
        );
        await send('first');
        final manager = repository.getConversation(conversationId)!;
        expect(manager.lastError, contains('writing the action log failed'));

        await send('the forced report retry');

        expect(requests, hasLength(2));
        expect(_protocolFaults(requests.last), isEmpty);
        expect(
          requests.last
              .map((m) => (m is ToolMessage ? m.content : null))
              .nonNulls,
          ['ok', unansweredToolCallResult],
        );
      },
    );
  });
}
