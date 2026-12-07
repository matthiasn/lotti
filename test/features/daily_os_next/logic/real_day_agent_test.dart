// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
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
  updatedPlan: DraftPlan(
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
      shutdownService = MockDayAgentShutdownService(),
      journalDb = MockJournalDb();

  factory create() => _TestBench._();

  final MockDayAgentPlanService planService;
  final MockDayAgentService dayAgentService;
  final MockDayAgentShutdownService shutdownService;
  final MockJournalDb journalDb;

  late final RealDayAgent adapter = RealDayAgent(
    planService: planService,
    dayAgentService: dayAgentService,
    journalDb: journalDb,
    shutdownService: shutdownService,
  );
}

void main() {
  setUpAll(registerAllFallbackValues);

  group('RealDayAgent.resolveDiffItems', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test('pending changes carry their stored item index, past decided and '
        'unprojectable items', () async {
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
      ChangeItem drop(String title, ChangeItemStatus status) => ChangeItem(
        toolName: 'drop_block',
        humanSummary: title,
        args: <String, dynamic>{'title': title, 'reason': 'r'},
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

    test('acceptDiff forwards selected item indices', () async {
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
        () => bench.planService.acceptPlanDiff(
          agentId: any(named: 'agentId'),
          changeSetId: any(named: 'changeSetId'),
          itemIndices: any(named: 'itemIndices'),
        ),
      ).thenAnswer((_) async => buildChangeSet(agentId: agentId));
      when(
        () => bench.planService.draftPlanForDay(
          agentId: agentId,
          dayId: dayId,
        ),
      ).thenAnswer((_) async => buildDayPlan(agentId: agentId, dayId: dayId));

      final result = await bench.adapter.acceptDiff(
        buildDiff(),
        itemIndices: [1],
      );

      final captured =
          verify(
                () => bench.planService.acceptPlanDiff(
                  agentId: agentId,
                  changeSetId: 'diff-001',
                  itemIndices: captureAny(named: 'itemIndices'),
                ),
              ).captured.single
              as List<int>;
      expect(captured, [1]);
      expect(result.dayDate, _asOf);
    });

    test(
      'revertDiff forwards selected item indices and refetches the plan',
      () async {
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
          () => bench.planService.revertPlanDiff(
            agentId: any(named: 'agentId'),
            changeSetId: any(named: 'changeSetId'),
            itemIndices: any(named: 'itemIndices'),
          ),
        ).thenAnswer((_) async => buildChangeSet(agentId: agentId));
        when(
          () => bench.planService.draftPlanForDay(
            agentId: agentId,
            dayId: dayId,
          ),
        ).thenAnswer((_) async => buildDayPlan(agentId: agentId, dayId: dayId));

        final result = await bench.adapter.revertDiff(
          diff: buildDiff(),
          originalPlan: buildDiff().updatedPlan,
          itemIndices: [0],
        );

        final captured =
            verify(
                  () => bench.planService.revertPlanDiff(
                    agentId: agentId,
                    changeSetId: 'diff-001',
                    itemIndices: captureAny(named: 'itemIndices'),
                  ),
                ).captured.single
                as List<int>;
        expect(captured, [0]);
        expect(result.dayDate, _asOf);
        verify(
          () =>
              bench.planService.draftPlanForDay(agentId: agentId, dayId: dayId),
        ).called(1);
      },
    );
  });

  group('RealDayAgent.commitDay', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test(
      'calls commitDay on the plan service and projects the result',
      () async {
        const agentId = 'day-agent-001';
        final dayDate = DateTime(_asOf.year, _asOf.month, _asOf.day);
        final committedAt = dayDate.add(const Duration(hours: 9));
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.planService.commitDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer(
          (_) async => AgentDomainEntity.dayPlan(
            id: 'day_agent_plan:${dayAgentIdForDate(dayDate)}',
            agentId: agentId,
            dayId: dayAgentIdForDate(dayDate),
            planDate: dayDate,
            data: DayPlanData(
              planDate: dayDate,
              status: DayPlanStatus.committed(committedAt: committedAt),
              plannedBlocks: [
                PlannedBlock(
                  id: 'block_1',
                  categoryId: 'work',
                  startTime: dayDate.add(const Duration(hours: 9)),
                  endTime: dayDate.add(const Duration(hours: 10)),
                  title: 'Focus block',
                  state: PlannedBlockState.committed,
                ),
              ],
            ),
            scheduledMinutes: 60,
            createdAt: dayDate,
            updatedAt: committedAt,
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

        final result = await bench.adapter.commitDay(plan);

        expect(result.state, DayState.committed);
        expect(result.blocks, hasLength(1));
        expect(result.blocks.single.state, TimeBlockState.committed);
        verify(
          () => bench.planService.commitDay(
            agentId: agentId,
            dayId: dayAgentIdForDate(dayDate),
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
          bench.adapter.commitDay(plan),
          throwsA(isA<DayAgentInteractionException>()),
        );
        verifyNever(
          () => bench.planService.commitDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        );
      },
    );
  });

  group('RealDayAgent.uncommitDay', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test(
      'calls uncommitDay on the plan service and projects the draft back',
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
          () => bench.planService.uncommitDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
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
                  categoryId: 'work',
                  startTime: dayDate.add(const Duration(hours: 9)),
                  endTime: dayDate.add(const Duration(hours: 10)),
                  title: 'Focus block',
                  state: PlannedBlockState.drafted,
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
          state: DayState.committed,
        );

        final result = await bench.adapter.uncommitDay(plan);

        expect(result.state, DayState.drafted);
        expect(result.blocks.single.state, TimeBlockState.drafted);
        verify(
          () => bench.planService.uncommitDay(
            agentId: agentId,
            dayId: dayAgentIdForDate(dayDate),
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
          bench.adapter.uncommitDay(plan),
          throwsA(isA<DayAgentInteractionException>()),
        );
        verifyNever(
          () => bench.planService.uncommitDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        );
      },
    );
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
        () => bench.planService.unlinkBlockFromTask(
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

      final afterLink = await bench.adapter.linkBlockToTask(
        plan: plan,
        blockId: 'block_1',
        taskId: 'task-1',
      );
      expect(afterLink.blocks.single.taskId, 'task-1');

      final afterUnlink = await bench.adapter.unlinkBlockFromTask(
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

    test('a task created but not linked surfaces with its id', () async {
      when(
        () => bench.planService.createTaskForBlock(
          agentId: agentId,
          dayId: dayId,
          blockId: 'block_1',
        ),
      ).thenThrow(
        DayAgentTaskNotLinkedException(
          taskId: 'task-orphan',
          blockId: 'block_1',
          cause: StateError('disk full'),
        ),
      );

      await expectLater(
        bench.adapter.createTaskForBlock(plan: plan, blockId: 'block_1'),
        throwsA(
          isA<CreatedTaskNotLinkedException>()
              .having((e) => e.taskId, 'taskId', 'task-orphan')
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
        () => bench.adapter.unlinkBlockFromTask(plan: plan, blockId: 'block_1'),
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
            ),
            createdAt: _asOf,
            updatedAt: _asOf,
            vectorClock: null,
          ) as DayPlanEntity,
        );

        final plan = await bench.adapter.currentPlanForDate(_asOf);
        expect(plan, isNotNull);
        expect(plan!.dayDate, _asOf);
        expect(plan.state, DayState.drafted);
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

  group('RealDayAgent.acceptDiff / revertDiff error branches', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test('acceptDiff throws when no day-agent exists', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);
      await expectLater(
        bench.adapter.acceptDiff(buildDiff()),
        throwsA(isA<DayAgentInteractionException>()),
      );
    });

    test(
      'acceptDiff throws when the plan disappears after the accept',
      () async {
        const agentId = 'agent-accept';
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.planService.acceptPlanDiff(
            agentId: any(named: 'agentId'),
            changeSetId: any(named: 'changeSetId'),
            itemIndices: any(named: 'itemIndices'),
          ),
        ).thenAnswer(
          (_) async => AgentDomainEntity.changeSet(
            id: 'diff',
            agentId: agentId,
            taskId: 'day_agent_plan:${dayAgentIdForDate(_asOf)}',
            threadId: 'th',
            runKey: 'rk',
            status: ChangeSetStatus.resolved,
            items: const [],
            createdAt: _asOf,
            vectorClock: null,
          ) as ChangeSetEntity,
        );
        when(
          () => bench.planService.draftPlanForDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer((_) async => null);

        await expectLater(
          bench.adapter.acceptDiff(buildDiff()),
          throwsA(isA<DayAgentInteractionException>()),
        );
      },
    );

    test('revertDiff throws when no day-agent exists', () async {
      when(
        () => bench.dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);
      await expectLater(
        bench.adapter.revertDiff(
          diff: buildDiff(),
          originalPlan: buildDiff().updatedPlan,
        ),
        throwsA(isA<DayAgentInteractionException>()),
      );
    });

    test(
      'revertDiff throws when the plan disappears after the revert',
      () async {
        const agentId = 'agent-revert';
        when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
          (_) async => makeTestIdentity(
            id: agentId,
            agentId: agentId,
            kind: AgentKinds.dayAgent,
          ),
        );
        when(
          () => bench.planService.revertPlanDiff(
            agentId: any(named: 'agentId'),
            changeSetId: any(named: 'changeSetId'),
            itemIndices: any(named: 'itemIndices'),
          ),
        ).thenAnswer(
          (_) async => AgentDomainEntity.changeSet(
            id: 'diff',
            agentId: agentId,
            taskId: 'day_agent_plan:${dayAgentIdForDate(_asOf)}',
            threadId: 'th',
            runKey: 'rk',
            status: ChangeSetStatus.resolved,
            items: const [],
            createdAt: _asOf,
            vectorClock: null,
          ) as ChangeSetEntity,
        );
        when(
          () => bench.planService.draftPlanForDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer((_) async => null);

        await expectLater(
          bench.adapter.revertDiff(
            diff: buildDiff(),
            originalPlan: buildDiff().updatedPlan,
          ),
          throwsA(isA<DayAgentInteractionException>()),
        );
      },
    );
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
      'commitDay projects every block type/state + energy band and groups '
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
          () => bench.planService.commitDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        ).thenAnswer((_) async => entity);

        final plan = DraftPlan(
          dayDate: _asOf,
          blocks: const [],
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: 0,
        );

        final result = await bench.adapter.commitDay(plan);

        expect(result.state, DayState.committed);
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

    test('legacy "agreed" status collapses to DayState.committed', () async {
      const agentId = 'agent-agreed';
      when(() => bench.dayAgentService.getDayAgentForDate(any())).thenAnswer(
        (_) async => makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(
        () => bench.planService.commitDay(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
        ),
      ).thenAnswer(
        (_) async => buildPlanEntity(
          agentId: agentId,
          status: DayPlanStatus.agreed(agreedAt: _asOf),
        ),
      );

      final plan = DraftPlan(
        dayDate: _asOf,
        blocks: const [],
        bands: const [],
        capacityMinutes: 480,
        scheduledMinutes: 0,
      );
      final result = await bench.adapter.commitDay(plan);
      expect(result.state, DayState.committed);
    });
  });

  group('RealDayAgent Shutdown delegation', () {
    late _TestBench bench;

    setUp(() => bench = _TestBench.create());

    test('surfaceShutdownData returns the service facts for the day', () async {
      final day = (
        completed: const <CompletedItem>[],
        carryover: <CarryoverItem>[],
        metrics: const ShutdownMetrics(
          focusMinutes: 95,
          flowSessions: 1,
          contextSwitches: 2,
        ),
      );
      when(
        () => bench.shutdownService.shutdownDay(_asOf),
      ).thenAnswer((_) async => day);

      expect(
        await bench.adapter.surfaceShutdownData(forDate: _asOf),
        same(day),
      );
    });

    test('generateTomorrowNote returns the service note', () async {
      when(
        () => bench.shutdownService.tomorrowNote(_asOf),
      ).thenAnswer((_) async => const TomorrowNote(body: 'Invoices first.'));

      expect(
        (await bench.adapter.generateTomorrowNote(forDate: _asOf)).body,
        'Invoices first.',
      );
    });

    test('recordReflection forwards the day and text', () async {
      when(
        () => bench.shutdownService.recordReflection(
          forDate: _asOf,
          text: 'sharp morning',
        ),
      ).thenAnswer((_) async {});

      await bench.adapter.recordReflection(
        forDate: _asOf,
        text: 'sharp morning',
      );

      verify(
        () => bench.shutdownService.recordReflection(
          forDate: _asOf,
          text: 'sharp morning',
        ),
      ).called(1);
    });

    test('ensureReflectionEntry returns the entry id', () async {
      when(
        () => bench.shutdownService.ensureReflectionEntry(_asOf),
      ).thenAnswer((_) async => 'reflection-id');

      expect(
        await bench.adapter.ensureReflectionEntry(forDate: _asOf),
        'reflection-id',
      );
    });

    test(
      'recordCarryoverDecision forwards day, task, action and date',
      () async {
        final when_ = DateTime(2026, 5, 27);
        when(
          () => bench.shutdownService.recordCarryoverDecision(
            forDate: _asOf,
            taskId: 'task-x',
            action: CarryoverAction.pickDate,
            when: when_,
          ),
        ).thenAnswer((_) async {});

        await bench.adapter.recordCarryoverDecision(
          forDate: _asOf,
          taskId: 'task-x',
          action: CarryoverAction.pickDate,
          when: when_,
        );

        verify(
          () => bench.shutdownService.recordCarryoverDecision(
            forDate: _asOf,
            taskId: 'task-x',
            action: CarryoverAction.pickDate,
            when: when_,
          ),
        ).called(1);
      },
    );

    test('DayAgentInteractionException stringifies with its message', () {
      const ex = DayAgentInteractionException('oops');
      expect(ex.toString(), contains('oops'));
      expect(ex.message, 'oops');
    });
  });
}
