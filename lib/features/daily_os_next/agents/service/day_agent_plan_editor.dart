import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger_status.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_writer.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// In-place day-plan editing: plan-diff proposals, accept/revert/commit,
/// and the user's own block edits.
class DayAgentPlanEditor {
  /// Creates the plan editor collaborator.
  new({
    required this.agentRepository,
    required this.syncService,
    required this.journalDb,
    required this.reads,
    required this.writer,
    this.onPersistedStateChanged,
  });

  /// Agent entity/link repository.
  final AgentRepository agentRepository;

  /// Sync-aware agent writer.
  final AgentSyncService syncService;

  /// Journal DB used for task/category reads while editing.
  final JournalDb journalDb;

  /// Shared plan-entity reads.
  final DayAgentPlanReads reads;

  /// Persistence-side collaborator for plan-diff resolution.
  final DayAgentPlanWriter writer;

  /// Callback fired when persisted state changes.
  final void Function(String id)? onPersistedStateChanged;

  /// Pending plan-diff change sets for [agentId]'s plan on [dayId],
  /// newest-first. Used by the UI to surface the most recent refine
  /// proposal after a refine wake completes.
  ///
  /// Returns an empty list when the plan does not exist or has no
  /// pending diffs. Filters out resolved/deleted change sets so the
  /// UI never sees stale rows.
  Future<List<ChangeSetEntity>> pendingPlanDiffsForDay({
    required String agentId,
    required String dayId,
  }) async {
    final planId = dayAgentPlanEntityId(dayId);
    // Span the ADR 0032 ownership cutover: the day's diffs may be owned by
    // the coordinator (pre-cutover, or a cross-device ownership race) or by
    // the day's own agent. A foreign caller keeps the exact-owner read.
    final ownerIds = <String>{
      agentId,
      if (isDailyOsDayOwner(agentId)) ...{
        dailyOsPlannerAgentId,
        perDayAgentId(dayId),
      },
    };
    // Only pending sets can produce a visible row, and `changeSet` stores its
    // status as the indexed subtype — so the confirmed/rejected history, which
    // grows with every diff the user has ever acted on, never has to be read.
    final entities = <AgentDomainEntity>[
      for (final ownerId in ownerIds)
        for (final status in [
          ChangeSetStatus.pending,
          ChangeSetStatus.partiallyResolved,
        ])
          ...await agentRepository.getEntitiesByAgentIdAndSubtype(
            ownerId,
            type: 'changeSet',
            subtype: status.name,
          ),
    ];
    // A draft of which some rows are decided — a device on a build from before
    // ADR 0231 decides them one by one — still waits with the others. Sets
    // with nothing left to decide are dropped, but the items stay whole: resolving a change names its index among the stored
    // items, so the decided ones must keep their places.
    final diffs =
        entities
            .whereType<ChangeSetEntity>()
            .where(
              (cs) =>
                  cs.taskId == planId &&
                  cs.deletedAt == null &&
                  (cs.status == ChangeSetStatus.pending ||
                      isPlanDraftId(cs.id) && isPendingLike(cs.status)),
            )
            .where(
              (cs) => cs.items.any(
                (item) => item.status == ChangeItemStatus.pending,
              ),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return diffs;
  }

  /// Soft-deletes the persisted [DayPlanEntity] for [dayId] (when one
  /// exists) and every `captureToPlan` link pointing at it. The agent
  /// identity and source captures stay intact — they predate the plan
  /// and belong to the journal-side record of the day.
  ///
  /// Returns `true` when a plan was found and soft-deleted, `false`
  /// otherwise (no plan, a foreign owner's, or already-deleted). A plan the
  /// coordinator wrote is the day's own agent's to delete too. Idempotent
  /// so a double-fire from the UI is safe.
  Future<bool> deletePlanForDay({
    required String agentId,
    required String dayId,
  }) async {
    final planId = dayAgentPlanEntityId(dayId);
    // Read where it is written: a plan or link synced in meanwhile must be
    // neither overwritten nor missed.
    final removed = await syncService.runInTransaction(() async {
      final entity = await agentRepository.getEntity(planId);
      if (entity is! DayPlanEntity ||
          entity.deletedAt != null ||
          !canChangeDailyOsDayArtifact(
            agentId: agentId,
            ownerAgentId: entity.agentId,
            dayId: dayId,
          )) {
        return false;
      }
      final now = clock.now();
      final inboundLinks = await agentRepository.getLinksTo(
        planId,
        type: AgentLinkTypes.captureToPlan,
      );
      await syncService.upsertEntity(
        entity.copyWith(deletedAt: now, updatedAt: now),
      );
      for (final link in inboundLinks) {
        if (link.deletedAt != null) continue;
        await syncService.upsertLink(link.softDeleted(now));
      }
      return true;
    });
    if (!removed) return false;

    onPersistedStateChanged
      ?..call(agentId)
      ..call(dayId)
      ..call(planId);
    return true;
  }

  /// Persist a structured plan diff against the current plan for [dayId].
  ///
  /// Each entry in [rawChanges] becomes a `ChangeItem` on a new
  /// [ChangeSetEntity] (tool name `move_block` / `add_block` / `drop_block`).
  /// Items are individually confirmable via [acceptPlanDiff] /
  /// [revertPlanDiff]. The optional [baselinePlanId] guards against stale
  /// diffs: when supplied and the live plan id has shifted, the proposal is
  /// rejected. The optional [captureId] is stashed in the first item's args
  /// so the change set is discoverable from a refine-transcript capture.
  ///
  /// Throws [DayAgentCaptureException] when:
  ///   * the agent does not exist,
  ///   * no plan exists for [dayId] (call `draft_day_plan` first),
  ///   * [baselinePlanId] is supplied and does not match the live plan id,
  ///   * [rawChanges] is empty, or
  ///   * any change is malformed (missing fields for the action,
  ///     out-of-day timestamps, unknown `blockId`, blank `reason`, etc.).
  Future<ChangeSetEntity> proposePlanDiff({
    required String agentId,
    required String threadId,
    required String runKey,
    required String dayId,
    required List<Object?> rawChanges,
    String? baselinePlanId,
    String? captureId,
  }) async {
    await reads.requireIdentity(agentId);
    final plan = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
    if (plan == null) {
      throw DayAgentCaptureException(
        'no plan for $dayId; call draft_day_plan first',
      );
    }
    if (baselinePlanId != null && baselinePlanId != plan.id) {
      throw DayAgentCaptureException(
        'baselinePlanId $baselinePlanId does not match live plan ${plan.id}; '
        'refresh the baseline and re-propose',
      );
    }
    if (captureId != null) {
      final capture = await reads.captureOrNull(captureId);
      // Ownership spans the ADR 0032 cutover (see persistParsedItems).
      if (capture == null ||
          !canReadDailyOsDayArtifact(
            readerAgentId: agentId,
            ownerAgentId: capture.agentId,
            dayId: captureDayId(capture),
          )) {
        throw DayAgentCaptureException('capture $captureId not found');
      }
    }
    if (rawChanges.isEmpty) {
      throw const DayAgentCaptureException(
        'propose_plan_diff requires at least one change',
      );
    }

    final blockById = <String, PlannedBlock>{
      for (final block in plan.data.plannedBlocks) block.id: block,
    };
    // A move that leaves its block as it is would be a card the user has to
    // accept or reject for nothing. Only a block's sole change is judged
    // against the stored block: acceptance applies a batch in order, so a
    // second move back to the stored times undoes the first.
    final parsed = [
      for (final raw in rawChanges)
        parsePlanDiffChange(raw: raw, plan: plan, blockById: blockById),
    ];
    final changesPerBlock = <String?, int>{};
    for (final change in parsed) {
      changesPerBlock.update(change.blockId, (n) => n + 1, ifAbsent: () => 1);
    }
    parsed.removeWhere(
      (c) =>
          changesPerBlock[c.blockId] == 1 && c.leavesAsIs(blockById[c.blockId]),
    );
    if (parsed.isEmpty) {
      throw const DayAgentCaptureException(
        'every proposed change leaves its block as it is',
      );
    }

    // Every task a diff would attach, held to the same standard as a fresh
    // draft. `acceptPlanDiff` copies `to.taskId` onto the live plan, and the
    // approval summary the user sees carries the title and times but not the
    // task reference — so without this an approved diff could quietly attach a
    // deleted task, a non-existent one, or one from a category this agent may
    // not touch, which is the draft-path hole reopened one door over.
    final identity = await reads.requireIdentity(agentId);
    final proposedTaskIds = {for (final change in parsed) ?change.to?.taskId};
    if (proposedTaskIds.isNotEmpty) {
      final allowed = await resolveAllowedTaskIds(
        journalDb: journalDb,
        taskIds: proposedTaskIds,
        allowedCategoryIds: identity.allowedCategoryIds,
      );
      final refused = proposedTaskIds.difference(allowed.keys.toSet()).toList()
        ..sort();
      if (refused.isNotEmpty) {
        throw DayAgentCaptureException(
          'taskId(s) ${refused.join(', ')} are not allowed tasks for this plan',
        );
      }
    }

    final now = clock.now();
    final items = <ChangeItem>[];
    for (var i = 0; i < parsed.length; i++) {
      final change = parsed[i];
      final args = <String, dynamic>{
        ...change.toArgs(),
        if (i == 0 && captureId != null) 'captureId': captureId,
      };
      items.add(
        ChangeItem(
          toolName: change.toolName,
          args: args,
          humanSummary: formatPlanChangeSummary(change, blockById),
        ),
      );
    }

    final changeSet = AgentDomainEntity.changeSet(
      id: 'plan_diff:${_uuid.v4()}',
      agentId: agentId,
      taskId: plan.id,
      threadId: threadId,
      runKey: runKey,
      status: ChangeSetStatus.pending,
      items: items,
      createdAt: now,
      vectorClock: null,
    ) as ChangeSetEntity;
    await syncService.upsertEntity(changeSet);

    onPersistedStateChanged
      ?..call(agentId)
      ..call(changeSet.id);
    return changeSet;
  }

  /// Apply some or all changes of [changeSetId] to the live plan.
  ///
  /// When [itemIndices] is null, every pending item is accepted; otherwise
  /// only the listed indices are processed. Accept is atomic: if any
  /// selected change cannot be applied (e.g., the target `blockId` is no
  /// longer present), nothing is written. Items already resolved are
  /// skipped silently — re-issuing accept against a partially-resolved set
  /// is safe. A change the user took off the card is rejected, and
  /// [leaveOpenTaskIds] are recorded as left open; see
  /// [DayAgentPlanWriter.resolvePlanDiff].
  Future<ChangeSetEntity> acceptPlanDiff({
    required String agentId,
    required String changeSetId,
    List<int>? itemIndices,
    List<String> leaveOpenTaskIds = const [],
  }) async {
    return writer.resolvePlanDiff(
      agentId: agentId,
      changeSetId: changeSetId,
      itemIndices: itemIndices,
      leaveOpenTaskIds: leaveOpenTaskIds,
      apply: true,
    );
  }

  /// Retract some or all changes of [changeSetId] without mutating the plan.
  ///
  /// Mirrors [acceptPlanDiff] but flips selected items' status to
  /// `rejected` (with `actor = user`, `verdict = rejected`) and leaves the
  /// plan entity untouched.
  Future<ChangeSetEntity> revertPlanDiff({
    required String agentId,
    required String changeSetId,
    List<int>? itemIndices,
  }) async {
    return writer.resolvePlanDiff(
      agentId: agentId,
      changeSetId: changeSetId,
      itemIndices: itemIndices,
      apply: false,
    );
  }

  /// Rename a **standalone** planned block in place — the inline
  /// title-edit affordance on Agenda cards and Day blocks (handoff v2
  /// item 3). Task-linked blocks take their titles from the task and
  /// are rejected here; rename the task instead.
  ///
  /// Throws [DayAgentCaptureException] when no plan exists, the agent
  /// does not own it, the block is unknown, or the block is
  /// task-linked.
  Future<DayPlanEntity> renameBlock({
    required String agentId,
    required String dayId,
    required String blockId,
    required String title,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw const DayAgentCaptureException(
        'block title must not be blank',
      );
    }
    await reads.requireIdentity(agentId);
    final plan = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
    if (plan == null) {
      throw DayAgentCaptureException(
        'no plan for $dayId; call draft_day_plan first',
      );
    }
    final block = plan.data.plannedBlocks
        .where((candidate) => candidate.id == blockId)
        .firstOrNull;
    if (block == null) {
      throw DayAgentCaptureException(
        'no block $blockId on the plan for $dayId',
      );
    }
    if (block.linkedId != null) {
      throw DayAgentCaptureException(
        'block $blockId is linked — rename its task or event instead',
      );
    }

    final now = clock.now();
    final renamedBlocks = [
      for (final candidate in plan.data.plannedBlocks)
        if (candidate.id == blockId)
          candidate.copyWith(title: trimmedTitle)
        else
          candidate,
    ];
    final renamedPlan = plan.copyWith(
      data: plan.data.copyWith(plannedBlocks: renamedBlocks),
      updatedAt: now,
    );

    await syncService.upsertEntity(renamedPlan);
    onPersistedStateChanged
      ?..call(agentId)
      ..call(dayId)
      ..call(renamedPlan.id);
    return renamedPlan;
  }

  /// Remembers on the day's plan that the user answered the planner's offer
  /// for [goalId]; no goal is offered again that day.
  Future<void> settleGoalOffer({
    required String agentId,
    required String dayId,
    required String goalId,
  }) async {
    await reads.requireIdentity(agentId);
    // Read and written as one, so an edit that arrives by sync is not lost.
    final planId = await syncService.runInTransaction(() async {
      final plan = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
      if (plan == null) {
        throw DayAgentCaptureException('no plan for $dayId');
      }
      await syncService.upsertEntity(
        plan.copyWith(
          data: plan.data.copyWith(askedGoalId: goalId),
          updatedAt: clock.now(),
        ),
      );
      return plan.id;
    });
    onPersistedStateChanged
      ?..call(agentId)
      ..call(dayId)
      ..call(planId);
  }

  /// Applies one atomic manual edit to a planned block.
  ///
  /// The block may move, resize, and—when it is standalone—change title or
  /// category in the same sync write. Linked title/category fields remain owned
  /// by the task or event, while imported calendar blocks remain owned by their
  /// calendar source. Category changes must stay inside the agent identity's
  /// allowed scope and use an active planning category. All ranges must stay
  /// inside the plan's local day.
  Future<DayPlanEntity> editBlock({
    required String agentId,
    required String dayId,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    String? categoryId,
    bool onlyIfFree = false,
  }) async {
    final identity = await reads.requireIdentity(agentId);
    final plan = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
    if (plan == null) {
      throw DayAgentCaptureException(
        'no plan for $dayId; call draft_day_plan first',
      );
    }
    final block = plan.data.plannedBlocks
        .where((candidate) => candidate.id == blockId)
        .firstOrNull;
    if (block == null) {
      throw DayAgentCaptureException(
        'no block $blockId on the plan for $dayId',
      );
    }
    if (block.type == PlannedBlockType.cal) {
      throw DayAgentCaptureException(
        'block $blockId is calendar-owned — edit it in the source calendar',
      );
    }

    final planDate = plan.data.planDate;
    final dayStart = planDate.dateOnly;
    final dayEnd = dayStart.addCalendarDays(1);
    if (!start.isBefore(end)) {
      throw const DayAgentCaptureException(
        'block start must be before block end',
      );
    }
    if (start.isBefore(dayStart) || end.isAfter(dayEnd)) {
      throw DayAgentCaptureException(
        'block range must stay inside ${planDate.toIso8601String()}',
      );
    }

    final trimmedTitle = title?.trim();
    if (title != null && (trimmedTitle == null || trimmedTitle.isEmpty)) {
      throw const DayAgentCaptureException(
        'block title must not be blank',
      );
    }
    final trimmedCategoryId = categoryId?.trim();
    if (categoryId != null &&
        (trimmedCategoryId == null || trimmedCategoryId.isEmpty)) {
      throw const DayAgentCaptureException(
        'block category must not be blank',
      );
    }
    final titleChanged = trimmedTitle != null && trimmedTitle != block.title;
    final categoryChanged =
        trimmedCategoryId != null && trimmedCategoryId != block.categoryId;
    if (block.linkedId != null && (titleChanged || categoryChanged)) {
      throw DayAgentCaptureException(
        'block $blockId is linked — edit title/category on its task or event',
      );
    }
    if (block.type == PlannedBlockType.buffer &&
        (titleChanged || categoryChanged)) {
      throw DayAgentCaptureException(
        'block $blockId is a buffer — only its time range is editable',
      );
    }
    if (categoryChanged) {
      final category = await journalDb.getCategoryById(trimmedCategoryId);
      if (!categoryAllowed(
            trimmedCategoryId,
            identity.allowedCategoryIds,
          ) ||
          category == null ||
          category.deletedAt != null ||
          !category.active ||
          !(category.isAvailableForDayPlan ?? false)) {
        throw DayAgentCaptureException(
          'category $trimmedCategoryId is not available',
        );
      }
    }

    if (onlyIfFree) requireFreeSlot(plan, start, end, moving: blockId);
    final timeChanged = start != block.startTime || end != block.endTime;
    if (!timeChanged && !titleChanged && !categoryChanged) return plan;

    final editedBlocks =
        [
          for (final candidate in plan.data.plannedBlocks)
            if (candidate.id == blockId)
              candidate.copyWith(
                startTime: start,
                endTime: end,
                title: trimmedTitle ?? candidate.title,
                categoryId: trimmedCategoryId ?? candidate.categoryId,
                remainingMinutes: _remainderAfterResize(
                  candidate,
                  start: start,
                  end: end,
                ),
              )
            else
              candidate,
        ]..sort((a, b) {
          final byStart = a.startTime.compareTo(b.startTime);
          return byStart != 0 ? byStart : a.id.compareTo(b.id);
        });
    final now = clock.now();
    final editedPlan = plan.copyWith(
      data: plan.data.copyWith(plannedBlocks: editedBlocks),
      scheduledMinutes: scheduledMinutesFor(editedBlocks),
      updatedAt: now,
    );

    await syncService.upsertEntity(editedPlan);
    onPersistedStateChanged
      ?..call(agentId)
      ..call(dayId)
      ..call(editedPlan.id);
    return editedPlan;
  }
}

/// Throws unless no block of [plan] but the one [moving] holds time between
/// [start] and [end]: free when it was offered, it can be taken since.
void requireFreeSlot(
  DayPlanEntity plan,
  DateTime start,
  DateTime end, {
  String? moving,
}) {
  if (plan.data.plannedBlocks.any(
    (block) =>
        block.id != moving &&
        block.state != PlannedBlockState.dropped &&
        block.startTime.isBefore(end) &&
        block.endTime.isAfter(start),
  )) {
    throw DayAgentCaptureException('$start to $end is no longer free');
  }
}

/// The outstanding minutes a partial block still has after being resized.
///
/// `allocated + remainingMinutes` is the task's estimate, so the estimate
/// survives a resize without being known here: giving the block n more
/// minutes leaves n fewer outstanding. Keeping the stored number would state
/// an estimate the plan no longer implies — a 60-minute block with 120 left,
/// dragged out to 90, covers 90 of 180 and has 90 left, not 120. It floors at
/// zero rather than going negative when a block grows past its estimate.
int? _remainderAfterResize(
  PlannedBlock block, {
  required DateTime start,
  required DateTime end,
}) {
  final remaining = block.remainingMinutes;
  if (remaining == null) return null;
  final grewBy =
      end.difference(start).inMinutes -
      block.endTime.difference(block.startTime).inMinutes;
  final adjusted = remaining - grewBy;
  return adjusted < 0 ? 0 : adjusted;
}
