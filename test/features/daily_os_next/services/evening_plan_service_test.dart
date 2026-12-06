import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/tools/evening_plan_turn_tool.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_capture_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_shutdown_models.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../classes/evening_plan_test.dart' show fullEveningPlan;
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/agent_test_device.dart';
import '../../sync/matrix/sync_event_processor_test_helpers.dart';

final _today = DateTime(2024, 3, 15);
final _planDay = DateTime(2024, 3, 16);
final _now = DateTime(2024, 3, 15, 21);

Metadata _meta(String id, DateTime from, DateTime to) => Metadata(
  id: id,
  createdAt: from,
  updatedAt: from,
  dateFrom: from,
  dateTo: to,
);

JournalEvent _event(
  String title,
  int fromHour,
  int toHour, {
  EventStatus status = EventStatus.planned,
}) => JournalEvent(
  meta: _meta(
    'event-$title',
    DateTime(2024, 3, 16, fromHour),
    DateTime(2024, 3, 16, toHour),
  ),
  data: EventData(title: title, stars: 0, status: status),
);

Task _task(String id, String title, {DateTime? due, Duration? estimate}) {
  final created = DateTime(2024, 3);
  return Task(
    meta: _meta(id, created, created),
    data: TaskData(
      status: TaskStatus.open(id: '$id-open', createdAt: created, utcOffset: 0),
      title: title,
      statusHistory: const [],
      dateFrom: created,
      dateTo: created,
      due: due,
      estimate: estimate,
    ),
  );
}

CarryoverItem _carryover(String taskId, String title) => CarryoverItem(
  taskId: taskId,
  title: title,
  category: const DayAgentCategory(
    id: 'work',
    name: 'Work',
    colorHex: '3366CC',
  ),
  loggedMinutes: 0,
  suggestedDate: _planDay,
);

ToolCall _call(Map<String, Object?> args) => ToolCall(
  id: 'call-1',
  type: 'function',
  function: FunctionCall(
    name: eveningPlanTurnToolName,
    arguments: jsonEncode(args),
  ),
);

