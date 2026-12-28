import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/fts5_stubs.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';
import '../../../categories/test_utils.dart';

const blocks = DirectedRelation(EntryLinkType.blocks);
const blockedBy = DirectedRelation(EntryLinkType.blocks, inverse: true);
const duplicates = DirectedRelation(EntryLinkType.duplicates);

class _Groups extends TaskLinkGroupsController {
  new(this._groups);

  final FutureOr<TaskLinkGroups> _groups;

  @override
  Future<TaskLinkGroups> build() async => _groups;
}

void main() {
  setUpAll(registerAllFallbackValues);

  group('LinkTaskModal', () {
    late MockJournalDb mockJournalDb;
    late MockFts5Db mockFts5Db;
    late MockPersistenceLogic mockPersistenceLogic;
    late MockUpdateNotifications mockUpdateNotifications;
    late MockEntitiesCacheService cache;

    final now = DateTime(2025, 12, 31, 12);

    Task buildTask({
      String id = 'task-1',
      String title = 'Test Task',
      TaskStatus? status,
    }) => TestTaskFactory.create(
      id: id,
      title: title,
      status: status,
      createdAt: now,
      dateFrom: now,
      dateTo: now,
    );

    // Pumps a button that opens the modal, taps it, and settles.
    Future<void> openModal(
      WidgetTester tester, {
      FutureOr<TaskLinkGroups> groups = TaskLinkGroups.empty,
      MediaQueryData? mediaQueryData,
      MockJournalRepository? journalRepo,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            entitiesCacheServiceProvider.overrideWithValue(cache),
            taskLinkGroupsControllerProvider(
              'current-task',
            ).overrideWith(() => _Groups(groups)),
            if (journalRepo != null)
              journalRepositoryProvider.overrideWithValue(journalRepo),
          ]),
          child: WidgetTestBench(
            mediaQueryData: mediaQueryData,
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  await LinkTaskModal.show(
                    context: context,
                    currentTaskId: 'current-task',
                  );
                },
                child: const Text('Open Modal'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Modal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    /// Types [query] and lets the picker settle on it: past the debounce, then
    /// a frame for the full-text lookup to land and be committed. Rows, the
    /// create row and the empty state all move together at the end of this.
    Future<void> search(WidgetTester tester, String query) async {
      await tester.enterText(find.byType(TextField), query);
      await tester.pump(entityPickerSearchDebounce);
      await tester.pump();
    }

    /// Picks [relation] as a user does: on its chip, or for the less common
    /// ones in the sheet behind "More…".
    Future<void> pickRelation(
      WidgetTester tester,
      DirectedRelation relation,
    ) async {
      final chip = find.byKey(ValueKey('relation-chip-${relation.id}'));
      if (chip.evaluate().isNotEmpty) {
        await tester.tap(chip);
        await tester.pump();
        return;
      }
      await tester.tap(find.byKey(const ValueKey('relation-chip-more')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final row = find.byKey(ValueKey('relation-${relation.id}'));
      await tester.ensureVisible(row);
      await tester.pump();
      await tester.tap(row);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    DesignSystemChip chip(WidgetTester tester, String id) => tester.widget(
      find.byKey(ValueKey('relation-chip-$id')),
    );

    void stubTasks(List<Task> tasks) {
      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => tasks);
    }

    setUp(() async {
      // _selectTask awaits a HapticFeedback call before popping — under the
      // test binding that never resolves without a mock handler (see
      // test/README.md's "Platform-channel calls in widgets" section).
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            return null;
          });

      await getIt.reset();

      mockJournalDb = MockJournalDb();
      mockFts5Db = MockFts5Db();
      mockPersistenceLogic = MockPersistenceLogic();
      mockUpdateNotifications = MockUpdateNotifications();

      when(
        () => mockUpdateNotifications.updateStream,
      ).thenAnswer((_) => const Stream.empty());

      // Default: return empty task list
      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => <JournalEntity>[]);

      // Default: FTS returns empty
      when(
        () => anyMatchIds(mockFts5Db),
      ).thenAnswer((_) async => <String>[]);

      when(
        () => mockJournalDb.getJournalEntitiesForIds(any()),
      ).thenAnswer((_) async => <JournalEntity>[]);

      // createTask reads the anchor to inherit its privacy.
      when(
        () => mockJournalDb.journalEntityById(any()),
      ).thenAnswer((_) async => null);

      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          // ignore: avoid_redundant_argument_values
          linkType: EntryLinkType.basic,
        ),
      ).thenAnswer((_) async => true);

      cache = MockEntitiesCacheService();
      when(() => cache.sortedCategories).thenReturn([
        CategoryTestUtils.createTestCategory(id: 'cat-a', name: 'A'),
        CategoryTestUtils.createTestCategory(id: 'cat-b', name: 'B'),
      ]);

      when(() => cache.getCategoryById('cat-a')).thenReturn(
        CategoryTestUtils.createTestCategory(id: 'cat-a', name: 'Ice Garden'),
      );

      getIt
        // EntryController resolves this in a field initializer, so any test
        // overriding the controller still constructs the base class.
        ..registerSingleton<EditorStateService>(MockEditorStateService())
        ..registerSingleton<EntitiesCacheService>(cache)
        ..registerSingleton<JournalDb>(mockJournalDb)
        ..registerSingleton<Fts5Db>(mockFts5Db)
        ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
        ..registerSingleton<UpdateNotifications>(mockUpdateNotifications);
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
      await getIt.reset();
    });

    testWidgets(
      'a full-text hit outside the prefetched window is fetched by id, so a '
      'backlog larger than the window cannot make the picker deny a task that '
      'exists',
      (tester) async {
        // The prefetch window holds one task; the match is a different one.
        stubTasks([buildTask(id: 'in-window', title: 'Prefetched task')]);
        when(
          () => anyMatchIds(mockFts5Db),
        ).thenAnswer((_) async => <String>['beyond-window']);
        when(() => mockJournalDb.getJournalEntitiesForIds(any())).thenAnswer(
          (_) async => [
            buildTask(id: 'beyond-window', title: 'Task past the 200th row'),
          ],
        );

        await openModal(tester);
        await search(tester, 'past');
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Task past the 200th row'), findsOneWidget);
        // Only the ids the window did not already hold are re-fetched.
        verify(
          () => mockJournalDb.getJournalEntitiesForIds({'beyond-window'}),
        ).called(greaterThanOrEqualTo(1));

        // ...and the row can actually be picked. Asserting only that it
        // renders is what let a version ship that surfaced the task and then
        // threw on the tap, because rows were built from a wider set than
        // picks were resolved against.
        await tester.tap(find.text('Task past the 200th row'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        verify(
          () => mockPersistenceLogic.createLink(
            fromId: 'current-task',
            toId: 'beyond-window',
            // ignore: avoid_redundant_argument_values
            linkType: EntryLinkType.basic,
          ),
        ).called(1);
      },
    );

    testWidgets(
      'a finished task is offered — "Follows up on", "Duplicates", "Fixes" and '
      '"Supersedes" all routinely reference work that is already done',
      (tester) async {
        stubTasks([]);
        when(
          () => anyMatchIds(mockFts5Db),
        ).thenAnswer((_) async => <String>['done-task']);
        when(() => mockJournalDb.getJournalEntitiesForIds(any())).thenAnswer(
          (_) async => [
            TestTaskFactory.create(
              id: 'done-task',
              title: 'Already finished',
              status: TaskStatus.done(
                id: 's',
                createdAt: DateTime(2024),
                utcOffset: 0,
              ),
            ),
          ],
        );

        await openModal(tester);
        await search(tester, 'finish');
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Already finished'), findsOneWidget);
      },
    );

    testWidgets(
      'the browse prefetch names every category plus uncategorized — an empty '
      'category list is not "no filter", it short-circuits the query to match '
      'nothing at all',
      (tester) async {
        stubTasks([buildTask(id: 't1', title: 'Some task')]);

        await openModal(tester);

        final captured =
            verify(
                  () => mockJournalDb.getTasks(
                    starredStatuses: any(named: 'starredStatuses'),
                    taskStatuses: any(named: 'taskStatuses'),
                    categoryIds: captureAny(named: 'categoryIds'),
                    limit: any(named: 'limit'),
                  ),
                ).captured.last
                as List<String>;

        expect(captured, containsAll(<String>['cat-a', 'cat-b']));
        // The empty string is how the query builder spells "uncategorized";
        // without it, tasks with no category are unreachable.
        expect(captured, contains(''));
      },
    );

    testWidgets('renders title "What is the task?"', (tester) async {
      await openModal(tester);

      // DesignSystemSearch renders the hint both as a visible overlay and as
      // the (transparent) TextField hint, so allow more than one match.
      expect(
        find.text('Name a new task or find one'),
        findsWidgets,
      );
      expect(find.byIcon(LottiIcons.search), findsOneWidget);
    });

    testWidgets(
      'opens via the shared Wolt responsive modal, not a '
      'DraggableScrollableSheet reveal',
      (tester) async {
        await openModal(tester);

        // ModalUtils.showSinglePageModal's own responsive dialog/bottom-sheet
        // breakpoint logic is covered by test/widgets/modal/modal_utils_test.dart
        // — this just confirms LinkTaskModal no longer sizes itself via the
        // old, unprecedented DraggableScrollableSheet reveal.
        expect(find.byType(DraggableScrollableSheet), findsNothing);
      },
    );

    testWidgets(
      'renders correctly on a wide desktop viewport too — the same '
      'responsive modal path every other task-page picker uses',
      (tester) async {
        // Desktop sizing crosses WoltModalConfig.pageBreakpoint (560), so
        // ModalUtils.showSinglePageModal resolves to its dialog variant.
        await openModal(
          tester,
          mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
        );

        expect(find.text('What is the task?'), findsOneWidget);
        expect(find.byType(DraggableScrollableSheet), findsNothing);
      },
    );

    testWidgets('displays tasks from database', (tester) async {
      final testTasks = [
        buildTask(title: 'First Task'),
        buildTask(id: 'task-2', title: 'Second Task'),
      ];

      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => testTasks);

      await openModal(tester);

      expect(find.text('First Task'), findsOneWidget);
      expect(find.text('Second Task'), findsOneWidget);
    });

    testWidgets('excludes current task from results', (tester) async {
      final testTasks = [
        buildTask(id: 'current-task', title: 'Current Task'),
        buildTask(id: 'other-task', title: 'Other Task'),
      ];

      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => testTasks);

      await openModal(tester);

      // Current task should be filtered out
      expect(find.text('Current Task'), findsNothing);
      expect(find.text('Other Task'), findsOneWidget);
    });

    group('tasks that are linked already', () {
      TaskLinkGroups linked(Task task, {TaskLinkKind? kind}) => TaskLinkGroups(
        flat: const [],
        typed: [
          TaskLinkEntry(
            linkId: 'link-1',
            task: task,
            kind: kind ?? TaskLinkKind.blocks,
            direction: TaskLinkDirection.incoming,
          ),
        ],
      );

      testWidgets('stay listed, last, and say how they are linked', (
        tester,
      ) async {
        final task = buildTask(id: 'linked-task', title: 'Calibrate feeder');
        stubTasks([task, buildTask(id: 'free-task', title: 'Order pebbles')]);

        await openModal(tester, groups: linked(task));

        expect(find.text('Already linked · Blocked by'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Calibrate feeder')).dy,
          greaterThan(tester.getTopLeft(find.text('Order pebbles')).dy),
        );
      });

      testWidgets('cannot be picked, by a tap or by Enter', (tester) async {
        final task = buildTask(id: 'linked-task', title: 'Calibrate feeder');
        stubTasks([task]);
        await openModal(tester, groups: linked(task));

        await tester.tap(find.text('Calibrate feeder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        verifyNever(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        );
        expect(find.text('What is the task?'), findsOneWidget);
      });

      testWidgets('until the links are known no task can be picked, but one '
          'can be named', (tester) async {
        stubTasks([buildTask(id: 'other-task', title: 'Calibrate feeder')]);
        final groups = Completer<TaskLinkGroups>();
        await openModal(tester, groups: groups.future);

        await tester.tap(find.text('Calibrate feeder'));
        await tester.pump();
        verifyNever(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        );
        await search(tester, 'Order pebbles');
        expect(
          find.byKey(const ValueKey('link-picker-create')),
          findsOneWidget,
        );
        await search(tester, '');

        groups.complete(TaskLinkGroups.empty);
        await tester.pump();
        await tester.pump();
        await tester.tap(find.text('Calibrate feeder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        verify(
          () => mockPersistenceLogic.createLink(
            fromId: 'current-task',
            toId: 'other-task',
            // ignore: avoid_redundant_argument_values
            linkType: EntryLinkType.basic,
          ),
        ).called(1);
      });
    });

    for (final (label, status) in [
      ('Open', TaskStatus.open(id: 's', createdAt: now, utcOffset: 0)),
      (
        'Blocked',
        TaskStatus.blocked(
          id: 's',
          createdAt: now,
          utcOffset: 0,
          reason: 'Test reason',
        ),
      ),
      ('Done', TaskStatus.done(id: 's', createdAt: now, utcOffset: 0)),
      ('Rejected', TaskStatus.rejected(id: 's', createdAt: now, utcOffset: 0)),
    ]) {
      testWidgets('a task shows its category, and "$label" as a mark a '
          'screen reader hears', (tester) async {
        stubTasks([
          TestTaskFactory.create(
            id: 'other-task',
            title: 'Order pebbles',
            status: status,
            createdAt: now,
            dateFrom: now,
            dateTo: now,
            categoryId: 'cat-a',
          ),
        ]);

        await openModal(tester);

        expect(find.text('Ice Garden'), findsOneWidget);
        expect(find.text(label), findsNothing);
        expect(
          tester.widget<StatusGlyph>(find.byType(StatusGlyph)).status,
          status,
        );
        expect(
          find.bySemanticsLabel(RegExp('Order pebbles, .*$label')),
          findsOneWidget,
        );
      });
    }

    testWidgets('without another task the sheet is just the field', (
      tester,
    ) async {
      await openModal(tester);

      expect(find.text('Link one you have'), findsNothing);
      expect(find.text('No tasks available to link'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets(
      'filters the list down to the matching task once the search settles',
      (tester) async {
        final testTasks = [
          buildTask(title: 'Apple Task'),
          buildTask(id: 'task-2', title: 'Banana Task'),
          buildTask(id: 'task-3', title: 'Cherry Task'),
        ];

        when(
          () => mockJournalDb.getTasks(
            starredStatuses: any(named: 'starredStatuses'),
            taskStatuses: any(named: 'taskStatuses'),
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => testTasks);

        await openModal(tester);

        // Enter search query with no matches
        await search(tester, 'xyz123');

        // No longer a dead end: the query the user typed is offered as a task
        // to create. The "No tasks found" message it replaces still exists for
        // pickers without a create path (the blocker picker).
        expect(find.text('No tasks found'), findsNothing);
        expect(
          find.byKey(const ValueKey('link-picker-create')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a query that eliminates every result replaces the list with the offer '
      'to create the task that was searched for',
      (tester) async {
        stubTasks([buildTask(title: 'Apple Task')]);

        await openModal(tester);

        // Before searching: the task is shown, no empty state, and nothing to
        // create because nothing has been typed.
        expect(find.text('Apple Task'), findsOneWidget);
        expect(find.text('No tasks available to link'), findsNothing);
        expect(find.byKey(const ValueKey('link-picker-create')), findsNothing);

        // A query with no FTS5 match (default stub) and no title-substring
        // match filters the single task out.
        await search(tester, 'xyz123');

        // The list collapses, but to a create offer rather than an apology.
        // Neither empty-state message applies: noTasksToLink is for an empty
        // backlog, and noTasksFound is for pickers with no create path.
        expect(find.text('Apple Task'), findsNothing);
        expect(find.text('No tasks found'), findsNothing);
        expect(find.text('No tasks available to link'), findsNothing);
        expect(
          find.byKey(const ValueKey('link-picker-create')),
          findsOneWidget,
        );
      },
    );

    testWidgets('clear button clears search text', (tester) async {
      final testTasks = [
        buildTask(),
      ];

      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => testTasks);

      await openModal(tester);

      // Enter search text
      await search(tester, 'search text');

      // Clear button should appear
      expect(find.byIcon(LottiIcons.closeCircled), findsOneWidget);

      // Tap clear button
      await tester.tap(find.byIcon(LottiIcons.closeCircled));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Search field should be empty
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, isEmpty);
    });

    testWidgets('tapping task creates link and closes modal', (tester) async {
      final testTask = buildTask(id: 'task-to-link', title: 'Task to Link');

      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => [testTask]);

      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          // ignore: avoid_redundant_argument_values
          linkType: EntryLinkType.basic,
        ),
      ).thenAnswer((_) async => true);

      await openModal(tester);

      // Tap the task
      await tester.tap(find.text('Task to Link'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Verify link was created as a plain (basic) link, the default
      verify(
        () => mockPersistenceLogic.createLink(
          fromId: 'current-task',
          toId: 'task-to-link',
          // ignore: avoid_redundant_argument_values
          linkType: EntryLinkType.basic,
        ),
      ).called(1);
      // The modal actually pops on success, not just createLink firing.
      expect(find.text('What is the task?'), findsNothing);
    });

    testWidgets(
      'a committed link is confirmed with an Undo that removes exactly the '
      'relation just written',
      (tester) async {
        final repo = MockJournalRepository();
        when(
          () => repo.removeTypedLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => 1);
        stubTasks([buildTask(id: 'blocker-task', title: 'Blocker Task')]);
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: EntryLinkType.blocks,
          ),
        ).thenAnswer((_) async => true);

        await openModal(tester, journalRepo: repo);
        await pickRelation(tester, blockedBy);
        await tester.tap(find.text('Blocker Task'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // What happened as the toast title, the task as its description — the
        // one-line title would ellipsize a real task name away.
        expect(find.text('Linked'), findsOneWidget);
        expect(find.text('Blocker Task'), findsWidgets);

        await tester.tap(find.text('Undo').last);
        await tester.pump();

        // The exact triple the link was created under — not a broader removal
        // that could take out another relationship the pair also holds.
        verify(
          () => repo.removeTypedLink(
            fromId: 'blocker-task',
            toId: 'current-task',
            linkType: 'BlocksLink',
          ),
        ).called(1);
      },
    );

    /// Drives a link commit through to its Undo, with [removeResult] deciding
    /// what the removal reports back.
    Future<void> undoWith(
      WidgetTester tester, {
      required Future<int> Function() removeResult,
    }) async {
      final repo = MockJournalRepository();
      when(
        () => repo.removeTypedLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) => removeResult());
      stubTasks([buildTask(id: 'other-task', title: 'Other Task')]);
      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          // ignore: avoid_redundant_argument_values
          linkType: EntryLinkType.basic,
        ),
      ).thenAnswer((_) async => true);

      await openModal(tester, journalRepo: repo);
      await tester.tap(find.text('Other Task'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Undo').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets(
      'an undo that removed nothing says so — the delete returns a row count '
      'and throws nothing, so silence read exactly like success',
      (tester) async {
        await undoWith(tester, removeResult: () async => 0);

        expect(
          find.text("Couldn't unlink the task. Please try again."),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'an undo that throws says so too, rather than leaving the link in place '
      'behind a dismissed confirmation',
      (tester) async {
        await undoWith(
          tester,
          removeResult: () async => throw Exception('remove failed'),
        );

        expect(
          find.text("Couldn't unlink the task. Please try again."),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'a rejected link is not confirmed and offers no undo',
      (tester) async {
        stubTasks([buildTask(id: 'blocker-task', title: 'Blocker Task')]);
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: EntryLinkType.blocks,
          ),
        ).thenAnswer((_) async => false);

        await openModal(tester);
        await pickRelation(tester, blocks);
        await tester.tap(find.text('Blocker Task'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Undo'), findsNothing);
        expect(
          find.text(
            'This would create a blocking cycle — choose a different task.',
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'a rejected NON-blocking link does not blame a blocking cycle — only a '
      'blocks edge can fail that guard, so naming it states a cause that '
      'cannot apply and a remedy that would not help',
      (tester) async {
        stubTasks([buildTask(id: 'other-task', title: 'Other Task')]);
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: EntryLinkType.duplicates,
          ),
        ).thenAnswer((_) async => false);

        await openModal(tester);
        await pickRelation(tester, duplicates);
        await tester.tap(find.text('Other Task'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          find.text("Couldn't create the link. Please try again."),
          findsWidgets,
        );
        expect(
          find.text(
            'This would create a blocking cycle — choose a different task.',
          ),
          findsNothing,
        );
      },
    );

    testWidgets('starts on Related, with the common relations as chips', (
      tester,
    ) async {
      await openModal(tester);

      expect(chip(tester, 'basic.primary').label, 'Related');
      expect(chip(tester, 'basic.primary').selected, isTrue);
      expect(chip(tester, 'blocks.inverse').label, 'Blocked by');
      expect(chip(tester, 'followsUp.inverse').label, 'Follow-up');
      expect(chip(tester, 'more').label, 'More…');
      expect(chip(tester, 'more').selected, isFalse);
    });

    testWidgets('a link that lands while "More…" is open closes both sheets', (
      tester,
    ) async {
      stubTasks([buildTask(id: 'other-task', title: 'Calibrate feeder')]);
      final write = Completer<bool>();
      when(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          // ignore: avoid_redundant_argument_values
          linkType: EntryLinkType.basic,
        ),
      ).thenAnswer((_) => write.future);
      await openModal(tester);

      await tester.tap(find.text('Calibrate feeder'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('relation-chip-more')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey('relation-blocks.primary')),
        findsOneWidget,
      );

      write.complete(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(
        find.byKey(const ValueKey('relation-blocks.primary')),
        findsNothing,
      );
      expect(find.text('What is the task?'), findsNothing);
      expect(find.text('Open Modal'), findsOneWidget);
    });

    testWidgets(
      'a relation picked behind "More…" takes that chip, and the typed name '
      'is still there',
      (tester) async {
        await openModal(tester);
        await search(tester, 'Order pebbles');

        await pickRelation(tester, duplicates);

        expect(chip(tester, 'more').label, 'Duplicate of');
        expect(chip(tester, 'more').selected, isTrue);
        expect(chip(tester, 'basic.primary').selected, isFalse);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'Order pebbles',
        );
      },
    );

    testWidgets('the field takes the focus, on a phone too', (tester) async {
      await openModal(
        tester,
        mediaQueryData: const MediaQueryData(size: Size(390, 844)),
      );

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).focusNode,
        isA<FocusNode>().having((node) => node.hasFocus, 'focus', isTrue),
      );
    });

    testWidgets('Enter on an empty field links nothing', (tester) async {
      stubTasks([buildTask(id: 'other-task', title: 'Other Task')]);
      await openModal(tester);

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      verifyNever(
        () => mockPersistenceLogic.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
    });

    testWidgets(
      'typing puts Create first and the matching tasks under their own '
      'heading, on a sheet that keeps its height',
      (tester) async {
        stubTasks([
          buildTask(id: 'a', title: 'Order pebbles for the ramp'),
          buildTask(id: 'b', title: 'Calibrate feeder'),
        ]);
        await openModal(tester);
        final height = tester.getSize(find.byType(EntityPickerSheet)).height;
        expect(find.text('Link one you have'), findsOneWidget);
        expect(find.textContaining('Create'), findsNothing);

        await search(tester, 'Order pebbles');

        final create = tester.getTopLeft(find.text('Create “Order pebbles”'));
        final heading = tester.getTopLeft(find.text('Or link one you have'));
        final match = tester.getTopLeft(
          find.text('Order pebbles for the ramp'),
        );
        expect(create.dy, lessThan(heading.dy));
        expect(heading.dy, lessThan(match.dy));
        expect(find.text('Calibrate feeder'), findsNothing);
        expect(tester.getSize(find.byType(EntityPickerSheet)).height, height);
      },
    );

    testWidgets('the sheet stays above the on-screen keyboard', (
      tester,
    ) async {
      stubTasks([
        for (var i = 0; i < 20; i++) buildTask(id: 't$i', title: 'Task $i'),
      ]);
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openModal(
        tester,
        mediaQueryData: const MediaQueryData(
          size: Size(390, 844),
          viewInsets: EdgeInsets.only(bottom: 336),
        ),
      );

      expect(
        tester.getBottomLeft(find.byType(EntityPickerSheet)).dy,
        lessThanOrEqualTo(844 - 336),
      );
    });

    testWidgets(
      'selecting "Blocks" creates a blocks link in the primary direction',
      (tester) async {
        final testTask = buildTask(id: 'blocker-task', title: 'Blocker Task');
        when(
          () => mockJournalDb.getTasks(
            starredStatuses: any(named: 'starredStatuses'),
            taskStatuses: any(named: 'taskStatuses'),
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => [testTask]);
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: EntryLinkType.blocks,
          ),
        ).thenAnswer((_) async => true);

        await openModal(tester);
        await pickRelation(tester, blocks);

        await tester.tap(find.text('Blocker Task'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        verify(
          () => mockPersistenceLogic.createLink(
            fromId: 'current-task',
            toId: 'blocker-task',
            linkType: EntryLinkType.blocks,
          ),
        ).called(1);
      },
    );

    testWidgets(
      'selecting the inverse phrasing swaps fromId/toId before persisting',
      (tester) async {
        final testTask = buildTask(id: 'blocker-task', title: 'Blocker Task');
        when(
          () => mockJournalDb.getTasks(
            starredStatuses: any(named: 'starredStatuses'),
            taskStatuses: any(named: 'taskStatuses'),
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => [testTask]);
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: EntryLinkType.blocks,
          ),
        ).thenAnswer((_) async => true);

        await openModal(tester);
        await pickRelation(tester, blockedBy);

        await tester.tap(find.text('Blocker Task'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // "Is blocked by" + picking blocker-task ⇒ blocker-task is the
        // blocker (fromId), current-task is blocked (toId).
        verify(
          () => mockPersistenceLogic.createLink(
            fromId: 'blocker-task',
            toId: 'current-task',
            linkType: EntryLinkType.blocks,
          ),
        ).called(1);
      },
    );

    testWidgets(
      'a rejected cycle guard shows an error and keeps the modal open',
      (tester) async {
        final testTask = buildTask(id: 'blocker-task', title: 'Blocker Task');
        when(
          () => mockJournalDb.getTasks(
            starredStatuses: any(named: 'starredStatuses'),
            taskStatuses: any(named: 'taskStatuses'),
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => [testTask]);
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: EntryLinkType.blocks,
          ),
        ).thenAnswer((_) async => false);

        await openModal(tester);
        await pickRelation(tester, blocks);

        await tester.tap(find.text('Blocker Task'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Blocker Task'), findsOneWidget);
        // The Wolt-hosted picker can transiently mount two SnackBar widget
        // instances for a single logical show (a benign rendering artifact
        // also seen in edit_link_type_modal_test.dart) — assert on content.
        expect(
          find.text(
            'This would create a blocking cycle — choose a different task.',
          ),
          findsWidgets,
        );
      },
    );

    testWidgets('FTS5 matches are used for filtering', (tester) async {
      final testTasks = [
        buildTask(title: 'Apple Task'),
        buildTask(id: 'task-2', title: 'Banana Task'),
      ];

      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => testTasks);

      // FTS5 returns task-2 as a match
      when(
        () => anyMatchIds(mockFts5Db, 'special'),
      ).thenAnswer((_) async => ['task-2']);

      await openModal(tester);

      // Enter a search that matches only via FTS5. The lookup runs in
      // TaskSearchPickerBody._resolveQuery, which the picker awaits *before*
      // advancing the settled query — so by the time `search` returns the
      // match is already in the pool the rows are built from.
      await search(tester, 'special');

      // Task-2 should be visible because FTS5 matched it
      expect(find.text('Banana Task'), findsOneWidget);
    });

    testWidgets('handles FTS5 error gracefully', (tester) async {
      final testTasks = [
        buildTask(),
      ];

      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => testTasks);

      // FTS5 throws an error
      when(
        () => anyMatchIds(mockFts5Db),
      ).thenAnswer((_) async => throw Exception('FTS5 error'));

      await openModal(tester);

      // Enter search
      await search(tester, 'test');

      // Should fallback to title matching
      expect(find.text('Test Task'), findsOneWidget);
    });

    testWidgets(
      'ignores a stale FTS5 result that resolves after a newer query',
      (tester) async {
        final testTasks = [
          buildTask(title: 'Apple Task'),
          buildTask(id: 'task-2', title: 'Banana Task'),
        ];

        when(
          () => mockJournalDb.getTasks(
            starredStatuses: any(named: 'starredStatuses'),
            taskStatuses: any(named: 'taskStatuses'),
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => testTasks);

        final staleController = StreamController<List<String>>();
        when(
          () => anyMatchIds(mockFts5Db, 'stale'),
        ).thenAnswer((_) => staleController.stream.first);
        when(
          () => anyMatchIds(mockFts5Db, 'fresh'),
        ).thenAnswer((_) async => ['task-2']);

        await openModal(tester);

        // Settle on the query whose lookup never answers, so it is genuinely
        // in flight rather than cancelled by the debounce...
        await search(tester, 'stale');
        // ...then settle on a newer query whose lookup answers immediately.
        await search(tester, 'fresh');
        await tester.pump();

        // Now let the stale lookup resolve, after the fresh one already did.
        staleController.add(['task-1']);
        await staleController.close();
        await tester.pump();

        // The fresh query's match must win — the stale result must not
        // overwrite it.
        expect(find.text('Banana Task'), findsOneWidget);
        expect(find.text('Apple Task'), findsNothing);
      },
    );

    testWidgets('a failed load still leaves a name to create', (tester) async {
      when(
        () => mockJournalDb.getTasks(
          starredStatuses: any(named: 'starredStatuses'),
          taskStatuses: any(named: 'taskStatuses'),
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(Exception('db failure'));

      await openModal(tester);
      await search(tester, 'Order pebbles');

      expect(find.text('Create “Order pebbles”'), findsOneWidget);
    });

    group('create from a search miss', () {
      // The picker used to dead-end on "No tasks found" for work that simply
      // did not exist yet. The query the user typed already is the title, so
      // the miss is offered as a create instead.
      late MockTaskAgentService taskAgentService;

      setUp(() {
        taskAgentService = MockTaskAgentService();
      });

      Future<void> openWithCategory(
        WidgetTester tester, {
        String? categoryId = 'cat-a',
        MockJournalRepository? journalRepo,
      }) async {
        final current = TestTaskFactory.create(
          id: 'current-task',
          title: 'Anchor task',
          createdAt: now,
          dateFrom: now,
          dateTo: now,
          categoryId: categoryId,
        );
        await tester.pumpWidget(
          WidgetTestBench(
            overrides: [
              taskLinkGroupsControllerProvider(
                'current-task',
              ).overrideWith(() => _Groups(TaskLinkGroups.empty)),
              if (journalRepo != null)
                journalRepositoryProvider.overrideWithValue(journalRepo),
              createEntryControllerOverride(current),
              projectRepositoryProvider.overrideWithValue(
                MockProjectRepository(),
              ),
              // The create path fires the same category-agent assignment the
              // card's create flow does; stubbed so the fire-and-forget call
              // cannot reach a real AgentDatabase.
              taskAgentServiceProvider.overrideWithValue(taskAgentService),
            ],
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => LinkTaskModal.show(
                  context: context,
                  currentTaskId: 'current-task',
                ),
                child: const Text('Open Modal'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open Modal'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      final deletedTasks = <String>[];

      Finder createRow() => find.byKey(const ValueKey('link-picker-create'));

      testWidgets(
        "creating from the query titles the task, inherits the anchor task's "
        'category, and links it with the selected relation',
        (tester) async {
          stubTasks([]);
          final created = buildTask(id: 'new-task', title: 'Write the guide');
          TaskData? writtenData;
          String? writtenCategoryId;
          String? writtenLinkedId;
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
              labelIds: any(named: 'labelIds'),
            ),
          ).thenAnswer((invocation) async {
            writtenData = invocation.namedArguments[#data] as TaskData;
            writtenCategoryId =
                invocation.namedArguments[#categoryId] as String?;
            writtenLinkedId = invocation.namedArguments[#linkedId] as String?;
            return created;
          });
          when(
            () => mockPersistenceLogic.createLink(
              fromId: any(named: 'fromId'),
              toId: any(named: 'toId'),
              linkType: EntryLinkType.blocks,
            ),
          ).thenAnswer((_) async => true);

          await openWithCategory(tester);
          await pickRelation(tester, blocks);
          await search(tester, 'Write the guide');

          await tester.tap(createRow());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          // The typed query becomes the title in the initial write, so the
          // task is never briefly nameless.
          expect(writtenData?.title, 'Write the guide');
          // Inherited from the task being linked from, not left loose.
          expect(writtenCategoryId, 'cat-a');
          // No linkedId: a plain link here would have to be unpicked again
          // for every typed relation.
          expect(writtenLinkedId, isNull);

          // Exactly one edge, and it is the relation chosen above the search
          // field — not the basic link a create-then-retype would leave.
          verify(
            () => mockPersistenceLogic.createLink(
              fromId: 'current-task',
              toId: 'new-task',
              linkType: EntryLinkType.blocks,
            ),
          ).called(1);
          verifyNever(
            () => mockPersistenceLogic.createLink(
              fromId: any(named: 'fromId'),
              toId: any(named: 'toId'),
              // ignore: avoid_redundant_argument_values
              linkType: EntryLinkType.basic,
            ),
          );

          // Created, linked, and back where we started — the modal closes and
          // the confirmation names the new task.
          expect(find.text('What is the task?'), findsNothing);
          expect(find.text('Write the guide'), findsWidgets);
        },
      );

      testWidgets(
        'a dismissal mid-write still links the task it just created',
        (tester) async {
          stubTasks([]);
          final created = buildTask(id: 'new-task', title: 'Write the guide');
          // Holds the write open so the sheet can be dismissed while it is
          // still in flight — the race that would otherwise strand a created,
          // unlinked, unannounced task.
          final write = Completer<Task?>();
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
              labelIds: any(named: 'labelIds'),
            ),
          ).thenAnswer((_) => write.future);
          when(
            () => mockPersistenceLogic.createLink(
              fromId: any(named: 'fromId'),
              toId: any(named: 'toId'),
              // ignore: avoid_redundant_argument_values
              linkType: EntryLinkType.basic,
            ),
          ).thenAnswer((_) async => true);

          await openWithCategory(tester);
          await search(tester, 'Write the guide');
          await tester.tap(createRow());
          await tester.pump();

          // Gone before the write lands.
          await tester.tap(find.byIcon(LottiIcons.close));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 900));
          expect(find.text('What is the task?'), findsNothing);

          write.complete(created);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          // The link the user asked for still lands. Dropping it here would
          // leave the new task reachable only as a stray row in the task list,
          // with no link and no confirmation.
          verify(
            () => mockPersistenceLogic.createLink(
              fromId: 'current-task',
              toId: 'new-task',
              // ignore: avoid_redundant_argument_values
              linkType: EntryLinkType.basic,
            ),
          ).called(1);
        },
      );

      /// Creates "Write the guide" in the sheet, then presses Undo while the
      /// store holds [stored] for it.
      ///
      /// With [relinkedAs] the first link write fails, and the task is found
      /// again under that title, as it is stored by then.
      ///
      /// [createdMeanwhile] is a second task made before that, whose link
      /// fails as well.
      ///
      /// The store asks the deletion's condition as it writes, so
      /// [deletedTasks] holds only what a user would see gone.
      Future<void> createThenUndo(
        WidgetTester tester, {
        required Task Function(Task created) stored,
        List<JournalEntity> linked = const [],
        String? relinkedAs,
        String? createdMeanwhile,
      }) async {
        deletedTasks.clear();
        stubTasks([]);
        final created = buildTask(id: 'new-task', title: 'Write the guide');
        when(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
          ),
        ).thenAnswer((_) async => created);
        final repo = MockJournalRepository();
        when(
          () => repo.removeTypedLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => 1);
        when(
          () => repo.getJournalEntityById('new-task'),
        ).thenAnswer((_) async => stored(created));
        when(
          () => repo.getLinkedEntitiesIncludingPrivate(linkedTo: 'new-task'),
        ).thenAnswer((_) async => linked);
        when(
          () => repo.deleteJournalEntity(any(), onlyIf: any(named: 'onlyIf')),
        ).thenAnswer((invocation) async {
          final onlyIf =
              invocation.namedArguments[#onlyIf] as Future<bool> Function();
          if (!await onlyIf()) return false;
          deletedTasks.add(invocation.positionalArguments.single as String);
          return true;
        });
        var failuresLeft = [?relinkedAs, ?createdMeanwhile].length;
        when(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            // ignore: avoid_redundant_argument_values
            linkType: EntryLinkType.basic,
          ),
        ).thenAnswer((_) async {
          return failuresLeft-- <= 0;
        });

        await openWithCategory(tester, journalRepo: repo);
        await search(tester, 'Write the guide');
        await tester.tap(createRow());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        if (createdMeanwhile != null) {
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
              labelIds: any(named: 'labelIds'),
            ),
          ).thenAnswer(
            (_) async => buildTask(id: 'second-task', title: createdMeanwhile),
          );
          await search(tester, createdMeanwhile);
          await tester.tap(createRow());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }
        if (relinkedAs != null) {
          when(
            () => anyMatchIds(mockFts5Db),
          ).thenAnswer((_) async => <String>['new-task']);
          when(
            () => mockJournalDb.getJournalEntitiesForIds(any()),
          ).thenAnswer((_) async => [stored(created)]);
          await search(tester, relinkedAs);
          await tester.tap(find.text(relinkedAs).last);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          // The confirmation takes the failure's place.
          await tester.pump(const Duration(milliseconds: 600));
        }
        expect(find.text('Created and linked'), findsOneWidget);
        await tester.tap(find.text('Undo').last);
        await tester.pump();
        await tester.pump();
        verify(
          () => repo.removeTypedLink(
            fromId: 'current-task',
            toId: 'new-task',
            linkType: 'BasicLink',
          ),
        ).called(1);
        // Nothing to report: what Undo says it does, it did.
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byIcon(LottiIcons.error), findsNothing);
      }

      testWidgets('Undo takes the created task back with its link', (
        tester,
      ) async {
        await createThenUndo(
          tester,
          // A new write stamp alone is no change of the user's.
          stored: (task) => task.copyWith(
            meta: task.meta.copyWith(updatedAt: DateTime(2026)),
          ),
        );

        expect(deletedTasks, ['new-task']);
      });

      testWidgets('Undo takes a created task back although another was created '
          'before it could be linked', (tester) async {
        await createThenUndo(
          tester,
          stored: (task) => task,
          createdMeanwhile: 'Order pebbles',
          relinkedAs: 'Write the guide',
        );

        expect(deletedTasks, ['new-task']);
      });

      testWidgets('Undo keeps a created task that was renamed before it could '
          'be linked', (tester) async {
        await createThenUndo(
          tester,
          stored: (task) =>
              task.copyWith(data: task.data.copyWith(title: 'The handbook')),
          relinkedAs: 'The handbook',
        );

        expect(deletedTasks, isEmpty);
      });

      for (final (what, stored, linked) in [
        (
          'was edited',
          (Task task) =>
              task.copyWith(data: task.data.copyWith(title: 'The guide')),
          <JournalEntity>[],
        ),
        (
          'was starred',
          (Task task) => task.copyWith(meta: task.meta.copyWith(starred: true)),
          <JournalEntity>[],
        ),
        (
          'got a label',
          (Task task) =>
              task.copyWith(meta: task.meta.copyWith(labelIds: ['label-1'])),
          <JournalEntity>[],
        ),
        (
          'got a text',
          (Task task) => task.copyWith(
            entryText: const EntryText(plainText: 'Start with chapter one'),
          ),
          <JournalEntity>[],
        ),
        (
          'got an entry',
          (Task task) => task,
          <JournalEntity>[buildTask(id: 'note')],
        ),
      ]) {
        testWidgets('Undo keeps a created task that $what since', (
          tester,
        ) async {
          await createThenUndo(
            tester,
            stored: stored,
            linked: linked,
          );

          expect(deletedTasks, isEmpty);
        });
      }

      testWidgets('a failed create leaves the picker open and links nothing', (
        tester,
      ) async {
        stubTasks([]);
        when(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
            labelIds: any(named: 'labelIds'),
          ),
        ).thenAnswer((_) async => null);

        await openWithCategory(tester);
        await search(tester, 'Write the guide');
        await tester.tap(createRow());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // Persistence returns null rather than throwing on failure, so the
        // only correct response is to write no link and stay put — a closed
        // modal would claim a link that does not exist.
        verifyNever(
          () => mockPersistenceLogic.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        );
        expect(find.text('What is the task?'), findsOneWidget);
      });
    });
  });
}
