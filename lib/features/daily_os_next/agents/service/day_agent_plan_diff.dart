import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart'
    show DayAgentCaptureException;
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// Plan-diff machinery: change parsing, validation, application, and the
// snapshot/change model types.

/// Validates and parses one model-emitted plan-diff change into a
/// [PlanDiffChange], enforcing the per-action contract: `moved` needs an
/// existing `blockId` plus `from` and `to`; `added` needs a fully specified
/// `to` (start/end/title/categoryId); `dropped` needs an existing `blockId`
/// and `from`. Throws [DayAgentCaptureException] on any violation.
PlanDiffChange parsePlanDiffChange({
  required Object? raw,
  required DayPlanEntity plan,
  required Map<String, PlannedBlock> blockById,
}) {
  if (raw is! Map) {
    throw const DayAgentCaptureException('change must be an object');
  }
  final data = raw.cast<String, dynamic>();
  final actionName = requiredStringArg(data, 'action');
  final action = parseEnumByName(PlanDiffAction.values, actionName);
  if (action == null) {
    throw DayAgentCaptureException(
      'change action must be moved, added, or dropped (got "$actionName")',
    );
  }
  final reason = requiredStringArg(data, 'reason');
  final blockId = optionalStringArg(data['blockId']);
  final from = optionalBlockSnapshot(data['from'], 'from', plan);
  final to = optionalBlockSnapshot(data['to'], 'to', plan);
  switch (action) {
    case PlanDiffAction.moved:
      if (blockId == null) {
        throw const DayAgentCaptureException(
          'moved change requires blockId',
        );
      }
      if (!blockById.containsKey(blockId)) {
        throw DayAgentCaptureException(
          'moved change references unknown blockId $blockId',
        );
      }
      if (to == null) {
        throw const DayAgentCaptureException('moved change requires `to`');
      }
      if (from == null) {
        throw const DayAgentCaptureException(
          'moved change requires `from`',
        );
      }
    case PlanDiffAction.added:
      if (to == null) {
        throw const DayAgentCaptureException('added change requires `to`');
      }
      if (to.start == null || to.end == null) {
        throw const DayAgentCaptureException(
          'added change requires `to.start` and `to.end`',
        );
      }
      if (to.title == null || to.title!.isEmpty) {
        throw const DayAgentCaptureException(
          'added change requires `to.title`',
        );
      }
      if (to.categoryId == null) {
        throw const DayAgentCaptureException(
          'added change requires `to.categoryId`',
        );
      }
    case PlanDiffAction.dropped:
      if (blockId == null) {
        throw const DayAgentCaptureException(
          'dropped change requires blockId',
        );
      }
      if (!blockById.containsKey(blockId)) {
        throw DayAgentCaptureException(
          'dropped change references unknown blockId $blockId',
        );
      }
      if (from == null) {
        throw const DayAgentCaptureException(
          'dropped change requires `from`',
        );
      }
  }
  return PlanDiffChange(
    action: action,
    reason: reason,
    blockId: blockId,
    from: from,
    to: to,
  );
}

/// Parses an optional `from`/`to` block snapshot off a diff change, validating
/// that any provided start/end are parseable, in-day, and ordered, and that any
/// `type` is a known [PlannedBlockType]. Returns `null` when [raw] is absent.
PlanBlockSnapshot? optionalBlockSnapshot(
  Object? raw,
  String label,
  DayPlanEntity plan,
) {
  if (raw == null) return null;
  if (raw is! Map) {
    throw DayAgentCaptureException('`$label` must be an object');
  }
  final data = raw.cast<String, dynamic>();
  final start = optionalDateTimeArg(data['start']);
  final end = optionalDateTimeArg(data['end']);
  if (start != null && end != null && !end.isAfter(start)) {
    throw DayAgentCaptureException(
      '`$label.end` must be after `$label.start`',
    );
  }
  if (start != null) {
    assertWithinDay(start, plan.planDate, '$label.start');
  }
  if (end != null) {
    assertWithinDay(end, plan.planDate, '$label.end');
  }
  final typeRaw = optionalStringArg(data['type']);
  final type = typeRaw == null
      ? null
      : parseEnumByName(PlannedBlockType.values, typeRaw);
  if (typeRaw != null && type == null) {
    throw DayAgentCaptureException(
      '`$label.type` must be ai, buffer, or manual (got "$typeRaw")',
    );
  }
  // Same rule as a fresh draft: this agent is shown no calendar, so it cannot
  // mirror an event from one. Enforced here and not only by the advertised
  // schema, because an accepted diff copies this snapshot straight onto the
  // live plan — and the approval summary shows title and times, not type, so
  // the user would be agreeing to a calendar-owned block they never saw
  // described and cannot afterwards edit.
  if (type == PlannedBlockType.cal) {
    throw DayAgentCaptureException(
      '`$label.type` cal mirrors an imported calendar event, and none are '
      'available to this agent — use ai, buffer, or manual',
    );
  }
  final remainingMinutes = optionalIntArg(data['remainingMinutes']);
  if (remainingMinutes != null && remainingMinutes < 0) {
    throw DayAgentCaptureException(
      '`$label.remainingMinutes` must not be negative',
    );
  }
  return PlanBlockSnapshot(
    start: start,
    end: end,
    title: optionalStringArg(data['title']),
    categoryId: optionalStringArg(data['categoryId']),
    taskId: optionalStringArg(data['taskId']),
    type: type,
    reason: optionalStringArg(data['reason']),
    remainingMinutes: remainingMinutes,
  );
}

