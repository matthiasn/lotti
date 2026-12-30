import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart'
    show PlanItemArgs;
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/real_day_agent.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../categories/test_utils.dart';

final _asOf = DateTime(2026, 5, 25, 9);

DayPlanEntity buildDayPlan({
  required String agentId,
  required String dayId,
  DateTime? updatedAt,
  List<PlannedBlock> blocks = const <PlannedBlock>[],
  int capacityMinutes = 480,
  int scheduledMinutes = 0,
}) {
  final timestamp = updatedAt ?? _asOf;
  return AgentDomainEntity.dayPlan(
    id: 'day_agent_plan:$dayId',
    agentId: agentId,
    dayId: dayId,
    planDate: DateTime(_asOf.year, _asOf.month, _asOf.day),
    data: DayPlanData(
      planDate: DateTime(_asOf.year, _asOf.month, _asOf.day),
      status: const DayPlanStatus.draft(),
      plannedBlocks: blocks,
    ),
    capacityMinutes: capacityMinutes,
    scheduledMinutes: scheduledMinutes,
    createdAt: timestamp,
    updatedAt: timestamp,
    vectorClock: null,
  ) as DayPlanEntity;
}

ChangeSetEntity buildChangeSet({
  required String agentId,
  String id = 'diff-001',
  List<ChangeItem> items = const <ChangeItem>[],
}) {
  return AgentDomainEntity.changeSet(
    id: id,
    agentId: agentId,
    taskId: 'day_agent_plan:${dayAgentIdForDate(_asOf)}',
    threadId: 'thread-001',
    runKey: 'run-001',
    status: ChangeSetStatus.pending,
    items: items,
    createdAt: _asOf,
    vectorClock: null,
  ) as ChangeSetEntity;
}

PlanDiff buildDiff({String id = 'diff-001'}) => PlanDiff(
  id: id,
  changes: const <PlanDiffChange>[],
  currentPlan: DraftPlan(
    dayDate: _asOf,
    blocks: const <TimeBlock>[],
    bands: const <EnergyBand>[],
    capacityMinutes: 480,
    scheduledMinutes: 0,
  ),
);

/// Shared mock + adapter scaffolding used by every group in this file.
class _TestBench {
  new _()
    : planService = MockDayAgentPlanService(),
      dayAgentService = MockDayAgentService(),
      journalDb = MockJournalDb();

  factory create() => _TestBench._();

  final MockDayAgentPlanService planService;
  final MockDayAgentService dayAgentService;
  final MockJournalDb journalDb;

  late final RealDayAgent adapter = RealDayAgent(
    planService: planService,
    dayAgentService: dayAgentService,
    journalDb: journalDb,
  );
}

