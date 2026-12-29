import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:material_ui/material_ui.dart';

import '../../widget_test_utils.dart';

void main() {
  test('task scroll scope notifies dependants only for a new controller', () {
    final firstController = ScrollController();
    final secondController = ScrollController();
    addTearDown(firstController.dispose);
    addTearDown(secondController.dispose);
    final oldScope = TaskScrollStabilityScope(
      controller: firstController,
      child: const SizedBox.shrink(),
    );

    expect(
      TaskScrollStabilityScope(
        controller: firstController,
        child: const SizedBox.shrink(),
      ).updateShouldNotify(oldScope),
      isFalse,
    );
    expect(
      TaskScrollStabilityScope(
        controller: secondController,
        child: const SizedBox.shrink(),
      ).updateShouldNotify(oldScope),
      isTrue,
    );
  });

  testWidgets(
    'reattaching beneath an unlaid-out route translation preserves scroll stability',
    (tester) async {
      final translated = ValueNotifier(false);
      addTearDown(translated.dispose);
      final key = GlobalKey<_StableSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          ValueListenableBuilder<bool>(
            valueListenable: translated,
            child: _StableSizeHarness(key: key),
            builder: (context, value, child) => value
                ? FractionalTranslation(
                    translation: const Offset(0.1, 0),
                    child: child,
                  )
                : child!,
          ),
        ),
      );
      await tester.pump();
      final state = key.currentState!..controller.jumpTo(500);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_markerKey)).dy;

      // Cupertino route transitions reattach a retained page below a fresh
      // FractionalTranslation before that ancestor receives its first layout.
      // AnimatedSize.attach invalidates layout while the child still has its
      // former size, so reading global coordinates here used to assert.
      translated.value = true;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(key.currentState, same(state));
      expect(state.controller.offset, 500);
      expect(
        tester.getTopLeft(find.byKey(_markerKey)).dy,
        closeTo(markerTop, 1),
      );

      state.resizeDescendant(250);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(state.controller.offset, closeTo(700, 1));
      expect(
        tester.getTopLeft(find.byKey(_markerKey)).dy,
        closeTo(markerTop, 1),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('is a direct pass-through outside the task scroll scope', (
    tester,
  ) async {
    const childKey = Key('pass-through-child');
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Align(
          alignment: Alignment.topLeft,
          child: ViewportStableAnimatedSize(
            key: _animatedSizeKey,
            child: SizedBox(key: childKey, width: 120, height: 80),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(_animatedSizeKey),
        matching: find.byType(AnimatedSize),
      ),
      findsNothing,
    );
    expect(tester.getSize(find.byKey(childKey)), const Size(120, 80));
  });

  for (final scenario in [
    (
      name: 'grows',
      initialHeight: 50.0,
      finalHeight: 250.0,
      initialOffset: 500.0,
      finalOffset: 700.0,
    ),
    (
      name: 'shrinks',
      initialHeight: 250.0,
      finalHeight: 50.0,
      initialOffset: 700.0,
      finalOffset: 500.0,
    ),
  ]) {
    testWidgets(
      'pins later content before paint while an off-screen region '
      '${scenario.name} from a descendant-only rebuild',
      (tester) async {
        final paintedMarkerTops = <double>[];
        final key = GlobalKey<_StableSizeHarnessState>();
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            _StableSizeHarness(
              key: key,
              initialHeight: scenario.initialHeight,
              onMarkerPaint: paintedMarkerTops.add,
            ),
          ),
        );
        await tester.pump();

        final state = key.currentState!
          ..controller.jumpTo(scenario.initialOffset);
        await tester.pump();
        final markerTop = tester.getTopLeft(find.byKey(_markerKey)).dy;
        paintedMarkerTops.clear();

        state.resizeDescendant(scenario.finalHeight);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));

        final animatedHeight = tester
            .getSize(find.byKey(_animatedSizeKey))
            .height;
        final lowerHeight = scenario.initialHeight < scenario.finalHeight
            ? scenario.initialHeight
            : scenario.finalHeight;
        final upperHeight = scenario.initialHeight > scenario.finalHeight
            ? scenario.initialHeight
            : scenario.finalHeight;
        expect(
          animatedHeight,
          inExclusiveRange(lowerHeight, upperHeight),
        );
        expect(
          tester.getTopLeft(find.byKey(_markerKey)).dy,
          closeTo(markerTop, 1),
        );
        expect(paintedMarkerTops.last, closeTo(markerTop, 1));

        await tester.pump(const Duration(milliseconds: 180));
        expect(
          tester.getSize(find.byKey(_animatedSizeKey)).height,
          scenario.finalHeight,
        );
        expect(
          tester.getTopLeft(find.byKey(_markerKey)).dy,
          closeTo(markerTop, 1),
        );
        expect(
          state.controller.offset,
          closeTo(scenario.finalOffset, 1),
        );
      },
    );
  }

  testWidgets('also stabilizes a parent-driven wrapper update', (
    tester,
  ) async {
    final key = GlobalKey<_StableSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_StableSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(500);
    await tester.pump();
    final markerTop = tester.getTopLeft(find.byKey(_markerKey)).dy;

    state.rebuildWithHeight(250);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(state.controller.offset, closeTo(700, 1));
    expect(tester.getTopLeft(find.byKey(_markerKey)).dy, closeTo(markerTop, 1));
  });

  testWidgets(
    'ignores an unrelated extent shrink below the anchored content',
    (tester) async {
      final paintedMarkerTops = <double>[];
      final key = GlobalKey<_StableSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _StableSizeHarness(key: key, onMarkerPaint: paintedMarkerTops.add),
        ),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(500);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_markerKey)).dy;
      final maxExtentBefore = state.controller.position.maxScrollExtent;
      paintedMarkerTops.clear();

      state.resizeDescendantAndTail(
        descendantHeight: 250,
        tailHeight: 1580,
      );
      await tester.pump();
      for (var frame = 0; frame < 3; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester.getTopLeft(find.byKey(_markerKey)).dy,
          closeTo(markerTop, 1),
          reason: 'visible content moved during animation frame $frame',
        );
      }

      expect(paintedMarkerTops, isNotEmpty);
      expect(
        paintedMarkerTops.every((top) => (top - markerTop).abs() <= 1),
        isTrue,
      );
      expect(state.controller.offset, closeTo(700, 1));
      expect(
        state.controller.position.maxScrollExtent - maxExtentBefore,
        closeTo(180, 1),
      );
    },
  );

  testWidgets(
    'does not double-count a reported shrink when content below also shrinks',
    (tester) async {
      final paintedMarkerTops = <double>[];
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _ReportedSizeHarness(
            key: key,
            initialHeight: 250,
            onMarkerPaint: paintedMarkerTops.add,
          ),
        ),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(1000);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
      paintedMarkerTops.clear();

      // The reported region models a checklist row collapsing above the
      // viewport. The tail models proposal/card content shrinking in the same
      // layout pass. The new max extent falls below the old offset, so Flutter
      // would normally range-correct first; the region delta must not then be
      // applied a second time to that already-clamped offset.
      state
        ..hold()
        ..resizeAndTail(
          height: 50,
          tailHeight: 800,
        );
      await tester.pump();

      expect(paintedMarkerTops, isNotEmpty);
      expect(
        paintedMarkerTops.every((top) => (top - markerTop).abs() <= 1),
        isTrue,
        reason: 'painted positions: $paintedMarkerTops',
      );
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 1),
      );
      expect(state.controller.offset, closeTo(800, 1));
      expect(state.controller.position.maxScrollExtent, closeTo(800, 1));
    },
  );

  testWidgets(
    'advances the held baseline across successive retained shrink deltas',
    (tester) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _ReportedSizeHarness(key: key, initialHeight: 250),
        ),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(1000);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

      state
        ..hold()
        ..resizeAndTail(height: 150, tailHeight: 800);
      await tester.pump();

      expect(state.controller.offset, closeTo(900, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );

      state.resize(50);
      await tester.pump();

      expect(state.controller.offset, closeTo(800, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );
    },
  );

  testWidgets(
    'retains trailing extent until the user scrolls into the real range',
    (tester) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(1000);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
      state
        ..hold()
        ..resizeTail(800);
      await tester.pump();

      // Card/proposal content below the anchor became shorter than the current
      // viewport position. Keep a virtual tail instead of clamping the page and
      // moving what the user is reading.
      expect(state.controller.offset, closeTo(1000, 0.1));
      expect(state.controller.position.maxScrollExtent, closeTo(1000, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );

      // A later content increase that reaches the held offset clears the
      // virtual floor immediately because the real extent can own it again.
      state.resizeTail(1200);
      await tester.pump();
      expect(state.controller.position.maxScrollExtent, closeTo(1090, 0.1));

      // Recreate the short-tail state to exercise the user-navigation release.
      state.resizeTail(800);
      await tester.pump();
      expect(state.controller.position.maxScrollExtent, closeTo(1000, 0.1));

      // Once deliberate navigation brings the offset inside the real extent,
      // the temporary tail is released without changing that offset.
      state.controller.jumpTo(600);
      await tester.pump();

      expect(state.controller.offset, closeTo(600, 0.1));
      expect(state.controller.position.maxScrollExtent, closeTo(690, 0.1));
    },
  );

  testWidgets('keeps scroll offset fixed when the growing region is visible', (
    tester,
  ) async {
    final key = GlobalKey<_StableSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_StableSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();
    final offsetBefore = state.controller.offset;
    final topBefore = tester.getTopLeft(find.byKey(_animatedSizeKey)).dy;

    state.resizeDescendant(250);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(state.controller.offset, offsetBefore);
    expect(
      tester.getTopLeft(find.byKey(_animatedSizeKey)).dy,
      closeTo(topBefore, 0.1),
    );
    expect(
      tester.getSize(find.byKey(_animatedSizeKey)).height,
      inExclusiveRange(50, 250),
    );
  });

  // A zero-length AnimatedSize finishes inside its own layout and dirties
  // itself there, which the framework rejects.
  testWidgets('under reduced motion a region takes its new height at once, '
      'without animating', (tester) async {
    final key = GlobalKey<_StableSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: _StableSizeHarness(key: key),
          ),
        ),
      ),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();
    state.resizeDescendant(250);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(_animatedSizeKey)).height, 250);
    expect(find.byType(AnimatedSize), findsNothing);
  });

  // The two shapes differ in widget type, so without a shared key the
  // child would be torn down and built again on every switch.
  testWidgets('the child keeps its state when the motion preference '
      'changes, either way', (tester) async {
    final key = GlobalKey<_StableSizeHarnessState>();
    final reduceMotion = ValueNotifier<bool>(false);
    addTearDown(reduceMotion.dispose);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        ValueListenableBuilder<bool>(
          valueListenable: reduceMotion,
          builder: (context, reduce, _) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
            child: _StableSizeHarness(key: key),
          ),
        ),
      ),
    );
    await tester.pump();
    final content = find.descendant(
      of: find.byKey(_animatedSizeKey),
      matching: find.byType(ValueListenableBuilder<double>),
    );
    final state = tester.state(content);

    reduceMotion.value = true;
    await tester.pump();
    expect(find.byType(AnimatedSize), findsNothing);
    expect(tester.state(content), same(state));

    reduceMotion.value = false;
    await tester.pump();
    expect(find.byType(AnimatedSize), findsOneWidget);
    expect(tester.state(content), same(state));
  });

  testWidgets('does not fight an active user scroll', (tester) async {
    final key = GlobalKey<_StableSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_StableSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(500);
    await tester.pump();
    state.controller.position.isScrollingNotifier.value = true;
    final offsetDuringDrag = state.controller.offset;
    final markerTopBeforeResize = tester.getTopLeft(find.byKey(_markerKey)).dy;

    state.resizeDescendant(250);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(state.controller.offset, offsetDuringDrag);
    expect(
      tester.getTopLeft(find.byKey(_markerKey)).dy,
      greaterThan(markerTopBeforeResize),
    );
    state.controller.position.isScrollingNotifier.value = false;
  });

  testWidgets(
    'pins later content before paint across successive reported size changes',
    (tester) async {
      final paintedMarkerTops = <double>[];
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _ReportedSizeHarness(
            key: key,
            onMarkerPaint: paintedMarkerTops.add,
          ),
        ),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(300);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
      paintedMarkerTops.clear();

      state
        ..hold()
        ..resize(150);
      await tester.pump();

      expect(state.controller.offset, closeTo(400, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );
      expect(paintedMarkerTops.last, closeTo(markerTop, 0.1));

      state.resize(300);
      await tester.pump();

      expect(state.controller.offset, closeTo(550, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );
      expect(
        paintedMarkerTops.every((top) => (top - markerTop).abs() <= 0.1),
        isTrue,
      );

      state.resize(200);
      await tester.pump();

      expect(state.controller.offset, closeTo(450, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );
    },
  );

  testWidgets('reported size changes stop anchoring after a user scroll', (
    tester,
  ) async {
    final key = GlobalKey<_ReportedSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();
    state.hold();
    state.controller.jumpTo(340);
    await tester.pump();
    final markerTopAfterScroll = tester
        .getTopLeft(find.byKey(_reportedMarkerKey))
        .dy;

    state.resize(150);
    await tester.pump();

    expect(state.controller.offset, 340);
    expect(
      tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
      closeTo(markerTopAfterScroll + 100, 0.1),
    );
  });

  testWidgets('an adopted external correction keeps the hold anchoring', (
    tester,
  ) async {
    final key = GlobalKey<_ReportedSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();
    state.hold();

    // A cooperating post-frame anchor (ScrollAnchor) announces its jump
    // before making it, so the offset change must not read as a user scroll.
    expect(state.controller.ownsOffset(300), isTrue);
    expect(state.controller.ownsOffset(340), isFalse);
    state.controller
      ..adoptCorrection(340)
      ..jumpTo(340);
    await tester.pump();
    expect(state.controller.ownsOffset(340), isTrue);
    final markerTopAfterJump = tester
        .getTopLeft(find.byKey(_reportedMarkerKey))
        .dy;

    // A reported grow after the adopted jump is still consumed pre-paint:
    // the offset compensates and the marker stays put — the hold survived.
    state.resize(150);
    await tester.pump();

    expect(state.controller.offset, closeTo(440, 0.1));
    expect(
      tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
      closeTo(markerTopAfterJump, 0.1),
    );
  });

  testWidgets('adoptCorrection without an active hold does not arm anchoring', (
    tester,
  ) async {
    final key = GlobalKey<_ReportedSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();

    state.controller.adoptCorrection(300);
    expect(state.controller.ownsOffset(300), isFalse);

    state.resize(150);
    await tester.pump();

    expect(state.controller.offset, 300);
  });

  testWidgets('sub-pixel offset noise does not release the hold', (
    tester,
  ) async {
    final key = GlobalKey<_ReportedSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();
    state.hold();
    state.controller.jumpTo(300.75);
    await tester.pump();
    final markerTopBeforeResize = tester
        .getTopLeft(find.byKey(_reportedMarkerKey))
        .dy;

    state.resize(150);
    await tester.pump();

    expect(state.controller.offset, closeTo(400.75, 0.1));
    expect(
      tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
      closeTo(markerTopBeforeResize, 0.1),
    );
  });

  group('a reported region fully above the viewport, with no hold armed', () {
    // The AI card band while the reader is further down the page: a rewritten
    // summary or a new proposal resizes it for reasons the page never hears
    // about, so nothing has armed a hold.
    for (final (name, resize) in [
      ('always-on', (_ReportedSizeHarnessState s) => s.resize(250)),
      (
        'offscreen-only',
        (_ReportedSizeHarnessState s) => s.resizeOffscreenRegion(200),
      ),
    ]) {
      testWidgets('$name: growth is absorbed before paint', (tester) async {
        final paintedMarkerTops = <double>[];
        final key = GlobalKey<_ReportedSizeHarnessState>();
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            _ReportedSizeHarness(
              key: key,
              onMarkerPaint: paintedMarkerTops.add,
            ),
          ),
        );
        await tester.pump();

        // Both regions end at 400; at 500 they are out of sight.
        final state = key.currentState!..controller.jumpTo(500);
        await tester.pump();
        final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
        paintedMarkerTops.clear();

        resize(state);
        await tester.pump();

        expect(state.controller.offset, closeTo(700, 0.1));
        expect(
          tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
          closeTo(markerTop, 0.1),
        );
        expect(paintedMarkerTops, isNotEmpty);
        expect(
          paintedMarkerTops.every((top) => (top - markerTop).abs() <= 1),
          isTrue,
          reason: 'painted positions: $paintedMarkerTops',
        );
      });
    }

    testWidgets('a shrink is absorbed, and a later scroll is not fought', (
      tester,
    ) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _ReportedSizeHarness(key: key, initialHeight: 250),
        ),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(800);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

      state.resize(50);
      await tester.pump();

      expect(state.controller.offset, closeTo(600, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );

      // The brief hold behind that correction must not pin the page.
      state.controller.jumpTo(650);
      await tester.pump();
      state.resizeTail(1700);
      await tester.pump();
      expect(state.controller.offset, 650);
    });

    testWidgets('a region still in view is left to reflow', (tester) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      // One pixel of the region is still showing.
      final state = key.currentState!..controller.jumpTo(399);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

      state.resize(250);
      await tester.pump();

      expect(state.controller.offset, 399);
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop + 200, 0.1),
      );
    });
  });

  testWidgets('reported size changes stop anchoring when the hold expires', (
    tester,
  ) async {
    final key = GlobalKey<_ReportedSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
    );
    await tester.pump();

    final state = key.currentState!..controller.jumpTo(300);
    await tester.pump();
    state.controller.hold(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 101));
    final markerTopBeforeResize = tester
        .getTopLeft(find.byKey(_reportedMarkerKey))
        .dy;

    state.resize(150);
    await tester.pump();

    expect(state.controller.offset, 300);
    expect(
      tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
      closeTo(markerTopBeforeResize + 100, 0.1),
    );
  });

  testWidgets(
    'an animated-size completion does not release an explicit region hold',
    (tester) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(400);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

      state
        ..hold()
        ..resizeAnimatedRegion(150);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(state.controller.offset, closeTo(500, 1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 1),
      );

      state.resize(150);
      await tester.pump();

      expect(state.controller.offset, closeTo(600, 1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 1),
      );
    },
  );

  testWidgets(
    'an automatic animated hold ignores a visible reported-region change',
    (tester) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(400);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

      state
        ..resizeAnimatedRegion(150)
        ..resize(150);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(state.controller.offset, closeTo(500, 1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop + 100, 1),
      );
    },
  );

  testWidgets('holds visible content while growing at the bottom extent', (
    tester,
  ) async {
    final paintedMarkerTops = <double>[];
    final key = GlobalKey<_StableSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        _StableSizeHarness(
          key: key,
          markerSpacer: 1200,
          onMarkerPaint: paintedMarkerTops.add,
        ),
      ),
    );
    await tester.pump();

    final state = key.currentState!;
    state.controller.jumpTo(state.controller.position.maxScrollExtent);
    await tester.pump();
    final markerTop = tester.getTopLeft(find.byKey(_markerKey)).dy;
    paintedMarkerTops.clear();

    state.resizeDescendant(250);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(tester.getTopLeft(find.byKey(_markerKey)).dy, closeTo(markerTop, 1));
    expect(paintedMarkerTops.last, closeTo(markerTop, 1));

    await tester.pump(const Duration(milliseconds: 180));
    expect(
      state.controller.offset,
      closeTo(state.controller.position.maxScrollExtent, 1),
    );
    expect(tester.getTopLeft(find.byKey(_markerKey)).dy, closeTo(markerTop, 1));
  });

  group('offscreen-only reported region', () {
    // Models the AI card band. Every accepted proposal collapses a row and so
    // shrinks the card; that shrink must move the content below it only while
    // the card is visible. Once the card is above the viewport the page arms
    // the hold with includeOffscreenRegions and the shrink is absorbed instead.

    testWidgets('is ignored while a plain explicit hold is armed', (
      tester,
    ) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      // The region starts at 400, so at 300 it sits inside the viewport.
      final state = key.currentState!..controller.jumpTo(300);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

      // A visible card: the collapse IS the reflow the user is watching, so
      // the page must not scroll under their pointer to hide it.
      state
        ..hold()
        ..resizeOffscreenRegion(200);
      await tester.pump();

      expect(state.controller.offset, closeTo(300, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop + 200, 0.1),
      );
    });

    testWidgets('is consumed pre-paint while an offscreen hold is armed', (
      tester,
    ) async {
      final paintedMarkerTops = <double>[];
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _ReportedSizeHarness(key: key, onMarkerPaint: paintedMarkerTops.add),
        ),
      );
      await tester.pump();

      // Give the region a height to shrink from, before any hold is armed.
      final state = key.currentState!..resizeOffscreenRegion(200);
      await tester.pump();
      state.controller.jumpTo(500);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
      paintedMarkerTops.clear();

      state
        ..holdOffscreen()
        ..resizeOffscreenRegion(100);
      await tester.pump();

      expect(state.controller.offset, closeTo(400, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );
      // No displaced frame was painted on the way.
      expect(paintedMarkerTops, isNotEmpty);
      expect(
        paintedMarkerTops.every((top) => (top - markerTop).abs() <= 1),
        isTrue,
        reason: 'painted positions: $paintedMarkerTops',
      );
    });

    testWidgets('sums with an always-on region into one pre-paint correction', (
      tester,
    ) async {
      // A confirm that both grows the checklist above the card and collapses a
      // proposal row inside it: the two deltas cancel, so nothing should move.
      final paintedMarkerTops = <double>[];
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _ReportedSizeHarness(
            key: key,
            initialHeight: 250,
            onMarkerPaint: paintedMarkerTops.add,
          ),
        ),
      );
      await tester.pump();

      final state = key.currentState!..resizeOffscreenRegion(200);
      await tester.pump();
      state.controller.jumpTo(500);
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
      paintedMarkerTops.clear();

      state
        ..holdOffscreen()
        ..resizeBothRegions(reported: 350, offscreen: 100);
      await tester.pump();

      expect(state.controller.offset, closeTo(500, 0.1));
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop, 0.1),
      );
      expect(paintedMarkerTops, isNotEmpty);
      expect(
        paintedMarkerTops.every((top) => (top - markerTop).abs() <= 1),
        isTrue,
        reason: 'painted positions: $paintedMarkerTops',
      );
    });

    testWidgets(
      'shrinking at the bottom extent clamps instead of retaining phantom '
      'trailing extent',
      (tester) async {
        // The direct regression for the reported bug. Unreported, this shrink
        // made applyContentDimensions retain a phantom tail and pin the old
        // offset — which moves the visible content up by the row height and
        // leaves a blank band. Reported, the correction lands and the page
        // simply gets shorter.
        final key = GlobalKey<_ReportedSizeHarnessState>();
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
        );
        await tester.pump();

        final state = key.currentState!..resizeOffscreenRegion(200);
        await tester.pump();
        state.controller.jumpTo(state.controller.position.maxScrollExtent);
        await tester.pump();
        final maxBefore = state.controller.position.maxScrollExtent;
        final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

        state
          ..holdOffscreen()
          ..resizeOffscreenRegion(100);
        await tester.pump();

        expect(
          state.controller.position.maxScrollExtent,
          closeTo(maxBefore - 100, 0.1),
        );
        expect(
          state.controller.offset,
          closeTo(state.controller.position.maxScrollExtent, 0.1),
        );
        expect(
          tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
          closeTo(markerTop, 0.1),
        );
      },
    );

    testWidgets('does not accumulate deltas measured while no hold is armed', (
      tester,
    ) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      final state = key.currentState!..controller.jumpTo(500);
      await tester.pump();

      // Two unheld resizes: the reporter re-baselines each time, so arming
      // afterwards must start from the current height, not replay the history.
      state.resizeOffscreenRegion(200);
      await tester.pump();
      state.resizeOffscreenRegion(300);
      await tester.pump();

      final offsetBefore = state.controller.offset;
      state.holdOffscreen();
      await tester.pump();

      expect(state.controller.offset, closeTo(offsetBefore, 0.1));
    });

    testWidgets('is no longer admitted once the offscreen hold has expired', (
      tester,
    ) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      await tester.pump();

      final state = key.currentState!..resizeOffscreenRegion(200);
      await tester.pump();
      state.controller.jumpTo(500);
      await tester.pump();

      state.holdOffscreen(duration: const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 101));

      // A plain hold must not inherit the expired hold's offscreen permission.
      state
        ..hold()
        ..resizeOffscreenRegion(100);
      await tester.pump();

      expect(state.controller.offset, closeTo(500, 0.1));
    });
  });

  group('a region out of sight, while the page is moving', () {
    testWidgets('a drag moves the content by the finger and nothing else', (
      tester,
    ) async {
      final key = GlobalKey<_ReportedSizeHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
      );
      final state = key.currentState!..controller.jumpTo(500);
      await tester.pump();

      final gesture = await tester.startGesture(const Offset(200, 300));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;
      expect(state.controller.position.isScrollingNotifier.value, isTrue);

      // The card grows in the frame of the next finger move, and the one
      // after finds the drag undisturbed.
      state.resize(250);
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop - 20, 0.1),
      );
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
        closeTo(markerTop - 40, 0.1),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a fling carries on over a change of height', (tester) async {
      final key = GlobalKey<_StableColumnHarnessState>();
      List<(String, double)> blocks(double height) => [
        ('a', height),
        ('reading', 1000),
      ];
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _StableColumnHarness(key: key, initialBlocks: blocks(100)),
        ),
      );
      final state = key.currentState!..controller.jumpTo(400);
      await tester.pump();
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -60),
        800,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final reading = find.byKey(const ValueKey('reading'));
      var top = tester.getTopLeft(reading).dy;
      for (final height in [200.0, 300.0, 200.0, 100.0, 100.0]) {
        state.show(blocks(height));
        await tester.pump(const Duration(milliseconds: 16));
        final moved = tester.getTopLeft(reading).dy - top;
        // At this speed a fling covers less than 20 px a frame.
        expect(moved, inExclusiveRange(-20, 0));
        top += moved;
      }
      await tester.pumpAndSettle();
    });
  });

  testWidgets('a height easing by less than a pixel a frame does not creep', (
    tester,
  ) async {
    final key = GlobalKey<_ReportedSizeHarnessState>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(_ReportedSizeHarness(key: key)),
    );
    final state = key.currentState!..controller.jumpTo(500);
    await tester.pump();
    final markerTop = tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy;

    for (var frame = 1; frame <= 40; frame++) {
      state.resize(50 + frame * 0.5);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(state.controller.offset, closeTo(520, 0.1));
    expect(
      tester.getTopLeft(find.byKey(_reportedMarkerKey)).dy,
      closeTo(markerTop, 0.1),
    );
  });

  group('ViewportStableColumn', () {
    // 56 px of pinned bar, then blocks a, b (100 px each) and the reader's
    // content, then the sliver after the column.
    Future<_StableColumnHarnessState> pumpAt(
      WidgetTester tester,
      double offset, {
      List<(String, double)> blocks = const [
        ('a', 100),
        ('b', 100),
        ('reading', 300),
      ],
    }) async {
      final key = GlobalKey<_StableColumnHarnessState>();
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          _StableColumnHarness(key: key, initialBlocks: blocks),
        ),
      );
      final state = key.currentState!..controller.jumpTo(offset);
      await tester.pump();
      return state;
    }

    double topOf(WidgetTester tester, String id) =>
        tester.getTopLeft(find.byKey(ValueKey(id))).dy;

    for (final (name, blocks) in [
      ('grows', [('a', 180.0), ('b', 100.0), ('reading', 300.0)]),
      ('shrinks', [('a', 20.0), ('b', 100.0), ('reading', 300.0)]),
      (
        'appears',
        [('new', 80.0), ('a', 100.0), ('b', 100.0), ('reading', 300.0)],
      ),
      ('leaves', [('b', 100.0), ('reading', 300.0)]),
    ]) {
      testWidgets('a block out of sight that $name moves nothing on screen', (
        tester,
      ) async {
        final state = await pumpAt(tester, 250);
        final reading = topOf(tester, 'reading');
        final after = topOf(tester, 'after');

        state.show(blocks);
        await tester.pump();

        expect(topOf(tester, 'reading'), closeTo(reading, 0.1));
        expect(topOf(tester, 'after'), closeTo(after, 0.1));
      });
    }

    testWidgets('the whole column out of sight holds what follows it', (
      tester,
    ) async {
      final state = await pumpAt(tester, 700);
      final after = topOf(tester, 'after');

      state.show([('a', 100), ('b', 260), ('reading', 300), ('new', 40)]);
      await tester.pump();

      expect(topOf(tester, 'after'), closeTo(after, 0.1));
      expect(state.controller.offset, closeTo(900, 0.1));
    });

    testWidgets('a block behind the pinned bar counts as out of sight', (
      tester,
    ) async {
      // 'a' ends 30 px below the viewport's top edge, under the 56 px bar.
      final state = await pumpAt(tester, 126);
      final reading = topOf(tester, 'reading');

      state.show([('a', 180), ('b', 100), ('reading', 300)]);
      await tester.pump();

      expect(topOf(tester, 'reading'), closeTo(reading, 0.1));
    });

    testWidgets('a block in view reflows what is under it', (tester) async {
      final state = await pumpAt(tester, 0);
      final a = topOf(tester, 'a');
      final reading = topOf(tester, 'reading');

      state.show([('a', 180), ('b', 100), ('reading', 300)]);
      await tester.pump();

      expect(state.controller.offset, 0);
      expect(topOf(tester, 'a'), a);
      expect(topOf(tester, 'reading'), closeTo(reading + 80, 0.1));
    });
  });

  group('ViewportStableSliver', () {
    for (final (name, offset, moved) in [
      ('folded, a new extent moves nothing', 300.0, 0.0),
      ('open, it reflows what is under it', 20.0, 90.0),
    ]) {
      testWidgets(name, (tester) async {
        final key = GlobalKey<_StableColumnHarnessState>();
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            _StableColumnHarness(
              key: key,
              initialBlocks: const [('a', 100), ('reading', 300)],
              barExtent: 200,
            ),
          ),
        );
        final state = key.currentState!..controller.jumpTo(offset);
        await tester.pump();
        final reading = tester
            .getTopLeft(find.byKey(const ValueKey('reading')))
            .dy;

        state.resizeBar(290);
        await tester.pump();

        expect(
          tester.getTopLeft(find.byKey(const ValueKey('reading'))).dy,
          closeTo(reading + moved, 0.1),
        );
      });
    }
  });
}

