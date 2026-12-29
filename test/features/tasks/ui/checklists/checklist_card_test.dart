import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/celebration/completion_burst.dart';
import 'package:lotti/features/design_system/components/celebration/completion_glow.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_body.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_sheets.dart';
import 'package:lotti/widgets/celebration/celebration_preferences_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../test_helper.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';

class _Item extends ChecklistItemController {
  new(String id, {required bool isChecked})
    : _item = ChecklistItem(
        meta: Metadata(
          id: id,
          createdAt: DateTime(2025),
          updatedAt: DateTime(2025),
          dateFrom: DateTime(2025),
          dateTo: DateTime(2025),
        ),
        data: ChecklistItemData(
          title: 'Item $id',
          isChecked: isChecked,
          linkedChecklists: const ['cl-1'],
        ),
      ),
      super(const (id: 'fake', taskId: null));

  final ChecklistItem _item;

  @override
  Future<ChecklistItem?> build() async => _item;
}

void main() {
  setUpAll(setUpTestGetIt);
  setUpAll(loadAppFonts);
  tearDownAll(tearDownTestGetIt);

  late List<String> calls;
  setUp(() => calls = []);

  Future<void> pump(
    WidgetTester tester, {
    String title = 'My Checklist',
    Map<String, bool> items = const {},
    int completedCount = 0,
    int? totalCount,
    bool onTaskPage = false,
    ValueNotifier<bool>? isShown,
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: withServiceOverrides([
          for (final MapEntry(key: id, value: isChecked) in items.entries)
            checklistItemControllerProvider((
              id: id,
              taskId: 'task-1',
            )).overrideWith(() => _Item(id, isChecked: isChecked)),
          ...overrides,
        ]),
        child: WidgetTestBench(
          child: SingleChildScrollView(
            child: ValueListenableBuilder(
              valueListenable: isShown ?? ValueNotifier(true),
              builder: (_, isShown, _) => !isShown
                  ? const SizedBox.shrink()
                  : ChecklistCard(
                      id: 'cl-1',
                      taskId: 'task-1',
                      title: title,
                      itemIds: [...items.keys],
                      completedCount: completedCount,
                      totalCount: totalCount ?? items.length,
                      onTitleSave: (title) => calls.add('rename $title'),
                      onCreateItem: (title) => calls.add('create $title'),
                      onReorderItems: (ids) => calls.add('order ${ids.join()}'),
                      onCopy: () => calls.add('copy'),
                      onShare: () => calls.add('share'),
                      onDelete: () => calls.add('delete'),
                      onAddChecklist: onTaskPage
                          ? () => calls.add('add')
                          : null,
                      onReorderChecklists: onTaskPage
                          ? () => calls.add('reorder checklists')
                          : null,
                    ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Finder option(ChecklistOption option) =>
      find.byKey(ValueKey('checklist-option-${option.name}'));

  Future<void> choose(WidgetTester tester, ChecklistOption choice) async {
    await tester.tap(find.byKey(ChecklistCardKeys.name));
    await settle(tester);
    await tester.tap(option(choice));
    await settle(tester);
  }

  group('the name on the edge', () {
    testWidgets('carries the count and says both to a screen reader', (
      tester,
    ) async {
      await pump(tester, completedCount: 2, totalCount: 4);
      expect(find.text('My Checklist'), findsOneWidget);
      expect(find.text('2/4'), findsOneWidget);
      expect(find.bySemanticsLabel('My Checklist, 2/4 done'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        0.5,
      );
    });

    testWidgets('has no count without items, and a name without a title', (
      tester,
    ) async {
      await pump(tester, title: ' ');
      expect(find.text('Checklist'), findsOneWidget);
      expect(find.text('0/0'), findsNothing);
    });

    testWidgets('of any length keeps its count on the card', (tester) async {
      await pump(
        tester,
        title: 'Everything the penguins need before the launch ' * 4,
        completedCount: 1,
        totalCount: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.text('1/2')).right,
        lessThan(tester.getRect(find.byType(ChecklistCard)).right),
      );
    });
  });

  group('options', () {
    testWidgets('offer what applies to an empty checklist on its own', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(ChecklistCardKeys.name));
      await settle(tester);
      expect(
        [
          for (final choice in ChecklistOption.values)
            if (option(choice).evaluate().isNotEmpty) choice,
        ],
        [ChecklistOption.rename, ChecklistOption.delete],
      );
    });

    testWidgets('are all there for one of several with open items', (
      tester,
    ) async {
      await pump(tester, items: {'a': false, 'b': false}, onTaskPage: true);
      await tester.tap(find.byKey(ChecklistCardKeys.name));
      await settle(tester);
      for (final choice in ChecklistOption.values) {
        expect(option(choice), findsOneWidget, reason: choice.name);
      }
    });

    for (final (choice, call) in [
      (ChecklistOption.copy, 'copy'),
      (ChecklistOption.share, 'share'),
      (ChecklistOption.addChecklist, 'add'),
      (ChecklistOption.reorderChecklists, 'reorder checklists'),
    ]) {
      testWidgets('${choice.name} does so', (tester) async {
        await pump(tester, items: {'a': false}, onTaskPage: true);
        await choose(tester, choice);
        expect(calls, [call]);
      });
    }

    testWidgets('rename saves a new name', (tester) async {
      await pump(tester);
      await choose(tester, ChecklistOption.rename);
      await tester.enterText(find.byType(TextField), 'Launch day');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(calls, ['rename Launch day']);

      // Enter saves as well.
      await choose(tester, ChecklistOption.rename);
      await tester.enterText(find.byType(TextField), 'Landing day');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(calls.last, 'rename Landing day');
    });

    testWidgets('a sheet outliving its checklist saves nothing', (
      tester,
    ) async {
      for (final choice in [
        ChecklistOption.rename,
        ChecklistOption.reorderItems,
        ChecklistOption.delete,
      ]) {
        final isShown = ValueNotifier(true);
        addTearDown(isShown.dispose);
        await pump(tester, items: {'a': false, 'b': false}, isShown: isShown);
        await choose(tester, choice);
        isShown.value = false;
        await tester.pump();
        expect(find.byType(ChecklistCard, skipOffstage: false), findsNothing);

        if (choice == ChecklistOption.rename) {
          await tester.enterText(find.byType(TextField), 'Launch day');
          await tester.pump();
          await tester.tap(find.text('Save'));
        } else if (choice == ChecklistOption.delete) {
          await tester.tap(find.text('Confirm'));
        } else {
          tester
              .widget<ReorderableListView>(find.byType(ReorderableListView))
              .onReorderItem!(0, 1);
        }
        await settle(tester);
        expect(calls, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('delete asks first', (tester) async {
      await pump(tester);
      await choose(tester, ChecklistOption.delete);
      expect(calls, isEmpty);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(calls, isEmpty);

      await choose(tester, ChecklistOption.delete);
      await tester.tap(find.text('Confirm'));
      await settle(tester);
      expect(calls, ['delete']);
    });

    testWidgets('reorder lists the open items only', (tester) async {
      await pump(tester, items: {'a': false, 'b': true, 'c': false});
      await choose(tester, ChecklistOption.reorderItems);
      Finder row(String label) => find.descendant(
        of: find.byType(ReorderableListView),
        matching: find.text(label),
      );
      expect(row('Item a'), findsOneWidget);
      expect(row('Item b'), findsNothing);

      // By the grip, which lifts the row at once.
      final grip = find.descendant(
        of: find.byType(ReorderableListView),
        matching: find.byIcon(LottiIcons.drag),
      );
      final gesture = await tester.startGesture(tester.getCenter(grip.first));
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await settle(tester);
      expect(calls, ['order ca']);
    });
  });

  group('completion celebration', () {
    Future<void> complete(
      WidgetTester tester, {
      List<Override> overrides = const [],
    }) async {
      await pump(
        tester,
        completedCount: 2,
        totalCount: 3,
        overrides: overrides,
      );
      expect(find.byType(CompletionGlow), findsNothing);
      await pump(
        tester,
        completedCount: 3,
        totalCount: 3,
        overrides: overrides,
      );
      await tester.pump(const Duration(milliseconds: 560));
    }

    testWidgets('the last item blooms a glow, without a burst of its own', (
      tester,
    ) async {
      await complete(tester);
      expect(find.byType(CompletionGlow), findsOneWidget);
      expect(find.byType(CompletionBurst), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(CompletionGlow), findsNothing);
    });

    testWidgets('a checklist that was complete already does not', (
      tester,
    ) async {
      await pump(tester, completedCount: 3, totalCount: 3);
      await tester.pump(const Duration(milliseconds: 560));
      expect(find.byType(CompletionGlow), findsNothing);
    });

    for (final (name, preferences) in [
      (
        'checklist celebrations',
        const CelebrationPreferences.allEnabled().copyWith(
          checklistItems: false,
        ),
      ),
      (
        'the master switch',
        const CelebrationPreferences.allEnabled().copyWith(enabled: false),
      ),
    ]) {
      testWidgets('no glow when $name is off', (tester) async {
        await complete(
          tester,
          overrides: [
            celebrationPreferencesProvider.overrideWithValue(preferences),
          ],
        );
        expect(find.byType(CompletionGlow), findsNothing);
        await tester.pumpAndSettle();
      });
    }
  });
}
