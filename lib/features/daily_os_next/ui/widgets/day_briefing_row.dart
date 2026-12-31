import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One task or goal of the day briefing, on the Agenda's own row grid: its
/// name, one [line] about it, and under both its [flag]. Each has a line to
/// itself and none is cut, so nothing is lost at a large text size. A tap goes where [onTap] does, or,
/// without one, unfolds the [details]: the briefing reads as a few lines and
/// not as a form.
class DayBriefingRow extends StatefulWidget {
  const new({
    required this.title,
    required this.leading,
    this.onTap,
    this.details = const [],
    this.time = '',
    this.timeMark,
    this.now = false,
    this.flag,
    this.line,
    this.done = false,
    super.key,
  });

  final String title;

  /// As [DayRowScaffold.time] and [DayRowScaffold.timeMark].
  final String time;
  final Widget? timeMark;
  final Widget leading;

  /// Whether it is under way, marked as on the Agenda.
  final bool now;

  /// What cannot wait for a tap, in its own ink.
  final ({String text, Color ink})? flag;

  /// The one sentence about it.
  final String? line;
  final bool done;

  /// Opens the page of what the row names.
  final VoidCallback? onTap;

  /// What a tap shows under the name, for a row without [onTap].
  final List<Widget> details;

  @override
  State<DayBriefingRow> createState() => _DayBriefingRowState();
}

class _DayBriefingRowState extends State<DayBriefingRow> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final line = widget.line;
    final flag = widget.flag;
    final below = [
      if (line != null) Text(line, style: caption),
      if (flag != null)
        Text(flag.text, style: caption.copyWith(color: flag.ink)),
    ];
    final onTap = widget.onTap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            expanded: onTap == null ? _open : null,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap ?? _toggle,
                child: DayRowScaffold(
                  time: widget.time,
                  timeMark: widget.timeMark,
                  leading: widget.leading,
                  active: widget.now,
                  timeOverline: widget.now
                      ? context.messages.dailyOsNextAgendaNow
                      : null,
                  trailing: DayRowTrailing(
                    icon: onTap != null
                        ? LottiIcons.chevronRight
                        : _open
                        ? LottiIcons.chevronUp
                        : LottiIcons.chevronDown,
                  ),
                  below: below.isEmpty
                      ? null
                      : Padding(
                          padding: EdgeInsets.only(top: tokens.spacing.step1),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: tokens.spacing.step1,
                            children: below,
                          ),
                        ),
                  child: Text(
                    widget.title,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      fontWeight: tokens.typography.weight.semiBold,
                      color: widget.done
                          ? tokens.colors.text.lowEmphasis
                          : tokens.colors.text.highEmphasis,
                      decoration: widget.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start:
                  DayRowScaffold.inset(context) +
                  DayRowScaffold.wordsInset(context),
              end: DayRowScaffold.inset(context),
              bottom: tokens.spacing.step3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.spacing.step2,
              children: widget.details,
            ),
          ),
      ],
    );
  }
}

/// What can be done with a [DayBriefingRow]: quiet buttons whose first label
/// starts where the text above it does.
class DayBriefingActions extends StatelessWidget {
  const new(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(-context.designTokens.spacing.step3, 0),
    child: Wrap(children: children),
  );
}
