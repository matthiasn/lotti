import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_edit_modal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/time_pickers/design_system_picker_wheels.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';

const _focus = DayAgentCategory(
  id: 'focus',
  name: 'Deep Work',
  colorHex: '6750A4',
);

TimeBlock _block({
  String title = 'Rehearse emergency penguin briefing',
  String? taskId,
  String? eventId,
  TimeBlockType type = TimeBlockType.ai,
  DateTime? start,
  DateTime? end,
  String? reason = 'The penguins are most diplomatic before lunch.',
}) => TimeBlock(
  id: 'block-1',
  title: title,
  start: start ?? DateTime(2024, 3, 15, 9),
  end: end ?? DateTime(2024, 3, 15, 10, 30),
  type: type,
  state: TimeBlockState.drafted,
  category: _focus,
  taskId: taskId,
  eventId: eventId,
  reason: reason,
);

class _Launcher extends StatelessWidget {
  const new({
    required this.block,
    required this.onResult,
    required this.categories,
    this.onOpen,
    this.actions,
  });

  final TimeBlock block;
  final ValueChanged<DayBlockEditResult?> onResult;
  final List<CategoryDefinition> categories;
  final VoidCallback? onOpen;
  final DayBlockEditActions? actions;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () async => onResult(
        await DayBlockEditModal.show(
          context: context,
          block: block,
          categoryOptions: categories,
          actions: actions ?? DayBlockEditActions(onOpen: onOpen),
        ),
      ),
      child: const Text('Open'),
    );
  }
}

