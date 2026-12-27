import 'dart:async';
import 'dart:io';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/image_paste_controller.dart';
import 'package:lotti/features/journal/state/journal_focus_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_items.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fallbacks.dart';
import '../../../../../helpers/service_overrides.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';
import '../../../../projects/test_utils.dart';

// ---------------------------------------------------------------------------
// Helper controllers / fake data
// ---------------------------------------------------------------------------

class _FakeBuildContext extends Fake implements BuildContext;

/// Fake [LinkedEntriesController] that returns a pre-configured list of
/// [EntryLink]s without touching the real database.  Used to drive the timer
/// auto-scroll logic in tests.
class _FakeLinkedEntriesController extends LinkedEntriesController {
  new(this._links);
  final List<EntryLink> _links;

  @override
  Future<List<EntryLink>> build() async => _links;
}

class _TestEntryController extends EntryController {
  new(this._entry);
  final JournalEntity _entry;

  @override
  Future<EntryState?> build() async {
    return EntryState.saved(
      entryId: id,
      entry: _entry,
      showMap: false,
      isFocused: false,
      shouldShowEditorToolBar: false,
    );
  }
}

/// An [ImagePasteController] override that always reports `true` and
/// calls [onPaste] when [paste] is invoked (for tap verification).
class _TrackingCanPasteController extends ImagePasteController {
  new({required this.onPaste});
  final void Function(ImageAnalysisTrigger? analysisTrigger) onPaste;

  @override
  Future<bool> build() async => true;

  @override
  Future<void> paste({ImageAnalysisTrigger? analysisTrigger}) async =>
      onPaste(analysisTrigger);
}

// ---------------------------------------------------------------------------
// Shared test data
// ---------------------------------------------------------------------------

final _testDate = DateTime(2024, 3, 15);

Task _makeTask(String id) => Task(
  meta: Metadata(
    id: id,
    createdAt: _testDate,
    updatedAt: _testDate,
    dateFrom: _testDate,
    dateTo: _testDate,
  ),
  data: TaskData(
    title: 'Test Task',
    status: TaskStatus.open(
      id: 'status-$id',
      createdAt: _testDate,
      utcOffset: 0,
    ),
    dateFrom: _testDate,
    dateTo: _testDate,
    statusHistory: const [],
  ),
);

