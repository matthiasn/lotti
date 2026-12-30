import 'dart:convert';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart'
    show DayAgentCaptureException;
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// Pure parsing/option helpers shared by the plan service. Library-private
// top-level functions so the class and the other parts call them
// unqualified.

/// The subset of [taskIds] that resolve to a live task this agent may
/// reference, mapped to the category each task belongs to.
///
/// Returns the category as well as the id because the same read establishes
/// both, and a block that references a task must be filed under *that task's*
/// category — see [parsePlannedBlock]. Resolving them separately is how the
/// two drifted apart.
///
/// One implementation on purpose. Task references reach a plan through two
/// doors — a fresh draft and an approved diff — and the isolation bug this
/// replaces existed because each door had its own idea of what counted as
/// allowed, with only one of them resolving the id at all.
Future<Map<String, String?>> resolveAllowedTaskIds({
  required JournalDb journalDb,
  required Iterable<String> taskIds,
  required Set<String> allowedCategoryIds,
}) async {
  final ids = taskIds.toSet();
  if (ids.isEmpty) return const <String, String?>{};
  final entities = await journalDb.journalEntityMapForIds(ids.toList());
  return {
    for (final entry in entities.entries)
      if (entry.value case final Task task)
        if (task.meta.deletedAt == null &&
            categoryAllowed(task.meta.categoryId, allowedCategoryIds))
          entry.key: task.meta.categoryId,
  };
}

/// The category a block belongs to, given the task it references.
///
/// A block that names a task is filed under *that task's* category, not
/// whichever one the model wrote: the block's category and its task were
/// validated against the agent's allow-set independently but never against each
/// other, so a block could carry a task from one area and bill its time to
/// another. `plannedMinutesByCategory` and every rollup built on it read this.
///
/// Derived rather than rejected, because the task's category is the only
/// correct answer — asking the model to guess it costs a round trip to learn
/// something already known. Safe by construction: [resolveAllowedTaskIds] only
/// returns tasks whose category this agent may touch, so the derived value is
/// always inside the allow-set the block was checked against.
///
/// Stated once and used at both doors — a fresh draft and an accepted diff —
/// because fixing only one of them is how the original defect arose.
/// [fallback] holds for a block with no task (buffers, breaks) and for a task
/// with no category, where nulling the block's would drop it out of every
/// per-category rollup.
String categoryForPlannedBlock({
  required String? taskId,
  required String fallback,
  required Map<String, String?> taskCategoryIds,
}) => taskId == null ? fallback : taskCategoryIds[taskId] ?? fallback;

/// The current instant when [planDate] is today, or null when the day has not
/// begun yet. Not a limit — any hour of today may be planned, past ones too,
/// to record what already happened — but where new work goes by default.
DateTime? earliestPlannableStart({
  required DateTime planDate,
  required DateTime now,
}) => localDay(planDate) == localDay(now) ? now : null;

/// Clock granularity the advertised start snaps to, so the model is handed a
/// time a person would actually write down.
const advertisedStartGranularity = Duration(minutes: 5);

/// Minimum gap between the advertised start and the instant it was computed.
///
/// Covers the model's own thinking time — the window between rendering the
/// prompt and the guard evaluating `clock.now()`. Measured wake latencies ran
/// 13s to 152s, so three minutes clears the worst observed case.
///
/// Enforced separately from [advertisedStartGranularity] because snapping alone
/// does not guarantee it: at 09:59:59 the next five-minute boundary is one
/// second away, which reproduces exactly the failure this exists to prevent.
const minimumPlanningHeadroom = Duration(minutes: 3);

