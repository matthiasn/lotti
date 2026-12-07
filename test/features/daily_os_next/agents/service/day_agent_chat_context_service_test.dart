import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_shutdown_service.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/entity_factories.dart';

const _agentId = 'day_agent:dayplan-2026-06-08';
final _day = DateTime(2026, 6, 8);

JournalEvent _event(
  String id,
  String title,
  DateTime from,
  DateTime to, {
  EventStatus status = EventStatus.planned,
}) => JournalEvent(
  data: EventData(title: title, stars: 0, status: status),
  meta: Metadata(
    id: id,
    createdAt: from,
    updatedAt: from,
    dateFrom: from,
    dateTo: to,
  ),
);

ShutdownDay _shutdown(List<CarryoverItem> carryover) => (
  completed: const [],
  carryover: carryover,
  metrics: const ShutdownMetrics(
    focusMinutes: 0,
    flowSessions: 0,
    contextSwitches: 0,
    contextSwitchesWeekAvg: 0,
    energyScore: 0,
    energyDeltaVsWeek: 0,
  ),
);

void main() {
  late MockAgentRepository repository;
  late MockJournalDb journalDb;
  late MockSettingsDb settingsDb;
  late MockDayAgentShutdownService shutdown;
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
    shutdown = MockDayAgentShutdownService();
    service = DayAgentChatContextService(
      agentRepository: repository,
      journalDb: journalDb,
      settingsDb: settingsDb,
      shutdownService: shutdown,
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
    when(() => shutdown.shutdownDay(any())).thenAnswer(
      (_) async => _shutdown(const []),
    );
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
    expect(json['planCommitted'], isFalse);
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
    when(() => shutdown.shutdownDay(DateTime(2026, 6, 7))).thenAnswer(
      (_) async => _shutdown([
        CarryoverItem(
          taskId: 't1',
          title: 'Fish feeder',
          category: const DayAgentCategory(
            id: 'c',
            name: 'C',
            colorHex: '000000',
          ),
          loggedMinutes: 40,
          suggestedDate: _day,
        ),
      ]),
    );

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
    verifyNever(() => shutdown.shutdownDay(DateTime(2026, 6, 9)));
  });

  test('a committed plan says so and lists its blocks', () async {
    stubMessages(const []);
    final plan = makeTestDayPlan(
      dayId: 'dayplan-2026-06-08',
      planDate: _day,
      scheduledMinutes: 90,
      data: DayPlanData(
        planDate: _day,
        status: DayPlanStatus.committed(committedAt: DateTime(2026, 6, 8, 8)),
        plannedBlocks: [
          PlannedBlock(
            id: 'b1',
            categoryId: 'c',
            title: 'Fish feeder',
            taskId: 't1',
            startTime: DateTime(2026, 6, 8, 14, 30),
            endTime: DateTime(2026, 6, 8, 16),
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

    expect(context.planCommitted, isTrue);
    final json = context.toJson();
    expect(json['planCommitted'], isTrue);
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
      ],
    });
  });
}
