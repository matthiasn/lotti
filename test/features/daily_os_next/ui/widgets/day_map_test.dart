import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_anchor.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/utils/platform.dart' as platform;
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
      ..aim(stops, DayMapFocus(inView: {id}), _size)
      ..jump();

    /// The way to [ids]: what it shows each hundredth of a second.
    List<MapView> fly(DayMapCamera camera, Set<String> ids) {
      camera.aim(stops, DayMapFocus(inView: ids), _size);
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
        ..aim(stops, const DayMapFocus(inView: {'alex'}), _size);
      late MapView before;
      for (var i = 0; i < 25; i++) {
        before = camera.view;
        camera.follow(0.01);
      }
      final speed = (camera.view.centre - before.centre) / 0.01;
      before = camera.view;
      camera
        ..aim(stops, const DayMapFocus(inView: {'gate'}), _size)
        ..follow(0.01);
      final next = (camera.view.centre - before.centre) / 0.01;
      expect((next - speed).distance, lessThan(speed.distance * 0.35));
    });

    test('lights the places in view, softly', () {
      final camera = at('gate');
      expect(camera.lightOf(_gate), 1);
      camera
        ..aim(stops, const DayMapFocus(inView: {'alex'}), _size)
        ..follow(0.05);
      expect(camera.lightOf(_gate), inExclusiveRange(0.3, 1));
      expect(camera.lightOf(_alex), inExclusiveRange(0, 0.7));
      fly(camera, {'alex'});
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('stays, lit as it is, while nothing in view has a place', () {
      final camera = at('gate');
      final target = camera.target;
      camera.aim(stops, const DayMapFocus(inView: {'a note'}), _size);
      expect(camera.target, target);
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (1, 0));
    });

    test('shows the whole day and lights only what is in view', () {
      final whole = mapViewOf([for (final it in stops) it.at], _size);
      final camera = DayMapCamera()
        ..aim(stops, const DayMapFocus(inView: {'gate'}, isWhole: true), _size)
        ..jump();
      expect(camera.target, whole);
      expect((camera.lightOf(_gate), camera.lightOf(_newYork)), (1, 0));
      for (final focus in [null, const DayMapFocus(isWhole: true)]) {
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
      expect(camera.target, mapViewOf([_alex], _size));
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (1, 0));
      fly(camera, {'alex'});
      expect((camera.lightOf(_gate), camera.lightOf(_alex)), (0, 1));
    });

    test('beside a mini map it moves only for a place it does not show', () {
      final town = [stops[0], stops[2]];
      final camera = DayMapCamera()
        ..aim(town, const DayMapFocus(isWhole: true), _size)
        ..jump();
      final whole = camera.target;
      void pick(String id) => camera.aim(
        stops,
        DayMapFocus(isWhole: true, selected: id),
        _size,
        staysWide: true,
      );
      pick('alex');
      expect(camera.target, whole);
      pick('new-york');
      expect(camera.target, (centre: _newYork, span: whole.span));
    });

    test('stays where it was moved by hand, and lights what comes', () {
      final camera = at('gate');
      final held = camera.view;
      camera.hold(held, Offset.zero, const Offset(40, 30), 0, _size);
      final moved = camera.view;
      expect(
        moved.centre,
        held.centre - const Offset(40, 30) * (held.span / _size.shortestSide),
      );
      camera
        ..aim(
          stops,
          const DayMapFocus(inView: {'alex'}, isHeld: true),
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
      expect((way.first - _gate).distance, lessThan(1e-7));
      expect((way.last - _alex).distance, lessThan(1e-7));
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

  group('DayMap by hand', () {
    final day = [
      DayLogEntry(logAudio('gate', logAt(8), place: brandenburgGate)),
      DayLogEntry(logPhoto('gate-photo', logAt(9), place: brandenburgGate)),
      DayLogEntry(logNote('note', logAt(10), 'Nowhere')),
      DayLogEntry(logPhoto('alex', logAt(11), place: alexanderplatz)),
    ];
    late List<String> picked;
    late ValueNotifier<DayMapFocus?> focus;
    late ScrollController page;
    setUp(() {
      picked = [];
      focus = ValueNotifier(const DayMapFocus(isWhole: true));
      page = ScrollController();
      final was = platform.isDesktop;
      platform.isDesktop = true;
      addTearDown(() => platform.isDesktop = was);
    });
    tearDown(() {
      focus.dispose();
      page.dispose();
    });

    Future<void> pump(
      WidgetTester tester, {
      List<DayLogEntry>? entries,
      bool isInPage = false,
      bool isFixed = false,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                SizedBox.fromSize(
                  size: _size,
                  child: DayMap(
                    entries: entries ?? day,
                    focus: focus,
                    isInPage: isInPage,
                    onPick: (entry) => picked.add(entry.id),
                    onMove: isFixed
                        ? null
                        : () => focus.value = focus.value!.put(isHeld: true),
                  ),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
          overrides: [mapTilesOverride()],
        ),
      );
      await tester.pump();
    }

    DayMapCamera camera(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((it) => it.painter)
        .whereType<DayMapPainter>()
        .single
        .camera;

    /// Where the place [at] is on the screen.
    Offset spotOf(WidgetTester tester, Offset at) =>
        tester.getTopLeft(find.byType(DayMap)) +
        MapGround.toScreen(at, _size, camera(tester).view);

    /// With a mouse. The first [kPanSlop] only make it a drag.
    Future<void> drag(WidgetTester tester, Offset from, Offset by) async {
      final mouse = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(kPanSlop, 0));
      await mouse.moveBy(by);
      await mouse.up();
      await tester.pumpAndSettle();
    }

    testWidgets(
      'a click on a dot picks its entry, also once the map was moved',
      (
        tester,
      ) async {
        await pump(tester);
        await tester.tapAt(
          spotOf(tester, _alex),
          kind: PointerDeviceKind.mouse,
        );
        expect(picked, ['alex']);
        final before = spotOf(tester, _alex);
        await drag(
          tester,
          tester.getCenter(find.byType(DayMap)),
          const Offset(-60, 40),
        );
        final after = spotOf(tester, _alex);
        expect(after.dx, closeTo(before.dx - 60, 0.01));
        expect(after.dy, closeTo(before.dy + 40, 0.01));
        // The drag was no click, and nothing is where the dot used to be.
        await tester.tapAt(before, kind: PointerDeviceKind.mouse);
        expect(picked, ['alex']);
        await tester.tapAt(after, kind: PointerDeviceKind.mouse);
        expect(picked, ['alex', 'alex']);
      },
    );

    testWidgets('a drag that starts on a dot moves the map and picks nothing', (
      tester,
    ) async {
      await pump(tester);
      final from = spotOf(tester, _alex);
      await drag(tester, from, const Offset(-50, 0));
      expect(spotOf(tester, _alex).dx, closeTo(from.dx - 50, 0.01));
      expect(picked, isEmpty);
      expect(focus.value!.isHeld, isTrue);
    });

    testWidgets('where dots lie on each other it asks which entry is meant', (
      tester,
    ) async {
      focus.value = const DayMapFocus(isWhole: true, selected: 'gate');
      await pump(tester);
      await tester.pumpAndSettle();
      await tester.tapAt(spotOf(tester, _gate));
      await tester.pumpAndSettle();
      expect(picked, isEmpty);
      final DesignSystemContextMenuAnchor(:items) = tester.widget(
        find.byType(DesignSystemContextMenuAnchor),
      );
      expect(
        [for (final it in items) (it.label.split(' · ').last, it.isSelected)],
        [('Voice note', true), ('Photo', false)],
      );
      // Gone from the day, gone from the choice.
      await pump(tester, entries: day.sublist(1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Voice note'), findsNothing);
      await tester.tap(find.textContaining('Photo'));
      await tester.pumpAndSettle();
      expect(picked, ['gate-photo']);
      expect(find.textContaining('Photo'), findsNothing);
    });

    testWidgets('the wheel zooms at the pointer and leaves the page alone', (
      tester,
    ) async {
      await pump(tester);
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      final spot = spotOf(tester, _alex);
      final before = camera(tester).view.span;
      await tester.sendEventToBinding(mouse.hover(spot));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
      await tester.pumpAndSettle();
      expect(camera(tester).view.span, closeTo(before / 2, 1e-12));
      expect((spotOf(tester, _alex) - spot).distance, lessThan(0.01));
      expect(page.offset, 0);
    });

    testWidgets('two fingers on a trackpad move it, and pinch it', (
      tester,
    ) async {
      await pump(tester);
      final span = camera(tester).view.span;
      final centre = tester.getCenter(find.byType(DayMap));
      final pad = await tester.createGesture(kind: PointerDeviceKind.trackpad);
      await pad.panZoomStart(centre);
      await pad.panZoomUpdate(centre, pan: const Offset(0, -40));
      final before = spotOf(tester, _alex);
      await pad.panZoomUpdate(centre, pan: const Offset(0, -90));
      await pad.panZoomEnd();
      await tester.pumpAndSettle();
      expect(spotOf(tester, _alex).dy, closeTo(before.dy - 50, 0.01));
      // The same as some systems send it.
      final wheel = TestPointer(9, PointerDeviceKind.trackpad)..hover(centre);
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, -50)));
      await tester.pumpAndSettle();
      expect(spotOf(tester, _alex).dy, closeTo(before.dy, 0.01));
      expect(camera(tester).view.span, span);
      final pinch = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      await pinch.panZoomStart(centre);
      await pinch.panZoomUpdate(centre, scale: 1.2);
      await pinch.panZoomUpdate(centre, scale: 2);
      await pinch.panZoomEnd();
      await tester.pumpAndSettle();
      expect(camera(tester).view.span, closeTo(span / 2, span / 100));
      expect(page.offset, 0);
    });

    testWidgets('in a page the wheel and one finger scroll that, two fingers '
        'move the map', (tester) async {
      await pump(tester, isInPage: true);
      final view = camera(tester).view;
      final centre = tester.getCenter(find.byType(DayMap));
      final mouse = TestPointer(1, PointerDeviceKind.mouse)..hover(centre);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 30)));
      await tester.dragFrom(centre, const Offset(0, -40));
      await tester.pumpAndSettle();
      expect(page.offset, greaterThan(30));
      expect(camera(tester).view, view);
      final offset = page.offset;
      final first = await tester.startGesture(
        centre - const Offset(40, 30),
        pointer: 7,
      );
      final second = await tester.startGesture(
        centre + const Offset(40, -30),
        pointer: 8,
      );
      for (var i = 0; i < 4; i++) {
        await first.moveBy(const Offset(0, -10));
        await second.moveBy(const Offset(0, -10));
      }
      await first.up();
      await second.up();
      await tester.pumpAndSettle();
      expect(camera(tester).view.centre.dy, greaterThan(view.centre.dy));
      expect(page.offset, offset);
    });

    testWidgets('has buttons to zoom with on a desktop', (tester) async {
      await pump(tester);
      final span = camera(tester).view.span;
      await tester.tap(find.byTooltip('Zoom In'));
      await tester.pumpAndSettle();
      expect(camera(tester).view.span, closeTo(span / 2, 1e-12));
      await tester.tap(find.byTooltip('Zoom Out'));
      await tester.pumpAndSettle();
      expect(camera(tester).view.span, closeTo(span, 1e-12));
      platform.isDesktop = false;
      await pump(tester);
      expect(find.byTooltip('Zoom In'), findsNothing);
    });

    testWidgets('shows a hand over a dot, and an open one elsewhere', (
      tester,
    ) async {
      await pump(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: spotOf(tester, _alex));
      MouseCursor cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
      await mouse.moveBy(const Offset(1, 0));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.click);
      await mouse.moveBy(const Offset(0, 90));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grab);
      await mouse.removePointer();
    });

    testWidgets('without a word for its moves it cannot be moved', (
      tester,
    ) async {
      await pump(tester, isFixed: true);
      final view = camera(tester).view;
      await drag(
        tester,
        tester.getCenter(find.byType(DayMap)),
        const Offset(-60, 0),
      );
      await tester.tapAt(spotOf(tester, _alex));
      await tester.pumpAndSettle();
      expect(camera(tester).view, view);
      expect(picked, isEmpty);
      expect(find.byTooltip('Zoom In'), findsNothing);
    });

    testWidgets('the mini map goes to the entry it is at, and stays at the '
        'last place for one without', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Center(
            child: SizedBox.square(
              dimension: 112,
              child: DayMap.mini(entries: day, focus: focus),
            ),
          ),
          overrides: [mapTilesOverride()],
        ),
      );
      for (final (id, at) in [
        ('gate', _gate),
        ('note', _gate),
        ('alex', _alex),
        ('note', _gate),
      ]) {
        focus.value = DayMapFocus(isHeld: true, current: id);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        if (id == 'alex') {
          expect(camera(tester).traveller, isNotNull, reason: 'on its way');
        }
        await tester.pumpAndSettle();
        expect(
          (camera(tester).view.centre - at).distance,
          lessThan(1e-9),
          reason: id,
        );
      }
      expect(find.text('© OSM'), findsOneWidget);
      expect(find.byTooltip('Zoom In'), findsNothing);
      expect(find.bySemanticsLabel('Hide map'), findsNothing);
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
      focus = ValueNotifier(const DayMapFocus(inView: {'gate'}));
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
      focus.value = const DayMapFocus(inView: {'note', 'alex'});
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
      focus = ValueNotifier(const DayMapFocus(inView: {'gate'}));
      await pump(tester);
      before.dispose();
      focus.value = const DayMapFocus(inView: {'alex'});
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
      focus.value = const DayMapFocus(inView: {'alex'});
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
