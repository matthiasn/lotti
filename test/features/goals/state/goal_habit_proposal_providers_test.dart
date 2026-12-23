import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../helpers/goal_habit_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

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

  test('with a journal it looks among the habits stored there', () async {
    final journalDb = MockJournalDb();
    when(
      journalDb.getAllHabitDefinitions,
    ).thenAnswer((_) async => [goalTestHabit('pr', 'Daily PR')]);
    when(
      () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
        habitId: 'pr',
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => []);
    final container = ProviderContainer(
      overrides: [
        goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
        journalDbProvider.overrideWithValue(journalDb),
        persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
        goalHabitCompletionServiceProvider.overrideWithValue(
          MockGoalHabitCompletionService(),
        ),
        goalSpecRevisionServiceProvider.overrideWithValue(
          MockGoalSpecRevisionService(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final found = await container.read(
      goalHabitMatchesProvider(
        goalHabitQuestion(const GoalHabitProposal(title: 'PR daily')),
      ).future,
    );
    expect((found.single.habit.id, found.single.sameName), ('pr', true));
  });
}