/// The earliest start the *prompt* advertises, or null when the day has not
/// begun.
///
/// Deliberately later than [earliestPlannableStart], and that asymmetry is the
/// whole point. The workflow carries the pre-inference planning snapshot into
/// `draft_day_plan`, so persistence validates the same floor that produced the
/// prompt instead of moving it while the model thinks. Advertising the raw
/// instant would still make the plan stale on arrival: it reads
/// "15:00:00.005877", sensibly starts the day at 15:00, and inference finishes
/// after that instant.
///
/// That is not hypothetical. Every sampled `lateStart` cell across both models
/// did exactly this and was rejected, 6/6, burning a whole round trip on the
/// most ordinary case there is — planning a day that has already started.
///
/// It is the first [advertisedStartGranularity] boundary at least
/// [minimumPlanningHeadroom] after [now], so the advertised value remains a
/// genuinely future slot when the tool call lands, while the shared snapshot
/// keeps validation deterministic.
DateTime? advertisedPlanningStart({
  required DateTime planDate,
  required DateTime now,
}) {
  final earliest = earliestPlannableStart(planDate: planDate, now: now);
  if (earliest == null) return null;
  final step = advertisedStartGranularity.inMinutes;
  final floor = DateTime(
    earliest.year,
    earliest.month,
    earliest.day,
    earliest.hour,
    earliest.minute - (earliest.minute % step),
  );
  // Walk forward rather than snapping once: the nearest boundary can be a
  // second away, which is no headroom at all.
  var candidate = floor;
  while (candidate.difference(earliest) < minimumPlanningHeadroom) {
    candidate = candidate.add(advertisedStartGranularity);
  }
  // Late enough and the walk runs out of day: at 23:58 it lands on 00:05
  // tomorrow, and `parsePlannedBlock` rejects anything outside the plan day —
  // so advertising it would steer the model into the very rejection this
  // function exists to prevent, at the other end of the day. Null means the
  // window is closed, which [planningWindowClosed] distinguishes from the
  // never-constrained future-day case.
  // Calendar arithmetic, not +24h: on a DST day adding a fixed duration to
  // local midnight lands on 01:00 or 23:00, which would either advertise into
  // tomorrow or close the window an hour early.
  final day = localDay(planDate);
  final dayEnd = DateTime(day.year, day.month, day.day + 1);
  if (candidate.add(advertisedStartGranularity).isAfter(dayEnd)) return null;
  return candidate;
}

/// Minutes still ahead on [planDate], bounded by the user's capacity and by
/// the clock: what is left before midnight, counted from the advertised start
/// on a day already begun, and zero once the day is over or no slot remains.
///
/// The model is otherwise asked to derive this itself, and does not: measured
/// as 780 minutes scheduled against 480 of capacity. Zero is a real answer and
/// is stated rather than suppressed. It sizes new work, never limits *when*
/// work may sit: today's earlier hours stay plannable. A day the user leaves
/// at [leaveAt] ends then.
int remainingPlanningMinutes({
  required DateTime planDate,
  required DateTime now,
  required int capacityMinutes,
  DateTime? leaveAt,
}) {
  if (draftPlanningWindowClosed(planDate: planDate, now: now)) return 0;
  final advertised = advertisedPlanningStart(planDate: planDate, now: now);
  final dayStart = localDay(planDate);
  if (advertised == null && localDay(now) == dayStart) return 0;
  final dayEnd = DateTime(dayStart.year, dayStart.month, dayStart.day + 1);
  final end = leaveAt ?? dayEnd;
  final from = advertised ?? dayStart;
  if (!end.isAfter(from)) return 0;
  final byClock = end.difference(from).inMinutes;
  return byClock < capacityMinutes ? byClock : capacityMinutes;
}

/// Whether [planDate] is over: a day before the local day containing [now].
///
/// Today is never closed — any hour of it may be planned, past ones too. A
/// closed day's draft only repeats its baseline: durable retries after
/// midnight must not reinterpret yesterday as an untouched future day.
bool draftPlanningWindowClosed({
  required DateTime planDate,
  required DateTime now,
}) => localDay(planDate).isBefore(localDay(now));

