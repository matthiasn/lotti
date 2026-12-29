import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/components/motion/size_fade_entrance.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_body.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_wrapper.dart';
import 'package:lotti/features/tasks/ui/checklists/checklists_widget.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/secure_storage.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';
import '../../../../widget_test_utils.dart';
import '../../shown_items_stub.dart';

class MockEntryController extends EntryController {
  new({required this.mockEntry});

  final JournalEntity? mockEntry;
  final List<List<String>> updateChecklistOrderCalls = [];

  @override
  Future<EntryState?> build() async {
    if (mockEntry == null) {
      return null;
    }
    return EntryState.saved(
      entryId: id,
      entry: mockEntry,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
    );
  }

  @override
  Future<void> updateChecklistOrder(List<String> checklistIds) async {
    updateChecklistOrderCalls.add(checklistIds);
    return;
  }
}

class _MutableEntryController extends EntryController {
  new(this._task);

  Task _task;

  @override
  Future<EntryState?> build() async => _entryState(_task);

  void emit(Task task) {
    _task = task;
    state = AsyncData(_entryState(task));
  }

  EntryState _entryState(Task task) => EntryState.saved(
    entryId: task.id,
    entry: task,
    showMap: false,
    isFocused: false,
    shouldShowEditorToolBar: false,
  );
}

/// A [_MutableEntryController] that records reorders instead of saving them.
class _RecordingEntryController extends _MutableEntryController {
  new(super._task);

  final List<List<String>> updateChecklistOrderCalls = [];

  @override
  Future<void> updateChecklistOrder(List<String> visibleOrder) async {
    updateChecklistOrderCalls.add(visibleOrder);
  }
}

/// Returns a fixed `Checklist?` for a given checklist id, letting tests drive
/// the per-card `checklist == null` branch in [ChecklistsWidget] (a deleted /
/// stale checklist still listed in `checklistIds` collapses to
/// `SizedBox.shrink`).
class _StubChecklistController extends ChecklistController {
  new(this._checklist, ChecklistParams params) : super(params);

  final Checklist? _checklist;

  @override
  Future<Checklist?> build() async => _checklist;
}

class _DelayedChecklistController extends ChecklistController {
  new(this._result, ChecklistParams params) : super(params);

  final Future<Checklist?> _result;

  @override
  Future<Checklist?> build() => _result;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

/// Opens "Reorder checklists" behind the first checklist's name.
Future<void> _openReorderSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(ChecklistCardKeys.name).first);
  await _settle(tester);
  await tester.tap(find.text('Reorder checklists'));
  await _settle(tester);
}

