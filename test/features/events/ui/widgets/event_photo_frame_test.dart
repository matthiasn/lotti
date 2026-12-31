import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/photo_window.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_frame.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

const _path = '/photos/clock.jpg';

void main() {
  /// Opens the page on a photo of [width] by two thirds of that. What the user
  /// framed is in the list once the page is closed.
  Future<List<EventPhotoFramed?>> open(
    WidgetTester tester, {
    int width = 3000,
    EventPhotoReader? read,
    String? title,
    bool isCrop = false,
    bool canSwitch = false,
    bool canUnframe = true,
    Rect? crop,
    Rect? detail,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final photo = (await tester.runAsync(
      () => createTestImage(width: width, height: width * 2 ~/ 3, cache: false),
    ))!;
    addTearDown(photo.dispose);
    final framed = <EventPhotoFramed?>[];
    await tester.pumpWidget(
      makeTestableWidget2(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => framed.add(
              await EventPhotoFrame.show(
                context,
                EventPhotoFrame(
                  path: _path,
                  read: read ?? (_, _) => Future.syncValue(photo.clone()),
                  title: title,
                  isCrop: isCrop,
                  canSwitch: canSwitch,
                  canUnframe: canUnframe,
                  crop: crop,
                  detail: detail,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(400, 900)),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return framed;
  }

  Finder photo() => find.byWidgetPredicate(
    (it) => it is Semantics && it.properties.slider == true,
  );

  Future<void> close(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Drags from a point of the photo, in its fractions, by some of it.
  Future<void> drag(WidgetTester tester, Offset from, Offset by) async {
    final box = tester.getRect(photo());
    final finger = await tester.startGesture(
      box.topLeft + Offset(from.dx * box.width, from.dy * box.height),
      // A mouse has no slop to speak of.
      kind: ui.PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(by.dx * box.width, by.dy * box.height) / 10);
      await tester.pump();
    }
    await finger.up();
    await tester.pump();
  }

  Matcher near(Rect rect, [double by = 0.02]) => isA<Rect>()
      .having((it) => it.left, 'left', closeTo(rect.left, by))
      .having((it) => it.top, 'top', closeTo(rect.top, by))
      .having((it) => it.right, 'right', closeTo(rect.right, by))
      .having((it) => it.bottom, 'bottom', closeTo(rect.bottom, by));

  testWidgets('the frame goes where it is dragged, and no further', (
    tester,
  ) async {
    final framed = await open(tester, title: 'the clock');
    expect(find.text('the clock'), findsOneWidget);
    await drag(tester, const Offset(0.5, 0.5), const Offset(0.1, -0.1));
    await close(tester, 'Done');
    expect(framed.single!.isCrop, isFalse);
    expect(
      framed.single!.window,
      near(const Rect.fromLTWH(0.35, 0.15, 0.5, 0.5)),
    );

    final far = await open(tester);
    await drag(tester, const Offset(0.5, 0.5), const Offset(0.9, 0.9));
    await close(tester, 'Done');
    expect(
      far.single!.window,
      near(const Rect.fromLTWH(0.5, 0.5, 0.5, 0.5), 1e-6),
    );
  });

  testWidgets('each corner can be held, the one across stays', (tester) async {
    const start = Rect.fromLTRB(0.25, 0.25, 0.75, 0.75);
    for (final (from, by, end) in [
      (start.topLeft, const Offset(-0.1, 0.1), (0.15, 0.35, 0.75, 0.75)),
      (start.topRight, const Offset(0.1, 0.1), (0.25, 0.35, 0.85, 0.75)),
      (start.bottomLeft, const Offset(0.1, 0.1), (0.35, 0.25, 0.75, 0.85)),
      (start.bottomRight, const Offset(-0.1, 0.1), (0.25, 0.25, 0.65, 0.85)),
      // Not through the one across.
      (start.bottomRight, const Offset(-0.9, 0), (0.25, 0.25, 0.49, 0.85)),
    ]) {
      final framed = await open(tester, detail: start);
      await drag(tester, from, by);
      await close(tester, 'Done');
      final (left, top, right, bottom) = end;
      expect(
        framed.single!.window,
        near(Rect.fromLTRB(left, top, right, bottom)),
        reason: '$from by $by',
      );
    }
  });

  testWidgets('two fingers make it larger and smaller', (tester) async {
    final framed = await open(tester);
    final middle = tester.getCenter(photo());
    final left = await tester.startGesture(middle - const Offset(60, 0));
    final right = await tester.startGesture(middle + const Offset(60, 0));
    for (var i = 0; i < 10; i++) {
      await left.moveBy(const Offset(3, 0));
      await right.moveBy(const Offset(-3, 0));
      await tester.pump();
    }
    await left.up();
    await right.up();
    await close(tester, 'Done');
    final window = framed.single!.window!;
    expect(window.width, inExclusiveRange(0.2, 0.45));
    expect(window.center, within(distance: 0.03, from: const Offset(0.5, 0.5)));
  });

  testWidgets('all of it works with the keyboard', (tester) async {
    final framed = await open(tester);
    Future<void> press(LogicalKeyboardKey key, [int times = 1]) async {
      for (var i = 0; i < times; i++) {
        await tester.sendKeyEvent(key);
      }
      await tester.pump(const Duration(milliseconds: 500));
    }

    await press(LogicalKeyboardKey.arrowRight, 3);
    await press(LogicalKeyboardKey.arrowLeft);
    await press(LogicalKeyboardKey.arrowDown, 3);
    await press(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(LogicalKeyboardKey.arrowRight, 2);
    await press(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await press(LogicalKeyboardKey.equal);
    await press(LogicalKeyboardKey.minus);
    await press(LogicalKeyboardKey.keyQ);
    expect(framed, isEmpty);
    await press(LogicalKeyboardKey.enter);
    expect(
      framed.single!.window,
      near(const Rect.fromLTWH(0.29, 0.29, 0.54, 0.48), 1e-6),
    );

    final none = await open(tester);
    await press(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 500));
    expect(none, [null]);
    expect(find.byType(EventPhotoFrame), findsNothing);
  });

  testWidgets('a screen reader says how much is in, and changes it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final framed = await open(tester, title: 'the clock');
    SemanticsNode node() => tester.getSemantics(photo());
    expect(node().label, 'the clock');
    expect(node().value, '50 %');
    for (final (action, times) in [
      (ui.SemanticsAction.increase, 1),
      (ui.SemanticsAction.decrease, 2),
      (ui.SemanticsAction.scrollRight, 2),
      (ui.SemanticsAction.scrollLeft, 1),
      (ui.SemanticsAction.scrollDown, 2),
      (ui.SemanticsAction.scrollUp, 1),
    ]) {
      for (var i = 0; i < times; i++) {
        tester.semantics.performAction(
          find.semantics.byLabel('the clock').last,
          action,
        );
        await tester.pump();
      }
    }
    expect(node().value, '45 %');
    await close(tester, 'Done');
    expect(
      framed.single!.window!.center,
      within(distance: 1e-6, from: const Offset(0.55, 0.55)),
    );
    semantics.dispose();
  });

  testWidgets('says so where the photo is not sharp enough to go closer', (
    tester,
  ) async {
    final framed = await open(tester, width: 1800);
    bool isSaid() => tester
        .widget<Visibility>(
          find.ancestor(
            of: find.text('The photo is not sharp enough to go closer.'),
            matching: find.byType(Visibility),
          ),
        )
        .visible;
    expect(isSaid(), isFalse);
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.minus);
    }
    await tester.pump();
    expect(isSaid(), isTrue);
    await close(tester, 'Done');
    expect(framed.single!.window!.width, closeTo(0.4, 1e-6));
  });

  testWidgets('zooms or crops, each with the frame there was', (tester) async {
    const crop = Rect.fromLTWH(0.5, 0, 0.5, 1);
    const detail = Rect.fromLTWH(0.6, 0.2, 0.3, 0.3);
    Future<EventPhotoFramed?> after(List<String> taps) async {
      final framed = await open(
        tester,
        canSwitch: true,
        crop: crop,
        detail: detail,
      );
      for (final label in taps) {
        await close(tester, label);
      }
      return framed.single;
    }

    final zoomed = await after(['Done']);
    expect(zoomed!.isCrop, isFalse);
    expect(zoomed.window, near(detail, 1e-6));
    final cropped = await after(['Crop', 'Done']);
    expect(cropped!.isCrop, isTrue);
    expect(cropped.window, near(crop, 1e-6));
    expect(await after(['Show the whole photo']), (
      isCrop: false,
      window: null,
    ));
    expect(
      await after(['Crop', 'Show the whole photo']),
      (isCrop: true, window: null),
    );
  });

  testWidgets('of a cropped photo nothing else can be framed', (tester) async {
    const crop = Rect.fromLTWH(0.5, 0, 0.5, 1);
    final framed = await open(tester, crop: crop);
    await drag(tester, const Offset(0.5, 0.5), const Offset(-0.9, 0));
    await close(tester, 'Done');
    expect(isWindowIn(framed.single!.window!, crop), isTrue);
    expect(framed.single!.window!.left, closeTo(0.5, 1e-6));
  });

  testWidgets('what is left of a crop as small as can be stays all in', (
    tester,
  ) async {
    // Here 0.5 + 0.2 - 0.2 is a little less than 0.5.
    const crop = Rect.fromLTWH(0.5, 0.5, 0.2, 0.2);
    for (final corner in [Offset.zero, const Offset(1, 1)]) {
      final framed = await open(tester, crop: crop, detail: crop);
      await drag(tester, corner, const Offset(0.1, 0.1));
      await close(tester, 'Done');
      expect(framed.single!.window, near(crop, 1e-6));
    }
  });

  testWidgets('without a frame there is no way back to offer', (tester) async {
    await open(tester);
    expect(find.text('Show the whole photo'), findsNothing);
    expect(find.text('Zoom in'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump(const Duration(milliseconds: 500));
    await open(tester, detail: wholePhoto, canUnframe: false);
    expect(find.text('Show the whole photo'), findsNothing);
  });

  testWidgets('a photo that cannot be read cannot be framed', (tester) async {
    final framed = await open(tester, read: (_, _) async => null);
    await tester.pump();
    expect(find.byIcon(LottiIcons.imageBroken), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(framed, isEmpty);
    expect(find.byType(EventPhotoFrame), findsOneWidget);
  });

  testWidgets('closed before the photo is there it lets go of it', (
    tester,
  ) async {
    final late = (await tester.runAsync(
      () => createTestImage(width: 30, height: 20, cache: false),
    ))!;
    final coming = Completer<ui.Image?>();
    await open(tester, read: (_, _) => coming.future);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    coming.complete(late);
    await tester.pump();
    expect(late.debugDisposed, isTrue);
  });
}
