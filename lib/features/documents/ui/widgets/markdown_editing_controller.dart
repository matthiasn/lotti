import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What opens a line of Markdown the field shows as formatting: a heading, a
/// list item, an open question. The first group is what gets hidden.
final _heading = RegExp('^( {0,3}(#{1,6}) +)');
final _bullet = RegExp('^( *)([-*+])( +)');
final _numbered = RegExp(r'^( *)(\d{1,9})([.)])( +)');
final _question = RegExp(r'^( {0,3}> ?\[!question\] *)', caseSensitive: false);
final _bold = RegExp(r'(\*\*|__)(?=\S)(.+?)(?<=\S)\1');
final _italic = RegExp(
  r'(?<![*\w])(\*)(?=[^\s*])([^*]+?)(?<=[^\s*])\*(?![*\w])',
);
final _code = RegExp('(`)([^`]+)`');

/// As wide as nothing, and one code unit each, so that what is shown and what is
/// stored count alike and the cursor lands where it is drawn.
const _hidden = '\u200B';

/// Markdown typed the way it is read: headings at a heading's size, bullets as
/// bullets, bold words bold — the signs that make them so are out of sight, and
/// those around words come back, dimmed, while the cursor is among them.
///
/// [text] is always the Markdown itself. Nothing is parsed into another form
/// and written back, so a line nobody touched is stored exactly as it was.
///
/// shortcut: a wrapped list item runs under its bullet and a table shows its
/// pipes, upgrade when the field can lay out blocks.
class MarkdownEditingController extends TextEditingController {
  new({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) {
    final tokens = context.designTokens;
    final base = style ?? DefaultTextStyle.of(context).style;
    final runs = <({int start, int end, TextStyle style, String? shown})>[];
    // Where an open question says that it is one.
    final questions = <int>{};
    void add(int start, int end, TextStyle style, {String? shown}) {
      if (end > start) {
        runs.add((start: start, end: end, style: style, shown: shown));
      }
    }

    var offset = 0;
    final lines = text.split('\n');
    final code = linesInCode(lines);
    for (final (index, line) in lines.indexed) {
      if (code[index] || line.trimLeft().startsWith('|')) {
        add(
          offset,
          offset + line.length,
          monoMetaStyle(
            tokens,
            tokens.colors,
            base: base,
            color: tokens.colors.text.highEmphasis,
          ),
        );
      } else {
        var from = 0;
        var lineStyle = base;
        if (_heading.firstMatch(line) case final match?) {
          final sizes = tokens.typography.styles;
          lineStyle = switch (match.group(2)!.length) {
            1 => sizes.heading.heading3,
            2 => sizes.subtitle.subtitle1,
            _ => sizes.subtitle.subtitle2,
          }.copyWith(color: base.color);
          from = match.end;
          add(offset, offset + from, lineStyle, shown: _hidden * from);
        } else if (_question.firstMatch(line) case final match?) {
          from = match.end;
          lineStyle = base.copyWith(
            backgroundColor: tokens.colors.diff.replaced.surface,
          );
          questions.add(offset);
          add(offset, offset + 1, lineStyle, shown: _hidden);
          add(
            offset + 1,
            offset + from,
            lineStyle,
            shown: _hidden * (from - 1),
          );
        } else if (_bullet.firstMatch(line) case final match?) {
          final sign = match.group(1)!.length;
          from = match.end;
          add(
            offset,
            offset + from,
            base,
            shown: '${line.substring(0, sign)}•${match.group(3)}',
          );
        }
        _addWords(line, offset, from, lineStyle, tokens, add);
      }
      offset += line.length;
      if (offset < text.length) add(offset, offset + 1, base);
      offset++;
    }

    final composing = value.isComposingRangeValid && withComposing
        ? value.composing
        : TextRange.empty;
    return TextSpan(
      style: base,
      children: [
        for (final run in runs)
          // In the place of the one sign: it counts as one, as a letter does.
          if (run.end == run.start + 1 && questions.contains(run.start))
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: tokens.spacing.step3),
                child: Text(
                  context.messages.documentOpenQuestion,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            )
          else
            for (final part in _splitAt(run.start, run.end, composing))
              TextSpan(
                text: (run.shown ?? text.substring(run.start, run.end))
                    .substring(
                      part.start - run.start,
                      part.end - run.start,
                    ),
                style:
                    composing.isValid &&
                        part.start >= composing.start &&
                        part.end <= composing.end
                    ? run.style.copyWith(decoration: TextDecoration.underline)
                    : run.style,
              ),
      ],
    );
  }

