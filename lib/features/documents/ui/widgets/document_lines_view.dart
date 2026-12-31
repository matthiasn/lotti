import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/logic/rewrite_word_marks.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find a document's lines by.
abstract final class DocumentLinesKeys {
  static Key line(int index) => Key('document-line-$index');
  static Key decide(int index) => Key('document-line-decide-$index');
}

/// A document's text as lines that can each be pointed at. What a change did is
/// marked where it happened: words that went are struck through in red, words
/// that came are underlined in green.
///
/// A point the document leaves open stands on its own tint, with the way to
/// decide it.
class DocumentLinesView extends StatelessWidget {
  const new({
    required this.lines,
    this.picked,
    this.onPick,
    this.onDecide,
    this.canDecide = true,
    this.changedKey,
    super.key,
  });

  final List<DocumentLine> lines;

  /// The line the user pointed at.
  final DocumentLine? picked;

  /// Null where lines cannot be pointed at.
  final ValueChanged<DocumentLine>? onPick;

  /// Null where nobody can be asked.
  final ValueChanged<DocumentLine>? onDecide;

  /// Off for as long as something else is being answered.
  final bool canDecide;

  /// Goes on the first changed line, to bring it into view.
  final Key? changedKey;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final drawn = drawnLines(lines);
    final firstChanged = lines.indexWhere((line) => line.isChanged);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, line) in lines.indexed) ...[
          if (index > 0)
            SizedBox(
              height: line.isItem && lines[index - 1].isItem
                  ? 0
                  : line.isHeading
                  ? tokens.spacing.step4
                  : tokens.spacing.step2,
            ),
          KeyedSubtree(
            key: index == firstChanged ? changedKey : null,
            child: _line(context, line, drawn[index], index),
          ),
        ],
      ],
    );
  }

  Widget _line(
    BuildContext context,
    DocumentLine line,
    String text,
    int index,
  ) {
    final tokens = context.designTokens;
    final diff = tokens.colors.diff;
    final isOpen = line.openQuestion != null;
    // One that went and that no word marks could be put in.
    final isRemoved = line.source == null && line.isReplaced;
    final isPicked = line.source != null && line == picked;
    final canPick = onPick != null && line.source != null;
    final radius = BorderRadius.circular(tokens.radii.s);
    InlineDirective mark(
      String open,
      String close,
      TextDecoration decoration,
      Color ink,
    ) => InlineDirective(
      open: open,
      close: close,
      builder: (context, words, style) => TextSpan(
        text: words,
        style: style.copyWith(
          color: decoration == TextDecoration.lineThrough
              ? tokens.colors.text.mediumEmphasis
              : null,
          decoration: decoration,
          decorationColor: ink,
        ),
      ),
    );
    final body = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step3,
        vertical: isOpen ? tokens.spacing.step4 : tokens.spacing.step2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Said, so it is not read as a sentence of the text.
          if (isOpen || isRemoved)
            Text(
              isOpen
                  ? context.messages.documentOpenQuestion
                  : context.messages.documentReviewRemoved,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          AgentMarkdownView(
            text,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
            inlineDirectives: [
              mark(
                rewriteWordMarkOpen,
                rewriteWordMarkClose,
                TextDecoration.underline,
                diff.added.color,
              ),
              mark(
                droppedWordMarkOpen,
                droppedWordMarkClose,
                TextDecoration.lineThrough,
                diff.removed.color,
              ),
            ],
          ),
          if (isOpen && onDecide != null) ...[
            SizedBox(height: tokens.spacing.step3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DesignSystemButton(
                key: DocumentLinesKeys.decide(index),
                label: context.messages.documentDecide,
                variant: DesignSystemButtonVariant.outlined,
                onPressed: canDecide ? () => onDecide!(line) : null,
              ),
            ),
          ],
        ],
      ),
    );
    final row = Material(
      key: DocumentLinesKeys.line(index),
      color: isPicked
          ? tokens.colors.surface.selected
          : isRemoved
          ? diff.removed.surface
          : line.isReplaced
          ? diff.added.surface
          : isOpen
          ? diff.replaced.surface
          : Colors.transparent,
      // The picked one by its outline as well as its tint.
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: isPicked
            ? BorderSide(color: tokens.colors.interactive.enabled)
            : BorderSide.none,
      ),
      child: canPick
          ? Semantics(
              button: true,
              selected: isPicked,
              child: InkWell(
                borderRadius: radius,
                onTap: () => onPick!(line),
                child: body,
              ),
            )
          : body,
    );
    // Room around an open question, so its tint stands off the lines beside it.
    return isOpen
        ? Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
            child: row,
          )
        : row;
  }
}
