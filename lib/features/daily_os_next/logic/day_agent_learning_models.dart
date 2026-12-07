import 'package:flutter/foundation.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_capture_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';

/// One mutation in a Refine session — moved, added, or dropped block.
/// Maps 1:1 to a row in the Refine right-column DiffRow list and a
/// ping anchored to the affected timeline row.
enum PlanDiffChangeKind { moved, added, dropped }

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
