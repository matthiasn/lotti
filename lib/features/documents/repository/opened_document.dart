import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';

/// A document as it was when the user opened it to type in it, which is what
/// their text is saved over.
///
/// A save writes one version of the user's, over exactly the version they
/// started from. When the document moved on meanwhile — another device, a
/// version a model wrote — it is refused once; saving again is then the user's
/// choice to keep their text, over the newer version, which stays among the
/// versions. Nothing is written when nothing changed.
class OpenedDocument {
  new _(this._repository, this.id, this.title, this.markdown, this._base);

  /// [document] as it was just made: empty, whatever another device has written
  /// into it since, so that a save over that is refused once like any other.
  new created(this._repository, TaskDocumentEntry document)
    : id = document.id,
      title = document.data.title,
      markdown = '';

  /// Reads [document] again rather than trusting the row it came from: what the
  /// user starts from is what a save must be written over.
  static Future<OpenedDocument> open(
    TaskDocumentRepository repository,
    TaskDocumentEntry document,
  ) async {
    final stored = await repository.document(document.id) ?? document;
    final version = await repository.currentVersion(stored);
    return OpenedDocument._(
      repository,
      stored.id,
      stored.data.title,
      version?.data.markdown ?? '',
      version?.id,
    );
  }

  final TaskDocumentRepository _repository;
  final String id;
  final String title;
  final String markdown;
  String? _base;

  bool isChangedBy({required String title, required String markdown}) =>
      title.trim() != this.title || markdown != this.markdown;

  Future<TaskDocumentWriteStatus> save({
    required String title,
    required String markdown,
  }) async {
    final newTitle = title.trim() == this.title ? null : title.trim();
    if (newTitle == null && markdown == this.markdown) {
      return TaskDocumentWriteStatus.written;
    }
    final status = newTitle != null && markdown == this.markdown
        ? await _repository.rename(id, newTitle)
        : (await _repository.writeVersion(
            documentId: id,
            markdown: markdown,
            author: TaskDocumentAuthor.user,
            baseVersionId: _base,
            title: newTitle,
          )).status;
    if (status == TaskDocumentWriteStatus.stale) {
      _base = (await _repository.document(id))?.data.current?.id;
    }
    return status;
  }
}
