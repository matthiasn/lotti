import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../map/vector_tile_bytes.dart';
import '../../mocks/mocks.dart';
import '../../widget_test_utils.dart';
import '../map/map_tiles_override.dart';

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
  Future<Uint8List> Function(String url)? load,
}) async {
  await tester.pumpWidget(
    makeTestableWidget2(
      Scaffold(
        body: MapWidget(
          locations: [for (final (lat, lon) in places) _at(lat, lon)],
        ),
      ),
      theme: theme,
      overrides: [mapTilesOverride(load)],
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

/// The map under the pins, which fills all of it.
Finder _ground(WidgetTester tester) => find.byWidgetPredicate(
  (it) => it is CustomPaint && it.size == _camera(tester).size,
);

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
        overrides: [mapTilesOverride()],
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
        // Two entries a few metres apart stop where there still are names.
        ([_brandenburgGate, (52.51631, 13.37771)], 15.0, 15.0),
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

    testWidgets('on desktop no pin is under the zoom buttons', (tester) async {
      final wasDesktop = isDesktop;
      isDesktop = true;
      addTearDown(() => isDesktop = wasDesktop);
      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz]);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(FlutterMap)));
      await tester.pump();

      final buttons = tester
          .getRect(find.byTooltip('Zoom In'))
          .expandToInclude(tester.getRect(find.byTooltip('Zoom Out')));
      for (var i = 0; i < 2; i++) {
        final pin = tester.getRect(find.byType(Image).at(i));
        expect(pin.overlaps(buttons), isFalse);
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

    testWidgets('asks the vector server for the tiles in view, and for those '
        'the camera moves to', (tester) async {
      final asked = <String>[];
      Future<Uint8List> load(String url) async {
        asked.add(url);
        return vectorTileBytes(const {});
      }

      /// The tiles of [level] that the camera sees.
      Set<String> inView(int level) {
        final bounds = _camera(tester).visibleBounds;
        final count = (1 << level).toDouble();
        final from = worldPoint(bounds.north, bounds.west) * count;
        final to = worldPoint(bounds.south, bounds.east) * count;
        return {
          for (var x = from.dx.floor(); x <= to.dx.floor(); x++)
            for (var y = from.dy.floor(); y <= to.dy.floor(); y++)
              'https://vector.openstreetmap.org/shortbread_v1/$level/$x/$y.mvt',
        };
      }

      await _pumpMap(tester, [_brandenburgGate], load: load);
      expect(asked.toSet(), inView(13));
      expect(asked, hasLength(asked.toSet().length));

      asked.clear();
      // Closer up than the server has tiles for.
      _controller(tester).move(_camera(tester).center, 16);
      await tester.pump();
      expect(asked.toSet(), inView(14));
    });

    testWidgets('a tile that failed is asked for again while the map rests', (
      tester,
    ) async {
      var asked = 0;
      await _pumpMap(
        tester,
        [_brandenburgGate],
        load: (_) async {
          asked++;
          throw const SocketException('off');
        },
      );
      final first = asked;
      expect(first, greaterThan(0));
      await tester.pump(MapTiles.patience * 2);
      expect(asked, greaterThan(first));
    });

    testWidgets('a name is where its place is, unless a pin is there', (
      tester,
    ) async {
      final at = worldPoint(_alexanderplatz.$1, _alexanderplatz.$2) * 8192;
      Future<Uint8List> load(String url) async => vectorTileBytes({
        if (url.endsWith('/13/${at.dx.floor()}/${at.dy.floor()}.mvt'))
          'place_labels': [
            (
              tags: {'kind': 'suburb', 'name': 'Alex'},
              geometry: tileMove(
                (at.dx % 1 * 4096).round(),
                (at.dy % 1 * 4096).round(),
              ),
            ),
          ],
      });
      await _pumpMap(tester, [_brandenburgGate], load: load);

      /// From the corner of the name to the place, on the screen.
      Offset toPlace() {
        late Offset corner;
        expect(
          _ground(tester),
          paints..something((method, arguments) {
            if (method != #drawParagraph) return false;
            corner = arguments[1] as Offset;
            return true;
          }),
        );
        return _camera(tester).latLngToScreenOffset(
              LatLng(_alexanderplatz.$1, _alexanderplatz.$2),
            ) -
            corner;
      }

      final before = toPlace();
      expect(before.dx, inExclusiveRange(0, 40));
      expect(before.dy, inExclusiveRange(0, 20));
      _controller(tester).move(const LatLng(52.519, 13.42), 13.4);
      await tester.pump();
      expect((toPlace() - before).distance, lessThan(0.5));

      await _pumpMap(tester, [_alexanderplatz], load: load);
      expect(_ground(tester), isNot(paints..paragraph()));
    });

    testWidgets('is drawn in the colours of the theme', (tester) async {
      for (final (theme, brightness) in [
        (DesignSystemTheme.light(), Brightness.light),
        (DesignSystemTheme.dark(), Brightness.dark),
      ]) {
        await _pumpMap(tester, [_brandenburgGate], theme: theme);
        expect(
          _ground(tester),
          paints..rect(color: MapColors.of(brightness).land),
        );
      }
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
      await tester.tap(find.text('© OpenStreetMap'));
      // The map waits for a second tap before it lets a single one through.
      await tester.pump(const Duration(seconds: 1));

      verify(
        () => launcher.launchUrl(
          'https://www.openstreetmap.org/copyright',
          any(),
        ),
      ).called(1);
    });
  });
}
