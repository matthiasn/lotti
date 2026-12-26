import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_places.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../widget_test_utils.dart';
import '../../day_log_fixtures.dart';

const _size = Size(400, 400);

/// So many pixels from the middle of a map of [_size] that shows 4e-4 of the world.
Offset _place(double x, double y) => Offset(0.5 + x / 1e6, 0.4 + y / 1e6);

void main() {
  group('DayMapPlace', () {
    final entries = [
      DayLogEntry(logTime('sing', logAt(8, 30), minutes: 90)),
      DayLogEntry(logPhoto('choir', logAt(8, 41))),
      DayLogEntry(logAudio('song', logAt(9, 5))),
    ];
    Future<void> pump(
      WidgetTester tester, {
      List<DayLogEntry>? of,
      Size? photoSize,
      bool isNamed = false,
      bool isShort = false,
      bool isCurrent = false,
      String? position,
      Offset? towards,
      VoidCallback? onTap,
    }) => tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Center(
          child: DayMapPlace(
            entries: of ?? entries,
            photoSize: photoSize,
            isNamed: isNamed,
            isShort: isShort,
            isCurrent: isCurrent,
            position: position,
            towards: towards,
            onTap: onTap,
          ),
        ),
      ),
    );

    testWidgets('has how long the stay was, with the time tracked there, and '
        'does without AM and PM where there is no room for them', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('8:30–10:00 AM'), findsOneWidget);
      await pump(tester, isShort: true);
      expect(find.text('8:30–10:00'), findsOneWidget);
      await pump(tester, of: entries.sublist(1));
      expect(find.text('8:41–9:05 AM'), findsOneWidget);
      await pump(tester, of: [entries.last]);
      expect(find.text('9:05 AM'), findsOneWidget);
      expect(DayMapPlace.isStay([entries.first]), isTrue);
      expect(DayMapPlace.isStay([entries.last]), isFalse);
    });

    testWidgets('a photo has the task that was worked on there, or its own '
        'words, and the colour of the time', (tester) async {
      final documents = Directory.systemTemp.createTempSync('day_map_');
      await setUpTestGetIt(
        additionalSetup: () => getIt.registerSingleton<Directory>(documents),
      );
      addTearDown(() async {
        await tearDownTestGetIt();
        documents.deleteSync(recursive: true);
      });
      final photo = DayLogEntry(
        logPhoto('told', logAt(8, 50)).copyWith(
          entryText: const EntryText(plainText: 'The colony lines up.'),
        ),
      );
      final tracked = DayLogEntry(
        entries.first.entity,
        task: TestTaskFactory.create(title: 'Plan the menu'),
      );
      Finder line() => find.descendant(
        of: find.byType(DayMapPlace),
        matching: find.byWidgetPredicate(
          (it) =>
              it is ColoredBox &&
              it.color ==
                  tester
                      .element(find.byType(DayMapPlace))
                      .designTokens
                      .colors
                      .text
                      .mediumEmphasis,
        ),
      );
      const size = Size(96, 80);
      await pump(tester, of: [photo], photoSize: size, isNamed: true);
      expect(find.text('The colony lines up.'), findsOneWidget);
      expect(line(), findsNothing);
      await pump(tester, of: [tracked, photo], photoSize: size, isNamed: true);
      expect(find.text('Plan the menu'), findsOneWidget);
      expect(find.text('The colony lines up.'), findsNothing);
      expect(line(), findsOneWidget);
      // Where there is less room, and where there is no photo.
      await pump(tester, of: [tracked, photo], photoSize: size);
      expect(find.text('Plan the menu'), findsNothing);
      await pump(tester, of: [tracked, photo], isNamed: true);
      expect(find.text('Plan the menu'), findsNothing);
      expect(line(), findsOneWidget);
    });

    testWidgets('has the kind of what cannot be seen, where there is room', (
      tester,
    ) async {
      Finder icon(DayLogKind kind) => find.descendant(
        of: find.byType(DayMapPlace),
        matching: find.byIcon(dayLogIcon(kind)),
      );
      // The photo among them says most.
      await pump(tester);
      expect(icon(.photo), findsOneWidget);
      await pump(tester, of: [entries.last]);
      expect(icon(.recording), findsOneWidget);
      await pump(tester, of: [entries.last], isShort: true);
      expect(icon(.recording), findsNothing);
    });

    testWidgets('says which of the entries there it is at', (tester) async {
      await pump(tester, position: '2 of 3');
      expect(find.text('8:30–10:00 AM · 2 of 3'), findsOneWidget);
      // It asks for another one.
      expect(find.byIcon(LottiIcons.expandBoth), findsOneWidget);
      await pump(tester);
      expect(find.byIcon(LottiIcons.expandBoth), findsNothing);
    });

    testWidgets('points to a place that is off the map, on that side', (
      tester,
    ) async {
      Finder needle() => find.descendant(
        of: find.byType(DayMapPlace),
        matching: find.byIcon(LottiIconsFilled.play),
      );
      await pump(tester);
      expect(needle(), findsNothing);
      for (final towards in const [Offset(3, -3), Offset(-3, 1)]) {
        await pump(tester, towards: towards);
        final words = tester.getCenter(find.text('8:30–10:00 AM'));
        expect(
          (tester.getCenter(needle()).dx - words.dx).sign,
          towards.dx.sign,
        );
        // Where its tip is, from its middle.
        final box = tester.renderObject<RenderBox>(needle());
        final middle = box.size.center(Offset.zero);
        final tip =
            box.localToGlobal(middle + const Offset(5, 0)) -
            box.localToGlobal(middle);
        expect(tip.direction, closeTo(towards.direction, 1e-6));
      }
    });

    testWidgets('is tinted and told as the one it is at', (tester) async {
      final handle = tester.ensureSemantics();
      Color? ground() => tester
          .widget<Material>(
            find.descendant(
              of: find.byType(DayMapPlace),
              matching: find.byType(Material),
            ),
          )
          .color;
      await pump(tester);
      final quiet = ground();
      await pump(tester, isCurrent: true);
      expect(ground(), isNot(quiet));
      expect(
        tester.getSemantics(find.byType(DayMapPlace)),
        isSemantics(isSelected: true),
      );
      handle.dispose();
    });

    test('has the first photo from there', () {
      expect(DayMapPlace.photoOf(entries)?.id, 'choir');
      expect(DayMapPlace.photoOf([entries.first]), isNull);
    });

    testWidgets('tells a screen reader all that was recorded there', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pump(tester, onTap: () => taps++);
      final node = tester.getSemantics(find.byType(DayMapPlace));
      expect(
        node,
        isSemantics(
          label: '8:30 AM, Time recording; 8:41 AM, Photo; 9:05 AM, Voice note',
          isButton: true,
          hasTapAction: true,
        ),
      );
      tester.semantics.tap(find.semantics.byLabel(RegExp('8:41 AM, Photo')));
      expect(taps, 1);
      handle.dispose();
    });
  });

  group('DayMapLayout', () {
    late DayMapCamera camera;
    late DayMapArrangement arrangement;
    late ValueNotifier<DayMapStanding> standing;
    setUp(() {
      arrangement = DayMapArrangement();
      camera = DayMapCamera();
      standing = ValueNotifier((card: null, at: null, places: const {}));
    });
    tearDown(() {
      camera.dispose();
      standing.dispose();
    });

    /// A photo is 90 by 80, the time of a stay 100 by 20.
    Future<void> layout(
      WidgetTester tester,
      Map<Offset, bool> places, {
      Offset? at,
      List<Rect> covered = const [],
      List<Offset> trail = const [],
      double? foot,
      bool isBelow = false,
    }) => tester.pumpWidget(
      Center(
        child: SizedBox.fromSize(
          size: _size,
          child: CustomMultiChildLayout(
            delegate: DayMapLayout(
              camera: camera,
              places: places.keys.toSet(),
              trail: trail,
              covered: covered,
              at: at,
              most: const Size(200, 150),
              isBelow: isBelow,
              footRoom: const Rect.fromLTWH(12, 100, 200, 288),
              gap: 12,
              near: 8,
              standing: standing,
              arrangement: arrangement,
            ),
            children: [
              for (final MapEntry(key: place, value: hasPhoto)
                  in places.entries) ...[
                if (hasPhoto)
                  LayoutId(
                    id: (place, DayMapForm.photo),
                    child: const SizedBox(width: 90, height: 80),
                  ),
                if (hasPhoto)
                  LayoutId(
                    id: (place, DayMapForm.thumb),
                    child: const SizedBox(width: 60, height: 60),
                  ),
                LayoutId(
                  id: (place, DayMapForm.stay),
                  child: const SizedBox(width: 100, height: 20),
                ),
                LayoutId(
                  id: (place, DayMapForm.rim),
                  child: const SizedBox(width: 110, height: 20),
                ),
              ],
              if (at != null)
                LayoutId(
                  id: DayMapLayout.card,
                  child: const SizedBox(height: 100),
                ),
              if (foot != null)
                LayoutId(
                  id: DayMapLayout.foot,
                  child: SizedBox(height: foot),
                ),
            ],
          ),
        ),
      ),
    );

    void lookAt(Offset centre, {double span = 4e-4}) => camera
      ..hold((centre: centre, span: span), Offset.zero, Offset.zero, 0, _size);
    Offset dot(Offset at) => MapGround.toScreen(at, _size, camera.view);

    void expectApart(Iterable<Offset> all, {List<Rect> covered = const []}) {
      final rooms = standing.value.places;
      final taken = [...covered, ?standing.value.card];
      for (final MapEntry(key: place, value: (:room, hasPhoto: _))
          in rooms.entries) {
        expect(taken.any(room.overlaps), isFalse);
        expect(room.expandToInclude(Offset.zero & _size), Offset.zero & _size);
        expect(all.map(dot).any(room.contains), isFalse);
        taken.add(room);
        // At it, or on a stem.
        expect(room.inflate(76).contains(dot(place)), isTrue);
      }
    }

    testWidgets('the places before and after that are off the same edge do not '
        'lie on each other', (tester) async {
      final here = _place(0, 0);
      final before = _place(-800, 0);
      final after = _place(-900, 0);
      lookAt(here);
      await layout(
        tester,
        {here: false, before: false, after: false},
        at: here,
        trail: [before, here, after],
      );
      final places = standing.value.places;
      expect(places.keys, containsAll([before, after]));
      expect(places[before]!.room.overlaps(places[after]!.room), isFalse);
    });

    testWidgets('a place off the map that is both before and after stays where '
        'the way leaves the map', (tester) async {
      final here = _place(0, 0);
      final away = _place(-800, 0);
      lookAt(here);
      final rooms = <Rect>{};
      for (final trail in [
        [away, here],
        [away, here, away],
      ]) {
        await tester.pumpWidget(const SizedBox());
        await layout(
          tester,
          {here: false, away: false},
          at: here,
          trail: trail,
        );
        rooms.add(standing.value.places[away]!.room);
      }
      expect(rooms, hasLength(1));
    });

    testWidgets('all of them stand beside their dots, off each other, the '
        'edges and what is kept free', (tester) async {
      final places = {
        _place(-150, -60): true,
        _place(0, 0): true,
        _place(60, 20): false,
        _place(180, 120): true,
      };
      lookAt(_place(0, 0));
      const covered = [Rect.fromLTWH(0, 0, 400, 48)];
      await layout(tester, places, covered: covered);
      expect(standing.value.places.keys.toSet(), places.keys.toSet());
      expect(standing.value.places[_place(0, 0)]!.hasPhoto, isTrue);
      expectApart(places.keys, covered: covered);
    });

    testWidgets('a photo makes room for the time of another place', (
      tester,
    ) async {
      // Six in a small box: with all photos some would have nothing.
      final places = {
        for (final x in [-70.0, 0.0, 70.0])
          for (final y in [-30.0, 30.0]) _place(x, y): true,
      };
      lookAt(_place(0, 0));
      const covered = [
        Rect.fromLTWH(0, 0, 400, 110),
        Rect.fromLTWH(0, 290, 400, 110),
      ];
      await layout(tester, places, covered: covered);
      final shown = standing.value.places;
      expect(shown.keys.toSet(), places.keys.toSet());
      final withPhoto = shown.values.where((it) => it.hasPhoto).length;
      expect(withPhoto, inExclusiveRange(0, 6));
      expectApart(places.keys, covered: covered);
    });

    testWidgets('they keep their sides on the way to another place', (
      tester,
    ) async {
      final here = _place(0, 0);
      final next = _place(25, 0);
      final near = _place(12, 10);
      final stops = [(id: 'here', at: here), (id: 'next', at: next)];
      camera
        ..aim(stops, const DayMapFocus(selected: 'here'), _size)
        ..jump()
        ..aim(stops, const DayMapFocus(selected: 'next'), _size);
      await layout(tester, {near: true});
      final sides = <Offset>[];
      while (camera.follow(0.02)) {
        await tester.pump();
        final (:room, hasPhoto: _) = standing.value.places[near]!;
        sides.add(room.topLeft - dot(near));
      }
      expect(sides.length, greaterThan(5));
      expect(
        sides.every((it) => (it - sides.first).distance < 1e-6),
        isTrue,
      );
    });

    testWidgets('one is gone with its dot, and under the card', (
      tester,
    ) async {
      final here = _place(0, 0);
      final behind = _place(0, -70);
      final away = _place(500, 0);
      lookAt(here);
      await layout(tester, {behind: true, away: false}, at: here);
      final (:card, :at, :places) = standing.value;
      expect(at, here);
      expect(card!.bottom, closeTo(dot(here).dy - 12, 1e-6));
      expect(card.contains(dot(behind)), isTrue);
      expect(places, isEmpty);
    });

    testWidgets('the card of an entry without a place is at the foot, and none '
        'stands under it', (tester) async {
      final low = _place(-60, 150);
      final high = _place(60, -60);
      lookAt(_place(0, 0));
      await layout(tester, {low: true, high: true}, foot: 120);
      final (:card, :at, :places) = standing.value;
      expect(at, isNull);
      expect(card, const Rect.fromLTRB(12, 268, 212, 388));
      expect(places.keys, [high]);
    });

    testWidgets(
      'the time of the place before or after it stands on the way there '
      'where that place is off the map',
      (tester) async {
        final here = _place(0, 0);
        final before = _place(-900, 0);
        final after = _place(120, 60);
        final elsewhere = _place(0, 900);
        lookAt(here);
        await layout(
          tester,
          {before: true, after: false, elsewhere: false},
          at: here,
          trail: [elsewhere, before, here, after],
        );
        final places = standing.value.places;
        expect(places.keys, unorderedEquals([before, after]));
        final (:room, :hasPhoto) = places[before]!;
        expect(hasPhoto, isFalse);
        // As far out as it can be read, and on the line, which bends up.
        expect(room.left, inInclusiveRange(8, 24));
        expect(room.center.dy, lessThan(dot(here).dy));
        expect(room.overlaps(standing.value.card!), isFalse);
        expect(room.overlaps(places[after]!.room), isFalse);
      },
    );

    testWidgets('a smaller photo stands where there is no room for the other', (
      tester,
    ) async {
      final here = _place(0, 0);
      lookAt(here);
      await layout(
        tester,
        {here: true},
        covered: const [
          Rect.fromLTWH(0, 0, 400, 192),
          Rect.fromLTWH(0, 268, 400, 132),
        ],
      );
      final (:room, :hasPhoto) = standing.value.places[here]!;
      expect((room.size, hasPhoto), (const Size(60, 60), true));
    });

    testWidgets('a time is never nearer to the dot of another place', (
      tester,
    ) async {
      // One above the other, with the way through both.
      final low = _place(-10, 16);
      final high = _place(10, -16);
      lookAt(_place(0, 0));
      await layout(
        tester,
        {low: false, high: false},
        trail: [_place(0, 90), low, high, _place(0, -90)],
      );
      for (final (own, other) in [(low, high), (high, low)]) {
        final room = standing.value.places[own]!.room;
        expect(
          (room.center - dot(own)).distance,
          lessThan((room.center - dot(other)).distance),
        );
      }
    });

    testWidgets('a photo stands off its dot, on a stem, where the way goes by '
        'on all sides', (tester) async {
      final here = _place(0, 0);
      lookAt(here);
      final around = [
        for (final (x, y) in [
          (-60.0, -30.0),
          (60.0, -30.0),
          (60.0, 30.0),
          (-60.0, 30.0),
          (-60.0, -30.0),
        ])
          _place(x, y),
      ];
      await layout(tester, {here: true}, trail: around);
      final (:room, :hasPhoto) = standing.value.places[here]!;
      expect(hasPhoto, isTrue);
      expect(room.inflate(12).contains(dot(here)), isFalse);
    });

    for (final (open, name) in const [(-1.0, 'above'), (1.0, 'below')]) {
      testWidgets('its stem goes through a gap in the way $name, and not over '
          'it', (tester) async {
        final here = _place(0, 0);
        lookAt(here);
        await layout(
          tester,
          {here: true},
          // Too narrow for a photo to stand in.
          trail: [
            _place(-24, 60 * open),
            _place(-24, -30 * open),
            _place(24, -30 * open),
            _place(24, 60 * open),
          ],
        );
        final room = standing.value.places[here]!.room;
        expect((room.center.dy - dot(here).dy).sign, open);
      });
    }

    testWidgets('no more of the way is stood on than has to be', (
      tester,
    ) async {
      final from = _place(-120, 0);
      final to = _place(120, 0);
      lookAt(_place(0, 0));
      await layout(tester, {from: false, to: false}, trail: [from, to]);
      for (final (:room, hasPhoto: _) in standing.value.places.values) {
        for (var i = 1; i < 20; i++) {
          expect(room.contains(dot(onWayOf(from, to, i / 20))), isFalse);
        }
      }
    });

    testWidgets('they do not change sides while the map is moved by hand', (
      tester,
    ) async {
      final places = {_place(0, 0): true, _place(60, 20): false};
      lookAt(_place(0, 0));
      await layout(tester, places);
      Map<Offset, Offset> sides() => {
        for (final MapEntry(key: place, value: (:room, hasPhoto: _))
            in standing.value.places.entries)
          place: room.topLeft - dot(place),
      };
      final before = sides();
      expect(before, hasLength(2));
      for (var x = 10.0; x <= 60; x += 10) {
        lookAt(_place(x, 0));
        await tester.pump();
        final now = sides();
        for (final place in places.keys) {
          expect((now[place]! - before[place]!).distance, lessThan(1e-6));
        }
      }
    });

    testWidgets('the card stands to the side where the least of the way is', (
      tester,
    ) async {
      final here = _place(0, 80);
      final next = _place(170, 20);
      lookAt(_place(0, 0));
      await layout(tester, {next: false}, at: here, trail: [here, next]);
      final (:card, at: _, :places) = standing.value;
      expect(card!.center.dx, lessThan(dot(here).dx));
      expect(places.keys, [next]);
    });

    testWidgets('the card is rather over any place than over the one before', (
      tester,
    ) async {
      final here = _place(0, 80);
      final before = _place(-75, 40);
      // More on the other side, with the way to and fro, which weigh more together.
      final others = [
        for (var i = 0; i < 4; i++) _place(i.isEven ? 30 : 130, -15.0 + i * 10),
      ];
      lookAt(_place(0, 0));
      await layout(
        tester,
        {before: false, for (final it in others) it: false},
        at: here,
        trail: [...others, before, here],
      );
      final (:card, at: _, places: _) = standing.value;
      expect(card!.contains(dot(before)), isFalse);
      expect(others.map(dot).any(card.contains), isTrue);
    });

    testWidgets(
      'the card hangs under its dot where that is asked for, clear of '
      'the buttons at the side',
      (tester) async {
        final here = _place(170, 0);
        lookAt(_place(0, 0));
        await layout(tester, const {}, at: here, isBelow: true);
        final card = standing.value.card!;
        expect(card.top, closeTo(dot(here).dy + 12, 1e-6));
        // As far as the room at the foot goes.
        expect(card.right, lessThanOrEqualTo(212));
      },
    );

    testWidgets('the photos of all places are there where one has to go before '
        'the others', (tester) async {
      // The day of the screenshots, in small.
      final places = {
        _place(-130, 20): true,
        _place(-40, 10): true,
        _place(20, 25): false,
        _place(60, 5): true,
        _place(110, -40): true,
      };
      lookAt(_place(0, 0));
      await layout(tester, places, trail: [...places.keys]);
      final shown = standing.value.places;
      expect(shown.values.where((it) => it.hasPhoto), hasLength(4));
      expect(shown, hasLength(5));
      expectApart(places.keys);
    });

    testWidgets('the card is all on the map over a dot at its side', (
      tester,
    ) async {
      final here = _place(170, 0);
      lookAt(_place(0, 0));
      await layout(tester, const {}, at: here);
      final card = standing.value.card!;
      expect(card.right, lessThanOrEqualTo(_size.width - 12));
      expect(card.right, greaterThan(dot(here).dx));
    });
  });
}
