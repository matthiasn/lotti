import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/ui/widgets/event_share_preview.dart';
import 'package:lotti/features/events/ui/widgets/event_story_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../event_share_ui_bench.dart';

const _pages = [
  EventSummaryPage(size: Size(100, 140), ground: Colors.white, marks: []),
  EventSummaryPage(size: Size(100, 140), ground: Colors.white, marks: []),
];

void main() {
  testWidgets('every page can be opened over the whole screen', (tester) async {
    final semantics = tester.ensureSemantics();
    final bench = EventShareBench(tester);
    await bench.open();

    await bench.tap(find.bySemanticsLabel(RegExp(r'^Page 2 of \d+$')));
    expect(
      tester.widget<EventSharePageView>(find.byType(EventSharePageView)).first,
      1,
    );
    await tester.tap(find.byTooltip('Close').last);
    await bench.settle();
    expect(find.byType(EventSharePageView), findsNothing);

    await bench.tap(find.text('Story').last);
    await bench.tap(find.bySemanticsLabel(RegExp(r'^Slide 2 of \d+$')));
    expect(
      tester.widget<EventStoryView>(find.byType(EventStoryView)).first,
      1,
    );
    await tester.tap(find.byTooltip('Close').last);
    await bench.settle();
    expect(find.byType(EventStoryView), findsNothing);
    semantics.dispose();
  });

  group('over the whole screen', () {
    late ui.Image image;
    late List<EventSummaryPage> drawn;

    Future<void> pump(
      WidgetTester tester, {
      List<EventSummaryPage> pages = _pages,
      Future<ui.Image> Function(EventSummaryPage page)? draw,
    }) async {
      image = (await tester.runAsync(
        () => createTestImage(width: 10, height: 14, cache: false),
      ))!;
      addTearDown(image.dispose);
      drawn = [];
      await tester.pumpWidget(
        makeTestableWidget2(
          EventSharePageView(
            pages: pages,
            first: 0,
            draw:
                draw ??
                (page) async {
                  drawn.add(page);
                  return image.clone();
                },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('a page is shown as it is in the file', (tester) async {
      await pump(tester);
      expect(drawn, [_pages.first]);
      final raw = tester.widget<RawImage>(find.byType(RawImage));
      expect(raw.image!.isCloneOf(image), isTrue);
    });

    testWidgets('the buttons turn the pages, as far as there are any', (
      tester,
    ) async {
      await pump(tester);
      IconButton button(String tooltip) => tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );
      expect(button('Previous image').onPressed, isNull);
      await tester.tap(find.byTooltip('Next image'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(drawn, _pages);
      expect(button('Next image').onPressed, isNull);
      expect(button('Previous image').onPressed, isNotNull);
    });

    testWidgets('a single page has none', (tester) async {
      await pump(tester, pages: [_pages.first]);
      expect(find.byTooltip('Next image'), findsNothing);
    });

    testWidgets('one that cannot be drawn says so', (tester) async {
      await pump(tester, draw: (_) => Future.error(StateError('no')));
      expect(find.byIcon(LottiIcons.imageBroken), findsOneWidget);
    });

    testWidgets('closed while it is drawn, the picture is let go of', (
      tester,
    ) async {
      final slow = Completer<ui.Image>();
      await pump(tester, draw: (_) => slow.future);
      await tester.pumpWidget(const SizedBox());
      final late = image.clone();
      slow.complete(late);
      await tester.pump();
      expect(late.debugDisposed, isTrue);
    });
  });
}
