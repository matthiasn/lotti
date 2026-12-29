import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tasks/state/linked_task_draft_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';

import '../../../helpers/entity_factories.dart';

class _Groups extends TaskLinkGroupsController {
  new(this._initial);

  final TaskLinkGroups _initial;

  @override
  Future<TaskLinkGroups> build() async => _initial;

  void push(TaskLinkGroups groups) => state = AsyncData(groups);
}

void main() {
  const taskId = 'anchor';

  TaskLinkGroups links(int count, {int from = 0}) => TaskLinkGroups(
    flat: [
      for (var i = from; i < from + count; i++)
        TaskLinkEntry(
          linkId: 'link-$i',
          task: TestTaskFactory.create(id: 'task-$i', title: 'Task $i'),
          kind: TaskLinkKind.basic,
          direction: TaskLinkDirection.outgoing,
        ),
    ],
    typed: const [],
  );

  late _Groups groups;

  /// A container holding a page's draft with [linked] links already there.
  Future<ProviderContainer> open({int linked = 0}) async {
    final container = ProviderContainer(
      overrides: [
        taskLinkGroupsControllerProvider(
          taskId,
        ).overrideWith(() => groups = _Groups(links(linked))),
      ],
    );
    addTearDown(container.dispose);
    container.listen(linkedTaskDraftProvider(taskId), (_, _) {});
    return container;
  }

  test('a draft is there from add to remove', () async {
    final container = await open();
    final provider = linkedTaskDraftProvider(taskId);
    expect(container.read(provider), isFalse);

    container.read(provider.notifier).add();
    expect(container.read(provider), isTrue);

    container.read(provider.notifier).remove();
    expect(container.read(provider), isFalse);
  });

  test('links that were there all along leave the draft alone', () async {
    final container = await open(linked: 2);
    container.read(linkedTaskDraftProvider(taskId).notifier).add();

    // The links load only now: that is not a new link.
    await container.read(taskLinkGroupsControllerProvider(taskId).future);
    await container.pump();

    expect(container.read(linkedTaskDraftProvider(taskId)), isTrue);
  });

  test('a new link takes the place of the draft; a removed one or a changed '
      'one does not', () async {
    final container = await open(linked: 2);
    await container.read(taskLinkGroupsControllerProvider(taskId).future);
    await container.pump();
    container.read(linkedTaskDraftProvider(taskId).notifier).add();

    groups.push(links(2));
    await container.pump();
    expect(container.read(linkedTaskDraftProvider(taskId)), isTrue);
    groups.push(links(1));
    await container.pump();
    expect(container.read(linkedTaskDraftProvider(taskId)), isTrue);

    groups.push(links(2));
    await container.pump();
    expect(container.read(linkedTaskDraftProvider(taskId)), isFalse);
  });

  test(
    'a new link takes its place too when another one leaves with it',
    () async {
      final container = await open(linked: 1);
      await container.read(taskLinkGroupsControllerProvider(taskId).future);
      await container.pump();
      container.read(linkedTaskDraftProvider(taskId).notifier).add();

      groups.push(links(1, from: 1));
      await container.pump();

      expect(container.read(linkedTaskDraftProvider(taskId)), isFalse);
    },
  );

  test('a closed page forgets its draft', () async {
    final container = ProviderContainer(
      overrides: [
        taskLinkGroupsControllerProvider(
          taskId,
        ).overrideWith(() => _Groups(links(0))),
      ],
    );
    addTearDown(container.dispose);
    final page = container.listen(linkedTaskDraftProvider(taskId), (_, _) {});
    container.read(linkedTaskDraftProvider(taskId).notifier).add();

    page.close();
    await container.pump();

    expect(container.read(linkedTaskDraftProvider(taskId)), isFalse);
  });
}
