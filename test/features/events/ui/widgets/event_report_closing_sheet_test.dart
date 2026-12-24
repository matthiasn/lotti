import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/events/ui/widgets/event_report_closing_sheet.dart';

import '../../../../widget_test_utils.dart';

void main() {
  late List<EventReportRating> closed;

  Future<void> pump(WidgetTester tester, EventReportRating rating) async {
    closed = [];
    await tester.pumpWidget(
      makeTestableWidget(
        EventReportClosing(
          rating: rating,
          reminders: const ['One sentence has no source.'],
          onClose: closed.add,
        ),
      ),
    );
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(EventReportClosing.closeKey));
    await tester.tap(find.byKey(EventReportClosing.closeKey));
  }

  testWidgets('says what is still open, and closes with one tap', (
    tester,
  ) async {
    await pump(tester, (novelty: null, intensity: null));
    expect(find.text('One sentence has no source.'), findsOneWidget);
    await confirm(tester);
    // The ratings are the owner's to leave open.
    expect(closed, [(novelty: null, intensity: null)]);
  });

  testWidgets('starts from what the event was rated, and a second tap takes '
      'a word back', (tester) async {
    await pump(tester, (
      novelty: EventNovelty.firstTime,
      intensity: EventIntensity.light,
    ));
    await tester.tap(find.text('Deeply'));
    await tester.pump();
    await tester.tap(find.text('First time'));
    await tester.pump();
    await confirm(tester);
    expect(closed, [(novelty: null, intensity: EventIntensity.deep)]);
  });
}
