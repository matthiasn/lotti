import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_tasks_actions.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fts5_stubs.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';
import '../../../../widget_test_utils.dart';

class _Groups extends TaskLinkGroupsController {
  new(this._groups);

  final TaskLinkGroups _groups;

  @override
  Future<TaskLinkGroups> build() async => _groups;
}

void main() {
  setUp(
    () => setUpTestGetIt(
      additionalSetup: () {
        final fts5Db = MockFts5Db();
        stubFts5Db(fts5Db);
        getIt
          ..registerSingleton<Fts5Db>(fts5Db)
          ..registerSingleton<EntitiesCacheService>(MockEntitiesCacheService());
      },
    ),
  );
  tearDown(tearDownTestGetIt);

  final linked = TaskLinkGroups(
    flat: [
      TaskLinkEntry(
        linkId: 'link-1',
        task: TestTaskFactory.create(id: 'other', title: 'Order pebbles'),
        kind: TaskLinkKind.basic,
        direction: TaskLinkDirection.outgoing,
      ),
    ],
    typed: const [],
  );

  /// Shows both rows inside a route of their own, as the sheets they live in.
  Future<void> open(WidgetTester tester, TaskLinkGroups groups) async {
    await tester.pumpWidget(
      WidgetTestBench(
        overrides: [
          taskLinkGroupsControllerProvider(
            'anchor',
          ).overrideWith(() => _Groups(groups)),
        ],
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => Material(
                child: Consumer(
                  builder: (_, ref, _) => Column(
                    children: [
                      const Text('The sheet'),
                      addLinkedTaskAction(ref, 'anchor'),
                      ?editLinkedTasksAction(ref, 'anchor'),
                    ],
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapRow(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('"Add linked task" leads to the add sheet', (tester) async {
    await open(tester, TaskLinkGroups.empty);

    await tapRow(tester, 'Add linked task');

    expect(find.text('The sheet'), findsNothing);
    expect(
      tester.widget<LinkTaskModal>(find.byType(LinkTaskModal)).currentTaskId,
      'anchor',
    );
  });

  testWidgets('"Edit linked tasks" lists the links', (tester) async {
    await open(tester, linked);

    await tapRow(tester, 'Edit linked tasks');

    expect(find.text('The sheet'), findsNothing);
    expect(find.text('Order pebbles'), findsOneWidget);
  });

  testWidgets('without links there is nothing to edit', (tester) async {
    await open(tester, TaskLinkGroups.empty);

    expect(find.text('Edit linked tasks'), findsNothing);
  });
}
