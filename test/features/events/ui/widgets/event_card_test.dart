import 'package:flutter_rating/flutter_rating.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

void main() {
  group('EventCard content', () {
    testWidgets('renders title, date, location and summary', (tester) async {
      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData(coverImage: testImage())),
      );

      expect(find.text("Anna's 30th Birthday"), findsOneWidget);
      expect(find.textContaining('Sat, 12 May'), findsOneWidget);
      expect(find.text('Rooftop Bar'), findsOneWidget);
      expect(find.text('A surprise rooftop party.'), findsOneWidget);
    });

    testWidgets('omits summary and location when absent', (tester) async {
      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(
            coverImage: testImage(),
            summary: null,
            location: null,
          ),
        ),
      );

      expect(find.text('A surprise rooftop party.'), findsNothing);
      expect(find.byIcon(LottiIcons.location), findsNothing);
    });

    testWidgets('shows the rating + counts in the footer for a rated event', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData(coverImage: testImage())),
      );

      expect(find.byType(StarRating), findsOneWidget);
      expect(find.text('24'), findsOneWidget); // photoCount
      expect(find.text('2'), findsOneWidget); // taskCount
      expect(find.byIcon(LottiIcons.photoLibrary), findsOneWidget);
      expect(find.byIcon(LottiIcons.confirmCircled), findsOneWidget);
    });

    testWidgets(
      'shows a status label for a non-completed, non-upcoming event',
      (
        tester,
      ) async {
        await pumpEventComponent(
          tester,
          EventCard(
            data: buildEventCardData(
              status: EventStatus.ongoing,
              stars: 0,
              coverImage: testImage(),
            ),
          ),
        );

        expect(find.text('Ongoing'), findsOneWidget);
        expect(find.byType(StarRating), findsNothing); // stars == 0
      },
    );

    testWidgets('upcoming event shows neither rating nor status in footer', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(
            status: EventStatus.planned,
            stars: 0,
            photoCount: 0,
            coverImage: testImage(),
          ),
          upcoming: true,
        ),
      );

      expect(find.byType(StarRating), findsNothing);
      expect(find.text('Planned'), findsNothing);
    });

    testWidgets('a past event still planned says so', (tester) async {
      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(status: EventStatus.planned, stars: 0),
        ),
      );

      expect(find.text('Planned'), findsOneWidget);
    });

    testWidgets('a card without a cover is its content block alone', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData(coverImage: testImage())),
      );
      final withCover = tester.getSize(find.byType(EventCard)).height;

      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData()),
      );

      // No cover area at all: neither the photo nor the tinted stand-in.
      expect(find.byType(EventCoverImage), findsNothing);
      expect(find.byType(AspectRatio), findsNothing);
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
      // The card gives up exactly the room the 3:2 cover took, less the
      // category line that moves into the content block.
      final card = find.byType(EventCard);
      final tokens = tester.element(card).designTokens;
      final line = tester.getSize(find.byType(EventCardCategoryLine)).height;
      expect(
        tester.getSize(card).height,
        withCover - 360 / (3 / 2) + line + tokens.spacing.step2,
      );
      // The content still reads in full.
      expect(find.text("Anna's 30th Birthday"), findsOneWidget);
      expect(find.text('A surprise rooftop party.'), findsOneWidget);
    });

    testWidgets('a card without a cover names its category in the content', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData()),
      );

      final line = find.byType(EventCardCategoryLine);
      expect(
        find.descendant(of: line, matching: find.text('Friends')),
        findsOneWidget,
      );
      // The dot wears the category's own colour.
      final dot = tester.widget<Container>(
        find.descendant(of: line, matching: find.byType(Container)),
      );
      expect((dot.decoration! as BoxDecoration).color, eventPink);
      // It heads the block, above the title.
      expect(
        tester.getTopLeft(line).dy,
        lessThan(tester.getTopLeft(find.text("Anna's 30th Birthday")).dy),
      );

      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData(categoryName: null)),
      );
      expect(find.byType(EventCardCategoryLine), findsNothing);
      // With no category the title is the first thing in the card.
      final card = find.byType(EventCard);
      final tokens = tester.element(card).designTokens;
      expect(
        tester.getTopLeft(find.text("Anna's 30th Birthday")).dy -
            tester.getTopLeft(card).dy,
        tokens.spacing.step3,
      );
    });

    testWidgets('a card with a cover keeps the pill and no category line', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCard(data: buildEventCardData(coverImage: testImage())),
      );
      expect(find.byType(EventCoverImage), findsOneWidget);
      expect(find.byType(EventCardCategoryLine), findsNothing);
      expect(find.text('Friends'), findsOneWidget);
    });

    testWidgets('category name renders as an overlay pill', (tester) async {
      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(coverImage: testImage()),
        ),
      );
      expect(find.text('Friends'), findsOneWidget);

      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(coverImage: testImage(), categoryName: null),
        ),
      );
      expect(find.text('Friends'), findsNothing);
    });

    testWidgets('uses the provided cover aspect ratio', (tester) async {
      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(coverImage: testImage()),
          coverAspect: 16 / 9,
        ),
      );
      final aspect = tester.widget<AspectRatio>(
        find.descendant(
          of: find.byType(EventCard),
          matching: find.byType(AspectRatio),
        ),
      );
      expect(aspect.aspectRatio, 16 / 9);
    });

    testWidgets('invokes onTap when tapped', (tester) async {
      var tapped = false;
      await pumpEventComponent(
        tester,
        EventCard(
          data: buildEventCardData(coverImage: testImage()),
          onTap: () => tapped = true,
        ),
      );
      await tester.tap(find.text("Anna's 30th Birthday"));
      expect(tapped, isTrue);
    });
  });

  group('EventCoverOverlay', () {
    testWidgets('renders the category pill over the cover', (tester) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(
          image: testImage(),
          fallbackColor: eventPink,
          child: EventCoverOverlay(
            data: buildEventCardData(coverImage: testImage()),
          ),
        ),
        height: 200,
      );
      expect(find.text('Friends'), findsOneWidget);
    });
  });
}
