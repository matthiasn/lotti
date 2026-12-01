import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Restores version [versionId] over [baseVersionId] — the version the
/// document shows — by writing its text as the next version by the user
/// (`TaskDocumentRepository.restore`), and says how it went: restored, or
/// refused because another version landed meanwhile, or not saved.
///
/// The one way a version is restored, from History and from a review, so
/// both say the same thing the same way. The toast is shown through the
/// messenger read before the write, so it still appears when the surface
/// that asked has closed in the meantime.
///
/// A restore that was written offers Undo on its toast, for as long as the
/// toast counts down: one tap puts back the version the document showed
/// ([baseVersionId]) over the one just written. Nothing is lost either way
/// — every version stays in History — so the undo's own toast offers none.
/// An undo whose write throws says it did not save, and Undo works once:
/// a second tap while the first write runs starts nothing.
///
/// True when the version was written; the caller then leaves for the page,
/// which shows the restored text.
Future<bool> restoreTaskDocumentVersion(
  BuildContext context,
  TaskDocumentRepository repository, {
  required String versionId,
  required String? baseVersionId,
}) => _restore(
  ScaffoldMessenger.of(context),
  context.messages,
  repository,
  versionId: versionId,
  baseVersionId: baseVersionId,
  undoable: true,
);

Future<bool> _restore(
  ScaffoldMessengerState messenger,
  AppLocalizations messages,
  TaskDocumentRepository repository, {
  required String versionId,
  required String? baseVersionId,
  required bool undoable,
}) async {
  final result = await repository.restore(
    versionId: versionId,
    baseVersionId: baseVersionId,
  );
  final written = result.status == TaskDocumentWriteStatus.written;
  final restored = result.version?.id;
  // The toast stays while a slow write runs, so its button could be tapped
  // again: only the first tap restores.
  var undone = false;
  // Back to what the document showed, over what was just written.
  final undo = undoable && written && baseVersionId != null && restored != null
      ? ToastAction(
          label: messages.designSystemUndoLabel,
          // Nobody awaits a toast's button, so the undo answers for itself:
          // a write that throws is said here, as any restore that did not
          // save.
          onPressed: () async {
            if (undone) return;
            undone = true;
            try {
              await _restore(
                messenger,
                messages,
                repository,
                versionId: baseVersionId,
                baseVersionId: restored,
                undoable: false,
              );
            } on Exception {
              messenger.showDesignSystemToast(
                tone: DesignSystemToastTone.error,
                title: messages.saveFailedRetry,
                clearQueue: true,
              );
            }
          },
        )
      : null;
  messenger.showDesignSystemToast(
    tone: written ? DesignSystemToastTone.success : DesignSystemToastTone.error,
    title: switch (result.status) {
      TaskDocumentWriteStatus.written => messages.taskDocumentsRestored,
      TaskDocumentWriteStatus.stale => messages.taskDocumentsRestoreStale,
      TaskDocumentWriteStatus.missing ||
      TaskDocumentWriteStatus.failed => messages.saveFailedRetry,
    },
    action: undo,
    countdown: undo != null,
    clearQueue: true,
  );
  return written;
}
