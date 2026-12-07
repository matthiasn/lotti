import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_strategy.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';

const _agentId = 'day-agent-001';
const _threadId = 'thread-001';
const _runKey = 'run-key-001';

extension _AnyObservationStrings on glados.Any {
  /// A non-empty list (1–6) of non-empty letter/digit strings. Letter/digit
  /// only means `trim()` is a no-op, so each generated string is accepted
  /// verbatim by `record_observations`.
  glados.Generator<List<String>> get nonEmptyObservationStrings =>
      glados.ListAnys(this).listWithLengthInRange(
        1,
        6,
        glados.StringAnys(this).nonEmptyLetterOrDigits,
      );
}

ToolCall _toolCall({
  required String name,
  required Map<String, dynamic> args,
  String id = 'call-1',
  String? rawArguments,
}) {
  return ToolCall(
    id: id,
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: rawArguments ?? jsonEncode(args),
    ),
  );
}

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentSyncService syncService;
  late MockConversationManager manager;
  late MockDomainLogger domainLogger;

  DayAgentStrategy strategy({
    DayAgentToolHandler? handler,
    Set<String> terminalToolNames = const {},
    bool requiresAttentionBeforeClosedDraft = false,
    DayChatContext? chat,
  }) {
    return DayAgentStrategy(
      syncService: syncService,
      agentId: _agentId,
      threadId: _threadId,
      runKey: _runKey,
      domainLogger: domainLogger,
      terminalToolNames: terminalToolNames,
      requiresAttentionBeforeClosedDraft: requiresAttentionBeforeClosedDraft,
      chat: chat,
      executeToolHandler:
          handler ??
          (_, _, _) async => const DayAgentToolResult(
            success: true,
            output: 'ok',
          ),
    );
  }

  setUp(() {
    syncService = MockAgentSyncService();
    manager = MockConversationManager();
    domainLogger = MockDomainLogger();
    when(() => syncService.upsertEntity(any())).thenAnswer((_) async {});
  });

  group('DayAgentStrategy', () {
    test('records structured and string observations', () async {
      final sut = strategy();

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.recordObservations,
            args: {
              'observations': [
                '  User starts planning around coffee. ',
                {
                  'text': 'Morning wake was useful.',
                  'priority': 'notable',
                  'category': 'operational',
                },
              ],
            },
          ),
        ],
        manager: manager,
      );

      final observations = sut.extractObservations();
      expect(observations, hasLength(2));
      expect(observations[0].text, 'User starts planning around coffee.');
      expect(observations[0].priority, ObservationPriority.routine);
      expect(observations[1].text, 'Morning wake was useful.');
      expect(observations[1].priority, ObservationPriority.notable);
      expect(observations[1].category, ObservationCategory.operational);
      verify(
        () => manager.addToolResponse(
          toolCallId: 'call-1',
          response: 'Recorded 2 observation(s).',
        ),
      ).called(1);
    });

    // Property: a record_observations call with any non-empty list of
    // already-trimmed strings yields exactly those strings as observations,
    // in input order, with defaults applied. This also pins that the projection
    // does NOT de-duplicate — identical strings each produce an observation
    // (correcting the "no duplicates" claim; the source keeps every accepted
    // item). Generated strings are letter/digit only, so trim() is a no-op.
    glados.Glados(glados.any.nonEmptyObservationStrings).test(
      'extractObservations returns every accepted string in order',
      (strings) async {
        final sut = strategy();

        await sut.processToolCalls(
          toolCalls: [
            _toolCall(
              name: DayAgentToolNames.recordObservations,
              args: {'observations': strings},
            ),
          ],
          manager: manager,
        );

        final observations = sut.extractObservations();
        expect(
          observations.map((o) => o.text).toList(),
          equals(strings),
          reason: 'strings=$strings',
        );
        expect(
          observations.every(
            (o) =>
                o.priority == ObservationPriority.routine &&
                o.category == ObservationCategory.operational,
          ),
          isTrue,
          reason: 'strings=$strings',
        );
      },
      tags: 'glados',
    );

    test('reply_to_user keeps one trimmed answer per wake, logs no generic '
        'action, and refuses an empty or second reply', () async {
      final sut = strategy();

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.replyToUser,
            args: {'message': '   '},
          ),
          _toolCall(
            id: 'call-2',
            name: DayAgentToolNames.replyToUser,
            args: {'message': '  Drafted your day.  '},
          ),
          _toolCall(
            id: 'call-3',
            name: DayAgentToolNames.replyToUser,
            args: {'message': 'Again'},
          ),
        ],
        manager: manager,
      );

      expect(sut.replyToUser, 'Drafted your day.');
      String responseTo(String id) =>
          verify(
                () => manager.addToolResponse(
                  toolCallId: id,
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(responseTo('call-1'), contains('non-empty message'));
      expect(responseTo('call-2'), 'Reply delivered.');
      expect(responseTo('call-3'), contains('once per wake'));
      // The workflow writes the one reply row the chat shows; the strategy
      // logs no action for it.
      final written = verify(
        () => syncService.upsertEntity(captureAny()),
      ).captured.whereType<AgentMessageEntity>();
      expect(
        written.where((m) => m.kind == AgentMessageKind.action),
        isEmpty,
      );
    });

    test('the chat reply carries the replies it offers to tap and what this '
        'wake proposed — the tasks, then the plan change — not a task a tool '
        'failed to propose', () async {
      final sut = strategy(
        handler: (toolName, args, _) async => switch (args['title']) {
          null => const DayAgentToolResult(
            success: true,
            output: '{"changeSetId":"cs-1","items":[]}',
          ),
          'Call the vet' => const DayAgentToolResult(
            success: true,
            output: '{"proposalId":"day_task:vet","title":"Call the vet"}',
          ),
          'Water plants' => const DayAgentToolResult(
            success: true,
            output: '{"proposalId":"day_task:water"}',
          ),
          _ => const DayAgentToolResult(
            success: false,
            output: 'Error: category gone does not exist',
          ),
        },
      );
      expect(sut.chatReply, isNull);

      await sut.processToolCalls(
        toolCalls: [
          for (final (index, title) in [
            'Call the vet',
            'Lost one',
            'Water plants',
          ].indexed)
            _toolCall(
              id: 'propose-task-$index',
              name: DayAgentToolNames.proposeTask,
              args: {'dayId': 'day', 'title': title, 'category': 'home'},
            ),
          _toolCall(
            id: 'propose',
            name: DayAgentToolNames.proposePlanDiff,
            args: {'dayId': 'day', 'changes': <Object?>[]},
          ),
          _toolCall(
            id: 'reply',
            name: DayAgentToolNames.replyToUser,
            args: {
              'message': 'Filed both. Morning or afternoon?',
              'quick_replies': ['Morning', ' Afternoon ', 'Morning'],
            },
          ),
        ],
        manager: manager,
      );

      final reply = sut.chatReply!;
      expect(reply.text, 'Filed both. Morning or afternoon?');
      expect(reply.quickReplies, ['Morning', 'Afternoon']);
      expect(reply.proposalIds, ['day_task:vet', 'day_task:water', 'cs-1']);
    });

    test('the replies to tap are the non-blank strings offered, trimmed, '
        'each once, at most three', () {
      expect(dayChatQuickReplies(null), isEmpty);
      expect(dayChatQuickReplies('Yes'), isEmpty);
      expect(dayChatQuickReplies([' a ', '', 3, 'b', 'a', 'c', 'd']), [
        'a',
        'b',
        'c',
      ]);
    });

    test('rejects empty observation lists', () async {
      final sut = strategy();

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.recordObservations,
            args: {'observations': <Object?>[]},
          ),
        ],
        manager: manager,
      );

      expect(sut.extractObservations(), isEmpty);
      final response =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(response, contains('non-empty array'));
    });

    test('rejects tool arguments that are not a JSON object', () async {
      final sut = strategy();

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.recordObservations,
            args: const {},
            rawArguments: '[]',
          ),
        ],
        manager: manager,
      );

      expect(sut.extractObservations(), isEmpty);
      final response =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(response, contains('invalid arguments format'));
      expect(response, contains('FormatException'));
    });

    test('rejects observation lists without valid text', () async {
      final sut = strategy();

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.recordObservations,
            args: const {
              'observations': [
                '   ',
                {'text': '  ', 'priority': 'notable'},
                {'category': 'operational'},
                42,
              ],
            },
          ),
        ],
        manager: manager,
      );

      expect(sut.extractObservations(), isEmpty);
      final response =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(response, contains('no valid observations'));
    });

    test('delegates set_next_wake to the workflow handler', () async {
      final seen = <String, Map<String, dynamic>>{};
      final sut = strategy(
        handler: (toolName, args, _) async {
          seen[toolName] = args;
          return const DayAgentToolResult(
            success: true,
            output: 'scheduled',
          );
        },
      );

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.setNextWake,
            args: {
              'at': '2026-05-25T06:30:00',
              'reason': 'Warm the day before capture.',
            },
          ),
        ],
        manager: manager,
      );

      expect(
        seen[DayAgentToolNames.setNextWake],
        {
          'at': '2026-05-25T06:30:00',
          'reason': 'Warm the day before capture.',
        },
      );
      verify(
        () => manager.addToolResponse(
          toolCallId: 'call-1',
          response: 'scheduled',
        ),
      ).called(1);
    });

    test('delegates capture/reconcile tools to the workflow handler', () async {
      final seen = <String, Map<String, dynamic>>{};
      final sut = strategy(
        handler: (toolName, args, _) async {
          seen[toolName] = args;
          return const DayAgentToolResult(
            success: true,
            output: '{"candidates":[]}',
          );
        },
      );

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.matchToCorpus,
            args: {'phrase': 'prep demo'},
          ),
        ],
        manager: manager,
      );

      expect(
        seen[DayAgentToolNames.matchToCorpus],
        {'phrase': 'prep demo'},
      );
      verify(
        () => manager.addToolResponse(
          toolCallId: 'call-1',
          response: '{"candidates":[]}',
        ),
      ).called(1);
    });

    for (final terminalTool in [
      DayAgentToolNames.parseCaptureToItems,
      DayAgentToolNames.draftDayPlan,
    ]) {
      test(
        'completes the conversation after accepted $terminalTool',
        () async {
          final sut = strategy(
            terminalToolNames: {terminalTool},
            handler: (toolName, _, _) async => DayAgentToolResult(
              success: true,
              output: toolName == DayAgentToolNames.parseCaptureToItems
                  ? '{"captureId":"capture-1","items":[]}'
                  : '{"planId":"plan-1"}',
            ),
          );

          final action = await sut.processToolCalls(
            toolCalls: [
              _toolCall(name: terminalTool, args: const {}),
            ],
            manager: manager,
          );

          expect(action, ConversationAction.complete);
        },
      );

      test(
        'continues after rejected $terminalTool so the model can repair it',
        () async {
          final sut = strategy(
            terminalToolNames: {terminalTool},
            handler: (_, _, _) async => const DayAgentToolResult(
              success: false,
              output: 'invalid tool payload',
            ),
          );

          final action = await sut.processToolCalls(
            toolCalls: [
              _toolCall(name: terminalTool, args: const {}),
            ],
            manager: manager,
          );

          expect(action, ConversationAction.continueConversation);
        },
      );
    }

    test(
      'a successful artifact is non-terminal outside its wake mode',
      () async {
        final sut = strategy(
          handler: (_, _, _) async => const DayAgentToolResult(
            success: true,
            output: '{"planId":"plan-1"}',
          ),
        );

        final action = await sut.processToolCalls(
          toolCalls: [
            _toolCall(name: DayAgentToolNames.draftDayPlan, args: const {}),
          ],
          manager: manager,
        );

        expect(sut.didPersistDraftDayPlan, isTrue);
        expect(action, ConversationAction.continueConversation);
      },
    );

    test(
      'does not execute calls after a terminal artifact in one batch',
      () async {
        final handledTools = <String>[];
        final recordedEntities = <AgentDomainEntity>[];
        when(() => syncService.upsertEntity(any())).thenAnswer((invocation) {
          recordedEntities.add(
            invocation.positionalArguments.single as AgentDomainEntity,
          );
          return Future<void>.value();
        });
        final sut = strategy(
          terminalToolNames: const {DayAgentToolNames.draftDayPlan},
          handler: (toolName, _, _) async {
            handledTools.add(toolName);
            return const DayAgentToolResult(
              success: true,
              output: '{"planId":"plan-1"}',
            );
          },
        );

        final action = await sut.processToolCalls(
          toolCalls: [
            _toolCall(
              name: DayAgentToolNames.draftDayPlan,
              args: const {},
              id: 'draft-call',
            ),
            _toolCall(
              name: DayAgentToolNames.raiseDayStatus,
              args: const {},
              id: 'status-call',
            ),
          ],
          manager: manager,
        );

        expect(action, ConversationAction.complete);
        expect(handledTools, [DayAgentToolNames.draftDayPlan]);
        final skippedResponse =
            verify(
                  () => manager.addToolResponse(
                    toolCallId: 'status-call',
                    response: captureAny(named: 'response'),
                  ),
                ).captured.single
                as String;
        expect(skippedResponse, contains('skipped because terminal tool'));

        final skippedMessages = recordedEntities
            .whereType<AgentMessageEntity>()
            .where(
              (entity) =>
                  entity.metadata.toolName == DayAgentToolNames.raiseDayStatus,
            )
            .toList();
        expect(
          skippedMessages.map((entity) => entity.kind),
          [AgentMessageKind.action, AgentMessageKind.toolResult],
        );
        expect(
          skippedMessages.last.metadata.errorMessage,
          contains('skipped because terminal tool'),
        );
      },
    );

    const chat = DayChatContext(
      pendingMessages: ['Plan tomorrow for me.'],
      dialogue: [],
      appointments: [],
      leftovers: [],
    );

    test('a chat turn that names create_task_from_phrase anyway creates '
        'nothing: the call is refused before it runs', () async {
      final ran = <String>[];
      final sut = strategy(
        chat: chat,
        handler: (toolName, _, _) async {
          ran.add(toolName);
          return const DayAgentToolResult(success: true, output: 'ok');
        },
      );

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.createTaskFromPhrase,
            args: {'phrase': 'Call the vet', 'category': 'home'},
          ),
        ],
        manager: manager,
      );

      expect(ran, isEmpty);
      final response =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(response, contains('propose_task'));
    });

    test('a chat reply after no plan change is held, not delivered, and '
        'the reply after a change replaces it', () async {
      final sut = strategy(chat: chat);
      ToolCall reply(String text, String id) => _toolCall(
        name: DayAgentToolNames.replyToUser,
        args: {'message': text},
        id: id,
      );

      await sut.processToolCalls(
        toolCalls: [reply('I proposed it.', 'r1')],
        manager: manager,
      );
      expect(sut.replyToUser, 'I proposed it.');
      final held =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'r1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(held, startsWith('Reply held'));

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.proposePlanDiff,
            args: const {'changes': <Object?>[]},
            id: 'p1',
          ),
          reply('Proposed: the walk moves.', 'r2'),
        ],
        manager: manager,
      );
      expect(sut.replyToUser, 'Proposed: the walk moves.');
      verify(
        () => manager.addToolResponse(
          toolCallId: 'r2',
          response: 'Reply delivered.',
        ),
      ).called(1);
    });

    test('a chat reply after a plan change is delivered at once', () async {
      final sut = strategy(chat: chat);
      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.proposePlanDiff,
            args: const {'changes': <Object?>[]},
            id: 'p1',
          ),
          _toolCall(
            name: DayAgentToolNames.replyToUser,
            args: const {'message': 'Done.'},
            id: 'r1',
          ),
        ],
        manager: manager,
      );
      verify(
        () => manager.addToolResponse(
          toolCallId: 'r1',
          response: 'Reply delivered.',
        ),
      ).called(1);
    });

    test('a draft the chat refuses is never written, and the model is '
        'told why', () async {
      final handledTools = <String>[];
      final sut = strategy(
        chat: chat,
        handler: (toolName, _, _) async {
          handledTools.add(toolName);
          return const DayAgentToolResult(success: true, output: 'ok');
        },
      );

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(
            name: DayAgentToolNames.draftDayPlan,
            args: const {'blocks': <Object?>[]},
            id: 'draft-call',
          ),
          _toolCall(
            name: DayAgentToolNames.raiseDayStatus,
            args: const {'status': 'onTrack', 'blocks': <Object?>[]},
            id: 'status-call',
          ),
        ],
        manager: manager,
      );

      expect(sut.didPersistDraftDayPlan, isFalse);
      // Only drafts are checked.
      expect(handledTools, [DayAgentToolNames.raiseDayStatus]);
      final refusal =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'draft-call',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(refusal, contains('askedFor'));
    });

    test(
      'normalizes a successful batched attention status before retrying a '
      'premature closed terminal draft',
      () async {
        final handledTools = <String>[];
        final sut = strategy(
          terminalToolNames: const {DayAgentToolNames.draftDayPlan},
          requiresAttentionBeforeClosedDraft: true,
          handler: (toolName, _, _) async {
            handledTools.add(toolName);
            return const DayAgentToolResult(success: true, output: 'ok');
          },
        );

        final firstAction = await sut.processToolCalls(
          toolCalls: [
            _toolCall(
              name: DayAgentToolNames.draftDayPlan,
              args: const {
                'blocks': <Object?>[
                  {'id': 'baseline-block'},
                ],
              },
              id: 'draft-call',
            ),
            _toolCall(
              name: DayAgentToolNames.raiseDayStatus,
              args: const {'status': ' attentionNeeded '},
              id: 'status-call',
            ),
          ],
          manager: manager,
        );

        expect(firstAction, ConversationAction.continueConversation);
        expect(sut.didPersistDraftDayPlan, isFalse);
        expect(handledTools, [DayAgentToolNames.raiseDayStatus]);
        final prematureResponse =
            verify(
                  () => manager.addToolResponse(
                    toolCallId: 'draft-call',
                    response: captureAny(named: 'response'),
                  ),
                ).captured.single
                as String;
        expect(prematureResponse, contains('attentionNeeded'));

        final retryAction = await sut.processToolCalls(
          toolCalls: [
            _toolCall(
              name: DayAgentToolNames.draftDayPlan,
              args: const {
                'blocks': <Object?>[
                  {'id': 'baseline-block'},
                ],
              },
              id: 'retry-draft-call',
            ),
          ],
          manager: manager,
        );

        expect(retryAction, ConversationAction.complete);
        expect(sut.didPersistDraftDayPlan, isTrue);
        expect(handledTools, [
          DayAgentToolNames.raiseDayStatus,
          DayAgentToolNames.draftDayPlan,
        ]);
      },
    );

    test('unknown tools receive an error response', () async {
      final sut = strategy();

      await sut.processToolCalls(
        toolCalls: [
          _toolCall(name: 'missing_tool', args: const {}),
        ],
        manager: manager,
      );

      final response =
          verify(
                () => manager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(response, contains('unknown tool'));
    });

    test('uses the conversation manager continuation policy', () {
      final sut = strategy();

      when(() => manager.canContinue()).thenReturn(true);
      expect(sut.shouldContinue(manager), isTrue);

      // The strategy must mirror the manager verdict in both directions, not
      // just hard-code `true`: when the manager is exhausted, the wake stops.
      when(() => manager.canContinue()).thenReturn(false);
      expect(sut.shouldContinue(manager), isFalse);

      expect(
        sut.getContinuationPrompt(manager),
        contains('schedule the next wake'),
      );
    });

    // Tool processing persists four entities in order — assistant/thought
    // (write 1), the action payload + action message (writes 2 and 3), and the
    // tool-result (write 4). A failure at any single write must be absorbed:
    // the tool response still reaches the manager and the failure is logged.
    // The three positions exercise the three distinct error-logging branches
    // (`_logPersistenceError` for thought/tool-result, the dedicated catch for
    // the action message) without copy-pasting the surrounding harness.
    for (final scenario in [
      const _PersistenceFailureScenario(
        failAt: 1,
        observationText: 'Keep the wake useful.',
        expectedResponse: 'Recorded 1 observation(s).',
        expectedLog: 'assistant/thought',
      ),
      const _PersistenceFailureScenario(
        failAt: 2,
        observationText: 'Keep action logging best-effort.',
        expectedResponse: 'Recorded 1 observation(s).',
        expectedLog: 'action message',
      ),
      const _PersistenceFailureScenario(
        failAt: 4,
        toolName: 'missing_tool',
        expectedResponse: 'unknown tool',
        expectedLog: 'tool-result',
      ),
    ]) {
      test(
        'continues processing when write ${scenario.failAt} fails '
        '(${scenario.expectedLog})',
        () async {
          final writes = stubWritesFailingAt(scenario.failAt, syncService);
          final sut = strategy();

          await sut.processToolCalls(
            toolCalls: [
              if (scenario.observationText != null)
                _toolCall(
                  name: DayAgentToolNames.recordObservations,
                  args: {
                    'observations': [scenario.observationText],
                  },
                )
              else
                _toolCall(name: scenario.toolName!, args: const {}),
            ],
            manager: manager,
          );

          // The whole write sequence is attempted even though one throws.
          expect(writes.attempts, greaterThanOrEqualTo(scenario.failAt));
          // record_observations still accumulates the observation; the
          // unknown-tool case records nothing.
          if (scenario.observationText != null) {
            expect(
              sut.extractObservations().single.text,
              scenario.observationText,
            );
          } else {
            expect(sut.extractObservations(), isEmpty);
          }
          // Processing did not abort on the persistence failure: the tool
          // response still reached the manager with the expected content.
          final response =
              verify(
                    () => manager.addToolResponse(
                      toolCallId: 'call-1',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, contains(scenario.expectedResponse));
          // …and the failed write was logged from the correct branch.
          final errorMessage =
              verify(
                    () => domainLogger.error(
                      any(),
                      any(),
                      message: captureAny(named: 'message'),
                      stackTrace: any(named: 'stackTrace'),
                      subDomain: any(named: 'subDomain'),
                    ),
                  ).captured.single
                  as String;
          expect(errorMessage, contains(scenario.expectedLog));
        },
      );
    }
  });
}

/// Parameterizes the three single-write persistence-failure positions in
/// [DayAgentStrategy.processToolCalls]: thought (1), action message (2), and
/// tool-result (4). Either [observationText] (a `record_observations` call) or
/// [toolName] (any other tool) drives the call.
class _PersistenceFailureScenario {
  const new({
    required this.failAt,
    required this.expectedResponse,
    required this.expectedLog,
    this.observationText,
    this.toolName,
  });

  final int failAt;
  final String? observationText;
  final String? toolName;
  final String expectedResponse;
  final String expectedLog;
}

/// Counts `upsertEntity` calls and throws on the `failAt`-th write so a single
/// persistence failure can be injected at a known position in the write order.
class _WriteCounter {
  int attempts = 0;
}

// ignore: library_private_types_in_public_api
_WriteCounter stubWritesFailingAt(int failAt, MockAgentSyncService sync) {
  final counter = _WriteCounter();
  when(() => sync.upsertEntity(any())).thenAnswer((_) async {
    counter.attempts++;
    if (counter.attempts == failAt) {
      throw StateError('write $failAt failed');
    }
  });
  return counter;
}
