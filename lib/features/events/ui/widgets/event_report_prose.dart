import 'package:flutter/gestures.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

/// A report's text for reading. A sentence the agent wrote opens where it
/// comes from; one that comes from nowhere is tinted while [isDraft], as it is
/// still to be looked at. A paragraph that is the user's own is plain markdown.
class EventReportProse extends StatefulWidget {
  const new({
    required this.markdown,
    required this.passages,
    required this.isDraft,
    required this.onOpenSentence,
    super.key,
  });

  final String markdown;
  final List<DocumentPassage> passages;
  final bool isDraft;

  /// Receives the sentence's place among `documentPieces` of the text.
  final ValueChanged<int> onOpenSentence;

  @override
  State<EventReportProse> createState() => _EventReportProseState();
}

typedef _Run = ({String text, int piece, DocumentPassage? passage});

class _EventReportProseState extends State<EventReportProse> {
  final Map<int, TapGestureRecognizer> _taps = {};

  /// The one recognizer of a piece, so a rebuild does not drop a tap under way.
  TapGestureRecognizer _tapOf(int piece) =>
      _taps.putIfAbsent(piece, TapGestureRecognizer.new)
        ..onTap = () => widget.onOpenSentence(piece);

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  List<List<_Run>> _paragraphs() {
    final paragraphs = <List<_Run>>[[]];
    for (final (index, piece) in documentPieces(
      widget.markdown,
      widget.passages,
    ).indexed) {
      if (piece.passage != null) {
        paragraphs.last.add(
          (text: piece.text, piece: index, passage: piece.passage),
        );
        continue;
      }
      for (final (part, text) in piece.text.split(RegExp(r'\n\s*\n')).indexed) {
        if (part > 0) paragraphs.add([]);
        if (text.isNotEmpty) {
          paragraphs.last.add((text: text, piece: index, passage: null));
        }
      }
    }
    return [
      for (final paragraph in paragraphs)
        if (paragraph.any((run) => run.text.trim().isNotEmpty)) paragraph,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodyLarge.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    final unsourced = style.copyWith(
      backgroundColor: tokens.colors.aiCard.accentSoft,
      // Not by its colour alone.
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: tokens.colors.aiCard.accent,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step5,
      children: [
        for (final paragraph in _paragraphs())
          if (paragraph.every((run) => run.passage == null))
            AgentMarkdownView(
              paragraph.map((run) => run.text).join(),
              style: style,
            )
          else
            Text.rich(
              TextSpan(
                children: [
                  for (final run in paragraph)
                    TextSpan(
                      text: run.text,
                      semanticsLabel:
                          widget.isDraft &&
                              run.passage != null &&
                              isUnsourced(run.passage!)
                          ? '${run.text} '
                                '(${context.messages.eventReportNoSource})'
                          : null,
                      recognizer: run.passage == null
                          ? null
                          : _tapOf(run.piece),
                      style:
                          widget.isDraft &&
                              run.passage != null &&
                              isUnsourced(run.passage!)
                          ? unsourced
                          : null,
                    ),
                ],
              ),
              style: style,
            ),
      ],
    );
  }
}
