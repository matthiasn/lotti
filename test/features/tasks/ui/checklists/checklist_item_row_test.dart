import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/functions/checklist_completion_functions.dart';
import 'package:lotti/features/ai/services/checklist_completion_service.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/celebration/celebration_selection.dart';
import 'package:lotti/features/design_system/components/celebration/celebration_variant.dart';
import 'package:lotti/features/design_system/components/celebration/completion_burst.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/lists/design_system_swipe_actions.dart';
import 'package:lotti/features/design_system/components/motion/size_fade_collapse.dart';
import 'package:lotti/features/design_system/components/motion/strikethrough_wipe.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_chat_approval_caption.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_inline_field.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_item_row.dart';
import 'package:lotti/features/tasks/ui/checklists/consts.dart';
import 'package:lotti/features/tasks/ui/checklists/drag_utils.dart';
import 'package:lotti/widgets/celebration/celebration_preferences_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart' show makeTestChecklistApproval;

// ---------------------------------------------------------------------------
// Test data
// ---------------------------------------------------------------------------

final _meta = Metadata(
  id: 'item-1',
  createdAt: DateTime(2025),
  updatedAt: DateTime(2025),
  dateFrom: DateTime(2025),
  dateTo: DateTime(2025),
);

ChecklistItem _makeItem({
  String title = 'Do the thing',
  bool isChecked = false,
  bool isArchived = false,
}) => ChecklistItem(
  meta: _meta,
  data: ChecklistItemData(
    title: title,
    isChecked: isChecked,
    isArchived: isArchived,
    linkedChecklists: const ['checklist-1'],
  ),
);

// ---------------------------------------------------------------------------
// Fake controllers (extend real classes — required for overrideWith)
// ---------------------------------------------------------------------------

class FakeChecklistItemController extends ChecklistItemController {
  new(ChecklistItem? item)
    : _item = item,
      super(const (id: 'fake', taskId: null));

  ChecklistItem? _item;
  bool archiveCalled = false;
  bool unarchiveCalled = false;
  bool? checkedValue;
  String? updatedTitle;

  @override
  Future<ChecklistItem?> build() async => _item;

  @override
  void archive() {
    archiveCalled = true;
    if (_item == null) return;
    _item = _item!.copyWith(data: _item!.data.copyWith(isArchived: true));
    state = AsyncData(_item);
  }

  @override
  void unarchive() {
    unarchiveCalled = true;
    if (_item == null) return;
    _item = _item!.copyWith(data: _item!.data.copyWith(isArchived: false));
    state = AsyncData(_item);
  }

  @override
  Future<bool> updateChecked({required bool checked}) async {
    checkedValue = checked;
    if (_item == null) return false;
    _item = _item!.copyWith(data: _item!.data.copyWith(isChecked: checked));
    state = AsyncData(_item);
    return true;
  }

  @override
  void updateTitle(String? title) {
    updatedTitle = title;
    if (_item == null || title == null) return;
    _item = _item!.copyWith(data: _item!.data.copyWith(title: title));
    state = AsyncData(_item);
  }
}

/// Shared state holder for [FakeChecklistController] instances.
class ChecklistControllerCallTracker {
  /// The key `beginItemDeletion` hands back; `null` models a deletion that
  /// could not be recorded.
  String? deletionKey = 'deletion-key';
  String? deletionBegunForItemId;
  Duration? deletionUndoWindow;

  /// How many deletions were begun, and an optional gate that holds the
  /// write open, so a test can swipe again while one is pending.
  int deletionBegins = 0;
  Completer<void>? deletionGate;

  /// Thrown by `beginItemDeletion` when set: a failed write.
  Error? deletionError;
  ({String key, String itemId})? undoneDeletion;
  Object? droppedLocalData;
  int? droppedTargetIndex;
  String? droppedTargetItemId;
}

class FakeChecklistController extends ChecklistController {
  new([this._tracker]) : super(const (id: 'fake', taskId: null));

  final ChecklistControllerCallTracker? _tracker;

  @override
  Future<Checklist?> build() async => null;

  @override
  Future<String?> beginItemDeletion(
    String checklistItemId, {
    required Duration undoWindow,
  }) async {
    _tracker
      ?..deletionBegunForItemId = checklistItemId
      ..deletionUndoWindow = undoWindow
      ..deletionBegins += 1;
    await _tracker?.deletionGate?.future;
    if (_tracker?.deletionError case final error?) throw error;
    return _tracker?.deletionKey;
  }

  @override
  Future<void> undoItemDeletion({
    required String key,
    required String checklistItemId,
  }) async {
    _tracker?.undoneDeletion = (key: key, itemId: checklistItemId);
  }

  @override
  Future<void> dropChecklistItem(
    Object? localData, {
    String? categoryId,
    int? targetIndex,
    String? targetItemId,
  }) async {
    _tracker
      ?..droppedLocalData = localData
      ..droppedTargetIndex = targetIndex
      ..droppedTargetItemId = targetItemId;
  }
}

class FakeChecklistCompletionService extends ChecklistCompletionService {
  new([this._suggestions = const []]);

  final List<ChecklistCompletionSuggestion> _suggestions;
  String? clearedItemId;

  @override
  FutureOr<List<ChecklistCompletionSuggestion>> build() async => _suggestions;

  @override
  void clearSuggestion(String itemId) {
    clearedItemId = itemId;
  }

  /// Expose the Notifier's [state] setter so tests can push new data.
  void setSuggestions(List<ChecklistCompletionSuggestion> suggestions) {
    state = AsyncData(suggestions);
  }
}

// ---------------------------------------------------------------------------
// Widget pump helpers
// ---------------------------------------------------------------------------

/// Controller whose async build throws, to exercise the row's error branch.
class _ErrorChecklistItemController extends ChecklistItemController {
  new() : super(const (id: 'fake', taskId: null));

  @override
  Future<ChecklistItem?> build() async => throw Exception('load failed');
}

