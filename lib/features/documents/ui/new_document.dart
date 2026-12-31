import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Starts a new document of task [taskId], which is a conversation: the task's
/// chat opens and asks what is needed. The document is written from there, and
/// stays with that chat for every change after it.
///
/// Without anyone to talk to — no agent on the task, or the chat switched off —
/// an empty document opens to be written by hand.
Future<void> startNewDocument(
  BuildContext context, {
  required String taskId,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final title = context.messages.taskDocumentsNew;
  final scope = QueryScope(kind: QueryScopeKind.task, id: taskId);
  String? agentId;
  if (container.read(queryChatEnabledProvider)) {
    // Held while it is read: nothing on screen has to be watching it.
    final target = container.listen(
      queryChatTargetProvider(scope).future,
      (_, _) {},
    );
    try {
      agentId = (await target.read()).agent?.id;
    } on Exception {
      // The task cannot be talked about now; it can still be written on.
    } finally {
      target.close();
    }
  }
  if (!context.mounted) return;
  if (agentId == null) return writeDocumentByHand(context, taskId: taskId);
  await container
      .read(
        queryChatControllerProvider((agentId: agentId, scope: scope)).notifier,
      )
      .startDocument(title: title);
  container.read(queryPaneOpenProvider(scope).notifier).open = true;
}

/// Makes an empty document of task [taskId] and opens it to be typed in.
Future<void> writeDocumentByHand(
  BuildContext context, {
  required String taskId,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messages = context.messages;
  final repository = container.read(taskDocumentRepositoryProvider);
  final document = await repository.create(
    taskId: taskId,
    title: messages.taskDocumentsUntitled,
  );
  if (!context.mounted) {
    // Nobody is there to write in it.
    if (document != null) await repository.delete(document.id);
    return;
  }
  if (document == null) {
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: messages.saveFailedRetry,
    );
    return;
  }
  container.read(documentEditingProvider.notifier).open((
    taskId: taskId,
    documentId: document.id,
  ), isNew: true);
  container
          .read(
            queryPaneOpenProvider(
              QueryScope(kind: QueryScopeKind.task, id: taskId),
            ).notifier,
          )
          .open =
      false;
  openTaskDocument(context, taskId: taskId, documentId: document.id);
}
