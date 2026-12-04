import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/database/agents/agent_proposal_ledger.dart';

import '../../features/agents/test_data/change_set_factories.dart';

/// Mirror tests for [AgentProposalLedger]. The collaborator owns no
/// cross-deps — it reads the change-set / decision tables directly — so the
/// tests seed rows straight through `AgentDbConversions` and assert the
/// open/resolved partitioning the ledger produces.
void main() {
  late AgentDatabase db;
  late AgentProposalLedger ledger;

  final testDate = DateTime(2026, 3, 15);

  setUp(() {
    db = AgentDatabase(inMemoryDatabase: true, background: false);
    ledger = AgentProposalLedger(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertChangeSet({
    required String id,
    required String agentId,
    required String taskId,
    ChangeSetStatus status = ChangeSetStatus.pending,
    List<ChangeItem>? items,
    int clock = 1,
    String runKey = 'source-run',
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) async {
    final made = makeTestChangeSet(
      id: id,
      agentId: agentId,
      runKey: runKey,
      taskId: taskId,
      status: status,
      items: items,
      createdAt: createdAt ?? testDate,
      vectorClock: VectorClock({'node-1': clock}),
    );
    final entity = made.copyWith(resolvedAt: resolvedAt);
    await db
        .into(db.agentEntities)
        .insert(AgentDbConversions.toEntityCompanion(entity));
  }

  Future<void> insertDecision({
    required String id,
    required String agentId,
    required String taskId,
    required String changeSetId,
    int itemIndex = 0,
    ChangeDecisionVerdict verdict = ChangeDecisionVerdict.confirmed,
    int clock = 100,
    DateTime? createdAt,
    String? humanSummary,
    String toolName = 'update_task_estimate',
  }) async {
    final entity = makeTestChangeDecision(
      humanSummary: humanSummary,
      toolName: toolName,
      id: id,
      agentId: agentId,
      changeSetId: changeSetId,
      itemIndex: itemIndex,
      verdict: verdict,
      taskId: taskId,
      createdAt: createdAt ?? testDate,
      vectorClock: VectorClock({'node-1': clock}),
    );
    await db
        .into(db.agentEntities)
        .insert(AgentDbConversions.toEntityCompanion(entity));
  }

  test(
    'open and handled proposals retain their originating chat run',
    () async {
      await insertChangeSet(
        id: 'open',
        agentId: 'agent',
        taskId: 'person',
        runKey: 'open-run',
        items: const [
          ChangeItem(
            toolName: 'create_and_link_task',
            args: {},
            humanSummary: 'Task',
          ),
        ],
      );
      await insertChangeSet(
        id: 'handled',
        agentId: 'agent',
        taskId: 'person',
        runKey: 'handled-run',
        status: ChangeSetStatus.resolved,
        items: const [
          ChangeItem(
            toolName: 'create_and_link_task',
            args: {},
            humanSummary: 'Task',
          ),
        ],
      );
      await insertDecision(
        id: 'decision',
        agentId: 'agent',
        taskId: 'person',
        changeSetId: 'handled',
        toolName: 'create_and_link_task',
      );
      final result = await ledger.getProposalLedger('agent', taskId: 'person');
      expect(result.open.single.runKey, 'open-run');
      expect(result.resolved.single.runKey, 'handled-run');
    },
  );

  test('the newest decision for an item wins in the ledger', () async {
    // This is the invariant the compound ORDER BY protects: getProposalLedger
    // keeps the FIRST decision it sees per item (decisionByKey.putIfAbsent), so
    // the decision rows must arrive newest-first. Asserting it here, at the
    // consumer, rather than on raw row order — the row-order assertion cannot
    // distinguish the two implementations, because SQLite 3.45 happens to emit
    // each UNION ALL arm in its inner order even without the explicit ORDER BY.
    await insertChangeSet(
      id: 'cs-1',
      agentId: 'agent-1',
      taskId: 'task-1',
      status: ChangeSetStatus.resolved,
      items: const [
        ChangeItem(
          toolName: 'update_task_estimate',
          args: {'minutes': 30},
          humanSummary: 'Estimate 30m',
        ),
      ],
      createdAt: DateTime(2026, 3, 2),
    );
    // An older audit/retry row, then the decision that actually stands.
    await insertDecision(
      id: 'cd-old',
      agentId: 'agent-1',
      taskId: 'task-1',
      changeSetId: 'cs-1',
      createdAt: DateTime(2026, 3, 5),
    );
    await insertDecision(
      id: 'cd-new',
      agentId: 'agent-1',
      taskId: 'task-1',
      changeSetId: 'cs-1',
      verdict: ChangeDecisionVerdict.rejected,
      createdAt: DateTime(2026, 3, 9),
    );

    final result = await ledger.getProposalLedger('agent-1', taskId: 'task-1');

    expect(result.resolved, hasLength(1));
    expect(
      result.resolved.single.verdict,
      ChangeDecisionVerdict.rejected,
      reason: 'the later rejection must not be overridden by the older confirm',
    );
  });

  test(
    'a decision stays with the proposal it decided after a merge moved '
    'it, and does not close the proposal now at its old index (ADR 0177)',
    () async {
      // Two wakes appended at position 1: a stayed, z moved to 2 and records
      // that it was written at 1. The user had rejected z there.
      await insertChangeSet(
        id: 'cs-1',
        agentId: 'agent-1',
        taskId: 'task-1',
        items: const [
          ChangeItem(
            toolName: 'add_checklist_item',
            args: {},
            humanSummary: 'Add x',
          ),
          ChangeItem(
            toolName: 'add_checklist_item',
            args: {},
            humanSummary: 'Add a',
          ),
          ChangeItem(
            toolName: 'add_checklist_item',
            args: {},
            humanSummary: 'Add z',
            status: ChangeItemStatus.rejected,
            origin: 1,
          ),
        ],
      );
      await insertDecision(
        id: 'cd-z',
        agentId: 'agent-1',
        taskId: 'task-1',
        changeSetId: 'cs-1',
        itemIndex: 1,
        verdict: ChangeDecisionVerdict.rejected,
        humanSummary: 'Add z',
        toolName: 'add_checklist_item',
      );

      final result = await ledger.getProposalLedger(
        'agent-1',
        taskId: 'task-1',
      );

      expect(
        result.open.map((e) => e.humanSummary),
        containsAll(['Add x', 'Add a']),
      );
      expect(result.resolved.single.humanSummary, 'Add z');
      expect(result.resolved.single.verdict, ChangeDecisionVerdict.rejected);
    },
  );

  test('two proposals written at one position with one summary but different '
      'tools keep their own decisions (ADR 0177)', () async {
    await insertChangeSet(
      id: 'cs-1',
      agentId: 'agent-1',
      taskId: 'task-1',
      items: const [
        ChangeItem(
          toolName: 'add_checklist_item',
          args: {},
          humanSummary: 'Tidy up',
        ),
        ChangeItem(
          toolName: 'set_task_title',
          args: {},
          humanSummary: 'Tidy up',
          status: ChangeItemStatus.rejected,
          origin: 0,
        ),
      ],
    );
    await insertDecision(
      id: 'cd-title',
      agentId: 'agent-1',
      taskId: 'task-1',
      changeSetId: 'cs-1',
      verdict: ChangeDecisionVerdict.rejected,
      humanSummary: 'Tidy up',
      toolName: 'set_task_title',
    );

    final result = await ledger.getProposalLedger('agent-1', taskId: 'task-1');

    expect(result.open.single.toolName, 'add_checklist_item');
    expect(result.resolved.single.toolName, 'set_task_title');
  });

  test('empty ledger when the agent has no change sets', () async {
    final result = await ledger.getProposalLedger('agent-1', taskId: 'task-1');
    expect(result.open, isEmpty);
    expect(result.resolved, isEmpty);
    expect(result.pendingSets, isEmpty);
  });

  test('a pending change set yields one open entry', () async {
    await insertChangeSet(
      id: 'cs-1',
      agentId: 'agent-1',
      taskId: 'task-1',
      items: const [
        ChangeItem(
          toolName: 'update_task_estimate',
          args: {'minutes': 30},
          humanSummary: 'Estimate 30m',
        ),
      ],
    );

    final result = await ledger.getProposalLedger('agent-1', taskId: 'task-1');
    expect(result.open, hasLength(1));
    expect(result.open.single.changeSetId, 'cs-1');
    expect(result.resolved, isEmpty);
    expect(result.pendingSets, hasLength(1));
  });

  test(
    'a reopened set does not date its items by an earlier resolution',
    () async {
      // The set's resolvedAt keeps the latest time it was resolved; while it
      // is open again, an item decided without a decision row has no time.
      await insertChangeSet(
        id: 'cs-1',
        agentId: 'agent-1',
        taskId: 'task-1',
        status: ChangeSetStatus.partiallyResolved,
        resolvedAt: DateTime(2026, 3, 10),
        items: const [
          ChangeItem(
            toolName: 'update_task_estimate',
            args: {'minutes': 30},
            humanSummary: 'Estimate 30m',
            status: ChangeItemStatus.confirmed,
          ),
          ChangeItem(
            toolName: 'update_task_priority',
            args: {'priority': 'P1'},
            humanSummary: 'Priority P1',
          ),
        ],
      );

      final result = await ledger.getProposalLedger(
        'agent-1',
        taskId: 'task-1',
      );
      expect(result.resolved.single.resolvedAt, isNull);
      expect(result.open, hasLength(1));
    },
  );

  test('a rejected decision moves the item from open to resolved', () async {
    // A `confirmed` verdict on an active set deliberately keeps the item open
    // (it is written before dispatch and reverts on failure); rejection has no
    // retry path, so it closes the item into resolved.
    await insertChangeSet(
      id: 'cs-2',
      agentId: 'agent-1',
      taskId: 'task-1',
      items: const [
        ChangeItem(
          toolName: 'update_task_estimate',
          args: {'minutes': 45},
          humanSummary: 'Estimate 45m',
        ),
      ],
    );
    await insertDecision(
      id: 'cd-2',
      agentId: 'agent-1',
      taskId: 'task-1',
      changeSetId: 'cs-2',
      verdict: ChangeDecisionVerdict.rejected,
    );

    final result = await ledger.getProposalLedger('agent-1', taskId: 'task-1');
    expect(result.open, isEmpty);
    expect(result.resolved, hasLength(1));
    expect(result.resolved.single.verdict, ChangeDecisionVerdict.rejected);
  });

  test('only the requested task is included in the ledger', () async {
    await insertChangeSet(
      id: 'cs-task-a',
      agentId: 'agent-1',
      taskId: 'task-a',
    );
    await insertChangeSet(
      id: 'cs-task-b',
      agentId: 'agent-1',
      taskId: 'task-b',
      clock: 2,
    );

    final result = await ledger.getProposalLedger('agent-1', taskId: 'task-a');
    expect(
      result.open.map((e) => e.changeSetId).toSet(),
      {'cs-task-a'},
    );
  });
}
