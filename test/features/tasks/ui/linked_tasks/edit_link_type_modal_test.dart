import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/edit_link_type_modal.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';

class _Groups extends TaskLinkGroupsController {
  new(this._groups);

  final TaskLinkGroups _groups;

  @override
  Future<TaskLinkGroups> build() async => _groups;

  void push(TaskLinkGroups groups) => state = AsyncData(groups);
}

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalRepository repository;
  late MockPersistenceLogic persistence;
  late _Groups groups;

  setUp(() {
    // The haptic feedback after a change never resolves in a test without a
    // handler (test/README.md, "Platform-channel calls in widgets").
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    repository = MockJournalRepository();
    persistence = MockPersistenceLogic();
    when(
      () => repository.removeTypedLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
        linkType: any(named: 'linkType'),
      ),
    ).thenAnswer((_) async => 1);
    when(
      () => repository.updateLinkType(
        linkId: any(named: 'linkId'),
        newType: any(named: 'newType'),
        swapDirection: any(named: 'swapDirection'),
      ),
    ).thenAnswer((_) async => true);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  TaskLinkEntry entry({
    TaskLinkKind kind = TaskLinkKind.blocks,
    TaskLinkDirection direction = TaskLinkDirection.incoming,
  }) => TaskLinkEntry(
    linkId: 'link-1',
    task: TestTaskFactory.create(id: 'other', title: 'Calibrate the feeder'),
    kind: kind,
    direction: direction,
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Opens the list of links and taps [link] in it.
  Future<void> openLink(WidgetTester tester, TaskLinkEntry link) async {
    final typed = link.kind != TaskLinkKind.basic;
    groups = _Groups(
      TaskLinkGroups(flat: [if (!typed) link], typed: [if (typed) link]),
    );
    await tester.pumpWidget(
      WidgetTestBench(
        overrides: [
          journalRepositoryProvider.overrideWithValue(repository),
          persistenceLogicProvider.overrideWithValue(persistence),
          taskLinkGroupsControllerProvider(
            'anchor',
          ).overrideWith(() => groups),
        ],
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () =>
                showEditLinkedTasksSheet(context: context, taskId: 'anchor'),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.tap(find.text('Calibrate the feeder'));
    await settle(tester);
  }

  Future<void> choose(WidgetTester tester, String sentence) async {
    await tester.ensureVisible(find.text(sentence));
    await tester.pump();
    await tester.tap(find.text(sentence));
    await settle(tester);
  }

  testWidgets('opens on what the link is now', (tester) async {
    await openLink(tester, entry());

    final selected = tester
        .widgetList<DesignSystemSelectionRow>(
          find.byType(DesignSystemSelectionRow),
        )
        .where((row) => row.selected);
    expect(selected.map((row) => row.title), [
      'It has to be done before this task',
    ]);
  });

  for (final (what, sentence, type, swap) in [
    (
      'another type, same side',
      'It fixes this task',
      EntryLinkType.fixes,
      false,
    ),
    (
      'the same type from the other side',
      'This task has to be done before it',
      EntryLinkType.blocks,
      true,
    ),
    (
      'another type from the other side',
      'This task replaces it',
      EntryLinkType.supersedes,
      true,
    ),
  ]) {
    testWidgets('one tap stores $what on the same link', (tester) async {
      await openLink(tester, entry());

      await choose(tester, sentence);

      verify(
        () => repository.updateLinkType(
          linkId: 'link-1',
          newType: type,
          swapDirection: swap,
        ),
      ).called(1);
    });
  }

  testWidgets('choosing what it is already writes nothing', (tester) async {
    await openLink(tester, entry());

    await choose(tester, 'It has to be done before this task');

    verifyNever(
      () => repository.updateLinkType(
        linkId: any(named: 'linkId'),
        newType: any(named: 'newType'),
        swapDirection: any(named: 'swapDirection'),
      ),
    );
  });

  for (final (sentence, message) in [
    (
      'This task has to be done before it',
      'This would create a blocking cycle — choose a different task.',
    ),
    (
      'It fixes this task',
      "Couldn't update the relationship. Please try again.",
    ),
  ]) {
    testWidgets('a refused "$sentence" says why', (tester) async {
      when(
        () => repository.updateLinkType(
          linkId: any(named: 'linkId'),
          newType: any(named: 'newType'),
          swapDirection: any(named: 'swapDirection'),
        ),
      ).thenAnswer((_) async => false);
      await openLink(tester, entry());

      await choose(tester, sentence);

      expect(find.text(message), findsWidgets);
    });
  }

  for (final direction in TaskLinkDirection.values) {
    final outgoing = direction == TaskLinkDirection.outgoing;
    final fromId = outgoing ? 'anchor' : 'other';
    final toId = outgoing ? 'other' : 'anchor';

    testWidgets(
      'removes an ${direction.name} plain link, and Undo puts it back',
      (tester) async {
        when(
          () => persistence.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => true);
        await openLink(
          tester,
          entry(kind: TaskLinkKind.basic, direction: direction),
        );

        await choose(tester, 'Remove link');

        verify(
          () => repository.removeTypedLink(
            fromId: fromId,
            toId: toId,
            linkType: 'BasicLink',
          ),
        ).called(1);
        expect(find.text('Link removed'), findsWidgets);

        await tester.tap(find.text('Undo').last);
        await settle(tester);

        verify(
          () => persistence.createLink(
            fromId: fromId,
            toId: toId,
            linkType: any(named: 'linkType'),
          ),
        ).called(1);
      },
    );
  }

  testWidgets('a removal that removed nothing says so', (tester) async {
    when(
      () => repository.removeTypedLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
        linkType: any(named: 'linkType'),
      ),
    ).thenAnswer((_) async => 0);
    await openLink(tester, entry());

    await choose(tester, 'Remove link');

    expect(
      find.text("Couldn't unlink the task. Please try again."),
      findsWidgets,
    );
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('the list closes with the last link', (tester) async {
    await openLink(tester, entry());
    await choose(tester, 'Remove link');
    expect(find.text('Linked tasks'), findsOneWidget);

    groups.push(TaskLinkGroups.empty);
    await settle(tester);

    expect(find.text('Linked tasks'), findsNothing);
  });
}
