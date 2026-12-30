import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';

/// A task as the day briefing lists it, with its checklist items; null once
/// it is gone. Reads itself again when the task or one of the items changes.
final FutureProviderFamily<({Task task, List<ChecklistItem> items})?, String>
dayBriefingTaskProvider = FutureProvider.autoDispose
    .family<({Task task, List<ChecklistItem> items})?, String>((
      ref,
      taskId,
    ) async {
      final watched = {taskId};
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.any(watched.contains)) ref.invalidateSelf();
      });
      ref.onDispose(sub.cancel);
      final task = await ref.read(journalDbProvider).journalEntityById(taskId);
      if (task is! Task) return null;
      watched.addAll(task.data.checklistIds ?? const []);
      final items = await ref
          .read(checklistRepositoryProvider)
          .getChecklistItemsForTask(task: task);
      watched.addAll(items.map((item) => item.meta.id));
      return (task: task, items: items);
    }, name: 'dayBriefingTaskProvider');