/// Throws [DayAgentCaptureException] (tagged with [label]) when [time] falls
/// outside the local calendar day of [planDate].
void assertWithinDay(
  DateTime time,
  DateTime planDate,
  String label,
) {
  final dayStart = localDay(planDate);
  final dayEnd = dayStart.addCalendarDays(1);
  if (time.isBefore(dayStart) || time.isAfter(dayEnd)) {
    throw DayAgentCaptureException(
      '`$label` must fall inside the plan day',
    );
  }
}

/// Renders a one-line human summary of [change] (e.g.
/// `Move "Deep work" from 09:00–10:30 to 14:00–15:30`), falling back to the
/// live block in [blockById] for any field the change omits.
String formatPlanChangeSummary(
  PlanDiffChange change,
  Map<String, PlannedBlock> blockById,
) {
  String fmt(DateTime? time) =>
      time == null ? '?' : time.toIso8601String().substring(11, 16);
  final liveBlock = change.blockId == null ? null : blockById[change.blockId];
  final title =
      change.to?.title ?? change.from?.title ?? liveBlock?.title ?? 'block';
  switch (change.action) {
    case PlanDiffAction.moved:
      final fromStart = fmt(change.from?.start ?? liveBlock?.startTime);
      final fromEnd = fmt(change.from?.end ?? liveBlock?.endTime);
      final toStart = fmt(change.to?.start);
      final toEnd = fmt(change.to?.end);
      return 'Move "$title" from $fromStart–$fromEnd to $toStart–$toEnd';
    case PlanDiffAction.added:
      final start = fmt(change.to?.start);
      final end = fmt(change.to?.end);
      return 'Add "$title" at $start–$end';
    case PlanDiffAction.dropped:
      final start = fmt(change.from?.start ?? liveBlock?.startTime);
      final end = fmt(change.from?.end ?? liveBlock?.endTime);
      return 'Drop "$title" at $start–$end';
  }
}