/// Validates and parses one model-emitted block into a [PlannedBlock],
/// throwing [DayAgentCaptureException] on any contract violation: a `cal`
/// type (no calendar reaches this agent), an out-of-allowlist category, `end`
/// not after `start`, a block outside the plan day, an AI block missing its
/// `reason`, a `committed` block the plan did not already hold, or
/// a `taskId` outside [decidedTaskIds]/[allowedExistingTaskIds] — both of
/// which the caller resolves and category-filters. Defaults `type` to `ai` and
/// `state` to `drafted`, and mints a block id when none is supplied.
PlannedBlock parsePlannedBlock({
  required Object? raw,
  required DateTime day,
  required Set<String> allowedCategoryIds,
  required Map<String, String?> decidedTaskIds,
  required Map<String, String?> allowedExistingTaskIds,
  Map<String, PlannedBlock> baselineBlocks = const {},
}) {
  if (raw is! Map) {
    throw const DayAgentCaptureException('block must be an object');
  }
  final data = raw.cast<String, dynamic>();
  final type = optionalEnumArg(
    PlannedBlockType.values,
    optionalStringArg(data['type']),
  );
  final state = optionalEnumArg(
    PlannedBlockState.values,
    optionalStringArg(data['state']),
  );
  final blockType = type ?? PlannedBlockType.ai;
  // `cal` means "imported calendar event", and the day agent is shown none:
  // `DayAgentInterface.draftDayPlan` documents its `calendarBlocks` parameter
  // as deferred and `RealDayAgent` drops it, so no context section renders a
  // single event. A model-emitted `cal` block therefore always asserts an
  // import that never happened, and `DayAgentPlanEditor` then refuses to let
  // the user edit it — "block is calendar-owned, edit it in the source
  // calendar" — leaving a block they can neither change here nor find there.
  //
  // When calendar events are actually wired into the drafting context, this
  // rejection, the `cal` option in the tool schema, and a past-start exemption
  // for genuinely spanning events all come back together.
  if (blockType == PlannedBlockType.cal) {
    throw const DayAgentCaptureException(
      'cal blocks mirror imported calendar events, and none are available to '
      'this agent — use ai, manual, or buffer',
    );
  }
  final categoryId = requiredStringArg(data, 'categoryId');
  if (!categoryAllowed(categoryId, allowedCategoryIds)) {
    throw DayAgentCaptureException('categoryId $categoryId is not allowed');
  }
  final start = requiredDateTimeArg(data, 'start');
  final end = requiredDateTimeArg(data, 'end');
  if (!end.isAfter(start)) {
    throw const DayAgentCaptureException('block end must be after start');
  }
  final blockState = state ?? PlannedBlockState.drafted;
  final dayStart = localDay(day);
  final dayEnd = dayStart.addCalendarDays(1);
  if (start.isBefore(dayStart) || end.isAfter(dayEnd)) {
    throw const DayAgentCaptureException(
      'blocks must stay within the planDate day',
    );
  }
  // A block of today may start at any hour, earlier ones included: the user
  // may plan the morning in the afternoon, or record what they did.
  final blockId = optionalStringArg(data['id']);
  final baseline = blockId == null ? null : baselineBlocks[blockId];
  final carriedForward =
      baseline != null &&
      baseline.startTime == start &&
      baseline.state == blockState;
  // `committed` asserts that the *user approved this block*. Only two things
  // may say that, and neither is the model: the user committing the day
  // through the UI, and `acceptPlanDiff` on an already-agreed plan. So the
  // only legitimate `committed` block the model can emit is a faithful repeat
  // of one the plan already had — which is what a re-draft over an agreed
  // plan does.
  //
  // A model-invented `committed` block otherwise persists, projecting to the UI as
  // agreed work the user never agreed to. Observed in 4 of 9 archived eval
  // runs, always on `bindingDirective`, always a single 09:00 block titled
  // "Already scheduled" — the model depicting the directive's
  // `alreadyScheduledMinutes` as existing commitments. A fair thing to want to
  // say, and `drafted` says it without claiming the user's verdict.
  if (blockState == PlannedBlockState.committed) {
    if (!carriedForward) {
      throw const DayAgentCaptureException(
        'blocks may not be created as committed — committed means the user '
        'approved this block, which only they can do. Use drafted',
      );
    }
    // The baseline block verbatim, not the model's version of it. Matching on
    // id, start and state proves the block *existed* and was approved; it says
    // nothing about the end time, title, task, category, type, reason or note
    // the model wrote around them. Rebuilding from those fields would let a
    // re-draft rewrite approved work under the user's prior consent — the same
    // defect as inventing a committed block, wearing a real block's id.
    //
    // Changing a committed block is what `propose_plan_diff` is for, where the
    // user sees the change and accepts it.
    return baseline;
  }
  final reason = optionalStringArg(data['reason']);
  if (blockType == PlannedBlockType.ai && reason == null) {
    throw const DayAgentCaptureException(
      'AI planned blocks require a non-empty reason',
    );
  }
  // A remainder only means something against a task's estimate, and a
  // negative one means nothing at all. Both are the model's arithmetic to
  // get right, so a wrong shape is refused rather than persisted as fact.
  final remainingMinutes = optionalIntArg(data['remainingMinutes']);
  if (remainingMinutes != null && remainingMinutes < 0) {
    throw const DayAgentCaptureException(
      'remainingMinutes must not be negative',
    );
  }
  final taskId = optionalStringArg(data['taskId']);
  // Outstanding minutes of *what*? On a block with no task there is nothing
  // for the number to be the remainder of, and nothing for the day to carry
  // it over to, so it is dropped rather than stored as phantom work.
  //
  // Dropped, not refused: a directive commitment is real work with no corpus
  // task behind it, and a model declaring what is left of one wrote a number
  // that means something even though nothing can hold it. Failing the call
  // cost the whole plan; forgetting the field costs only the field.
  final attributedRemainder = taskId == null ? null : remainingMinutes;
  // Both sets are resolved and category-filtered by the caller, which is the
  // point: `decidedTaskIds` arrives as a `draft_day_plan` argument the model
  // writes itself, so treating it as a permission set let a model reference
  // any task — deleted, non-existent, or in a category this agent may not
  // touch — simply by echoing the id into its own call, defeating the check
  // the sibling branch applies.
  if (taskId != null &&
      !decidedTaskIds.containsKey(taskId) &&
      !allowedExistingTaskIds.containsKey(taskId)) {
    throw DayAgentCaptureException(
      'taskId $taskId is not an allowed task for this plan',
    );
  }
  final effectiveCategoryId = categoryForPlannedBlock(
    taskId: taskId,
    fallback: categoryId,
    taskCategoryIds: {...allowedExistingTaskIds, ...decidedTaskIds},
  );
  return PlannedBlock(
    id: blockId ?? 'block_${_uuid.v4()}',
    categoryId: effectiveCategoryId,
    startTime: start,
    endTime: end,
    note: optionalStringArg(data['note']),
    taskId: taskId,
    title: requiredStringArg(data, 'title'),
    type: blockType,
    state: blockState,
    reason: reason,
    remainingMinutes: attributedRemainder,
  );
}

