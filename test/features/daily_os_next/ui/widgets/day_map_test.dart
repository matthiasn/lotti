import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_places.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_anchor.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../map/vector_tile_bytes.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../../widgets/map/map_test_utils.dart';
import '../../day_log_fixtures.dart';

const _size = Size(360, 240);
final Offset _gate = worldPoint(brandenburgGate.$1, brandenburgGate.$2);
final Offset _alex = worldPoint(alexanderplatz.$1, alexanderplatz.$2);

void main() {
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
    late Directory documents;
    setUp(() async {
      documents = Directory.systemTemp.createTempSync('day_map_');
      await setUpTestGetIt(
        additionalSetup: () => getIt.registerSingleton<Directory>(documents),
      );
      picked = [];
      focus = ValueNotifier(const DayMapFocus(isWhole: true));
      page = ScrollController();
      final was = platform.isDesktop;
      platform.isDesktop = true;
      addTearDown(() => platform.isDesktop = was);
    });
    tearDown(() async {
      focus.dispose();
      page.dispose();
      await tearDownTestGetIt();
      documents.deleteSync(recursive: true);
    });

    Future<void> pump(
      WidgetTester tester, {
      List<DayLogEntry>? entries,
      bool isInPage = false,
      bool isFixed = false,
      bool hasCard = false,
      Size size = _size,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                SizedBox.fromSize(
                  size: size,
                  child: DayMap(
                    entries: entries ?? day,
                    focus: focus,
                    isInPage: isInPage,
                    hasCard: hasCard,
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

    testWidgets(
      'in a page it says once that a finger more moves it, when one is '
      'drawn sideways',
      (tester) async {
        await pump(tester, isInPage: true);
        final centre = tester.getCenter(find.byType(DayMap));
        final hint = find.text('Move the map with two fingers');
        await tester.dragFrom(centre, const Offset(0, -40));
        await tester.pump();
        expect(hint, findsNothing);
        final view = camera(tester).view;
        await tester.dragFrom(centre, const Offset(-90, 0));
        await tester.pump();
        expect(hint, findsOneWidget);
        expect(camera(tester).view, view);
        await tester.pump(const Duration(seconds: 4));
        expect(hint, findsNothing);
        await tester.dragFrom(centre, const Offset(-90, 0));
        await tester.pump();
        expect(hint, findsNothing);
      },
    );

    testWidgets('the zoom buttons keep the entry it is at where it is', (
      tester,
    ) async {
      focus.value = const DayMapFocus(selected: 'alex', current: 'alex');
      await pump(tester);
      await tester.pumpAndSettle();
      await drag(
        tester,
        tester.getCenter(find.byType(DayMap)),
        const Offset(-50, 20),
      );
      final spot = spotOf(tester, _alex);
      final span = camera(tester).view.span;
      await tester.tap(find.byTooltip('Zoom In'));
      await tester.pumpAndSettle();
      expect(camera(tester).view.span, closeTo(span / 2, 1e-12));
      expect((spotOf(tester, _alex) - spot).distance, lessThan(0.01));
    });

    testWidgets('a screen reader picks among the entries of a place', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, size: const Size(480, 560));
      await tester.pumpAndSettle();
      tester.semantics.tap(
        find.semantics.byLabel('8:00 AM, Voice note; 9:00 AM, Photo'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(' · Photo'));
      expect(picked, ['gate-photo']);
      handle.dispose();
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

    testWidgets('a time is as easy to hit as a dot, a little beside it too', (
      tester,
    ) async {
      await pump(
        tester,
        entries: [
          day.first,
          DayLogEntry(logAudio('alex', logAt(11), place: alexanderplatz)),
        ],
      );
      final time = tester.getRect(
        find.ancestor(
          of: find.text('11:00 AM'),
          matching: find.byType(DayMapPlace),
        ),
      );
      final dot = spotOf(tester, _alex);
      // Away from the dot, which would be hit itself.
      final beside = time.center.dy > dot.dy
          ? time.bottomCenter + const Offset(0, 6)
          : time.topCenter - const Offset(0, 6);
      await tester.tapAt(beside);
      await tester.pumpAndSettle();
      expect(picked, ['alex']);
    });

    testWidgets('no arrowhead stands where two legs cross', (tester) async {
      const places = [
        (52.530, 13.360),
        (52.510, 13.400),
        (52.530, 13.400),
        (52.510, 13.360),
      ];
      await pump(
        tester,
        entries: [
          for (final (i, place) in places.indexed)
            DayLogEntry(logAudio('n$i', logAt(8 + i), place: place)),
        ],
      );
      final heads = <Offset>[];
      expect(
        find.descendant(
          of: find.byType(DayMap),
          matching: find.byWidgetPredicate(
            (it) => it is CustomPaint && it.painter is DayMapPainter,
          ),
        ),
        paints..everything((method, arguments) {
          if (method == #translate) {
            heads.add(
              Offset(arguments[0] as double, arguments[1] as double),
            );
          }
          return true;
        }),
      );
      final trail = [
        for (final place in places)
          MapGround.toScreen(
            worldPoint(place.$1, place.$2),
            _size,
            camera(tester).view,
          ),
      ];
      List<Offset> leg(int i) => [
        for (var at = 0; at <= 64; at++)
          onWayOf(trail[i], trail[i + 1], at / 64),
      ];
      for (final (own, other) in [(0, 2), (2, 0)]) {
        final head = heads.singleWhere(
          (it) => leg(own).any((at) => (at - it).distance < 0.5),
        );
        expect(
          leg(other).map((at) => (at - head).distance).reduce(math.min),
          greaterThan(8),
        );
      }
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

    group('beside the list', () {
      const large = Size(480, 560);
      Rect card(WidgetTester tester) =>
          tester.getRect(find.byType(DayFlightEntry));
      Rect map(WidgetTester tester) => tester.getRect(find.byType(DayMap));
      Offset dot(WidgetTester tester, Offset at) =>
          map(tester).topLeft +
          MapGround.toScreen(at, large, camera(tester).view);

      testWidgets(
        'it goes from entry to entry, each on it at its dot, on the side '
        'where the way does not go',
        (
          tester,
        ) async {
          await pump(tester, size: large, hasCard: true);
          // The whole day is no entry.
          expect(find.byType(DayFlightEntry), findsNothing);
          for (final (id, at) in [('gate-photo', _gate), ('alex', _alex)]) {
            // Come to by scrolling, with others in view.
            focus.value = DayMapFocus(
              inView: const {'gate', 'gate-photo', 'alex'},
              current: id,
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            if (id == 'alex') {
              expect(camera(tester).traveller, isNotNull, reason: 'on its way');
            }
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<DayFlightEntry>(find.byType(DayFlightEntry))
                  .entry
                  .id,
              id,
            );
            final spot = dot(tester, at);
            expect(card(tester).left, lessThan(spot.dx));
            expect(card(tester).right, greaterThan(spot.dx));
            // Alexanderplatz is further up.
            if (id == 'alex') {
              expect(card(tester).bottom, lessThan(spot.dy));
              expect(card(tester).bottom, greaterThan(spot.dy - 24));
            } else {
              expect(card(tester).top, greaterThan(spot.dy));
              expect(card(tester).top, lessThan(spot.dy + 24));
            }
            expect(map(tester).contains(card(tester).topLeft), isTrue);
          }
        },
      );

      testWidgets(
        'the card goes with its dot, and is never cut off at a side',
        (
          tester,
        ) async {
          focus.value = const DayMapFocus(current: 'alex');
          await pump(tester, size: large, hasCard: true);
          await tester.pumpAndSettle();
          final before = card(tester);
          final spot = dot(tester, _alex);
          final from = map(tester).bottomLeft + const Offset(40, -40);
          await drag(tester, from, const Offset(0, 30));
          expect(card(tester).top, closeTo(before.top + 30, 0.01));
          await drag(
            tester,
            map(tester).bottomLeft + const Offset(240, -40),
            const Offset(-200, 0),
          );
          expect(dot(tester, _alex).dx, closeTo(spot.dx - 200, 0.01));
          expect(card(tester).left, lessThan(before.left));
          expect(card(tester).left, greaterThan(map(tester).left));
        },
      );

      testWidgets('it fades in once the map is there', (tester) async {
        focus.value = const DayMapFocus(current: 'gate');
        await pump(tester, size: large, hasCard: true);
        await tester.pumpAndSettle();
        double shown() => tester
            .widget<Opacity>(
              find.ancestor(
                of: find.byType(DayFlightEntry),
                matching: find.byType(Opacity),
              ),
            )
            .opacity;
        expect(shown(), 1);
        focus.value = const DayMapFocus(current: 'alex');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(shown(), 0);
        await tester.tapAt(card(tester).center);
        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle();
        expect(shown(), 1);
      });

      testWidgets('one without a place is at the foot, with the places before '
          'and after it on the map and none lit', (tester) async {
        focus.value = const DayMapFocus(current: 'gate');
        await pump(tester, size: large, hasCard: true);
        await tester.pumpAndSettle();
        focus.value = const DayMapFocus(selected: 'note', current: 'note');
        await tester.pumpAndSettle();
        expect(find.text('Nowhere'), findsOneWidget);
        expect(
          find.text('No location saved · between 9:00 AM and 11:00 AM'),
          findsOneWidget,
        );
        expect(card(tester).center.dy, greaterThan(map(tester).center.dy));
        for (final at in [_gate, _alex]) {
          expect(map(tester).contains(dot(tester, at)), isTrue);
          expect(camera(tester).lightOf(at), 0);
        }
      });

      for (final (name, next, isLeft) in [
        ('left', (52.5219, 13.3422), true),
        ('right', alexanderplatz, false),
      ]) {
        testWidgets('it leaves the way free that goes on to the $name', (
          tester,
        ) async {
          final market = logNote('market', logAt(8), 'Two crates');
          focus.value = const DayMapFocus(selected: 'alex', current: 'alex');
          await pump(
            tester,
            size: large,
            hasCard: true,
            entries: [
              // Further down, so the card is over the dot.
              DayLogEntry(
                market.copyWith(
                  geolocation: logPhoto(
                    '',
                    logAt(8),
                    place: (52.5100, 13.3850),
                  ).geolocation,
                ),
              ),
              DayLogEntry(logAudio('alex', logAt(9), place: brandenburgGate)),
              DayLogEntry(logAudio('next', logAt(10), place: next)),
            ],
          );
          await tester.pumpAndSettle();
          final from = dot(tester, _gate);
          expect(card(tester).bottom, lessThan(from.dy));
          expect(from.dx < map(tester).center.dx, isLeft);
          final to = dot(tester, worldPoint(next.$1, next.$2));
          for (final done in [0.1, 0.3, 0.5]) {
            expect(
              card(tester).contains(onWayOf(from, to, done)),
              isFalse,
              reason: '$done',
            );
          }
        });
      }

      testWidgets('photos stand on stems off a way that is dense, and the legs '
          'that are not looked at stay back', (tester) async {
        final entries = [
          for (final (i, place) in const [
            (52.5251, 13.3694),
            brandenburgGate,
            (52.5138, 13.3926),
            (52.5169, 13.4019),
            alexanderplatz,
            (52.5145, 13.3501),
          ].indexed)
            DayLogEntry(logPhoto('p$i', logAt(8 + i), place: place)),
        ];
        for (final entry in entries) {
          createImageFile(entry.entity as JournalImage);
        }
        focus.value = const DayMapFocus(isWhole: true, current: 'p0');
        await pump(tester, size: large, hasCard: true, entries: entries);
        await tester.pumpAndSettle();
        final tokens = tester.element(find.byType(DayMap)).designTokens;
        final painted = find.descendant(
          of: find.byType(DayMap),
          matching: find.byWidgetPredicate(
            (it) => it is CustomPaint && it.painter is DayMapPainter,
          ),
        );
        expect(
          painted,
          paints
            ..line(
              color: tokens.colors.background.level02,
              strokeWidth: tokens.spacing.step2,
            )
            ..line(color: tokens.colors.text.mediumEmphasis),
        );
        focus.value = const DayMapFocus(selected: 'p2', current: 'p2');
        await tester.pumpAndSettle();
        final teal = tokens.colors.interactive.enabled;
        final heads = <Color>{};
        expect(
          painted,
          paints..everything((method, arguments) {
            if (method == #drawPath) {
              final Paint(:color, :strokeJoin) = arguments[1] as Paint;
              if (strokeJoin == StrokeJoin.round) heads.add(color);
            }
            return true;
          }),
        );
        expect(
          heads.map((it) => it.toARGB32()),
          containsAll([
            teal.toARGB32(),
            teal.withValues(alpha: MapGround.faintLeg).toARGB32(),
          ]),
        );
      });

      testWidgets('the number on it asks for another entry of its place', (
        tester,
      ) async {
        focus.value = const DayMapFocus(current: 'gate');
        await pump(tester, size: large, hasCard: true);
        await tester.pumpAndSettle();
        await tester.tap(find.text('1 of 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining(' · Photo'));
        expect(picked, ['gate-photo']);
      });

      testWidgets('while it is open the photos of other places are smaller', (
        tester,
      ) async {
        createImageFile(day.last.entity as JournalImage);
        await pump(tester, size: large, hasCard: true);
        await tester.pumpAndSettle();
        Iterable<double> heights() => tester
            .widgetList<DayMapPlace>(find.byType(DayMapPlace))
            .where((it) => it.entries.first.id == 'alex')
            .map((it) => it.photoSize?.height)
            .nonNulls;
        final before = heights().reduce(math.max);
        // All of them have their words then.
        Set<bool> named() => {
          for (final it in tester.widgetList<DayMapPlace>(
            find.byType(DayMapPlace),
          ))
            it.isNamed,
        };
        expect(named(), {true});
        focus.value = const DayMapFocus(selected: 'note', current: 'note');
        await tester.pumpAndSettle();
        // One without a place leaves the map to them.
        expect(heights().reduce(math.max), before);
        focus.value = const DayMapFocus(selected: 'gate', current: 'gate');
        await tester.pumpAndSettle();
        expect(heights().reduce(math.max), lessThan(before));
        expect(named(), {false});
      });

      testWidgets('nothing is left of a dot that its edge would cut', (
        tester,
      ) async {
        // Close around the dot of the card, which has to be over some of them.
        final entries = [
          DayLogEntry(logPhoto('at', logAt(8), place: brandenburgGate)),
          for (var i = 0; i < 48; i++)
            DayLogEntry(
              logAudio(
                'n$i',
                logAt(9, i),
                place: (
                  brandenburgGate.$1 + (i ~/ 6 - 3.5) * 0.0008,
                  // Askew, or none or all of a column would be cut.
                  brandenburgGate.$2 + (i % 6 - 2.5 + i / 48) * 0.0018,
                ),
              ),
            ),
        ];
        createImageFile(entries.first.entity as JournalImage);
        focus.value = const DayMapFocus(selected: 'at', current: 'at');
        await pump(tester, size: large, hasCard: true, entries: entries);
        await tester.pumpAndSettle();
        final painted = find.descendant(
          of: find.byType(DayMap),
          matching: find.byWidgetPredicate(
            (it) => it is CustomPaint && it.painter is DayMapPainter,
          ),
        );
        final plates =
            (tester.widget<CustomPaint>(painted).painter! as DayMapPainter)
                .standing
                .value;
        final cut = [
          for (final entry in entries.skip(1))
            if (worldPoint(entry.place!.latitude, entry.place!.longitude)
                case final at when !plates.places.containsKey(at))
              if (MapGround.toScreen(at, large, camera(tester).view)
                  case final spot
                  when plates.card!.inflate(7).contains(spot) &&
                      !plates.card!.deflate(7).contains(spot))
                spot,
        ];
        expect(cut, isNotEmpty);
        final left = <Path>[];
        expect(
          painted,
          paints..everything((method, arguments) {
            if (method == #clipPath) left.add(arguments[0] as Path);
            return true;
          }),
        );
        for (final spot in cut) {
          expect(left.any((it) => !it.contains(spot)), isTrue);
        }
      });

      testWidgets('without the room for it there is no card', (tester) async {
        focus.value = const DayMapFocus(selected: 'alex', current: 'alex');
        await pump(tester);
        await tester.pumpAndSettle();
        expect(find.byType(DayFlightEntry), findsNothing);
      });
    });

    testWidgets('without a card the place says which of its entries it is at, '
        'and the corner is kept for the way back to the whole day', (
      tester,
    ) async {
      List<Rect> kept() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((it) => it.painter)
          .whereType<DayMapPainter>()
          .single
          .covered;
      const corner = Rect.fromLTWH(350, 0, 10, 10);
      await pump(tester);
      expect(find.textContaining(' of 2'), findsNothing);
      expect(kept().any(corner.overlaps), isFalse);

      focus.value = const DayMapFocus(selected: 'gate-photo');
      await tester.pumpAndSettle();
      expect(find.textContaining('8:00–9:00 AM · 2 of 2'), findsOneWidget);
      expect(kept().any(corner.overlaps), isTrue);
    });

    testWidgets('without the room for AM and PM only the first and the last '
        'place of the day have them', (tester) async {
      await pump(
        tester,
        size: const Size(360, 300),
        entries: [
          DayLogEntry(logAudio('first', logAt(7), place: brandenburgGate)),
          DayLogEntry(logAudio('mid', logAt(15), place: (52.505, 13.39))),
          DayLogEntry(logAudio('last', logAt(18), place: alexanderplatz)),
        ],
      );
      await tester.pumpAndSettle();
      for (final time in ['7:00 AM', '3:00', '6:00 PM']) {
        expect(find.text(time), findsOneWidget, reason: time);
      }
    });

    testWidgets('a tap on the photo of a place picks it, one on the time of '
        'several entries asks which', (tester) async {
      Finder place(bool hasPhoto) => find.byWidgetPredicate(
        (it) =>
            it is DayMapPlace &&
            (it.photoSize != null) == hasPhoto &&
            it.entries.length == 2,
      );
      final photo = day[1].entity as JournalImage;
      createImageFile(photo);
      await pump(tester, size: const Size(480, 560));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(place(true).first));
      expect(picked, ['gate-photo']);
      picked.clear();
      // The list has the photo of the one it is at.
      focus.value = const DayMapFocus(selected: 'gate', current: 'gate');
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(place(false)));
      await tester.pumpAndSettle();
      expect(picked, isEmpty);
      await tester.tap(find.textContaining(' · Photo'));
      expect(picked, ['gate-photo']);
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
      focus = ValueNotifier(
        const DayMapFocus(inView: {'gate'}, current: 'gate'),
      );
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
      expect(camera.view.centre.dx, closeTo(_gate.dx, 1e-6));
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
      expect(camera.view.centre.dx, closeTo(_gate.dx, 1e-6));
      expect(painter(tester).stops, hasLength(4));
    });

    testWidgets(
      'has every place of the day as a dot, joined, with the one it is at on '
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
              // What stays back, and the leg that is looked at.
              ..path(color: teal.withValues(alpha: MapGround.faintLeg))
              ..path(color: land)
              ..path(color: teal)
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
