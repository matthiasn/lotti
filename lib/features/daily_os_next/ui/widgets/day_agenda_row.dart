import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/editable_title.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One item of the Agenda, as a row on the agenda's one card.
///
/// Left to right: a time column (the item's first block's start, or a dash
/// when it has none), the category as a small dot and the name — a linked
/// item's task's own — on the page's shared [DayRowScaffold]. Nothing shares
/// the name's line, which a large text size would leave no room for it. Under it,
/// when there is something to say: the task's own one-liner, in full, then one
/// line of the time planned and what stands out — *Focus*, an event's status,
/// *Overdue* in error ink. What the planner thought when it placed the item is
/// not told here.
///
/// - **In progress**: "Now" under its time and a `step1` teal edge down the
///   row.
/// - **Done**: the title struck through in low-emphasis ink, no one-liner,
///   and the check, in the time's ink, in place of the category dot.
/// - **Linked** rows end in a chevron and open the task or event ([onTap]);
///   an event's status takes the category dot's place and stands under its one-liner;
///   standalone rows are the unmarked default and, given [onRename], their
///   title is click-to-edit.
class DayAgendaRow extends StatelessWidget {
  const new({
    required this.item,
    this.start,
    this.plannedMinutes,
    this.displayTitle,
    this.eventStatus,
    this.oneLiner,
    this.onTap,
    this.onRename,
    this.focus = false,
    this.untouched = false,
    super.key,
  });

  final AgendaItem item;

  /// Whether the item's task is the day's focus: "Focus" leads its meta
  /// line, the one place the agenda says so.
  final bool focus;

  /// Whether the item's time went by with no time recorded on its task
  /// (`dayMissedWorkProvider`): the row says so, and only that.
  final bool untouched;

  /// When the item's first block starts; null when it has no block.
  final DateTime? start;

  /// The time today's plan gives the item — its blocks' length. Shown in
  /// place of the task's whole estimate, which can run past today.
  final int? plannedMinutes;

  /// The linked task's live title: the row's title when it differs from the
  /// item's own, which is then not shown — so the row and the
  /// task's block on the timeline go by one name.
  final String? displayTitle;

  /// Where the linked event stands, for an item that holds time for one.
  final EventStatus? eventStatus;

  /// The linked task's own one-liner, as at the head of its page.
  final String? oneLiner;

  /// Opens the backing task or event.
  final VoidCallback? onTap;

  /// Renames a standalone item; ignored for linked items, whose title belongs
  /// to the task or event.
  final ValueChanged<String>? onRename;

  bool get _isLinked => item.linkedId != null;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final eventStatus = this.eventStatus;
    final done = item.state == AgendaItemState.done;
    final inProgress = item.state == AgendaItemState.inProgress;
    final overdue = item.state == AgendaItemState.overdue;
    final caption = tokens.typography.styles.others.caption;
    // A finished item no longer needs it.
    final oneLiner = done ? null : this.oneLiner;
    // A linked row leads with its task's own name, the one its block on
    // the timeline wears.
    final primaryTitle = _isLinked ? displayTitle ?? item.title : item.title;
    final status = eventStatus?.localizedLabel(context);

    // The item's name in the weight its timeline block uses, so the two
    // read as one thing and the name stands apart from its caption meta.
    final titleStyle = tokens.typography.styles.body.bodySmall.copyWith(
      fontWeight: tokens.typography.weight.semiBold,
      color: done
          ? tokens.colors.text.lowEmphasis
          : tokens.colors.text.highEmphasis,
      decoration: done ? TextDecoration.lineThrough : null,
    );
    final onRename = this.onRename;
    final title = !_isLinked && onRename != null && !done
        ? EditableTitle(
            value: item.title,
            onSubmitted: onRename,
            style: titleStyle,
          )
        : Text(
            primaryTitle,
            style: titleStyle,
          );

    // Under the name, which shares its line with nothing: the one-liner, then
    // one line of the planned time and what stands out.
    final estimate = plannedMinutes ?? item.totalEstimateMinutes;
    final start = this.start;
    final clock = start == null ? '—' : formatClock(context, start);
    // On a phone the first line has room for how long, too.
    final stacked = DayRowScaffold.isStacked(context);
    final beside = estimate != null && stacked;
    // And for the one mark that is a word: "Now", else "Focus".
    final leadsFocus = focus && stacked && !inProgress;
    final marks = [
      if (estimate != null && !beside)
        TextSpan(
          text: formatMinutesCompact(estimate),
          style: caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
            fontFeatures: dayFigures,
          ),
        ),
      if (focus && !leadsFocus) dayFocusLabel(context),
      if (status != null) TextSpan(text: status),
      if (untouched)
        TextSpan(
          text: messages.dailyOsNextAgendaStateUntouched,
          style: caption.copyWith(color: tokens.colors.alert.warning.ink),
        ),
      if (overdue)
        TextSpan(
          text: messages.dailyOsNextAgendaStateOverdue,
          style: caption.copyWith(color: tokens.colors.alert.error.ink),
        ),
    ];
    final below = oneLiner == null && marks.isEmpty
        ? null
        : Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.spacing.step1,
              children: [
                if (oneLiner != null)
                  Text(
                    oneLiner,
                    style: caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                if (marks.isNotEmpty)
                  Text.rich(
                    TextSpan(
                      children: [
                        for (final (index, mark) in marks.indexed) ...[
                          if (index > 0) const TextSpan(text: ' · '),
                          mark,
                        ],
                      ],
                    ),
                    style: caption.copyWith(
                      color: tokens.colors.text.lowEmphasis,
                    ),
                  ),
              ],
            ),
          );

    final row = DayRowScaffold(
      time: beside ? '$clock · ${formatMinutesCompact(estimate)}' : clock,
      timeOverline: inProgress
          ? messages.dailyOsNextAgendaNow
          : leadsFocus
          ? messages.dailyOsNextAgendaFocus
          : null,
      active: inProgress,
      // The check in the time's own ink: green would read as a category.
      leading: done
          ? Icon(
              LottiIcons.confirm,
              size: tokens.typography.size.caption,
              color: tokens.colors.text.mediumEmphasis,
            )
          : eventStatus != null
          ? Icon(
              eventStatus.icon,
              size: tokens.typography.size.caption,
              color: eventStatus.colorForBrightness(
                Theme.of(context).brightness,
              ),
            )
          : DayCategoryDot(
              key: const Key('daily_os_agenda_row_dot'),
              colorHex: item.category.colorHex,
              name: item.category.name,
            ),
      trailing: _isLinked
          ? const DayRowTrailing(icon: LottiIcons.chevronRight)
          : null,
      below: below,
      child: title,
    );

    final tap = onTap;
    return tap == null
        ? row
        : Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: tap, child: row),
          );
  }
}

/// "Focus" on the meta line of the row whose task is the day's focus, in
/// semibold: a mark, but a quieter one than the teal "Now".
TextSpan dayFocusLabel(BuildContext context) {
  final tokens = context.designTokens;
  return TextSpan(
    text: context.messages.dailyOsNextAgendaFocus,
    style: tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
      fontWeight: tokens.typography.weight.semiBold,
    ),
  );
}