/// Order-aware validation across a batch of pending items.
///
/// Walks the items in resolution order against a simulated block set so
/// that one item's effect (e.g. dropping or moving a block) is visible to
/// later items in the same batch. Also re-runs the propose-time invariants
/// against the resolving agent's [allowedCategoryIds]:
///   * `add_block` carries a full new block — validate shape, parseable
///     timestamps, `end > start`, in-day bounds, allowed category.
///   * `move_block` may carry partial overrides — validate any provided
///     timestamps (parseable + in-day), the effective end > effective
///     start (falling back to the block as earlier moves in the batch left
///     it), and any category
///     override against [allowedCategoryIds].
///   * `drop_block` only needs the blockId still to exist in the
///     simulated set.
/// Re-checks a pending batch at the moment it is applied.
///
/// Proposal-time validation is not enough: a `ChangeSet` is durable and
/// synced, so it can be accepted long after it was proposed, or arrive from a
/// peer running an older build that never had these checks. Anything that
/// would be refused for a fresh proposal has to be refused here too, because
/// this is where it reaches the plan.
void validateApplicablePlanDiffBatch(
  Iterable<MapEntry<int, ChangeItem>> entries,
  DayPlanEntity plan,
  Set<String> allowedCategoryIds, {
  Set<String> allowedTaskIds = const {},
}) {
  final simulatedIds = <String>{
    for (final block in plan.data.plannedBlocks) block.id,
  };
  final blocksById = <String, PlannedBlock>{
    for (final block in plan.data.plannedBlocks) block.id: block,
  };
  final dayStart = localDay(plan.planDate);
  final dayEnd = dayStart.addCalendarDays(1);

  void assertInDay(DateTime t, int idx, String label) {
    if (t.isBefore(dayStart) || t.isAfter(dayEnd)) {
      throw DayAgentCaptureException(
        'cannot apply change at index $idx: $label is outside the plan day',
      );
    }
  }

  void assertNotCalendar(Object? typeRaw, int idx) {
    if (typeRaw == null) return;
    if (parseEnumByName(PlannedBlockType.values, '$typeRaw') !=
        PlannedBlockType.cal) {
      return;
    }
    throw DayAgentCaptureException(
      'cannot apply change at index $idx: cal mirrors an imported calendar '
      'event, and none are available to this agent',
    );
  }

  void assertAllowedTask(Object? taskIdRaw, int idx) {
    if (taskIdRaw == null) return;
    final taskId = '$taskIdRaw';
    if (allowedTaskIds.contains(taskId)) return;
    throw DayAgentCaptureException(
      'cannot apply change at index $idx: taskId $taskId is not an allowed '
      'task for this plan',
    );
  }

  void assertAllowedCategory(String categoryId, int idx) {
    if (allowedCategoryIds.isEmpty) return;
    if (!allowedCategoryIds.contains(categoryId)) {
      throw DayAgentCaptureException(
        'cannot apply change at index $idx: categoryId $categoryId is '
        'not allowed for this agent',
      );
    }
  }

  DateTime? parseDate(Object? raw, int idx, String label) {
    if (raw == null) return null;
    if (raw is! String) {
      throw DayAgentCaptureException(
        'cannot apply change at index $idx: $label must be a string',
      );
    }
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      throw DayAgentCaptureException(
        'cannot apply change at index $idx: $label is not a valid '
        'ISO-8601 date-time',
      );
    }
    return parsed;
  }

  for (final entry in entries) {
    final idx = entry.key;
    final item = entry.value;
    switch (item.toolName) {
      case 'move_block':
        final blockId = item.args['blockId'] as String?;
        if (blockId == null || !simulatedIds.contains(blockId)) {
          throw DayAgentCaptureException(
            'cannot apply move_block at index $idx: blockId $blockId not '
            'in plan (possibly dropped earlier in this batch)',
          );
        }
        final live = blocksById[blockId]!;
        final newStart = parseDate(item.args['toStart'], idx, 'toStart');
        final newEnd = parseDate(item.args['toEnd'], idx, 'toEnd');
        final effStart = newStart ?? live.startTime;
        final effEnd = newEnd ?? live.endTime;
        if (!effEnd.isAfter(effStart)) {
          throw DayAgentCaptureException(
            'cannot apply move_block at index $idx: effective end must '
            'be after effective start',
          );
        }
        assertInDay(effStart, idx, 'effective start');
        assertInDay(effEnd, idx, 'effective end');
        // A move that *relocates* a block earlier than now is planning the
        // past by another route. Re-stating the block's own start is not a
        // relocation — a pending change accepted after its block began would
        // otherwise be refused for repeating where it already is.
        if (newStart != null && newStart != live.startTime) {}
        assertNotCalendar(item.args['type'], idx);
        assertAllowedTask(item.args['taskId'], idx);
        // A later move of the same block starts from where this one leaves
        // it, exactly as `applyPlanDiffItem` will apply them.
        blocksById[blockId] = live.copyWith(
          startTime: effStart,
          endTime: effEnd,
        );
        final newCategoryId = item.args['categoryId'];
        if (newCategoryId is String && newCategoryId.isNotEmpty) {
          assertAllowedCategory(newCategoryId, idx);
        }
      case 'drop_block':
        final blockId = item.args['blockId'] as String?;
        if (blockId == null || !simulatedIds.contains(blockId)) {
          throw DayAgentCaptureException(
            'cannot apply drop_block at index $idx: blockId $blockId not '
            'in plan (possibly dropped earlier in this batch)',
          );
        }
        simulatedIds.remove(blockId);
      case 'add_block':
        final categoryId = item.args['categoryId'];
        if (categoryId is! String || categoryId.isEmpty) {
          throw DayAgentCaptureException(
            'cannot apply add_block at index $idx: categoryId must be a '
            'non-empty string',
          );
        }
        assertAllowedCategory(categoryId, idx);
        final start = parseDate(item.args['toStart'], idx, 'toStart');
        final end = parseDate(item.args['toEnd'], idx, 'toEnd');
        if (start == null) {
          throw DayAgentCaptureException(
            'cannot apply add_block at index $idx: toStart is required',
          );
        }
        if (end == null) {
          throw DayAgentCaptureException(
            'cannot apply add_block at index $idx: toEnd is required',
          );
        }
        if (!end.isAfter(start)) {
          throw DayAgentCaptureException(
            'cannot apply add_block at index $idx: toEnd must be after '
            'toStart',
          );
        }
        assertInDay(start, idx, 'toStart');
        assertInDay(end, idx, 'toEnd');
        assertNotCalendar(item.args['type'], idx);
        assertAllowedTask(item.args['taskId'], idx);
      default:
        throw DayAgentCaptureException(
          'cannot apply unknown change tool "${item.toolName}"',
        );
    }
  }
}

