import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';

void main() {
  const context = QueryTaskActionContext(
    taskId: 'habitat',
    input: {
      'title': 'Inspect orbital penguin habitat',
      'checklistItems': [
        {'id': 'feeder', 'title': 'Inspect feeder', 'isChecked': false},
      ],
      'timeEntries': [
        {
          'id': 'session',
          'startTime': '2026-09-13T10:00:00',
          'endTime': '2026-09-13T11:00:00',
        },
      ],
      'labels': [
        {'id': 'ops', 'name': 'Operations'},
      ],
      'tasks': [
        {'id': 'supplies', 'title': 'Order supplies'},
      ],
    },
    dependencies: [],
    checklistIds: {'feeder'},
    taskIds: {'supplies'},
    labelIds: {'ops'},
    // The loader lists the running timer among the editable entries.
    timeEntryIds: {'session', 'timer'},
    runningTimerId: 'timer',
  );
  Future<QueryTaskPlan> plan(
    List<Map<String, Object?>> actions,
  ) =>
      QueryTaskActionPlanner(
        inference: QueryTextInference(
          generate: (_, _) => Stream.value(
            jsonEncode({'answer': 'Review these changes.', 'actions': actions}),
          ),
        ),
      ).plan(
        context: context,
        question: 'Add a feeder check.',
        conversation: [],
        cancellation: QueryCancellation(),
      );

  test(
    'prepares checklist and time entries without a mutation dependency',
    () async {
      final result = await plan([
        {
          'name': 'add_multiple_checklist_items',
          'arguments': {
            'items': [
              {'title': 'Inspect the feeder'},
              {'title': 'Inspect the feeder'},
            ],
          },
          'summary': 'Inspect the feeder',
        },
        {
          'name': 'create_time_entry',
          'arguments': {
            'startTime': '2026-09-13T10:00:00',
            'endTime': '2026-09-13T10:30:00',
            'summary': 'Habitat maintenance',
          },
          'summary': 'Habitat maintenance',
        },
      ]);
      expect(result.items.map((item) => item.toolName), [
        'add_checklist_item',
        'create_time_entry',
      ]);
      expect(result.items.last.args['endTime'], '2026-09-13T10:30:00');
      expect(
        result.items.every((item) => item.status.name == 'pending'),
        isTrue,
      );
    },
  );

  test(
    'records the value a field proposal is made against, and none for a '
    'create',
    () async {
      // ADR 0075: confirmed late on another device, after the user edited
      // the title, the proposal must not overwrite the edit.
      final result =
          await QueryTaskActionPlanner(
            inference: QueryTextInference(
              generate: (_, _) => Stream.value(
                jsonEncode({
                  'answer': 'Review these changes.',
                  'actions': [
                    {
                      'name': 'set_task_title',
                      'arguments': {'title': 'Inspect the feeder'},
                      'summary': 'Rename',
                    },
                    {
                      'name': 'create_time_entry',
                      'arguments': {
                        'startTime': '2026-09-13T10:00:00',
                        'endTime': '2026-09-13T10:30:00',
                        'summary': 'Habitat maintenance',
                      },
                      'summary': 'Habitat maintenance',
                    },
                  ],
                }),
              ),
            ),
          ).plan(
            context: const QueryTaskActionContext(
              taskId: 'habitat',
              input: {},
              dependencies: [],
              metadata: (
                title: 'Inspect orbital penguin habitat',
                status: 'OPEN',
                priority: 'P2',
                estimateMinutes: null,
                dueDate: null,
                languageCode: 'en',
              ),
            ),
            question: 'Rename it.',
            conversation: [],
            cancellation: QueryCancellation(),
          );

      expect(result.items.first.base, {
        'title': 'Inspect orbital penguin habitat',
      });
      expect(result.items.last.base, isNull);
    },
  );

  test(
    'a time entry edit and a checklist update record the fields they change, '
    'as the context loaded them (ADR 0097)',
    () async {
      final result =
          await QueryTaskActionPlanner(
            inference: QueryTextInference(
              generate: (_, _) => Stream.value(
                jsonEncode({
                  'answer': 'Review these changes.',
                  'actions': [
                    {
                      'name': 'update_time_entry',
                      'arguments': {
                        'entryId': 'session',
                        'summary': 'Corrected maintenance',
                      },
                      'summary': 'Corrected maintenance',
                    },
                    {
                      'name': 'update_checklist_items',
                      'arguments': {
                        'items': [
                          {'id': 'feeder', 'isChecked': true},
                          {'id': 'legacy', 'isChecked': true},
                        ],
                      },
                      'summary': 'Check off',
                    },
                  ],
                }),
              ),
            ),
          ).plan(
            context: const QueryTaskActionContext(
              taskId: 'habitat',
              input: {
                'checklistItems': [
                  {
                    'id': 'feeder',
                    'title': 'Inspect feeder',
                    'isChecked': false,
                    'linkedChecklists': <String>[],
                    'checkedAt': '2026-09-13T09:00:00.000',
                  },
                  // Not item data as stored: no base, applied as before.
                  {'id': 'legacy', 'title': 'Legacy', 'isChecked': false},
                ],
              },
              dependencies: [],
              checklistIds: {'feeder', 'legacy'},
              timeEntryIds: {'session'},
              timeEntryFields: {
                'session': {
                  'startTime': '2026-09-13T10:00:00.000',
                  'endTime': '2026-09-13T11:00:00.000',
                  'summary': 'Maintenance',
                },
              },
            ),
            question: 'Fix the log and check the feeder.',
            conversation: [],
            cancellation: QueryCancellation(),
          );

      expect(result.items.map((i) => i.targetBase), [
        {'summary': 'Maintenance'},
        {'isChecked': false, 'isChecked@': '2026-09-13T09:00:00.000'},
        null,
      ]);
    },
  );

  for (final payload in <Map<String, Object?>>[
    {'actions': <Object?>[]},
    {'answer': ' ', 'actions': <Object?>[]},
    {'answer': 'Review.', 'actions': 'not a list'},
    {
      'answer': 'Review.',
      'actions': [null],
    },
    {
      'answer': 'Review.',
      'actions': [
        {
          'name': 'set_task_title',
          'arguments': {'title': 'Feeder'},
          'summary': '',
        },
      ],
    },
    {
      'answer': 'Review.',
      'actions': List.filled(9, {
        'name': 'set_task_title',
        'arguments': {'title': 'Feeder'},
        'summary': 'Feeder',
      }),
    },
  ]) {
    test(
      'malformed or excessive response cannot become a proposal: ${jsonEncode(payload)}',
      () async {
        final planner = QueryTaskActionPlanner(
          inference: QueryTextInference(
            generate: (_, _) => Stream.value(jsonEncode(payload)),
          ),
        );
        await expectLater(
          planner.plan(
            context: context,
            question: 'Rename this task.',
            conversation: [],
            cancellation: QueryCancellation(),
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );
  }

  test(
    'oversized context is rejected before contacting the provider',
    () async {
      var requested = false;
      final planner = QueryTaskActionPlanner(
        inference: QueryTextInference(
          generate: (_, _) {
            requested = true;
            return const Stream.empty();
          },
        ),
      );
      await expectLater(
        planner.plan(
          context: context,
          question: 'Rename.',
          conversation: [],
          cancellation: QueryCancellation(),
          maxInputBytes: 1,
        ),
        throwsA(isA<FormatException>()),
      );
      expect(requested, isFalse);
    },
  );

  test('exploded batches respect the twelve-change cap', () async {
    await expectLater(
      plan([
        {
          'name': 'add_multiple_checklist_items',
          'arguments': {
            'items': List.generate(13, (i) => {'title': 'Feeder check $i'}),
          },
          'summary': 'Checks',
        },
      ]),
      throwsA(isA<FormatException>()),
    );
  });

  test('end time must follow start time before approval', () async {
    await expectLater(
      plan([
        {
          'name': 'create_time_entry',
          'arguments': {
            'startTime': '2026-09-13T11:00:00',
            'endTime': '2026-09-13T10:00:00',
            'summary': 'Maintenance',
          },
          'summary': 'Maintenance',
        },
      ]),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'one create_time_entry call becomes one reviewable item per session, '
    'each still valid when it is confirmed',
    () async {
      const sessions = [
        {
          'startTime': '2026-09-13T08:00:00',
          'endTime': '2026-09-13T09:00:00',
          'summary': 'Fed the colony',
        },
        {
          'startTime': '2026-09-13T10:00:00',
          'endTime': '2026-09-13T11:30:00',
          'summary': 'Cleaned the feeder',
        },
        {
          'startTime': '2026-09-13T13:00:00',
          'endTime': '2026-09-13T14:00:00',
          'summary': 'Logged the headcount',
        },
      ];
      final result = await plan([
        {
          'name': 'create_time_entry',
          'arguments': {'entries': sessions},
          'summary': 'Three sessions',
        },
      ]);

      expect(result.items.map((item) => item.toolName), [
        'create_time_entry',
        'create_time_entry',
        'create_time_entry',
      ]);
      expect(result.items.map((item) => item.args), sessions);
      // The stored, flat item re-validates before confirmation.
      for (final item in result.items) {
        await QueryTaskActionPlanner.validateItem(item, context);
      }
    },
  );

  test('one session with its end before its start rejects the call', () async {
    await expectLater(
      plan([
        {
          'name': 'create_time_entry',
          'arguments': {
            'entries': [
              {
                'startTime': '2026-09-13T08:00:00',
                'endTime': '2026-09-13T09:00:00',
                'summary': 'Fed the colony',
              },
              {
                'startTime': '2026-09-13T11:00:00',
                'endTime': '2026-09-13T10:00:00',
                'summary': 'Maintenance',
              },
            ],
          },
          'summary': 'Two sessions',
        },
      ]),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'a confirmed time-entry item with an invalid range fails re-validation',
    () async {
      await expectLater(
        QueryTaskActionPlanner.validateItem(
          const ChangeItem(
            toolName: 'create_time_entry',
            args: {
              'startTime': '2026-09-13T11:00:00',
              'endTime': '2026-09-13T10:00:00',
              'summary': 'Maintenance',
            },
            humanSummary: 'Maintenance',
          ),
          context,
        ),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test(
    'live IDs support links, timer updates and completed-entry corrections',
    () async {
      final result = await plan([
        {
          'name': 'link_task',
          'arguments': {'targetTaskId': 'supplies', 'relation': 'blocks'},
          'summary': 'Invented target',
        },
        {
          'name': 'update_running_timer',
          'arguments': {'timerId': 'timer', 'summary': 'Current maintenance'},
          'summary': 'Current maintenance',
        },
        {
          'name': 'update_time_entry',
          'arguments': {
            'entryId': 'session',
            'summary': 'Corrected maintenance',
          },
          'summary': 'Corrected maintenance',
        },
      ]);
      // A model echoing the retired timer tool gets the merged one.
      expect(result.items.map((i) => i.toolName), [
        'link_task',
        'update_time_entry',
        'update_time_entry',
      ]);
      expect(result.items[1].args, {
        'entryId': 'timer',
        'summary': 'Current maintenance',
      });
      expect(result.items.first.humanSummary, contains('Order supplies'));
      expect(
        result.items.first.humanSummary,
        isNot(contains('Invented target')),
      );
      for (final item in result.items) {
        await QueryTaskActionPlanner.validateItem(item, context);
      }
      await QueryTaskActionPlanner.validateItem(
        const ChangeItem(
          toolName: 'migrate_checklist_item',
          args: {
            'id': 'feeder',
            'title': 'Inspect feeder',
            'targetTaskId': 'supplies',
          },
          humanSummary: 'Move feeder check',
        ),
        context,
      );
    },
  );

  for (final invalidTime in ['2026-02-30T10:00:00', '2026-09-13T10:00:00Z']) {
    test('rejects invalid local time $invalidTime before review', () async {
      await expectLater(
        plan([
          {
            'name': 'create_time_entry',
            'arguments': {'startTime': invalidTime, 'summary': 'Maintenance'},
            'summary': 'Maintenance',
          },
        ]),
        throwsA(isA<FormatException>()),
      );
    });
  }

  test(
    'ID-only updates and labels name the real target rather than model prose',
    () async {
      final result = await plan([
        {
          'name': 'update_checklist_items',
          'arguments': {
            'items': [
              {'id': 'feeder', 'isChecked': true},
            ],
          },
          'summary': 'Invented name',
        },
        {
          'name': 'assign_task_labels',
          'arguments': {
            'labels': [
              {'id': 'ops', 'confidence': 'very_high'},
            ],
          },
          'summary': 'Invented label',
        },
      ]);
      expect(result.items.first.humanSummary, contains('Inspect feeder'));
      expect(result.items.last.humanSummary, contains('Operations'));
      for (final item in result.items) {
        await QueryTaskActionPlanner.validateItem(item, context);
      }
    },
  );

  for (final action in [
    {'name': 'update_report', 'arguments': <String, Object?>{}},
    {
      'name': 'create_time_entry',
      'arguments': {'summary': 'Missing start'},
    },
    {
      'name': 'set_task_title',
      'arguments': {'title': 'X', 'taskId': 'foreign'},
    },
    {
      'name': 'update_checklist_items',
      'arguments': {
        'items': [
          {'id': 'foreign', 'isChecked': true},
        ],
      },
    },
    {
      'name': 'update_time_entry',
      'arguments': {'entryId': 'foreign', 'summary': 'X'},
    },
    {
      'name': 'update_running_timer',
      'arguments': {'timerId': 'foreign', 'summary': 'X'},
    },
    {
      'name': 'link_task',
      'arguments': {'targetTaskId': 'foreign', 'relation': 'blocks'},
    },
    {
      'name': 'assign_task_labels',
      'arguments': {
        'labels': [
          {'id': 'foreign'},
        ],
      },
    },
  ]) {
    test('never proposes unsafe or malformed ${action['name']}', () async {
      // A target outside this task's scope degrades to "answer, no actions"
      // after the one repair attempt; anything malformed still fails closed.
      final attempt = plan([
        {...action, 'summary': 'Untrusted proposal'},
      ]);
      if (_targetScopeActions.contains(action['name'])) {
        expect((await attempt).items, isEmpty);
      } else {
        await expectLater(attempt, throwsFormatException);
      }
    });
  }

  test(
    'partial time edits fail closed when the stored range is unavailable',
    () async {
      await expectLater(
        QueryTaskActionPlanner.validate(
          'update_time_entry',
          {'entryId': 'session', 'startTime': '2026-09-13T10:30:00'},
          const QueryTaskActionContext(
            taskId: 'habitat',
            input: {},
            dependencies: [],
            timeEntryIds: {'session'},
          ),
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'partial time edits validate against the unchanged stored endpoint',
    () async {
      for (final edit in [
        {'startTime': '2026-09-13T12:00:00'},
        {'endTime': '2026-09-13T09:00:00'},
        {'startTime': '2026-09-13T11:00:00'},
      ]) {
        await expectLater(
          plan([
            {
              'name': 'update_time_entry',
              'arguments': {'entryId': 'session', ...edit},
              'summary': 'Correct session time',
            },
          ]),
          throwsFormatException,
        );
      }
      for (final edit in [
        {'startTime': '2026-09-13T09:30:00'},
        {'endTime': '2026-09-13T11:30:00'},
        {'summary': 'Corrected session description'},
      ]) {
        final result = await plan([
          {
            'name': 'update_time_entry',
            'arguments': {'entryId': 'session', ...edit},
            'summary': 'Correct session',
          },
        ]);
        expect(result.items.single.args, {'entryId': 'session', ...edit});
      }
    },
  );

  test(
    'rejects language proposals when a task language is already set',
    () async {
      for (final language in ['en', 'de']) {
        await expectLater(
          QueryTaskActionPlanner.validate(
            'set_task_language',
            {'languageCode': 'de', 'confidence': 'high'},
            QueryTaskActionContext(
              taskId: 'habitat',
              input: {
                'task': {'languageCode': language},
              },
              dependencies: const [],
            ),
          ),
          throwsFormatException,
        );
      }
      await QueryTaskActionPlanner.validate(
        'set_task_language',
        {'languageCode': 'de', 'confidence': 'high'},
        const QueryTaskActionContext(
          taskId: 'habitat',
          input: {
            'task': {'languageCode': null},
          },
          dependencies: [],
        ),
      );
    },
  );

  test(
    'keeps advice or missing-details clarification free of proposals',
    () async {
      final result = await plan([]);
      expect(result.items, isEmpty);
      expect(result.text, 'Review these changes.');
    },
  );

  test(
    'splits a follow-up and migrates only supplied checklist items',
    () async {
      final result = await plan([
        {
          'name': 'create_follow_up_task',
          'arguments': {'title': 'Feeder repair'},
          'summary': 'Feeder repair',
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
      ]);
      expect(result.items.last.toolName, 'migrate_checklist_item');
      expect(
        result.items.last.args['targetTaskId'],
        result.items.first.args['_placeholderTaskId'],
      );
    },
  );

  test(
    'migration to an existing task stays independent of a new follow-up',
    () async {
      final result = await plan([
        {
          'name': 'create_follow_up_task',
          'arguments': {'title': 'Separate repair'},
          'summary': 'New repair',
        },
        {
          'name': 'migrate_checklist_items',
          'arguments': {
            'targetTaskId': 'supplies',
            'items': [
              {'id': 'feeder', 'title': 'Inspect feeder'},
            ],
          },
          'summary': 'Move to existing supplies task',
        },
      ]);
      expect(result.items.last.args['targetTaskId'], 'supplies');
      expect(result.items.first.groupId, isNotNull);
      expect(result.items.last.groupId, isNull);
    },
  );

  for (final malformedJson in [true, false]) {
    test(
      'repairs once and discards the invalid attempt: JSON=$malformedJson',
      () async {
        var calls = 0;
        final planner = QueryTaskActionPlanner(
          inference: QueryTextInference(
            generate: (_, prompt) {
              calls++;
              final input = jsonDecode(prompt) as Map;
              if (calls == 1) {
                return Stream.value(
                  malformedJson
                      ? 'provider-sensitive-invalid-output'
                      : jsonEncode({
                          'answer': 'Review.',
                          'actions': [
                            {
                              'name': 'set_task_title',
                              'arguments': {'title': 'Discard me'},
                              'summary': 'Discard',
                            },
                            {
                              'name': 'link_task',
                              'arguments': {
                                'targetTaskId': 'foreign',
                                'relation': 'blocks',
                              },
                              'summary': 'Invalid',
                            },
                          ],
                        }),
                );
              }
              expect(input['repair'], isA<String>());
              expect(
                prompt,
                isNot(contains('provider-sensitive-invalid-output')),
              );
              expect(prompt, isNot(contains('Discard me')));
              return Stream.value(
                jsonEncode({
                  'answer': 'Review the corrected proposal.',
                  'actions': [
                    {
                      'name': 'set_task_title',
                      'arguments': {'title': 'Corrected'},
                      'summary': 'Corrected',
                    },
                  ],
                }),
              );
            },
          ),
        );
        final result = await planner.plan(
          context: context,
          question: 'Rename.',
          conversation: [],
          cancellation: QueryCancellation(),
        );
        expect(calls, 2);
        expect(result.items.single.args, {'title': 'Corrected'});
      },
    );
  }

  test('a well-formed label with an unknown id proposes nothing', () async {
    // The malformed case above omits the schema-required `confidence` and so
    // fails argument validation; this one is well formed, so the unknown id
    // is a target-scope failure and degrades to an answer with no actions.
    final result = await plan([
      {
        'name': 'assign_task_labels',
        'arguments': {
          'labels': [
            {'id': 'foreign', 'confidence': 'high'},
          ],
        },
        'summary': 'Untrusted proposal',
      },
    ]);

    expect(result.items, isEmpty);
    expect(result.text, 'Review these changes.');
  });

  test('an unusable action after the repair keeps the answer', () async {
    // From a LottiGym control run: the model twice proposed linking a task
    // from another category. Throwing past the answer retracted the whole
    // draft in chat and showed an error instead of what it had found.
    var calls = 0;
    final planner = QueryTaskActionPlanner(
      inference: QueryTextInference(
        generate: (_, _) {
          calls++;
          return Stream.value(
            jsonEncode({
              'answer': 'That task is in another category, so I left it alone.',
              'actions': [
                {
                  'name': 'link_task',
                  'arguments': {
                    'targetTaskId': 'foreign',
                    'relation': 'blocks',
                  },
                  'summary': 'Link',
                },
              ],
            }),
          );
        },
      ),
    );

    final result = await planner.plan(
      context: context,
      question: 'Link the other task.',
      conversation: [],
      cancellation: QueryCancellation(),
    );

    expect(calls, 2, reason: 'the repair attempt still runs first');
    expect(result.items, isEmpty);
    expect(
      result.text,
      'That task is in another category, so I left it alone.',
    );
  });

  test('a repair with no readable answer still fails', () async {
    final planner = QueryTaskActionPlanner(
      inference: QueryTextInference(
        generate: (_, _) => Stream.value(
          jsonEncode({
            'answer': '   ',
            'actions': [
              {
                'name': 'link_task',
                'arguments': {'targetTaskId': 'foreign', 'relation': 'blocks'},
                'summary': 'Link',
              },
            ],
          }),
        ),
      ),
    );
    await expectLater(
      planner.plan(
        context: context,
        question: 'Link the other task.',
        conversation: [],
        cancellation: QueryCancellation(),
      ),
      throwsFormatException,
    );
  });

  test(
    'stops after one failed repair and never retries transport errors',
    () async {
      for (final formatError in [true, false]) {
        var calls = 0;
        final planner = QueryTaskActionPlanner(
          inference: QueryTextInference(
            generate: (_, _) {
              calls++;
              return formatError
                  ? Stream.value('invalid')
                  : Stream.error(StateError('transport'));
            },
          ),
        );
        await expectLater(
          planner.plan(
            context: context,
            question: 'Rename.',
            conversation: [],
            cancellation: QueryCancellation(),
          ),
          formatError ? throwsFormatException : throwsStateError,
        );
        expect(calls, formatError ? 2 : 1);
      }
    },
  );

  test('cancellation prevents action repair', () async {
    var calls = 0;
    final cancellation = QueryCancellation();
    final planner = QueryTaskActionPlanner(
      inference: QueryTextInference(
        generate: (_, _) {
          calls++;
          cancellation.cancel();
          return Stream.value('invalid');
        },
      ),
    );
    await expectLater(
      planner.plan(
        context: context,
        question: 'Rename.',
        conversation: [],
        cancellation: cancellation,
      ),
      throwsA(isA<QueryCancelled>()),
    );
    expect(calls, 1);
  });

  test(
    'receives fresh local clock and replaces wake-only tool guidance',
    () async {
      final planner = QueryTaskActionPlanner(
        inference: QueryTextInference(
          generate: (system, prompt) {
            final input = jsonDecode(prompt) as Map<String, dynamic>;
            expect(
              (input['currentTime'] as Map<String, dynamic>)['localDate'],
              '2026-09-13',
            );
            expect(system, contains('Only the current explicit user request'));
            final tools = input['tools'] as List;
            final time = tools.cast<Map<String, dynamic>>().singleWhere(
              (t) => t['name'] == 'create_time_entry',
            );
            expect(time['description'], contains('requested in this chat'));
            expect(
              tools.cast<Map<String, dynamic>>().any(
                (t) => t['name'] == 'update_report',
              ),
              isFalse,
            );
            return Stream.value('{"answer":"Which start time?","actions":[]}');
          },
        ),
      );
      final result = await withClock(
        Clock.fixed(DateTime.utc(2026, 9, 13)),
        () => planner.plan(
          context: context,
          question: 'Record some time',
          conversation: [],
          cancellation: QueryCancellation(),
        ),
      );
      expect(result.text, 'Which start time?');
      expect(result.items, isEmpty);
    },
  );

  group('the running timer', () {
    ChangeItem timerEdit(Map<String, dynamic> args) => ChangeItem(
      toolName: 'update_time_entry',
      args: {'entryId': 'timer', ...args},
      humanSummary: 'Edit timer',
    );

    test('takes a new summary like any other entry', () async {
      await QueryTaskActionPlanner.validateItem(
        timerEdit({'summary': 'Current maintenance'}),
        context,
      );
    });

    for (final field in ['startTime', 'endTime']) {
      test('refuses a $field edit while it runs', () async {
        await expectLater(
          QueryTaskActionPlanner.validateItem(
            timerEdit({'summary': 'x', field: '2026-09-13T10:30:00'}),
            context,
          ),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              'A running timer only takes a new summary',
            ),
          ),
        );
      });
    }

    test('still lets a completed entry change its range', () async {
      await QueryTaskActionPlanner.validateItem(
        const ChangeItem(
          toolName: 'update_time_entry',
          args: {'entryId': 'session', 'startTime': '2026-09-13T10:30:00'},
          humanSummary: 'Shift session',
        ),
        context,
      );
    });

    test('validates a stored retired timer update as its successor', () async {
      // A chat approval persisted before the merge must still be approvable.
      await QueryTaskActionPlanner.validateItem(
        const ChangeItem(
          toolName: 'update_running_timer',
          args: {'timerId': 'timer', 'summary': 'Current maintenance'},
          humanSummary: 'Update running timer text',
        ),
        context,
      );
    });

    test('offers only the merged tool, steering the timer to it', () {
      final names = QueryTaskActionPlanner.tools.map((t) => t.name);
      expect(names, contains('update_time_entry'));
      expect(names, isNot(contains('update_running_timer')));
    });

    test('withholds set_task_project, whose ids the chat context lacks', () {
      final names = QueryTaskActionPlanner.tools.map((t) => t.name);
      // The task context carries no project directory, so any project id
      // the planner produced would be invented.
      expect(names, isNot(contains('set_task_project')));
      expect(names, contains('link_task'));
    });

    test('withholds create_task_project: without the category projects, a '
        'new project cannot be told from one that exists', () async {
      expect(
        QueryTaskActionPlanner.tools.map((t) => t.name),
        isNot(contains('create_task_project')),
      );
      await expectLater(
        QueryTaskActionPlanner.validate(
          'create_task_project',
          {'title': 'Igloo Repairs'},
          context,
        ),
        throwsFormatException,
      );
    });

    test('a context without a document source offers no document proposal, '
        'and refuses one', () async {
      expect(context.documents, isNull);
      await expectLater(
        QueryTaskActionPlanner.validate(
          'write_document_version',
          {'documentId': 'doc-1', 'markdown': '# Brief', 'changeSummary': ''},
          context,
        ),
        throwsA(isA<QueryTaskActionTargetUnavailable>()),
      );
    });

    test('withholds link_pull_request, whose numbers the chat context '
        'lacks', () async {
      expect(
        QueryTaskActionPlanner.tools.map((t) => t.name),
        isNot(contains('link_pull_request')),
      );
      await expectLater(
        QueryTaskActionPlanner.validate(
          'link_pull_request',
          {'number': 7},
          context,
        ),
        throwsFormatException,
      );
    });

    test('rejects a set_task_project action as an unknown tool', () async {
      await expectLater(
        QueryTaskActionPlanner.validate(
          'set_task_project',
          {'projectId': 'project-1'},
          context,
        ),
        throwsFormatException,
      );
    });
  });

  group('asking first', () {
    /// Plans with [notes], the model answering with [reply]; what it was
    /// sent comes with the plan.
    Future<({QueryTaskPlan plan, Map<String, dynamic> input, String system})>
    ask(
      Map<String, Object?> reply, {
      List<Map<String, Object?>> notes = const [],
      Map<String, TaskDocumentText>? documents = const {},
      bool replying = false,
      int maxInputBytes = 64000,
      bool startsDocument = false,
      String? documentId,
    }) async {
      Map<String, dynamic>? sent;
      String? instructions;
      final plan =
          await QueryTaskActionPlanner(
            inference: QueryTextInference(
              generate: (system, prompt) {
                instructions ??= system;
                sent ??= jsonDecode(prompt) as Map<String, dynamic>;
                return Stream.value(jsonEncode(reply));
              },
            ),
          ).plan(
            context: QueryTaskActionContext(
              taskId: 'habitat',
              input: const {'title': 'Inspect orbital penguin habitat'},
              dependencies: const [],
              documents: documents,
              notes: notes,
            ),
            question: 'Write the sponsors a letter.',
            conversation: [],
            cancellation: QueryCancellation(),
            replying: replying,
            startsDocument: startsDocument,
            documentId: documentId,
            maxInputBytes: maxInputBytes,
          );
      return (plan: plan, input: sent!, system: instructions!);
    }

    Map<String, Object?> question(Object? clarification) => {
      'answer': 'Which tone?',
      'actions': <Object?>[],
      'clarification': clarification,
    };

    group('in a chat about a document', () {
      final documents = {
        for (final (id, length) in [('list', 40000), ('letter', 40000)])
          id: TaskDocumentText(
            summary: TaskDocumentSummary(id: id, title: id),
            markdown: id[0] * length,
          ),
      };

      test('it is named and read first, and only a message about something '
          'else leaves it', () async {
        final asked = await ask(
          {'subjectChanged': true, 'answer': '', 'actions': <Object?>[]},
          documents: documents,
          documentId: 'letter',
        );
        expect(asked.input['aboutDocumentId'], 'letter');
        final listed = (asked.input['documents'] as List)
            .cast<Map<String, dynamic>>();
        expect(listed.map((it) => it['id']), ['letter', 'list']);
        // There is room for the text of one.
        expect(listed.first, contains('text'));
        expect(listed.last, isNot(contains('text')));
        expect(asked.system, contains('aboutDocumentId is the document'));
        expect(asked.plan.subjectChanged, isTrue);
      });

      test('one deleted since is not what it is about any more', () async {
        final asked = await ask(
          question(null),
          documents: documents,
          documentId: 'gone',
        );
        expect(asked.input, isNot(contains('aboutDocumentId')));
        expect(asked.system, isNot(contains('aboutDocumentId is the')));
        expect(asked.system, isNot(contains('"subjectChanged":true')));
      });

      test(
        'one opened for a new document says so until there is one',
        () async {
          const opened = 'opened to have a new document written';
          final first = await ask(question(null), startsDocument: true);
          expect(first.system, contains(opened));
          final later = await ask(
            question(null),
            startsDocument: true,
            documents: documents,
            documentId: 'letter',
          );
          expect(later.system, isNot(contains(opened)));
        },
      );
    });

    test('a question comes with its replies, tidied, and none when fewer '
        'than two are left', () async {
      final asked = await ask(
        question({
          'options': [' Formal ', 'Friendly', 'Formal', '', 7, 'x' * 81],
          'forDocument': true,
        }),
      );
      expect(asked.plan.text, 'Which tone?');
      expect(asked.plan.items, isEmpty);
      expect(
        asked.plan.clarification,
        const QueryClarification(
          options: ['Formal', 'Friendly'],
          forDocument: true,
        ),
      );

      final lone = await ask(
        question({
          'options': ['Formal'],
        }),
      );
      expect(lone.plan.clarification, const QueryClarification());
    });

    test('a reply that asks nothing carries no question, and neither does '
        'one that proposes', () async {
      expect((await ask(question(null))).plan.clarification, isNull);

      final proposing = await ask({
        ...question({'options': <String>[], 'forDocument': true}),
        'actions': [
          {
            'name': 'propose_document',
            'arguments': {'newTitle': 'Letter', 'request': 'To the sponsors.'},
            'summary': 'Write it',
          },
        ],
      });
      expect(proposing.plan.items, hasLength(1));
      expect(proposing.plan.clarification, isNull);
    });

    test(
      'a question is never about a document where none can be written',
      () async {
        final asked = await ask(
          question({'forDocument': true}),
          documents: null,
        );
        expect(asked.plan.clarification, const QueryClarification());
      },
    );

    test('only a reply can turn out to be about something else', () async {
      const elsewhere = {
        'answer': '',
        'actions': <Object?>[],
        'subjectChanged': true,
      };
      expect(
        (await ask(elsewhere, replying: true)).plan.subjectChanged,
        isTrue,
      );
      await expectLater(ask(elsewhere), throwsFormatException);
    });

    test('the prompt asks for no number of questions, and for none the notes '
        'answer', () {
      expect(
        QueryTaskActionPlanner.system,
        allOf(
          contains('a simple one, "undecided" is empty and you ask nothing'),
          contains('There is no number of questions to reach'),
          contains('never ask what they already say'),
          contains('asks to have it written now'),
          contains('While "undecided" is not empty, ask'),
          // The writer cannot ask: it is told what is still open.
          contains('names what they chose to leave open'),
          contains('one that changes the document most first'),
        ),
      );
    });

    group('notes', () {
      Map<String, Object?> note(String id, String text) => {
        'id': id,
        'at': '2026-12-29T09:00:00',
        'type': 'recording',
        'text': text,
      };
      final reply = question(null);

      test('all of them are read when they fit', () async {
        final notes = [note('new', 'Opens Friday.'), note('old', 'Wednesday.')];
        final sent = (await ask(reply, notes: notes)).input;
        expect(sent['taskNotes'], notes);
        expect(sent, isNot(contains('taskNotesOmitted')));
        expect((await ask(reply)).input, isNot(contains('taskNotes')));
      });

      test('a long one is cut, the older ones are counted, and half the room '
          'is left to the documents', () async {
        final sent = (await ask(
          reply,
          notes: [
            note('new', 'Opens Friday.'),
            // Its start weighs more a character than the rest.
            note('long', '${'ü' * 20000}${'u' * 60000}'),
            note('old', 'Wednesday.'),
          ],
          documents: {
            'brief': TaskDocumentText(
              summary: const TaskDocumentSummary(id: 'brief', title: 'Brief'),
              markdown: 'b' * 12000,
            ),
          },
        )).input;

        final listed = (sent['taskNotes'] as List).cast<Map<String, dynamic>>();
        expect(listed.map((n) => n['id']), ['new', 'long']);
        expect(listed.last['textTruncated'], isTrue);
        expect((listed.last['text'] as String).length, greaterThan(5000));
        expect(sent['taskNotesOmitted'], 1);
        expect((sent['documents'] as List).single, contains('text'));
        expect(utf8.encode(jsonEncode(sent)).length, lessThan(64000));
      });
    });
  });

  group('document proposals', () {
    TaskDocumentText doc(String id, String title, int? version, String text) =>
        TaskDocumentText(
          summary: TaskDocumentSummary(
            id: id,
            title: title,
            versionId: version == null ? null : '$id-v$version',
            versionNumber: version,
          ),
          markdown: text,
        );
    final withDocuments = QueryTaskActionContext(
      taskId: 'habitat',
      input: const {
        'title': 'Inspect orbital penguin habitat',
        'writingSkills': [
          {
            'id': 'document-skill-follow-up-email',
            'name': 'Follow-up email',
            'when': 'After a meeting.',
          },
        ],
      },
      dependencies: const [],
      documents: {
        'brief': doc('brief', 'Habitat brief', 2, '# Brief\n\nFeed at noon.'),
        'log': doc('log', 'Dive log', 1, 'x' * 80000),
      },
    );

    test('a creation an older build stored still validates; one with no '
        'text, or without documents, does not', () async {
      const stored = ChangeItem(
        toolName: 'write_document_version',
        args: {
          'newTitle': 'Feeder one-pager',
          'markdown': '# Feeder\n\nCalibrated.',
          'changeSummary': 'First draft.',
        },
        humanSummary: 'New document "Feeder one-pager"',
      );
      await QueryTaskActionPlanner.validateItem(stored, withDocuments);

      await expectLater(
        QueryTaskActionPlanner.validateItem(
          stored.copyWith(args: {...stored.args, 'markdown': ' '}),
          withDocuments,
        ),
        throwsFormatException,
      );
      await expectLater(
        QueryTaskActionPlanner.validateItem(stored, context),
        throwsA(isA<QueryTaskActionTargetUnavailable>()),
      );
    });

    Future<({String text, List<ChangeItem> items, Map<String, dynamic> input})>
    planWith(List<Map<String, Object?>> actions) async {
      Map<String, dynamic>? sent;
      final result =
          await QueryTaskActionPlanner(
            inference: QueryTextInference(
              modelId: 'mistral-large-4',
              generate: (_, prompt) {
                sent ??= jsonDecode(prompt) as Map<String, dynamic>;
                return Stream.value(
                  jsonEncode({
                    'answer': 'Review the draft.',
                    'actions': actions,
                  }),
                );
              },
            ),
          ).plan(
            context: withDocuments,
            question: 'Make the brief shorter.',
            conversation: [],
            cancellation: QueryCancellation(),
          );
      return (text: result.text, items: result.items, input: sent!);
    }

    test('offers the tool, and lists each document with the text that fits '
        'the budget', () async {
      final result = await planWith([]);
      final tools = (result.input['tools'] as List).map(
        (tool) => (tool as Map)['name'],
      );
      expect(tools, contains('write_document_version'));
      expect(result.input['documents'], [
        {
          'id': 'brief',
          'title': 'Habitat brief',
          'version': 2,
          'text': '# Brief\n\nFeed at noon.',
        },
        {'id': 'log', 'title': 'Dive log', 'version': 1, 'textOmitted': true},
      ]);
    });

    test('offers a proposal for a new document, and a write that only '
        'revises a supplied one (ADR 0190)', () async {
      final result = await planWith([]);
      final tools = <Object?, Map<dynamic, dynamic>>{
        for (final tool in result.input['tools'] as List)
          (tool as Map)['name']: tool,
      };
      expect(tools.keys, contains('propose_document'));
      expect(
        tools['propose_document']!['description'],
        contains('propose each as its own action with its own title'),
      );
      final write = tools['write_document_version']!;
      final parameters = write['parameters'] as Map;
      expect(
        (parameters['properties'] as Map).keys,
        isNot(contains('newTitle')),
      );
      expect(parameters['required'], contains('documentId'));
      expect(write['description'], contains('never creates a document'));
    });

    test('stops listing at a document whose entry does not fit, counts the '
        'rest, and still plans the task action asked for', () async {
      Map<String, dynamic>? sent;
      final result =
          await QueryTaskActionPlanner(
            inference: QueryTextInference(
              generate: (_, prompt) {
                sent ??= jsonDecode(prompt) as Map<String, dynamic>;
                return Stream.value(
                  jsonEncode({
                    'answer': 'Rename it.',
                    'actions': [
                      {
                        'name': 'set_task_title',
                        'arguments': {'title': 'Inspect the habitat'},
                        'summary': 'Rename the task',
                      },
                    ],
                  }),
                );
              },
            ),
          ).plan(
            context: QueryTaskActionContext(
              taskId: 'habitat',
              input: const {'title': 'Inspect orbital penguin habitat'},
              dependencies: const [],
              documents: {
                'brief': doc('brief', 'Habitat brief', 2, '# Brief'),
                // A title longer than the whole input budget.
                'huge': doc('huge', 'y' * 80000, 1, 'Short.'),
                'log': doc('log', 'Dive log', 1, 'Logged.'),
              },
            ),
            question: 'Rename this task to "Inspect the habitat".',
            conversation: [],
            cancellation: QueryCancellation(),
          );

      expect(result.items.single.toolName, 'set_task_title');
      expect(sent!['documents'], [
        {
          'id': 'brief',
          'title': 'Habitat brief',
          'version': 2,
          'text': '# Brief',
        },
      ]);
      expect(sent!['documentsOmitted'], 2);
    });

    test('records a revision with the title and base version from the '
        'context, and the model that wrote it', () async {
      final result = await planWith([
        {
          'name': 'write_document_version',
          'arguments': {
            'documentId': ' brief ',
            'markdown': '# Brief',
            'changeSummary': ' Shorter. ',
          },
          'summary': 'Shorter brief',
        },
      ]);
      expect(result.items.single.toolName, 'write_document_version');
      expect(result.items.single.args, {
        'documentId': 'brief',
        'title': 'Habitat brief',
        'baseVersionId': 'brief-v2',
        'markdown': '# Brief',
        'changeSummary': 'Shorter.',
        'modelId': 'mistral-large-4',
      });
      // What confirmation re-validates on fresh context passes the schema.
      await QueryTaskActionPlanner.validateItem(
        result.items.single,
        withDocuments,
      );
    });

    test('proposes a new document by its trimmed title, request and skill, '
        "summarised as a wake's proposal", () async {
      final result = await planWith([
        {
          'name': 'propose_document',
          'arguments': {
            'newTitle': ' Follow-up email ',
            'request': ' Thank the team for the roll-call. ',
            'skillId': ' document-skill-follow-up-email ',
          },
          'summary': 'New email',
        },
      ]);
      final item = result.items.single;
      expect(item.toolName, 'propose_document');
      expect(item.args, {
        'newTitle': 'Follow-up email',
        'request': 'Thank the team for the roll-call.',
        'skillId': 'document-skill-follow-up-email',
      });
      expect(item.humanSummary, 'Write document "Follow-up email"');
    });

    test('leaves out a skill it was not supplied: the user picks one on the '
        'proposal', () async {
      final result = await planWith([
        {
          'name': 'propose_document',
          'arguments': {
            'newTitle': 'Follow-up email',
            'request': 'Thank the team.',
            'skillId': 'made-up',
          },
          'summary': 'New email',
        },
      ]);
      expect(result.items.single.args, isNot(contains('skillId')));
    });

    test('proposes each of several documents asked for at once as its own '
        'item, in the order asked', () async {
      final result = await planWith([
        for (final title in ['Sync fix', 'Nest counter', 'Roll-call export'])
          {
            'name': 'propose_document',
            'arguments': {
              'newTitle': title,
              'request': 'A spec for $title.',
            },
            'summary': 'New prompt',
          },
      ]);

      expect(
        [for (final item in result.items) item.humanSummary],
        [
          'Write document "Sync fix"',
          'Write document "Nest counter"',
          'Write document "Roll-call export"',
        ],
      );
    });

    test('never creates a document with its write: a write with a new '
        'title is malformed', () async {
      await expectLater(
        planWith([
          {
            'name': 'write_document_version',
            'arguments': {
              'newTitle': 'Follow-up email',
              'markdown': 'Hi team,',
              'changeSummary': 'A follow-up email.',
            },
            'summary': 'New email',
          },
        ]),
        throwsFormatException,
      );
    });

    test('a proposal validates without the choices its card adds, and '
        'needs a title, a request and the documents', () async {
      await QueryTaskActionPlanner.validate('propose_document', {
        'newTitle': 'Brief',
        'request': 'Sum it up.',
        'skillId': 'document-skill-general',
        'modelId': 'm-writer',
        'sources': ['linkedTasks'],
      }, withDocuments);
      await expectLater(
        QueryTaskActionPlanner.validate('propose_document', {
          'newTitle': ' ',
          'request': 'Sum it up.',
        }, withDocuments),
        throwsFormatException,
      );
      await expectLater(
        QueryTaskActionPlanner.validate('propose_document', {
          'newTitle': 'Brief',
          'request': 'Sum it up.',
        }, context),
        throwsA(isA<QueryTaskActionTargetUnavailable>()),
      );
    });

    test('keeps the answer and drops a revision of a document whose text '
        'was not supplied', () async {
      final result = await planWith([
        {
          'name': 'write_document_version',
          'arguments': {
            'documentId': 'log',
            'markdown': 'Shorter log',
            'changeSummary': 'Shorter.',
          },
          'summary': 'Shorter log',
        },
      ]);
      expect(result.text, 'Review the draft.');
      expect(result.items, isEmpty);
    });

    test('refuses a document the task does not hold', () async {
      await expectLater(
        QueryTaskActionPlanner.validate(
          'write_document_version',
          {'documentId': 'elsewhere', 'markdown': 'x', 'changeSummary': ''},
          withDocuments,
        ),
        throwsA(isA<QueryTaskActionTargetUnavailable>()),
      );
    });

    for (final (name, args) in [
      (
        'both a document and a title',
        {
          'documentId': 'brief',
          'newTitle': 'Brief',
          'markdown': 'x',
          'changeSummary': '',
        },
      ),
      (
        'no document',
        {
          'markdown': 'x',
          'changeSummary': '',
        },
      ),
      (
        'blank text',
        {
          'documentId': 'brief',
          'markdown': '  ',
          'changeSummary': '',
        },
      ),
    ]) {
      test('rejects a proposal with $name as malformed', () async {
        await expectLater(
          QueryTaskActionPlanner.validate(
            'write_document_version',
            args,
            withDocuments,
          ),
          throwsA(
            isA<FormatException>().having(
              (e) => e,
              'kind',
              isNot(isA<QueryTaskActionTargetUnavailable>()),
            ),
          ),
        );
      });
    }

    test('history shows a document proposal without its text', () {
      const item = ChangeItem(
        toolName: 'write_document_version',
        args: {'documentId': 'brief', 'markdown': '# Brief'},
        humanSummary: '',
      );
      expect(QueryTaskActionPlanner.historyArgs(item), {'documentId': 'brief'});
      const other = ChangeItem(
        toolName: 'set_task_title',
        args: {'title': 'Feed'},
        humanSummary: '',
      );
      expect(QueryTaskActionPlanner.historyArgs(other), other.args);
    });
  });
}

/// Actions whose failure above is an out-of-scope target rather than a
/// malformed payload: the planner keeps the answer and proposes nothing.
const _targetScopeActions = {
  'update_checklist_items',
  'update_time_entry',
  'update_running_timer',
  'link_task',
};
