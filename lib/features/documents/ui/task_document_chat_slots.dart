import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/ui/query/document_chat_slots.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/agents/workflow/task_document_tool_handler.dart'
    show taskDocumentEffectRole;
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find what documents put into the chat by.
abstract final class TaskDocumentChatKeys {
  static const about = Key('document-chat-about');
  static const letGo = Key('document-chat-let-go');
  static const byHand = Key('document-chat-by-hand');
  static const see = Key('document-chat-see');
  static const undo = Key('document-chat-undo');
}

/// The documents feature's [DocumentChatSlots].
class TaskDocumentChatSlots implements DocumentChatSlots {
  const new();

  @override
  Widget writeByHand({required String taskId}) => _WriteByHand(taskId);

  @override
  Widget about({
    required String taskId,
    required List<String> documentIds,
    required VoidCallback onLetGo,
  }) => _About(
    taskId: taskId,
    documentIds: documentIds,
    onLetGo: onLetGo,
  );

  @override
  Widget written({
    required String taskId,
    required ChangeItem item,
    required String effectKey,
    required bool isLatest,
  }) => _Written(
    taskId: taskId,
    item: item,
    effectKey: effectKey,
    isLatest: isLatest,
  );
}

typedef _Applied = ({
  TaskDocumentEntry document,
  TaskDocumentVersionEntry version,
});

/// The version that effect `effectKey` wrote to one of the task's documents;
/// null when it wrote none, or the document is gone.
final FutureProviderFamily<_Applied?, ({String taskId, String effectKey})>
_appliedProvider = FutureProvider.autoDispose
    .family<_Applied?, ({String taskId, String effectKey})>((ref, key) async {
      final documents = ref.watch(taskDocumentsProvider(key.taskId));
      final repository = ref.read(taskDocumentRepositoryProvider);
      for (final document in documents.reversed) {
        final version = (await repository.versions(document.id))
            .firstWhereOrNull(
              (version) => version.data.changeEffectKey == key.effectKey,
            );
        if (version != null) return (document: document, version: version);
      }
      return null;
    });

/// Shows [document] from the chat: on the page that is there already where it
/// is that document's, and never behind a chat that lies over it.
void _showDocument(BuildContext context, TaskDocumentKey document) {
  if (QueryCompanion.isOverPage(context)) {
    ProviderScope.containerOf(context, listen: false)
            .read(
              queryPaneOpenProvider(
                QueryScope(kind: QueryScopeKind.task, id: document.taskId),
              ).notifier,
            )
            .open =
        false;
  }
  final page = context.findAncestorWidgetOfExactType<TaskDocumentPage>();
  if (page?.documentId == document.documentId) return;
  openTaskDocument(
    context,
    taskId: document.taskId,
    documentId: document.documentId,
  );
}

class _WriteByHand extends ConsumerWidget {
  const new(this.taskId);

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: DesignSystemButton(
      key: TaskDocumentChatKeys.byHand,
      label: context.messages.documentSkillWriteYourself,
      variant: DesignSystemButtonVariant.tertiary,
      onPressed: () => writeDocumentByHand(context, taskId: taskId),
    ),
  );
}

class _About extends ConsumerWidget {
  const new({
    required this.taskId,
    required this.documentIds,
    required this.onLetGo,
  });

