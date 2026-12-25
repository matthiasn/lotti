import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../widget_test_utils.dart';
import '../map/map_tiles_override.dart';

/// Off the centre, so that zooming at the pointer and zooming at the centre
/// are told apart.
const _offCentre = Offset(90, 60);

void main() {
  late ScrollController page;

  Future<void> pumpPage(WidgetTester tester) async {
    page = ScrollController();
    addTearDown(page.dispose);
    await tester.pumpWidget(
      makeTestableWidget2(
        Scaffold(
          body: SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                const SizedBox(height: 100),
                MapWidget(
                  locations: [
                    Geolocation(
                      createdAt: DateTime(2024, 3, 15, 10, 30),
                      latitude: 52.5163,
                      longitude: 13.3777,
                      geohashString: '',
                    ),
                  ],
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
        overrides: [mapTilesOverride()],
      ),
    );
    await tester.pump();
  }

  MapCamera camera(WidgetTester tester) =>
      tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!.camera;

  Offset mapCentre(WidgetTester tester) =>
      tester.getCenter(find.byType(FlutterMap));

  LatLng placeAt(WidgetTester tester, Offset global) =>
      camera(tester).screenOffsetToLatLng(
        global - tester.getTopLeft(find.byType(FlutterMap)),
      );

  void expectSamePlace(LatLng actual, LatLng expected) {
    expect(actual.latitude, closeTo(expected.latitude, 1e-5));
    expect(actual.longitude, closeTo(expected.longitude, 1e-5));
  }

  Future<TestGesture> hoverMap(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(mapCentre(tester));
    await tester.pump();
    return mouse;
  }

  group('mouse', () {
    testWidgets('a drag moves the map with the pointer, not the page', (
      tester,
    ) async {
      await pumpPage(tester);
      final start = mapCentre(tester) + _offCentre;
      final held = placeAt(tester, start);
      final zoom = camera(tester).zoom;

      final mouse = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      // The first movement only tells a drag from a click.
      await mouse.moveBy(const Offset(0, -4));
      final taken = placeAt(tester, start + const Offset(0, -4));
      await mouse.moveBy(const Offset(-50, -60));
      await mouse.up();
      await tester.pump();

      expectSamePlace(
        placeAt(tester, start + const Offset(-50, -64)),
        taken,
      );
      expect(taken.latitude, closeTo(held.latitude, 0.001));
      expect(camera(tester).zoom, zoom);
      expect(page.offset, 0);
    });

    testWidgets('the wheel scrolls the page, and zooms at the pointer with '
        'Cmd or Ctrl', (tester) async {
      await pumpPage(tester);
      final zoom = camera(tester).zoom;
      final pointer = mapCentre(tester) + _offCentre;
      Future<void> wheel(double dy) async {
        await tester.sendEventToBinding(
          PointerScrollEvent(position: pointer, scrollDelta: Offset(0, dy)),
        );
        await tester.pump();
      }

      final place = placeAt(tester, pointer);
      for (final (key, dy, expected) in [
        (LogicalKeyboardKey.metaLeft, -100.0, zoom + 0.5),
        (LogicalKeyboardKey.controlLeft, 100.0, zoom),
      ]) {
        await tester.sendKeyDownEvent(key);
        await wheel(dy);
        await tester.sendKeyUpEvent(key);
        expect(camera(tester).zoom, closeTo(expected, 1e-6));
        expectSamePlace(placeAt(tester, pointer), place);
        expect(page.offset, 0);
      }

      await wheel(50);
      expect(page.offset, 50);
      expect(camera(tester).zoom, closeTo(zoom, 1e-6));
    });

    testWidgets('the buttons show while the map is pointed at, and each click '
        'is one level', (tester) async {
      await pumpPage(tester);
      final zoom = camera(tester).zoom;
      expect(find.byTooltip('Zoom In'), findsNothing);

      final mouse = await hoverMap(tester);
      // Fast enough for a double click, which must not zoom on top.
      await tester.tap(
        find.byTooltip('Zoom In'),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(
        find.byTooltip('Zoom In'),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(camera(tester).zoom, zoom + 2);

      await tester.tap(
        find.byTooltip('Zoom Out'),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(camera(tester).zoom, zoom + 1);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(find.byTooltip('Zoom In'), findsNothing);
    });

    testWidgets('a double click zooms in', (tester) async {
      await pumpPage(tester);
      final zoom = camera(tester).zoom;
      final pointer = mapCentre(tester) + _offCentre;

      await tester.tapAt(pointer, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(pointer, kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(camera(tester).zoom, greaterThan(zoom));
    });

    testWidgets('the zoom stops at the closest tiles', (tester) async {
      await pumpPage(tester);
      await hoverMap(tester);
      for (var i = 0; i < 10; i++) {
        await tester.tap(
          find.byTooltip('Zoom In'),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(camera(tester).zoom, 17);
    });
  });

  group('trackpad', () {
    Future<void> gesture(
      WidgetTester tester, {
      required Offset pan,
      double scale = 1,
    }) async {
      final start = mapCentre(tester) + _offCentre;
      final trackpad = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      await trackpad.panZoomStart(start);
      for (var step = 1; step <= 10; step++) {
        await trackpad.panZoomUpdate(
          start,
          pan: pan * (step / 10),
          scale: 1 + (scale - 1) * step / 10,
        );
      }
      await trackpad.panZoomEnd();
      await tester.pump();
    }

    testWidgets('two fingers scroll the page and leave the map alone, '
        'whichever way they slide', (tester) async {
      await pumpPage(tester);
      final before = camera(tester);

      await gesture(tester, pan: const Offset(-120, 0));
      expect(camera(tester).center, before.center);

      await gesture(tester, pan: const Offset(-30, -120));
      expect(page.offset, greaterThan(50));
      expect(camera(tester).center, before.center);
      expect(camera(tester).zoom, before.zoom);
    });

    testWidgets('a pinch zooms at the pointer, however the fingers drift', (
      tester,
    ) async {
      await pumpPage(tester);
      final zoom = camera(tester).zoom;
      final pointer = mapCentre(tester) + _offCentre;
      final place = placeAt(tester, pointer);

      await gesture(tester, pan: const Offset(20, -40), scale: 2);

      expect(camera(tester).zoom, closeTo(zoom + 1, 0.1));
      // Within the few pixels the fingers slid before it was a pinch. Zooming
      // at the centre would have moved it by more than a hundred.
      final now =
          tester.getTopLeft(find.byType(FlutterMap)) +
          camera(tester).latLngToScreenOffset(place);
      expect((now - pointer).distance, lessThan(10));
      expect(page.offset, 0);
    });
  });

  group('touch', () {
    testWidgets('one finger scrolls the page', (tester) async {
      await pumpPage(tester);
      final before = camera(tester).center;

      await tester.drag(find.byType(FlutterMap), const Offset(0, -80));
      await tester.pump();
      expect(page.offset, greaterThan(50));
      expect(camera(tester).center, before);

      await tester.drag(find.byType(FlutterMap), const Offset(-80, 0));
      await tester.pump();
      expect(camera(tester).center, before);
    });

    testWidgets('two fingers move and zoom the map, not the page', (
      tester,
    ) async {
      await pumpPage(tester);
      final before = camera(tester);
      final centre = mapCentre(tester);
      final left = await tester.startGesture(centre - const Offset(40, 0));
      final right = await tester.startGesture(centre + const Offset(40, 0));
      for (var i = 0; i < 6; i++) {
        await left.moveBy(const Offset(0, -10));
        await right.moveBy(const Offset(0, -10));
      }
      await tester.pump();
      expect(camera(tester).center.latitude, lessThan(before.center.latitude));
      expect(camera(tester).zoom, closeTo(before.zoom, 0.05));

      await left.moveBy(const Offset(-40, 0));
      await right.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(camera(tester).zoom, closeTo(before.zoom + 1, 0.05));
      expect(page.offset, 0);

      // The finger that stays has nothing to hold on to.
      await right.up();
      final alone = camera(tester).center;
      await left.moveBy(const Offset(0, -60));
      await left.up();
      await tester.pump();
      expect(camera(tester).center, alone);
    });
  });
}
