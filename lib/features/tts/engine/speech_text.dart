/// The code points an emoji is made of, as inclusive ranges: the pictographs
/// of Unicode's emoji data (which include ©, ® and ™, the misc-symbol and
/// dingbat blocks, and every plane-1 emoji block with its skin-tone modifiers
/// and flag letters), and the invisible characters that build sequences —
/// the zero-width joiner, variation selectors, the keycap mark and tag
/// characters.
///
/// Plain ranges, not regex property escapes, so the check is the same on
/// every platform the app runs on.
const _emojiRanges = <(int, int)>[
  (0x00A9, 0x00A9),
  (0x00AE, 0x00AE),
  (0x200D, 0x200D),
  (0x203C, 0x203C),
  (0x2049, 0x2049),
  (0x20E3, 0x20E3),
  (0x2122, 0x2122),
  (0x2139, 0x2139),
  (0x2194, 0x2199),
  (0x21A9, 0x21AA),
  (0x231A, 0x231B),
  (0x2328, 0x2328),
  (0x2388, 0x2388),
  (0x23CF, 0x23CF),
  (0x23E9, 0x23F3),
  (0x23F8, 0x23FA),
  (0x24C2, 0x24C2),
  (0x25AA, 0x25AB),
  (0x25B6, 0x25B6),
  (0x25C0, 0x25C0),
  (0x25FB, 0x25FE),
  (0x2600, 0x27BF),
  (0x2934, 0x2935),
  (0x2B05, 0x2B07),
  (0x2B1B, 0x2B1C),
  (0x2B50, 0x2B50),
  (0x2B55, 0x2B55),
  (0x3030, 0x3030),
  (0x303D, 0x303D),
  (0x3297, 0x3297),
  (0x3299, 0x3299),
  (0xFE0E, 0xFE0F),
  (0x1F000, 0x1FAFF),
  (0x1FC00, 0x1FFFD),
  (0xE0020, 0xE007F),
];

bool _isEmoji(int codePoint) {
  // Ranges are sorted; most text is far below the first one.
  if (codePoint < 0xA9) return false;
  for (final (from, to) in _emojiRanges) {
    if (codePoint < from) return false;
    if (codePoint <= to) return true;
  }
  return false;
}

final _spaces = RegExp(r'[ \t]{2,}');
final _spaceBeforeMark = RegExp(r'[ \t]+([,.;:!?…])');
final _spaceAroundBreak = RegExp(r'[ \t]*\n[ \t]*');

/// [text] as a voice should get it: without emoji, which a voice turns into
/// stray, garbled sounds.
///
/// The space an emoji leaves is tidied up — no doubled spaces, none before a
/// punctuation mark, none at the ends of a line — while line breaks stay, as
/// paragraph breaks decide where a voice pauses. A keycap's digit stays
/// ("1️⃣" says "1"). The words the screen shows, and the copy the companion
/// reads her tone from, keep their emoji; only what is spoken loses them.
String withoutEmoji(String text) {
  if (!text.runes.any(_isEmoji)) return text;
  final kept = String.fromCharCodes(text.runes.where((r) => !_isEmoji(r)));
  return kept
      .replaceAll(_spaces, ' ')
      .replaceAllMapped(_spaceBeforeMark, (m) => m[1]!)
      .replaceAll(_spaceAroundBreak, '\n')
      .trim();
}

final _markdownImage = RegExp(r'!\[([^\]\n]*)\]\([^)\n]*\)');
final _markdownLink = RegExp(r'\[([^\]\n]*)\]\([^)\n]*\)');
final _strong = RegExp(r'(\*\*|__)(?=\S)(.+?)(?<=\S)\1');
final _emphasis = RegExp(r'(?<![\w*])([*_])(?=\S)(.+?)(?<=\S)\1(?![\w*])');
final _inlineCode = RegExp('`([^`\n]*)`');
final _lineMarker = RegExp(
  r'^[ \t]*(?:#{1,6}[ \t]+|>[ \t]?|[-*+][ \t]+)',
  multiLine: true,
);

