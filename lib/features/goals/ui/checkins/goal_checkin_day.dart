import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_checkin_confirmation.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Asks which day a spoken check-in is about: the day it was made, or one of
/// the [goalCheckInBackfillDays] before it, each by its full date so none is
/// picked by mistake. Resolves to the chosen day, or null when the user
/// backed out.
Future<DateTime?> showGoalCheckInDayPicker({
  required BuildContext context,
  required GoalAudioCheckIn checkIn,
}) {
  final messages = context.messages;
  final format = DateFormat.MMMMEEEEd(
    Localizations.localeOf(context).toLanguageTag(),
  );
  final choices = goalCheckInDayChoices(checkIn.at);
  return DsActionModal.show<DateTime>(
    context: context,
    title: messages.goalCheckInDayTitle,
    builder: (sheetContext) => DsActionModalList(
      children: [
        for (final day in choices)
          DsActionRow(
            key: ValueKey('goal-checkin-day-pick-${day.toIso8601String()}'),
            icon: day == checkIn.day ? LottiIcons.confirm : LottiIcons.calendar,
            tone: day == checkIn.day
                ? DsActionRowTone.accent
                : DsActionRowTone.neutral,
            title: format.format(day),
            subtitle: day == choices.first
                ? messages.goalCheckInDayRecorded
                : null,
            onTap: () => Navigator.of(sheetContext).pop(day),
          ),
      ],
    ),
  );
}

/// Asks which day of the panel's [week] the recording [checkIn] is about.
/// Each day wears its mark, so a day that already has a check-in is seen
/// before it is picked; picking one adds to it.
Future<DateTime?> showGoalPanelDayPicker({
  required BuildContext context,
  required List<GoalCheckInDay> week,
  required GoalAudioCheckIn checkIn,
}) {
  final messages = context.messages;
  return DsActionModal.show<DateTime>(
    context: context,
    title: messages.goalCheckInDayTitle,
    builder: (sheetContext) {
      final tokens = sheetContext.designTokens;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.step3,
        children: [
          Text(
            isUnconfirmedCheckIn(checkIn.audio)
                ? messages.goalPanelMoveWaiting
                : messages.goalPanelMoveCounted,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
          for (final day in week.reversed)
            _DayChoice(
              key: ValueKey('goal-panel-pick-${day.day.toIso8601String()}'),
              day: day,
              title: goalPanelDayTitle(sheetContext, day.day, week.last.day),
              here: day.day == checkIn.day,
              onTap: () => Navigator.of(sheetContext).pop(day.day),
            ),
        ],
      );
    },
  );
}

class _DayChoice extends StatelessWidget {
  const new({
    required this.day,
    required this.title,
    required this.here,
    required this.onTap,
    super.key,
  });

  final GoalCheckInDay day;
  final String title;