  final String taskId;
  final List<String> documentIds;
  final VoidCallback onLetGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // None is named while one of them loads: the request may go to that one.
    final isLoading = documentIds
        .map((id) => (taskId: taskId, documentId: id))
        .any(
          (key) =>
              ref.watch(taskDocumentProvider(key)) == null &&
              !ref.watch(taskDocumentGoneProvider(key)),
        );
    final entry = ref
        .watch(taskDocumentsProvider(taskId))
        .where((document) => documentIds.contains(document.id))
        .firstOrNull;
    if (isLoading || entry == null) return const SizedBox.shrink();
    final about = (taskId: taskId, documentId: entry.id);
    return Row(
      children: [
        Flexible(
          child: InkWell(
            key: TaskDocumentChatKeys.about,
            borderRadius: BorderRadius.circular(tokens.radii.s),
            onTap: () => _showDocument(context, about),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: TapTargets.compact),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: tokens.spacing.step2,
                children: [
                  Icon(
                    LottiIcons.description,
                    size: IconSizes.s,
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                  Flexible(
                    child: Text(
                      messages.documentChatAbout(entry.data.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        DesignSystemIconAction(
          key: TaskDocumentChatKeys.letGo,
          icon: LottiIcons.close,
          tooltip: messages.documentChatAboutTask,
          onPressed: onLetGo,
        ),
      ],
    );
  }
}

class _Written extends ConsumerWidget {
  const new({
    required this.taskId,
    required this.item,
    required this.effectKey,
    required this.isLatest,
  });

  final String taskId;
  final ChangeItem item;
  final String effectKey;
  final bool isLatest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final applied = ref
        .watch(_appliedProvider((taskId: taskId, effectKey: effectKey)))
        .value;
    final body = tokens.typography.styles.body.bodySmall;
    if (applied == null) {
      // Not found yet is not gone.
      final isGone = ref.watch(
        taskDocumentGoneProvider((
          taskId: taskId,
          documentId:
              item.args['documentId'] as String? ??
              ChangeEffect(key: effectKey).entityId(taskDocumentEffectRole),
        )),
      );
      return Text(
        isGone ? messages.taskDocumentsGone : item.humanSummary,
        style: body.copyWith(color: tokens.colors.text.mediumEmphasis),
      );
    }
    final (:document, :version) = applied;
    final baseId = version.data.baseVersionId;
    final current = document.data.current?.id;
    final isCurrent = current == version.id;
    final isTakenBack =
        baseId != null &&
        !isCurrent &&
        ref
                .watch(
                  taskDocumentCurrentVersionProvider((
                    taskId: taskId,
                    documentId: document.id,
                  )),
                )
                .value
                ?.data
                .restoredFromVersionId ==
            baseId;

    void open() {
      if (baseId != null && isCurrent) {
        ref.read(documentChangeShownProvider.notifier).show((
          taskId: taskId,
          documentId: document.id,
          versionId: version.id,
        ));
      }
      _showDocument(context, (taskId: taskId, documentId: document.id));
    }

    Future<void> undo() async {
      final result = await ref
          .read(taskDocumentRepositoryProvider)
          .restore(versionId: baseId!, baseVersionId: version.id);
      if (!context.mounted ||
          result.status == TaskDocumentWriteStatus.written) {
        return;
      }
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: result.status == TaskDocumentWriteStatus.stale
            ? messages.documentChangeUndoFailed
            : messages.saveFailedRetry,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          baseId == null
              ? messages.documentChatWritten(document.data.title)
              : taskDocumentChangeSummary(version) ?? item.humanSummary,
          style: body.copyWith(color: tokens.colors.text.highEmphasis),
        ),
        SizedBox(height: tokens.spacing.step3),
        if (isTakenBack)
          Text(
            messages.documentChangeTakenBack,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          )
        else
          Wrap(
            spacing: tokens.spacing.step3,
            children: [
              DesignSystemButton(
                key: TaskDocumentChatKeys.see,
                label: baseId != null && isCurrent
                    ? messages.documentChangeSee
                    : messages.documentChatOpenDocument,
                variant: DesignSystemButtonVariant.outlined,
                onPressed: open,
              ),
              if (isLatest && isCurrent && baseId != null)
                DesignSystemButton(
                  key: TaskDocumentChatKeys.undo,
                  label: messages.designSystemUndoLabel,
                  variant: DesignSystemButtonVariant.quiet,
                  onPressed: undo,
                ),
            ],
          ),
      ],
    );
  }
}
