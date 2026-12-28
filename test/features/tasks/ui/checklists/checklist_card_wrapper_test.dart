import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/functions/checklist_completion_functions.dart';
import 'package:lotti/features/ai/services/checklist_completion_service.dart';
import 'package:lotti/features/checklist/services/correction_capture_service.dart';
import 'package:lotti/features/checklist/ui/correction_undo_snackbar.dart';
import 'package:lotti/features/journal/repository/app_clipboard_service.dart';
import 'package:lotti/features/tasks/state/checklist_completion_controller.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_body.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_wrapper.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_sheets.dart';
import 'package:lotti/features/tasks/ui/checklists/drag_utils.dart';
import 'package:lotti/services/share_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../test_helper.dart';
import '../../../../widget_test_utils.dart';

// ---------------------------------------------------------------------------
// Test data
// ---------------------------------------------------------------------------

final _now = DateTime(2025, 3, 15);

Metadata _makeMeta(String id) => Metadata(
  id: id,
  createdAt: _now,
  updatedAt: _now,
  dateFrom: _now,
  dateTo: _now,
);

Checklist _makeChecklist({
  String id = 'checklist-1',
  String title = 'Test Checklist',
  List<String> linkedItems = const ['item-1', 'item-2'],
}) => JournalEntity.checklist(
  meta: _makeMeta(id),
  data: ChecklistData(
    title: title,
    linkedChecklistItems: linkedItems,
    linkedTasks: const ['task-1'],
  ),
) as Checklist;

ChecklistItem _makeItem({
  String id = 'item-1',
  String title = 'Buy milk',
  bool isChecked = false,
}) => JournalEntity.checklistItem(
  meta: _makeMeta(id),
  data: ChecklistItemData(
    title: title,
    isChecked: isChecked,
    linkedChecklists: const ['checklist-1'],
  ),
) as ChecklistItem;

// ---------------------------------------------------------------------------
// Fake controllers
// ---------------------------------------------------------------------------

class _FakeChecklistController extends ChecklistController {
  new(this._checklist) : super(const (id: 'fake', taskId: null));

  final Checklist? _checklist;

  String? lastUpdatedTitle;
  String? lastCreatedItemTitle;
  String? lastCreatedItemCategoryId;
  bool? lastCreatedItemIsChecked;

  @override
  Future<Checklist?> build() async => _checklist;

  @override
  Future<void> updateTitle(String? title) async {
    lastUpdatedTitle = title;
  }

  @override
  Future<String?> createChecklistItem(
    String? title, {
    required String? categoryId,
    required bool isChecked,
  }) async {
    lastCreatedItemTitle = title;
    lastCreatedItemCategoryId = categoryId;
    lastCreatedItemIsChecked = isChecked;
    return 'new-item';
  }

  @override
  Future<void> updateItemOrder(List<String> linkedChecklistItems) async {}

  @override
  Future<bool> delete() async => true;

  final drops = <({Object? localData, String? categoryId})>[];

  @override
  Future<void> dropChecklistItem(
    Object? localData, {
    String? categoryId,
    int? targetIndex,
    String? targetItemId,
  }) async => drops.add((localData: localData, categoryId: categoryId));
}

/// An item controller that throws on [build], exercising the
/// [ChecklistCardWrapper._resolveItems] error handler (lines 66-67, 69).
class _ThrowingChecklistItemController extends ChecklistItemController {
  new() : super(const (id: 'fake', taskId: null));

  @override
  Future<ChecklistItem?> build() async =>
      throw Exception('item provider exploded');
}

class _FakeChecklistItemController extends ChecklistItemController {
  new(this._item) : super(const (id: 'fake', taskId: null));

  final ChecklistItem? _item;

  @override
  Future<ChecklistItem?> build() async => _item;
}

class _FakeCompletionController extends ChecklistCompletionController {
  new(this._state) : super(const (id: 'fake', taskId: null));

  final ChecklistCompletionState _state;

  @override
  Future<ChecklistCompletionState> build() async => _state;
}

class _FakeCompletionService extends ChecklistCompletionService {
  @override
  FutureOr<List<ChecklistCompletionSuggestion>> build() async => [];
}

