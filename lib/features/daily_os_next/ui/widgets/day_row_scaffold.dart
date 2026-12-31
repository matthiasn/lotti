import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Figures for clock times and durations on the day page: tabular, so a
/// column of times lines up, without the slashed zero of the numeric-badge
/// set, so they read as the same digits as the prose around them.
const List<FontFeature> dayFigures = [FontFeature.tabularFigures()];

/// The one row grid every list on the day page uses — the agenda, its folded
/// run of finished items, "Today so far" and the activity entries — so their
/// times, marks and words start on the same vertical lines on every tab.
///
/// Left to right on the first line: the time column, right-aligned against a
/// `step2` gutter in low-emphasis caption [dayFigures]; a [leading] slot one
/// caption glyph wide for the row's mark (a category dot or a small glyph,
/// centred in it, so dots and glyphs share one centre line); a `step3` gap;
/// [child], the row's name; and an optional [trailing] — the row's figure
/// and chevron slot, a [DayRowTrailing]. The time column is as wide as the
/// widest time the device's clock writes ([timeColumnWidth]), so every row
/// on the page shares it and no width is spent on a fixed guess.
///
/// Every row keeps the time column, one without a time too, so all names on
/// the page start on one line. A row can put something else there: a short
/// figure as its [time], or a [timeMark].
///
/// [below] — the row's meta, reason or actions — starts under [child] and
/// runs under [trailing] too: only the first line gives up width to the
/// figure.
///
/// On a phone ([isStacked]) the columns would cost the words a third of the
/// row: there the mark, the time, "Now" and the trailing share a first line, and
/// the name and [below] get the full width under it. The figure of a row without
/// a time takes the time's place there.
///
/// Rows are at least [TapTargets.minimum] tall, inset by `cardPadding`
/// (`step4` on a phone), and a one-line row centres in that height. The time
/// and the mark centre on the first line of [child], whose line height is
/// [firstLine] (bodySmall unless given).
class DayRowScaffold extends StatelessWidget {
  const new({
    required this.time,
    required this.leading,
    required this.child,
    this.trailing,
    this.below,
    this.firstLine,
    this.timeOverline,
    this.timeMark,
    this.active = false,
    this.isNarrow = false,
    this.timeColor,
    super.key,
  });

  /// Of a row that stands out. Quiet unless said.
  final Color? timeColor;

  /// Whether the row is the one under way: a `step1` teal edge down its
  /// start, with "Now" ([timeOverline]) under its time — the same mark on
  /// the agenda and in "Today so far", so what is running reads alike on
  /// every tab.
  final bool active;

  /// Whether it is in a column beside what it leads to: with a phone's insets, and the
  /// time without AM and PM, for more of the words.
  final bool isNarrow;

  /// A word under the time (stacked: after it), in caption — a teal "Now" on the row
  /// under way — level with [below]'s first line rather than above it.
  final String? timeOverline;

  /// The row's time, already formatted ("9:00 AM", or empty).
  final String time;

  /// Stands in the time column in place of [time]: a due task's priority.
  final Widget? timeMark;

  /// The row's mark: a category dot, a check, a status glyph.
  final Widget leading;

  /// The row's first line: its name.
  final Widget child;

  /// The row's figure and chevron slot, at the end of the first line.
  final Widget? trailing;

  /// What follows the name, full width under it and the trailing column.
  final Widget? below;

  /// Unscaled line height of [child]'s first line; bodySmall by default.
  final double? firstLine;

  /// The width of the page's time column: the widest of a late-evening time
  /// in the device's clock ("10:55 PM" or "22:55") and the "Now" that sits
  /// under a running row's time, at the user's text size.
  static double timeColumnWidth(BuildContext context, {bool isNarrow = false}) {
    final tokens = context.designTokens;
    final scaler = MediaQuery.textScalerOf(context);
    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return [
      widthOf(
        _timeOf(
          context,
          formatClock(context, DateTime(2000, 1, 1, 22, 55)),
          isNarrow: isNarrow,
        ),
        _timeStyle(tokens),
      ),
      widthOf(
        context.messages.dailyOsNextAgendaNow,
        captionLabelStyle(tokens, color: tokens.colors.text.highEmphasis),
      ),
    ].reduce((a, b) => a > b ? a : b).ceilToDouble();
  }

  /// Whether the time stands over the words and not beside them: on a phone, and
  /// in a narrow list on a wide window once the text is large.
  static bool isStacked(BuildContext context, {bool isNarrow = false}) =>
      !isDesktopLayout(context) || (isNarrow && _isLarge(context));

  /// Whether text on a phone is so large that what shares a line elsewhere,
  /// as a heading and its sum, needs one each.
  static bool isCramped(BuildContext context) =>
      !isDesktopLayout(context) && _isLarge(context);

