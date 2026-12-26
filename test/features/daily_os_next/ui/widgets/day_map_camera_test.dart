import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';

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
      ..aim(stops, DayMapFocus(inView: {id}, current: id), _size)
      ..jump();

    /// The way to [ids]: what it shows each hundredth of a second.
    List<MapView> fly(DayMapCamera camera, Set<String> ids) {
      camera.aim(stops, DayMapFocus(inView: ids, current: ids.first), _size);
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
        ..aim(
          stops,
          const DayMapFocus(inView: {'alex'}, current: 'alex'),
          _size,
        );
      late MapView before;
      for (var i = 0; i < 25; i++) {
        before = camera.view;
        camera.follow(0.01);
      }
      final speed = (camera.view.centre - before.centre) / 0.01;
      before = camera.view;
      camera
        ..aim(
          stops,
          const DayMapFocus(inView: {'gate'}, current: 'gate'),
          _size,
        )
        ..follow(0.01);
      final next = (camera.view.centre - before.centre) / 0.01;
      expect((next - speed).distance, lessThan(speed.distance * 0.35));
    });

    test('lights the places in view, softly', () {
      final camera = at('gate');
      expect(camera.lightOf(_gate), 1);
      camera
        ..aim(
          stops,
          const DayMapFocus(inView: {'alex'}, current: 'alex'),
          _size,
        )
        ..follow(0.05);
      expect(camera.lightOf(_gate), inExclusiveRange(0.3, 1));
      expect(camera.lightOf(_alex), inExclusiveRange(0, 0.7));
      fly(camera, {'alex'});
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('stays, with no place lit, at an entry without one, and sets off from '
        'the last to the next', () {
      final camera = at('gate');
      final target = camera.target;
      camera
        ..aim(
          stops,
          const DayMapFocus(inView: {'a note'}, current: 'a note'),
          _size,
        )
        ..jump();
      expect(camera.target, target);
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 0));
      camera.aim(stops, const DayMapFocus(selected: 'alex'), _size);
      expect((camera.traveller! - _gate).distance, lessThan(1e-9));
    });

    test('lights the one place it is at, not all those in view', () {
      final camera = DayMapCamera()
        ..aim(
          stops,
          const DayMapFocus(inView: {'gate', 'alex'}, current: 'alex'),
          _size,
        )
        ..jump();
      expect(camera.target, mapViewOf([_gate, _alex], _size));
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('shows the whole day with none lit until one is picked', () {
      final whole = mapViewOf([for (final it in stops) it.at], _size);
      final camera = at('gate');
      for (final focus in [
        null,
        const DayMapFocus(inView: {'gate'}, isWhole: true, current: 'gate'),
      ]) {
        camera
          ..aim(stops, focus, _size)
          ..jump();
        expect(camera.target, whole);
        expect((camera.lightOf(_gate), camera.lightOf(_newYork)), (0, 0));
      }
    });

    test('goes to the entry that was picked, before those in view', () {
      final camera = at('gate')
        ..aim(
          stops,
          const DayMapFocus(inView: {'gate'}, isWhole: true, selected: 'alex'),
          _size,
        );
      expect((camera.target.centre - _alex).distance, lessThan(1e-12));
      // No closer than to see where it was before.
      final gate = MapGround.toScreen(_gate, _size, camera.target);
      expect((Offset.zero & _size).contains(gate), isTrue);
      expect(
        camera.target.span,
        greaterThan(mapViewOf([_alex], _size).span),
      );
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (1, 0));
      fly(camera, {'alex'});
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('has room over a single entry for its card', () {
      final camera = DayMapCamera()
        ..aim(stops, const DayMapFocus(selected: 'alex'), _size, lower: 0.1)
        ..jump();
      final spot = MapGround.toScreen(_alex, _size, camera.view);
      expect(spot.dx, closeTo(_size.width / 2, 1e-6));
      expect(spot.dy, closeTo(_size.height * 0.6, 1e-6));
    });

    test('stays where it was moved by hand, and lights what comes', () {
      final camera = at('gate');
      final held = camera.view;
      camera.hold(held, Offset.zero, const Offset(40, 30), 0, _size);
      final moved = camera.view;
      final by = const Offset(40, 30) * (held.span / _size.shortestSide);
      expect((moved.centre - (held.centre - by)).distance, lessThan(1e-12));
      camera
        ..aim(
          stops,
          const DayMapFocus(inView: {'alex'}, isHeld: true, current: 'alex'),
          _size,
        )
        ..jump();
      expect(camera.view, moved);
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('zooms by hand around the spot, as far as there is a map', () {
      final camera = at('gate');
      final held = camera.view;
      const spot = Offset(300, 40);
      Offset place() =>
          camera.view.centre +
          (spot - _size.center(Offset.zero)) *
              (camera.view.span / _size.shortestSide);
      final before = place();
      camera.hold(held, spot, spot, 1, _size);
      expect(camera.view.span, closeTo(held.span / 2, 1e-12));
      expect((place() - before).distance, lessThan(1e-12));
      camera.hold(held, spot, spot, 20, _size);
      expect(_kilometres(camera.view), closeTo(0.2, 0.001));
      camera.hold(held, spot, spot, -40, _size);
      expect(camera.view.span, 0.9);
      expect(camera.view.centre.dy, inInclusiveRange(0, 1));
    });

    test('the light sets off from where it is, also for a place the map is '
        'almost at', () {
      final camera = at('gate')
        ..aim(stops, const DayMapFocus(selected: 'new-york'), _size);
      while ((camera.view.centre - _gate).distance <
          (_newYork - _gate).distance / 2) {
        camera.follow(0.01);
      }
      final there = camera.traveller!;
      final way = (_newYork - _gate).distance;
      final near = camera.view.centre + Offset(0, way / 200);
      expect((there - near).distance, greaterThan(way / 50));
      camera.aim(
        [...stops, (id: 'near', at: near)],
        const DayMapFocus(selected: 'near'),
        _size,
      );
      expect((camera.traveller! - there).distance, lessThan(way / 1000));
    });

    test('the light travels along the line from one place to the next', () {
      final camera = at('gate');
      expect(camera.traveller, isNull);
      camera.aim(stops, const DayMapFocus(selected: 'alex'), _size);
      final way = [
        for (var i = 0; i < 1000 && camera.follow(0.01); i++) camera.traveller!,
      ];
      expect((way.first - _gate).distance, lessThan(3e-7));
      expect((way.last - _alex).distance, lessThan(3e-7));
      for (var i = 1; i < way.length; i++) {
        expect(way[i].dx, greaterThanOrEqualTo(way[i - 1].dx));
      }
      // Bowed as the line is, not straight across.
      final middle = way[way.length ~/ 2];
      final straight = Offset.lerp(
        _gate,
        _alex,
        (middle.dx - _gate.dx) / (_alex.dx - _gate.dx),
      )!;
      expect(
        (middle - straight).distance,
        greaterThan((_alex - _gate).distance / 100),
      );
      expect(camera.traveller, isNull);
      // Sent back on its way it sets off from where it is.
      camera.aim(stops, const DayMapFocus(selected: 'gate'), _size);
      for (var i = 0; i < 40; i++) {
        camera.follow(0.01);
      }
      final there = camera.traveller!;
      camera
        ..aim(stops, const DayMapFocus(selected: 'new-york'), _size)
        ..follow(0.001);
      expect(
        (camera.traveller! - there).distance,
        lessThan((_newYork - _gate).distance / 100),
      );
    });
  });
}