void main() {
  setUpAll(tz_data.initializeTimeZones);

  final focusDefinition = CategoryTestUtils.createTestCategory(
    id: _focus.id,
    name: _focus.name,
    color: '#${_focus.colorHex}',
    isAvailableForDayPlan: true,
  );
  final comedyDefinition = CategoryTestUtils.createTestCategory(
    id: 'comedy',
    name: 'Strategic Nonsense',
    color: '#FF8A65',
    isAvailableForDayPlan: true,
  );
  final invalidColorDefinition = CategoryTestUtils.createTestCategory(
    id: 'mystery',
    name: 'Mysterious Operations',
    color: '#NOPE',
    isAvailableForDayPlan: true,
  );
  final longColorDefinition = CategoryTestUtils.createTestCategory(
    id: 'long-color',
    name: 'Chromatic Research',
    color: '#A1B2C3FF',
    isAvailableForDayPlan: true,
  );
  final shorthandColorDefinition = CategoryTestUtils.createTestCategory(
    id: 'shorthand-color',
    name: 'Tiny Paint Department',
    color: '#a5F',
    isAvailableForDayPlan: true,
  );

  void useWideView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1600, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  Future<void> openModal(
    WidgetTester tester, {
    required TimeBlock block,
    required ValueChanged<DayBlockEditResult?> onResult,
    VoidCallback? onOpen,
    MediaQueryData? mediaQueryData,
  }) async {
    useWideView(tester);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        _Launcher(
          block: block,
          onResult: onResult,
          categories: [
            focusDefinition,
            comedyDefinition,
            invalidColorDefinition,
            longColorDefinition,
            shorthandColorDefinition,
          ],
          onOpen: onOpen,
        ),
        mediaQueryData: mediaQueryData,
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  DesignSystemButton button(WidgetTester tester, String label) =>
      tester.widget<DesignSystemButton>(
        find.widgetWithText(DesignSystemButton, label),
      );

  Finder timeField() => find.byWidgetPredicate(
    (widget) => widget is SettingsPickerField && widget.label == 'Start & end',
  );

  String timeValue(WidgetTester tester) =>
      tester.widget<SettingsPickerField>(timeField()).valueText!;

  Finder quickAction(String semanticsLabel) => find.byWidgetPredicate(
    (widget) =>
        widget is DesignSystemButton && widget.semanticsLabel == semanticsLabel,
  );

  testWidgets('overview uses the design-system editor and explains placement', (
    tester,
  ) async {
    await openModal(tester, block: _block(), onResult: (_) {});

    expect(find.text('Edit block'), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Start & end'), findsOneWidget);
    expect(find.text('Why this time'), findsOneWidget);
    expect(
      find.text('The penguins are most diplomatic before lunch.'),
      findsOneWidget,
    );
    expect(timeValue(tester), contains('9:00'));
    expect(timeValue(tester), contains('10:30'));
    expect(button(tester, 'Save changes').onPressed, isNull);
  });

  testWidgets('time page reuses wheels and only commits from the overview', (
    tester,
  ) async {
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(),
      onResult: (value) => result = value,
    );

    await tester.tap(timeField());
    await tester.pumpAndSettle();

    expect(find.byType(DesignSystemTimeWheel), findsNWidgets(2));
    expect(find.text('Pick a separate end date'), findsNothing);
    expect(find.text('Done'), findsOneWidget);

    final wheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    wheels.first.onDateTimeChanged(DateTime(2024, 3, 15, 8, 30));
    wheels.last.onDateTimeChanged(DateTime(2024, 3, 15, 10));
    await tester.pump();

    expect(result, isNull);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(timeValue(tester), contains('8:30'));
    expect(timeValue(tester), contains('10:00'));

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.start, DateTime(2024, 3, 15, 8, 30));
    expect(result?.end, DateTime(2024, 3, 15, 10));
    expect(result?.title, _block().title);
    expect(result?.category, _focus);
  });

  testWidgets('time-page Back discards only that navigation step', (
    tester,
  ) async {
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(),
      onResult: (value) => result = value,
    );

    final originalRange = timeValue(tester);
    await tester.tap(timeField());
    await tester.pumpAndSettle();
    expect(find.byType(DesignSystemTimeWheel), findsNWidgets(2));

    await tester.tap(findMaterialTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Edit block'), findsOneWidget);
    expect(timeValue(tester), originalRange);
    expect(result, isNull);
  });

  testWidgets('standalone title and category changes are returned atomically', (
    tester,
  ) async {
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(),
      onResult: (value) => result = value,
    );

    await tester.enterText(
      find.byType(TextField),
      'Negotiate fish budget with the penguins',
    );
    await tester.tap(find.text('Deep Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Strategic Nonsense'));
    await tester.pumpAndSettle();

    expect(button(tester, 'Save changes').onPressed, isNotNull);
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.title, 'Negotiate fish budget with the penguins');
    expect(result?.category.id, 'comedy');
    expect(result?.category.name, 'Strategic Nonsense');
    expect(result?.category.colorHex, 'FF8A65');
    expect(result?.start, _block().start);
    expect(result?.end, _block().end);
  });

  testWidgets('task-owned fields stay read-only and can open the task', (
    tester,
  ) async {
    var openTaskCalls = 0;
    await openModal(
      tester,
      block: _block(taskId: 'task-1'),
      onResult: (_) {},
      onOpen: () => openTaskCalls += 1,
    );

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Rehearse emergency penguin briefing'), findsOneWidget);
    expect(find.text('Deep Work'), findsOneWidget);

    await tester.tap(find.text('Open task'));
    await tester.pump();
    expect(openTaskCalls, 1);
  });

  testWidgets('task-owned overview works without an open-task route', (
    tester,
  ) async {
    await openModal(
      tester,
      block: _block(taskId: 'task-1', reason: null),
      onResult: (_) {},
    );

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Open task'), findsNothing);
    expect(find.text('Why this time'), findsNothing);
    expect(timeField(), findsOneWidget);
  });

  testWidgets('buffer overview exposes only its editable time range', (
    tester,
  ) async {
    DayBlockEditResult? result;
    final block = _block(
      title: '',
      type: TimeBlockType.buffer,
      reason: null,
    );
    await openModal(
      tester,
      block: block,
      onResult: (value) => result = value,
    );

    expect(find.text('Title'), findsNothing);
    expect(find.text('Category'), findsNothing);
    expect(find.text('Why this time'), findsNothing);
    expect(timeField(), findsOneWidget);

    await tester.tap(timeField());
    await tester.pumpAndSettle();
    final wheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    wheels.first.onDateTimeChanged(DateTime(2024, 3, 15, 10));
    wheels.last.onDateTimeChanged(DateTime(2024, 3, 15, 11));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.title, isEmpty);
    expect(result?.category, _focus);
    expect(result?.start, DateTime(2024, 3, 15, 10));
    expect(result?.end, DateTime(2024, 3, 15, 11));
  });

  testWidgets('closing the overview returns no partial draft', (tester) async {
    DayBlockEditResult? result = DayBlockEditResult(
      title: 'sentinel',
      category: _focus,
      start: DateTime(2024),
      end: DateTime(2024, 1, 1, 1),
    );
    await openModal(
      tester,
      block: _block(),
      onResult: (value) => result = value,
    );

    await tester.enterText(find.byType(TextField), 'Unsaved fish protocol');
    await tester.tap(find.byIcon(LottiIcons.close).first);
    await tester.pumpAndSettle();

    expect(result, isNull);
  });

  testWidgets('blank title and a cancelled category picker cannot save', (
    tester,
  ) async {
    await openModal(tester, block: _block(), onResult: (_) {});

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(button(tester, 'Save changes').onPressed, isNull);

    await tester.enterText(find.byType(TextField), _block().title);
    await tester.tap(find.text('Deep Work'));
    await tester.pumpAndSettle();
    expect(find.text('Mysterious Operations'), findsOneWidget);
    await tester.tap(find.byIcon(LottiIcons.close).last);
    await tester.pumpAndSettle();

    expect(find.text('Edit block'), findsOneWidget);
    expect(find.text('Mysterious Operations'), findsNothing);
    expect(button(tester, 'Save changes').onPressed, isNull);
  });

  testWidgets('category colors normalize or fall back without visual errors', (
    tester,
  ) async {
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(),
      onResult: (value) => result = value,
    );

    await tester.tap(find.text('Deep Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mysterious Operations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.category.id, 'mystery');
    expect(result?.category.colorHex, _focus.colorHex);

    result = null;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deep Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chromatic Research'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.category.id, 'long-color');
    expect(result?.category.colorHex, 'A1B2C3');

    result = null;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deep Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiny Paint Department'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.category.id, 'shorthand-color');
    expect(result?.category.colorHex, 'AA55FF');
  });

  testWidgets('same-day constraint disables overnight edits', (tester) async {
    await openModal(tester, block: _block(), onResult: (_) {});
    await tester.tap(timeField());
    await tester.pumpAndSettle();

    final wheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    wheels.last.onDateTimeChanged(DateTime(2024, 3, 15, 8));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(button(tester, 'Save changes').onPressed, isNull);
  });

  testWidgets('the plan-day boundary permits an end exactly at midnight', (
    tester,
  ) async {
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(),
      onResult: (value) => result = value,
    );
    await tester.tap(timeField());
    await tester.pumpAndSettle();

    final wheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    wheels.first.onDateTimeChanged(DateTime(2024, 3, 15, 23));
    wheels.last.onDateTimeChanged(DateTime(2024, 3, 16));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(button(tester, 'Save changes').onPressed, isNotNull);
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.start, DateTime(2024, 3, 15, 23));
    expect(result?.end, DateTime(2024, 3, 16));
  });

  testWidgets('fixed-day Now changes only the time on the plan date', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2026, 7, 16, 12, 34)), () async {
      DayBlockEditResult? result;
      await openModal(
        tester,
        block: _block(),
        onResult: (value) => result = value,
      );
      await tester.tap(timeField());
      await tester.pumpAndSettle();

      await tester.tap(quickAction('Set end date and time to now'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(timeValue(tester), contains('12:34'));
      expect(button(tester, 'Save changes').onPressed, isNotNull);
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(result?.start, DateTime(2024, 3, 15, 9));
      expect(result?.end, DateTime(2024, 3, 15, 12, 34));
    });
  });

  testWidgets('fixed-day Start Now also preserves the plan date', (
    tester,
  ) async {
    await withClock(Clock.fixed(DateTime(2026, 7, 16, 8, 34)), () async {
      DayBlockEditResult? result;
      await openModal(
        tester,
        block: _block(),
        onResult: (value) => result = value,
      );
      await tester.tap(timeField());
      await tester.pumpAndSettle();

      await tester.tap(quickAction('Set start date and time to now'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(result?.start, DateTime(2024, 3, 15, 8, 34));
      expect(result?.end, DateTime(2024, 3, 15, 10, 30));
    });
  });

  testWidgets('DST plan day uses the next local midnight as its boundary', (
    tester,
  ) async {
    final berlin = tz.getLocation('Europe/Berlin');
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(
        start: tz.TZDateTime(berlin, 2024, 10, 27, 22),
        end: tz.TZDateTime(berlin, 2024, 10, 27, 23),
      ),
      onResult: (value) => result = value,
    );
    await tester.tap(timeField());
    await tester.pumpAndSettle();

    final wheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    wheels.first.onDateTimeChanged(tz.TZDateTime(berlin, 2024, 10, 27, 23));
    wheels.last.onDateTimeChanged(tz.TZDateTime(berlin, 2024, 10, 28));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(button(tester, 'Save changes').onPressed, isNotNull);
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(result?.end, tz.TZDateTime(berlin, 2024, 10, 28));

    result = null;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(timeField());
    await tester.pumpAndSettle();
    final reopenedWheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    reopenedWheels.first.onDateTimeChanged(
      tz.TZDateTime(berlin, 2024, 10, 27, 23),
    );
    reopenedWheels.last.onDateTimeChanged(
      tz.TZDateTime(berlin, 2024, 10, 28, 0, 30),
    );
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(button(tester, 'Save changes').onPressed, isNull);
    expect(result, isNull);
  });

  testWidgets('UTC blocks retain UTC at the plan-day boundary', (tester) async {
    DayBlockEditResult? result;
    await openModal(
      tester,
      block: _block(
        start: DateTime.utc(2024, 3, 15, 22),
        end: DateTime.utc(2024, 3, 15, 23),
      ),
      onResult: (value) => result = value,
    );
    await tester.tap(timeField());
    await tester.pumpAndSettle();

    final wheels = tester
        .widgetList<DesignSystemTimeWheel>(find.byType(DesignSystemTimeWheel))
        .toList();
    wheels.first.onDateTimeChanged(DateTime.utc(2024, 3, 15, 23));
    wheels.last.onDateTimeChanged(DateTime.utc(2024, 3, 16));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(result?.start, DateTime.utc(2024, 3, 15, 23));
    expect(result?.end, DateTime.utc(2024, 3, 16));
    expect(result?.start.isUtc, isTrue);
  });

  testWidgets('large text stacks the shared time wheels without overflow', (
    tester,
  ) async {
    await openModal(
      tester,
      block: _block(),
      onResult: (_) {},
      mediaQueryData: const MediaQueryData(
        size: Size(800, 900),
        textScaler: TextScaler.linear(1.6),
      ),
    );
    await tester.tap(timeField());
    await tester.pumpAndSettle();

    final wheels = find.byType(DesignSystemTimeWheel);
    expect(wheels, findsNWidgets(2));
    expect(
      tester.getTopLeft(wheels.first).dx,
      tester.getTopLeft(wheels.last).dx,
    );
    expect(tester.takeException(), isNull);
  });

  group('block actions', () {
    Future<List<String>> openWith(
      WidgetTester tester, {
      required TimeBlock block,
      required DayBlockEditActions Function(List<String> calls) actions,
      List<Override> overrides = const [],
    }) async {
      useWideView(tester);
      final calls = <String>[];
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          _Launcher(
            block: block,
            categories: [focusDefinition],
            onResult: (_) {},
            actions: actions(calls),
          ),
          overrides: overrides,
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      return calls;
    }

    // The launcher stays mounted under the sheet; its context reads the
    // same localizations.
    AppLocalizations messagesOf(WidgetTester tester) =>
        tester.element(find.byType(_Launcher)).messages;

    DayBlockEditActions all(List<String> calls) => DayBlockEditActions(
      onOpen: () => calls.add('open'),
      onLinkTask: () => calls.add('link'),
      onUnlink: () => calls.add('unlink'),
      onCreateTask: () => calls.add('create'),
      onLinkEvent: () => calls.add('linkEvent'),
      onCreateEvent: () => calls.add('createEvent'),
      onRemove: () => calls.add('remove'),
    );

    Future<void> tapText(WidgetTester tester, String text) async {
      // Scrolled to the middle, clear of the sticky footer.
      await Scrollable.ensureVisible(
        tester.element(find.text(text)),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('a standalone block offers link, create and remove', (
      tester,
    ) async {
      final calls = await openWith(tester, block: _block(), actions: all);
      final messages = messagesOf(tester);

      expect(find.text(messages.dailyOsNextBlockLinkTask), findsOneWidget);
      expect(find.text(messages.dailyOsNextBlockCreateTask), findsOneWidget);
      expect(find.text(messages.dailyOsNextBlockRemove), findsOneWidget);
      // Open and unlink belong to task-linked blocks.
      expect(find.text(messages.dailyOsNextBlockEditOpenTask), findsNothing);
      expect(find.text(messages.dailyOsNextBlockUnlinkTask), findsNothing);

      await tapText(tester, messages.dailyOsNextBlockCreateTask);

      // The editor closed first, then the action ran.
      expect(find.text(messages.dailyOsNextBlockCreateTask), findsNothing);
      expect(calls, ['create']);
    });

    testWidgets('link to a task runs from the editor', (tester) async {
      final calls = await openWith(tester, block: _block(), actions: all);

      await tapText(tester, messagesOf(tester).dailyOsNextBlockLinkTask);

      expect(calls, ['link']);
    });

    testWidgets('an event can be linked or created from the editor', (
      tester,
    ) async {
      final calls = await openWith(tester, block: _block(), actions: all);
      final messages = messagesOf(tester);

      await tapText(tester, messages.dailyOsNextBlockLinkEvent);
      expect(calls, ['linkEvent']);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tapText(tester, messages.dailyOsNextBlockCreateEvent);
      expect(calls, ['linkEvent', 'createEvent']);
    });

    testWidgets("an event's block opens and unlinks it, and its title is "
        'read-only', (tester) async {
      final block = _block(eventId: 'event-1');
      final calls = await openWith(tester, block: block, actions: all);
      final messages = messagesOf(tester);

      expect(find.text(block.title), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text(messages.dailyOsNextBlockLinkEvent), findsNothing);
      expect(find.text(messages.dailyOsNextBlockCreateEvent), findsNothing);
      expect(find.text(messages.dailyOsNextBlockEditOpenTask), findsNothing);

      await tapText(tester, messages.dailyOsNextBlockUnlinkEvent);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tapText(tester, messages.dailyOsNextBlockEditOpenEvent);
      expect(calls, ['unlink', 'open']);
    });

    testWidgets('a private event is neither named nor unlinked once hidden, '
        'also while the editor is open', (tester) async {
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      final block = _block(
        eventId: 'event-1',
      ).copyWith(title: 'Private entry', reason: 'The ice is thick');
      final showsPrivate = StreamController<bool>();
      addTearDown(showsPrivate.close);
      await openWith(
        tester,
        block: block,
        actions: all,
        overrides: [
          liveTaskMetadataProvider.overrideWith(
            (ref, id) async =>
                const LiveTaskMetadata(title: 'Ice walk', isPrivateEvent: true),
          ),
          configFlagProvider(
            privateFlag,
          ).overrideWith((ref) => showsPrivate.stream),
        ],
      );
      final messages = messagesOf(tester);

      for (final (shown, title, unlink) in [
        (true, 'Ice walk', findsOneWidget),
        (false, 'Private entry', findsNothing),
      ]) {
        showsPrivate.add(shown);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        for (final words in ['Ice walk', 'The ice is thick']) {
          expect(find.text(words), shown ? findsOneWidget : findsNothing);
        }
        expect(find.text(messages.dailyOsNextBlockUnlinkEvent), unlink);
        expect(find.text(messages.dailyOsNextBlockRemove), findsOneWidget);
      }
    });

    testWidgets('a task-linked block offers open, unlink and remove', (
      tester,
    ) async {
      final calls = await openWith(
        tester,
        block: _block(taskId: 'task-1'),
        actions: all,
      );
      final messages = messagesOf(tester);

      expect(find.text(messages.dailyOsNextBlockEditOpenTask), findsOneWidget);
      expect(find.text(messages.dailyOsNextBlockLinkTask), findsNothing);
      expect(find.text(messages.dailyOsNextBlockCreateTask), findsNothing);

      await tapText(tester, messages.dailyOsNextBlockUnlinkTask);
      expect(calls, ['unlink']);
    });

    testWidgets('remove closes the editor and takes the block off', (
      tester,
    ) async {
      final calls = await openWith(tester, block: _block(), actions: all);
      final messages = messagesOf(tester);

      await tapText(tester, messages.dailyOsNextBlockRemove);

      expect(calls, ['remove']);
      expect(find.text(messages.dailyOsNextBlockRemove), findsNothing);
    });

    testWidgets('a buffer offers no task actions', (tester) async {
      await openWith(
        tester,
        block: _block(type: TimeBlockType.buffer),
        actions: all,
      );
      final messages = messagesOf(tester);

      expect(find.text(messages.dailyOsNextBlockLinkTask), findsNothing);
      expect(find.text(messages.dailyOsNextBlockCreateTask), findsNothing);
      expect(find.text(messages.dailyOsNextBlockRemove), findsOneWidget);
    });

    testWidgets('actions left out are not offered', (tester) async {
      await openWith(
        tester,
        block: _block(),
        actions: (_) => const DayBlockEditActions(),
      );
      final messages = messagesOf(tester);

      expect(find.text(messages.dailyOsNextBlockLinkTask), findsNothing);
      expect(find.text(messages.dailyOsNextBlockCreateTask), findsNothing);
      expect(find.text(messages.dailyOsNextBlockRemove), findsNothing);
    });
  });
}
