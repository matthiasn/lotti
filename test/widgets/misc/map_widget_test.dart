import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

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
import '../map/map_test_utils.dart';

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

/// The map with the dots on it, which fills all of it.
Finder _ground(WidgetTester tester) => find.byWidgetPredicate(
  (it) => it is CustomPaint && it.size == _camera(tester).size,
);

/// The dots to a hundredth of a metre or so.
List<(double, double)> _dots(WidgetTester tester) => [
  for (final LatLng(:latitude, :longitude) in mapDots(tester))
    (
      double.parse(latitude.toStringAsFixed(4)),
      double.parse(longitude.toStringAsFixed(4)),
    ),
];

/// The line through the dots, on the screen.
ui.Path _line(WidgetTester tester) {
  late ui.Path line;
  expect(
    _ground(tester),
    paints..something((method, arguments) {
      if (method != #drawPath || (arguments[1] as Paint).strokeWidth != 2) {
        return false;
      }
      line = arguments[0] as ui.Path;
      return true;
    }),
  );
  return line;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a place known only roughly', () {
    Future<List<(Offset, double)>> rings(
      WidgetTester tester,
      List<Geolocation> places,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget2(
          Scaffold(body: MapWidget(locations: places)),
          overrides: [mapTilesOverride()],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final rings = <(Offset, double)>[];
      expect(
        _ground(tester),
        paints..everything((method, arguments) {
          if (method == #drawCircle &&
              (arguments[2] as Paint).style == PaintingStyle.stroke) {
            rings.add((arguments[0] as Offset, arguments[1] as double));
          }
          return true;
        }),
      );
      return rings;
    }

    final (latitude, longitude) = _brandenburgGate;
    final berlin = _at(latitude, longitude).copyWith(accuracy: 20000);

    testWidgets('has a ring as wide as the town, all of it in view', (
      tester,
    ) async {
      final (centre, radius) = (await rings(tester, [berlin])).single;

      final camera = _camera(tester);
      expect(centre, dotOffsets(tester).single);
      final edge = camera.screenOffsetToLatLng(centre + Offset(radius, 0));
      expect(
        const Distance().distance(LatLng(latitude, longitude), edge),
        closeTo(20000, 300),
      );
      expect(
        (Offset.zero & camera.size).contains(centre - Offset(0, radius)) &&
            (Offset.zero & camera.size).contains(centre + Offset(0, radius)),
        isTrue,
      );
    });

    testWidgets('gets its ring when that is learned later', (tester) async {
      expect(await rings(tester, [_at(latitude, longitude)]), isEmpty);
      final before = _camera(tester).zoom;

      expect(await rings(tester, [berlin]), hasLength(1));
      expect(_camera(tester).zoom, lessThan(before));
    });

    testWidgets('leaves the camera to the places among several', (
      tester,
    ) async {
      final gate = _at(_alexanderplatz.$1, _alexanderplatz.$2);
      await rings(tester, [_at(latitude, longitude), gate]);
      final before = _camera(tester).zoom;
      await tester.pumpWidget(const SizedBox());

      expect(await rings(tester, [berlin, gate]), hasLength(1));
      expect(_camera(tester).zoom, before);
    });

    testWidgets(
      'leaves the camera where the user moved it, when one of several '
      'gets its ring',
      (tester) async {
        final other = _at(_alexanderplatz.$1, _alexanderplatz.$2);
        await rings(tester, [_at(latitude, longitude), other]);
        final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
        map.mapController!.move(const LatLng(50, 10), 5);
        await tester.pump();

        expect(await rings(tester, [berlin, other]), hasLength(1));
        expect(_camera(tester).zoom, 5);
        expect(_camera(tester).center.latitude, closeTo(50, 1e-6));
      },
    );

    testWidgets('keeps its size at the end of the map, north and south', (
      tester,
    ) async {
      for (final at in [84.999, -84.999]) {
        await tester.pumpWidget(const SizedBox());
        final (_, radius) = (await rings(tester, [
          _at(at, 0).copyWith(accuracy: 20000),
        ])).single;
        final camera = _camera(tester);
        final inward = camera.latLngToScreenOffset(
          LatLng(at - at.sign * 20000 / 111200, 0),
        );
        expect(
          radius,
          closeTo(
            (camera.latLngToScreenOffset(LatLng(at, 0)) - inward).distance,
            0.5,
          ),
        );
        expect(radius, greaterThan(10));
      }
    });

    testWidgets('is not what a phone recorded', (tester) async {
      expect(
        await rings(tester, [
          _at(latitude, longitude).copyWith(accuracy: 80),
        ]),
        isEmpty,
      );
    });
  });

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

    testWidgets('has a dot on every usable place and leaves out the rest', (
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

      expect(_dots(tester), [_brandenburgGate, _alexanderplatz]);
    });

    testWidgets('fits a cluster closely and a wide spread from afar', (
      tester,
    ) async {
      for (final (places, minZoom, maxZoom) in [
        // Across the square: it stops where there still are names.
        ([_brandenburgGate, (52.5175, 13.3777)], 15.0, 15.0),
        // Across the centre of Berlin.
        ([_brandenburgGate, _alexanderplatz], 13.0, 15.0),
        ([_brandenburgGate, _alexanderplatz, _potsdam], 9.0, 11.0),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpMap(tester, places);

        final camera = _camera(tester);
        expect(camera.zoom, inInclusiveRange(minZoom, maxZoom));
        expect(_dots(tester), places);
        for (final dot in mapDots(tester)) {
          final offset = camera.latLngToScreenOffset(dot);
          expect(offset.dx, inInclusiveRange(32, camera.size.width - 32));
          expect(offset.dy, inInclusiveRange(32, camera.size.height - 32));
        }
      }
    });

    testWidgets('on desktop no dot is under the zoom buttons', (tester) async {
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
      final map = tester.getTopLeft(find.byType(FlutterMap));
      for (final dot in mapDots(tester)) {
        final at = map + _camera(tester).latLngToScreenOffset(dot);
        expect(at.dx, lessThan(buttons.left));
      }
    });

    testWidgets('joins the places with one line, in the order given', (
      tester,
    ) async {
      await _pumpMap(tester, [
        _alexanderplatz,
        _brandenburgGate,
        _potsdam,
      ], theme: DesignSystemTheme.dark());
      final ways = _line(tester).computeMetrics().toList();
      Offset at((double, double) place) => _camera(
        tester,
      ).latLngToScreenOffset(LatLng(place.$1, place.$2));
      expect(ways, hasLength(2));
      for (final (i, (from, to)) in [
        (_alexanderplatz, _brandenburgGate),
        (_brandenburgGate, _potsdam),
      ].indexed) {
        final start = ways[i].getTangentForOffset(0)!.position;
        final end = ways[i].getTangentForOffset(ways[i].length)!.position;
        expect((start - at(from)).distance, lessThan(0.5));
        expect((end - at(to)).distance, lessThan(0.5));
      }
    });

    testWidgets('all of a long line is in view, not only its ends', (
      tester,
    ) async {
      // Due east of each other, so the line rises above both.
      await _pumpMap(tester, [(52.5, 13.0), (52.5, 13.6), (52.4, 13.3)]);
      final points = [
        for (final way in _line(tester).computeMetrics())
          for (var i = 0; i <= 20; i++)
            way.getTangentForOffset(way.length * i / 20)!.position.dy,
      ];
      expect(
        points,
        everyElement(inExclusiveRange(0, _camera(tester).size.height)),
      );
    });

    testWidgets('one place, however often recorded, is one dot at city zoom', (
      tester,
    ) async {
      // A phone indoors is no more exact than that.
      await _pumpMap(tester, [_brandenburgGate, (52.51631, 13.37771)]);

      expect(_dots(tester), [_brandenburgGate]);
      expect(_camera(tester).zoom, 14);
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
      await _pumpMap(tester, [
        _brandenburgGate,
        _alexanderplatz,
        _brandenburgGate,
      ]);
      expect(_camera(tester).zoom, 8, reason: 'back to a place that is there');

      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz, _potsdam]);
      expect(_camera(tester).zoom, lessThan(closeZoom));
      expect(
        mapDots(tester).every(_camera(tester).visibleBounds.contains),
        isTrue,
      );

      await _pumpMap(tester, [_brandenburgGate, _alexanderplatz]);
      expect(_camera(tester).zoom, closeTo(closeZoom, 1e-6));
    });

    testWidgets('its places stay in view across the date line, and on every '
        'turn of the world that shows', (tester) async {
      await _pumpMap(tester, [(52, 179.999)]);
      _controller(tester).move(const LatLng(52, -179.999), 13);
      await tester.pump();
      // 0.002 degrees to the west, at 8192 * 256 px around the world.
      expect(
        dotOffsets(tester).map((it) => it.dx - _camera(tester).size.width / 2),
        [closeTo(-0.002 / 360 * 8192 * 256, 0.1)],
      );

      // 256 px a turn.
      _controller(tester).move(const LatLng(0, 0), 0);
      await tester.pump();
      final middle = _camera(tester).size.width / 2;
      expect(middle, 400);
      expect(dotOffsets(tester).map((it) => it.dx - middle), [
        for (final at in [-384, -128, 128, 384]) closeTo(at, 0.01),
      ]);
    });

    testWidgets('gives its tiles back with the theme and when it goes', (
      tester,
    ) async {
      final light = RecordingMapTiles();
      final dark = RecordingMapTiles();
      Future<void> pump(Widget child, {bool isDark = false}) async {
        await tester.pumpWidget(
          makeTestableWidget2(
            Scaffold(body: child),
            theme: isDark
                ? DesignSystemTheme.dark()
                : DesignSystemTheme.light(),
            overrides: [
              mapTilesProvider.overrideWith(
                (_, it) => it == Brightness.dark ? dark : light,
              ),
            ],
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }

      final map = MapWidget(
        locations: [_at(_brandenburgGate.$1, _brandenburgGate.$2)],
      );
      await pump(map);
      expect((light.maps.length, dark.maps.length), (1, 0));
      await pump(map, isDark: true);
      expect((light.maps.length, dark.maps.length), (0, 1));
      await pump(const SizedBox());
      expect((light.maps.length, dark.maps.length), (0, 0));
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
      expect(asked.toSet(), inView(14));
      expect(asked, hasLength(asked.toSet().length));

      asked.clear();
      // Closer up than the server has tiles for.
      _controller(tester).move(LatLng(_potsdam.$1, _potsdam.$2), 16);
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

    testWidgets('a name is where its place is, unless a dot is there', (
      tester,
    ) async {
      final at = worldPoint(_alexanderplatz.$1, _alexanderplatz.$2) * 16384;
      Future<Uint8List> load(String url) async => vectorTileBytes({
        if (url.endsWith('/14/${at.dx.floor()}/${at.dy.floor()}.mvt'))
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

      _controller(tester).move(const LatLng(52.519, 13.40), 14);
      await tester.pump();
      final before = toPlace();
      expect(before.dx, inExclusiveRange(0, 40));
      expect(before.dy, inExclusiveRange(0, 20));
      _controller(tester).move(const LatLng(52.519, 13.42), 14.4);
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
