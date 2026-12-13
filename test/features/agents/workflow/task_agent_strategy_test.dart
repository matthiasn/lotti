import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/model/pull_request_link_source.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/tools/task_agent_staged_tool_exposure.dart';
import 'package:lotti/features/agents/workflow/change_proposal_filter.dart';
import 'package:lotti/features/agents/workflow/change_set_builder.dart';
import 'package:lotti/features/agents/workflow/related_task_lookup.dart';
import 'package:lotti/features/agents/workflow/task_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/task_document_tool_handler.dart';
import 'package:lotti/features/agents/workflow/task_project_options.dart';
import 'package:lotti/features/agents/workflow/task_pull_request_candidates.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../test_utils.dart';

enum _GeneratedMigrationTargetShape { missing, hallucinated, explicit }

class _GeneratedSplitSequenceScenario {
  const new({
    required this.titleSeed,
    required this.itemCount,
    required this.flags,
    required this.targetShape,
  });

  static const _titles = [
    'Write rollout plan',
    'Prepare QA checklist',
    'Draft launch notes',
    'Review metrics',
  ];

  final int titleSeed;
  final int itemCount;
  final int flags;
  final _GeneratedMigrationTargetShape targetShape;

  String get title => _titles[titleSeed % _titles.length];
  bool get createBeforeMigration => flags & 1 == 0;
  bool get duplicateCreate => flags & 2 != 0;
  bool get paddedDuplicateTitle => flags & 4 != 0;

  Map<String, dynamic> get createArgs => {'title': title};

  Map<String, dynamic> get duplicateCreateArgs => {
    'title': paddedDuplicateTitle ? '  $title  ' : title,
  };

  String get rawTargetId => 'llm-target-${titleSeed % 17}';

  Map<String, dynamic> get migrateArgs {
    return {
      if (targetShape != _GeneratedMigrationTargetShape.missing)
        'targetTaskId': rawTargetId,
      'items': [
        for (var index = 0; index < itemCount; index++)
          {'id': 'item-$index', 'title': 'Item $index'},
      ],
    };
  }

  String expectedPlaceholder(String taskId) {
    return ChangeSetBuilder.deterministicPlaceholder(taskId, '$title||');
  }

  List<ToolCall> toolCalls() {
    final create = _toolCall(
      id: 'call-create',
      name: TaskAgentToolNames.createFollowUpTask,
      args: createArgs,
    );
    final duplicate = _toolCall(
      id: 'call-create-duplicate',
      name: TaskAgentToolNames.createFollowUpTask,
      args: duplicateCreateArgs,
    );
    final migrate = _toolCall(
      id: 'call-migrate',
      name: TaskAgentToolNames.migrateChecklistItems,
      args: migrateArgs,
    );

    if (createBeforeMigration) {
      return [create, if (duplicateCreate) duplicate, migrate];
    }
    return [migrate, create, if (duplicateCreate) duplicate];
  }

  @override
  String toString() {
    return '_GeneratedSplitSequenceScenario('
        'title: $title, '
        'itemCount: $itemCount, '
        'createBeforeMigration: $createBeforeMigration, '
        'duplicateCreate: $duplicateCreate, '
        'targetShape: $targetShape)';
  }
}

extension _AnyGeneratedSplitSequenceScenario on glados.Any {
  glados.Generator<_GeneratedMigrationTargetShape> get migrationTargetShape =>
      glados.AnyUtils(this).choose(_GeneratedMigrationTargetShape.values);

  glados.Generator<_GeneratedSplitSequenceScenario> get splitSequenceScenario =>
      glados.CombinableAny(this).combine4(
        glados.IntAnys(this).intInRange(0, 1000),
        glados.IntAnys(this).intInRange(1, 4),
        glados.IntAnys(this).intInRange(0, 7),
        migrationTargetShape,
        (
          int titleSeed,
          int itemCount,
          int flags,
          _GeneratedMigrationTargetShape targetShape,
        ) => _GeneratedSplitSequenceScenario(
          titleSeed: titleSeed,
          itemCount: itemCount,
          flags: flags,
          targetShape: targetShape,
        ),
      );
}

ToolCall _toolCall({
  required String id,
  required String name,
  required Map<String, dynamic> args,
}) {
  return ToolCall(
    id: id,
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: jsonEncode(args),
    ),
  );
}

/// Creates a [TaskAgentStrategy] with an attached [ChangeSetBuilder] and
/// optional [ResolveTaskMetadata] for metadata-redundancy tests.
///
/// File-level strategy bench: builds a [TaskAgentStrategy] with fixed stub
/// wiring, parameterized on only the parts individual tests vary.
///
/// Returns both the strategy and the builder so tests can inspect builder
/// state after processing tool calls. Pass [withChangeSetBuilder]: false for
/// tests that exercise the non-deferred wiring (the returned builder is then
/// unused by the strategy).
({TaskAgentStrategy strategy, ChangeSetBuilder builder}) _createStrategy({
  required MockAgentToolExecutor executor,
  required MockAgentSyncService syncService,
  ResolveTaskMetadata? resolveTaskMetadata,
  ChecklistItemStateResolver? checklistItemStateResolver,
  RelatedTaskLookup? relatedTasks,
  AgentMemoryRecall? memoryRecall,
  SuggestionRetractionService? retractionService,
  ExecuteToolHandler? executeToolHandler,
  ChangeSetBuilder? builder,
  bool withChangeSetBuilder = true,
  Future<Set<String>> Function()? resolveEditableTimeEntryIds,
  Future<String?> Function()? resolveRunningTimerId,
  Future<Map<String, Object?>?> Function(String entryId)?
  resolveTimeEntryFields,
  Future<String?> Function(String taskId)? resolveLinkableTaskTitle,
  Future<Set<String>> Function()? resolveExistingTaskRelations,
  Future<List<TaskProjectOption>> Function()? resolveCategoryProjects,
  Future<TaskPullRequestListing> Function()? resolveUnlinkedPullRequests,
  Future<String> Function()? refreshLinkedPullRequests,
  List<TaskDocumentSummary> taskDocuments = const [],
  Future<TaskDocumentText?> Function(String documentId)? readTaskDocument,
  SkillInferenceRunner? skillRunner,
  DocumentSkillLibrary? documentSkills,
  ResolvedProfile? profile,
  Future<void> Function()? flushChangeSet,
  TaskAgentStagedToolExposure? stagedToolExposure,
  DomainLogger? domainLogger,
  ResolveCategoryId? resolveCategoryId,
  List<String> priorObservationTexts = const [],
}) {
  const agentId = 'agent-001';
  const taskId = 'task-001';
  const threadId = 'thread-001';
  const runKey = 'run-key-001';

  final csBuilder =
      builder ??
      ChangeSetBuilder(
        agentId: agentId,
        taskId: taskId,
        threadId: threadId,
        runKey: runKey,
        checklistItemStateResolver: checklistItemStateResolver,
      );

  final strategy = TaskAgentStrategy(
    domainLogger: domainLogger ?? MockDomainLogger(),
    executor: executor,
    syncService: syncService,
    agentId: agentId,
    threadId: threadId,
    runKey: runKey,
    taskId: taskId,
    resolveCategoryId: resolveCategoryId ?? (_) async => 'cat-001',
    readVectorClock: (_) async => null,
    executeToolHandler:
        executeToolHandler ??
        (toolName, args, manager) async => const ToolExecutionResult(
          success: true,
          output: 'done',
          mutatedEntityId: taskId,
        ),
    changeSetBuilder: withChangeSetBuilder ? csBuilder : null,
    retractionService: retractionService,
    resolveTaskMetadata: resolveTaskMetadata,
    relatedTasks: relatedTasks,
    memoryRecall: memoryRecall,
    resolveEditableTimeEntryIds: resolveEditableTimeEntryIds,
    resolveRunningTimerId: resolveRunningTimerId,
    resolveTimeEntryFields: resolveTimeEntryFields,
    resolveLinkableTaskTitle: resolveLinkableTaskTitle,
    resolveExistingTaskRelations: resolveExistingTaskRelations,
    resolveCategoryProjects: resolveCategoryProjects,
    resolveUnlinkedPullRequests: resolveUnlinkedPullRequests,
    refreshLinkedPullRequests: refreshLinkedPullRequests,
    taskDocuments: taskDocuments,
    readTaskDocument: readTaskDocument,
    skillRunner: skillRunner,
    documentSkills: documentSkills,
    profile: profile,
    flushChangeSet: flushChangeSet,
    stagedToolExposure: stagedToolExposure,
    priorObservationTexts: priorObservationTexts,
  );

  return (strategy: strategy, builder: csBuilder);
}

