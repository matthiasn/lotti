import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/model/pull_request_link_source.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/task_agent_strategy.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/time_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart';
import '../../github/pull_request_fixtures.dart';
import '../../projects/test_utils.dart' show makeTestProject;
import '../fake_task_document_source.dart';
import 'task_agent_workflow_test_helpers.dart';

/// Covers the agenda-gated tool surface of a wake: which tools
/// `TaskAgentWorkflow` advertises for the facts it resolves about the task, and
/// how that list widens after the opening turn.
///
/// The gating itself is unit-tested in
/// `test/features/agents/tools/task_agent_tool_gate_test.dart`; these tests
/// prove the workflow resolves the *facts* from the real task, timer and
/// ledger, which is the part that can silently withhold a tool a wake needs.
void main() {
  const agentId = taskAgentTestAgentId;
  const taskId = taskAgentTestTaskId;
  const runKey = taskAgentTestRunKey;
  const threadId = taskAgentTestThreadId;
  final testAgentIdentity = taskAgentTestAgentIdentity;
  final testAgentState = taskAgentTestAgentState;
  final geminiProvider = taskAgentTestGeminiProvider;
  final geminiModel = taskAgentTestGeminiModel;

  setUpAll(setUpTaskAgentWorkflowTestGetIt);
  tearDownAll(tearDownTaskAgentWorkflowTestGetIt);

  /// A task with no checklist items — the bare case every gate applies to.
  Task bareTask({List<String>? checklistIds}) => Task(
    meta: Metadata(
      id: taskId,
      createdAt: DateTime(2024, 3, 15),
      dateFrom: DateTime(2024, 3, 15),
      dateTo: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      categoryId: 'cat-001',
    ),
    data: TaskData(
      status: TaskStatus.open(
        id: 'status_id',
        createdAt: DateTime(2024, 3, 15),
        utcOffset: 60,
      ),
      title: 'Wire up the gated tool surface',
      statusHistory: [],
      dateFrom: DateTime(2024, 3, 15),
      dateTo: DateTime(2024, 3, 15),
      checklistIds: checklistIds,
    ),
  );

  /// Runs one wake and returns, per `sendMessage` in call order, the tool names
  /// the workflow handed over (`handedOver`) and the ones the turn really saw
  /// after the strategy narrowed them (`forTurn`).
  ///
  /// Both are needed: the wake facts decide `handedOver`, the staged exposure
  /// decides `forTurn`, and only comparing the two shows which of the two
  /// mechanisms dropped a tool.
  Future<List<({List<String> handedOver, List<String> forTurn})>>
  exposedToolNamesPerTurn(
    TaskAgentWorkflowTestBench bench, {
    Task? task,
  }) async {
    stubFullExecutePath(
      mockAgentRepository: bench.mockAgentRepository,
      mockAiInputRepository: bench.mockAiInputRepository,
      mockAiConfigRepository: bench.mockAiConfigRepository,
      mockConversationManager: bench.mockConversationManager,
      testAgentState: testAgentState,
      geminiModel: geminiModel,
      geminiProvider: geminiProvider,
      agentId: agentId,
      taskId: taskId,
    );
    when(
      () => bench.mockJournalDb.journalEntityById(taskId),
    ).thenAnswer((_) async => task ?? bareTask());

    // Two turns: the forced-`update_report` retry is the second call, which is
    // exactly the turn the staged exposure widens on.
    bench.mockConversationRepository.maxDelegateCalls = 2;

    final perTurn = <({List<String> handedOver, List<String> forTurn})>[];
    bench.mockConversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0.7,
          strategy,
        }) async {
          final turnIndex = perTurn.length;
          final handedOver = tools ?? const <Tool>[];
          // Mirrors `ConversationRepository.sendMessage`: the strategy gets to
          // narrow the list the workflow handed over, per turn.
          final forTurn =
              (strategy as TaskAgentStrategy?)?.toolsForTurn(
                turnIndex: turnIndex,
                manager: bench.mockConversationManager,
              ) ??
              handedOver;
          perTurn.add((
            handedOver: handedOver.map((tool) => tool.function.name).toList(),
            forTurn: forTurn.map((tool) => tool.function.name).toList(),
          ));
          return null;
        };

    final result = await bench.workflow.execute(
      agentIdentity: testAgentIdentity,
      runKey: runKey,
      triggerTokens: {'entity-a'},
      threadId: threadId,
    );

    expect(result.success, isTrue);
    expect(perTurn, isNotEmpty, reason: 'the wake never reached the LLM');
    return perTurn;
  }

  /// Every gated tool name, so an assertion states the whole set rather than
  /// the one name a test happens to care about.
  const gatedToolNames = <String>[
    TaskAgentToolNames.updateChecklistItems,
    TaskAgentToolNames.updateTimeEntry,
    TaskAgentToolNames.assignTaskLabels,
    TaskAgentToolNames.retractSuggestions,
    TaskAgentToolNames.resolveAttentionRequest,
    TaskAgentToolNames.getCategoryProjects,
    TaskAgentToolNames.setTaskProject,
  ];

  /// The pull request tools: withheld on every wake, flag or not, when the
  /// task gives them nothing to work on.
  const pullRequestToolNames = <String>[
    TaskAgentToolNames.getUnlinkedPullRequests,
    TaskAgentToolNames.linkPullRequest,
    TaskAgentToolNames.refreshPullRequests,
  ];

  group('TaskAgentWorkflow tool exposure', () {
    test('advertises every gated tool when narrowToolSurface is off', () async {
      // The shipped wake: nothing about the task is true — no checklist, no
      // timer, no labels, no proposals, no claims — and it still gets the
      // whole registry, including `update_report` on the opening turn. Only
      // the pull request tools are gone: the task has no repository.
      final bench = createTaskAgentWorkflowTestBench();

      final perTurn = await exposedToolNamesPerTurn(bench);

      expect(perTurn.first.handedOver, containsAll(gatedToolNames));
      for (final name in pullRequestToolNames) {
        expect(perTurn.first.handedOver, isNot(contains(name)));
      }
      expect(
        perTurn.first.handedOver,
        contains(TaskAgentToolNames.updateReport),
      );
      // Nothing is staged, so the strategy hands the list straight through
      // rather than narrowing the opening turn.
      expect(perTurn.first.forTurn, perTurn.first.handedOver);
    });

    test(
      'withholds every unusable tool, and update_report until turn two',
      () async {
        final bench = createTaskAgentWorkflowTestBench(narrowToolSurface: true);

        final perTurn = await exposedToolNamesPerTurn(bench);

        for (final name in gatedToolNames) {
          expect(
            perTurn.first.handedOver,
            isNot(contains(name)),
            reason: '$name has no precondition met on this task',
          );
        }
        // `bareTask()` carries a null `checklistIds`, which is how a task that
        // never had a checklist is stored. The gate has to read that as
        // "nothing to update" rather than "unknown, so offer it" — otherwise
        // `update_checklist_items` is never withheld from a real task.
        expect(
          perTurn.first.handedOver,
          isNot(contains(TaskAgentToolNames.updateChecklistItems)),
        );
        // `update_report` is the staged one: the workflow still hands it over,
        // and the strategy withholds it from the opening turn so the wake does
        // the work before it reports on it.
        expect(
          perTurn.first.handedOver,
          contains(TaskAgentToolNames.updateReport),
        );
        expect(
          perTurn.first.forTurn,
          isNot(contains(TaskAgentToolNames.updateReport)),
        );
        // Unconditional tools stay on the opening turn — the narrowing must not
        // strip the tools that make a wake useful.
        expect(
          perTurn.first.forTurn,
          containsAll(<String>[
            TaskAgentToolNames.setTaskStatus,
            TaskAgentToolNames.setTaskTitle,
            TaskAgentToolNames.updateTaskDueDate,
            TaskAgentToolNames.recordObservations,
          ]),
        );
      },
    );

    test(
      'a failed capture read retries the links before gating time edits',
      () async {
        final bench = createTaskAgentWorkflowTestBench(narrowToolSurface: true);
        final entry = makeLinkedTimeEntry(
          id: 'completed-entry',
          dateFrom: DateTime(2024, 6, 13, 10),
          dateTo: DateTime(2024, 6, 13, 11),
          text: 'past work',
        );
        var reads = 0;
        when(() => bench.mockJournalDb.getLinkedEntities(taskId))
            .thenAnswer((_) async {
              if (++reads == 1) throw StateError('capture unavailable');
              return [entry];
            });
        final turns = await exposedToolNamesPerTurn(bench);
        expect(reads, greaterThan(1));
        expect(
          turns.first.handedOver,
          contains(TaskAgentToolNames.updateTimeEntry),
        );
        expect(
          turns.first.handedOver,
          isNot(contains(TaskAgentToolNames.updateChecklistItems)),
        );
      },
    );

    test(
      'offers each gated tool once the task supplies its precondition',
      () async {
        final projectRepository = MockProjectRepository();
        when(
          () => projectRepository.getProjectsForCategory('cat-001'),
        ).thenAnswer(
          (_) async => [
            makeTestProject(id: 'project-1', categoryId: 'cat-001'),
          ],
        );
        // In no project yet, so the wake also lists the category's projects.
        when(
          () => projectRepository.getLinkedProjectForTask(any()),
        ).thenAnswer((_) async => null);
        final bench = createTaskAgentWorkflowTestBench(
          narrowToolSurface: true,
          projectRepository: projectRepository,
          pullRequestLinks: _Links(canList: true),
        );
        when(
          () => bench.mockAgentRepository.getLatestProjectReportForProjectId(
            any(),
          ),
        ).thenAnswer((_) async => null);

        final running = makeLinkedTimeEntry(
          id: 'running-entry',
          dateFrom: DateTime(2024, 6, 14, 10),
          dateTo: DateTime(2024, 6, 14, 10, 5),
          text: 'active',
        );
        final completed = makeLinkedTimeEntry(
          id: 'completed-entry',
          dateFrom: DateTime(2024, 6, 13, 10),
          dateTo: DateTime(2024, 6, 13, 11),
          text: 'past work',
        );
        final task = bareTask(checklistIds: ['checklist-1']);

        final timeService = getIt<TimeService>();
        await timeService.start(running, task);
        addTearDown(timeService.stop);

        when(() => bench.mockJournalDb.getLinkedEntities(taskId)).thenAnswer(
          (_) async => <JournalEntity>[
            running,
            completed,
            prEntry(clock: {'a': 1}, snapshot: prSnapshot()),
          ],
        );
        when(bench.mockJournalDb.getAllLabelDefinitions).thenAnswer(
          (_) async => [
            LabelDefinition(
              id: 'label-1',
              createdAt: DateTime(2024),
              updatedAt: DateTime(2024),
              name: 'Bug',
              color: '#FF0000',
              vectorClock: null,
            ),
          ],
        );
        when(
          () => bench.mockAgentRepository.getProposalLedger(
            any(),
            taskId: any(named: 'taskId'),
            changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
            resolvedLimit: any(named: 'resolvedLimit'),
          ),
        ).thenAnswer(
          (_) async => ProposalLedger(
            open: [
              LedgerEntry(
                changeSetId: 'cs-1',
                itemIndex: 0,
                toolName: TaskAgentToolNames.setTaskStatus,
                args: const {'status': 'inProgress'},
                humanSummary: 'Move to in progress',
                fingerprint: 'fp-1',
                status: ChangeItemStatus.pending,
                createdAt: DateTime(2024, 6, 14),
              ),
            ],
            resolved: const [],
          ),
        );
        when(
          () => bench.mockAgentRepository.getAttentionClaimsForTarget(
            targetKind: any(named: 'targetKind'),
            targetId: any(named: 'targetId'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => [
            AgentDomainEntity.attentionRequest(
              id: 'attn-1',
              agentId: agentId,
              kind: AttentionRequestKind.task,
              title: 'Finish the gated tool surface',
              categoryId: 'cat-001',
              requestedMinutes: 90,
              impact: 5,
              urgency: 4,
              energyFit: AttentionEnergyFit.high,
              evidenceRefs: const [
                AttentionEvidenceRef(
                  kind: AttentionEvidenceKind.task,
                  id: taskId,
                  label: 'Gated tool surface',
                ),
              ],
              targetId: taskId,
              targetKind: 'task',
              createdAt: DateTime(2024, 6, 14),
              vectorClock: null,
            ) as AttentionRequestEntity,
          ],
        );

        final perTurn = await exposedToolNamesPerTurn(bench, task: task);

        expect(perTurn.first.handedOver, containsAll(gatedToolNames));
      },
    );

    test(
      'withholds the project tools when the category has no projects',
      () async {
        final projectRepository = MockProjectRepository();
        when(
          () => projectRepository.getProjectsForCategory('cat-001'),
        ).thenAnswer((_) async => []);
        final bench = createTaskAgentWorkflowTestBench(
          narrowToolSurface: true,
          projectRepository: projectRepository,
        );

        final perTurn = await exposedToolNamesPerTurn(bench);

        expect(
          perTurn.first.handedOver,
          isNot(contains(TaskAgentToolNames.getCategoryProjects)),
        );
        expect(
          perTurn.first.handedOver,
          isNot(contains(TaskAgentToolNames.setTaskProject)),
        );
        verify(
          () => projectRepository.getProjectsForCategory('cat-001'),
        ).called(1);
      },
    );

    group('document tools', () {
      const documentToolNames = <String>[
        TaskAgentToolNames.readDocument,
        TaskAgentToolNames.writeDocumentVersion,
      ];

      for (final narrowToolSurface in [false, true]) {
        test(
          'are withheld without the documents feature '
          '(narrowToolSurface: $narrowToolSurface)',
          () async {
            final bench = createTaskAgentWorkflowTestBench(
              narrowToolSurface: narrowToolSurface,
            );

            final perTurn = await exposedToolNamesPerTurn(bench);

            for (final name in documentToolNames) {
              expect(perTurn.first.handedOver, isNot(contains(name)));
            }
          },
        );

        test(
          'offer only the proposal on a task with no document, every one '
          'once it holds one (narrowToolSurface: $narrowToolSurface)',
          () async {
            final documents = FakeTaskDocumentSource();
            final empty = await exposedToolNamesPerTurn(
              createTaskAgentWorkflowTestBench(
                narrowToolSurface: narrowToolSurface,
                taskDocuments: documents,
              ),
            );
            expect(
              empty.first.handedOver,
              contains(TaskAgentToolNames.proposeDocument),
            );
            expect(
              empty.first.handedOver,
              isNot(
                anyOf(
                  contains(TaskAgentToolNames.readDocument),
                  contains(TaskAgentToolNames.writeDocumentVersion),
                ),
              ),
            );

            documents.documents = const [
              TaskDocumentSummary(id: 'doc-1', title: 'Launch brief'),
            ];
            final holding = await exposedToolNamesPerTurn(
              createTaskAgentWorkflowTestBench(
                narrowToolSurface: narrowToolSurface,
                taskDocuments: documents,
              ),
            );
            expect(holding.first.handedOver, containsAll(documentToolNames));
          },
        );
      }

      test('a failed listing leaves the task as holding no document: the '
          'wake goes on, offering only the proposal', () async {
        final documents = FakeTaskDocumentSource()
          ..documents = const [
            TaskDocumentSummary(id: 'doc-1', title: 'Launch brief'),
          ]
          ..listError = Exception('documents unavailable');

        final perTurn = await exposedToolNamesPerTurn(
          createTaskAgentWorkflowTestBench(taskDocuments: documents),
        );

        expect(
          perTurn.first.handedOver,
          contains(TaskAgentToolNames.proposeDocument),
        );
        expect(
          perTurn.first.handedOver,
          isNot(
            anyOf(
              contains(TaskAgentToolNames.readDocument),
              contains(TaskAgentToolNames.writeDocumentVersion),
            ),
          ),
        );
      });

      test('a version the agent writes after reading the document reaches '
          'the documents feature during the wake, over the version it read, '
          'with nothing left for the user to confirm', () async {
        const brief = TaskDocumentSummary(
          id: 'doc-1',
          title: 'Launch brief',
          versionId: 'version-1',
          versionNumber: 1,
        );
        final documents = FakeTaskDocumentSource()
          ..documents = const [brief]
          ..texts = const {
            'doc-1': TaskDocumentText(summary: brief, markdown: 'Earlier.'),
          };
        final bench = createTaskAgentWorkflowTestBench(
          taskDocuments: documents,
        );
        stubFullExecutePath(
          mockAgentRepository: bench.mockAgentRepository,
          mockAiInputRepository: bench.mockAiInputRepository,
          mockAiConfigRepository: bench.mockAiConfigRepository,
          mockConversationManager: bench.mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );
        when(
          () => bench.mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => bareTask());
        ToolCall toolCall(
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
        bench.mockConversationRepository.maxDelegateCalls = 1;
        bench.mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              await (strategy! as TaskAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall('read-call', TaskAgentToolNames.readDocument, {
                    'documentId': 'doc-1',
                  }),
                  toolCall(
                    'doc-call',
                    TaskAgentToolNames.writeDocumentVersion,
                    {
                      'documentId': 'doc-1',
                      'markdown': 'Again.',
                      'changeSummary': 'Another pass.',
                    },
                  ),
                ],
                manager: bench.mockConversationManager,
              );
              return null;
            };

        await bench.workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final write = documents.applied.single;
        expect(write.taskId, taskId);
        expect(write.documentId, 'doc-1');
        expect(write.baseVersionId, 'version-1');
        expect(write.markdown, 'Again.');
        expect(write.changeSummary, 'Another pass.');
        // A wake's write is no change item's effect.
        expect(write.changeEffectKey, isNull);
        final response =
            verify(
                  () => bench.mockConversationManager.addToolResponse(
                    toolCallId: 'doc-call',
                    response: captureAny(named: 'response'),
                  ),
                ).captured.single
                as String;
        expect(response, 'Document `doc-1` now shows this version.');
        // Nothing was queued for the user.
        final proposed = verify(
          () => bench.mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<ChangeSetEntity>();
        expect(proposed, isEmpty);
      });
    });

    test('offers the pull request tools with the flag off once the task has '
        'a repository and a linked pull request', () async {
      final bench = createTaskAgentWorkflowTestBench(
        pullRequestLinks: _Links(canList: true),
      );
      when(() => bench.mockJournalDb.getLinkedEntities(taskId)).thenAnswer(
        (_) async => <JournalEntity>[
          prEntry(clock: {'a': 1}, snapshot: prSnapshot()),
        ],
      );

      final perTurn = await exposedToolNamesPerTurn(bench);

      expect(perTurn.first.handedOver, containsAll(pullRequestToolNames));
    });

    for (final narrowToolSurface in [false, true]) {
      test(
        'withholds the list and link tools without a repository and token, '
        'or unwired (narrowToolSurface: $narrowToolSurface)',
        () async {
          for (final links in [_Links(canList: false), null]) {
            final bench = createTaskAgentWorkflowTestBench(
              narrowToolSurface: narrowToolSurface,
              pullRequestLinks: links,
            );

            final perTurn = await exposedToolNamesPerTurn(bench);

            expect(
              perTurn.first.handedOver,
              isNot(contains(TaskAgentToolNames.getUnlinkedPullRequests)),
            );
            expect(
              perTurn.first.handedOver,
              isNot(contains(TaskAgentToolNames.linkPullRequest)),
            );
          }
        },
      );
    }

    test('withholds refresh_pull_requests when the links cannot be read, and '
        'the wake goes on', () async {
      final bench = createTaskAgentWorkflowTestBench(
        pullRequestLinks: _Links(canList: true),
      );
      when(
        () => bench.mockJournalDb.getLinkedEntities(taskId),
      ).thenThrow(Exception('links unreadable'));

      final perTurn = await exposedToolNamesPerTurn(bench);

      expect(
        perTurn.first.handedOver,
        isNot(contains(TaskAgentToolNames.refreshPullRequests)),
      );
      expect(
        perTurn.first.handedOver,
        contains(TaskAgentToolNames.getUnlinkedPullRequests),
      );
    });

    test('withholds the list and link tools when the check throws, and the '
        'wake goes on', () async {
      final bench = createTaskAgentWorkflowTestBench(
        narrowToolSurface: true,
        pullRequestLinks: _Links(canList: true, fails: true),
      );

      final perTurn = await exposedToolNamesPerTurn(bench);

      expect(
        perTurn.first.handedOver,
        isNot(contains(TaskAgentToolNames.getUnlinkedPullRequests)),
      );
    });

    test(
      'offers refresh_pull_requests when the only linked pull request is '
      'stored as merged — the wake may have shown it as not refreshed',
      () async {
        // The wake's refresh can time out, show the pull request without a
        // state, then finish in the background and store it merged before
        // the facts are read. Hiding the tool then would leave the agent
        // no way to a current read.
        final bench = createTaskAgentWorkflowTestBench(narrowToolSurface: true);
        when(() => bench.mockJournalDb.getLinkedEntities(taskId)).thenAnswer(
          (_) async => <JournalEntity>[
            prEntry(
              clock: {'a': 1},
              snapshot: prSnapshot(status: PullRequestStatus.merged),
            ),
          ],
        );

        final perTurn = await exposedToolNamesPerTurn(bench);

        expect(
          perTurn.first.handedOver,
          contains(TaskAgentToolNames.refreshPullRequests),
        );
      },
    );

    test(
      'withholds refresh_pull_requests without a linked pull request',
      () async {
        final bench = createTaskAgentWorkflowTestBench(narrowToolSurface: true);
        when(
          () => bench.mockJournalDb.getLinkedEntities(taskId),
        ).thenAnswer((_) async => <JournalEntity>[]);

        final perTurn = await exposedToolNamesPerTurn(bench);

        expect(
          perTurn.first.handedOver,
          isNot(contains(TaskAgentToolNames.refreshPullRequests)),
        );
      },
    );

    test(
      "withholds update_time_entry when only another task's timer runs",
      () async {
        // A timer running on a different task reaches the prompt only as an
        // opaque range and is not linked from this task, so there is no id for
        // the agent to update — offering the tool would only invite it to
        // invent one.
        final bench = createTaskAgentWorkflowTestBench(narrowToolSurface: true);

        final running = makeLinkedTimeEntry(
          id: 'running-entry',
          dateFrom: DateTime(2024, 6, 14, 10),
          dateTo: DateTime(2024, 6, 14, 10, 5),
          text: 'active elsewhere',
        );

        final timeService = getIt<TimeService>();
        await timeService.start(running, makeWorkflowTestTask('other-task'));
        addTearDown(timeService.stop);

        when(
          () => bench.mockJournalDb.getLinkedEntities(taskId),
        ).thenAnswer((_) async => <JournalEntity>[]);

        final perTurn = await exposedToolNamesPerTurn(bench);

        expect(
          perTurn.first.handedOver,
          isNot(contains(TaskAgentToolNames.updateTimeEntry)),
        );
      },
    );

    test(
      'offers update_time_entry when the only linked entry is running',
      () async {
        // The running timer's text is editable like any other entry's, so a
        // task whose only time record is the live one still earns the tool —
        // and the retired running-timer tool is never offered.
        final bench = createTaskAgentWorkflowTestBench(narrowToolSurface: true);

        final running = makeLinkedTimeEntry(
          id: 'running-entry',
          dateFrom: DateTime(2024, 6, 14, 10),
          dateTo: DateTime(2024, 6, 14, 10, 5),
          text: 'active',
        );
        final task = bareTask();

        final timeService = getIt<TimeService>();
        await timeService.start(running, task);
        addTearDown(timeService.stop);

        when(
          () => bench.mockJournalDb.getLinkedEntities(taskId),
        ).thenAnswer((_) async => <JournalEntity>[running]);

        final perTurn = await exposedToolNamesPerTurn(bench, task: task);

        expect(
          perTurn.first.handedOver,
          contains(TaskAgentToolNames.updateTimeEntry),
        );
        expect(
          perTurn.first.handedOver,
          isNot(contains(TaskAgentToolNames.updateRunningTimer)),
        );
      },
    );
  });
}

/// A link source that only answers whether it can list.
class _Links implements PullRequestLinkSource {
  new({required this.canList, this.fails = false});

  final bool canList;
  final bool fails;

  @override
  Future<bool> canListFor(String taskId) async =>
      fails ? throw StateError('keystore locked') : canList;

  @override
  Future<UnlinkedPullRequestsResult> unlinkedFor(String taskId) =>
      throw UnimplementedError();

  @override
  Future<PullRequestLinkConfirmation> link({
    required String taskId,
    required String owner,
    required String repo,
    required int number,
  }) => throw UnimplementedError();
}
