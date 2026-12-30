import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_drafts.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../agents/test_data/entity_factories.dart';

const _dayId = 'dayplan-2026-06-08';
const _planId = 'day_agent_plan:$_dayId';
final String _agentId = perDayAgentId(_dayId);
final _now = DateTime(2026, 6, 8, 7);

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);

PlannedBlock _block(String id, String title, int hour, {String? taskId}) =>
    PlannedBlock(
      id: id,
      categoryId: 'ops',
      startTime: _at(hour),
      endTime: _at(hour + 1),
      title: title,
      taskId: taskId,
      reason: 'It fits.',
    );

Map<String, Object?> _raw(
  String title,
  int hour, {
  String? id,
  String? taskId,
  String? userTime,
}) => {
  'id': ?id,
  'title': title,
  'categoryId': 'ops',
  'taskId': ?taskId,
  'start': _at(hour).toIso8601String(),
  'end': _at(hour + 1).toIso8601String(),
  'type': 'ai',
  'reason': 'Why $title',
  'userTime': ?userTime,
};

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository agentRepository;
  late MockAgentSyncService syncService;
  late MockJournalDb journalDb;
  late Map<String, AgentDomainEntity> entities;
  late List<String> notified;
  late DayAgentPlanService service;

  DayPlanEntity? plan() => switch (entities[_planId]) {
    final DayPlanEntity plan when plan.deletedAt == null => plan,
    _ => null,
  };
  List<String> planned() => [
    for (final block in plan()?.data.plannedBlocks ?? const <PlannedBlock>[])
      '${block.title} ${block.startTime.hour}',
  ];
  ChangeSetEntity set(String id) => entities[id]! as ChangeSetEntity;

  void seedPlan(List<PlannedBlock> blocks) {
    entities[_planId] = AgentDomainEntity.dayPlan(
      id: _planId,
      agentId: _agentId,
      dayId: _dayId,
      planDate: DateTime(2026, 6, 8),
      data: DayPlanData(
        planDate: DateTime(2026, 6, 8),
        status: const DayPlanStatus.draft(),
        plannedBlocks: blocks,
      ),
      createdAt: _now,
      updatedAt: _now,
      vectorClock: null,
    );
  }

  Future<DayAgentDirectToolResult> call(
    List<Map<String, Object?>> blocks, {
    bool draftWaits = true,
  }) => withClock(
    Clock.fixed(_now),
    () => service.executeTool(
      agentId: _agentId,
      threadId: 'thread',
      runKey: 'run',
      toolName: DayAgentToolNames.draftDayPlan,
      args: {'dayId': _dayId, 'dayLabel': 'Launch day', 'blocks': blocks},
      draftWaits: draftWaits,
    ),
  );

  Future<ChangeSetEntity> draft(List<Map<String, Object?>> blocks) async {
    final result = await call(blocks);
    expect(result.success, isTrue, reason: result.output);
    final output = jsonDecode(result.output) as Map<String, Object?>;
    return set(output['changeSetId']! as String);
  }

  Future<ChangeSetEntity> save(String id, {List<String> open = const []}) =>
      withClock(
        Clock.fixed(_now),
        () => service.acceptPlanDiff(
          agentId: _agentId,
          changeSetId: id,
          leaveOpenTaskIds: open,
        ),
      );

  Future<ChangeSetEntity> undo(String id) => withClock(
    Clock.fixed(_now),
    () => service.drafts.undo(agentId: _agentId, changeSetId: id),
  );

  Matcher refusal(String fragment) => throwsA(
    isA<DayAgentCaptureException>().having(
      (e) => e.message,
      'message',
      contains(fragment),
    ),
  );

  setUp(() {
    agentRepository = MockAgentRepository();
    syncService = MockAgentSyncService();
    journalDb = MockJournalDb();
    notified = [];
    entities = {
      _agentId: makeTestIdentity(
        id: _agentId,
        agentId: _agentId,
        kind: AgentKinds.dayAgent,
        allowedCategoryIds: {'ops'},
      ),
    };
    when(() => agentRepository.getEntity(any())).thenAnswer(
      (invocation) async =>
          entities[invocation.positionalArguments.single as String],
    );
    when(
      () => agentRepository.getEntitiesByAgentIdAndSubtype(
        any(),
        type: any(named: 'type'),
        subtype: any(named: 'subtype'),
      ),
    ).thenAnswer(
      (invocation) async => [
        for (final entity in entities.values)
          if (entity.agentId == invocation.positionalArguments.single &&
              AgentDbConversions.entityType(entity) ==
                  invocation.namedArguments[#type] &&
              AgentDbConversions.entitySubtype(entity) ==
                  invocation.namedArguments[#subtype])
            entity,
      ],
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      entities[entity.id] = entity;
    });
    Task task(String id) => testTask.copyWith(
      meta: testTask.meta.copyWith(id: id, categoryId: 'ops'),
      data: testTask.data.copyWith(title: 'Task $id'),
    );
    when(() => journalDb.journalEntityMapForIds(any())).thenAnswer(
      (invocation) async => {
        for (final id
            in (invocation.positionalArguments.single as Iterable)
                .cast<String>())
          id: task(id),
      },
    );
    when(() => journalDb.journalEntityById(any())).thenAnswer(
      (invocation) async => switch (invocation.positionalArguments.single) {
        'gone' => null,
        final String id => task(id),
        _ => null,
      },
    );
    service = DayAgentPlanService(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      domainLogger: MockDomainLogger(),
      onPersistedStateChanged: notified.add,
    );
  });

  group('drafting in the chat', () {
    test('writes no plan: the day waits as changes to it, and the planner is '
        'told it is not saved', () async {
      final result = await call([
        _raw('Weigh the fish', 9, userTime: '09:00'),
        _raw('Count the eggs', 11),
      ]);
      final output = jsonDecode(result.output) as Map<String, Object?>;
      final waiting = set(output['changeSetId']! as String);

      expect(plan(), isNull);
      expect(output['status'], 'notSaved');
      expect(isPlanDraftId(waiting.id), isTrue);
      expect(waiting.taskId, _planId);
      expect(waiting.status, ChangeSetStatus.pending);
      expect(
        [
          for (final item in waiting.items)
            (
              item.toolName,
              item.args['title'],
              item.args['reason'],
              item.args[PlanItemArgs.userTimed],
            ),
        ],
        [
          ('add_block', 'Weigh the fish', 'Why Weigh the fish', true),
          ('add_block', 'Count the eggs', 'Why Count the eggs', null),
        ],
      );
      expect(notified, containsAll([_agentId, waiting.id]));
    });

    test(
      'keeps the energy the planner saw in the day until it is saved',
      () async {
        final result = await withClock(
          Clock.fixed(_now),
          () => service.executeTool(
            agentId: _agentId,
            threadId: 'thread',
            runKey: 'run',
            toolName: DayAgentToolNames.draftDayPlan,
            args: {
              'dayId': _dayId,
              'blocks': [_raw('Weigh the fish', 9)],
              'energyBands': [
                {
                  'start': _at(9).toIso8601String(),
                  'end': _at(11).toIso8601String(),
                  'level': 'high',
                  'label': 'Fresh',
                },
              ],
            },
            draftWaits: true,
          ),
        );
        final output = jsonDecode(result.output) as Map<String, Object?>;
        await save(output['changeSetId']! as String);
        final band = plan()!.energyBands.single;
        expect(
          (band.start, band.end, band.level),
          (_at(9), _at(11), DayAgentEnergyLevel.high),
        );
      },
    );

    test('outside the chat it still writes the plan', () async {
      await call([_raw('Weigh the fish', 9)], draftWaits: false);
      expect(planned(), ['Weigh the fish 9']);
    });

    test('against a saved plan it is only what differs: matched by id, by '
        'task, then by title', () async {
      seedPlan([
        _block('a', 'Weigh the fish', 9),
        _block('b', 'Task t1', 10, taskId: 't1'),
        _block('c', 'Count the eggs', 11),
        _block('d', 'Sweep the ice', 13),
      ]);
      final waiting = await draft([
        _raw('Weigh the fish', 9, id: 'a'),
        _raw('Task t1', 14, taskId: 't1'),
        _raw('count the eggs ', 15),
        _raw('Polish the medals', 16),
      ]);
      expect(
        [
          for (final item in waiting.items)
            (item.toolName, item.args['blockId'] ?? item.args['title']),
        ],
        [
          ('move_block', 'b'),
          ('move_block', 'c'),
          ('add_block', 'Polish the medals'),
          ('drop_block', 'd'),
        ],
      );
      await save(waiting.id);
      expect(planned(), [
        'Weigh the fish 9',
        'Task t1 14',
        'count the eggs 15',
        'Polish the medals 16',
      ]);
    });

    test("an event's block is matched by its event, not by a title another "
        'block shares', () async {
      seedPlan([
        _block('plain', 'Ice walk', 9),
        _block('held', 'Ice walk', 10).copyWith(eventId: 'event-walk'),
      ]);
      final waiting = await draft([_raw('Ice walk', 15)]);
      expect(
        [for (final i in waiting.items) (i.toolName, i.args['blockId'])],
        [('move_block', 'held'), ('drop_block', 'plain')],
      );
      await save(waiting.id);
      final block = plan()!.data.plannedBlocks.single;
      expect((block.eventId, block.startTime), ('event-walk', _at(15)));

      // Undo brings back both, the event with its block.
      await undo(waiting.id);
      expect(
        {for (final b in plan()!.data.plannedBlocks) b.id: b.eventId},
        {'plain': null, 'held': 'event-walk'},
      );
    });

    test(
      'a draft equal to the plan is refused: there is nothing to save',
      () async {
        seedPlan([_block('a', 'Weigh the fish', 9)]);
        final result = await call([_raw('Weigh the fish', 9, id: 'a')]);
        expect(result.success, isFalse);
        expect(result.output, contains('nothing for the user to save'));
      },
    );

    test('a new draft retires the one waiting and remembers what the user '
        'took off it', () async {
      final first = await draft([
        _raw('Weigh the fish', 9),
        _raw('Task t1', 10, taskId: 't1'),
      ]);
      await service.drafts.setRemoved(
        changeSetId: first.id,
        index: 1,
        removed: true,
      );
      final second = await draft([_raw('Weigh the fish', 12)]);

      expect(
        set(first.id).items.map((item) => item.status).toSet(),
        {ChangeItemStatus.retracted},
      );
      expect(DayAgentPlanDrafts.setAsideIn(second), [
        (title: 'Task t1', taskId: 't1'),
      ]);
      expect(
        [
          for (final waiting in await service.pendingPlanDiffsForDay(
            agentId: _agentId,
            dayId: _dayId,
          ))
            waiting.id,
        ],
        [second.id],
      );
      // Asked for again, it is no longer set aside.
      final third = await draft([_raw('Task t1', 15, taskId: 't1')]);
      expect(DayAgentPlanDrafts.setAsideIn(third), isEmpty);
    });
  });

  group('the card', () {
    test('a row taken off stays, can be put back, and is left out when the '
        'rest is saved', () async {
      final waiting = await draft([
        _raw('Weigh the fish', 9),
        _raw('Count the eggs', 11),
        _raw('Sweep the ice', 13),
      ]);
      Future<void> remove(int index, {required bool removed}) =>
          service.drafts.setRemoved(
            changeSetId: waiting.id,
            index: index,
            removed: removed,
          );
      await remove(0, removed: true);
      await remove(1, removed: true);
      await remove(1, removed: false);
      expect(
        set(waiting.id).items.map(isRemovedPlanItem),
        [true, false, false],
      );
      expect(
        planBlocksAfter(const [], set(waiting.id).items).map((b) => b.title),
        ['Count the eggs', 'Sweep the ice'],
      );

      final saved = await save(waiting.id);
      expect(planned(), ['Count the eggs 11', 'Sweep the ice 13']);
      expect(plan()!.data.dayLabel, 'Launch day');
      expect(plan()!.runKey, 'run');
      expect(saved.status, ChangeSetStatus.resolved);
      expect(saved.items.map((item) => item.status), [
        ChangeItemStatus.rejected,
        ChangeItemStatus.confirmed,
        ChangeItemStatus.confirmed,
      ]);
      expect(
        [
          for (var i = 0; i < 3; i++)
            (entities['${waiting.id}:decision:$i']! as ChangeDecisionEntity)
                .verdict,
        ],
        [
          ChangeDecisionVerdict.rejected,
          ChangeDecisionVerdict.confirmed,
          ChangeDecisionVerdict.confirmed,
        ],
      );
      await expectLater(
        remove(1, removed: true),
        refusal('no longer waits'),
      );
    });

    test('a slot takes a due task, and a row taken off for that task comes '
        'back there', () async {
      final waiting = await draft([
        _raw('Weigh the fish', 9),
        _raw('Task t1', 11, taskId: 't1'),
      ]);
      await service.drafts.fillSlot(
        changeSetId: waiting.id,
        taskId: 't2',
        start: _at(10),
        end: _at(10, 30),
      );
      await service.drafts.setRemoved(
        changeSetId: waiting.id,
        index: 1,
        removed: true,
      );
      await service.drafts.fillSlot(
        changeSetId: waiting.id,
        taskId: 't1',
        start: _at(10, 30),
        end: _at(11),
      );
      expect(set(waiting.id).items, hasLength(3));
      expect(set(waiting.id).items.last.proposalId, isNotNull);
      await save(waiting.id);
      expect(
        [
          for (final block in plan()!.data.plannedBlocks)
            (block.title, block.startTime, block.taskId),
        ],
        [
          ('Weigh the fish', _at(9), null),
          ('Task t2', _at(10), 't2'),
          ('Task t1', _at(10, 30), 't1'),
        ],
      );
      await expectLater(
        service.drafts.fillSlot(
          changeSetId: waiting.id,
          taskId: 'gone',
          start: _at(10),
          end: _at(11),
        ),
        refusal('cannot plan task gone'),
      );
    });

    test(
      'saving records the due tasks left open, but not one it plans',
      () async {
        final waiting = await draft([_raw('Task t1', 9, taskId: 't1')]);
        final saved = await save(waiting.id, open: ['t1', 't2', 't3']);
        expect(plan()!.data.leftOpenTaskIds, ['t2', 't3']);
        expect(saved.items.first.args[PlanItemArgs.leftOpen], ['t2', 't3']);
        // Planning one later takes it off the list.
        final change = await service.proposePlanDiff(
          agentId: _agentId,
          threadId: 'thread',
          runKey: 'run',
          dayId: _dayId,
          rawChanges: [
            {
              'action': 'added',
              'reason': 'There is room now.',
              'to': {..._raw('Task t2', 15, taskId: 't2')}..remove('userTime'),
            },
          ],
        );
        await save(change.id);
        expect(plan()!.data.leftOpenTaskIds, ['t3']);
      },
    );
  });

  test('a card saved row by row keeps waiting with the others, and a newer '
      'draft retires only those', () async {
    Future<ChangeSetEntity> saveRow(
      String id,
      int index, {
      List<String> open = const [],
    }) => withClock(
      Clock.fixed(_now),
      () => service.acceptPlanDiff(
        agentId: _agentId,
        changeSetId: id,
        itemIndices: [index],
        leaveOpenTaskIds: open,
      ),
    );
    final first = await draft([
      _raw('Weigh the fish', 9),
      _raw('Count the eggs', 11),
      _raw('Sweep the ice', 13),
    ]);
    await saveRow(first.id, 0);
    await saveRow(first.id, 1, open: ['t2']);
    expect(plan()!.data.leftOpenTaskIds, ['t2']);
    final taken = await service.drafts.setRemoved(
      changeSetId: first.id,
      index: 2,
      removed: true,
    );
    expect(isRemovedPlanItem(taken.items.last), isTrue);

    final second = await draft([
      _raw('Weigh the fish', 9),
      _raw('Count the eggs', 15),
    ]);
    expect(
      [for (final item in set(first.id).items) item.status],
      [
        ChangeItemStatus.confirmed,
        ChangeItemStatus.confirmed,
        ChangeItemStatus.retracted,
      ],
    );

    // With the newer draft let go, the saved rows can be taken back; the
    // retired one stays gone.
    await service.revertPlanDiff(agentId: _agentId, changeSetId: second.id);
    final reopened = await undo(first.id);
    expect(plan(), isNull);
    expect(
      [for (final item in reopened.items) item.status],
      [
        ChangeItemStatus.pending,
        ChangeItemStatus.pending,
        ChangeItemStatus.retracted,
      ],
    );
  });

  test('a change that is not on the card, and a card that does not exist, '
      'are refused', () async {
    final waiting = await draft([_raw('Weigh the fish', 9)]);
    Future<ChangeSetEntity> remove(String id, int index) =>
        service.drafts.setRemoved(changeSetId: id, index: index, removed: true);
    await expectLater(
      remove(waiting.id, 1),
      refusal('no longer waits for a decision'),
    );
    await expectLater(remove('plan_draft:none', 0), refusal('not found'));
    expect(set(waiting.id), waiting);
  });

  test('work without a task that was taken off stays off by its title, until '
      'it is drafted again', () async {
    final first = await draft([
      _raw('Weigh the fish', 9),
      _raw('Count the eggs', 11),
    ]);
    await service.drafts.setRemoved(
      changeSetId: first.id,
      index: 1,
      removed: true,
    );
    List<String> setAside(ChangeSetEntity draft) => [
      for (final gone in DayAgentPlanDrafts.setAsideIn(draft)) gone.title,
    ];
    final second = await draft([_raw('Weigh the fish', 10)]);
    expect(setAside(second), ['Count the eggs']);
    final third = await draft([
      _raw('Weigh the fish', 10),
      _raw('count the eggs', 12),
    ]);
    expect(setAside(third), isEmpty);
  });

  group('undo', () {
    test('of a first save takes the plan back and the card waits again; '
        'saved once more, the same blocks return', () async {
      final waiting = await draft([
        _raw('Weigh the fish', 9),
        _raw('Count the eggs', 11),
      ]);
      await save(waiting.id, open: ['t2']);
      final blockIds = [for (final b in plan()!.data.plannedBlocks) b.id];

      final reopened = await undo(waiting.id);
      expect(plan(), isNull);
      expect(reopened.status, ChangeSetStatus.pending);
      expect(
        reopened.items.first.args.keys,
        isNot(contains(PlanItemArgs.leftOpen)),
      );
      expect(
        (entities['${waiting.id}:decision:0']! as ChangeDecisionEntity).verdict,
        ChangeDecisionVerdict.deferred,
      );

      await save(waiting.id);
      expect([for (final b in plan()!.data.plannedBlocks) b.id], blockIds);
      expect(plan()!.data.leftOpenTaskIds, isEmpty);
    });

    test('of changes puts every block back as it was and keeps what the user '
        'added since', () async {
      final before = [
        _block('a', 'Weigh the fish', 9),
        _block('b', 'Count the eggs', 10),
        _block('c', 'Sweep the ice', 11),
      ];
      seedPlan(before);
      final waiting = await draft([
        _raw('Weigh the fish', 14, id: 'a'),
        _raw('Count the eggs', 10, id: 'b'),
        _raw('Polish the medals', 16),
      ]);
      await save(waiting.id);
      final since = _block('e', 'Feed the choir', 18);
      final live = plan()!;
      entities[_planId] = live.copyWith(
        data: live.data.copyWith(
          plannedBlocks: [...live.data.plannedBlocks, since],
        ),
      );
      await undo(waiting.id);
      expect(plan()!.data.plannedBlocks, [...before, since]);
    });

    test('is not offered for a change saved without what it needs, nor while '
        'a newer draft waits', () async {
      seedPlan([_block('a', 'Weigh the fish', 9)]);
      final first = await draft([_raw('Weigh the fish', 14, id: 'a')]);
      final saved = await save(first.id);
      Future<bool> undoable(ChangeSetEntity set) =>
          service.drafts.canUndo(agentId: _agentId, set: set);
      expect(await undoable(saved), isTrue);
      expect(
        await undoable(
          saved.copyWith(
            items: [
              for (final item in saved.items)
                item.copyWith(
                  args: {...item.args}..remove(PlanItemArgs.before),
                ),
            ],
          ),
        ),
        isFalse,
      );
      await draft([_raw('Weigh the fish', 16, id: 'a')]);
      expect(await undoable(saved), isFalse);
      await expectLater(undo(first.id), refusal('can no longer be undone'));
      expect(planned(), ['Weigh the fish 14']);
    });

    test('is not offered once a later save or the user changed one of its '
        'blocks, and overwrites nothing', () async {
      Future<bool> undoable(String id) =>
          service.drafts.canUndo(agentId: _agentId, set: set(id));
      final first = await draft([
        _raw('Weigh the fish', 9, id: 'a'),
        _raw('Count the eggs', 11),
      ]);
      await save(first.id);
      final fish = plan()!.data.plannedBlocks.first.id;

      final second = await draft([
        _raw('Weigh the fish', 14, id: fish),
        _raw('Count the eggs', 11),
      ]);
      await save(second.id);
      expect(await undoable(second.id), isTrue);
      expect(await undoable(first.id), isFalse);
      await expectLater(undo(first.id), refusal('can no longer be undone'));
      expect(planned(), ['Count the eggs 11', 'Weigh the fish 14']);

      // Back where the first save left it, that one can be undone again.
      await undo(second.id);
      await service.revertPlanDiff(agentId: _agentId, changeSetId: second.id);
      expect(await undoable(first.id), isTrue);

      final live = plan()!;
      entities[_planId] = live.copyWith(
        data: live.data.copyWith(
          plannedBlocks: [
            for (final block in live.data.plannedBlocks)
              if (block.id == fish)
                block.copyWith(title: 'Weigh it')
              else
                block,
          ],
        ),
      );
      expect(await undoable(first.id), isFalse);
    });

    test('of a dropped block is refused once that block is back', () async {
      final a = _block('a', 'Weigh the fish', 9);
      final b = _block('b', 'Count the eggs', 10);
      seedPlan([a, b]);
      final waiting = await draft([_raw('Weigh the fish', 9, id: 'a')]);
      final saved = await save(waiting.id);
      expect(planned(), ['Weigh the fish 9']);
      expect(
        await service.drafts.canUndo(agentId: _agentId, set: saved),
        isTrue,
      );
      seedPlan([a, b]);
      expect(
        await service.drafts.canUndo(agentId: _agentId, set: saved),
        isFalse,
      );
      entities.remove(_planId);
      expect(
        await service.drafts.canUndo(agentId: _agentId, set: saved),
        isFalse,
      );
    });

    test('leaves a task open again that was left open before the save gave it '
        'a slot', () async {
      seedPlan([_block('a', 'Weigh the fish', 9)]);
      final live = plan()!;
      entities[_planId] = live.copyWith(
        data: live.data.copyWith(leftOpenTaskIds: ['t2', 't3']),
      );
      final waiting = await draft([
        _raw('Weigh the fish', 9, id: 'a'),
        _raw('Task t2', 11, taskId: 't2'),
      ]);
      await save(waiting.id);
      expect(plan()!.data.leftOpenTaskIds, ['t3']);

      final reopened = await undo(waiting.id);
      expect(plan()!.data.leftOpenTaskIds, unorderedEquals(['t2', 't3']));
      expect(
        reopened.items.first.args.keys,
        isNot(contains(PlanItemArgs.scheduledLeftOpen)),
      );
    });

    test('of a discarded draft brings its rows back', () async {
      final waiting = await draft([_raw('Weigh the fish', 9)]);
      await service.revertPlanDiff(
        agentId: _agentId,
        changeSetId: waiting.id,
      );
      expect(plan(), isNull);
      expect(set(waiting.id).items.single.status, ChangeItemStatus.rejected);
      final reopened = await undo(waiting.id);
      expect(reopened.items.single.status, ChangeItemStatus.pending);
      expect(plan(), isNull);
    });
  });
}
