import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';

/// The document being typed in on its page; `isNew` while it was only made to
/// be written by hand, and leaving it empty takes it away again. `line` is the
/// one the cursor starts at the end of. `session` tells it from an earlier time
/// the same document was open.
typedef DocumentEditing = ({
  TaskDocumentKey document,
  bool isNew,
  DocumentLine? line,
  int session,
});

/// Which document its page shows open to be typed in; null while none is. In
/// memory only: the next launch opens a document to be read.
final NotifierProvider<DocumentEditingController, DocumentEditing?>
documentEditingProvider =
    NotifierProvider<DocumentEditingController, DocumentEditing?>(
      DocumentEditingController.new,
      name: 'documentEditingProvider',
    );

class DocumentEditingController extends Notifier<DocumentEditing?> {
  @override
  DocumentEditing? build() => null;

  void open(
    TaskDocumentKey document, {
    bool isNew = false,
    DocumentLine? line,
  }) => state = (
    document: document,
    isNew: isNew,
    line: line,
    session: ++_sessions,
  );

  int _sessions = 0;

  /// Whether [editing] is still the one going on.
  bool isOn(DocumentEditing editing) => ref.mounted && state == editing;

  void close() {
    if (ref.mounted) state = null;
  }
}

/// The change a document's page marks in the text: the version that made it.
/// Null while none is — once the user has left the page, asked for the next
/// change, or gone back.
final NotifierProvider<DocumentChangeShownController, DocumentReviewKey?>
documentChangeShownProvider =
    NotifierProvider<DocumentChangeShownController, DocumentReviewKey?>(
      DocumentChangeShownController.new,
      name: 'documentChangeShownProvider',
    );

class DocumentChangeShownController extends Notifier<DocumentReviewKey?> {
  @override
  DocumentReviewKey? build() => null;

  // A command, as opening a review is.
  // ignore: use_setters_to_change_properties
  void show(DocumentReviewKey change) => state = change;

  bool isOf(String documentId) =>
      ref.mounted && state?.documentId == documentId;

  void clear() {
    if (ref.mounted) state = null;
  }
}
