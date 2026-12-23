import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/broken_image_provider.dart';
import '../../test_utils.dart';

void main() {
  group('EventCoverImage', () {
    testWidgets('renders the image when one is provided', (tester) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(image: testImage(), fallbackColor: Colors.blue),
        height: 120,
      );

      expect(find.byType(Image), findsOneWidget);
      // No fallback glyph when a real image is present.
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
    });

    testWidgets('renders a fallback glyph + gradient when image is null', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        const EventCoverImage(image: null, fallbackColor: Colors.blue),
        height: 120,
      );

      expect(find.byType(Image), findsNothing);
      // The default fallback glyph.
      expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
    });

    testWidgets('a null icon leaves the fallback gradient without a glyph', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        const EventCoverImage(
          image: null,
          fallbackColor: Colors.blue,
          icon: null,
        ),
        height: 120,
      );

      expect(find.byType(Icon), findsNothing);
      // The tinted gradient still fills the box.
      final gradient = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => (box.decoration as BoxDecoration).gradient)
          .whereType<LinearGradient>()
          .where((g) => g.begin == Alignment.topLeft);
      expect(gradient, hasLength(1));
      expect(
        gradient.single.colors.first,
        Color.alphaBlend(Colors.blue.withValues(alpha: 0.55), Colors.black),
      );
    });

    testWidgets('maps cropX to the cover image alignment', (tester) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(
          image: testImage(),
          fallbackColor: Colors.blue,
          cropX: 0.25,
        ),
        height: 120,
      );

      final image = tester.widget<Image>(find.byType(Image));
      // alignmentX = cropX * 2 - 1
      expect(image.alignment, const Alignment(-0.5, 0));
      expect(image.fit, BoxFit.cover);
    });

    testWidgets('clamps out-of-range cropX before computing alignment', (
      tester,
    ) async {
      // Malformed crop data must not push alignment beyond the [-1, 1] span.
      for (final (cropX, expected) in [(1.8, 1.0), (-0.5, -1.0)]) {
        await pumpEventComponent(
          tester,
          EventCoverImage(
            image: testImage(),
            fallbackColor: Colors.blue,
            cropX: cropX,
          ),
          height: 120,
        );
        final image = tester.widget<Image>(find.byType(Image));
        expect(
          image.alignment,
          Alignment(expected, 0),
          reason: 'cropX=$cropX',
        );
      }
    });

    testWidgets('falls back to the gradient when the image fails to load', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        const EventCoverImage(
          image: BrokenImageProvider(),
          fallbackColor: Colors.blue,
        ),
        height: 120,
      );
      await tester.pump();

      // The error builder swaps the failed image for the fallback glyph.
      expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
    });

    testWidgets('waits for a synced photo file before decoding it', (
      tester,
    ) async {
      final dir = Directory.systemTemp.createTempSync('event_cover_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/photo.png');

      await pumpEventComponent(
        tester,
        EventCoverImage(
          image: FileImage(file),
          fallbackColor: Colors.blue,
          decodeWidth: 100,
        ),
        height: 120,
      );

      // The entry arrived before its bytes: the fallback shows and nothing
      // is decoded, so no failed load is cached for this path.
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(LottiIcons.calendar), findsOneWidget);

      file.writeAsBytesSync(testPng1x1);
      // Decoding needs the real event loop, so decode under the cover's own
      // cache key before the watcher notices the file; the cover then
      // resolves to the decoded photo.
      final context = tester.element(find.byType(EventCoverImage));
      final provider = ResizeImage(
        FileImage(file),
        width: (100 * MediaQuery.devicePixelRatioOf(context)).round(),
        policy: ResizeImagePolicy.fit,
      );
      await tester.runAsync(() => precacheImage(provider, context));
      await tester.pump(const Duration(milliseconds: 150));

      final shown = tester.widget<Image>(find.byType(Image));
      expect(shown.image, provider);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
      expect(find.byIcon(LottiIcons.calendar), findsNothing);
    });

    testWidgets('hero scrim adds the global darken + two gradients', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(
          image: testImage(),
          fallbackColor: Colors.blue,
          scrim: EventCoverScrim.hero,
        ),
        height: 200,
      );
      final inCover = find.byType(EventCoverImage);
      // The hero variant paints a full ColoredBox darken + top & bottom
      // gradient DecoratedBoxes.
      expect(
        find.descendant(of: inCover, matching: find.byType(ColoredBox)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: inCover, matching: find.byType(DecoratedBox)),
        findsNWidgets(2),
      );
    });

    testWidgets('card scrim paints a single gradient over the image', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(image: testImage(), fallbackColor: Colors.blue),
        height: 120,
      );
      expect(
        find.descendant(
          of: find.byType(EventCoverImage),
          matching: find.byType(DecoratedBox),
        ),
        findsOneWidget,
      );
    });

    testWidgets('none scrim paints no gradient/darken over the image', (
      tester,
    ) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(
          image: testImage(),
          fallbackColor: Colors.blue,
          scrim: EventCoverScrim.none,
        ),
        height: 120,
      );
      final inCover = find.byType(EventCoverImage);
      expect(
        find.descendant(of: inCover, matching: find.byType(ColoredBox)),
        findsNothing,
      );
      expect(
        find.descendant(of: inCover, matching: find.byType(DecoratedBox)),
        findsNothing,
      );
    });

    testWidgets('renders overlay child on top of the cover', (tester) async {
      await pumpEventComponent(
        tester,
        EventCoverImage(
          image: testImage(),
          fallbackColor: Colors.blue,
          child: const Text('overlay'),
        ),
        height: 120,
      );
      expect(find.text('overlay'), findsOneWidget);
    });
  });
}