  /// The words of [line] from [from] on, bold, italic and code set as such.
  void _addWords(
    String line,
    int offset,
    int from,
    TextStyle style,
    DsTokens tokens,
    void Function(int, int, TextStyle, {String? shown}) add,
  ) {
    final marks = [
      for (final (pattern, marked) in [
        (_code, monoMetaStyle(tokens, tokens.colors, base: style)),
        (
          _bold,
          style.copyWith(fontWeight: tokens.typography.weight.semiBold),
        ),
        (_italic, style.copyWith(fontStyle: FontStyle.italic)),
      ])
        for (final match in pattern.allMatches(line, from))
          (match: match, style: marked),
    ]..sort((a, b) => a.match.start.compareTo(b.match.start));
    var cursor = from;
    for (final (:match, style: marked) in marks) {
      // One inside another keeps the outer one's look.
      if (match.start < cursor) continue;
      final sign = match.group(1)!.length;
      final inside =
          selection.isValid &&
          selection.start <= offset + match.end &&
          selection.end >= offset + match.start;
      final signs = marked.copyWith(color: tokens.colors.text.lowEmphasis);
      final shown = inside ? null : _hidden * sign;
      add(offset + cursor, offset + match.start, style);
      add(
        offset + match.start,
        offset + match.start + sign,
        signs,
        shown: shown,
      );
      add(offset + match.start + sign, offset + match.end - sign, marked);
      add(offset + match.end - sign, offset + match.end, signs, shown: shown);
      cursor = match.end;
    }
    add(offset + cursor, offset + line.length, style);
  }

  static Iterable<TextRange> _splitAt(int start, int end, TextRange cut) sync* {
    var from = start;
    for (final at in [
      if (cut.isValid) ...[cut.start, cut.end],
      end,
    ]) {
      if (at <= from || at > end) continue;
      yield TextRange(start: from, end: at);
      from = at;
    }
  }

  /// Makes the line the cursor is in a heading, or a plain line again.
  void toggleHeading() => _editLines((lines) {
    final on = lines.every(_heading.hasMatch);
    return [
      for (final line in lines)
        if (on)
          line.replaceFirst(_heading, '')
        else
          '## ${line.replaceFirst(_marker, '')}',
    ];
  }, firstOnly: true);

  /// Makes the lines the selection touches list items, or plain lines again.
  void toggleList() => _editLines((lines) {
    final on = lines.every(_bullet.hasMatch);
    return [
      for (final line in lines)
        if (on)
          line.replaceFirst(_bullet, '')
        else
          '- ${line.replaceFirst(_marker, '')}',
    ];
  });

  void _editLines(
    List<String> Function(List<String> lines) edit, {
    bool firstOnly = false,
  }) {
    final at = _selected;
    final start = _lineStart(text, at.start);
    // Selected up to the start of a line, that line is not in it.
    final last = !at.isCollapsed && text[at.end - 1] == '\n'
        ? at.end - 1
        : at.end;
    final end = _lineEnd(text, firstOnly ? at.start : last);
    final before = text.substring(start, end);
    final after = edit(before.split('\n')).join('\n');
    final moved = after.length - before.length;
    value = TextEditingValue(
      text: text.replaceRange(start, end, after),
      selection: at.isCollapsed
          ? TextSelection.collapsed(
              offset: math.max(start, at.start + moved),
            )
          : TextSelection(
              baseOffset: start,
              extentOffset: start + after.length,
            ),
    );
  }