class _FakeCorrectionCaptureNotifier extends CorrectionCaptureNotifier {
  @override
  PendingCorrection? build() => null;

  // ignore: use_setters_to_change_properties
  void emit(PendingCorrection pending) {
    state = pending;
  }
}

/// A [ShareService] spy that records calls to [shareText].
class _ShareServiceSpy extends ShareService {
  String? lastText;
  String? lastSubject;
  bool shouldThrow = false;

  @override
  Future<void> shareText({required String text, String? subject}) async {
    if (shouldThrow) throw Exception('share failed');
    lastText = text;
    lastSubject = subject;
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Tracks clipboard writes for assertions.
class _ClipboardSpy {
  String? lastWritten;
  Future<void> writePlainText(String text) async {
    lastWritten = text;
  }
}

/// Opens the sheet behind the checklist's name and taps [option].
Future<void> _choose(WidgetTester tester, ChecklistOption option) async {
  await tester.tap(find.byKey(ChecklistCardKeys.name));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(ValueKey('checklist-option-${option.name}')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Pumps the [ChecklistCardWrapper] with the given configuration.
///
/// Returns a `({_ClipboardSpy clip, _FakeChecklistController controller})`
/// so callers can inspect recorded controller calls.
Future<({_ClipboardSpy clip, _FakeChecklistController controller})> _pump(
  WidgetTester tester, {
  Checklist? checklist,
  List<ChecklistItem> items = const [],
  ChecklistCompletionState completionCounts = const (
    completedCount: 0,
    totalCount: 2,
  ),
  _FakeCorrectionCaptureNotifier? correctionNotifier,

  /// Extra item-level overrides appended after the standard ones. Use this
  /// to inject a throwing controller for a specific item id.
  List<Override> extraItemOverrides = const [],
  String? categoryId,
}) async {
  final cl = checklist ?? _makeChecklist();
  final clipSpy = _ClipboardSpy();
  final controller = _FakeChecklistController(cl);

  final corrNotifier = correctionNotifier ?? _FakeCorrectionCaptureNotifier();

  // Build item overrides for each linked item.
  final itemOverrides = <Override>[];
  for (final itemId in cl.data.linkedChecklistItems) {
    final matchingItem = items.cast<ChecklistItem?>().firstWhere(
      (i) => i?.id == itemId,
      orElse: () => null,
    );
    itemOverrides.add(
      checklistItemControllerProvider((
        id: itemId,
        taskId: 'task-1',
      )).overrideWith(() => _FakeChecklistItemController(matchingItem)),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: withServiceOverrides([
        checklistControllerProvider((
          id: cl.id,
          taskId: 'task-1',
        )).overrideWith(() => controller),
        checklistCompletionControllerProvider(
          (id: cl.id, taskId: 'task-1'),
        ).overrideWith(() => _FakeCompletionController(completionCounts)),
        appClipboardProvider.overrideWithValue(
          AppClipboard(writePlainText: clipSpy.writePlainText),
        ),
        correctionCaptureProvider.overrideWith(() => corrNotifier),
        checklistCompletionServiceProvider.overrideWith(
          _FakeCompletionService.new,
        ),
        ...itemOverrides,
        ...extraItemOverrides,
      ]),
      child: WidgetTestBench(
        child: ChecklistCardWrapper(
          entryId: cl.id,
          taskId: 'task-1',
          categoryId: categoryId,
        ),
      ),
    ),
  );
  // Two pumps: resolve async providers then rebuild.
  await tester.pump();
  await tester.pump();

  return (clip: clipSpy, controller: controller);
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('ChecklistCardWrapper', () {
    setUpAll(setUpTestGetIt);
    tearDownAll(tearDownTestGetIt);

    // ── Basic rendering ───────────────────────────────────────────────────

    testWidgets('renders ChecklistCard when data is available', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.byType(ChecklistCard), findsOneWidget);
    });

    testWidgets('a dropped item moves into this checklist and its '
        'category', (tester) async {
      final (:controller, clip: _) = await _pump(
        tester,
        categoryId: 'penguin-ops',
      );
      final dragged = checklistItemDragData(
        itemId: 'item-krill',
        checklistId: 'other-checklist',
      );

      tester
          .widget<DragTarget<ChecklistItemDragData>>(
            find.byType(DragTarget<ChecklistItemDragData>).first,
          )
          .onAcceptWithDetails!(
        DragTargetDetails(data: dragged, offset: Offset.zero),
      );
      await tester.pump();

      expect(controller.drops, [
        (localData: dragged, categoryId: 'penguin-ops'),
      ]);
    });

    testWidgets('renders SizedBox.shrink when checklist is null', (
      tester,
    ) async {
      final clipSpy = _ClipboardSpy();
      final corrNotifier = _FakeCorrectionCaptureNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            checklistControllerProvider((
              id: 'missing',
              taskId: 'task-1',
            )).overrideWith(
              () => _FakeChecklistController(null),
            ),
            checklistCompletionControllerProvider(
              (id: 'missing', taskId: 'task-1'),
            ).overrideWith(
              () => _FakeCompletionController(
                const (completedCount: 0, totalCount: 0),
              ),
            ),
            appClipboardProvider.overrideWithValue(
              AppClipboard(writePlainText: clipSpy.writePlainText),
            ),
            correctionCaptureProvider.overrideWith(() => corrNotifier),
            checklistCompletionServiceProvider.overrideWith(
              _FakeCompletionService.new,
            ),
          ]),
          child: const WidgetTestBench(
            child: ChecklistCardWrapper(
              entryId: 'missing',
              taskId: 'task-1',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(ChecklistCard), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);
    });

    // ── Export markdown ────────────────────────────────────────────────────

    testWidgets('export markdown copies to clipboard and shows snackbar', (
      tester,
    ) async {
      final item1 = _makeItem(title: 'Task A');
      final item2 = _makeItem(id: 'item-2', title: 'Task B', isChecked: true);

      final result = await _pump(tester, items: [item1, item2]);
      final clip = result.clip;

      await _choose(tester, ChecklistOption.copy);

      expect(clip.lastWritten, isNotNull);
      expect(clip.lastWritten, contains('Task A'));
      expect(clip.lastWritten, contains('Task B'));
      // Snackbar should appear with "copied" message.
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets(
      'export markdown shows nothing-to-export snackbar for empty checklist',
      (tester) async {
        final cl = _makeChecklist(linkedItems: []);
        await _pump(
          tester,
          checklist: cl,
          completionCounts: const (completedCount: 0, totalCount: 0),
        );

        tester.widget<ChecklistCard>(find.byType(ChecklistCard)).onCopy();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Should show the "nothing to export" snackbar.
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    testWidgets(
      'export markdown shows error snackbar when clipboard throws',
      (tester) async {
        final item1 = _makeItem(title: 'Task A');

        final cl = _makeChecklist(linkedItems: ['item-1']);
        final corrNotifier = _FakeCorrectionCaptureNotifier();

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              checklistControllerProvider((
                id: cl.id,
                taskId: 'task-1',
              )).overrideWith(() => _FakeChecklistController(cl)),
              checklistCompletionControllerProvider(
                (id: cl.id, taskId: 'task-1'),
              ).overrideWith(
                () => _FakeCompletionController(
                  const (completedCount: 0, totalCount: 1),
                ),
              ),
              appClipboardProvider.overrideWithValue(
                AppClipboard(
                  writePlainText: (_) => throw Exception('clipboard error'),
                ),
              ),
              correctionCaptureProvider.overrideWith(() => corrNotifier),
              checklistCompletionServiceProvider.overrideWith(
                _FakeCompletionService.new,
              ),
              checklistItemControllerProvider(
                (id: 'item-1', taskId: 'task-1'),
              ).overrideWith(() => _FakeChecklistItemController(item1)),
            ]),
            child: WidgetTestBench(
              child: ChecklistCardWrapper(
                entryId: cl.id,
                taskId: 'task-1',
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        await _choose(tester, ChecklistOption.copy);

        // Should show the error snackbar.
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    // ── Correction capture ownership ───────────────────────────────────────

    testWidgets('does not dispatch the task-level correction toast', (
      tester,
    ) async {
      final corrNotifier = _FakeCorrectionCaptureNotifier();
      await _pump(tester, correctionNotifier: corrNotifier);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ChecklistCardWrapper)),
      );
      final subscription = container.listen<PendingCorrection?>(
        correctionCaptureProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      // Emit a pending correction.
      corrNotifier.emit(
        PendingCorrection(
          before: 'old text',
          after: 'new text',
          createdAt: _now,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(CorrectionUndoSnackbarContent), findsNothing);
      expect(find.textContaining('old text'), findsNothing);
      expect(find.textContaining('new text'), findsNothing);
    });

    // ── Completion rate and counts passed through ──────────────────────────

    testWidgets('passes completion counts to ChecklistCard', (tester) async {
      await _pump(
        tester,
        completionCounts: const (completedCount: 3, totalCount: 6),
      );

      final card = tester.widget<ChecklistCard>(find.byType(ChecklistCard));
      expect(card.completedCount, 3);
      expect(card.totalCount, 6);
    });

    // ── Title and itemIds forwarded ────────────────────────────────────────

    testWidgets('forwards title and itemIds from checklist to card', (
      tester,
    ) async {
      final cl = _makeChecklist(
        title: 'My List',
        linkedItems: ['a', 'b', 'c'],
      );
      // Need item overrides for a, b, c
      final corrNotifier = _FakeCorrectionCaptureNotifier();
      final clipSpy = _ClipboardSpy();

      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            checklistControllerProvider((
              id: cl.id,
              taskId: 'task-1',
            )).overrideWith(() => _FakeChecklistController(cl)),
            checklistCompletionControllerProvider(
              (id: cl.id, taskId: 'task-1'),
            ).overrideWith(
              () => _FakeCompletionController(
                const (completedCount: 0, totalCount: 3),
              ),
            ),
            appClipboardProvider.overrideWithValue(
              AppClipboard(writePlainText: clipSpy.writePlainText),
            ),
            correctionCaptureProvider.overrideWith(() => corrNotifier),
            checklistCompletionServiceProvider.overrideWith(
              _FakeCompletionService.new,
            ),
            for (final itemId in ['a', 'b', 'c'])
              checklistItemControllerProvider((
                id: itemId,
                taskId: 'task-1',
              )).overrideWith(() => _FakeChecklistItemController(null)),
          ]),
          child: WidgetTestBench(
            child: ChecklistCardWrapper(
              entryId: cl.id,
              taskId: 'task-1',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final card = tester.widget<ChecklistCard>(find.byType(ChecklistCard));
      expect(card.title, 'My List');
      expect(card.itemIds, ['a', 'b', 'c']);
    });

    // ── onTitleSave wiring ─────────────────────────────────────────────────

    testWidgets('onTitleSave invokes notifier.updateTitle with new text', (
      tester,
    ) async {
      final cl = _makeChecklist(title: 'Old Title');
      final result = await _pump(
        tester,
        checklist: cl,
      );

      await _choose(tester, ChecklistOption.rename);
      await tester.enterText(find.byType(TextField), 'New Title');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // The wrapper must have wired onTitleSave → notifier.updateTitle.
      expect(result.controller.lastUpdatedTitle, 'New Title');
    });

    // ── onCreateItem wiring ────────────────────────────────────────────────

    testWidgets(
      'onCreateItem invokes notifier.createChecklistItem with correct params',
      (tester) async {
        final cl = _makeChecklist(
          linkedItems: ['item-1'],
          title: 'My Checklist',
        );
        // Give the checklist a categoryId via the meta.
        final clWithCat = JournalEntity.checklist(
          meta: _makeMeta(cl.id).copyWith(categoryId: 'cat-42'),
          data: cl.data,
        ) as Checklist;

        final result = await _pump(
          tester,
          checklist: clWithCat,
          items: [_makeItem()],
        );

        await tester.tap(find.byKey(ChecklistCardKeys.add));
        await tester.pump();
        await tester.enterText(find.byType(TextField), 'Buy bread');
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();

        // Verify the controller received the correct call.
        expect(result.controller.lastCreatedItemTitle, 'Buy bread');
        expect(result.controller.lastCreatedItemCategoryId, 'cat-42');
        expect(result.controller.lastCreatedItemIsChecked, isFalse);
      },
    );

    // ── _resolveItems error handler ────────────────────────────────────────

    testWidgets(
      '_resolveItems logs and recovers when an item provider throws',
      (tester) async {
        // A checklist with one item whose provider will throw.
        final cl = _makeChecklist(linkedItems: ['item-error']);
        final corrNotifier = _FakeCorrectionCaptureNotifier();
        final clipSpy = _ClipboardSpy();

        await tester.pumpWidget(
          ProviderScope(
            // Riverpod would keep trying, and the copy waiting.
            retry: (_, _) => null,
            overrides: withServiceOverrides([
              checklistControllerProvider((
                id: cl.id,
                taskId: 'task-1',
              )).overrideWith(() => _FakeChecklistController(cl)),
              checklistCompletionControllerProvider(
                (id: cl.id, taskId: 'task-1'),
              ).overrideWith(
                () => _FakeCompletionController(
                  const (completedCount: 1, totalCount: 1),
                ),
              ),
              appClipboardProvider.overrideWithValue(
                AppClipboard(writePlainText: clipSpy.writePlainText),
              ),
              correctionCaptureProvider.overrideWith(() => corrNotifier),
              checklistCompletionServiceProvider.overrideWith(
                _FakeCompletionService.new,
              ),
              checklistItemControllerProvider((
                id: 'item-error',
                taskId: 'task-1',
              )).overrideWith(_ThrowingChecklistItemController.new),
            ]),
            child: WidgetTestBench(
              child: ChecklistCardWrapper(
                entryId: cl.id,
                taskId: 'task-1',
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // The row itself has no words to show for a failed item.
        tester.takeException();
        tester.widget<ChecklistCard>(find.byType(ChecklistCard)).onCopy();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Recovered, the list is empty: nothing to copy.
        // A snackbar (warning: nothing to export) is shown — confirming the
        // error branch was traversed without crashing the widget.
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    // ── onShareMarkdown happy path ─────────────────────────────────────────

    testWidgets('onShareMarkdown shares emoji list for populated checklist', (
      tester,
    ) async {
      final spy = _ShareServiceSpy();
      final originalInstance = ShareService.instance;
      ShareService.instance = spy;
      addTearDown(() => ShareService.instance = originalInstance);

      final item1 = _makeItem(title: 'Buy apples');
      final item2 = _makeItem(
        id: 'item-2',
        title: 'Buy oranges',
        isChecked: true,
      );

      await _pump(tester, items: [item1, item2]);

      await _choose(tester, ChecklistOption.share);

      expect(spy.lastText, isNotNull);
      expect(spy.lastText, contains('Buy apples'));
      expect(spy.lastText, contains('Buy oranges'));
      expect(spy.lastSubject, equals('Test Checklist'));
    });

    testWidgets(
      'onShareMarkdown skips share when all items resolve to null',
      (tester) async {
        final spy = _ShareServiceSpy();
        final originalInstance = ShareService.instance;
        ShareService.instance = spy;
        addTearDown(() => ShareService.instance = originalInstance);

        // Checklist with no items → resolved list is empty → early return.
        final cl = _makeChecklist(linkedItems: []);
        await _pump(
          tester,
          checklist: cl,
          completionCounts: const (completedCount: 0, totalCount: 0),
        );

        tester.widget<ChecklistCard>(find.byType(ChecklistCard)).onShare();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Share was never called because shareText is empty.
        expect(spy.lastText, isNull);
      },
    );

    testWidgets(
      'onShareMarkdown logs error when ShareService.shareText throws',
      (tester) async {
        final spy = _ShareServiceSpy()..shouldThrow = true;
        final originalInstance = ShareService.instance;
        ShareService.instance = spy;
        addTearDown(() => ShareService.instance = originalInstance);

        final item1 = _makeItem(title: 'Task X');
        await _pump(tester, items: [item1]);

        // Open the popup menu and tap Share — this will throw inside
        // onShareMarkdown; the catch block (lines 238-246) should log via
        // DomainLogger without propagating the exception.
        await _choose(tester, ChecklistOption.share);

        // No snackbar — the error is logged silently, not shown to the user.
        expect(find.byType(SnackBar), findsNothing);
      },
    );
  });
}
