import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document_sheet.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The "Add" sheet's row that adds a new document to task [taskId], by hand
/// or with a writing skill: it closes the sheet and opens
/// [showNewDocumentSheet]. The task's Documents section appears with the
/// first document, so this row is the way to it.
class NewDocumentItem extends StatelessWidget {
  const new(this.taskId, {super.key});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.description,
      title: context.messages.taskDocumentsAddAction,
      subtitle: context.messages.taskDocumentsAddActionHint,
      // Chevron, not plus: the row opens a sheet rather than adding in
      // place.
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        Navigator.of(context).pop();
        await showNewDocumentSheet(context, taskId: taskId);
      },
    );
  }
}

/// The documents feature's create-entry action for a task (wired into
/// `JournalDetailSlots.taskCreateActions`): offered while task documents are
/// switched on, on every task, since a task can hold any number of
/// documents.
Widget? newDocumentAction(WidgetRef ref, String taskId) =>
    ref.watch(taskDocumentsEnabledProvider) ? NewDocumentItem(taskId) : null;