/// [text] as a voice should get it when it was written as Markdown: a link
/// or an image says its label, emphasis and code say their words, and the
/// markers that open a heading, a quote or a bullet are not read out.
///
/// Line breaks stay, as paragraph breaks decide where a voice pauses;
/// numbered items keep their numbers, which are words.
String withoutMarkdown(String text) => text
    .replaceAllMapped(_markdownImage, (m) => m[1]!)
    .replaceAllMapped(_markdownLink, (m) => m[1]!)
    .replaceAllMapped(_strong, (m) => m[2]!)
    .replaceAllMapped(_emphasis, (m) => m[2]!)
    .replaceAllMapped(_inlineCode, (m) => m[1]!)
    .replaceAll(_lineMarker, '');

/// A fence: three or more backticks or tildes, then the rest of its line.
final _fence = RegExp(r'^[ \t]*(`{3,}|~{3,})(.*)$');
final _rule = RegExp(r'^[ \t]*([-*_])([ \t]*\1){2,}[ \t]*$');
final _tableDelimiter = RegExp(
  r'^[ \t]*\|?[ \t]*:?-+:?[ \t]*(\|[ \t]*:?-+:?[ \t]*)*\|?[ \t]*$',
);
final _tableEdge = RegExp(r'^[ \t]*\||\|[ \t]*$');
final _cellBreak = RegExp(r'[ \t]*\|[ \t]*');
final _checkbox = RegExp(r'^([ \t]*[-*+][ \t]+)\[[ xX]\][ \t]+');
final _autolink = RegExp(r'<((?:https?://|mailto:)[^>\s]+)>');
final _strike = RegExp(r'~~(?=\S)(.+?)(?<=\S)~~');
final _blankRun = RegExp(r'\n{3,}');

/// [text] as a voice should get it when it is a whole Markdown document —
/// [withoutMarkdown], and first the block constructs a document has and a
/// chat answer does not:
///
/// - a fenced block — code, a diagram's source — is left out whole: read
///   out, it is punctuation;
/// - a horizontal rule and a table's delimiter row are left out;
/// - a table row says its cells, with a comma where each line stood —
///   a row with bars at its edges, or any row of a table whose header and
///   delimiter row have been read, as Markdown makes the edge bars
///   optional;
/// - a task-list item says its words without its box;
/// - an autolink says its address without the brackets, and struck text its
///   words.
///
/// A fence closes only on a run of its own character at least as long,
/// alone on its line, and one never closed takes the rest of the text with
/// it, as it does when rendered. What is left out leaves one paragraph break, not a gap.
String withoutDocumentMarkdown(String text) {
  final kept = <String>[];
  // The open fence's whole run, which only a run of its own character, at
  // least as long and alone on its line, closes.
  String? fence;
  // Inside a table, once its delimiter row is past: every row with a bar is
  // a row of cells, whether or not it has bars at its edges.
  var table = false;
  String? previous;
  String cells(String row) =>
      row.replaceAll(_tableEdge, '').trim().replaceAll(_cellBreak, ', ');
  for (final line in text.split('\n')) {
    final above = previous;
    previous = line;
    // A line without a bar ends a table, whatever else it is — a rule or a
    // fence included.
    if (!line.contains('|')) table = false;
    final match = _fence.firstMatch(line);
    if (fence != null) {
      final run = match?.group(1);
      if (run != null &&
          run[0] == fence[0] &&
          run.length >= fence.length &&
          match!.group(2)!.trim().isEmpty) {
        fence = null;
      }
      continue;
    }
    if (match != null) {
      fence = match.group(1);
      continue;
    }
    if (_rule.hasMatch(line)) continue;
    if (line.contains('|')) {
      // Only the row under the header delimits; inside the table a row of
      // dashes is a row of cells.
      if (!table && _tableDelimiter.hasMatch(line)) {
        // The row above is the table's header, edge bars or not.
        if (above != null && above.contains('|') && kept.isNotEmpty) {
          kept[kept.length - 1] = cells(above);
        }
        table = true;
        continue;
      }
      if (table || _tableEdge.hasMatch(line)) {
        kept.add(cells(line));
        continue;
      }
    }
    kept.add(line.replaceFirstMapped(_checkbox, (m) => m[1]!));
  }
  return withoutMarkdown(
    kept
        .join('\n')
        .replaceAllMapped(_autolink, (m) => m[1]!)
        .replaceAllMapped(_strike, (m) => m[1]!),
  ).replaceAll(_blankRun, '\n\n').trim();
}
