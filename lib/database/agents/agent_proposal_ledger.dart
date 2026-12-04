import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/agents/proposal_ledger_status.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/database/agents/agent_repository.dart'
    show AgentRepository;

/// Proposal-ledger assembly for [AgentRepository] — the heaviest single query
/// in the repository. Collaborator extracted from the former
/// `_AgentProposalLedger` mixin; the repository keeps a thin delegator so mocks
/// keep intercepting the public method.
class AgentProposalLedger {
  AgentProposalLedger(this._db);

  final AgentDatabase _db;

  /// Build a [ProposalLedger] for [taskId] under [agentId] — every
  /// [ChangeItem] the agent has ever produced for this task, annotated with
  /// its current lifecycle status and (if resolved) who resolved it.
  ///
  /// The ledger feeds two consumers:
  ///
  ///  * the LLM prompt (`TaskAgentWorkflow._formatProposalLedger`), so the
  ///    agent sees a single status-sorted view of its own history and can
  ///    avoid duplicate proposals or explicitly retract stale ones;
  ///  * the consolidated `AiSummaryCard` UI, which renders only open
  ///    items and exposes resolved history in a collapsed history toggle
  ///    plus an inline recent-activity footer.
  ///
  /// Open entries are extracted only from pending/partiallyResolved change
  /// sets whose effective item status is still pending. Resolved entries come
  /// from non-pending items and item-level [ChangeDecisionEntity] records, and
  /// are capped at [resolvedLimit] most-recent decisions to keep the LLM
  /// prompt bounded. Historical rows with a resolved parent but a stale
  /// embedded pending item and no decision are filtered out entirely.
  Future<ProposalLedger> getProposalLedger(
    String agentId, {
    required String taskId,
    int changeSetFetchLimit = 200,
    int resolvedLimit = 50,
  }) async {
    // Three logically independent task-scoped reads, fetched in ONE round trip
    // as a UNION ALL with a per-row bucket marker. They remain three separate
    // arms because they are not interchangeable: the dedicated pending arm is
    // what guarantees an old-but-still-open consolidated change set is never
    // dropped by the recent-history cap, since the recent arm is newest-first
    // and would otherwise bury a long-lived open set past
    // `changeSetFetchLimit` once enough resolved history accumulates.
    //
    // Previously these were three concurrent queries. Each was correctly
    // indexed and sat at the ~22 ms isolate round-trip floor, so the cost was
    // the round-trip count, not the plans — the slow-query logs caught the trio
    // as back-to-back runs of 3 and 6 at a 0.4 ms median gap. See
    // `docs/perf/2026-08-01_slow-queries-investigation.md`.
    final ledgerRows = await _db
        .getProposalLedgerRowsForAgentAndTask(
          agentId: agentId,
          taskId: taskId,
          changeSetLimit: changeSetFetchLimit,
          decisionLimit: resolvedLimit,
        )
        .get();

    final pendingRows = <AgentEntity>[];
    final recentRows = <AgentEntity>[];
    final decisionRows = <AgentEntity>[];
    for (final row in ledgerRows) {
      final entity = await _db.agentEntities.mapFromRow(row);
      switch (row.read<String>(AgentDatabase.ledgerBucketColumn)) {
        case AgentDatabase.ledgerBucketPending:
          pendingRows.add(entity);
        case AgentDatabase.ledgerBucketRecent:
          recentRows.add(entity);
        case AgentDatabase.ledgerBucketDecision:
          decisionRows.add(entity);
      }
    }

    final rawPendingSets = pendingRows
        .map(AgentDbConversions.fromEntityRow)
        .whereType<ChangeSetEntity>()
        .toList();
    final recentSets = recentRows
        .map(AgentDbConversions.fromEntityRow)
        .whereType<ChangeSetEntity>();

    final setsById = <String, ChangeSetEntity>{
      for (final cs in recentSets) cs.id: cs,
      // Pending wins the union: its rows are freshly queried by status
      // and may reflect state that newer resolved rows have not yet
      // picked up if a confirmation landed between the two scans.
      for (final cs in rawPendingSets) cs.id: cs,
    };
    final allSets = setsById.values.toList();

    if (allSets.isEmpty) return const ProposalLedger.empty();

    final decisions = decisionRows
        .map(AgentDbConversions.fromEntityRow)
        .whereType<ChangeDecisionEntity>()
        .toList();

    // Rows are newest-first, and stay so per position. A decision records
    // the position its item was written at, which two items share after
    // concurrent appends; the newest one that names the item stands, so an
    // older retry/audit row must not reopen a later rejection or retraction
    // in the prompt ledger (ADR 0177).
    final decisionsByPosition = <String, List<ChangeDecisionEntity>>{};
    for (final d in decisions) {
      (decisionsByPosition['${d.changeSetId}:${d.itemIndex}'] ??= []).add(d);
    }

    final open = <LedgerEntry>[];
    final resolved = <LedgerEntry>[];
    final pendingSetIds = {for (final cs in rawPendingSets) cs.id};
    final sanitizedItemsBySetId = <String, List<ChangeItem>>{};

    for (final set in allSets) {
      final setIsActive = isPendingLike(set.status);
      final sanitizedItems = pendingSetIds.contains(set.id)
          ? <ChangeItem>[]
          : null;
      for (var i = 0; i < set.items.length; i++) {
        final item = set.items[i];
        final decision = decisionsByPosition['${set.id}:${item.originAt(i)}']
            ?.firstWhereOrNull(
              (d) => item.isDecidedBy(
                i,
                decisionIndex: d.itemIndex,
                decidedTool: d.toolName,
                decidedSummary: d.humanSummary,
              ),
            );
        final effectiveStatus = effectiveLedgerStatus(
          setIsActive: setIsActive,
          item: item,
          decision: decision,
        );
        if (sanitizedItems != null) {
          sanitizedItems.add(
            effectiveStatus == item.status
                ? item
                : item.copyWith(status: effectiveStatus),
          );
        }
        final isOpen =
            setIsActive && effectiveStatus == ChangeItemStatus.pending;
        final hasResolvedSignal =
            effectiveStatus != ChangeItemStatus.pending || decision != null;
        if (!isOpen && !hasResolvedSignal) {
          // Historical consolidation bugs could leave a resolved/expired
          // parent row with embedded pending items and no decision. Those
          // rows are neither actionable nor useful history, so keep them
          // out of the LLM prompt and UI activity strip.
          continue;
        }
        final entry = LedgerEntry(
          changeSetId: set.id,
          runKey: set.runKey,
          itemIndex: i,
          toolName: item.toolName,
          args: item.args,
          humanSummary: item.humanSummary,
          fingerprint: ChangeItem.fingerprint(item),
          status: effectiveStatus,
          createdAt: set.createdAt,
          resolvedAt:
              decision?.createdAt ??
              (set.status == ChangeSetStatus.resolved ? set.resolvedAt : null),
          resolvedBy: decision?.actor,
          verdict: decision?.verdict,
          reason: decision?.retractionReason ?? decision?.rejectionReason,
        );
        if (isOpen) {
          open.add(entry);
        } else {
          resolved.add(entry);
        }
      }
      if (sanitizedItems != null) {
        sanitizedItemsBySetId[set.id] = sanitizedItems;
      }
    }

    open.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    resolved.sort((a, b) {
      final aResolved = a.resolvedAt ?? a.createdAt;
      final bResolved = b.resolvedAt ?? b.createdAt;
      return bResolved.compareTo(aResolved);
    });

    final sanitizedPendingSets = <ChangeSetEntity>[];
    for (final set in rawPendingSets) {
      final items = sanitizedItemsBySetId[set.id];
      if (items == null) continue;
      if (items.any((i) => i.status == ChangeItemStatus.pending)) {
        sanitizedPendingSets.add(set.copyWith(items: items));
      }
    }

    return ProposalLedger(
      open: open,
      resolved: resolved.take(resolvedLimit).toList(),
      pendingSets: sanitizedPendingSets,
    );
  }
}
