import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_writer.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A day drafted in the planning chat, waiting for the user, and what they
/// do to it on its card before they save it (ADR 0231).
///
/// The draft is a [ChangeSetEntity] under [planDraftIdPrefix] whose items are
/// the changes that turn the saved plan — nothing, on an unplanned day — into
/// the drafted one. The plan itself is written only when the user saves, by
/// [DayAgentPlanWriter.resolvePlanDiff], so the day never shows a plan nobody
/// agreed to.
class DayAgentPlanDrafts {
  new({
    required this.agentRepository,
    required this.syncService,
    required this.journalDb,
    required this.reads,
    required this.pendingPlanDiffs,
    this.onPersistedStateChanged,
  });

  final AgentRepository agentRepository;
  final AgentSyncService syncService;
  final JournalDb journalDb;
  final DayAgentPlanReads reads;

  /// The day's plan changes still waiting for the user.
  final Future<List<ChangeSetEntity>> Function({
    required String agentId,
    required String dayId,
  })
  pendingPlanDiffs;

  final void Function(String id)? onPersistedStateChanged;

  /// Stores [drafted] as changes to the plan of its day and retires the
  /// drafts of that day still waiting: there is one live draft.
  /// [userTimedBlockIds] are the blocks whose start the user gave.
  Future<ChangeSetEntity> propose({
    required String agentId,
    required String threadId,
    required String runKey,
    required DayPlanEntity drafted,
    Set<String> userTimedBlockIds = const {},
  }) async {
    final saved = await reads.draftPlanForDay(
      agentId: agentId,
      dayId: drafted.dayId,
    );
    final items = _changesTo(
      drafted.data.plannedBlocks,
      from: saved?.data.plannedBlocks ?? const [],
      userTimedBlockIds: userTimedBlockIds,
    );
    if (items.isEmpty) {
      throw const DayAgentCaptureException(
        'this draft is the plan as it already stands, so there is nothing '
        'for the user to save',
      );
    }
    final now = clock.now();
    final draft = await syncService.runInTransaction(() async {
      final older = [
        for (final set in await pendingPlanDiffs(
          agentId: agentId,
          dayId: drafted.dayId,
        ))
          if (isPlanDraftId(set.id)) set,
      ];
      final setAside = [
        for (final set in older)
          for (final gone in setAsideIn(set))
            if (!drafted.data.plannedBlocks.any(
              (block) => gone.taskId == null
                  ? _sameTitle(block.title, gone.title)
                  : block.taskId == gone.taskId,
            ))
              {'title': gone.title, 'taskId': ?gone.taskId},
      ];
      items[0] = items.first.copyWith(
        args: {
          ...items.first.args,
          PlanItemArgs.draft: {
            'capacityMinutes': drafted.capacityMinutes,
            'dayLabel': ?drafted.data.dayLabel,
            'energyBands': [
              for (final band in drafted.energyBands) band.toJson(),
            ],
            if (setAside.isNotEmpty) 'setAside': setAside,
          },
        },
      );
      for (final set in older) {
        await _save(
          set,
          [
            for (final item in set.items)
              if (item.status == ChangeItemStatus.pending)
                item.withStatus(ChangeItemStatus.retracted)
              else
                item,
          ],
          now: now,
        );
      }
      final draft = AgentDomainEntity.changeSet(
        id: '$planDraftIdPrefix${_uuid.v4()}',
        agentId: agentId,
        taskId: drafted.id,
        threadId: threadId,
        runKey: runKey,
        status: ChangeSetStatus.pending,
        items: items,
        createdAt: now,
        vectorClock: null,
      ) as ChangeSetEntity;
      await syncService.upsertEntity(draft);
      return draft;
    });
    _notify(draft);
    return draft;
  }

  /// Takes the waiting change at [index] off its card, or puts it back. It
  /// stays in the set either way, so the card can show what is gone; saving
  /// rejects it.
  Future<ChangeSetEntity> setRemoved({
    required String changeSetId,
    required int index,
    required bool removed,
  }) => _edit(changeSetId, (items) {
    if (index < 0 ||
        index >= items.length ||
        items[index].status != ChangeItemStatus.pending) {
      throw DayAgentCaptureException(
        'change $index of $changeSetId no longer waits for a decision',
      );
    }
    items[index] = items[index].withArgs(
      _with(items[index].args, PlanItemArgs.removed, removed ? true : null),
    );
  });