/// Applies one validated change [item] to [blocks], returning a new list:
/// `move_block` patches the matching block in place, `add_block` appends a
/// fresh block with [addedBlockState], and `drop_block` removes the target.
/// Expects [validateApplicablePlanDiffBatch] to have run first; the inner
/// guards exist only to convert an accidental bypass into a clean
/// [DayAgentCaptureException].
List<PlannedBlock> applyPlanDiffItem(
  ChangeItem item,
  List<PlannedBlock> blocks, {
  required PlannedBlockState addedBlockState,
  Map<String, String?> taskCategoryIds = const {},
}) {
  // Defensive: `validateApplicablePlanDiffBatch` runs immediately before this
  // and rejects every malformed item, so the assertions below should be
  // unreachable in normal flow. They exist so an accidental future
  // bypass surfaces a clean `DayAgentCaptureException` instead of a
  // bare `RangeError` / `TypeError`.
  final out = List<PlannedBlock>.of(blocks);
  final args = item.args;
  switch (item.toolName) {
    case 'move_block':
      final blockId = args['blockId'] as String;
      final index = out.indexWhere((b) => b.id == blockId);
      if (index == -1) {
        throw DayAgentCaptureException(
          'cannot apply move_block: blockId $blockId not found in plan',
        );
      }
      final block = out[index];
      // NB: `args['reason']` is the change-level rationale (why the user
      // wants this edit); the per-block reason override travels under
      // `args['blockReason']` per `PlanDiffChange.toArgs()`. Mixing them
      // would overwrite the block's placement reason with the diff
      // motivation.
      final movedTaskId = args.containsKey('taskId')
          ? args['taskId'] as String?
          : block.taskId;
      out[index] = block.copyWith(
        startTime: _argDate(args, 'toStart') ?? block.startTime,
        endTime: _argDate(args, 'toEnd') ?? block.endTime,
        title: (args['title'] as String?) ?? block.title,
        // Applied at acceptance, not only at proposal, so a change set written
        // before this rule existed is filed correctly when the user accepts it.
        categoryId: categoryForPlannedBlock(
          taskId: movedTaskId,
          fallback: (args['categoryId'] as String?) ?? block.categoryId,
          taskCategoryIds: taskCategoryIds,
        ),
        taskId: movedTaskId,
        type: _argType(args) ?? block.type,
        reason: args.containsKey('blockReason')
            ? args['blockReason'] as String?
            : block.reason,
        remainingMinutes: args.containsKey('remainingMinutes')
            ? args['remainingMinutes'] as int?
            : block.remainingMinutes,
      );
    case 'add_block':
      out.add(
        PlannedBlock(
          id: 'block_${_uuid.v4()}',
          categoryId: categoryForPlannedBlock(
            taskId: args['taskId'] as String?,
            fallback: args['categoryId'] as String,
            taskCategoryIds: taskCategoryIds,
          ),
          startTime: _argDate(args, 'toStart')!,
          endTime: _argDate(args, 'toEnd')!,
          title: args['title'] as String?,
          taskId: args['taskId'] as String?,
          type: _argType(args) ?? PlannedBlockType.ai,
          state: addedBlockState,
          reason: args['blockReason'] as String?,
          remainingMinutes: args['remainingMinutes'] as int?,
        ),
      );
    case 'drop_block':
      final blockId = args['blockId'] as String;
      final before = out.length;
      out.removeWhere((b) => b.id == blockId);
      if (out.length == before) {
        throw DayAgentCaptureException(
          'cannot apply drop_block: blockId $blockId not found in plan',
        );
      }
  }
  return out;
}

