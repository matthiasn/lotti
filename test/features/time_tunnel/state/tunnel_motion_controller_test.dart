import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';

TunnelWeek _week(double weight, [double? unmarked]) => TunnelWeek(
  weight: weight,
  unmarkedWeight: unmarked ?? weight,
  goalLevel: 0.5,
  goalValue: null,
);

/// Fifty-two equal weeks: 0.75 deep each in either mode.
final List<TunnelWeek> _even = List.filled(52, _week(1));

/// A year whose first week is three times as heavy as the others.
final List<TunnelWeek> _uneven = [_week(3), ...List.filled(51, _week(1))];

TunnelPlacedMoment _memory(
  String id,
  double tau, {
  double weight = 0.5,
  bool isSummary = false,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: id,
    at: DateTime(2026, 12, 22).subtract(Duration(hours: (tau * 168).round())),
    title: id,
    cue: '',
    weight: weight,
    isSummary: isSummary,
  ),
  tau: tau,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
);

void main() {
  late TunnelMotionController motion;
  late int notifications;

  TunnelMotionController create(WidgetTester tester, List<TunnelWeek> weeks) {
    motion = TunnelMotionController(vsync: tester)..setWeeks(weeks);
    addTearDown(motion.dispose);
    notifications = 0;
    motion.addListener(() => notifications++);
    return motion;
  }

  testWidgets('goes to a week at once, also while it flies', (tester) async {
    create(tester, _even)
      ..setWeeks(_even, moments: [_memory('far', 40)])
      ..play(onEnd: () {});
    await tester.pump(const Duration(seconds: 1));
    expect(motion.isRiding, isTrue);
    motion.jumpToWeek(12);
    expect(motion.isRiding, isFalse);
    expect(motion.tau, 12);
    await tester.pump(const Duration(seconds: 1));
    expect(motion.tau, 12);
  });

  testWidgets('starts at now with the year in place', (tester) async {
    final empty = TunnelMotionController(vsync: tester);
    addTearDown(empty.dispose);
    expect(empty.maxTau, 0);
    expect(empty.fraction, 1);
    expect(empty.cameraZ, 0);

    create(tester, _even);
    expect(motion.tau, 0);
    expect(motion.cameraZ, 0);
    expect(motion.fraction, 1);
    expect(motion.mode, TunnelTimeMode.memory);
    expect(motion.depths.total, closeTo(39, 1e-9));
    // The camera stops a little short of the far end.
    expect(motion.maxTau, 51.6);
    expect(motion.hasTravelled, isFalse);
    expect(motion.isAnimating, isFalse);
  });

  testWidgets('the oldest memory comes up close however deep its week is', (
    tester,
  ) async {
    // Regression: the camera stopped 0.4 of a week short of the end. In a
    // last week made deep by marks that is several depth units, so a card
    // at the far end of it never grew out of its point of light.
    final deepEnd = [...List.filled(51, _week(0.18)), _week(3.6, 0.18)];
    create(tester, deepEnd);
    final lastWeek = motion.depths.zOf(52) - motion.depths.zOf(51);
    expect(lastWeek, greaterThan(10));

    motion
      ..travel(1000)
      ..stop();
    expect(motion.tau, motion.maxTau);
    // At the end, the camera is a fixed depth from the year's far edge.
    expect(motion.depths.total - motion.cameraZ, closeTo(0.3, 1e-9));
    final oldest = motion.depths.zOf(51.99) - motion.cameraZ;
    expect(TunnelProjection.scaleAt(oldest), greaterThan(0.56));

    // Calendar time keeps its 0.4 of a week.
    motion.mode = TunnelTimeMode.calendar;
    await tester.pumpAndSettle();
    expect(motion.maxTau, closeTo(51.6, 1e-9));
  });

  testWidgets('travels by depth and stays inside the year', (tester) async {
    create(tester, _even);

    motion
      ..travel(0.75)
      ..stop();
    expect(motion.tau, closeTo(1, 1e-9));
    expect(motion.hasTravelled, isTrue);
    expect(notifications, greaterThan(0));

    motion
      ..travel(-5)
      ..stop();
    expect(motion.tau, 0);
    // Already at now: nothing moved, nobody is told.
    final before = notifications;
    motion
      ..travel(-5)
      ..stop();
    expect(notifications, before);
    expect(motion.isFast, isFalse);

    motion
      ..travel(1000)
      ..stop();
    expect(motion.tau, 51.6);
    expect(motion.fraction, closeTo(1 - 51.6 / 52, 1e-9));
  });

  testWidgets('a deep week takes more travel than a thin one', (tester) async {
    create(tester, _uneven);
    // Week 0 holds 3 of 54 parts of the same total depth.
    const first = 39 * 3 / 54;
    motion
      ..travel(first / 2)
      ..stop();
    expect(motion.tau, closeTo(0.5, 1e-9));
    motion
      ..travel(first / 2 + 39 / 54)
      ..stop();
    expect(motion.tau, closeTo(2, 1e-9));
  });

  testWidgets('a drag moves 0.014 depth a pixel', (tester) async {
    create(tester, _even);
    motion
      ..dragStart()
      ..dragBy(100);
    expect(motion.cameraZ, closeTo(1.4, 1e-9));
    motion.dragBy(-40);
    expect(motion.cameraZ, closeTo(0.84, 1e-9));
    await tester.pumpAndSettle();
    expect(motion.cameraZ, closeTo(0.84, 1e-9));
    expect(motion.speed, 0);
  });

  testWidgets('a fling carries on and dies away', (tester) async {
    create(tester, _even);
    motion
      ..dragStart()
      ..dragBy(100)
      ..dragEnd(500);
    expect(motion.isAnimating, isTrue);
    final released = motion.cameraZ;

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final early = motion.cameraZ - released;
    // The exact distance of a decaying speed, not one step of it.
    expect(early, closeTo(7 / 3 * (1 - math.exp(-3 * 0.016)), 1e-6));

    for (var frame = 0; frame < 400; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(motion.isAnimating, isFalse);
    // Velocity 7 decaying at 3 per second covers 7 / 3 in all, less the
    // tail below the resting speed.
    expect(motion.cameraZ - released, closeTo(7 / 3, 0.02));
  });

  testWidgets('a slow release does not fling', (tester) async {
    create(tester, _even);
    motion
      ..dragStart()
      ..dragBy(100)
      ..dragEnd(1);
    final released = motion.cameraZ;
    await tester.pumpAndSettle();
    expect(motion.cameraZ, released);
  });

  testWidgets('a long frame advances the fling by one short step', (
    tester,
  ) async {
    create(tester, _even);
    // Regression: released exactly at now, the fling used to be cancelled
    // on its first frame.
    motion
      ..dragStart()
      ..dragEnd(500);
    await tester.pump();
    expect(motion.isAnimating, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(
      motion.cameraZ,
      closeTo(7 / 3 * (1 - math.exp(-3 * 0.05)), 1e-6),
    );
    await tester.pumpAndSettle();
    expect(motion.tau, greaterThan(1));
  });

  testWidgets('a fling stops at either end of the year', (tester) async {
    create(tester, _even);
    motion
      ..travel(0.3)
      ..stop()
      ..dragStart()
      ..dragEnd(-2000);
    await tester.pumpAndSettle();
    expect(motion.tau, 0);
    expect(motion.isAnimating, isFalse);

    motion
      ..travel(38)
      ..stop()
      ..dragStart()
      ..dragEnd(5000);
    await tester.pumpAndSettle();
    expect(motion.tau, 51.6);
    expect(motion.isAnimating, isFalse);
  });

  testWidgets('touching the scene stops a fling', (tester) async {
    create(tester, _even);
    motion
      ..dragStart()
      ..dragEnd(2000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    motion.dragStart();
    final held = motion.tau;
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(motion.tau, held);
    // Only the cards still come back.
    await tester.pumpAndSettle();
    expect(motion.tau, held);
    expect(motion.isAnimating, isFalse);
  });

  testWidgets('the wheel and the keys stop a fling too', (tester) async {
    create(tester, _even);
    motion
      ..dragStart()
      ..dragEnd(2000);
    await tester.pump();
    motion
      ..travel(0.006)
      ..stop();
    await tester.pump(const Duration(milliseconds: 16));
    expect(motion.isAnimating, isFalse);
  });

  testWidgets('switching time eases the depths while the date stays put', (
    tester,
  ) async {
    create(tester, _uneven);
    motion
      ..travel(39 * 3 / 54)
      ..stop();
    expect(motion.tau, closeTo(1, 1e-9));
    final memoryZ = motion.cameraZ;

    motion.mode = TunnelTimeMode.calendar;
    expect(motion.mode, TunnelTimeMode.calendar);
    expect(motion.isAnimating, isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Part of the way from 2.17 deep to 0.75 deep, on the same date.
    expect(motion.tau, closeTo(1, 1e-9));
    expect(motion.cameraZ, inExclusiveRange(0.75, memoryZ));

    await tester.pumpAndSettle();
    expect(motion.isAnimating, isFalse);
    expect(motion.cameraZ, closeTo(0.75, 1e-9));
    expect(motion.depths.total, closeTo(39, 1e-9));

    // Choosing the mode already shown changes nothing.
    final before = notifications;
    motion.mode = TunnelTimeMode.calendar;
    expect(notifications, before);
    expect(motion.isAnimating, isFalse);
  });

  testWidgets('a mark eases its week deeper; a new year snaps in', (
    tester,
  ) async {
    create(tester, _even);
    motion
      ..travel(0.75 * 3)
      ..stop()
      ..setWeeks([_week(2.2, 1), ...List.filled(51, _week(1))]);
    expect(motion.isAnimating, isTrue);
    expect(motion.depths.total, closeTo(39, 1e-9));
    await tester.pumpAndSettle();
    // The marked week is 2.2 times as deep; the rest are untouched.
    expect(motion.depths.total, closeTo(39 + 0.75 * 1.2, 1e-9));
    expect(motion.tau, closeTo(3, 1e-9));

    motion.setWeeks(List.filled(2, _week(1)));
    expect(motion.isAnimating, isFalse);
    expect(motion.depths.total, closeTo(1.5, 1e-9));
    expect(motion.tau, 1.6);
  });

  testWidgets('with reduced motion nothing animates', (tester) async {
    create(tester, _uneven);
    motion
      ..setReduceMotion(value: true)
      ..dragStart()
      ..dragBy(100)
      ..dragEnd(3000);
    // Travel stops on release.
    expect(motion.isAnimating, isFalse);
    final tau = motion.tau;

    // Depth changes apply at once.
    motion.mode = TunnelTimeMode.calendar;
    expect(motion.isAnimating, isFalse);
    expect(motion.depths.zOf(1), 0.75);
    expect(motion.tau, tau);

    // Asking again changes nothing.
    final before = notifications;
    motion.setReduceMotion(value: true);
    expect(motion.reduceMotion, isTrue);
    expect(notifications, before);
  });

  testWidgets('a time switch keeps the date in focus, past the new end too', (
    tester,
  ) async {
    // Regression: the last week is deep in memory time, so the camera gets
    // further into it than calendar time allows, and switching moved it.
    final deepEnd = [...List.filled(51, _week(0.18)), _week(3.6, 0.18)];
    for (final reduceMotion in [true, false]) {
      create(tester, deepEnd);
      motion
        ..setReduceMotion(value: reduceMotion)
        ..travel(1000)
        ..stop();
      final tau = motion.tau;
      motion.mode = TunnelTimeMode.calendar;
      await tester.pumpAndSettle();
      expect(motion.maxTau, lessThan(tau));
      expect(motion.tau, tau);
      // Further back is not possible, and is not a step forward either.
      motion
        ..travel(0.1)
        ..stop();
      expect(motion.tau, tau);
      motion
        ..travel(-0.1)
        ..stop();
      expect(motion.tau, lessThan(tau));
    }
  });

  testWidgets('turning reduced motion on redraws a fling at rest', (
    tester,
  ) async {
    create(tester, _even)
      ..dragStart()
      ..dragEnd(2000);
    final before = notifications;
    motion.setReduceMotion(value: true);
    expect(motion.speed, 0);
    expect(notifications, before + 1);
  });

  testWidgets('turning reduced motion on finishes what was moving', (
    tester,
  ) async {
    create(tester, _uneven);
    motion
      ..mode = TunnelTimeMode.calendar
      ..dragStart()
      ..dragEnd(2000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(motion.isAnimating, isTrue);

    motion.setReduceMotion(value: true);
    expect(motion.isAnimating, isFalse);
    expect(motion.depths.zOf(1), 0.75);
    final tau = motion.tau;
    await tester.pump(const Duration(milliseconds: 100));
    expect(motion.tau, tau);

    // Off again: flings and easing are back.
    motion
      ..setReduceMotion(value: false)
      ..mode = TunnelTimeMode.memory;
    expect(motion.isAnimating, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('the year strip jumps to a place in the year', (tester) async {
    create(tester, _even);
    motion.jumpToFraction(0.5);
    expect(motion.cameraZ, closeTo(19.5, 1e-9));
    expect(motion.fraction, closeTo(0.5, 1e-9));
    expect(motion.tau, closeTo(26, 1e-9));

    motion.jumpToFraction(4);
    expect(motion.tau, 0);
    motion.jumpToFraction(-1);
    expect(motion.tau, 51.6);

    motion
      ..dragStart()
      ..dragEnd(-3000)
      ..jumpToFraction(0.5);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(motion.tau, closeTo(26, 1e-9));
    expect(motion.isAnimating, isFalse);
  });

  testWidgets('steps a whole week at a time for assistive technology', (
    tester,
  ) async {
    create(tester, _uneven);
    motion.stepWeeks(1);
    expect(motion.tau, 1);
    motion.stepWeeks(2);
    expect(motion.tau, 3);
    motion.stepWeeks(-9);
    expect(motion.tau, 0);
  });

  testWidgets('an idle tick tells nobody', (tester) async {
    create(tester, _even);
    motion.advance(0.016);
    expect(notifications, 0);
    expect(motion.hasTravelled, isFalse);
  });

  group('with memories', () {
    // A week is 0.75 deep: these lie at depth 3, 4.5, 15 and 38.25.
    final moments = [
      _memory('near', 4),
      _memory('project', 6, weight: 5, isSummary: true),
      _memory('middle', 20),
      _memory('oldest', 51),
    ];

    TunnelMotionController withMemories(WidgetTester tester) =>
        create(tester, _even)..setWeeks(_even, moments: moments);

    Future<void> settle(WidgetTester tester, {required int fps}) async {
      final frame = Duration(microseconds: 1000000 ~/ fps);
      for (var i = 0; i < 20 * fps && motion.isAnimating; i++) {
        await tester.pump(frame);
      }
      expect(motion.isAnimating, isFalse);
    }

    testWidgets('a flick lands on a memory, at any frame rate', (
      tester,
    ) async {
      for (final fps in [30, 60, 120]) {
        withMemories(tester)
          ..dragStart()
          // Would stop 4.67 deep, on the finished project.
          ..dragEnd(1000);
        await tester.pump();
        await settle(tester, fps: fps);
        expect(motion.tau, closeTo(4, 1e-9), reason: '$fps fps');
      }
    });

    testWidgets('a flick to now rests at now, not on the memory near it', (
      tester,
    ) async {
      withMemories(tester)
        ..jumpTo(moments.first)
        ..dragStart()
        ..dragEnd(-3000);
      await tester.pump();
      await settle(tester, fps: 60);
      expect(motion.tau, 0);
    });

    testWidgets('a slow release settles on a memory right there', (
      tester,
    ) async {
      withMemories(tester)
        ..jumpToFraction(1 - 3.4 / 39)
        ..dragStart()
        ..dragEnd(0);
      await tester.pump();
      await settle(tester, fps: 60);
      expect(motion.tau, closeTo(4, 1e-9));
      // With none so near it stays where it was let go.
      motion
        ..jumpToFraction(1 - 10 / 39)
        ..dragStart()
        ..dragEnd(0);
      await tester.pumpAndSettle();
      expect(motion.cameraZ, closeTo(10, 1e-9));
    });

    testWidgets('no flick is faster than the cap, and slower when calm', (
      tester,
    ) async {
      for (final (calm, most) in [
        (false, TunnelMotionController.maxFlingSpeed),
        (true, TunnelMotionController.maxCalmFlingSpeed),
      ]) {
        create(tester, _even)
          ..calm = calm
          ..dragStart()
          ..dragEnd(90000);
        expect(motion.speed, closeTo(most, 1e-9));
        expect(motion.streakSpeed, calm ? 0 : motion.speed);
        await tester.pumpAndSettle();
        expect(motion.cameraZ, closeTo(most / 3, 0.02));
      }
    });

    testWidgets('a memory past the reach of the cap is landed on without '
        'breaking it', (tester) async {
      // Regression: the flick was sped up to reach it, to 15 when calm.
      create(tester, _even)
        ..setWeeks(_even, moments: [_memory('far', 5 / 0.75)])
        ..calm = true
        ..dragStart()
        ..dragEnd(90000);
      expect(
        motion.speed,
        closeTo(TunnelMotionController.maxCalmFlingSpeed, 1e-9),
      );
      await tester.pumpAndSettle();
      expect(motion.cameraZ, closeTo(5, 1e-9));
    });

    testWidgets('fast travel stays fast until it is well below that', (
      tester,
    ) async {
      create(tester, _even)
        ..dragStart()
        ..dragEnd(1000);
      final seen = <(bool, double)>[];
      motion.addListener(() => seen.add((motion.isFast, motion.speed)));
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      // Fast once, then slow; the change comes at 1.5, not at 4.
      final lastFast = seen.lastIndexWhere((s) => s.$1);
      expect(seen.take(lastFast + 1).every((s) => s.$1), isTrue);
      expect(seen[lastFast].$2, inInclusiveRange(1.5, 1.7));
      expect(seen.last, (false, 0.0));
    });

    testWidgets('a ride stops at the memories, never the project, and rests '
        'on the oldest until it is told where to go', (tester) async {
      var ends = 0;
      withMemories(tester).play(onEnd: () => ends++);
      expect(motion.isRiding, isTrue);
      expect(motion.hasTravelled, isTrue);
      await tester.pump();
      final slow = <int>{};
      for (var i = 0; i < 1500 && ends == 0; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        if (i > 5 && !motion.isFast) slow.add(motion.tau.round());
        // No streaks, and nothing but the stops turns into a card.
        expect(motion.streakSpeed, 0);
        expect(motion.focus!.ids, {'near', 'middle', 'oldest'});
        if (i > 60) expect(motion.focus!.others, 0);
      }
      expect(motion.tau, closeTo(51, 1e-6));
      expect(slow, containsAll([4, 20, 51]));
      expect(slow, isNot(contains(6)));
      await tester.pump(const Duration(seconds: 1));
      expect(motion.isRiding, isTrue);
      expect(motion.tau, closeTo(51, 1e-6));
      expect(ends, 1);
      motion.jumpTo(null);
      expect(motion.isRiding, isFalse);
      expect(motion.tau, 0);
      expect(motion.focus, isNull);
      await tester.pumpAndSettle();
      expect(motion.isAnimating, isFalse);
    });

    testWidgets('a ride goes on from where the traveller is, and starts over '
        'only once the oldest is reached', (tester) async {
      withMemories(tester)
        ..jumpToWeek(10)
        ..play(onEnd: () {});
      var nearest = motion.tau;
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        if (motion.tau < nearest) nearest = motion.tau;
      }
      expect(motion.focus!.ids, {'middle', 'oldest'});
      expect(nearest, closeTo(10, 1e-6));
      expect(motion.tau, greaterThan(11));

      motion
        ..jumpToWeek(51)
        ..play(onEnd: () {});
      expect(motion.tau, 0);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.pump(const Duration(milliseconds: 40));
      expect(motion.focus!.ids, {'near', 'middle', 'oldest'});
      motion.stopRide();
      await tester.pumpAndSettle();
    });

    testWidgets('a ride can be taken over, and the other memories come back', (
      tester,
    ) async {
      var ends = 0;
      withMemories(tester).play(onEnd: () => ends++);
      await tester.pump();
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(motion.focus!.others, 0);
      // The wheel takes over too.
      motion.travel(-0.1);
      expect(motion.isRiding, isFalse);
      // They ease in, all the way, and do not pop up.
      await tester.pump(const Duration(milliseconds: 50));
      expect(motion.focus!.others, inExclusiveRange(0, 0.5));
      await tester.pumpAndSettle();
      expect(motion.focus, isNull);
      expect(ends, 0);
    });

    testWidgets('a ride that is over leaves nothing behind for the wheel', (
      tester,
    ) async {
      // Regression: its stops stayed cards while all others became points.
      withMemories(tester)
        ..play(onEnd: () {})
        ..jumpTo(null);
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        motion.travel(1);
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(motion.isFast, isTrue);
      expect(motion.focus!.ids, isEmpty);
      await tester.pumpAndSettle();
    });

    testWidgets('a fast flick shows only the memory it lands on', (
      tester,
    ) async {
      // Regression: with hundreds of events their cards flickered past.
      withMemories(tester)
        ..dragStart()
        ..dragEnd(4000);
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(motion.isFast, isTrue);
      expect(motion.focus!.ids, isNot(contains('near')));
      expect(motion.focus!.others, lessThan(0.5));
      await tester.pumpAndSettle();
      expect(motion.focus, isNull);
    });

    testWidgets('there is nothing to play without a memory to stop at', (
      tester,
    ) async {
      create(tester, _even)
        ..setWeeks(_even, moments: [moments[1]])
        ..play(onEnd: () {});
      expect(motion.canPlay, isFalse);
      expect(motion.hasStops, isFalse);
      expect(motion.isRiding, isFalse);
      expect(motion.nextStop, isNull);
      expect(withMemories(tester).canPlay, isTrue);
    });

    testWidgets('the memories can be walked one by one', (tester) async {
      withMemories(tester);
      final walked = <String>[];
      while (motion.nextStop != null) {
        final next = motion.nextStop!;
        walked.add(next.moment.id);
        motion.jumpTo(next);
      }
      expect(walked, ['near', 'middle', 'oldest']);
      motion.jumpTo(null);
      expect(motion.tau, 0);
    });

    testWidgets('calm straightens the path, at once with reduced motion', (
      tester,
    ) async {
      withMemories(tester).calm = true;
      expect(motion.sway, 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(motion.sway, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(motion.sway, 0);
      motion
        ..setReduceMotion(value: true)
        ..calm = false;
      expect(motion.sway, 1);
      expect(motion.isAnimating, isFalse);
    });

    testWidgets('reduced motion ends a ride where it is', (tester) async {
      withMemories(tester).play(onEnd: () {});
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final at = motion.tau;
      expect(at, greaterThan(0));
      motion.setReduceMotion(value: true);
      expect(motion.isRiding, isFalse);
      expect(motion.isAnimating, isFalse);
      expect(motion.tau, at);
    });

    testWidgets('whatever ends a ride says so, even where nothing moves', (
      tester,
    ) async {
      // Regression: at now, before the ride has set off, the controls stayed
      // hidden.
      for (final end in <void Function()>[
        () => motion.travel(-1),
        () => motion.setReduceMotion(value: true),
      ]) {
        withMemories(tester);
        await tester.pumpAndSettle();
        motion.play(onEnd: () {});
        notifications = 0;
        end();
        expect(motion.isRiding, isFalse);
        expect(motion.tau, 0);
        expect(notifications, greaterThan(0));
      }
    });

    testWidgets('a drag that turns into a flick has the speed of the flick', (
      tester,
    ) async {
      // Regression: the speed of the drag was added on top of the cap.
      for (final calm in [true, false]) {
        create(tester, _even)
          ..calm = calm
          ..dragStart()
          ..dragBy(100)
          ..dragEnd(90000);
        expect(
          motion.speed,
          closeTo(
            calm
                ? TunnelMotionController.maxCalmFlingSpeed
                : TunnelMotionController.maxFlingSpeed,
            1e-9,
          ),
        );
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a ride that starts while the depths still ease starts on the '
        'date in focus', (tester) async {
      // Regression: it began at another date.
      create(tester, _uneven)
        ..setWeeks(_uneven, moments: moments)
        ..jumpToFraction(1 - 39 * 3 / 54 / 39)
        ..mode = TunnelTimeMode.calendar;
      expect(motion.tau, closeTo(1, 1e-9));
      motion
        ..play(onEnd: () {})
        ..advance(0);
      expect(motion.tau, closeTo(1, 1e-9));
      motion.stop();
      await tester.pumpAndSettle();
    });
  });

  group('through more than a year', () {
    /// 52 weeks, then a calendar year of 40, then 24 more; 92 of them read.
    const edges = <double>[0, 52, 92, 116];
    final weeks = List.filled(92, _week(1));
    final memories = [
      _memory('last-a', 20),
      _memory('last-b', 48),
      _memory('older-a', 60),
      _memory('older-b', 85),
    ];

    void begin(WidgetTester tester) =>
        create(tester, weeks).setWeeks(weeks, moments: memories, edges: edges);

    testWidgets('the strip is of the year the traveller is in', (tester) async {
      begin(tester);
      expect(motion.year, (near: 0, far: 52));
      motion.jumpToWeek(51.9);
      expect(motion.year, (near: 0, far: 52));
      motion.jumpToWeek(52);
      expect(motion.year, (near: 52, far: 92));
      expect(motion.fraction, closeTo(1, 1e-9));
      motion.jumpToWeek(72);
      expect(motion.fraction, closeTo(0.5, 1e-9));

      // From one end to the other, it does not leave that year.
      for (final (fraction, tau) in [
        (0.25, 82.0),
        (0.0, motion.maxTau),
        (1.0, 52.0),
        (7.0, 52.0),
      ]) {
        motion.jumpToFraction(fraction);
        expect(motion.tau, closeTo(tau, 1e-6));
        expect(motion.year, (near: 52, far: 92));
      }
      motion
        ..jumpToWeek(10)
        ..jumpToFraction(0);
      expect(motion.year, (near: 0, far: 52));
      expect(motion.fraction, closeTo(0, 1e-3));
    });

    testWidgets('a year still to be read is no place to be', (tester) async {
      begin(tester);
      motion.jumpToWeek(110);
      expect(motion.tau, motion.maxTau);
      expect(motion.year, (near: 52, far: 92));

      // Once it is there it goes on, and nothing moves for that.
      final tau = motion.tau;
      final z = motion.cameraZ;
      motion.setWeeks(
        List.filled(116, _week(1)),
        moments: memories,
        edges: edges,
      );
      expect(motion.tau, tau);
      expect(motion.cameraZ, closeTo(z, 1e-9));
      motion.jumpToWeek(110);
      expect(motion.tau, 110);
      expect(motion.year, (near: 92, far: 116));
      await tester.pumpAndSettle();
    });

    testWidgets('a ride ends with its year, and starts over there', (
      tester,
    ) async {
      begin(tester);
      var ended = 0;
      for (final (start, oldest) in [(0.0, 48.0), (52.0, 85.0)]) {
        motion.jumpToWeek(start);
        expect(motion.isYearOver, isFalse);
        motion.play(onEnd: () => ended++);
        final from = ended;
        for (var i = 0; i < 1500 && ended == from; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(ended, from + 1);
        // It rests just before the memory, so that it is seen.
        expect(motion.tau, closeTo(oldest, 1.5));
        expect(motion.isYearOver, isTrue);
        motion.play(onEnd: () {});
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        expect(motion.tau, closeTo(start, 1));
        motion.stop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a year without a memory has nothing to play', (tester) async {
      create(tester, List.filled(116, _week(1))).setWeeks(
        List.filled(116, _week(1)),
        moments: [
          for (final it in memories)
            if (it.tau < 52 || it.tau > 92) it,
        ],
        edges: edges,
      );
      expect(motion.canPlay, isTrue);
      motion.jumpToWeek(60);
      expect(motion.canPlay, isFalse);
      expect(motion.hasStops, isTrue);
    });

    testWidgets('memory by memory it goes on into the year before', (
      tester,
    ) async {
      begin(tester);
      final walked = <String>[];
      for (var i = 0; i < 9; i++) {
        final next = motion.nextStop;
        if (next == null) break;
        walked.add(next.moment.id);
        motion.jumpTo(next);
      }
      expect(walked, ['last-a', 'last-b', 'older-a', 'older-b']);
    });
  });
}
