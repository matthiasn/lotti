import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_task_proposals.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../categories/test_utils.dart';

const _dayId = 'dayplan-2026-06-08';
final String _agentId = perDayAgentId(_dayId);
final _now = DateTime(2026, 6, 8, 9);

Task _task({required String id, required String title, String? categoryId}) =>
    testTask.copyWith(
      meta: testTask.meta.copyWith(id: id, categoryId: categoryId),
      data: testTask.data.copyWith(title: title),
    );

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository agentRepository;
  late MockAgentSyncService syncService;
  late MockJournalDb journalDb;
  late MockDomainLogger domainLogger;
  late Map<String, AgentDomainEntity> entities;
  late List<AgentDomainEntity> upserted;
  late List<String> notified;
  late List<({String title, String categoryId, int? estimate, DateTime? due})>
  createdTasks;
  late bool factoryMakesNothing;
  // Tasks the factory made, by the id it was asked for.
  late Map<String, Task> journal;
  // The day's plan changes still waiting, as the plan editor reads them.
  late List<ChangeSetEntity> pendingDiffs;

  DayAgentTaskProposals proposals() {
    final reads = DayAgentPlanReads(agentRepository: agentRepository);
    return DayAgentTaskProposals(
      pendingPlanDiffs: ({required agentId, required dayId}) async => [
        for (final set in pendingDiffs) entities[set.id]! as ChangeSetEntity,
      ],
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      reads: reads,
      domainLogger: domainLogger,
      onPersistedStateChanged: notified.add,
      blockActions: DayAgentBlockActions(
        syncService: syncService,
        journalDb: journalDb,
        reads: reads,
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
              if (factoryMakesNothing) return null;
              createdTasks.add((
                title: title,
                categoryId: categoryId,
                estimate: estimateMinutes,
                due: due,
              ));
              final task = _task(
                id: 'task-new',
                title: title,
                categoryId: categoryId,
              );
              if (id != null) journal[id] = task;
              return task;
            },
      ),
    );
  }

  void seedPlan(List<PlannedBlock> blocks) {
    final plan = AgentDomainEntity.dayPlan(
      id: 'day_agent_plan:$_dayId',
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
    ) as DayPlanEntity;
    entities[plan.id] = plan;
  }

  PlannedBlock block(String id, String title, {String? taskId}) => PlannedBlock(
    id: id,
    categoryId: 'ops',
    startTime: DateTime(2026, 6, 8, 14),
    endTime: DateTime(2026, 6, 8, 15),
    title: title,
    taskId: taskId,
  );

  Future<ChangeSetEntity> propose({
    String title = 'Ask Legal whether a penguin is a passenger',
    String categoryId = 'ops',
    String dayId = _dayId,
  }) => withClock(
    Clock.fixed(_now),
    () => proposals().propose(
      agentId: _agentId,
      threadId: 'thread',
      runKey: 'run',
      dayId: dayId,
      title: title,
      categoryId: categoryId,
      estimateMinutes: 30,
      due: DateTime(2026, 6, 8, 23, 59),
      reason: ' Legal answers before the launch ',
    ),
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
    domainLogger = MockDomainLogger();
    entities = {
      _agentId: makeTestIdentity(
        id: _agentId,
        agentId: _agentId,
        kind: AgentKinds.dayAgent,
        allowedCategoryIds: {'ops', 'habitat'},
      ),
    };
    upserted = [];
    notified = [];
    createdTasks = [];
    factoryMakesNothing = false;
    journal = {};
    pendingDiffs = [];
    when(() => agentRepository.getEntity(any())).thenAnswer(
      (invocation) async =>
          entities[invocation.positionalArguments.single as String],
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      upserted.add(entity);
      entities[entity.id] = entity;
    });
    when(() => journalDb.getCategoryById(any())).thenAnswer(
      (invocation) async => CategoryTestUtils.createTestCategory(
        id: invocation.positionalArguments.single as String,
        isAvailableForDayPlan: true,
      ),
    );
    when(() => journalDb.entityByIdIncludingDeleted(any())).thenAnswer(
      (invocation) async =>
          switch (journal[invocation.positionalArguments.single as String]) {
            final Task task => toDbEntity(task),
            null => null,
          },
    );
    when(() => journalDb.journalEntityById(any())).thenAnswer(
      (invocation) async =>
          journal[invocation.positionalArguments.single as String],
    );
    when(() => journalDb.journalEntityById('task-new')).thenAnswer(
      (_) async => _task(id: 'task-new', title: 'x', categoryId: 'ops'),
    );
  });

  group('propose', () {
    test(
      'records a pending one-item proposal on the day, creating no task',
      () async {
        final proposal = await propose();

        expect(proposal.id, startsWith(dayTaskProposalIdPrefix));
        expect(isDayTaskProposalId(proposal.id), isTrue);
        expect(proposal.taskId, _dayId);
        expect(proposal.agentId, _agentId);
        expect(proposal.status, ChangeSetStatus.pending);
        final item = proposal.items.single;
        expect(item.toolName, dayTaskProposalToolName);
        expect(item.status, ChangeItemStatus.pending);
        expect(item.args, {
          'title': 'Ask Legal whether a penguin is a passenger',
          'categoryId': 'ops',
          'estimateMinutes': 30,
          'due': DateTime(2026, 6, 8, 23, 59).toIso8601String(),
          'reason': 'Legal answers before the launch',
        });
        expect(upserted.single, proposal);
        expect(createdTasks, isEmpty);
        expect(notified, containsAll([_agentId, proposal.id]));
      },
    );

    test('refuses another day, a blank title, a category it may not use and '
        'one that does not exist', () async {
      await expectLater(
        propose(dayId: 'dayplan-2026-06-09'),
        refusal('not a day of this agent'),
      );
      await expectLater(propose(title: '  '), refusal('title'));
      await expectLater(propose(categoryId: 'secret'), refusal('not allowed'));
      when(
        () => journalDb.getCategoryById('habitat'),
      ).thenAnswer((_) async => null);
      await expectLater(
        propose(categoryId: 'habitat'),
        refusal('does not exist'),
      );
      expect(upserted, isEmpty);
    });
  });

  group('read', () {
    test('serves a proposal of its day only', () async {
      final proposal = await propose();

      expect(await proposals().read(_dayId, proposal.id), proposal);
      expect(await proposals().read('dayplan-2026-06-09', proposal.id), isNull);
      expect(await proposals().read(_dayId, 'plan_diff:1'), isNull);
    });
  });

  group('recategorize', () {
    test('files the pending proposal under the new category', () async {
      final proposal = await propose();

      final moved = await proposals().recategorize(
        dayId: _dayId,
        id: proposal.id,
        categoryId: 'habitat',
      );

      expect(moved.items.single.args['categoryId'], 'habitat');
      expect(moved.items.single.revision, 1);
      expect(moved.items.single.status, ChangeItemStatus.pending);
      expect(entities[proposal.id], moved);
    });

    test('is refused once a failed Create already made the task, so the task '
        'and the proposal cannot disagree', () async {
      final proposal = await propose();
      journal[dayTaskProposalTaskId(proposal.id)] = _task(
        id: 'task-new',
        title: 'x',
        categoryId: 'ops',
      );

      await expectLater(
        proposals().recategorize(
          dayId: _dayId,
          id: proposal.id,
          categoryId: 'habitat',
        ),
        refusal('press Create to finish'),
      );
    });

    test('does not overwrite a verdict saved during its reads', () async {
      final proposal = await propose();
      syncService.transactionDelegate = <T>(action) {
        entities[proposal.id] = proposal.copyWith(
          items: [
            proposal.items.single.copyWith(status: ChangeItemStatus.confirmed),
          ],
        );
        return action();
      };

      await expectLater(
        proposals().recategorize(
          dayId: _dayId,
          id: proposal.id,
          categoryId: 'habitat',
        ),
        refusal('already decided'),
      );
      expect(
        (entities[proposal.id]! as ChangeSetEntity)
            .items
            .single
            .args['categoryId'],
        'ops',
      );
    });

    test('refuses a category the agent may not use', () async {
      final proposal = await propose();

      await expectLater(
        proposals().recategorize(
          dayId: _dayId,
          id: proposal.id,
          categoryId: 'secret',
        ),
        refusal('not allowed'),
      );
    });
  });

  group('resolve', () {
    test('Create makes the task as proposed, ties the untasked block of its '
        'title, and records the verdict', () async {
      seedPlan([
        block('b-match', 'ask legal whether a penguin is a passenger '),
        block('b-other', 'Feed the fish'),
        block(
          'b-tasked',
          'Ask Legal whether a penguin is a passenger',
          taskId: 'task-old',
        ),
        block(
          'b-event',
          'Ask Legal whether a penguin is a passenger',
        ).copyWith(eventId: 'event-1'),
      ]);
      final proposal = await propose();

      final taskId = await withClock(
        Clock.fixed(_now),
        () => proposals().resolve(
          dayId: _dayId,
          id: proposal.id,
          create: true,
        ),
      );

      expect(taskId, 'task-new');
      expect(createdTasks.single, (
        title: 'Ask Legal whether a penguin is a passenger',
        categoryId: 'ops',
        estimate: 30,
        due: DateTime(2026, 6, 8, 23, 59),
      ));
      final plan = entities['day_agent_plan:$_dayId']! as DayPlanEntity;
      final taskIds = {
        for (final b in plan.data.plannedBlocks) b.id: b.taskId,
      };
      expect(taskIds, {
        'b-match': 'task-new',
        'b-other': null,
        'b-tasked': 'task-old',
        'b-event': null,
      });
      // The event's block is passed over, not tried and refused.
      verifyNever(
        () => domainLogger.error(
          any(),
          any(),
          stackTrace: any(named: 'stackTrace'),
          message: any(named: 'message'),
          subDomain: any(named: 'subDomain'),
        ),
      );
      final decided = entities[proposal.id]! as ChangeSetEntity;
      expect(decided.status, ChangeSetStatus.resolved);
      expect(decided.resolvedAt, _now);
      expect(decided.items.single.status, ChangeItemStatus.confirmed);
      expect(decided.items.single.args['createdTaskId'], 'task-new');
      final decision =
          entities['${proposal.id}:decision:0']! as ChangeDecisionEntity;
      expect(decision.verdict, ChangeDecisionVerdict.confirmed);
      expect(decision.toolName, dayTaskProposalToolName);
    });

    test('Create on a day with no plan yet still makes the task', () async {
      final proposal = await propose();

      final taskId = await proposals().resolve(
        dayId: _dayId,
        id: proposal.id,
        create: true,
      );

      expect(taskId, 'task-new');
      expect(createdTasks, hasLength(1));
    });

    test('a task that could not be made is refused, and the proposal still '
        'waits', () async {
      final proposal = await propose();
      factoryMakesNothing = true;

      await expectLater(
        proposals().resolve(dayId: _dayId, id: proposal.id, create: true),
        refusal('could not create the task'),
      );
      expect(
        (entities[proposal.id]! as ChangeSetEntity).items.single.status,
        ChangeItemStatus.pending,
      );
    });

    test('a block that cannot be tied is logged; the task is made and the '
        'verdict recorded', () async {
      seedPlan([
        block('b-match', 'Ask Legal whether a penguin is a passenger'),
      ]);
      final proposal = await propose();
      when(
        () => syncService.upsertEntity(any(that: isA<DayPlanEntity>())),
      ).thenThrow(StateError('disk full'));

      final taskId = await proposals().resolve(
        dayId: _dayId,
        id: proposal.id,
        create: true,
      );

      expect(taskId, 'task-new');
      expect(
        (entities[proposal.id]! as ChangeSetEntity).items.single.status,
        ChangeItemStatus.confirmed,
      );
      verify(
        () => domainLogger.error(
          any(),
          any(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          message: any(named: 'message', that: contains('b-match')),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test('a Create retried after its verdict failed to save finds the task '
        'it made instead of making a second one', () async {
      final proposal = await propose();
      when(
        () => syncService.upsertEntity(any(that: isA<ChangeSetEntity>())),
      ).thenThrow(StateError('disk full'));

      await expectLater(
        proposals().resolve(dayId: _dayId, id: proposal.id, create: true),
        throwsA(isA<StateError>()),
      );
      expect(createdTasks, hasLength(1));
      expect(
        (entities[proposal.id]! as ChangeSetEntity).items.single.status,
        ChangeItemStatus.pending,
      );

      when(() => syncService.upsertEntity(any()))
          .thenAnswer((invocation) async {
            final entity =
                invocation.positionalArguments.single as AgentDomainEntity;
            entities[entity.id] = entity;
          });
      final taskId = await proposals().resolve(
        dayId: _dayId,
        id: proposal.id,
        create: true,
      );

      expect(taskId, 'task-new');
      expect(createdTasks, hasLength(1));
      expect(
        (entities[proposal.id]! as ChangeSetEntity).items.single.status,
        ChangeItemStatus.confirmed,
      );
    });

    test('a category deleted while the proposal waited is refused at Create, '
        'and nothing is made', () async {
      final proposal = await propose();
      when(() => journalDb.getCategoryById('ops'))
          .thenAnswer((_) async => null);

      await expectLater(
        proposals().resolve(dayId: _dayId, id: proposal.id, create: true),
        refusal('does not exist'),
      );
      expect(createdTasks, isEmpty);
      expect(
        (entities[proposal.id]! as ChangeSetEntity).items.single.status,
        ChangeItemStatus.pending,
      );
    });

    test('a verdict saved while Create was working stands: the later one is '
        'refused', () async {
      final proposal = await propose();
      syncService.transactionDelegate = <T>(action) {
        // Skip, saved on another path, lands first.
        entities[proposal.id] = proposal.copyWith(
          items: [
            proposal.items.single.copyWith(status: ChangeItemStatus.rejected),
          ],
        );
        return action();
      };

      await expectLater(
        proposals().resolve(dayId: _dayId, id: proposal.id, create: true),
        refusal('already decided'),
      );
      expect(
        (entities[proposal.id]! as ChangeSetEntity).items.single.status,
        ChangeItemStatus.rejected,
      );
    });

    test(
      'a task the user deleted after a failed Create is not brought back',
      () async {
        final proposal = await propose();
        when(
          () => journalDb.entityByIdIncludingDeleted(
            dayTaskProposalTaskId(proposal.id),
          ),
        ).thenAnswer(
          (_) async => toDbEntity(
            _task(id: 'gone', title: 'x', categoryId: 'ops'),
          ).copyWith(deleted: true),
        );

        await expectLater(
          proposals().resolve(dayId: _dayId, id: proposal.id, create: true),
          refusal('was deleted'),
        );
        expect(createdTasks, isEmpty);
      },
    );

    test('Create also gives the task to a matching added block that still '
        'waits for Accept', () async {
      final proposal = await propose();
      final diff = AgentDomainEntity.changeSet(
        id: 'plan_diff:1',
        agentId: _agentId,
        taskId: 'day_agent_plan:$_dayId',
        threadId: 'thread',
        runKey: 'run',
        status: ChangeSetStatus.pending,
        items: const [
          ChangeItem(
            toolName: 'add_block',
            args: {
              'title': 'Ask legal whether a penguin is a passenger',
            },
            humanSummary: 'Add the Legal question',
          ),
          ChangeItem(
            toolName: 'add_block',
            args: {'title': 'Feed the fish'},
            humanSummary: 'Add the feeding',
          ),
        ],
        createdAt: _now,
        vectorClock: null,
      ) as ChangeSetEntity;
      entities[diff.id] = diff;
      pendingDiffs = [diff];

      await proposals().resolve(dayId: _dayId, id: proposal.id, create: true);

      final tied = entities[diff.id]! as ChangeSetEntity;
      expect(tied.items[0].args['taskId'], 'task-new');
      expect(tied.items[0].status, ChangeItemStatus.pending);
      expect(tied.items[1].args.containsKey('taskId'), isFalse);
    });

    test('an unknown proposal is refused', () async {
      await expectLater(
        proposals().resolve(dayId: _dayId, id: 'day_task:gone', create: false),
        refusal('no task proposal'),
      );
    });

    test('Skip creates nothing and records the rejection', () async {
      final proposal = await propose();

      final taskId = await proposals().resolve(
        dayId: _dayId,
        id: proposal.id,
        create: false,
      );

      expect(taskId, isNull);
      expect(createdTasks, isEmpty);
      final decided = entities[proposal.id]! as ChangeSetEntity;
      expect(decided.items.single.status, ChangeItemStatus.rejected);
      expect(decided.items.single.args.containsKey('createdTaskId'), isFalse);
      expect(
        (entities['${proposal.id}:decision:0']! as ChangeDecisionEntity)
            .verdict,
        ChangeDecisionVerdict.rejected,
      );
    });

    test(
      'a decided proposal is not decided again, nor recategorized',
      () async {
        final proposal = await propose();
        await proposals().resolve(dayId: _dayId, id: proposal.id, create: true);

        await expectLater(
          proposals().resolve(dayId: _dayId, id: proposal.id, create: true),
          refusal('already decided'),
        );
        await expectLater(
          proposals().recategorize(
            dayId: _dayId,
            id: proposal.id,
            categoryId: 'habitat',
          ),
          refusal('already decided'),
        );
        expect(createdTasks, hasLength(1));
      },
    );
  });
}
