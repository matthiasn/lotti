import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/query_chat_action_service.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_task_action_context.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../test_data/change_set_factories.dart';
import 'query_test_utils.dart';

void main() {
  late QueryPersistenceBench bench;
  late QueryChatActionService service;
  late String chat;
  late String question;
  late List<String> calls;
  late List<ChecklistApprovalMode?> modes;
  var enabled = true;
  var failTime = false;
  var hideAfterFirst = false;
  var deleteAfterFirst = false;
  var documentsWired = false;
  Map<String, dynamic>? lastArgs;
  Completer<void>? hold;
  const items = [
    ChangeItem(
      toolName: 'add_checklist_item',
      args: {'title': 'Inspect feeder'},
      humanSummary: 'Inspect feeder',
    ),
    ChangeItem(
      toolName: 'create_time_entry',
      args: {
        'startTime': '2026-09-13T10:00:00',
        'endTime': '2026-09-13T10:30:00',
        'summary': 'Habitat maintenance',
      },
      humanSummary: 'Habitat maintenance',
    ),
  ];
  setUpAll(registerAllFallbackValues);
  setUp(() async {
    bench = QueryPersistenceBench();
    bench.entries['task'] = testTask.copyWith(
      meta: testTask.meta.copyWith(
        id: 'task',
        categoryId: null,
        private: false,
      ),
    );
    calls = [];
    modes = [];
    enabled = true;
    failTime = false;
    hideAfterFirst = false;
    deleteAfterFirst = false;
    documentsWired = false;
    lastArgs = null;
    hold = null;
    const scope = QueryScope(kind: QueryScopeKind.task, id: 'task');
    chat = await bench.store.create('agent', scope, 'Feeder');
    final asked = await bench.store.ask(
      'agent',
      chat,
      'Add the check and log half an hour.',
    );
    question = asked.id;
    await bench.store.publish(
      'agent',
      chat,
      QueryBuiltAnswer(
        answer: QueryChatAnswer(
          questionId: question,
          text: 'Review these changes.',
          coverage: const QueryCoverage(),
          proposedActions: items,
          dependencies: (asked.data as QueryChatQuestion).dependencies,
        ),
      ),
    );
    service = QueryChatActionService(
      store: bench.store,
      enabled: () => enabled,
      labels: MockLabelsRepository(),
      readContext: (taskId, ids) async => QueryTaskActionContext(
        taskId: taskId,
        input: const {},
        dependencies: const [],
        documents: documentsWired ? const {} : null,
      ),
      dispatch: (name, args, taskId, approval) async {
        expect(taskId, 'task');
        expect(approval?.originatingMessageId, question);
        expect(approval?.conversationId, chat);
        expect(approval?.approvedBy, 'user');
        modes.add(approval?.approvalMode);
        calls.add(name);
        lastArgs = args;
        if (hold != null) await hold!.future;
        if (deleteAfterFirst) {
          await bench.store.delete('agent', chat, forget: true);
        }
        if (hideAfterFirst) {
          final task = bench.entries['task']!;
          bench.entries['task'] = task.copyWith(
            meta: task.meta.copyWith(private: true),
          );
        }
        if (name == 'create_time_entry' && failTime) {
          return const ToolExecutionResult(
            success: false,
            output: 'Storage unavailable',
          );
        }
        return const ToolExecutionResult(success: true, output: 'Applied');
      },
    );
  });
  tearDown(() async => bench.close());

  Future<List<ToolExecutionResult>> resolve({bool approved = true}) =>
      service.resolve(
        agentId: 'agent',
        chatId: chat,
        questionId: question,
        approved: approved,
      );

  test(
    'nothing executable exists until Accept, then each change runs once',
    () async {
      expect(calls, isEmpty);
      expect(
        await bench.repository.getEntity('query-chat:$question:actions'),
        isNull,
      );
      final result = await resolve();
      expect(result.every((r) => r.success), isTrue);
      expect(calls, ['add_checklist_item', 'create_time_entry']);
      expect(modes, everyElement(ChecklistApprovalMode.confirmAll));
      await resolve();
      expect(calls.length, 2);
    },
  );

  group('status changes', () {
    const done = ChangeItem(
      toolName: 'set_task_status',
      args: {'status': 'DONE'},
      humanSummary: 'Set status to DONE',
    );

    /// Replaces the reviewed answer with one proposing [actions].
    Future<void> propose(List<ChangeItem> actions) async {
      final asked = await bench.store.ask('agent', chat, 'Close it.');
      question = asked.id;
      await bench.store.publish(
        'agent',
        chat,
        QueryBuiltAnswer(
          answer: QueryChatAnswer(
            questionId: question,
            text: 'Review these changes.',
            coverage: const QueryCoverage(),
            proposedActions: actions,
            dependencies: (asked.data as QueryChatQuestion).dependencies,
          ),
        ),
      );
    }

    test('Accept all leaves a status change for its own confirm', () async {
      await propose([items.first, done]);

      await resolve();
      expect(calls, ['add_checklist_item']);

      final applied = await service.resolveItem(
        agentId: 'agent',
        chatId: chat,
        questionId: question,
        itemIndex: 1,
        approved: true,
      );
      expect(applied?.success, isTrue);
      expect(calls, ['add_checklist_item', 'set_task_status']);
      expect(modes, [
        ChecklistApprovalMode.confirmAll,
        ChecklistApprovalMode.individual,
      ]);
    });

    test('a lone status change is its own Accept', () async {
      await propose([done]);

      final results = await resolve();
      expect(results.map((r) => r.success), [true]);
      expect(calls, ['set_task_status']);
      expect(modes, [ChecklistApprovalMode.individual]);
    });
  });

  group('proposed documents', () {
    const proposal = ChangeItem(
      toolName: 'propose_document',
      args: {'newTitle': 'Roll-call notes', 'request': 'Sum up the count.'},
      humanSummary: 'Write document "Roll-call notes"',
    );

    Future<void> propose(List<ChangeItem> actions) async {
      documentsWired = true;
      final asked = await bench.store.ask('agent', chat, 'Write it up.');
      question = asked.id;
      await bench.store.publish(
        'agent',
        chat,
        QueryBuiltAnswer(
          answer: QueryChatAnswer(
            questionId: question,
            text: 'Review it.',
            coverage: const QueryCoverage(),
            proposedActions: actions,
            dependencies: (asked.data as QueryChatQuestion).dependencies,
          ),
        ),
      );
    }

    test('a document written in the chat about a proposal takes that one off '
        "the task's card, and leaves the others", () async {
      const onCard = ChangeItem(
        toolName: 'propose_document',
        args: {'newTitle': 'Roll-call', 'request': 'First idea.'},
        humanSummary: 'Write document "Roll-call"',
      );
      await bench.repository.upsertEntity(
        makeTestChangeSet(
          id: 'card',
          agentId: 'agent',
          taskId: 'task',
          items: [items.first, onCard],
        ),
      );
      chat = await bench.store.create(
        'agent',
        const QueryScope(kind: QueryScopeKind.task, id: 'task'),
        'Roll-call',
        discusses: onCard,
      );
      await propose([items.first, proposal]);
      Future<List<ChangeItemStatus>> card() async => [
        for (final item in (await bench.repository.getEntity(
          'card',
        ) as ChangeSetEntity?)!.items)
          item.status,
      ];

      // Another change of the chat says nothing about the document.
      for (final index in [0, 1]) {
        expect(await card(), everyElement(ChangeItemStatus.pending));
        final applied = await service.resolveItem(
          agentId: 'agent',
          chatId: chat,
          questionId: question,
          itemIndex: index,
          approved: true,
        );
        expect(applied?.success, isTrue);
      }
      expect(await card(), [
        ChangeItemStatus.pending,
        ChangeItemStatus.retracted,
      ]);
    });

    test('a lone proposal is never written by Accept: only its card starts '
        'the writing call', () async {
      await propose([proposal]);

      await resolve();
      expect(calls, isEmpty);
    });

    test("its card's Generate writes it with what the user chose", () async {
      await propose([items.first, proposal]);

      final applied = await service.resolveItem(
        agentId: 'agent',
        chatId: chat,
        questionId: question,
        itemIndex: 1,
        approved: true,
        choices: {
          'skillId': 'document-skill-general',
          'modelId': 'm-writer',
          'sources': ['linkedTasks'],
        },
      );

      expect(applied?.success, isTrue);
      expect(calls, ['propose_document']);
      expect(lastArgs, containsPair('modelId', 'm-writer'));
      expect(lastArgs, containsPair('sources', ['linkedTasks']));
      expect(lastArgs, containsPair('newTitle', 'Roll-call notes'));
    });
  });

  group('per-item decisions', () {
    Future<ToolExecutionResult?> resolveItem(
      int index, {
      bool approved = true,
    }) => service.resolveItem(
      agentId: 'agent',
      chatId: chat,
      questionId: question,
      itemIndex: index,
      approved: approved,
    );

    Future<List<ChangeItemStatus>> statuses() async {
      final set = await bench.repository.getEntity(
        'query-chat:$question:actions',
      );
      return (set! as ChangeSetEntity).items.map((i) => i.status).toList();
    }

    Future<Iterable<QueryChatActionDecision>> setDecisions() async =>
        (await bench.store.load('agent')).chats.single.events
            .map((e) => e.data)
            .whereType<QueryChatActionDecision>();

    test(
      'one confirm applies only that change, as an individual approval',
      () async {
        final result = await resolveItem(1);
        expect(result?.success, isTrue);
        expect(calls, ['create_time_entry']);
        expect(modes, [ChecklistApprovalMode.individual]);
        expect(await statuses(), [
          ChangeItemStatus.pending,
          ChangeItemStatus.confirmed,
        ]);
        // No verdict on the set: the rest is still the user's to decide.
        expect(await setDecisions(), isEmpty);
      },
    );

    test(
      'a rejected item never runs; Accept all then applies the rest',
      () async {
        expect(await resolveItem(0, approved: false), isNull);
        expect(calls, isEmpty);
        final results = await resolve();
        expect(results.map((r) => r.success), [true]);
        expect(calls, ['create_time_entry']);
        expect(modes, [ChecklistApprovalMode.confirmAll]);
        expect(await statuses(), [
          ChangeItemStatus.rejected,
          ChangeItemStatus.confirmed,
        ]);
      },
    );

    test(
      'Dismiss all keeps an applied item and rejects what is pending',
      () async {
        await resolveItem(0);
        expect(await resolve(approved: false), isEmpty);
        expect(calls, ['add_checklist_item']);
        expect(await statuses(), [
          ChangeItemStatus.confirmed,
          ChangeItemStatus.rejected,
        ]);
        expect((await setDecisions()).single.approved, isFalse);
      },
    );

    test('no item can be decided once the set is dismissed', () async {
      await resolve(approved: false);
      await expectLater(
        resolveItem(0),
        throwsA(isA<QueryScopeUnavailable>()),
      );
      expect(calls, isEmpty);
    });

    test('a second decision while one applies is ignored', () async {
      hold = Completer<void>();
      final first = resolveItem(0);
      expect(await resolveItem(1), isNull);
      hold!.complete();
      expect((await first)?.success, isTrue);
      expect(calls, ['add_checklist_item']);
    });

    test('a failed item stays pending for a later retry', () async {
      failTime = true;
      expect((await resolveItem(1))?.success, isFalse);
      failTime = false;
      expect((await resolveItem(1))?.success, isTrue);
      expect(calls, ['create_time_entry', 'create_time_entry']);
    });
  });

  test(
    'Dismiss never creates a change set and cannot later be accepted',
    () async {
      await resolve(approved: false);
      await expectLater(resolve(), throwsA(isA<QueryScopeUnavailable>()));
      expect(calls, isEmpty);
      expect(
        await bench.repository.getEntity('query-chat:$question:actions'),
        isNull,
      );
      final history = (await bench.store.load('agent')).chats.single;
      expect(
        history.events
            .map((e) => e.data)
            .whereType<QueryChatActionDecision>()
            .single
            .approved,
        isFalse,
      );
    },
  );

  test('retry applies only the previously failed item', () async {
    failTime = true;
    final first = await resolve();
    expect(first.map((r) => r.success), [true, false]);
    failTime = false;
    final second = await resolve();
    expect(second.map((r) => r.success), [true]);
    expect(calls, [
      'add_checklist_item',
      'create_time_entry',
      'create_time_entry',
    ]);
  });

  test('a change that rests on an entry deleted since is refused', () async {
    bench.add('note');
    final asked = await bench.store.ask('agent', chat, 'Add it too.');
    question = asked.id;
    final access = await bench.store.access.load(['note']);
    await bench.store.publish(
      'agent',
      chat,
      QueryBuiltAnswer(
        answer: QueryChatAnswer(
          questionId: question,
          text: 'Review it.',
          coverage: const QueryCoverage(),
          proposedActions: items,
          dependencies: [
            ...(asked.data as QueryChatQuestion).dependencies,
            access.reference(bench.entries['note']!),
          ],
        ),
      ),
    );
    final note = bench.entries['note']!;
    bench.entries['note'] = note.copyWith(
      meta: note.meta.copyWith(deletedAt: DateTime(2026, 9, 13)),
    );

    await expectLater(resolve(), throwsA(isA<QueryScopeUnavailable>()));
    expect(calls, isEmpty);
  });

  for (final invalidation in ['deleted', 'private', 'disabled', 'archived']) {
    test('refuses approval after $invalidation', () async {
      if (invalidation == 'deleted') {
        await bench.store.delete('agent', chat, forget: true);
      }
      if (invalidation == 'archived') {
        await bench.store.archive('agent', chat, archived: true);
      }
      if (invalidation == 'disabled') enabled = false;
      if (invalidation == 'private') {
        final task = bench.entries['task']!;
        bench.entries['task'] = task.copyWith(
          meta: task.meta.copyWith(private: true),
        );
      }
      await expectLater(resolve(), throwsA(isA<QueryScopeUnavailable>()));
      expect(calls, isEmpty);
      expect(
        await bench.repository.getEntity('query-chat:$question:actions'),
        isNull,
      );
    });
  }

  test(
    'deleting chat during approval never revives remaining changes',
    () async {
      deleteAfterFirst = true;
      await resolve();
      expect(calls, ['add_checklist_item']);
      expect(
        await bench.repository.getEntity('query-chat:$question:actions'),
        isNull,
      );
      expect((await bench.store.load('agent')).chats, isEmpty);
    },
  );

  test('visibility is rechecked between approved changes', () async {
    hideAfterFirst = true;
    final results = await resolve();
    expect(calls, ['add_checklist_item']);
    expect(results.map((r) => r.success), [true, false]);
  });

  for (final hideCreatedTask in [false, true]) {
    test(
      'approval resolves follow-up IDs before live validation: hidden=$hideCreatedTask',
      () async {
        final home = bench.entries['task']! as Task;
        bench.entries['task'] = home.copyWith(
          data: home.data.copyWith(checklistIds: ['list']),
        );
        bench.entries['list'] = Checklist(
          meta: home.meta.copyWith(id: 'list'),
          data: const ChecklistData(
            title: 'Preflight',
            linkedChecklistItems: ['feeder'],
            linkedTasks: ['task'],
          ),
        );
        bench.entries['feeder'] = ChecklistItem(
          meta: home.meta.copyWith(id: 'feeder'),
          data: const ChecklistItemData(
            title: 'Inspect feeder',
            isChecked: false,
            linkedChecklists: ['list'],
          ),
        );
        when(bench.db.getAllLabelDefinitions).thenAnswer((_) async => []);
        final loader = QueryTaskActionContextLoader(access: bench.store.access);
        final context = await loader.load('task');
        final planned =
            await QueryTaskActionPlanner(
              inference: QueryTextInference(
                generate: (_, _) => Stream.value(
                  jsonEncode({
                    'answer': 'Review the follow-up and migration.',
                    'actions': [
                      {
                        'name': 'create_follow_up_task',
                        'arguments': {'title': 'Feeder repair'},
                        'summary': 'Create repair',
                      },
                      {
                        'name': 'migrate_checklist_items',
                        'arguments': {
                          'targetTaskId': 'new-task',
                          'items': [
                            {'id': 'feeder', 'title': 'Inspect feeder'},
                          ],
                        },
                        'summary': 'Move feeder check',
                      },
                    ],
                  }),
                ),
              ),
            ).plan(
              context: context,
              question: 'Create a repair task and move the feeder check.',
              conversation: [],
              cancellation: QueryCancellation(),
            );
        final asked = await bench.store.ask(
          'agent',
          chat,
          'Create a repair task and move the feeder check.',
        );
        question = asked.id;
        await bench.store.publish(
          'agent',
          chat,
          QueryBuiltAnswer(
            answer: QueryChatAnswer(
              questionId: question,
              text: planned.text,
              coverage: const QueryCoverage(),
              proposedActions: planned.items,
              dependencies: context.dependencies,
            ),
          ),
        );
        final placeholder = planned.items.first.args['_placeholderTaskId'];
        expect(planned.items.last.args['targetTaskId'], placeholder);
        service = QueryChatActionService(
          store: bench.store,
          enabled: () => true,
          labels: MockLabelsRepository(),
          readContext: (taskId, ids) => loader.load(taskId, relatedIds: ids),
          dispatch: (name, args, taskId, approval) async {
            calls.add(name);
            if (name == 'create_follow_up_task') {
              // Model the journal mutation/ID returned by FollowUpTaskHandler.
              bench.entries['created-task'] = home.copyWith(
                meta: home.meta.copyWith(
                  id: 'created-task',
                  private: hideCreatedTask,
                ),
              );
              bench.link('task', 'created-task');
              return const ToolExecutionResult(
                success: true,
                output: 'Created',
                mutatedEntityId: 'created-task',
              );
            }
            expect(args['targetTaskId'], 'created-task');
            expect(args['targetTaskId'], isNot(placeholder));
            expect(args['id'], 'feeder');
            return const ToolExecutionResult(success: true, output: 'Migrated');
          },
        );
        expect(calls, isEmpty);
        final results = await resolve();
        expect(results.map((r) => r.success), [true, !hideCreatedTask]);
        expect(calls, [
          'create_follow_up_task',
          if (!hideCreatedTask) 'migrate_checklist_item',
        ]);
      },
    );
  }

  for (final item in const [
    // Persisted before the merge, under the retired name.
    ChangeItem(
      toolName: 'update_running_timer',
      args: {'timerId': 'timer', 'summary': 'Calibrating the feeder'},
      humanSummary: 'Update running timer text',
    ),
    ChangeItem(
      toolName: 'update_time_entry',
      args: {'entryId': 'timer', 'summary': 'Calibrating the feeder'},
      humanSummary: 'Revise time entry text',
    ),
  ]) {
    test(
      'a ${item.toolName} proposal made while its timer ran is approved with '
      'no timer running here',
      () async {
        // After a restart, or on another device, the synced timer entry has
        // no saved end yet and no timer runs here — it must still validate.
        final home = bench.entries['task']! as Task;
        bench.entries['timer'] = testTextEntry.copyWith(
          meta: home.meta.copyWith(
            id: 'timer',
            dateFrom: DateTime(2026, 9, 13, 14, 10),
            dateTo: DateTime(2026, 9, 13, 14, 10),
          ),
        );
        bench.link('task', 'timer');
        when(bench.db.getAllLabelDefinitions).thenAnswer((_) async => []);
        final loader = QueryTaskActionContextLoader(access: bench.store.access);
        final asked = await bench.store.ask(
          'agent',
          chat,
          'Describe my running timer.',
        );
        question = asked.id;
        await bench.store.publish(
          'agent',
          chat,
          QueryBuiltAnswer(
            answer: QueryChatAnswer(
              questionId: question,
              text: 'Review the new text.',
              coverage: const QueryCoverage(),
              proposedActions: [item],
              dependencies: (asked.data as QueryChatQuestion).dependencies,
            ),
          ),
        );
        final dispatched = <String>[];
        service = QueryChatActionService(
          store: bench.store,
          enabled: () => true,
          labels: MockLabelsRepository(),
          readContext: (taskId, ids) => loader.load(taskId, relatedIds: ids),
          dispatch: (name, args, taskId, approval) async {
            dispatched.add(name);
            return const ToolExecutionResult(success: true, output: 'Applied');
          },
        );

        final results = await resolve();

        expect(results.map((r) => r.success), [true]);
        expect(dispatched, [item.toolName]);
      },
    );
  }

  group('document versions', () {
    const brief = TaskDocumentSummary(
      id: 'brief',
      title: 'Habitat brief',
      versionId: 'brief-v1',
      versionNumber: 1,
    );
    const version = ChangeItem(
      toolName: 'write_document_version',
      args: {
        'documentId': 'brief',
        'title': 'Habitat brief',
        'baseVersionId': 'brief-v1',
        'markdown': 'Feed the penguins at noon.',
        'changeSummary': 'Moves feeding to noon.',
      },
      humanSummary: 'New version of "Habitat brief"',
    );
    late List<ToolExecutionResult> outcomes;

    /// Replaces the reviewed answer with one holding [actions], and the
    /// service with one whose task holds the document.
    Future<void> answerWith(List<ChangeItem> actions) async {
      final asked = await bench.store.ask('agent', chat, 'Feed at noon.');
      question = asked.id;
      await bench.store.publish(
        'agent',
        chat,
        QueryBuiltAnswer(
          answer: QueryChatAnswer(
            questionId: question,
            text: 'Here is the brief.',
            coverage: const QueryCoverage(),
            proposedActions: actions,
            dependencies: (asked.data as QueryChatQuestion).dependencies,
          ),
        ),
      );
      outcomes = [];
      service = QueryChatActionService(
        store: bench.store,
        enabled: () => enabled,
        labels: MockLabelsRepository(),
        readContext: (taskId, ids) async => QueryTaskActionContext(
          taskId: taskId,
          input: const {},
          dependencies: const [],
          documents: const {
            'brief': TaskDocumentText(summary: brief, markdown: 'Feed at ten.'),
          },
        ),
        dispatch: (name, args, taskId, approval) async {
          calls.add(name);
          return outcomes.isEmpty
              ? const ToolExecutionResult(success: true, output: 'Applied')
              : outcomes.removeAt(0);
        },
      );
    }

    Future<List<ToolExecutionResult>> writeDocuments() =>
        service.writeDocuments(
          agentId: 'agent',
          chatId: chat,
          questionId: question,
        );

    Future<List<ChangeItemStatus>> statuses() async {
      final set = await bench.repository.getEntity(
        'query-chat:$question:actions',
      );
      return (set! as ChangeSetEntity).items.map((i) => i.status).toList();
    }

    test('are written with no verdict asked, and every other change of the '
        'answer still waits for one', () async {
      await answerWith([items.first, version]);

      final results = await writeDocuments();

      expect(results.map((r) => r.success), [true]);
      expect(calls, ['write_document_version']);
      expect(await statuses(), [
        ChangeItemStatus.pending,
        ChangeItemStatus.confirmed,
      ]);
      // No verdict on the set: the rest is still the user's to decide.
      final decisions = (await bench.store.load('agent')).chats.single.events
          .map((e) => e.data)
          .whereType<QueryChatActionDecision>();
      expect(decisions, isEmpty);

      // Accept all then applies only what was waiting.
      await resolve();
      expect(calls, ['write_document_version', 'add_checklist_item']);
    });

    test('a repeat writes nothing more', () async {
      await answerWith([version]);

      await writeDocuments();
      expect(await writeDocuments(), isEmpty);

      expect(calls, ['write_document_version']);
    });

    test('one that could not be written stays pending, and is applied from '
        'its row afterwards', () async {
      await answerWith([version]);
      outcomes.add(
        const ToolExecutionResult(success: false, output: 'Storage down'),
      );

      final results = await writeDocuments();
      expect(results.map((r) => r.success), [false]);
      expect(await statuses(), [ChangeItemStatus.pending]);

      final retried = await resolve();
      expect(retried.map((r) => r.success), [true]);
      expect(await statuses(), [ChangeItemStatus.confirmed]);
    });

    test('are not written once the chat may no longer act', () async {
      await answerWith([version]);
      enabled = false;

      await expectLater(
        writeDocuments(),
        throwsA(isA<QueryScopeUnavailable>()),
      );
      expect(calls, isEmpty);
    });

    test('are not written into an answer the user already dismissed', () async {
      await answerWith([version]);
      await resolve(approved: false);

      expect(await writeDocuments(), isEmpty);
      expect(calls, isEmpty);
    });
  });

  test('repeated Accept while applying does not dispatch twice', () async {
    hold = Completer<void>();
    final first = resolve();
    // A second request meets the service guard before any asynchronous read.
    expect(await resolve(), isEmpty);
    hold!.complete();
    await first;
    expect(calls, ['add_checklist_item', 'create_time_entry']);
  });
}