/// Moves the sheet's row called [label] with a screen reader's [action].
Future<void> _moveInSheet(
  WidgetTester tester,
  String label,
  String action,
) async {
  final row = tester.getSemantics(
    find.descendant(
      of: find.byType(ReorderableListView),
      matching: find.text(label),
    ),
  );
  // ignore: deprecated_member_use
  tester.binding.pipelineOwner.semanticsOwner!.performAction(
    row.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: action)),
  );
  await _settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    registerFallbackValue(FakeTask());
    final mockUpdateNotifications = MockUpdateNotifications();
    final mockJournalDb = MockJournalDb();
    final mockPersistenceLogic = MockPersistenceLogic();
    final mockNavService = MockNavService();
    final mockNotificationService = MockNotificationService();
    final mockTimeService = MockTimeService();
    final mockLoggingService = MockLoggingService();
    final mockEditorStateService = MockEditorStateService();
    final mockSecureStorage = MockSecureStorage();
    final settingsDb = SettingsDb(inMemoryDatabase: true);

    when(
      () => mockUpdateNotifications.updateStream,
    ).thenAnswer((_) => Stream<Set<String>>.fromIterable([]));
    when(
      () => mockEditorStateService.getUnsavedStream(any(), any()),
    ).thenAnswer((_) => Stream<bool>.fromIterable([false]));
    when(() => mockEditorStateService.getDelta(any())).thenReturn(null);
    when(() => mockEditorStateService.getSelection(any())).thenReturn(null);
    when(() => mockEditorStateService.entryIsUnsaved(any())).thenReturn(false);

    // Mock secure storage for vector clock
    when(
      () => mockSecureStorage.readValue(any()),
    ).thenAnswer((_) async => null);
    when(
      () => mockSecureStorage.writeValue(any(), any()),
    ).thenAnswer((_) async {});

    // Mock journal db
    when(
      () => mockJournalDb.getConfigFlag(any()),
    ).thenAnswer((_) async => false);

    // setUpTestGetIt registers stock JournalDb/SettingsDb/UpdateNotifications/
    // LoggingService instances; swap in this file's stubbed ones and add the
    // services the checklist widgets resolve on top.
    await setUpTestGetIt(
      additionalSetup: () {
        getIt
          ..unregister<SettingsDb>()
          ..registerSingleton<SettingsDb>(settingsDb)
          ..unregister<UpdateNotifications>()
          ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
          ..unregister<JournalDb>()
          ..registerSingleton<JournalDb>(mockJournalDb)
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<NotificationService>(mockNotificationService)
          ..registerSingleton<TimeService>(mockTimeService)
          ..unregister<LoggingService>()
          ..registerSingleton<LoggingService>(mockLoggingService)
          ..registerSingleton<SyncDatabase>(
            SyncDatabase(inMemoryDatabase: true),
          )
          ..registerSingleton<SecureStorage>(mockSecureStorage)
          ..registerSingleton<OutboxService>(MockOutboxService())
          ..registerSingleton<VectorClockService>(buildVectorClockService())
          ..registerSingleton<EditorDb>(EditorDb(inMemoryDatabase: true))
          ..registerSingleton<EditorStateService>(mockEditorStateService);
      },
    );
  });

  tearDownAll(tearDownTestGetIt);

  group('ChecklistsWidget', () {
    late Task mockTask;
    late MockChecklistRepository mockChecklistRepository;

    setUp(() {
      final dateTime = DateTime(2024);
      final dateTimeTo = DateTime(2024, 1, 1, 1);
      final mockJournalDb = getIt<JournalDb>() as MockJournalDb;
      mockTask = JournalEntity.task(
        meta: Metadata(
          id: 'task1',
          createdAt: dateTime,
          updatedAt: dateTime,
          dateFrom: dateTime,
          dateTo: dateTimeTo,
          starred: false,
          private: false,
          categoryId: 'category1',
        ),
        entryText: const EntryText(plainText: 'Test Task'),
        data: TaskData(
          title: 'Test Task',
          status: TaskStatus.open(
            id: 'status1',
            createdAt: dateTime,
            utcOffset: 0,
          ),
          dateFrom: dateTime,
          dateTo: dateTimeTo,
          statusHistory: [],
          checklistIds: ['checklist1', 'checklist2'],
        ),
      ) as Task;

      mockChecklistRepository = MockChecklistRepository();

      // Setup journal db mock for this test
      when(
        () => mockJournalDb.journalEntityById(mockTask.id),
      ).thenAnswer((_) async => mockTask);
      // The checklist controllers resolve each checklist's items through
      // readShownChecklistItems (ADR 0105); these checklists list none.
      stubListedItemsNameTheirChecklist(mockJournalDb, () => const []);

      // Mock checklist entities
      when(() => mockJournalDb.journalEntityById('checklist1')).thenAnswer(
        (_) async => JournalEntity.checklist(
          meta: Metadata(
            id: 'checklist1',
            createdAt: dateTime,
            updatedAt: dateTime,
            dateFrom: dateTime,
            dateTo: dateTime,
            starred: false,
            private: false,
          ),
          data: const ChecklistData(
            title: 'Checklist 1',
            linkedChecklistItems: [],
            linkedTasks: ['task1'],
          ),
        ),
      );

      when(() => mockJournalDb.journalEntityById('checklist2')).thenAnswer(
        (_) async => JournalEntity.checklist(
          meta: Metadata(
            id: 'checklist2',
            createdAt: dateTime,
            updatedAt: dateTime,
            dateFrom: dateTime,
            dateTo: dateTime,
            starred: false,
            private: false,
          ),
          data: const ChecklistData(
            title: 'Checklist 2',
            linkedChecklistItems: [],
            linkedTasks: ['task1'],
          ),
        ),
      );

      // Mock any other entity id (for cases where we don't have checklists)
      // Note: This must come BEFORE the specific mocks to avoid conflicts
      registerFallbackValue('');
    });

    Widget createTestWidget({
      List<String>? checklistIds,
      Task? task,
    }) {
      final testTask = task ?? mockTask;
      final taskWithIds = testTask.copyWith(
        data: testTask.data.copyWith(
          checklistIds: checklistIds ?? testTask.data.checklistIds,
        ),
      );

      return ProviderScope(
        overrides: withServiceOverrides([
          entryControllerProvider(testTask.id).overrideWith(
            () => MockEntryController(mockEntry: taskWithIds),
          ),
          checklistRepositoryProvider.overrideWithValue(
            mockChecklistRepository,
          ),
        ]),
        child: WidgetTestBench(
          child: ChecklistsWidget(
            entryId: testTask.id,
            task: testTask,
          ),
        ),
      );
    }

    testWidgets('renders checklist cards (one per checklist)', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(ChecklistCardWrapper), findsNWidgets(2));
      expect(find.text('Checklist 1'), findsOneWidget);
      expect(find.text('Checklist 2'), findsOneWidget);
      final entrances = tester
          .widgetList<SizeFadeEntrance>(find.byType(SizeFadeEntrance))
          .toList();
      expect(entrances, hasLength(2));
      expect(
        entrances.every((entrance) => !entrance.animate),
        isTrue,
      );
    });

    testWidgets('animates a checklist added after the initial task build', (
      tester,
    ) async {
      final initialTask = mockTask.copyWith(
        data: mockTask.data.copyWith(checklistIds: const []),
      );
      final controller = _MutableEntryController(initialTask);
      final checklistCompleter = Completer<Checklist?>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider(mockTask.id).overrideWith(
              () => controller,
            ),
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
            checklistControllerProvider(const (
              id: 'checklist1',
              taskId: 'task1',
            )).overrideWith(
              () => _DelayedChecklistController(
                checklistCompleter.future,
                const (id: 'checklist1', taskId: 'task1'),
              ),
            ),
          ]),
          child: WidgetTestBench(
            child: Consumer(
              builder: (context, ref, _) {
                final currentTask = ref
                    .watch(entryControllerProvider(mockTask.id))
                    .value
                    ?.entry;
                if (currentTask is! Task) return const SizedBox.shrink();
                return ChecklistsWidget(
                  entryId: currentTask.id,
                  task: currentTask,
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(SizeFadeEntrance), findsNothing);

      final taskWithChecklist = initialTask.copyWith(
        data: initialTask.data.copyWith(checklistIds: const ['checklist1']),
      );
      controller.emit(taskWithChecklist);
      await tester.pump();
      await tester.pump();
      expect(
        find.byType(SizeFadeEntrance, skipOffstage: false),
        findsNothing,
      );

      // An unrelated task rebuild can arrive before the checklist provider
      // resolves. The inserted id must remain pending through that rebuild.
      controller.emit(
        taskWithChecklist.copyWith(
          entryText: const EntryText(plainText: 'Updated task note'),
        ),
      );
      await tester.pump();
      await tester.pump();

      final checklist = await getIt<JournalDb>().journalEntityById(
        'checklist1',
      );
      checklistCompleter.complete(checklist! as Checklist);
      await tester.pump();
      await tester.pump();

      final entrance = tester.widget<SizeFadeEntrance>(
        find.byKey(
          const ValueKey('checklist-checklist1-task1'),
          skipOffstage: false,
        ),
      );
      expect(entrance.animate, isTrue);
    });

    testWidgets('switching tasks seeds the next task without an entrance', (
      tester,
    ) async {
      final firstTask = mockTask.copyWith(
        data: mockTask.data.copyWith(checklistIds: const ['checklist1']),
      );
      final secondTask = mockTask.copyWith(
        meta: mockTask.meta.copyWith(id: 'task2'),
        data: mockTask.data.copyWith(
          title: 'Second task',
          checklistIds: const ['checklist2'],
        ),
      );
      final firstChecklist =
          (await getIt<JournalDb>().journalEntityById('checklist1'))!
              as Checklist;
      final secondChecklist =
          (await getIt<JournalDb>().journalEntityById('checklist2'))!
              as Checklist;
      var currentTask = firstTask;
      late StateSetter setCurrentTask;

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider(firstTask.id).overrideWith(
              () => MockEntryController(mockEntry: firstTask),
            ),
            entryControllerProvider(secondTask.id).overrideWith(
              () => MockEntryController(mockEntry: secondTask),
            ),
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
            checklistControllerProvider(const (
              id: 'checklist1',
              taskId: 'task1',
            )).overrideWith(
              () => _StubChecklistController(firstChecklist, const (
                id: 'checklist1',
                taskId: 'task1',
              )),
            ),
            checklistControllerProvider(const (
              id: 'checklist2',
              taskId: 'task2',
            )).overrideWith(
              () => _StubChecklistController(secondChecklist, const (
                id: 'checklist2',
                taskId: 'task2',
              )),
            ),
          ]),
          child: WidgetTestBench(
            child: StatefulBuilder(
              builder: (context, setState) {
                setCurrentTask = setState;
                return ChecklistsWidget(
                  entryId: currentTask.id,
                  task: currentTask,
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final firstEntrance = tester.widget<SizeFadeEntrance>(
        find.byKey(
          const ValueKey('checklist-checklist1-task1'),
          skipOffstage: false,
        ),
      );
      expect(firstEntrance.animate, isFalse);

      setCurrentTask(() => currentTask = secondTask);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      expect(
        find.byKey(
          const ValueKey('checklist-checklist1-task1'),
          skipOffstage: false,
        ),
        findsNothing,
      );
      final secondEntrance = tester.widget<SizeFadeEntrance>(
        find.byKey(
          const ValueKey('checklist-checklist2-task2'),
          skipOffstage: false,
        ),
      );
      expect(secondEntrance.animate, isFalse);
    });

    testWidgets(
      'skips a card whose checklist resolves to null (deleted / stale id still '
      'listed in checklistIds)',
      (tester) async {
        // checklist2 is still referenced by the task but its controller now
        // resolves to null (deleted). The per-card Consumer must collapse that
        // card to SizedBox.shrink while still rendering the surviving card.
        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider('task1').overrideWith(
                () => MockEntryController(mockEntry: mockTask),
              ),
              checklistRepositoryProvider.overrideWithValue(
                mockChecklistRepository,
              ),
              checklistControllerProvider((
                id: 'checklist2',
                taskId: 'task1',
              )).overrideWith(
                () => _StubChecklistController(null, const (
                  id: 'checklist2',
                  taskId: 'task1',
                )),
              ),
            ]),
            child: WidgetTestBench(
              child: ChecklistsWidget(
                entryId: 'task1',
                task: mockTask,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump(const Duration(milliseconds: 350));

        // Only the surviving checklist1 card is built; checklist2 collapsed.
        expect(find.byType(ChecklistCardWrapper), findsOneWidget);
        expect(find.text('Checklist 1'), findsOneWidget);
        expect(find.text('Checklist 2'), findsNothing);
      },
    );

    testWidgets('without a checklist nothing takes up room, also when the '
        'task still lists one that is gone', (tester) async {
      for (final ids in [
        const <String>[],
        const ['checklist1'],
      ]) {
        const gone = (id: 'checklist1', taskId: 'task1');
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(ids),
            overrides: withServiceOverrides([
              entryControllerProvider('task1').overrideWith(
                () => MockEntryController(
                  mockEntry: mockTask.copyWith(
                    data: mockTask.data.copyWith(checklistIds: ids),
                  ),
                ),
              ),
              checklistRepositoryProvider.overrideWithValue(
                mockChecklistRepository,
              ),
              checklistControllerProvider(gone).overrideWith(
                () => _StubChecklistController(null, gone),
              ),
            ]),
            child: WidgetTestBench(
              child: Align(
                alignment: Alignment.topLeft,
                child: ChecklistsWidget(entryId: 'task1', task: mockTask),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Add a checklist'), findsNothing);
        expect(tester.getSize(find.byType(ChecklistsWidget)).height, 0);
      }
    });

    testWidgets('a checklist just added on this device opens ready to type in, '
        'marked for the page to scroll to, and shows what is typed', (
      tester,
    ) async {
      final focusKey = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider('task1').overrideWith(
              () => MockEntryController(mockEntry: mockTask),
            ),
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
          ]),
          child: WidgetTestBench(
            child: SingleChildScrollView(
              child: ChecklistsWidget(
                entryId: 'task1',
                task: mockTask,
                newChecklistFocusKey: focusKey,
              ),
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.byKey(ChecklistCardKeys.addField), findsNothing);
      expect(focusKey.currentContext, isNull);

      ProviderScope.containerOf(tester.element(find.byType(ChecklistsWidget)))
          .read(taskFocusControllerProvider('task1').notifier)
          .publishNewChecklistFocus('checklist2');
      await _settle(tester);

      final added = find.byKey(const ValueKey('checklist-checklist2-task1'));
      final field = find.descendant(
        of: added,
        matching: find.byKey(ChecklistCardKeys.addField),
      );
      expect(field, findsOneWidget);
      expect(find.byKey(ChecklistCardKeys.addField), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(focusKey)).dy,
        tester.getTopLeft(added).dy,
      );

      await tester.enterText(field, 'Count the eggs');
      await tester.pump();
      expect(find.text('Count the eggs'), findsOneWidget);
    });

    testWidgets('two checklists still empty are as tall as each other, one '
        'right under the other', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await _settle(tester);

      Rect card(String id) =>
          tester.getRect(find.byKey(ValueKey('checklist-$id-task1')));
      expect(card('checklist1').height, card('checklist2').height);
      expect(card('checklist2').top, card('checklist1').bottom);
      // An empty one holds its add row and the room around its name, no gap.
      expect(card('checklist1').height, lessThan(3 * TapTargets.compact));
    });

    testWidgets('a checklist added from another one opens ready to type in', (
      tester,
    ) async {
      final service = MockEntryCreationService();
      final second = await getIt<JournalDb>().journalEntityById('checklist2');
      final oneChecklist = mockTask.copyWith(
        data: mockTask.data.copyWith(checklistIds: const ['checklist1']),
      );
      final controller = _MutableEntryController(oneChecklist);
      when(
        () => service.createChecklist(task: any(named: 'task')),
      ).thenAnswer((_) async {
        ProviderScope.containerOf(tester.element(find.byType(ChecklistsWidget)))
            .read(taskFocusControllerProvider('task1').notifier)
            .publishNewChecklistFocus('checklist2');
        controller.emit(mockTask);
        return second;
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider('task1').overrideWith(() => controller),
            checklistRepositoryProvider.overrideWithValue(
              mockChecklistRepository,
            ),
            entryCreationServiceProvider.overrideWithValue(service),
          ]),
          child: WidgetTestBench(
            child: ChecklistsWidget(entryId: 'task1', task: oneChecklist),
          ),
        ),
      );
      await _settle(tester);
      expect(find.byKey(ChecklistCardKeys.addField), findsNothing);

      await tester.tap(find.text('Checklist 1'));
      await _settle(tester);
      // A single checklist has none to change places with.
      expect(find.text('Reorder checklists'), findsNothing);
      await tester.tap(find.text('Add another checklist'));
      await _settle(tester);

      expect(find.text('Checklist 2'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('checklist-checklist2-task1')),
          matching: find.byKey(ChecklistCardKeys.addField),
        ),
        findsOneWidget,
      );
      expect(find.byKey(ChecklistCardKeys.addField), findsOneWidget);
    });

    for (final (move, from) in [
      ('Move down', 'Checklist 1'),
      ('Move up', 'Checklist 2'),
    ]) {
      testWidgets('"$move" in the reorder sheet saves the new order', (
        tester,
      ) async {
        final controller = MockEntryController(mockEntry: mockTask);
        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider('task1').overrideWith(() => controller),
              checklistRepositoryProvider.overrideWithValue(
                mockChecklistRepository,
              ),
            ]),
            child: WidgetTestBench(
              child: ChecklistsWidget(entryId: 'task1', task: mockTask),
            ),
          ),
        );
        await _settle(tester);
        await _openReorderSheet(tester);
        await _moveInSheet(tester, from, move);

        expect(controller.updateChecklistOrderCalls, [
          ['checklist2', 'checklist1'],
        ]);
      });
    }

    testWidgets('returns SizedBox.shrink when entry is null', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider('task1').overrideWith(
              () => MockEntryController(mockEntry: null),
            ),
          ]),
          child: WidgetTestBench(
            child: ChecklistsWidget(
              entryId: 'task1',
              task: mockTask,
            ),
          ),
        ),
      );

      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.byType(DsEdgeActionCard), findsNothing);
    });

    testWidgets('returns SizedBox.shrink when entry is not a Task', (
      tester,
    ) async {
      final dateTime = DateTime(2024);
      final dateTimeTo = DateTime(2024, 1, 1, 1);
      final journalEntry = JournalEntity.journalEntry(
        meta: Metadata(
          id: 'entry1',
          createdAt: dateTime,
          updatedAt: dateTime,
          dateFrom: dateTime,
          dateTo: dateTimeTo,
          starred: false,
          private: false,
        ),
        entryText: const EntryText(plainText: 'Journal Entry'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entryControllerProvider('task1').overrideWith(
              () => MockEntryController(mockEntry: journalEntry),
            ),
          ]),
          child: WidgetTestBench(
            child: ChecklistsWidget(
              entryId: 'task1',
              task: mockTask,
            ),
          ),
        ),
      );

      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.byType(DsEdgeActionCard), findsNothing);
    });

    testWidgets('handles null checklistIds correctly', (tester) async {
      final taskWithNullIds = mockTask.copyWith(
        data: mockTask.data.copyWith(checklistIds: null),
      );

      await tester.pumpWidget(createTestWidget(task: taskWithNullIds));

      // With empty checklists, no ChecklistCardWrapper widgets are rendered
      expect(find.byType(ChecklistCardWrapper), findsNothing);
    });

    testWidgets(
      'a checklist the task lists after a drag is shown — the dragged order '
      'does not hide it (ChecklistMembership.tla, PageShowsChecklists)',
      (tester) async {
        final dateTime = DateTime(2024);
        when(
          () => (getIt<JournalDb>() as MockJournalDb).journalEntityById(
            'checklist3',
          ),
        ).thenAnswer(
          (_) async => JournalEntity.checklist(
            meta: Metadata(
              id: 'checklist3',
              createdAt: dateTime,
              updatedAt: dateTime,
              dateFrom: dateTime,
              dateTo: dateTime,
              starred: false,
              private: false,
            ),
            data: const ChecklistData(
              title: 'Checklist 3',
              linkedChecklistItems: [],
              linkedTasks: ['task1'],
            ),
          ),
        );
        final controller = _RecordingEntryController(mockTask);
        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryControllerProvider('task1').overrideWith(() => controller),
              checklistRepositoryProvider.overrideWithValue(
                mockChecklistRepository,
              ),
            ]),
            child: WidgetTestBench(
              child: ChecklistsWidget(entryId: 'task1', task: mockTask),
            ),
          ),
        );
        await _settle(tester);
        await _openReorderSheet(tester);
        await _moveInSheet(tester, 'Checklist 2', 'Move up');
        await tester.tap(find.byIcon(LottiIcons.close));
        await _settle(tester);
        expect(controller.updateChecklistOrderCalls, [
          ['checklist2', 'checklist1'],
        ]);

        // The drag's save lands, and the agent (or sync) lists a third
        // checklist on the task.
        controller.emit(
          mockTask.copyWith(
            data: mockTask.data.copyWith(
              checklistIds: ['checklist2', 'checklist1', 'checklist3'],
            ),
          ),
        );
        await _settle(tester);

        expect(find.text('Checklist 3'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Checklist 2')).dy,
          lessThan(tester.getTopLeft(find.text('Checklist 1')).dy),
          reason: 'the stored order, which the drag saved, is kept',
        );
      },
    );
  });
}
