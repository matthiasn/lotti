import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

String _yearName(BuildContext context, int year) => DateFormat.y(
  Localizations.localeOf(context).toString(),
).format(DateTime(year));

/// All months of a year as covers, two in a row, the newest first, with the
/// way to every other year above them.
class TunnelMonthCovers extends StatelessWidget {
  const new({
    required this.book,
    required this.year,
    required this.onYear,
    required this.onMonth,
    super.key,
  });

  final TunnelMonthBook book;
  final int year;
  final ValueChanged<int> onYear;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final years = book.years;
    final months = book.monthsOf(year);
    return ListView(
      key: ValueKey(year),
      padding: EdgeInsets.fromLTRB(
        spacing.step6,
        spacing.step4,
        spacing.step6,
        spacing.step6,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            _yearName(context, year),
            style: tokens.typography.styles.heading.heading1.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ),
        if (years.length > 1) ...[
          SizedBox(height: spacing.step3),
          Wrap(
            spacing: spacing.step3,
            runSpacing: spacing.step3,
            children: [
              for (final it in years)
                DesignSystemChip(
                  key: ValueKey('tunnelMonthsOf$it'),
                  label: _yearName(context, it),
                  selected: it == year,
                  outlined: true,
                  size: DesignSystemChipSize.touch,
                  onPressed: () => onYear(it),
                ),
            ],
          ),
        ],
        SizedBox(height: spacing.step5),
        for (var i = 0; i < months.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.step5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: spacing.step5,
              children: [
                for (final month in [months[i], months.elementAtOrNull(i + 1)])
                  Expanded(
                    child: month == null
                        ? const SizedBox.shrink()
                        : _MonthTile(
                            key: ValueKey(month),
                            book: book,
                            month: month,
                            onTap: () => onMonth(month),
                          ),
                  ),
              ],
            ),
          ),
        if (book.isCut(year)) const _Cut(),
      ],
    );
  }
}

/// Says that the months before could not be read.
class _Cut extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Text(
      context.messages.timeTunnelLoadError,
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}

/// The months of a year in a column beside the page of the one that is [shown].
class TunnelMonthList extends StatelessWidget {
  const new({
    required this.book,
    required this.year,
    required this.shown,
    required this.onYear,
    required this.onMonth,
    super.key,
  });

  final TunnelMonthBook book;
  final int year;
  final DateTime? shown;
  final ValueChanged<int> onYear;
  final ValueChanged<DateTime> onMonth;

  static const double _width = 248;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final years = book.years;
    final at = years.indexOf(year);
    Widget go(int? to, IconData icon) => IconButton(
      key: to == null ? null : ValueKey('tunnelMonthsOf$to'),
      icon: Icon(icon),
      tooltip: to == null
          ? null
          : context.messages.timeTunnelGoToYear(_yearName(context, to)),
      onPressed: to == null ? null : () => onYear(to),
    );
    return SizedBox(
      width: _width,
      child: Material(
        type: MaterialType.transparency,
        child: ListView(
          key: ValueKey(year),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step4,
            vertical: tokens.spacing.step3,
          ),
          children: [
            Row(
              children: [
                go(
                  at < 0 ? null : years.elementAtOrNull(at + 1),
                  LottiIcons.chevronLeft,
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Semantics(
                      header: true,
                      child: Text(
                        _yearName(context, year),
                        style: tokens.typography.styles.heading.heading3
                            .copyWith(color: tokens.colors.text.highEmphasis),
                      ),
                    ),
                  ),
                ),
                go(at > 0 ? years[at - 1] : null, LottiIcons.chevronRight),
              ],
            ),
            for (final month in book.monthsOf(year))
              _MonthTile(
                key: ValueKey(month),
                book: book,
                month: month,
                isRow: true,
                isShown: month == shown,
                onTap: () => onMonth(month),
              ),
            if (book.isCut(year)) const _Cut(),
          ],
        ),
      ),
    );
  }
}

/// One month: its strongest photo, its name, and how much it holds.
class _MonthTile extends StatelessWidget {
  const new({
    required this.book,
    required this.month,
    required this.onTap,
    this.isRow = false,
    this.isShown = false,
    super.key,
  });

  final TunnelMonthBook book;
  final DateTime month;
  final VoidCallback onTap;

  /// Beside the page the photo is small and stands before the name.
  final bool isRow;
  final bool isShown;

  /// How much shows of a month that holds nothing.
  static const double _emptyOpacity = 0.64;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final messages = context.messages;
    final it = book[month];
    final radius = BorderRadius.circular(
      isRow ? tokens.radii.s : tokens.radii.m,
    );
    final cover = ClipRRect(
      borderRadius: radius,
      child: ColoredBox(
        color: tokens.colors.background.level02,
        child: SizedBox(
          width: isRow ? tokens.spacing.step10 : double.infinity,
          height: isRow ? tokens.spacing.step8 : tokens.spacing.step12,
          child: switch (it.hero?.photoPath) {
            final path? => TunnelPhoto(path: path),
            null when it.count > 0 => Icon(
              LottiIcons.eventConfirmed,
              color: tokens.colors.text.mediumEmphasis,
            ),
            null => null,
          },
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          toBeginningOfSentenceCase(
            DateFormat(
              'LLLL',
              Localizations.localeOf(context).toString(),
            ).format(month),
          ),
          style: styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        Text(
          // Its number comes with the rest of its year.
          !book.isRead(month)
              ? ''
              : it.count == 0
              ? messages.timeTunnelMonthEmpty
              : messages.timeTunnelMemories(it.count),
          style: styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isRow ? isShown : null,
        child: Material(
          color: isShown ? tokens.colors.surface.selected : Colors.transparent,
          borderRadius: BorderRadius.circular(tokens.radii.m),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Opacity(
              opacity: it.count == 0 ? _emptyOpacity : 1,
              child: isRow
                  ? Padding(
                      padding: EdgeInsets.all(tokens.spacing.step3),
                      child: Row(
                        spacing: tokens.spacing.step4,
                        children: [
                          cover,
                          Expanded(child: words),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: tokens.spacing.step3,
                      children: [cover, words],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
