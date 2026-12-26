import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_route.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_mini_map.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rail.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rest_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_switch.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../map/vector_tile_bytes.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../../widgets/map/map_test_utils.dart';
import '../flight_bench.dart';
import '../test_utils.dart';

Geolocation _at(double latitude, double longitude) => Geolocation(
  createdAt: DateTime(2026),
  latitude: latitude,
  longitude: longitude,
  geohashString: '',
);

/// A memory a day at each of these longitudes, newest first.
List<TunnelPlacedMoment> _memories(
  List<double> places, {
  double north = 52.52,
}) => [
  for (final (i, east) in places.indexed)
    TunnelPlacedMoment(
      moment: TunnelMoment(
        id: '$i',
        at: DateTime(2026, 12).subtract(Duration(days: i)),
        title: '$i',
        cue: '',
        weight: 1,
        places: [_at(north, east)],
      ),
      tau: i / 7,
      anchor: Offset.zero,
      color: const Color(0xFF000000),
    ),
];

/// What is filled, not drawn as a line.
class _LandCanvas extends TunnelRecordingCanvas {
  final List<Path> land = [];

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.style == PaintingStyle.fill) land.add(path);
  }
}

/// What is drawn as a line.
class _LineCanvas extends TunnelRecordingCanvas {
  final List<Path> ways = [];

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.style == PaintingStyle.stroke) ways.add(path);
  }
}

