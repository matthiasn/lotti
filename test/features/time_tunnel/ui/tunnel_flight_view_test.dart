import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_tick_controller.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rail.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rest_view.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';

import '../flight_bench.dart';

const TunnelView _pebble = (
  filter: TunnelFilter(TunnelFilterKind.person, 'pebble'),
  months: null,
);

void main() {
  final places = find.byKey(const ValueKey('timeTunnelPlaces'));
  final options = find.byKey(const ValueKey('timeTunnelOptions'));
  final older = find.byTooltip('Older memory');
  final newer = find.byTooltip('Newer memory');
  final neighbours = find.byType(TunnelNeighbourCard);

  Finder onCard(String text) => find.descendant(
    of: find.byType(TunnelRestCard),
    matching: find.text(text),
  );

  bool canPress(WidgetTester tester, Finder tooltip) =>
      tester
          .widget<IconButton>(
            find.ancestor(of: tooltip, matching: find.byType(IconButton)),
          )
          .onPressed !=
      null;

  /// The titles of the memories shown just before and just after.
  (List<String>, List<String>) around(WidgetTester tester) {
    final cards = tester.widgetList<TunnelNeighbourCard>(neighbours);
    return (
      [
        for (final it in cards)
          if (it.isBefore) it.placed.moment.title,
      ],
      [
        for (final it in cards)
          if (!it.isBefore) it.placed.moment.title,
      ],
    );
  }

  for (final (name, size, before, after) in [
    ('a phone', flightPhone, 2, 1),
    ('a desktop', flightDesktop, 3, 2),
  ]) {
    testWidgets('at any stop $name shows the memory, what came just before and '
        'after, and the hours of that week', (tester) async {
      final bench = FlightBench(size: size);
      await bench.pump(tester);
      final motion = bench.motion(tester);
      final steps = motion.track!.steps;
      for (var at = 0; at < 14; at++) {
        expect(motion.focused!.id, steps[at].id);
        expect(find.byType(TunnelRestCard).hitTestable(), findsOneWidget);
        final ids = [
          for (final it in tester.widgetList<TunnelNeighbourCard>(neighbours))
            it.placed.moment.id,
        ];
        expect(ids, [
          for (var i = at + 1; i <= at + before; i++) steps[i].id,
          for (var i = at - 1; i >= at - after && i >= 0; i--) steps[i].id,
        ]);
        expect(
          find
              .descendant(
                of: find.byType(TunnelWeekCard),
                matching: find.text('That week'),
              )
              .hitTestable(),
          findsOneWidget,
        );
        await tester.tap(older);
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('the large card tells when and how far back, the title, one '
      'line, and what was said that day', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    bench.motion(tester).flyTo('market');
    await tester.pumpAndSettle();
    expect(onCard('Sat, Dec 12, 2026 · One week back'), findsOneWidget);
    expect(onCard('Winter market with Pebble'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TunnelRestCard),
        matching: find.textContaining('“'),
      ),
      findsOneWidget,
    );
    bench.motion(tester).flyTo('Lunch for thirty');
    await tester.pumpAndSettle();
    // An older year has not been read at first, but it comes in on the way.
    await bench.toTheBeginning(tester);
    expect(onCard('Sun, Apr 21, 2024 · 2 years back'), findsOneWidget);
    expect(onCard('It smelled of earth.'), findsOneWidget);
  });

  testWidgets('a memory beside it is flown to, and says so to a screen '
      'reader', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    final motion = bench.motion(tester)..press(3);
    await tester.pumpAndSettle();
    final (before, after) = around(tester);
    expect(find.semantics.byLabel(RegExp('Before: ')), findsNWidgets(2));
    expect(find.semantics.byLabel(RegExp('After: ')), findsOne);
    await tester.tap(neighbours.first);
    expect(motion.isAnimating, isTrue);
    await tester.pumpAndSettle();
    expect(bench.focus(tester), before.first);
    await tester.tap(neighbours.last);
    await tester.pumpAndSettle();
    await tester.tap(neighbours.last);
    await tester.pumpAndSettle();
    expect(bench.focus(tester), after.first);
  });

  testWidgets('a drag can start anywhere, on the cards too', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    bench.motion(tester).press(4);
    await tester.pumpAndSettle();
    for (final it in [
      find.byType(TunnelRestCard),
      neighbours.first,
      find.byType(TunnelWeekCard),
      find.byType(TunnelRail),
      places,
    ]) {
      final at = bench.motion(tester).step;
      await tester.timedDrag(
        it,
        const Offset(0, 110),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(bench.motion(tester).step, greaterThan(at + 0.5), reason: '$it');
    }
    expect(find.byType(TunnelOpenedCard), findsNothing);
  });

  testWidgets('on the way it names the month, and the memory passing by', (
    tester,
  ) async {
    final bench = FlightBench();
    await bench.pump(tester);
    final motion = bench.motion(tester)
      ..press(2)
      ..dragStart();
    await tester.pumpAndSettle();
    final passed = bench.focus(tester);
    for (var i = 0; i < 40; i++) {
      motion.dragBy(1);
      await tester.pump(const Duration(milliseconds: 16));
      // What is mostly gone cannot be pressed any more.
      if (tunnelRestShown(motion.away) < 0.5) {
        expect(find.byType(TunnelRestCard).hitTestable(), findsNothing);
      }
    }
    double shown(Finder it) => tester
        .widgetList<Opacity>(
          find.ancestor(of: it, matching: find.byType(Opacity)),
        )
        .fold(1, (all, it) => all * it.opacity);
    expect(motion.away, greaterThan(0.9));
    expect(shown(find.text('December')), greaterThan(0.9));
    expect(find.text(passed), findsWidgets);
    // What rests there is gone, and cannot be pressed.
    expect(find.byType(TunnelRestCard).hitTestable(), findsNothing);
    motion.dragEnd(0);
    await tester.pumpAndSettle();
    expect(shown(find.text('December')), 0);
    expect(shown(find.byType(TunnelRestCard)), 1);

    // A month of an older year comes with its year.
    motion.flyToWeek(motion.track!.steps.last.tau);
    await tester.pumpAndSettle();
    await bench.toTheBeginning(tester);
    motion
      ..dragStart()
      ..dragBy(-4);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text('April 2024'), findsOneWidget);
    motion.dragEnd(0);
    await tester.pumpAndSettle();
  });

  testWidgets('goes to the years beside this one: through the dark where that '
      'has not been read, and on wings where it has', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    final motion = bench.motion(tester);
    int year() => bench.scene(tester).year.dayAt(motion.tau).year;
    expect(find.text('2027'), findsNothing);
    await tester.tap(find.text('2025'));
    await tester.pumpAndSettle();
    expect(year(), 2025);
    expect(bench.focus(tester), 'Night market on the ice');
    tester.semantics.tap(find.semantics.byLabel('Go to 2026'));
    await tester.pump();
    expect(motion.isAnimating, isTrue);
    await tester.pumpAndSettle();
    expect(year(), 2026);
    final jumped = motion.tau;
    await tester.tap(find.text('2025'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // It is on its way, not there yet.
    expect(motion.tau, inExclusiveRange(jumped, 40));
    await tester.pumpAndSettle();
    expect(bench.focus(tester), 'Night market on the ice');
    expect(find.text('2024'), findsOneWidget);
  });

  testWidgets('where it begins there is a way back to today', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    expect(find.byType(TunnelBeginsCard), findsNothing);
    await bench.toTheBeginning(tester);
    expect(bench.focus(tester), 'Garden dome, opening day');
    expect(find.text('Where it begins').hitTestable(), findsOneWidget);
    expect(find.text('First entry, April 21, 2024'), findsOneWidget);
    expect(around(tester).$1, isEmpty);
    expect(canPress(tester, older), isFalse);
    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(bench.motion(tester).step, 0);
    expect(canPress(tester, newer), isFalse);
    expect(canPress(tester, older), isTrue);
  });

  testWidgets('it begins on the day of the first entry, also where that is no '
      'memory', (tester) async {
    final bench = FlightBench(first: DateTime(2024, 3, 2));
    await bench.pump(tester);
    await bench.toTheBeginning(tester);
    expect(bench.focus(tester), 'Garden dome, opening day');
    expect(find.text('First entry, March 2, 2024'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    // What was said first can be about a day before.
    final about = FlightBench(first: DateTime(2024, 4, 23));
    await about.pump(tester);
    await about.toTheBeginning(tester);
    expect(find.text('First entry, April 21, 2024'), findsOneWidget);
  });

  testWidgets('a photo that flies is no higher than its card on a low and wide '
      'window', (tester) async {
    for (final (size, isLow) in [
      (const Size(1024, 400), true),
      (flightDesktop, false),
    ]) {
      final bench = FlightBench(size: size, photoOf: (_) => 'photo.jpg');
      await bench.pump(tester);
      bench.motion(tester).flyTo('market');
      await tester.pumpAndSettle();
      final wide = bench.motion(tester).rest!.photo.width;
      final high =
          wide * tunnelPhotoCardSize.height / tunnelPhotoCardSize.width;
      final card = tester.getSize(find.byType(TunnelRestCard));
      expect(high, lessThanOrEqualTo(card.height + 0.01));
      expect(wide, isLow ? lessThan(400) : 400);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('of a person it is not the beginning, and the button carries the '
      'name', (tester) async {
    final bench = FlightBench(view: _pebble);
    await bench.pump(tester);
    await bench.toTheBeginning(tester);
    expect(find.byType(TunnelBeginsCard), findsNothing);
    expect(find.text('2026'), findsNothing);
    expect(
      find.descendant(of: places, matching: find.text('With Pebble')),
      findsOneWidget,
    );
    // The cross widens it by one step: first to all of that week.
    bench.motion(tester).flyToWeek(0);
    await tester.pumpAndSettle();
    final widen = find.byKey(const ValueKey('timeTunnelWiden'));
    final count = bench.scene(tester).moments.length;
    await tester.tap(widen);
    await tester.pumpAndSettle();
    expect(bench.view, _pebble);
    expect(bench.scene(tester).moments.length, greaterThan(count));
    await tester.tap(widen);
    await tester.pumpAndSettle();
    expect(bench.view.filter, isNull);
    expect(widen, findsNothing);
  });

  testWidgets('a tap opens the memory, with all of that day behind it', (
    tester,
  ) async {
    final bench = FlightBench();
    await bench.pump(tester);
    bench.motion(tester).flyTo('market');
    await tester.pumpAndSettle();
    await tester.tap(onCard('Winter market with Pebble'));
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
    final all = find.byKey(const ValueKey('timeTunnelAllOfDay'));
    await tester.ensureVisible(all);
    await tester.pumpAndSettle();
    // Only the day tells of all its hours.
    expect(find.text('8h 27m tracked'), findsNothing);
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsNothing);
    expect(find.textContaining('December 12'), findsWidgets);
    expect(find.text('8h 27m tracked'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long press keeps it quiet', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    bench.motion(tester).flyTo('market');
    await tester.pumpAndSettle();
    await tester.longPress(onCard('Winter market with Pebble'));
    await tester.pumpAndSettle();
    expect(bench.motion(tester).track!['market'], isNull);
    expect(bench.focus(tester), isNot('Winter market with Pebble'));
  });

  testWidgets('the keyboard picks and opens the memory in focus', (
    tester,
  ) async {
    final bench = FlightBench(size: flightDesktop);
    await bench.pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(bench.motion(tester).step, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(
      tester.widget<TunnelRestCard>(find.byType(TunnelRestCard)).chosen,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
  });

  testWidgets('closes, and has none of what it replaces', (tester) async {
    final bench = FlightBench();
    await bench.pump(tester);
    expect(find.byType(TunnelReadout), findsNothing);
    expect(find.byType(TunnelActions), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    expect(bench.closed, 1);
  });

  testWidgets('a week can hold hours without a category, or none at all', (
    tester,
  ) async {
    final bench = FlightBench(
      canClose: false,
      older: const [],
      lastYear: () => TunnelSources(
        now: DateTime(2026, 12, 22, 12),
        events: [
          for (final (id, day) in [('snow', 21), ('feast', 2)])
            TunnelEventSource(id: id, at: DateTime(2026, 12, day), title: id),
        ],
        daySeconds: {
          DateTime(2026, 12, 21): const {null: 5400},
        },
      ),
    );
    await bench.pump(tester);
    expect(find.byTooltip('Close'), findsNothing);
    expect(find.text('Uncategorized'), findsOneWidget);
    // Both for the week and for what has no category.
    expect(find.text('1h 30m'), findsNWidgets(2));
    await tester.tap(older);
    await tester.pumpAndSettle();
    expect(find.text('No time tracked'), findsOneWidget);
  });

  testWidgets('a journal without memories still flies, and can be left', (
    tester,
  ) async {
    final bench = FlightBench(
      older: const [],
      lastYear: () => TunnelSources(now: DateTime(2026, 12, 22, 12)),
    );
    await bench.pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(TunnelRestCard), findsNothing);
    expect(find.byTooltip('Close').hitTestable(), findsOneWidget);
  });

  group('words can be read', () {
    /// A photo as bright as can be, for every memory that has one.
    Future<void> loadWhitePhoto(WidgetTester tester) async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
      final image = await tester.runAsync(
        () => recorder.endRecording().toImage(40, 25),
      );
      final key = await TunnelPhoto.providerFor(
        '/white.jpg',
      ).obtainKey(ImageConfiguration.empty);
      PaintingBinding.instance.imageCache.putIfAbsent(
        key,
        () => OneFrameImageStreamCompleter(
          SynchronousFuture(ImageInfo(image: image!)),
        ),
      );
    }

    /// How dark the parts of [image] are that [areas] name, as the least
    /// contrast of a [color] on them.
    double contrastOn(ByteData image, int width, Rect area, Color color) {
      var least = double.infinity;
      final height = image.lengthInBytes ~/ 4 ~/ width;
      final part = area.intersect(
        Offset.zero & Size(width + 0.0, height + 0.0),
      );
      for (var y = part.top.ceil(); y < part.bottom.floor(); y++) {
        for (var x = part.left.ceil(); x < part.right.floor(); x++) {
          final at = (y * width + x) * 4;
          final ground = Color.fromARGB(
            255,
            image.getUint8(at),
            image.getUint8(at + 1),
            image.getUint8(at + 2),
          );
          final word = Color.alphaBlend(color, ground).computeLuminance();
          final behind = ground.computeLuminance();
          final contrast = word > behind
              ? (word + 0.05) / (behind + 0.05)
              : (behind + 0.05) / (word + 0.05);
          if (contrast < least) least = contrast;
        }
      }
      return least;
    }

    /// Every word over the scene, and the months of the rail, with their least
    /// contrast to what is behind them in this very frame.
    Future<Map<String, double>> contrasts(WidgetTester tester) async {
      final over = find.byType(TunnelFlightView);
      final words = <(RenderParagraph, InlineSpan, Color)>[];
      for (final it in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: over, matching: find.byType(RichText)),
      )) {
        var shown = 1.0;
        for (RenderObject? at = it; at != null; at = at.parent) {
          if (at is RenderOpacity) shown *= at.opacity;
        }
        final color = it.text.style!.color!;
        // What comes or goes is not read yet, and what is off need not be.
        if (shown < 0.9 || color == dsTokensDark.colors.text.lowEmphasis) {
          continue;
        }
        words.add((it, it.text, color));
        // The same frame without it.
        it.text = TextSpan(
          text: it.text.toPlainText(),
          style: it.text.style!.copyWith(color: const Color(0x00000000)),
        );
      }
      // Painted, not built again: that would bring the words back.
      tester.binding.rootPipelineOwner
        ..flushLayout()
        ..flushCompositingBits()
        ..flushPaint();
      final (bytes, width) = (await tester.runAsync(() async {
        final image = await captureImage(tester.element(over));
        final bytes = await image.toByteData();
        return (bytes!, image.width);
      }))!;
      final found = <String, double>{
        for (final (it, text, color) in words)
          text.toPlainText(): contrastOn(
            bytes,
            width,
            it.localToGlobal(Offset.zero) & it.size,
            color,
          ),
      };
      for (final (it, text, _) in words) {
        it.text = text;
      }
      final rail = tester.getRect(find.byType(TunnelRail));
      found['the months'] = [
        // Between two names.
        for (var month = 2; month <= 12; month++)
          contrastOn(
            bytes,
            width,
            Rect.fromLTRB(
              rail.left +
                  tunnelShareOfYear(DateTime(2026, month)) * rail.width -
                  2,
              rail.bottom - 16,
              rail.left +
                  tunnelShareOfYear(DateTime(2026, month)) * rail.width +
                  2,
              rail.bottom,
            ),
            dsTokensDark.colors.text.mediumEmphasis,
          ),
      ].min;
      return found;
    }

    for (final size in [flightPhone, flightDesktop]) {
      testWidgets('over the brightest photos and the moving light on $size', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        await loadWhitePhoto(tester);
        final bench = FlightBench(size: size, photoOf: (_) => '/white.jpg');
        await bench.pump(tester);
        final motion = bench.motion(tester);
        final least = <String, double>{};
        Future<void> look() async {
          for (final MapEntry(:key, :value) in (await contrasts(
            tester,
          )).entries) {
            if (value < (least[key] ?? double.infinity)) least[key] = value;
          }
        }

        for (var stop = 0; stop < 6; stop++) {
          await look();
          motion.press(stop.isEven ? 1 : 5);
          await tester.pumpAndSettle();
        }
        for (final pace in [350.0, 1300.0, 3200.0]) {
          motion
            ..dragStart()
            ..dragEnd(pace);
          for (var i = 0; i < 6; i++) {
            for (var frame = 0; frame < 6; frame++) {
              await tester.pump(const Duration(milliseconds: 16));
            }
            await look();
          }
          await tester.pumpAndSettle();
        }
        // It was looked at while flying, too.
        expect(
          least.keys.where(
            (it) => DateFormat.MMMM().dateSymbols.MONTHS.contains(
              it.split(' ').first,
            ),
          ),
          isNotEmpty,
        );
        for (final MapEntry(:key, :value) in least.entries) {
          expect(value, greaterThanOrEqualTo(4.5), reason: key);
        }
      });
    }
  });

  group('for a screen reader', () {
    testWidgets('the large card comes first, then the memories before and '
        'after by date, then the controls', (tester) async {
      final handle = tester.ensureSemantics();
      final bench = FlightBench();
      await bench.pump(tester);
      bench.motion(tester).press(4);
      await tester.pumpAndSettle();
      final (before, after) = around(tester);
      final read = <String>[
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          '${node.getSemanticsData().label}${node.getSemanticsData().tooltip}',
        // What has no name is the scene, which can be scrolled.
      ].where((it) => it.isNotEmpty).toList();
      int at(String text) {
        final index = read.indexWhere((it) => it.contains(text));
        expect(index, isNonNegative, reason: '$text in $read');
        return index;
      }

      final order = [
        at(bench.focus(tester)),
        // Nearest first on screen, the oldest first when read.
        for (final it in before.reversed) at('Before: $it'),
        for (final it in after) at('After: $it'),
        at('That week'),
        at('Older memory'),
        at('Memories of 2026'),
        at('View options'),
        // What stays a point of light.
        at('Pebble laughed so hard'),
      ];
      expect(order, [...order]..sort());
      expect(order.first, 0);
      handle.dispose();
    });

    testWidgets('a step is read out, and every target is large enough', (
      tester,
    ) async {
      final said = <String>[];
      tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
        SystemChannels.accessibility,
        (message) async {
          said.add('${((message! as Map)['data'] as Map)['message']}');
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      final handle = tester.ensureSemantics();
      final bench = FlightBench(isSpoken: true);
      await bench.pump(tester);
      said.clear();
      await tester.tap(older);
      await tester.pumpAndSettle();
      said.remove('null');
      expect(said.single, contains(bench.focus(tester)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.tap(places);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });

  group('large text', () {
    for (final size in [
      const Size(320, 568),
      flightPhone,
      const Size(844, 390),
      flightDesktop,
    ]) {
      testWidgets('fits $size, at rest and on the way', (tester) async {
        final bench = FlightBench(
          size: size,
          textScale: 2,
          photoOf: (id) => id.length.isEven ? '/nowhere/$id.jpg' : null,
        );
        await bench.pump(tester);
        for (var i = 0; i < 12; i++) {
          final motion = bench.motion(tester);
          expect(
            find.byType(TunnelRestCard).hitTestable(),
            findsOneWidget,
          );
          for (final type in [TunnelWeekCard, TunnelNeighbourCard]) {
            for (final card in find.byType(type).evaluate()) {
              final box = tester.getRect(find.byWidget(card.widget));
              final words = find.descendant(
                of: find.byWidget(card.widget),
                matching: find.byType(Text),
              );
              for (final it in words.evaluate()) {
                final word = tester.getRect(find.byWidget(it.widget));
                expect(word.top, greaterThanOrEqualTo(box.top));
                expect(word.bottom, lessThanOrEqualTo(box.bottom));
              }
            }
          }
          motion.press(1);
          for (var frame = 0; frame < 4; frame++) {
            await tester.pump(const Duration(milliseconds: 60));
          }
          await tester.pumpAndSettle();
        }
        await tester.tap(options);
        await tester.pumpAndSettle();
        Navigator.of(tester.element(find.byType(TimeTunnelPage))).pop();
        await tester.pumpAndSettle();
        await tester.tap(places);
        await tester.pumpAndSettle();
        // Any overflow on the way has failed the test by now.
        expect(find.text('Go to'), findsOneWidget);
      });
    }

    testWidgets('the words of the large card always have their room', (
      tester,
    ) async {
      for (final scale in [1.0, 1.3, 2.0]) {
        final bench = FlightBench(
          textScale: scale,
          photoOf: (id) => id.length.isEven ? '/nowhere/$id.jpg' : null,
        );
        await bench.pump(tester);
        for (var i = 0; i < 12; i++) {
          final scroll = tester.state<ScrollableState>(
            find.descendant(
              of: find.byType(TunnelRestCard),
              matching: find.byType(Scrollable),
            ),
          );
          expect(
            scroll.position.maxScrollExtent,
            lessThan(0.5),
            reason: '${bench.focus(tester)} at $scale',
          );
          bench.motion(tester).press(1);
          await tester.pumpAndSettle();
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('the light tick', () {
    late int ticks;

    setUp(() {
      ticks = 0;
      final wasMobile = platform.isMobile;
      platform.isMobile = true;
      addTearDown(() => platform.isMobile = wasMobile);
    });

    Future<FlightBench> pump(
      WidgetTester tester, {
      Map<String, String> stored = const {},
      bool isStill = false,
      bool isSpoken = false,
    }) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate' &&
              call.arguments == 'HapticFeedbackType.selectionClick') {
            ticks++;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final bench = FlightBench(
        stored: stored,
        isStill: isStill,
        isSpoken: isSpoken,
      );
      await bench.pump(tester);
      return bench;
    }

    /// Goes three memories back under the thumb, and one more by a button.
    Future<void> go(WidgetTester tester) async {
      await tester.timedDrag(
        find.byType(TimeTunnelPage),
        const Offset(0, 104 * 3),
        const Duration(seconds: 3),
      );
      await tester.pumpAndSettle();
      await tester.tap(older);
      await tester.pumpAndSettle();
    }

    testWidgets('is felt once for each memory', (tester) async {
      final bench = await pump(tester);
      expect(ticks, 0);
      await go(tester);
      final motion = bench.motion(tester);
      expect(ticks, motion.track!.nearestIndex(motion.step));
      expect(ticks, greaterThan(2));
    });

    testWidgets('at speed only for those that come up close', (tester) async {
      final bench = await pump(tester);
      final motion = bench.motion(tester);
      motion.flyTo(motion.track!.steps.last.id);
      await tester.pumpAndSettle();
      expect(ticks, inExclusiveRange(0, motion.track!.steps.length ~/ 2));
    });

    testWidgets('is off where it was turned off, with calm flight, reduced '
        'motion or a screen reader, and on a desktop', (tester) async {
      Future<void> stays({
        Map<String, String> stored = const {},
        bool isStill = false,
        bool isSpoken = false,
      }) async {
        final bench = await pump(
          tester,
          stored: stored,
          isStill: isStill,
          isSpoken: isSpoken,
        );
        await go(tester);
        expect(bench.motion(tester).step, greaterThan(1));
        expect(ticks, 0, reason: '$stored $isStill $isSpoken');
        await tester.pumpWidget(const SizedBox());
      }

      await stays(stored: {tunnelTickKey: 'false'});
      await stays(stored: {tunnelCalmKey: 'true'});
      await stays(isStill: true);
      await stays(isSpoken: true);
      platform.isMobile = false;
      await stays();
    });
  });

  testWidgets('the year chip and its neighbours fit narrow screens', (
    tester,
  ) async {
    final bench = FlightBench(size: const Size(280, 653), view: _pebble);
    await bench.pump(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(places).height, greaterThanOrEqualTo(48));
    expect(find.byType(DesignSystemChip), findsOneWidget);
    expect(tunnelWideRest, greaterThan(653));
  });
}
