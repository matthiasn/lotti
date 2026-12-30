import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/celebration/completion_burst.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/ds_dashed_border.dart';
import 'package:lotti/features/design_system/components/motion/size_fade_entrance.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_body.dart';
import 'package:lotti/features/tasks/ui/checklists/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';

class _Item extends ChecklistItemController {
  new(this._item) : super(const (id: 'fake', taskId: null));

  ChecklistItem? _item;

  @override
  Future<ChecklistItem?> build() async => _item;

  @override
  Future<bool> updateChecked({required bool checked}) async {
    _item = _item!.copyWith(data: _item!.data.copyWith(isChecked: checked));
    state = AsyncData(_item);
    return true;
  }
}

ChecklistItem _item(
  String id, {
  bool isChecked = false,
  bool isArchived = false,
  DateTime? checkedAt,
}) => ChecklistItem(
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
    checkedAt: checkedAt,
    isArchived: isArchived,
    linkedChecklists: const ['cl-1'],
  ),
);

void main() {
  setUpAll(setUpTestGetIt);
  setUpAll(loadAppFonts);
  tearDownAll(tearDownTestGetIt);

  late List<String> created;
  setUp(() => created = []);

  Future<void> pump(
    WidgetTester tester,
    List<ChecklistItem> items, {
    List<Override> overrides = const [],
    bool startAdding = false,
    List<String>? listed,
    ThemeData? theme,
    MediaQueryData? mediaQueryData,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        theme: theme,
        mediaQueryData: mediaQueryData,
        overrides: withServiceOverrides([
          for (final item in items)
            checklistItemControllerProvider((
              id: item.id,
              taskId: 'task-1',
            )).overrideWith(() => _Item(item)),
          ...overrides,
        ]),
        SingleChildScrollView(
          child: Body(
            itemIds: listed ?? [for (final item in items) item.id],
            checklistId: 'cl-1',
            taskId: 'task-1',
            onCreateItem: created.add,
            startAdding: startAdding,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  group('done items', () {
    testWidgets('fold behind a line that opens and closes', (tester) async {
      await pump(tester, [
        _item('a', isChecked: true),
        _item('b'),
        _item('c', isChecked: true),
        _item('d', isArchived: true),
      ]);
      expect(find.text('Item b').hitTestable(), findsOneWidget);
      expect(find.text('Item a').hitTestable(), findsNothing);
      expect(find.text('2 done · 1 archived'), findsOneWidget);

      await tap(tester, ChecklistCardKeys.done);
      for (final id in ['a', 'c', 'd']) {
        expect(find.text('Item $id').hitTestable(), findsWidgets);
      }
      expect(find.text('Item b').hitTestable(), findsOneWidget);

      await tap(tester, ChecklistCardKeys.done);
      expect(find.text('Item a').hitTestable(), findsNothing);
    });

    testWidgets('are all of them when nothing is open', (tester) async {
      await pump(tester, [
        _item('a', isChecked: true),
        _item('b', isChecked: true),
      ]);
      expect(find.text('All 2 done'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, [_item('a', isChecked: true)]);
      expect(find.text('1 done'), findsOneWidget);
    });

    testWidgets('opened right after a check wait out the rest of its hold', (
      tester,
    ) async {
      final now = DateTime(2025, 1, 1, 12);
      await pump(
        tester,
        [
          _item(
            'a',
            isChecked: true,
            checkedAt: now.subtract(const Duration(milliseconds: 150)),
          ),
          _item(
            'b',
            isChecked: true,
            checkedAt: now.subtract(checklistCompletionAnimationDuration),
          ),
        ],
        overrides: [clockProvider.overrideWithValue(() => now)],
      );
      await tap(tester, ChecklistCardKeys.done);
      Finder done(String id) => find
          .descendant(
            of: find.byKey(const ValueKey('done')),
            matching: find.text('Item $id'),
          )
          .hitTestable();
      expect(done('b'), findsWidgets);
      expect(done('a'), findsNothing);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(checklistCompletionFadeDuration * 2);
      expect(done('a'), findsWidgets);
    });

    testWidgets('have no line when there are none', (tester) async {
      await pump(tester, [_item('a')]);
      expect(find.byKey(ChecklistCardKeys.done), findsNothing);
    });

    testWidgets('a checked item celebrates once, stays a moment, then is among '
        'them', (tester) async {
      await pump(tester, [_item('a'), _item('b'), _item('c', isChecked: true)]);
      await tap(tester, ChecklistCardKeys.done);
      Finder among(String section, String id) => find.descendant(
        of: find.byKey(ValueKey(section)),
        matching: find.text('Item $id'),
      );
      expect(among('done', 'c').hitTestable(), findsWidgets);

      ProviderScope.containerOf(tester.element(find.byType(Body)))
          .read(
            checklistItemControllerProvider(const (
              id: 'a',
              taskId: 'task-1',
            )).notifier,
          )
          .updateChecked(checked: true)
          .ignore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      // Its collapsed row among the done items stays quiet.
      expect(find.byType(CompletionBurst), findsOneWidget);
      expect(among('open', 'a').hitTestable(), findsWidgets);
      expect(among('done', 'a').hitTestable(), findsNothing);
      expect(find.text('2 done'), findsOneWidget);

      await tester.pump(checklistCompletionAnimationDuration);
      await tester.pump(checklistCompletionFadeDuration * 2);
      expect(among('open', 'a').hitTestable(), findsNothing);
      expect(among('done', 'a').hitTestable(), findsWidgets);
      expect(among('open', 'b').hitTestable(), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('a long list', () {
    List<ChecklistItem> open(int count) => [
      for (var i = 1; i <= count; i++) _item('$i'),
    ];

    testWidgets('starts with five items and shows the rest on request', (
      tester,
    ) async {
      await pump(tester, open(8));
      expect(find.text('Item 5'), findsOneWidget);
      expect(find.text('Item 6'), findsNothing);

      await tap(tester, ChecklistCardKeys.showAll);
      expect(find.text('Item 8'), findsOneWidget);
      expect(find.text('Show all 8 open items'), findsNothing);

      await tap(tester, ChecklistCardKeys.showAll);
      expect(find.text('Item 6'), findsNothing);
      expect(find.text('Show all 8 open items'), findsOneWidget);
    });

    testWidgets('shows whole while an item is added to its end', (
      tester,
    ) async {
      await pump(tester, open(8));
      await tap(tester, ChecklistCardKeys.add);
      expect(find.text('Item 8'), findsOneWidget);
      expect(find.byKey(ChecklistCardKeys.showAll), findsNothing);
    });

    testWidgets('of seven is not folded', (tester) async {
      await pump(tester, open(7));
      expect(find.text('Item 7'), findsOneWidget);
      expect(find.byKey(ChecklistCardKeys.showAll), findsNothing);
    });
  });

  testWidgets('folding a list keeps the item being typed in', (tester) async {
    await pump(tester, [
      for (var i = 1; i <= 8; i++) _item('$i'),
      _item('d', isChecked: true),
    ]);

    for (final (fold, id) in [
      (ChecklistCardKeys.showAll, '7'),
      (ChecklistCardKeys.done, 'd'),
    ]) {
      await tap(tester, fold);
      await tester.ensureVisible(find.text('Item $id').last);
      await tester.tap(find.text('Item $id').last);
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Half a thought');
      await tap(tester, fold);

      expect(find.text('Half a thought').hitTestable(), findsOneWidget);
      expect(find.text('Item 8'), findsNothing);

      // Once it is closed, the item folds away with the rest.
      await tester.enterText(find.byType(TextField), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Item $id').hitTestable(), findsNothing);
    }
  });

  testWidgets('checking an item being typed in keeps it until it is saved', (
    tester,
  ) async {
    await pump(tester, [_item('a'), _item('b', isChecked: true)]);
    await tap(tester, ChecklistCardKeys.done);
    Finder a(String section) => find
        .descendant(
          of: find.byKey(ValueKey(section)),
          matching: find.byKey(const ValueKey('row-cl-1-a')),
        )
        .hitTestable();

    await tester.tap(find.text('Item a').hitTestable().first);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Half a thought');
    ProviderScope.containerOf(tester.element(find.byType(Body)))
        .read(
          checklistItemControllerProvider(const (
            id: 'a',
            taskId: 'task-1',
          )).notifier,
        )
        .updateChecked(checked: true)
        .ignore();
    await tester.pump();
    await tester.pump(checklistCompletionAnimationDuration);
    await tester.pump(checklistCompletionFadeDuration * 2);
    expect(find.text('Half a thought').hitTestable(), findsOneWidget);
    expect(a('done'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(checklistCompletionFadeDuration * 2);
    await tester.pump(checklistCompletionFadeDuration * 2);
    expect(find.byType(TextField), findsNothing);
    expect(a('open'), findsNothing);
    expect(a('done'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('an item that leaves while being typed in can come back', (
    tester,
  ) async {
    final items = [_item('a'), _item('b', isChecked: true)];
    await pump(tester, items);
    await tester.tap(find.text('Item a'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);

    await pump(tester, items, listed: ['b']);
    expect(find.byType(TextField), findsNothing);

    await pump(tester, items);
    ProviderScope.containerOf(tester.element(find.byType(Body)))
        .read(
          checklistItemControllerProvider(const (
            id: 'a',
            taskId: 'task-1',
          )).notifier,
        )
        .updateChecked(checked: true)
        .ignore();
    await tester.pump();
    await tap(tester, ChecklistCardKeys.done);
    await tester.pump(checklistCompletionAnimationDuration);
    await tester.pump(checklistCompletionFadeDuration * 2);
    expect(
      find
          .descendant(
            of: find.byKey(const ValueKey('done')),
            matching: find.byKey(const ValueKey('row-cl-1-a')),
          )
          .hitTestable(),
      findsOneWidget,
    );
  });

  group('adding', () {
    testWidgets('opens by itself once the checklist proves to be new', (
      tester,
    ) async {
      await pump(tester, []);
      expect(find.byKey(ChecklistCardKeys.addField), findsNothing);
      await pump(tester, [], startAdding: true);
      await tester.enterText(find.byType(TextField), 'First');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(created, ['First']);
    });

    testWidgets('the line becomes a field that takes one item after another', (
      tester,
    ) async {
      await pump(tester, []);
      await tap(tester, ChecklistCardKeys.add);
      expect(find.byKey(ChecklistCardKeys.add), findsNothing);

      for (final words in ['  Count pebbles ', 'Feed the chicks']) {
        await tester.enterText(find.byType(TextField), words);
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();
      }
      expect(created, ['Count pebbles', 'Feed the chicks']);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, isEmpty);
      expect(field.focusNode.hasFocus, isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(created, hasLength(2));
      expect(find.byKey(ChecklistCardKeys.add), findsOneWidget);
    });

    testWidgets('under a pointer its line takes the interactive colour and no '
        'shade, while a line that folds is shaded', (tester) async {
      await pump(tester, [_item('a'), _item('b', isChecked: true)]);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      final colors = tester.element(find.byType(Body)).designTokens.colors;

      Future<(Color?, Color?, Color?)> hover(Key key, String label) async {
        final line = find.byKey(key);
        await mouse.moveTo(tester.getCenter(line));
        await tester.pump();
        T inLine<T extends Widget>() => tester.widget<T>(
          find.descendant(of: line, matching: find.byType(T)),
        );
        return (
          inLine<Icon>().color,
          tester.widget<Text>(find.text(label)).style?.color,
          inLine<InkWell>().hoverColor,
        );
      }

      final teal = colors.interactive.enabled;
      final quiet = colors.text.lowEmphasis;
      expect(await hover(ChecklistCardKeys.add, 'Add an item'), (
        teal,
        teal,
        Colors.transparent,
      ));
      expect(await hover(ChecklistCardKeys.done, '1 done'), (
        quiet,
        quiet,
        colors.surface.hover,
      ));
      // The pointer has left the first line.
      expect(
        tester.widget<Text>(find.text('Add an item')).style?.color,
        quiet,
      );
    });

    // The app's own theme: it has a focused outline, and on desktop a compact
    // density, that would both squeeze the field.
    testWidgets(
      'the field keeps to the columns and the height of an item',
      (tester) async {
        await pump(tester, [_item('a')], theme: screenshotTheme());
        final itemBox = tester.getRect(find.byType(DesignSystemCheckbox));
        final itemWords = tester.getRect(find.text('Item a'));
        await tap(tester, ChecklistCardKeys.add);

        final box = tester.getRect(find.byType(DsDashedBorder));
        expect(box.size, itemBox.size);
        expect(box.left, itemBox.left);

        final field = tester.getRect(find.byType(TextField));
        final hint = tester.getRect(find.text('What needs to be done?'));
        expect(field.height, TapTargets.compact);
        expect(hint.left, itemWords.left);
        expect(field.intersect(hint), hint);
        expect(
          tester
              .widget<InputDecorator>(find.byType(InputDecorator))
              .decoration
              .focusedBorder,
          InputBorder.none,
        );

        final done = tester.getRect(find.text('Done'));
        expect(field.right, lessThanOrEqualTo(done.left));
        expect(box.center.dy, field.center.dy);
        expect(done.center.dy, field.center.dy);
        expect(hint.center.dy, field.center.dy);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.linux,
      }),
    );

    testWidgets('long words at twice the text size wrap beside Done, which '
        'saves them', (tester) async {
      const words = 'Ask the harbour crew whether the big ice floe still holds';
      await pump(
        tester,
        [],
        theme: screenshotTheme(),
        mediaQueryData: phoneMediaQueryData.copyWith(
          textScaler: const TextScaler.linear(2),
        ),
      );
      await tap(tester, ChecklistCardKeys.add);
      final oneLine = tester.getSize(find.byType(EditableText)).height;
      await tester.enterText(find.byType(TextField), words);
      await tester.pump();

      expect(tester.takeException(), isNull);
      final typed = tester.getRect(find.byType(EditableText));
      final field = tester.getRect(find.byType(TextField));
      final done = tester.getRect(find.text('Done'));
      expect(typed.height, greaterThan(oneLine));
      expect(typed.top, greaterThan(field.top));
      expect(typed.bottom, lessThan(field.bottom));
      expect(field.right, lessThanOrEqualTo(done.left));
      expect(done.right, lessThanOrEqualTo(phoneMediaQueryData.size.width));

      // The box beside the words is no control: there is no item to check.
      await tester.tapAt(tester.getCenter(find.byType(DsDashedBorder)));
      await tester.pump();
      expect(created, isEmpty);

      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(created, [words]);
      expect(find.byKey(ChecklistCardKeys.add), findsOneWidget);
    });
  });

  testWidgets('an item that arrives later grows in, one that was there does '
      'not, and another checklist starts afresh', (tester) async {
    var itemIds = ['a'];
    var checklistId = 'cl-1';
    late StateSetter rebuild;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        overrides: withServiceOverrides([
          for (final id in ['a', 'b', 'c'])
            checklistItemControllerProvider((
              id: id,
              taskId: 'task-1',
            )).overrideWith(() => _Item(_item(id))),
        ]),
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return Body(
              itemIds: itemIds,
              checklistId: checklistId,
              taskId: 'task-1',
              onCreateItem: created.add,
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tap(tester, ChecklistCardKeys.add);

    bool grows(String checklist, String id) => tester
        .widget<SizeFadeEntrance>(
          find.byKey(ValueKey('row-$checklist-$id'), skipOffstage: false),
        )
        .animate;
    expect(grows('cl-1', 'a'), isFalse);

    rebuild(() => itemIds = ['a', 'b']);
    await tester.pump();
    expect(grows('cl-1', 'a'), isFalse);
    expect(grows('cl-1', 'b'), isTrue);

    rebuild(() {
      checklistId = 'cl-2';
      itemIds = ['c'];
    });
    await tester.pump();
    expect(grows('cl-2', 'c'), isFalse);
    expect(find.byKey(ChecklistCardKeys.addField), findsNothing);
    await tester.pump(const Duration(milliseconds: 400));
  });
}
