import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What is already done in a group, folded into one row: the check, "N items
/// done" and a chevron that unfolds them in place. The agenda's plan, its due
/// tasks and its goals fold their finished part this way, so a morning look
/// leads with what is left rather than with what is behind.
class DayDoneFoldRow extends StatelessWidget {
  const new({
    required this.count,
    required this.expanded,
    required this.onToggle,
    this.time = '',
    super.key,
  });

  /// How many finished items the row stands for.
  final int count;

  /// Whether the finished items are shown under it.
  final bool expanded;

  final VoidCallback onToggle;

  /// The row's time column: the first finished item's start on the plan,
  /// empty where the items have no time.
  final String time;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Semantics(
      button: true,
      expanded: expanded,
      label: expanded
          ? messages.dailyOsNextAgendaHideDone
          : messages.dailyOsNextAgendaShowDone,
      excludeSemantics: true,
      onTap: onToggle,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onToggle,
          child: DayRowScaffold(
            time: time,
            leading: Icon(
              LottiIcons.confirm,
              size: tokens.typography.size.caption,
              color: tokens.colors.text.mediumEmphasis,
            ),
            trailing: DayRowTrailing(
              icon: expanded ? LottiIcons.chevronUp : LottiIcons.chevronDown,
            ),
            child: Text(
              messages.dailyOsNextAgendaDoneRun(count),
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A group of the agenda that splits into what is left and what is done: a
/// [DaySectionHeader] named [label], summed "N of M done", over one card of
/// [open] rows and then the [done] ones, folded by default into one
/// [DayDoneFoldRow]. The fold is this widget's state, so a reload keeps it as
/// the user left it. With [leftOnly] the done ones are not there at all, and
/// the sum says how many are left. Renders nothing when no row is to show.
class DayOpenDoneGroup extends StatefulWidget {
  const new({
    required this.label,
    required this.open,
    required this.done,
    this.leftOnly = false,
    super.key,
  });

  final String label;

  /// What is still to do, in the order to show.
  final List<Widget> open;

  /// What is done, in the order to show once unfolded.
  final List<Widget> done;

  /// Whether only what is still to do is shown.
  final bool leftOnly;

  @override
  State<DayOpenDoneGroup> createState() => _DayOpenDoneGroupState();
}

class _DayOpenDoneGroupState extends State<DayOpenDoneGroup> {
  bool _showDone = false;

  @override
  Widget build(BuildContext context) {
    final open = widget.open;
    final done = widget.leftOnly ? const <Widget>[] : widget.done;
    if (open.isEmpty && done.isEmpty) return const SizedBox.shrink();
    final total = open.length + widget.done.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: context.designTokens.spacing.sectionGap),
        DaySectionHeader(
          label: widget.label,
          summary: widget.leftOnly
              ? context.messages.dailyOsNextAgendaLeftOf(open.length, total)
              : context.messages.dailyOsNextAgendaDoneOf(done.length, total),
        ),
        DsRowsCard(
          rows: [
            ...open,
            if (done.isNotEmpty)
              DayDoneFoldRow(
                key: const ValueKey('daily_os_agenda_done_fold'),
                count: done.length,
                expanded: _showDone,
                onToggle: () => setState(() => _showDone = !_showDone),
              ),
            if (_showDone) ...done,
          ],
        ),
      ],
    );
  }
}