/// The `HH:mm` or `HH:mm:ss` a model writes for a band that is, in its own
/// words, a time of day.
final _bandTimeOfDay = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$');

/// Reads a band edge, resolving a bare time of day against [day].
///
/// The band fields name times on one known day, and models write them that
/// way — `"09:00"` — often enough that rejecting the form cost a whole draft
/// and a second round trip. A full ISO-8601 timestamp still parses as itself,
/// so nothing that was already valid changes meaning.
DateTime bandEdge(Map<String, dynamic> data, String key, DateTime day) {
  final raw = data[key];
  if (raw is String) {
    final match = _bandTimeOfDay.firstMatch(raw.trim());
    if (match != null) {
      final hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      final second = int.parse(match.group(3) ?? '0');
      if (hour > 23 || minute > 59 || second > 59) {
        throw DayAgentCaptureException(
          '$key must be a valid ISO-8601 date-time',
        );
      }
      final dayStart = localDay(day);
      return DateTime(
        dayStart.year,
        dayStart.month,
        dayStart.day,
        hour,
        minute,
        second,
      );
    }
  }
  return requiredDateTimeArg(data, key);
}

/// Validates and parses one model-emitted energy band into a
/// [DayAgentEnergyBand], throwing [DayAgentCaptureException] when `end` is not
/// after `start`, the band falls outside the plan day, or `level` is not one
/// of `high`/`low`/`secondWind`.
///
/// A band edge may be a full ISO-8601 timestamp or a bare `HH:mm` time of day,
/// which is resolved against [day]; see [bandEdge].
DayAgentEnergyBand parseEnergyBand({
  required Object? raw,
  required DateTime day,
}) {
  if (raw is! Map) {
    throw const DayAgentCaptureException('energyBand must be an object');
  }
  final data = raw.cast<String, dynamic>();
  final start = bandEdge(data, 'start', day);
  final end = bandEdge(data, 'end', day);
  if (!end.isAfter(start)) {
    throw const DayAgentCaptureException(
      'energyBand end must be after start',
    );
  }
  final dayStart = localDay(day);
  final dayEnd = dayStart.addCalendarDays(1);
  if (start.isBefore(dayStart) || end.isAfter(dayEnd)) {
    throw const DayAgentCaptureException(
      'energyBands must stay within the planDate day',
    );
  }
  final level = optionalEnumArg(
    DayAgentEnergyLevel.values,
    requiredStringArg(data, 'level'),
  );
  if (level == null) {
    throw const DayAgentCaptureException(
      'energyBand level must be high, low, or secondWind',
    );
  }
  return DayAgentEnergyBand(
    start: start,
    end: end,
    level: level,
    label: requiredStringArg(data, 'label'),
  );
}