  /// Whether the recording is filed under this day now.
  final bool here;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final mark = goalCheckInMarkOf(day);
    final caption = here
        ? messages.goalPanelHereNow
        : mark == GoalCheckInMark.none
        ? messages.goalPanelNothingYet
        : null;
    return Semantics(
      button: true,
      selected: here,
      onTap: onTap,
      excludeSemantics: true,
      label: [
        title,
        caption ?? goalCheckInMarkWords(messages, mark),
      ].join(', '),
      child: DsQuietInk(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radii.m),
        focusRing: true,
        builder: (context, highlighted) => DecoratedBox(
          decoration: BoxDecoration(
            color: here
                ? tokens.colors.surface.selected
                : highlighted
                ? tokens.colors.surface.hover
                : null,
            borderRadius: BorderRadius.circular(tokens.radii.m),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: TapTargets.minimum),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.step4,
                vertical: tokens.spacing.step2,
              ),
              child: Row(
                spacing: tokens.spacing.step4,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: tokens.typography.styles.body.bodyMedium
                              .copyWith(
                                color: tokens.colors.text.highEmphasis,
                              ),
                        ),
                        if (caption != null)
                          Text(
                            caption,
                            style: tokens.typography.styles.others.caption
                                .copyWith(
                                  color: tokens.colors.text.mediumEmphasis,
                                ),
                          ),
                      ],
                    ),
                  ),
                  GoalCheckInMarkIcon(mark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether a day keeps its count [without] that check-in, because another one
/// counts for it. Over everything said, not the panel's week: a check-in from
/// before it can be moved too.
bool Function(DateTime day) goalDayKeeps(
  WidgetRef ref, {
  required String agentId,
  required GoalAudioCheckIn without,
}) {
  final others = [
    for (final entry in ref.read(goalCheckInEntriesProvider(agentId)))
      if (entry.meta.id != without.id) ?goalCheckInFrom(entry),
  ];
  return (day) => others.any((it) => goalDayKey(it.day) == goalDayKey(day));
}

/// Files [checkIn], a recording for a goal with the check-in panel, under
/// [day], and takes what the goal counts along when it was confirmed.
/// Answers whether it is there now.
Future<bool> moveGoalCheckIn(
  WidgetRef ref, {
  required String agentId,
  required GoalAudioCheckIn checkIn,
  required DateTime day,
}) async {
  final journal = ref.read(goalJournalProvider(agentId));
  if (journal == null) return false;
  // Read before the write: the move takes the row this was tapped on away,
  // and its ref with it.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final saved = await ref
      .read(goalCheckInConfirmationServiceProvider)
      .move(
        agentId: agentId,
        journal: journal,
        checkIn: checkIn,
        day: day,
        dayKeeps: goalDayKeeps(ref, agentId: agentId, without: checkIn),
      );
  container
    ..invalidate(goalAgentProgressViewProvider(agentId))
    ..invalidate(goalAgentProgressViewForSpanProvider);
  return saved;
}

/// Asks for a recording's words again.
Future<void> retryGoalTranscription(WidgetRef ref, String entryId) => ref.read(
  triggerSkillProvider((
    entityId: entryId,
    skillId: skillTranscribeContextId,
    linkedTaskId: null,
    referenceImages: null,
    overrideModelId: null,
    geminiThinkingMode: null,
  )).future,
);

/// The control on a spoken check-in's row that files it under the day it is
/// about. A recording made a day or two late is still that day's check-in;
/// when it was made stays on the row.
class GoalCheckInDayAction extends ConsumerWidget {
  const new({
    required this.agentId,
    required this.checkIn,
    this.pickDay = showGoalCheckInDayPicker,
    super.key,
  });

  /// The agent coaching the goal.
  final String agentId;
  final GoalAudioCheckIn checkIn;

  /// The picker, defaulted to the real one.
  final Future<DateTime?> Function({
    required BuildContext context,
    required GoalAudioCheckIn checkIn,
  })
  pickDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DesignSystemButton(
    key: ValueKey('goal-checkin-day-${checkIn.id}'),
    label: context.messages.goalCheckInDayAction,
    leadingIcon: LottiIcons.calendarEdit,
    // The caption tier of the row's Play audio beside it: the words stay
    // the loudest thing in the row.
    variant: DesignSystemButtonVariant.tertiary,
    size: DesignSystemButtonSize.dense,
    semanticsLabel: context.messages.goalCheckInDayChange,
    onPressed: () async {
      final week = ref.read(goalCheckInDaysProvider(agentId))?.week;
      if (week != null) return _changeOnPanel(context, ref, week);
      // Read before the picker: the coach filing this recording while the
      // picker is open moves the row to another day and disposes this ref.
      final journal = ref.read(journalRepositoryProvider);
      final day = await pickDay(context: context, checkIn: checkIn);
      if (day == null) return;
      // Both asked of the entry as stored, inside the write: this row was
      // read before the picker opened, and a day or a recording time may
      // have synced in since. Filed under the pick already, nothing is
      // written and nothing failed. The day it was made, chosen for a
      // recording nobody filed, is stored: a day the user chose is not one
      // the coach files again.
      var filedThere = false;
      final stored = await journal.setAudioReferencedDay(
        checkIn.id,
        day,
        onlyIf: (stored) {
          final filed = stored.data.referencedDay;
          filedThere = filed != null && goalDayKey(filed) == goalDayKey(day);
          return !filedThere &&
              goalCheckInDayChoices(stored.meta.dateFrom).contains(day);
        },
      );
      if (stored || filedThere || !context.mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.saveFailedRetry,
        replaceCurrent: true,
      );
    },
  );

  /// A goal with the check-in panel offers the panel's days, and what it
  /// counts moves with the recording.
  Future<void> _changeOnPanel(
    BuildContext context,
    WidgetRef ref,
    List<GoalCheckInDay> week,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = context.messages.saveFailedRetry;
    final day = await showGoalPanelDayPicker(
      context: context,
      week: week,
      checkIn: checkIn,
    );
    // Its own day included: another may have synced in while it was open.
    if (day == null || !context.mounted) return;
    var saved = false;
    try {
      saved = await moveGoalCheckIn(
        ref,
        agentId: agentId,
        checkIn: checkIn,
        day: day,
      );
    } on Object {
      saved = false;
    }
    if (saved) return;
    messenger?.showDesignSystemToast(
      tone: DesignSystemToastTone.error,
      title: failed,
      replaceCurrent: true,
    );
  }
}