  static bool _isLarge(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > 1.3;

  /// Where a row's words start, from the row's inner edge: the time column,
  /// its gutter, the mark slot and the gap after it. The edge itself, stacked.
  static double wordsInset(BuildContext context) {
    if (isStacked(context)) return 0;
    final tokens = context.designTokens;
    return timeColumnWidth(context) +
        tokens.spacing.step2 +
        tokens.typography.size.caption +
        tokens.spacing.step3;
  }

  /// The horizontal inset of a row's content inside its card: `cardPadding`
  /// on a wide pane, `step4` on a phone.
  static double inset(BuildContext context) {
    final tokens = context.designTokens;
    return isDesktopLayout(context)
        ? tokens.spacing.cardPadding
        : tokens.spacing.step4;
  }

  static String _timeOf(
    BuildContext context,
    String time, {
    required bool isNarrow,
  }) => isNarrow ? withoutPeriods(context, time) : time;

  static TextStyle _timeStyle(DsTokens tokens) =>
      tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.lowEmphasis,
        fontFeatures: dayFigures,
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final scaler = MediaQuery.textScalerOf(context);
    final line = scaler.scale(
      firstLine ?? tokens.typography.lineHeight.bodySmall,
    );
    double centred(double height) =>
        ((line - height) / 2).clamp(0, double.infinity);
    final markSlot = tokens.typography.size.caption;
    final captionLine = scaler.scale(tokens.typography.lineHeight.caption);
    final trailing = this.trailing;
    final below = this.below;
    final stacked = isStacked(context, isNarrow: isNarrow);
    final timeColumn = timeColumnWidth(context, isNarrow: isNarrow);
    final timeText = Text(
      _timeOf(context, time, isNarrow: isNarrow),
      semanticsLabel: isNarrow ? time : null,
      // Stacked it has the line's width, and wraps rather than lose its end.
      textAlign: stacked ? TextAlign.start : TextAlign.end,
      maxLines: stacked ? null : 1,
      overflow: stacked ? null : TextOverflow.ellipsis,
      style: _timeStyle(tokens).copyWith(color: timeColor),
    );
    final overlineText = switch (timeOverline) {
      null => null,
      final overline => Text(
        overline,
        key: const Key('day_row_overline'),
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        // Under way, in the teal of the edge that marks the same row.
        style: captionLabelStyle(
          tokens,
          color: active
              ? tokens.colors.interactive.enabled
              : tokens.colors.text.mediumEmphasis,
        ),
      ),
    };
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: TapTargets.minimum),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? tokens.spacing.step4 : inset(context),
            vertical: tokens.spacing.step3,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: stacked
                ? _stacked(tokens, timeText, overlineText)
                : [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          key: const Key('day_row_time'),
                          width: timeColumn,
                          height: timeMark == null ? null : line,
                          alignment: timeMark == null
                              ? AlignmentDirectional.topEnd
                              : AlignmentDirectional.centerEnd,
                          padding: timeMark == null
                              ? EdgeInsets.only(top: centred(captionLine))
                              : null,
                          child: timeMark ?? timeText,
                        ),
                        SizedBox(width: tokens.spacing.step2),
                        Padding(
                          padding: EdgeInsets.only(top: centred(markSlot)),
                          child: SizedBox.square(
                            dimension: markSlot,
                            child: Center(child: leading),
                          ),
                        ),
                        SizedBox(width: tokens.spacing.step3),
                        Expanded(child: child),
                        if (trailing != null) ...[
                          SizedBox(width: tokens.spacing.step3),
                          Padding(
                            padding: EdgeInsets.only(top: centred(captionLine)),
                            child: trailing,
                          ),
                        ],
                      ],
                    ),
                    // The second line onwards: the overline beside what follows
                    // the name, so "Now" never pushes the row's meta down.
                    if (below != null || timeOverline != null)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: timeColumn,
                            child: overlineText == null
                                ? null
                                : Padding(
                                    // Level with the first line beneath the name.
                                    padding: EdgeInsets.only(
                                      top: below == null
                                          ? 0
                                          : tokens.spacing.step1,
                                    ),
                                    child: overlineText,
                                  ),
                          ),
                          SizedBox(
                            width:
                                tokens.spacing.step2 +
                                markSlot +
                                tokens.spacing.step3,
                          ),
                          Expanded(child: below ?? const SizedBox.shrink()),
                        ],
                      ),
                  ],
          ),
        ),
      ),
    );
    if (!active) return row;
    return Stack(
      children: [
        row,
        Positioned(
          key: const Key('day_row_active_edge'),
          left: 0,
          top: 0,
          bottom: 0,
          width: tokens.spacing.step1,
          child: ColoredBox(color: tokens.colors.interactive.enabled),
        ),
      ],
    );
  }

  /// What sorts the row first, then its words. A row with nothing but its mark
  /// and a chevron keeps them on the name's line.
  List<Widget> _stacked(DsTokens tokens, Widget timeText, Widget? overline) {
    var trailing = this.trailing;
    var lead = timeMark ?? (time.isEmpty ? null : timeText);
    if (trailing
        case DayRowTrailing(
          :final figure?,
          :final icon,
          :final progress,
          :final progressColor,
        )
        when lead == null) {
      lead = Text(figure, style: DayRowTrailing.figureStyle(tokens));
      trailing = DayRowTrailing(
        icon: icon,
        progress: progress,
        progressColor: progressColor,
      );
    }
    final heads =
        lead != null ||
        overline != null ||
        (trailing is DayRowTrailing && trailing.progress != null);
    final first = Row(
      children: [
        leading,
        SizedBox(width: tokens.spacing.step2),
        Expanded(
          child: heads
              ? Wrap(
                  spacing: tokens.spacing.step3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (lead != null)
                      KeyedSubtree(
                        key: const Key('day_row_time'),
                        child: lead,
                      ),
                    ?overline,
                  ],
                )
              : child,
        ),
        if (trailing != null) ...[
          SizedBox(width: tokens.spacing.step3),
          trailing,
        ],
      ],
    );
    return [first, if (heads) child, ?below];
  }
}

