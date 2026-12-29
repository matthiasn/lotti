import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_feature_card.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';

void main() {
  group('EventFeatureCard', () {
    testWidgets('renders a wide hero banner at desktop widths', (tester) async {
      await pumpEventComponent(
        tester,
        width: 720,
        EventFeatureCard(
          data: buildEventCardData(
            title: 'Marathon 2026',
            status: EventStatus.planned,
            stars: 0,
            coverImage: testImage(),
          ),
        ),
      );

      // Wide layout uses the hero banner — no nested vertical EventCard.
      expect(find.byType(EventCard), findsNothing);
      final title = tester.widget<Text>(find.text('Marathon 2026'));
      final ctx = tester.element(find.text('Marathon 2026'));
      // Title uses the larger heading2 style in the banner.
      expect(
        title.style?.fontSize,
        ctx.designTokens.typography.styles.heading.heading2.fontSize,
      );
      expect(find.text('A surprise rooftop party.'), findsOneWidget);
    });

    testWidgets('degrades to a vertical EventCard on phone widths', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventFeatureCard(data: buildEventCardData(coverImage: testImage())),
      );

      expect(find.byType(EventCard), findsOneWidget);
      final aspect = tester.widget<AspectRatio>(
        find.descendant(
          of: find.byType(EventCard),
          matching: find.byType(AspectRatio),
        ),
      );
      // Phone featured fallback uses the shorter 16:9 cover.
      expect(aspect.aspectRatio, 16 / 9);
    });

    testWidgets('invokes onTap in both layouts', (tester) async {
      var wideTaps = 0;
      await pumpEventComponent(
        tester,
        width: 720,
        EventFeatureCard(
          data: buildEventCardData(coverImage: testImage()),
          onTap: () => wideTaps++,
        ),
      );
      await tester.tap(find.text("Anna's 30th Birthday"));
      expect(wideTaps, 1);

      var narrowTaps = 0;
      await pumpEventComponent(
        tester,
        EventFeatureCard(
          data: buildEventCardData(coverImage: testImage()),
          onTap: () => narrowTaps++,
        ),
      );
      await tester.tap(find.text("Anna's 30th Birthday"));
      expect(narrowTaps, 1);
    });

    testWidgets('a wide card with a cover is a 21:9 strip of its own width', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        width: 720,
        EventFeatureCard(data: buildEventCardData(coverImage: testImage())),
      );
      expect(
        tester.getSize(find.byType(EventFeatureCard)).height,
        moreOrLessEquals(720 * 9 / 21),
      );
    });

    testWidgets('a cover whose file has not arrived still holds the room', (
      tester,
    ) async {
      final dir = Directory.systemTemp.createTempSync('event_feature_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final missing = FileImage(File('${dir.path}/not_synced.png'));

      // Wide: the banner keeps its full height, over the stand-in tint.
      await pumpEventComponent(
        tester,
        width: 720,
        EventFeatureCard(data: buildEventCardData(coverImage: missing)),
      );
      expect(
        tester.getSize(find.byType(EventFeatureCard)).height,
        moreOrLessEquals(720 * 9 / 21),
      );
      expect(find.byType(Image), findsNothing);

      // Phone: the 16:9 cover area stays, so the card does not jump when
      // the photo lands.
      await pumpEventComponent(
        tester,
        EventFeatureCard(data: buildEventCardData(coverImage: missing)),
      );
      expect(
        tester.getSize(find.byType(EventCoverImage)),
        const Size(360, 360 / (16 / 9)),
      );
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a wide card without a cover is only as tall as its words', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        width: 720,
        EventFeatureCard(data: buildEventCardData()),
      );

      final card = find.byType(EventFeatureCard);
      final tokens = tester.element(card).designTokens;
      final pad = tokens.spacing.step5;
      final cardRect = tester.getRect(card);
      // The words sit one padding inside the card, top and bottom, so no
      // empty band is left above them.
      expect(
        tester.getRect(find.byType(EventOverlayPill)).top,
        cardRect.top + pad,
      );
      expect(
        tester.getRect(find.text('A surprise rooftop party.')).bottom,
        cardRect.bottom - pad,
      );
      expect(cardRect.height, lessThan(720 * 9 / 21));
      // The category tint fills the whole card behind them, glyph left out:
      // the only calendar is the small one on the date line.
      expect(tester.getRect(find.byType(EventCoverImage)), cardRect);
      final cover = tester.widget<EventCoverImage>(
        find.byType(EventCoverImage),
      );
      expect(cover.fallbackColor, eventPink);
      expect(cover.icon, isNull);
      expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
    });

    testWidgets('a wide card without cover or category starts at its title', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        width: 720,
        EventFeatureCard(
          data: buildEventCardData(categoryName: null, summary: null),
        ),
      );

      final card = find.byType(EventFeatureCard);
      final pad = tester.element(card).designTokens.spacing.step5;
      final cardRect = tester.getRect(card);
      expect(find.byType(EventOverlayPill), findsNothing);
      expect(
        tester.getRect(find.text("Anna's 30th Birthday")).top,
        cardRect.top + pad,
      );
      expect(
        tester.getRect(find.text('Sat, 12 May  ·  Rooftop Bar')).bottom,
        cardRect.bottom - pad,
      );
    });

    testWidgets('a phone card without a cover drops the cover area', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventFeatureCard(data: buildEventCardData()),
      );
      expect(find.byType(EventCard), findsOneWidget);
      expect(find.byType(EventCoverImage), findsNothing);
      expect(find.byType(AspectRatio), findsNothing);
    });
  });
}
