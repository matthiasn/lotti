import 'dart:convert';
import 'dart:math' as math;

import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/repository/ai_tool_call_processor.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';

/// A report's text and the sentences in it that a model wrote.
typedef EventReportText = ({String markdown, List<DocumentPassage> passages});

/// One entry a report can be written from: what the model reads of it, under
/// the number its sentences name.
typedef EventReportSource = ({String id, String text});

/// Reads a first draft out of the model's [answer], with [sources] by their
/// numbers; null when it holds no sentence.
EventReportText? parseEventReport(
  String answer,
  List<EventReportSource> sources,
) {
  final json = _answerObject(answer, 'paragraphs');
  if (json == null) return null;
  final passages = <DocumentPassage>[];
  final paragraphs = <String>[];
  for (final paragraph in _list(json['paragraphs'])) {
    final sentences = _sentences(paragraph, sources);
    if (sentences.isEmpty) continue;
    passages.addAll(sentences);
    paragraphs.add(sentences.map((it) => it.text).join(' '));
  }
  return paragraphs.isEmpty
      ? null
      : (markdown: paragraphs.join('\n\n'), passages: passages);
}

/// The parts of [text] a model can place a change at, in the order of their
/// numbers: each sentence it wrote itself, and each paragraph's stretch of the
/// user's own words.
List<DocumentTextPiece> eventReportParts(EventReportText text) => [
  for (final piece in _split(text))
    if (piece.text.trim().isNotEmpty) piece,
];

/// [text] as a revising model reads it: every part with its number, and
/// whether it may replace it.
String numberedEventReport(EventReportText text) =>
    eventReportParts(text).indexed
        .map((it) {
          final (index, part) = it;
          final own = part.passage?.confirmed ?? true;
          return '${index + 1}. ${part.text.trim()}'
              '${own ? " [the user's own words]" : ''}';
        })
        .join('\n');

/// Works the changes of the model's [answer] into [text]; null when the answer
/// cannot be read, or asks for changes of which none can be made. Only
/// sentences are added, and only a sentence the model wrote is ever replaced:
/// the user's own words and the sentences they confirmed stay, whatever the
/// answer says. What the user wrote is not said a second time, as nothing would
/// tell the two apart afterwards.
EventReportText? reviseEventReport(
  EventReportText text,
  String answer,
  List<EventReportSource> sources,
) {
  final json = _answerObject(answer, 'changes');
  if (json == null) return null;
  final before = <int, StringBuffer>{};
  final replaced = <int, String>{};
  final added = <DocumentPassage>[];
  final kept = [...text.passages];
  final parts = eventReportParts(text);
  final own = [
    for (final part in parts)
      if (part.passage == null) part.text,
  ];
  var isRepeating = false;
  final changes = _list(json['changes']);
  for (final change in changes) {
    if (change is! Map) continue;
    final asked = _sentences(change['sentences'], sources);
    final sentences = [
      for (final sentence in asked)
        if (!own.any((words) => words.contains(sentence.text))) sentence,
    ];
    isRepeating |= sentences.length < asked.length;
    if (asked.isEmpty) continue;
    // What the user already says takes the place of the model's sentence.
    final prose = sentences.isEmpty
        ? _nothing
        : sentences.map((it) => it.text).join(' ');
    final replace = _number(change['replace']);
    final place = _number(change['after']) ?? replace;
    if (place == null || place < 0) continue;
    // Past the end is at the end: what is said there is not lost.
    final after = math.min(place, parts.length);
    final target = replace == null || replace < 1
        ? null
        : parts.elementAtOrNull(replace - 1);
    if (target?.passage case final passage?
        when !passage.confirmed && !replaced.containsKey(replace)) {
      replaced[replace!] = prose;
      kept.remove(passage);
    } else if (sentences.isNotEmpty) {
      final breaks = change['newParagraph'] == true;
      before
          .putIfAbsent(after, StringBuffer.new)
          .write(
            after == 0
                ? '$prose${breaks ? '\n\n' : ' '}'
                : '${breaks ? '\n\n' : ' '}$prose',
          );
    }
    added.addAll(sentences);
  }
  if (added.isEmpty && changes.isNotEmpty && !isRepeating) return null;

  final result = StringBuffer(before[0] ?? '');
  var number = 0;
  for (final piece in _split(text)) {
    if (piece.text.trim().isEmpty) {
      result.write(piece.text);
      continue;
    }
    number++;
    final end = piece.text.trimRight().length;
    result
      ..write(replaced[number] ?? piece.text.substring(0, end))
      ..write(before[number] ?? '')
      ..write(piece.text.substring(end));
  }
  final markdown = _withoutNothing(result.toString());
  return (
    markdown: markdown,
    passages: passagesStillIn(markdown, [...kept, ...added]),
  );
}

/// Stands where a sentence was taken out, until the space around it is too.
const _nothing = '\u0000';

String _withoutNothing(String markdown) => !markdown.contains(_nothing)
    ? markdown
    : markdown
          .replaceAll(RegExp('[ \\t]*$_nothing'), '')
          .replaceAll(RegExp(r'\n[ \t]*\n\s*\n'), '\n\n')
          .trim();

/// [text] in its pieces, the user's own words cut at each paragraph so that a
/// change can go between two of them.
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

Map<String, dynamic>? _answerObject(String answer, String key) {
  for (final candidate in extractJsonObjects(answer)) {
    try {
      final json = jsonDecode(candidate);
      if (json is Map<String, dynamic> && json[key] is List) return json;
    } on FormatException {
      continue;
    }
  }
  return null;
}

List<DocumentPassage> _sentences(
  Object? json,
  List<EventReportSource> sources,
) => [
  for (final sentence in _list(json))
    if (sentence case {'text': final String text})
      if (text.replaceAll(RegExp(r'\s+'), ' ').trim() case final prose
          when prose.isNotEmpty)
        DocumentPassage(
          text: prose,
          sourceIds: {
            for (final value in _list(sentence['sources']))
              if (_number(value) case final number?
                  when number > 0 && number <= sources.length)
                sources[number - 1].id,
          }.toList(),
        ),
];

List<dynamic> _list(Object? json) => json is List ? json : const [];

int? _number(Object? json) => switch (json) {
  final num value => value.toInt(),
  final String value => int.tryParse(value.trim()),
  _ => null,
};
