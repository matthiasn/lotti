import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How many posts or plays each year holds, as a bar per year from the first to the
/// last. While an import runs, the years it has not come to are faint.
class PostsPerYearChart extends StatelessWidget {
  const new({required this.dates, this.done, this.label, super.key});

  /// When each was, the oldest first.
  final List<DateTime> dates;

  /// How many of them are imported; all when null.
  final int? done;

  /// Says it in words: the most in a year, the first year, the last and the
  /// fullest. Of posts when null.
  final String Function(int count, String from, String to, String year)? label;

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final counts = groupBy(
      dates,
      (date) => date.year,
    ).map((year, posts) => MapEntry(year, posts.length));
    final (first, last) = (dates.first.year, dates.last.year);
    final fullest = maxBy(counts.entries, (it) => it.value)!;

    var before = 0;
    final bars = <Widget>[];
    for (var year = first; year <= last; year++) {
      final count = counts[year] ?? 0;
      final isReached = done == null || before < done!;
      before += count;
      bars.add(
        Expanded(
          child: FractionallySizedBox(
            // A year with a single post still shows, beside one with hundreds.
            heightFactor: count == 0
                ? 0
                : math.max(count / fullest.value, 0.03),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.step1 / 2,
              ),
              child: DecoratedBox(
                key: ValueKey('social-import-year-$year'),
                decoration: BoxDecoration(
                  color: isReached
                      ? tokens.colors.interactive.enabled
                      : tokens.colors.decorative.level02,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(tokens.radii.xs),
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
    }

    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Semantics(
      container: true,
      image: true,
      label: (label ?? context.messages.socialImportChartLabel)(
        fullest.value,
        '$first',
        '$last',
        '${fullest.key}',
      ),
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: tokens.spacing.step12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: bars,
              ),
            ),
            SizedBox(height: tokens.spacing.step2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$first', style: caption),
                if (last != first) Text('$last', style: caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
