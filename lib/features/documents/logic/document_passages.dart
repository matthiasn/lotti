import 'package:lotti/classes/task_document_data.dart';

/// A piece of a chapter's text: a sentence the agent wrote, or, without a
/// `passage`, the user's own words.
typedef DocumentTextPiece = ({String text, DocumentPassage? passage});

/// The [passages] whose sentence still stands in [markdown] word for word. A
/// sentence the user changed is theirs from then on.
List<DocumentPassage> passagesStillIn(
  String markdown,
  List<DocumentPassage> passages,
) => [
  for (final passage in passages)
    if (markdown.contains(passage.text)) passage,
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
