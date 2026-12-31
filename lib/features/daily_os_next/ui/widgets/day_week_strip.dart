import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:material_ui/material_ui.dart';

/// The seven days of [selected]'s week, as the day page's primary day
/// control.
///
/// The week starts on the device region's first day
/// ([firstDayOfWeekIndexProvider], as the sidebar calendar does), and on the
/// locale's ([MaterialLocalizations.firstDayOfWeekIndex]) until that has
/// resolved. Each cell is the weekday's short name over the day number, its
/// initial where large text leaves no room for the name; the selected day is a
/// `surface.selected` rounded rectangle, a little narrower than its cell, and
/// today — when it is not the selected day — has a number as strong as the
/// selected one's, over a small teal dot.
///
/// A tap selects a day. A swipe pulls the next week in under the finger, with
/// the weekday it will land on already highlighted, and selects that day once
/// it settles; with [showWeekChevrons] two chevrons after the last day do the
/// same for a mouse. Days with a plan show nothing extra: the strip is
/// navigation, not a heat-map.
///
/// Presentation only: the host owns the selected day.
class DayWeekStrip extends ConsumerStatefulWidget {
  const new({
    required this.selected,
    required this.today,
    required this.onSelect,
    this.showWeekChevrons = false,
    super.key,
  });

  /// The day the page shows. Only its date counts.
  final DateTime selected;

  /// The current day, for the today dot. Only its date counts.
  final DateTime today;

  /// Called with the day the user picked: a tapped cell, or [selected]
  /// moved by the weeks swiped or a chevron.
  final ValueChanged<DateTime> onSelect;

  /// Whether to put previous/next-week chevrons after the last day — for wide
  /// layouts, where a swipe is awkward with a mouse.
  final bool showWeekChevrons;

  /// The seven days of the week holding [day], starting on the weekday
  /// [firstDayOfWeekIndex] names (0 is Sunday, as in
  /// [MaterialLocalizations.firstDayOfWeekIndex]). Built with the
  /// `DateTime` constructor so the days stay midnight-aligned across a DST
  /// change.
  @visibleForTesting
  static List<DateTime> weekOf(DateTime day, int firstDayOfWeekIndex) {
    // DateTime.weekday is 1 (Monday) to 7 (Sunday); `% 7` maps Sunday to 0
    // like the Material index, and Dart's `%` is never negative.
    final offset = (day.weekday % 7 - firstDayOfWeekIndex) % 7;
    return [
      for (var i = 0; i < 7; i++)
        DateTime(day.year, day.month, day.day - offset + i),
    ];
  }

  @override
  ConsumerState<DayWeekStrip> createState() => _DayWeekStripState();
}

class _DayWeekStripState extends ConsumerState<DayWeekStrip> {
  /// The page of the selected day's week: far enough in that nobody swipes to
  /// the first one.
  static const _here = 5200;

  var _pages = PageController(initialPage: _here);

