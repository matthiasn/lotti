import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  group('DesignSystemTimelineCardHeader', () {
    testWidgets('is a heading: the title on one line, cut short rather than '
        'wrapped, the subtitle under it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        makeTestableWidget2(
          const Scaffold(
            body: SizedBox(
              width: 160,
              child: DesignSystemTimelineCardHeader(
                title: 'Thursday, November 26, a long way to write a day',
                subtitle: '2 check-ins',
              ),
            ),
          ),
        ),
      );

      final title = tester.widget<Text>(
        find.textContaining('Thursday, November 26'),
      );
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(find.text('2 check-ins'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.textContaining('Thursday'))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('without a subtitle it is the title alone', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget2(
          const Scaffold(
            body: DesignSystemTimelineCardHeader(title: 'This week'),
          ),
        ),
      );

      expect(find.byType(Text), findsOneWidget);
    });
  });

  group('DesignSystemTimelineCardSlice', () {
    Future<DsTokens> pumpSlice(
      WidgetTester tester, {
      required bool first,
      required bool last,
    }) async {
      await tester.pumpWidget(
        makeTestableWidget2(
          Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                height: 100,
                child: DesignSystemTimelineCardSlice(
                  first: first,
                  last: last,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );
      return tester
          .element(find.byType(DesignSystemTimelineCardSlice))
          .designTokens;
    }

    Finder slicePaint() => find.descendant(
      of: find.byType(DesignSystemTimelineCardSlice),
      matching: find.byType(CustomPaint),
    );

    for (final (name, first, last) in [
      ('the first slice rounds the top', true, false),
      ('a middle slice rounds nothing', false, false),
      ('the last slice rounds the bottom', false, true),
      ('a lone slice is the whole card', true, true),
    ]) {
      testWidgets('$name, on the card surface, with the hairline drawn', (
        tester,
      ) async {
        final tokens = await pumpSlice(tester, first: first, last: last);
        final corner = Radius.circular(tokens.radii.l);

        expect(
          slicePaint(),
          paints
            ..rrect(
              rrect: RRect.fromRectAndCorners(
                const Rect.fromLTWH(0, 0, 200, 100),
                topLeft: first ? corner : Radius.zero,
                topRight: first ? corner : Radius.zero,
                bottomLeft: last ? corner : Radius.zero,
                bottomRight: last ? corner : Radius.zero,
              ),
              color: tokens.colors.background.level02,
            )
            ..path(
              color: tokens.colors.decorative.level01,
              style: PaintingStyle.stroke,
            ),
        );
      });
    }
  });
}
