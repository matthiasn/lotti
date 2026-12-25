import 'dart:convert';

import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/repository/ai_tool_call_processor.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';

/// A report's text and the sentences in it that a model wrote.
typedef EventReportText = ({String markdown, List<DocumentPassage> passages});

/// One entry a report can be written from: what the model reads of it, under
/// the number its sentences name.
typedef EventReportSource = ({String id, String text});

/// Reads the report out of the model's [answer], with [sources] by their
/// numbers; null when it holds no sentence.
///
/// Of the report it was given as [current], the answer keeps parts by their
/// number, and what it does not name is gone. A sentence made from others rests
/// on what they rested on.
EventReportText? parseEventReport(
  String answer,
  List<EventReportSource> sources, {
  EventReportText? current,
}) {
  final json = _answerObject(answer);
  if (json == null) return null;
  final parts = current == null
      ? const <DocumentTextPiece>[]
      : eventReportParts(current);
  final kept = <int>{};

  DocumentTextPiece? read(Object? json) {
    if (json is! Map) return null;
    final text = switch (json['text']) {
      final String text => _squash(text),
      _ => '',
    };
    final named = {
      for (final value in _list(json['sources']))
        if (_number(value) case final number?
            when number > 0 && number <= sources.length)
          sources[number - 1].id,
    };
    // One that comes back word for word is the one it was.
    final number =
        _number(json['keep']) ??
        parts.indexWhere((it) => it.text.trim() == text) + 1;
    if (number > 0 && number <= parts.length) {
      if (!kept.add(number)) return null;
      final (text: words, :passage) = parts[number - 1];
      return (
        text: words.trim(),
        passage: passage?.copyWith(
          sourceIds: {...passage.sourceIds, ...named}.toList(),
        ),
      );
    }
    if (text.isEmpty) return null;
    return (
      text: text,
      passage: DocumentPassage(
        text: text,
        sourceIds: {
          for (final value in _list(json['from']))
            if (_number(value) case final number? when number > 0)
              ...?parts.elementAtOrNull(number - 1)?.passage?.sourceIds,
          ...named,
        }.toList(),
      ),
    );
  }

  final asked = _list(json['paragraphs']);
  // One paragraph is sometimes given without the list around it.
  final paragraphs = [
    for (final paragraph in asked.any((it) => it is Map) ? [asked] : asked)
      [for (final sentence in _list(paragraph)) ?read(sentence)],
  ];
  final own = [
    for (final piece in paragraphs.expand((it) => it))
      if (piece.passage == null) piece.text,
  ];
  final blocks = <List<DocumentTextPiece>>[];
  for (final paragraph in paragraphs) {
    var isNew = true;
    for (final piece in paragraph) {
      // What the user wrote is not said a second time, as nothing would tell
      // the two apart afterwards.
      if (piece.passage != null &&
          own.any((words) => words.contains(piece.text)) &&
          !parts.any((it) => it.passage?.text == piece.text)) {
        continue;
      }
      // A heading or a list of the user's stands alone.
      final isBlock =
          piece.passage == null && _markdownBlock.hasMatch(piece.text);
      if (isNew || isBlock) blocks.add([]);
      blocks.last.add(piece);
      isNew = isBlock;
    }
  }
  if (blocks.isEmpty) return null;
  final prose = blocks
      .map((it) => it.map((piece) => piece.text).join(' '))
      .join('\n\n');
  // Nothing but the space in it would differ: that is no change.
  final markdown =
      current != null && _spaced(current.markdown) == _spaced(prose)
      ? current.markdown
      : prose;
  return (
    markdown: markdown,
    passages: passagesStillIn(markdown, [
      for (final piece in blocks.expand((it) => it)) ?piece.passage,
    ]),
  );
}

final _markdownBlock = RegExp(r'^\s*([#>*+|-]|\d+[.)])\s|\n');

String _squash(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

String _spaced(String markdown) =>
    markdown.trim().split(RegExp(r'\n\s*\n')).map(_squash).join('\n\n');

/// The parts of [text] a model can keep, in the order of their numbers: each
/// sentence it wrote itself, and each paragraph's stretch of the user's words.
List<DocumentTextPiece> eventReportParts(EventReportText text) => [
  for (final piece in _split(text))
    if (piece.text.trim().isNotEmpty) piece,
];

/// [text] as a revising model reads it: every part with its number, and whether
/// it is the user's own.
String numberedEventReport(EventReportText text) =>
    eventReportParts(text).indexed
        .map((it) {
          final (index, part) = it;
          final own = part.passage?.confirmed ?? true;
          return '${index + 1}. ${part.text.trim()}'
              '${own ? " [the user's own words]" : ''}';
        })
        .join('\n');

/// [text] in its pieces, the user's own words cut at each paragraph so that each
/// can be kept by itself.
Iterable<DocumentTextPiece> _split(EventReportText text) sync* {
  for (final piece in documentPieces(text.markdown, text.passages)) {
    if (piece.passage != null) {
      yield piece;
      continue;
    }
    var from = 0;
    for (final gap in RegExp(r'\n\s*\n').allMatches(piece.text)) {
      if (gap.start > from) {
        yield (text: piece.text.substring(from, gap.start), passage: null);
      }
      yield (text: gap.group(0)!, passage: null);
      from = gap.end;
    }
    if (from < piece.text.length) {
      yield (text: piece.text.substring(from), passage: null);
    }
  }
}

Map<String, dynamic>? _answerObject(String answer) {
  for (final candidate in extractJsonObjects(answer)) {
    try {
      final json = jsonDecode(candidate);
      if (json is Map<String, dynamic> && json['paragraphs'] is List) {
        return json;
      }
    } on FormatException {
      continue;
    }
  }
  return null;
}

List<dynamic> _list(Object? json) => json is List ? json : const [];

int? _number(Object? json) => switch (json) {
  final num value => value.toInt(),
  final String value => int.tryParse(value.trim()),
  _ => null,
};
