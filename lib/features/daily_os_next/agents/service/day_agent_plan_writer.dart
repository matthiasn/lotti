import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/prompt/day_agent_prompt_sections.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Persistence-side day-plan operations: drafting plans, resolving plan
/// diffs, and summarizing recent drafting patterns.
class DayAgentPlanWriter {
  /// Creates the plan writer collaborator.
  new({
    required this.agentRepository,
    required this.syncService,
    required this.journalDb,
    required this.reads,
    this.onPersistedStateChanged,
  });

  /// Agent entity/link repository.
  final AgentRepository agentRepository;

  /// Sync-aware agent writer.
  final AgentSyncService syncService;

  /// Journal DB used for task/category reads while drafting.
  final JournalDb journalDb;

  /// Shared plan-entity reads.
  final DayAgentPlanReads reads;

  /// Callback fired when persisted state changes.
  final void Function(String id)? onPersistedStateChanged;

  /// Apply or reject some/all changes of [changeSetId] against the live plan.
  ///
  /// A change the user took off its card is rejected even when the rest is
  /// applied. A drafted day needs no plan to apply to: saving it makes one.
  /// [leaveOpenTaskIds] are the due tasks the user leaves without a slot by
  /// saving, recorded on the plan. What each applied change replaced is kept
  /// on its item, for Undo.
  Future<ChangeSetEntity> resolvePlanDiff({
    required String agentId,
    required String changeSetId,
    required List<int>? itemIndices,
    required bool apply,
    List<String> leaveOpenTaskIds = const [],
  }) async {
    final identity = await reads.requireIdentity(agentId);
    final loaded = await agentRepository.getEntity(changeSetId);
    if (loaded is! ChangeSetEntity ||
        loaded.deletedAt != null ||
        // The coordinator's changes are listed for the day's own agent, so
        // they can be decided there too.
        !canChangeDailyOsDayArtifact(
          agentId: agentId,
          ownerAgentId: loaded.agentId,
          dayId: dayIdFromPlanEntityId(loaded.taskId),
        )) {
      throw DayAgentCaptureException('change set $changeSetId not found');
    }
    final changeSet = loaded;
    final stored = await reads.draftPlanForDay(
      agentId: agentId,
      dayId: dayIdFromPlanEntityId(changeSet.taskId),
    );
    final draft = isPlanDraftId(changeSet.id)
        ? _DraftFields.of(changeSet)
        : null;
    final plan = stored ?? draft?.emptyPlan(changeSet, clock.now());
    if (plan == null) {
      throw DayAgentCaptureException(
        'plan ${changeSet.taskId} no longer exists',
      );
    }
    final selected = selectIndices(
      itemIndices: itemIndices,
      itemCount: changeSet.items.length,
    );
    final pendingByIndex = <int, ChangeItem>{};
    for (final index in selected) {
      final item = changeSet.items[index];
      if (item.status == ChangeItemStatus.pending) {
        pendingByIndex[index] = item;
      }
    }
    final applied = {
      for (final entry in pendingByIndex.entries)
        if (apply && !isRemovedPlanItem(entry.value)) entry.key: entry.value,
    };

    // Task id -> its category, resolved inside the apply branch below and read
    // again when the changes are applied, so a block always lands in the
    // category of the task it names.
    var taskCategoryIds = const <String, String?>{};

    if (apply) {
      // Pre-validate every pending selected change against the current
      // plan before mutating anything (atomic all-or-nothing). The sweep
      // is order-aware (drops/moves earlier in the batch affect later
      // items) and re-runs the propose-time invariants against the
      // *resolving* agent's allowed categories so a synced ChangeItem
      // cannot smuggle an unauthorized category or out-of-day timestamp
      // past the apply path.
      // Task references and the clock are re-resolved here, not carried over
      // from proposal time: a ChangeSet is durable and synced, so it can be
      // accepted long after it was written — by which point the task may have
      // been deleted or moved out of scope, and the part of the day it aimed
      // at may already have passed — or arrive from a peer on an older build
      // that never ran these checks at all.
      // Both the tasks a change proposes and the ones already on the blocks it
      // touches. A move that leaves the taskId alone still has its category
      // re-derived, so a change set written before this rule is filed
      // correctly when the user accepts it rather than persisting the old
      // mismatch.
      final blocksById = {
        for (final block in plan.data.plannedBlocks) block.id: block,
      };
      final referencedTaskIds = <String>{
        for (final entry in applied.entries) ...{
          if (entry.value.args['taskId'] case final String taskId) taskId,
          if (entry.value.args['blockId'] case final String blockId)
            if (blocksById[blockId]?.taskId case final String onBlock) onBlock,
        },
      };
      taskCategoryIds = await resolveAllowedTaskIds(
        journalDb: journalDb,
        taskIds: referencedTaskIds,
        allowedCategoryIds: identity.allowedCategoryIds,
      );
      validateApplicablePlanDiffBatch(
        applied.entries,
        plan,
        identity.allowedCategoryIds,
        allowedTaskIds: taskCategoryIds.keys.toSet(),
      );
    }

    final now = clock.now();
    final updatedItems = List<ChangeItem>.of(changeSet.items);
    final decisions = <ChangeDecisionEntity>[];
    var mutatedBlocks = List<PlannedBlock>.of(plan.data.plannedBlocks);
    final addedBlockState = stateForAcceptedAddedBlock(plan.data.status);

    for (final entry in pendingByIndex.entries) {
      final index = entry.key;
      final item = entry.value;
      final applies = applied.containsKey(index);
      var decided = item;
      if (applies) {
        decided = _withUndo(item, mutatedBlocks);
        mutatedBlocks = applyPlanDiffItem(
          decided,
          mutatedBlocks,
          addedBlockState: addedBlockState,
          taskCategoryIds: taskCategoryIds,
        );
      }
      updatedItems[index] = decided.withStatus(
        applies ? ChangeItemStatus.confirmed : ChangeItemStatus.rejected,
      );
      final decisionId = '${changeSet.id}:decision:$index';
      decisions.add(
        AgentDomainEntity.changeDecision(
          id: decisionId,
          agentId: agentId,
          changeSetId: changeSet.id,
          itemIndex: index,
          toolName: item.toolName,
          verdict: applies
              ? ChangeDecisionVerdict.confirmed
              : ChangeDecisionVerdict.rejected,
          createdAt: now,
          // Decided again after an Undo: the row succeeds the earlier one.
          vectorClock: (await agentRepository.getEntity(decisionId))
              ?.vectorClock,
          taskId: plan.id,
          humanSummary: item.humanSummary,
          args: item.args,
        ) as ChangeDecisionEntity,
      );
    }

    // Taken once all are applied, so two changes to one block agree on it.
    final blocksAfter = {for (final block in mutatedBlocks) block.id: block};
    for (final index in applied.keys) {
      final args = updatedItems[index].args;
      final after = blocksAfter[changedBlockId(updatedItems[index])];
      updatedItems[index] = updatedItems[index].copyWith(
        args: {
          for (final MapEntry(:key, :value) in args.entries)
            if (key != PlanItemArgs.after) key: value,
          PlanItemArgs.after: ?after?.toJson(),
        },
      );
    }

    final planned = {for (final block in mutatedBlocks) ?block.taskId};
    final leftOpen = [
      if (applied.isNotEmpty)
        for (final id in leaveOpenTaskIds)
          if (!planned.contains(id) && !plan.data.leftOpenTaskIds.contains(id))
            id,
    ];
    final scheduledLeftOpen = [
      if (applied.isNotEmpty)
        for (final id in plan.data.leftOpenTaskIds)
          if (planned.contains(id)) id,
    ];
    if (leftOpen.isNotEmpty ||
        scheduledLeftOpen.isNotEmpty ||
        (stored == null && applied.isNotEmpty)) {
      final args = {
        ...updatedItems.first.args,
        if (leftOpen.isNotEmpty) PlanItemArgs.leftOpen: leftOpen,
        if (scheduledLeftOpen.isNotEmpty)
          PlanItemArgs.scheduledLeftOpen: scheduledLeftOpen,
        if (stored == null) PlanItemArgs.createdPlan: true,
      };
      updatedItems[0] = pendingByIndex.containsKey(0)
          ? updatedItems.first.copyWith(args: args)
          : updatedItems.first.withArgs(args);
    }

    final newSetStatus = ChangeItem.deriveSetStatus(updatedItems);
    final updatedChangeSet = changeSet.copyWith(
      items: updatedItems,
      status: newSetStatus,
      resolvedAt: ChangeItem.deriveResolvedAt(
        newStatus: newSetStatus,
        existingStatus: changeSet.status,
        existingResolvedAt: changeSet.resolvedAt,
        now: now,
      ),
    );

    DayPlanEntity? updatedPlan;
    if (applied.isNotEmpty) {
      updatedPlan = planWithBlocks(
        draft == null ? plan : draft.appliedTo(plan, changeSet.runKey),
        mutatedBlocks,
        now: now,
        leftOpenTaskIds: [
          for (final id in [...plan.data.leftOpenTaskIds, ...leftOpen])
            if (!planned.contains(id)) id,
        ],
      );
    }

    await syncService.runInTransaction(() async {
      await syncService.upsertEntity(updatedChangeSet);
      for (final decision in decisions) {
        await syncService.upsertEntity(decision);
      }
      if (updatedPlan != null) {
        await syncService.upsertEntity(updatedPlan);
      }
    });

    onPersistedStateChanged
      ?..call(agentId)
      ..call(changeSet.id);
    if (updatedPlan != null) {
      onPersistedStateChanged
        ?..call(updatedPlan.dayId)
        ..call(updatedPlan.id);
    }
    return updatedChangeSet;
  }

