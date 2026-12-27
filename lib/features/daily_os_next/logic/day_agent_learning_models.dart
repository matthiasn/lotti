import 'package:flutter/foundation.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_capture_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';

/// One mutation in a Refine session — moved, added, or dropped block — or
/// a new task the planner proposed ([newTask]), each a DiffRow card.
enum PlanDiffChangeKind { moved, added, dropped, newTask }

/// User resolution state for a proposed refine change.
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
    this.canUndo = false,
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

  /// Whether this accepted change can still be taken back: its block is as
  /// the change left it.
  final bool canUndo;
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

/// A proposed reshape of the day plan, returned by
/// `propose_plan_diff`. Persisted as a `ChangeSetEntity` once the
/// real agent layer ships — for now it lives in-memory inside the
/// Refine controller.
@immutable
class PlanDiff {
  const new({
    required this.id,
    required this.changes,
    required this.updatedPlan,
  });

  final String id;
  final List<PlanDiffChange> changes;

  /// The plan that results from applying every [changes] entry. The
  /// Refine screen renders the diff "applied in place" on the
  /// timeline + the [changes] list on the right column.
  final DraftPlan updatedPlan;
}
