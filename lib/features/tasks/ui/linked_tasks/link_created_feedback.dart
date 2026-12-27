import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:material_ui/material_ui.dart';

/// How long the undo offer stays reachable.
///
/// Longer than the toast default: this is the only recovery from a link that
/// commits on a single tap, and it arrives at the bottom of the window while
/// the eye is still on the modal that was just dismissed. At large
/// accessibility text sizes four seconds is not enough to read it and reach
/// Undo. The countdown strip makes the remaining window visible rather than
/// leaving it to be guessed.
const _undoWindow = Duration(seconds: 10);

/// Confirms a link that was just created, and offers to take it back.
///
/// Picking a task in the link and blocker pickers commits on the single tap
/// that selects it — deliberately, since that speed is the point of the flow.
/// The cost is a mis-tap, or the right task under the wrong relation, so
/// undoing it is one more tap.
///
/// [createdTask] is the task as it was created, when the same sheet created
/// it: Undo then takes the task back too, unless it was changed meanwhile.
///
/// Shown on [messenger] rather than the modal's own context because the modal
/// pops as part of committing — capture the messenger before popping. For the
/// same reason it takes [messages] and the resolved [title] rather than a
/// `BuildContext`: a link can commit after the sheet that started it is gone
/// (dismissed while the write was in flight), and the confirmation still has
/// to be sayable.
void showLinkCreatedFeedback({
  required AppLocalizations messages,
  required String title,
  required ScaffoldMessengerState messenger,
  required JournalRepository repository,
  required DirectedRelation relation,
  required String fromId,
  required String toId,
  required String linkedTaskTitle,
  Task? createdTask,
}) {
  _showUndoToast(
    messages: messages,
    messenger: messenger,
    title: title,
    description: linkedTaskTitle,
    // Same triple the link was written under, so undo can only ever remove
    // the edge this message is about — not some other relationship the two
    // tasks also hold.
    undo: () async {
      final removed = await repository.removeTypedLink(
        fromId: fromId,
        toId: toId,
        linkType: entryLinkTypeDbName(relation.type),
      );
      // A count, not a bool: zero rows means the link was already gone or
      // never matched, which is a failed undo that threw nothing.
      if (removed <= 0) return false;
      if (createdTask == null) return true;
      var isKept = false;
      final isDeleted = await repository.deleteJournalEntity(
        createdTask.id,
        onlyIf: () async {
          isKept = !await _isUntouched(repository, createdTask);
          return !isKept;
        },
      );
      return isDeleted || isKept;
    },
  );
}

/// Whether nothing was written into or linked from [created] since.
Future<bool> _isUntouched(JournalRepository repository, Task created) async {
  final stored = await repository.getJournalEntityById(created.id);
  if (stored is! Task || stored.data != created.data) return false;
  // A label, a star, a category or privacy is a change too; only the write
  // stamps may differ.
  final meta = stored.meta.copyWith(
    updatedAt: created.meta.updatedAt,
    vectorClock: created.meta.vectorClock,
  );
  if (meta != created.meta) return false;
  if (stored.entryText?.plainText.trim().isNotEmpty ?? false) return false;
  final linked = await repository.getLinkedEntitiesIncludingPrivate(
    linkedTo: created.id,
  );
  return linked.isEmpty;
}

/// Removes one link between two tasks and offers to put it back.
Future<void> removeTaskLinkWithUndo({
  required AppLocalizations messages,
  required ScaffoldMessengerState messenger,
  required JournalRepository repository,
  required PersistenceLogic persistence,
  required EntryLinkType type,
  required String fromId,
  required String toId,
  required String linkedTaskTitle,
}) async {
  var removed = 0;
  try {
    removed = await repository.removeTypedLink(
      fromId: fromId,
      toId: toId,
      linkType: entryLinkTypeDbName(type),
    );
  } catch (_) {
    // Said below, like a removal that matched nothing.
  }
  if (removed <= 0) {
    showLinkFailureMessage(
      messenger: messenger,
      message: messages.unlinkTaskFailedMessage,
    );
    return;
  }
  _showUndoToast(
    messages: messages,
    messenger: messenger,
    title: messages.linkedTasksRemoved,
    description: linkedTaskTitle,
    failure: messages.linkCreateFailedMessage,
    undo: () => persistence.createLink(
      fromId: fromId,
      toId: toId,
      linkType: type,
    ),
  );
}

void _showUndoToast({
  required AppLocalizations messages,
  required ScaffoldMessengerState messenger,
  required String title,
  required String description,
  required Future<bool> Function() undo,
  String? failure,
}) {
  messenger.showDesignSystemToast(
    tone: DesignSystemToastTone.success,
    // What happened in the title, the task in the description: the toast caps
    // its title at one line, and a real task title runs past it.
    title: title,
    description: description,
    duration: _undoWindow,
    countdown: true,
    replaceCurrent: true,
    action: ToastAction(
      label: messages.linkCreatedUndo,
      onPressed: () async {
        // Dismiss first: without it the confirmation, its live Undo control
        // and the draining countdown all stayed on screen asserting something
        // that no longer holds — and the control could be pressed again.
        messenger.hideCurrentSnackBar();
        // Awaited and reported: fire-and-forget made a failed undo
        // indistinguishable from a successful one, on the one control whose
        // entire job is taking something back.
        var undone = false;
        try {
          undone = await undo();
        } catch (_) {
          // Reported below.
        }
        if (!undone) {
          showLinkFailureMessage(
            messenger: messenger,
            message: failure ?? messages.unlinkTaskFailedMessage,
          );
        }
      },
    ),
  );
}

/// Reports a failure in the linking flow.
///
/// On the design system's own error toast rather than a hand-built SnackBar:
/// a rejected cycle, a failed unlink, a failed retype and a failed undo all
/// arrived on the same slab as the "link created" confirmation, tinted by
/// whichever colour scheme the user happens to have chosen. The one moment
/// the flow has to say *no* looked exactly like the moment it says yes — and
/// a hand-picked ink on an alert fill was near-black on dark red in light
/// theme. The component owns both the tone and its on-colour.
void showLinkFailureMessage({
  required ScaffoldMessengerState messenger,
  required String message,
}) {
  messenger.showDesignSystemToast(
    tone: DesignSystemToastTone.error,
    title: message,
    replaceCurrent: true,
  );
}
