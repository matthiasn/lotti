import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../categories/test_utils.dart';

const _agentId = 'day-agent-001';
const _dayId = 'dayplan-2026-05-25';
final _now = DateTime(2026, 5, 25, 9);

PlannedBlock _standalone() => PlannedBlock(
  id: 'block-plain',
  categoryId: 'work',
  startTime: DateTime(2026, 5, 25, 9),
  endTime: DateTime(2026, 5, 25, 10, 30),
  title: 'Draft the launch memo',
);

PlannedBlock _linked() => PlannedBlock(
  id: 'block-linked',
  categoryId: 'work',
  startTime: DateTime(2026, 5, 25, 11),
  endTime: DateTime(2026, 5, 25, 12),
  title: 'Penguin roll call',
  taskId: 'task-roll-call',
);

PlannedBlock _buffer() => PlannedBlock(
  id: 'block-buffer',
  categoryId: 'work',
  startTime: DateTime(2026, 5, 25, 10, 30),
  endTime: DateTime(2026, 5, 25, 11),
  title: 'Buffer',
  type: PlannedBlockType.buffer,
);

PlannedBlock _calendar() => PlannedBlock(
  id: 'block-cal',
  categoryId: 'work',
  startTime: DateTime(2026, 5, 25, 14),
  endTime: DateTime(2026, 5, 25, 15),
  title: 'Board meeting',
  type: PlannedBlockType.cal,
);

Task _task({
  String id = 'task-sardines',
  String title = 'Negotiate sardine futures',
  String? categoryId = 'life',
  DateTime? deletedAt,
}) => testTask.copyWith(
  meta: testTask.meta.copyWith(
    id: id,
    categoryId: categoryId,
    deletedAt: deletedAt,
  ),
  data: testTask.data.copyWith(title: title),
);

