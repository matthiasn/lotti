import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../helpers/goal_habit_fixtures.dart';

void main() {
  const habit = GoalHabitProposal(
    title: 'Open a PR',
    searchWords: ['pull request', 'merge'],
    habitId: 'pr',
  );

  test('asks the service with every name the habit goes by', () async {
    final service = MockGoalHabitProposalService();
    final match = GoalHabitMatch(
      habit: goalTestHabit('pr', 'Daily PR'),
      sameName: false,
    );
    when(
      () => service.matches(
        'Open a PR',
        searchWords: ['pull request', 'merge'],
        habitId: 'pr',
      ),
    ).thenAnswer((_) async => [match]);
    final container = ProviderContainer(
      overrides: [goalHabitProposalServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final found = await container.read(
      goalHabitMatchesProvider(goalHabitQuestion(habit)).future,
    );
    expect(found, [match]);
  });

  test('without a journal there is no service and nothing matches', () async {
    final container = ProviderContainer(
      overrides: [goalRepositoryProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);

    expect(container.read(goalHabitProposalServiceProvider), isNull);
    expect(
      await container.read(
        goalHabitMatchesProvider(goalHabitQuestion(habit)).future,
      ),
      isEmpty,
    );
  });
}