void main() {
  setUpAll(registerAllFallbackValues);

  group('RealDayAgent plan cards', () {
    late _TestBench bench;
    late MockDayAgentPlanDrafts drafts;

    setUp(() {
      bench = _TestBench.create();
      drafts = MockDayAgentPlanDrafts();
      when(() => bench.planService.drafts).thenReturn(drafts);
      when(
        () => drafts.canUndo(
          agentId: any(named: 'agentId'),
          set: any(named: 'set'),
        ),
      ).thenAnswer((_) async => false);
    });

    test('pending changes carry their stored item index, past decided and '
        'unprojectable items', () async {
      const agentId = 'day-agent-001';
      when(
        () => bench.journalDb.getCategoryById(any()),
      ).thenAnswer((_) async => null);
      final dayId = dayAgentIdForDate(_asOf);
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.planService.draftPlanForDay(agentId: agentId, dayId: dayId),
      ).thenAnswer(
        (_) async => buildDayPlan(
          agentId: agentId,
          dayId: dayId,
          blocks: [
            PlannedBlock(
              id: 'block-walk',
              categoryId: 'ops',
              startTime: _asOf,
              endTime: _asOf.add(const Duration(hours: 1)),
              title: 'Ice walk',
              eventId: 'event-1',
            ),
          ],
        ),
      );
      ChangeItem drop(String title, ChangeItemStatus status) => ChangeItem(
        toolName: 'drop_block',
        humanSummary: title,
        args: <String, dynamic>{
          'title': title,
          'reason': 'r',
          if (status == ChangeItemStatus.pending) ...{
            'blockId': 'block-walk',
            'taskId': 'task-1',
          },
        },
        status: status,
      );
      when(
        () => bench.planService.pendingPlanDiffsForDay(
          agentId: agentId,
          dayId: dayId,
        ),
      ).thenAnswer(
        (_) async => [
          buildChangeSet(
            agentId: agentId,
            items: [
              drop('Accepted', ChangeItemStatus.confirmed),
              const ChangeItem(
                toolName: 'unknown_tool',
                humanSummary: 'Not a block change',
                args: <String, dynamic>{},
              ),
              drop('Still open', ChangeItemStatus.pending),
            ],
          ),
        ],
      );

      final diffs = await bench.adapter.pendingDiffsForDate(_asOf);

      final changes = diffs.single.changes;
      expect(changes.map((c) => c.title), ['Accepted', 'Still open']);
      expect(changes.map((c) => c.itemIndex), [0, 2]);
      expect(changes.map((c) => c.eventId), [null, 'event-1']);
      expect(changes.last.taskId, isNull);
      expect(changes.map((c) => c.decision), [
        PlanDiffChangeDecision.accepted,
        PlanDiffChangeDecision.pending,
      ]);
    });

    test('diffForId reads a change set by id, decided or not, and only the '
        "day's own", () async {
      const agentId = 'day-agent-001';
      final dayId = dayAgentIdForDate(_asOf);
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.planService.draftPlanForDay(agentId: agentId, dayId: dayId),
      ).thenAnswer((_) async => buildDayPlan(agentId: agentId, dayId: dayId));
      final repository = MockAgentRepository();
      when(() => bench.planService.agentRepository).thenReturn(repository);
      final decided = buildChangeSet(
        agentId: agentId,
        id: 'decided',
        items: const [
          ChangeItem(
            toolName: 'drop_block',
            humanSummary: 'Walk',
            args: <String, dynamic>{'title': 'Walk', 'reason': 'r'},
            status: ChangeItemStatus.confirmed,
          ),
        ],
      ).copyWith(status: ChangeSetStatus.resolved);
      final foreign = buildChangeSet(
        agentId: agentId,
        id: 'foreign',
      ).copyWith(taskId: 'day_agent_plan:another-day');
      when(() => repository.getEntity('decided'))
          .thenAnswer((_) async => decided);
      when(() => repository.getEntity('foreign'))
          .thenAnswer((_) async => foreign);
      when(() => repository.getEntity('gone')).thenAnswer((_) async => null);

      final diff = await bench.adapter.diffForId(_asOf, 'decided');

      expect(diff?.id, 'decided');
      expect(diff?.changes.single.decision, PlanDiffChangeDecision.accepted);
      expect(await bench.adapter.diffForId(_asOf, 'foreign'), isNull);
      expect(await bench.adapter.diffForId(_asOf, 'gone'), isNull);
    });

    test(
      'a task proposal is read, decided and recategorized on its day',
      () async {
        final dayId = dayAgentIdForDate(_asOf);
        final proposals = MockDayAgentTaskProposals();
        when(() => bench.planService.taskProposals).thenReturn(proposals);
        when(() => bench.journalDb.getCategoryById('ops')).thenAnswer(
          (_) async => CategoryTestUtils.createTestCategory(
            id: 'ops',
            name: 'Logistics',
            color: '#FF8800',
          ),
        );
        ChangeSetEntity proposal(ChangeItemStatus status) => buildChangeSet(
          agentId: 'day-agent-001',
          id: 'day_task:legal',
          items: [
            ChangeItem(
              toolName: 'create_task',
              humanSummary: 'Ask Legal',
              status: status,
              args: <String, dynamic>{
                'title': 'Ask Legal whether a penguin is a passenger',
                'categoryId': 'ops',
                'estimateMinutes': 30,
                'due': '2026-06-08T23:59:00.000',
                'reason': 'Before the launch',
                if (status == ChangeItemStatus.confirmed)
                  'createdTaskId': 'task-legal',
              },
            ),
          ],
        ).copyWith(taskId: dayId);
        when(() => proposals.read(dayId, 'day_task:legal')).thenAnswer(
          (_) async => proposal(ChangeItemStatus.pending),
        );
        when(() => proposals.read(dayId, 'day_task:done')).thenAnswer(
          (_) async => proposal(ChangeItemStatus.confirmed),
        );
        when(() => proposals.read(dayId, 'day_task:skipped')).thenAnswer(
          (_) async => proposal(ChangeItemStatus.rejected),
        );
        when(() => proposals.read(dayId, 'gone')).thenAnswer((_) async => null);
        when(
          () => proposals.resolve(
            dayId: any(named: 'dayId'),
            id: any(named: 'id'),
            create: any(named: 'create'),
          ),
        ).thenAnswer((_) async => 'task-legal');
        when(
          () => proposals.recategorize(
            dayId: any(named: 'dayId'),
            id: any(named: 'id'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((_) async => proposal(ChangeItemStatus.pending));

        final pending = await bench.adapter.taskProposalForId(
          _asOf,
          'day_task:legal',
        );

        expect(pending?.title, 'Ask Legal whether a penguin is a passenger');
        expect(pending?.category.name, 'Logistics');
        expect(pending?.category.colorHex, 'FF8800');
        expect(pending?.decision, PlanDiffChangeDecision.pending);
        expect(pending?.estimateMinutes, 30);
        expect(pending?.due, DateTime(2026, 6, 8, 23, 59));
        expect(pending?.reason, 'Before the launch');
        expect(pending?.createdTaskId, isNull);
        final done = await bench.adapter.taskProposalForId(
          _asOf,
          'day_task:done',
        );
        expect(done?.decision, PlanDiffChangeDecision.accepted);
        expect(done?.createdTaskId, 'task-legal');
        expect(
          (await bench.adapter.taskProposalForId(
            _asOf,
            'day_task:skipped',
          ))?.decision,
          PlanDiffChangeDecision.rejected,
        );
        expect(await bench.adapter.taskProposalForId(_asOf, 'gone'), isNull);

        expect(
          await bench.adapter.resolveTaskProposal(
            _asOf,
            'day_task:legal',
            create: true,
          ),
          'task-legal',
        );
        verify(
          () => proposals.resolve(
            dayId: dayId,
            id: 'day_task:legal',
            create: true,
          ),
        ).called(1);
        await bench.adapter.recategorizeTaskProposal(
          _asOf,
          'day_task:legal',
          'habitat',
        );
        verify(
          () => proposals.recategorize(
            dayId: dayId,
            id: 'day_task:legal',
            categoryId: 'habitat',
          ),
        ).called(1);
      },
    );

    test(
      'a drafted day is read before the day has a plan, with who chose '
      'each time and what was taken off; changes to a plan need one',
      () async {
        const agentId = 'day-agent-001';
        final dayId = dayAgentIdForDate(_asOf);
        const draftId = '${planDraftIdPrefix}1';
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () =>
              bench.planService.draftPlanForDay(agentId: agentId, dayId: dayId),
        ).thenAnswer((_) async => null);
        ChangeItem add(String title, Map<String, dynamic> extra) => ChangeItem(
          toolName: 'add_block',
          humanSummary: title,
          args: <String, dynamic>{
            'title': title,
            'taskId': 'task-$title',
            'toStart': _asOf.copyWith(hour: 9).toIso8601String(),
            'toEnd': _asOf.copyWith(hour: 10).toIso8601String(),
            'reason': 'r',
            ...extra,
          },
        );
        final draft = buildChangeSet(
          agentId: agentId,
          id: draftId,
          items: [
            add('suggested', {
              PlanItemArgs.leftOpen: ['due-1', 'due-2'],
            }),
            add('asked', {PlanItemArgs.userTimed: true}),
            add('off', {PlanItemArgs.removed: true}),
            add('leaving', {'type': 'buffer'}),
          ],
        );
        when(
          () => bench.planService.pendingPlanDiffsForDay(
            agentId: agentId,
            dayId: dayId,
          ),
        ).thenAnswer((_) async => [draft, buildChangeSet(agentId: agentId)]);
        final repository = MockAgentRepository();
        when(() => bench.planService.agentRepository).thenReturn(repository);
        when(
          () => repository.getEntity(any()),
        ).thenAnswer((_) async => draft);
        final drafts = MockDayAgentPlanDrafts();
        when(() => bench.planService.drafts).thenReturn(drafts);
        when(
          () => drafts.canUndo(agentId: agentId, set: draft),
        ).thenAnswer((_) async => true);

        final diffs = await bench.adapter.pendingDiffsForDate(_asOf);
        final diff = diffs.single;
        expect(diff.id, draftId);
        expect(diff.isDraft, isTrue);
        expect(diff.currentPlan.blocks, isEmpty);
        expect(diff.leftOpenCount, 2);
        expect(
          diff.changes.map(
            (c) => (c.title, c.taskId, c.timeSuggested, c.removed, c.reason),
          ),
          [
            ('suggested', 'task-suggested', true, false, ''),
            ('asked', 'task-asked', false, false, ''),
            ('off', 'task-off', true, true, ''),
            ('leaving', 'task-leaving', true, false, ''),
          ],
        );
        expect(diff.changes.map((c) => c.buffer), [false, false, false, true]);

        final byId = await bench.adapter.diffForId(_asOf, draftId);
        expect(byId?.canUndo, isTrue);
        expect(byId?.replaced, isFalse);
        expect(await bench.adapter.diffForId(_asOf, 'diff-001'), isNull);
      },
    );

    test('what the card does goes to the plan service', () async {
      const agentId = 'day-agent-001';
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      final set = buildChangeSet(agentId: agentId);
      when(
        () => bench.planService.acceptPlanDiff(
          agentId: agentId,
          changeSetId: 'diff-001',
          leaveOpenTaskIds: ['due-1'],
        ),
      ).thenAnswer((_) async => set);
      when(
        () => bench.planService.revertPlanDiff(
          agentId: agentId,
          changeSetId: 'diff-001',
        ),
      ).thenAnswer((_) async => set);
      when(
        () => drafts.undo(agentId: agentId, changeSetId: 'diff-001'),
      ).thenAnswer((_) async => set);
      when(
        () => drafts.setRemoved(
          changeSetId: 'diff-001',
          index: 3,
          removed: true,
        ),
      ).thenAnswer((_) async => set);
      final start = _asOf.copyWith(hour: 18);
      final end = _asOf.copyWith(hour: 19);
      when(
        () => drafts.fillSlot(
          changeSetId: 'diff-001',
          taskId: 'due-2',
          start: start,
          end: end,
        ),
      ).thenAnswer((_) async => set);
      const change = PlanDiffChange(
        id: 'c',
        kind: PlanDiffChangeKind.dropped,
        title: 't',
        category: DayAgentCategory(id: 'c', name: 'c', colorHex: '3366CC'),
        reason: '',
        itemIndex: 3,
      );
      final diff = buildDiff();

      await bench.adapter.saveDiff(diff, leaveOpenTaskIds: ['due-1']);
      await bench.adapter.discardDiff(diff);
      await bench.adapter.undoDiff(diff);
      await bench.adapter.setChangeRemoved(diff, change, removed: true);
      await bench.adapter.addTaskToDiff(
        diff,
        taskId: 'due-2',
        start: start,
        end: end,
      );

      verifyInOrder([
        () => bench.planService.acceptPlanDiff(
          agentId: agentId,
          changeSetId: 'diff-001',
          leaveOpenTaskIds: ['due-1'],
        ),
        () => bench.planService.revertPlanDiff(
          agentId: agentId,
          changeSetId: 'diff-001',
        ),
        () => drafts.undo(agentId: agentId, changeSetId: 'diff-001'),
        () => drafts.setRemoved(
          changeSetId: 'diff-001',
          index: 3,
          removed: true,
        ),
        () => drafts.fillSlot(
          changeSetId: 'diff-001',
          taskId: 'due-2',
          start: start,
          end: end,
        ),
      ]);
    });

    test('a decision needs a day agent', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);
      for (final decide in [
        bench.adapter.saveDiff,
        bench.adapter.discardDiff,
        bench.adapter.undoDiff,
      ]) {
        await expectLater(
          decide(buildDiff()),
          throwsA(isA<DayAgentInteractionException>()),
        );
      }
    });
  });

  group('RealDayAgent.settleGoalOffer', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test("keeps the answer on the plan of the day's agent", () async {
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: 'day-agent-001',
          agentId: 'day-agent-001',
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.planService.settleGoalOffer(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
          goalId: any(named: 'goalId'),
        ),
      ).thenAnswer((_) async {});

      await bench.adapter.settleGoalOffer(_asOf, 'goal-fit');

      verify(
        () => bench.planService.settleGoalOffer(
          agentId: 'day-agent-001',
          dayId: dayAgentIdForDate(_asOf),
          goalId: 'goal-fit',
        ),
      ).called(1);
    });

    test('fails when the day has no agent', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);
      await expectLater(
        bench.adapter.settleGoalOffer(_asOf, 'goal-fit'),
        throwsA(isA<DayAgentInteractionException>()),
      );
    });
  });

  group('RealDayAgent.renameBlock', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test(
      'calls renameBlock on the plan service and projects the result',
      () async {
        const agentId = 'day-agent-001';
        final dayDate = DateTime(_asOf.year, _asOf.month, _asOf.day);
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.planService.renameBlock(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
            blockId: any(named: 'blockId'),
            title: any(named: 'title'),
          ),
        ).thenAnswer(
          (_) async => AgentDomainEntity.dayPlan(
            id: 'day_agent_plan:${dayAgentIdForDate(dayDate)}',
            agentId: agentId,
            dayId: dayAgentIdForDate(dayDate),
            planDate: dayDate,
            data: DayPlanData(
              planDate: dayDate,
              status: const DayPlanStatus.draft(),
              plannedBlocks: [
                PlannedBlock(
                  id: 'block_1',
                  categoryId: 'life',
                  startTime: dayDate.add(const Duration(hours: 12)),
                  endTime: dayDate.add(const Duration(hours: 13)),
                  title: 'Lunch with Sarah',
                ),
              ],
            ),
            scheduledMinutes: 60,
            createdAt: dayDate,
            updatedAt: dayDate,
            vectorClock: null,
          ) as DayPlanEntity,
        );
        when(
          () => bench.journalDb.getCategoryById(any()),
        ).thenAnswer((_) async => null);

        final plan = DraftPlan(
          dayDate: dayDate,
          blocks: const [],
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: 60,
        );

        final result = await bench.adapter.renameBlock(
          plan: plan,
          blockId: 'block_1',
          title: 'Lunch with Sarah',
        );

        expect(result.blocks.single.title, 'Lunch with Sarah');
        verify(
          () => bench.planService.renameBlock(
            agentId: agentId,
            dayId: dayAgentIdForDate(dayDate),
            blockId: 'block_1',
            title: 'Lunch with Sarah',
          ),
        ).called(1);
      },
    );

    test(
      'throws DayAgentInteractionException when no day-agent exists',
      () async {
        when(
          () => bench.dayAgentService.getDayAgentForDate(any()),
        ).thenAnswer((_) async => null);

        final plan = DraftPlan(
          dayDate: _asOf,
          blocks: const [],
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: 0,
        );

        await expectLater(
          bench.adapter.renameBlock(
            plan: plan,
            blockId: 'block_1',
            title: 'Renamed',
          ),
          throwsA(isA<DayAgentInteractionException>()),
        );
        verifyNever(
          () => bench.planService.renameBlock(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
            blockId: any(named: 'blockId'),
            title: any(named: 'title'),
          ),
        );
      },
    );
  });

  group('RealDayAgent.editBlock', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test('calls the plan service and projects the updated range', () async {
      const agentId = 'day-agent-001';
      const category = DayAgentCategory(
        id: 'life',
        name: 'Life',
        colorHex: '5ED4B7',
      );
      final dayDate = DateTime(_asOf.year, _asOf.month, _asOf.day);
      final start = dayDate.add(const Duration(hours: 10, minutes: 15));
      final end = dayDate.add(const Duration(hours: 11, minutes: 45));
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.planService.editBlock(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
          blockId: any(named: 'blockId'),
          start: any(named: 'start'),
          end: any(named: 'end'),
          title: any(named: 'title'),
          categoryId: any(named: 'categoryId'),
          onlyIfFree: any(named: 'onlyIfFree'),
        ),
      ).thenAnswer(
        (_) async => AgentDomainEntity.dayPlan(
          id: 'day_agent_plan:${dayAgentIdForDate(dayDate)}',
          agentId: agentId,
          dayId: dayAgentIdForDate(dayDate),
          planDate: dayDate,
          data: DayPlanData(
            planDate: dayDate,
            status: const DayPlanStatus.draft(),
            plannedBlocks: [
              PlannedBlock(
                id: 'block_1',
                categoryId: 'life',
                startTime: start,
                endTime: end,
                title: 'Lunch with Sarah',
              ),
            ],
          ),
          scheduledMinutes: 90,
          createdAt: dayDate,
          updatedAt: dayDate,
          vectorClock: null,
        ) as DayPlanEntity,
      );
      when(
        () => bench.journalDb.getCategoryById(any()),
      ).thenAnswer((_) async => null);
      final plan = DraftPlan(
        dayDate: dayDate,
        blocks: const [],
        bands: const [],
        capacityMinutes: 480,
        scheduledMinutes: 60,
      );

      final result = await bench.adapter.editBlock(
        plan: plan,
        blockId: 'block_1',
        start: start,
        end: end,
        title: 'Lunch with Sarah',
        category: category,
        onlyIfFree: true,
      );

      expect(result.blocks.single.start, start);
      expect(result.blocks.single.end, end);
      expect(result.scheduledMinutes, 90);
      verify(
        () => bench.planService.editBlock(
          agentId: agentId,
          dayId: dayAgentIdForDate(dayDate),
          blockId: 'block_1',
          start: start,
          end: end,
          title: 'Lunch with Sarah',
          categoryId: 'life',
          onlyIfFree: true,
        ),
      ).called(1);
    });

    test('throws when no day-agent exists', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);
      final plan = DraftPlan(
        dayDate: _asOf,
        blocks: const [],
        bands: const [],
        capacityMinutes: 480,
        scheduledMinutes: 0,
      );

      await expectLater(
        bench.adapter.editBlock(
          plan: plan,
          blockId: 'block_1',
          start: DateTime(2026, 5, 25, 10),
          end: DateTime(2026, 5, 25, 11),
        ),
        throwsA(isA<DayAgentInteractionException>()),
      );
      verifyNever(
        () => bench.planService.editBlock(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
          blockId: any(named: 'blockId'),
          start: any(named: 'start'),
          end: any(named: 'end'),
        ),
      );
    });
  });

  group('RealDayAgent block actions', () {
    late _TestBench bench;
    const agentId = 'day-agent-001';
    final dayDate = DateTime(_asOf.year, _asOf.month, _asOf.day);
    final dayId = dayAgentIdForDate(dayDate);
    final removed = PlannedBlock(
      id: 'block_1',
      categoryId: 'life',
      startTime: dayDate.add(const Duration(hours: 9)),
      endTime: dayDate.add(const Duration(hours: 10)),
      title: 'Lunch with Sarah',
    );
    final plan = DraftPlan(
      dayDate: dayDate,
      blocks: const [],
      bands: const [],
      capacityMinutes: 480,
      scheduledMinutes: 60,
    );

    DayPlanEntity entity(List<PlannedBlock> blocks) =>
        AgentDomainEntity.dayPlan(
          id: 'day_agent_plan:$dayId',
          agentId: agentId,
          dayId: dayId,
          planDate: dayDate,
          data: DayPlanData(
            planDate: dayDate,
            status: const DayPlanStatus.draft(),
            plannedBlocks: blocks,
          ),
          createdAt: dayDate,
          updatedAt: dayDate,
          vectorClock: null,
        ) as DayPlanEntity;

    setUp(() {
      bench = _TestBench.create();
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.journalDb.getCategoryById(any()),
      ).thenAnswer((_) async => null);
    });

    test('remove then Undo puts back the very block that left', () async {
      when(
        () => bench.planService.removeBlock(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
        ),
      ).thenAnswer((_) async => (plan: entity(const []), removed: removed));
      when(
        () => bench.planService.restoreBlock(
          agentId: agentId,
          dayId: dayId,
          block: removed,
        ),
      ).thenAnswer((_) async => entity([removed]));

      final afterRemove = await bench.adapter.removeBlock(
        plan: plan,
        blockId: 'block_1',
      );
      expect(afterRemove.blocks, isEmpty);

      final afterUndo = await bench.adapter.restoreBlock(
        plan: plan,
        blockId: 'block_1',
      );
      expect(afterUndo.blocks.single.id, 'block_1');
      expect(afterUndo.blocks.single.title, 'Lunch with Sarah');

      // One Undo per removal: the block is no longer held.
      await expectLater(
        bench.adapter.restoreBlock(plan: plan, blockId: 'block_1'),
        throwsA(isA<DayAgentInteractionException>()),
      );
    });

    test('Undo for a block never removed here is refused', () async {
      await expectLater(
        bench.adapter.restoreBlock(plan: plan, blockId: 'block_x'),
        throwsA(isA<DayAgentInteractionException>()),
      );
    });

    test('link, unlink and create go through the plan service', () async {
      final linked = removed.copyWith(taskId: 'task-1');
      when(
        () => bench.planService.linkBlockToTask(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
          taskId: 'task-1',
        ),
      ).thenAnswer((_) async => entity([linked]));
      when(
        () => bench.planService.unlinkBlock(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
        ),
      ).thenAnswer((_) async => entity([removed]));
      when(
        () => bench.planService.createTaskForBlock(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
        ),
      ).thenAnswer(
        (_) async => (
          plan: entity([linked]),
          task: testTask.copyWith(
            meta: testTask.meta.copyWith(id: 'task-1'),
          ),
        ),
      );

      final slot = DateTime(2026, 5, 25, 15);
      when(
        () => bench.planService.addTaskToPlan(
          agentId: agentId,
          dayId: dayId,
          taskId: 'task-1',
          start: slot,
          end: slot.add(const Duration(minutes: 30)),
        ),
      ).thenAnswer((_) async => entity([linked]));
      final afterAdd = await bench.adapter.addTaskToPlan(
        plan: plan,
        taskId: 'task-1',
        start: slot,
        end: slot.add(const Duration(minutes: 30)),
      );
      expect(afterAdd.blocks.single.taskId, 'task-1');

      final afterLink = await bench.adapter.linkBlockToTask(
        plan: plan,
        blockId: 'block_1',
        taskId: 'task-1',
      );
      expect(afterLink.blocks.single.taskId, 'task-1');

      final afterUnlink = await bench.adapter.unlinkBlock(
        plan: plan,
        blockId: 'block_1',
      );
      expect(afterUnlink.blocks.single.taskId, isNull);

      final created = await bench.adapter.createTaskForBlock(
        plan: plan,
        blockId: 'block_1',
      );
      expect(created.taskId, 'task-1');
      expect(created.plan.blocks.single.taskId, 'task-1');
    });

    test('linking and creating an event go through the plan service', () async {
      final linked = removed.copyWith(eventId: 'event-1');
      when(
        () => bench.planService.linkBlockToEvent(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
          eventId: 'event-1',
        ),
      ).thenAnswer((_) async => entity([linked]));
      Future<({DayPlanEntity plan, JournalEvent event})> create() =>
          bench.planService.createEventForBlock(
            agentId: agentId,
            dayId: dayId,
            blockId: 'block_1',
          );
      when(create).thenAnswer(
        (_) async => (plan: entity([linked]), event: testRehearsalEvent),
      );

      final afterLink = await bench.adapter.linkBlockToEvent(
        plan: plan,
        blockId: 'block_1',
        eventId: 'event-1',
      );
      // The block and its row on the Agenda both carry the event.
      expect(afterLink.blocks.single.eventId, 'event-1');
      expect(afterLink.agendaItems.single.eventId, 'event-1');
      expect(afterLink.agendaItems.single.taskId, isNull);

      final created = await bench.adapter.createEventForBlock(
        plan: plan,
        blockId: 'block_1',
      );
      expect(created.eventId, testRehearsalEvent.meta.id);
      expect(created.plan.blocks.single.eventId, 'event-1');

      when(create).thenThrow(
        const DayAgentCreatedNotLinkedException(
          entryId: 'event-orphan',
          blockId: 'block_1',
          cause: 'disk full',
        ),
      );
      await expectLater(
        bench.adapter.createEventForBlock(plan: plan, blockId: 'block_1'),
        throwsA(
          isA<CreatedNotLinkedException>().having(
            (e) => e.entryId,
            'entryId',
            'event-orphan',
          ),
        ),
      );
    });

    test('a task created but not linked surfaces with its id', () async {
      when(
        () => bench.planService.createTaskForBlock(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
        ),
      ).thenThrow(
        DayAgentCreatedNotLinkedException(
          entryId: 'task-orphan',
          blockId: 'block_1',
          cause: StateError('disk full'),
        ),
      );

      await expectLater(
        bench.adapter.createTaskForBlock(plan: plan, blockId: 'block_1'),
        throwsA(
          isA<CreatedNotLinkedException>()
              .having((e) => e.entryId, 'entryId', 'task-orphan')
              .having((e) => e.toString(), 'toString', contains('orphan')),
        ),
      );
    });

    test('every action needs a day agent', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);

      for (final action in <Future<Object?> Function()>[
        () => bench.adapter.removeBlock(plan: plan, blockId: 'block_1'),
        () => bench.adapter.linkBlockToTask(
          plan: plan,
          blockId: 'block_1',
          taskId: 'task-1',
        ),
        () => bench.adapter.unlinkBlock(plan: plan, blockId: 'block_1'),
        () => bench.adapter.createTaskForBlock(plan: plan, blockId: 'block_1'),
      ]) {
        await expectLater(
          action(),
          throwsA(isA<DayAgentInteractionException>()),
        );
      }
    });
  });

  group('RealDayAgent.currentPlanForDate / deletePlanForDate', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test('currentPlanForDate returns null when no day-agent exists', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);

      final plan = await bench.adapter.currentPlanForDate(_asOf);
      expect(plan, isNull);
      verifyNever(
        () => bench.planService.draftPlanForDay(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
        ),
      );
    });

    test(
      'currentPlanForDate returns null when the plan service yields no plan',
      () async {
        const agentId = 'day-agent-C';
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.planService.draftPlanForDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer((_) async => null);

        final plan = await bench.adapter.currentPlanForDate(_asOf);
        expect(plan, isNull);
      },
    );

    test(
      'currentPlanForDate projects an existing plan onto DraftPlan',
      () async {
        const agentId = 'day-agent-D';
        final dayId = dayAgentIdForDate(_asOf);
        final dayDate = DateTime(_asOf.year, _asOf.month, _asOf.day);
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.planService.draftPlanForDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer(
          (_) async => AgentDomainEntity.dayPlan(
            id: 'day_agent_plan:$dayId',
            agentId: agentId,
            dayId: dayId,
            planDate: dayDate,
            data: DayPlanData(
              planDate: dayDate,
              status: const DayPlanStatus.draft(),
              askedGoalId: 'goal-fit',
            ),
            createdAt: _asOf,
            updatedAt: _asOf,
            vectorClock: null,
          ) as DayPlanEntity,
        );

        final plan = await bench.adapter.currentPlanForDate(_asOf);
        expect(plan, isNotNull);
        expect(plan!.dayDate, _asOf);
        expect(plan.askedGoalId, 'goal-fit');
        expect(plan.copyWith().askedGoalId, 'goal-fit');
      },
    );

    test('deletePlanForDate returns false when no day-agent exists', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);

      final removed = await bench.adapter.deletePlanForDate(_asOf);
      expect(removed, isFalse);
      verifyNever(
        () => bench.planService.deletePlanForDay(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
        ),
      );
    });

    test('deletePlanForDate delegates to the plan service', () async {
      const agentId = 'day-agent-E';
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.planService.deletePlanForDay(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
        ),
      ).thenAnswer((_) async => true);

      final removed = await bench.adapter.deletePlanForDate(_asOf);
      expect(removed, isTrue);
      verify(
        () => bench.planService.deletePlanForDay(
          agentId: agentId,
          dayId: dayAgentIdForDate(_asOf),
        ),
      ).called(1);
    });
  });

  group('RealDayAgent projection / agenda / state mapping', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    DayPlanEntity buildPlanEntity({
      required String agentId,
      required DayPlanStatus status,
      List<PlannedBlock> blocks = const [],
      List<DayAgentEnergyBand> bands = const [],
    }) {
      final dayId = dayAgentIdForDate(_asOf);
      return AgentDomainEntity.dayPlan(
        id: 'day_agent_plan:$dayId',
        agentId: agentId,
        dayId: dayId,
        planDate: DateTime(_asOf.year, _asOf.month, _asOf.day),
        data: DayPlanData(
          planDate: DateTime(_asOf.year, _asOf.month, _asOf.day),
          status: status,
          plannedBlocks: blocks,
        ),
        energyBands: bands,
        createdAt: _asOf,
        updatedAt: _asOf,
        vectorClock: null,
      ) as DayPlanEntity;
    }

    test(
      'currentPlanForDate projects every block type/state + energy band and '
      'groups '
      'agenda items per taskId',
      () async {
        const agentId = 'agent-projection';
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.journalDb.getCategoryById(any()),
        ).thenAnswer((_) async => null);

        final blocks = [
          PlannedBlock(
            id: 'b-ai',
            categoryId: 'c1',
            startTime: _asOf.add(const Duration(hours: 1)),
            endTime: _asOf.add(const Duration(hours: 2)),
            title: 'AI block',
            taskId: 'task-1',
          ),
          PlannedBlock(
            id: 'b-cal',
            categoryId: 'c1',
            startTime: _asOf.add(const Duration(hours: 2)),
            endTime: _asOf.add(const Duration(hours: 3)),
            title: 'Cal block',
            type: PlannedBlockType.cal,
            state: PlannedBlockState.inProgress,
            taskId: 'task-1',
          ),
          PlannedBlock(
            id: 'b-buffer',
            categoryId: 'c1',
            startTime: _asOf.add(const Duration(hours: 3)),
            endTime: _asOf.add(const Duration(hours: 3, minutes: 15)),
            title: '',
            type: PlannedBlockType.buffer,
            state: PlannedBlockState.completed,
            taskId: 'task-1',
          ),
          PlannedBlock(
            id: 'b-manual',
            categoryId: 'c1',
            startTime: _asOf.add(const Duration(hours: 4)),
            endTime: _asOf.add(const Duration(hours: 5)),
            type: PlannedBlockType.manual,
            state: PlannedBlockState.committed,
          ),
          PlannedBlock(
            id: 'b-dropped',
            categoryId: 'c1',
            startTime: _asOf.add(const Duration(hours: 6)),
            endTime: _asOf.add(const Duration(hours: 7)),
            title: 'Dropped',
            state: PlannedBlockState.dropped,
            taskId: 'task-1',
          ),
        ];

        final entity = buildPlanEntity(
          agentId: agentId,
          status: DayPlanStatus.committed(committedAt: _asOf),
          blocks: blocks,
          bands: [
            DayAgentEnergyBand(
              start: _asOf,
              end: _asOf.add(const Duration(hours: 4)),
              level: DayAgentEnergyLevel.high,
              label: 'HIGH',
            ),
            DayAgentEnergyBand(
              start: _asOf.add(const Duration(hours: 4)),
              end: _asOf.add(const Duration(hours: 6)),
              level: DayAgentEnergyLevel.low,
              label: 'LOW',
            ),
            DayAgentEnergyBand(
              start: _asOf.add(const Duration(hours: 6)),
              end: _asOf.add(const Duration(hours: 9)),
              level: DayAgentEnergyLevel.secondWind,
              label: 'SECOND',
            ),
          ],
        );

        when(
          () => bench.planService.draftPlanForDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer((_) async => entity);

        final result = (await bench.adapter.currentPlanForDate(_asOf))!;

        expect(result.bands.map((b) => b.level), [
          EnergyLevel.high,
          EnergyLevel.low,
          EnergyLevel.secondWind,
        ]);
        expect(result.blocks.map((b) => b.type), [
          TimeBlockType.ai,
          TimeBlockType.cal,
          TimeBlockType.buffer,
          TimeBlockType.manual,
          TimeBlockType.ai,
        ]);
        expect(result.blocks.map((b) => b.state), [
          TimeBlockState.drafted,
          TimeBlockState.inProgress,
          TimeBlockState.completed,
          TimeBlockState.committed,
          TimeBlockState.dropped,
        ]);
        // Untitled fallback applied to the buffer with empty title.
        expect(result.blocks[2].title, 'Untitled');
        // Buffers still reserve day capacity; dropped blocks do not.
        expect(result.scheduledMinutes, 60 + 60 + 15 + 60);

        // Agenda: task-1 groups its non-buffer non-dropped blocks; the
        // standalone manual block becomes its own agenda item. The
        // in-progress block forces the task agenda item to inProgress.
        final taskAgenda = result.agendaItems.firstWhere(
          (a) => a.taskId == 'task-1',
        );
        expect(taskAgenda.linkedBlockIds, ['b-ai', 'b-cal']);
        expect(taskAgenda.state, AgendaItemState.inProgress);
        expect(taskAgenda.totalEstimateMinutes, 60 + 60);

        final manualAgenda = result.agendaItems.firstWhere(
          (a) => a.id == 'agenda_b-manual',
        );
        expect(manualAgenda.taskId, isNull);
        expect(manualAgenda.linkedBlockIds, ['b-manual']);
        // A committed block does not collapse to "done" — only `completed`
        // blocks do. Manual block remains open.
        expect(manualAgenda.state, AgendaItemState.open);
      },
    );
  });

  group('interaction errors', () {
    test('DayAgentInteractionException stringifies with its message', () {
      const ex = DayAgentInteractionException('oops');
      expect(ex.toString(), contains('oops'));
      expect(ex.message, 'oops');
    });
  });
}
