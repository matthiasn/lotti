import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/model/person_timeline.dart';
import 'package:lotti/features/relationships/ui/widgets/person_next_meeting_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  // Thursday 13 August 2026.
  final at = DateTime(2026, 8, 13, 10, 30);
  final now = DateTime(2026, 8, 13, 14);
  final coffeeAt = DateTime(2026, 8, 16, 15);

  TimelineMeeting meeting(String title) => TimelineMeeting(
    JournalEntity.event(
      meta: Metadata(
        id: 'meeting-1',
        createdAt: at,
        updatedAt: at,
        dateFrom: coffeeAt,
        dateTo: coffeeAt.add(const Duration(hours: 2)),
      ),
      data: EventData(title: title, stars: 0, status: EventStatus.planned),
    ) as JournalEvent,
  );

  Future<void> pump(
    WidgetTester tester, {
    required String title,
    VoidCallback? onOpen,
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      PersonNextMeetingCard(
        meeting: meeting(title),
        now: now,
        onOpen: onOpen,
      ),
    ),
  );

  final row = find.byKey(const ValueKey('person-next-meeting'));

  String when(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('person-next-meeting-when')))
      .data!;

  testWidgets('says what the meeting is over when, and opens it', (
    tester,
  ) async {
    var opened = 0;
    await pump(
      tester,
      title: 'Coffee at the ice garden',
      onOpen: () => opened++,
    );

    expect(
      find.descendant(of: row, matching: find.text('Coffee at the ice garden')),
      findsOneWidget,
    );
    expect(when(tester), 'Sun 16 Aug 15:00');

    await tester.tap(row);
    expect(opened, 1);
  });

  testWidgets('a meeting without a title is called the next meeting, and '
      'without a way in it is no button', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, title: ' ');

    expect(find.text('Next meeting'), findsOneWidget);
    expect(when(tester), 'Sun 16 Aug 15:00');
    expect(find.byIcon(LottiIcons.chevronRight), findsNothing);
    expect(
      find.bySemanticsLabel('Next meeting: Sun 16 Aug 15:00'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
