import 'package:flutter/foundation.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';

/// What a line of a read-along passage is, which decides how it is shown.
enum ReadAlongBlockKind { heading, item, paragraph }

/// One line of a [ReadAlongPassage]: its [kind] and where its words sit in
/// [ReadAlongPassage.text].
@immutable
class ReadAlongBlock {
  const new({required this.kind, required this.start, required this.end});

  final ReadAlongBlockKind kind;
  final int start;
  final int end;
}

/// A sentence of a [ReadAlongPassage]: where it sits in the passage's text.
typedef ReadAlongSentence = ({int start, int end});

final _heading = RegExp(r'^[ \t]*#{1,6}[ \t]+');
final _item = RegExp(r'^[ \t]*(?:[-*+]|\d+[.)])[ \t]+');
final _fence = RegExp(r'^([ \t]*)(`{3,}|~{3,})(.*)$');
final _rule = RegExp(r'^[-*_=\s]+$');
final _sentenceBreak = RegExp(
  r'(?<!Mr\.|Mrs\.|Ms\.|Dr\.|Prof\.)(?<!\b[A-Z]\.)(?<=[.!?])\s+',
);

/// A summary written as Markdown, as the voice speaks it and as the reader
/// follows it: [text] is what the voice gets — each line without its
/// Markdown ([withoutMarkdown]), line breaks kept so the voice pauses at
/// them — and [blocks] and [sentences] say where each line and sentence of
/// it sits, so a view can show the words the voice is on.
///
/// Every non-empty line is its own block: agent reports put one thought per
/// line, so lines are not merged into paragraphs.
@immutable
class ReadAlongPassage {
  const new _(this.text, this.blocks, this.sentences);

  factory fromMarkdown(String markdown) {
    final lines = <String>[];
    final blocks = <ReadAlongBlock>[];
    final sentences = <ReadAlongSentence>[];
    var offset = 0;
    // The open fence's marker: closed only by as long a run of the same
    // character with nothing after it.
    String? fence;
    for (final raw in markdown.trim().split('\n')) {
      // A code fence is not said; what it holds is, as written.
      final marker = _fence.firstMatch(raw);
      if (marker != null) {
        final run = marker.group(2)!;
        final rest = marker.group(3)!;
        final opens = fence == null && !(run[0] == '`' && rest.contains('`'));
        // Indented four or more, a fence-like line is the block's content.
        final closes =
            fence != null &&
            marker.group(1)!.length <= 3 &&
            run[0] == fence[0] &&
            run.length >= fence.length &&
            rest.trim().isEmpty;
        if (opens || closes) {
          fence = opens ? run : null;
          continue;
        }
      }
      final inFence = fence != null;
      final kind = inFence
          ? ReadAlongBlockKind.paragraph
          : _heading.hasMatch(raw)
          ? ReadAlongBlockKind.heading
          : _item.hasMatch(raw)
          ? ReadAlongBlockKind.item
          : ReadAlongBlockKind.paragraph;
      // A fence's lines keep their indentation and blank lines, as written.
      final stripped = inFence ? raw.trimRight() : withoutMarkdown(raw).trim();
      // A rule (`---`) is drawn, not said.
      final line = !inFence && _rule.hasMatch(stripped) ? '' : stripped;
      // One blank line keeps a pause; more say nothing more.
      if (!inFence && line.isEmpty && (lines.isEmpty || lines.last.isEmpty)) {
        continue;
      }
      if (line.isNotEmpty) {
        blocks.add(
          ReadAlongBlock(kind: kind, start: offset, end: offset + line.length),
        );
        var from = 0;
        for (final gap in _sentenceBreak.allMatches(line)) {
          sentences.add((start: offset + from, end: offset + gap.start));
          from = gap.end;
        }
        sentences.add((start: offset + from, end: offset + line.length));
      }
      lines.add(line);
      offset += line.length + 1;
    }
    if (lines.isNotEmpty && lines.last.isEmpty) lines.removeLast();
    return ReadAlongPassage._(lines.join('\n'), blocks, sentences);
  }

  /// The words the voice speaks.
  final String text;

  /// The passage's lines, in order.
  final List<ReadAlongBlock> blocks;

  /// The passage's sentences, in order; none crosses a line.
  final List<ReadAlongSentence> sentences;

  /// The sentence being spoken at [position], given [timeOf] — when the
  /// character at an offset of [text] is spoken — or -1 before the first.
  int sentenceAt(Duration position, Duration? Function(int offset) timeOf) {
    var current = -1;
    for (var i = 0; i < sentences.length; i++) {
      final start = timeOf(sentences[i].start);
      if (start == null || start > position) break;
      current = i;
    }
    return current;
  }
}
