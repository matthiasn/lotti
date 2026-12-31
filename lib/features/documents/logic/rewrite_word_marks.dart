import 'package:lotti/utils/text_diff.dart';

/// Opens a run of changed words in a rewritten block's Markdown (ADR 0167,
/// step 6). A Private Use Area code point, which neither a person nor a
/// model types, so the renderer can lift the run out before it parses the
/// Markdown around it.
const rewriteWordMarkOpen = '\u{E020}';

/// Closes a run [rewriteWordMarkOpen] opened.
const rewriteWordMarkClose = '\u{E021}';

/// Opens and closes a run of words that are gone, where the old and the new text
/// stand in one line ([mergeRewrittenWords]).
const droppedWordMarkOpen = '\u{E022}';
const droppedWordMarkClose = '\u{E023}';

/// The most word pairs a block's comparison weighs — about 500 words on
/// each side. A longer block keeps its rewrite surface without word marks,
/// rather than spend a quadratic diff on every build.
const rewriteWordMarkMaxCells = 250000;

final _token = RegExp(r'\S+');

/// A list item's, heading's or quote's marker: Markdown syntax, never a word
/// to mark, when it opens a line.
final _lineMarker = RegExp(r'^([-*+>]|#{1,6}|\d{1,9}[.)])$');

/// Emphasis that may wrap a word, kept outside its mark so the word stays
/// bold or struck through.
final _emphasis = RegExp(r'^([*_~]*)(.*?)([*_~]*)$', dotAll: true);

/// Characters that make a token Markdown syntax rather than prose.
final _syntax = RegExp(r'[`*_~\[\]()<>\\|$]');

/// Regions whose words stay unmarked: inline code, which shows a mark's
/// delimiters as written, and links and images, whose text and target the
/// parser reads as one.
final _opaque = RegExp(r'`+[^`]*`+|!?\[[^\]]*\]\([^)]*\)');

/// The two blocks of a rewritten row with every word one has and the other
/// lacks wrapped in [rewriteWordMarkOpen] … [rewriteWordMarkClose]: the
/// words the rewrite dropped in [base], and the words it brought in
/// [proposed].
///
/// Words are runs of non-space, compared exactly, so "fledged." and
/// "fledged" differ. Neighbouring changed words on one line share a mark.
/// Everything else in the source stays as written — line breaks, list
/// markers, the emphasis around a word — and a word that is Markdown
/// syntax, or sits in code or a link, stays unmarked. A fenced code block,
/// a block over [rewriteWordMarkMaxCells], or one that already holds a
/// delimiter comes back unmarked.
({String base, String proposed}) markRewrittenWords(
  String base,
  String proposed,
) {
  final unmarked = (base: base, proposed: proposed);
  if (_isFence(base) || _isFence(proposed)) return unmarked;
  if ('$base$proposed'.contains(rewriteWordMarkOpen) ||
      '$base$proposed'.contains(rewriteWordMarkClose)) {
    return unmarked;
  }
  final a = _token.allMatches(base).toList();
  final b = _token.allMatches(proposed).toList();
  if (a.length * b.length > rewriteWordMarkMaxCells) return unmarked;

  final dropped = <int>{};
  final brought = <int>{};
  var i = 0;
  var j = 0;
  for (final edit in diffTokens(
    [for (final m in a) m.group(0)!],
    [for (final m in b) m.group(0)!],
  )) {
    switch (edit.op) {
      case TextDiffOp.equal:
        i++;
        j++;
      case TextDiffOp.deleted:
        dropped.add(i++);
      case TextDiffOp.inserted:
        brought.add(j++);
    }
  }
  return (
    base: _mark(base, a, dropped),
    proposed: _mark(proposed, b, brought),
  );
}

/// Whether any word of [text] is marked by [mergeRewrittenWords].
bool hasRewriteMarks(String text) =>
    text.contains(rewriteWordMarkOpen) || text.contains(droppedWordMarkOpen);

