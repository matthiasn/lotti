import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/daily_os_next/logic/day_free_slot.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/change_set_factories.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../categories/test_utils.dart';

const _agentId = 'day_agent:dayplan-2026-06-08';
final _day = DateTime(2026, 6, 8);

JournalEvent _event(
  String id,
  String title,
  DateTime from,
  DateTime to, {
  EventStatus status = EventStatus.planned,
  EventModelConsent? consent,
}) => JournalEvent(
  data: EventData(
    title: title,
    stars: 0,
    status: status,
    modelConsent: consent,
  ),
  meta: Metadata(
    id: id,
    createdAt: from,
    updatedAt: from,
    dateFrom: from,
    dateTo: to,
  ),
);

/// A saved plan of [_day] with no blocks, whose user left [taskIds] open.
DayPlanEntity _planLeavingOpen(List<String> taskIds) => makeTestDayPlan(
  agentId: _agentId,
  planDate: _day,
  data: DayPlanData(
    planDate: _day,
    status: const DayPlanStatus.draft(),
    leftOpenTaskIds: taskIds,
  ),
);

/// A drafted [_day] the user has not saved: one block per row, those
/// `removed` taken off its card.
ChangeSetEntity _waitingDraft(
  List<({String title, String taskId, bool removed})> rows,
) => makeTestChangeSet(
  id: 'plan_draft:1',
  agentId: _agentId,
  items: [
    for (final (index, row) in rows.indexed)
      ChangeItem(
        toolName: 'add_block',
        args: {
          'title': row.title,
          'taskId': row.taskId,
          'categoryId': 'work',
          'toStart': _day.add(Duration(hours: 9 + index)).toIso8601String(),
          'toEnd': _day.add(Duration(hours: 10 + index)).toIso8601String(),
          if (row.removed) PlanItemArgs.removed: true,
        },
        humanSummary: row.title,
      ),
  ],
);

