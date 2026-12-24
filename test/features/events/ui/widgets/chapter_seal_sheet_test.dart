import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/events/ui/widgets/chapter_seal_sheet.dart';

import '../../../../widget_test_utils.dart';

void main() {
  late List<ChapterRating> sealed;

  Future<void> pump(WidgetTester tester, ChapterRating rating) async {
    sealed = [];
    await tester.pumpWidget(
      makeTestableWidget(
        ChapterSeal(
          rating: rating,
          reminders: const ['One sentence has no source.'],
          onSeal: sealed.add,
        ),
      ),
    );
  }

  bool canSeal(WidgetTester tester) =>
      tester
          .widget<DesignSystemButton>(find.byKey(ChapterSeal.sealKey))
          .onPressed !=
      null;

  Future<void> confirm(WidgetTester tester) async {
    expect(canSeal(tester), isFalse);
    await tester.tap(find.text('This is how it was'));
    await tester.pump();
    expect(canSeal(tester), isFalse);
    await tester.tap(find.text('Nothing is missing'));
    await tester.pump();
    expect(canSeal(tester), isTrue);
    await tester.ensureVisible(find.byKey(ChapterSeal.sealKey));
    await tester.tap(find.byKey(ChapterSeal.sealKey));
  }

  testWidgets('says what is still open, and seals only with both '
      'confirmations', (tester) async {
    await pump(tester, (novelty: null, intensity: null));
    expect(find.text('One sentence has no source.'), findsOneWidget);
    await confirm(tester);
    // The ratings are the owner's to leave open.
    expect(sealed, [(novelty: null, intensity: null)]);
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
    expect(sealed, [(novelty: null, intensity: EventIntensity.deep)]);
  });
}