  /// Makes the selected words, or the word the cursor is in, bold — or plain
  /// again.
  void toggleBold() {
    var TextSelection(:start, :end) = _selected;
    if (start == end) {
      final word = RegExp(r'\S+')
          .allMatches(text)
          .where((match) => match.start <= start && match.end >= start)
          .firstOrNull;
      if (word != null) (start, end) = (word.start, word.end);
    } else {
      // Bold has no space at its edges.
      final picked = text.substring(start, end);
      if (picked.trim().isEmpty) return;
      start += picked.length - picked.trimLeft().length;
      end -= picked.length - picked.trimRight().length;
    }
    final words = text.substring(start, end);
    // Bold stops at the end of a line.
    if (words.contains('\n')) return;
    final isMarked =
        words.length > 4 && words.startsWith('**') && words.endsWith('**');
    final isInside =
        start >= 2 &&
        end + 2 <= text.length &&
        text.substring(start - 2, start) == '**' &&
        text.substring(end, end + 2) == '**';
    if (isInside) (start, end) = (start - 2, end + 2);
    final after = isMarked
        ? words.substring(2, words.length - 2)
        : isInside
        ? words
        : '**$words**';
    final sign = isMarked || isInside ? 0 : 2;
    value = TextEditingValue(
      text: text.replaceRange(start, end, after),
      selection: TextSelection(
        baseOffset: start + sign,
        extentOffset: start + after.length - sign,
      ),
    );
  }

  TextSelection get _selected => selection.isValid
      ? selection
      : TextSelection.collapsed(offset: text.length);
}

/// Whatever makes a line something else than plain.
final _marker = RegExp(
  r'^( {0,3}#{1,6} +| *[-*+] +| *\d{1,9}[.)] +)',
);

int _lineStart(String text, int offset) =>
    offset == 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;

int _lineEnd(String text, int offset) {
  final end = text.indexOf('\n', offset);
  return end < 0 ? text.length : end;
}

/// Whether the line at [start] stands in fenced code, where signs are just that.
bool _isInCode(String text, int start) =>
    linesInCode(text.substring(0, _lineEnd(text, start)).split('\n')).last;

/// Keeps typing in step with what [MarkdownEditingController] shows: Enter goes
/// on with a list and ends it on an empty item, Backspace at the start of a
/// heading or an item takes away what made it one, and nothing lands among the
/// signs that are out of sight. Code is typed as it is.
class MarkdownTypingFormatter extends TextInputFormatter {
  const new();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final at = oldValue.selection;
    if (!at.isValid || !at.isCollapsed) return newValue;
    final old = oldValue.text;
    final start = _lineStart(old, at.start);
    final line = old.substring(start, _lineEnd(old, at.start));
    final hidden =
        (_heading.firstMatch(line) ?? _question.firstMatch(line))?.end ?? 0;
    final item = _bullet.firstMatch(line) ?? _numbered.firstMatch(line);
    final prefix = math.max(hidden, item?.end ?? 0);
    if (prefix == 0 || _isInCode(old, start)) return newValue;
    final typed = newValue.text.length - old.length;

    // One character gone before the cursor.
    if (typed == -1 &&
        at.start > start &&
        at.start <= start + prefix &&
        newValue.text == old.replaceRange(at.start - 1, at.start, '')) {
      return TextEditingValue(
        text: old.replaceRange(start, start + prefix, ''),
        selection: TextSelection.collapsed(offset: start),
      );
    }
    if (typed <= 0) return newValue;
    final added = newValue.text.substring(
      at.start,
      math.min(newValue.text.length, at.start + typed),
    );
    if (newValue.text != old.replaceRange(at.start, at.start, added)) {
      return newValue;
    }
    if (added == '\n' && item != null && at.start >= start + prefix) {
      if (line.substring(prefix).trim().isEmpty) {
        return TextEditingValue(
          text: old.replaceRange(start, start + line.length, ''),
          selection: TextSelection.collapsed(offset: start),
        );
      }
      final next = _bullet.hasMatch(line)
          ? line.substring(0, prefix)
          : '${item.group(1)}${int.parse(item.group(2)!) + 1}'
                '${item.group(3)}${item.group(4)}';
      return TextEditingValue(
        text: old.replaceRange(at.start, at.start, '\n$next'),
        selection: TextSelection.collapsed(offset: at.start + 1 + next.length),
      );
    }
    if (!added.startsWith('\n') && at.start < start + hidden) {
      return TextEditingValue(
        text: old.replaceRange(start + hidden, start + hidden, added),
        selection: TextSelection.collapsed(
          offset: start + hidden + added.length,
        ),
      );
    }
    return newValue;
  }
}
