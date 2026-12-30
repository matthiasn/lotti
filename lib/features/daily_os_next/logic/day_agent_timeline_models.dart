import 'package:flutter/foundation.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_capture_models.dart';

/// What surface produced a [TimeBlock].
enum TimeBlockType {
  /// Agent-drafted block.
  ai,

  /// A calendar event: on the Actual lane, a Lotti event projected from the
  /// journal (its id carries the [actualTimeBlockIdPrefix], and a tap opens
  /// the event page); on the planned lane, a calendar-owned block the plan
  /// must schedule around. Never editable or arrangeable.
  cal,

  /// Buffer between focus blocks (transition / commute / decompression).
  buffer,

  /// User-placed manually.
  manual,
}

/// Visual state used by the Day timeline to distinguish drafted from
/// committed plans. Mirrors `Day.state` from the prototype: while a
/// plan is drafted, blocks render with a dashed outline.
enum TimeBlockState {
  drafted,
  committed,
  inProgress,
  completed,
  dropped,
}

/// Prefix used to encode a tracked [TimeBlock]'s id from the journal
/// entry id of the time recording it projects (`actual:<entryId>`).
/// The prefix keeps recorded-session ids distinct from drafted/agent
/// block ids, and lets the Day timeline recover the backing entry id
/// so tapping a tracked block can scroll the task detail page to it.
const actualTimeBlockIdPrefix = 'actual:';

/// A scheduled placement on a day. The agent emits these from
/// `drafted_day_plan`; every `ai` block carries a verbatim `reason`
/// string that the UI surfaces in the agenda why tooltip.
@immutable
class TimeBlock {
  const new({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.type,
    required this.state,
    required this.category,
    this.taskId,
    this.eventId,
    this.relationshipId,
    this.reason,
    this.sessionIndex,
    this.sessionTotal,
    this.location,
    this.unsaved = false,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final TimeBlockType type;
  final TimeBlockState state;
  final DayAgentCategory category;

  /// Null for buffers, real calendar events without a backing task,
  /// and unbound manual blocks.
  final String? taskId;

  /// The event a planned block holds time for. A block carries a task or an
  /// event, never both.
  final String? eventId;

  /// The task or event this block takes its title and category from, or null
  /// for a block that names itself.
  String? get linkedId => linkedEntryId(taskId, eventId);

  /// Whether the block's title and category are its own to change.
  bool get namesItself => linkedId == null && type != TimeBlockType.buffer;

  /// The person a tracked check-in belongs to, so a tap can open the
  /// check-in on their People page. Null for every other block.
  final String? relationshipId;

  /// The "why" string. **Mandatory** for `type == ai` — the agent
  /// must justify every placement it proposes. Optional for `cal` /
  /// `manual` / `buffer` (those have built-in justifications).
  final String? reason;

  final int? sessionIndex;
  final int? sessionTotal;
  final String? location;

  /// Whether this is a block the planner proposed that the user has not
  /// saved: drawn where it would go, but not part of the plan.
  final bool unsaved;

  Duration get duration => end.difference(start);

  /// Whether this block says when the user leaves, as
  /// [PlannedBlockX.isLeaving] does: no work, so it takes no capacity.
  bool get isLeaving =>
      type == TimeBlockType.buffer &&
      state != TimeBlockState.dropped &&
      runsToDayEnd(start, end);

  /// The journal entry id of the time recording this block projects, or
  /// null when the block is not a tracked recording (drafted/agent/cal
  /// blocks keep their own ids). Derived from the [actualTimeBlockIdPrefix]
  /// encoding applied when projecting real entries onto the timeline.
  String? get trackedEntryId => id.startsWith(actualTimeBlockIdPrefix)
      ? id.substring(actualTimeBlockIdPrefix.length)
      : null;

  TimeBlock copyWith({
    String? id,
    String? title,
    DateTime? start,
    DateTime? end,
    TimeBlockType? type,
    TimeBlockState? state,
    DayAgentCategory? category,
    String? taskId,
    String? eventId,
    String? relationshipId,
    String? reason,
    int? sessionIndex,
    int? sessionTotal,
    String? location,
  }) {
    return TimeBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      start: start ?? this.start,
      end: end ?? this.end,
      type: type ?? this.type,
      state: state ?? this.state,
      category: category ?? this.category,
      taskId: taskId ?? this.taskId,
      eventId: eventId ?? this.eventId,
      relationshipId: relationshipId ?? this.relationshipId,
      reason: reason ?? this.reason,
      sessionIndex: sessionIndex ?? this.sessionIndex,
      sessionTotal: sessionTotal ?? this.sessionTotal,
      location: location ?? this.location,
      unsaved: unsaved,
    );
  }
}

/// Aggregations shared by the tracked-time surfaces ([TimeBlock] lists on
/// the "Today so far" card, the agenda stat strip, and the tracked legend).
extension TimeBlockListTotals on List<TimeBlock> {
  /// Sum of the blocks' durations in minutes.
  int get totalMinutes =>
      fold(0, (sum, block) => sum + block.duration.inMinutes);

  /// Completed sessions, de-duplicated by backing task (standalone
  /// sessions fall back to the block id).
  int get completedCount => where(
    (block) => block.state == TimeBlockState.completed,
  ).map((block) => block.taskId ?? block.id).toSet().length;
}

/// A coloured energy band shown behind the Day timeline.
/// The agent emits these so the band positions stay coherent with
/// scheduling decisions ("Pushed to 2pm because of your 9am meeting").
@immutable
class EnergyBand {
  const new({
    required this.start,
    required this.end,
    required this.level,
    required this.label,
  });

  final DateTime start;
  final DateTime end;
  final EnergyLevel level;

  /// Short overline shown at the band's top-left, e.g. "HIGH ENERGY".
  final String label;
}

/// The energy tier of an [EnergyBand], selecting its tint behind the Day
/// timeline. `secondWind` is the late-day recovery window the agent can place
/// after a low stretch.
enum EnergyLevel {
  high,
  low,
  secondWind,
}
