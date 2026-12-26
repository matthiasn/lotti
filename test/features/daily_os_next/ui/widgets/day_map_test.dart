import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../map/vector_tile_bytes.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../../widgets/map/map_test_utils.dart';
import '../../day_log_fixtures.dart';

const _size = Size(360, 240);
final Offset _gate = worldPoint(brandenburgGate.$1, brandenburgGate.$2);
final Offset _alex = worldPoint(alexanderplatz.$1, alexanderplatz.$2);
final Offset _newYork = worldPoint(timesSquare.$1, timesSquare.$2);

double _kilometres(MapView view) => view.span * kilometresAround(view.centre);

bool _shows(MapView view, Offset at) => Rect.fromCenter(
  center: view.centre,
  width: view.span * _size.width / _size.shortestSide,
  height: view.span * _size.height / _size.shortestSide,
).contains(at);

void main() {
  test('it is as close as the places allow, but never on a street alone', () {
    expect(_kilometres(mapViewOf([_gate], _size)), closeTo(1.2, 0.01));
    final town = mapViewOf([_gate, _alex], _size);
    expect(_kilometres(town), lessThan(4));
    expect([_gate, _alex].every((it) => _shows(town, it)), isTrue);
    final ocean = mapViewOf([_gate, _newYork], _size);
    expect([_gate, _newYork].every((it) => _shows(ocean, it)), isTrue);
    expect(ocean.span, lessThanOrEqualTo(0.9));
  });

  group('DayMapCamera', () {
    final stops = [
      (id: 'gate', at: _gate),
      (id: 'gate-again', at: _gate),
      (id: 'alex', at: _alex),
      (id: 'new-york', at: _newYork),
    ];
    DayMapCamera at(String id) => DayMapCamera()
      ..aim(stops, (inView: {id}, isWhole: false), _size)
      ..jump();

    /// The way to [ids]: what it shows each hundredth of a second.
    List<MapView> fly(DayMapCamera camera, Set<String> ids) {
      camera.aim(stops, (inView: ids, isWhole: false), _size);
      return [
        for (var i = 0; i < 1000 && camera.follow(0.01); i++) camera.view,
      ];
    }

    test('sets off and arrives softly, across a town and across an ocean', () {
      for (final (to, seconds) in [('alex', 2.5), ('new-york', 6.0)]) {
        final camera = at('gate');
        final from = camera.view;
        final way = fly(camera, {to});
        expect(way.length, inInclusiveRange(50, seconds * 100), reason: to);
        expect(camera.view.centre, camera.target.centre, reason: to);
        expect(
          camera.view.span / camera.target.span,
          closeTo(1, 1e-9),
          reason: to,
        );

        // How far the picture moves on the screen from one moment to the next.
        double step(MapView a, MapView b) =>
            (b.centre - a.centre).distance / a.span;
        final steps = [
          step(from, way.first),
          for (var i = 1; i < way.length; i++) step(way[i - 1], way[i]),
        ];
        final most = steps.reduce((a, b) => a > b ? a : b);
        expect(steps.first, lessThan(most / 4), reason: to);
        expect(steps.last, lessThan(most / 20), reason: to);
        // Never faster than can be followed, nor in and out.
        expect(most, lessThan(0.025), reason: to);
        for (var i = 1; i < way.length; i++) {
          expect(way[i].span / way[i - 1].span, inInclusiveRange(0.94, 1.07));
        }
      }
    });

    test('goes out on a long way and in again', () {
      final camera = at('gate');
      final widest = fly(
        camera,
        {'new-york'},
      ).map((it) => it.span).reduce((a, b) => a > b ? a : b);
      expect(widest, greaterThan(1000 * camera.target.span));
      // And not on the way next door.
      final near = at('gate');
      expect(
        fly(near, {'gate-again'}).map((it) => it.span),
        everyElement(closeTo(near.target.span, 1e-9)),
      );
    });

    test('can be sent elsewhere on the way without a jerk', () {
      final camera = at('gate')
        ..aim(stops, (inView: {'alex'}, isWhole: false), _size);
      late MapView before;
      for (var i = 0; i < 25; i++) {
        before = camera.view;
        camera.follow(0.01);
      }
      final speed = (camera.view.centre - before.centre) / 0.01;
      before = camera.view;
      camera
        ..aim(stops, (inView: {'gate'}, isWhole: false), _size)
        ..follow(0.01);
      final next = (camera.view.centre - before.centre) / 0.01;
      expect((next - speed).distance, lessThan(speed.distance * 0.35));
    });

    test('lights the places in view, softly', () {
      final camera = at('gate');
      expect(camera.lightOf(_gate), 1);
      camera
        ..aim(stops, (inView: {'alex'}, isWhole: false), _size)
        ..follow(0.05);
      expect(camera.lightOf(_gate), inExclusiveRange(0.3, 1));
      expect(camera.lightOf(_alex), inExclusiveRange(0, 0.7));
      fly(camera, {'alex'});
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('stays, lit as it is, while nothing in view has a place', () {
      final camera = at('gate');
      final target = camera.target;
      camera.aim(stops, (inView: {'a note'}, isWhole: false), _size);
      expect(camera.target, target);
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (1, 0));
    });

    test('shows the whole day and lights only what is in view', () {
      final whole = mapViewOf([for (final it in stops) it.at], _size);
      final camera = DayMapCamera()
        ..aim(stops, (inView: {'gate'}, isWhole: true), _size)
        ..jump();
      expect(camera.target, whole);
      expect((camera.lightOf(_gate), camera.lightOf(_newYork)), (1, 0));
      for (final focus in [null, (inView: <String>{}, isWhole: true)]) {
        camera
          ..aim(stops, focus, _size)
          ..jump();
        expect(camera.target, whole);
        expect((camera.lightOf(_gate), camera.lightOf(_newYork)), (0, 0));
      }
    });
  });

  group('DayMap', () {
    final entries = [
      DayLogEntry(logAudio('gate', logAt(8), place: brandenburgGate)),
      DayLogEntry(logPhoto('gate-photo', logAt(9), place: brandenburgGate)),
      DayLogEntry(logNote('note', logAt(10), 'Nowhere')),
      DayLogEntry(logPhoto('alex', logAt(11), place: alexanderplatz)),
    ];
    late List<String> asked;
    late ValueNotifier<DayMapFocus?> focus;
    setUp(() {
      asked = [];
      focus = ValueNotifier((inView: {'gate'}, isWhole: false));
    });
    tearDown(() => focus.dispose());

    Future<void> pump(
      WidgetTester tester, {
      bool isStill = false,
      Brightness brightness = Brightness.dark,
      List<DayLogEntry>? day,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Center(
            child: SizedBox.fromSize(
              size: _size,
              child: DayMap(entries: day ?? entries, focus: focus),
            ),
          ),
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          mediaQueryData: MediaQueryData(
            size: const Size(800, 600),
            disableAnimations: isStill,
          ),
          overrides: [
            mapTilesProvider.overrideWith((ref, brightness) {
              final tiles = MapTiles(
                (url) async {
                  asked.add(url);
                  if (url.contains('/13/')) throw const SocketException('off');
                  return vectorTileBytes(const {});
                },
                MockDomainLogger(),
                MapColors.of(brightness),
              );
              ref.onDispose(tiles.dispose);
              return tiles;
            }),
          ],
        ),
      );
      await tester.pump();
    }

    DayMapPainter painter(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((it) => it.painter)
        .whereType<DayMapPainter>()
        .single;

    testWidgets('flies to what comes into view and asks for its tiles', (
      tester,
    ) async {
      await pump(tester);
      final DayMapPainter(:camera) = painter(tester);
      expect(camera.view.centre, _gate);
      expect(asked, isNotEmpty);
      asked.clear();
      focus.value = (inView: {'note', 'alex'}, isWhole: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final middle = camera.view.centre;
      expect(middle.dx, inExclusiveRange(_gate.dx, _alex.dx));
      await tester.pumpAndSettle();
      expect(camera.view.centre.dx, closeTo(_alex.dx, 1e-6));
      expect(asked, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('follows another list from then on', (tester) async {
      await pump(tester);
      final before = focus;
      focus = ValueNotifier((inView: {'gate'}, isWhole: false));
      await pump(tester);
      before.dispose();
      focus.value = (inView: {'alex'}, isWhole: false);
      await tester.pumpAndSettle();
      expect(painter(tester).camera.view.centre.dx, closeTo(_alex.dx, 1e-6));
    });

    testWidgets('is drawn anew for another theme or text size only', (
      tester,
    ) async {
      await pump(tester);
      final DayMapPainter(:stops, :camera, :ground) = painter(tester);
      DayMapPainter other({
        MapColors? colors,
        TextScaler scaler = TextScaler.noScaling,
      }) => DayMapPainter(
        stops: stops,
        camera: camera,
        ground: MapGround(
          tiles: ground.tiles,
          outline: ground.outline,
          textScaler: scaler,
          colors: colors ?? ground.colors,
        ),
      );
      expect(other().shouldRepaint(other()), isFalse);
      expect(
        other(colors: MapColors.of(Brightness.light)).shouldRepaint(other()),
        isTrue,
      );
      expect(
        other(scaler: const TextScaler.linear(2)).shouldRepaint(other()),
        isTrue,
      );
    });

    testWidgets('gives its tiles back with the theme and when it goes', (
      tester,
    ) async {
      final light = RecordingMapTiles();
      final dark = RecordingMapTiles();
      Future<void> show(Widget child, ThemeData theme) async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            child,
            theme: theme,
            overrides: [
              mapTilesProvider.overrideWith(
                (_, it) => it == Brightness.dark ? dark : light,
              ),
            ],
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }

      final map = DayMap(entries: entries);
      await show(map, DesignSystemTheme.light());
      expect((light.maps.length, dark.maps.length), (1, 0));
      await show(map, DesignSystemTheme.dark());
      expect((light.maps.length, dark.maps.length), (0, 1));
      await show(const SizedBox(), DesignSystemTheme.dark());
      expect((light.maps.length, dark.maps.length), (0, 0));
    });

    testWidgets('is there at once with animations off', (tester) async {
      await pump(tester, isStill: true);
      focus.value = (inView: {'alex'}, isWhole: false);
      expect(painter(tester).camera.view.centre.dx, closeTo(_alex.dx, 1e-6));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('keeps its place while the day is read again, and takes a new '
        'entry in', (tester) async {
      await pump(tester);
      final DayMapPainter(:camera) = painter(tester);
      await pump(
        tester,
        day: [
          ...entries,
          DayLogEntry(logPhoto('york', logAt(12), place: timesSquare)),
        ],
      );
      await tester.pumpAndSettle();
      expect(painter(tester).camera, same(camera));
      expect(camera.view.centre, _gate);
      expect(painter(tester).stops, hasLength(4));
    });

    testWidgets(
      'has every place of the day as a dot, joined, with the ones in view on '
      'top, in the colours of the theme',
      (tester) async {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(const SizedBox());
          await pump(tester, brightness: brightness);
          final MapColors(:land, :tokens) = MapColors.of(brightness);
          final teal = tokens.colors.interactive.enabled;
          final map = find.descendant(
            of: find.byType(DayMap),
            matching: find.byWidgetPredicate(
              (it) => it is CustomPaint && it.painter is DayMapPainter,
            ),
          );
          expect(
            map,
            paints
              ..rect(color: land)
              ..path(color: teal.withValues(alpha: 0.7))
              // The gate, and Alexanderplatz, which is out of view.
              ..circle(color: land)
              ..circle(color: teal)
              ..circle(color: land)
              ..circle(color: teal)
              // The gate again: its glow, and the light.
              ..circle()
              ..circle(color: tokens.colors.text.highEmphasis),
          );
        }
      },
    );
  });
}