void main() {
  final map = find.byType(TunnelMiniMap);

  /// The penguins at two places far apart, by turns.
  Geolocation placeOf(String id) =>
      id.length.isEven ? _at(-33.92, 18.42) : _at(-42.88, 147.33);

  /// Two places in one town, by turns.
  Geolocation townOf(String id) =>
      id.length.isEven ? _at(52.5163, 13.3777) : _at(52.5219, 13.4132);

  TunnelMapPainter painter(WidgetTester tester) => tester
      .widgetList<CustomPaint>(
        find.descendant(of: map, matching: find.byType(CustomPaint)),
      )
      .map((it) => it.painter)
      .whereType<TunnelMapPainter>()
      .single;

  TunnelRecordingCanvas paint(WidgetTester tester) {
    final canvas = TunnelRecordingCanvas();
    painter(tester).paint(canvas, tester.getSize(map));
    return canvas;
  }

  /// The traveller, and the ends of the way they are on.
  ({Offset traveller, List<Offset> ends}) marks(WidgetTester tester) {
    // Last come the light around the traveller and their dot. Before that each
    // end is a dot and a ring.
    final centres = [for (final it in paint(tester).circles) it.centre];
    return (
      traveller: centres.last,
      ends: [for (var i = 0; i < centres.length - 2; i += 2) centres[i]],
    );
  }

  testWidgets('there is no map while no memory has a place', (tester) async {
    await FlightBench().pump(tester);
    expect(find.byType(TunnelFlightView), findsOneWidget);
    expect(map, findsNothing);
  });

  for (final (name, size, isStamp) in [
    ('a phone', flightPhone, false),
    ('a small phone', const Size(360, 640), false),
    ('a tiny phone', const Size(320, 568), true),
    ('a phone on its side', const Size(844, 390), true),
    ('a desktop beside the sidebar', flightDesktop, false),
    ('a wide desktop', const Size(1600, 1000), false),
  ]) {
    testWidgets('on $name it covers no card and no control', (tester) async {
      final bench = FlightBench(size: size, placeOf: placeOf);
      await bench.pump(tester);
      expect(find.byType(TunnelSwitch), findsOneWidget);
      for (final step in bench.motion(tester).track!.steps.take(6)) {
        bench.motion(tester).flyTo(step.id);
        await tester.pumpAndSettle();
        final at = tester.getRect(map);
        expect(at.size == tunnelMapStamp, isStamp);
        if (!isStamp) expect(at.shortestSide, greaterThanOrEqualTo(96));
        expect((Offset.zero & size).intersect(at), at);
        for (final other in [
          find.byType(TunnelRestCard),
          find.byType(TunnelNeighbourCard),
          find.byType(TunnelWeekCard),
          find.byType(TunnelRail),
          find.byType(IconButton),
          find.byType(TunnelSwitch),
        ]) {
          for (final element in other.evaluate()) {
            expect(
              tester.getRect(find.byWidget(element.widget)).overlaps(at),
              isFalse,
              reason: '${element.widget} at $step',
            );
          }
        }
      }
      expect(tester.takeException(), isNull);
      expect(painter(tester).ground.outline, isNotNull);
      expect(
        find.descendant(
          of: map,
          matching: find.text(isStamp ? '© OSM' : '© OpenStreetMap'),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('a flight goes out to show both places and in to the next, in '
      'step with the tunnel', (tester) async {
    final bench = FlightBench(size: flightDesktop, placeOf: placeOf);
    await bench.pump(tester);
    final motion = bench.motion(tester);
    final stops = painter(tester).route.stops;
    final from = Iterable<int>.generate(
      stops.length - 1,
    ).firstWhere((i) => stops[i].at != stops[i + 1].at);
    String idOf(int stop) =>
        motion.track!.steps.firstWhere((it) => it.step == stops[stop].step).id;
    motion.flyTo(idOf(from));
    await tester.pumpAndSettle();
    final middle = tester.getSize(map).center(Offset.zero);
    void rests() {
      final (:traveller, :ends) = marks(tester);
      expect(traveller, offsetMoreOrLessEquals(middle, epsilon: 0.1));
      expect(ends, isEmpty);
    }

    rests();
    // Back in time, and toward now again.
    for (final (set, to) in [(from, from + 1), (from + 1, from)]) {
      motion.flyTo(idOf(to));
      await tester.pump();
      var frames = 0;
      var gone = 0.0;
      while (tester.binding.hasScheduledFrame) {
        await tester.pump(const Duration(milliseconds: 16));
        final TunnelMapPainter(:route, :traveller) = painter(tester);
        final (:share, view: _, at: _, long: _) = route.wayAt(
          route.indexAt(traveller.step),
        );
        if (share < 0.3 || share > 0.7) continue;
        frames++;
        final (traveller: dot, :ends) = marks(tester);
        final [start, end] = ends;
        final onMap = Offset.zero & tester.getSize(map);
        expect(onMap.contains(start) && onMap.contains(end), isTrue);
        expect(onMap.contains(dot), isTrue);
        // On from the one to the other, never back.
        final along = (dot.dx - start.dx) / (end.dx - start.dx);
        expect(along, closeTo(to > set ? share : 1 - share, 0.01));
        expect(along, greaterThan(gone));
        gone = along;
      }
      expect(frames, greaterThan(3));
      rests();
    }
  });

  TunnelRoute through(List<double> places, {double north = 52.52}) {
    final moments = _memories(places, north: north);
    return TunnelRoute.through(moments, TunnelTrack.through(moments))!;
  }

  /// Three memories in one town, at the steps 0, 1 and 2.
  TunnelRoute town({double north = 52.52}) =>
      through([13.37, 13.39, 13.41], north: north);

  /// The map alone, and all it asks the server for. Offline while [answer] says
  /// no.
  ({
    TunnelMotionController motion,
    List<String> asked,
    Future<void> Function(TunnelRoute route, Size size) show,
  })
  alone(WidgetTester tester, {bool Function()? answer}) {
    final asked = <String>[];
    final motion = TunnelMotionController(vsync: tester);
    addTearDown(motion.dispose);
    return (
      motion: motion,
      asked: asked,
      show: (route, size) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mapTilesProvider.overrideWith((ref, _) {
                final tiles = MapTiles((url) async {
                  asked.add(url);
                  if (answer != null && !answer()) {
                    throw const SocketException('offline');
                  }
                  return vectorTileBytes({
                    'place_labels': [
                      (
                        tags: {'kind': 'city', 'name': 'Berg'},
                        geometry: tileMove(2048, 2048),
                      ),
                    ],
                  });
                }, MockDomainLogger());
                ref.onDispose(tiles.dispose);
                return tiles;
              }),
            ],
            child: makeTestableWidget2(
              Center(
                child: TunnelMiniMap(route: route, motion: motion, size: size),
              ),
            ),
          ),
        );
        await tester.pump();
      },
    );
  }

  testWidgets('it follows a change of size and of the memories at once', (
    tester,
  ) async {
    final (motion: _, :asked, :show) = alone(tester);
    final route = town();
    await show(route, const Size(100, 100));
    final few = asked.length;
    expect(few, greaterThan(0));
    final before = painter(tester);
    await show(route, const Size(600, 400));
    expect(asked.length, greaterThan(few));
    expect(paint(tester).texts, isNotEmpty);
    expect(painter(tester).shouldRepaint(before), isFalse);

    // Another choice of memories: the first of them is elsewhere now.
    asked.clear();
    final other = town(north: 48);
    await show(other, const Size(600, 400));
    expect(asked, isNotEmpty);
    expect(painter(tester).shouldRepaint(before), isTrue);
    expect(painter(tester).traveller.pace, 0);
    expect(
      marks(tester).traveller,
      offsetMoreOrLessEquals(const Offset(300, 200), epsilon: 0.1),
    );
  });

  testWidgets('it gives its tiles back when it goes', (tester) async {
    final tiles = RecordingMapTiles();
    final motion = TunnelMotionController(vsync: tester);
    addTearDown(motion.dispose);
    Future<void> show(Widget child) => tester.pumpWidget(
      makeTestableWidget2(
        Center(child: child),
        overrides: [mapTilesProvider.overrideWith((_, _) => tiles)],
      ),
    );
    await show(
      TunnelMiniMap(route: town(), motion: motion, size: const Size(320, 272)),
    );
    expect(tiles.maps, hasLength(1));
    await show(const SizedBox());
    expect(tiles.maps, isEmpty);
  });

  testWidgets('at rest it asks again for what it could not get', (
    tester,
  ) async {
    var isOnline = false;
    final (motion: _, :asked, :show) = alone(tester, answer: () => isOnline);
    await show(town(), const Size(300, 300));
    final wanted = asked.toSet();
    expect(paint(tester).images, isEmpty);
    isOnline = true;
    asked.clear();
    await tester.pump(const Duration(seconds: 61));
    await tester.pump();
    expect(asked.toSet(), wanted);
    expect(paint(tester).images, isNotEmpty);
    // Then it has them, and is quiet.
    asked.clear();
    await tester.pump(const Duration(minutes: 5));
    expect(asked, isEmpty);
  });

  testWidgets('an older year read on the way does not break the flight off', (
    tester,
  ) async {
    final (:motion, :asked, :show) = alone(tester);
    motion.setWeeks(
      [
        for (var i = 0; i < 2; i++)
          const TunnelWeek(
            weight: 1,
            unmarkedWeight: 1,
            goalLevel: 0,
            goalValue: 0,
          ),
      ],
      moments: _memories([13.3, 13.5]),
      track: TunnelTrack.through(_memories([13.3, 13.5])),
    );
    await show(through([13.3, 13.5]), const Size(300, 300));
    motion.flyTo('1');
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final flying = painter(tester).traveller;
    final step = flying.step;
    expect(step, inExclusiveRange(0.05, 0.95));
    final pace = flying.pace;
    asked.clear();
    // Around the corner of the place ahead, which so shows less than it did.
    await show(through([13.3, 13.5, 13.502]), const Size(300, 300));
    expect(painter(tester).traveller, same(flying));
    expect(flying.step, closeTo(step, 0.05));
    expect(flying.pace, closeTo(pace, 0.5));
    expect(asked, isNotEmpty);

    // Animations are switched off on the way.
    motion.setReduceMotion(value: true);
    expect(flying.step, motion.step);
    expect(flying.pace, 0);
    await tester.pumpAndSettle();
    expect(flying.step, motion.step);
  });

  testWidgets('a sea inside of a continent is no land', (tester) async {
    await FlightBench(
      size: flightDesktop,
      placeOf: placeOf,
    ).pump(tester);
    final (:motion, asked: _, show: _) = alone(tester);
    final TunnelMapPainter(:ground) = painter(tester);
    final route = through([13.4, 88.6], north: 42);
    final canvas = _LandCanvas();
    TunnelMapPainter(
      route: route,
      motion: motion,
      traveller: TunnelMapTraveller(route, 0.5),
      ground: ground,
    ).paint(canvas, const Size(300, 300));
    bool isLand(double latitude, double longitude) => canvas.land
        .where((it) => it.contains(worldPoint(latitude, longitude)))
        .isNotEmpty;
    expect(isLand(42, 51), isFalse, reason: 'the Caspian Sea');
    expect(isLand(48, 68), isTrue, reason: 'Kazakhstan');
  });

  for (final size in const [Size(1100, 1200), Size(1000, 900), flightDesktop]) {
    test('it is beside a photo in flight, on $size', () {
      final (:centre, :width) = tunnelFlightSlot(
        size,
        tunnelPhotoCardSize,
        isPhoto: true,
      );
      final free = Rect.fromLTRB(0, 80, size.width, size.height - 160);
      final place = tunnelMapPlace(free, size);
      expect(place!.left, greaterThanOrEqualTo(centre.dx + width / 2));
      expect(place.shortestSide, greaterThan(tunnelMapStamp.longestSide));
    });
  }

  group('TunnelMapTraveller', () {
    const frame = 1 / 60;

    test('sets off and arrives softly, and does not swing past', () {
      final route = town();
      final traveller = TunnelMapTraveller(route, 0);
      addTearDown(traveller.dispose);
      final moved = <double>[];
      var frames = 0;
      var isOnTheWay = true;
      while (isOnTheWay) {
        final before = traveller.step;
        isOnTheWay = traveller.follow(route, 1, frame);
        moved.add(traveller.step - before);
        if (++frames > 300) fail('they never arrive');
      }
      expect(traveller.step, 1);
      expect(traveller.pace, 0);
      expect(moved, everyElement(greaterThanOrEqualTo(0)));
      final most = moved.reduce((a, b) => a > b ? a : b);
      expect(moved.first, lessThan(most / 2));
      expect(moved.last, lessThan(most / 20));
    });

    test('goes the same way at any frame rate', () {
      final route = town();
      final smooth = TunnelMapTraveller(route, 0);
      final slow = TunnelMapTraveller(route, 0);
      addTearDown(smooth.dispose);
      addTearDown(slow.dispose);
      // Off the first stop, from where on the way they are on is the same one.
      smooth.follow(route, 1, 0.01);
      slow.follow(route, 1, 0.01);
      for (var i = 0; i < 4; i++) {
        smooth.follow(route, 1, 0.01);
      }
      slow.follow(route, 1, 0.04);
      expect(slow.step, closeTo(smooth.step, 1e-9));
    });

    test('turns without a jerk, and comes from the stop they were at last', () {
      final route = town();
      final traveller = TunnelMapTraveller(route, 0);
      addTearDown(traveller.dispose);
      void fly(double to, bool Function() isThere) {
        for (var i = 0; !isThere(); i++) {
          final before = traveller.step;
          traveller.follow(route, to, frame);
          expect((traveller.step - before).abs(), lessThan(0.15));
          if (i > 300) fail('they never get to $to');
        }
      }

      fly(2, () => traveller.step > 0.5);
      expect(traveller.from, 0);
      // The other way: on a little still, then back.
      final before = traveller.step;
      traveller.follow(route, 0, 0.001);
      expect(traveller.step, greaterThan(before));
      fly(0, () => traveller.step < 0.2);
      expect(traveller.from, 0);
      fly(2, () => traveller.step > 1.2);
      expect(traveller.from, 1);
      fly(0, () => traveller.step < 0.8);
      expect(traveller.from, 1);
      fly(2, () => traveller.step == 2);
      expect(traveller.from, 2);
    });

    test('a jump is no flight', () {
      final route = town();
      final traveller = TunnelMapTraveller(route, 0)..follow(route, 2, 0.1);
      addTearDown(traveller.dispose);
      traveller.jumpTo(route, 2);
      expect(traveller.step, 2);
      expect(traveller.pace, 0);
      expect(traveller.from, 2);
      expect(traveller.follow(route, 2, frame), isFalse);
    });
  });

  for (final (name, size) in [
    ('beside the cards', flightDesktop),
    ('below them', flightPhone),
    ('in the top bar', const Size(320, 568)),
  ]) {
    testWidgets('$name the map flies on while the cards go and come', (
      tester,
    ) async {
      final bench = FlightBench(size: size, placeOf: placeOf);
      await bench.pump(tester);
      final flying = painter(tester).traveller;
      final motion = bench.motion(tester);
      motion.flyTo(motion.track!.steps[3].id);
      await tester.pump();
      var hadNoCards = false;
      while (tester.binding.hasScheduledFrame) {
        await tester.pump(const Duration(milliseconds: 16));
        hadNoCards |= find.byType(TunnelRestCard).evaluate().isEmpty;
        expect(painter(tester).traveller, same(flying));
      }
      expect(hadNoCards, isTrue);
      expect(find.byType(TunnelRestCard), findsOneWidget);
      expect(flying.step, motion.step);
    });
  }

  testWidgets('with animations off the map is at the next place at once', (
    tester,
  ) async {
    final bench = FlightBench(
      size: flightDesktop,
      placeOf: placeOf,
      isStill: true,
    );
    await bench.pump(tester);
    final motion = bench.motion(tester);
    expect(motion.reduceMotion, isTrue);
    final stops = painter(tester).route.stops;
    final next = stops.firstWhere((it) => it.at != stops.first.at).step;
    motion.flyTo(motion.track!.steps.firstWhere((it) => it.step == next).id);
    await tester.pump();
    expect(painter(tester).traveller.step, motion.step);
    expect(painter(tester).traveller.pace, 0);
  });

  testWidgets('nobody is on the map while the memory at rest has no place', (
    tester,
  ) async {
    final first = FlightBench(size: flightDesktop, placeOf: placeOf);
    await first.pump(tester);
    final stops = painter(tester).route.stops;
    final [unknown, known] = [
      for (final stop in [stops[1], stops[2]])
        first
            .motion(tester)
            .track!
            .steps
            .firstWhere((it) => it.step == stop.step)
            .id,
    ];
    await tester.pumpWidget(const SizedBox());
    final bench = FlightBench(
      size: flightDesktop,
      placeOf: (id) => id == unknown ? null : placeOf(id),
    );
    await bench.pump(tester);
    final motion = bench.motion(tester)..flyTo(unknown);
    await tester.pumpAndSettle();
    expect(motion.focused?.id, unknown);
    expect(paint(tester).circles.last.color.a, 0);
    motion.flyTo(known);
    await tester.pumpAndSettle();
    expect(paint(tester).circles.last.color.a, greaterThan(0.8));
  });

  for (final size in [flightPhone, flightDesktop, const Size(320, 568)]) {
    testWidgets('at rest on an event every place of it is on the map of $size, '
        'joined in order, and gone at the next', (tester) async {
      final walk = [
        _at(52.5163, 13.3777), _at(52.5096, 13.3759), _at(52.5219, 13.4132), //
      ];
      final bench = FlightBench(
        size: size,
        placesOf: (id) => id.length.isEven ? walk : [walk.first],
      );
      await bench.pump(tester);
      final motion = bench.motion(tester);
      Future<List<Offset>> places({required bool isWalk}) async {
        final step = painter(
          tester,
        ).route.stops.firstWhere((it) => (it.trail.length > 1) == isWalk).step;
        motion.flyTo(
          motion.track!.steps.firstWhere((it) => it.step == step).id,
        );
        await tester.pumpAndSettle();
        // Without the light around the traveller and their dot.
        final circles = paint(tester).circles;
        return {
          for (final it in circles.take(circles.length - 2)) it.centre,
        }.toList();
      }

      final [gate, square, tower] = await places(isWalk: true);
      final whole = Offset.zero & tester.getSize(map);
      for (final at in [gate, square, tower]) {
        expect(whole.contains(at), isTrue);
      }
      // As on the ground: south of the gate, and far to the east.
      expect(square.dy, greaterThan(gate.dy));
      expect(tower.dx, greaterThan(gate.dx));
      final lines = _LineCanvas();
      painter(tester).paint(lines, whole.size);
      final [first, second] = lines.ways.single.computeMetrics().toList();
      for (final (line, from, to) in [
        (first, gate, square),
        (second, square, tower),
      ]) {
        final start = line.getTangentForOffset(0)!.position;
        final end = line.getTangentForOffset(line.length)!.position;
        expect(start, offsetMoreOrLessEquals(from, epsilon: 0.1));
        expect(end, offsetMoreOrLessEquals(to, epsilon: 0.1));
      }
      // The traveller stands on the first of them.
      expect(
        marks(tester).traveller,
        offsetMoreOrLessEquals(gate, epsilon: 0.1),
      );

      expect(await places(isWalk: false), isEmpty);
    });
  }

  testWidgets('it draws the tiles over the whole map, with a few names at rest '
      'and none on the way', (tester) async {
    final asked = <String>[];
    final bench = FlightBench(
      size: const Size(1600, 1000),
      placeOf: townOf,
      loadTile: (url) async {
        asked.add(url);
        return vectorTileBytes({
          'place_labels': [
            for (var x = 256; x < 4096; x += 512)
              for (var y = 256; y < 4096; y += 512)
                (
                  tags: {'kind': 'suburb', 'name': 'Berg'},
                  geometry: tileMove(x, y),
                ),
          ],
        });
      },
    );
    await bench.pump(tester);
    await tester.pumpAndSettle();
    final whole = Offset.zero & tester.getSize(map);
    void isCovered(TunnelRecordingCanvas canvas) {
      for (final corner in [
        whole.topLeft, whole.topRight, whole.bottomLeft, whole.bottomRight, //
      ]) {
        expect(
          canvas.images.any((it) => it.inflate(0.01).contains(corner)),
          isTrue,
        );
      }
    }

    final rest = paint(tester);
    isCovered(rest);
    expect(rest.texts, hasLength(6));
    final atRest = asked.length;

    final motion = bench.motion(tester);
    final stops = painter(tester).route.stops;
    final here = painter(tester).route.viewAt(motion.step, 0).centre;
    final next = stops.firstWhere((it) => it.at != here).step;
    motion.flyTo(motion.track!.steps.firstWhere((it) => it.step == next).id);
    await tester.pump();
    var isOnTheWay = false;
    while (tester.binding.hasScheduledFrame) {
      await tester.pump(const Duration(milliseconds: 16));
      final TunnelMapPainter(:route, :traveller) = painter(tester);
      final long = route.wayAt(route.indexAt(traveller.step)).long;
      // While the map all but stands, its names stay.
      if (long * traveller.pace < 0.5) continue;
      isOnTheWay = true;
      final canvas = paint(tester);
      expect(canvas.texts, isEmpty);
      isCovered(canvas);
    }
    expect(isOnTheWay, isTrue);
    expect(asked.length, greaterThan(atRest));
    expect(asked.toSet(), hasLength(asked.length));
    // A screen or two for each scale, not a town.
    expect(asked.length, lessThan(40));
  });

  testWidgets('a long flick asks for the few wide tiles it shows', (
    tester,
  ) async {
    final asked = <String>[];
    // Each a few kilometres on from the last, so every place has its own tiles.
    var count = 0;
    final bench = FlightBench(
      size: flightDesktop,
      placeOf: (_) => _at(52.5 + 0.05 * (count++ % 12), 13.4),
      loadTile: (url) async {
        asked.add(url);
        return vectorTileBytes({});
      },
    );
    await bench.pump(tester);
    await tester.pumpAndSettle();
    final motion = bench.motion(tester);
    motion.flyTo(motion.track!.steps.last.id);
    await tester.pump();
    final fast = <String>[];
    while (tester.binding.hasScheduledFrame) {
      asked.clear();
      await tester.pump(const Duration(milliseconds: 16));
      if (motion.pace >= 5) fast.addAll(asked);
    }
    expect(painter(tester).route.stops.length, greaterThan(20));
    expect(fast, isNotEmpty);
    expect(fast.length, lessThan(24));
    // None of a street.
    expect(fast.where((it) => it.contains('/14/')), isEmpty);
  });

  testWidgets('the attribution opens the licence, and is all a screen reader '
      'finds', (tester) async {
    final launcher = MockUrlLauncher();
    final before = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = before);
    registerFallbackValue(const LaunchOptions());
    when(() => launcher.launchUrl(any(), any())).thenAnswer((_) async => true);
    final semantics = tester.ensureSemantics();
    await FlightBench(size: flightDesktop, placeOf: placeOf).pump(tester);
    final credit = find.text('© OpenStreetMap');
    expect(tester.getSemantics(credit), isSemantics(isLink: true));
    // Out of the way, and small.
    expect(
      tester.getSize(credit).height,
      lessThan(dsTokensDark.spacing.step5),
    );
    await tester.tap(credit);
    await tester.pump();
    verify(
      () =>
          launcher.launchUrl('https://www.openstreetmap.org/copyright', any()),
    ).called(1);
    semantics.dispose();
  });

  testWidgets('a drag on it moves the tunnel', (
    tester,
  ) async {
    final bench = FlightBench(placeOf: placeOf);
    await bench.pump(tester);
    final before = bench.motion(tester).step;
    await tester.dragFrom(tester.getCenter(map), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(bench.motion(tester).step, greaterThan(before));
  });
}