  /// Puts the task [taskId] on the card from [start] to [end], the slot the
  /// user picked it for. A change they took off for that task comes back
  /// there instead of standing beside it.
  Future<ChangeSetEntity> fillSlot({
    required String changeSetId,
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) async {
    final task = await journalDb.journalEntityById(taskId);
    final categoryId = task?.meta.categoryId;
    if (task is! Task ||
        task.meta.deletedAt != null ||
        categoryId == null ||
        !end.isAfter(start)) {
      throw DayAgentCaptureException('cannot plan task $taskId in that slot');
    }
    return _edit(changeSetId, (items) {
      final change = PlanDiffChange(
        action: PlanDiffAction.added,
        reason: '',
        to: PlanBlockSnapshot(
          start: start,
          end: end,
          title: task.data.title,
          categoryId: categoryId,
          taskId: taskId,
          type: PlannedBlockType.manual,
        ),
      );
      final args = {...change.toArgs(), PlanItemArgs.userTimed: true};
      final off = items.indexWhere(
        (item) =>
            item.toolName == change.toolName &&
            item.status == ChangeItemStatus.pending &&
            isRemovedPlanItem(item) &&
            item.args['taskId'] == taskId,
      );
      if (off >= 0) {
        items[off] = items[off].withArgs(
          _with({...items[off].args, ...args}, PlanItemArgs.removed, null),
        );
        return;
      }
      items.add(
        ChangeItem(
          toolName: change.toolName,
          args: {...args, PlanItemArgs.newBlockId: 'block_${_uuid.v4()}'},
          humanSummary: formatPlanChangeSummary(change, const {}),
        ).appendedAt(changeSetId, items.length),
      );
    });
  }

  /// Takes back what saving or discarding [changeSetId] did: its blocks leave
  /// or return to where they were, the due tasks it left open are open
  /// questions again and those it gave a slot are left open again, a plan it created goes, and the card waits once more.
  Future<ChangeSetEntity> undo({
    required String agentId,
    required String changeSetId,
  }) async {
    final now = clock.now();
    late final DayPlanEntity? plan;
    final reopened = await syncService.runInTransaction(() async {
      final set = await _require(changeSetId);
      final dayId = dayIdFromPlanEntityId(set.taskId);
      if (!await canUndo(agentId: agentId, set: set)) {
        throw DayAgentCaptureException('$changeSetId can no longer be undone');
      }
      final saved = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
      final first = set.items.first.args;
      final leftOpen = {...?_strings(first[PlanItemArgs.leftOpen])};
      plan = saved == null ? null : _undone(saved, set, leftOpen, now);
      final items = [
        for (final item in set.items)
          if (item.status == ChangeItemStatus.confirmed ||
              item.status == ChangeItemStatus.rejected)
            item.withStatus(ChangeItemStatus.pending)
          else
            item,
      ];
      items[0] = items.first.copyWith(
        args: {...items.first.args}
          ..remove(PlanItemArgs.leftOpen)
          ..remove(PlanItemArgs.scheduledLeftOpen)
          ..remove(PlanItemArgs.createdPlan),
      );
      for (var i = 0; i < items.length; i++) {
        final decision = await agentRepository.getEntity(
          '$changeSetId:decision:$i',
        );
        if (decision is! ChangeDecisionEntity) continue;
        await syncService.upsertEntity(
          decision.copyWith(
            verdict: ChangeDecisionVerdict.deferred,
            createdAt: now,
          ),
        );
      }
      if (plan case final plan?) await syncService.upsertEntity(plan);
      return _save(set, items, now: now);
    });
    _notify(reopened);
    if (plan case final plan?) {
      onPersistedStateChanged
        ?..call(plan.dayId)
        ..call(plan.id);
    }
    return reopened;
  }

  /// Whether [undo] can take [set] back: it was decided, kept what undoing
  /// it needs — a change accepted before that was recorded has none — no
  /// newer draft builds on what it saved, and every block it changed is still
  /// as it left it, so undoing overwrites no later change.
  Future<bool> canUndo({
    required String agentId,
    required ChangeSetEntity set,
  }) async {
    if (set.status != ChangeSetStatus.resolved) return false;
    final dayId = dayIdFromPlanEntityId(set.taskId);
    final plan = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
    final blocks = {
      for (final block in plan?.data.plannedBlocks ?? const <PlannedBlock>[])
        block.id: block,
    };
    var decided = false;
    for (final item in set.items) {
      switch (item.status) {
        case ChangeItemStatus.confirmed:
          final known = item.toolName == 'add_block'
              ? item.args[PlanItemArgs.newBlockId] is String
              : item.args[PlanItemArgs.before] is Map;
          final after = switch (item.args[PlanItemArgs.after]) {
            final Map<dynamic, dynamic> json => PlannedBlock.fromJson(
              json.cast<String, dynamic>(),
            ),
            _ => null,
          };
          if (!known || plan == null || blocks[changedBlockId(item)] != after) {
            return false;
          }
          decided = true;
        case ChangeItemStatus.rejected:
          decided = true;
        case ChangeItemStatus.retracted:
        case ChangeItemStatus.pending:
        case ChangeItemStatus.deferred:
      }
    }
    if (!decided) return false;
    final waiting = await pendingPlanDiffs(
      agentId: agentId,
      dayId: dayId,
    );
    return !waiting.any((other) => isPlanDraftId(other.id));
  }

  DayPlanEntity _undone(
    DayPlanEntity plan,
    ChangeSetEntity set,
    Set<String> leftOpen,
    DateTime now,
  ) {
    final blocks = List.of(plan.data.plannedBlocks);
    for (final item in set.items.reversed) {
      if (item.status != ChangeItemStatus.confirmed) continue;
      final args = item.args;
      if (item.toolName == 'add_block') {
        blocks.removeWhere((b) => b.id == args[PlanItemArgs.newBlockId]);
        continue;
      }
      final before = PlannedBlock.fromJson(
        (args[PlanItemArgs.before] as Map).cast<String, dynamic>(),
      );
      final at = blocks.indexWhere((block) => block.id == before.id);
      if (at >= 0) {
        blocks[at] = before;
      } else if (item.toolName == 'drop_block') {
        blocks.add(before);
      }
    }
    final planned = {for (final block in blocks) ?block.taskId};
    final undone = planWithBlocks(
      plan,
      blocks,
      now: now,
      leftOpenTaskIds: [
        for (final id in plan.data.leftOpenTaskIds)
          if (!leftOpen.contains(id)) id,
        for (final id
            in _strings(
                  set.items.first.args[PlanItemArgs.scheduledLeftOpen],
                ) ??
                const <String>[])
          if (!planned.contains(id)) id,
      ],
    );
    return blocks.isEmpty &&
            set.items.first.args[PlanItemArgs.createdPlan] == true
        ? undone.copyWith(deletedAt: now)
        : undone;
  }

  /// What the user took off [draft], and off the drafts before it: work the
  /// planner must not put back unasked.
  static List<({String title, String? taskId})> setAsideIn(
    ChangeSetEntity draft,
  ) {
    final fields = draft.items.first.args[PlanItemArgs.draft];
    final before = fields is Map ? fields['setAside'] : null;
    return [
      for (final item in draft.items)
        if (item.toolName == 'add_block' && isRemovedPlanItem(item))
          (
            title: item.args['title'] as String? ?? '',
            taskId: item.args['taskId'] as String?,
          ),
      if (before is List)
        for (final entry in before)
          if (entry is Map)
            (
              title: entry['title'] as String? ?? '',
              taskId: entry['taskId'] as String?,
            ),
    ];
  }

  /// The changes that turn [from] into [drafted]. A block is the same one
  /// when its id is, or its task, or — for one without a task — its title.
  static List<ChangeItem> _changesTo(
    List<PlannedBlock> drafted, {
    required List<PlannedBlock> from,
    required Set<String> userTimedBlockIds,
  }) {
    final left = {for (final block in from) block.id: block};
    PlannedBlock? take(bool Function(PlannedBlock saved) matches) {
      for (final saved in left.values) {
        if (matches(saved)) return left.remove(saved.id);
      }
      return null;
    }

    final byId = {for (final block in from) block.id: block};
    // Ids are matched first for all, so a task planned twice cannot take the
    // place of the block that names its own.
    final matched = {
      for (final block in drafted) block.id: ?left.remove(block.id),
    };
    final items = <ChangeItem>[];
    void add(PlanDiffChange change, [Map<String, dynamic> extra = const {}]) =>
        items.add(
          ChangeItem(
            toolName: change.toolName,
            args: {...change.toArgs(), ...extra},
            humanSummary: formatPlanChangeSummary(change, byId),
          ),
        );

    for (final block in drafted) {
      final saved =
          matched[block.id] ??
          take(
            (saved) => block.taskId == null
                ? saved.taskId == null && _sameTitle(saved.title, block.title)
                : saved.taskId == block.taskId,
          );
      final to = PlanBlockSnapshot(
        start: block.startTime,
        end: block.endTime,
        title: block.title,
        categoryId: block.categoryId,
        taskId: block.taskId,
        type: saved == null ? block.type : null,
        reason: saved == null ? block.reason : null,
        remainingMinutes: block.remainingMinutes,
      );
      final userTimed = {
        if (userTimedBlockIds.contains(block.id)) PlanItemArgs.userTimed: true,
      };
      if (saved == null) {
        add(
          PlanDiffChange(
            action: PlanDiffAction.added,
            reason: block.reason ?? '',
            to: to,
          ),
          {
            ...userTimed,
            PlanItemArgs.newBlockId: block.id,
            'note': ?block.note,
          },
        );
        continue;
      }
      final change = PlanDiffChange(
        action: PlanDiffAction.moved,
        reason: block.reason ?? '',
        blockId: saved.id,
        to: to,
      );
      if (!change.leavesAsIs(saved)) add(change, userTimed);
    }
    for (final gone in left.values) {
      add(
        PlanDiffChange(
          action: PlanDiffAction.dropped,
          reason: '',
          blockId: gone.id,
          from: PlanBlockSnapshot(
            start: gone.startTime,
            end: gone.endTime,
            title: gone.title,
          ),
        ),
      );
    }
    return items;
  }

  Future<ChangeSetEntity> _edit(
    String changeSetId,
    void Function(List<ChangeItem> items) edit,
  ) async {
    final edited = await syncService.runInTransaction(() async {
      final set = await _require(changeSetId);
      if (set.status != ChangeSetStatus.pending) {
        throw DayAgentCaptureException(
          '$changeSetId no longer waits for a decision',
        );
      }
      final items = List.of(set.items);
      edit(items);
      return _save(set, items, now: clock.now());
    });
    _notify(edited);
    return edited;
  }

  Future<ChangeSetEntity> _require(String id) async {
    final entity = await agentRepository.getEntity(id);
    if (entity is ChangeSetEntity && entity.deletedAt == null) return entity;
    throw DayAgentCaptureException('changeSet $id not found');
  }

  Future<ChangeSetEntity> _save(
    ChangeSetEntity set,
    List<ChangeItem> items, {
    required DateTime now,
  }) async {
    final status = ChangeItem.deriveSetStatus(items);
    final saved = set.copyWith(
      items: items,
      status: status,
      resolvedAt: ChangeItem.deriveResolvedAt(
        newStatus: status,
        existingStatus: set.status,
        existingResolvedAt: set.resolvedAt,
        now: now,
      ),
    );
    await syncService.upsertEntity(saved);
    return saved;
  }

  void _notify(ChangeSetEntity set) => onPersistedStateChanged
    ?..call(set.agentId)
    ..call(set.id);

  static Map<String, dynamic> _with(
    Map<String, dynamic> args,
    String key,
    Object? value,
  ) => {
    for (final entry in args.entries)
      if (entry.key != key) entry.key: entry.value,
    key: ?value,
  };

  static bool _sameTitle(String? a, String? b) =>
      (a ?? '').trim().toLowerCase() == (b ?? '').trim().toLowerCase();

  static List<String>? _strings(Object? raw) =>
      raw is List ? raw.whereType<String>().toList() : null;
}
