import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/seen_region.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../widget_test_utils.dart';

/// A page of 600 with regions between spacers, as the conflict page has them.
class _Page extends StatefulWidget {
  const new({required this.heights, this.animated = true});

  /// The heights from top to bottom: a spacer, then a region, and so on.
  final List<double> heights;
  final bool animated;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final regions = SeenRegions<int>();
  final scroll = ScrollController();
  final seen = <int>{};

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void forget(int field) => setState(() => seen.remove(field));

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(disableAnimations: !widget.animated),
    child: SizedBox(
      height: 600,
      child: SingleChildScrollView(
        controller: scroll,
        child: Column(
          children: [
            for (final (i, height) in widget.heights.indexed)
              if (i.isEven)
                SizedBox(height: height)
              else
                regions.region(
                  fields: {i, -i},
                  isSeen: seen.contains(i),
                  onSeen: (fields) => setState(() => seen.addAll(fields)),
                  child: SizedBox(height: height),
                ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  Future<_PageState> pump(
    WidgetTester tester,
    List<double> heights, {
    bool animated = true,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Align(
          alignment: Alignment.topCenter,
          child: _Page(heights: heights, animated: animated),
        ),
      ),
    );
    await tester.pump();
    return tester.state<_PageState>(find.byType(_Page));
  }

  testWidgets('what is on screen in full from the start is seen', (
    tester,
  ) async {
    final page = await pump(tester, [100, 200, 100, 250, 1000]);

    // The second ends at 650, below the edge.
    expect(page.seen, {1, -1});

    page.scroll.jumpTo(49);
    await tester.pump();
    expect(page.seen, isNot(contains(3)));
    page.scroll.jumpTo(50);
    await tester.pump();
    expect(page.seen, containsAll([1, 3]));
  });

  testWidgets('one taller than the screen is seen once its end was, after '
      'its start', (tester) async {
    final page = await pump(tester, [100, 1500, 100]);
    expect(page.seen, isEmpty);

    page.scroll.jumpTo(600);
    await tester.pump();
    expect(page.seen, isEmpty);
    page.scroll.jumpTo(1100);
    await tester.pump();
    expect(page.seen, contains(1));
  });

  testWidgets('show scrolls to the region of a field, and on through one '
      'taller than the screen', (tester) async {
    final page = await pump(tester, [900, 1100, 900]);

    page.regions.show(-1);
    await tester.pumpAndSettle();
    expect(page.scroll.offset, 900);
    expect(page.seen, isEmpty);

    page.regions.show(-1);
    await tester.pumpAndSettle();
    // Its last line, at the lower edge.
    expect(page.scroll.offset, 1400);
    expect(page.seen, contains(1));
  });

  testWidgets('without animations it jumps, and never past the end', (
    tester,
  ) async {
    final page = await pump(tester, [900, 100, 0], animated: false);

    page.regions.show(1);
    await tester.pump();
    expect(page.scroll.offset, 400);
    expect(page.seen, contains(1));

    // Nothing shows this field.
    page.regions.show(7);
    await tester.pump();
    expect(page.scroll.offset, 400);
  });

  testWidgets('one to be seen again has to be on screen again', (tester) async {
    final page = await pump(tester, [100, 200, 2000]);
    expect(page.seen, contains(1));

    page.scroll.jumpTo(1000);
    await tester.pump();
    page.forget(1);
    await tester.pump();
    await tester.pump();
    expect(page.seen, isNot(contains(1)));

    page.scroll.jumpTo(0);
    await tester.pump();
    expect(page.seen, contains(1));
  });
}