/// The distinct tasks referenced by [blocks], in first-seen order, as
/// [PinnedTaskRef]s — the persisted record of which tasks the plan pins to the
/// day.
List<PinnedTaskRef> pinnedTasksFor(List<PlannedBlock> blocks) {
  final seen = <String>{};
  final out = <PinnedTaskRef>[];
  for (final block in blocks) {
    final taskId = block.taskId;
    if (taskId == null || !seen.add(taskId)) continue;
    out.add(
      PinnedTaskRef(
        taskId: taskId,
        categoryId: block.categoryId,
        sortOrder: out.length,
      ),
    );
  }
  return out;
}

/// Total scheduled minutes across [blocks], excluding dropped blocks — the
/// figure compared against the day's capacity.
int scheduledMinutesFor(List<PlannedBlock> blocks) {
  return blocks
      .where(
        (block) => block.state != PlannedBlockState.dropped && !block.isLeaving,
      )
      .fold<int>(0, (sum, block) => sum + block.duration.inMinutes);
}

/// Serializes a persisted [DayPlanEntity] into the JSON tool-result shape
/// returned to the model (plan/day ids, capacity vs. scheduled minutes, and
/// each block + energy band).
Map<String, Object?> planJson(DayPlanEntity plan) => {
  'planId': plan.id,
  'dayId': plan.dayId,
  'captureId': plan.captureId,
  'planDate': plan.planDate.toIso8601String(),
  'state': 'drafted',
  'capacityMinutes': plan.capacityMinutes,
  'scheduledMinutes': plan.scheduledMinutes,
  'blocks': [for (final block in plan.data.plannedBlocks) blockJson(block)],
  'energyBands': [for (final band in plan.energyBands) band.toJson()],
};

Map<String, Object?> blockJson(PlannedBlock block) => {
  'id': block.id,
  'title': block.title,
  'taskId': block.taskId,
  'eventId': ?block.eventId,
  'categoryId': block.categoryId,
  'start': block.startTime.toIso8601String(),
  'end': block.endTime.toIso8601String(),
  'type': block.type.name,
  'state': block.state.name,
  'reason': block.reason,
  'note': block.note,
  // Rendered so a closed-window echo can repeat it: the baseline comparison
  // is block equality, and a field the model never sees comes back null.
  'remainingMinutes': block.remainingMinutes,
};

List<Object?> objectListArg(Object? raw, String name) {
  if (raw == null) return const <Object?>[];
  if (raw is List) return raw;
  // Models sometimes send the array JSON-encoded inside a string — the whole
  // plan arrives, correct, as one `"[{...}]"` value. Refusing it threw away a
  // finished draft over its wrapping, so a string that decodes to a list is
  // taken as the list it plainly is.
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('[')) {
      for (final candidate in [trimmed, ?_leadingJsonArray(trimmed)]) {
        try {
          final decoded = jsonDecode(candidate);
          if (decoded is List) return decoded;
        } on FormatException {
          // Try the next candidate, then fall through to the contract error.
        }
      }
    }
  }
  throw DayAgentCaptureException('$name must be an array');
}

/// The complete JSON array a string opens with, when the string runs on past
/// it; null when it is the whole string or never closes.
///
/// A model can close the array and keep writing the rest of its arguments into
/// the same string — `"[{…}], \"dayDate\": …"`. The plan itself is intact up
/// to that bracket, and refusing it cost a finished draft. Brackets inside
/// string literals are skipped, so a `]` in a block title cannot end the array
/// early; an array that is itself malformed still fails to decode.
String? _leadingJsonArray(String text) {
  var depth = 0;
  var inString = false;
  var escaped = false;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (char == r'\') {
        escaped = true;
      } else if (char == '"') {
        inString = false;
      }
      continue;
    }
    switch (char) {
      case '"':
        inString = true;
      case '[' || '{':
        depth++;
      case ']' || '}':
        depth--;
        if (depth == 0) {
          return i == text.length - 1 ? null : text.substring(0, i + 1);
        }
    }
  }
  return null;
}