/// The end of a row's first line: its figure (a duration, in caption
/// [dayFigures]), a [progress] bar under it or in its place, and the chevron
/// slot every row keeps, filled when the row opens something. Every row on the
/// page ends this way, so every figure ends on one right edge.
class DayRowTrailing extends StatelessWidget {
  const new({
    this.figure,
    this.icon,
    this.progress,
    this.progressColor,
    super.key,
  });

  /// How much of the row's target or budget is reached, 0 to 1. The bar is
  /// one size on every row; the row says the same in words.
  final double? progress;

  /// The bar's fill, where it is not the bar's own.
  final Color? progressColor;

  /// The row's time, already formatted ("1h 30m"), or null for none.
  final String? figure;

  /// The chevron (or fold arrow) in the slot, or null to keep it empty.
  final IconData? icon;

  /// How a figure is written.
  static TextStyle figureStyle(DsTokens tokens) =>
      tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.mediumEmphasis,
        fontFeatures: dayFigures,
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final figure = this.figure;
    final icon = this.icon;
    // As large as the words it stands beside.
    final chevron = MediaQuery.textScalerOf(
      context,
    ).scale(tokens.typography.size.subtitle2);
    final bar = switch (progress) {
      null => null,
      final value => SizedBox(
        width: tokens.spacing.step10,
        child: DayProgressBar(value: value, color: progressColor),
      ),
    };
    final line = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (figure == null) ?bar,
        if (figure != null)
          Text(
            figure,
            style: figureStyle(tokens),
          ),
        SizedBox(width: tokens.spacing.step2),
        SizedBox(
          width: chevron,
          child: icon == null
              ? null
              : Icon(
                  icon,
                  size: chevron,
                  color: tokens.colors.text.lowEmphasis,
                ),
        ),
      ],
    );
    if (figure == null || bar == null) return line;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        line,
        Padding(
          padding: EdgeInsets.only(
            top: tokens.spacing.step2,
            right: tokens.spacing.step2 + chevron,
          ),
          child: bar,
        ),
      ],
    );
  }
}

/// The mark a row of work leads with: a `step2` dot in its category's
/// colour, named by its tooltip, to a pointer and to a screen reader. Every
/// list on the day page draws a category this way.
class DayCategoryDot extends StatelessWidget {
  const new({required this.colorHex, this.name, super.key});

  /// The category's colour; a malformed or missing one draws grey.
  final String colorHex;

  /// The category's name, for the tooltip; none when null.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final dot = SizedBox.square(
      dimension: MediaQuery.textScalerOf(
        context,
      ).scale(context.designTokens.spacing.step2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: categoryColorFromHex(colorHex),
          shape: BoxShape.circle,
        ),
      ),
    );
    final name = this.name;
    return name == null ? dot : Tooltip(message: name, child: dot);
  }
}

/// The Agenda's one bar: a thin line under words that already say the same,
/// so it says nothing to a screen reader.
class DayProgressBar extends StatelessWidget {
  const new({required this.value, this.color, super.key});

  /// 0 to 1; anything past an end is drawn as that end.
  final double value;

  /// The fill; the accent colour otherwise.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: tokens.spacing.step2,
        borderRadius: BorderRadius.circular(tokens.radii.xs),
        backgroundColor: tokens.colors.decorative.level01,
        color: color ?? tokens.colors.interactive.enabled,
      ),
    );
  }
}
