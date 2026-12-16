import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';

import '../../../test_data/test_data.dart';
import '../../habits/test_utils.dart';
import '../../lockdown/lockdown_test_utils.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  // A Thursday morning.
  final now = DateTime(2027, 1, 7, 9);
  final today = DateTime.utc(2027, 1, 7);

  HabitDefinition habit(
    String id, {
    String? categoryId,
    bool active = true,
    DateTime? activeUntil,
  }) => habitFlossing.copyWith(
    id: id,
    name: id,
    categoryId: categoryId,
    active: active,
    activeFrom: DateTime(2026),
    activeUntil: activeUntil,
  );

  ProviderContainer containerWith(
    List<HabitDefinition> habits, {
    List<Override> more = const [],
  }) {
    final container = ProviderContainer(
      overrides: [
        habitsControllerProvider.overrideWith(
          () => FakeHabitsController(
            HabitsState.initial().copyWith(habitDefinitions: habits),
          ),
        ),
        habitsNowProvider.overrideWithValue(() => now),
        ...more,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('goalRecordableHabitIdsProvider', () {
    test('holds the habits the recording path would accept today', () {
      final container = containerWith([
        habit('run'),
        habit('retired', active: false),
        habit('ended', activeUntil: DateTime(2027, 1, 6)),
      ]);

      expect(container.read(goalRecordableHabitIdsProvider), {'run'});
    });

    test('under lockdown holds only the locked category', () {
      final container = containerWith(
        [
          habit('run', categoryId: 'health'),
          habit('invoice', categoryId: 'work'),
          habit('loose'),
        ],
        more: [
          lockdownOverride({'health'}),
        ],
      );

      expect(container.read(goalRecordableHabitIdsProvider), {'run'});
    });
  });

  group('goalHomeRowProvider', () {
    GoalSpecVersionEntity spec() => AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Running',
      statement: 'Run.',
      criteria: const GoalCriterion.habit(
        criterionId: 'c1',
        habitId: 'run',
        window: GoalWindow.calendarWeek(),
        targetCount: 4,
      ),
      createdAt: DateTime(2026),
      vectorClock: null,
    ) as GoalSpecVersionEntity;

    GoalAgentHealth health(GoalTrackStatus? status, {bool withSpec = true}) => (
      trackStatus: status,
      attainment: null,
      reportOneLiner: null,
      pendingProposals: 0,
      spec: withSpec ? spec() : null,
      direction: null,
      deficit: null,
      buffer: null,
    );

    GoalProgressView progress({bool rootSatisfied = false}) => GoalProgressView(
      today: today,
      rootSatisfied: rootSatisfied,
      habits: [
        GoalHabitProgressView(
          habitId: 'run',
          name: 'Easy 5 km run',
          targetCount: 4,
          window: const GoalWindow.calendarWeek(),
          days: [
            for (var ago = 6; ago >= 0; ago--)
              GoalProgressDay(
                day: today.subtract(Duration(days: ago)),
                value: 0,
              ),
          ],
          successfulWeeks: null,
        ),
      ],
    );

    Future<GoalHomePlace> placeOf(
      GoalAgentHealth goalHealth, {
      GoalProgressView? view,
      List<Task> tasks = const [],
      bool progressFails = false,
    }) async {
      final container = containerWith(
        [habit('run')],
        more: [
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) async => goalHealth),
          goalAgentProgressViewForSpanProvider(
            goalHomeProgressRequest('goal-1'),
          ).overrideWith(
            (ref) async =>
                progressFails ? throw StateError('no progress') : view,
          ),
          goalTasksProvider('goal-1').overrideWith((ref) async => tasks),
        ],
      );
      final sub = container.listen(goalHomeRowProvider('goal-1'), (_, _) {});
      addTearDown(sub.close);
      expect(sub.read().resolved, isFalse);
      await container.read(goalAgentHealthProvider('goal-1').future);
      await container
          .read(
            goalAgentProgressViewForSpanProvider(
              goalHomeProgressRequest('goal-1'),
            ).future,
          )
          .then((_) {}, onError: (_) {});
      await container.read(goalTasksProvider('goal-1').future);
      await Future<void>.value();
      return sub.read();
    }

    test('places the goal from its week of progress, its recordable habits '
        'and its next step', () async {
      // Four owed with four days left: today.
      final place = await placeOf(
        health(GoalTrackStatus.onTrack),
        view: progress(),
        tasks: [
          goalTestTask('later', due: DateTime(2027, 1, 20)),
          goalTestTask('shoes', due: DateTime(2027, 1, 9)),
          goalTestTask('done', doneAt: DateTime(2027, 1, 2)),
        ],
      );

      expect(place.resolved, isTrue);
      expect(place.behind, isFalse);
      expect(place.row.group, GoalHomeGroup.today);
      expect(place.row.count, (
        done: 0,
        target: 4,
        window: const GoalWindow.calendarWeek(),
      ));
      expect(place.row.openHabits.single.habitId, 'run');
      // The soonest open task, as the goal's own page orders them.
      expect(place.row.nextStep?.meta.id, 'shoes');
    });

    test('only the status the row marks Behind counts as behind', () async {
      expect(
        (await placeOf(
          health(GoalTrackStatus.offTrack),
          view: progress(),
        )).behind,
        isTrue,
      );
      expect(
        (await placeOf(
          health(GoalTrackStatus.atRisk),
          view: progress(),
        )).behind,
        isFalse,
      );
    });

    test('offers nothing for a goal that is reached, by status or by the '
        'evaluator', () async {
      for (final place in [
        await placeOf(health(GoalTrackStatus.achieved), view: progress()),
        await placeOf(
          health(GoalTrackStatus.onTrack),
          view: progress(rootSatisfied: true),
        ),
      ]) {
        expect(place.row.openHabits, isEmpty);
        expect(place.row.group, GoalHomeGroup.notToday);
      }
    });

    test('a goal without a spec is resolved by its health alone and reads no '
        'progress', () async {
      final place = await placeOf(
        health(null, withSpec: false),
        progressFails: true,
      );

      expect(place.resolved, isTrue);
      expect(place.row.count, isNull);
      expect(place.row.group, GoalHomeGroup.notToday);
    });

    test(
      'a failed progress read still resolves, with nothing to record',
      () async {
        final place = await placeOf(
          health(GoalTrackStatus.onTrack),
          progressFails: true,
        );

        expect(place.resolved, isTrue);
        expect(place.row.openHabits, isEmpty);
      },
    );
  });
}