/// Whether a raw block is an empty buffer a fresh draft can simply drop.
///
/// A zero-length block represents no time and carries no work, and the rules
/// already forbid one as a placeholder. Rejecting the call over it discarded
/// the whole plan around it, which is a far larger loss than the decoration.
/// Only `buffer` qualifies: an empty `ai` or `manual` block would be real work
/// being nulled out, and that still fails.
bool isDroppableEmptyBuffer(Object? raw) {
  if (raw is! Map) return false;
  final data = raw.cast<String, dynamic>();
  if (optionalStringArg(data['type']) != PlannedBlockType.buffer.name) {
    return false;
  }
  final start = optionalDateTimeArg(data['start']);
  final end = optionalDateTimeArg(data['end']);
  return start != null && end != null && !end.isAfter(start);
}

List<String> stringListArg(Object? raw) {
  if (raw == null) return const <String>[];
  if (raw is! List) {
    throw const DayAgentCaptureException('decidedTaskIds must be an array');
  }
  final out = <String>[];
  for (final value in raw) {
    final parsed = optionalStringArg(value);
    if (parsed == null) {
      throw const DayAgentCaptureException(
        'decidedTaskIds must contain non-empty strings',
      );
    }
    out.add(parsed);
  }
  return out;
}

DateTime requiredDateTimeArg(Map<String, dynamic> args, String key) {
  final date = optionalDateTimeArg(args[key]);
  if (date == null) {
    throw DayAgentCaptureException(
      '$key must be a valid ISO-8601 date-time',
    );
  }
  return date;
}

String requiredStringArg(Map<String, dynamic> args, String key) {
  final value = optionalStringArg(args[key]);
  if (value == null) {
    throw DayAgentCaptureException('$key must not be empty');
  }
  return value;
}

String? optionalStringArg(Object? value) {
  if (value is! String) return null;
  return blankToNull(value);
}

int? optionalIntArg(Object? value) {
  if (value is int) return value;
  if (value is num) {
    if (value % 1 != 0) {
      throw const DayAgentCaptureException('value must be an integer');
    }
    return value.toInt();
  }
  return null;
}

DateTime? optionalDateTimeArg(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) return null;
  return DateTime.tryParse(raw.trim());
}

T? optionalEnumArg<T extends Enum>(List<T> values, String? raw) {
  if (raw == null) return null;
  return parseEnumByName(values, raw);
}

String? blankToNull(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

bool categoryAllowed(String? categoryId, Set<String>? allowed) {
  if (allowed == null || allowed.isEmpty) return true;
  return categoryId != null && allowed.contains(categoryId);
}

DateTime? dateFromDayId(String dayId) {
  const prefix = 'dayplan-';
  if (!dayId.startsWith(prefix)) return null;
  return DateTime.tryParse(dayId.substring(prefix.length));
}

/// Strips the `day_agent_plan:` prefix from a plan entity id to recover its
/// bare `dayId`, returning the input unchanged when the prefix is absent.
String dayIdFromPlanEntityId(String planEntityId) {
  const prefix = 'day_agent_plan:';
  if (planEntityId.startsWith(prefix)) {
    return planEntityId.substring(prefix.length);
  }
  return planEntityId;
}

/// Resolves a model-supplied `itemIndices` selection into a sorted, unique
/// index list. A null selection means "all items"; any out-of-range index
/// throws [DayAgentCaptureException].
List<int> selectIndices({
  required List<int>? itemIndices,
  required int itemCount,
}) {
  if (itemIndices == null) {
    return [for (var i = 0; i < itemCount; i++) i];
  }
  final out = <int>{};
  for (final index in itemIndices) {
    if (index < 0 || index >= itemCount) {
      throw DayAgentCaptureException(
        'itemIndex $index is out of range for a set with $itemCount items',
      );
    }
    out.add(index);
  }
  return out.toList()..sort();
}
