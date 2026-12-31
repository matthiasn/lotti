import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/logic/rewrite_word_marks.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';
import 'package:meta/meta.dart';

/// What opens a point a document leaves open, as the writing skills are told to
/// write it (`documentSkillOutputFormat`): a callout, which Markdown readers
/// that do not know it show as a quote.
final _openQuestion = RegExp(
  r'^ {0,3}> ?\[!question\][ \t]*',
  caseSensitive: false,
  multiLine: true,
);
final _numbered = RegExp(r'^( {0,3})(\d{1,9})([.)])(?=\s|$)');
final _item = RegExp(r'^( {0,3})([-*+]|\d{1,9}[.)])(\s|$)');

/// One line of a document as it is read and pointed at: a paragraph, a heading,
/// a list item with whatever is nested in it, a table, a block of code.
@immutable
class DocumentLine {
  const new(this.source, {this.shown, this.isReplaced = false});

  /// The line as the document has it, in Markdown; one that a change took out
  /// is not there any more and has none.
  final String? source;

  /// The line with what changed in it marked ([mergeRewrittenWords]); null while
  /// nothing did.
  final String? shown;

  /// It changed as a whole, in a way no word can show: code.
  final bool isReplaced;

  /// The point it leaves open, in plain Markdown; null for any other line.
  String? get openQuestion => switch (source) {
    final source? when _openQuestion.hasMatch(source) =>
      source.replaceFirst(_openQuestion, '').trim(),
    _ => null,
  };

  /// What is drawn: the marked line, else the line, without what makes it an open
  /// question.
  String get text => (shown ?? source!).replaceFirst(_openQuestion, '');

  /// Whether a change touched it.
  bool get isChanged => shown != null || isReplaced;

  /// The line in plain words, to quote it.
  String get words =>
      withoutMarkdown(openQuestion ?? source ?? '')
          .replaceAll('\n', ' ')
          .trim();

  bool get isItem => _item.hasMatch(source ?? shown ?? '');

  bool get isHeading => (source ?? shown ?? '').trimLeft().startsWith('#');

  @override
  bool operator ==(Object other) =>
      other is DocumentLine &&
      other.source == source &&
      other.shown == shown &&
      other.isReplaced == isReplaced;

  @override
  int get hashCode => Object.hash(source, shown, isReplaced);
}

/// The lines of [markdown], each one that can be pointed at on its own.
List<String> splitDocumentLines(String markdown) => [
  for (final block in splitMarkdownBlocks(markdown)) ..._linesOf(block),
];

List<String> _linesOf(String block) {
  final rows = block.split('\n');
  final indent = _item.firstMatch(rows.first)?.group(1)!.length;
  final isQuestions = _openQuestion.hasMatch(rows.first);
  if (indent == null && !isQuestions) return [block];
  final lines = <String>[];
  for (final row in rows) {
    final item = _item.firstMatch(row);
    final opens = isQuestions
        ? _openQuestion.hasMatch(row)
        : item != null && item.group(1)!.length <= indent!;
    if (opens || lines.isEmpty) {
      lines.add(row);
    } else {
      lines.last = '${lines.last}\n$row';
    }
  }
  return [for (final line in lines) line.trimRight()];
}

/// What each of [lines] is drawn as on its own. A numbered item then has to say
/// which one it is: Markdown lets every item of a list be written as `1.`.
List<String> drawnLines(List<DocumentLine> lines) {
  // The number after the last item, and what stands behind it.
  (int, String)? next;
  final drawn = <String>[];
  for (final line in lines) {
    final match = _numbered.firstMatch(line.text);
    if (match == null) {
      next = null;
      drawn.add(line.text);
      continue;
    }
    final sign = match.group(3)!;
    final number = next?.$2 == sign ? next!.$1 : int.parse(match.group(2)!);
    drawn.add(
      line.text.replaceFirst(_numbered, '${match.group(1)}$number$sign'),
    );
    // One that a change took out does not count.
    if (line.source != null) next = (number + 1, sign);
  }
  return drawn;
}

/// The lines of [markdown], with what makes it differ from [base] marked where
/// it changed; without a [base], as they are.
List<DocumentLine> documentLines(String markdown, {String? base}) {
  final lines = splitDocumentLines(markdown);
  if (base == null) return [for (final line in lines) DocumentLine(line)];
  return [
    for (final MarkdownBlockPair(:kind, base: before, :proposed)
        in alignMarkdownBlocks(splitDocumentLines(base), lines))
      if (kind == MarkdownBlockChange.same)
        DocumentLine(proposed)
      else
        switch (mergeRewrittenWords(before, proposed)) {
          // Code that is gone leaves nothing to show.
          null when proposed == null => null,
          null => DocumentLine(proposed, isReplaced: true),
          final shown => DocumentLine(proposed, shown: shown),
        },
  ].nonNulls.toList();
}

/// [markdown] with the points it leaves open as plain quotes, for a reader that
/// does not know the callout.
String withoutOpenQuestionMarks(String markdown) =>
    markdown.replaceAll(_openQuestion, '> ');
