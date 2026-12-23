import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Under a habit the coach proposes: whether the user has it already, the
/// words its past days were read from, and the way to check and change it.
class GoalHabitProposalDetails extends ConsumerWidget {
  const new({required this.habit, required this.onReview, super.key});

  final GoalHabitProposal habit;

  /// Opens the habit's sheet; null while other rows are being decided.
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final matches =
        ref.watch(goalHabitMatchesProvider(goalHabitQuestion(habit))).value ??
        const <GoalHabitMatch>[];
    final lines = [
      if (goalHabitNeedsChoice(matches) && habit.habitId == null)
        messages.goalHabitMayBe(matches.first.habit.name)
      else if (matches.isNotEmpty)
        messages.goalHabitExisting,
      if (habit.daysSaid.isNotEmpty) messages.goalHabitDaysSaid(habit.daysSaid),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          Text(
            line,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        DesignSystemButton(
          key: const ValueKey('goal-habit-review'),
          label: messages.goalHabitReview,
          variant: DesignSystemButtonVariant.tertiary,
          onPressed: onReview,
        ),
      ],
    );
  }
}