void main() {
  late MockAgentSyncService mockSyncService;
  late MockAgentToolExecutor mockExecutor;
  late MockConversationManager mockManager;
  late TaskAgentStrategy strategy;
  late MockDomainLogger mockDomainLogger;

  const agentId = 'agent-001';
  const taskId = 'task-001';

  setUp(() {
    mockSyncService = MockAgentSyncService();
    mockExecutor = MockAgentToolExecutor();
    mockManager = MockConversationManager();

    registerFallbackValue(
      AgentDomainEntity.unknown(
        id: 'fallback',
        agentId: 'fallback',
        createdAt: DateTime(2024, 3, 15),
      ),
    );

    when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async => {});

    mockDomainLogger = MockDomainLogger();
    strategy = _createStrategy(
      executor: mockExecutor,
      syncService: mockSyncService,
      domainLogger: mockDomainLogger,
      withChangeSetBuilder: false,
      executeToolHandler: (toolName, args, manager) async =>
          const ToolExecutionResult(
            success: true,
            output: 'Tool executed successfully',
            mutatedEntityId: taskId,
          ),
    ).strategy;
  });

  group('TaskAgentStrategy', () {
    group('processToolCalls', () {
      test(
        'parses arguments, delegates to executor, feeds results back',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-1',
              type: 'function',
              function: FunctionCall(
                name: 'set_task_title',
                arguments: jsonEncode({'title': 'New Title'}),
              ),
            ),
          ];

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Title updated',
              mutatedEntityId: taskId,
            ),
          );

          final action = await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(action, ConversationAction.continueConversation);

          verify(
            () => mockExecutor.execute(
              toolName: 'set_task_title',
              args: {'title': 'New Title'},
              targetEntityId: taskId,
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).called(1);

          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-1',
              response: 'Title updated',
            ),
          ).called(1);
          final successfulMutations = strategy.extractSuccessfulMutations();
          expect(successfulMutations, hasLength(1));
          expect(
            successfulMutations.single.toolName,
            TaskAgentToolNames.setTaskTitle,
          );
          expect(successfulMutations.single.arguments, {
            'title': 'New Title',
          });
          expect(
            () => successfulMutations.add((
              toolName: 'other',
              arguments: const {},
            )),
            throwsUnsupportedError,
          );
          expect(
            () => successfulMutations.single.arguments['title'] = 'Changed',
            throwsUnsupportedError,
          );
        },
      );

      test('processes multiple tool calls sequentially', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-1',
            type: 'function',
            function: FunctionCall(
              name: 'set_task_title',
              arguments: jsonEncode({'title': 'Title'}),
            ),
          ),
          ToolCall(
            id: 'call-2',
            type: 'function',
            function: FunctionCall(
              name: 'update_task_priority',
              arguments: jsonEncode({'priority': 'P1'}),
            ),
          ),
        ];

        when(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'done',
          ),
        );

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        verify(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: taskId,
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).called(2);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: any(named: 'toolCallId'),
            response: 'done',
          ),
        ).called(2);
      });

      // The related-task tools are handled locally (they never reach the
      // executor); the scenarios differ only in the lookup's behaviour, the
      // tool, its arguments and the expected response.
      Future<String> runRelatedCall({
        required RelatedTaskLookup? lookup,
        required String toolName,
        required Map<String, dynamic> args,
      }) async {
        final relatedStrategy = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          withChangeSetBuilder: false,
          relatedTasks: lookup,
        ).strategy;

        await relatedStrategy.processToolCalls(
          toolCalls: [
            ToolCall(
              id: 'call-related',
              type: 'function',
              function: FunctionCall(
                name: toolName,
                arguments: jsonEncode(args),
              ),
            ),
          ],
          manager: mockManager,
        );

        // The local handlers must never reach the deferred-tool executor.
        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );
        return verify(
              () => mockManager.addToolResponse(
                toolCallId: 'call-related',
                response: captureAny(named: 'response'),
              ),
            ).captured.single
            as String;
      }

      /// A lookup that may read [readable] and, with [canSearch], search.
      MockRelatedTaskLookup lookupWith({
        Set<String> readable = const {},
        bool canSearch = true,
      }) {
        final lookup = MockRelatedTaskLookup();
        when(() => lookup.canSearch).thenReturn(canSearch);
        when(() => lookup.canRead(any())).thenAnswer(
          (invocation) =>
              readable.contains(invocation.positionalArguments.first),
        );
        return lookup;
      }

      group('search_memory', () {
        Future<String> runRecall(AgentMemoryRecall? recall) async {
          final recallStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            memoryRecall: recall,
          ).strategy;

          await recallStrategy.processToolCalls(
            toolCalls: [
              ToolCall(
                id: 'call-recall',
                type: 'function',
                function: FunctionCall(
                  name: TaskAgentToolNames.searchMemory,
                  arguments: jsonEncode({'query': 'north ridge'}),
                ),
              ),
            ],
            manager: mockManager,
          );

          // A recall is answered locally: it never reaches the executor.
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
          return verify(
                () => mockManager.addToolResponse(
                  toolCallId: 'call-recall',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
        }

        test(
          'answers with what the recall returns for the arguments',
          () async {
            Map<String, dynamic>? asked;
            final response = await runRecall((args) async {
              asked = args;
              return 'Found 1 memory match(es) for "north ridge"';
            });

            expect(asked, {'query': 'north ridge'});
            expect(response, 'Found 1 memory match(es) for "north ridge"');
          },
        );

        test('says it is unavailable on a wake with no recall wired', () async {
          expect(await runRecall(null), contains('unavailable on this wake'));
        });
      });

      group('find_related_tasks', () {
        test(
          'searches with the trimmed query and answers with the hits',
          () async {
            final lookup = lookupWith();
            when(
              () => lookup.find(taskId, 'the radio relay repair'),
            ).thenAnswer((_) async => '{"tasks":[{"id":"task-002"}]}');

            final response = await runRelatedCall(
              lookup: lookup,
              toolName: TaskAgentToolNames.findRelatedTasks,
              args: {'query': '  the radio relay repair '},
            );

            expect(response, '{"tasks":[{"id":"task-002"}]}');
          },
        );

        test('refuses an empty query without searching', () async {
          final lookup = lookupWith();

          final response = await runRelatedCall(
            lookup: lookup,
            toolName: TaskAgentToolNames.findRelatedTasks,
            args: {'query': '   '},
          );

          expect(response, contains('"query" must be a non-empty string'));
          verifyNever(() => lookup.find(any(), any()));
        });

        test(
          'says it is unavailable where search by meaning cannot run',
          () async {
            final response = await runRelatedCall(
              lookup: null,
              toolName: TaskAgentToolNames.findRelatedTasks,
              args: {'query': 'relay'},
            );

            expect(response, contains('is not available'));
          },
        );

        test('says it is unavailable when the lookup reads linked tasks '
            'only', () async {
          final lookup = lookupWith(readable: {'task-002'}, canSearch: false);

          final response = await runRelatedCall(
            lookup: lookup,
            toolName: TaskAgentToolNames.findRelatedTasks,
            args: {'query': 'relay'},
          );

          expect(response, contains('is not available'));
          verifyNever(() => lookup.find(any(), any()));
        });

        test('answers with an error when the search throws', () async {
          final lookup = lookupWith();
          when(
            () => lookup.find(any(), any()),
          ).thenThrow(Exception('store closed'));

          final response = await runRelatedCall(
            lookup: lookup,
            toolName: TaskAgentToolNames.findRelatedTasks,
            args: {'query': 'relay'},
          );

          expect(response, contains('search failed'));
        });
      });

      group('get_task_tldr and get_task_report', () {
        for (final (tool, isReport) in [
          (TaskAgentToolNames.getTaskTldr, false),
          (TaskAgentToolNames.getTaskReport, true),
        ]) {
          void stubRead(
            MockRelatedTaskLookup lookup,
            Future<String?> Function() answer,
          ) {
            if (isReport) {
              when(() => lookup.report(any())).thenAnswer((_) => answer());
            } else {
              when(() => lookup.tldr(any())).thenAnswer((_) => answer());
            }
          }

          test(
            '$tool reads a task this wake shows, at its own depth',
            () async {
              final lookup = lookupWith(readable: {'task-002'});
              when(
                () => lookup.tldr('task-002'),
              ).thenAnswer((_) async => '{"id":"task-002","tldr":"short"}');
              when(
                () => lookup.report('task-002'),
              ).thenAnswer((_) async => '{"id":"task-002","report":"long"}');

              final response = await runRelatedCall(
                lookup: lookup,
                toolName: tool,
                args: {'taskId': ' task-002 '},
              );

              expect(
                response,
                isReport
                    ? '{"id":"task-002","report":"long"}'
                    : '{"id":"task-002","tldr":"short"}',
              );
              if (isReport) {
                verifyNever(() => lookup.tldr(any()));
              } else {
                verifyNever(() => lookup.report(any()));
              }
            },
          );

          test('$tool reads a linked task where search cannot run', () async {
            final lookup = lookupWith(
              readable: {'linked-1'},
              canSearch: false,
            );
            stubRead(lookup, () async => '{"id":"linked-1"}');

            final response = await runRelatedCall(
              lookup: lookup,
              toolName: tool,
              args: {'taskId': 'linked-1'},
            );

            expect(response, '{"id":"linked-1"}');
          });

          test('$tool refuses the current task', () async {
            final lookup = lookupWith(readable: {taskId});

            final response = await runRelatedCall(
              lookup: lookup,
              toolName: tool,
              args: {'taskId': taskId},
            );

            expect(response, contains('cannot be used for the current task'));
            verifyNever(() => lookup.tldr(any()));
            verifyNever(() => lookup.report(any()));
          });

          test('$tool refuses a task neither linked nor found', () async {
            final lookup = lookupWith(readable: {'task-002'});

            final response = await runRelatedCall(
              lookup: lookup,
              toolName: tool,
              args: {'taskId': 'task-999'},
            );

            expect(
              response,
              contains(
                'is neither listed in Linked Tasks nor returned by '
                'find_related_tasks',
              ),
            );
            verifyNever(() => lookup.tldr(any()));
            verifyNever(() => lookup.report(any()));
          });

          test('$tool refuses an empty id, and answers that it is unavailable '
              'without a lookup', () async {
            expect(
              await runRelatedCall(
                lookup: lookupWith(),
                toolName: tool,
                args: {'taskId': ' '},
              ),
              contains('"taskId" must be a non-empty string'),
            );
            clearInteractions(mockManager);
            expect(
              await runRelatedCall(
                lookup: null,
                toolName: tool,
                args: {'taskId': 'task-002'},
              ),
              contains('is not available'),
            );
          });

          for (final (label, answer) in [
            ('returns nothing', () async => null),
            ('throws', () async => throw Exception('DB connection lost')),
          ]) {
            test(
              '$tool answers with an error when the lookup $label',
              () async {
                final lookup = lookupWith(readable: {'task-002'});
                stubRead(lookup, answer);

                final response = await runRelatedCall(
                  lookup: lookup,
                  toolName: tool,
                  args: {'taskId': 'task-002'},
                );

                expect(response, contains('could not be read'));
              },
            );
          }
        }
      });

      test('records error and continues on invalid JSON arguments', () async {
        final toolCalls = [
          const ToolCall(
            id: 'call-bad',
            type: 'function',
            function: FunctionCall(
              name: 'set_task_title',
              arguments: '{invalid json!!!',
            ),
          ),
          ToolCall(
            id: 'call-good',
            type: 'function',
            function: FunctionCall(
              name: 'update_task_priority',
              arguments: jsonEncode({'priority': 'P2'}),
            ),
          ),
        ];

        when(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'done',
          ),
        );

        final action = await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(action, ConversationAction.continueConversation);

        // The bad call should get an error response
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-bad',
            response: any(
              named: 'response',
              that: startsWith(
                'Error: invalid arguments format — expected a JSON object.',
              ),
            ),
          ),
        ).called(1);

        // The good call should still be executed
        verify(
          () => mockExecutor.execute(
            toolName: 'update_task_priority',
            args: {'priority': 'P2'},
            targetEntityId: taskId,
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).called(1);

        // Persists a tool result message for the error
        verify(
          () => mockSyncService.upsertEntity(any()),
        ).called(greaterThanOrEqualTo(2));
        verify(
          () => mockDomainLogger.log(
            LogDomain.agentWorkflow,
            any(
              that: allOf(
                contains('Failed to parse tool call arguments'),
                contains('errorType=FormatException'),
              ),
            ),
            subDomain: 'TaskAgentStrategy',
            level: InsightLevel.warn,
          ),
        ).called(1);
        verifyNever(
          () => mockDomainLogger.error(
            any(),
            any(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
            message: any(named: 'message'),
          ),
        );
      });

      // JSON-recovery scenarios share one harness: stub the executor, fire a
      // single tool call carrying [rawArguments], then either verify the
      // recovered args reached the executor or that parsing failed cleanly.
      Future<void> runRecovery({
        required String rawArguments,
        required String toolName,
        Map<String, dynamic>? expectedArgs, // null → expect a parse failure
      }) async {
        when(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).thenAnswer(
          (_) async =>
              const ToolExecutionResult(success: true, output: 'recovery-ok'),
        );

        final action = await strategy.processToolCalls(
          toolCalls: [
            ToolCall(
              id: 'call-recovery',
              type: 'function',
              function: FunctionCall(
                name: toolName,
                arguments: rawArguments,
              ),
            ),
          ],
          manager: mockManager,
        );

        expect(action, ConversationAction.continueConversation);

        if (expectedArgs != null) {
          // Executor must receive the clean extracted map, not the raw text.
          verify(
            () => mockExecutor.execute(
              toolName: toolName,
              args: expectedArgs,
              targetEntityId: taskId,
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).called(1);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-recovery',
              response: 'recovery-ok',
            ),
          ).called(1);
        } else {
          // Parsing failed entirely — the executor is never reached.
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-recovery',
              response: any(
                named: 'response',
                that: startsWith(
                  'Error: invalid arguments format — expected a JSON object.',
                ),
              ),
            ),
          ).called(1);
        }
      }

      test(
        'recovers arguments from markdown code-fenced JSON (local model quirk)',
        () => runRecovery(
          // Some local models wrap the JSON in a markdown code fence.
          rawArguments: '```json\n{"priority": "P0"}\n```',
          toolName: 'update_task_priority',
          expectedArgs: {'priority': 'P0'},
        ),
      );

      test(
        'recovers arguments from JSON object embedded in trailing text',
        () => runRecovery(
          // The balanced-brace extractor must isolate the JSON object from
          // trailing explanation text.
          rawArguments:
              '{"status": "IN_PROGRESS"} (setting task to in progress)',
          toolName: 'set_task_status',
          expectedArgs: {'status': 'IN_PROGRESS'},
        ),
      );

      test(
        'recovers via brace extraction when fenced JSON inner content is '
        'invalid',
        () => runRecovery(
          // The fence matches but its inner content is not valid JSON; the
          // valid object trailing the fence is recovered instead.
          rawArguments: '```json\nnot valid json\n```\n{"priority": "P3"}',
          toolName: 'update_task_priority',
          expectedArgs: {'priority': 'P3'},
        ),
      );

      test(
        'returns error when balanced-brace candidate is not valid JSON',
        () => runRecovery(
          // Braces balance but the content between them is not valid JSON,
          // so every recovery attempt fails.
          rawArguments: '{not: valid, json}',
          toolName: 'update_task_priority',
        ),
      );

      test('persists assistant message before processing tool calls', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-1',
            type: 'function',
            function: FunctionCall(
              name: 'set_task_title',
              arguments: jsonEncode({'title': 'T'}),
            ),
          ),
        ];

        when(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'ok',
          ),
        );

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // At least one upsertEntity call for the assistant message
        verify(
          () => mockSyncService.upsertEntity(any()),
        ).called(greaterThanOrEqualTo(1));
      });
    });

    group('record_observations tool', () {
      test('accumulates observations from tool call', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-obs',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': ['Pattern A', 'Pattern B'],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final obs = strategy.extractObservations();
        expect(obs.map((o) => o.text).toList(), ['Pattern A', 'Pattern B']);
        // Legacy bare strings default to routine/operational.
        expect(obs[0].priority, ObservationPriority.routine);
        expect(obs[0].category, ObservationCategory.operational);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-obs',
            response: 'Recorded 2 observation(s).',
          ),
        ).called(1);
      });

      ToolCall observationCall(List<String> notes) => ToolCall(
        id: 'call-obs',
        type: 'function',
        function: FunctionCall(
          name: 'record_observations',
          arguments: jsonEncode({'observations': notes}),
        ),
      );

      test("skips a repeat of an earlier wake's note and says so", () async {
        final strategy = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          priorObservationTexts: const ['The ice floe survey is settled.'],
        ).strategy;

        await strategy.processToolCalls(
          toolCalls: [
            observationCall([
              'the ice floe survey is settled',
              'The fish count moved to Friday.',
            ]),
          ],
          manager: mockManager,
        );

        expect(
          strategy.extractObservations().map((o) => o.text),
          ['The fish count moved to Friday.'],
        );
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-obs',
            response:
                'Recorded 1 observation(s); skipped 1: "the ice floe survey '
                'is settled" is already recorded.',
          ),
        ).called(1);
      });

      test('a call with only repeats records nothing and answers with an '
          'error', () async {
        await strategy.processToolCalls(
          toolCalls: [
            observationCall(['Ice is thin.']),
          ],
          manager: mockManager,
        );
        await strategy.processToolCalls(
          toolCalls: [
            observationCall(['ICE is thin']),
          ],
          manager: mockManager,
        );

        expect(strategy.extractObservations(), hasLength(1));
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-obs',
            response:
                'Error: nothing recorded — "ICE is thin" is already '
                'recorded. Record nothing when nothing is new.',
          ),
        ).called(1);
      });

      test('accumulates across multiple tool calls', () async {
        final firstBatch = [
          ToolCall(
            id: 'call-1',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': ['Note 1'],
              }),
            ),
          ),
        ];

        final secondBatch = [
          ToolCall(
            id: 'call-2',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': ['Note 2', 'Note 3'],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: firstBatch,
          manager: mockManager,
        );
        await strategy.processToolCalls(
          toolCalls: secondBatch,
          manager: mockManager,
        );

        expect(
          strategy.extractObservations().map((o) => o.text).toList(),
          ['Note 1', 'Note 2', 'Note 3'],
        );
      });

      test('filters empty strings from observations', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-obs',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': ['Valid', '', '  ', 'Also valid'],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(
          strategy.extractObservations().map((o) => o.text).toList(),
          ['Valid', 'Also valid'],
        );
      });

      test('filters non-string values from observations', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-obs',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': ['Valid', 42, null, 'Also valid'],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(
          strategy.extractObservations().map((o) => o.text).toList(),
          ['Valid', 'Also valid'],
        );
      });

      // An empty call is refused, so the model resends real observations
      // instead of being told it recorded nothing.
      test('refuses an empty observations array', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-obs',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': <String>[],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractObservations(), isEmpty);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-obs',
            response: 'Error: "observations" must be a non-empty array.',
          ),
        ).called(1);
      });

      test('handles null JSON arguments gracefully', () async {
        // When the LLM sends literal 'null' as arguments, jsonDecode returns
        // null which is not a Map — caught at the parsing stage.
        final toolCalls = [
          ToolCall(
            id: 'call-null-args',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode(null),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // null is not a Map<String, dynamic> → invalid format error.
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-null-args',
            response: any(
              named: 'response',
              that: startsWith(
                'Error: invalid arguments format — expected a JSON object.',
              ),
            ),
          ),
        ).called(1);
      });

      test('returns error when observations is not an array', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-obs',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': 'not an array',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractObservations(), isEmpty);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-obs',
            response: 'Error: "observations" must be a non-empty array.',
          ),
        ).called(1);
      });

      test('does not delegate to executor', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-obs',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': ['Note'],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );
      });
    });

    group('flag_unmet_request tool', () {
      Future<void> flag(String id, Map<String, dynamic> args) =>
          strategy.processToolCalls(
            toolCalls: [
              _toolCall(id: id, name: 'flag_unmet_request', args: args),
            ],
            manager: mockManager,
          );

      test('keeps the reason for the card and files the details as a '
          'critical grievance, without touching the task', () async {
        await flag('call-flag', {
          'reason': '  I could log only one of the five time blocks.  ',
          'details': 'create_time_entry took one entry per call.',
        });

        expect(
          strategy.extractUnmetRequestReason(),
          'I could log only one of the five time blocks.',
        );
        final obs = strategy.extractObservations().single;
        expect(obs.priority, ObservationPriority.critical);
        expect(obs.category, ObservationCategory.grievance);
        expect(
          obs.text,
          'Unmet request: I could log only one of the five time blocks.'
          '\n\ncreate_time_entry took one entry per call.',
        );
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-flag',
            response: any(named: 'response', that: startsWith('Flagged.')),
          ),
        ).called(1);
        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );
      });

      test('a second flag in one wake replaces the reason and keeps both '
          'details', () async {
        await flag('call-1', {'reason': 'First.', 'details': 'One.'});
        await flag('call-2', {'reason': 'Second.', 'details': 'Two.'});

        expect(strategy.extractUnmetRequestReason(), 'Second.');
        expect(strategy.extractObservations(), hasLength(2));
      });

      for (final (label, args) in [
        ('a blank reason', {'reason': '  ', 'details': 'Some details.'}),
        ('missing details', {'reason': 'A reason.'}),
        ('a non-string reason', {'reason': 3, 'details': 'Some details.'}),
      ]) {
        test('rejects $label without raising a flag', () async {
          await flag('call-bad', args);

          expect(strategy.extractUnmetRequestReason(), isNull);
          expect(strategy.extractObservations(), isEmpty);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-bad',
              response: any(
                named: 'response',
                that: startsWith('Error: flag_unmet_request needs'),
              ),
            ),
          ).called(1);
        });
      }

      test('raises nothing in a wake that never calls it', () {
        expect(strategy.extractUnmetRequestReason(), isNull);
      });
    });

    group('shouldContinue', () {
      test('delegates to manager.canContinue()', () {
        when(mockManager.canContinue).thenReturn(true);
        expect(strategy.shouldContinue(mockManager), isTrue);

        when(mockManager.canContinue).thenReturn(false);
        expect(strategy.shouldContinue(mockManager), isFalse);
      });
    });

    group('getContinuationPrompt', () {
      test('returns continuation prompt when no report submitted', () {
        expect(strategy.getContinuationPrompt(mockManager), isNotNull);
        expect(
          strategy.getContinuationPrompt(mockManager),
          contains('update_report'),
        );
      });

      test('returns null after report is submitted', () async {
        await strategy.processToolCalls(
          toolCalls: [
            ToolCall(
              id: 'call-report',
              type: 'function',
              function: FunctionCall(
                name: 'update_report',
                arguments: jsonEncode({
                  'content': '# Report',
                  'oneLiner': 'Implementation done, release next',
                  'tldr': 'Implementation is done and release is next.',
                }),
              ),
            ),
          ],
          manager: mockManager,
        );

        expect(strategy.getContinuationPrompt(mockManager), isNull);
      });
    });

    group('update_report tool', () {
      test('captures report content from tool call', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Task Summary\n\nAll good.',
                'oneLiner': 'Implementation done, release next',
                'tldr': 'Implementation is done and release is next.',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(
          strategy.extractReportContent(),
          '# Task Summary\n\nAll good.',
        );
        expect(
          strategy.extractReportOneLiner(),
          'Implementation done, release next',
        );
        expect(
          strategy.extractReportTldr(),
          'Implementation is done and release is next.',
        );

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-report',
            response: 'Report updated.',
          ),
        ).called(1);
      });

      test(
        'captures sections and stores their Markdown as the content',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-report',
              type: 'function',
              function: FunctionCall(
                name: 'update_report',
                arguments: jsonEncode({
                  'sections': [
                    {
                      'kind': 'checklist',
                      'title': 'Next actions',
                      'items': [
                        {'text': 'Run the feeder test', 'done': false},
                      ],
                    },
                  ],
                  // Ignored: sections win over a stray Markdown body.
                  'content': '# Stale Markdown',
                  'oneLiner': 'Feeder test next',
                  'tldr': 'The feeder test is next.',
                }),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(strategy.extractReportSections(), const [
            AgentReportSection(
              kind: AgentReportSectionKind.checklist,
              title: 'Next actions',
              items: [AgentReportSectionItem(text: 'Run the feeder test')],
            ),
          ]);
          expect(
            strategy.extractReportContent(),
            '## Next actions\n\n- [ ] Run the feeder test',
          );
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-report',
              response: 'Report updated.',
            ),
          ).called(1);
        },
      );

      test('a later Markdown-only call clears the earlier sections', () async {
        for (final (id, args) in [
          (
            'call-1',
            {
              'sections': [
                {'kind': 'text', 'text': 'First draft.'},
              ],
            },
          ),
          ('call-2', {'content': '## Progress\n\n- Shipped'}),
        ]) {
          await strategy.processToolCalls(
            toolCalls: [
              ToolCall(
                id: id,
                type: 'function',
                function: FunctionCall(
                  name: 'update_report',
                  arguments: jsonEncode({
                    ...args,
                    'oneLiner': 'Shipped',
                    'tldr': 'It shipped.',
                  }),
                ),
              ),
            ],
            manager: mockManager,
          );
        }

        expect(strategy.extractReportSections(), isEmpty);
        expect(strategy.extractReportContent(), '## Progress\n\n- Shipped');
      });

      test('uses last update_report call when called multiple times', () async {
        for (final (id, content, oneLiner, tldr) in [
          ('call-1', '# First', 'First one-liner', 'First summary'),
          ('call-2', '# Second', 'Second one-liner', 'Second summary'),
        ]) {
          final toolCalls = [
            ToolCall(
              id: id,
              type: 'function',
              function: FunctionCall(
                name: 'update_report',
                arguments: jsonEncode({
                  'content': content,
                  'oneLiner': oneLiner,
                  'tldr': tldr,
                }),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );
        }

        expect(strategy.extractReportContent(), '# Second');
        expect(strategy.extractReportOneLiner(), 'Second one-liner');
        expect(strategy.extractReportTldr(), 'Second summary');
      });

      test('trims whitespace from report content', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '  # Report\n\nContent  \n\n',
                'oneLiner': '  Release blocked on docs  ',
                'tldr': '  Release blocked on docs and QA.  ',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), '# Report\n\nContent');
        expect(strategy.extractReportOneLiner(), 'Release blocked on docs');
        expect(strategy.extractReportTldr(), 'Release blocked on docs and QA.');
      });

      test('returns error for empty content', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '  ',
                'oneLiner': 'Release blocked on docs',
                'tldr': 'Release blocked on docs and QA.',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportOneLiner(), isNull);
        expect(strategy.extractReportTldr(), isNull);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-report',
            // The refusal names the shape, so a model can repair it.
            response: any(
              named: 'response',
              that: allOf(
                startsWith('Error: "sections" must be a non-empty array'),
                contains('"kind": "points" | "checklist" | "text"'),
              ),
            ),
          ),
        ).called(1);
      });

      test('returns error for non-string content', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': 42,
                'oneLiner': 'Release blocked on docs',
                'tldr': 'Release blocked on docs and QA.',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportOneLiner(), isNull);
        expect(strategy.extractReportTldr(), isNull);
      });

      test('does not delegate to executor', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Report',
                'oneLiner': 'Implementation done, release next',
                'tldr': 'Implementation is done and release is next.',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );
      });

      test('returns empty when update_report never called', () {
        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportTldr(), isNull);
        expect(strategy.extractReportOneLiner(), isNull);
      });

      test('captures oneLiner and tldr from update_report tool call', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report-tldr',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Full Report\n\nDetailed analysis.',
                'oneLiner': 'Implementation done, release next',
                'tldr': 'Brief summary of the report.',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(
          strategy.extractReportContent(),
          '# Full Report\n\nDetailed analysis.',
        );
        expect(
          strategy.extractReportTldr(),
          'Brief summary of the report.',
        );
        expect(
          strategy.extractReportOneLiner(),
          'Implementation done, release next',
        );
      });

      test('returns error when tldr is missing', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-no-tldr',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Report',
                'oneLiner': 'Implementation done, release next',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportTldr(), isNull);
        expect(strategy.extractReportOneLiner(), isNull);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-no-tldr',
            response: 'Error: "tldr" must be a non-empty string.',
          ),
        ).called(1);
      });

      test('returns error when oneLiner is missing', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-no-one-liner',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Report',
                'tldr': 'Implementation is done and release is next.',
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportTldr(), isNull);
        expect(strategy.extractReportOneLiner(), isNull);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-no-one-liner',
            response: 'Error: "oneLiner" must be a non-empty string.',
          ),
        ).called(1);
      });
    });

    group('recordFinalResponse and finalResponse', () {
      test('captures final response for thought persistence', () {
        strategy.recordFinalResponse('Some thinking content');
        expect(strategy.finalResponse, 'Some thinking content');
      });

      test('returns null when no response recorded', () {
        expect(strategy.finalResponse, isNull);
      });

      test('returns null when null response recorded', () {
        strategy.recordFinalResponse(null);
        expect(strategy.finalResponse, isNull);
      });

      test('returns null when empty response recorded', () {
        strategy.recordFinalResponse('');
        expect(strategy.finalResponse, isNull);
      });

      test('uses last response when multiple are recorded', () {
        strategy
          ..recordFinalResponse('First thought')
          ..recordFinalResponse('Second thought');
        expect(strategy.finalResponse, 'Second thought');
      });

      test('does not affect report content', () {
        strategy.recordFinalResponse('<think>reasoning</think># Report');
        expect(strategy.extractReportContent(), isEmpty);
      });
    });

    group('extractObservations', () {
      test('returns empty list when no observations recorded', () {
        expect(strategy.extractObservations(), isEmpty);
      });

      test('returns unmodifiable list', () {
        expect(
          () => strategy.extractObservations().add(
            const ObservationRecord(text: 'should fail'),
          ),
          throwsA(isA<UnsupportedError>()),
        );
      });
    });

    group('structured observations', () {
      test('parses structured observation items', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-structured',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': [
                  {
                    'text': 'User requested P0 but I kept P1.',
                    'priority': 'critical',
                    'category': 'grievance',
                  },
                  {
                    'text': 'Routine check completed.',
                  },
                ],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final obs = strategy.extractObservations();
        expect(obs, hasLength(2));

        expect(obs[0].text, 'User requested P0 but I kept P1.');
        expect(obs[0].priority, ObservationPriority.critical);
        expect(obs[0].category, ObservationCategory.grievance);

        expect(obs[1].text, 'Routine check completed.');
        expect(obs[1].priority, ObservationPriority.routine);
        expect(obs[1].category, ObservationCategory.operational);
      });

      test('parses excellence category', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-exc',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': [
                  {
                    'text': 'User praised the report quality.',
                    'priority': 'critical',
                    'category': 'excellence',
                  },
                ],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final obs = strategy.extractObservations();
        expect(obs.single.priority, ObservationPriority.critical);
        expect(obs.single.category, ObservationCategory.excellence);
      });

      test('handles snake_case category from tool schema', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-snake',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': [
                  {
                    'text': 'User suggested a prompt change.',
                    'priority': 'notable',
                    'category': 'template_improvement',
                  },
                ],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final obs = strategy.extractObservations();
        expect(obs.single.priority, ObservationPriority.notable);
        expect(obs.single.category, ObservationCategory.templateImprovement);
      });

      test('handles mixed legacy and structured items', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-mixed',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': [
                  'Legacy bare string',
                  {
                    'text': 'Structured item',
                    'priority': 'critical',
                    'category': 'grievance',
                  },
                ],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final obs = strategy.extractObservations();
        expect(obs, hasLength(2));
        expect(obs[0].text, 'Legacy bare string');
        expect(obs[0].priority, ObservationPriority.routine);
        expect(obs[1].text, 'Structured item');
        expect(obs[1].priority, ObservationPriority.critical);
        expect(obs[1].category, ObservationCategory.grievance);
      });

      test('ignores unknown priority/category values gracefully', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-unknown',
            type: 'function',
            function: FunctionCall(
              name: 'record_observations',
              arguments: jsonEncode({
                'observations': [
                  {
                    'text': 'Unknown values',
                    'priority': 'super_urgent',
                    'category': 'banana',
                  },
                ],
              }),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final obs = strategy.extractObservations();
        expect(obs.single.text, 'Unknown values');
        expect(obs.single.priority, ObservationPriority.routine);
        expect(obs.single.category, ObservationCategory.operational);
      });
    });

    group('entity-reference validation (time entry & timer)', () {
      ToolCall call(
        String name,
        Map<String, dynamic> args,
      ) => ToolCall(
        id: 'call-1',
        type: 'function',
        function: FunctionCall(
          name: name,
          arguments: jsonEncode(args),
        ),
      );

      test('queues update_time_entry when the entryId is editable', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveEditableTimeEntryIds: () async => {'entry-1', 'entry-2'},
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call('update_time_entry', {
              'entryId': 'entry-1',
              'summary': 'Worked on the API',
            }),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, hasLength(1));
        expect(bench.builder.items.single.toolName, 'update_time_entry');
      });

      test(
        'records the fields an update_time_entry changes, as the entry holds '
        'them, for a late confirmation to compare (ADR 0097)',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => {'entry-1'},
            resolveTimeEntryFields: (id) async => id == 'entry-1'
                ? const {
                    'startTime': '2026-03-17T09:00:00.000',
                    'endTime': '2026-03-17T10:00:00.000',
                    'summary': 'Worked',
                  }
                : null,
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': 'entry-1',
                'summary': 'Worked on the API',
              }),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items.single.targetBase, {'summary': 'Worked'});
        },
      );

      for (final (label, resolver) in [
        ('cannot be read', (String _) async => null),
        ('lookup fails', (String _) async => throw StateError('db down')),
      ]) {
        test(
          'queues update_time_entry without a base when the entry $label',
          () async {
            final bench = _createStrategy(
              executor: mockExecutor,
              syncService: mockSyncService,
              resolveEditableTimeEntryIds: () async => {'entry-1'},
              resolveTimeEntryFields: resolver,
            );

            await bench.strategy.processToolCalls(
              toolCalls: [
                call('update_time_entry', {
                  'entryId': 'entry-1',
                  'summary': 'Worked on the API',
                }),
              ],
              manager: mockManager,
            );

            expect(bench.builder.items.single.targetBase, isNull);
          },
        );
      }

      test('rejects update_time_entry with a hallucinated entryId', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveEditableTimeEntryIds: () async => {'entry-1'},
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call('update_time_entry', {
              'entryId': 'ghost-entry',
              'summary': 'x',
            }),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: allOf(
                contains('ghost-entry'),
                contains('not an editable time entry'),
              ),
            ),
          ),
        ).called(1);
      });

      test(
        'keeps update_time_entry when the resolver throws (conservative)',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => throw Exception('db down'),
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': 'entry-x',
                'summary': 'x',
              }),
            ],
            manager: mockManager,
          );

          // Transient failure must not punish a possibly-valid id.
          expect(bench.builder.items, hasLength(1));
        },
      );

      test('does not validate update_time_entry without a resolver', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call('update_time_entry', {'entryId': 'any', 'summary': 'x'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, hasLength(1));
      });

      test(
        'queues an echoed update_running_timer as an update_time_entry for '
        'confirmation, never executing it',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => {'timer-1'},
            resolveRunningTimerId: () async => 'timer-1',
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_running_timer', {
                'timerId': '  timer-1  ',
                'summary': 'Refactoring the parser',
              }),
            ],
            manager: mockManager,
          );

          final item = bench.builder.items.single;
          expect(item.toolName, 'update_time_entry');
          expect(item.args, {
            'entryId': 'timer-1',
            'summary': 'Refactoring the parser',
          });
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test('queues a text update of the timer running for this task', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveEditableTimeEntryIds: () async => {'timer-1'},
          resolveRunningTimerId: () async => 'timer-1',
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call('update_time_entry', {
              'entryId': 'timer-1',
              'summary': 'Refactoring the parser',
            }),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items.single.args['entryId'], 'timer-1');
      });

      for (final field in ['startTime', 'endTime']) {
        test(
          'rejects a $field edit of the timer running for this task',
          () async {
            final bench = _createStrategy(
              executor: mockExecutor,
              syncService: mockSyncService,
              resolveEditableTimeEntryIds: () async => {'timer-1'},
              resolveRunningTimerId: () async => 'timer-1',
            );

            await bench.strategy.processToolCalls(
              toolCalls: [
                call('update_time_entry', {
                  'entryId': 'timer-1',
                  'summary': 'x',
                  field: '2026-04-15T12:00:00',
                }),
              ],
              manager: mockManager,
            );

            expect(bench.builder.items, isEmpty);
            verify(
              () => mockManager.addToolResponse(
                toolCallId: 'call-1',
                response: any(
                  named: 'response',
                  that: allOf(
                    contains('is the running timer'),
                    contains('propose only a new summary'),
                  ),
                ),
              ),
            ).called(1);
          },
        );
      }

      test(
        'checks the running timer even without an editable-ids resolver',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveRunningTimerId: () async => 'timer-1',
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': 'timer-1',
                'endTime': '2026-04-15T12:00:00',
              }),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items, isEmpty);
        },
      );

      test(
        'queues a range edit of a completed entry while a timer runs',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => {'timer-1', 'entry-1'},
            resolveRunningTimerId: () async => 'timer-1',
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': 'entry-1',
                'startTime': '2026-04-15T12:00:00',
              }),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items.single.args['entryId'], 'entry-1');
        },
      );

      test(
        'keeps a range edit when the running-timer lookup throws '
        '(conservative)',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveRunningTimerId: () async => throw Exception('db down'),
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': 'timer-1',
                'endTime': '2026-04-15T12:00:00',
              }),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items, hasLength(1));
        },
      );

      test(
        'takes an update_time_entry for each of two entries in one wake',
        () async {
          // The running timer's text and a completed entry's correction are
          // two calls to one tool now, so the tool is not single-use.
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => {'timer-1', 'entry-1'},
            resolveRunningTimerId: () async => 'timer-1',
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': 'timer-1',
                'summary': 'Refactoring the parser',
              }),
              call('update_time_entry', {
                'entryId': 'entry-1',
                'endTime': '2026-04-15T12:00:00',
              }),
            ],
            manager: mockManager,
          );

          expect(
            bench.builder.items.map((item) => item.args['entryId']),
            ['timer-1', 'entry-1'],
          );
          verifyNever(
            () => mockManager.addToolResponse(
              toolCallId: any(named: 'toolCallId'),
              response: any(
                named: 'response',
                that: contains('already called this session'),
              ),
            ),
          );
        },
      );

      // A missing/blank entryId is structurally invalid and must be rejected
      // before reaching the resolver (the `entryId is! String || isEmpty` arm).
      for (final (label, args) in <(String, Map<String, dynamic>)>[
        ('a missing', {'summary': 'x'}),
        ('a blank', {'entryId': '', 'summary': 'x'}),
      ]) {
        test('rejects update_time_entry with $label entryId', () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => {'entry-1'},
          );

          await bench.strategy.processToolCalls(
            toolCalls: [call('update_time_entry', args)],
            manager: mockManager,
          );

          expect(bench.builder.items, isEmpty);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-1',
              response: any(
                named: 'response',
                that: contains('requires a string "entryId"'),
              ),
            ),
          ).called(1);
        });
      }

      test(
        'trims whitespace in entryId before validating and queuing',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveEditableTimeEntryIds: () async => {'entry-1'},
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call('update_time_entry', {
                'entryId': '  entry-1  ',
                'summary': 'x',
              }),
            ],
            manager: mockManager,
          );

          // Padded id is accepted (not falsely rejected) and queued canonically.
          expect(bench.builder.items, hasLength(1));
          expect(bench.builder.items.single.args['entryId'], 'entry-1');
        },
      );
    });

    group('link_task proposal validation', () {
      ToolCall call(
        Map<String, dynamic> args, {
        String id = 'call-1',
      }) => ToolCall(
        id: id,
        type: 'function',
        function: FunctionCall(
          name: 'link_task',
          arguments: jsonEncode(args),
        ),
      );

      test(
        'queues a valid proposal with the target title in the summary',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveLinkableTaskTitle: (id) async =>
                id == 'target-1' ? 'Ship the migration' : null,
            resolveExistingTaskRelations: () async => {},
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call({'relation': 'is_blocked_by', 'targetTaskId': 'target-1'}),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items, hasLength(1));
          final item = bench.builder.items.single;
          expect(item.toolName, 'link_task');
          expect(item.args, {
            'relation': 'is_blocked_by',
            'targetTaskId': 'target-1',
          });
          expect(
            item.humanSummary,
            'Link: this task is blocked by "Ship the migration"',
          );
        },
      );

      test(
        'canonicalizes relation case and id padding into the args',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveLinkableTaskTitle: (_) async => 'Target',
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call({'relation': ' BLOCKS ', 'targetTaskId': ' target-1 '}),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items, hasLength(1));
          expect(bench.builder.items.single.args, {
            'relation': 'blocks',
            'targetTaskId': 'target-1',
          });
        },
      );

      test('rejects an unknown relation and names the vocabulary', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => 'Target',
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'parent_of', 'targetTaskId': 'target-1'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: allOf(
                contains('"relation" must be one of'),
                contains('is_superseded_by'),
              ),
            ),
          ),
        ).called(1);
      });

      test('rejects a missing targetTaskId', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => 'Target',
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'blocks'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('requires a string "targetTaskId"'),
            ),
          ),
        ).called(1);
      });

      test('rejects linking the task to itself', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => 'Target',
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            // 'task-001' is the strategy bench's own taskId.
            call({'relation': 'blocks', 'targetTaskId': 'task-001'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('cannot be linked to itself'),
            ),
          ),
        ).called(1);
      });

      test('rejects a hallucinated target id fail-closed', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => null,
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'blocks', 'targetTaskId': 'ghost-task'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: allOf(
                contains('ghost-task'),
                contains('do not invent ids'),
              ),
            ),
          ),
        ).called(1);
      });

      test(
        'keeps the proposal when the title resolver throws (conservative)',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveLinkableTaskTitle: (_) async => throw Exception('db down'),
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call({'relation': 'blocks', 'targetTaskId': 'target-1'}),
            ],
            manager: mockManager,
          );

          // Transient failure must not punish a possibly-valid id; the
          // summary falls back to the raw id.
          expect(bench.builder.items, hasLength(1));
          expect(
            bench.builder.items.single.humanSummary,
            'Link: this task blocks "target-1"',
          );
        },
      );

      test('does not validate the target without a resolver wired', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'supersedes', 'targetTaskId': 'target-1'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, hasLength(1));
      });

      test('suppresses a relationship that already exists', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => 'Target',
          // Canonical triple for "this task blocks target-1": the anchor
          // 'task-001' is the blocker, so it is fromId.
          resolveExistingTaskRelations: () async => {
            TaskAgentChangeHandlers.canonicalRelationTriple(
              fromId: 'task-001',
              toId: 'target-1',
              type: EntryLinkType.blocks,
            ),
          },
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'blocks', 'targetTaskId': 'target-1'}),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('the relationship exists'),
            ),
          ),
        ).called(1);
      });

      test(
        'an existing reverse plain link suppresses relates_to',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveLinkableTaskTitle: (_) async => 'Target',
            // The stored plain link happens to run target-1 → task-001, but
            // a plain link is symmetric — proposing relates_to would write
            // the reverse row for the same relationship.
            resolveExistingTaskRelations: () async => {
              TaskAgentChangeHandlers.canonicalRelationTriple(
                fromId: 'target-1',
                toId: 'task-001',
                type: EntryLinkType.basic,
              ),
            },
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call({'relation': 'relates_to', 'targetTaskId': 'target-1'}),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items, isEmpty);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-1',
              response: any(
                named: 'response',
                that: contains('the relationship exists'),
              ),
            ),
          ).called(1);
        },
      );

      test(
        'an existing reverse edge does not suppress the opposite direction',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveLinkableTaskTitle: (_) async => 'Target',
            // target-1 blocks task-001 — direction is part of identity, so
            // asserting "this task blocks target-1" is a NEW relationship.
            resolveExistingTaskRelations: () async => {
              TaskAgentChangeHandlers.canonicalRelationTriple(
                fromId: 'target-1',
                toId: 'task-001',
                type: EntryLinkType.blocks,
              ),
            },
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call({'relation': 'blocks', 'targetTaskId': 'target-1'}),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items, hasLength(1));
        },
      );

      test(
        'keeps the proposal when the relations resolver throws',
        () async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveLinkableTaskTitle: (_) async => 'Target',
            resolveExistingTaskRelations: () async =>
                throw Exception('db down'),
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              call({'relation': 'blocks', 'targetTaskId': 'target-1'}),
            ],
            manager: mockManager,
          );

          // A transient failure must not suppress a possibly-new
          // relationship — the apply-time precheck still guards duplicates.
          expect(bench.builder.items, hasLength(1));
        },
      );

      test(
        'canonicalRelationTripleOfLink agrees with the field form',
        () {
          final link = EntryLinkType.blocks.buildLink(
            id: 'link-1',
            fromId: 'a',
            toId: 'b',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: null,
          );

          // The link-derived form is what the execute-side resolver feeds
          // the suppression set; it must equal the proposal-side key.
          expect(
            TaskAgentChangeHandlers.canonicalRelationTripleOfLink(link),
            TaskAgentChangeHandlers.canonicalRelationTriple(
              fromId: 'a',
              toId: 'b',
              type: EntryLinkType.blocks,
            ),
          );
          expect(
            TaskAgentChangeHandlers.canonicalRelationTripleOfLink(link),
            'a|b|BlocksLink',
          );
        },
      );

      test('allows multiple different relationships in one wake', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => 'Target',
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'blocks', 'targetTaskId': 'target-1'}),
            call(
              {'relation': 'supersedes', 'targetTaskId': 'target-2'},
              id: 'call-2',
            ),
          ],
          manager: mockManager,
        );

        // link_task is exempt from the single-use deferred-tool rule.
        expect(bench.builder.items, hasLength(2));
      });

      test('dedups an identical repeat within the same wake', () async {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveLinkableTaskTitle: (_) async => 'Target',
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            call({'relation': 'blocks', 'targetTaskId': 'target-1'}),
            call(
              {'relation': 'blocks', 'targetTaskId': 'target-1'},
              id: 'call-2',
            ),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, hasLength(1));
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-2',
            response: any(
              named: 'response',
              that: contains('Already queued'),
            ),
          ),
        ).called(1);
      });
    });

    group('project tools', () {
      const colony = TaskProjectOption(
        id: 'project-colony',
        title: 'Colony census',
        status: 'ACTIVE',
        oneLiner: 'Counting the colony before winter.',
        tldr: 'Census of the north colony.',
        isCurrent: false,
      );
      const iceShelf = TaskProjectOption(
        id: 'project-ice',
        title: 'Ice shelf survey',
        status: 'OPEN',
        isCurrent: true,
      );

      ToolCall call(
        String name,
        Map<String, dynamic> args, {
        String id = 'call-1',
      }) => ToolCall(
        id: id,
        type: 'function',
        function: FunctionCall(
          name: name,
          arguments: jsonEncode(args),
        ),
      );

      ({TaskAgentStrategy strategy, ChangeSetBuilder builder}) bench({
        Future<List<TaskProjectOption>> Function()? resolveCategoryProjects,
        ResolveCategoryId? resolveCategoryId,
      }) => _createStrategy(
        executor: mockExecutor,
        syncService: mockSyncService,
        resolveCategoryProjects: resolveCategoryProjects,
        resolveCategoryId: resolveCategoryId,
        // Both tools are handled by the strategy: neither may reach the
        // journal-domain handlers during the wake.
        executeToolHandler: (toolName, _, _) =>
            fail('$toolName must not execute during the wake'),
      );

      String responseTo(String callId) =>
          verify(
                () => mockManager.addToolResponse(
                  toolCallId: callId,
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;

      group('get_category_projects', () {
        test('answers with the projects as parseable JSON', () async {
          final b = bench(resolveCategoryProjects: () async => [colony]);

          await b.strategy.processToolCalls(
            toolCalls: [call('get_category_projects', {})],
            manager: mockManager,
          );

          expect(jsonDecode(responseTo('call-1')), {
            'projects': [
              {
                'id': 'project-colony',
                'title': 'Colony census',
                'status': 'ACTIVE',
                'oneLiner': 'Counting the colony before winter.',
                'tldr': 'Census of the north colony.',
                'isCurrentProject': false,
              },
            ],
          });
          // Read-only: nothing is proposed to the user.
          expect(b.builder.items, isEmpty);
        });

        test('reports an error when the projects cannot be read', () async {
          final b = bench(
            resolveCategoryProjects: () async => throw Exception('db down'),
          );

          await b.strategy.processToolCalls(
            toolCalls: [call('get_category_projects', {})],
            manager: mockManager,
          );

          expect(
            responseTo('call-1'),
            'Error: the projects could not be read right now.',
          );
        });

        test('reports that the tool is unavailable when unwired', () async {
          await bench().strategy.processToolCalls(
            toolCalls: [call('get_category_projects', {})],
            manager: mockManager,
          );

          expect(
            responseTo('call-1'),
            'Error: get_category_projects is not available.',
          );
        });
      });

      group('set_task_project', () {
        test('queues a confirmable proposal naming the project', () async {
          final b = bench(
            resolveCategoryProjects: () async => [colony, iceShelf],
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': ' project-colony '}),
            ],
            manager: mockManager,
          );

          final item = b.builder.items.single;
          expect(item.toolName, 'set_task_project');
          expect(item.args, {
            'projectId': 'project-colony',
            'projectTitle': 'Colony census',
          });
          expect(item.humanSummary, 'Move to project "Colony census"');
          // The project the task was in when proposed, so a late second
          // confirmation cannot undo a later move.
          expect(item.targetBase, {'projectId': 'project-ice'});
          expect(
            responseTo('call-1'),
            startsWith('OK — set_task_project proposal recorded'),
          );
        });

        test('resolves a project named by its title to its id', () async {
          final b = bench(
            resolveCategoryProjects: () async => [colony, iceShelf],
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': 'colony CENSUS'}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items.single.args['projectId'], 'project-colony');
        });

        test('records an unassigned task as an empty base', () async {
          final b = bench(resolveCategoryProjects: () async => [colony]);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': 'project-colony'}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items.single.targetBase, {'projectId': null});
        });

        test(
          'reports a proposal the builder already holds as skipped',
          () async {
            final builder = ChangeSetBuilder(
              agentId: agentId,
              taskId: taskId,
              threadId: 'thread-001',
              runKey: 'run-key-001',
            );
            await builder.addItem(
              toolName: 'set_task_project',
              args: const {
                'projectId': 'project-colony',
                'projectTitle': 'Colony census',
              },
              humanSummary: 'Move to project "Colony census"',
            );
            final strategy = _createStrategy(
              executor: mockExecutor,
              syncService: mockSyncService,
              builder: builder,
              resolveCategoryProjects: () async => [colony, iceShelf],
            ).strategy;

            await strategy.processToolCalls(
              toolCalls: [
                call('set_task_project', {'projectId': 'project-colony'}),
              ],
              manager: mockManager,
            );

            expect(builder.items, hasLength(1));
            expect(responseTo('call-1'), startsWith('Skipped: Already queued'));
          },
        );

        test('rejects a project outside the category fail-closed', () async {
          final b = bench(resolveCategoryProjects: () async => [colony]);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': 'invented-project'}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            allOf(
              contains('"invented-project" is not a project'),
              contains('do not invent ids'),
            ),
          );
        });

        test('skips the project the task already belongs to', () async {
          final b = bench(
            resolveCategoryProjects: () async => [colony, iceShelf],
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': 'project-ice'}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            'Skipped: the task already belongs to project "Ice shelf survey". '
            'Do NOT propose it again.',
          );
        });

        test('rejects a call without a projectId', () async {
          final b = bench(resolveCategoryProjects: () async => [colony]);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': '  '}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            startsWith('ERROR: set_task_project requires a string "projectId"'),
          );
        });

        test(
          'keeps the proposal by id when the projects cannot be read',
          () async {
            final b = bench(
              resolveCategoryProjects: () async => throw Exception('db down'),
            );

            await b.strategy.processToolCalls(
              toolCalls: [
                call('set_task_project', {'projectId': 'project-colony'}),
              ],
              manager: mockManager,
            );

            // A transient failure cannot prove the id fake; with no title to
            // show, the summary names the id.
            final item = b.builder.items.single;
            expect(item.args, {'projectId': 'project-colony'});
            expect(item.humanSummary, 'Move to project "project-colony"');
            // Nothing read, so nothing to compare against on apply.
            expect(item.targetBase, isNull);
          },
        );

        test('may be proposed only once per wake', () async {
          final b = bench(
            resolveCategoryProjects: () async => [
              colony,
              const TaskProjectOption(
                id: 'project-fish',
                title: 'Fish stocks',
                status: 'OPEN',
                isCurrent: false,
              ),
            ],
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('set_task_project', {'projectId': 'project-colony'}),
              call('set_task_project', {
                'projectId': 'project-fish',
              }, id: 'call-2'),
            ],
            manager: mockManager,
          );

          expect(b.builder.items.single.args['projectId'], 'project-colony');
          expect(
            responseTo('call-2'),
            startsWith('ERROR: set_task_project was already called'),
          );
        });
      });

      group('create_task_project', () {
        test(
          'queues a confirmable proposal for a project the category lacks, '
          "named as the user named it and recording the task's project",
          () async {
            final b = bench(
              resolveCategoryProjects: () async => [colony, iceShelf],
            );

            await b.strategy.processToolCalls(
              toolCalls: [
                call('create_task_project', {'title': '  Igloo   Repairs '}),
              ],
              manager: mockManager,
            );

            final item = b.builder.items.single;
            expect(item.toolName, 'create_task_project');
            // Whitespace normalized, the user's capitalisation kept.
            expect(item.args, {'title': 'Igloo Repairs'});
            expect(
              item.humanSummary,
              'Create project "Igloo Repairs" and move the task into it',
            );
            // The project the task is in now, so a late second confirmation
            // cannot undo a move the user made since.
            expect(item.targetBase, {'projectId': 'project-ice'});
            expect(
              responseTo('call-1'),
              startsWith('OK — create_task_project proposal recorded'),
            );
          },
        );

        test(
          'queues for a category with no projects at all, with an empty base',
          () async {
            final b = bench(resolveCategoryProjects: () async => const []);

            await b.strategy.processToolCalls(
              toolCalls: [
                call('create_task_project', {'title': 'Igloo Repairs'}),
              ],
              manager: mockManager,
            );

            expect(b.builder.items.single.targetBase, {'projectId': null});
          },
        );

        test(
          'points at set_task_project when the project exists under another '
          'spelling, queueing nothing',
          () async {
            final b = bench(
              resolveCategoryProjects: () async => [colony, iceShelf],
            );

            await b.strategy.processToolCalls(
              toolCalls: [
                call('create_task_project', {'title': 'colony   CENSUS'}),
              ],
              manager: mockManager,
            );

            expect(b.builder.items, isEmpty);
            expect(
              responseTo('call-1'),
              allOf(
                startsWith('ERROR: project "Colony census" already exists'),
                contains('project-colony'),
                contains('set_task_project'),
              ),
            );
          },
        );

        test('skips the project the task already belongs to', () async {
          final b = bench(
            resolveCategoryProjects: () async => [colony, iceShelf],
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('create_task_project', {'title': 'ice shelf survey'}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            'Skipped: the task already belongs to project "Ice shelf survey". '
            'Do NOT propose it again.',
          );
        });

        test('rejects a blank title', () async {
          final b = bench(resolveCategoryProjects: () async => [colony]);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('create_task_project', {'title': '   '}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            startsWith('ERROR: create_task_project requires a non-empty'),
          );
        });

        test('rejects a task with no category', () async {
          final b = bench(
            resolveCategoryProjects: () async => const [],
            resolveCategoryId: (_) async => null,
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('create_task_project', {'title': 'Igloo Repairs'}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            startsWith('ERROR: this task has no category'),
          );
        });

        test(
          'keeps the proposal without a base when the projects cannot be read',
          () async {
            final b = bench(
              resolveCategoryProjects: () async => throw Exception('db down'),
            );

            await b.strategy.processToolCalls(
              toolCalls: [
                call('create_task_project', {'title': 'Igloo Repairs'}),
              ],
              manager: mockManager,
            );

            // The apply path checks for a same-titled project again.
            final item = b.builder.items.single;
            expect(item.args, {'title': 'Igloo Repairs'});
            expect(item.targetBase, isNull);
          },
        );

        test(
          'excludes set_task_project in the same wake, in either order: a task '
          'belongs to one project',
          () async {
            final createFirst = bench(
              resolveCategoryProjects: () async => [colony],
            );
            await createFirst.strategy.processToolCalls(
              toolCalls: [
                call('create_task_project', {'title': 'Igloo Repairs'}),
                call('set_task_project', {
                  'projectId': 'project-colony',
                }, id: 'call-2'),
              ],
              manager: mockManager,
            );
            expect(
              createFirst.builder.items.single.toolName,
              'create_task_project',
            );
            expect(
              responseTo('call-2'),
              startsWith(
                'Skipped: a project for this task was already '
                'proposed this wake.',
              ),
            );

            final setFirst = bench(
              resolveCategoryProjects: () async => [colony],
            );
            await setFirst.strategy.processToolCalls(
              toolCalls: [
                call('set_task_project', {
                  'projectId': 'project-colony',
                }, id: 'call-3'),
                call('create_task_project', {
                  'title': 'Igloo Repairs',
                }, id: 'call-4'),
              ],
              manager: mockManager,
            );
            expect(setFirst.builder.items.single.toolName, 'set_task_project');
            expect(
              responseTo('call-4'),
              startsWith(
                'Skipped: a project for this task was already '
                'proposed this wake.',
              ),
            );
          },
        );
      });
    });

    group('pull request tools', () {
      UnlinkedPullRequest pr(int number, String title) => UnlinkedPullRequest(
        owner: 'penguin',
        repo: 'colony',
        number: number,
        title: title,
        createdAt: DateTime.utc(2026, 10, 30),
      );

      final listing = TaskPullRequestListing(
        repository: 'penguin/colony',
        candidates: rankPullRequestsForTask(
          taskText: 'Count the igloos',
          pullRequests: [pr(7, 'Count igloos'), pr(8, 'Waddle faster')],
        ),
      );

      ToolCall call(
        String name,
        Map<String, dynamic> args, {
        String id = 'call-1',
      }) => _toolCall(id: id, name: name, args: args);

      var listings = 0;

      ({TaskAgentStrategy strategy, ChangeSetBuilder builder}) bench({
        Future<TaskPullRequestListing> Function()? resolveUnlinked,
        Future<String> Function()? refresh,
      }) {
        listings = 0;
        return _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveUnlinkedPullRequests: resolveUnlinked,
          refreshLinkedPullRequests: refresh,
          executeToolHandler: (toolName, _, _) =>
              fail('$toolName must not execute during the wake'),
        );
      }

      Future<TaskPullRequestListing> listed() async {
        listings++;
        return listing;
      }

      String responseTo(String callId) =>
          verify(
                () => mockManager.addToolResponse(
                  toolCallId: callId,
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;

      group('get_unlinked_pull_requests', () {
        test('answers with the ranked listing, proposing nothing', () async {
          final b = bench(resolveUnlinked: listed);

          await b.strategy.processToolCalls(
            toolCalls: [call('get_unlinked_pull_requests', {})],
            manager: mockManager,
          );

          final json = jsonDecode(responseTo('call-1')) as Map;
          expect(json['repository'], 'penguin/colony');
          expect(
            (json['pullRequests'] as List).map((p) => (p as Map)['number']),
            [7, 8],
          );
          expect(b.builder.items, isEmpty);
        });

        test('reports an error when the listing throws', () async {
          final b = bench(resolveUnlinked: () async => throw Exception('x'));

          await b.strategy.processToolCalls(
            toolCalls: [call('get_unlinked_pull_requests', {})],
            manager: mockManager,
          );

          expect(
            responseTo('call-1'),
            startsWith('Error: the pull requests could not be read'),
          );
        });

        test('reports that the tool is unavailable when unwired', () async {
          await bench().strategy.processToolCalls(
            toolCalls: [call('get_unlinked_pull_requests', {})],
            manager: mockManager,
          );

          expect(
            responseTo('call-1'),
            'Error: get_unlinked_pull_requests is not available.',
          );
        });
      });

      group('refresh_pull_requests', () {
        test('answers with the refreshed section', () async {
          final b = bench(refresh: () async => '## Pull Requests\n- merged');

          await b.strategy.processToolCalls(
            toolCalls: [call('refresh_pull_requests', {})],
            manager: mockManager,
          );

          expect(responseTo('call-1'), '## Pull Requests\n- merged');
          expect(b.builder.items, isEmpty);
        });

        test('says so when the task has no pull request left', () async {
          final b = bench(refresh: () async => '  ');

          await b.strategy.processToolCalls(
            toolCalls: [call('refresh_pull_requests', {})],
            manager: mockManager,
          );

          expect(
            responseTo('call-1'),
            'The task has no linked pull request to refresh.',
          );
        });

        test('reports that the tool is unavailable when unwired', () async {
          await bench().strategy.processToolCalls(
            toolCalls: [call('refresh_pull_requests', {})],
            manager: mockManager,
          );

          expect(
            responseTo('call-1'),
            'Error: refresh_pull_requests is not available.',
          );
        });
      });

      group('propose_document', () {
        late MockDocumentSkillLibrary library;
        final coding = DocumentSkill(
          skill: findBuiltInSkill(skillPromptGenId)!,
        );
        final profile = ResolvedProfile(
          thinkingModelId: 'models/thinking',
          thinkingProvider: testInferenceProvider(),
          profileId: 'profile-penguin',
        );

        setUp(() {
          library = MockDocumentSkillLibrary();
          when(() => library.find(any())).thenAnswer((_) async => null);
          when(
            () => library.find(skillPromptGenId),
          ).thenAnswer((_) async => coding);
        });

        Future<ChangeSetBuilder> propose(
          Map<String, dynamic> args, {
          bool withLibrary = true,
        }) async {
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            documentSkills: withLibrary ? library : null,
            profile: profile,
          );
          await bench.strategy.processToolCalls(
            toolCalls: [call('propose_document', args)],
            manager: mockManager,
          );
          return bench.builder;
        }

        test(
          "queues the proposal with the skill guess and the wake's profile, "
          'writing nothing and running no call',
          () async {
            final builder = await propose({
              'skillId': ' $skillPromptGenId ',
              'newTitle': ' Sync fix prompt ',
              'request': ' Describe the sync stall. ',
            });

            final item = builder.items.single;
            expect(item.toolName, 'propose_document');
            expect(item.args, {
              'newTitle': 'Sync fix prompt',
              'request': 'Describe the sync stall.',
              'skillId': skillPromptGenId,
              'profileId': 'profile-penguin',
            });
            expect(item.humanSummary, 'Write document "Sync fix prompt"');
            expect(responseTo('call-1'), contains('the document is proposed'));
            verifyNever(
              () => mockExecutor.execute(
                toolName: any(named: 'toolName'),
                args: any(named: 'args'),
                targetEntityId: any(named: 'targetEntityId'),
                resolveCategoryId: any(named: 'resolveCategoryId'),
                executeHandler: any(named: 'executeHandler'),
                readVectorClock: any(named: 'readVectorClock'),
              ),
            );
          },
        );

        test('a proposal already queued is not queued again', () async {
          final builder = ChangeSetBuilder(
            agentId: agentId,
            taskId: taskId,
            threadId: 'thread-001',
            runKey: 'run-key-001',
          );
          const args = {
            'newTitle': 'Notes',
            'request': 'Notes from it.',
            'profileId': 'profile-penguin',
          };
          await builder.addItem(
            toolName: 'propose_document',
            args: args,
            humanSummary: 'Write document "Notes"',
          );
          final strategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            builder: builder,
            documentSkills: library,
            profile: profile,
          ).strategy;

          await strategy.processToolCalls(
            toolCalls: [
              call('propose_document', {
                'newTitle': 'Notes',
                'request': 'Notes from it.',
              }),
            ],
            manager: mockManager,
          );

          expect(builder.items, hasLength(1));
          expect(responseTo('call-1'), startsWith('Skipped: '));
        });

        test('without a skill leaves the choice to the user', () async {
          final builder = await propose({
            'newTitle': 'Notes',
            'request': 'Notes from the huddle.',
          });

          expect(builder.items.single.args.containsKey('skillId'), isFalse);
        });

        for (final (name, args, withLibrary, refusal) in [
          (
            'no title',
            {'request': 'Notes.'},
            true,
            'requires "newTitle" and "request"',
          ),
          (
            'a skill the library does not hold',
            {'skillId': 'made-up', 'newTitle': 'N', 'request': 'R'},
            true,
            'there is no writing skill `made-up`',
          ),
          (
            'no skill library',
            {'newTitle': 'N', 'request': 'R'},
            false,
            'is not configured',
          ),
        ]) {
          test('refuses $name and queues nothing', () async {
            final builder = await propose(args, withLibrary: withLibrary);

            expect(builder.items, isEmpty);
            expect(responseTo('call-1'), contains(refusal));
          });
        }

        test(
          'refuses, logged, when the skills cannot be read, queueing nothing',
          () async {
            when(
              () => library.find(skillPromptGenId),
            ).thenThrow(StateError('db closed'));

            final builder = await propose({
              'skillId': skillPromptGenId,
              'newTitle': 'N',
              'request': 'R',
            });

            expect(builder.items, isEmpty);
            expect(
              responseTo('call-1'),
              contains('could not be read right now'),
            );
          },
        );
      });

      group('write_document_with_skill', () {
        late MockSkillInferenceRunner runner;
        late MockDocumentSkillLibrary library;
        late List<Map<String, dynamic>> written;
        final codingDefault = findBuiltInSkill(skillPromptGenId)!;
        // The user's version of the default, which is what writes.
        final coding = DocumentSkill(
          skill: codingDefault.copyWith(
            id: documentSkillCustomizationId(skillPromptGenId),
            name: 'Penguin coding prompt',
          ),
          defaultSkill: codingDefault,
        );
        late List<(String, Map<String, dynamic>)> handled;
        final highEnd = ResolvedProfile(
          thinkingModelId: 'models/thinking',
          thinkingProvider: testInferenceProvider(),
          thinkingHighEndModelId: 'models/high-end',
          thinkingHighEndProvider: testInferenceProvider(id: 'p-high-end'),
        );

        setUpAll(registerAllFallbackValues);

        setUp(() {
          runner = MockSkillInferenceRunner();
          library = MockDocumentSkillLibrary();
          when(() => library.find(any())).thenAnswer((_) async => null);
          when(
            () => library.find(skillPromptGenId),
          ).thenAnswer((_) async => coding);
          written = [];
          handled = [];
          when(
            () => mockExecutor.execute(
              toolName: 'write_document_with_skill',
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer((invocation) async {
            written.add(
              invocation.namedArguments[#args] as Map<String, dynamic>,
            );
            // As the real executor does: the write runs through the handler.
            await (invocation.namedArguments[#executeHandler] as Function)();
            return const ToolExecutionResult(
              success: true,
              output: 'Document `doc-9` now shows this version.',
              mutatedEntityId: 'doc-9',
            );
          });
          when(
            () => runner.generateTaskDocument(
              skill: any(named: 'skill'),
              profile: any(named: 'profile'),
              taskId: any(named: 'taskId'),
              request: any(named: 'request'),
              output: any(named: 'output'),
            ),
          ).thenAnswer(
            (_) async => const SkillDocumentDraft(
              markdown: 'You are fixing the sync stall.',
              summary: 'Fix the sync stall.',
              oneLiner: 'A prompt that fixes the sync stall.',
              sources: {DocumentSource.pullRequests},
            ),
          );
        });

        TaskAgentStrategy bench({
          ResolvedProfile? profile,
          bool withRunner = true,
          bool withLibrary = true,
          DomainLogger? logger,
        }) => _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          skillRunner: withRunner ? runner : null,
          documentSkills: withLibrary ? library : null,
          profile: profile,
          domainLogger: logger,
          executeToolHandler: (toolName, args, _) async {
            handled.add((toolName, args));
            return const ToolExecutionResult(success: true, output: 'ok');
          },
        ).strategy;

        Future<void> ask(
          TaskAgentStrategy strategy,
          Map<String, dynamic> args, {
          String id = 'call-1',
        }) => strategy.processToolCalls(
          toolCalls: [call('write_document_with_skill', args, id: id)],
          manager: mockManager,
        );

        const request = {
          'skillId': ' $skillPromptGenId ',
          'newTitle': ' Sync fix prompt ',
          'request': ' Describe the sync stall and its acceptance tests. ',
        };

        void expectNoCall() => verifyNever(
          () => runner.generateTaskDocument(
            skill: any(named: 'skill'),
            profile: any(named: 'profile'),
            taskId: any(named: 'taskId'),
            request: any(named: 'request'),
            output: any(named: 'output'),
          ),
        );

        test(
          "writes with the user's version of the skill the agent chose and "
          'stores it as a new document carrying the default skill id, the '
          "skill's revision, the summary, the one-liner and the sources it "
          'read, the cost attributed to that version',
          () async {
            final strategy = bench(profile: highEnd);

            await ask(strategy, request);

            final captured = verify(
              () => runner.generateTaskDocument(
                skill: captureAny(named: 'skill'),
                profile: captureAny(named: 'profile'),
                taskId: 'task-001',
                request: captureAny(named: 'request'),
                output: captureAny(named: 'output'),
              ),
            ).captured;
            expect(captured[0], coding.skill);
            expect(captured[1], highEnd);
            expect(
              captured[2],
              'Describe the sync stall and its acceptance tests.',
            );
            final args = written.single;
            final effectKey = args['effectKey'] as String;
            // The executor's handler writes exactly what it was asked to.
            expect(handled.single.$1, 'write_document_with_skill');
            expect(handled.single.$2, same(args));
            expect(
              captured[3],
              AiArtifactReference(
                type: AiArtifactType.journalEntry,
                id: MetadataService.deterministicId(
                  ChangeEffect(
                    key: effectKey,
                  ).entityInput(taskDocumentVersionEffectRole),
                ),
              ),
            );
            expect(args, {
              'newTitle': 'Sync fix prompt',
              'markdown': 'You are fixing the sync stall.',
              'summary': 'Fix the sync stall.',
              'oneLiner': 'A prompt that fixes the sync stall.',
              'skillId': skillPromptGenId,
              'skillRevision': documentSkillRevision(coding.skill),
              'sources': ['pullRequests'],
              'effectKey': effectKey,
            });
            expect(
              responseTo('call-1'),
              'Document `doc-9` now shows this version.',
            );
            final mutation = strategy.extractSuccessfulMutations().single;
            expect(mutation.toolName, 'write_document_with_skill');
            expect(mutation.arguments, isNot(contains('markdown')));
          },
        );

        void unavailable(DocumentModelProblem problem) => when(
          () => runner.generateTaskDocument(
            skill: any(named: 'skill'),
            profile: any(named: 'profile'),
            taskId: any(named: 'taskId'),
            request: any(named: 'request'),
            output: any(named: 'output'),
          ),
        ).thenThrow(DocumentModelUnavailable(problem));

        test(
          'when no model can write the skill, writes nothing and sends the '
          'agent to propose the document instead, without logging an error',
          () async {
            final logger = MockDomainLogger();
            for (final (problem, choice) in [
              (DocumentModelProblem.noHighEndModel, 'high-end thinking model'),
              (
                DocumentModelProblem.assignedModelUnavailable,
                'not available on this device',
              ),
            ]) {
              unavailable(problem);
              final strategy = bench(profile: highEnd, logger: logger);

              await ask(strategy, request, id: problem.name);

              final response = responseTo(problem.name);
              expect(response, contains(choice));
              expect(response, contains('"Penguin coding prompt"'));
              expect(response, contains('Do not write the document yourself'));
              expect(response, contains('call propose_document'));
            }
            expect(written, isEmpty);
            verifyNever(
              () => logger.error(
                any(),
                any(),
                stackTrace: any(named: 'stackTrace'),
                subDomain: any(named: 'subDomain'),
                message: any(named: 'message'),
              ),
            );
          },
        );

        test(
          'refuses a skill the library does not hold, before any call',
          () async {
            final strategy = bench(profile: highEnd);

            await ask(strategy, {...request, 'skillId': 'skill-made-up'});

            expectNoCall();
            expect(written, isEmpty);
            expect(
              responseTo('call-1'),
              contains('there is no writing skill `skill-made-up`'),
            );
          },
        );

        test(
          'a library that cannot be read refuses the call, logged, before '
          'any charge',
          () async {
            final logger = MockDomainLogger();
            when(
              () => library.find(any()),
            ).thenAnswer((_) async => throw StateError('db locked'));
            final strategy = bench(profile: highEnd, logger: logger);

            await ask(strategy, request);

            expectNoCall();
            expect(written, isEmpty);
            expect(
              responseTo('call-1'),
              contains('the writing skills could not be read'),
            );
            verify(
              () => logger.error(
                LogDomain.agentWorkflow,
                any(),
                stackTrace: any(named: 'stackTrace', that: isNotNull),
                subDomain: 'TaskAgentStrategy',
                message: 'Failed to read the writing skills',
              ),
            ).called(1);
          },
        );

        test('refuses when no runner, library or profile is wired', () async {
          await ask(bench(profile: highEnd, withRunner: false), request);
          await ask(
            bench(profile: highEnd, withLibrary: false),
            request,
            id: 'call-2',
          );
          await ask(bench(), request, id: 'call-3');

          expectNoCall();
          expect(written, isEmpty);
          for (final id in ['call-1', 'call-2', 'call-3']) {
            expect(responseTo(id), contains('is not configured'));
          }
        });

        test('refuses a call without a skill, a title or a request', () async {
          final strategy = bench(profile: highEnd);

          for (final (id, missing) in [
            ('no-skill', 'skillId'),
            ('no-title', 'newTitle'),
            ('no-request', 'request'),
          ]) {
            await ask(strategy, {...request, missing: ' '}, id: id);
            expect(responseTo(id), contains('requires "skillId"'));
          }
          expectNoCall();
          expect(written, isEmpty);
        });

        test(
          'a failed call writes nothing, is logged with its stack trace, '
          'and tells the agent not to try again',
          () async {
            final logger = MockDomainLogger();
            when(
              () => runner.generateTaskDocument(
                skill: any(named: 'skill'),
                profile: any(named: 'profile'),
                taskId: any(named: 'taskId'),
                request: any(named: 'request'),
                output: any(named: 'output'),
              ),
            ).thenAnswer((_) async => throw StateError('model down'));
            final strategy = bench(profile: highEnd, logger: logger);

            await ask(strategy, request);

            expect(written, isEmpty);
            expect(responseTo('call-1'), contains('Do not try again'));
            verify(
              () => logger.error(
                LogDomain.agentWorkflow,
                any(),
                stackTrace: any(named: 'stackTrace', that: isNotNull),
                subDomain: 'TaskAgentStrategy',
                message: 'Failed to write a document with a skill',
              ),
            ).called(1);
          },
        );

        test(
          'creates one document per title in a wake: a second call for the '
          'same title is refused before a second charge',
          () async {
            final strategy = bench(profile: highEnd);

            await ask(strategy, request);
            await ask(strategy, {
              'skillId': skillPromptGenId,
              'newTitle': 'SYNC FIX PROMPT',
              'request': 'Again.',
            }, id: 'call-2');

            verify(
              () => runner.generateTaskDocument(
                skill: any(named: 'skill'),
                profile: any(named: 'profile'),
                taskId: any(named: 'taskId'),
                request: any(named: 'request'),
                output: any(named: 'output'),
              ),
            ).called(1);
            expect(written, hasLength(1));
            expect(responseTo('call-2'), contains('already created'));
          },
        );
      });

      group('document tools', () {
        const brief = TaskDocumentSummary(
          id: 'doc-1',
          title: 'Launch brief',
          versionId: 'version-3',
          versionNumber: 3,
        );

        const briefText = TaskDocumentText(summary: brief, markdown: '# Brief');

        /// What the executor was asked to write, in order.
        late List<Map<String, dynamic>> written;

        /// The executor's answers, in order; success once they run out.
        late List<ToolExecutionResult> results;

        setUp(() {
          written = [];
          results = [];
          when(
            () => mockExecutor.execute(
              toolName: 'write_document_version',
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer((invocation) async {
            written.add(
              invocation.namedArguments[#args] as Map<String, dynamic>,
            );
            return results.isEmpty
                ? const ToolExecutionResult(
                    success: true,
                    output: 'Document `doc-1` now shows this version.',
                    mutatedEntityId: 'doc-1',
                  )
                : results.removeAt(0);
          });
        });

        ({TaskAgentStrategy strategy, ChangeSetBuilder builder}) docBench({
          Future<TaskDocumentText?> Function(String id)? read,
          List<TaskDocumentSummary> documents = const [brief],
          DocumentSkillLibrary? skills,
        }) => _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          taskDocuments: documents,
          readTaskDocument: read,
          documentSkills: skills,
        );

        test(
          'a partial read cannot authorize writing or continue after an edit',
          () async {
            var body = 'a' * 18000;
            final b = docBench(
              read: (_) async =>
                  TaskDocumentText(summary: brief, markdown: body),
            );
            await b.strategy.processToolCalls(
              toolCalls: [
                call('read_document', {'documentId': 'doc-1'}),
                call('write_document_version', {
                  'documentId': 'doc-1',
                  'markdown': 'new',
                  'changeSummary': 'change',
                }, id: 'call-2'),
              ],
              manager: mockManager,
            );
            expect(written, isEmpty);
            final page =
                jsonDecode(responseTo('call-1')) as Map<String, dynamic>;
            expect(page['next'], isA<String>());
            body = 'replacement';
            await b.strategy.processToolCalls(
              toolCalls: [
                call('read_document', {
                  'documentId': 'doc-1',
                  'cursor': page['next'],
                }, id: 'call-3'),
              ],
              manager: mockManager,
            );
            final stale = responseTo('call-3');
            expect(stale, contains('unavailable'));
            expect(stale, isNot(contains('replacement')));
          },
        );

        test('the final page permits an edit over the version read', () async {
          final b = docBench(
            read: (_) async =>
                TaskDocumentText(summary: brief, markdown: 'a' * 18000),
          );
          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}),
            ],
            manager: mockManager,
          );
          final page = jsonDecode(responseTo('call-1')) as Map<String, dynamic>;
          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {
                'documentId': 'doc-1',
                'cursor': page['next'],
              }, id: 'call-2'),
              call('write_document_version', {
                'documentId': 'doc-1',
                'markdown': 'new',
                'changeSummary': 'change',
              }, id: 'call-3'),
            ],
            manager: mockManager,
          );
          expect(written.single['baseVersionId'], brief.versionId);
        });

        test('read_document answers with the text as fenced user data, '
            'proposing nothing', () async {
          final b = docBench(
            read: (id) async => id == 'doc-1'
                ? const TaskDocumentText(summary: brief, markdown: '# Brief')
                : null,
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': ' doc-1 '}),
              call('read_document', {'documentId': 'doc-9'}, id: 'call-2'),
            ],
            manager: mockManager,
          );

          expect(responseTo('call-1'), contains('```markdown\n# Brief\n```'));
          expect(
            responseTo('call-2'),
            startsWith('Error: this task holds no document `doc-9`'),
          );
          expect(b.builder.items, isEmpty);
        });

        test(
          "read_document returns a skill-written version with the user's "
          'version of its skill as it reads now, and a skill the library no '
          'longer holds with none',
          () async {
            final codingDefault = findBuiltInSkill(skillPromptGenId)!;
            final library = MockDocumentSkillLibrary();
            when(() => library.find(any())).thenAnswer((_) async => null);
            when(() => library.find(skillPromptGenId)).thenAnswer(
              (_) async => DocumentSkill(
                skill: codingDefault.copyWith(
                  systemInstructions: 'Always name the Flutter version.',
                ),
                defaultSkill: codingDefault,
              ),
            );
            final b = docBench(
              skills: library,
              read: (id) async => TaskDocumentText(
                summary: brief,
                markdown: '# Brief',
                skillId: id == 'doc-1' ? skillPromptGenId : 'skill-deleted',
              ),
            );

            await b.strategy.processToolCalls(
              toolCalls: [
                call('read_document', {'documentId': 'doc-1'}),
                call('read_document', {'documentId': 'doc-2'}, id: 'call-2'),
              ],
              manager: mockManager,
            );

            final withSkill = responseTo('call-1');
            expect(withSkill, contains('Always name the Flutter version.'));
            expect(
              withSkill,
              isNot(contains(codingDefault.systemInstructions)),
            );
            expect(
              responseTo('call-2'),
              isNot(contains('<skill-instructions>')),
            );
          },
        );

        test('read_document answers with a sentence when the read fails or '
            'nothing is wired', () async {
          await docBench(
            read: (_) async => throw Exception('db'),
          ).strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}),
            ],
            manager: mockManager,
          );
          expect(
            responseTo('call-1'),
            'Error: the document could not be read right now.',
          );

          reset(mockManager);
          await docBench().strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}),
            ],
            manager: mockManager,
          );
          expect(
            responseTo('call-1'),
            'Error: read_document is not available.',
          );
        });

        test('a new version of a document read in this wake is written at '
            'once, over the version that read showed — never one the model '
            'names — and nothing waits for the user', () async {
          // The document moved on between the wake's listing and the read.
          const moved = TaskDocumentSummary(
            id: 'doc-1',
            title: 'Launch brief',
            versionId: 'version-4',
            versionNumber: 4,
          );
          final b = docBench(
            read: (_) async =>
                const TaskDocumentText(summary: moved, markdown: '# Brief'),
          );

          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}),
              call('write_document_version', {
                'documentId': ' doc-1 ',
                'markdown': '# Brief v5',
                'changeSummary': ' Adds dates. ',
                'baseVersionId': 'invented',
              }, id: 'call-2'),
            ],
            manager: mockManager,
          );

          expect(written.single, {
            'documentId': 'doc-1',
            'baseVersionId': 'version-4',
            'markdown': '# Brief v5',
            'changeSummary': 'Adds dates.',
          });
          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-2'),
            'Document `doc-1` now shows this version.',
          );
          // The report's editor learns what was written, without its text.
          final mutation = b.strategy.extractSuccessfulMutations().single;
          expect(mutation.toolName, 'write_document_version');
          expect(mutation.arguments, {
            'documentId': 'doc-1',
            'baseVersionId': 'version-4',
            'changeSummary': 'Adds dates.',
          });
        });

        test(
          'a document that has text is not rewritten unread: the write '
          'is refused, and goes through once the document was read',
          () async {
            final b = docBench(read: (_) async => briefText);
            final write = {
              'documentId': 'doc-1',
              'markdown': '# Brief v4',
              'changeSummary': 'Adds dates.',
            };

            await b.strategy.processToolCalls(
              toolCalls: [call('write_document_version', write)],
              manager: mockManager,
            );
            expect(written, isEmpty);
            expect(
              responseTo('call-1'),
              startsWith('ERROR: call read_document for `doc-1` first'),
            );
            expect(b.strategy.extractSuccessfulMutations(), isEmpty);

            await b.strategy.processToolCalls(
              toolCalls: [
                call('read_document', {'documentId': 'doc-1'}, id: 'call-2'),
                call('write_document_version', write, id: 'call-3'),
              ],
              manager: mockManager,
            );
            expect(written.single['baseVersionId'], 'version-3');
          },
        );

        test('a document with no text yet is written without a read, over '
            'nothing', () async {
          const empty = TaskDocumentSummary(id: 'doc-2', title: 'Notes');
          final b = docBench(documents: const [empty]);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('write_document_version', {
                'documentId': 'doc-2',
                'markdown': '# Notes',
                'changeSummary': 'First notes.',
              }),
            ],
            manager: mockManager,
          );

          expect(written.single, {
            'documentId': 'doc-2',
            'markdown': '# Notes',
            'changeSummary': 'First notes.',
          });
        });

        test('a new document is written under its trimmed title', () async {
          final b = docBench();

          await b.strategy.processToolCalls(
            toolCalls: [
              call('write_document_version', {
                'newTitle': ' Meeting summary ',
                'markdown': '# Summary',
                'changeSummary': 'The summary of the 19 Nov meeting.',
              }),
            ],
            manager: mockManager,
          );

          expect(written.single, {
            'newTitle': 'Meeting summary',
            'markdown': '# Summary',
            'changeSummary': 'The summary of the 19 Nov meeting.',
          });
          expect(b.builder.items, isEmpty);
        });

        for (final (label, args, error)
            in <(String, Map<String, dynamic>, String)>[
              (
                'no text',
                {'documentId': 'doc-1', 'markdown': ' ', 'changeSummary': 'x'},
                'ERROR: write_document_version requires the complete',
              ),
              (
                'both a document and a new title',
                {
                  'documentId': 'doc-1',
                  'newTitle': 'Other',
                  'markdown': 'x',
                  'changeSummary': 'x',
                },
                'ERROR: give either "documentId"',
              ),
              (
                'neither a document nor a new title',
                {'markdown': 'x', 'changeSummary': 'x'},
                'ERROR: give either "documentId"',
              ),
              (
                'a document the wake did not list',
                {'documentId': 'doc-9', 'markdown': 'x', 'changeSummary': 'x'},
                'ERROR: this task holds no document `doc-9`',
              ),
            ]) {
          test('refuses $label, writing nothing', () async {
            final b = docBench(read: (_) async => briefText);

            await b.strategy.processToolCalls(
              toolCalls: [call('write_document_version', args)],
              manager: mockManager,
            );

            expect(written, isEmpty);
            expect(b.builder.items, isEmpty);
            expect(
              responseTo('call-1'),
              allOf(startsWith(error), endsWith('Nothing was written.')),
            );
          });
        }

        test('one version per document in a wake, and one new document per '
            'title: a repeat writes nothing', () async {
          final b = docBench(read: (_) async => briefText);
          Map<String, dynamic> revision(String markdown) => {
            'documentId': 'doc-1',
            'markdown': markdown,
            'changeSummary': 'x',
          };
          Map<String, dynamic> creation(String title) => {
            'newTitle': title,
            'markdown': '# Summary',
            'changeSummary': 'x',
          };

          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}),
              call('write_document_version', revision('first'), id: 'call-2'),
              call('write_document_version', revision('second'), id: 'call-3'),
              call(
                'write_document_version',
                creation('Meeting summary'),
                id: 'call-4',
              ),
              call(
                'write_document_version',
                creation(' meeting SUMMARY '),
                id: 'call-5',
              ),
            ],
            manager: mockManager,
          );

          expect(written.map((args) => args['markdown']), [
            'first',
            '# Summary',
          ]);
          expect(
            responseTo('call-3'),
            startsWith('ERROR: you already wrote a version of "Launch brief"'),
          );
          expect(
            responseTo('call-5'),
            startsWith('ERROR: you already created "meeting SUMMARY"'),
          );
        });

        test('a write the document refused — it moved on meanwhile — is told '
            'to the agent, records nothing, and needs a fresh read before '
            'the next try', () async {
          results.add(
            const ToolExecutionResult(
              success: false,
              output:
                  'Error: the document changed after this version was '
                  'drafted; read it again and write the new version from its '
                  'current text.',
              errorMessage: 'Document version refused',
              nonRetryable: true,
            ),
          );
          final b = docBench(read: (_) async => briefText);
          final write = {
            'documentId': 'doc-1',
            'markdown': '# Brief v4',
            'changeSummary': 'x',
          };

          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}),
              call('write_document_version', write, id: 'call-2'),
              // Straight again, without reading what the document is now.
              call('write_document_version', write, id: 'call-3'),
            ],
            manager: mockManager,
          );

          expect(written, hasLength(1));
          expect(responseTo('call-2'), contains('read it again'));
          expect(
            responseTo('call-3'),
            startsWith('ERROR: call read_document for `doc-1` first'),
          );
          expect(b.strategy.extractSuccessfulMutations(), isEmpty);

          // Read again, the same wake may write after all.
          await b.strategy.processToolCalls(
            toolCalls: [
              call('read_document', {'documentId': 'doc-1'}, id: 'call-4'),
              call('write_document_version', write, id: 'call-5'),
            ],
            manager: mockManager,
          );
          expect(written, hasLength(2));
        });
      });

      group('link_pull_request', () {
        test('queues a confirmable proposal carrying the repository and '
            'title, reading the listing once per wake', () async {
          final b = bench(resolveUnlinked: listed);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('get_unlinked_pull_requests', {}),
              call('link_pull_request', {'number': 7}, id: 'call-2'),
            ],
            manager: mockManager,
          );

          final item = b.builder.items.single;
          expect(item.toolName, 'link_pull_request');
          expect(item.args, {
            'owner': 'penguin',
            'repo': 'colony',
            'number': 7,
            'title': 'Count igloos',
          });
          expect(
            item.humanSummary,
            'Link pull request penguin/colony#7 "Count igloos"',
          );
          expect(
            responseTo('call-2'),
            startsWith('OK — link_pull_request proposal recorded'),
          );
          // The bench resolver is not memoised; the wake's is. Each call
          // reads it — the workflow test pins the single GitHub read.
          expect(listings, 2);
        });

        for (final number in [7.0, '7', '#7']) {
          test('reads $number as pull request 7', () async {
            final b = bench(resolveUnlinked: listed);

            await b.strategy.processToolCalls(
              toolCalls: [
                call('link_pull_request', {'number': number}),
              ],
              manager: mockManager,
            );

            expect(b.builder.items.single.args['number'], 7);
          });
        }

        test('refuses a number not in the listing as linked, closed or '
            'invented', () async {
          final b = bench(resolveUnlinked: listed);

          await b.strategy.processToolCalls(
            toolCalls: [
              call('link_pull_request', {'number': 99}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            startsWith('ERROR: #99 is not an unlinked open pull request'),
          );
        });

        for (final bad in <Object?>[null, 0, -3, 7.5, 'seven', true]) {
          test('refuses a number of $bad', () async {
            final b = bench(resolveUnlinked: listed);

            await b.strategy.processToolCalls(
              toolCalls: [
                call('link_pull_request', {'number': bad}),
              ],
              manager: mockManager,
            );

            expect(b.builder.items, isEmpty);
            expect(
              responseTo('call-1'),
              startsWith('ERROR: link_pull_request requires an integer'),
            );
            expect(listings, 0);
          });
        }

        test(
          'reports a proposal the builder already holds as skipped',
          () async {
            final builder = ChangeSetBuilder(
              agentId: agentId,
              taskId: taskId,
              threadId: 'thread-001',
              runKey: 'run-key-001',
            );
            await builder.addItem(
              toolName: 'link_pull_request',
              args: const {
                'owner': 'penguin',
                'repo': 'colony',
                'number': 7,
                'title': 'Count igloos',
              },
              humanSummary: 'Link pull request penguin/colony#7 "Count igloos"',
            );
            final strategy = _createStrategy(
              executor: mockExecutor,
              syncService: mockSyncService,
              builder: builder,
              resolveUnlinkedPullRequests: listed,
            ).strategy;

            await strategy.processToolCalls(
              toolCalls: [
                call('link_pull_request', {'number': 7}),
              ],
              manager: mockManager,
            );

            expect(builder.items, hasLength(1));
            expect(responseTo('call-1'), startsWith('Skipped: '));
          },
        );

        test('refuses when the listing cannot be read', () async {
          final b = bench(resolveUnlinked: () async => throw Exception('x'));

          await b.strategy.processToolCalls(
            toolCalls: [
              call('link_pull_request', {'number': 7}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            startsWith('ERROR: the pull requests could not be read'),
          );
        });

        test('refuses when unwired', () async {
          final b = bench();

          await b.strategy.processToolCalls(
            toolCalls: [
              call('link_pull_request', {'number': 7}),
            ],
            manager: mockManager,
          );

          expect(b.builder.items, isEmpty);
          expect(
            responseTo('call-1'),
            'ERROR: link_pull_request is not available. No proposal was '
            'queued.',
          );
        });
      });
    });

    group('turn-boundary change-set flush', () {
      // Proposals reach the user while the agent is still working instead of
      // waiting out the report turn, its forced retry and the editor pass.

      test('flushes once per turn that queued a proposal', () async {
        var flushes = 0;
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          flushChangeSet: () async => flushes++,
        );

        await bench.strategy.processToolCalls(
          toolCalls: [
            _toolCall(
              id: 'call-1',
              name: 'update_task_priority',
              args: {'priority': 'P1'},
            ),
            _toolCall(
              id: 'call-2',
              name: 'update_task_estimate',
              args: {'minutes': 60},
            ),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, hasLength(2));
        expect(
          flushes,
          1,
          reason:
              'the whole turn batch is written by a single flush, not one '
              'write per tool call',
        );
      });

      test('does not flush on a turn that queued nothing', () async {
        var flushes = 0;
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          flushChangeSet: () async => flushes++,
        );
        when(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).thenAnswer(
          (_) async =>
              const ToolExecutionResult(success: true, output: 'recorded'),
        );

        // `record_observations` is private agent memory, not a proposal.
        await bench.strategy.processToolCalls(
          toolCalls: [
            _toolCall(
              id: 'call-1',
              name: 'record_observations',
              args: {
                'observations': [
                  {'kind': 'operational', 'content': 'noted'},
                ],
              },
            ),
          ],
          manager: mockManager,
        );

        expect(bench.builder.items, isEmpty);
        expect(flushes, 0, reason: 'nothing new to show the user');
      });

      test(
        'a revised time-entry text replaces the flushed one and flushes again',
        () async {
          // A later turn revising an already-flushed `update_time_entry`
          // leaves the staged count unchanged — `addItem` drops the earlier
          // proposal — so a count-based trigger would skip the flush and
          // leave the stale text confirmable on screen. The trigger is keyed
          // on fingerprints, so it fires.
          var flushes = 0;
          final bench = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            flushChangeSet: () async => flushes++,
          );

          await bench.strategy.processToolCalls(
            toolCalls: [
              _toolCall(
                id: 'call-1',
                name: 'update_time_entry',
                args: {'entryId': 'timer-1', 'summary': 'Terse'},
              ),
            ],
            manager: mockManager,
          );
          expect(flushes, 1);

          await bench.strategy.processToolCalls(
            toolCalls: [
              _toolCall(
                id: 'call-2',
                name: 'update_time_entry',
                args: {'entryId': 'timer-1', 'summary': 'Richer'},
              ),
            ],
            manager: mockManager,
          );

          expect(bench.builder.items.single.args['summary'], 'Richer');
          expect(flushes, 2, reason: 'the replacement must reach the screen');
        },
      );

      test('a failing flush does not abort the turn', () async {
        final logger = MockDomainLogger();
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          flushChangeSet: () async => throw Exception('write failed'),
          domainLogger: logger,
        );

        final action = await bench.strategy.processToolCalls(
          toolCalls: [
            _toolCall(
              id: 'call-1',
              name: 'update_task_priority',
              args: {'priority': 'P1'},
            ),
          ],
          manager: mockManager,
        );

        expect(
          action,
          ConversationAction.continueConversation,
          reason: 'the wake carries on; the end-of-wake build retries the item',
        );
        expect(
          bench.builder.items,
          hasLength(1),
          reason: 'the proposal stays staged for the final write',
        );
        verify(
          () => logger.error(
            LogDomain.agentWorkflow,
            any<Object>(),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'TaskAgentStrategy',
            message: any(
              named: 'message',
              that: contains('Incremental change-set flush failed'),
            ),
          ),
        ).called(1);
      });
    });

    group('deferred tools with changeSetBuilder', () {
      late ChangeSetBuilder csBuilder;
      late TaskAgentStrategy deferredStrategy;

      setUp(() {
        final bench = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          executeToolHandler: (toolName, args, manager) async =>
              const ToolExecutionResult(
                success: true,
                output: 'Tool executed successfully',
                mutatedEntityId: taskId,
              ),
        );
        csBuilder = bench.builder;
        deferredStrategy = bench.strategy;
      });

      test('routes deferred tools to change set builder', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-1',
            type: 'function',
            function: FunctionCall(
              name: 'set_task_title',
              arguments: jsonEncode({'title': 'New Title'}),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // Should NOT delegate to executor.
        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );

        // Should respond with queued message.
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('set_task_title proposal recorded'),
            ),
          ),
        ).called(1);

        // Item should be in the builder.
        expect(csBuilder.hasItems, isTrue);
        expect(csBuilder.items, hasLength(1));
        expect(csBuilder.items.first.toolName, 'set_task_title');
        expect(csBuilder.items.first.humanSummary, contains('New Title'));
      });

      test('still executes immediate tools (update_report)', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Report',
                'oneLiner': 'Implementation done, release next',
                'tldr': 'Implementation is done and release is next.',
              }),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(deferredStrategy.extractReportContent(), '# Report');
        expect(
          deferredStrategy.extractReportOneLiner(),
          'Implementation done, release next',
        );
        expect(csBuilder.hasItems, isFalse);
      });

      test('explodes batch checklist tools into individual items', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-batch',
            type: 'function',
            function: FunctionCall(
              name: 'add_multiple_checklist_items',
              arguments: jsonEncode({
                'items': [
                  {'title': 'Design mockup'},
                  {'title': 'Implement API'},
                  {'title': 'Write tests'},
                ],
              }),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(csBuilder.items, hasLength(3));
        expect(csBuilder.items[0].toolName, 'add_checklist_item');
        expect(csBuilder.items[0].humanSummary, 'Add: "Design mockup"');
        expect(csBuilder.items[1].humanSummary, 'Add: "Implement API"');
        expect(csBuilder.items[2].humanSummary, 'Add: "Write tests"');
      });

      test('queues an aliased deferred tool instead of applying it', () async {
        // DeepSeek V4 Flash 0731 called `update_task_title` for
        // `set_task_title`. Resolving the alias only inside the dispatcher is
        // not enough: the raw name misses AgentToolRegistry.deferredTools, so
        // the call falls through to the executor and changes the title the
        // user never confirmed. The alias must be a synonym, not a second,
        // autonomous spelling.
        final toolCalls = [
          ToolCall(
            id: 'call-alias',
            type: 'function',
            function: FunctionCall(
              name: 'update_task_title',
              arguments: jsonEncode({'title': 'Renamed by alias'}),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );

        expect(csBuilder.items, hasLength(1));
        // Queued under the canonical name, so the confirmation path applies
        // the same tool it would for the correctly-named call.
        expect(csBuilder.items.first.toolName, 'set_task_title');
        expect(
          csBuilder.items.first.humanSummary,
          contains('Renamed by alias'),
        );
      });

      test('explodes a batch tool whose array arrived as a string', () async {
        // Qwen3.6 35B A3B double-encoded every collection argument. The
        // exploder reads `args['items']` before the dispatcher ever sees the
        // call, and a string fails `array is! List`, so all three correct
        // items were dropped without ever reaching a proposal.
        final toolCalls = [
          ToolCall(
            id: 'call-stringified',
            type: 'function',
            function: FunctionCall(
              name: 'add_multiple_checklist_items',
              arguments: jsonEncode({
                'items': jsonEncode([
                  {'title': 'Design mockup'},
                  {'title': 'Implement API'},
                ]),
              }),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(csBuilder.items, hasLength(2));
        expect(csBuilder.items[0].humanSummary, 'Add: "Design mockup"');
        expect(csBuilder.items[1].humanSummary, 'Add: "Implement API"');
      });

      test('mixes deferred and immediate tools in one call', () async {
        when(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'done',
          ),
        );

        final toolCalls = [
          ToolCall(
            id: 'call-deferred',
            type: 'function',
            function: FunctionCall(
              name: 'update_task_estimate',
              arguments: jsonEncode({'minutes': 120}),
            ),
          ),
          ToolCall(
            id: 'call-report',
            type: 'function',
            function: FunctionCall(
              name: 'update_report',
              arguments: jsonEncode({
                'content': '# Summary',
                'oneLiner': 'Implementation done, release next',
                'tldr': 'Implementation is done and release is next.',
              }),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // Deferred tool should be in builder, not executed.
        expect(csBuilder.items, hasLength(1));
        expect(csBuilder.items.first.toolName, 'update_task_estimate');

        // Report should be handled immediately.
        expect(deferredStrategy.extractReportContent(), '# Summary');
        expect(
          deferredStrategy.extractReportOneLiner(),
          'Implementation done, release next',
        );

        // Executor should NOT have been called (only deferred + immediate).
        verifyNever(
          () => mockExecutor.execute(
            toolName: any(named: 'toolName'),
            args: any(named: 'args'),
            targetEntityId: any(named: 'targetEntityId'),
            resolveCategoryId: any(named: 'resolveCategoryId'),
            executeHandler: any(named: 'executeHandler'),
            readVectorClock: any(named: 'readVectorClock'),
          ),
        );
      });

      test('generates meaningful human summaries for each tool type', () async {
        final deferredToolCalls = <String, Map<String, dynamic>>{
          'set_task_title': {'title': 'Fix login bug'},
          'update_task_estimate': {'minutes': 60},
          'update_task_due_date': {'dueDate': '2024-06-30'},
          'update_task_priority': {'priority': 'P1'},
          'set_task_status': {'status': 'GROOMED'},
          'set_task_language': {'languageCode': 'de'},
          'assign_task_labels': {
            'labels': [
              {'id': 'l1', 'confidence': 'high'},
            ],
          },
        };

        for (final entry in deferredToolCalls.entries) {
          final toolCalls = [
            ToolCall(
              id: 'call-${entry.key}',
              type: 'function',
              function: FunctionCall(
                name: entry.key,
                arguments: jsonEncode(entry.value),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );
        }

        expect(csBuilder.items, hasLength(7));
        expect(csBuilder.items[0].humanSummary, 'Set title to "Fix login bug"');
        expect(csBuilder.items[1].humanSummary, 'Set estimate to 60 minutes');
        expect(csBuilder.items[2].humanSummary, 'Set due date to 2024-06-30');
        expect(csBuilder.items[3].humanSummary, 'Set priority to P1');
        expect(csBuilder.items[4].humanSummary, 'Set status to GROOMED');
        expect(csBuilder.items[5].humanSummary, 'Set language to "de"');
        // Labels are now exploded into individual items via batch path.
        expect(
          csBuilder.items[6].humanSummary,
          contains('Assign label:'),
        );
        expect(csBuilder.items[6].toolName, 'assign_task_label');
      });

      test(
        'generates correct human summary for create_time_entry — completed session',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-te',
              type: 'function',
              function: FunctionCall(
                name: 'create_time_entry',
                arguments: jsonEncode({
                  'startTime': '2026-03-17T14:00:00',
                  'endTime': '2026-03-17T15:30:00',
                  'summary': 'Worked on API integration',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(csBuilder.items.first.toolName, 'create_time_entry');
          expect(
            csBuilder.items.first.humanSummary,
            'Time entry 14:00–15:30: "Worked on API integration"',
          );
        },
      );

      test(
        'generates correct human summary for create_time_entry — running timer',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-timer',
              type: 'function',
              function: FunctionCall(
                name: 'create_time_entry',
                arguments: jsonEncode({
                  'startTime': '2026-03-17T09:05:00',
                  'summary': 'Starting morning standup',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(
            csBuilder.items.first.humanSummary,
            'Time entry from 09:05: "Starting morning standup"',
          );
        },
      );

      test(
        'uses raw endTime when create_time_entry includes an invalid end timestamp',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-invalid-end',
              type: 'function',
              function: FunctionCall(
                name: 'create_time_entry',
                arguments: jsonEncode({
                  'startTime': '2026-03-17T14:00:00',
                  'endTime': 'later',
                  'summary': 'Worked on API integration',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(
            csBuilder.items.first.humanSummary,
            'Time entry 14:00–later: "Worked on API integration"',
          );
        },
      );

      test(
        'rejects a create_time_entry without a string startTime, telling the '
        'model why',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-malformed-time-entry',
              type: 'function',
              function: FunctionCall(
                name: 'create_time_entry',
                arguments: jsonEncode({
                  'startTime': 42,
                  'endTime': true,
                  'summary': {'text': 'bad'},
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, isEmpty);
          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-malformed-time-entry',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, contains('missing a string "startTime"'));
        },
      );

      test(
        'keeps a non-string endTime visible as "?" in the summary',
        () async {
          await deferredStrategy.processToolCalls(
            toolCalls: [
              ToolCall(
                id: 'call-bad-end',
                type: 'function',
                function: FunctionCall(
                  name: 'create_time_entry',
                  arguments: jsonEncode({
                    'entries': [
                      {'startTime': '2026-03-17T14:00:00', 'endTime': true},
                    ],
                  }),
                ),
              ),
            ],
            manager: mockManager,
          );

          expect(
            csBuilder.items.single.humanSummary,
            'Time entry 14:00–?: ""',
          );
        },
      );

      group('dictation with several work blocks', () {
        ToolCall createCall(
          String id,
          List<Map<String, dynamic>> entries,
        ) => ToolCall(
          id: id,
          type: 'function',
          function: FunctionCall(
            name: 'create_time_entry',
            arguments: jsonEncode({'entries': entries}),
          ),
        );

        String responseTo(String callId) =>
            verify(
                  () => mockManager.addToolResponse(
                    toolCallId: callId,
                    response: captureAny(named: 'response'),
                  ),
                ).captured.single
                as String;

        // "I worked on it 11:30–13:00, 14:00–15:30, 16:00–17:00 and
        // 18:00–19:30 today."
        const blocks = [
          {
            'startTime': '2026-03-17T11:30:00',
            'endTime': '2026-03-17T13:00:00',
            'summary': 'Drafted the API schema',
          },
          {
            'startTime': '2026-03-17T14:00:00',
            'endTime': '2026-03-17T15:30:00',
            'summary': 'Wrote the client',
          },
          {
            'startTime': '2026-03-17T16:00:00',
            'endTime': '2026-03-17T17:00:00',
            'summary': 'Reviewed the tests',
          },
          {
            'startTime': '2026-03-17T18:00:00',
            'endTime': '2026-03-17T19:30:00',
            'summary': 'Fixed the review findings',
          },
        ];

        test(
          'proposes every block in one wake, each as its own single-session '
          'suggestion',
          () async {
            await deferredStrategy.processToolCalls(
              toolCalls: [createCall('call-blocks', blocks)],
              manager: mockManager,
            );

            // One confirmable item per block, each in the flat form the
            // dispatcher applies — never a merged batch.
            expect(
              csBuilder.items.map((item) => item.toolName),
              List.filled(4, 'create_time_entry'),
            );
            expect(csBuilder.items.map((item) => item.args), blocks);
            expect(csBuilder.items.map((item) => item.humanSummary), [
              'Time entry 11:30–13:00: "Drafted the API schema"',
              'Time entry 14:00–15:30: "Wrote the client"',
              'Time entry 16:00–17:00: "Reviewed the tests"',
              'Time entry 18:00–19:30: "Fixed the review findings"',
            ]);
            expect(responseTo('call-blocks'), contains('4 item(s) queued'));
          },
        );

        test(
          'queues a second create_time_entry call in the same wake instead '
          'of rejecting it as single-use',
          () async {
            await deferredStrategy.processToolCalls(
              toolCalls: [
                createCall('call-first', blocks.sublist(0, 2)),
                createCall('call-second', blocks.sublist(2)),
              ],
              manager: mockManager,
            );

            expect(csBuilder.items.map((item) => item.args), blocks);
            expect(responseTo('call-second'), contains('2 item(s) queued'));
          },
        );

        test(
          'drops a block repeated in the same wake as redundant',
          () async {
            await deferredStrategy.processToolCalls(
              toolCalls: [
                createCall('call-first', blocks),
                createCall('call-repeat', [blocks.first]),
              ],
              manager: mockManager,
            );

            expect(csBuilder.items, hasLength(4));
            expect(
              responseTo('call-repeat'),
              contains('Skipped 1 redundant update(s)'),
            );
          },
        );

        test(
          'queues one running timer and rejects a second, keeping the '
          'completed blocks',
          () async {
            await deferredStrategy.processToolCalls(
              toolCalls: [
                createCall('call-timers', [
                  blocks.first,
                  {'startTime': '2026-03-17T20:00:00', 'summary': 'Timer one'},
                  {'startTime': '2026-03-17T20:05:00', 'summary': 'Timer two'},
                ]),
              ],
              manager: mockManager,
            );

            expect(csBuilder.items.map((item) => item.humanSummary), [
              'Time entry 11:30–13:00: "Drafted the API schema"',
              'Time entry from 20:00: "Timer one"',
            ]);
            final response = responseTo('call-timers');
            expect(response, contains('2 item(s) queued'));
            expect(
              response,
              contains('at most one entry may omit endTime'),
            );
          },
        );
      });

      test(
        'summarizes an echoed update_running_timer as the text revision it '
        'became',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-update-timer',
              type: 'function',
              function: FunctionCall(
                name: 'update_running_timer',
                arguments: jsonEncode({
                  'timerId': 'timer-123',
                  'summary': '  Refined description of work in progress  ',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(csBuilder.items.first.toolName, 'update_time_entry');
          expect(
            csBuilder.items.first.humanSummary,
            'Revise time entry text: '
            '"Refined description of work in progress"',
          );
        },
      );

      test(
        'generates correct human summary for update_time_entry',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-update-time-entry',
              type: 'function',
              function: FunctionCall(
                name: 'update_time_entry',
                arguments: jsonEncode({
                  'entryId': 'entry-123',
                  'startTime': '2026-03-17T14:15:00',
                  'endTime': '2026-03-17T15:45:00',
                  'summary': '  Refined historical session  ',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(csBuilder.items.first.toolName, 'update_time_entry');
          expect(
            csBuilder.items.first.humanSummary,
            'Update time entry 14:15–15:45: '
            '"Refined historical session"',
          );
        },
      );

      test(
        'generates readable human summary for text-only update_time_entry',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-update-time-entry-text',
              type: 'function',
              function: FunctionCall(
                name: 'update_time_entry',
                arguments: jsonEncode({
                  'entryId': 'entry-123',
                  'summary': 'Added rollout discussion',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(
            csBuilder.items.first.humanSummary,
            'Revise time entry text: "Added rollout discussion"',
          );
        },
      );

      test(
        'generates time-range-only summary for update_time_entry with no summary',
        () async {
          // When the LLM omits (or blanks out) the summary field, the human
          // summary should describe only the time range rather than crashing or
          // producing an empty string.
          final toolCalls = [
            ToolCall(
              id: 'call-te-nosummary',
              type: 'function',
              function: FunctionCall(
                name: 'update_time_entry',
                arguments: jsonEncode({
                  'entryId': 'entry-456',
                  'startTime': '2026-03-17T09:00:00',
                  'endTime': '2026-03-17T10:30:00',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(
            csBuilder.items.first.humanSummary,
            'Update time entry 09:00–10:30',
          );
        },
      );

      test(
        'generates bare label for update_time_entry with no summary and no times',
        () async {
          // Neither summary nor time fields: falls through to the empty-range
          // empty-summary branch and returns the bare label.
          final toolCalls = [
            ToolCall(
              id: 'call-te-empty',
              type: 'function',
              function: FunctionCall(
                name: 'update_time_entry',
                arguments: jsonEncode({
                  'entryId': 'entry-789',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(csBuilder.items.first.humanSummary, 'Update time entry');
        },
      );

      test(
        'returns Skipped response when addItem reports a within-wake duplicate',
        () async {
          // Pre-seed the ChangeSetBuilder with the identical item so the first
          // call to processToolCalls triggers the within-wake fingerprint dedup
          // inside ChangeSetBuilder.addItem (not the _usedDeferredTools check
          // which runs at a higher level and blocks repeat *single-use* tools).
          // The strategy must surface the "Already queued" message prefixed with
          // "Skipped:" to the LLM.
          //
          // We use update_task_priority because it is:
          //  - a non-batch deferred tool (routes through _addToChangeSet → addItem)
          //  - single-use (isSingleUse == true)
          // Pre-seeding bypasses the single-use guard and lets addItem's own
          // fingerprint dedup fire on the first processToolCalls call.
          await csBuilder.addItem(
            toolName: 'update_task_priority',
            args: {'priority': 'P2'},
            humanSummary: 'pre-seeded',
          );

          final toolCalls = [
            ToolCall(
              id: 'call-dedup',
              type: 'function',
              function: FunctionCall(
                name: 'update_task_priority',
                arguments: jsonEncode({'priority': 'P2'}),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          // Builder still has only the pre-seeded item; the duplicate was not
          // added.
          expect(csBuilder.items, hasLength(1));
          expect(csBuilder.items.first.humanSummary, 'pre-seeded');

          // The strategy forwards the "Already queued" message to the LLM
          // with a "Skipped:" prefix.
          final capturedResponse =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-dedup',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(capturedResponse, startsWith('Skipped:'));
          expect(capturedResponse, contains('Already queued'));
        },
      );

      test(
        'handles a malformed update_time_entry summary without crashing',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-malformed-update',
              type: 'function',
              function: FunctionCall(
                name: 'update_time_entry',
                arguments: jsonEncode({
                  'entryId': 'timer-123',
                  'summary': 99,
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          // A non-string summary is no text, so the line names no range and
          // no text rather than rendering an empty quote.
          expect(csBuilder.items.first.humanSummary, 'Update time entry');
        },
      );

      test('handles malformed labels arg without crashing', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-bad-labels',
            type: 'function',
            function: FunctionCall(
              name: 'assign_task_labels',
              arguments: jsonEncode({'labels': 'not-a-list'}),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // Malformed labels (not a list) are rejected — no placeholder
        // item is queued to the change set.
        expect(csBuilder.items, isEmpty);
      });

      test('warns LLM when batch items contain non-map elements', () async {
        final toolCalls = [
          ToolCall(
            id: 'call-mixed',
            type: 'function',
            function: FunctionCall(
              name: 'add_multiple_checklist_items',
              arguments: jsonEncode({
                'items': [
                  {'title': 'Valid item'},
                  'not-a-map',
                  42,
                ],
              }),
            ),
          ),
        ];

        await deferredStrategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // Only the valid map item should be in the builder.
        expect(csBuilder.items, hasLength(1));
        expect(csBuilder.items.first.humanSummary, 'Add: "Valid item"');
        final successfulMutations = deferredStrategy
            .extractSuccessfulMutations();
        expect(successfulMutations, hasLength(1));
        expect(
          successfulMutations.single.toolName,
          TaskAgentToolNames.addChecklistItem,
        );
        expect(successfulMutations.single.arguments, {'title': 'Valid item'});

        // LLM should be warned about skipped items.
        final captured = verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-mixed',
            response: captureAny(named: 'response'),
          ),
        ).captured;
        expect(
          captured.last as String,
          contains('2 malformed item(s) skipped'),
        );
        expect(
          captured.last as String,
          contains('1 item(s) queued'),
        );
      });

      test(
        'suppresses redundant non-batch tool and feeds back to LLM',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => kTestTaskMetadataSnapshot,
          );

          final toolCalls = [
            ToolCall(
              id: 'call-redundant',
              type: 'function',
              function: FunctionCall(
                name: 'update_task_estimate',
                arguments: jsonEncode({'minutes': 120}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isFalse);
          expect(strategy.extractSuccessfulMutations(), isEmpty);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-redundant',
              response: 'Skipped: estimate is already 120 minutes.',
            ),
          ).called(1);
        },
      );

      test(
        'keeps non-redundant non-batch tool when metadata differs',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => kTestTaskMetadataSnapshot,
          );

          final toolCalls = [
            ToolCall(
              id: 'call-actual',
              type: 'function',
              function: FunctionCall(
                name: 'update_task_priority',
                arguments: jsonEncode({'priority': 'P0'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isTrue);
          expect(builder.items.first.toolName, 'update_task_priority');
          final successfulMutations = strategy.extractSuccessfulMutations();
          expect(successfulMutations, hasLength(1));
          expect(
            successfulMutations.single.toolName,
            TaskAgentToolNames.updateTaskPriority,
          );
          expect(successfulMutations.single.arguments, {'priority': 'P0'});
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-actual',
              response: any(
                named: 'response',
                that: contains('update_task_priority proposal recorded'),
              ),
            ),
          ).called(1);
        },
      );

      test(
        'set_task_title auto-applies when current title is null',
        () async {
          const emptyTitleSnapshot = (
            title: null,
            status: 'IN PROGRESS',
            priority: 'P1',
            estimateMinutes: 120,
            dueDate: '2026-03-15',
            languageCode: 'en',
          ) as TaskMetadataSnapshot;
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => emptyTitleSnapshot,
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Title applied immediately.',
              mutatedEntityId: 'task-001',
            ),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-initial-title',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'Buy groceries'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(
            builder.hasItems,
            isFalse,
            reason: 'initial title should bypass the change-set builder',
          );
          final executed = verify(
            () => mockExecutor.execute(
              toolName: captureAny(named: 'toolName'),
              args: captureAny(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).captured;
          expect(executed[0], TaskAgentToolNames.setTaskTitle);
          expect(executed[1], equals(const {'title': 'Buy groceries'}));
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-initial-title',
              response: 'Title applied immediately.',
            ),
          ).called(1);
        },
      );

      test(
        'set_task_title auto-applies when current title is whitespace-only',
        () async {
          const blankTitleSnapshot = (
            title: '   ',
            status: 'IN PROGRESS',
            priority: 'P1',
            estimateMinutes: 120,
            dueDate: '2026-03-15',
            languageCode: 'en',
          ) as TaskMetadataSnapshot;
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => blankTitleSnapshot,
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'ok',
              mutatedEntityId: 'task-001',
            ),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-blank-title',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'Write specs'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isFalse);
          verify(
            () => mockExecutor.execute(
              toolName: TaskAgentToolNames.setTaskTitle,
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).called(1);
        },
      );

      test(
        'set_task_title falls back to a proposal when initial auto-apply is '
        'policy denied',
        () async {
          const emptyTitleSnapshot = (
            title: null,
            status: 'IN PROGRESS',
            priority: 'P1',
            estimateMinutes: 120,
            dueDate: '2026-03-15',
            languageCode: 'en',
          ) as TaskMetadataSnapshot;
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => emptyTitleSnapshot,
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Policy denied: Category cat-999 not in allowed set',
              policyDenied: true,
            ),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-policy-denied-title',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'PR Review for Ibad'}),
              ),
            ),
            ToolCall(
              id: 'call-repeat-title',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'PR Review for Ibad'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          verify(
            () => mockExecutor.execute(
              toolName: TaskAgentToolNames.setTaskTitle,
              args: const {'title': 'PR Review for Ibad'},
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).called(1);

          expect(builder.hasItems, isTrue);
          expect(builder.items, hasLength(1));
          final successfulMutations = strategy.extractSuccessfulMutations();
          expect(successfulMutations, hasLength(1));
          expect(
            successfulMutations.single.toolName,
            TaskAgentToolNames.setTaskTitle,
          );
          expect(successfulMutations.single.arguments, {
            'title': 'PR Review for Ibad',
          });
          expect(
            builder.items.single.toolName,
            TaskAgentToolNames.setTaskTitle,
          );
          expect(
            builder.items.single.humanSummary,
            'Set title to "PR Review for Ibad"',
          );
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-policy-denied-title',
              response: any(
                named: 'response',
                that: contains('set_task_title proposal recorded'),
              ),
            ),
          ).called(1);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-repeat-title',
              response: any(
                named: 'response',
                that: contains('already called this session'),
              ),
            ),
          ).called(1);
          final persistedMessages = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<AgentMessageEntity>().toList();
          expect(
            persistedMessages.where(
              (message) =>
                  message.kind == AgentMessageKind.toolResult &&
                  message.metadata.toolName ==
                      TaskAgentToolNames.setTaskTitle &&
                  message.metadata.errorMessage == null &&
                  !message.metadata.policyDenied,
            ),
            hasLength(1),
          );
        },
      );

      test(
        'set_task_title policy fallback rechecks metadata before queuing',
        () async {
          var resolveCount = 0;
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async {
              resolveCount += 1;
              return (
                title: resolveCount == 1 ? null : 'PR Review for Ibad',
                status: 'IN PROGRESS',
                priority: 'P1',
                estimateMinutes: 120,
                dueDate: '2026-03-15',
                languageCode: 'en',
              ) as TaskMetadataSnapshot;
            },
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Policy denied: Category cat-999 not in allowed set',
              policyDenied: true,
            ),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-policy-denied-title',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'PR Review for Ibad'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(resolveCount, 2);
          expect(
            builder.hasItems,
            isFalse,
            reason:
                'fresh metadata should suppress a now-redundant fallback '
                'proposal',
          );
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-policy-denied-title',
              response: 'Skipped: title is already "PR Review for Ibad".',
            ),
          ).called(1);
        },
      );

      test(
        'set_task_title stays deferred when an existing title is present',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => kTestTaskMetadataSnapshot,
          );

          final toolCalls = [
            ToolCall(
              id: 'call-rename',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'New name'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isTrue);
          expect(
            builder.items.single.toolName,
            TaskAgentToolNames.setTaskTitle,
          );
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test(
        'set_task_title cannot auto-apply twice in the same wake',
        () async {
          // Regression guard against the stale-cache double-apply bug:
          // if an LLM emits two back-to-back set_task_title calls (a
          // common failure mode for smaller models), only the first
          // should auto-apply. The second must either (a) observe the
          // freshly-populated title on a forced re-read, or (b) hit the
          // single-use deferred guard — in either case, it must not
          // silently overwrite the title the executor just wrote.
          var autoApplied = 0;
          var currentTitle = '';
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async {
              return (
                title: currentTitle.isEmpty ? null : currentTitle,
                status: 'IN PROGRESS',
                priority: 'P1',
                estimateMinutes: 120,
                dueDate: '2026-03-15',
                languageCode: 'en',
              ) as TaskMetadataSnapshot;
            },
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer((invocation) async {
            autoApplied += 1;
            final args =
                invocation.namedArguments[const Symbol('args')]!
                    as Map<String, dynamic>;
            currentTitle = args['title']! as String;
            return const ToolExecutionResult(
              success: true,
              output: 'applied',
              mutatedEntityId: 'task-001',
            );
          });

          final toolCalls = [
            ToolCall(
              id: 'call-first',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'First title'}),
              ),
            ),
            ToolCall(
              id: 'call-second',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'Second title'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(
            autoApplied,
            1,
            reason: 'only the first call must auto-apply',
          );
          expect(
            currentTitle,
            'First title',
            reason:
                'the second call must not silently overwrite the first '
                'via the stale-cache path',
          );
        },
      );

      test(
        'successful auto-apply invalidates the metadata cache primed by an '
        'earlier redundancy check',
        () async {
          // Wake order: (1) a redundancy check on update_task_estimate
          // resolves and caches the snapshot, (2) a set_task_title
          // auto-apply succeeds — which must invalidate that cache —
          // (3) a second update_task_estimate must therefore re-resolve
          // fresh metadata instead of reusing the pre-auto-apply snapshot.
          var resolverCalls = 0;
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async {
              resolverCalls++;
              return (
                title: resolverCalls >= 3 ? 'Cache test' : null,
                status: 'IN PROGRESS',
                priority: 'P1',
                // The estimate changes after the auto-apply: a stale cache
                // would still say 240 and wrongly skip the third call.
                estimateMinutes: resolverCalls >= 3 ? 999 : 240,
                dueDate: '2026-03-15',
                languageCode: 'en',
              );
            },
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Title applied immediately.',
              mutatedEntityId: 'task-001',
            ),
          );

          ToolCall call(
            String id,
            String name,
            Map<String, dynamic> args,
          ) => ToolCall(
            id: id,
            type: 'function',
            function: FunctionCall(
              name: name,
              arguments: jsonEncode(args),
            ),
          );

          await strategy.processToolCalls(
            toolCalls: [
              // (1) Redundant against the cached 240-minute snapshot.
              call('call-est-1', TaskAgentToolNames.updateTaskEstimate, {
                'minutes': 240,
              }),
              // (2) Auto-applies (title empty) and invalidates the cache.
              call('call-title', TaskAgentToolNames.setTaskTitle, {
                'title': 'Cache test',
              }),
              // (3) Must re-resolve: against the fresh 999-minute snapshot
              // this is NOT redundant and must be queued.
              call('call-est-2', TaskAgentToolNames.updateTaskEstimate, {
                'minutes': 240,
              }),
            ],
            manager: mockManager,
          );

          // Redundancy check + always-fresh auto-apply check + post-
          // invalidation redundancy re-check + the fresh read of the value
          // the queued proposal is made against.
          expect(resolverCalls, 4);

          // First estimate proposal was suppressed as redundant.
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-est-1',
              response: any(named: 'response', that: contains('Skipped')),
            ),
          ).called(1);

          // Third proposal was queued, not skipped against stale metadata.
          expect(builder.items, hasLength(1));
          expect(
            builder.items.single.toolName,
            TaskAgentToolNames.updateTaskEstimate,
          );
          // Confirming it applies only while the estimate is still the one
          // the proposal saw.
          expect(builder.items.single.base, {'estimateMinutes': 999});
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-est-2',
              response: any(
                named: 'response',
                that: isNot(contains('Skipped')),
              ),
            ),
          ).called(1);
        },
      );

      test(
        'set_task_title stays deferred when no resolveTaskMetadata is wired',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            // resolveTaskMetadata intentionally omitted.
          );

          final toolCalls = [
            ToolCall(
              id: 'call-no-resolver',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'Something'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(
            builder.hasItems,
            isTrue,
            reason: 'without a resolver, fall back to the deferred path',
          );
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test(
        'set_task_title stays deferred when resolveTaskMetadata throws',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => throw Exception('resolver down'),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-throws',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'Any'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(
            builder.hasItems,
            isTrue,
            reason:
                'resolver failure should not auto-apply; must fall through '
                'to the deferred path',
          );
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test(
        'set_task_title stays deferred when resolveTaskMetadata returns null',
        () async {
          // Mirrors the non-Task-entity case where
          // ChangeProposalFilter.resolveTaskMetadata returns null.
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => null,
          );

          final toolCalls = [
            ToolCall(
              id: 'call-null-snap',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskTitle,
                arguments: jsonEncode({'title': 'Any'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isTrue);
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test(
        'set_task_language auto-applies when current language is null',
        () async {
          const emptyLanguageSnapshot = (
            title: 'Buy groceries',
            status: 'IN PROGRESS',
            priority: 'P1',
            estimateMinutes: 120,
            dueDate: '2026-03-15',
            languageCode: null,
          ) as TaskMetadataSnapshot;
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => emptyLanguageSnapshot,
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Language applied immediately.',
              mutatedEntityId: 'task-001',
            ),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-initial-lang',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskLanguage,
                arguments: jsonEncode({'languageCode': 'en'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(
            builder.hasItems,
            isFalse,
            reason: 'initial language should bypass the change-set builder',
          );
          final executed = verify(
            () => mockExecutor.execute(
              toolName: captureAny(named: 'toolName'),
              args: captureAny(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).captured;
          expect(executed[0], TaskAgentToolNames.setTaskLanguage);
          expect(executed[1], equals(const {'languageCode': 'en'}));
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-initial-lang',
              response: 'Language applied immediately.',
            ),
          ).called(1);
        },
      );

      test(
        'set_task_language stays deferred when a language is already present',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => kTestTaskMetadataSnapshot,
          );

          final toolCalls = [
            ToolCall(
              id: 'call-relang',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskLanguage,
                arguments: jsonEncode({'languageCode': 'de'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isTrue);
          expect(
            builder.items.single.toolName,
            TaskAgentToolNames.setTaskLanguage,
          );
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test(
        'set_task_language cannot auto-apply twice in the same wake',
        () async {
          // Regression guard mirroring the title double-apply case: two
          // back-to-back set_task_language calls must only auto-apply
          // once, with the second either observing the freshly-populated
          // language on a forced re-read or hitting the single-use
          // deferred guard.
          var autoApplied = 0;
          var currentLanguage = '';
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async {
              return (
                title: 'Buy groceries',
                status: 'IN PROGRESS',
                priority: 'P1',
                estimateMinutes: 120,
                dueDate: '2026-03-15',
                languageCode: currentLanguage.isEmpty ? null : currentLanguage,
              ) as TaskMetadataSnapshot;
            },
          );

          when(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          ).thenAnswer((invocation) async {
            autoApplied += 1;
            final args =
                invocation.namedArguments[const Symbol('args')]!
                    as Map<String, dynamic>;
            currentLanguage = args['languageCode']! as String;
            return const ToolExecutionResult(
              success: true,
              output: 'applied',
              mutatedEntityId: 'task-001',
            );
          });

          final toolCalls = [
            ToolCall(
              id: 'call-lang-first',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskLanguage,
                arguments: jsonEncode({'languageCode': 'en'}),
              ),
            ),
            ToolCall(
              id: 'call-lang-second',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskLanguage,
                arguments: jsonEncode({'languageCode': 'de'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(
            autoApplied,
            1,
            reason: 'only the first language call must auto-apply',
          );
          expect(
            currentLanguage,
            'en',
            reason:
                'the second call must not silently overwrite the first '
                'via the stale-cache path',
          );
        },
      );

      test(
        'set_task_language stays deferred when resolveTaskMetadata throws',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            resolveTaskMetadata: () async => throw Exception('resolver down'),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-lang-throws',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.setTaskLanguage,
                arguments: jsonEncode({'languageCode': 'en'}),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isTrue);
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );
        },
      );

      test('keeps tool when resolver throws (conservative)', () async {
        final (:strategy, :builder) = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          resolveTaskMetadata: () async => throw Exception('DB error'),
        );

        final toolCalls = [
          ToolCall(
            id: 'call-err',
            type: 'function',
            function: FunctionCall(
              name: 'update_task_estimate',
              arguments: jsonEncode({'minutes': 120}),
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(builder.hasItems, isTrue);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-err',
            response: any(
              named: 'response',
              that: contains('update_task_estimate proposal recorded'),
            ),
          ),
        ).called(1);
      });

      test(
        'redundant batch items include redundancy info in response',
        () async {
          final (:strategy, :builder) = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            checklistItemStateResolver: (id) async =>
                (title: 'Buy groceries', isChecked: true, isArchived: null),
          );

          final toolCalls = [
            ToolCall(
              id: 'call-batch-redundant',
              type: 'function',
              function: FunctionCall(
                name: 'update_checklist_items',
                arguments: jsonEncode({
                  'items': [
                    {'id': 'item-1', 'isChecked': true},
                  ],
                }),
              ),
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(builder.hasItems, isFalse);

          final captured = verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-batch-redundant',
              response: captureAny(named: 'response'),
            ),
          ).captured;
          expect(
            captured.last as String,
            contains('Skipped 1 redundant update(s)'),
          );
          expect(
            captured.last as String,
            contains('"Buy groceries" is already checked'),
          );
        },
      );

      test(
        'routes create_follow_up_task to addFollowUpTask and returns '
        'placeholder ID',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-split',
              type: 'function',
              function: FunctionCall(
                name: 'create_follow_up_task',
                arguments: jsonEncode({'title': 'Design v2'}),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          // Should be routed to addFollowUpTask (has _placeholderTaskId).
          expect(csBuilder.items, hasLength(1));
          expect(
            csBuilder.items.first.toolName,
            'create_follow_up_task',
          );
          expect(
            csBuilder.items.first.args['_placeholderTaskId'],
            isNotNull,
          );
          expect(
            csBuilder.items.first.humanSummary,
            'Create follow-up task: "Design v2"',
          );

          // Response should contain the placeholder ID.
          final captured = verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-split',
              response: captureAny(named: 'response'),
            ),
          ).captured;
          final response = captured.last as String;
          expect(response, contains('Proposal queued for user review'));
          expect(response, contains('targetTaskId'));
        },
      );

      test(
        'create_follow_up_task with a relation names it in the summary',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-split-rel',
              type: 'function',
              function: FunctionCall(
                name: 'create_follow_up_task',
                arguments: jsonEncode({
                  'title': 'Prerequisite work',
                  'relation': 'is_blocked_by',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          expect(csBuilder.items.first.args['relation'], 'is_blocked_by');
          expect(
            csBuilder.items.first.humanSummary,
            'Create follow-up task: "Prerequisite work" — '
            'this task is blocked by it',
          );
        },
      );

      test(
        'create_follow_up_task treats relates_to as the omitted default',
        () async {
          // Both spellings apply the identical plain link, so they must
          // collapse to one proposal — otherwise Confirm all would create
          // the same follow-up twice.
          final toolCalls = [
            ToolCall(
              id: 'call-split-plain',
              type: 'function',
              function: FunctionCall(
                name: 'create_follow_up_task',
                arguments: jsonEncode({'title': 'Twin task'}),
              ),
            ),
            ToolCall(
              id: 'call-split-relates',
              type: 'function',
              function: FunctionCall(
                name: 'create_follow_up_task',
                arguments: jsonEncode({
                  'title': 'Twin task',
                  'relation': 'relates_to',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(1));
          final item = csBuilder.items.single;
          expect(item.args.containsKey('relation'), isFalse);
          expect(item.humanSummary, 'Create follow-up task: "Twin task"');
        },
      );

      test(
        'create_follow_up_task rejects an unknown relation fail-closed',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-split-bad',
              type: 'function',
              function: FunctionCall(
                name: 'create_follow_up_task',
                arguments: jsonEncode({
                  'title': 'Doomed',
                  'relation': 'parent_of',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, isEmpty);
          verify(
            () => mockManager.addToolResponse(
              toolCallId: 'call-split-bad',
              response: any(
                named: 'response',
                that: allOf(
                  contains('"relation" must be one of'),
                  contains('No proposal was queued'),
                ),
              ),
            ),
          ).called(1);
        },
      );

      test(
        'migrate_checklist_items passes targetTaskId as groupId',
        () async {
          final toolCalls = [
            ToolCall(
              id: 'call-migrate',
              type: 'function',
              function: FunctionCall(
                name: 'migrate_checklist_items',
                arguments: jsonEncode({
                  'targetTaskId': 'placeholder-123',
                  'items': [
                    {'id': 'item-1', 'title': 'Buy milk'},
                    {'id': 'item-2', 'title': 'Walk dog'},
                  ],
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(csBuilder.items, hasLength(2));
          // Each exploded item should have the groupId set.
          for (final item in csBuilder.items) {
            expect(item.toolName, 'migrate_checklist_item');
            expect(item.groupId, 'placeholder-123');
            expect(item.args['targetTaskId'], 'placeholder-123');
          }
        },
      );

      test(
        'migrate_checklist_items overrides LLM targetTaskId with real '
        'placeholder from create_follow_up_task',
        () async {
          // First, the LLM calls create_follow_up_task.
          final createCalls = [
            ToolCall(
              id: 'call-create',
              type: 'function',
              function: FunctionCall(
                name: 'create_follow_up_task',
                arguments: jsonEncode({
                  'title': 'Release Task',
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: createCalls,
            manager: mockManager,
          );

          // The builder should now have a follow-up task with a real
          // placeholder UUID.
          final realPlaceholder = csBuilder.followUpPlaceholderId;
          expect(realPlaceholder, isNotNull);
          expect(realPlaceholder, isNot('hallucinated_id'));

          // Then the LLM calls migrate_checklist_items with a hallucinated
          // targetTaskId that doesn't match the real placeholder.
          final migrateCalls = [
            ToolCall(
              id: 'call-migrate',
              type: 'function',
              function: FunctionCall(
                name: 'migrate_checklist_items',
                arguments: jsonEncode({
                  'targetTaskId': 'hallucinated_id',
                  'items': [
                    {'id': 'item-1', 'title': 'Do thing'},
                  ],
                }),
              ),
            ),
          ];

          await deferredStrategy.processToolCalls(
            toolCalls: migrateCalls,
            manager: mockManager,
          );

          // The migration item should have the REAL placeholder, not the
          // LLM's hallucinated one.
          final migrateItems = csBuilder.items.where(
            (i) => i.toolName == 'migrate_checklist_item',
          );
          expect(migrateItems, hasLength(1));
          expect(
            migrateItems.first.args['targetTaskId'],
            realPlaceholder,
          );
          expect(migrateItems.first.groupId, realPlaceholder);
        },
      );

      glados.Glados(
        glados.any.splitSequenceScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'matches generated follow-up and migration sequencing semantics',
        (scenario) async {
          final localExecutor = MockAgentToolExecutor();
          final localSyncService = MockAgentSyncService();
          final localManager = MockConversationManager();
          final (
            strategy: localStrategy,
            builder: localBuilder,
          ) = _createStrategy(
            executor: localExecutor,
            syncService: localSyncService,
          );
          when(
            () => localSyncService.upsertEntity(any()),
          ).thenAnswer((_) async {});

          await localStrategy.processToolCalls(
            toolCalls: scenario.toolCalls(),
            manager: localManager,
          );

          verifyNever(
            () => localExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );

          final placeholder = scenario.expectedPlaceholder(taskId);
          final createItems = localBuilder.items.where(
            (item) => item.toolName == TaskAgentToolNames.createFollowUpTask,
          );
          expect(createItems, hasLength(1), reason: '$scenario');
          expect(
            createItems.single.args,
            containsPair('_placeholderTaskId', placeholder),
            reason: '$scenario',
          );
          expect(createItems.single.args['title'], scenario.title);

          final migrateItems = localBuilder.items
              .where(
                (item) =>
                    item.toolName == TaskAgentToolNames.migrateChecklistItem,
              )
              .toList(growable: false);
          expect(
            migrateItems,
            hasLength(scenario.itemCount),
            reason: '$scenario',
          );

          final expectedTarget = scenario.createBeforeMigration
              ? placeholder
              : scenario.targetShape == _GeneratedMigrationTargetShape.missing
              ? null
              : scenario.rawTargetId;
          for (final item in migrateItems) {
            expect(item.groupId, expectedTarget, reason: '$scenario');
            if (expectedTarget == null) {
              expect(
                item.args.containsKey('targetTaskId'),
                isFalse,
                reason: '$scenario',
              );
            } else {
              expect(
                item.args['targetTaskId'],
                expectedTarget,
                reason: '$scenario',
              );
            }
          }
        },
        tags: 'glados',
      );
    });

    group('retract_suggestions routing', () {
      test(
        'dispatches to the retraction service without invoking the executor',
        () async {
          final fakeService = _FakeRetractionService(
            responses: (requests) => [
              RetractionResult(
                fingerprint: requests.first.fingerprint,
                outcome: RetractionOutcome.retracted,
                toolName: 'update_task_priority',
                humanSummary: 'Set priority to P1',
              ),
            ],
          );

          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          final toolCalls = [
            ToolCall(
              id: 'call-retract-1',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.retractSuggestions,
                arguments: jsonEncode({
                  'proposals': [
                    {
                      'fingerprint': 'fp-abc',
                      'reason': 'Already P1',
                    },
                  ],
                }),
              ),
            ),
          ];

          await retractionStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          // The retraction service, not the executor, handled the call.
          expect(fakeService.capturedCalls, hasLength(1));
          expect(fakeService.capturedCalls.single.agentId, agentId);
          expect(fakeService.capturedCalls.single.taskId, taskId);
          expect(
            fakeService.capturedCalls.single.requests.single.fingerprint,
            'fp-abc',
          );
          verifyNever(
            () => mockExecutor.execute(
              toolName: any(named: 'toolName'),
              args: any(named: 'args'),
              targetEntityId: any(named: 'targetEntityId'),
              resolveCategoryId: any(named: 'resolveCategoryId'),
              executeHandler: any(named: 'executeHandler'),
              readVectorClock: any(named: 'readVectorClock'),
            ),
          );

          // The LLM sees a per-entry outcome report.
          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-retract-1',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, contains('[fp=fp-abc] retracted'));
          expect(response, contains('Set priority to P1'));
        },
      );

      test(
        'stages retractions for end-of-wake application instead of '
        'persisting mid-conversation',
        () async {
          final changeSet = makeTestChangeSet(id: 'cs-stage-1');
          final fakeService = _FakeRetractionService(
            responses: (requests) => [
              RetractionResult(
                fingerprint: requests.first.fingerprint,
                outcome: RetractionOutcome.retracted,
              ),
            ],
            staged: [
              StagedRetraction(
                changeSet: changeSet,
                itemIndex: 0,
                item: changeSet.items.first,
                reason: 'stale',
              ),
            ],
          );

          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          await retractionStrategy.processToolCalls(
            toolCalls: [
              ToolCall(
                id: 'call-retract-stage',
                type: 'function',
                function: FunctionCall(
                  name: TaskAgentToolNames.retractSuggestions,
                  arguments: jsonEncode({
                    'proposals': [
                      {'fingerprint': 'fp-stage', 'reason': 'stale'},
                    ],
                  }),
                ),
              ),
            ],
            manager: mockManager,
          );

          // The retraction is staged for the workflow to apply at end-of-wake.
          final staged = retractionStrategy.extractStagedRetractions();
          expect(staged, hasLength(1));
          expect(staged.single.changeSet.id, 'cs-stage-1');
          expect(staged.single.reason, 'stale');
          // It must NOT be persisted during the conversation — otherwise the
          // suggestion list flashes empty until the end-of-wake proposals land.
          expect(fakeService.appliedStaged, isEmpty);
        },
      );

      test(
        'passes already-staged keys to plan so repeat calls stay idempotent',
        () async {
          final changeSet = makeTestChangeSet(id: 'cs-stage-2');
          final fakeService = _FakeRetractionService(
            responses: (requests) => [
              RetractionResult(
                fingerprint: requests.first.fingerprint,
                outcome: RetractionOutcome.retracted,
              ),
            ],
            staged: [
              StagedRetraction(
                changeSet: changeSet,
                itemIndex: 0,
                item: changeSet.items.first,
                reason: 'stale',
              ),
            ],
          );

          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          ToolCall retractCall(String id) => ToolCall(
            id: id,
            type: 'function',
            function: FunctionCall(
              name: TaskAgentToolNames.retractSuggestions,
              arguments: jsonEncode({
                'proposals': [
                  {'fingerprint': 'fp-stage', 'reason': 'stale'},
                ],
              }),
            ),
          );

          await retractionStrategy.processToolCalls(
            toolCalls: [retractCall('call-1')],
            manager: mockManager,
          );
          await retractionStrategy.processToolCalls(
            toolCalls: [retractCall('call-2')],
            manager: mockManager,
          );

          // First call stages with no prior keys; the second call must pass the
          // key staged by the first so the service can stay idempotent without
          // any persistence between calls.
          expect(fakeService.capturedCalls, hasLength(2));
          expect(fakeService.capturedCalls.first.alreadyStagedKeys, isEmpty);
          expect(
            fakeService.capturedCalls[1].alreadyStagedKeys,
            contains('cs-stage-2:0'),
          );
        },
      );

      test(
        'malformed proposals payload surfaces a non-empty error without '
        'invoking the retraction service',
        () async {
          final fakeService = _FakeRetractionService(
            responses: (_) => const [],
          );
          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          final toolCalls = [
            ToolCall(
              id: 'call-retract-bad',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.retractSuggestions,
                // `proposals` is not an array — should error.
                arguments: jsonEncode({'proposals': 'not-an-array'}),
              ),
            ),
          ];

          await retractionStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(fakeService.capturedCalls, isEmpty);
          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-retract-bad',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, startsWith('Error:'));
        },
      );

      test(
        'drops malformed proposal entries but still retracts the valid ones',
        () async {
          final fakeService = _FakeRetractionService(
            responses: (requests) => [
              for (final r in requests)
                RetractionResult(
                  fingerprint: r.fingerprint,
                  outcome: RetractionOutcome.retracted,
                  humanSummary: 'ok: ${r.fingerprint}',
                ),
            ],
          );
          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          final toolCalls = [
            ToolCall(
              id: 'call-mixed',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.retractSuggestions,
                arguments: jsonEncode({
                  'proposals': [
                    'not-an-object',
                    {'fingerprint': '  ', 'reason': 'empty fp'},
                    {'fingerprint': 'fp-ok', 'reason': '  '},
                    {'fingerprint': 'fp-valid', 'reason': 'Looks stale'},
                  ],
                }),
              ),
            ),
          ];

          await retractionStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(fakeService.capturedCalls, hasLength(1));
          final requests = fakeService.capturedCalls.single.requests;
          expect(requests, hasLength(1));
          expect(requests.single.fingerprint, 'fp-valid');
          expect(requests.single.reason, 'Looks stale');

          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-mixed',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, contains('retracted'));
          expect(response, contains('Skipped malformed entries'));
          expect(response, contains('proposals[0] is not an object'));
          expect(response, contains('fingerprint missing or empty'));
          expect(response, contains('reason missing or empty'));
        },
      );

      test(
        'all entries malformed yields an error response and no service call',
        () async {
          final fakeService = _FakeRetractionService(
            responses: (_) => const [],
          );
          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          final toolCalls = [
            ToolCall(
              id: 'call-all-bad',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.retractSuggestions,
                arguments: jsonEncode({
                  'proposals': [
                    // Non-object elements and malformed objects both fall
                    // through to the same "no valid proposals" error path.
                    'just-a-string',
                    42,
                    ['nested', 'array'],
                    {'fingerprint': null, 'reason': 'x'},
                    {'fingerprint': 'fp', 'reason': ''},
                  ],
                }),
              ),
            ),
          ];

          await retractionStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          expect(fakeService.capturedCalls, isEmpty);
          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-all-bad',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, startsWith('Error: no valid proposals to retract.'));
        },
      );

      test(
        'outcome labels cover retracted, notOpen, and notFound per-entry',
        () async {
          final fakeService = _FakeRetractionService(
            responses: (requests) => const [
              RetractionResult(
                fingerprint: 'fp-retracted',
                outcome: RetractionOutcome.retracted,
                toolName: 'set_task_title',
                humanSummary: 'Rename',
              ),
              RetractionResult(
                fingerprint: 'fp-closed',
                outcome: RetractionOutcome.notOpen,
                toolName: 'update_task_priority',
                humanSummary: 'Already confirmed',
              ),
              RetractionResult(
                fingerprint: 'fp-missing',
                outcome: RetractionOutcome.notFound,
              ),
            ],
          );
          final retractionStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
            retractionService: fakeService,
          ).strategy;

          final toolCalls = [
            ToolCall(
              id: 'call-labels',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.retractSuggestions,
                arguments: jsonEncode({
                  'proposals': [
                    {'fingerprint': 'fp-retracted', 'reason': 'r'},
                    {'fingerprint': 'fp-closed', 'reason': 'r'},
                    {'fingerprint': 'fp-missing', 'reason': 'r'},
                  ],
                }),
              ),
            ),
          ];

          await retractionStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-labels',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, contains('[fp=fp-retracted] retracted'));
          expect(
            response,
            contains('[fp=fp-closed] not_open (already resolved)'),
          );
          expect(response, contains('[fp=fp-missing] not_found'));
          // Items without a humanSummary still report the tool name when
          // available; the not_found line has neither, so only the tool
          // name / humanSummary ones get the suffix.
          expect(response, contains('— "Rename"'));
          expect(response, contains('— "Already confirmed"'));
        },
      );

      test(
        'omitting the retraction service returns a wiring error to the LLM',
        () async {
          // retractionService intentionally omitted.
          final noServiceStrategy = _createStrategy(
            executor: mockExecutor,
            syncService: mockSyncService,
            withChangeSetBuilder: false,
          ).strategy;

          final toolCalls = [
            ToolCall(
              id: 'call-retract-nowire',
              type: 'function',
              function: FunctionCall(
                name: TaskAgentToolNames.retractSuggestions,
                arguments: jsonEncode({
                  'proposals': [
                    {'fingerprint': 'fp-abc', 'reason': 'x'},
                  ],
                }),
              ),
            ),
          ];

          await noServiceStrategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          final response =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-retract-nowire',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(response, contains('retract_suggestions is not wired up'));
        },
      );
    });

    group('toolsForTurn', () {
      Tool tool(String name) => Tool(
        type: 'function',
        function: FunctionDefinition(name: name),
      );

      final allTools = [
        tool(TaskAgentToolNames.setTaskStatus),
        tool(TaskAgentToolNames.updateReport),
      ];

      test('is null without staged exposure, leaving the turn list fixed', () {
        // Null is what `ConversationRepository` reads as "use the tools you
        // were given", so the shipped, unstaged behaviour depends on it — a
        // strategy that returned an empty list instead would silently strip
        // every tool from the wake.
        final created = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
        );

        for (final turnIndex in [0, 1, 5]) {
          expect(
            created.strategy.toolsForTurn(
              turnIndex: turnIndex,
              manager: mockManager,
            ),
            isNull,
            reason: 'turn $turnIndex must not narrow the fixed tool list',
          );
        }
      });

      test('delegates to the staged exposure, withholding update_report '
          'on the opening turn only', () {
        final created = _createStrategy(
          executor: mockExecutor,
          syncService: mockSyncService,
          stagedToolExposure: TaskAgentStagedToolExposure(allTools: allTools),
        );

        List<String>? namesForTurn(int turnIndex) => created.strategy
            .toolsForTurn(turnIndex: turnIndex, manager: mockManager)
            ?.map((tool) => tool.function.name)
            .toList();

        expect(namesForTurn(0), [TaskAgentToolNames.setTaskStatus]);
        expect(namesForTurn(1), [
          TaskAgentToolNames.setTaskStatus,
          TaskAgentToolNames.updateReport,
        ]);
      });
    });

    // -------------------------------------------------------------------------
    // Glados properties for the pure JSON-recovery parser (via the
    // parseToolArguments helper) — round-trip, fence-recovery, and
    // balanced-brace invariants for arbitrary generated JSON objects.
    // -------------------------------------------------------------------------
    group('parseToolArguments — properties', () {
      glados.Glados(
        glados.any.toolArgsObject,
        glados.ExploreConfig(numRuns: 120),
      ).test(
        'round-trips, fence-recovers, and brace-extracts any object',
        (
          obj,
        ) {
          final encoded = jsonEncode(obj);

          // Idempotent direct parse: a valid object returns the same map.
          expect(
            TaskAgentStrategy.parseToolArguments(encoded),
            obj,
            reason: 'direct: $encoded',
          );

          // Fence recovery: a markdown-fenced object always round-trips.
          expect(
            TaskAgentStrategy.parseToolArguments(
              '```json\n$encoded\n```',
            ),
            obj,
            reason: 'fenced: $encoded',
          );

          // Balanced-brace extraction: the first balanced object in a string
          // with trailing prose is always returned.
          expect(
            TaskAgentStrategy.parseToolArguments(
              '$encoded trailing explanation text',
            ),
            obj,
            reason: 'trailing: $encoded',
          );
        },
        tags: 'glados',
      );
    });
  });
}

/// Generates small JSON-object trees from primitive seeds — strings, ints,
/// bools, nulls, nested objects, and lists, shaped like tool arguments.
extension _AnyToolArgsObject on glados.Any {
  glados.Generator<Object?> get _toolArgsValue =>
      glados.CombinableAny(this).combine2(
        glados.IntAnys(this).intInRange(0, 6),
        glados.IntAnys(this).intInRange(0, 1000),
        (int kind, int seed) => switch (kind) {
          0 => 'value-$seed',
          1 => seed,
          2 => seed.isEven,
          3 => null,
          4 => <String, dynamic>{'nested-$seed': 'inner-$seed'},
          _ => <dynamic>['item-$seed', seed],
        },
      );

  glados.Generator<Map<String, dynamic>> get toolArgsObject =>
      list(_toolArgsValue).map(
        (values) => <String, dynamic>{
          for (final (i, v) in values.indexed) 'key$i': v,
        },
      );
}

/// Captures every call and returns a scripted response list.
class _FakeRetractionService implements SuggestionRetractionService {
  new({required this.responses, this.staged = const []});

  final List<RetractionResult> Function(List<RetractionRequest>) responses;

  /// Staged retractions returned from [plan], so tests can assert the strategy
  /// accumulates them for end-of-wake application instead of persisting now.
  final List<StagedRetraction> staged;

  final capturedCalls = <_CapturedRetract>[];

  /// Records every [applyStaged] call so tests can assert it is NOT invoked
  /// during the conversation (persistence is deferred to the workflow).
  final appliedStaged = <List<StagedRetraction>>[];

  @override
  Future<RetractionPlan> plan({
    required String agentId,
    required String taskId,
    required List<RetractionRequest> requests,
    Set<String> alreadyStagedKeys = const {},
  }) async {
    capturedCalls.add(
      _CapturedRetract(
        agentId: agentId,
        taskId: taskId,
        requests: requests,
        // Snapshot the set: the strategy mutates the same instance after this
        // call returns, so a live reference would reflect later state.
        alreadyStagedKeys: Set<String>.of(alreadyStagedKeys),
      ),
    );
    return RetractionPlan(results: responses(requests), staged: staged);
  }

  @override
  Future<void> applyStaged(
    List<StagedRetraction> staged, {
    Set<String> skipFingerprints = const {},
  }) async {
    appliedStaged.add(staged);
  }
}

class _CapturedRetract {
  const new({
    required this.agentId,
    required this.taskId,
    required this.requests,
    this.alreadyStagedKeys = const {},
  });
  final String agentId;
  final String taskId;
  final List<RetractionRequest> requests;
  final Set<String> alreadyStagedKeys;
}
