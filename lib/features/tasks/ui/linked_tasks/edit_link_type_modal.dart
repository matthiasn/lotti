import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_created_feedback.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_relationship_sections.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Asks how the task of [entry] belongs to [taskId], and stores the answer:
/// another relation, on the same link, or no link at all, which can be undone.
Future<void> editTaskLink({
  required BuildContext context,
  required WidgetRef ref,
  required String taskId,
  required TaskLinkEntry entry,
}) async {
  // Captured before the sheet: the page can be gone when it closes.
  final messenger = ScaffoldMessenger.of(context);
  final messages = context.messages;
  final repository = ref.read(journalRepositoryProvider);
  final persistence = ref.read(persistenceLogicProvider);
  final current = relationOfTaskLink(entry);

  final choice = await showRelationshipSheet(
    context: context,
    selected: current,
    otherTaskTitle: entry.task.data.title,
    canRemove: true,
  );

  switch (choice) {
    case null:
      return;
    case LinkRemovalChosen():
      // The stored direction, not the relation's: a plain link reads the same
      // from either end but is stored from one.
      final outgoing = entry.direction == TaskLinkDirection.outgoing;
      final otherId = entry.task.meta.id;
      await removeTaskLinkWithUndo(
        messages: messages,
        messenger: messenger,
        repository: repository,
        persistence: persistence,
        type: current.type,
        fromId: outgoing ? taskId : otherId,
        toId: outgoing ? otherId : taskId,
        linkedTaskTitle: entry.task.data.title,
      );
    case RelationChosen(:final relation):
      if (relation == current) return;
      final incoming = entry.direction == TaskLinkDirection.incoming;
      final saved = await repository.updateLinkType(
        linkId: entry.linkId,
        newType: relation.type,
        swapDirection: relation.inverse != incoming,
      );
      if (saved) {
        await HapticFeedback.mediumImpact();
        return;
      }
      showLinkFailureMessage(
        messenger: messenger,
        // The cycle guard is the likely refusal of a blocking link, and trying
        // again cannot end differently.
        message: relation.type == EntryLinkType.blocks
            ? messages.linkBlocksCycleErrorMessage
            : messages.editLinkTypeFailedMessage,
      );
  }
}

/// The links of [taskId], to change or remove: a tap on one opens
/// [editTaskLink]. The sheet closes with the last link.
Future<void> showEditLinkedTasksSheet({
  required BuildContext context,
  required String taskId,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.linkedTasksTitle,
  padding: EdgeInsets.zero,
  builder: (_) => _EditLinkedTasks(taskId: taskId),
);

class _EditLinkedTasks extends ConsumerWidget {
  const new({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = taskLinkGroupsControllerProvider(taskId);
    ref.listen(provider, (_, next) {
      if (next.value?.totalCount == 0) Navigator.of(context).pop();
    });
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.designTokens.spacing.step3,
      ),
      child: TaskRelationshipSections(
        groups: ref.watch(provider).value ?? TaskLinkGroups.empty,
        tapEdits: true,
        onEdit: (entry) => editTaskLink(
          context: context,
          ref: ref,
          taskId: taskId,
          entry: entry,
        ),
      ),
    );
  }
}
