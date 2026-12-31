import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What the goal page's create menu can add, in the order it offers them:
/// what was done first, then what the goal is made of.
enum GoalCreateChoice {
  /// Another recording for the day the check-in panel shows.
  recordAnother,
  logToday,
  earlierDay,
  reflectToday,
  photos,
  pastePhoto,
  nextStep,
  promise,
  writeAbout,
  speakAbout,
}

/// The goal page's create menu — the bar's **+**: everything that can be
/// added to a goal besides a check-in, which has buttons of its own on the
/// bar, each row a full phrase so none has to be decoded. The page's cards
/// carry no add buttons, so this is the one place to look. A sheet on a
/// phone and a dialog on a wide window, like the person page's and the app's
/// other action menus.
///
/// [offered] leaves out what the goal cannot take now: a day to judge, a
/// habit to tick off, a second promise. [recordAnotherLabel] names the day
/// [GoalCreateChoice.recordAnother] is for.
///
/// Returns the choice, or null when the menu was dismissed; the page runs
/// the flow once the menu is gone, so no sheet ever stacks on this one.
Future<GoalCreateChoice?> showGoalCreateMenu({
  required BuildContext context,
  required Set<GoalCreateChoice> offered,
  String? recordAnotherLabel,
}) {
  final messages = context.messages;
  return DsActionModal.show<GoalCreateChoice>(
    context: context,
    title: messages.goalAddMenuTitle,
    builder: (sheetContext) => DsActionModalList(
      children: [
        for (final choice in GoalCreateChoice.values)
          if (offered.contains(choice))
            DsActionRow(
              key: ValueKey('goal-create-${choice.name}'),
              icon: switch (choice) {
                GoalCreateChoice.recordAnother => LottiIcons.mic,
                GoalCreateChoice.logToday => LottiIcons.confirmCircled,
                GoalCreateChoice.earlierDay => LottiIcons.calendar,
                GoalCreateChoice.reflectToday => LottiIcons.note,
                GoalCreateChoice.photos => LottiIcons.addPhoto,
                GoalCreateChoice.pastePhoto => LottiIcons.copy,
                GoalCreateChoice.nextStep => LottiIcons.addCircled,
                GoalCreateChoice.promise => LottiIcons.favorite,
                GoalCreateChoice.writeAbout => LottiIcons.edit,
                GoalCreateChoice.speakAbout => LottiIcons.mic,
              },
              title: switch (choice) {
                GoalCreateChoice.recordAnother => recordAnotherLabel ?? '',
                GoalCreateChoice.logToday => messages.goalLogTodayTitle,
                GoalCreateChoice.earlierDay => messages.goalEarlierDayAction,
                GoalCreateChoice.reflectToday =>
                  messages.goalAssessmentReflectToday,
                GoalCreateChoice.photos => messages.relationshipAddPhotos,
                GoalCreateChoice.pastePhoto =>
                  messages.addActionAddImageFromClipboard,
                GoalCreateChoice.nextStep => messages.goalNextStepAdd,
                GoalCreateChoice.promise => messages.goalPromiseAdd,
                GoalCreateChoice.writeAbout => messages.goalCharterAdd,
                GoalCreateChoice.speakAbout => messages.goalCharterRecord,
              },
              onTap: () => Navigator.of(sheetContext).pop(choice),
            ),
      ],
    ),
  );
}
