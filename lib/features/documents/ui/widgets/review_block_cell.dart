import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/logic/rewrite_word_marks.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

/// One side of one review row (ADR 0167, direction B): a block rendered as
/// markdown on the surface its change calls for, or — where the other side
/// has a block and this one has none — a quiet empty slot saying so.
///
/// An unchanged block sits on no surface, in medium ink, with no vertical
/// padding — so plain text keeps its paragraph rhythm and the space gathers
/// around the changes, which are what the eye finds. Headings stay at the
/// body's size (`subordinateHeadings`), set apart by weight, so a document's
/// own heading never outranks the review's title. A removed block's earlier side, an added block's
/// later side and both sides of a rewritten one take the matching diff
/// surface; the row's gutter mark says which, so colour is never the only
/// signal.
///
/// Inside a rewritten block, the words [markRewrittenWords] marked carry
/// [wordDecoration] in [wordInk] — struck through in the removed ink on the
/// earlier side, underlined in the added ink on the later one — so the eye
/// finds the words that changed without reading the paragraph twice, and
/// not by colour alone.
class ReviewBlockCell extends StatelessWidget {
  const ReviewBlockCell({
    required this.kind,
    required this.block,
    required this.emptyLabel,
    this.quiet = false,
    this.wordDecoration,
    this.wordInk,
    super.key,
  });

  /// Medium ink on a changed block: the old half of a rewrite stacked above
  /// its new half, which reads first.
  final bool quiet;

  /// The line a marked word carries, in [wordInk] — struck through on the
  /// earlier side, underlined on the later one. A line and not a tint: a
  /// second tint on the rewrite's own surface loses its hue. Null leaves
  /// marked words plain.
  final TextDecoration? wordDecoration;
  final Color? wordInk;

  final MarkdownBlockChange kind;

  /// This side's block; null for the empty slot.
  final String? block;

  /// What the empty slot says: which version lacks the block.
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final radius = tokens.radii.m;
    final inset = tokens.spacing.cardItemSpacing;
    final block = this.block;
    if (block == null) {
      // A statement, not a field: plain medium ink on the cell's text edge,
      // level with the block beside it — no outline, so the mark in the
      // gutter beside it is never mistaken for a button on a box.
      return Padding(
        padding: EdgeInsets.all(inset),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            emptyLabel,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
      );
    }
    final diff = tokens.colors.diff;
    // A removed block has only an earlier side and an added one only a
    // later side, so the kind alone picks the surface.
    final surface = switch (kind) {
      MarkdownBlockChange.same => null,
      MarkdownBlockChange.rewritten => diff.replaced.surface,
      MarkdownBlockChange.removed => diff.removed.surface,
      MarkdownBlockChange.added => diff.added.surface,
    };
    final same = kind == MarkdownBlockChange.same;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Padding(
        // The text edge stays where a surfaced block's text starts.
        padding: same
            ? EdgeInsets.symmetric(horizontal: inset)
            : EdgeInsets.all(inset),
        child: AgentMarkdownView(
          block,
          subordinateHeadings: true,
          inlineDirectives: [
            InlineDirective(
              open: rewriteWordMarkOpen,
              close: rewriteWordMarkClose,
              builder: (context, words, style) => TextSpan(
                text: words,
                style: style.copyWith(
                  decoration: wordDecoration,
                  decorationColor: wordInk,
                ),
              ),
            ),
          ],
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: same || quiet
                ? tokens.colors.text.mediumEmphasis
                : tokens.colors.text.highEmphasis,
          ),
        ),
      ),
    );
  }
}
