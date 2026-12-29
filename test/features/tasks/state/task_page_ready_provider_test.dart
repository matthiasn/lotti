import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/state/linkable_tasks_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/state/task_page_ready_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/editor_state_service.dart';

import '../../../helpers/fake_entry_controller.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

class _Linkable extends LinkableTasksController {
  @override
  Future<bool> build() async => true;
}

class _LinkGroups extends TaskLinkGroupsController {
  @override
  Future<TaskLinkGroups> build() async => TaskLinkGroups.empty;
}

class _Checklist extends ChecklistController {
  new(this.checklist) : super(const (id: 'cl-1', taskId: null));

  final Future<Checklist?> checklist;

  @override
  Future<Checklist?> build() => checklist;
}

class _Item extends ChecklistItemController {
  new(this.item) : super(const (id: 'item-1', taskId: null));

  final Future<ChecklistItem?> item;

  @override
  Future<ChecklistItem?> build() => item;
}

void main() {
  setUp(
    () => setUpTestGetIt(
      // The fake entry controller is a real one with its read replaced.
      additionalSetup: () => getIt.registerSingleton<EditorStateService>(
        MockEditorStateService(),
      ),
    ),
  );
  tearDown(tearDownTestGetIt);

  test('waits for each checklist, then for the items in it, and takes one '
      'that cannot be read for an answer', () async {
    final task = testTask.copyWith(
      data: testTask.data.copyWith(checklistIds: ['cl-1']),
    );
    final id = task.meta.id;
    final checklist = Completer<Checklist?>();
    final item = Completer<ChecklistItem?>();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        entryControllerProvider(
          id,
        ).overrideWith(() => FakeEntryController(task)),
        taskAgentProvider(id).overrideWith((ref) async => null),
        taskOneLinerProvider(id).overrideWith((ref) async => null),
        taskLinkGroupsControllerProvider(id).overrideWith(_LinkGroups.new),
        linkableTasksExistProvider(id).overrideWith(_Linkable.new),
        linkedEntriesReadyProvider(id).overrideWithValue(true),
        checklistControllerProvider((
          id: 'cl-1',
          taskId: id,
        )).overrideWith(() => _Checklist(checklist.future)),
        checklistItemControllerProvider((
          id: 'item-1',
          taskId: id,
        )).overrideWith(() => _Item(item.future)),
      ],
    );
    addTearDown(container.dispose);
    final ready = container.listen(taskPageReadyProvider(id), (_, _) {});
    await pumpEventQueue();
    expect(ready.read(), isFalse, reason: 'the checklist is still read');

    checklist.complete(
      Checklist(
        meta: task.meta.copyWith(id: 'cl-1'),
        data: ChecklistData(
          title: 'Checks',
          linkedChecklistItems: const ['item-1'],
          linkedTasks: [id],
        ),
      ),
    );
    await pumpEventQueue();
    expect(ready.read(), isFalse, reason: 'its item is still read');

    item.completeError(StateError('unreadable'));
    await pumpEventQueue();
    expect(ready.read(), isTrue);
  });
}
