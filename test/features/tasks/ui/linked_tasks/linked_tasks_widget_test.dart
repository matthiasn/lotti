import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/linked_task_draft_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_tasks_widget.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/fts5_stubs.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';

class _ControllableTaskLinkGroupsController extends TaskLinkGroupsController {
  new(this._initial);

  final TaskLinkGroups _initial;

  @override
  Future<TaskLinkGroups> build() async => _initial;

  void push(TaskLinkGroups groups) => state = AsyncData(groups);
}

void main() {
  final now = DateTime(2025, 12, 31, 12);

  Task buildTask({
    String id = 'task-1',
    String title = 'Test Task',
    TaskStatus? status,
  }) {
    return Task(
      meta: Metadata(
        id: id,
        createdAt: now,
        updatedAt: now,
        dateFrom: now,
        dateTo: now,
      ),
      data: TaskData(
        status:
            status ??
            TaskStatus.open(
              id: 'status-1',
              createdAt: now,
              utcOffset: 0,
            ),
        dateFrom: now,
        dateTo: now,
        statusHistory: const [],
        title: title,
      ),
    );
  }

  // Stubs a MockJournalRepository so `TaskLinkGroupsController` resolves
  // `outgoing` as basic links from [taskId] and `incoming` as basic links
  // to it — mirroring the flat "Linked Tasks" list's pre-typed-links shape.
  MockJournalRepository stubLinkGroupsRepository({
    required String taskId,
    required List<JournalEntity> incoming,
    required List<Task> outgoing,
    List<EntryLink> extraTypedLinks = const [],
    List<Task> extraTypedTasks = const [],
  }) {
    final journalRepo = MockJournalRepository();
    when(
      () => journalRepo.removeLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => 1);
    when(
      () => journalRepo.removeTypedLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
        linkType: any(named: 'linkType'),
      ),
    ).thenAnswer((_) async => 1);

    final outgoingLinks = outgoing
        .map(
          (t) => EntryLink.basic(
            id: 'link-${t.meta.id}',
            fromId: taskId,
            toId: t.meta.id,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        )
        .toList();
    final incomingLinks = incoming
        .map(
          (e) => EntryLink.basic(
            id: 'link-in-${e.id}',
            fromId: e.id,
            toId: taskId,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        )
        .toList();

    when(
      () => journalRepo.getTypedLinksForTaskIds(
        {taskId},
        linkTypes: any(named: 'linkTypes'),
      ),
    ).thenAnswer(
      (_) async => [...outgoingLinks, ...incomingLinks, ...extraTypedLinks],
    );
    when(
      () => journalRepo.getJournalEntitiesByIds(any()),
    ).thenAnswer(
      (_) async => [...outgoing, ...incoming, ...extraTypedTasks],
    );

    return journalRepo;
  }

  Future<MockJournalRepository> pumpWidget(
    WidgetTester tester, {
    required List<JournalEntity> incoming,
    required List<Task> outgoing,
    MediaQueryData? mediaQueryData,
    double? width,
    Locale? locale,
    List<Override> extraOverrides = const [],
    List<EntryLink> extraTypedLinks = const [],
    List<Task> extraTypedTasks = const [],
    Map<String, String> oneLinersByTaskId = const {},
  }) async {
    final journalRepo = stubLinkGroupsRepository(
      taskId: 'task-main',
      incoming: incoming,
      outgoing: outgoing,
      extraTypedLinks: extraTypedLinks,
      extraTypedTasks: extraTypedTasks,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: withServiceOverrides([
          taskOneLinersProvider.overrideWith(
            (ref, request) async {
              final result = <String, String>{};
              for (final taskId in request.taskIds) {
                final oneLiner = oneLinersByTaskId[taskId];
                if (oneLiner != null) result[taskId] = oneLiner;
              }
              return result;
            },
          ),
          journalRepositoryProvider.overrideWithValue(journalRepo),
          ...extraOverrides,
        ]),
        child: WidgetTestBench(
          locale: locale,
          mediaQueryData: mediaQueryData,
          // Align, not a bare SizedBox: the bench hands its child tight
          // constraints, so a width set any other way is silently ignored and
          // the card is measured at the full 800pt surface instead of a phone.
          child: width == null
              ? const LinkedTasksWidget(taskId: 'task-main')
              : Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: const LinkedTasksWidget(taskId: 'task-main'),
                  ),
                ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return journalRepo;
  }

  late MockNavService mockNavService;
  late MockFts5Db mockFts5Db;
  late MockPersistenceLogic mockPersistenceLogic;
  late MockEntitiesCacheService mockEntitiesCacheService;
  late MockVectorClockService mockVectorClockService;
  late TestGetItMocks getItMocks;

  setUpAll(() async {
    registerAllFallbackValues();
    // Real font metrics: the fallback test font is far wider than Inter, so
    // width assertions measured against it describe a layout that does not
    // ship.
    await loadAppFonts();
  });

  setUp(() async {
    mockNavService = MockNavService();
    mockFts5Db = MockFts5Db();
    mockPersistenceLogic = MockPersistenceLogic();
    mockEntitiesCacheService = MockEntitiesCacheService();
    mockVectorClockService = MockVectorClockService();

    when(
      () => anyMatchIds(mockFts5Db),
    ).thenAnswer((_) async => <String>[]);

    getItMocks = await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<Fts5Db>(mockFts5Db)
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
          ..registerSingleton<VectorClockService>(mockVectorClockService)
          ..registerSingleton<EditorStateService>(MockEditorStateService());
      },
    );

    when(
      () => getItMocks.journalDb.getTasks(
        starredStatuses: any(named: 'starredStatuses'),
        taskStatuses: any(named: 'taskStatuses'),
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => <JournalEntity>[]);
  });

  tearDown(() async {
    await tearDownTestGetIt();
  });

  group('LinkedTasksWidget rendering', () {
    testWidgets('passes one batched tagline result into the matching row', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        incoming: [],
        outgoing: [buildTask(id: 'task-2', title: 'Linked task')],
        oneLinersByTaskId: const {'task-2': 'Ready for final review'},
      );

      final row = tester.widget<LinkedTaskRow>(find.byType(LinkedTaskRow));
      expect(row.data.oneLiner, 'Ready for final review');
    });

    testWidgets('retains existing taglines while a changed link set reloads', (
      tester,
    ) async {
      final firstTask = buildTask(id: 'task-2', title: 'Existing link');
      final addedTask = buildTask(id: 'task-3', title: 'New link');
      TaskLinkEntry entry(Task task) => TaskLinkEntry(
        linkId: 'link-${task.id}',
        task: task,
        kind: TaskLinkKind.basic,
        direction: TaskLinkDirection.outgoing,
      );
      final initialGroups = TaskLinkGroups(
        flat: [entry(firstTask)],
        typed: const [],
      );
      final refreshedGroups = TaskLinkGroups(
        flat: [entry(firstTask), entry(addedTask)],
        typed: const [],
      );
      final refreshedOneLiners = Completer<Map<String, String>>();
      late _ControllableTaskLinkGroupsController groupsController;
      final journalRepo = MockJournalRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            taskLinkGroupsControllerProvider('task-main').overrideWith(
              () => groupsController = _ControllableTaskLinkGroupsController(
                initialGroups,
              ),
            ),
            taskOneLinersProvider.overrideWith((ref, request) async {
              if (request.taskIds.contains(addedTask.id)) {
                return refreshedOneLiners.future;
              }
              return {firstTask.id: 'Established summary'};
            }),
            journalRepositoryProvider.overrideWithValue(journalRepo),
          ]),
          child: const WidgetTestBench(
            child: LinkedTasksWidget(taskId: 'task-main'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      LinkedTaskRow rowFor(String taskId) => tester
          .widgetList<LinkedTaskRow>(find.byType(LinkedTaskRow))
          .singleWhere((row) => row.data.task.id == taskId);
      expect(rowFor(firstTask.id).data.oneLiner, 'Established summary');

      groupsController.push(refreshedGroups);
      await tester.pump();

      expect(rowFor(firstTask.id).data.oneLiner, 'Established summary');
      expect(rowFor(addedTask.id).data.oneLiner, isNull);

      refreshedOneLiners.complete({
        firstTask.id: 'Updated summary',
        addedTask.id: 'New summary',
      });
      await tester.pump();
      await tester.pump();

      expect(rowFor(firstTask.id).data.oneLiner, 'Updated summary');
      expect(rowFor(addedTask.id).data.oneLiner, 'New summary');
    });

    testWidgets('without links nothing takes up room', (tester) async {
      await pumpWidget(
        tester,
        incoming: const [],
        outgoing: const [],
        width: 390,
      );

      expect(find.text('Add linked task'), findsNothing);
      expect(tester.getSize(find.byType(LinkedTasksWidget)).height, 0);
    });

    testWidgets('tells a screen reader what the card is and how many', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        incoming: [buildTask(id: 'task-3', title: 'Incoming')],
        outgoing: [buildTask(id: 'task-2', title: 'Outgoing')],
      );

      expect(find.bySemanticsLabel('Linked tasks, 2'), findsOneWidget);
    });

    testWidgets('counts and lists tasks only, not other entries', (
      tester,
    ) async {
      final note = JournalEntity.journalEntry(
        meta: buildTask(id: 'note-1').meta,
        entryText: const EntryText(plainText: 'A note'),
      );
      await pumpWidget(
        tester,
        incoming: [note],
        outgoing: [buildTask(id: 'task-2', title: 'Outgoing')],
      );

      expect(find.byType(LinkedTaskRow), findsOneWidget);
      expect(find.bySemanticsLabel('Linked tasks, 1'), findsOneWidget);
    });

    testWidgets('the button on the card opens the add sheet', (tester) async {
      await pumpWidget(
        tester,
        incoming: const [],
        outgoing: [buildTask(id: 'task-2', title: 'Order pebbles')],
      );

      await tester.tap(find.byKey(LinkedTasksKeys.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        tester.widget<LinkTaskModal>(find.byType(LinkTaskModal)).currentTaskId,
        'task-main',
      );
    });

    testWidgets('a long press on a row asks how the tasks are related', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        incoming: const [],
        outgoing: [buildTask(id: 'task-2', title: 'Order pebbles')],
      );

      await tester.longPress(find.text('Order pebbles'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('How are they related?'), findsOneWidget);
      expect(find.text('Remove link'), findsOneWidget);
    });
  });

  group('an empty linked task', () {
    void addDraft(WidgetTester tester) => ProviderScope.containerOf(
      tester.element(find.byType(LinkedTasksWidget)),
    ).read(linkedTaskDraftProvider('task-main').notifier).add();

    testWidgets('shows at once, no taller than its own row, and only once', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        incoming: const [],
        outgoing: const [],
        width: 390,
      );

      addDraft(tester);
      await tester.pump();

      expect(find.text('Name a new task or find one'), findsOneWidget);
      final row = tester.getSize(find.byKey(LinkedTasksKeys.draft));
      expect(row.height, TapTargets.minimum);
      // The card adds its border and the room the button needs, no gap.
      final card = tester.getSize(find.byType(DesignSystemSectionCard));
      expect(
        card.height - row.height,
        inInclusiveRange(0, TapTargets.compact / 2),
      );

      addDraft(tester);
      await tester.pump();
      expect(find.byKey(LinkedTasksKeys.draft), findsOneWidget);
    });

    testWidgets('opens the add sheet, and stays when that is closed', (
      tester,
    ) async {
      await pumpWidget(tester, incoming: const [], outgoing: const []);
      addDraft(tester);
      await tester.pump();

      await tester.tap(find.text('Name a new task or find one'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.widget<LinkTaskModal>(find.byType(LinkTaskModal)).currentTaskId,
        'task-main',
      );

      Navigator.of(tester.element(find.byType(LinkTaskModal))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LinkTaskModal), findsNothing);
      expect(find.byKey(LinkedTasksKeys.draft), findsOneWidget);
    });

    testWidgets('its × takes it away and opens nothing', (tester) async {
      await pumpWidget(
        tester,
        incoming: const [],
        outgoing: const [],
        width: 390,
      );
      addDraft(tester);
      await tester.pump();

      await tester.tap(find.byKey(LinkedTasksKeys.removeDraft));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(LinkTaskModal), findsNothing);
      expect(tester.getSize(find.byType(LinkedTasksWidget)).height, 0);
    });

    testWidgets('is the last row beside links, which stay where they are, and '
        'gives way to the next one', (tester) async {
      TaskLinkEntry entry(String id, String title) => TaskLinkEntry(
        linkId: 'link-$id',
        task: buildTask(id: id, title: title),
        kind: TaskLinkKind.basic,
        direction: TaskLinkDirection.outgoing,
      );
      final first = entry('task-2', 'Order pebbles');
      late _ControllableTaskLinkGroupsController links;
      await pumpWidget(
        tester,
        incoming: const [],
        outgoing: const [],
        width: 390,
        extraOverrides: [
          taskLinkGroupsControllerProvider('task-main').overrideWith(
            () => links = _ControllableTaskLinkGroupsController(
              TaskLinkGroups(flat: [first], typed: const []),
            ),
          ),
        ],
      );
      final link = tester.getRect(find.byType(LinkedTaskRow));
      final pill = tester.getRect(find.byKey(LinkedTasksKeys.add));

      addDraft(tester);
      await tester.pump();

      expect(tester.getRect(find.byType(LinkedTaskRow)), link);
      expect(tester.getRect(find.byKey(LinkedTasksKeys.add)), pill);
      expect(
        tester.getTopLeft(find.byKey(LinkedTasksKeys.draft)).dy,
        closeTo(link.bottom, 1),
      );
      expect(
        tester.getTopLeft(find.text('Name a new task or find one')).dx,
        closeTo(tester.getTopLeft(find.text('Order pebbles')).dx, 1),
      );

      links.push(
        TaskLinkGroups(
          flat: [first, entry('task-3', 'Count the eggs')],
          typed: const [],
        ),
      );
      await tester.pump();

      expect(find.text('Count the eggs'), findsOneWidget);
      expect(find.byKey(LinkedTasksKeys.draft), findsNothing);
    });
  });

  group('a long list', () {
    List<Task> tasks(int count) => [
      for (var i = 0; i < count; i++) buildTask(id: 'task-l$i', title: 'T $i'),
    ];

    testWidgets('five rows show in full', (tester) async {
      await pumpWidget(tester, incoming: const [], outgoing: tasks(5));

      expect(find.byType(LinkedTaskRow), findsNWidgets(5));
      expect(find.byKey(LinkedTasksKeys.showAll), findsNothing);
    });

    testWidgets('more wait behind "Show all", which folds back', (
      tester,
    ) async {
      await pumpWidget(tester, incoming: const [], outgoing: tasks(7));
      expect(find.byType(LinkedTaskRow), findsNWidgets(5));

      await tester.tap(find.text('Show all 7'));
      await tester.pump();
      expect(find.byType(LinkedTaskRow), findsNWidgets(7));

      await tester.ensureVisible(find.text('Show fewer'));
      await tester.pump();
      await tester.tap(find.text('Show fewer'));
      await tester.pump();
      expect(find.byType(LinkedTaskRow), findsNWidgets(5));
    });
  });

  testWidgets('another task starts folded, whatever the last one showed', (
    tester,
  ) async {
    TaskLinkGroups groups(String prefix) => TaskLinkGroups(
      flat: [
        for (var i = 0; i < 7; i++)
          TaskLinkEntry(
            linkId: 'link-$prefix$i',
            task: buildTask(id: '$prefix$i', title: '$prefix $i'),
            kind: TaskLinkKind.basic,
            direction: TaskLinkDirection.outgoing,
          ),
      ],
      typed: const [],
    );
    Future<void> pumpTask(String taskId) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            for (final id in ['first', 'second']) ...[
              taskLinkGroupsControllerProvider(id).overrideWith(
                () => _ControllableTaskLinkGroupsController(groups(id)),
              ),
            ],
            taskOneLinersProvider.overrideWith((ref, _) async => const {}),
          ]),
          child: WidgetTestBench(child: LinkedTasksWidget(taskId: taskId)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    await pumpTask('first');
    await tester.tap(find.text('Show all 7'));
    await tester.pump();
    expect(find.byType(LinkedTaskRow), findsNWidgets(7));

    await pumpTask('second');

    expect(find.text('second 0'), findsOneWidget);
    expect(find.byType(LinkedTaskRow), findsNWidgets(5));
  });

  // The button has no room to wrap on the border, so it must hold the longest
  // label at every text size.
  for (final scale in [1.0, 1.6, 2.5]) {
    testWidgets('lays out on a narrow phone in German at ${scale}x', (
      tester,
    ) async {
      for (final outgoing in [
        const <Task>[],
        [buildTask(id: 'task-2', title: 'Kieselsteine bestellen')],
      ]) {
        await pumpWidget(
          tester,
          incoming: const [],
          outgoing: outgoing,
          width: 320,
          locale: const Locale('de'),
          mediaQueryData: MediaQueryData(
            size: const Size(320, 700),
            textScaler: TextScaler.linear(scale),
          ),
        );
        ProviderScope.containerOf(
          tester.element(find.byType(LinkedTasksWidget)),
        ).read(linkedTaskDraftProvider('task-main').notifier).add();
        await tester.pump();

        expect(tester.takeException(), isNull);
        final pill = tester.getRect(find.byKey(LinkedTasksKeys.add));
        expect(pill.left, greaterThanOrEqualTo(0));
        expect(pill.right, lessThanOrEqualTo(320));
        // Its words wrap beside the ×, never under it.
        final hint = tester.getRect(
          find.descendant(
            of: find.byKey(LinkedTasksKeys.draft),
            matching: find.byType(Text),
          ),
        );
        final remove = tester.getRect(find.byKey(LinkedTasksKeys.removeDraft));
        expect(hint.right, lessThanOrEqualTo(remove.left));
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