/// A pinned bar in a [ViewportStableSliver] over a [ViewportStableColumn] of
/// keyed blocks, and one more sliver after them.
class _StableColumnHarness extends StatefulWidget {
  const new({
    required this.initialBlocks,
    this.barExtent = kToolbarHeight,
    super.key,
  });

  final List<(String, double)> initialBlocks;
  final double barExtent;

  @override
  State<_StableColumnHarness> createState() => _StableColumnHarnessState();
}

class _StableColumnHarnessState extends State<_StableColumnHarness> {
  final controller = ViewportStableScrollController();
  late List<(String, double)> _blocks = widget.initialBlocks;
  late double _barExtent = widget.barExtent;

  void show(List<(String, double)> blocks) => setState(() => _blocks = blocks);

  void resizeBar(double extent) => setState(() => _barExtent = extent);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SizedBox(
      height: 600,
      child: CustomScrollView(
        controller: controller,
        slivers: [
          ViewportStableSliver(
            controller: controller,
            child: SliverAppBar(
              pinned: true,
              primary: false,
              expandedHeight: _barExtent,
            ),
          ),
          SliverToBoxAdapter(
            child: ViewportStableColumn(
              controller: controller,
              children: [
                for (final (id, height) in _blocks)
                  SizedBox(key: ValueKey(id), height: height),
              ],
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(key: ValueKey('after'), height: 2000),
          ),
        ],
      ),
    ),
  );
}

