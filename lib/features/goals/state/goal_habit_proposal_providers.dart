import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/providers/service_providers.dart';

/// Matches and writes proposed habits; null without a journal stack.
final Provider<GoalHabitProposalService?> goalHabitProposalServiceProvider =
    Provider<GoalHabitProposalService?>(
      (ref) => ref.watch(goalRepositoryProvider) == null
          ? null
          : GoalHabitProposalService(
              journalDb: ref.watch(journalDbProvider),
              persistence: ref.read(persistenceLogicProvider),
              completions: ref.watch(goalHabitCompletionServiceProvider),
              revisions: ref.watch(goalSpecRevisionServiceProvider),
            ),
      name: 'goalHabitProposalServiceProvider',
    );

/// What a proposed habit is looked up by: its title, its other names joined
/// by newlines so that equal questions share an answer, and the habit
/// already picked for it.
typedef GoalHabitQuestion = ({
  String title,
  String searchWords,
  String? habitId,
});

/// The question for [habit].
GoalHabitQuestion goalHabitQuestion(GoalHabitProposal habit) => (
  title: habit.title,
  searchWords: habit.searchWords.join('\n'),
  habitId: habit.habitId,
);

/// The habits the user has that a proposed one may already be.
final FutureProviderFamily<List<GoalHabitMatch>, GoalHabitQuestion>
goalHabitMatchesProvider = FutureProvider.autoDispose
    .family<List<GoalHabitMatch>, GoalHabitQuestion>(
      (ref, asked) async =>
          await ref
              .watch(goalHabitProposalServiceProvider)
              ?.matches(
                asked.title,
                searchWords: asked.searchWords.split('\n'),
                habitId: asked.habitId,
              ) ??
          const [],
      name: 'goalHabitMatchesProvider',
    );
