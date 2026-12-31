import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/ds_dashed_border.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How a day stands on the check-in panel, as one round mark.
enum GoalCheckInMark {
  none,
  counted,
  waiting,

  /// Counted, with another recording still to confirm.
  countedWaiting,
  recording,
  paused,
}

/// The mark [day] wears while no take runs for it.
GoalCheckInMark goalCheckInMarkOf(GoalCheckInDay day) =>
    switch ((day.counted, day.waiting.isNotEmpty)) {
      (true, true) => GoalCheckInMark.countedWaiting,
      (true, false) => GoalCheckInMark.counted,
      (false, true) => GoalCheckInMark.waiting,
      (false, false) => GoalCheckInMark.none,
    };

/// How [mark] is said.
String goalCheckInMarkWords(AppLocalizations messages, GoalCheckInMark mark) =>
    switch (mark) {
      GoalCheckInMark.none => messages.goalPanelNothingYet,
      GoalCheckInMark.counted => messages.goalPanelCounted,
      GoalCheckInMark.waiting => messages.goalPanelSavedConfirm,
      GoalCheckInMark.countedWaiting =>
        '${messages.goalPanelCounted}, ${messages.goalPanelSavedConfirm}',
      GoalCheckInMark.recording => messages.checkInStatusRecording,
      GoalCheckInMark.paused => messages.checkInStatusPaused,
    };

/// `today`, `yesterday` or `other`: how the panel's labels name [day].
String goalPanelDayWord(DateTime day, DateTime today) => day == today
    ? 'today'
    : day == DateTime(today.year, today.month, today.day - 1)
    ? 'yesterday'
    : 'other';

/// How the panel's labels name any other [day]: its weekday, or its date once
/// it is before the week the panel shows.
String goalPanelWeekday(BuildContext context, DateTime day, DateTime today) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final first = DateTime(
    today.year,
    today.month,
    today.day - goalCheckInPanelBack,
  );
  return (day.isBefore(first)
          ? DateFormat.MMMMd(locale)
          : DateFormat.EEEE(locale))
      .format(day);
}

/// [day] as the panel's heading: "Yesterday, August 15", else the weekday
/// with the date.
String goalPanelDayTitle(BuildContext context, DateTime day, DateTime today) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final date = DateFormat.MMMMd(locale).format(day);
  return switch (goalPanelDayWord(day, today)) {
    'today' => '${context.messages.timelineDayToday}, $date',
    'yesterday' => '${context.messages.timelineDayYesterday}, $date',
    _ => DateFormat.MMMMEEEEd(locale).format(day),
  };
}

/// The round mark for how a day stands: a tick, an empty ring, the
/// microphone in a dashed ring of a recording waiting to be confirmed, or the
/// take running for it. It grows with the text up to the large-text layout,
/// where a seventh of a phone has no more room.
class GoalCheckInMarkIcon extends StatelessWidget {
  const new(this.mark, {this.base = IconSizes.l, super.key});

  final GoalCheckInMark mark;

  /// The width and height at the default text size.
  final double base;

  /// The mark's width and height at the reader's text size.
  static double sizeOf(BuildContext context) => IconSizes.l * _scaleOf(context);

  static double _scaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1).clamp(1, TextScales.large);

  @override
  Widget build(BuildContext context) {
    final colors = context.designTokens.colors;
    final size = base * _scaleOf(context);
    final glyph = IconSizes.xs * _scaleOf(context);
    Widget disc(Color fill, IconData icon, Color ink) => DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
      child: Icon(icon, size: glyph, color: ink),
    );
    Widget dashed(IconData icon, Color ink) => DsDashedBorder(
      color: colors.alert.warning.defaultColor,
      radius: size / 2,
      strokeWidth: BorderWidths.emphasis,
      child: Icon(icon, size: glyph, color: ink),
    );
    return SizedBox.square(
      dimension: size,
      child: switch (mark) {
        GoalCheckInMark.none => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.text.mediumEmphasis,
              width: BorderWidths.emphasis,
            ),
          ),
        ),
        GoalCheckInMark.counted => disc(
          colors.interactive.enabled,
          LottiIcons.confirm,
          colors.text.onInteractiveAlert,
        ),
        GoalCheckInMark.waiting => dashed(
          LottiIcons.mic,
          colors.alert.warning.defaultColor,
        ),
        GoalCheckInMark.countedWaiting => dashed(
          LottiIcons.confirm,
          colors.interactive.enabled,
        ),
        GoalCheckInMark.recording => disc(
          colors.alert.error.defaultColor,
          LottiIcons.mic,
          colors.text.onInteractiveAlert,
        ),
        GoalCheckInMark.paused => disc(
          colors.text.highEmphasis,
          LottiIcons.pause,
          colors.background.level01,
        ),
      },
    );
  }
}

/// The panel's week: seven days to tap, each with its weekday, its date and
/// how it stands. The chosen day is filled and outlined; while a take runs
/// its day is red, or neutral once paused, and the other days step back.
class GoalCheckInWeekStrip extends StatelessWidget {
  const new({
    required this.panel,
    required this.paused,
    required this.onSelected,
    super.key,
  });

  final GoalCheckInPanel panel;

  /// Whether the running take is paused.
  final bool paused;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final recording = panel.stage == GoalCheckInStage.recording;
    return Row(
      children: [
        for (final day in panel.week)
          Expanded(
            child: _Day(
              key: ValueKey('goal-panel-day-${day.day.toIso8601String()}'),
              day: day.day,
              isToday: day == panel.today,
              selected: day.day == panel.selected.day,
              mark: recording && day.day == panel.selected.day
                  ? (paused
                        ? GoalCheckInMark.paused
                        : GoalCheckInMark.recording)
                  : goalCheckInMarkOf(day),
              dimmed: recording,
              onTap: () => onSelected(day.day),
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const new({
    required this.day,
    required this.isToday,
    required this.selected,
    required this.mark,
    required this.dimmed,
    required this.onTap,
    super.key,
  });

  final DateTime day;
  final bool isToday;
  final bool selected;
  final GoalCheckInMark mark;

  /// Whether a take runs, which fades the marks of the days it is not for.
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final messages = context.messages;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final accent = switch (mark) {
      GoalCheckInMark.recording => colors.alert.error.defaultColor,
      GoalCheckInMark.paused => colors.text.highEmphasis,
      _ => colors.interactive.enabled,
    };
    final caption = tokens.typography.styles.others.caption;
    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      label: [
        DateFormat.MMMMEEEEd(locale).format(day),
        goalCheckInMarkWords(messages, mark),
      ].join(', '),
      child: DsQuietInk(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radii.m),
        focusRing: true,
        builder: (context, highlighted) => DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: SurfaceAlphas.washChip)
                : null,
            borderRadius: BorderRadius.circular(tokens.radii.m),
            border: Border.all(
              width: BorderWidths.emphasis,
              color: selected
                  ? accent
                  : highlighted
                  ? colors.decorative.level02
                  : Colors.transparent,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: tokens.spacing.step1,
              children: [
                // A seventh of a phone is narrow at large text: the weekday
                // shrinks to its tile rather than being cut.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat.E(locale).format(day),
                    style: caption.copyWith(
                      color: selected
                          ? colors.text.highEmphasis
                          : colors.text.mediumEmphasis,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat.d(locale).format(day),
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: isToday
                          ? colors.interactive.enabled
                          : colors.text.highEmphasis,
                    ),
                  ),
                ),
                Opacity(
                  opacity: dimmed && !selected ? SurfaceAlphas.muted : 1,
                  child: GoalCheckInMarkIcon(mark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
