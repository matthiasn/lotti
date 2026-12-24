import 'package:lotti/classes/task_document_data.dart';

/// A piece of a report's text: a sentence the agent wrote, or, without a
/// `passage`, the user's own words.
typedef DocumentTextPiece = ({String text, DocumentPassage? passage});

/// The [passages] whose sentence still stands in [markdown] word for word, in
/// the order they stand there. A sentence the user changed is theirs from then
/// on. One that is only left as a part of another sentence is gone as well, so
/// that each passage kept has a place of its own in `documentPieces`.
List<DocumentPassage> passagesStillIn(
  String markdown,
  List<DocumentPassage> passages,
) => [
  for (final piece in documentPieces(markdown, passages)) ?piece.passage,
];

/// [text] cut into the sentences of [passages] and what stands between them.
/// Joined, the pieces are [text] again.
List<DocumentTextPiece> documentPieces(
  String text,
  List<DocumentPassage> passages,
) {
  final pieces = <DocumentTextPiece>[];
  // Where a sentence stands twice, each of its passages takes one place.
  final taken = <(int, int, DocumentPassage)>[];
  // The longest first, so that a sentence inside another does not cut it.
  for (final passage in [
    ...passages,
  ]..sort((a, b) => b.text.length.compareTo(a.text.length))) {
    if (passage.text.isEmpty) continue;
    var at = text.indexOf(passage.text);
    while (at >= 0) {
      final end = at + passage.text.length;
      if (!taken.any((it) => at < it.$2 && end > it.$1)) {
        taken.add((at, end, passage));
        break;
      }
      at = text.indexOf(passage.text, at + 1);
    }
  }
  taken.sort((a, b) => a.$1.compareTo(b.$1));
  var from = 0;
  for (final (start, end, passage) in taken) {
    if (start > from) {
      pieces.add((text: text.substring(from, start), passage: null));
    }
    pieces.add((text: passage.text, passage: passage));
    from = end;
  }
  if (from < text.length) {
    pieces.add((text: text.substring(from), passage: null));
  }
  return pieces;
}

/// Whether nothing says where [passage] comes from, and the user has not said
/// that it is right.
bool isUnsourced(DocumentPassage passage) =>
    passage.sourceIds.isEmpty && !passage.confirmed;

/// [markdown] and its [passages] with the piece at [index] of `documentPieces`
/// put as [replacement], which is the user's own from then on — or taken out,
/// with the space it leaves, when that is empty.
({String markdown, List<DocumentPassage> passages}) replacePiece(
  String markdown,
  List<DocumentPassage> passages,
  int index,
  String replacement,
) {
  final pieces = documentPieces(markdown, passages);
  final before = pieces.take(index).map((it) => it.text).join();
  final after = pieces.skip(index + 1).map((it) => it.text).join();
  final words = replacement.trim();
  final text = words.isEmpty
      ? '${before.replaceFirst(RegExp(r'[ \t]+$'), '')}'
            '${before.trim().isEmpty ? after.trimLeft() : after}'
      : '$before$words$after';
  return (
    markdown: text.replaceAll(RegExp(r'\n[ \t]*\n\s*\n'), '\n\n').trim(),
    passages: [
      for (final (at, piece) in pieces.indexed)
        if (at != index) ?piece.passage,
    ],
  );
}

/// [passages] of [markdown] with the piece at [index] of `documentPieces`
/// confirmed by the user.
List<DocumentPassage> confirmPiece(
  String markdown,
  List<DocumentPassage> passages,
  int index,
) => [
  for (final (at, piece) in documentPieces(markdown, passages).indexed)
    if (piece.passage case final passage?)
      passage.copyWith(confirmed: passage.confirmed || at == index),
];
