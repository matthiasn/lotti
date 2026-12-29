import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';

/// Whether a task shows an empty linked task, waiting to be named or picked.
///
/// Kept in memory while the task's page is open, never stored or synced: a
/// link needs both of its tasks.
final NotifierProviderFamily<LinkedTaskDraftController, bool, String>
linkedTaskDraftProvider = NotifierProvider.autoDispose
    .family<LinkedTaskDraftController, bool, String>(
      LinkedTaskDraftController.new,
      name: 'linkedTaskDraftProvider',
    );

class LinkedTaskDraftController extends Notifier<bool> {
  new(this.taskId);

  final String taskId;

  @override
  bool build() {
    // A newly linked task takes the draft's place in the same frame it shows
    // in, also when the sheet was closed before the link was written. By task,
    // not by count: one sync can bring a link and take another away.
    ref.listen(taskLinkGroupsControllerProvider(taskId), (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (before == null || after == null) return;
      if (_taskIds(after).difference(_taskIds(before)).isNotEmpty) remove();
    });
    return false;
  }

  static Set<String> _taskIds(TaskLinkGroups groups) => {
    for (final entry in [...groups.flat, ...groups.typed]) entry.task.meta.id,
  };

  /// Shows the draft; one that is there already stays the only one.
  void add() => state = true;

  void remove() => state = false;
}