const _animatedSizeKey = Key('stable-animated-size');
const _markerKey = Key('stable-marker');
const _reportedMarkerKey = Key('reported-stable-marker');

class _StableSizeHarness extends StatefulWidget {
  const new({
    this.initialHeight = 50,
    this.markerSpacer = 0,
    this.onMarkerPaint,
    super.key,
  });

  final double initialHeight;
  final double markerSpacer;
  final ValueChanged<double>? onMarkerPaint;

  @override
  State<_StableSizeHarness> createState() => _StableSizeHarnessState();
}

class _StableSizeHarnessState extends State<_StableSizeHarness> {
  final ViewportStableScrollController controller =
      ViewportStableScrollController();
  late final ValueNotifier<double> height;
  late final ValueNotifier<double> tailHeight;

  @override
  void initState() {
    super.initState();
    height = ValueNotifier(widget.initialHeight);
    tailHeight = ValueNotifier(1600 - widget.markerSpacer);
  }

  // ignore: use_setters_to_change_properties
  void resizeDescendant(double value) => height.value = value;

  void resizeDescendantAndTail({
    required double descendantHeight,
    required double tailHeight,
  }) {
    height.value = descendantHeight;
    this.tailHeight.value = tailHeight;
  }

  void rebuildWithHeight(double value) {
    height.value = value;
    setState(() {});
  }