JournalEvent _event({
  String id = 'event-walk',
  String title = 'Walk along the ice shelf',
  String? categoryId = 'life',
  DateTime? deletedAt,
}) => testRehearsalEvent.copyWith(
  meta: testRehearsalEvent.meta.copyWith(
    id: id,
    categoryId: categoryId,
    deletedAt: deletedAt,
  ),
  data: testRehearsalEvent.data.copyWith(title: title),
);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository agentRepository;
  late MockAgentSyncService syncService;
  late MockJournalDb journalDb;
  late Map<String, AgentDomainEntity> entities;
  late List<AgentDomainEntity> upserted;
  late List<String> notified;
  late List<({String title, String categoryId, int? estimateMinutes})>
  createdTasks;
  Task? Function()? factoryResult;
  late List<({String title, String categoryId, DateTime start, DateTime end})>
  createdEvents;
  JournalEvent? Function(JournalEvent event)? eventResult;

  DayAgentBlockActions actions({
    TaskAgentService? taskAgentService,
    DomainLogger? domainLogger,
  }) => DayAgentBlockActions(
    syncService: syncService,
    journalDb: journalDb,
    reads: DayAgentPlanReads(agentRepository: agentRepository),
    taskAgentService: taskAgentService,
    domainLogger: domainLogger ?? MockDomainLogger(),
    onPersistedStateChanged: notified.add,
    taskFactory:
        ({
          required title,
          required categoryId,
          required now,
          estimateMinutes,
          due,
          profileId,
          id,
        }) async {
          createdTasks.add((
            title: title,
            categoryId: categoryId,
            estimateMinutes: estimateMinutes,
          ));
          return factoryResult == null
              ? _task(id: 'task-new', title: title, categoryId: categoryId)
              : factoryResult!();
        },
    eventFactory:
        ({
          required title,
          required categoryId,
          required start,
          required end,
        }) async {
          createdEvents.add((
            title: title,
            categoryId: categoryId,
            start: start,
            end: end,
          ));
          final event = _event(
            id: 'event-new',
            title: title,
            categoryId: categoryId,
          );
          return eventResult == null ? event : eventResult!(event);
        },
  );

  DayPlanEntity seedPlan(List<PlannedBlock> blocks) {
    final plan = AgentDomainEntity.dayPlan(
      id: 'day_agent_plan:$_dayId',
      agentId: _agentId,
      dayId: _dayId,
      planDate: DateTime(2026, 5, 25),
      data: DayPlanData(
        planDate: DateTime(2026, 5, 25),
        status: const DayPlanStatus.draft(),
        plannedBlocks: blocks,
      ),
      createdAt: _now,
      updatedAt: _now,
      vectorClock: null,
    ) as DayPlanEntity;
    entities[plan.id] = plan;
    return plan;
  }

  void plannable(String id, {bool available = true}) {
    when(() => journalDb.getCategoryById(id)).thenAnswer(
      (_) async => CategoryTestUtils.createTestCategory(
        id: id,
        isAvailableForDayPlan: available,
      ),
    );
  }

  setUp(() {
    agentRepository = MockAgentRepository();
    syncService = MockAgentSyncService();
    journalDb = MockJournalDb();
    entities = {
      _agentId: makeTestIdentity(
        id: _agentId,
        agentId: _agentId,
        kind: AgentKinds.dayAgent,
        allowedCategoryIds: {'work', 'life'},
      ),
    };
    upserted = [];
    notified = [];
    createdTasks = [];
    createdEvents = [];
    eventResult = null;
    factoryResult = null;
    when(() => agentRepository.getEntity(any())).thenAnswer(
      (invocation) async =>
          entities[invocation.positionalArguments.single as String],
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      upserted.add(entity);
      entities[entity.id] = entity;
    });
    when(() => journalDb.getCategoryById(any())).thenAnswer((_) async => null);
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);
  });

  Matcher refusal(String fragment) => throwsA(
    isA<DayAgentCaptureException>().having(
      (e) => e.message,
      'message',
      contains(fragment),
    ),
  );

  PlannedBlock blockOf(DayPlanEntity plan, String id) =>
      plan.data.plannedBlocks.singleWhere((block) => block.id == id);

  group('removeBlock', () {
    test('takes the block off, recounts the day, and notifies', () async {
      seedPlan([_standalone(), _buffer(), _linked()]);
      final later = _now.add(const Duration(hours: 1));

      final result = await withClock(
        Clock.fixed(later),
        () => actions().removeBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
      );

      expect(result.removed, _standalone());
      expect(
        result.plan.data.plannedBlocks.map((block) => block.id),
        ['block-buffer', 'block-linked'],
      );
      expect(result.plan.scheduledMinutes, 90);
      expect(result.plan.updatedAt, later);
      expect(upserted.single, result.plan);
      expect(notified, [_agentId, _dayId, result.plan.id]);
    });

    test('refuses calendar blocks, unknown blocks and missing plans', () async {
      seedPlan([_calendar()]);
      await expectLater(
        () => actions().removeBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-cal',
        ),
        refusal('calendar-owned'),
      );
      await expectLater(
        () => actions().removeBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'nope',
        ),
        refusal('no block nope'),
      );
      entities.remove('day_agent_plan:$_dayId');
      await expectLater(
        () => actions().removeBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-cal',
        ),
        refusal('no plan for $_dayId'),
      );
      expect(upserted, isEmpty);
    });
  });

  group('restoreBlock', () {
    test('puts a removed block back where its times place it', () async {
      seedPlan([_buffer(), _linked()]);

      final restored = await actions().restoreBlock(
        agentId: _agentId,
        dayId: _dayId,
        block: _standalone(),
      );

      expect(
        restored.data.plannedBlocks.map((block) => block.id),
        ['block-plain', 'block-buffer', 'block-linked'],
      );
      expect(restored.scheduledMinutes, 180);
      expect(upserted.single, restored);
    });

    test('a block already on the plan leaves it untouched', () async {
      final plan = seedPlan([_standalone()]);

      final restored = await actions().restoreBlock(
        agentId: _agentId,
        dayId: _dayId,
        block: _standalone(),
      );

      expect(restored, plan);
      expect(upserted, isEmpty);
    });
  });

  group('addTask', () {
    final start = _now.add(const Duration(hours: 2));
    final end = start.add(const Duration(minutes: 45));
    Future<DayPlanEntity> add({DateTime? from, DateTime? until}) =>
        actions().addTask(
          agentId: _agentId,
          dayId: _dayId,
          taskId: 'task-sardines',
          start: from ?? start,
          end: until ?? end,
        );

    test('gives the task a block of its own beside what is planned', () async {
      seedPlan([_standalone()]);
      plannable('life');
      when(
        () => journalDb.journalEntityById('task-sardines'),
      ).thenAnswer((_) async => _task());

      final plan = await add();

      expect(plan.data.plannedBlocks, hasLength(2));
      final block = plan.data.plannedBlocks.singleWhere(
        (block) => block.taskId == 'task-sardines',
      );
      expect((block.startTime, block.endTime), (start, end));
      expect(block.title, 'Negotiate sardine futures');
      expect(block.categoryId, 'life');
      expect(block.type, PlannedBlockType.manual);
      expect(block.state, PlannedBlockState.committed);
      expect(upserted.single, plan);
    });

    test('refuses a slot another block has taken since, and takes one that '
        'only touches it', () async {
      final plan = seedPlan([_standalone()]);
      final taken = plan.data.plannedBlocks.single;
      plannable('life');
      when(
        () => journalDb.journalEntityById('task-sardines'),
      ).thenAnswer((_) async => _task());
      await expectLater(
        () => add(
          from: taken.endTime.subtract(const Duration(minutes: 1)),
          until: taken.endTime.add(const Duration(minutes: 30)),
        ),
        throwsA(isA<DayAgentCaptureException>()),
      );
      expect(upserted, isEmpty);

      await add(
        from: taken.endTime,
        until: taken.endTime.add(const Duration(minutes: 30)),
      );
      expect(upserted, hasLength(1));
    });

    test('refuses a task that is gone, has no category or one closed to '
        'planning, an empty slot, and a day without a plan', () async {
      seedPlan([_standalone()]);
      plannable('closed');
      plannable('life', available: false);
      for (final task in [
        _task(),
        null,
        _task(deletedAt: _now),
        _task(categoryId: null),
        _task(categoryId: 'closed'),
      ]) {
        when(
          () => journalDb.journalEntityById('task-sardines'),
        ).thenAnswer((_) async => task);
        await expectLater(add, throwsA(isA<DayAgentCaptureException>()));
      }
      plannable('life');
      when(
        () => journalDb.journalEntityById('task-sardines'),
      ).thenAnswer((_) async => _task());
      await expectLater(
        () => add(until: start),
        throwsA(isA<DayAgentCaptureException>()),
      );
      entities.removeWhere((_, entity) => entity is DayPlanEntity);
      await expectLater(add, throwsA(isA<DayAgentCaptureException>()));
      expect(upserted, isEmpty);
    });
  });

  group('linkTask', () {
    test("takes the task's title and its plannable category", () async {
      seedPlan([_standalone()]);
      plannable('life');
      when(
        () => journalDb.journalEntityById('task-sardines'),
      ).thenAnswer((_) async => _task());

      final linked = await actions().linkTask(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
        taskId: 'task-sardines',
      );

      final block = blockOf(linked, 'block-plain');
      expect(block.taskId, 'task-sardines');
      expect(block.title, 'Negotiate sardine futures');
      expect(block.categoryId, 'life');
      expect(upserted.single, linked);
    });

    test('keeps its own category when the task has none, or one that may '
        'not be planned with', () async {
      seedPlan([_standalone()]);
      plannable('closed', available: false);
      for (final categoryId in [null, 'closed', 'other-agent']) {
        when(() => journalDb.journalEntityById('task-sardines')).thenAnswer(
          (_) async => _task(categoryId: categoryId),
        );

        final linked = await actions().linkTask(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
          taskId: 'task-sardines',
        );

        expect(blockOf(linked, 'block-plain').categoryId, 'work');
      }
    });

    test('a remainder survives only a re-link to the same task', () async {
      seedPlan([_linked().copyWith(remainingMinutes: 120)]);
      when(() => journalDb.journalEntityById(any())).thenAnswer(
        (invocation) async =>
            _task(id: invocation.positionalArguments.single as String),
      );

      final same = await actions().linkTask(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-linked',
        taskId: 'task-roll-call',
      );
      expect(blockOf(same, 'block-linked').remainingMinutes, 120);

      final other = await actions().linkTask(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-linked',
        taskId: 'task-sardines',
      );
      expect(blockOf(other, 'block-linked').remainingMinutes, isNull);
    });

    test('a block placed by hand can carry a task too', () async {
      seedPlan([_standalone().copyWith(type: PlannedBlockType.manual)]);
      when(
        () => journalDb.journalEntityById('task-sardines'),
      ).thenAnswer((_) async => _task());

      final linked = await actions().linkTask(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
        taskId: 'task-sardines',
      );

      expect(blockOf(linked, 'block-plain').taskId, 'task-sardines');
    });

    test('keeps the block title when the task has none', () async {
      seedPlan([_standalone()]);
      when(
        () => journalDb.journalEntityById('task-blank'),
      ).thenAnswer((_) async => _task(id: 'task-blank', title: '  '));

      final linked = await actions().linkTask(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
        taskId: 'task-blank',
      );

      expect(blockOf(linked, 'block-plain').title, 'Draft the launch memo');
    });

    test(
      'refuses a missing or deleted task, buffers and calendar blocks',
      () async {
        seedPlan([_standalone(), _buffer(), _calendar()]);
        when(() => journalDb.journalEntityById('task-gone')).thenAnswer(
          (_) async => _task(id: 'task-gone', deletedAt: _now),
        );

        await expectLater(
          () => actions().linkTask(
            agentId: _agentId,
            dayId: _dayId,
            blockId: 'block-plain',
            taskId: 'task-missing',
          ),
          refusal('no task task-missing'),
        );
        await expectLater(
          () => actions().linkTask(
            agentId: _agentId,
            dayId: _dayId,
            blockId: 'block-plain',
            taskId: 'task-gone',
          ),
          refusal('no task task-gone'),
        );
        await expectLater(
          () => actions().linkTask(
            agentId: _agentId,
            dayId: _dayId,
            blockId: 'block-buffer',
            taskId: 'task-gone',
          ),
          refusal('is a buffer'),
        );
        await expectLater(
          () => actions().linkTask(
            agentId: _agentId,
            dayId: _dayId,
            blockId: 'block-cal',
            taskId: 'task-gone',
          ),
          refusal('calendar-owned'),
        );
      },
    );
  });

  group('linkTask with requireUnlinked', () {
    test('leaves a block that has a task alone', () async {
      seedPlan([_linked()]);
      when(() => journalDb.journalEntityById('task-new')).thenAnswer(
        (_) async => _task(id: 'task-new'),
      );

      await expectLater(
        actions().linkTask(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-linked',
          taskId: 'task-new',
          requireUnlinked: true,
        ),
        refusal('already linked'),
      );
      expect(upserted, isEmpty);
    });
  });

  group('linkEvent', () {
    test("takes the event's title and category and keeps its own time, in "
        'place of a task', () async {
      seedPlan([_linked().copyWith(remainingMinutes: 120)]);
      plannable('life');
      when(
        () => journalDb.journalEntityById('event-walk'),
      ).thenAnswer((_) async => _event());

      final linked = await actions().linkEvent(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-linked',
        eventId: 'event-walk',
      );

      expect(
        blockOf(linked, 'block-linked'),
        _linked().copyWith(
          taskId: null,
          eventId: 'event-walk',
          title: 'Walk along the ice shelf',
          categoryId: 'life',
        ),
      );
      expect(upserted.single, linked);
    });

    test('a task linked later takes the place of the event', () async {
      seedPlan([_standalone().copyWith(eventId: 'event-walk')]);
      when(
        () => journalDb.journalEntityById('task-sardines'),
      ).thenAnswer((_) async => _task());

      final linked = await actions().linkTask(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
        taskId: 'task-sardines',
      );

      final block = blockOf(linked, 'block-plain');
      expect((block.taskId, block.eventId), ('task-sardines', null));
    });

    test(
      'refuses what is no event, one that is deleted, and a buffer',
      () async {
        seedPlan([_standalone(), _buffer()]);
        final found = {
          'a-task': _task(id: 'a-task'),
          'gone': _event(id: 'gone', deletedAt: _now),
          'event-walk': _event(),
        };
        when(() => journalDb.journalEntityById(any())).thenAnswer(
          (invocation) async => found[invocation.positionalArguments.single],
        );

        for (final (blockId, eventId, why) in [
          ('block-plain', 'a-task', 'no event a-task'),
          ('block-plain', 'gone', 'no event gone'),
          ('block-buffer', 'event-walk', 'is a buffer'),
        ]) {
          await expectLater(
            actions().linkEvent(
              agentId: _agentId,
              dayId: _dayId,
              blockId: blockId,
              eventId: eventId,
            ),
            refusal(why),
          );
        }
        expect(upserted, isEmpty);
      },
    );
  });

  group('unlinkBlock', () {
    test("drops the task and keeps its title as the block's own", () async {
      seedPlan([_linked()]);

      final unlinked = await actions().unlinkBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-linked',
      );

      final block = blockOf(unlinked, 'block-linked');
      expect(block.taskId, isNull);
      expect(block.title, 'Penguin roll call');
      expect(upserted.single, unlinked);
    });

    test("the task's unscheduled remainder leaves with it", () async {
      seedPlan([_linked().copyWith(remainingMinutes: 120)]);

      final unlinked = await actions().unlinkBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-linked',
      );

      expect(blockOf(unlinked, 'block-linked').remainingMinutes, isNull);
    });

    test("drops the event and keeps its title as the block's own", () async {
      seedPlan([_standalone().copyWith(eventId: 'event-walk')]);

      final unlinked = await actions().unlinkBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      );

      expect(blockOf(unlinked, 'block-plain'), _standalone());
    });

    test('refuses a block that is not linked', () async {
      seedPlan([_standalone()]);
      await expectLater(
        () => actions().unlinkBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
        refusal('is not linked'),
      );
    });
  });

  group('createEventForBlock', () {
    test('makes an event named, filed and timed after the block, and links '
        'it', () async {
      seedPlan([_standalone()]);
      plannable('work');

      final created = await actions().createEventForBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      );

      expect(createdEvents, [
        (
          title: 'Draft the launch memo',
          categoryId: 'work',
          start: DateTime(2026, 5, 25, 9),
          end: DateTime(2026, 5, 25, 10, 30),
        ),
      ]);
      expect(created.event.meta.id, 'event-new');
      expect(blockOf(created.plan, 'block-plain').eventId, 'event-new');
      expect(upserted.single, created.plan);
    });

    test('an event created but not linked is reported with its id', () async {
      seedPlan([_standalone()]);
      eventResult = (event) {
        seedPlan([_standalone().copyWith(eventId: 'event-other')]);
        return event;
      };

      await expectLater(
        actions().createEventForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
        throwsA(
          isA<DayAgentCreatedNotLinkedException>().having(
            (e) => e.entryId,
            'entryId',
            'event-new',
          ),
        ),
      );
      expect(upserted, isEmpty);
    });

    test('a link that was saved but not queued for sync is a link', () async {
      seedPlan([_standalone()]);
      when(() => syncService.upsertEntity(any()))
          .thenAnswer((invocation) async {
            final entity =
                invocation.positionalArguments.single as AgentDomainEntity;
            entities[entity.id] = entity;
            throw StateError('outbox full');
          });

      final created = await actions().createEventForBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      );

      expect(created.event.meta.id, 'event-new');
      expect(blockOf(created.plan, 'block-plain').eventId, 'event-new');
    });

    test('still names the entry it made when the plan cannot be read '
        'back', () async {
      seedPlan([_standalone()]);
      when(() => syncService.upsertEntity(any())).thenAnswer((_) async {
        when(
          () => agentRepository.getEntity(any()),
        ).thenThrow(StateError('database closed'));
        throw StateError('outbox full');
      });

      await expectLater(
        actions().createEventForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
        throwsA(
          isA<DayAgentCreatedNotLinkedException>()
              .having((e) => e.entryId, 'entryId', 'event-new')
              .having((e) => '${e.cause}', 'cause', contains('outbox full')),
        ),
      );
    });

    test('refuses a block that is linked already, and an event that could '
        'not be made', () async {
      seedPlan([_linked(), _standalone()]);
      eventResult = (_) => null;
      for (final (blockId, why) in [
        ('block-linked', 'already linked'),
        ('block-plain', 'could not create an entry'),
      ]) {
        await expectLater(
          actions().createEventForBlock(
            agentId: _agentId,
            dayId: _dayId,
            blockId: blockId,
          ),
          refusal(why),
        );
      }
      expect(upserted, isEmpty);
    });
  });

  group('createTaskForBlock', () {
    test("starts the category's default agent on the new task at once — the "
        'user asked for this task', () async {
      seedPlan([_standalone()]);
      when(() => journalDb.getCategoryById('work')).thenAnswer(
        (_) async => EntityDefinition.categoryDefinition(
          id: 'work',
          createdAt: _now,
          updatedAt: _now,
          name: 'Work',
          vectorClock: null,
          private: false,
          active: true,
          defaultTemplateId: 'template-work',
        ) as CategoryDefinition,
      );
      final taskAgentService = MockTaskAgentService();
      when(
        () => taskAgentService.createTaskAgent(
          taskId: any(named: 'taskId'),
          templateId: any(named: 'templateId'),
          profileId: any(named: 'profileId'),
          setupOrigin: any(named: 'setupOrigin'),
          setupOriginEntityId: any(named: 'setupOriginEntityId'),
          allowedCategoryIds: any(named: 'allowedCategoryIds'),
          awaitContent: any(named: 'awaitContent'),
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      ).thenAnswer(
        (_) async => makeTestIdentity(id: 'agent-1', agentId: 'agent-1'),
      );

      await actions(taskAgentService: taskAgentService).createTaskForBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      );

      verify(
        () => taskAgentService.createTaskAgent(
          taskId: 'task-new',
          templateId: 'template-work',
          profileId: any(named: 'profileId'),
          setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
          setupOriginEntityId: 'work',
          allowedCategoryIds: {'work'},
          // ignore: avoid_redundant_argument_values
          awaitContent: false,
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      ).called(1);
    });

    test('an agent that fails to start is logged; the task stays made and '
        'linked', () async {
      seedPlan([_standalone()]);
      when(() => journalDb.getCategoryById('work')).thenAnswer(
        (_) async => EntityDefinition.categoryDefinition(
          id: 'work',
          createdAt: _now,
          updatedAt: _now,
          name: 'Work',
          vectorClock: null,
          private: false,
          active: true,
          defaultTemplateId: 'template-work',
        ) as CategoryDefinition,
      );
      final taskAgentService = MockTaskAgentService();
      when(
        () => taskAgentService.createTaskAgent(
          taskId: any(named: 'taskId'),
          templateId: any(named: 'templateId'),
          profileId: any(named: 'profileId'),
          setupOrigin: any(named: 'setupOrigin'),
          setupOriginEntityId: any(named: 'setupOriginEntityId'),
          allowedCategoryIds: any(named: 'allowedCategoryIds'),
          awaitContent: any(named: 'awaitContent'),
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      ).thenThrow(StateError('no template'));
      final logger = MockDomainLogger();

      final created =
          await actions(
            taskAgentService: taskAgentService,
            domainLogger: logger,
          ).createTaskForBlock(
            agentId: _agentId,
            dayId: _dayId,
            blockId: 'block-plain',
          );

      expect(blockOf(created.plan, 'block-plain').taskId, 'task-new');
      verify(
        () => logger.error(
          any(),
          any(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          message: any(named: 'message', that: contains('agent')),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test('links on the plan as it is after the task exists', () async {
      seedPlan([_standalone()]);
      // Another writer changes the plan while the task is being created.
      factoryResult = () {
        seedPlan([_standalone(), _buffer()]);
        return _task(id: 'task-new', title: 'Draft the launch memo');
      };

      final created = await actions().createTaskForBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      );

      expect(
        created.plan.data.plannedBlocks.map((block) => block.id),
        ['block-plain', 'block-buffer'],
      );
      expect(blockOf(created.plan, 'block-plain').taskId, 'task-new');
    });

    test('a task created but not linked is reported with its id', () async {
      seedPlan([_standalone()]);
      when(
        () => syncService.upsertEntity(any()),
      ).thenThrow(StateError('disk full'));

      await expectLater(
        actions().createTaskForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
        throwsA(
          isA<DayAgentCreatedNotLinkedException>()
              .having((e) => e.entryId, 'entryId', 'task-new')
              .having((e) => e.blockId, 'blockId', 'block-plain')
              .having((e) => e.cause, 'cause', isA<StateError>())
              .having(
                (e) => e.toString(),
                'toString',
                contains('task-new was created'),
              ),
        ),
      );
    });

    test('a block that gained a task meanwhile is not taken over', () async {
      seedPlan([_standalone()]);
      factoryResult = () {
        seedPlan([_standalone().copyWith(taskId: 'task-other')]);
        return _task(id: 'task-new');
      };

      await expectLater(
        actions().createTaskForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
        throwsA(
          isA<DayAgentCreatedNotLinkedException>().having(
            (e) => e.entryId,
            'entryId',
            'task-new',
          ),
        ),
      );
      expect(upserted, isEmpty);
    });

    test('makes a task named, filed and estimated after the block, and '
        'links it', () async {
      seedPlan([_standalone()]);
      plannable('work');

      final created = await actions().createTaskForBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      );

      expect(createdTasks, [
        (
          title: 'Draft the launch memo',
          categoryId: 'work',
          estimateMinutes: 90,
        ),
      ]);
      expect(created.task.meta.id, 'task-new');
      expect(blockOf(created.plan, 'block-plain').taskId, 'task-new');
      expect(upserted.single, created.plan);
    });

    test('refuses a block that already has a task, has no title, or could '
        'not get one', () async {
      seedPlan([
        _linked(),
        _standalone().copyWith(id: 'block-untitled', title: ' '),
        _standalone(),
      ]);
      await expectLater(
        () => actions().createTaskForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-linked',
        ),
        refusal('already linked'),
      );
      await expectLater(
        () => actions().createTaskForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-untitled',
        ),
        refusal('no title'),
      );
      factoryResult = () => null;
      await expectLater(
        () => actions().createTaskForBlock(
          agentId: _agentId,
          dayId: _dayId,
          blockId: 'block-plain',
        ),
        refusal('could not create an entry'),
      );
      expect(upserted, isEmpty);
    });

    test(
      'refuses buffers and calendar blocks before creating anything',
      () async {
        seedPlan([_buffer(), _calendar()]);
        await expectLater(
          () => actions().createTaskForBlock(
            agentId: _agentId,
            dayId: _dayId,
            blockId: 'block-buffer',
          ),
          refusal('is a buffer'),
        );
        expect(createdTasks, isEmpty);
      },
    );
  });

  test('refuses an unknown agent', () async {
    seedPlan([_standalone()]);
    entities.remove(_agentId);
    await expectLater(
      () => actions().removeBlock(
        agentId: _agentId,
        dayId: _dayId,
        blockId: 'block-plain',
      ),
      refusal('agent $_agentId not found'),
    );
  });
}