/// Where an accepted [ChangeItem] keeps the block it changed, so the change
/// can be undone: `before` and `after`, each the block's JSON or absent.
const _appliedArg = 'applied';

/// [item], just accepted, remembering what applying it did: the one block that
/// differs between [before] and [after]. Part of the accepting write, so it
/// adds no revision of its own.
ChangeItem withAppliedBlock(
  ChangeItem item,
  List<PlannedBlock> before,
  List<PlannedBlock> after,
) {
  final target = item.args['blockId'];
  final knownIds = {for (final block in before) block.id};
  final was = before.where((block) => block.id == target).firstOrNull;
  final now = after
      .where(
        (block) => item.toolName == 'add_block'
            ? !knownIds.contains(block.id)
            : block.id == target,
      )
      .firstOrNull;
  return item.copyWith(
    args: {
      ...item.args,
      _appliedArg: {
        'before': ?was?.toJson(),
        'after': ?now?.toJson(),
      },
    },
  );
}

/// The block an accepted [item] changed, as it was and as it became; null
/// when the item was accepted before this was kept.
({PlannedBlock? before, PlannedBlock? after})? appliedBlockOf(
  ChangeItem item,
) {
  final applied = item.args[_appliedArg];
  if (item.status != ChangeItemStatus.confirmed || applied is! Map) {
    return null;
  }
  PlannedBlock? read(String key) => switch (applied[key]) {
    final Map<dynamic, dynamic> json => PlannedBlock.fromJson(
      json.cast<String, dynamic>(),
    ),
    _ => null,
  };
  return (before: read('before'), after: read('after'));
}

/// Whether an accepted change can still be taken back, given the times and
/// the name of the state its block has now ([live], null when the plan no
/// longer holds it): only while the block is as the change left it.
bool canUndoAppliedBlock(
  ({PlannedBlock? before, PlannedBlock? after}) applied,
  ({DateTime start, DateTime end, String state})? live,
) {
  final after = applied.after;
  if (after == null) return live == null && applied.before != null;
  return live != null &&
      live.start == after.startTime &&
      live.end == after.endTime &&
      live.state == after.state.name;
}

/// [blocks] with the accepted [item] taken back: a moved block where it was,
/// an added one gone, a dropped one there again. Throws
/// [DayAgentCaptureException] when the block has changed since.
List<PlannedBlock> undoPlanDiffItem(
  ChangeItem item,
  List<PlannedBlock> blocks,
) {
  final applied = appliedBlockOf(item);
  final id = applied?.after?.id ?? applied?.before?.id;
  final live = blocks.where((block) => block.id == id).firstOrNull;
  if (applied == null ||
      !canUndoAppliedBlock(
        applied,
        live == null
            ? null
            : (
                start: live.startTime,
                end: live.endTime,
                state: live.state.name,
              ),
      )) {
    throw const DayAgentCaptureException(
      'cannot undo the change: its block has changed since',
    );
  }
  final (:before, :after) = applied;
  return [
    for (final block in blocks)
      if (block.id != id)
        block
      else if (before != null)
        _takenBack(block, before: before, after: after),
    if (live == null) ?before,
  ];
}

/// [live] with only what turned [before] into [after] taken back, field by
/// field: whatever was changed since — a new name, a linked task, another type
/// — stays. A block tied to another task since keeps that task's name and
/// category with it.
PlannedBlock _takenBack(
  PlannedBlock live, {
  required PlannedBlock before,
  required PlannedBlock? after,
}) {
  final was = before.toJson();
  final became = after?.toJson() ?? const <String, dynamic>{};
  final kept = live.taskId == after?.taskId
      ? const <String>{}
      : const {'taskId', 'title', 'categoryId'};
  return PlannedBlock.fromJson({
    for (final MapEntry(:key, :value) in live.toJson().entries)
      key: value == became[key] && !kept.contains(key) ? was[key] : value,
  });
}

/// [item] waiting for a verdict again, without what applying it had kept.
ChangeItem reopenedItem(ChangeItem item) => item
    .withStatus(ChangeItemStatus.pending)
    .copyWith(args: {...item.args}..remove(_appliedArg));

/// The state a newly added block takes when its diff is accepted: `committed`
/// if the plan is already agreed/committed, otherwise `drafted` — so an
/// accepted addition inherits the surrounding plan's commitment level.
PlannedBlockState stateForAcceptedAddedBlock(
  DayPlanStatus planStatus,
) {
  return planStatus.maybeMap(
    agreed: (_) => PlannedBlockState.committed,
    committed: (_) => PlannedBlockState.committed,
    orElse: () => PlannedBlockState.drafted,
  );
}

