import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_task_filter_sheet.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/features/events/ui/widgets/event_status_picker.dart';
import 'package:lotti/features/events/ui/widgets/events_filter_modal.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/widgets/category_icon_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';

void main() {
  final penguins = CategoryTestUtils.createTestCategory(
    id: 'penguins',
    name: 'Penguin Operations',
    color: '#29B6F6',
    icon: CategoryIcon.values.first,
  );
  final fish = CategoryTestUtils.createTestCategory(
    id: 'fish',
    name: 'Fish Diplomacy',
    color: '#FFA726',
  );

  Future<BuildContext> pumpHost(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late BuildContext hostContext;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) {
              hostContext = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return hostContext;
  }

  group('buildEventsFilterSheetState', () {
    testWidgets('offers Unassigned first, then each category styled', (
      tester,
    ) async {
      final context = await pumpHost(tester);

      final state = buildEventsFilterSheetState(
        context,
        filter: const EventsFilter(),
        categories: [penguins, fish],
      );

      expect(state.title, 'Filter events');
      final field = state.categoryField!;
      expect(field.label, 'Category');
      expect(field.options.map((o) => o.id), ['', 'penguins', 'fish']);
      expect(field.options.first.label, 'Unassigned');
      final penguinOption = field.options[1];
      expect(penguinOption.icon, CategoryIcon.values.first.iconData);
      expect(penguinOption.iconColor, const Color(0xFF29B6F6));
      expect(state.hasSortSection, isFalse);
    });

    testWidgets('offers what is still to complete first, then every status', (
      tester,
    ) async {
      final context = await pumpHost(tester);

      final state = buildEventsFilterSheetState(
        context,
        filter: const EventsFilter(
          statusIds: {'missed'},
          withoutFinalReport: true,
        ),
        categories: const [],
      );

      final field = state.statusField!;
      expect(field.options.map((o) => o.label), [
        'Still to complete',
        for (final status in EventStatus.values)
          eventStatusLabel(context, status),
      ]);
      expect(field.options.last.icon, EventStatus.missed.icon);
      expect(field.selectedIds, {'missed'});
      expect(state.toggles.single.label, 'Without a final report');
      expect(state.toggles.single.value, isTrue);
      // Both count, so Clear is offered, and takes both back.
      expect(state.appliedCount, 2);
      expect(state.clearAll().appliedCount, 0);
    });

    testWidgets('names the default only while cancelled events are left out', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      String? label(String query) => buildEventsFilterSheetState(
        context,
        filter: EventsFilter(query: query),
        categories: const [],
      ).statusField?.noneSelectedLabel;

      expect(label(''), 'All except cancelled');
      // A search finds them too.
      expect(label('gala'), isNull);
    });

    testWidgets('drops a selection whose category no longer exists', (
      tester,
    ) async {
      final context = await pumpHost(tester);

      final state = buildEventsFilterSheetState(
        context,
        filter: const EventsFilter(categoryIds: {'fish', '', 'deleted'}),
        categories: [penguins, fish],
      );

      expect(state.categoryField!.selectedIds, {'fish', ''});
    });
  });

  testWidgets('applies what was picked on its pages and its switch', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    EventsFilter? applied;

    unawaited(
      showEventsFilterModal(
        context: context,
        filter: const EventsFilter(categoryIds: {'penguins'}),
        categories: [penguins, fish],
        onApplied: (filter) => applied = filter,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(DesignSystemTaskFilterSheet), findsOneWidget);
    // With no status picked, the sheet says what the list leaves out.
    expect(find.text('All except cancelled'), findsOneWidget);

    for (final (page, option) in [
      ('category', 'fish'),
      ('status', EventsFilter.toCompleteId),
    ]) {
      await tester.tap(
        find.byKey(ValueKey('design-system-task-filter-field-$page')),
      );
      await tester.pumpAndSettle();
      tester
          .widget<DesignSystemSelectionRow>(
            find.byKey(
              ValueKey('design-system-filter-selection-option-$option'),
            ),
          )
          .onTap!();
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Without a final report'));
    await tester.pump();
    tester
        .widget<DesignSystemButton>(
          find.byKey(const ValueKey('design-system-task-filter-apply')),
        )
        .onPressed!();
    await tester.pumpAndSettle();

    expect(
      applied,
      const EventsFilter(
        categoryIds: {'penguins', 'fish'},
        statusIds: {EventsFilter.toCompleteId},
        withoutFinalReport: true,
      ),
    );
  });

  testWidgets('dismissing applies nothing', (tester) async {
    final context = await pumpHost(tester);
    var applyCalls = 0;

    unawaited(
      showEventsFilterModal(
        context: context,
        filter: const EventsFilter(),
        categories: [penguins, fish],
        onApplied: (_) => applyCalls++,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    Navigator.of(
      tester.element(find.byType(DesignSystemTaskFilterSheet)),
    ).pop();
    await tester.pumpAndSettle();

    expect(applyCalls, 0);
  });
}
