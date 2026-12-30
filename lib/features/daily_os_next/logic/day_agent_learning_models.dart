import 'package:flutter/foundation.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_capture_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_timeline_models.dart';

/// What a proposed change does to its block.
enum PlanDiffChangeKind { moved, added, dropped }

/// The user's verdict on a proposal.
enum PlanDiffChangeDecision { pending, accepted, rejected }

@immutable
class PlanDiffChange {
  const new({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    required this.reason,
    this.fromStart,
    this.fromEnd,
    this.toStart,
    this.toEnd,
    this.decision = PlanDiffChangeDecision.pending,
    this.itemIndex,
    this.blockId,
    this.taskId,
    this.eventId,
    this.buffer = false,
    this.removed = false,
    this.timeSuggested = false,
  });

  final String id;
  final PlanDiffChangeKind kind;
  final String title;
  final DayAgentCategory category;

  /// The agent's verbatim explanation for this individual change.
  final String reason;

  final DateTime? fromStart;
  final DateTime? fromEnd;
  final DateTime? toStart;
  final DateTime? toEnd;

  /// The user's verdict on this change, as stored.
  final PlanDiffChangeDecision decision;

  /// This change's position among the stored change set's items — the index
  /// accepting or rejecting it must name. Null when no stored set backs it.
  final int? itemIndex;

  /// The block a move or a drop changes.
  final String? blockId;

  /// The task the block does, when it does one.
  final String? taskId;

  /// The event the block a move or a drop changes holds, when it holds one.
  final String? eventId;

  /// Whether the block is a buffer; one until the day ends is when the user
  /// leaves.
  final bool buffer;

  /// Whether the user took this change off its card. It can be put back
  /// until the rest is saved, which leaves it out.
  final bool removed;

  /// Whether the planner chose the time, rather than the user.
  final bool timeSuggested;

  /// Whether saving the card applies this change.
  bool get kept => decision == PlanDiffChangeDecision.pending && !removed;

  /// Where the block goes if the change is saved; null for a drop.
  TimeBlock? get proposedBlock {
    final start = toStart ?? fromStart;
    final end = toEnd ?? fromEnd;
    if (kind == PlanDiffChangeKind.dropped || start == null || end == null) {
      return null;
    }
    return TimeBlock(
      id: 'proposed:$id',
      title: title,
      start: start,
      end: end,
      type: buffer ? TimeBlockType.buffer : TimeBlockType.manual,
      state: TimeBlockState.drafted,
      category: category,
      taskId: taskId,
      eventId: eventId,
      unsaved: true,
    );
  }
}

/// A task the planner proposed in the day chat for work the user named that
/// no task covers. Nothing exists until the user creates it: then
/// [createdTaskId] names the task; skipped, it stays a plain block.
@immutable
class DayTaskProposal {
  const new({
    required this.id,
    required this.title,
    required this.category,
    required this.decision,
    this.estimateMinutes,
    this.due,
    this.reason,
    this.createdTaskId,
  });

  final String id;
  final String title;
  final DayAgentCategory category;

  /// Accepted is created, rejected is skipped.
  final PlanDiffChangeDecision decision;
  final int? estimateMinutes;
  final DateTime? due;

  /// The planner's one line on why, when it gave one.
  final String? reason;

  /// The task Create made.
  final String? createdTaskId;
}

/// A drafted day or changes to a live plan, stored as a `ChangeSetEntity`
/// until the user decides on its card.
@immutable
class PlanDiff {
  const new({
    required this.id,
    required this.changes,
    required this.currentPlan,
    this.isDraft = false,
    this.replaced = false,
    this.canUndo = false,
    this.leftOpenCount = 0,
  });

  final String id;
  final List<PlanDiffChange> changes;

  /// The saved plan the changes apply to; empty when the day has none.
  final DraftPlan currentPlan;

  /// Whether this is a day drafted in the chat, rather than changes to a
  /// live plan.
  final bool isDraft;

  /// Whether a newer draft took its place before the user decided.
  final bool replaced;

  /// Whether the user's decision can still be taken back.
  final bool canUndo;

  /// How many due tasks saving it left open.
  final int leftOpenCount;

  bool get waits =>
      changes.any((c) => c.decision == PlanDiffChangeDecision.pending);

  /// The day's blocks as saving would leave them, by start.
  List<TimeBlock> get resultingBlocks {
    final kept = changes.where((change) => change.kept);
    final touched = {for (final change in kept) ?change.blockId};
    return [
      for (final block in currentPlan.blocks)
        if (block.state != TimeBlockState.dropped &&
            !touched.contains(block.id))
          block,
      for (final change in kept) ?change.proposedBlock,
    ]..sort((a, b) => a.start.compareTo(b.start));
  }
}
