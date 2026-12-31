import 'package:flutter_rating/flutter_rating.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/features/events/ui/widgets/event_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

void main() {
  const title = "Anna's 30th Birthday";

  testWidgets('the photo leads with the category on it, over the words', (
    tester,
  ) async {
    await pumpEventComponent(
      tester,
      EventTile(data: buildEventCardData(coverImage: testImage()), width: 360),
    );
    final cover = tester.getRect(find.byType(EventCoverImage));
    expect(cover.size, const Size(360, 202.5));
    expect(
      find.descendant(
        of: find.byType(EventOverlayPill),
        matching: find.text('Friends'),
      ),
      findsOneWidget,
    );
    expect(find.byType(EventCategoryLabel), findsNothing);
    expect(
      tester.getTopLeft(find.text(title)).dy,
      greaterThan(cover.bottom),
    );
    expect(find.text('A surprise rooftop party.'), findsOneWidget);
    expect(find.byType(StarRating), findsOneWidget);
  });

  testWidgets('without a photo it is its words alone, led by the category', (
    tester,
  ) async {
    await pumpEventComponent(
      tester,
      EventTile(data: buildEventCardData(), width: 360),
    );
    expect(find.byType(EventCoverImage), findsNothing);
    expect(
      tester.getTopLeft(find.byType(EventCategoryLabel)).dy,
      lessThan(tester.getTopLeft(find.text(title)).dy),
    );
  });

  testWidgets('says a status that is not the expected one, and no rating for '
      'what is ahead', (tester) async {
    Future<void> pump(EventStatus status) => pumpEventComponent(
      tester,
      EventTile(
        data: buildEventCardData(status: status),
        width: 360,
        upcoming: true,
      ),
    );

    await pump(EventStatus.planned);
    expect(find.byType(EventStatusLabel), findsNothing);
    expect(find.byType(StarRating), findsNothing);

    await pump(EventStatus.cancelled);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var taps = 0;
    await pumpEventComponent(
      tester,
      EventTile(data: buildEventCardData(), width: 360, onTap: () => taps++),
    );
    await tester.tap(find.text(title));
    expect(taps, 1);
  });
}
