import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';

/// The next steps a standing report showed the user, in order, as STORED:
/// the persisted sections carry `nextActions` as one list — the current
/// actions FACTS authorized, then the later ones.
///
/// The one reader of that shape: the next briefing follows up on them.
List<String> goalReportNextSteps(AgentReportEntity report) {
  final sections = report.provenance[GoalReportProvenanceKeys.sections];
  if (sections is! Map) return const [];
  final steps = sections[GoalReportSectionKeys.nextActions];
  if (steps is! List) return const [];
  return [
    for (final step in steps)
      if (step is String && step.trim().isNotEmpty) step.trim(),
  ];
}

/// Whether [report] was written for the spec [specVersionId]: by the spec it
/// names, or — for a report minted before reports named their spec — by being
/// no older than the spec ([specCreatedAt]). The health projection's rule, so
/// a revised goal is never captioned, or followed up, with its old self's
/// words.
bool goalReportBelongsToSpec(
  AgentReportEntity report, {
  required String? specVersionId,
  required DateTime? specCreatedAt,
}) {
  final reportSpec = report.provenance['specVersionId'];
  if (reportSpec is String) return reportSpec == specVersionId;
  return specCreatedAt == null || !report.createdAt.isBefore(specCreatedAt);
}
