import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/celebration/completion_celebration.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/unified/goal_reading_words.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/ui/habit_outcome_words.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The days before [now] a goal's habit may still be marked done for from
/// the top of its page, newest first: the [goalCheckInBackfillDays] a
/// check-in may be told late for.
List<DateTime> goalEarlierDays(DateTime now) =>
    goalCheckInDayChoices(now).skip(1).toList();

/// Opens the sheet that marks a goal's habit done for a day before today: a
/// sheet on a phone, a dialog on a wide window.
Future<void> showGoalEarlierDaysSheet({
  required BuildContext context,
  required String agentId,
}) => DsActionModal.show<void>(
  context: context,
  title: context.messages.goalEarlierDaysTitle,
  builder: (_) => GoalEarlierDaysSheet(agentId: agentId),
);

/// The goal's habits over the [goalEarlierDays], each day under its full
/// date so none is marked by mistake. An open day takes Mark done through
/// the write every other goal surface uses
/// ([GoalHabitCompletionService.markDoneIfOpen]), which leaves a day that
/// already has an outcome as it is. A day marked here turns into its check
/// in place, with the celebration a completed habit gets everywhere, and
/// can be taken back while the sheet is open.
class GoalEarlierDaysSheet extends ConsumerStatefulWidget {
  const new({required this.agentId, super.key});

  final String agentId;

  @override
  ConsumerState<GoalEarlierDaysSheet> createState() =>
      _GoalEarlierDaysSheetState();
}

class _GoalEarlierDaysSheetState extends ConsumerState<GoalEarlierDaysSheet> {
  /// The habit and day of each write under way.
  final _saving = <(String, DateTime)>{};

  /// What this sheet marked done: the only days it offers to take back.
  final _marked = <(String, DateTime)>{};

  Future<void> _write(
    (String, DateTime) key, {
    required bool done,
  }) async {
    if (!_saving.add(key)) return;
    setState(() {});
    final (habitId, day) = key;
    final saved = done
        ? await markGoalHabitDone(
                ref,
                agentId: widget.agentId,
                habitId: habitId,
                day: day,
              ) ==
              GoalHabitWriteResult.saved
        : await clearGoalHabitDay(
            ref,
            agentId: widget.agentId,
            habitId: habitId,
            day: day,
          );
    if (!mounted) return;
    setState(() {
      _saving.remove(key);
      if (saved) done ? _marked.add(key) : _marked.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final now = ref.watch(habitsNowProvider)();
    // Read with `.value`: the rows stay while the progress is read again
    // after each write.
    // A week of days, as the Goals page reads it: a habit's own window can
    // start after the days listed here (a calendar week, on a Monday).
    final habits =
        ref
            .watch(
              goalAgentProgressViewForSpanProvider(
                goalHomeProgressRequest(widget.agentId),
              ),
            )
            .value
            ?.habits ??
        const <GoalHabitProgressView>[];
    final lockdown = ref.watch(lockdownControllerProvider);
    final definitions = {
      for (final definition in ref.watch(
        habitsControllerProvider.select((state) => state.habitDefinitions),
      ))
        definition.id: definition,
    };
    final format = DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.cardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step3,
        children: [
          for (final day in goalEarlierDays(now)) ...[
            Text(
              format.format(day),
              style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
            for (final habit in habits)
              Row(
                key: ValueKey(
                  'goal-earlier-day-${habit.habitId}-${goalDayKey(day)}',
                ),
                spacing: tokens.spacing.step3,
                children: [
                  Expanded(
                    child: Text(
                      habit.name,
                      style: tokens.typography.styles.body.bodyMedium.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                  ),
                  switch (habit.days
                      .where((entry) => entry.day == GoalWindow.dayUtc(day))
                      .firstOrNull
                      ?.habitCompletionType) {
                    HabitCompletionType.success => Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: tokens.spacing.step2,
                      children: [
                        if (_marked.contains((habit.habitId, day)))
                          DesignSystemButton(
                            label: messages.designSystemUndoLabel,
                            semanticsLabel:
                                '${messages.designSystemUndoLabel}: '
                                '${habit.name}, ${format.format(day)}',
                            variant: DesignSystemButtonVariant.tertiary,
                            size: DesignSystemButtonSize.dense,
                            isLoading: _saving.contains((habit.habitId, day)),
                            onPressed: () =>
                                _write((habit.habitId, day), done: false),
                          ),
                        // Announced, and celebrated, when a day turns done
                        // under the user's own tap.
                        Semantics(
                          liveRegion: true,
                          label: messages.goalEarlierDayMarked(
                            format.format(day),
                          ),
                          child: CompletionCelebration(
                            completed: _marked.contains((habit.habitId, day)),
                            child: Icon(
                              LottiIcons.confirmCircled,
                              size: IconSizes.s,
                              color: tokens.colors.alert.success.defaultColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    final outcome? when outcome != HabitCompletionType.open =>
                      Text(
                        habitOutcomeLabel(
                          messages,
                          outcome,
                          isMedicine: habit.isMedicine,
                        ),
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    _ => DesignSystemButton(
                      label: goalCheckOffLabel(messages, habit),
                      semanticsLabel:
                          '${goalCheckOffLabel(messages, habit)}: '
                          '${habit.name}, ${format.format(day)}',
                      variant: DesignSystemButtonVariant.secondary,
                      size: DesignSystemButtonSize.dense,
                      leadingIcon: LottiIcons.confirm,
                      isLoading: _saving.contains((habit.habitId, day)),
                      // A day the habit was not kept on yet, or is locked
                      // away from, offers no write the service would refuse.
                      onPressed: switch (definitions[habit.habitId]) {
                        final definition?
                            when lockdown.allows(definition.categoryId) &&
                                GoalHabitCompletionService.isRecordableDay(
                                  definition,
                                  day: day,
                                  now: now,
                                ) =>
                          () => _write((habit.habitId, day), done: true),
                        _ => null,
                      },
                    ),
                  },
                ],
              ),
          ],
        ],
      ),
    );
  }
}
