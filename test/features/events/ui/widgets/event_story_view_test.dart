import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/ui/widgets/event_story_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

EventSummaryPage _slide(double seconds) => EventSummaryPage(
  size: const Size(360, 640),
  ground: Colors.black,
  marks: const [],
  seconds: seconds,
);

void main() {
  late ui.Image image;
  late List<ui.Image> drawn;

  Future<void> pump(
    WidgetTester tester, {
    int first = 0,
    int count = 3,
    bool isCalm = false,
    Future<ui.Image> Function(EventSummaryPage page)? draw,
  }) async {
    image = (await tester.runAsync(
      () => createTestImage(width: 10, height: 14, cache: false),
    ))!;
    addTearDown(image.dispose);
    drawn = [];
    await tester.pumpWidget(
      makeTestableWidget2(
        EventStoryView(
          slides: [for (var i = 0; i < count; i++) _slide(2)],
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

  testWidgets('says so if one cannot be drawn', (tester) async {
    await pump(tester, draw: (_) => Future.error(StateError('no')));
    expect(find.byIcon(LottiIcons.imageBroken), findsOneWidget);
  });
}
