import 'package:flutter/gestures.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/map/cached_tile_provider.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../mocks/mocks.dart';
import '../../widget_test_utils.dart';

Geolocation _at(double latitude, double longitude) => Geolocation(
  createdAt: DateTime(2024, 3, 15, 10, 30),
  latitude: latitude,
  longitude: longitude,
  geohashString: '',
);

const _brandenburgGate = (52.5163, 13.3777);
const _alexanderplatz = (52.5219, 13.4132);
const _potsdam = (52.4009, 13.0591);

Future<void> _pumpMap(
  WidgetTester tester,
  List<(double, double)> places, {
  ThemeData? theme,
  int interactionFlags = InteractiveFlag.all,
}) async {
  await tester.pumpWidget(
    makeTestableWidget2(
      Scaffold(
        body: MapWidget(
          locations: [for (final (lat, lon) in places) _at(lat, lon)],
          interactionFlags: interactionFlags,
        ),
      ),
      theme: theme,
    ),
  );
  // The first fit lands after the frame that measured the map, and a theme
  // change needs its animation to run out.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

MapController _controller(WidgetTester tester) =>
    tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;

MapCamera _camera(WidgetTester tester) => _controller(tester).camera;

List<LatLng> _pins(WidgetTester tester) => [
  for (final marker
      in tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers)
    marker.point,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Note: Some tests in this file require assets (e.g., marker images) to be loaded.
  // These tests may fail if assets are not properly configured in the test environment.
  group('MapWidget', () {
    Widget createTestWidget({
      Geolocation? geolocation,
    }) {
      return makeTestableWidget2(
        Scaffold(body: MapWidget(locations: [?geolocation])),
      );
    }

    testWidgets('renders empty Center when geolocation is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(),
      );

      expect(find.byType(Center), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
    });

    testWidgets('renders empty Center when latitude is 0', (tester) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 0,
        longitude: 10,
        geohashString: 'test',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      expect(find.byType(Center), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
    });

    testWidgets('renders FlutterMap when valid geolocation provided', (
      tester,
    ) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 37.7749,
        longitude: -122.4194,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(TileLayer), findsOneWidget);
      expect(find.byType(MarkerLayer), findsOneWidget);
    });

    testWidgets('map container has correct height', (tester) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 37.7749,
        longitude: -122.4194,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      final sizedBox = tester.widget<SizedBox>(
        find.descendant(
          of: find.byType(Center),
          matching: find.byType(SizedBox),
        ),
      );

      expect(sizedBox.height, 300);
    });

    testWidgets('marker is positioned at correct location', (tester) async {
      const testLatitude = 37.7749;
      const testLongitude = -122.4194;

      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: testLatitude,
        longitude: testLongitude,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      final markerLayer = tester.widget<MarkerLayer>(
        find.byType(MarkerLayer),
      );

      expect(markerLayer.markers.length, 1);
      final marker = markerLayer.markers.first;
      expect(marker.point.latitude, testLatitude);
      expect(marker.point.longitude, testLongitude);
      expect(marker.width, 64);
      expect(marker.height, 64);
    });

    testWidgets('marker displays location pin image', (tester) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 37.7749,
        longitude: -122.4194,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      expect(find.byType(Image), findsOneWidget);

      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        'assets/images/map/728975_location_map_marker_pin_place_icon.png',
      );
    });

    testWidgets('handles scroll events for zooming', (tester) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 37.7749,
        longitude: -122.4194,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      final controller = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!;
      final initialZoom = controller.camera.zoom;

      final listener = find
          .descendant(
            of: find.byType(SizedBox),
            matching: find.byType(Listener),
          )
          .first;

      // Simulate scroll up (zoom in)
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(listener),
          scrollDelta: const Offset(0, -100),
        ),
      );
      await tester.pumpAndSettle();

      // The widget adds one level; the map's own wheel handling adds to that.
      expect(controller.camera.zoom, greaterThanOrEqualTo(initialZoom + 1));
      final zoomedIn = controller.camera.zoom;

      // Simulate scroll down (zoom out)
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(listener),
          scrollDelta: const Offset(0, 100),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.camera.zoom, lessThanOrEqualTo(zoomedIn - 1));
    });

    testWidgets('map is centered on provided location', (tester) async {
      const testLatitude = 40.7128;
      const testLongitude = -74.0060;

      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: testLatitude,
        longitude: testLongitude,
        geohashString: 'dr5ru',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      await tester.pump();

      final center = _camera(tester).center;
      expect(center.latitude, closeTo(testLatitude, 1e-6));
      expect(center.longitude, closeTo(testLongitude, 1e-6));
    });

    testWidgets('uses correct tile provider URL', (tester) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 37.7749,
        longitude: -122.4194,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      final tileLayer = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(
        tileLayer.urlTemplate,
        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      );
    });

    testWidgets('TileLayer uses CachedTileProvider', (tester) async {
      final geolocation = Geolocation(
        createdAt: DateTime(2024, 3, 15, 10, 30),
        latitude: 37.7749,
        longitude: -122.4194,
        geohashString: '9q8yy',
      );

      await tester.pumpWidget(
        createTestWidget(
          geolocation: geolocation,
        ),
      );

      // Allow the widget tree to settle
      await tester.pump();

      // Find TileLayer widgets
      final tileLayers = find.byType(TileLayer);
      expect(tileLayers, findsOneWidget);

      final tileLayer = tester.widget<TileLayer>(tileLayers);

      // Verify tileProvider is CachedTileProvider
      expect(tileLayer.tileProvider, isNotNull);
      expect(tileLayer.tileProvider, isA<CachedTileProvider>());
    });

    testWidgets('pins every usable place and leaves out the rest', (
      tester,
    ) async {
      await _pumpMap(tester, [
        _brandenburgGate,
        (double.nan, 13),
        (91, 13),
        (52, 181),
        (0, 13),
        _alexanderplatz,
      ]);

      expect(_pins(tester), [
        LatLng(_brandenburgGate.$1, _brandenburgGate.$2),
        LatLng(_alexanderplatz.$1, _alexanderplatz.$2),
      ]);
    });

    testWidgets('fits a cluster closely and a wide spread from afar', (
      tester,
    ) async {
      for (final (places, minZoom, maxZoom) in [
        // Two entries a few metres apart stop at street level.
        ([_brandenburgGate, (52.51631, 13.37771)], 17.0, 17.0),
        // Across the centre of Berlin.
        ([_brandenburgGate, _alexanderplatz], 13.0, 15.0),
        ([_brandenburgGate, _alexanderplatz, _potsdam], 9.0, 11.0),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpMap(tester, places);

        final camera = _camera(tester);
        expect(camera.zoom, inInclusiveRange(minZoom, maxZoom));
        for (final pin in _pins(tester)) {
          final offset = camera.latLngToScreenOffset(pin);
          // The whole pin is in view, not only the point it stands on.
          expect(offset.dx, inInclusiveRange(32, camera.size.width - 32));
          expect(offset.dy, inInclusiveRange(32, camera.size.height - 32));
        }
      }
    });

    testWidgets('one place, however often recorded, is one pin at city zoom', (
      tester,
    ) async {
      await _pumpMap(tester, [_brandenburgGate, _brandenburgGate]);

      expect(_pins(tester), hasLength(1));
      expect(_camera(tester).zoom, 13);
      expect(_camera(tester).center.latitude, closeTo(52.5163, 1e-6));
    });

    testWidgets('refits when the places change, not on any other rebuild', (
      tester,
    ) async {
      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz]);
      final closeZoom = _camera(tester).zoom;

      _controller(tester).move(const LatLng(48, 11), 8);
      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz]);
      expect(_camera(tester).zoom, 8, reason: 'the user moved the map here');

      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz, _potsdam]);
      expect(_camera(tester).zoom, lessThan(closeZoom));
      expect(
        _pins(tester).every(_camera(tester).visibleBounds.contains),
        isTrue,
      );

      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz]);
      expect(_camera(tester).zoom, closeTo(closeZoom, 1e-6));
    });

    testWidgets('comes and goes with its places', (tester) async {
      await _pumpMap(tester, []);
      expect(find.byType(FlutterMap), findsNothing);

      await _pumpMap(tester, [_brandenburgGate]);
      expect(_camera(tester).center.latitude, closeTo(52.5163, 1e-6));

      await _pumpMap(tester, []);
      expect(find.byType(FlutterMap), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a dark theme recolours the same tiles in place', (
      tester,
    ) async {
      TileLayer tiles() => tester.widget(find.byType(TileLayer));

      await _pumpMap(tester, [
        _brandenburgGate,
      ], theme: DesignSystemTheme.light());
      final light = tiles();
      final state = tester.state(find.byType(TileLayer));
      final lightBackground = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .options
          .backgroundColor;
      expect(light.tileBuilder, isNull);

      await _pumpMap(
        tester,
        [_brandenburgGate],
        theme: DesignSystemTheme.dark(),
      );
      expect(tiles().tileBuilder, darkModeTileBuilder);
      expect(tiles().urlTemplate, light.urlTemplate);
      expect(
        tester.state(find.byType(TileLayer)),
        same(state),
        reason: 'a remounted layer would ask for its tiles again',
      );
      expect(
        tester
            .widget<FlutterMap>(find.byType(FlutterMap))
            .options
            .backgroundColor,
        isNot(lightBackground),
      );
    });

    testWidgets('credits OpenStreetMap on the map and links its licence', (
      tester,
    ) async {
      registerFallbackValue(FakeLaunchOptions());
      final original = UrlLauncherPlatform.instance;
      final launcher = MockUrlLauncher();
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = original);
      when(
        () => launcher.launchUrl(any(), any()),
      ).thenAnswer((_) async => true);

      await _pumpMap(tester, [_brandenburgGate]);
      await tester.tap(find.text('© OpenStreetMap contributors'));
      // The map waits for a second tap before it lets a single one through.
      await tester.pump(const Duration(seconds: 1));

      verify(
        () => launcher.launchUrl(
          'https://www.openstreetmap.org/copyright',
          any(),
        ),
      ).called(1);
    });

    testWidgets('leaves the wheel to the page when told to', (tester) async {
      await _pumpMap(
        tester,
        [_brandenburgGate],
        interactionFlags: InteractiveFlag.pinchZoom,
      );

      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(find.byType(FlutterMap)),
          scrollDelta: const Offset(0, -100),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(_camera(tester).zoom, 13);
    });
  });
}
