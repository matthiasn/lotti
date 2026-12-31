import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';

/// How much of a document is read for its excerpt: more than any row shows.
const _excerptSourceChars = 1000;

/// Lines that only draw: a code fence, a rule, a table's separator.
final _drawnLine = RegExp(
  r'^[ \t]*(?:```.*|~~~.*|[|:*_ \t-]{3,})$',
  multiLine: true,
);
final _heading = RegExp(r'^#{1,6}[ \t].*$', multiLine: true);
final _checkbox = RegExp(
  r'^([ \t]*[-*+][ \t]+)\[[ xX]\][ \t]+',
  multiLine: true,
);

/// How [markdown] begins, as plain words on one line, for a document nobody
/// has summarized; null when it holds no words.
///
/// Read from the text alone, on the device, so the same text always gives the
/// same line. A first heading that only repeats [title] is left out, unless
/// the text is nothing but that heading, and so is every other one unless there
/// is nothing else: run into a sentence, it would read as part of it.
String? documentExcerpt(String markdown, {required String title}) {
  String? plain(String text) {
    final start = text.trimLeft();
    final words = withoutMarkdown(
      (start.length > _excerptSourceChars
              ? start.substring(0, _excerptSourceChars)
              : start)
          .replaceAll(_drawnLine, '')
          .replaceAllMapped(_checkbox, (match) => match[1]!),
    ).replaceAll(RegExp(r'\s+'), ' ').trim();
    return words.isEmpty ? null : words;
  }

  final text = withoutOpenQuestionMarks(markdown);
  final body = withoutRepeatedTitle(text, title);
  return plain(body.replaceAll(_heading, '')) ?? plain(body) ?? plain(text);
}