/// [base] rewritten as [proposed], in one text: the new block with the words it
/// brought in [rewriteWordMarkOpen] … [rewriteWordMarkClose], and the words it
/// lost, as plain text, in [droppedWordMarkOpen] … [droppedWordMarkClose] where
/// they stood. Null [base] marks all of a new block, null [proposed] all of one
/// that is gone.
///
/// Null where words cannot be marked: a fenced code block, one that lost words
/// inside inline code or a link, or a block over [rewriteWordMarkMaxCells].
String? mergeRewrittenWords(String? base, String? proposed) {
  final kept = proposed ?? base!;
  if (_isFence(kept) || base != null && _isFence(base)) return null;
  final a = _token.allMatches(base ?? '').toList();
  final b = _token.allMatches(proposed ?? '').toList();
  if (proposed == null) {
    return _mark(
      kept,
      a,
      {for (var i = 0; i < a.length; i++) i},
      open: droppedWordMarkOpen,
      close: droppedWordMarkClose,
    );
  }
  if (a.length * b.length > rewriteWordMarkMaxCells) return null;

  final brought = <int>{};
  final dropped = <int, List<String>>{};
  var i = 0;
  var j = 0;
  for (final edit in diffTokens(
    [for (final m in a) m.group(0)!],
    [for (final m in b) m.group(0)!],
  )) {
    switch (edit.op) {
      case TextDiffOp.equal:
        i++;
        j++;
      case TextDiffOp.deleted:
        final word = _isLineMarker(base!, a[i])
            ? ''
            : a[i]
                  .group(0)!
                  .replaceAll(_linkTarget, '')
                  .replaceAll(_syntax, '');
        // Never before a line's marker, which has to open it.
        final at = j < b.length && _isLineMarker(proposed, b[j]) ? j + 1 : j;
        if (word.isNotEmpty) (dropped[at] ??= []).add(word);
        i++;
      case TextDiffOp.inserted:
        brought.add(j++);
    }
  }
  for (final span in _opaque.allMatches(proposed)) {
    bool isInside(int at) =>
        at < b.length && b[at].start > span.start && b[at].start < span.end;
    if (dropped.keys.any(isInside)) return null;
  }
  return _mark(
    proposed,
    b,
    brought,
    before: {
      for (final MapEntry(:key, :value) in dropped.entries)
        key: '$droppedWordMarkOpen${value.join(' ')}$droppedWordMarkClose',
    },
  );
}

final _linkTarget = RegExp(r'\]\([^)]*\)?');

/// Whether [token] is the marker that opens its line of [source].
bool _isLineMarker(String source, RegExpMatch token) {
  final lineStart = token.start == 0
      ? 0
      : source.lastIndexOf('\n', token.start - 1) + 1;
  return source.substring(lineStart, token.start).trim().isEmpty &&
      _lineMarker.hasMatch(token.group(0)!);
}

bool _isFence(String block) {
  final start = block.trimLeft();
  return start.startsWith('```') || start.startsWith('~~~');
}

String _mark(
  String source,
  List<RegExpMatch> tokens,
  Set<int> changed, {
  String open = rewriteWordMarkOpen,
  String close = rewriteWordMarkClose,
  Map<int, String> before = const {},
}) {
  if (changed.isEmpty && before.isEmpty) return source;
  final opaque = [
    for (final m in _opaque.allMatches(source)) (m.start, m.end),
  ];
  final out = StringBuffer();
  var cursor = 0;
  var isOpen = false;
  void end() {
    if (isOpen) out.write(close);
    isOpen = false;
  }

  for (var k = 0; k < tokens.length; k++) {
    final token = tokens[k];
    final gap = source.substring(cursor, token.start);
    final parts = changed.contains(k) ? _markable(source, token, opaque) : null;
    // A run continues across spaces only, from a word with nothing after it
    // to one with nothing before it.
    final inserted = before[k];
    if (parts == null ||
        parts.$1.isNotEmpty ||
        gap.contains('\n') ||
        inserted != null) {
      end();
    }
    out.write(gap);
    if (inserted != null) out.write('$inserted ');
    if (parts == null) {
      out.write(token.group(0));
    } else {
      final (lead, word, after) = parts;
      out.write(lead);
      if (!isOpen) out.write(open);
      isOpen = true;
      out.write(word);
      if (after.isNotEmpty) {
        end();
        out.write(after);
      }
    }
    cursor = token.end;
  }
  end();
  out.write(source.substring(cursor));
  if (before[tokens.length] case final inserted?) out.write(' $inserted');
  return out.toString();
}

/// The emphasis before [token], its word and the emphasis after it — or
/// null when the token is Markdown syntax and must not be marked.
(String, String, String)? _markable(
  String source,
  RegExpMatch token,
  List<(int, int)> opaque,
) {
  for (final (start, end) in opaque) {
    if (token.start < end && token.end > start) return null;
  }
  final text = token.group(0)!;
  if (_isLineMarker(source, token)) return null;
  final match = _emphasis.firstMatch(text)!;
  final word = match.group(2)!;
  if (word.isEmpty || _syntax.hasMatch(word)) return null;
  return (match.group(1)!, word, match.group(3)!);
}