void main() {
  setUpAll(registerAllFallbackValues);

  late AgentTestDevice device;
  late MockJournalDb journalDb;
  late MockPersistenceLogic persistenceLogic;
  late MockDayAgentShutdownService shutdownService;
  late List<String> prompts;
  late List<String> sessionIds;
  late List<EveningPlanEntity> confirmed;
  late int changes;
  late List<ToolCall> answer;
  late List<EveningPlanItem> goals;
  late EveningPlanService service;

  setUp(() {
    device = AgentTestDevice('local');
    addTearDown(device.close);
    journalDb = MockJournalDb();
    persistenceLogic = MockPersistenceLogic();
    shutdownService = MockDayAgentShutdownService();
    prompts = [];
    sessionIds = [];
    confirmed = [];
    changes = 0;
    answer = [];
    goals = [];
    var minted = 0;

    when(
      () => journalDb.sortedCalendarEntries(
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => journalDb.getTasksDueOnOrBefore(any()),
    ).thenAnswer((_) async => []);
    when(() => shutdownService.shutdownDay(any())).thenAnswer(
      (_) async => (
        completed: const <CompletedItem>[],
        carryover: const <CarryoverItem>[],
        metrics: const ShutdownMetrics(
          focusMinutes: 0,
          flowSessions: 0,
          contextSwitches: 0,
        ),
      ),
    );
    when(
      () => shutdownService.recordCarryoverDecision(
        forDate: any(named: 'forDate'),
        taskId: any(named: 'taskId'),
        action: any(named: 'action'),
        when: any(named: 'when'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => persistenceLogic.createMetadata(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
      ),
    ).thenAnswer((_) async => _meta('note-1', _now, _now));
    when(
      () => persistenceLogic.createDbEntity(any()),
    ).thenAnswer((_) async => true);

    service = EveningPlanService(
      agentRepository: device.repository,
      syncService: device.sync,
      journalDb: journalDb,
      persistenceLogic: persistenceLogic,
      shutdownService: shutdownService,
      generateTurn: ({required prompt, required sessionId}) async {
        prompts.add(prompt);
        sessionIds.add(sessionId);
        return answer;
      },
      newId: () => 'id-${++minted}',
      goalSuggestions: () async => goals,
      onConfirmed: (plan) async => confirmed.add(plan),
      onChanged: () => changes++,
      // Less than the working day, which is what free time is read from.
      config: const DayAgentConfig(capacityMinutes: 360),
    );
  });

  Future<T> atNow<T>(Future<T> Function() body) =>
      withClock(Clock.fixed(_now), body);

  void stubShutdownCarryover(List<CarryoverItem> items) {
    when(() => shutdownService.shutdownDay(_today)).thenAnswer(
      (_) async => (
        completed: const <CompletedItem>[],
        carryover: items,
        metrics: const ShutdownMetrics(
          focusMinutes: 0,
          flowSessions: 0,
          contextSwitches: 0,
        ),
      ),
    );
  }

  group('open', () {
    test('a fresh session starts from the leftovers, the free time and the '
        'chips', () async {
      await atNow(
        () => service.save(
          EveningPlanData(
            planDate: _today,
            confirmedAt: DateTime(2024, 3, 14, 21),
            items: const [
              EveningPlanItem(id: 'a', title: 'Write the brief', taskId: 't1'),
              EveningPlanItem(
                id: 'b',
                title: 'Already done',
                outcome: EveningPlanItemOutcome.done,
              ),
              EveningPlanItem(id: 'c', title: 'Read the contract'),
            ],
          ),
        ),
      );
      stubShutdownCarryover([
        _carryover('t1', 'Write the brief'),
        _carryover('t2', 'File expenses'),
      ]);
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: _planDay,
          rangeEnd: DateTime(2024, 3, 17),
        ),
      ).thenAnswer(
        (_) async => [
          _event('Standup', 13, 14),
          _event('Dentist', 10, 12),
          _event('Cancelled lunch', 12, 13, status: EventStatus.cancelled),
          _event('Point in time', 15, 15),
        ],
      );
      when(() => journalDb.getTasksDueOnOrBefore(_planDay)).thenAnswer(
        (_) async => [
          _task('t5', 'Later', due: DateTime(2024, 3, 16)),
          _task('t2', 'File expenses', due: DateTime(2024, 3, 10)),
          _task(
            't3',
            'Renew passport',
            due: DateTime(2024, 3, 12),
            estimate: const Duration(minutes: 45),
          ),
          _task('t4', 'Book flights', due: DateTime(2024, 3, 14)),
        ],
      );
      goals = const [
        EveningPlanItem(id: 'goal-run', title: 'Run 3x a week', goalId: 'g1'),
      ];

      final session = await service.open(DateTime(2024, 3, 16, 8, 30));

      expect(session.plan.planDate, _planDay);
      expect(session.plan.sessionId, 'id-1');
      expect(session.plan.isConfirmed, isFalse);
      // 09:00–17:00 less Dentist 10–12 and Standup 13–14: the whole working
      // day counts, not the planner's capacity of six hours.
      expect(session.plan.freeMinutes, 300);
      expect(session.plan.carryOvers, const [
        EveningCarryOver(id: 'a', title: 'Write the brief', taskId: 't1'),
        EveningCarryOver(id: 'c', title: 'Read the contract'),
        EveningCarryOver(id: 't2', title: 'File expenses', taskId: 't2'),
      ]);
      expect(session.context.appointments.map((a) => a.title), [
        'Dentist',
        'Standup',
      ]);
      // Two tasks, earliest due first, a place for the goal; the leftover
      // task is not offered twice.
      expect(session.context.suggestions.map((item) => item.title), [
        'Renew passport',
        'Book flights',
        'Run 3x a week',
      ]);
      expect(session.context.suggestions.first.estimateMinutes, 45);
      expect(session.context.suggestions.first.taskId, 't3');
    });

    test(
      'an unconfirmed plan for today leaves no leftovers of its own',
      () async {
        await atNow(
          () => service.save(
            EveningPlanData(
              planDate: _today,
              items: const [EveningPlanItem(id: 'a', title: 'Never agreed')],
            ),
          ),
        );

        final session = await service.open(_planDay);

        expect(session.plan.carryOvers, isEmpty);
        expect(session.plan.freeMinutes, 480);
      },
    );

    test('a stored draft continues as it was left', () async {
      final draft = EveningPlanData(
        planDate: _planDay,
        sessionId: 'earlier',
        openerDone: true,
        freeMinutes: 120,
        items: const [EveningPlanItem(id: 'a', title: 'Write the brief')],
      );
      await atNow(() => service.save(draft));
      stubShutdownCarryover([_carryover('t2', 'File expenses')]);

      final session = await service.open(_planDay);

      expect(session.plan, draft);
      expect(eveningPlanStep(session.plan), EveningPlanStep.estimates);
      verifyNever(() => shutdownService.shutdownDay(any()));
    });
  });

  group('answer', () {
    final plan = EveningPlanData(planDate: _planDay, sessionId: 'session-1');

    test(
      'fills the cards from one model call and records what was said',
      () async {
        answer = [
          _call({
            'say': 'Got it. What does it come after?',
            'show': [
              {'component': 'StartCue'},
            ],
            'must_do': 'the quarterly report',
            'estimates': [
              {'item': 'the quarterly report', 'minutes': 90},
            ],
            'note': 'Ask Sam about the invoice',
          }),
        ];

        final result = await atNow(
          () => service.answer(
            plan: plan,
            context: const EveningPlanContext(),
            text: '  Tomorrow the quarterly report, about ninety minutes.  ',
          ),
        );

        expect(result.plan.openerDone, isTrue);
        expect(result.plan.mustDo!.title, 'the quarterly report');
        expect(result.plan.mustDo!.id, 'id-1');
        expect(result.plan.mustDo!.estimateMinutes, 90);
        expect(result.say, 'Got it. What does it come after?');
        expect(
          result.plan.turns.map((turn) => (turn.text, turn.fromUser)),
          [
            (
              'Tomorrow the quarterly report, about ninety minutes.',
              true,
            ),
            ('Got it. What does it come after?', false),
          ],
        );
        expect(result.plan.turns.first.surface, isNull);
        expect(
          eveningPlanSurfaceParts(result.plan.turns[1].surface),
          [
            {'component': 'StartCue', 'id': 'p0'},
          ],
        );

        expect(sessionIds, ['session-1']);
        expect(
          prompts.single,
          endsWith('Tomorrow the quarterly report, about ninety minutes.'),
        );
        final note =
            verify(
                  () => persistenceLogic.createDbEntity(captureAny()),
                ).captured.single
                as JournalEntry;
        expect(
          note.entryText,
          const EntryText(plainText: 'Ask Sam about the invoice'),
        );
        // Nothing is stored by an answer: the plan is the caller's to save.
        expect(await service.planFor(_planDay), isNull);
      },
    );

    test('words that change the plan without a card show the plan so far; '
        'words that change nothing show no card', () async {
      answer = [
        _call({'say': 'The report first.', 'must_do': 'the report'}),
      ];
      final changed = await atNow(
        () => service.answer(
          plan: plan,
          context: const EveningPlanContext(),
          text: 'The report has to happen',
        ),
      );
      answer = [
        _call({'say': 'Sure.'}),
      ];
      final unchanged = await atNow(
        () => service.answer(
          plan: changed.plan,
          context: const EveningPlanContext(),
          text: 'Thanks',
        ),
      );

      expect(eveningPlanSurfaceParts(changed.plan.turns.last.surface), [
        {'component': 'PlanSoFar', 'id': 'p0'},
      ]);
      expect(unchanged.plan.turns.last.text, 'Sure.');
      expect(unchanged.plan.turns.last.surface, isNull);
    });

    test('a note that was not stored fails the turn, so the words stay with '
        'the caller', () async {
      answer = [
        _call({'reply': 'Noted.', 'note': 'Ask Sam about the invoice'}),
      ];
      when(
        () => persistenceLogic.createDbEntity(any()),
      ).thenAnswer((_) async => false);

      await expectLater(
        service.answer(
          plan: plan,
          context: const EveningPlanContext(),
          text: 'Ask Sam about the invoice',
        ),
        throwsStateError,
      );
    });

    test('an unreadable answer changes nothing', () async {
      answer = [];

      await expectLater(
        service.answer(
          plan: plan,
          context: const EveningPlanContext(),
          text: 'Something',
        ),
        throwsA(isA<EveningPlanTurnException>()),
      );
      verifyNever(() => persistenceLogic.createDbEntity(any()));
    });
  });

  group('save', () {
    test('stores a draft, keeps its creation time and pings the UI', () async {
      final draft = EveningPlanData(planDate: _planDay, openerDone: true);

      final first = await atNow(() => service.save(draft));
      final second = await withClock(
        Clock.fixed(_now.add(const Duration(minutes: 2))),
        () => service.save(draft.copyWith(furtherItemsDone: true)),
      );

      expect(first.id, 'evening_plan:dayplan-2024-03-16');
      expect(first.agentId, 'daily_os_planner');
      expect(second.createdAt, _now);
      expect(second.updatedAt, _now.add(const Duration(minutes: 2)));
      expect((await service.planFor(_planDay))!.data.furtherItemsDone, isTrue);
      expect(changes, 2);
      expect(confirmed, isEmpty);
    });
  });

  group('confirm', () {
    final ready = EveningPlanData(
      planDate: _planDay,
      openerDone: true,
      furtherItemsDone: true,
      items: const [
        EveningPlanItem(
          id: 'report',
          title: 'Finish the report',
          estimateMinutes: 60,
          startCue: 'after breakfast',
          firstStep: 'open the draft',
        ),
      ],
      carryOvers: [
        const EveningCarryOver(
          id: 'a',
          title: 'Write the brief',
          taskId: 't1',
          decision: EveningCarryOverDecision.tomorrow,
        ),
        EveningCarryOver(
          id: 't2',
          title: 'File expenses',
          taskId: 't2',
          decision: EveningCarryOverDecision.move,
          movedTo: DateTime(2024, 3, 20),
        ),
        const EveningCarryOver(
          id: 'c',
          title: 'Read the contract',
          taskId: 't3',
          decision: EveningCarryOverDecision.drop,
        ),
        const EveningCarryOver(id: 'd', title: 'Undecided'),
      ],
    );

    Future<void> seedTodayPlan() => atNow(
      () => service.save(
        EveningPlanData(
          planDate: _today,
          confirmedAt: DateTime(2024, 3, 14, 21),
          items: const [
            EveningPlanItem(id: 'a', title: 'Write the brief', taskId: 't1'),
            EveningPlanItem(id: 'c', title: 'Read the contract'),
            EveningPlanItem(id: 'e', title: 'Untouched'),
          ],
        ),
      ),
    );

    test('writes the plan, the task changes and the outcomes on the plan the '
        'leftovers came from', () async {
      await seedTodayPlan();
      expect(await service.planFor(_planDay), isNull);

      final result = await atNow(() => service.confirm(ready));

      expect(result.confirmedAt, _now);
      expect((await service.planFor(_planDay))!.data, result);
      expect(confirmed.single.data, result);
      verify(
        () => shutdownService.recordCarryoverDecision(
          forDate: _today,
          taskId: 't1',
          action: CarryoverAction.tomorrow,
        ),
      ).called(1);
      verify(
        () => shutdownService.recordCarryoverDecision(
          forDate: _today,
          taskId: 't2',
          action: CarryoverAction.pickDate,
          when: DateTime(2024, 3, 20),
        ),
      ).called(1);
      verify(
        () => shutdownService.recordCarryoverDecision(
          forDate: _today,
          taskId: 't3',
          action: CarryoverAction.drop,
        ),
      ).called(1);
      verifyNoMoreInteractions(shutdownService);
      expect(
        (await service.planFor(_today))!.data.items.map((i) => i.outcome),
        [
          EveningPlanItemOutcome.moved,
          EveningPlanItemOutcome.dropped,
          EveningPlanItemOutcome.open,
        ],
      );
    });

    test('a change to a confirmed plan is a new revision that touches no '
        'task again', () async {
      final first = await atNow(() => service.confirm(ready));
      clearInteractions(shutdownService);

      final later = _now.add(const Duration(hours: 10));
      final revised = await withClock(
        Clock.fixed(later),
        () => service.confirm(
          first.updateItem(
            first.mustDo!.copyWith(outcome: EveningPlanItemOutcome.done),
          ),
        ),
      );

      expect(revised.confirmedAt, later);
      expect(revised.mustDo!.outcome, EveningPlanItemOutcome.done);
      expect(confirmed, hasLength(2));
      verifyZeroInteractions(shutdownService);
    });

    test('a decision changed on a saved plan reaches its task and the plan '
        'it came from; the others are not written again', () async {
      await seedTodayPlan();
      final first = await atNow(() => service.confirm(ready));
      clearInteractions(shutdownService);

      await atNow(
        () => service.confirm(
          first.decideCarryOver('a', EveningCarryOverDecision.drop),
        ),
      );

      verify(
        () => shutdownService.recordCarryoverDecision(
          forDate: _today,
          taskId: 't1',
          action: CarryoverAction.drop,
        ),
      ).called(1);
      verifyNoMoreInteractions(shutdownService);
      expect(
        (await service.planFor(_today))!.data.items.first.outcome,
        EveningPlanItemOutcome.dropped,
      );
    });

    test('the outcomes go onto the plan as it is after the task writes, so '
        'a revision that arrived meanwhile is kept', () async {
      await seedTodayPlan();
      when(
        () => shutdownService.recordCarryoverDecision(
          forDate: any(named: 'forDate'),
          taskId: 't1',
          action: any(named: 'action'),
          when: any(named: 'when'),
        ),
      ).thenAnswer((_) async {
        // Another device checks an item off while the tasks are written.
        final today = (await service.planFor(_today))!.data;
        await service.save(
          today.updateItem(
            today.items.last.copyWith(outcome: EveningPlanItemOutcome.done),
          ),
        );
      });

      await atNow(() => service.confirm(ready));

      expect(
        (await service.planFor(_today))!.data.items.map((i) => i.outcome),
        [
          EveningPlanItemOutcome.moved,
          EveningPlanItemOutcome.dropped,
          EveningPlanItemOutcome.done,
        ],
      );
    });

    test('a task written by a confirmation that then failed to store is '
        'written again, even when the decision is back where it was', () async {
      final first = await atNow(() => service.confirm(ready));
      device.failClockFor = (await service.planFor(_planDay))!.id;
      await expectLater(
        atNow(
          () => service.confirm(
            first.decideCarryOver('a', EveningCarryOverDecision.drop),
          ),
        ),
        throwsStateError,
      );
      device.failClockFor = null;
      clearInteractions(shutdownService);

      // The stored plan still says tomorrow, and so does this one; the task
      // was dropped in between.
      await atNow(() => service.confirm(first));

      verify(
        () => shutdownService.recordCarryoverDecision(
          forDate: _today,
          taskId: 't1',
          action: CarryoverAction.tomorrow,
        ),
      ).called(1);
      verifyNoMoreInteractions(shutdownService);

      // Stored now: nothing is written a third time.
      clearInteractions(shutdownService);
      await atNow(() => service.confirm(first));
      verifyZeroInteractions(shutdownService);
    });

    test('a task change that fails leaves the plan unconfirmed', () async {
      when(
        () => shutdownService.recordCarryoverDecision(
          forDate: any(named: 'forDate'),
          taskId: 't1',
          action: any(named: 'action'),
          when: any(named: 'when'),
        ),
      ).thenAnswer((_) async => throw StateError('triage refused'));

      await expectLater(
        atNow(() => service.confirm(ready)),
        throwsStateError,
      );

      expect(await service.planFor(_planDay), isNull);
      expect(confirmed, isEmpty);
    });
  });

  test('the record a device sends stores on a second device with every '
      'field', () async {
    // The receive path itself: decode, resolve against the stored row, write.
    setUpProcessorMocks();
    final second = AgentTestDevice('remote')..attachProcessor(processor);
    addTearDown(second.close);

    final sent = await atNow(() => service.save(fullEveningPlan));
    final message = SyncMessage.fromJson(
      jsonDecode(jsonEncode(device.sent.single.toJson()))
          as Map<String, dynamic>,
    );
    await second.receiveEnvelope(message);

    final stored = await second.repository.getEntity(sent.id);
    expect(stored, isA<EveningPlanEntity>());
    expect((stored! as EveningPlanEntity).data, fullEveningPlan);
    expect(stored.vectorClock, isNotNull);
  });
}