void main() {
  late MockAgentRepository repository;
  late MockJournalDb journalDb;
  late MockSettingsDb settingsDb;
  late DayAgentChatContextService service;
  final payloads = <String, AgentDomainEntity>{};

  /// A visible chat turn: a user message, or the agent's `reply_to_user`.
  AgentMessageEntity turn(
    String id,
    String text,
    int minute, {
    bool user = true,
  }) {
    payloads['p-$id'] = makeTestMessagePayload(
      id: 'p-$id',
      agentId: _agentId,
      content: {'text': text},
    );
    return makeTestMessage(
      id: id,
      agentId: _agentId,
      threadId: id,
      kind: user ? AgentMessageKind.user : AgentMessageKind.action,
      createdAt: DateTime(2026, 6, 8, 8, minute),
      contentEntryId: 'p-$id',
      toolName: user ? null : AgentConversationToolNames.replyToUser,
      runKey: user ? null : 'run-$id',
    );
  }

  setUp(() {
    payloads.clear();
    repository = MockAgentRepository();
    journalDb = MockJournalDb();
    settingsDb = MockSettingsDb();
    when(() => settingsDb.itemByKey(any())).thenAnswer((_) async => null);
    when(journalDb.getAllCategories).thenAnswer((_) async => const []);
    service = DayAgentChatContextService(
      agentRepository: repository,
      journalDb: journalDb,
      settingsDb: settingsDb,
    );
    when(() => repository.getEntity(any())).thenAnswer(
      (invocation) async => payloads[invocation.positionalArguments.first],
    );
    when(
      () => journalDb.sortedCalendarEntries(
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.basicLinksForEntryIds(any()),
    ).thenAnswer((_) async => const []);
    when(() => journalDb.getTasksDueOn(any())).thenAnswer((_) async => []);
    when(
      () => journalDb.getJournalEntitiesForIdsUnordered(any()),
    ).thenAnswer((_) async => []);
  });

  void stubMessages(List<AgentMessageEntity> messages) {
    when(
      () => repository.getEntitiesByAgentId(
        _agentId,
        type: AgentEntityTypes.agentMessage,
      ),
    ).thenAnswer((_) async => messages);
  }

  test('splits the turns this wake answers from the dialogue before them, '
      'and names who said what', () async {
    stubMessages([
      turn('m1', 'Plan the launch', 1),
      turn('m2', 'Drafted it.', 2, user: false),
      turn('m3', 'Move lunch later', 3),
    ]);

    final context = await service.load(
      agentId: _agentId,
      planDate: _day,
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const ['m3'],
      plan: null,
    );

    expect(context.pendingMessages, ['Move lunch later']);
    expect(context.dialogue.map((m) => m.text), [
      'Plan the launch',
      'Drafted it.',
    ]);
    final json = context.toJson();
    expect(json['dialogue'], [
      {'from': 'user', 'text': 'Plan the launch'},
      {'from': 'you', 'text': 'Drafted it.'},
    ]);
    expect(json['plan'], isNull);
    expect(json['planLive'], isFalse);
  });

  test("carries the user's open work into the prompt as given, and an "
      'empty list when there is none', () async {
    stubMessages(const []);
    const openTasks = [
      {'taskId': 'task-1', 'title': 'Write the report', 'estimateMinutes': 45},
    ];

    final withWork = await service.load(
      agentId: _agentId,
      planDate: _day,
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const [],
      plan: null,
      openTasks: openTasks,
    );
    final without = await service.load(
      agentId: _agentId,
      planDate: _day,
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const [],
      plan: null,
    );

    expect(withWork.toJson()['openTasks'], openTasks);
    expect(without.toJson()['openTasks'], isEmpty);
    // The day it plans, which decides what is due.
    expect(withWork.planDate, _day);
  });

  test('names the categories a new task may go in: the live, active ones '
      'the planner may touch, by name', () async {
    stubMessages(const []);
    CategoryDefinition category(
      String id,
      String name, {
      bool active = true,
      bool deleted = false,
    }) => CategoryTestUtils.createTestCategory(
      id: id,
      name: name,
      active: active,
    ).copyWith(deletedAt: deleted ? DateTime(2026, 6) : null);
    when(journalDb.getAllCategories).thenAnswer(
      (_) async => [
        category('work', 'Work'),
        category('health', 'health'),
        category('old', 'Archived', active: false),
        category('gone', 'Gone', deleted: true),
        category('other', 'Not this agent'),
      ],
    );

    Future<Object?> categoriesFor(Set<String>? allowed) async =>
        (await service.load(
          agentId: _agentId,
          planDate: _day,
          now: DateTime(2026, 6, 8, 9),
          pendingMessageIds: const [],
          plan: null,
          allowedCategoryIds: allowed,
        )).toJson()['categories'];

    expect(await categoriesFor({'work', 'health', 'old', 'gone'}), [
      {'id': 'health', 'name': 'health'},
      {'id': 'work', 'name': 'Work'},
    ]);
    // No allow-list: every live, active category.
    expect(await categoriesFor(null), hasLength(3));
  });

  group('a chat draft', () {
    const openTasks = [
      {'taskId': 'invoice', 'title': 'Send the invoice', 'estimateMinutes': 20},
      {
        'taskId': 'blocked',
        'title': 'Ship it',
        'estimateMinutes': 10,
        'blockedBy': [<String, Object?>{}],
      },
      {'taskId': 'review', 'title': 'Security review', 'estimateMinutes': 90},
      {'taskId': 'unsized', 'title': 'Groceries'},
      {'taskId': 'call', 'title': 'Client call', 'estimateMinutes': 30},
    ];
    DayChatContext context({
      List<String> pending = const ['Plan tomorrow for me.'],
      int? availableMinutes = 120,
    }) => DayChatContext(
      pendingMessages: pending,
      dialogue: [
        AgentChatMessage(
          id: 'm0',
          role: AgentChatRole.user,
          text: 'Earlier: the dentist at 16:30 is fixed.',
          createdAt: DateTime(2026, 6, 8, 8),
        ),
      ],
      appointments: [
        (
          title: 'Standup',
          start: DateTime(2026, 6, 8, 9),
          end: DateTime(2026, 6, 8, 9, 15),
        ),
      ],
      leftovers: const [],
      openTasks: openTasks,
      availableMinutes: availableMinutes,
    );
    Map<String, dynamic> draft(
      List<Map<String, Object?>> blocks, {
      String? askedFor = 'dayPlanned',
    }) => {
      'askedFor': ?askedFor,
      'blocks': [
        ...blocks,
        {'title': 'Lunch'},
      ],
    };

    test('a planned day takes none of the open work nothing makes due, '
        'however much room the day has', () {
      expect(context().fitsAvailable, isEmpty);
      expect(context(availableMinutes: null).fitsAvailable, isEmpty);
      expect(context().toJson()['fitsAvailable'], isEmpty);
    });

    test('with nothing quoted, takes no open work the user did not name', () {
      // Lunch alone is a plan; the writer keeps an empty one from a day
      // with time left, so a day with nothing due asks instead of drafting.
      expect(context().checkDraft(draft(const [])), isNull);
      expect(
        context().checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': const <Object?>[],
        }),
        // The standup is still to place, so the writer's own rule speaks.
        isNull,
      );
      expect(
        context(
          availableMinutes: 0,
        ).checkDraft({'askedFor': 'dayPlanned', 'blocks': const <Object?>[]}),
        isNull,
      );
      for (final (id, title) in [
        ('invoice', 'Send the invoice'),
        ('review', 'Security review'),
      ]) {
        expect(
          context().checkDraft(
            draft([
              {'taskId': id, 'title': title},
            ]),
          ),
          allOf(contains('"$title"'), contains('draft_day_plan')),
        );
      }
    });

    test('reads blocks sent JSON-encoded in a string, and leaves blocks it '
        'cannot read to the writer', () {
      expect(
        context().checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': '[{"taskId": "review", "title": "Security review"}]',
        }),
        contains('"Security review"'),
      );
      expect(
        context().checkDraft({'askedFor': 'dayPlanned', 'blocks': 'nope'}),
        isNull,
      );
    });

    test('refuses a draft that does not say what it answers', () {
      expect(
        context().checkDraft(
          draft([
            {'taskId': 'invoice', 'title': 'Send the invoice'},
          ], askedFor: null),
        ),
        contains('askedFor'),
      );
    });

    test('keeps a block at the time the user gave it, and reads a deadline '
        'as none', () {
      Map<String, dynamic> call(String start) => {
        'askedFor': 'dayPlanned',
        'blocks': [
          // An appointment-like block, so only its time is in question.
          {
            'title': 'Client call',
            'start': '2026-06-08T$start:00.000',
            'userTime': '13:00',
          },
          {'title': 'Lunch', 'start': '2026-06-08T12:00:00.000'},
        ],
      };

      expect(context().checkDraft(call('13:00')), isNull);
      expect(
        context().checkDraft(call('13:15')),
        allOf(contains('"Client call" (13:00)'), contains('draft_day_plan')),
      );
    });

    test('with work named, takes only what quotes the user, from any of '
        'their turns and whatever the punctuation', () {
      final named = context(
        pending: ['Send the invoice, then the client call.'],
      );

      expect(
        named.checkDraft(
          draft([
            {
              'taskId': 'invoice',
              'title': 'Send the invoice',
              'userWords': 'send the INVOICE',
            },
            {
              'taskId': 'dentist',
              'title': 'Dentist',
              'userWords': 'the dentist at 16:30',
            },
          ], askedFor: 'named'),
        ),
        isNull,
      );
      // A due task in the day's room, quoted or not, is refused.
      final refusal = named.checkDraft(
        draft([
          {
            'taskId': 'invoice',
            'title': 'Send the invoice',
            'userWords': 'send the invoice',
          },
          {'taskId': 'call', 'title': 'Client call'},
          {
            'taskId': 'review',
            'title': 'Security review',
            'userWords': 'the security review',
          },
        ], askedFor: 'named'),
      );
      expect(refusal, contains('"Client call"'));
      // Words the user said that do not name the task carry nothing in.
      expect(
        named.checkDraft(
          draft([
            {
              'taskId': 'review',
              'title': 'Plan tomorrow',
              'userWords': 'then the',
            },
          ], askedFor: 'named'),
        ),
        contains('"Plan tomorrow"'),
      );
      expect(refusal, contains('"Security review"'));
      expect(refusal, isNot(contains('"Send the invoice"')));
    });
  });

  group('due work', () {
    const openTasks = [
      {
        'taskId': 'taxes',
        'title': 'File the tax return',
        'due': '2026-06-08T00:00:00.000',
        'estimateMinutes': 60,
      },
      {
        'taskId': 'permit',
        'title': 'Renew the parking permit',
        'due': '2026-06-01T00:00:00.000',
      },
      {
        'taskId': 'stuck',
        'title': 'Sign the lease',
        'due': '2026-06-08T00:00:00.000',
        'estimateMinutes': 15,
        'blockedBy': [<String, Object?>{}],
      },
      {
        'taskId': 'later',
        'title': 'Book the flights',
        'due': '2026-06-09T00:00:00.000',
        'estimateMinutes': 20,
      },
      {'taskId': 'call', 'title': 'Client call', 'estimateMinutes': 30},
    ];
    DayChatContext context({
      List<String> pending = const ['Plan the day for me.'],
      int? availableMinutes = 120,
      DateTime? planDate,
      DayPlanEntity? plan,
      ChangeSetEntity? waiting,
    }) => DayChatContext(
      plan: plan,
      draft: waiting,
      pendingMessages: pending,
      dialogue: const [],
      appointments: const [],
      leftovers: const [],
      openTasks: openTasks,
      availableMinutes: availableMinutes,
      planDate: planDate ?? DateTime(2026, 6, 8),
    );
    Map<String, dynamic> draft(
      List<Map<String, Object?>> blocks, {
      String askedFor = 'dayPlanned',
    }) => {'askedFor': askedFor, 'blocks': blocks};

    test('is what falls due on the day, blocked or not — never what fell '
        'due before it', () {
      expect(
        [for (final task in context().dueTasks) task['taskId']],
        ['taxes', 'stuck'],
      );
      expect(context().toJson()['dueTasks'], ['taxes', 'stuck']);
      // A day later only the flights are due: the tax return is overdue.
      expect(
        [
          for (final task in context(planDate: DateTime(2026, 6, 9)).dueTasks)
            task['taskId'],
        ],
        ['later'],
      );
    });

    test('is all a planned day holds: the overdue permit, the flights due '
        'tomorrow and the undated call stay out, however much room', () {
      expect(context(availableMinutes: 600).fitsAvailable, ['taxes']);
      // Due work stays in even when the day cannot hold it.
      expect(context(availableMinutes: 45).fitsAvailable, ['taxes']);
    });

    test('goes in a named plan without being asked for', () {
      expect(
        context(pending: const ['Put the client call at 2.']).checkDraft(
          draft(askedFor: 'named', [
            {
              'taskId': 'call',
              'title': 'Client call',
              'userWords': 'client call',
            },
            {'taskId': 'taxes', 'title': 'File the tax return'},
          ]),
        ),
        isNull,
      );
    });

    test('left out, the planner is asked for it — unless the draft says it '
        'is meant, in whatever words the user said so', () {
      expect(context().checkDraft(draft(const [])), isNull);
      expect(
        context(
          pending: const ['Leave the rest open.'],
        ).missingDueWork({...draft(const []), 'dueLeftOpen': true}),
        isNull,
      );
      expect(
        context().missingDueWork({'askedFor': 'dayPlanned', 'blocks': 'nope'}),
        isNull,
      );
      expect(
        context().missingDueWork(
          draft([
            {'taskId': 'taxes', 'title': 'File the tax return'},
          ]),
        ),
        isNull,
      );
      final refusal = context().missingDueWork(draft(const []));
      expect(refusal, contains('"File the tax return"'));
      expect(refusal, contains('$dueTaskDefaultMinutes minutes'));
      // The blocked one is not asked for, nor the overdue one.
      expect(refusal, isNot(contains('Sign the lease')));
      expect(refusal, isNot(contains('parking permit')));
    });

    test('overdue work goes in only when the user names it', () {
      final permit = {'taskId': 'permit', 'title': 'Renew the parking permit'};
      final taxes = {'taskId': 'taxes', 'title': 'File the tax return'};
      expect(
        context().checkDraft(draft([taxes, permit])),
        contains('"Renew the parking permit"'),
      );
      expect(
        context(pending: const ['Also renew the parking permit.']).checkDraft(
          draft(askedFor: 'named', [
            taxes,
            {...permit, 'userWords': 'renew the parking permit'},
          ]),
        ),
        isNull,
      );
    });

    test('a day whose only due work is blocked asks instead of drafting '
        'nothing', () {
      final blocked = DayChatContext(
        pendingMessages: const ['Plan my day.'],
        dialogue: const [],
        appointments: const [],
        leftovers: const [],
        openTasks: [
          for (final task in openTasks)
            if (task['taskId'] == 'stuck') task,
        ],
        availableMinutes: 120,
        planDate: DateTime(2026, 6, 8),
      );
      expect(blocked.dueTasks, isNotEmpty);
      expect(
        blocked.checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': const <Object?>[],
        }),
        allOf(contains('what blocks'), contains('reply_to_user')),
      );
      // A planned day takes only what fits: the blocked task stays out.
      expect(
        blocked.checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': [
            {'taskId': 'stuck', 'title': 'Sign the lease'},
          ],
        }),
        contains('"Sign the lease"'),
      );
    });

    test('a day with nothing due and no appointment asks instead of '
        'drafting', () {
      final empty = DayChatContext(
        pendingMessages: const ['Plan my day.'],
        dialogue: const [],
        appointments: const [],
        leftovers: const [],
        availableMinutes: 120,
        planDate: DateTime(2026, 6, 8),
      );
      expect(
        empty.checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': const <Object?>[],
        }),
        allOf(contains('no unblocked work is due'), contains('reply_to_user')),
      );
    });

    test('a day with nothing due but an appointment is not told to draft '
        'nothing', () {
      final withDentist = DayChatContext(
        pendingMessages: const ['Plan my day.'],
        dialogue: const [],
        appointments: [
          (
            title: 'Dentist',
            start: DateTime(2026, 6, 8, 10),
            end: DateTime(2026, 6, 8, 11),
          ),
        ],
        leftovers: const [],
        availableMinutes: 120,
        planDate: DateTime(2026, 6, 8),
      );
      expect(
        withDentist.checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': const <Object?>[],
        }),
        isNot(contains('nothing to draft')),
      );
      expect(
        withDentist.checkDraft({
          'askedFor': 'dayPlanned',
          'blocks': [
            {'title': 'Dentist', 'start': '2026-06-08T10:00:00.000'},
          ],
        }),
        isNull,
      );
    });

    test('what the user left out of the day — on the saved plan or off a '
        'waiting card — is not due work any more', () {
      final plan = _planLeavingOpen(const ['taxes']);
      final leftOpen = context(plan: plan);
      expect(leftOpen.toJson()['dueTasks'], ['stuck']);
      expect(leftOpen.toJson()['leftOut'], ['taxes']);
      expect(leftOpen.missingDueWork(draft(const [])), isNull);
      // Named, it goes in again: the user's words carry it.
      expect(
        withClock(
          Clock.fixed(DateTime(2026, 6, 7, 20)),
          () =>
              context(
                plan: plan,
                pending: const ['Fit the tax return in after all.'],
              ).checkDraft(
                draft(askedFor: 'named', [
                  {
                    'taskId': 'taxes',
                    'title': 'File the tax return',
                    'userWords': 'the tax return',
                  },
                ]),
              ),
        ),
        isNull,
      );

      final waiting = _waitingDraft([
        (title: 'File the tax return', taskId: 'taxes', removed: true),
        (title: 'Client call', taskId: 'call', removed: false),
      ]);
      final json = context(waiting: waiting).toJson();
      expect(json['dueTasks'], ['stuck']);
      final unsaved = json['unsavedDraft']! as Map<String, Object?>;
      expect(unsaved['userTookOff'], ['File the tax return']);
      expect(
        [for (final b in unsaved['blocks']! as List) (b as Map)['title']],
        ['Client call'],
      );
      expect(context().toJson().keys, isNot(contains('unsavedDraft')));
    });

    test('a long overdue backlog stays out of the planned day: only what is '
        'due on it is planned, and a draft pulling the backlog forward is '
        'refused', () {
      // The reported day: 21 blocks of 45 minutes made 15h 45m against an
      // 8h day. Twenty of them had fallen due on earlier days.
      final backlog = [
        for (var i = 0; i < 20; i++)
          {
            'taskId': 'old-$i',
            'title': 'Backlog chore $i',
            'due': DateTime(2026, 5, 10 + i).toIso8601String(),
            'estimateMinutes': 45,
          },
      ];
      const today = {
        'taskId': 'today',
        'title': 'Call the accountant',
        'due': '2026-06-08T10:00:00.000',
        'estimateMinutes': 45,
      };
      final day = DayChatContext(
        pendingMessages: const ['No fixed appointments, plan my day'],
        dialogue: const [],
        appointments: const [],
        leftovers: const [],
        openTasks: [...backlog, today],
        availableMinutes: 480,
        planDate: DateTime(2026, 6, 8),
      );

      expect([for (final task in day.dueTasks) task['taskId']], ['today']);
      expect(day.fitsAvailable, ['today']);
      expect(day.toJson()['dueTasks'], ['today']);
      expect(
        day.checkDraft(
          draft([
            {'taskId': 'today', 'title': 'Call the accountant'},
          ]),
        ),
        isNull,
      );
      final refusal = day.checkDraft(
        draft([
          {'taskId': 'today', 'title': 'Call the accountant'},
          for (final task in backlog)
            {'taskId': task['taskId'], 'title': task['title']},
        ]),
      );
      expect(refusal, contains('"Backlog chore 0"'));
      expect(refusal, contains('"Backlog chore 19"'));
    });

    test('a day with no time left to plan asks nothing of it', () {
      // A closed day reports 0 minutes; its plan must stay empty.
      for (final minutes in [null, 0]) {
        final closed = context(availableMinutes: minutes);
        expect(closed.checkDraft(draft(const [])), isNull, reason: '$minutes');
        expect(closed.fitsAvailable, isEmpty, reason: '$minutes');
      }
    });
  });

  test('carries the name to address the user by, and none when it is '
      'blank or unset', () async {
    stubMessages(const []);
    Future<Object?> nameFor(String? stored) async {
      when(
        () => settingsDb.itemByKey(dailyOsUserNameSettingsKey),
      ).thenAnswer((_) async => stored);
      final context = await service.load(
        agentId: _agentId,
        planDate: _day,
        now: DateTime(2026, 6, 8, 9),
        pendingMessageIds: const [],
        plan: null,
      );
      return context.toJson()['preferredName'];
    }

    expect(await nameFor('  Aurora '), 'Aurora');
    expect(await nameFor('   '), isNull);
    expect(await nameFor(null), isNull);
  });

  test("keeps the day's appointments that still happen, by start", () async {
    stubMessages(const []);
    when(
      () => journalDb.sortedCalendarEntries(
        rangeStart: _day,
        rangeEnd: DateTime(2026, 6, 9),
      ),
    ).thenAnswer(
      (_) async => [
        _event(
          'late',
          'Review',
          DateTime(2026, 6, 8, 15),
          DateTime(2026, 6, 8, 16),
        ),
        _event(
          'early',
          'Standup',
          DateTime(2026, 6, 8, 9),
          DateTime(2026, 6, 8, 9, 15),
        ),
        _event(
          'off',
          'Cancelled sync',
          DateTime(2026, 6, 8, 11),
          DateTime(2026, 6, 8, 12),
          status: EventStatus.cancelled,
        ),
        // Waits for the user's yes.
        _event(
          'held',
          'Picked moment',
          DateTime(2026, 6, 8, 13),
          DateTime(2026, 6, 8, 14),
          consent: EventModelConsent.asked,
        ),
        // A point in time, not an appointment that takes room.
        _event(
          'dot',
          'Reminder',
          DateTime(2026, 6, 8, 10),
          DateTime(2026, 6, 8, 10),
        ),
      ],
    );

    final context = await service.load(
      agentId: _agentId,
      planDate: _day,
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const [],
      plan: null,
    );

    expect(context.appointments.map((a) => a.title), ['Standup', 'Review']);
    expect(
      (context.toJson()['appointments']! as List).first,
      {
        'title': 'Standup',
        'start': DateTime(2026, 6, 8, 9).toIso8601String(),
        'end': DateTime(2026, 6, 8, 9, 15).toIso8601String(),
      },
    );
  });

  test('carries what yesterday left open, but nothing for a day whose eve '
      'has not begun', () async {
    stubMessages(const []);
    final fishFeeder = Task(
      meta: Metadata(
        id: 't1',
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
        dateFrom: DateTime(2026, 6),
        dateTo: DateTime(2026, 6),
      ),
      data: TaskData(
        status: TaskStatus.open(
          id: 't1-open',
          createdAt: DateTime(2026, 6),
          utcOffset: 0,
        ),
        title: 'Fish feeder',
        statusHistory: const <TaskStatus>[],
        dateFrom: DateTime(2026, 6),
        dateTo: DateTime(2026, 6),
        due: DateTime(2026, 6, 7),
      ),
    );
    when(
      () => journalDb.getTasksDueOn(DateTime(2026, 6, 7)),
    ).thenAnswer((_) async => [fishFeeder]);
    when(
      () => journalDb.getJournalEntitiesForIdsUnordered(any()),
    ).thenAnswer((_) async => [fishFeeder]);

    final today = await service.load(
      agentId: _agentId,
      planDate: _day,
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const [],
      plan: null,
    );
    expect(today.toJson()['leftovers'], [
      {'taskId': 't1', 'title': 'Fish feeder'},
    ]);

    final dayAfterTomorrow = await service.load(
      agentId: _agentId,
      planDate: DateTime(2026, 6, 10),
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const [],
      plan: null,
    );
    expect(dayAfterTomorrow.leftovers, isEmpty);
    verifyNever(() => journalDb.getTasksDueOn(DateTime(2026, 6, 9)));
  });

  test('a plan whose day has begun is live, lists its blocks, and refuses '
      'a redraft', () async {
    stubMessages(const []);
    final plan = makeTestDayPlan(
      dayId: 'dayplan-2026-06-08',
      planDate: _day,
      scheduledMinutes: 90,
      data: DayPlanData(
        planDate: _day,
        status: const DayPlanStatus.draft(),
        plannedBlocks: [
          PlannedBlock(
            id: 'b1',
            categoryId: 'c',
            title: 'Fish feeder',
            taskId: 't1',
            startTime: DateTime(2026, 6, 8, 14, 30),
            endTime: DateTime(2026, 6, 8, 16),
          ),
          PlannedBlock(
            id: 'b2',
            categoryId: 'c',
            title: 'Ice walk',
            eventId: 'e1',
            startTime: DateTime(2026, 6, 8, 17),
            endTime: DateTime(2026, 6, 8, 18),
          ),
        ],
      ),
    );

    final context = await service.load(
      agentId: _agentId,
      planDate: _day,
      now: DateTime(2026, 6, 8, 9),
      pendingMessageIds: const [],
      plan: plan,
    );

    expect(context.planLive, isTrue);
    expect(
      context.checkDraft({
        'askedFor': 'dayPlanned',
        'blocks': const <Object>[],
      }),
      allOf(contains('planLive'), contains('propose_plan_diff')),
    );
    final json = context.toJson();
    expect(json['planLive'], isTrue);
    expect(json['plan'], {
      'planId': plan.id,
      'capacityMinutes': 480,
      'scheduledMinutes': 90,
      'blocks': [
        {
          'id': 'b1',
          'title': 'Fish feeder',
          'taskId': 't1',
          'start': DateTime(2026, 6, 8, 14, 30).toIso8601String(),
          'end': DateTime(2026, 6, 8, 16).toIso8601String(),
          'type': PlannedBlockType.ai.name,
          'state': PlannedBlockState.drafted.name,
        },
        {
          'id': 'b2',
          'title': 'Ice walk',
          'taskId': null,
          'eventId': 'e1',
          'start': DateTime(2026, 6, 8, 17).toIso8601String(),
          'end': DateTime(2026, 6, 8, 18).toIso8601String(),
          'type': PlannedBlockType.ai.name,
          'state': PlannedBlockState.drafted.name,
        },
      ],
    });
  });

  group('work whose time went by', () {
    PlannedBlock block(String taskId, int start, int end) => PlannedBlock(
      id: 'b-$taskId-$start',
      categoryId: 'c',
      title: 'Planned $taskId',
      taskId: taskId,
      startTime: DateTime(2026, 6, 8, start),
      endTime: DateTime(2026, 6, 8, end),
    );
    Task task(String id, {bool done = false}) => TestTaskFactory.create(
      id: id,
      categoryId: 'work',
      title: 'Task $id',
      status: done
          ? TaskStatus.done(id: 's', createdAt: _day, utcOffset: 0)
          : TaskStatus.open(id: 's', createdAt: _day, utcOffset: 0),
    );

    Future<DayChatContext> load({DateTime? now, Set<String>? allowed}) {
      stubMessages(const []);
      final entry = JournalEntity.journalEntry(
        meta: Metadata(
          id: 'recorded',
          createdAt: _day,
          updatedAt: _day,
          dateFrom: DateTime(2026, 6, 8, 9),
          dateTo: DateTime(2026, 6, 8, 10),
        ),
      );
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [entry]);
      when(() => journalDb.basicLinksForEntryIds(any())).thenAnswer(
        (_) async => [
          EntryLink.basic(
            id: 'l',
            fromId: 'worked',
            toId: 'recorded',
            createdAt: _day,
            updatedAt: _day,
            vectorClock: null,
          ),
        ],
      );
      final tasks = {
        'worked': task('worked'),
        'open': task('open'),
        'done': task('done', done: true),
        'later': task('later'),
      };
      when(
        () => journalDb.getJournalEntitiesForIdsUnordered(any()),
      ).thenAnswer(
        (invocation) async => [
          for (final id in invocation.positionalArguments.single as Set<String>)
            ?tasks[id],
        ],
      );
      return service.load(
        agentId: _agentId,
        planDate: _day,
        now: now ?? DateTime(2026, 6, 8, 15),
        pendingMessageIds: const [],
        allowedCategoryIds: allowed,
        plan: makeTestDayPlan(
          dayId: 'dayplan-2026-06-08',
          planDate: _day,
          data: DayPlanData(
            planDate: _day,
            status: const DayPlanStatus.draft(),
            plannedBlocks: [
              block('worked', 9, 10),
              block('open', 10, 11),
              block('done', 11, 12),
              block('gone', 12, 13),
              block('later', 16, 17),
            ],
          ),
        ),
      );
    }

    test(
      'names the open tasks nothing was recorded on, by live title',
      () async {
        expect((await load()).toJson()['missedTasks'], [
          {'taskId': 'open', 'title': 'Task open'},
        ]);
      },
    );

    test('keeps back a task that moved out of the categories the planner may '
        'see', () async {
      expect(
        (await load(allowed: {'work'})).toJson()['missedTasks'],
        [
          {'taskId': 'open', 'title': 'Task open'},
        ],
      );
      expect(
        (await load(allowed: {'elsewhere'})).toJson()['missedTasks'],
        isEmpty,
      );
    });

    test('is asked of today only', () async {
      for (final now in [DateTime(2026, 6, 7, 21), DateTime(2026, 6, 9, 9)]) {
        expect((await load(now: now)).toJson()['missedTasks'], isEmpty);
      }
    });
  });

  group('goals that are behind', () {
    final step = TestTaskFactory.create(
      id: 'step',
      categoryId: 'work',
      title: 'Order the ice',
    );
    final goals = <DayGoalBehind>[
      (
        goalId: 'goal-fit',
        title: 'Fit for the ice',
        count: (done: 1, target: 3, window: const GoalWindow.calendarWeek()),
        item: 'Stretch',
        task: null,
      ),
      (
        goalId: 'goal-colony',
        title: 'Move the colony',
        count: null,
        item: step.data.title,
        task: step.copyWith(
          data: step.data.copyWith(estimate: const Duration(minutes: 45)),
        ),
      ),
    ];

    Future<Object?> load({DateTime? now, Set<String>? allowed}) async {
      stubMessages(const []);
      final context =
          await DayAgentChatContextService(
            agentRepository: repository,
            journalDb: journalDb,
            settingsDb: settingsDb,
            goalsBehind: () => goals,
          ).load(
            agentId: _agentId,
            planDate: _day,
            now: now ?? DateTime(2026, 6, 8, 15),
            pendingMessageIds: const [],
            allowedCategoryIds: allowed,
            plan: null,
          );
      return context.toJson()['goalsBehind'];
    }

    const fit = {
      'goal': 'Fit for the ice',
      'count': {'done': 1, 'target': 3, 'periodDays': 7},
      'habit': 'Stretch',
    };

    test('leave out an estimate of zero, which the offer does not go by', () {
      final (:goalId, :title, :count, :item, :task) = goals.last;
      final context = DayChatContext(
        pendingMessages: const [],
        dialogue: const [],
        appointments: const [],
        leftovers: const [],
        goalsBehind: [
          (
            goalId: goalId,
            title: title,
            count: count,
            item: item,
            task: task!.copyWith(
              data: task.data.copyWith(estimate: Duration.zero),
            ),
          ),
        ],
      );
      expect(context.toJson()['goalsBehind'], [
        {
          'goal': 'Move the colony',
          'nextStep': {'taskId': 'step', 'title': 'Order the ice'},
        },
      ]);
    });

    test(
      'are told by title, count and what to do next, nothing more',
      () async {
        expect(await load(), [
          fit,
          {
            'goal': 'Move the colony',
            'nextStep': {
              'taskId': 'step',
              'title': 'Order the ice',
              'estimateMinutes': 45,
            },
          },
        ]);
      },
    );

    test('are told for today only', () async {
      expect(await load(now: DateTime(2026, 6, 7, 21)), isEmpty);
      expect(await load(now: DateTime(2026, 6, 9, 9)), isEmpty);
    });

    test('keep back one whose task the planner may not see', () async {
      expect(await load(allowed: {'elsewhere'}), [fit]);
    });
  });

  group('checkLeaving', () {
    PlannedBlock block(
      String id,
      int start,
      int end, {
      PlannedBlockType type = PlannedBlockType.ai,
      PlannedBlockState state = PlannedBlockState.drafted,
    }) => PlannedBlock(
      id: id,
      categoryId: 'c',
      title: id,
      startTime: DateTime(2026, 6, 8, start),
      endTime: DateTime(2026, 6, 8, end),
      type: type,
      state: state,
    );
    final leaving = block('leaving', 18, 24, type: PlannedBlockType.buffer);
    DayChatContext context(List<PlannedBlock> blocks) => DayChatContext(
      pendingMessages: const ['Move it'],
      dialogue: const [],
      appointments: const [],
      leftovers: const [],
      plan: makeTestDayPlan(
        dayId: 'dayplan-2026-06-08',
        planDate: _day,
        data: DayPlanData(
          planDate: _day,
          status: const DayPlanStatus.draft(),
          plannedBlocks: blocks,
        ),
      ),
    );
    String at(int hour) => DateTime(2026, 6, 8, hour).toIso8601String();
    String? diff(List<PlannedBlock> plan, List<Map<String, Object?>> changes) =>
        context(plan).checkLeaving(DayAgentToolNames.proposePlanDiff, {
          'changes': changes,
        });
    Map<String, Object?> move(String id, int start, int end) => {
      'action': 'moved',
      'blockId': id,
      'to': {'start': at(start), 'end': at(end)},
    };
    Map<String, Object?> leave(int hour) => {
      'action': 'added',
      'to': {
        'title': 'Leaving',
        'start': at(hour),
        'end': DateTime(2026, 6, 8, 23, 59).toIso8601String(),
        'type': 'buffer',
      },
    };

    test('refuses work moved past the time the plan holds, and lets work '
        'before it pass', () {
      final plan = [block('walk', 9, 10), leaving];
      expect(
        diff(plan, [move('walk', 19, 20)]),
        allOf(contains('18:00'), contains('"walk"')),
      );
      expect(diff(plan, [move('walk', 16, 17)]), isNull);
    });

    test('a new leaving time asks about the work already past it', () {
      final plan = [block('early', 9, 10), block('late', 19, 20)];
      final refusal = diff(plan, [leave(18)]);
      expect(refusal, contains('"late"'));
      expect(refusal, isNot(contains('"early"')));
      // Moved or dropped in the same call, nothing is left to ask.
      expect(diff(plan, [leave(18), move('late', 11, 12)]), isNull);
      expect(
        diff(plan, [
          leave(18),
          {'action': 'dropped', 'blockId': 'late'},
        ]),
        isNull,
      );
    });

    test('of two leaving times the earlier one counts', () {
      expect(
        diff(
          [
            block('late', 21, 24, type: PlannedBlockType.buffer),
            leaving,
          ],
          [
            {
              'action': 'added',
              'to': {'title': 'Walk', 'start': at(19), 'end': at(20)},
            },
          ],
        ),
        allOf(contains('18:00'), contains('"Walk"')),
      );
    });

    test('does not blame a call for late work it leaves alone', () {
      expect(
        diff(
          [block('walk', 9, 10), block('late', 19, 20), leaving],
          [move('walk', 11, 12)],
        ),
        isNull,
      );
    });

    test('a draft may not forget the leaving time', () {
      String? draft(List<Map<String, Object?>> blocks) =>
          context([leaving]).checkLeaving(DayAgentToolNames.draftDayPlan, {
            'blocks': blocks,
          });
      final work = {'title': 'Feed', 'start': at(9), 'end': at(10)};
      expect(draft([work]), allOf(contains('18:00'), contains('forgets')));
      expect(draft([work, leave(18)['to']! as Map<String, Object?>]), isNull);
      expect(
        context(const []).checkLeaving(DayAgentToolNames.draftDayPlan, {
          'blocks': [work],
        }),
        isNull,
      );
    });

    test('an addition is a new block even under the id of the leaving one', () {
      expect(
        diff(
          [leaving],
          [
            {
              'action': 'added',
              'blockId': 'leaving',
              'to': {
                'title': 'Walk',
                'start': at(19),
                'end': at(20),
                'type': 'ai',
              },
            },
          ],
        ),
        contains('"Walk"'),
      );
    });

    test('work a draft keeps as dropped does not run late', () {
      expect(
        context([leaving]).checkLeaving(DayAgentToolNames.draftDayPlan, {
          'blocks': [
            leave(18)['to'],
            {
              'title': 'Walk',
              'start': at(19),
              'end': at(20),
              'state': 'dropped',
            },
          ],
        }),
        isNull,
      );
    });

    test('a leaving time in the unsaved draft counts until its row is taken '
        'off', () {
      DayChatContext waiting({bool removed = false}) => DayChatContext(
        pendingMessages: const ['And lunch'],
        dialogue: const [],
        appointments: const [],
        leftovers: const [],
        draft: makeTestChangeSet(
          id: 'plan_draft:1',
          items: [
            ChangeItem(
              toolName: 'add_block',
              humanSummary: 'Leaving',
              args: {
                'title': 'Leaving',
                'categoryId': 'c',
                'toStart': at(18),
                'toEnd': at(24),
                'type': 'buffer',
                if (removed) PlanItemArgs.removed: true,
              },
            ),
          ],
        ),
      );
      const forgets = {'blocks': <Object?>[]};
      expect(waiting().toJson()['leaveAt'], at(18));
      expect(
        waiting().checkLeaving(DayAgentToolNames.draftDayPlan, forgets),
        contains('leaves at 18:00'),
      );
      expect(waiting(removed: true).leaveAt, isNull);
      expect(
        waiting(
          removed: true,
        ).checkLeaving(DayAgentToolNames.draftDayPlan, forgets),
        isNull,
      );
    });

    test('leaves a call it cannot read to the writer', () {
      expect(
        context([leaving]).checkLeaving(DayAgentToolNames.proposePlanDiff, {
          'changes': 'nope',
        }),
        isNull,
      );
      expect(
        diff(
          [leaving],
          [
            {'action': 'moved', 'to': 'soon'},
          ],
        ),
        isNull,
      );
    });

    test('the prompt reads the leaving time from the plan', () {
      expect(context([leaving]).toJson()['leaveAt'], at(18));
      expect(
        context([block('walk', 9, 10)]).toJson().containsKey('leaveAt'),
        isFalse,
      );
    });
  });

  group('planLive before the plan day', () {
    DayPlanEntity planFor(DayPlanStatus status) => makeTestDayPlan(
      dayId: 'dayplan-2026-06-08',
      planDate: _day,
      data: DayPlanData(planDate: _day, status: status),
    );

    Future<DayChatContext> loadEve(DayPlanEntity plan) {
      stubMessages(const []);
      return service.load(
        agentId: _agentId,
        planDate: _day,
        now: DateTime(2026, 6, 7, 21),
        pendingMessageIds: const [],
        plan: plan,
      );
    }

    test('a drafted plan for a day still ahead is not live and may be '
        'redrafted', () async {
      final context = await loadEve(planFor(const DayPlanStatus.draft()));

      expect(context.planLive, isFalse);
      expect(
        withClock(
          Clock.fixed(DateTime(2026, 6, 7, 21, 1)),
          () => context.checkDraft({
            'askedFor': 'dayPlanned',
            'blocks': const <Object>[],
          }),
        ),
        isNot(contains('planLive')),
      );
    });

    test('a wake that loaded the plan before midnight cannot redraft it '
        'after, once its day has begun', () async {
      final context = await loadEve(planFor(const DayPlanStatus.draft()));

      expect(context.planLive, isFalse);
      expect(
        withClock(
          Clock.fixed(DateTime(2026, 6, 8, 0, 0, 30)),
          () => context.checkDraft({
            'askedFor': 'dayPlanned',
            'blocks': const <Object>[],
          }),
        ),
        allOf(contains('planLive'), contains('propose_plan_diff')),
      );
    });

    test('a plan committed before sign-off was removed stays live', () async {
      final context = await loadEve(
        planFor(DayPlanStatus.committed(committedAt: DateTime(2026, 6, 7, 20))),
      );

      expect(context.planLive, isTrue);
    });
  });
}