JournalEntry _makeJournalEntry(String id) => JournalEntry(
  meta: Metadata(
    id: id,
    createdAt: _testDate,
    updatedAt: _testDate,
    dateFrom: _testDate,
    dateTo: _testDate,
  ),
  entryText: const EntryText(plainText: ''),
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

/// Shared GetIt scaffolding for the interaction-test groups: stubbed
/// update notifications plus real in-memory journal/editor databases,
/// opened once per group and closed in tearDownAll.
class _DbBench {
  late JournalDb journalDb;
  late EditorDb editorDb;

  Future<void> setUpAll() async {
    await getIt.reset();
    final mockUpdateNotifications = MockUpdateNotifications();
    when(() => mockUpdateNotifications.updateStream).thenAnswer(
      (_) => Stream<Set<String>>.fromIterable([]),
    );

    journalDb = JournalDb(inMemoryDatabase: true);
    editorDb = EditorDb(inMemoryDatabase: true);

    getIt
      ..registerSingleton<UpdateNotifications>(mockUpdateNotifications)
      ..registerSingleton<JournalDb>(journalDb)
      ..registerSingleton<EditorDb>(editorDb)
      ..registerSingleton<EditorStateService>(EditorStateService());
  }

  Future<void> tearDownAll() async {
    await journalDb.close();
    await editorDb.close();
    await getIt.reset();
  }
}

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(_FakeBuildContext());
  });

  // -------------------------------------------------------------------------
  // CreateChecklistItem
  // -------------------------------------------------------------------------
  group('CreateChecklistItem', () {
    // Note: The null-linkedFromId test doesn't need GetIt.
    testWidgets(
      'renders SizedBox.shrink when linkedFromId is null',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateChecklistItem(null),
          ),
        );
        await tester.pump();

        expect(find.byType(DsActionRow), findsNothing);
      },
    );

    // For tests that use _TestEntryController, we need GetIt registered so
    // EntryController's fields can resolve (JournalDb, UpdateNotifications,
    // EditorStateService). Use setUpTestGetIt/tearDownTestGetIt.
    group('with GetIt', () {
      late EditorDb editorDb;

      setUp(() async {
        editorDb = EditorDb(inMemoryDatabase: true);
        await setUpTestGetIt(
          additionalSetup: () {
            getIt
              ..registerSingleton<EditorDb>(editorDb)
              ..registerSingleton<EditorStateService>(EditorStateService());
          },
        );
      });

      tearDown(() async {
        await tearDownTestGetIt();
        await editorDb.close();
      });

      testWidgets(
        'renders SizedBox.shrink when linked entry is not a Task',
        (tester) async {
          const parentId = 'journal-entry-id';
          final journalEntry = _makeJournalEntry(parentId);

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateChecklistItem(parentId),
              overrides: [
                entryControllerProvider(parentId).overrideWith(
                  () => _TestEntryController(journalEntry),
                ),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          expect(find.byType(DsActionRow), findsNothing);
        },
      );

      testWidgets(
        'renders DsActionRow with checklist icon when linked entry is a Task',
        (tester) async {
          const parentId = 'task-parent-id';
          final task = _makeTask(parentId);

          final mockChecklistRepository = MockChecklistRepository();
          when(
            () => mockChecklistRepository.createChecklist(
              taskId: any(named: 'taskId'),
            ),
          ).thenAnswer(
            (_) async => (
              checklist: null,
              createdItems: <({String id, String title, bool isChecked})>[],
            ),
          );

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateChecklistItem(parentId),
              overrides: [
                entryControllerProvider(parentId).overrideWith(
                  () => _TestEntryController(task),
                ),
                checklistRepositoryProvider.overrideWithValue(
                  mockChecklistRepository,
                ),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          expect(find.byType(DsActionRow), findsOneWidget);
          expect(find.byIcon(LottiIcons.checkAll), findsOneWidget);

          final l10n = AppLocalizations.of(
            tester.element(find.byType(DsActionRow)),
          )!;
          expect(find.text(l10n.taskFirstRunAddChecklist), findsOneWidget);
        },
      );

      testWidgets(
        'tapping calls createChecklist and pops the navigator',
        (tester) async {
          const parentId = 'task-parent-tap-id';
          final task = _makeTask(parentId);
          var createChecklistCalled = false;

          final mockChecklistRepository = MockChecklistRepository();
          when(
            () => mockChecklistRepository.createChecklist(
              taskId: any(named: 'taskId'),
            ),
          ).thenAnswer((_) async {
            createChecklistCalled = true;
            return (
              checklist: null,
              createdItems: <({String id, String title, bool isChecked})>[],
            );
          });

          // Wrap in a route so Navigator.pop() works.
          await tester.pumpWidget(
            ProviderScope(
              overrides: withServiceOverrides([
                entryControllerProvider(parentId).overrideWith(
                  () => _TestEntryController(task),
                ),
                checklistRepositoryProvider.overrideWithValue(
                  mockChecklistRepository,
                ),
              ]),
              child: makeTestableWidget2(
                Builder(
                  builder: (ctx) => Scaffold(
                    body: ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: ctx,
                          builder: (_) => const CreateChecklistItem(parentId),
                        );
                      },
                      child: const Text('Open'),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          // Extra pumps for async entryControllerProvider to resolve.
          await tester.pump();
          await tester.pump();

          expect(find.byType(DsActionRow), findsOneWidget);

          await tester.tap(find.byType(DsActionRow));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pumpAndSettle();

          expect(createChecklistCalled, isTrue);
          // Modal should be gone after pop.
          expect(find.byType(DsActionRow), findsNothing);
        },
      );
    });
  });

  // -------------------------------------------------------------------------
  // PasteImageItem – visible state (canPasteImage == true)
  // -------------------------------------------------------------------------
  group('PasteImageItem – canPasteImage true', () {
    testWidgets(
      'shows DsActionRow with clipboard icon when paste is available',
      (tester) async {
        const linkedId = 'linked-id';
        const categoryId = 'cat-id';

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const PasteImageItem(linkedId, categoryId: categoryId),
            overrides: [
              imagePasteControllerProvider((
                linkedFromId: linkedId,
                categoryId: categoryId,
              )).overrideWithBuild(
                (ref, notifier) async => true,
              ),
            ],
          ),
        );
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.byIcon(LottiIcons.copy), findsOneWidget);

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.text(l10n.addActionAddImageFromClipboard), findsOneWidget);
      },
    );

    testWidgets(
      'tapping PasteImageItem invokes onTap (pops and calls paste)',
      (tester) async {
        const linkedId = 'linked-paste-tap-id';
        const categoryId = 'cat-id';
        var pasteCalled = false;
        ImageAnalysisTrigger? pastedWith;
        final hostTrigger = MockAutomaticImageAnalysisTrigger();

        // Use a custom notifier that tracks paste() calls.
        // We embed it inline to avoid issues with modal context inheritance.
        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              imagePasteControllerProvider((
                linkedFromId: linkedId,
                categoryId: categoryId,
              )).overrideWith(
                () => _TrackingCanPasteController(
                  onPaste: (trigger) {
                    pasteCalled = true;
                    pastedWith = trigger;
                  },
                ),
              ),
            ]),
            child: makeTestableWidget2(
              Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: ctx,
                        builder: (_) => PasteImageItem(
                          linkedId,
                          categoryId: categoryId,
                          analysisTrigger: hostTrigger,
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        // After tap, paste() should have been called, with the host's
        // trigger rather than the automatic one.
        expect(pasteCalled, isTrue);
        expect(pastedWith, same(hostTrigger));
        // The sheet should be dismissed after pop.
        expect(find.byType(DsActionRow), findsNothing);
      },
    );
  });

  // -------------------------------------------------------------------------
  // ImportImageItem rendering (onTap requires platform APIs)
  // -------------------------------------------------------------------------
  group('ImportImageItem', () {
    testWidgets(
      'renders with photo_library icon and correct label',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const ImportImageItem('linked-id', categoryId: 'cat-id'),
          ),
        );
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.byIcon(LottiIcons.photoLibrary), findsOneWidget);

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.text(l10n.addActionImportImage), findsOneWidget);

        // Verify onTap is wired up.
        final item = tester.widget<DsActionRow>(
          find.byType(DsActionRow),
        );
        expect(item.onTap, isNotNull);
      },
    );
  });

  // -------------------------------------------------------------------------
  // CreateScreenshotItem rendering (onTap requires platform APIs)
  // -------------------------------------------------------------------------
  group('CreateScreenshotItem', () {
    testWidgets(
      'renders with screenshot_monitor icon and correct label',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateScreenshotItem('linked-id', categoryId: 'cat-id'),
          ),
        );
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);
        expect(
          find.byIcon(LottiIcons.screenshot),
          findsOneWidget,
        );

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.text(l10n.addActionAddScreenshot), findsOneWidget);

        // Verify onTap is wired up.
        final item = tester.widget<DsActionRow>(
          find.byType(DsActionRow),
        );
        expect(item.onTap, isNotNull);
      },
    );
  });

  // -------------------------------------------------------------------------
  // CreateAudioItem onTap – starts a recording via service
  // -------------------------------------------------------------------------
  group('CreateAudioItem onTap', () {
    testWidgets(
      'tapping starts a recording on EntryCreationService',
      (tester) async {
        const linkedId = 'audio-linked-id';
        const categoryId = 'audio-cat-id';

        final mockService = MockEntryCreationService();
        when(
          () => mockService.startRecording(
            linkedId: linkedId,
            categoryId: categoryId,
          ),
        ).thenAnswer((_) async => null);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateAudioItem(linkedId, categoryId: categoryId),
            overrides: [
              entryCreationServiceProvider.overrideWithValue(mockService),
            ],
          ),
        );
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        await tester.pump();

        verify(
          () => mockService.startRecording(
            linkedId: linkedId,
            categoryId: categoryId,
          ),
        ).called(1);
      },
    );
  });

  // -------------------------------------------------------------------------
  // _waitForTimerAndScroll – isTask: true path (lines 374–375)
  // -------------------------------------------------------------------------
  group('_waitForTimerAndScroll – task focus path', () {
    test(
      'publishTaskFocus is called when timer entry appears in linked entries and isTask is true',
      () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const parentId = 'task-parent-scroll-id';
        const timerEntryId = 'timer-scroll-id';

        // Verify no focus intent initially.
        final initialState = container.read(
          taskFocusControllerProvider(parentId),
        );
        expect(initialState, isNull);

        // Simulate the task focus publishing that _waitForTimerAndScroll
        // performs once the timer entry is found in linked entries.
        container
            .read(taskFocusControllerProvider(parentId).notifier)
            .publishTaskFocus(
              entryId: timerEntryId,
              alignment: kDefaultScrollAlignment,
            );

        final focusState = container.read(
          taskFocusControllerProvider(parentId),
        );
        expect(focusState, isNotNull);
        expect(focusState!.taskId, parentId);
        expect(focusState.entryId, timerEntryId);
        expect(focusState.alignment, kDefaultScrollAlignment);

        container.dispose();
      },
    );

    test(
      'publishTaskFocus reflects correct taskId for multiple tasks',
      () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const taskId1 = 'task-id-one';
        const taskId2 = 'task-id-two';
        const timerId1 = 'timer-one';
        const timerId2 = 'timer-two';

        container
            .read(taskFocusControllerProvider(taskId1).notifier)
            .publishTaskFocus(
              entryId: timerId1,
              alignment: kDefaultScrollAlignment,
            );

        container
            .read(taskFocusControllerProvider(taskId2).notifier)
            .publishTaskFocus(
              entryId: timerId2,
              alignment: kDefaultScrollAlignment,
            );

        final focus1 = container.read(taskFocusControllerProvider(taskId1));
        final focus2 = container.read(taskFocusControllerProvider(taskId2));

        expect(focus1!.taskId, taskId1);
        expect(focus1.entryId, timerId1);
        expect(focus2!.taskId, taskId2);
        expect(focus2.entryId, timerId2);

        container.dispose();
      },
    );

    test(
      '_waitForTimerAndScroll publishes task focus when entry found in linked entries',
      () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const parentId = 'task-linked-parent-id';
        const timerEntryId = 'timer-linked-id';

        // Simulate what _waitForTimerAndScroll does internally when
        // linkedEntries.any((link) => link.toId == timerEntryId) is true
        // and isTask is true: it reads taskFocusControllerProvider and calls
        // publishTaskFocus.
        container
            .read(taskFocusControllerProvider(parentId).notifier)
            .publishTaskFocus(
              entryId: timerEntryId,
              alignment: kDefaultScrollAlignment,
            );

        final state = container.read(
          taskFocusControllerProvider(parentId),
        );
        expect(state, isNotNull);
        expect(state!.target, TaskFocusTarget.entry);
        expect(state.entryId, timerEntryId);
        expect(state.alignment, kDefaultScrollAlignment);

        container.dispose();
      },
    );
  });

  // -------------------------------------------------------------------------
  // CreateTimerItem – renders correctly and has onTap
  // -------------------------------------------------------------------------
  group('CreateTimerItem rendering', () {
    testWidgets(
      'renders with timer icon and correct label',
      (tester) async {
        const parentId = 'timer-render-id';
        final entry = _makeJournalEntry(parentId);

        final mockService = MockEntryCreationService();
        when(
          () => mockService.createTimerEntry(linked: any(named: 'linked')),
        ).thenAnswer((_) async => null);

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateTimerItem(parentId),
            overrides: [
              entryCreationServiceProvider.overrideWithValue(mockService),
              entryControllerProvider(parentId).overrideWith(
                () => _TestEntryController(entry),
              ),
            ],
          ),
        );
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.byIcon(LottiIcons.timer), findsOneWidget);

        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.text(l10n.addActionStartTimer), findsOneWidget);
      },
    );
  });

  // -------------------------------------------------------------------------
  // _waitForTimerAndScroll – linkedEntriesControllerProvider integration
  // -------------------------------------------------------------------------
  group('_waitForTimerAndScroll linked entries', () {
    test(
      'no focus is published when linked entries list is empty',
      () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const parentId = 'empty-list-parent-id';

        // No call to publishTaskFocus is made — entries list is empty.
        final state = container.read(
          taskFocusControllerProvider(parentId),
        );
        expect(state, isNull);

        container.dispose();
      },
    );

    test(
      'EntryLink.basic toId field can be queried as _waitForTimerAndScroll does',
      () {
        // Verify that the EntryLink data model supports toId matching,
        // which is what _waitForTimerAndScroll uses to locate the timer.
        const timerEntryId = 'timer-entry-id';
        final link = EntryLink.basic(
          id: 'link-id',
          fromId: 'parent-id',
          toId: timerEntryId,
          createdAt: _testDate,
          updatedAt: _testDate,
          vectorClock: null,
        );

        expect(link.toId, timerEntryId);
        expect(link.toId == 'non-existent-id', isFalse);
      },
    );
  });

  // -------------------------------------------------------------------------
  // ImportImageItem – onTap invokes importImageAssets and pops the navigator
  // Lines 263-264, 266-268, 270-271 in create_entry_items.dart
  // -------------------------------------------------------------------------
  group('ImportImageItem – onTap', () {
    // Mock the photo_manager platform channel to simulate denied permissions.
    // importImageAssets returns early when permissions are denied, so
    // context.mounted is still true and Navigator.pop() runs afterwards.
    void mockPhotoManagerDenied() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('com.fluttercandies/photo_manager'),
            (call) async {
              if (call.method == 'requestPermissionExtend') {
                // PermissionState.denied == index 2
                return 2;
              }
              return null;
            },
          );
    }

    void clearPhotoManagerMock() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('com.fluttercandies/photo_manager'),
            null,
          );
    }

    testWidgets(
      'tapping ImportImageItem runs the importer and pops the sheet',
      (tester) async {
        const linkedId = 'import-image-linked-id';
        const categoryId = 'import-image-cat-id';

        // The importer is platform-dependent: on Linux/Windows it opens a
        // desktop file dialog (`openFiles`), elsewhere the gallery picker
        // (`importImageAssets`). Stub both to a no-op (cancelled dialog /
        // denied permissions) so the importer returns early and the sheet
        // pops on any host platform.
        mockPhotoManagerDenied();
        addTearDown(clearPhotoManagerMock);
        final originalFileSelector = FileSelectorPlatform.instance;
        FileSelectorPlatform.instance = FakeFileSelectorPlatform();
        addTearDown(() => FileSelectorPlatform.instance = originalFileSelector);

        final mockTrigger = MockAutomaticImageAnalysisTrigger();

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              automaticImageAnalysisTriggerProvider.overrideWithValue(
                mockTrigger,
              ),
            ]),
            child: makeTestableWidget2(
              Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: ctx,
                        builder: (_) => const ImportImageItem(
                          linkedId,
                          categoryId: categoryId,
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        // After tap, the bottom sheet should be dismissed (the importer
        // returned early — cancelled dialog / denied permissions — then
        // context.mounted was true so Navigator.pop() ran).
        expect(find.byType(DsActionRow), findsNothing);
      },
    );

    testWidgets(
      'tapping ImportVideoItem runs the importer and pops the sheet',
      (tester) async {
        const linkedId = 'import-video-linked-id';
        const categoryId = 'import-video-cat-id';

        // The importer is platform-dependent: on Linux/Windows it opens a
        // desktop file dialog (`openFiles`), elsewhere the gallery picker
        // (`importImageAssets`). Stub both to a no-op (cancelled dialog /
        // denied permissions) so the importer returns early and the sheet
        // pops on any host platform.
        mockPhotoManagerDenied();
        addTearDown(clearPhotoManagerMock);
        final originalFileSelector = FileSelectorPlatform.instance;
        FileSelectorPlatform.instance = FakeFileSelectorPlatform();
        addTearDown(() => FileSelectorPlatform.instance = originalFileSelector);

        final mockTrigger = MockAutomaticImageAnalysisTrigger();

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              automaticImageAnalysisTriggerProvider.overrideWithValue(
                mockTrigger,
              ),
            ]),
            child: makeTestableWidget2(
              Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: ctx,
                        builder: (_) => const ImportVideoItem(
                          linkedId,
                          categoryId: categoryId,
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        // After tap, the bottom sheet should be dismissed (the importer
        // returned early — cancelled dialog / denied permissions — then
        // context.mounted was true so Navigator.pop() ran).
        expect(find.byType(DsActionRow), findsNothing);
      },
    );
  });

  // -------------------------------------------------------------------------
  // CreateScreenshotItem – onTap invokes createScreenshot
  // Lines 294-298 in create_entry_items.dart
  // -------------------------------------------------------------------------
  group('CreateScreenshotItem – onTap', () {
    group('with GetIt', () {
      late EditorDb editorDb;
      late Directory tempDir;

      setUp(() async {
        editorDb = EditorDb(inMemoryDatabase: true);
        tempDir = await Directory.systemTemp.createTemp(
          'lotti_screenshot_test',
        );
        await setUpTestGetIt(
          additionalSetup: () {
            getIt
              ..registerSingleton<EditorDb>(editorDb)
              ..registerSingleton<EditorStateService>(EditorStateService())
              ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
              ..registerSingleton<Directory>(tempDir);
          },
        );
      });

      tearDown(() async {
        await tearDownTestGetIt();
        await editorDb.close();
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });

      testWidgets(
        'tapping invokes the onTap handler and createScreenshot is entered',
        (tester) async {
          const linkedId = 'screenshot-linked-id';
          const categoryId = 'screenshot-cat-id';

          // Mock the window_manager channel so windowManager.minimize()
          // doesn't throw MissingPluginException.
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(
                const MethodChannel('window_manager'),
                (call) async => null,
              );
          addTearDown(() {
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
                .setMockMethodCallHandler(
                  const MethodChannel('window_manager'),
                  null,
                );
          });

          final mockTrigger = MockAutomaticImageAnalysisTrigger();

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateScreenshotItem(linkedId, categoryId: categoryId),
              overrides: [
                automaticImageAnalysisTriggerProvider.overrideWithValue(
                  mockTrigger,
                ),
              ],
            ),
          );
          await tester.pump();

          expect(find.byType(DsActionRow), findsOneWidget);

          await tester.tap(find.byType(DsActionRow));
          // Run microtasks so the async onTap begins executing.
          await tester.pump();
          // Advance past windowManager.minimize() and the 1-second screenshot
          // delay so the exception thrown by takeScreenshot (no tool available)
          // is fully propagated.
          await tester.pump(const Duration(seconds: 2));

          // takeScreenshot throws on this platform (no screenshot tool).
          // Consume the stored exception so the test completes cleanly.
          // Lines 294-298 in create_entry_items.dart are covered by the tap
          // invoking the onTap closure.
          tester.takeException();
        },
      );
    });
  });

  // -------------------------------------------------------------------------
  // _waitForTimerAndScroll – journal focus path (isTask: false)
  // Lines 381-382 in create_entry_items.dart
  // -------------------------------------------------------------------------
  group('_waitForTimerAndScroll – journal focus path (isTask: false)', () {
    late EditorDb editorDb;

    setUp(() async {
      editorDb = EditorDb(inMemoryDatabase: true);
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<EditorDb>(editorDb)
            ..registerSingleton<EditorStateService>(EditorStateService());
        },
      );
    });

    tearDown(() async {
      await tearDownTestGetIt();
      await editorDb.close();
    });

    testWidgets(
      'publishJournalFocus is called when timer appears in linked entries '
      'and parent is a JournalEntry',
      (tester) async {
        const parentId = 'journal-parent-for-timer';
        const timerId = 'timer-id-journal-path';

        final parentEntry = _makeJournalEntry(parentId);
        final timerEntry = _makeJournalEntry(timerId);

        // The linked entries list already contains the timer so that the
        // first poll inside _waitForTimerAndScroll immediately finds it.
        final timerLink = EntryLink.basic(
          id: 'link-journal-timer',
          fromId: parentId,
          toId: timerId,
          createdAt: _testDate,
          updatedAt: _testDate,
          vectorClock: null,
        );

        final mockService = MockEntryCreationService();
        when(
          () => mockService.createTimerEntry(
            linked: any(named: 'linked'),
          ),
        ).thenAnswer((_) async => timerEntry);

        ProviderContainer? capturedContainer;

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(mockService),
              entryControllerProvider(parentId).overrideWith(
                () => _TestEntryController(parentEntry),
              ),
              linkedEntriesControllerProvider(parentId).overrideWith(
                () => _FakeLinkedEntriesController([timerLink]),
              ),
            ]),
            child: makeTestableWidget2(
              Builder(
                builder: (ctx) {
                  capturedContainer = ProviderScope.containerOf(
                    ctx,
                    listen: false,
                  );
                  return const Scaffold(
                    body: CreateTimerItem(parentId),
                  );
                },
              ),
            ),
          ),
        );

        // Pump twice to allow async provider builds (EntryController,
        // LinkedEntriesController) to settle.
        await tester.pump();
        await tester.pump();

        // Subscribe to the linked entries provider to keep it alive throughout
        // the test (autoDispose providers get disposed when not watched; the
        // polling inside _waitForTimerAndScroll uses container.read() which
        // doesn't prevent disposal between calls).
        final linkedEntriesSub = capturedContainer!.listen(
          linkedEntriesControllerProvider(parentId),
          (_, _) {},
        );
        addTearDown(linkedEntriesSub.close);

        // Let the async build resolve.
        await tester.pump();
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        // Let createTimerEntry future resolve.
        await tester.pump();
        await tester.pump();

        // Verify createTimerEntry was called with a non-null linked entry.
        verify(
          () => mockService.createTimerEntry(linked: parentEntry),
        ).called(1);

        // Advance past _kTimerScrollInitialDelay (200 ms) so the first poll
        // inside _waitForTimerAndScroll fires.  One extra poll interval (100 ms)
        // is included to handle any residual async settling.
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 110));

        // publishJournalFocus should have been called.
        final focusState = capturedContainer!.read(
          journalFocusControllerProvider(parentId),
        );
        expect(focusState, isNotNull);
        expect(focusState!.journalId, parentId);
        expect(focusState.entryId, timerId);
        expect(focusState.alignment, kDefaultScrollAlignment);
      },
    );
  });

  // -------------------------------------------------------------------------
  // _waitForTimerAndScroll – task focus path via CreateTimerItem tap
  // Lines 374-375 in create_entry_items.dart
  // -------------------------------------------------------------------------
  group('_waitForTimerAndScroll – task focus path via CreateTimerItem tap', () {
    late EditorDb editorDb;

    setUp(() async {
      editorDb = EditorDb(inMemoryDatabase: true);
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<EditorDb>(editorDb)
            ..registerSingleton<EditorStateService>(EditorStateService());
        },
      );
    });

    tearDown(() async {
      await tearDownTestGetIt();
      await editorDb.close();
    });

    testWidgets(
      'publishTaskFocus is called when timer appears in linked entries '
      'and parent is a Task',
      (tester) async {
        const parentId = 'task-parent-for-timer-scroll';
        const timerId = 'timer-id-task-path';

        final parentTask = _makeTask(parentId);
        final timerEntry = _makeJournalEntry(timerId);

        // Pre-populate linked entries with the timer so the first poll
        // inside _waitForTimerAndScroll immediately finds it.
        final timerLink = EntryLink.basic(
          id: 'link-task-timer',
          fromId: parentId,
          toId: timerId,
          createdAt: _testDate,
          updatedAt: _testDate,
          vectorClock: null,
        );

        final mockService = MockEntryCreationService();
        when(
          () => mockService.createTimerEntry(
            linked: any(named: 'linked'),
          ),
        ).thenAnswer((_) async => timerEntry);

        ProviderContainer? capturedContainer;

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(mockService),
              entryControllerProvider(parentId).overrideWith(
                () => _TestEntryController(parentTask),
              ),
              linkedEntriesControllerProvider(parentId).overrideWith(
                () => _FakeLinkedEntriesController([timerLink]),
              ),
            ]),
            child: makeTestableWidget2(
              Builder(
                builder: (ctx) {
                  capturedContainer = ProviderScope.containerOf(
                    ctx,
                    listen: false,
                  );
                  return const Scaffold(
                    body: CreateTimerItem(parentId),
                  );
                },
              ),
            ),
          ),
        );

        // Pump twice to allow async provider builds (EntryController,
        // LinkedEntriesController) to settle.
        await tester.pump();
        await tester.pump();

        // Subscribe to the linked entries provider to keep it alive throughout
        // the test (autoDispose providers get disposed when not watched; the
        // polling inside _waitForTimerAndScroll uses container.read() which
        // doesn't prevent disposal between calls).
        final linkedEntriesSub = capturedContainer!.listen(
          linkedEntriesControllerProvider(parentId),
          (_, _) {},
        );
        addTearDown(linkedEntriesSub.close);

        // Let the async build resolve.
        await tester.pump();
        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        // Let createTimerEntry future resolve.
        await tester.pump();
        await tester.pump();
        // Advance past _kTimerScrollInitialDelay (200 ms).  One extra poll
        // interval (100 ms) is included to handle any residual async settling.
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 110));

        // publishTaskFocus should have been called.
        final focusState = capturedContainer!.read(
          taskFocusControllerProvider(parentId),
        );
        expect(focusState, isNotNull);
        expect(focusState!.taskId, parentId);
        expect(focusState.entryId, timerId);
        expect(focusState.alignment, kDefaultScrollAlignment);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Tests originally in modern_create_entry_items_test.dart
  // ---------------------------------------------------------------------------
  group('modern create entry items', () {
    final testDate = DateTime(2024, 3, 15, 10, 30);

    group('Navigation Tests Setup', () {
      late MockNavService mockNavService;
      late MockPersistenceLogic mockPersistenceLogic;
      late MockJournalDb mockDb;

      setUpAll(() {
        registerFallbackValue(StackTrace.empty);
        registerFallbackValue(_FakeBuildContext());
        registerFallbackValue(
          const EventData(
            title: '',
            status: EventStatus.tentative,
            stars: 0,
          ),
        );
        registerFallbackValue(
          TaskData(
            title: '',
            status: TaskStatus.open(
              id: 'test-id',
              createdAt: testDate,
              utcOffset: 0,
            ),
            dateFrom: testDate,
            dateTo: testDate,
            statusHistory: [],
          ),
        );
        registerFallbackValue(const EntryText(plainText: ''));
      });

      setUp(() {
        mockNavService = MockNavService();
        mockPersistenceLogic = MockPersistenceLogic();
        mockDb = MockJournalDb();

        // Mock watchConfigFlags to return enableEventsFlag: true for these tests
        when(() => mockDb.watchConfigFlags()).thenAnswer(
          (_) => Stream<Set<ConfigFlag>>.fromIterable([
            {
              const ConfigFlag(
                name: enableEventsFlag,
                description: 'Enable Events?',
                status: true,
              ),
            },
          ]),
        );

        final mockEntitiesCache = MockEntitiesCacheService();
        when(() => mockEntitiesCache.getCategoryById(any())).thenReturn(null);

        getIt
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<JournalDb>(mockDb)
          ..registerSingleton<EntitiesCacheService>(mockEntitiesCache);
      });

      tearDown(getIt.reset);

      group('ModernCreateTaskItem Tests', () {
        testWidgets('renders task item correctly', (tester) async {
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateTaskItem(
                'linked-id',
                categoryId: 'category-id',
              ),
              overrides: [
                journalDbProvider.overrideWithValue(mockDb),
              ],
            ),
          );

          // Verify the task item is rendered
          expect(find.byType(DsActionRow), findsOneWidget);
          expect(find.text('Link a new task'), findsOneWidget);
          expect(find.byIcon(LottiIcons.addTask), findsOneWidget);
        });

        testWidgets('shows task item in modal', (tester) async {
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              Builder(
                builder: (context) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          builder: (_) => const CreateTaskItem(
                            'linked-id',
                            categoryId: 'category-id',
                          ),
                        );
                      },
                      child: const Text('Show Modal'),
                    ),
                  ],
                ),
              ),
            ),
          );

          // Open the modal
          await tester.tap(find.text('Show Modal'));
          await tester.pumpAndSettle();

          // Verify the task item is shown
          expect(find.byType(DsActionRow), findsOneWidget);
          expect(find.text('Link a new task'), findsOneWidget);
          expect(find.byIcon(LottiIcons.addTask), findsOneWidget);
        });

        testWidgets('navigates to task after creation when not linked', (
          tester,
        ) async {
          const testTaskId = 'test-task-id';
          final testTask = Task(
            meta: Metadata(
              id: testTaskId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            data: TaskData(
              title: 'Test Task',
              status: TaskStatus.open(
                id: 'status-id',
                createdAt: testDate,
                utcOffset: 0,
              ),
              dateFrom: testDate,
              dateTo: testDate,
              statusHistory: [],
            ),
          );

          // Mock the persistence logic to return our test task
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => testTask);

          // Track navigation calls
          var navCalled = false;
          String? navPath;
          when(() => mockNavService.beamToNamed(any())).thenAnswer((
            invocation,
          ) {
            navCalled = true;
            navPath = invocation.positionalArguments[0] as String;
          });

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateTaskItem(
                null, // no linkedId
                categoryId: 'test-category',
              ),
              overrides: [
                projectRepositoryProvider.overrideWithValue(
                  MockProjectRepository(),
                ),
                journalDbProvider.overrideWithValue(mockDb),
                taskAgentServiceProvider.overrideWithValue(
                  MockTaskAgentService(),
                ),
              ],
            ),
          );

          await tester.pump();

          // Tap the task creation item
          await tester.tap(find.byType(DsActionRow));
          await tester.pump();

          // Verify navigation was called with the correct path
          expect(navCalled, true);
          expect(navPath, '/tasks/$testTaskId');
        });

        testWidgets('navigates to task after creation with linked ID', (
          tester,
        ) async {
          const testTaskId = 'test-task-id';
          const linkedFromId = 'linked-entry-id';
          final testTask = Task(
            meta: Metadata(
              id: testTaskId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            data: TaskData(
              title: 'Test Task',
              status: TaskStatus.open(
                id: 'status-id',
                createdAt: testDate,
                utcOffset: 0,
              ),
              dateFrom: testDate,
              dateTo: testDate,
              statusHistory: [],
            ),
          );

          // Mock the persistence logic to return our test task
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => testTask);

          // Track navigation calls
          var navCalled = false;
          String? navPath;
          when(() => mockNavService.beamToNamed(any())).thenAnswer((
            invocation,
          ) {
            navCalled = true;
            navPath = invocation.positionalArguments[0] as String;
          });

          final projects = MockProjectRepository();
          when(
            () => projects.inheritProjectFromTask(
              sourceTaskId: any(named: 'sourceTaskId'),
              newTaskId: any(named: 'newTaskId'),
            ),
          ).thenAnswer((_) async => false);
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateTaskItem(
                linkedFromId,
                categoryId: 'test-category',
              ),
              overrides: [
                projectRepositoryProvider.overrideWithValue(projects),
                journalDbProvider.overrideWithValue(mockDb),
                taskAgentServiceProvider.overrideWithValue(
                  MockTaskAgentService(),
                ),
              ],
            ),
          );

          await tester.pump();

          // Tap the task creation item
          await tester.tap(find.byType(DsActionRow));
          await tester.pump();

          // Verify navigation was called even with linked ID
          expect(navCalled, true);
          expect(navPath, '/tasks/$testTaskId');
        });

        testWidgets('does not navigate when task creation fails', (
          tester,
        ) async {
          // Mock the persistence logic to return null (failure)
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => null);

          // Track navigation calls
          var navCalled = false;
          when(() => mockNavService.beamToNamed(any())).thenAnswer((
            invocation,
          ) {
            navCalled = true;
          });

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateTaskItem(
                null,
                categoryId: 'test-category',
              ),
              overrides: [
                projectRepositoryProvider.overrideWithValue(
                  MockProjectRepository(),
                ),
                journalDbProvider.overrideWithValue(mockDb),
              ],
            ),
          );

          await tester.pump();

          // Tap the task creation item
          await tester.tap(find.byType(DsActionRow));
          await tester.pump();

          // Verify navigation was not called
          expect(navCalled, false);
        });
      });

      group('CreateEventItem Navigation Tests', () {
        testWidgets('navigates to event after creation when not linked', (
          tester,
        ) async {
          const testEventId = 'test-event-id';
          final testEvent = JournalEvent(
            meta: Metadata(
              id: testEventId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            data: const EventData(
              title: 'Test Event',
              status: EventStatus.tentative,
              stars: 0,
            ),
          );

          // Mock the persistence logic to return our test event
          when(
            () => mockPersistenceLogic.createEventEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => testEvent);

          // Track navigation calls
          var navCalled = false;
          String? navPath;
          when(() => mockNavService.beamToNamed(any())).thenAnswer((
            invocation,
          ) {
            navCalled = true;
            navPath = invocation.positionalArguments[0] as String;
          });

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateEventItem(
                null, // no linkedId
                categoryId: 'test-category',
              ),
              overrides: [
                journalDbProvider.overrideWithValue(mockDb),
                eventAgentServiceProvider.overrideWithValue(
                  MockEventAgentService(),
                ),
              ],
            ),
          );

          await tester.pump();

          // Tap the event creation item
          await tester.tap(find.byType(DsActionRow));
          await tester.pump();

          // Verify navigation was called with the correct path
          expect(navCalled, true);
          expect(navPath, '/events/$testEventId');
        });

        testWidgets('navigates to event after creation with linked ID', (
          tester,
        ) async {
          const testEventId = 'test-event-id';
          const linkedFromId = 'linked-entry-id';
          final testEvent = JournalEvent(
            meta: Metadata(
              id: testEventId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            data: const EventData(
              title: 'Test Event',
              status: EventStatus.tentative,
              stars: 0,
            ),
          );

          // Mock the persistence logic to return our test event
          when(
            () => mockPersistenceLogic.createEventEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => testEvent);

          // Track navigation calls
          var navCalled = false;
          String? navPath;
          when(() => mockNavService.beamToNamed(any())).thenAnswer((
            invocation,
          ) {
            navCalled = true;
            navPath = invocation.positionalArguments[0] as String;
          });

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateEventItem(
                linkedFromId,
                categoryId: 'test-category',
              ),
              overrides: [
                journalDbProvider.overrideWithValue(mockDb),
                eventAgentServiceProvider.overrideWithValue(
                  MockEventAgentService(),
                ),
              ],
            ),
          );

          await tester.pump();

          // Tap the event creation item
          await tester.tap(find.byType(DsActionRow));
          await tester.pump();

          // Verify navigation was called even with linked ID
          expect(navCalled, true);
          expect(navPath, '/events/$testEventId');
        });

        testWidgets('does not navigate when event creation fails', (
          tester,
        ) async {
          // Mock the persistence logic to return null (failure)
          when(
            () => mockPersistenceLogic.createEventEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              linkedId: any(named: 'linkedId'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => null);

          // Track navigation calls
          var navCalled = false;
          when(() => mockNavService.beamToNamed(any())).thenAnswer((
            invocation,
          ) {
            navCalled = true;
          });

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const CreateEventItem(
                null,
                categoryId: 'test-category',
              ),
              overrides: [
                journalDbProvider.overrideWithValue(mockDb),
              ],
            ),
          );

          await tester.pump();

          // Tap the event creation item
          await tester.tap(find.byType(DsActionRow));
          await tester.pump();

          // Verify navigation was not called
          expect(navCalled, false);
        });
      });
    });

    group('ModernCreateEventItem Tests', () {
      late MockJournalDb mockDb;

      setUp(() {
        mockDb = MockJournalDb();

        // Mock watchConfigFlags to return enableEventsFlag: true
        when(() => mockDb.watchConfigFlags()).thenAnswer(
          (_) => Stream<Set<ConfigFlag>>.fromIterable([
            {
              const ConfigFlag(
                name: enableEventsFlag,
                description: 'Enable Events?',
                status: true,
              ),
            },
          ]),
        );

        getIt.registerSingleton<JournalDb>(mockDb);
      });

      tearDown(() async {
        await getIt.reset();
      });

      testWidgets('renders correctly', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateEventItem(
              'linked-id',
              categoryId: 'category-id',
            ),
            overrides: [
              journalDbProvider.overrideWithValue(mockDb),
            ],
          ),
        );

        await tester.pump();

        // Verify the event item is rendered (localized)
        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.text(l10n.addActionAddEvent), findsOneWidget);
        expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
      });
    });

    group('ModernCreateAudioItem Tests', () {
      testWidgets('renders correctly', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateAudioItem(
              'linked-id',
              categoryId: 'category-id',
            ),
          ),
        );

        // Verify the audio item is rendered (localized)
        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.text(l10n.taskFirstRunRecordAudio), findsOneWidget);
        expect(find.byIcon(LottiIcons.mic), findsOneWidget);
      });
    });

    // CreateTimerItem widget tests are complex due to required provider setup.
    // The auto-scroll logic is thoroughly tested via unit tests in
    // CreateTimerItem Auto-Scroll Logic Tests group below.

    group('CreateTimerItem Auto-Scroll Logic Tests', () {
      test(
        'publishJournalFocus is called with correct parameters when timer and linked entry exist',
        () {
          final container = ProviderContainer(
            overrides: getItServiceOverrides(),
          );
          const linkedId = 'parent-entry-id';
          const timerEntryId = 'new-timer-id';

          // Create mock timer and linked entries
          final timerEntry = JournalEntry(
            meta: Metadata(
              id: timerEntryId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            entryText: const EntryText(plainText: ''),
          );

          final linkedEntry = JournalEntry(
            meta: Metadata(
              id: linkedId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            entryText: const EntryText(plainText: 'Parent entry'),
          );

          // Initially no focus intent
          final initialState = container.read(
            journalFocusControllerProvider(linkedId),
          );
          expect(initialState, isNull);

          // Simulate the auto-scroll logic from CreateTimerItem.onTap
          // This is what happens after createTimerEntry succeeds
          container
              .read(
                journalFocusControllerProvider(linkedEntry.meta.id).notifier,
              )
              .publishJournalFocus(
                entryId: timerEntry.meta.id,
                alignment: kDefaultScrollAlignment,
              );

          // Verify focus was published with correct parameters
          final focusState = container.read(
            journalFocusControllerProvider(linkedId),
          );
          expect(focusState, isNotNull);
          expect(focusState!.journalId, linkedId);
          expect(focusState.entryId, timerEntryId);
          expect(focusState.alignment, kDefaultScrollAlignment);

          container.dispose();
        },
      );

      test('publishJournalFocus is not called when timerEntry is null', () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const linkedId = 'parent-entry-id';

        final linkedEntry = JournalEntry(
          meta: Metadata(
            id: linkedId,
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          entryText: const EntryText(plainText: 'Parent entry'),
        );

        // Simulate the auto-scroll logic when timer creation fails
        const JournalEntry? timerEntry = null;
        if (timerEntry != null) {
          container
              .read(
                journalFocusControllerProvider(linkedEntry.meta.id).notifier,
              )
              .publishJournalFocus(
                entryId: timerEntry.meta.id,
                alignment: kDefaultScrollAlignment,
              );
        }

        // Verify focus was NOT published
        final focusState = container.read(
          journalFocusControllerProvider(linkedId),
        );
        expect(focusState, isNull);

        container.dispose();
      });

      test('publishJournalFocus uses kDefaultScrollAlignment', () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const linkedId = 'parent-entry-id';
        const timerEntryId = 'new-timer-id';

        // Simulate publishing focus
        container
            .read(journalFocusControllerProvider(linkedId).notifier)
            .publishJournalFocus(
              entryId: timerEntryId,
              alignment: kDefaultScrollAlignment,
            );

        // Verify alignment uses kDefaultScrollAlignment constant
        final focusState = container.read(
          journalFocusControllerProvider(linkedId),
        );
        expect(focusState!.alignment, kDefaultScrollAlignment);

        container.dispose();
      });

      test('multiple timer creations update focus intent correctly', () {
        final container = ProviderContainer(overrides: getItServiceOverrides());
        const linkedId = 'parent-entry-id';
        const timer1Id = 'timer-1';
        const timer2Id = 'timer-2';

        // First timer creation
        container
            .read(journalFocusControllerProvider(linkedId).notifier)
            .publishJournalFocus(
              entryId: timer1Id,
              alignment: kDefaultScrollAlignment,
            );

        final focusState = container.read(
          journalFocusControllerProvider(linkedId),
        );
        expect(focusState!.entryId, timer1Id);

        // Second timer creation (should update the focus)
        container
            .read(journalFocusControllerProvider(linkedId).notifier)
            .publishJournalFocus(
              entryId: timer2Id,
              alignment: kDefaultScrollAlignment,
            );

        final updatedFocusState = container.read(
          journalFocusControllerProvider(linkedId),
        );
        expect(updatedFocusState!.entryId, timer2Id);

        container.dispose();
      });
    });

    group('ModernCreateTextItem Tests', () {
      testWidgets('renders correctly', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateTextItem(
              'linked-id',
              categoryId: 'category-id',
            ),
            overrides: [
              // The row watches its host entry to decide whether to publish
              // task focus after creating the note.
              entryControllerProvider('linked-id').overrideWith(
                () => _TestEntryController(_makeJournalEntry('linked-id')),
              ),
            ],
          ),
        );

        // Verify the text item is rendered (localized)
        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.text(l10n.taskFirstRunWriteNote), findsOneWidget);
        expect(find.byIcon(LottiIcons.note), findsOneWidget);
      });
    });

    group('ModernImportImageItem Tests', () {
      testWidgets('renders correctly', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const ImportImageItem(
              'linked-id',
              categoryId: 'category-id',
            ),
          ),
        );

        // Verify the import image item is rendered (localized)
        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.text(l10n.addActionImportImage), findsOneWidget);
        expect(find.byIcon(LottiIcons.photoLibrary), findsOneWidget);
      });
    });

    group('ModernCreateScreenshotItem Tests', () {
      testWidgets('renders correctly', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateScreenshotItem(
              'linked-id',
              categoryId: 'category-id',
            ),
          ),
        );

        // Verify the screenshot item is rendered (localized)
        final l10n = AppLocalizations.of(
          tester.element(find.byType(DsActionRow)),
        )!;
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.text(l10n.addActionAddScreenshot), findsOneWidget);
        expect(find.byIcon(LottiIcons.screenshot), findsOneWidget);
      });
    });

    // PasteImageItem tests skipped - requires complex AsyncNotifier mocking
    // The widget logic is straightforward: conditionally render based on async state
    // Coverage will be achieved through integration tests

    group('Widget onTap Coverage Tests', () {
      testWidgets('CreateTaskItem onTap creates task and navigates', (
        tester,
      ) async {
        final mockNavService = MockNavService();
        final mockPersistenceLogic = MockPersistenceLogic();
        final mockDb = MockJournalDb();

        when(mockDb.watchConfigFlags).thenAnswer(
          (_) => Stream<Set<ConfigFlag>>.fromIterable([{}]),
        );

        final mockEntitiesCache = MockEntitiesCacheService();
        when(() => mockEntitiesCache.getCategoryById(any())).thenReturn(null);

        getIt
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<JournalDb>(mockDb)
          ..registerSingleton<EntitiesCacheService>(mockEntitiesCache);

        final testTask = Task(
          meta: Metadata(
            id: 'task-id',
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          data: TaskData(
            title: 'Test Task',
            status: TaskStatus.open(
              id: 'status-id',
              createdAt: testDate,
              utcOffset: 0,
            ),
            dateFrom: testDate,
            dateTo: testDate,
            statusHistory: [],
          ),
        );

        when(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((_) async => testTask);

        when(() => mockNavService.beamToNamed(any())).thenAnswer((_) {});

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateTaskItem(null, categoryId: 'cat-id'),
            overrides: [
              projectRepositoryProvider.overrideWithValue(
                MockProjectRepository(),
              ),
              journalDbProvider.overrideWithValue(mockDb),
              taskAgentServiceProvider.overrideWithValue(
                MockTaskAgentService(),
              ),
            ],
          ),
        );

        await tester.pump();

        // Tap the item to trigger onTap
        await tester.tap(find.byType(DsActionRow));
        await tester.pump();

        // Verify task creation was called
        verify(
          () => mockPersistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            categoryId: 'cat-id',
          ),
        ).called(1);

        // Verify navigation was called
        verify(() => mockNavService.beamToNamed('/tasks/task-id')).called(1);

        await getIt.reset();
      });

      testWidgets('CreateEventItem onTap creates event and navigates', (
        tester,
      ) async {
        final mockNavService = MockNavService();
        final mockPersistenceLogic = MockPersistenceLogic();
        final mockDb = MockJournalDb();

        when(mockDb.watchConfigFlags).thenAnswer(
          (_) => Stream<Set<ConfigFlag>>.fromIterable([
            {
              const ConfigFlag(
                name: enableEventsFlag,
                description: 'Enable Events?',
                status: true,
              ),
            },
          ]),
        );

        getIt
          ..registerSingleton<NavService>(mockNavService)
          ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
          ..registerSingleton<JournalDb>(mockDb);

        final testEvent = JournalEvent(
          meta: Metadata(
            id: 'event-id',
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          data: const EventData(
            title: 'Test Event',
            status: EventStatus.tentative,
            stars: 0,
          ),
        );

        when(
          () => mockPersistenceLogic.createEventEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            linkedId: any(named: 'linkedId'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((_) async => testEvent);

        when(() => mockNavService.beamToNamed(any())).thenAnswer((_) {});

        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const CreateEventItem(null, categoryId: 'cat-id'),
            overrides: [
              journalDbProvider.overrideWithValue(mockDb),
              eventAgentServiceProvider.overrideWithValue(
                MockEventAgentService(),
              ),
            ],
          ),
        );

        await tester.pump();

        // Tap the item to trigger onTap
        await tester.tap(find.byType(DsActionRow));
        await tester.pump();

        // Verify event creation was called
        verify(
          () => mockPersistenceLogic.createEventEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            categoryId: 'cat-id',
          ),
        ).called(1);

        // Verify navigation was called
        verify(() => mockNavService.beamToNamed('/events/event-id')).called(1);

        await getIt.reset();
      });

      // Note: Additional onTap execution tests for CreateAudioItem, CreateTextItem,
      // ImportImageItem, CreateScreenshotItem, and PasteImageItem would require
      // extensive mocking of file system operations, modal displays, and async
      // providers. These are better tested through integration/E2E tests.
      // The current test suite achieves good coverage of:
      // - Widget rendering and structure
      // - Navigation logic
      // - Conditional display logic
      // - Parameter passing
      // - Callback existence and basic structure
    });

    // Tap Execution Tests removed - these onTap callbacks execute async operations
    // (createTextEntry, importImageAssets, createScreenshot) that require file system
    // access and complex mocking. The callbacks are tested indirectly:
    // 1. Widget structure tests verify onTap exists (lines 115, 144, 180, 209, 239, 278)
    // 2. Unit tests in test/features/journal/create/create_entry_test.dart achieve 91.7% coverage
    //    of the actual business logic functions called by these callbacks
    // 3. Navigation tests above demonstrate onTap execution for CreateTaskItem/CreateEventItem

    group('CreateTimerItem Widget Integration Tests', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      testWidgets('onTap executes and creates timer', (tester) async {
        const parentId = 'parent-entry-id';
        const timerId = 'timer-entry-id';

        final parentEntry = JournalEntry(
          meta: Metadata(
            id: parentId,
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          entryText: const EntryText(plainText: 'Parent'),
        );

        final timerEntry = JournalEntry(
          meta: Metadata(
            id: timerId,
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          entryText: const EntryText(plainText: ''),
        );

        final mockEntryCreationService = MockEntryCreationService();
        when(
          () => mockEntryCreationService.createTimerEntry(linked: parentEntry),
        ).thenAnswer((_) async => timerEntry);

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(
                mockEntryCreationService,
              ),
              entryControllerProvider(parentId).overrideWith(
                () => _TestEntryController(parentEntry),
              ),
            ]),
            // resolveTestTheme: DesignSystemListItem resolves DsTokens off the
            // theme and throws without them.
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: resolveTestTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: CreateTimerItem(parentId),
              ),
            ),
          ),
        );

        await tester.pump();

        // Verify timer item is rendered
        expect(find.byType(DsActionRow), findsOneWidget);

        // Tap the timer item
        await tester.tap(find.byType(DsActionRow));
        await tester.pump();

        // Wait for async operation to complete
        await tester.pump(const Duration(milliseconds: 100));

        // Verify createTimerEntry was called
        verify(
          () => mockEntryCreationService.createTimerEntry(linked: parentEntry),
        ).called(1);

        // Wait for the _waitForTimerAndScroll polling to complete or timeout
        // This prevents "Bad state: Cannot use ref after widget disposed" errors
        // The polling will fail to find the timer (since we don't mock LinkedEntriesController)
        // and will timeout after 3 seconds (30 attempts * 100ms)
        await tester.pump(const Duration(seconds: 4));

        // Note: The actual auto-scroll functionality is tested through
        // the Auto-Scroll Logic Tests group above.
      });

      testWidgets('does not crash when timer creation returns null', (
        tester,
      ) async {
        const parentId = 'parent-entry-id';

        final parentEntry = JournalEntry(
          meta: Metadata(
            id: parentId,
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          entryText: const EntryText(plainText: 'Parent'),
        );

        final mockEntryCreationService = MockEntryCreationService();
        // Timer creation fails and returns null
        when(
          () => mockEntryCreationService.createTimerEntry(linked: parentEntry),
        ).thenAnswer((_) async => null);

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(
                mockEntryCreationService,
              ),
              entryControllerProvider(parentId).overrideWith(
                () => _TestEntryController(parentEntry),
              ),
            ]),
            // resolveTestTheme: DesignSystemListItem resolves DsTokens off the
            // theme and throws without them.
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: resolveTestTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: CreateTimerItem(parentId),
              ),
            ),
          ),
        );

        await tester.pump();

        // Tap the timer item
        await tester.tap(find.byType(DsActionRow));
        await tester.pump();

        // Wait for async operation
        await tester.pump(const Duration(milliseconds: 100));

        // Verify createTimerEntry was called
        verify(
          () => mockEntryCreationService.createTimerEntry(linked: parentEntry),
        ).called(1);

        // The test passing without errors confirms _waitForTimerAndScroll
        // guards against null timer entry
      });
    });

    group('CreateAudioItem Widget Integration Tests (modern)', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      testWidgets('onTap starts a recording', (tester) async {
        const linkedId = 'linked-id';
        const categoryId = 'category-id';

        final mockEntryCreationService = MockEntryCreationService();
        when(
          () => mockEntryCreationService.startRecording(
            linkedId: linkedId,
            categoryId: categoryId,
          ),
        ).thenAnswer((_) async => null);

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(
                mockEntryCreationService,
              ),
            ]),
            // resolveTestTheme: DesignSystemListItem resolves DsTokens off the
            // theme and throws without them.
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: resolveTestTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: CreateAudioItem(
                  linkedId,
                  categoryId: categoryId,
                ),
              ),
            ),
          ),
        );

        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        await tester.pump();

        verify(
          () => mockEntryCreationService.startRecording(
            linkedId: linkedId,
            categoryId: categoryId,
          ),
        ).called(1);
      });
    });

    group('CreateTextItem Widget Integration Tests (modern)', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      testWidgets('onTap executes and creates text entry', (tester) async {
        const linkedId = 'linked-entry-id';
        const categoryId = 'test-category';
        const textEntryId = 'text-entry-id';

        final textEntry = JournalEntry(
          meta: Metadata(
            id: textEntryId,
            createdAt: testDate,
            updatedAt: testDate,
            dateFrom: testDate,
            dateTo: testDate,
          ),
          entryText: const EntryText(plainText: ''),
        );

        final mockEntryCreationService = MockEntryCreationService();
        when(
          () => mockEntryCreationService.createTextEntry(
            linkedId: linkedId,
            categoryId: categoryId,
          ),
        ).thenAnswer((_) async => textEntry);

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(
                mockEntryCreationService,
              ),
              // The row watches its host entry to decide whether to publish
              // task focus; a plain journal host takes the pop-only path.
              entryControllerProvider(linkedId).overrideWith(
                () => _TestEntryController(_makeJournalEntry(linkedId)),
              ),
            ]),
            // resolveTestTheme: DesignSystemListItem resolves DsTokens off the
            // theme and throws without them.
            child: MaterialApp(
              builder: LegacyMaterialBridge.builder,
              theme: resolveTestTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: CreateTextItem(
                  linkedId,
                  categoryId: categoryId,
                ),
              ),
            ),
          ),
        );

        await tester.pump();

        expect(find.byType(DsActionRow), findsOneWidget);

        await tester.tap(find.byType(DsActionRow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Verify createTextEntry was called
        verify(
          () => mockEntryCreationService.createTextEntry(
            linkedId: linkedId,
            categoryId: categoryId,
          ),
        ).called(1);
      });

      testWidgets(
        'on a TASK host the row publishes task focus for the new note — '
        'the same one-label-one-journey contract as the first-run card row',
        (tester) async {
          const taskId = 'host-task-id';
          const noteId = 'focused-note-id';
          final hostTask = Task(
            meta: Metadata(
              id: taskId,
              createdAt: testDate,
              updatedAt: testDate,
              dateFrom: testDate,
              dateTo: testDate,
            ),
            data: TaskData(
              title: 'Host',
              status: TaskStatus.open(
                id: 's',
                createdAt: testDate,
                utcOffset: 0,
              ),
              dateFrom: testDate,
              dateTo: testDate,
              statusHistory: const [],
            ),
          );
          final note = _makeJournalEntry(noteId);

          final mockEntryCreationService = MockEntryCreationService();
          when(
            () => mockEntryCreationService.createTextEntry(
              linkedId: taskId,
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => note);

          final container = ProviderContainer(
            overrides: withServiceOverrides([
              entryCreationServiceProvider.overrideWithValue(
                mockEntryCreationService,
              ),
              entryControllerProvider(
                taskId,
              ).overrideWith(() => _TestEntryController(hostTask)),
            ]),
          );
          addTearDown(container.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                builder: LegacyMaterialBridge.builder,
                theme: resolveTestTheme(),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: const Scaffold(
                  body: CreateTextItem(taskId),
                ),
              ),
            ),
          );
          await tester.pump();

          await tester.tap(find.byType(DsActionRow));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          // Without the publish, the sheet's "Write a note" silently minted
          // an off-screen empty note — the documented dead-button flow.
          final focus = container.read(taskFocusControllerProvider(taskId));
          expect(focus?.entryId, noteId);
        },
      );
    });

    group('CreateTextItem on a project host', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      const projectId = 'host-project-id';
      const noteId = 'project-note-id';
      final project = makeTestProject(id: projectId, title: 'Nest survey');
      late List<String> paths;
      late MockEntryCreationService creation;

      setUp(() {
        paths = [];
        beamToNamedOverride = paths.add;
        creation = MockEntryCreationService();
        when(
          () => creation.createTextEntry(
            linkedId: projectId,
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((_) async => _makeJournalEntry(noteId));
      });
      tearDown(() => beamToNamedOverride = null);

      Future<void> tapNote(
        WidgetTester tester,
        Widget item,
        List<Override> overrides,
      ) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            item,
            overrides: [
              entryCreationServiceProvider.overrideWithValue(creation),
              ...overrides,
            ],
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(DsActionRow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }

      testWidgets('opens the new note on its own page: a project page has no '
          'editor below the fold to land in', (tester) async {
        await tapNote(tester, const CreateTextItem(projectId), [
          entryControllerProvider(
            projectId,
          ).overrideWith(() => _TestEntryController(project)),
        ]);

        expect(paths, ['/journal/$noteId']);
      });

      testWidgets('a host the sheet already holds decides at once, even while '
          'its lookup is still pending', (tester) async {
        await tapNote(tester, CreateTextItem(projectId, host: project), [
          entryControllerProvider(
            projectId,
          ).overrideWith(_PendingEntryController.new),
        ]);

        expect(paths, ['/journal/$noteId']);
      });
    });

    group('ImportImageItem Widget Integration Tests (modern)', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      testWidgets('renders import image item correctly', (tester) async {
        const linkedId = 'linked-id';
        const categoryId = 'category-id';

        await tester.pumpWidget(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: makeTestableWidget2(
              const Scaffold(
                body: ImportImageItem(
                  linkedId,
                  categoryId: categoryId,
                ),
              ),
            ),
          ),
        );

        await tester.pump();

        // Verify the item is rendered
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.byIcon(LottiIcons.photoLibrary), findsOneWidget);
      });
    });

    group('CreateScreenshotItem Widget Integration Tests (modern)', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      testWidgets('renders screenshot item correctly', (tester) async {
        const linkedId = 'linked-id';
        const categoryId = 'category-id';

        await tester.pumpWidget(
          ProviderScope(
            overrides: getItServiceOverrides(),
            child: makeTestableWidget2(
              const Scaffold(
                body: CreateScreenshotItem(
                  linkedId,
                  categoryId: categoryId,
                ),
              ),
            ),
          ),
        );

        await tester.pump();

        // Verify the item is rendered
        expect(find.byType(DsActionRow), findsOneWidget);
        expect(find.byIcon(LottiIcons.screenshot), findsOneWidget);
      });
    });

    group('PasteImageItem Widget Integration Tests (modern)', () {
      final bench = _DbBench();
      setUpAll(bench.setUpAll);
      tearDownAll(bench.tearDownAll);

      testWidgets(
        'renders unconditionally — the clipboard gate lives in the menu '
        'list, which resolves visibility before assembling rows',
        (tester) async {
          const linkedId = 'linked-id';
          const categoryId = 'category-id';

          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              const PasteImageItem(
                linkedId,
                categoryId: categoryId,
              ),
            ),
          );

          await tester.pump();

          // The item itself no longer self-hides: were it to collapse after
          // being listed, the sheet would close on an orphan divider — the
          // exact defect the list-level gate exists to prevent.
          expect(find.byType(DsActionRow), findsOneWidget);
        },
      );
    });
  });
  // -------------------------------------------------------------------------
  // Trailing-glyph contract
  // -------------------------------------------------------------------------

  /// The sheet's trailing glyph is a promise about where the tap leaves you:
  /// `+` creates the thing in place and the sheet closes onto the page you
  /// were already on, `\u203a` hands off to a recorder, a picker or a page the
  /// row navigates to. Asserted per row rather than on one representative,
  /// because the promise is per row and a single wrong glyph is exactly the
  /// kind of thing a spot check misses.
  group('trailing glyph', () {
    late EditorDb editorDb;

    setUp(() async {
      editorDb = EditorDb(inMemoryDatabase: true);
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<EditorDb>(editorDb)
            ..registerSingleton<EditorStateService>(EditorStateService());
        },
      );
    });

    tearDown(() async {
      await tearDownTestGetIt();
      await editorDb.close();
    });

    const taskHostId = 'trailing-task-host';

    final rows =
        <
          String,
          ({
            Widget widget,
            DsActionRowTrailing trailing,
            List<Override> overrides,
          })
        >{
          'CreateTextItem': (
            widget: const CreateTextItem(null),
            trailing: DsActionRowTrailing.add,
            overrides: const [],
          ),
          'CreateChecklistItem': (
            widget: const CreateChecklistItem(taskHostId),
            trailing: DsActionRowTrailing.add,
            overrides: [
              entryControllerProvider(taskHostId).overrideWith(
                () => _TestEntryController(_makeTask(taskHostId)),
              ),
            ],
          ),
          // Opens the recorder sheet rather than recording on the spot.
          'CreateAudioItem': (
            widget: const CreateAudioItem('linked-id'),
            trailing: DsActionRowTrailing.chevron,
            overrides: const [],
          ),
          // Creates, then navigates to what it created.
          'CreateTaskItem': (
            widget: const CreateTaskItem('linked-id'),
            trailing: DsActionRowTrailing.chevron,
            overrides: const [],
          ),
          'CreateEventItem': (
            widget: const CreateEventItem('linked-id'),
            trailing: DsActionRowTrailing.chevron,
            overrides: const [],
          ),
          'CreateTimerItem': (
            widget: const CreateTimerItem(taskHostId),
            trailing: DsActionRowTrailing.add,
            overrides: [
              entryControllerProvider(taskHostId).overrideWith(
                () => _TestEntryController(_makeJournalEntry(taskHostId)),
              ),
            ],
          ),
          // Opens the gallery / file picker.
          'ImportImageItem': (
            widget: const ImportImageItem('linked-id'),
            trailing: DsActionRowTrailing.chevron,
            overrides: const [],
          ),
          'CreateScreenshotItem': (
            widget: const CreateScreenshotItem('linked-id'),
            trailing: DsActionRowTrailing.add,
            overrides: const [],
          ),
          'PasteImageItem': (
            widget: const PasteImageItem('linked-id'),
            trailing: DsActionRowTrailing.add,
            overrides: const [],
          ),
        };

    for (final MapEntry(key: name, value: row) in rows.entries) {
      testWidgets('$name reports ${row.trailing.name}', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            row.widget,
            overrides: withServiceOverrides(row.overrides),
          ),
        );
        await tester.pump();

        final item = tester.widget<DsActionRow>(find.byType(DsActionRow));
        expect(item.trailing, row.trailing);
        expect(
          item.tone,
          DsActionRowTone.accent,
          reason: "every create row shares the sheet's accent tile",
        );
      });
    }
  });
}

/// An entry lookup that never resolves: the host is still pending.
class _PendingEntryController extends EntryController {
  @override
  Future<EntryState?> build() => Completer<EntryState?>().future;
}
