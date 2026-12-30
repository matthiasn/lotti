import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover_scroll.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  const cover = ValueKey('cover');
  const size = Size(1200, 900);
  late ViewportStableScrollController details;
  late ScrollController timeline;
  late PersonCoverExtent extent;
  ScrollPhysics? physics;

  setUp(() {
    details = ViewportStableScrollController();
    physics = null;
  });
  tearDown(() => details.dispose());

  Widget column(
    ScrollController controller,
    Widget header,
    Widget filler,
    String name,
    double height,
  ) => CustomScrollView(
    controller: controller,
    physics: physics,
    slivers: [
      header,
      SliverToBoxAdapter(
        child: SizedBox(key: ValueKey(name), height: height),
      ),
      filler,
    ],
  );

  Future<void> pumpSplit(
    WidgetTester tester, {
    double detailsHeight = 3000,
    double timelineHeight = 3000,
    bool hasPicture = true,
  }) async {
    setTestSurfaceSize(tester, size);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        PersonCoverSplit(
          detailsController: details,
          hasPicture: hasPicture,
          cover: (now) {
            extent = now;
            return const IgnorePointer(child: SizedBox.expand(key: cover));
          },
          details: (header, filler) =>
              column(details, header, filler, 'details', detailsHeight),
          timeline: (controller, header, filler) {
            timeline = controller;
            return column(
              controller,
              header,
              filler,
              'timeline',
              timelineHeight,
            );
          },
        ),
        mediaQueryData: const MediaQueryData(size: size),
      ),
    );
    await tester.pumpAndSettle();
  }

  double coverBottom(WidgetTester tester) =>
      tester.getBottomLeft(find.byKey(cover)).dy;
  double topOf(WidgetTester tester, String name) =>
      tester.getTopLeft(find.byKey(ValueKey(name), skipOffstage: false)).dy;

  testWidgets('the cover crosses both columns, each starting right under it', (
    tester,
  ) async {
    await pumpSplit(tester);
    final gutter = tester.element(find.byKey(cover)).designTokens.spacing.step5;

    final rect = tester.getRect(find.byKey(cover));
    expect(rect.left, gutter);
    expect(rect.right, size.width - gutter);
    expect(rect.top, gutter);
    expect(topOf(tester, 'details'), rect.bottom);
    expect(topOf(tester, 'timeline'), rect.bottom);
    expect(extent.open, 1);
    expect(extent.framed, isTrue);
  });

  testWidgets('scrolling either column folds the cover first, taking the '
      'other along; then it scrolls alone', (tester) async {
    for (final mine in ['details', 'timeline']) {
      final other = mine == 'details' ? 'timeline' : 'details';
      await tester.pumpWidget(const SizedBox());
      await pumpSplit(tester);
      final moved = mine == 'details' ? details : timeline;

      Future<void> scrollTo(double offset) async {
        moved.jumpTo(offset);
        await tester.pump();
      }

      await scrollTo(100);
      final part = coverBottom(tester);
      expect(topOf(tester, mine), part);
      expect(topOf(tester, other), part, reason: '$other rides along');

      await scrollTo(1000);
      expect(tester.getSize(find.byKey(cover)).height, kToolbarHeight);
      expect(extent.open, 0);
      expect(topOf(tester, mine), lessThan(0));
      expect(topOf(tester, other), coverBottom(tester));

      await scrollTo(0);
      expect(extent.open, 1);
    }
  });

  testWidgets('opening the cover from one column keeps the place the other '
      'was read to', (tester) async {
    await pumpSplit(tester);
    timeline.jumpTo(1500);
    await tester.pump();
    final hidden = coverBottom(tester) - topOf(tester, 'timeline');
    expect(hidden, greaterThan(0));

    // The person's column is at its top, so scrolling up opens the cover.
    details.jumpTo(0);
    await tester.pump();
    expect(extent.open, 1);
    expect(
      coverBottom(tester) - topOf(tester, 'timeline'),
      closeTo(hidden, 0.01),
    );

    // Scrolling down folds it again before either column's content moves.
    details.jumpTo(extent.rest - extent.folded);
    await tester.pump();
    expect(extent.open, 0);
    expect(topOf(tester, 'details'), coverBottom(tester));
    expect(
      coverBottom(tester) - topOf(tester, 'timeline'),
      closeTo(hidden, 0.01),
    );
  });

  testWidgets('scrolling a column up shows its own content before the cover '
      'opens', (tester) async {
    await pumpSplit(tester);
    timeline.jumpTo(1500);
    await tester.pump();
    timeline.jumpTo(1000);
    await tester.pump();
    expect(extent.open, 0);
    timeline.jumpTo(50);
    await tester.pump();
    expect(extent.open, greaterThan(0));
    expect(topOf(tester, 'timeline'), coverBottom(tester));
    expect(topOf(tester, 'details'), coverBottom(tester));
  });

  testWidgets('a column pulled past its top springs back without folding '
      'the cover or moving the other', (tester) async {
    physics = const BouncingScrollPhysics();
    for (final mine in ['details', 'timeline']) {
      await tester.pumpWidget(const SizedBox());
      await pumpSplit(tester);
      final moved = mine == 'details' ? details : timeline;
      final x = tester.getCenter(find.byKey(ValueKey(mine))).dx;
      final start = coverBottom(tester);

      final pull = await tester.startGesture(Offset(x, 600));
      await pull.moveBy(const Offset(0, 40));
      await pull.moveBy(const Offset(0, 160));
      await tester.pump();
      expect(moved.offset, lessThan(-20));
      await pull.up();
      await tester.pumpAndSettle();

      expect(moved.offset, 0);
      expect(extent.open, 1);
      expect(coverBottom(tester), start);
      expect(topOf(tester, 'details'), start);
      expect(topOf(tester, 'timeline'), start);
    }
  });

  testWidgets('an offset the layout corrected is no scrolling: the next '
      'pixel folds the cover by one', (tester) async {
    await pumpSplit(tester);
    // The person's column read down, then the cover opened again halfway
    // from the timeline.
    details.jumpTo(1500);
    await tester.pump();
    timeline.jumpTo(100);
    await tester.pump();
    final fold = extent.rest - extent.height;
    expect(fold, 100);
    final place = timeline.offset;

    details.position.correctBy(200);
    details.jumpTo(details.offset + 1);
    await tester.pump();

    expect(extent.rest - extent.height, fold + 1);
    expect(timeline.offset, place + 1);
  });

  testWidgets('a cover whose height changes while it is folded stays folded, '
      'and neither column loses its place', (tester) async {
    for (final before in [true, false]) {
      await tester.pumpWidget(const SizedBox());
      await pumpSplit(tester, hasPicture: before);
      details.jumpTo(700);
      await tester.pump();
      timeline.jumpTo(900);
      await tester.pump();
      final places = (topOf(tester, 'details'), topOf(tester, 'timeline'));
      final rest = extent.rest;

      await pumpSplit(tester, hasPicture: !before);
      expect(extent.rest, isNot(rest));
      expect(extent.open, 0);
      expect(
        (topOf(tester, 'details'), topOf(tester, 'timeline')),
        places,
      );

      timeline.jumpTo(timeline.offset + 1);
      await tester.pump();
      expect(topOf(tester, 'details'), places.$1);
      expect(topOf(tester, 'timeline'), places.$2 - 1);
    }
  });

  testWidgets('a short column can still be taken along as far as the cover '
      'folds', (tester) async {
    await pumpSplit(tester, detailsHeight: 40);
    timeline.jumpTo(2000);
    await tester.pumpAndSettle();
    expect(extent.open, 0);
    expect(topOf(tester, 'details'), coverBottom(tester));
  });

  testWidgets('the wheel over the cover scrolls the column behind it', (
    tester,
  ) async {
    await pumpSplit(tester);
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(900, 100)));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 80)));
    await tester.pumpAndSettle();
    expect(timeline.offset, 80);
    expect(details.offset, 80);
  });

  testWidgets('a taller name block raises the cover on a phone and on a wide '
      'page alike', (tester) async {
    await pumpSplit(tester);
    final before = extent.rest;
    extent.onIdentityHeight(before);
    await tester.pump();
    expect(extent.rest, before + kToolbarHeight);
    expect(topOf(tester, 'details'), coverBottom(tester));

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        CustomScrollView(
          controller: details,
          slivers: [
            PersonCoverSliver(
              controller: details,
              hasPicture: false,
              cover: (now) {
                extent = now;
                return const SizedBox.expand(key: cover);
              },
            ),
          ],
        ),
        mediaQueryData: const MediaQueryData(
          size: Size(400, 900),
          padding: EdgeInsets.only(top: 40),
        ),
      ),
    );
    await tester.pump();
    expect(extent.framed, isFalse);
    expect(extent.topPadding, 40);
    expect(extent.folded, 40 + kToolbarHeight);
    extent.onIdentityHeight(500);
    await tester.pump();
    expect(extent.rest, 40 + kToolbarHeight + 500);
    expect(tester.getSize(find.byKey(cover)).height, extent.rest);
  });
}
