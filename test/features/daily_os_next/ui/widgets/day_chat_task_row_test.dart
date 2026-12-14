import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/categories/ui/widgets/category_crumb.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_row.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../../../helpers/test_get_it.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../agents/test_data/entity_factories.dart';

void main() {
  late MockEntryCategoryMove move;
  late MockEntitiesCacheService cache;
  late MockTaskAgentService agents;
  late MockJournalDb journalDb;

  CategoryDefinition category(String id, String name) => CategoryDefinition(
    id: id,
    name: name,
    color: '#3A7BD5',
    createdAt: DateTime(2026, 8),
    updatedAt: DateTime(2026, 8),
    vectorClock: null,
    private: false,
    active: true,
  );

  final operations = category('cat-ops', 'Penguin Operations');
  // The crew's tasks get a default agent.
  final crew = category(
    'cat-crew',
    'Launch crew',
  ).copyWith(defaultTemplateId: 'template-crew');
  final task = testTask.copyWith(
    meta: testTask.meta.copyWith(categoryId: 'cat-ops'),
  );

  setUp(() async {
    move = MockEntryCategoryMove();
    cache = MockEntitiesCacheService();
    agents = MockTaskAgentService();
    journalDb = MockJournalDb();
    when(() => agents.getTaskAgentForTask(any())).thenAnswer((_) async => null);
    when(
      () => agents.createTaskAgent(
        taskId: any(named: 'taskId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenAnswer((_) async => makeTestIdentity());
    // The move has landed: the task is read back in its new category.
    when(() => journalDb.journalEntityById(task.meta.id)).thenAnswer(
      (_) async => task.copyWith(
        meta: task.meta.copyWith(categoryId: 'cat-crew'),
      ),
    );
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(() => cache.getCategoryById('cat-ops')).thenReturn(operations);
    when(() => cache.getCategoryById('cat-crew')).thenReturn(crew);
    when(() => cache.sortedCategories).thenReturn([operations, crew]);
    await setUpTestGetIt(
      additionalSetup: () =>
          getIt.registerSingleton<EntitiesCacheService>(cache),
    );
  });
  tearDown(tearDownTestGetIt);

  /// Pumps the row of [task] — or of none — counting the preview's reads.
  Future<List<String>> pump(WidgetTester tester, {Task? shown}) async {
    final reads = <String>[];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        DayChatTaskRow(taskId: task.meta.id),
        overrides: [
          entryCategoryMoveProvider.overrideWithValue(move),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          taskAgentServiceProvider.overrideWithValue(agents),
          journalDbProvider.overrideWithValue(journalDb),
          taskPreviewProvider.overrideWith((ref, id) async {
            reads.add(id);
            return shown == null ? null : TaskPreview(task: shown);
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return reads;
  }

  testWidgets("draws the task's category as its selector over the task's "
      'row', (tester) async {
    await pump(tester, shown: task);

    expect(
      tester.widget<CategoryCrumb>(find.byType(CategoryCrumb)).categoryId,
      'cat-ops',
    );
    expect(find.text('Penguin Operations'), findsOneWidget);
    expect(
      tester.widget<LinkedTaskRow>(find.byType(LinkedTaskRow)).data.task,
      task,
    );
    expect(
      tester.getTopLeft(find.byType(CategoryCrumb)).dy,
      lessThan(tester.getTopLeft(find.byType(LinkedTaskRow)).dy),
    );
  });

  testWidgets('a task filed in the wrong category moves from the row, which '
      'then reads the task again', (tester) async {
    when(() => move.move(any(), any())).thenAnswer((_) async => true);
    final reads = await pump(tester, shown: task);
    expect(reads, hasLength(1));

    await tester.tap(find.byKey(const ValueKey('category-crumb')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Launch crew'));
    await tester.pumpAndSettle();

    verify(() => move.move(task.meta.id, 'cat-crew')).called(1);
    expect(reads, hasLength(2));
  });

  testWidgets(
    'a task moved from the row into a category with a default agent gets '
    "that agent, as one moved in the task's header does",
    (tester) async {
      when(() => move.move(any(), any())).thenAnswer((_) async => true);
      await pump(tester, shown: task);

      await tester.tap(find.byKey(const ValueKey('category-crumb')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Launch crew'));
      await tester.pumpAndSettle();

      verify(
        () => agents.createTaskAgent(
          taskId: task.meta.id,
          allowedCategoryIds: {'cat-crew'},
          templateId: 'template-crew',
          profileId: any(named: 'profileId'),
          setupOrigin: any(named: 'setupOrigin'),
          setupOriginEntityId: 'cat-crew',
          awaitContent: any(named: 'awaitContent'),
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      ).called(1);
    },
  );

  testWidgets('draws nothing while the task is unread or once it is gone', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byType(CategoryCrumb), findsNothing);
    expect(find.byType(LinkedTaskRow), findsNothing);
  });
}