Future<void> _pump(
  WidgetTester tester, {
  ChecklistItem? item,
  ChecklistSection? section,
  List<ChecklistCompletionSuggestion> suggestions = const [],
}) async {
  final testItem = item ?? _makeItem();

  await tester.pumpWidget(
    ProviderScope(
      overrides: withServiceOverrides([
        checklistItemControllerProvider((
          id: 'item-1',
          taskId: 'task-1',
        )).overrideWith(() => FakeChecklistItemController(testItem)),
        checklistControllerProvider((
          id: 'checklist-1',
          taskId: 'task-1',
        )).overrideWith(FakeChecklistController.new),
        checklistCompletionServiceProvider.overrideWith(
          () => FakeChecklistCompletionService(suggestions),
        ),
      ]),
      child: makeTestableWidgetWithScaffold(
        ChecklistItemRow(
          itemId: 'item-1',
          checklistId: 'checklist-1',
          taskId: 'task-1',
          index: 0,
          section: section,
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Pump variant that returns the injected fake controllers for assertions.
Future<
  ({
    FakeChecklistItemController itemController,
    ChecklistControllerCallTracker checklistTracker,
    FakeChecklistCompletionService completionService,
  })
>
_pumpWithControllers(
  WidgetTester tester, {
  ChecklistItem? item,
  ChecklistSection? section,
  List<ChecklistCompletionSuggestion> suggestions = const [],
  List<Override> extraOverrides = const [],
}) async {
  final testItem = item ?? _makeItem();
  final itemCtrl = FakeChecklistItemController(testItem);
  final tracker = ChecklistControllerCallTracker();
  final completionSvc = FakeChecklistCompletionService(suggestions);

  await tester.pumpWidget(
    ProviderScope(
      overrides: withServiceOverrides([
        checklistItemControllerProvider((
          id: 'item-1',
          taskId: 'task-1',
        )).overrideWith(() => itemCtrl),
        checklistControllerProvider.overrideWith2(
          (_) => FakeChecklistController(tracker),
        ),
        checklistCompletionServiceProvider.overrideWith(
          () => completionSvc,
        ),
        ...extraOverrides,
      ]),
      child: makeTestableWidgetWithScaffold(
        AppCommandHost(
          handlers: const {},
          platform: TargetPlatform.linux,
          child: ChecklistItemRow(
            itemId: 'item-1',
            checklistId: 'checklist-1',
            taskId: 'task-1',
            index: 0,
            section: section,
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  return (
    itemController: itemCtrl,
    checklistTracker: tracker,
    completionService: completionSvc,
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('ChecklistItemRow', () {
    setUpAll(setUpTestGetIt);
    setUpAll(loadAppFonts);

    tearDownAll(() async {
      await tearDownTestGetIt();
    });

    // ── Rendering ──────────────────────────────────────────────────────────

    testWidgets('renders title and checkbox', (tester) async {
      await _pump(tester, item: _makeItem(title: 'Buy milk'));

      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.byType(DesignSystemCheckbox), findsOneWidget);
    });

    group('chat approval caption', () {
      final approval = makeTestChecklistApproval();
      final approved = _makeItem(isChecked: true).copyWith(
        data: _makeItem(isChecked: true).data.copyWith(
          checkedAt: approval.approvedAt,
          approvalHistory: [approval],
        ),
      );

      testWidgets('credits a chat-approved check to the user', (tester) async {
        await _pump(tester, item: approved);
        expect(find.byType(ChecklistChatApprovalCaption), findsOneWidget);
        expect(
          find.textContaining('Approved by you in chat', findRichText: true),
          findsOneWidget,
        );
      });

      testWidgets('is absent for a directly changed item', (tester) async {
        await _pump(tester, item: _makeItem(isChecked: true));
        expect(find.byType(ChecklistChatApprovalCaption), findsNothing);
      });

      testWidgets('a direct toggle since the approval removes it', (
        tester,
      ) async {
        final controls = await _pumpWithControllers(tester, item: approved);
        await tester.tap(find.byType(DesignSystemCheckbox));
        await tester.pump();
        expect(controls.itemController.checkedValue, isFalse);
        expect(find.byType(ChecklistChatApprovalCaption), findsNothing);
      });

      testWidgets('gives way to the title editor', (tester) async {
        await _pump(tester, item: approved);
        // The strike-through draws the title twice; either copy opens it.
        await tester.tap(find.text('Do the thing').first);
        await tester.pump();
        expect(find.byType(ChecklistInlineField), findsOneWidget);
        expect(find.byType(ChecklistChatApprovalCaption), findsNothing);
      });
    });

    testWidgets('the checkbox is centred on a title that wraps', (
      tester,
    ) async {
      setTestSurfaceSize(tester, const Size(390, 844));
      final title = List.filled(30, 'penguin').join(' ');
      await _pump(tester, item: _makeItem(title: title));

      final words = tester.getRect(find.byType(StrikethroughWipe));
      final checkbox = tester.getRect(find.byType(DesignSystemCheckbox));
      expect(words.height, greaterThan(checkbox.height * 1.5));
      expect(checkbox.center.dy, moreOrLessEquals(words.center.dy));
    });

    testWidgets('unchecked item shows unchecked Checkbox', (tester) async {
      await _pump(tester, item: _makeItem());

      final checkbox = tester.widget<DesignSystemCheckbox>(
        find.byType(DesignSystemCheckbox),
      );
      expect(checkbox.value, isFalse);
    });

    testWidgets('surfaces an ErrorWidget when the item fails to load', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            checklistItemControllerProvider((
              id: 'item-1',
              taskId: 'task-1',
            )).overrideWith(_ErrorChecklistItemController.new),
            checklistControllerProvider((
              id: 'checklist-1',
              taskId: 'task-1',
            )).overrideWith(FakeChecklistController.new),
            checklistCompletionServiceProvider.overrideWith(
              FakeChecklistCompletionService.new,
            ),
          ]),
          child: makeTestableWidgetWithScaffold(
            const ChecklistItemRow(
              itemId: 'item-1',
              checklistId: 'checklist-1',
              taskId: 'task-1',
              index: 0,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(ErrorWidget), findsOneWidget);
    });

    testWidgets('checked item shows checked Checkbox', (tester) async {
      await _pump(tester, item: _makeItem(isChecked: true));

      final checkbox = tester.widget<DesignSystemCheckbox>(
        find.byType(DesignSystemCheckbox),
      );
      expect(checkbox.value, isTrue);
    });

    testWidgets('checked item shows strikethrough text style', (tester) async {
      await _pump(tester, item: _makeItem(title: 'Done item', isChecked: true));
      // The title is rendered by StrikethroughWipe as two glyph-aligned layers
      // (an un-struck base and a struck overlay). A checked item reveals the
      // struck layer, so a lineThrough decoration is present among them.
      final decorations = tester
          .widgetList<Text>(find.text('Done item'))
          .map((t) => t.style?.decoration)
          .toList();
      expect(decorations, contains(TextDecoration.lineThrough));
    });

    testWidgets('unchecked item does not show strikethrough', (tester) async {
      await _pump(tester, item: _makeItem(title: 'Open item'));

      final textWidget = tester.widget<Text>(find.text('Open item'));
      expect(textWidget.style?.decoration, isNot(TextDecoration.lineThrough));
    });

    testWidgets(
      'row expands beyond minimum height for multi-line text',
      (tester) async {
        final longTitle = List.generate(5, (i) => 'Line $i').join('\n');
        await _pump(tester, item: _makeItem(title: longTitle));

        // The row should grow taller than the 44px minimum to fit
        // multi-line content without clipping.
        final rowBox = tester.renderObject<RenderBox>(
          find.byType(ChecklistItemRow),
        );
        expect(rowBox.size.height, greaterThan(44));
      },
    );

    testWidgets(
      'inline editor expands beyond minimum height for multi-line text',
      (tester) async {
        final longTitle = List.generate(5, (i) => 'Line $i').join('\n');
        await _pump(tester, item: _makeItem(title: longTitle));

        // Enter edit mode.
        await tester.tap(find.byType(StrikethroughWipe));
        await tester.pump();

        final rowBox = tester.renderObject<RenderBox>(
          find.byType(ChecklistItemRow),
        );
        expect(rowBox.size.height, greaterThan(44));
      },
    );

    // ── Edit mode ──────────────────────────────────────────────────────────

    testWidgets('tapping the title text enters edit mode', (tester) async {
      await _pump(tester, item: _makeItem(title: 'Just text'));

      await tester.tap(find.text('Just text'));
      await tester.pump();

      expect(find.byType(ChecklistInlineField), findsOneWidget);
    });

    testWidgets('tapping the title does not toggle the item', (tester) async {
      // The two gestures live on the same row and must stay separate: opening
      // the editor must never silently check an item off.
      final ctrls = await _pumpWithControllers(
        tester,
        item: _makeItem(title: 'Just text'),
      );

      await tester.tap(find.text('Just text'));
      await tester.pump();

      expect(ctrls.itemController.checkedValue, isNull);
    });

    testWidgets('edit mode calls updateTitle on save', (tester) async {
      final ctrls = await _pumpWithControllers(
        tester,
        item: _makeItem(title: 'Old title'),
      );

      await tester.tap(find.byType(StrikethroughWipe));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'New title');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(ctrls.itemController.updatedTitle, 'New title');
      expect(find.byType(ChecklistInlineField), findsNothing);
      expect(find.text('New title'), findsOneWidget);
    });

    testWidgets('Escape leaves the words as they were', (tester) async {
      final ctrls = await _pumpWithControllers(
        tester,
        item: _makeItem(title: 'Old title'),
      );
      await tester.tap(find.text('Old title'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Changed');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(ctrls.itemController.updatedTitle, isNull);
      expect(find.byType(ChecklistInlineField), findsNothing);
      expect(find.text('Old title'), findsOneWidget);
    });

    testWidgets('a row being typed in neither swipes nor drags', (
      tester,
    ) async {
      await _pump(tester, item: _makeItem(title: 'Old title'));
      final draggable = find.byWidgetPredicate(
        (widget) => widget is Draggable<ChecklistItemDragData>,
      );
      expect(find.byType(Dismissible), findsOneWidget);
      expect(draggable, findsWidgets);

      await tester.tap(find.text('Old title'));
      await tester.pump();

      expect(find.byType(Dismissible), findsNothing);
      expect(draggable, findsNothing);
    });

    // ── Null item ──────────────────────────────────────────────────────────

    testWidgets('returns SizedBox.shrink for null item', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: withServiceOverrides([
            checklistItemControllerProvider((
              id: 'item-1',
              taskId: 'task-1',
            )).overrideWith(() => FakeChecklistItemController(null)),
            checklistControllerProvider((
              id: 'checklist-1',
              taskId: 'task-1',
            )).overrideWith(FakeChecklistController.new),
            checklistCompletionServiceProvider.overrideWith(
              FakeChecklistCompletionService.new,
            ),
          ]),
          child: makeTestableWidgetWithScaffold(
            const ChecklistItemRow(
              itemId: 'item-1',
              checklistId: 'checklist-1',
              taskId: 'task-1',
              index: 0,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(DesignSystemCheckbox), findsNothing);
    });

    // ── Checkbox interaction ───────────────────────────────────────────────

    testWidgets('tapping checkbox calls updateChecked', (tester) async {
      final ctrls = await _pumpWithControllers(tester);
      await tester.pump();

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();

      expect(ctrls.itemController.checkedValue, isTrue);
    });

    testWidgets(
      'tapping the enlarged tap target off the checkbox also toggles it',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        await tester.pump();

        // The 20x20 checkbox is centred in a 44x44 InkWell. Tap the ring
        // around the box (outside the central Checkbox) to exercise the
        // enlarged motor-friendly hit target rather than the box itself.
        final inkWell = find
            .ancestor(
              of: find.byType(DesignSystemCheckbox),
              matching: find.byType(InkWell),
            )
            .first;
        // The enlarged target lights up on hover/press so it is visible, not
        // just promised.
        expect(
          tester.widget<InkWell>(inkWell).hoverColor,
          isNotNull,
          reason: 'the 44px tap target highlights on hover',
        );
        final rect = tester.getRect(inkWell);
        await tester.tapAt(Offset(rect.left + 3, rect.center.dy));
        await tester.pump();

        expect(ctrls.itemController.checkedValue, isTrue);
      },
    );

    testWidgets('checking an item fires a light haptic and pops the checkbox', (
      tester,
    ) async {
      final haptics = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String? ?? '');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final popFinder = find.ancestor(
        of: find.byType(DesignSystemCheckbox),
        matching: find.byType(ScaleTransition),
      );

      await _pumpWithControllers(tester);
      await tester.pump();

      double popScale() =>
          tester.widget<ScaleTransition>(popFinder).scale.value;

      // At rest the checkbox sits at its natural scale.
      expect(popScale(), moreOrLessEquals(1, epsilon: 0.001));

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();

      // A light-impact haptic fired on the not-checked → checked edge.
      expect(haptics, contains('HapticFeedbackType.lightImpact'));

      // The check "pop" is mid-flight: the checkbox has scaled past rest.
      await tester.pump(const Duration(milliseconds: 150));
      expect(popScale(), greaterThan(1.05));

      // …and settles back to its natural scale.
      await tester.pumpAndSettle();
      expect(popScale(), moreOrLessEquals(1, epsilon: 0.01));
    });

    testWidgets('checking an item fires a spark burst at the checkbox', (
      tester,
    ) async {
      await _pumpWithControllers(tester);
      await tester.pump();

      // No celebration at rest.
      expect(find.byType(CompletionBurst), findsNothing);

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump(); // process the check → schedule the overlay burst
      // The burst spawns into the app overlay a frame later and runs its own
      // ~850ms timeline; pump into its spark window (0.12–0.96 of it).
      await tester.pump(
        const Duration(milliseconds: 100),
      ); // build + start burst
      await tester.pump(
        const Duration(milliseconds: 300),
      ); // advance into window
      expect(find.byType(CompletionBurst), findsOneWidget);

      await tester.pumpAndSettle();
      // The burst clears once the timeline completes.
      expect(find.byType(CompletionBurst), findsNothing);
    });

    testWidgets(
      'an external check-off (accepted AI proposal / sync) also fires the burst',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        await tester.pump();
        expect(find.byType(CompletionBurst), findsNothing);

        // No tap on the checkbox: the item becomes checked from outside — an
        // accepted AI "check off" proposal (or a sync) updating the controller.
        // The data listener celebrates it just like a direct tap would.
        ctrls.itemController.updateChecked(checked: true).ignore();
        await tester.pump(); // listener fires → schedule the overlay burst
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(CompletionBurst), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(CompletionBurst), findsNothing);
      },
    );

    testWidgets(
      'an external check-off on a row scrolled out of view spawns no burst',
      (tester) async {
        final itemCtrl = FakeChecklistItemController(_makeItem());
        final tracker = ChecklistControllerCallTracker();
        final completionSvc = FakeChecklistCompletionService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              checklistItemControllerProvider((
                id: 'item-1',
                taskId: 'task-1',
              )).overrideWith(() => itemCtrl),
              checklistControllerProvider.overrideWith2(
                (_) => FakeChecklistController(tracker),
              ),
              checklistCompletionServiceProvider.overrideWith(
                () => completionSvc,
              ),
            ]),
            // A tall spacer pushes the row far below the visible viewport, but
            // a SingleChildScrollView still builds it (so its data listener
            // runs) — the burst must be suppressed by the on-screen check.
            child: makeTestableWidgetWithScaffold(
              const SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 2000),
                    ChecklistItemRow(
                      itemId: 'item-1',
                      checklistId: 'checklist-1',
                      taskId: 'task-1',
                      index: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        // The row is built but sits well below the ~800px test viewport.
        expect(
          tester.getRect(find.byType(DesignSystemCheckbox)).top,
          greaterThan(800),
        );
        expect(find.byType(CompletionBurst), findsNothing);

        itemCtrl.updateChecked(checked: true).ignore();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 300));
        // Off-screen checkbox → no sparks erupting over unrelated content.
        expect(find.byType(CompletionBurst), findsNothing);

        await tester.pumpAndSettle();
      },
    );

    testWidgets('no spark burst when checklist celebrations are off', (
      tester,
    ) async {
      await _pumpWithControllers(
        tester,
        extraOverrides: [
          celebrationPreferencesProvider.overrideWithValue(
            const CelebrationPreferences.allEnabled().copyWith(
              checklistItems: false,
            ),
          ),
        ],
      );
      await tester.pump();

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      // The item still checks (the controller was called) but no sparks fly.
      expect(find.byType(CompletionBurst), findsNothing);

      await tester.pumpAndSettle();
    });

    testWidgets('no spark burst when the master switch is off (checklist on)', (
      tester,
    ) async {
      await _pumpWithControllers(
        tester,
        extraOverrides: [
          celebrationPreferencesProvider.overrideWithValue(
            const CelebrationPreferences.allEnabled().copyWith(enabled: false),
          ),
        ],
      );
      await tester.pump();

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CompletionBurst), findsNothing);

      await tester.pumpAndSettle();
    });

    testWidgets('flows the selected variant into the spark burst', (
      tester,
    ) async {
      await _pumpWithControllers(
        tester,
        extraOverrides: [
          celebrationPreferencesProvider.overrideWithValue(
            const CelebrationPreferences.allEnabled().copyWith(
              checklistItemsSelection: const FixedSelection(
                CelebrationVariant.embers,
              ),
            ),
          ),
        ],
      );
      await tester.pump();

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));

      final burst = tester.widget<CompletionBurst>(
        find.byType(CompletionBurst),
      );
      expect(burst.params?.variant, CelebrationVariant.embers);

      await tester.pumpAndSettle();
    });

    testWidgets('"combine two" layers a distinct second variant', (
      tester,
    ) async {
      await _pumpWithControllers(
        tester,
        extraOverrides: [
          celebrationPreferencesProvider.overrideWithValue(
            const CelebrationPreferences.allEnabled().copyWith(
              checklistItemsSelection: CelebrationSelection.combine,
            ),
          ),
        ],
      );
      await tester.pump();

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));

      final burst = tester.widget<CompletionBurst>(
        find.byType(CompletionBurst),
      );
      expect(burst.params, isNotNull);
      expect(burst.secondParams, isNotNull);
      expect(burst.secondParams!.variant, isNot(burst.params!.variant));

      await tester.pumpAndSettle();
    });

    testWidgets('tap haptic honours the independent haptics switch', (
      tester,
    ) async {
      final haptics = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String? ?? '');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      // Haptics off: visuals can still play, but the tap must not buzz.
      await _pumpWithControllers(
        tester,
        extraOverrides: [
          celebrationPreferencesProvider.overrideWithValue(
            const CelebrationPreferences.allEnabled().copyWith(haptics: false),
          ),
        ],
      );
      await tester.pump();

      await tester.tap(find.byType(DesignSystemCheckbox));
      await tester.pump();
      expect(haptics, isEmpty);

      await tester.pumpAndSettle();
    });

    testWidgets('checkbox is disabled when item is archived', (tester) async {
      await _pump(tester, item: _makeItem(isArchived: true));

      final checkbox = tester.widget<DesignSystemCheckbox>(
        find.byType(DesignSystemCheckbox),
      );
      expect(checkbox.onChanged, isNull);
    });

    // ── Swipe to archive ───────────────────────────────────────────────────

    testWidgets('each swipe band names what letting go will do', (
      tester,
    ) async {
      await _pumpWithControllers(tester);
      await tester.pump();
      final swipe = tester.widget<DesignSystemSwipeActions>(
        find.byType(DesignSystemSwipeActions),
      );
      expect(swipe.startToEnd!.label, 'Archive');
      expect(swipe.endToStart!.label, 'Delete');
    });

    testWidgets('an archived item swipes to restore', (tester) async {
      await _pumpWithControllers(tester, item: _makeItem(isArchived: true));
      await tester.pump();
      final swipe = tester.widget<DesignSystemSwipeActions>(
        find.byType(DesignSystemSwipeActions),
      );
      expect(swipe.startToEnd!.label, 'Restore');
    });

    testWidgets('swipe right archives item and shows snackbar', (
      tester,
    ) async {
      final ctrls = await _pumpWithControllers(tester);
      await tester.pump();

      // Swipe right (startToEnd)
      await tester.drag(
        find.byType(Dismissible),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();

      expect(ctrls.itemController.archiveCalled, isTrue);
      expect(find.text('Item archived'), findsOneWidget);
    });

    testWidgets('swipe right on archived item calls unarchive', (
      tester,
    ) async {
      final ctrls = await _pumpWithControllers(
        tester,
        item: _makeItem(isArchived: true),
      );
      await tester.pump();

      await tester.drag(
        find.byType(Dismissible),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();

      expect(ctrls.itemController.unarchiveCalled, isTrue);
    });

    // ── Swipe to delete ────────────────────────────────────────────────────

    /// Swipes the row away to the left and lets the dismiss animation run,
    /// staying well inside the undo window.
    Future<void> swipeToDelete(WidgetTester tester) async {
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      // Frame by frame: the slide-out, then the resize, then onDismissed.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    testWidgets(
      'swipe left begins the deletion with the undo window, and leaves '
      'timing and completing it to the repository',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        final tracker = ctrls.checklistTracker;
        await tester.pump();

        await swipeToDelete(tester);

        expect(tracker.deletionBegunForItemId, 'item-1');
        // The repository deletes the item when this window closes — the row
        // leaves the screen with the item, so it cannot time it.
        expect(tracker.deletionUndoWindow, kChecklistDeleteDuration);
        expect(find.text('Item deleted'), findsOneWidget);

        // The row starts no timer of its own: nothing is pending past the
        // window, and the deletion is never undone.
        await tester.pump(kChecklistDeleteDuration * 2);
        expect(tracker.undoneDeletion, isNull);
      },
    );

    testWidgets(
      'a second swipe while the first deletion is pending starts nothing',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        final gate = Completer<void>();
        final tracker = ctrls.checklistTracker..deletionGate = gate;
        await tester.pump();

        await swipeToDelete(tester);
        // The delete band is gone while the first deletion is pending.
        expect(
          tester
              .widget<DesignSystemSwipeActions>(
                find.byType(DesignSystemSwipeActions),
              )
              .endToStart,
          isNull,
        );
        await swipeToDelete(tester);
        expect(tracker.deletionBegins, 1);

        gate.complete();
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.text('Item deleted'), findsOneWidget);
      },
    );

    testWidgets(
      'a deletion that failed to start leaves the row deletable again',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        final tracker = ctrls.checklistTracker
          ..deletionError = StateError('write failed');
        await tester.pump();

        // The failure is rethrown to the zone, not swallowed: the test zone
        // records it, and this guard collects it.
        final errors = <Object>[];
        await runZonedGuarded(
          () => swipeToDelete(tester),
          (error, _) => errors.add(error),
        );
        await tester.pump();
        expect(errors.whereType<StateError>(), isNotEmpty);

        tracker.deletionError = null;
        await swipeToDelete(tester);
        expect(tracker.deletionBegins, 2);
        expect(find.text('Item deleted'), findsOneWidget);
      },
    );

    testWidgets(
      'swipe left schedules nothing when the deletion was not recorded',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        final tracker = ctrls.checklistTracker..deletionKey = null;
        await tester.pump();

        await swipeToDelete(tester);
        await tester.pump(kChecklistDeleteDuration * 2);

        expect(tracker.deletionBegunForItemId, 'item-1');
        // No toast, so nothing to undo.
        expect(find.text('Item deleted'), findsNothing);
        expect(find.text('Undo'), findsNothing);
        expect(tracker.undoneDeletion, isNull);
      },
    );

    testWidgets(
      'checking item with active suggestion clears it',
      (tester) async {
        final ctrls = await _pumpWithControllers(
          tester,
          suggestions: const [
            ChecklistCompletionSuggestion(
              checklistItemId: 'item-1',
              confidence: ChecklistCompletionConfidence.medium,
              reason: 'Looks done',
            ),
          ],
        );
        // Second pump: rebuild after async providers resolved.
        await tester.pump();

        await tester.tap(find.byType(DesignSystemCheckbox));
        await tester.pump();

        expect(ctrls.completionService.clearedItemId, 'item-1');
      },
    );

    // ── Moving between sections ──────────────────────────────────────────────

    group('moving between sections', () {
      testWidgets(
        'an open item leaves shortly after it is checked',
        (tester) async {
          final _ = await _pumpWithControllers(
            tester,
            section: ChecklistSection.open,
          );
          await tester.pump();

          // Verify initially visible (showFirst).
          final crossFadeBefore = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFadeBefore.collapsed, isFalse);

          // Tap checkbox to check the item.
          await tester.tap(find.byType(DesignSystemCheckbox));
          await tester.pump();

          // After the hold timer (1150ms) fires, the row hides. Pump past it.
          await tester.pump(const Duration(milliseconds: 1250));

          final crossFadeAfter = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFadeAfter.collapsed, isTrue);
        },
      );

      testWidgets(
        'a row that changes section shows what belongs there',
        (tester) async {
          ChecklistSection? section = ChecklistSection.open;
          late StateSetter outerSetState;

          final itemCtrl = FakeChecklistItemController(
            _makeItem(isChecked: true),
          );
          final tracker = ChecklistControllerCallTracker();
          final completionSvc = FakeChecklistCompletionService();

          await tester.pumpWidget(
            ProviderScope(
              overrides: withServiceOverrides([
                checklistItemControllerProvider((
                  id: 'item-1',
                  taskId: 'task-1',
                )).overrideWith(() => itemCtrl),
                checklistControllerProvider.overrideWith2(
                  (_) => FakeChecklistController(tracker),
                ),
                checklistCompletionServiceProvider.overrideWith(
                  () => completionSvc,
                ),
              ]),
              child: makeTestableWidgetWithScaffold(
                StatefulBuilder(
                  builder: (context, setState) {
                    outerSetState = setState;
                    return ChecklistItemRow(
                      itemId: 'item-1',
                      checklistId: 'checklist-1',
                      taskId: 'task-1',
                      index: 0,
                      section: section,
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pump();

          // The checked item starts hidden immediately
          // because the ref.listen fires on first data load.
          // Pump to let the timer-based or immediate hide take effect.
          await tester.pump(const Duration(milliseconds: 1100));

          final crossFadeHidden = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFadeHidden.collapsed, isTrue);

          // The same row, now among the done items.
          outerSetState(() => section = ChecklistSection.done);
          await tester.pump();

          expect(
            tester
                .widget<SizeFadeCollapse>(find.byType(SizeFadeCollapse))
                .collapsed,
            isFalse,
          );
        },
      );

      testWidgets(
        'item unchecked restores visibility',
        (tester) async {
          final ctrls = await _pumpWithControllers(
            tester,
            item: _makeItem(isChecked: true),
            section: ChecklistSection.open,
          );
          await tester.pump();

          // The checked item starts and the ref.listen fires, triggering hide.
          await tester.pump(const Duration(milliseconds: 1100));

          final crossFadeHidden = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFadeHidden.collapsed, isTrue);

          // Uncheck the item.
          // The checkbox is inside the collapsed SizeFadeCollapse,
          // so we call the controller directly.
          ctrls.itemController.updateChecked(checked: false).ignore();
          await tester.pump();

          final crossFadeVisible = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFadeVisible.collapsed, isFalse);
        },
      );

      testWidgets(
        'synchronous first-frame hides pre-checked item via post-frame callback',
        (tester) async {
          // Exercises the synchronous first-frame fix (lines 218-229):
          // when the provider already has data before the first build,
          // ref.listen hasn't fired yet, so the build method checks
          // _receivedInitialData and schedules a post-frame callback.
          final itemCtrl = FakeChecklistItemController(
            _makeItem(isChecked: true),
          );

          // Pre-resolve the provider so it has data before the widget
          // mounts. A ProviderContainer reads the provider eagerly.
          final container = ProviderContainer(
            overrides: withServiceOverrides([
              checklistItemControllerProvider((
                id: 'item-1',
                taskId: 'task-1',
              )).overrideWith(() => itemCtrl),
              checklistControllerProvider.overrideWith2(
                (_) => FakeChecklistController(),
              ),
              checklistCompletionServiceProvider.overrideWith(
                FakeChecklistCompletionService.new,
              ),
            ]),
          );
          // Force the provider to resolve before the widget tree mounts.
          await container.read(
            checklistItemControllerProvider((
              id: 'item-1',
              taskId: 'task-1',
            )).future,
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: makeTestableWidgetWithScaffold(
                const ChecklistItemRow(
                  itemId: 'item-1',
                  checklistId: 'checklist-1',
                  taskId: 'task-1',
                  index: 0,
                  section: ChecklistSection.open,
                ),
              ),
            ),
          );
          // First build — the post-frame callback is scheduled.
          await tester.pump();
          // Second pump — the callback fires and sets _showRow = false.
          await tester.pump();

          final crossFade = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFade.collapsed, isTrue);

          container.dispose();
        },
      );
    });

    // ── Done section ──────────────────────────────

    group('done section', () {
      testWidgets(
        'unchecked item is hidden immediately among the done items',
        (tester) async {
          // Unchecked item with done section → should be hidden.
          await _pump(tester, section: ChecklistSection.done);
          await tester.pump();

          final crossFade = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFade.collapsed, isTrue);
        },
      );

      testWidgets(
        'checked item remains visible among the done items',
        (tester) async {
          await _pump(
            tester,
            item: _makeItem(isChecked: true),
            section: ChecklistSection.done,
          );
          await tester.pump();

          final crossFade = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFade.collapsed, isFalse);
        },
      );

      testWidgets(
        'archived item remains visible among the done items',
        (tester) async {
          await _pump(
            tester,
            item: _makeItem(isArchived: true),
            section: ChecklistSection.done,
          );
          await tester.pump();

          final crossFade = tester.widget<SizeFadeCollapse>(
            find.byType(SizeFadeCollapse),
          );
          expect(crossFade.collapsed, isFalse);
        },
      );
    });

    testWidgets('an item on its own always shows', (tester) async {
      await _pump(tester, item: _makeItem(isChecked: true));
      await tester.pump(const Duration(milliseconds: 1250));
      expect(
        tester
            .widget<SizeFadeCollapse>(find.byType(SizeFadeCollapse))
            .collapsed,
        isFalse,
      );
    });

    testWidgets('a done item appears below only once its open row leaves', (
      tester,
    ) async {
      final ctrls = await _pumpWithControllers(
        tester,
        section: ChecklistSection.done,
      );
      await tester.pump();
      SizeFadeCollapse collapse() =>
          tester.widget<SizeFadeCollapse>(find.byType(SizeFadeCollapse));
      expect(collapse().collapsed, isTrue);

      ctrls.itemController.updateChecked(checked: true).ignore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(collapse().collapsed, isTrue);

      await tester.pump(checklistCompletionAnimationDuration);
      expect(collapse().collapsed, isFalse);
    });

    testWidgets('a title corrected during the hold changes nothing about it', (
      tester,
    ) async {
      final ctrls = await _pumpWithControllers(
        tester,
        section: ChecklistSection.open,
      );
      await tester.pump();
      ctrls.itemController.updateChecked(checked: true).ignore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      ctrls.itemController.updateTitle('Do the right thing');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      SizeFadeCollapse collapse() =>
          tester.widget<SizeFadeCollapse>(find.byType(SizeFadeCollapse));
      expect(collapse().collapsed, isFalse);
      await tester.pump(const Duration(milliseconds: 200));
      expect(collapse().collapsed, isTrue);
    });

    // ── Suggestion animation ────────────────────────────────────────────

    group('suggestion animation', () {
      testWidgets(
        'suggestion present wraps content in Stack with Positioned bar',
        (tester) async {
          await _pumpWithControllers(
            tester,
            suggestions: [
              const ChecklistCompletionSuggestion(
                checklistItemId: 'item-1',
                confidence: ChecklistCompletionConfidence.high,
                reason: 'Looks done',
              ),
            ],
          );
          // Extra pump so the completion-service async provider resolves.
          await tester.pump();

          // When a suggestion is present, the row content is wrapped in a
          // Stack. Verify the suggestion bar container (8px wide with
          // BoxDecoration) exists.
          final barFinder = find.descendant(
            of: find.byType(GestureDetector),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  w.constraints?.maxWidth == 8,
            ),
          );
          expect(barFinder, findsOneWidget);
        },
      );

      testWidgets(
        'no suggestion means no suggestion bar container',
        (tester) async {
          await _pumpWithControllers(tester);
          await tester.pump();

          // Without suggestion, no 8px bar container.
          final barFinder = find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                w.constraints?.maxWidth == 8,
          );
          expect(barFinder, findsNothing);
        },
      );
    });

    // ── Suggestion dialog ───────────────────────────────────────────────

    group('suggestion dialog', () {
      const testSuggestion = ChecklistCompletionSuggestion(
        checklistItemId: 'item-1',
        confidence: ChecklistCompletionConfidence.high,
        reason: 'Journal mentions completion',
      );

      Future<void> openSuggestionDialog(WidgetTester tester) async {
        // The suggestion bar is a Container with width: 8 and a BoxDecoration,
        // inside a GestureDetector within a Positioned. The Container
        // constructor stores width as BoxConstraints.tightFor internally.
        final barFinder = find.descendant(
          of: find.byType(GestureDetector),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                w.constraints?.maxWidth == 8,
          ),
        );
        expect(barFinder, findsOneWidget);
        await tester.tap(barFinder);
        // Use pump (not pumpAndSettle) because the suggestion animation
        // repeats forever and would cause pumpAndSettle to time out.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }

      testWidgets(
        'tapping suggestion bar opens dialog with correct content',
        (tester) async {
          await _pumpWithControllers(
            tester,
            suggestions: [testSuggestion],
          );
          await tester.pump();

          await openSuggestionDialog(tester);

          expect(find.byType(DesignSystemModalActionBar), findsOneWidget);
          expect(find.text('AI Suggestion'), findsOneWidget);
          expect(find.text('Journal mentions completion'), findsOneWidget);
          expect(find.text('Confidence: high'), findsOneWidget);
          expect(find.byIcon(LottiIcons.insights), findsOneWidget);
        },
      );

      testWidgets(
        'Cancel button in dialog clears suggestion',
        (tester) async {
          final ctrls = await _pumpWithControllers(
            tester,
            suggestions: [testSuggestion],
          );
          await tester.pump();

          await openSuggestionDialog(tester);

          await tester.tap(find.text('Cancel'));
          await tester.pump();

          expect(ctrls.completionService.clearedItemId, 'item-1');
        },
      );

      testWidgets(
        'Mark Complete button checks item and clears suggestion',
        (tester) async {
          final ctrls = await _pumpWithControllers(
            tester,
            suggestions: [testSuggestion],
          );
          await tester.pump();

          await openSuggestionDialog(tester);

          await tester.tap(find.text('Mark Complete'));
          await tester.pump();

          expect(ctrls.itemController.checkedValue, isTrue);
          expect(ctrls.completionService.clearedItemId, 'item-1');
        },
      );

      testWidgets(
        'low-confidence suggestion shows tertiary color in dialog',
        (tester) async {
          const lowSuggestion = ChecklistCompletionSuggestion(
            checklistItemId: 'item-1',
            confidence: ChecklistCompletionConfidence.low,
            reason: 'Low confidence reason',
          );
          await _pumpWithControllers(tester, suggestions: [lowSuggestion]);
          await tester.pump();

          // Open suggestion dialog.
          final barFinder = find.descendant(
            of: find.byType(GestureDetector),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  w.constraints?.maxWidth == 8,
            ),
          );
          await tester.tap(barFinder);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          // Verify the dialog shows the 'low' confidence label.
          expect(find.text('Confidence: low'), findsOneWidget);
          // Verify the reason text is shown.
          expect(find.text('Low confidence reason'), findsOneWidget);
        },
      );
    });

    // ── Archive undo action ─────────────────────────────────────────────────

    testWidgets(
      'tapping Undo in archive snackbar calls unarchive',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        await tester.pump();

        // Swipe right to archive.
        await tester.drag(find.byType(Dismissible), const Offset(500, 0));
        await tester.pumpAndSettle();

        expect(ctrls.itemController.archiveCalled, isTrue);
        expect(find.text('Item archived'), findsOneWidget);

        // Tap the "Undo" action in the snackbar.
        final undoFinder = find.text('Undo');
        await tester.ensureVisible(undoFinder);
        await tester.tap(undoFinder);
        await tester.pump();

        // unarchive should have been called by the undo action.
        expect(ctrls.itemController.unarchiveCalled, isTrue);
      },
    );

    // ── Delete undo action ──────────────────────────────────────────────────

    testWidgets(
      'tapping Undo in delete snackbar undoes the deletion by its key',
      (tester) async {
        final ctrls = await _pumpWithControllers(tester);
        final tracker = ctrls.checklistTracker;
        await tester.pump();

        await swipeToDelete(tester);

        expect(tracker.deletionBegunForItemId, 'item-1');
        expect(find.text('Item deleted'), findsOneWidget);

        // Tap the "Undo" action in the snackbar.
        final undoFinder = find.text('Undo');
        await tester.ensureVisible(undoFinder);
        await tester.tap(undoFinder);
        await tester.pump();

        expect(tracker.undoneDeletion, (
          key: 'deletion-key',
          itemId: 'item-1',
        ));
        await tester.pump(kChecklistDeleteDuration * 2);
      },
    );

    // ── Suggestion animation stops when suggestion removed ──────────────────

    testWidgets(
      'suggestion animation stops when suggestion is removed',
      (tester) async {
        const suggestion = ChecklistCompletionSuggestion(
          checklistItemId: 'item-1',
          confidence: ChecklistCompletionConfidence.medium,
          reason: 'Looks done',
        );

        final completionSvc = FakeChecklistCompletionService([suggestion]);

        await tester.pumpWidget(
          ProviderScope(
            overrides: withServiceOverrides([
              checklistItemControllerProvider((
                id: 'item-1',
                taskId: 'task-1',
              )).overrideWith(() => FakeChecklistItemController(_makeItem())),
              checklistControllerProvider.overrideWith2(
                (_) => FakeChecklistController(),
              ),
              checklistCompletionServiceProvider.overrideWith(
                () => completionSvc,
              ),
            ]),
            child: makeTestableWidgetWithScaffold(
              const ChecklistItemRow(
                itemId: 'item-1',
                checklistId: 'checklist-1',
                taskId: 'task-1',
                index: 0,
              ),
            ),
          ),
        );
        // Two pumps: resolve async providers, then rebuild with suggestion.
        await tester.pump();
        await tester.pump();

        // Verify the suggestion bar is visible (animation is running).
        final barFinder = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              w.constraints?.maxWidth == 8,
        );
        expect(barFinder, findsOneWidget);

        // Remove the suggestion — this triggers lines 250-252 where the
        // animation controller is stopped and reset.
        completionSvc.setSuggestions([]);
        await tester.pump();
        await tester.pump();

        // The suggestion bar should no longer be visible.
        expect(barFinder, findsNothing);
      },
    );

    // ── First frame of an open item among the done ones ───────────────────────────

    testWidgets(
      'synchronous first-frame hides unchecked item among the done items',
      (tester) async {
        final itemCtrl = FakeChecklistItemController(_makeItem());

        // Pre-resolve the provider so the synchronous build() path is taken.
        final container = ProviderContainer(
          overrides: withServiceOverrides([
            checklistItemControllerProvider((
              id: 'item-1',
              taskId: 'task-1',
            )).overrideWith(() => itemCtrl),
            checklistControllerProvider.overrideWith2(
              (_) => FakeChecklistController(),
            ),
            checklistCompletionServiceProvider.overrideWith(
              FakeChecklistCompletionService.new,
            ),
          ]),
        );
        await container.read(
          checklistItemControllerProvider((
            id: 'item-1',
            taskId: 'task-1',
          )).future,
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: makeTestableWidgetWithScaffold(
              const ChecklistItemRow(
                itemId: 'item-1',
                checklistId: 'checklist-1',
                taskId: 'task-1',
                index: 0,
                section: ChecklistSection.done,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // The unchecked item should be hidden (showSecond = SizedBox.shrink).
        final crossFade = tester.widget<SizeFadeCollapse>(
          find.byType(SizeFadeCollapse),
        );
        expect(crossFade.collapsed, isTrue);

        container.dispose();
      },
    );

    // ── Drag-and-drop wiring ───────────────────────────────────────────
    //
    // The gestures themselves are covered in drag_utils_test; here we take
    // the row's DragTarget and Draggable from the tree and assert on what
    // they forward and carry.
    group('drag-and-drop wiring', () {
      testWidgets(
        'a drop on the row forwards its index and item id to '
        'dropChecklistItem',
        (tester) async {
          final ctrls = await _pumpWithControllers(tester);
          await tester.pump();

          final dragged = checklistItemDragData(
            itemId: 'dragged-item',
            checklistId: 'other-checklist',
          );
          tester
              .widget<DragTarget<ChecklistItemDragData>>(
                find.byType(DragTarget<ChecklistItemDragData>),
              )
              .onAcceptWithDetails!(
            DragTargetDetails(data: dragged, offset: Offset.zero),
          );
          await tester.pump();

          expect(ctrls.checklistTracker.droppedLocalData, dragged);
          expect(ctrls.checklistTracker.droppedTargetIndex, 0);
          expect(ctrls.checklistTracker.droppedTargetItemId, 'item-1');
        },
      );

      testWidgets(
        'the row drags its item id and checklist id, previewed by its title',
        (tester) async {
          await _pumpWithControllers(
            tester,
            item: _makeItem(title: 'Drag me'),
          );
          await tester.pump();

          final draggable = tester.widget<Draggable<ChecklistItemDragData>>(
            // A mouse layer inside a touch layer, both carrying the item.
            find
                .byWidgetPredicate(
                  (widget) => widget is Draggable<ChecklistItemDragData>,
                )
                .first,
          );

          expect(
            draggable.data,
            checklistItemDragData(itemId: 'item-1', checklistId: 'checklist-1'),
          );

          // A long press lifts the row: its title shows a second time, in the
          // preview under the finger.
          final gesture = await tester.startGesture(
            tester.getCenter(find.text('Drag me')),
          );
          await tester.pump(
            kLongPressTimeout + const Duration(milliseconds: 50),
          );
          await gesture.moveBy(const Offset(0, 40));
          await tester.pump();
          expect(find.text('Drag me'), findsNWidgets(2));
          await gesture.up();
          await tester.pump();
        },
      );
    });

    // ── Collapse geometry ───────────────────────────────────────────────

    group('collapse geometry', () {
      /// Checks the item off and advances to the requested fraction of the
      /// collapse, returning the on-screen rects of the whole row and of the
      /// checkbox at that instant. `getRect` reports *transformed* geometry, so
      /// a scaled-down checkbox measures smaller here even though its layout
      /// size is unchanged.
      Future<({Rect row, Rect checkbox})> collapseTo(
        WidgetTester tester,
        double fraction,
      ) async {
        await tester.tap(find.byType(DesignSystemCheckbox));
        await tester.pump();
        // Sit out the hold (and the 320ms check "pop", so the checkbox is back
        // at rest scale) before the collapse starts.
        await tester.pump(
          checklistCompletionAnimationDuration +
              const Duration(milliseconds: 1),
        );
        await tester.pump(checklistCompletionFadeDuration * fraction);
        return (
          row: tester.getRect(find.byType(ChecklistItemRow)),
          checkbox: tester.getRect(find.byType(DesignSystemCheckbox)),
        );
      }

      testWidgets(
        'checkbox shrinks in step with the row instead of staying full size',
        (tester) async {
          await _pumpWithControllers(tester, section: ChecklistSection.open);
          await tester.pump();

          final restRow = tester.getRect(find.byType(ChecklistItemRow));
          final restCheckbox = tester.getRect(
            find.byType(DesignSystemCheckbox),
          );
          expect(restRow.height, greaterThan(0));
          expect(restCheckbox.height, greaterThan(0));

          final mid = await collapseTo(tester, 0.5);

          // The row is genuinely mid-collapse...
          final rowProgress = mid.row.height / restRow.height;
          expect(rowProgress, lessThan(0.9));
          expect(rowProgress, greaterThan(0.1));

          // ...and the checkbox has shrunk along with it rather than holding
          // its full size while the row is cropped out from under it.
          final checkboxProgress = mid.checkbox.height / restCheckbox.height;
          expect(checkboxProgress, closeTo(rowProgress, 0.15));
        },
      );

      testWidgets(
        'checkbox is never cropped by the collapsing row bounds',
        (tester) async {
          await _pumpWithControllers(tester, section: ChecklistSection.open);
          await tester.pump();
          await collapseTo(tester, 0);

          // Walk one continuous collapse frame by frame. At every step the
          // checkbox must stay inside the row's shrinking box — the old
          // implementation left it hanging below, sliced by the clip.
          const step = Duration(milliseconds: 25);
          for (
            var elapsed = step;
            elapsed < checklistCompletionFadeDuration;
            elapsed += step
          ) {
            await tester.pump(step);
            final row = tester.getRect(find.byType(ChecklistItemRow));
            final checkbox = tester.getRect(find.byType(DesignSystemCheckbox));

            expect(
              checkbox.top,
              greaterThanOrEqualTo(row.top - 0.5),
              reason:
                  'checkbox escapes the row top at ${elapsed.inMilliseconds}ms',
            );
            expect(
              checkbox.bottom,
              lessThanOrEqualTo(row.bottom + 0.5),
              reason:
                  'checkbox cropped by the row bottom at ${elapsed.inMilliseconds}ms',
            );
          }
        },
      );

      testWidgets(
        'the row scales as one piece — its box never narrows and the checkbox '
        'keeps its relative place inside it',
        (tester) async {
          await _pumpWithControllers(tester, section: ChecklistSection.open);
          await tester.pump();

          final restRow = tester.getRect(find.byType(ChecklistItemRow));
          final restCheckbox = tester.getRect(
            find.byType(DesignSystemCheckbox),
          );
          final mid = await collapseTo(tester, 0.3);

          // The reserved box keeps its full width and leading edge. The old
          // AnimatedCrossFade collapsed width too, pulling the row in from both
          // sides and sliding its contents ~180px to the right on frame one.
          expect(mid.row.width, closeTo(restRow.width, 0.5));
          expect(mid.row.left, closeTo(restRow.left, 0.5));

          // Everything inside is scaled by the one shared factor, so the
          // checkbox's offset from the leading edge shrinks by exactly the
          // proportion it itself shrank by — the mark of a unified transform
          // rather than a box closing around a fixed-size child.
          final scale = mid.checkbox.width / restCheckbox.width;
          expect(scale, lessThan(0.9));
          expect(
            mid.checkbox.left - mid.row.left,
            closeTo((restCheckbox.left - restRow.left) * scale, 1),
          );
        },
      );

      testWidgets(
        'the whole row fades out as one — checkbox, title '
        'share a single opacity',
        (tester) async {
          await _pumpWithControllers(tester, section: ChecklistSection.open);
          await tester.pump();
          await collapseTo(tester, 0.5);

          // A single FadeTransition above the row content means every child
          // dims together; per-child opacity would show up as more than one.
          final fades = tester
              .widgetList<FadeTransition>(
                find.ancestor(
                  of: find.byType(DesignSystemCheckbox),
                  matching: find.byType(FadeTransition),
                ),
              )
              .map((f) => f.opacity.value)
              .where((v) => v < 1)
              .toList();

          expect(fades, hasLength(1));
          expect(fades.single, greaterThan(0));
          expect(fades.single, lessThan(1));
        },
      );
    });
  });
}
