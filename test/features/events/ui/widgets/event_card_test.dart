import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

void main() {
  const title = "Anna's 30th Birthday";

  testWidgets('shows title, date, category and rating, and the note only '
      'when asked to', (tester) async {
    await pumpEventComponent(tester, EventCard(data: buildEventCardData()));

    expect(find.text(title), findsOneWidget);
    expect(find.textContaining('Sat, 12 May'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.byIcon(LottiIcons.star), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('A surprise rooftop party.'), findsNothing);

    await pumpEventComponent(
      tester,
      EventCard(data: buildEventCardData(stars: 4.5), showNote: true),
    );
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('A surprise rooftop party.'), findsOneWidget);
  });

  testWidgets('the title starts on one edge with or without a photo, and no '
      'photo leaves no stand-in', (tester) async {
    await pumpEventComponent(
      tester,
      EventCard(data: buildEventCardData(coverImage: testImage())),
    );
    final left = tester.getTopLeft(find.text(title)).dx;
    expect(
      tester.getTopLeft(find.byType(EventCoverImage)).dx,
      greaterThan(tester.getTopRight(find.text(title)).dx),
    );

    await pumpEventComponent(tester, EventCard(data: buildEventCardData()));
    expect(find.byType(EventCoverImage), findsNothing);
    expect(tester.getTopLeft(find.text(title)).dx, left);
  });

  testWidgets('names every status but completed, by icon and word', (
    tester,
  ) async {
    for (final status in EventStatus.values) {
      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData(status: status, stars: 0)),
      );
      expect(
        find.byIcon(status.icon),
        status == EventStatus.completed ? findsNothing : findsOneWidget,
        reason: status.name,
      );
    }
    expect(find.text('Missed'), findsOneWidget);
  });

  testWidgets('among the upcoming, planned goes without saying and cancelled '
      'does not', (tester) async {
    Future<void> pump(EventStatus status) => pumpEventComponent(
      tester,
      EventCard(data: buildEventCardData(status: status), upcoming: true),
    );

    await pump(EventStatus.planned);
    expect(find.text('Planned'), findsNothing);
    // What has not happened has no rating either.
    expect(find.byIcon(LottiIcons.star), findsNothing);

    await pump(EventStatus.cancelled);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('an event with nothing more to say is title and date', (
    tester,
  ) async {
    await pumpEventComponent(
      tester,
      EventCard(data: buildEventCardData(categoryName: null, stars: 0)),
    );
    expect(find.byType(Text), findsNWidgets(2));
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('a photo makes the card no taller, and the status leads '
      'its line', (tester) async {
    Future<void> pump(ImageProvider? cover) => pumpEventComponent(
      tester,
      EventCard(
        data: buildEventCardData(
          coverImage: cover,
          status: EventStatus.cancelled,
        ),
      ),
      // So that nothing wraps beside the photo.
      width: 700,
    );
    await pump(null);
    final plain = tester.getSize(find.byType(EventCard)).height;
    expect(
      tester.getTopLeft(find.text('Cancelled')).dx,
      lessThan(tester.getTopLeft(find.text('Friends')).dx),
    );
    await pump(testImage());
    expect(tester.getSize(find.byType(EventCard)).height, plain);
  });

  testWidgets('a half star is written the way the language does', (
    tester,
  ) async {
    await pumpEventComponent(
      tester,
      Builder(
        builder: (context) => Localizations.override(
          context: context,
          locale: const Locale('de'),
          child: EventCard(data: buildEventCardData(stars: 4.5)),
        ),
      ),
    );
    expect(find.text('4,5'), findsOneWidget);
  });

  testWidgets('a long title gets more lines when its text is enlarged', (
    tester,
  ) async {
    Future<int?> lines(double scale) async {
      await pumpEventComponent(
        tester,
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: EventCard(data: buildEventCardData()),
        ),
      );
      return tester.widget<Text>(find.text(title)).maxLines;
    }

    expect(await lines(1), 3);
    expect(await lines(1.6), 5);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await pumpEventComponent(
      tester,
      EventCard(data: buildEventCardData(), onTap: () => tapped = true),
    );
    await tester.tap(find.text(title));
    expect(tapped, isTrue);
  });
}