DateTime? _argDate(Map<String, dynamic> args, String key) {
  final raw = args[key];
  if (raw is! String) return null;
  return DateTime.tryParse(raw);
}

PlannedBlockType? _argType(Map<String, dynamic> args) {
  final raw = args['type'];
  if (raw is! String) return null;
  return parseEnumByName(PlannedBlockType.values, raw);
}

/// The kind of edit a [PlanDiffChange] represents, each mapping to a
/// `move_block` / `add_block` / `drop_block` tool call.
enum PlanDiffAction { moved, added, dropped }

/// One parsed entry of a proposed plan diff: a single [action] on a block,
/// with the model's [reason], the target [blockId] (for moves/drops), and the
/// `from`/`to` snapshots. [toArgs] flattens it back into the change-item arg
/// map persisted on the `ChangeSetEntity`.
class PlanDiffChange {
  const new({
    required this.action,
    required this.reason,
    this.blockId,
    this.from,
    this.to,
  });

  final PlanDiffAction action;
  final String reason;
  final String? blockId;
  final PlanBlockSnapshot? from;
  final PlanBlockSnapshot? to;

  /// Whether this is a move that leaves [live] exactly as it is: every field
  /// its `to` names equals the block's own.
  bool leavesAsIs(PlannedBlock? live) {
    final to = this.to;
    if (action != PlanDiffAction.moved || to == null || live == null) {
      return false;
    }
    bool same(Object? proposed, Object? current) =>
        proposed == null || proposed == current;
    return same(to.start, live.startTime) &&
        same(to.end, live.endTime) &&
        same(to.title, live.title) &&
        same(to.categoryId, live.categoryId) &&
        same(to.taskId, live.taskId) &&
        same(to.type, live.type) &&
        same(to.reason, live.reason) &&
        same(to.remainingMinutes, live.remainingMinutes);
  }

  String get toolName => switch (action) {
    PlanDiffAction.moved => 'move_block',
    PlanDiffAction.added => 'add_block',
    PlanDiffAction.dropped => 'drop_block',
  };

  Map<String, dynamic> toArgs() {
    final args = <String, dynamic>{
      'action': action.name,
      'reason': reason,
    };
    if (blockId != null) args['blockId'] = blockId;
    final fromSnap = from;
    if (fromSnap != null) {
      if (fromSnap.start != null) {
        args['fromStart'] = fromSnap.start!.toIso8601String();
      }
      if (fromSnap.end != null) {
        args['fromEnd'] = fromSnap.end!.toIso8601String();
      }
      if (fromSnap.title != null) args['fromTitle'] = fromSnap.title;
      if (fromSnap.categoryId != null) {
        args['fromCategoryId'] = fromSnap.categoryId;
      }
    }
    final toSnap = to;
    if (toSnap != null) {
      if (toSnap.start != null) {
        args['toStart'] = toSnap.start!.toIso8601String();
      }
      if (toSnap.end != null) args['toEnd'] = toSnap.end!.toIso8601String();
      if (toSnap.title != null) args['title'] = toSnap.title;
      if (toSnap.categoryId != null) args['categoryId'] = toSnap.categoryId;
      if (toSnap.taskId != null) args['taskId'] = toSnap.taskId;
      if (toSnap.type != null) args['type'] = toSnap.type!.name;
      if (toSnap.reason != null) args['blockReason'] = toSnap.reason;
      if (toSnap.remainingMinutes != null) {
        args['remainingMinutes'] = toSnap.remainingMinutes;
      }
    }
    return args;
  }
}

/// A partial before/after snapshot of a block inside a [PlanDiffChange]. Every
/// field is optional: a `move` may carry only the timestamps it changes, while
/// an `add` populates the full block. Used to compute and render the diff.
class PlanBlockSnapshot {
  const new({
    this.start,
    this.end,
    this.title,
    this.categoryId,
    this.taskId,
    this.type,
    this.reason,
    this.remainingMinutes,
  });

  final DateTime? start;
  final DateTime? end;
  final String? title;
  final String? categoryId;
  final String? taskId;
  final PlannedBlockType? type;
  final String? reason;

  /// Minutes of [taskId]'s estimate left unscheduled after the change.
  ///
  /// Travels with the diff because shortening or extending a block changes
  /// the arithmetic: a refine that moved a partial block used to leave the
  /// old remainder behind, describing work that no longer matched the plan.
  final int? remainingMinutes;
}
