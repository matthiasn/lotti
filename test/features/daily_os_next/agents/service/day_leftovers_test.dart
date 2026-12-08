import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_leftovers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/entity_factories.dart';

final _day = DateTime(2026, 10, 3);
const _planId = 'day_agent_plan:dayplan-2026-10-03';

TaskStatus _openAt(String id, DateTime at) =>
    TaskStatus.open(id: id, createdAt: at, utcOffset: 0);
TaskStatus _doneAt(String id, DateTime at) =>
    TaskStatus.done(id: id, createdAt: at, utcOffset: 0);

Task _task(
  String id,
  String title, {
  TaskStatus? status,
  List<TaskStatus> history = const [],
  DateTime? due,
}) {
  final open = _openAt('$id-open', DateTime(2026, 9));
  return Task(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2026, 9),
      updatedAt: DateTime(2026, 9),
      dateFrom: DateTime(2026, 9),
      dateTo: DateTime(2026, 9),
    ),
    data: TaskData(
      status: status ?? open,
      title: title,
      statusHistory: [open, ...history],
      dateFrom: DateTime(2026, 9),
      dateTo: DateTime(2026, 9),
      due: due,
    ),
  );
}

PlannedBlock _block(
  String id,
  int hour, {
  String? taskId,
  PlannedBlockState state = PlannedBlockState.drafted,
}) => PlannedBlock(
  id: id,
  categoryId: 'c',
  title: id,
  taskId: taskId,
  startTime: DateTime(2026, 10, 3, hour),
  endTime: DateTime(2026, 10, 3, hour + 1),
  state: state,
);

void main() {
  late MockAgentRepository repository;
  late MockJournalDb journalDb;

  final invoices = _task('invoices', 'Pay invoices', due: _day);
  final docs = _task('docs', 'Write docs');
  final call = _task('call', 'Call the bank', due: _day);
  final dropped = _task('dropped', 'Dropped work');
  final closed = _task(
    'closed',
    'Closed work',
    status: _doneAt('closed-done', DateTime(2026, 10, 4, 9)),
  );
  final moved = _task('moved', 'Moved work', due: DateTime(2026, 10, 5));

  void stubDay({
    List<PlannedBlock>? blocks,
    List<Task> due = const [],
    List<Task> tasks = const [],
  }) {
    when(() => repository.getEntity(_planId)).thenAnswer(
      (_) async => blocks == null
          ? null
          : makeTestDayPlan(
              dayId: 'dayplan-2026-10-03',
              planDate: _day,
              data: DayPlanData(
                planDate: _day,
                status: const DayPlanStatus.draft(),
                plannedBlocks: blocks,
              ),
            ),
    );
    when(() => journalDb.getTasksDueOn(_day)).thenAnswer((_) async => due);
    when(
      () => journalDb.getJournalEntitiesForIdsUnordered(any()),
    ).thenAnswer((invocation) async {
      final ids = invocation.positionalArguments.first as Set<String>;
      return [
        for (final task in [...tasks, ...due])
          if (ids.contains(task.meta.id)) task,
      ];
    });
  }

  Future<List<String>> leftovers() async => [
    for (final item in await dayLeftovers(
      agentRepository: repository,
      journalDb: journalDb,
      day: DateTime(2026, 10, 3, 19),
    ))
      item.taskId,
  ];

  setUp(() {
    repository = MockAgentRepository();
    journalDb = MockJournalDb();
  });

  test('plan order first, then the due tasks by title; dropped, closed, '
      'moved and untasked blocks stay out', () async {
    stubDay(
      blocks: [
        _block('b-docs', 13, taskId: 'docs'),
        _block('b-invoices', 9, taskId: 'invoices'),
        _block(
          'b-dropped',
          10,
          taskId: 'dropped',
          state: PlannedBlockState.dropped,
        ),
        _block('b-closed', 11, taskId: 'closed'),
        _block('b-moved', 12, taskId: 'moved'),
        _block('b-lunch', 14),
      ],
      due: [invoices, call],
      tasks: [docs, dropped, closed, moved],
    );

    final items = await dayLeftovers(
      agentRepository: repository,
      journalDb: journalDb,
      day: DateTime(2026, 10, 3, 19),
    );

    expect(items, [
      (taskId: 'invoices', title: 'Pay invoices'),
      (taskId: 'docs', title: 'Write docs'),
      (taskId: 'call', title: 'Call the bank'),
    ]);
  });

  test('a task done and reopened that day is left over', () async {
    final reopenedAt = _openAt('call-reopen', DateTime(2026, 10, 3, 15));
    stubDay(
      due: [
        _task(
          'call',
          'Call the bank',
          due: _day,
          status: reopenedAt,
          history: [
            _doneAt('call-done', DateTime(2026, 10, 3, 11)),
            reopenedAt,
          ],
        ),
      ],
    );

    expect(await leftovers(), ['call']);
  });

  test(
    'a task done that day and reopened after it owes the day nothing',
    () async {
      final reopenedAt = _openAt('fix-reopen', DateTime(2026, 10, 4, 9));
      stubDay(
        due: [
          _task(
            'fix',
            'Ship the hotfix',
            due: _day,
            status: reopenedAt,
            history: [
              _doneAt('fix-done', DateTime(2026, 10, 3, 16)),
              reopenedAt,
            ],
          ),
        ],
      );

      expect(await leftovers(), isEmpty);
    },
  );

  test('without a plan only the due tasks are left over', () async {
    stubDay(due: [call]);

    expect(await leftovers(), ['call']);
  });

  test('a deleted plan places nothing', () async {
    when(() => repository.getEntity(_planId)).thenAnswer(
      (_) async => makeTestDayPlan(
        dayId: 'dayplan-2026-10-03',
        planDate: _day,
        data: DayPlanData(
          planDate: _day,
          status: const DayPlanStatus.draft(),
          plannedBlocks: [_block('b-docs', 13, taskId: 'docs')],
        ),
      ).copyWith(deletedAt: DateTime(2026, 10, 3, 8)),
    );
    when(() => journalDb.getTasksDueOn(_day)).thenAnswer((_) async => []);
    when(
      () => journalDb.getJournalEntitiesForIdsUnordered(any()),
    ).thenAnswer((_) async => [docs]);

    expect(await leftovers(), isEmpty);
  });
}
