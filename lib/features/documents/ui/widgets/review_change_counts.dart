import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How much a version changed, as one pill per kind of change that
/// happened — ＋ added, − removed, ⇄ rewritten — each with the review
/// gutter's own mark and diff colour, so a count and its rows match. A kind
/// with no blocks has no pill; a screen reader hears all three counts as one
/// sentence.
class ReviewChangeCounts extends StatelessWidget {
  const ReviewChangeCounts({required this.stats, super.key});

  final MarkdownBlockDiffStats stats;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final diff = tokens.colors.diff;
    return Semantics(
      label: context.messages.documentReviewCounts(
        stats.added,
        stats.removed,
        stats.rewritten,
      ),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: tokens.spacing.step2,
          runSpacing: tokens.spacing.step2,
          children: [
            for (final (count, icon, color) in [
              (stats.added, LottiIcons.add, diff.added.color),
              (stats.removed, LottiIcons.remove, diff.removed.color),
              (stats.rewritten, LottiIcons.compare, diff.replaced.color),
            ])
              if (count > 0)
                DsPill(
                  variant: DsPillVariant.tinted,
                  shape: DsPillShape.tag,
                  color: color,
                  leading: Icon(icon, size: IconSizes.s, color: color),
                  label: '$count',
                  labelColor: tokens.colors.text.highEmphasis,
                ),
          ],
        ),
      ),
    );
  }
}
