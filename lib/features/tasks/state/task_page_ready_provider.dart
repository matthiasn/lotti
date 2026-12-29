import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_card_ready_provider.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/state/linkable_tasks_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/utils/async_value_settled.dart';

/// Whether a task's page can be laid out once and for all: the header's line,
/// the AI card with its proposals, the checklists with their items, the linked
/// tasks and the history have each been read.
final ProviderFamily<bool, String> taskPageReadyProvider = Provider.autoDispose
    .family<bool, String>((ref, taskId) {
      final entry = ref.watch(entryControllerProvider(taskId));
      final task = entry.value?.entry;
      final agent = ref.watch(taskAgentProvider(taskId));
      final agentId = agent.value?.agentId;
      final checklists = [
        if (task is Task)
          for (final id in task.data.checklistIds ?? const <String>[])
            ref.watch(checklistControllerProvider((id: id, taskId: taskId))),
      ];
      return [
        entry.isSettled,
        agent.isSettled,
        ref.watch(taskOneLinerProvider(taskId)).isSettled,
        ref.watch(taskLinkGroupsControllerProvider(taskId)).isSettled,
        ref.watch(linkableTasksExistProvider(taskId)).isSettled,
        ref.watch(linkedEntriesReadyProvider(taskId)),
        if (agentId != null) ...[
          ref.watch(agentCardReadyProvider(agentId)),
          ref.watch(unifiedSuggestionListProvider(taskId)).isSettled,
        ],
        for (final checklist in checklists) ...[
          checklist.isSettled,
          for (final id
              in checklist.value?.data.linkedChecklistItems ?? const <String>[])
            ref
                .watch(
                  checklistItemControllerProvider((id: id, taskId: taskId)),
                )
                .isSettled,
        ],
      ].every((isSettled) => isSettled);
    }, name: 'taskPageReadyProvider');
