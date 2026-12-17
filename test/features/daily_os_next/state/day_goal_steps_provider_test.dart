import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_steps_provider.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';

import '../../goals/helpers/goal_home_fixtures.dart';
import '../../goals/helpers/goal_task_fixtures.dart';

final DateTime _now = DateTime(2026, 6, 8, 9);
final DateTime _day = DateTime(2026, 6, 8);
final DateTime _today = GoalWindow.dayUtc(_now);

void main() {
  final swim = goalTestIdentity('goal-swim', 'Swim to the far floe');
  final dive = goalTestIdentity('goal-dive', 'Teach the chicks to dive');
  final rest = goalTestIdentity('goal-rest', 'Rest on Sundays');

  GoalHomeRow due(String taskId) => goalTestOpenRow(
    'Morning swim',
    today: _today,
    nextStep: goalTestTask(taskId, due: _now),
    nextStepDue: true,
  );

  /// A container where the briefing's reading is [settled] and each goal's
  /// row as it stands now is [live] (the settled one unless given).
  ProviderContainer container({
    required Map<String, GoalHomeRow> settled,
    Map<String, GoalHomeRow> live = const {},
    bool resolved = true,
    DateTime? now,
    Set<String> paused = const {},
    List<Override> extra = const [],
  }) {
    final goals = {
      for (final goal in [swim, dive, rest]) goal.agentId: goal,
    };
    final container = ProviderContainer(
      overrides: [
        habitsNowProvider.overrideWithValue(() => now ?? _now),
        activeGoalAgentsProvider.overrideWith(
          (ref) => SynchronousFuture([
            for (final goal in goals.values)
              if (!paused.contains(goal.agentId)) goal,
          ]),
        ),
        goalHomeEntriesProvider.overrideWithValue((
          resolved: resolved,
          entries: [
            for (final MapEntry(:key, :value) in settled.entries)
              goalTestHomeEntry(goals[key]!, value),
          ],
        )),
        for (final id in settled.keys)
          goalHomeRowProvider(id).overrideWithValue((
            row: live[id] ?? settled[id]!,
            behind: false,
            resolved: true,
          )),
        ...extra,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('dayGoalStepIdsProvider', () {
    test('names the due next step of each goal the briefing shows, and no '
        'other task', () {
      final ids = container(
        settled: {
          swim.agentId: due('task-due'),
          // A next step that is not due yet stays a task of its own day.
          dive.agentId: goalTestOpenRow(
            'Diving lesson',
            today: _today,
            nextStep: goalTestTask('task-later', due: DateTime(2026, 6, 12)),
          ),
          // Not under Today: no row above the list shows it instead.
          rest.agentId: GoalHomeRow(
            group: GoalHomeGroup.anyDay,
            nextStep: goalTestTask('task-hidden', due: _now),
            nextStepDue: true,
          ),
        },
      ).read(dayGoalStepIdsProvider(_day));

      expect(ids, {'task-due'});
    });

    test('follows the row as it stands now, which is what the block draws: '
        'a step the row no longer offers is listed under Due again', () {
      final ids = container(
        settled: {swim.agentId: due('task-before')},
        live: {swim.agentId: due('task-now')},
      ).read(dayGoalStepIdsProvider(_day));

      expect(ids, {'task-now'});
    });

    test('a step marked done leaves the set at once, before the briefing '
        'reads its goals again', () {
      final ids = container(
        settled: {swim.agentId: due('task-due')},
        live: {swim.agentId: goalTestOpenRow('Morning swim', today: _today)},
      ).read(dayGoalStepIdsProvider(_day));

      expect(ids, isEmpty);
    });

    test('a goal paused since the last whole reading has no block: its '
        'step stays under Due', () {
      final ids = container(
        settled: {
          swim.agentId: due('task-due'),
          dive.agentId: due('task-paused'),
        },
        paused: {dive.agentId},
      ).read(dayGoalStepIdsProvider(_day));

      expect(ids, {'task-due'});
    });

    test('is empty on another day: no goal row shows the task there', () {
      final ids = container(
        settled: {swim.agentId: due('task-due')},
        now: DateTime(2026, 6, 9, 9),
      ).read(dayGoalStepIdsProvider(_day));

      expect(ids, isEmpty);
    });

    test('is empty until the goals were read whole', () {
      final ids = container(
        settled: {swim.agentId: due('task-due')},
        resolved: false,
      ).read(dayGoalStepIdsProvider(_day));

      expect(ids, isEmpty);
    });
  });

  group('dayOpenDueCountProvider', () {
    DayDueTasks tasks() => (
      notDone: [
        goalTestTask('task-due', due: _now),
        goalTestTask('task-a', due: _now),
        goalTestTask('task-b', due: _now),
      ],
      done: <Task>[goalTestTask('task-c', due: _now)],
    );

    test('counts the open tasks listed under Due: not the done ones, not a '
        "goal's own row", () async {
      final scope = container(
        settled: {swim.agentId: due('task-due')},
        extra: [
          dayDueTasksProvider.overrideWith((ref, date) async => tasks()),
        ],
      );
      final count = scope.listen(dayOpenDueCountProvider(_day), (_, _) {});
      // Not known before the tasks were read.
      expect(count.read(), isNull);

      await scope.read(dayDueTasksProvider(_day).future);

      expect(count.read(), 2);

      // Nor while they are read again: the list still held can name a
      // task that was just marked done on a goal's row.
      scope.invalidate(dayDueTasksProvider(_day));
      expect(count.read(), isNull);

      await scope.read(dayDueTasksProvider(_day).future);
      expect(count.read(), 2);
    });
  });
}
