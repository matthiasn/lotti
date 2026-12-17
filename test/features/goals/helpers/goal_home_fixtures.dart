import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

import '../../agents/test_data/entity_factories.dart';

/// An active goal's agent, named [title].
AgentIdentityEntity goalTestIdentity(
  String id,
  String title, {
  Set<String> categories = const {},
}) => makeTestIdentity(
  id: id,
  agentId: id,
  kind: AgentKinds.goalAgent,
  displayName: title,
  allowedCategoryIds: categories,
);

/// A goal under Today with [habit] still open: [done] of [target] this
/// week, and optionally its [nextStep].
GoalHomeRow goalTestOpenRow(
  String habit, {
  required DateTime today,
  int done = 1,
  int target = 3,
  Task? nextStep,
  bool nextStepDue = false,
}) => GoalHomeRow(
  group: GoalHomeGroup.today,
  count: (done: done, target: target, window: const GoalWindow.calendarWeek()),
  openHabits: [
    GoalHabitProgressView(
      habitId: habit,
      name: habit,
      targetCount: target,
      days: [GoalProgressDay(day: today, value: 0)],
      successfulWeeks: null,
    ),
  ],
  nextStep: nextStep,
  nextStepDue: nextStepDue,
);

/// The Goals page's entry for [goal] at [row].
GoalHomeEntry goalTestHomeEntry(
  AgentIdentityEntity goal,
  GoalHomeRow row, {
  bool behind = false,
}) => (
  agentId: goal.agentId,
  title: goal.displayName,
  row: row,
  behind: behind,
);

/// What a surface that draws [goals] reads: the active goals, each one's
/// health (on track, without a spec, so the identity names it) and its
/// place today from [rows].
List<Override> goalHomeBlockOverrides(
  List<AgentIdentityEntity> goals,
  Map<String, GoalHomeRow> rows,
) => [
  activeGoalAgentsProvider.overrideWith((ref) async => goals),
  for (final goal in goals) ...[
    goalAgentHealthProvider(goal.agentId).overrideWith(
      (ref) async => (
        trackStatus: GoalTrackStatus.onTrack,
        attainment: null,
        reportOneLiner: null,
        pendingProposals: 0,
        spec: null,
        direction: null,
        deficit: null,
        buffer: null,
      ),
    ),
    goalHomeRowProvider(goal.agentId).overrideWithValue((
      row: rows[goal.agentId] ?? GoalHomeRow.none,
      behind: false,
      resolved: true,
    )),
  ],
];
