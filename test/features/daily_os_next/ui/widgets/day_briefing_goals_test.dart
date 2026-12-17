import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../goals/helpers/goal_home_fixtures.dart';
import '../../../goals/helpers/goal_task_fixtures.dart';

final DateTime _now = DateTime(2026, 6, 8, 9);
final DateTime _today = GoalWindow.dayUtc(_now);

void main() {
  final swim = goalTestIdentity('goal-swim', 'Swim to the far floe');
  final dive = goalTestIdentity('goal-dive', 'Teach the chicks to dive');
  final rest = goalTestIdentity('goal-rest', 'Rest on Sundays');

  /// What [watchDayBriefingGoals] reads for [day], with the goals at [home].
  Future<DayBriefingGoals?> read(
    WidgetTester tester, {
    required GoalHomeEntries home,
    DateTime? day,
  }) async {
    DayBriefingGoals? goals;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Consumer(
          builder: (context, ref, _) {
            goals = watchDayBriefingGoals(
              context,
              ref,
              day ?? DateTime(2026, 6, 8),
            );
            return const SizedBox.shrink();
          },
        ),
        overrides: [
          habitsNowProvider.overrideWithValue(() => _now),
          goalHomeEntriesProvider.overrideWithValue(home),
        ],
      ),
    );
    return goals;
  }

  testWidgets("today the briefing leads with the coach's line, the goals "
      'under Today as blocks, and both as words', (tester) async {
    final goals = await read(
      tester,
      home: (
        resolved: true,
        entries: [
          goalTestHomeEntry(
            swim,
            goalTestOpenRow('Morning swim', today: _today),
          ),
          // Not today: counted by no one, shown by no block.
          goalTestHomeEntry(rest, GoalHomeRow.none),
          goalTestHomeEntry(
            dive,
            goalTestOpenRow('Diving lesson', today: _today),
          ),
        ],
      ),
    );

    expect(goals!.resolved, isTrue);
    expect(goals.line, '2 goals need you today.');
    expect(goals.shownIds, {swim.agentId, dive.agentId});
    expect(goals.surface!.surfaceId, dayBriefingGoalSurfaceId);
    expect(
      goalSurfaceBlocks(goals.surface!).map((block) => block.goalId),
      [swim.agentId, dive.agentId],
    );
    expect(
      goals.spoken,
      '2 goals need you today. '
      'Swim to the far floe. Today: Morning swim. '
      'Teach the chicks to dive. Today: Diving lesson.',
    );
  });

  testWidgets('with no goal under Today she still says so, and there is no '
      'surface to draw', (tester) async {
    final goals = await read(
      tester,
      home: (
        resolved: true,
        entries: [goalTestHomeEntry(rest, GoalHomeRow.none)],
      ),
    );

    expect(goals!.line, isNotEmpty);
    expect(goals.surface, isNull);
    expect(goals.shownIds, isEmpty);
    expect(goals.spoken, goals.line);
  });

  testWidgets('without a goal there is nothing to lead with', (tester) async {
    final goals = await read(
      tester,
      home: (resolved: true, entries: const []),
    );

    expect(goals, (
      resolved: true,
      line: '',
      surface: null,
      spoken: '',
      shownIds: const <String>{},
      stepIds: const <String>{},
      entries: const <GoalHomeEntry>[],
    ));
  });

  testWidgets("a shown goal's due next step is named as its row's item, and "
      'every goal is handed on for the session', (tester) async {
    final entries = [
      goalTestHomeEntry(
        swim,
        goalTestOpenRow(
          'Morning swim',
          today: _today,
          nextStep: goalTestTask('task-due', due: _now),
          nextStepDue: true,
        ),
      ),
      // A next step that is not due yet stays a task of its own day.
      goalTestHomeEntry(
        dive,
        goalTestOpenRow(
          'Diving lesson',
          today: _today,
          nextStep: goalTestTask('task-later', due: DateTime(2026, 6, 12)),
        ),
      ),
      // Not under Today: no row above the list to show it instead.
      goalTestHomeEntry(
        rest,
        GoalHomeRow(
          group: GoalHomeGroup.anyDay,
          nextStep: goalTestTask('task-hidden', due: _now),
          nextStepDue: true,
        ),
      ),
    ];

    final goals = await read(tester, home: (resolved: true, entries: entries));

    expect(goals!.stepIds, {'task-due'});
    expect(goals.entries, entries);
  });

  testWidgets('until every goal is read nothing is said: a count would '
      'climb as they arrive', (tester) async {
    final goals = await read(
      tester,
      home: (
        resolved: false,
        entries: [
          goalTestHomeEntry(
            swim,
            goalTestOpenRow('Morning swim', today: _today),
          ),
        ],
      ),
    );

    expect(goals!.resolved, isFalse);
    expect(goals.line, isEmpty);
    expect(goals.surface, isNull);
  });

  testWidgets('once read whole, the goals stay as they were while a goal '
      'is read again, for every surface that asks', (tester) async {
    var home = (
      resolved: true,
      entries: [
        goalTestHomeEntry(swim, goalTestOpenRow('Morning swim', today: _today)),
      ],
    );
    DayBriefingGoals? goals;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Consumer(
          builder: (context, ref, _) {
            goals = watchDayBriefingGoals(context, ref, DateTime(2026, 6, 8));
            return const SizedBox.shrink();
          },
        ),
        overrides: [
          habitsNowProvider.overrideWithValue(() => _now),
          goalHomeEntriesProvider.overrideWith((ref) => home),
        ],
      ),
    );
    final whole = goals;
    expect(whole!.shownIds, {swim.agentId});

    home = (resolved: false, entries: home.entries);
    ProviderScope.containerOf(
      tester.element(find.byType(Consumer)),
    ).invalidate(goalHomeEntriesProvider);
    await tester.pump();

    expect(goals!.resolved, isTrue);
    expect(goals!.line, whole.line);
    expect(goals!.spoken, whole.spoken);
    expect(goals!.shownIds, whole.shownIds);
  });

  testWidgets('another day has no goals to lead with: only today has '
      'something still asked for', (tester) async {
    final home = (
      resolved: true,
      entries: [
        goalTestHomeEntry(swim, goalTestOpenRow('Morning swim', today: _today)),
      ],
    );

    expect(await read(tester, home: home, day: DateTime(2026, 6, 7)), isNull);
    expect(await read(tester, home: home, day: DateTime(2026, 6, 9)), isNull);
  });
}
