import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_event_picker.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

JournalEvent _event(
  String title,
  DateTime from, {
  EventModelConsent? consent,
}) => testRehearsalEvent.copyWith(
  meta: testRehearsalEvent.meta.copyWith(
    id: title,
    dateFrom: from,
    dateTo: from,
  ),
  data: testRehearsalEvent.data.copyWith(
    title: title,
    status: EventStatus.planned,
    modelConsent: consent,
  ),
);

void main() {
  late List<JournalEvent?> picked;

  Future<void> open(WidgetTester tester) async {
    picked = [];
    final db = MockJournalDb();
    when(
      () => db.getEventsBetween(DateTime(2026, 3, 10), DateTime(2026, 9, 7)),
    ).thenAnswer(
      (_) async => [
        _event('Fish market', DateTime(2026, 6, 1, 9)),
        _event('Ice walk', DateTime(2026, 6, 8, 18)),
        _event(' ', DateTime(2026, 6, 10, 9)),
        // Waits for the user's yes, and the planner reads a block's event.
        _event(
          'Picked moment',
          DateTime(2026, 6, 8, 17),
          consent: EventModelConsent.asked,
        ),
      ],
    );
    final block = TimeBlock(
      id: 'blk',
      title: 'Walk',
      start: DateTime(2026, 6, 8, 17),
      end: DateTime(2026, 6, 8, 18),
      type: TimeBlockType.manual,
      state: TimeBlockState.drafted,
      category: const DayAgentCategory(
        id: 'life',
        name: 'Life',
        colorHex: '5ED4B7',
      ),
    );
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Consumer(
          builder: (context, ref, _) => ElevatedButton(
            onPressed: () async => picked.add(
              await ref.read(dayBlockEventPickerProvider)(context, block),
            ),
            child: const Text('Pick'),
          ),
        ),
        overrides: [journalDbProvider.overrideWithValue(db)],
      ),
    );
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
  }

  List<String> titles(WidgetTester tester) => [
    for (final row in tester.widgetList<DesignSystemSelectionRow>(
      find.byType(DesignSystemSelectionRow),
    ))
      row.title,
  ];

  testWidgets('offers the events around the block, the nearest first, with day '
      'and status, and resolves with the one picked', (tester) async {
    await open(tester);

    expect(titles(tester), ['Ice walk', 'Event', 'Fish market']);
    final nearest = tester
        .widgetList<DesignSystemSelectionRow>(
          find.byType(DesignSystemSelectionRow),
        )
        .first
        .subtitle!;
    expect(nearest, startsWith('Mon, Jun 8'));
    expect(nearest, endsWith('Planned'));

    await tester.tap(find.text('Ice walk'));
    await tester.pumpAndSettle();
    expect(picked.single?.meta.id, 'Ice walk');
  });

  testWidgets('searches by title', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'MARKET');
    await tester.pumpAndSettle();

    expect(titles(tester), ['Fish market']);
  });
}