  /// [item] with what undoing it needs: the id its added block takes, or the
  /// block among [blocks] it moves or drops, as it is now.
  static ChangeItem _withUndo(ChangeItem item, List<PlannedBlock> blocks) {
    if (item.toolName == 'add_block') {
      return item.args[PlanItemArgs.newBlockId] is String
          ? item
          : item.copyWith(
              args: {
                ...item.args,
                PlanItemArgs.newBlockId: 'block_${_uuid.v4()}',
              },
            );
    }
    final before = blocks.firstWhere(
      (block) => block.id == item.args['blockId'],
    );
    return item.copyWith(
      args: {...item.args, PlanItemArgs.before: before.toJson()},
    );
  }

  /// Persist a model-emitted draft plan, or with [persist] false only check
  /// it and return the plan it would write.
  ///
  /// Open-window drafts must contain at least one valid block. Once the
  /// planning window advertised to the model is closed, a fresh draft must be
  /// empty, while a non-empty baseline must be echoed exactly and is persisted
  /// as a metadata-preserving no-op with only wake provenance and the write
  /// timestamp advanced.
  Future<DayPlanEntity> persistDraftPlan({
    required String agentId,
    required String dayId,
    required DateTime planDate,
    required List<Object?> rawBlocks,
    String? captureId,
    List<Object?> rawEnergyBands = const [],
    List<String> decidedTaskIds = const [],
    int capacityMinutes = 480,
    String? dayLabel,
    String? runKey,
    DateTime? planningSnapshotAt,
    DayPlanEntity? planningBaselinePlan,
    bool persist = true,
  }) async {
    final identity = await reads.requireIdentity(agentId);
    if (identity.allowedCategoryIds.isNotEmpty) {
      for (final categoryId in identity.allowedCategoryIds) {
        if (categoryId.trim().isEmpty) {
          throw const DayAgentCaptureException(
            'allowed category ids must not be empty',
          );
        }
      }
    }
    if (dayId != dayAgentIdForDate(planDate)) {
      throw DayAgentCaptureException(
        'dayId must match planDate (${dayAgentIdForDate(planDate)})',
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
    if (capacityMinutes <= 0) {
      throw const DayAgentCaptureException(
        'capacityMinutes must be greater than zero',
      );
    }

    final now = clock.now();
    // The model planned against the window rendered before inference. Reusing
    // that snapshot here prevents the padded advertised start from moving
    // while the model thinks and turning a valid final slot into a closed
    // window at persistence time. Direct service callers still validate
    // against the live clock.
    final validationNow = planningSnapshotAt ?? now;
    final allowedCategoryIds = identity.allowedCategoryIds;
    final existing = await reads.draftPlanForDay(
      agentId: agentId,
      dayId: dayId,
    );
    if (existing != null && existing.data.status is DayPlanStatusCommitted) {
      // ADR 0006: a committed plan is user-approved state — including block
      // progress — and may only change through an approved ChangeSet. A
      // redraft here would wholesale replace it without any approval gate.
      throw const DayAgentCaptureException(
        'draft_day_plan cannot replace a committed plan. Propose changes '
        'with propose_plan_diff instead so the user can approve them.',
      );
    }
    final windowClosed = draftPlanningWindowClosed(
      planDate: planDate,
      now: validationNow,
    );
    if (planningBaselinePlan != null &&
        (planningBaselinePlan.dayId != dayId ||
            !canReadDailyOsDayArtifact(
              readerAgentId: agentId,
              ownerAgentId: planningBaselinePlan.agentId,
              dayId: dayId,
            ))) {
      throw const DayAgentCaptureException(
        'planning baseline must belong to the readable target day',
      );
    }
    // A closed wake validates the echo against the exact plan serialized into
    // its prompt, not a second read after inference. Without a workflow
    // snapshot (direct service callers), the current plan remains the
    // baseline.
    final validationBaseline = windowClosed && planningSnapshotAt != null
        ? planningBaselinePlan
        : existing;
    // A redraft may repeat a baseline block that has already started; it may
    // not invent one there.
    final validationBaselineBlocks =
        validationBaseline?.data.plannedBlocks ?? const <PlannedBlock>[];
    final baselineBlocks = {
      for (final block in validationBaselineBlocks) block.id: block,
    };
    final validateClosedBaseline =
        windowClosed && validationBaselineBlocks.isNotEmpty;
    // Persisted task/category pairs let a closed baseline remain its own
    // authority without re-resolving today's live journal rows.
    final baselineTaskCategories = <String, String?>{
      for (final block in baselineBlocks.values)
        ?block.taskId: block.categoryId,
    };
    // Otherwise resolve and category-filter like every other task reference.
    // This argument is written by the model itself, so an unchecked set let it
    // reference a deleted task, a non-existent one, or one belonging to a
    // category this agent may not touch, just by echoing the id into its own
    // `draft_day_plan` call.
    final decidedTasks = validateClosedBaseline
        ? baselineTaskCategories
        : await _resolveTaskIds(decidedTaskIds, allowedCategoryIds);
    final allowedExistingTaskIds = validateClosedBaseline
        ? baselineTaskCategories
        : await _allowedExistingTaskIds(rawBlocks, allowedCategoryIds);
    final blocks = <PlannedBlock>[];
    for (final raw in rawBlocks) {
      // A zero-length buffer is decoration that represents no time; dropping
      // it keeps the plan it was wrapped around. Closed-window echoes are
      // exempt: there the list must match the baseline exactly.
      if (!validateClosedBaseline && isDroppableEmptyBuffer(raw)) continue;
      blocks.add(
        validateClosedBaseline
            // Closed-window validation compares the model echo with historical
            // stored data. Legacy blocks may have nullable title/reason fields
            // that the current creation contract rejects, so decode only the
            // persisted shape here and let exact equality below enforce the
            // no-op. The accepted result never replaces the stored payload.
            ? _parseClosedBaselineEcho(raw)
            : parsePlannedBlock(
                raw: raw,
                day: planDate,
                allowedCategoryIds: allowedCategoryIds,
                decidedTaskIds: decidedTasks,
                allowedExistingTaskIds: allowedExistingTaskIds,
                baselineBlocks: baselineBlocks,
              ),
      );
    }
    if (!validateClosedBaseline) {
      _keepEvents(blocks, validationBaselineBlocks);
    }
    if (!windowClosed &&
        {for (final block in blocks) block.id}.length != blocks.length) {
      throw const DayAgentCaptureException(
        'draft_day_plan block ids must be unique',
      );
    }
    if (windowClosed) {
      if (validationBaselineBlocks.isEmpty && blocks.isNotEmpty) {
        throw const DayAgentCaptureException(
          'The planning window is closed: the day is over. A fresh draft must '
          'persist an empty plan instead of adding blocks.',
        );
      }
      // The echo cannot name a block's event, so events are left out of it.
      final promptBaselineBlocks = [
        for (final block in validationBaselineBlocks)
          (planningSnapshotAt == null ? block : _asRenderedPromptBlock(block))
              .copyWith(eventId: null),
      ];
      final baselineRepeatedExactly = _sameBlocksWithMultiplicity(
        promptBaselineBlocks,
        // The schema requires a `reason` on every block, but a legacy
        // baseline block may have none, leaving the echo no way to be both
        // schema-valid and byte-identical. A reason supplied where the
        // baseline had none is dropped before the comparison: this path
        // persists the stored payload, never the echo, so the invented text
        // changes nothing either way.
        _withoutReasonsTheBaselineLacks(promptBaselineBlocks, blocks),
      );
      if (validationBaselineBlocks.isNotEmpty && !baselineRepeatedExactly) {
        throw const DayAgentCaptureException(
          'The planning window is closed: the day is over. Preserve every '
          'block from the non-empty baseline unchanged.',
        );
      }
      if (validationBaseline != null && existing == null) {
        throw const DayAgentCaptureException(
          'The planning baseline changed while the plan was being drafted. '
          'The deleted plan was not restored.',
        );
      }
    } else if (blocks.isEmpty &&
        remainingPlanningMinutes(
              planDate: planDate,
              now: validationNow,
              capacityMinutes: capacityMinutes,
            ) >
            0) {
      throw const DayAgentCaptureException(
        'draft_day_plan requires at least one block while the day has time '
        'left',
      );
    }
    DayPlanEntity? preparedPlan;
    if (!windowClosed || existing == null) {
      blocks.sort(comparePlannedBlocks);
      // Energy bands are optional colour on the plan, and a model that gets
      // one wrong — an omitted `level`, a band outside the day — should not
      // cost the schedule itself. The bands it did get right are kept.
      final bands = <DayAgentEnergyBand>[];
      for (final raw in rawEnergyBands) {
        try {
          bands.add(parseEnergyBand(raw: raw, day: planDate));
        } on DayAgentCaptureException {
          continue;
        }
      }
      final scheduledMinutes = scheduledMinutesFor(blocks);
      final pinnedTasks = pinnedTasksFor(blocks);
      preparedPlan = AgentDomainEntity.dayPlan(
        id: dayAgentPlanEntityId(dayId),
        agentId: agentId,
        dayId: dayId,
        captureId: captureId,
        // Provenance for the durable draft job: which wake wrote this.
        // Without it the executor can only ask "was a plan touched
        // after I asked?", which a concurrent wake's write answers just
        // as well as this job's own.
        runKey: runKey,
        planDate: localDay(planDate),
        data: DayPlanData(
          planDate: localDay(planDate),
          status: const DayPlanStatus.draft(),
          dayLabel: blankToNull(dayLabel),
          plannedBlocks: blocks,
          pinnedTasks: pinnedTasks,
          // Answered for the day, whatever becomes of its plan.
          askedGoalId: existing?.data.askedGoalId,
        ),
        energyBands: bands,
        capacityMinutes: capacityMinutes,
        scheduledMinutes: scheduledMinutes,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        // Seed from the persisted register so the sync layer's
        // next-clock stamp causally DOMINATES the prior plan (same
        // discipline as _writeDaySummary and the rollup rewrite);
        // null would downgrade a redraft to wall-clock LWW against
        // any revision that synced in meanwhile.
        vectorClock: existing?.vectorClock,
      ) as DayPlanEntity;
    }

    if (!persist) return preparedPlan ?? existing!;

    final plan = await syncService.runInTransaction(() async {
      late final DayPlanEntity planToWrite;
      if (windowClosed) {
        // Re-read inside the same transaction as the no-op write. A manual or
        // synced edit can land after the earlier validation read; copying that
        // transactional value ensures finalization cannot overwrite it with a
        // stale whole-row snapshot.
        final latest = await reads.draftPlanForDay(
          agentId: agentId,
          dayId: dayId,
        );
        if (validationBaseline != null && latest == null) {
          throw const DayAgentCaptureException(
            'The planning baseline changed while the plan was being drafted. '
            'The deleted plan was not restored.',
          );
        }
        planToWrite = latest == null
            ? preparedPlan!
            : latest.copyWith(
                runKey: runKey ?? latest.runKey,
                updatedAt: now,
                vectorClock: latest.vectorClock,
              );
      } else {
        planToWrite = preparedPlan!;
      }

      await syncService.upsertEntity(planToWrite);
      if (captureId != null) {
        await syncService.upsertLink(
          AgentLink.captureToPlan(
            id: 'capture_to_plan:$captureId:${planToWrite.id}',
            fromId: captureId,
            toId: planToWrite.id,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        );
      }
      return planToWrite;
    });

    onPersistedStateChanged
      ?..call(agentId)
      ..call(dayId)
      ..call(plan.id);
    return plan;
  }

  Future<Map<String, String?>> _allowedExistingTaskIds(
    List<Object?> rawBlocks,
    Set<String> allowedCategoryIds,
  ) async {
    final referenced = <String>{};
    for (final raw in rawBlocks) {
      if (raw is! Map) continue;
      final taskId = optionalStringArg(raw['taskId']);
      if (taskId != null) referenced.add(taskId);
    }
    if (referenced.isEmpty) return const <String, String?>{};

    return _resolveTaskIds(referenced, allowedCategoryIds);
  }

  Future<Map<String, String?>> _resolveTaskIds(
    Iterable<String> taskIds,
    Set<String> allowedCategoryIds,
  ) => resolveAllowedTaskIds(
    journalDb: journalDb,
    taskIds: taskIds,
    allowedCategoryIds: allowedCategoryIds,
  );

  PlannedBlock _parseClosedBaselineEcho(Object? raw) {
    if (raw is! Map) {
      throw const DayAgentCaptureException('block must be an object');
    }
    final data = raw.cast<String, dynamic>();
    return PlannedBlock(
      id: requiredStringArg(data, 'id'),
      categoryId: requiredStringArg(data, 'categoryId'),
      startTime: requiredDateTimeArg(data, 'start'),
      endTime: requiredDateTimeArg(data, 'end'),
      note: optionalStringArg(data['note']),
      taskId: optionalStringArg(data['taskId']),
      title: optionalStringArg(data['title']),
      remainingMinutes: optionalIntArg(data['remainingMinutes']),
      type:
          optionalEnumArg(
            PlannedBlockType.values,
            optionalStringArg(data['type']),
          ) ??
          PlannedBlockType.ai,
      state:
          optionalEnumArg(
            PlannedBlockState.values,
            optionalStringArg(data['state']),
          ) ??
          PlannedBlockState.drafted,
      reason: optionalStringArg(data['reason']),
    );
  }

  /// Clears an echoed `reason` wherever the baseline block of the same id
  /// carries none, so a schema-required field cannot fail an exact repeat.
  List<PlannedBlock> _withoutReasonsTheBaselineLacks(
    List<PlannedBlock> baseline,
    List<PlannedBlock> emitted,
  ) {
    final reasonlessIds = {
      for (final block in baseline)
        if (block.reason == null) block.id,
    };
    if (reasonlessIds.isEmpty) return emitted;
    return [
      for (final block in emitted)
        if (block.reason != null && reasonlessIds.contains(block.id))
          block.copyWith(reason: null)
        else
          block,
    ];
  }

  bool _sameBlocksWithMultiplicity(
    List<PlannedBlock> baseline,
    List<PlannedBlock> emitted,
  ) {
    if (baseline.length != emitted.length) return false;
    final unmatched = List<PlannedBlock>.of(baseline);
    for (final block in emitted) {
      final match = unmatched.indexOf(block);
      if (match == -1) return false;
      unmatched.removeAt(match);
    }
    return true;
  }

  /// Gives the event of each [baseline] block back to its successor in
  /// [blocks]: the block with its id, or else the one that carries its title
  /// and nothing else. Only the user ties and unties an event, so a redraft
  /// moves the block and leaves what it is alone.
  static void _keepEvents(
    List<PlannedBlock> blocks,
    List<PlannedBlock> baseline,
  ) {
    String? named(PlannedBlock block) => block.title?.trim().toLowerCase();
    // A block that kept its id is still what it was: no event of the same
    // title moves onto it.
    final keptIds = {for (final kept in baseline) kept.id};
    for (final held in baseline) {
      if (held.eventId == null) continue;
      var index = blocks.indexWhere((block) => block.id == held.id);
      if (index == -1) {
        index = blocks.indexWhere(
          (block) =>
              block.linkedId == null &&
              !keptIds.contains(block.id) &&
              block.type != PlannedBlockType.buffer &&
              named(block) == named(held),
        );
      }
      if (index == -1) continue;
      blocks[index] = blocks[index].copyWith(
        eventId: held.eventId,
        taskId: null,
        remainingMinutes: null,
        title: held.title,
        categoryId: held.categoryId,
        type: held.type,
      );
    }
  }

  PlannedBlock _asRenderedPromptBlock(PlannedBlock block) => block.copyWith(
    id: neutralizePromptTags(block.id),
    categoryId: neutralizePromptTags(block.categoryId),
    note: block.note == null ? null : neutralizePromptTags(block.note!),
    taskId: block.taskId == null ? null : neutralizePromptTags(block.taskId!),
    title: block.title == null ? null : neutralizePromptTags(block.title!),
    reason: block.reason == null ? null : neutralizePromptTags(block.reason!),
  );
}

/// [plan] holding [blocks], sorted, with everything derived from them.
DayPlanEntity planWithBlocks(
  DayPlanEntity plan,
  List<PlannedBlock> blocks, {
  required DateTime now,
  required List<String> leftOpenTaskIds,
}) {
  final sorted = List.of(blocks)..sort(comparePlannedBlocks);
  return plan.copyWith(
    data: plan.data.copyWith(
      plannedBlocks: sorted,
      pinnedTasks: pinnedTasksFor(sorted),
      leftOpenTaskIds: leftOpenTaskIds,
    ),
    scheduledMinutes: scheduledMinutesFor(sorted),
    updatedAt: now,
  );
}

/// The plan-level fields a drafted day keeps on its first item until it is
/// saved ([PlanItemArgs.draft]).
class _DraftFields {
  const new({
    required this.capacityMinutes,
    required this.energyBands,
    this.dayLabel,
  });

  factory of(ChangeSetEntity draft) {
    final json = switch (draft.items.first.args[PlanItemArgs.draft]) {
      final Map<dynamic, dynamic> json => json.cast<String, dynamic>(),
      _ => const <String, dynamic>{},
    };
    return _DraftFields(
      capacityMinutes: json['capacityMinutes'] as int? ?? 480,
      energyBands: [
        for (final band in json['energyBands'] as List? ?? const [])
          DayAgentEnergyBand.fromJson((band as Map).cast<String, dynamic>()),
      ],
      dayLabel: json['dayLabel'] as String?,
    );
  }

  final int capacityMinutes;
  final List<DayAgentEnergyBand> energyBands;
  final String? dayLabel;

  DayPlanEntity? emptyPlan(ChangeSetEntity draft, DateTime now) {
    final dayId = dayIdFromPlanEntityId(draft.taskId);
    final date = dateFromDayId(dayId);
    if (date == null) return null;
    return AgentDomainEntity.dayPlan(
      id: draft.taskId,
      agentId: draft.agentId,
      dayId: dayId,
      planDate: localDay(date),
      data: DayPlanData(
        planDate: localDay(date),
        status: const DayPlanStatus.draft(),
      ),
      createdAt: now,
      updatedAt: now,
      vectorClock: null,
    ) as DayPlanEntity;
  }

  DayPlanEntity appliedTo(DayPlanEntity plan, String runKey) => plan.copyWith(
    data: plan.data.copyWith(dayLabel: dayLabel ?? plan.data.dayLabel),
    energyBands: energyBands.isEmpty ? plan.energyBands : energyBands,
    capacityMinutes: capacityMinutes,
    runKey: runKey,
  );
}
