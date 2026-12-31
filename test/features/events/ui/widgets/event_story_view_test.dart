import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/ui/widgets/event_story_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

EventSummaryPage _slide(double seconds, {EventSlideFlight? flight}) =>
    EventSummaryPage(
      size: const Size(360, 640),
      ground: Colors.black,
      marks: const [],
      seconds: seconds,
      flight: flight,
    );

void main() {
  late ui.Image image;
  late List<ui.Image> drawn;
  final painted = <EventSummaryPage>[];

  Future<void> pump(
    WidgetTester tester, {
    int first = 0,
    int count = 3,
    bool isCalm = false,
    List<EventSummaryPage>? slides,
    Future<ui.Image> Function(EventSummaryPage page)? draw,
  }) async {
    painted.clear();
    image = (await tester.runAsync(
      () => createTestImage(width: 10, height: 14, cache: false),
    ))!;
    addTearDown(image.dispose);
    drawn = [];
    await tester.pumpWidget(
      makeTestableWidget2(
        EventStoryView(
          slides: slides ?? [for (var i = 0; i < count; i++) _slide(2)],
          painterOf: (page) {
            painted.add(page);
            return _NoPainter();
          },
          first: first,
          draw:
              draw ??
              (_) async {
                drawn.add(image.clone());
                return drawn.last;
              },
        ),
        mediaQueryData: MediaQueryData(disableAnimations: isCalm),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Finder at(int slide) => find.bySemanticsLabel('Slide $slide of 3');

  testWidgets('plays from the slide it was opened at to the end', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, first: 1);
    expect(at(2), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    expect(at(3), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byTooltip('Play'), findsOneWidget);

    // And then once more from the beginning.
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump();
    expect(at(1), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('draws what stands on a slide apart from it', (tester) async {
    final asked = <EventSummaryPage>[];
    final slide = EventSummaryPage(
      size: eventSlideSize,
      ground: Colors.black,
      marks: [WordsMark(TextPainter(), Offset.zero)],
      seconds: 1,
    );
    await pump(
      tester,
      slides: [slide, slide, slide],
      draw: (page) async {
        asked.add(page);
        return image.clone();
      },
    );
    expect(
      asked.map((it) => it.marks.length),
      unorderedEquals([0, 1, 0, 1]),
    );
    // Words of both slides while they go over into each other.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
    expect(find.byIcon(LottiIcons.imageBroken), findsNothing);
  });

  testWidgets('waits until it is told to where no movement is wanted', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, isCalm: true);
    await tester.pump(const Duration(seconds: 5));
    expect(at(1), findsOneWidget);
    expect(find.byTooltip('Play'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the buttons go from slide to slide', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, isCalm: true);
    for (final (button, slide) in [
      ('Next image', 2),
      ('Next image', 3),
      ('Next image', 3),
      ('Previous image', 2),
    ]) {
      await tester.tap(find.byTooltip(button));
      await tester.pump();
      await tester.pump();
      expect(at(slide), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('keeps no more pictures than it needs', (tester) async {
    await pump(tester, count: 6, isCalm: true);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Next image'));
      await tester.pump();
      await tester.pump();
    }
    expect(drawn.length, greaterThan(5));
    expect(
      drawn.where((it) => !it.debugDisposed).length,
      lessThanOrEqualTo(2),
    );
    await tester.pumpWidget(const SizedBox());
    expect(drawn.every((it) => it.debugDisposed), isTrue);
  });

  testWidgets('flies over a map, and then shows it as it stands', (
    tester,
  ) async {
    final times = <double>[];
    final slides = [
      _slide(2),
      _slide(
        4,
        flight: (
          seconds: 2.0,
          at: (time) {
            times.add(time);
            return EventSummaryPage(
              size: eventSlideSize,
              ground: Colors.black,
              marks: [
                ShadeMark(
                  Offset.zero & eventSlideSize,
                  const LinearGradient(colors: [Colors.black, Colors.black]),
                ),
                WordsMark(TextPainter(), Offset.zero),
              ],
            );
          },
        ),
      ),
      _slide(2),
    ];
    await pump(tester, slides: slides);
    await tester.pump(const Duration(milliseconds: 1));
    expect(times, isEmpty);
    // While the first goes over into it, its words are not there yet.
    await tester.pump(const Duration(milliseconds: 1650));
    expect(times, isNotEmpty);
    expect(painted.where((it) => it.front != null), isEmpty);
    expect(painted, isNotEmpty);

    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(times, [...times]..sort());
    expect(times.last, greaterThan(1.4));
    expect(painted.where((it) => it.back.marks.isEmpty), isNotEmpty);

    await tester.pump(const Duration(seconds: 1));
    final flown = times.length;
    await tester.pump(const Duration(milliseconds: 100));
    expect(times, hasLength(flown));
  });

  testWidgets('waits for a slide that is still drawn', (tester) async {
    final slow = Completer<ui.Image>();
    await pump(tester, draw: (_) => slow.future);
    expect(find.byType(DesignSystemSpinner), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    final late = image.clone();
    slow.complete(late);
    await tester.pump();
    expect(late.debugDisposed, isTrue);
  });

  testWidgets('shows one that is drawn while the next is not', (tester) async {
    final semantics = tester.ensureSemantics();
    final slow = Completer<ui.Image>();
    var asked = 0;
    await pump(
      tester,
      draw: (_) => ++asked == 2 ? slow.future : Future.syncValue(image.clone()),
    );
    expect(find.byType(DesignSystemSpinner), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    // It waits where it would go over into the next.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(at(1), findsOneWidget);
    expect(find.byType(DesignSystemSpinner), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);

    slow.complete(image.clone());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(at(2), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('one that cannot be drawn is the only one, and tried again', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final broken = find.byIcon(LottiIcons.imageBroken);
    var asked = 0;
    await pump(
      tester,
      draw: (_) => ++asked == 2
          ? Future.error(StateError('no'))
          : Future.syncValue(image.clone()),
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(broken, findsNothing);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // It does not go on without it, nor pretend to.
    expect(at(1), findsOneWidget);
    expect(find.byTooltip('Play'), findsOneWidget);

    Future<void> tap(String button) async {
      await tester.tap(find.byTooltip(button));
      await tester.pump();
      await tester.pump();
    }

    await tap('Next image');
    expect(broken, findsOneWidget);
    await tap('Next image');
    expect(at(3), findsOneWidget);
    expect(broken, findsNothing);
    await tap('Previous image');
    expect(at(2), findsOneWidget);
    expect(broken, findsNothing);
    semantics.dispose();
  });

  testWidgets('plays at its own speed where no movement is wanted', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    final semantics = tester.ensureSemantics();
    await pump(tester, isCalm: true);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(at(1), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('says so if one cannot be drawn', (tester) async {
    await pump(tester, draw: (_) => Future.error(StateError('no')));
    expect(find.byIcon(LottiIcons.imageBroken), findsOneWidget);
  });
}

class _NoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_NoPainter old) => false;
}