  @override
  void dispose() {
    height.dispose();
    tailHeight.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        height: 600,
        child: TaskScrollStabilityScope(
          controller: controller,
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              children: [
                const SizedBox(height: 400),
                ViewportStableAnimatedSize(
                  key: _animatedSizeKey,
                  child: ValueListenableBuilder<double>(
                    valueListenable: height,
                    builder: (context, value, child) {
                      return SizedBox(height: value);
                    },
                  ),
                ),
                SizedBox(height: widget.markerSpacer),
                PaintPositionRecorder(
                  onPaint: widget.onMarkerPaint,
                  child: const SizedBox(key: _markerKey, height: 40),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: tailHeight,
                  builder: (context, value, child) => SizedBox(height: value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportedSizeHarness extends StatefulWidget {
  const new({
    this.initialHeight = 50,
    this.onMarkerPaint,
    super.key,
  });

  final double initialHeight;
  final ValueChanged<double>? onMarkerPaint;

  @override
  State<_ReportedSizeHarness> createState() => _ReportedSizeHarnessState();
}

class _ReportedSizeHarnessState extends State<_ReportedSizeHarness> {
  final controller = ViewportStableScrollController();
  late final ValueNotifier<double> height;
  final animatedRegionHeight = ValueNotifier<double>(50);

  /// Models the AI card band: reported only while the page says the region is
  /// off-screen. Zero by default so it contributes nothing to the content
  /// height the other tests' offset and extent expectations are built on.
  final offscreenRegionHeight = ValueNotifier<double>(0);
  final tailHeight = ValueNotifier<double>(1600);

  @override
  void initState() {
    super.initState();
    height = ValueNotifier(widget.initialHeight);
  }

  void hold() => controller.hold(const Duration(seconds: 2));

  void holdOffscreen({Duration duration = const Duration(seconds: 2)}) =>
      controller.hold(duration, includeOffscreenRegions: true);

  // ignore: use_setters_to_change_properties
  void resize(double value) => height.value = value;

  void resizeAndTail({required double height, required double tailHeight}) {
    this.height.value = height;
    this.tailHeight.value = tailHeight;
  }

  // ignore: use_setters_to_change_properties
  void resizeTail(double value) => tailHeight.value = value;

  // ignore: use_setters_to_change_properties
  void resizeAnimatedRegion(double value) => animatedRegionHeight.value = value;

  // ignore: use_setters_to_change_properties
  void resizeOffscreenRegion(double value) =>
      offscreenRegionHeight.value = value;

  void resizeBothRegions({
    required double reported,
    required double offscreen,
  }) {
    height.value = reported;
    offscreenRegionHeight.value = offscreen;
  }

  @override
  void dispose() {
    height.dispose();
    animatedRegionHeight.dispose();
    offscreenRegionHeight.dispose();
    tailHeight.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        height: 600,
        child: TaskScrollStabilityScope(
          controller: controller,
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              children: [
                const SizedBox(height: 300, width: double.infinity),
                ViewportStableAnimatedSize(
                  child: ValueListenableBuilder<double>(
                    valueListenable: animatedRegionHeight,
                    builder: (context, value, child) => SizedBox(height: value),
                  ),
                ),
                const SizedBox(height: 50),
                ViewportStableSizeReporter(
                  child: ValueListenableBuilder<double>(
                    valueListenable: height,
                    builder: (context, value, child) => SizedBox(height: value),
                  ),
                ),
                ViewportStableSizeReporter(
                  offscreenOnly: true,
                  child: ValueListenableBuilder<double>(
                    valueListenable: offscreenRegionHeight,
                    builder: (context, value, child) => SizedBox(height: value),
                  ),
                ),
                PaintPositionRecorder(
                  onPaint: widget.onMarkerPaint,
                  child: const SizedBox(key: _reportedMarkerKey, height: 40),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: tailHeight,
                  builder: (context, value, child) => SizedBox(height: value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