  @override
  void didUpdateWidget(DayWeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (DateUtils.isSameDay(oldWidget.selected, widget.selected)) return;
    // The pages count from the selected day, so another day starts them anew.
    final old = _pages;
    _pages = PageController(initialPage: _here);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// The selected weekday, [weeks] on.
  DateTime _shifted(int weeks) => DateTime(
    widget.selected.year,
    widget.selected.month,
    widget.selected.day + 7 * weeks,
  );

  bool _settled(ScrollEndNotification notification) {
    final page = _pages.page!;
    final weeks = page.round() - _here;
    // A finger that lands on a moving week holds it: it has not settled.
    if ((page - page.round()).abs() > 0.01) return false;
    if (weeks != 0) widget.onSelect(_shifted(weeks));
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final firstDay =
        ref.watch(firstDayOfWeekIndexProvider).value ??
        MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final scaler = MediaQuery.textScalerOf(context);
    // As text is laid out: a platform's scaler need not be linear.
    double lineOf(TextStyle style) =>
        scaler.scale(style.fontSize!) * style.height!;
    // A page view cannot size itself by its pages.
    final height = math.max(
      TapTargets.minimum,
      lineOf(tokens.typography.styles.others.caption) +
          lineOf(tokens.typography.styles.subtitle.subtitle2) +
          tokens.spacing.step1 +
          tokens.spacing.step2 * 2,
    );
    final strip = LayoutBuilder(
      builder: (context, constraints) {
        // Cells share the width on a phone and stop growing on a wide pane,
        // where seven stretched cells would scatter the week across it.
        final cellWidth = math.min(
          constraints.maxWidth / DateTime.daysPerWeek,
          TapTargets.minimum + tokens.spacing.step3,
        );
        return SizedBox(
          width: cellWidth * DateTime.daysPerWeek,
          height: height.ceilToDouble(),
          child: NotificationListener<ScrollEndNotification>(
            onNotification: _settled,
            child: PageView.builder(
              key: ValueKey(_pages),
              controller: _pages,
              // On a phone the days leave at the edge of the screen.
              clipBehavior: widget.showWeekChevrons ? Clip.hardEdge : Clip.none,
              itemBuilder: (context, page) {
                final shown = _shifted(page - _here);
                final days = DayWeekStrip.weekOf(shown, firstDay);
                final names = _weekdayNames(
                  context,
                  days,
                  room: cellWidth - tokens.spacing.step2 * 2,
                );
                return Row(
                  children: [
                    for (final (index, day) in days.indexed)
                      SizedBox(
                        width: cellWidth,
                        child: _DayCell(
                          key: ValueKey(
                            'daily_os_week_strip_${day.toIso8601String()}',
                          ),
                          day: day,
                          weekday: names[index],
                          selected: DateUtils.isSameDay(day, shown),
                          today: DateUtils.isSameDay(day, widget.today),
                          onTap: () => widget.onSelect(day),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
    if (!widget.showWeekChevrons) return strip;
    // Both after the week, so its first day keeps the page's left edge.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: strip),
        DesignSystemIconAction(
          key: const Key('daily_os_week_strip_previous'),
          icon: LottiIcons.chevronLeft,
          tooltip: messages.dailyOsNextWeekStripPreviousWeek,
          onPressed: () => widget.onSelect(_shifted(-1)),
        ),
        DesignSystemIconAction(
          key: const Key('daily_os_week_strip_next'),
          icon: LottiIcons.chevronRight,
          tooltip: messages.dailyOsNextWeekStripNextWeek,
          onPressed: () => widget.onSelect(_shifted(1)),
        ),
      ],
    );
  }
}

/// The short names of [days], or their initials when the widest name does not
/// fit in [room]: on a narrow phone, or with large text.
List<String> _weekdayNames(
  BuildContext context,
  List<DateTime> days, {
  required double room,
}) {
  final format = DateFormat.E(Localizations.localeOf(context).toString());
  final names = [for (final day in days) format.format(day)];
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  );
  final fits = names.every((name) {
    painter
      ..text = TextSpan(
        text: name,
        style: context.designTokens.typography.styles.others.caption,
      )
      ..layout();
    return painter.width <= room;
  });
  painter.dispose();
  if (fits) return names;
  final initials = MaterialLocalizations.of(context).narrowWeekdays;
  return [for (final day in days) initials[day.weekday % 7]];
}

class _DayCell extends StatelessWidget {
  const new({
    required this.day,
    required this.weekday,
    required this.selected,
    required this.today,
    required this.onTap,
    super.key,
  });

  final DateTime day;

  /// What the cell calls [day]'s weekday.
  final String weekday;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toString();
    final radius = BorderRadius.circular(tokens.radii.s);
    // The selected day leads; the rest of the week stays a step quieter.
    final ink = selected || today
        ? tokens.colors.text.highEmphasis
        : tokens.colors.text.mediumEmphasis;
    final dotSize = tokens.spacing.step2;
    return Semantics(
      button: true,
      selected: selected,
      label: [
        if (today) context.messages.dailyOsNextDayRelationToday,
        context.messages.dailyOsNextWeekStripSelectDay(
          DateFormat.MMMMEEEEd(locale).format(day),
        ),
      ].join(' · '),
      // The cell's own words stand in for its two Texts; the tap is restated
      // here because excluding the subtree's semantics drops the InkWell's.
      excludeSemantics: true,
      onTap: onTap,
      // The gap beside the highlight belongs to the day too.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                color: selected ? tokens.colors.surface.selected : null,
                borderRadius: radius,
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: TapTargets.minimum,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: tokens.spacing.step2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: tokens.spacing.step1,
                          children: [
                            Text(
                              weekday,
                              maxLines: 1,
                              softWrap: false,
                              style: tokens.typography.styles.others.caption
                                  .copyWith(
                                    color: selected
                                        ? tokens.colors.text.highEmphasis
                                        : tokens.colors.text.lowEmphasis,
                                  ),
                            ),
                            Text(
                              '${day.day}',
                              maxLines: 1,
                              style: tokens.typography.styles.subtitle.subtitle2
                                  .copyWith(
                                    color: ink,
                                    fontFeatures: dayFigures,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      if (today && !selected)
                        Positioned(
                          bottom: 0,
                          child: SizedBox.square(
                            dimension: dotSize,
                            child: DecoratedBox(
                              key: const Key('daily_os_week_strip_today_dot'),
                              decoration: BoxDecoration(
                                color: tokens.colors.interactive.enabled,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
