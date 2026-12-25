import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_close_limit.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';

TunnelWeek _week(double weight, [double? unmarked]) => TunnelWeek(
  weight: weight,
  unmarkedWeight: unmarked ?? weight,
  goalLevel: 0.5,
  goalValue: null,
);

/// Fifty-two equal weeks: 0.75 deep each.
final List<TunnelWeek> _even = List.filled(52, _week(1));

/// A year whose first week is three times as heavy as the others.
final List<TunnelWeek> _uneven = [_week(3), ...List.filled(51, _week(1))];

TunnelPlacedMoment _memory(
  String id,
  double tau, {
  double weight = 0.5,
  bool isSummary = false,
  bool hasPhoto = false,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: id,
    at: DateTime(2026, 12, 22).subtract(Duration(hours: (tau * 168).round())),
    title: id,
    cue: '',
    weight: weight,
    isSummary: isSummary,
    photoPath: hasPhoto ? '/nowhere/$id.jpg' : null,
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

    // In an even year that is 0.4 of a week.
    motion.setWeeks(_even);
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

  testWidgets('new weights ease the depths while the date stays put', (
    tester,
  ) async {
    create(tester, _uneven);
    motion
      ..travel(39 * 3 / 54)
      ..stop();
    expect(motion.tau, closeTo(1, 1e-9));
    final before = motion.cameraZ;

    motion.setWeeks(_even);
    expect(motion.isAnimating, isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Part of the way from 2.17 deep to 0.75 deep, on the same date.
    expect(motion.tau, closeTo(1, 1e-9));
    expect(motion.cameraZ, inExclusiveRange(0.75, before));

    await tester.pumpAndSettle();
    expect(motion.isAnimating, isFalse);
    expect(motion.cameraZ, closeTo(0.75, 1e-9));
    expect(motion.depths.total, closeTo(39, 1e-9));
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
    motion.setWeeks(_even);
    expect(motion.isAnimating, isFalse);
    expect(motion.depths.zOf(1), 0.75);
    expect(motion.tau, tau);

    // Asking again changes nothing.
    final before = notifications;
    motion.setReduceMotion(value: true);
    expect(motion.reduceMotion, isTrue);
    expect(notifications, before);
  });

  testWidgets('new weights keep the date in focus, past the new end too', (
    tester,
  ) async {
    // Regression: the camera gets further into a last week that is deep than
    // into one that is not, and losing that depth moved it.
    final deepEnd = [...List.filled(51, _week(0.18)), _week(3.6, 0.18)];
    for (final reduceMotion in [true, false]) {
      create(tester, deepEnd);
      motion
        ..setReduceMotion(value: reduceMotion)
        ..travel(1000)
        ..stop();
      final tau = motion.tau;
      motion.setWeeks(_even);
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
      ..setWeeks(_even)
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
      ..setWeeks(_uneven);
    expect(motion.isAnimating, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('the year strip jumps to a place in the year', (tester) async {
    create(tester, _even);
    motion.jumpToFraction(0.5);
    await tester.pump();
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
        ..setWeeks(_even, moments: moments);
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

  group('on a track', () {
    /// One memory every [apart] weeks, from [apart] weeks back on.
    List<TunnelPlacedMoment> memories(int count, {double apart = 1}) => [
      for (var i = 1; i <= count; i++) _memory('m$i', i * apart),
    ];

    void setMemories(
      List<TunnelPlacedMoment> moments, {
      int years = 1,
    }) => motion.setWeeks(
      List.filled(52 * years, _week(1)),
      moments: moments,
      edges: [for (var i = 0; i <= years; i++) i * 52.0],
      track: TunnelTrack.through(moments),
    );

    TunnelMotionController flight(
      WidgetTester tester, {
      List<TunnelPlacedMoment>? moments,
      int years = 1,
    }) {
      create(tester, List.filled(52 * years, _week(1)));
      setMemories(moments ?? memories(30), years: years);
      return motion;
    }

    String focus() => motion.track!.nearest(motion.step).id;

    /// Rests on a memory, exactly.
    void expectAt(String id, {bool isIdle = true}) {
      final at = motion.track![id]!;
      expect(motion.step, at.step);
      expect(motion.tau, at.tau);
      expect(motion.pace, 0);
      expect(motion.speed, 0);
      expect(motion.isAnimating, isNot(isIdle));
    }

    testWidgets('opens at the newest memory', (tester) async {
      flight(tester);
      await tester.pump();
      expectAt('m1');
      expect(motion.focus, isNull);
      expect(motion.stepsAhead, closeTo(29, 1e-9));
    });

    testWidgets('a slow drag brings up one memory after the other, both ways '
        'and across New Year', (tester) async {
      flight(tester, moments: memories(100), years: 2);
      Future<List<String>> drag(double pixels, int times) async {
        final seen = <String>[focus()];
        motion.dragStart();
        for (var i = 0; i < times; i++) {
          motion.dragBy(pixels);
          await tester.pump(const Duration(milliseconds: 16));
          if (seen.last != focus()) seen.add(focus());
        }
        motion.dragEnd(0);
        await tester.pumpAndSettle();
        return seen;
      }

      // 104 pixels each.
      expect(await drag(4, 26 * 60), [
        for (var i = 1; i <= 61; i++) 'm$i',
      ]);
      expect(motion.year.near, 52);
      expectAt('m61');
      expect(await drag(-4, 26 * 20), [
        for (var i = 61; i >= 41; i--) 'm$i',
      ]);
      expect(motion.year.near, 0);
      expectAt('m41');
    });

    testWidgets('a year of 150 memories is gone through one by one', (
      tester,
    ) async {
      flight(tester, moments: memories(150, apart: 0.34));
      for (var i = 2; i <= 150; i++) {
        motion.press(1);
        await tester.pumpAndSettle();
        expectAt('m$i');
      }
      motion.press(1);
      await tester.pumpAndSettle();
      expectAt('m150');
    });

    testWidgets('a flick goes as far as it was thrown and rests on a memory', (
      tester,
    ) async {
      flight(tester)
        ..dragStart()
        ..dragEnd(1500);
      // 1500 / 104 / 1.9 steps.
      await tester.pumpAndSettle();
      expectAt('m9');
      expect(motion.heading, 1);

      // Beyond the ends it stays there.
      motion
        ..dragStart()
        ..dragBy(-104 * 20)
        ..dragEnd(-4000);
      await tester.pumpAndSettle();
      expectAt('m1');
      for (var i = 0; i < 3; i++) {
        motion
          ..dragStart()
          ..dragEnd(9000);
        await tester.pumpAndSettle();
      }
      expectAt('m30');
    });

    testWidgets('a drag goes a little beyond the ends, and back', (
      tester,
    ) async {
      flight(tester)
        ..dragStart()
        ..dragBy(-500);
      expect(motion.step, -0.4);
      final before = notifications;
      motion.dragBy(-500);
      expect(notifications, before);
      motion.dragEnd(0);
      await tester.pumpAndSettle();
      expectAt('m1');
    });

    testWidgets('a trackpad moves half as far as a finger', (tester) async {
      flight(tester)
        ..dragStart(isTrackpad: true)
        ..dragBy(208);
      expect(motion.step, 1);
      motion
        ..dragStart()
        ..dragBy(208);
      expect(motion.step, 3);
    });

    testWidgets('one notch of the wheel is enough for the next memory', (
      tester,
    ) async {
      flight(tester).scrollBy(53);
      expect(motion.step, closeTo(53 / 208, 1e-9));
      await tester.pumpAndSettle();
      expectAt('m2');
      motion
        ..scrollBy(208)
        ..scrollBy(208);
      await tester.pumpAndSettle();
      expectAt('m4');
      motion.scrollBy(-100);
      await tester.pumpAndSettle();
      expectAt('m3');
      // Hardly a turn.
      motion.scrollBy(20);
      await tester.pumpAndSettle();
      expectAt('m3');
    });

    testWidgets('a key goes on from the memory that is flown to', (
      tester,
    ) async {
      flight(tester).press(1);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 160));
      expect(motion.step, inExclusiveRange(0, 1));
      motion.press(4);
      await tester.pumpAndSettle();
      expectAt('m6');
      motion.stepWeeks(-1);
      await tester.pumpAndSettle();
      expectAt('m5');
    });

    testWidgets('calm, or with animations disabled, a flick goes to the next '
        'memory at once', (tester) async {
      for (final reduced in [false, true]) {
        flight(tester);
        reduced ? motion.setReduceMotion(value: true) : motion.calm = true;
        motion
          ..dragStart()
          ..dragEnd(5000);
        expect(motion.step, 1);
        motion
          ..dragBy(30)
          ..dragEnd(-5000);
        expect(motion.step, 0);
        await tester.pumpAndSettle();
        motion
          ..dragBy(60)
          ..dragEnd(10);
        expect(motion.step, 1);
        motion.press(4);
        expect(motion.step, 5);
        await tester.pumpAndSettle();
        motion.scrollBy(60);
        await tester.pumpAndSettle();
        expectAt('m7');

        // Three in one second are enough: a key has to wait then, and nobody is
        // left between two memories. The wheel goes on all the same.
        motion
          ..press(1)
          ..press(1)
          ..press(1)
          ..dragStart()
          ..dragBy(30)
          ..press(1);
        expect(motion.step, 9);
        motion.scrollBy(60);
        await tester.pumpAndSettle();
        expectAt('m11');
      }
    });

    testWidgets(
      'a flight ends on its memory when animations are switched off',
      (
        tester,
      ) async {
        flight(tester)
          ..dragStart()
          ..dragEnd(3000);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        motion.setReduceMotion(value: true);
        expect(motion.step, motion.step.roundToDouble());
        await tester.pumpAndSettle();
        expect(motion.isAnimating, isFalse);
      },
    );

    testWidgets('it stands still on a memory while one is read', (
      tester,
    ) async {
      flight(tester)
        ..dragStart()
        ..dragEnd(3000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final at = focus();
      motion.stop();
      await tester.pumpAndSettle();
      expectAt(at);
      final before = notifications;
      motion.stop();
      expect(notifications, before);
    });

    /// Counts what is drawn more than half of the way up close, however it got
    /// there: every photo around the traveller, not only the one in focus.
    late double clock;
    late List<double> came;
    late Set<String> close;
    late int held;

    void startCounting() {
      clock = 0;
      came = [];
      close = {};
      held = 0;
    }

    void look(List<TunnelPlacedMoment> moments) {
      final track = motion.track!;
      final near = track.nearestIndex(motion.step);
      final around = moments.sublist(
        math.max(0, near - 2),
        math.min(moments.length, near + 3),
      );
      final layout = motion.layoutOf(
        around,
        TunnelProjection(size: const Size(390, 844), cameraZ: motion.cameraZ),
      );
      final now = {
        for (final MapEntry(:key, :value) in layout.entries)
          if (value.takeover > 0.5 + 1e-9) key,
      };
      came.addAll([for (final _ in now.difference(close)) clock]);
      close = now;
      final focused = track.steps[near];
      if (motion.closenessOf(focused) <= 0.5 &&
          tunnelUpClose(focused.level, motion.pace) > 0.5) {
        held++;
      }
    }

    void expectNoFlashing(String reason) {
      for (var i = tunnelMostClose; i < came.length; i++) {
        expect(
          came[i] - came[i - tunnelMostClose],
          greaterThan(1 - 1e-9),
          reason: reason,
        );
      }
    }

    /// Lives of 60 to 460 photos of every rank, thrown, dragged and stepped
    /// through both ways, again before they have slowed down.
    testWidgets(
      'at most three memories come up close in any second, however it '
      'is flown',
      (tester) async {
        var total = 0;
        for (var seed = 0; seed < 120; seed++) {
          final random = math.Random(seed);
          final count = 60 + random.nextInt(400);
          final moments = [
            for (var i = 0; i < count; i++)
              _memory(
                'm$i',
                i * 0.2,
                weight: random.nextDouble(),
                hasPhoto: true,
              ),
          ];
          flight(tester, moments: moments, years: 2)
            ..calm = seed % 4 == 0
            ..jumpToWeek(random.nextInt(count) * 0.2);
          startCounting();
          look(moments);
          void frame() {
            motion.advance(0.016);
            clock += 0.016;
            look(moments);
          }

          for (var flick = 0; flick < 6; flick++) {
            final pace =
                (random.nextBool() ? 1 : -1) *
                math.pow(60, random.nextDouble()).toDouble();
            motion.dragStart();
            for (var i = random.nextInt(9); i > 0; i--) {
              motion.dragBy(
                pace * 0.016 * TunnelMotionController.dragPixelsPerStep,
              );
              frame();
            }
            motion.dragEnd(pace * TunnelMotionController.dragPixelsPerStep);
            look(moments);
            for (var i = 5 + random.nextInt(150); i > 0; i--) {
              if (random.nextInt(20) == 0) {
                motion.press(random.nextBool() ? 1 : -1);
                look(moments);
              }
              frame();
            }
          }
          expectNoFlashing('seed $seed');
          total += held;
          await tester.pumpAndSettle();
        }
        expect(total, greaterThan(0), reason: 'the limit was never reached');
      },
    );

    testWidgets('three quick steps and a drag do not bring up a fourth', (
      tester,
    ) async {
      final moments = [
        for (var i = 1; i <= 9; i++)
          _memory('m$i', i * 1.0, weight: i == 4 ? 1 : 0.5, hasPhoto: true),
      ];
      flight(tester, moments: moments).calm = true;
      await tester.pumpAndSettle();
      motion.jumpTo(moments.first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      startCounting();
      motion
        ..press(1)
        ..press(1);
      look(moments);
      motion
        ..press(1)
        ..press(-1)
        ..dragStart();
      look(moments);
      for (var i = 0; i < 30; i++) {
        motion
          ..dragBy(3)
          ..advance(0.016);
        clock += 0.016;
        look(moments);
      }
      expect(came.length, lessThanOrEqualTo(tunnelMostClose));
      motion.dragEnd(0);
      await tester.pumpAndSettle();
    });

    testWidgets('one that takes the place of a memory that went counts too', (
      tester,
    ) async {
      final all = memories(9);
      flight(tester, moments: all).setReduceMotion(value: true);
      await tester.pumpAndSettle();
      setMemories(all.sublist(1));
      expectAt('m2', isIdle: false);
      motion
        ..press(1)
        ..press(1)
        ..press(1);
      // Three have shown since: the last press waits.
      expectAt('m4', isIdle: false);
      await tester.pumpAndSettle();
      expect(motion.isAnimating, isFalse);
    });

    testWidgets('a flick with calm flight always goes on by one, and the one '
        'too many waits at half of the way', (tester) async {
      flight(tester).calm = true;
      await tester.pumpAndSettle();
      Future<void> flick() async {
        motion
          ..dragStart()
          ..dragEnd(900);
        await tester.pump(const Duration(milliseconds: 60));
      }

      for (var i = 2; i <= 6; i++) {
        await flick();
        expect(focus(), 'm$i');
      }
      expect(motion.closenessOf(motion.track!.nearest(motion.step)), 0.5);
      // Its large card has to wait as well.
      expect(motion.away, 1);
      await tester.pumpAndSettle();
      expectAt('m6');
      expect(motion.closenessOf(motion.track!.nearest(motion.step)), 1);
      expect(motion.away, 0);
    });

    testWidgets('a key held down with calm flight does not make memories '
        'flash', (tester) async {
      flight(
        tester,
        moments: [for (var i = 0; i < 40; i++) _memory('m$i', i * 1.0)],
      ).calm = true;
      await tester.pumpAndSettle();
      final seen = <double>[];
      for (var i = 0; i < 90; i++) {
        final before = motion.step;
        motion.press(1);
        if (motion.step != before) seen.add(i / 30);
        await tester.pump(const Duration(microseconds: 33333));
      }
      expect(seen.length, inInclusiveRange(8, 10));
      for (var i = tunnelMostClose; i < seen.length; i++) {
        expect(seen[i] - seen[i - tunnelMostClose], greaterThanOrEqualTo(1));
      }
      // At rest again, a press goes on at once.
      await tester.pumpAndSettle();
      final before = motion.step;
      motion.press(-1);
      expect(motion.step, lessThan(before));
      expect(motion.closenessOf(motion.track!.nearest(motion.step)), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('travel counts as fast by its memories, not by its depth', (
      tester,
    ) async {
      flight(tester)
        ..dragStart()
        ..dragEnd(2500);
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(motion.pace, greaterThan(3));
      expect(motion.isFast, isTrue);
      expect(motion.speed, greaterThan(0));
      expect(motion.focus, isNull);
      await tester.pumpAndSettle();
      expect(motion.isFast, isFalse);
    });

    testWidgets('an older year moves nothing, and a glide goes on to its '
        'memory', (tester) async {
      flight(tester, moments: memories(40))
        ..dragStart()
        ..dragEnd(2500);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final step = motion.step;
      setMemories(memories(90), years: 2);
      expect(motion.step, step);
      expect(motion.stepsAhead, closeTo(89 - step, 1e-9));
      await tester.pumpAndSettle();
      expectAt('m14');
    });

    testWidgets('a memory up close stays there when an older year arrives', (
      tester,
    ) async {
      final near = [
        _memory('weak', 0.2, weight: 0.1),
        _memory('weaker', 0.6, weight: 0.05),
        _memory('here', 1, weight: 0.2),
      ];
      final old = _memory('old', 100, weight: 1);
      final demoted = TunnelTrack.through([...near, old])['here']!.level;
      flight(tester, moments: near)
        ..dragStart()
        ..dragEnd(9000);
      // Until it is too fast for all but the strongest.
      while (tunnelUpClose(demoted, motion.pace) > 0.2) {
        motion.advance(0.016);
        expect(motion.step, lessThan(1.9));
      }
      final before = motion.closenessOf(motion.track!['here']!);
      expect(before, 1);
      setMemories([...near, old], years: 2);
      expect(motion.closenessOf(motion.track!['here']!), before);
      await tester.pumpAndSettle();
    });

    testWidgets('a jump shows its memory whole, however far it goes', (
      tester,
    ) async {
      flight(tester).jumpToWeek(20);
      expect(motion.closenessOf(motion.track!.nearest(motion.step)), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('what is held back is drawn that way', (tester) async {
      final all = memories(9);
      flight(tester, moments: all).calm = true;
      await tester.pumpAndSettle();
      all.skip(1).take(4).forEach(motion.jumpTo);
      final layout = motion.layoutOf(
        all,
        TunnelProjection(size: const Size(390, 844), cameraZ: motion.cameraZ),
      );
      final at = motion.track!.nearest(motion.step);
      expect(motion.closenessOf(at), 0.5);
      expect(layout[at.id]!.takeover, closeTo(0.5, 1e-9));
      await tester.pumpAndSettle();
    });

    testWidgets('reduced motion shows where a turned wheel comes to rest', (
      tester,
    ) async {
      // Already at the end, where a further notch moves nothing.
      flight(tester)
        ..dragStart()
        ..dragBy(-9000);
      await tester.pump(const Duration(seconds: 1));
      final step = motion.step;
      expect(step, lessThan(0));
      motion.scrollBy(-60);
      expect(motion.step, step);
      notifications = 0;
      motion.setReduceMotion(value: true);
      expect(notifications, greaterThan(0));
      expect(motion.step, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('an empty year on the strip does not end a flight', (
      tester,
    ) async {
      flight(
        tester,
        moments: [_memory('near', 1), _memory('old', 115)],
        years: 3,
      ).press(1);
      while (motion.year.near != 52) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      motion.jumpToFraction(0.5);
      await tester.pumpAndSettle();
      expectAt('old');
    });

    testWidgets('flicks go through all years to the first entry, however late '
        'they are read', (tester) async {
      flight(tester, moments: memories(48));
      var years = 1;
      final rests = <String>[];
      while (rests.length < 2 || rests.last != rests[rests.length - 2]) {
        motion
          ..dragStart()
          ..dragEnd(9000);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        if (years < 5) {
          years++;
          setMemories(memories(48 * years), years: years);
        }
        await tester.pumpAndSettle();
        rests.add(focus());
      }
      expectAt('m240');
      // None of them at the end of what had been read.
      expect(
        rests.toSet().intersection({'m48', 'm96', 'm144', 'm192'}),
        isEmpty,
      );
    });

    testWidgets('the traveller stays at the same memory when others come and '
        'go', (tester) async {
      final all = memories(20);
      flight(tester, moments: all).jumpTo(all[9]);
      await tester.pumpAndSettle();
      expectAt('m10');
      setMemories([
        for (final it in all)
          if (it.tau > 5) it,
      ]);
      await tester.pumpAndSettle();
      expectAt('m10');
      // Its own gone, the one behind it.
      setMemories([
        for (final it in all)
          if (it.moment.id != 'm10') it,
      ]);
      await tester.pumpAndSettle();
      expectAt('m11');
      // None behind it any more within months, but one a few days ago.
      setMemories([_memory('soon', 10.5), _memory('long ago', 40)]);
      expect(focus(), 'soon');
      setMemories(all);
      motion.jumpTo(all[10]);
      await tester.pumpAndSettle();

      // On the way to one that goes.
      motion.press(3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      setMemories([
        for (final it in all)
          if (it.moment.id != 'm14') it,
      ]);
      await tester.pumpAndSettle();
      expect(focus(), isNot('m14'));
      expectAt(focus());
    });

    testWidgets('the weeks can get deeper under a memory', (tester) async {
      final all = memories(20);
      flight(tester, moments: all).jumpTo(all[2]);
      motion.setWeeks(
        _uneven,
        moments: all,
        track: TunnelTrack.through(all),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(motion.tau, 3);
      await tester.pumpAndSettle();
      expectAt('m3');
      expect(motion.cameraZ, motion.depths.zOf(3));
    });

    testWidgets('without memories travel goes by depth', (tester) async {
      flight(tester);
      setMemories(const []);
      expect(motion.track, isNull);
      expect(motion.stepsAhead, 0);
      final tau = motion.tau;
      motion.travel(0.75);
      expect(motion.tau, closeTo(tau + 1, 1e-9));
      // The track takes over from where the traveller is.
      setMemories(memories(30));
      expect(focus(), 'm2');
      await tester.pumpAndSettle();
    });

    testWidgets('comes to rest when the track goes in the middle of a flick', (
      tester,
    ) async {
      flight(tester)
        ..dragStart()
        ..dragEnd(3000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      motion.setWeeks(_even);
      expect(motion.pace, 0);
      final tau = motion.tau;
      await tester.pumpAndSettle();
      expect(motion.tau, tau);
      expect(motion.isAnimating, isFalse);
    });

    testWidgets('goes to a week, to a place of the strip, to a memory and to '
        'the newest', (tester) async {
      final all = memories(40);
      flight(tester, moments: all).jumpToWeek(6.5);
      await tester.pumpAndSettle();
      expectAt('m7');
      motion.jumpToWeek(51);
      await tester.pumpAndSettle();
      expectAt('m40');
      motion.jumpToFraction(1 - 10.2 / 52);
      await tester.pumpAndSettle();
      expectAt('m10');
      motion.jumpTo(null);
      await tester.pumpAndSettle();
      expectAt('m1');
      motion.jumpTo(_memory('unknown', 3.4));
      await tester.pumpAndSettle();
      expectAt('m4');

      // The strip stays in its year, also where that holds nothing.
      flight(tester, moments: [all[9], _memory('old', 115)], years: 3)
        ..dragStart()
        ..dragBy(90);
      expect(motion.year.near, 52);
      final step = motion.step;
      motion.jumpToFraction(0.5);
      expect(motion.step, step);
      motion.dragEnd(0);
      await tester.pumpAndSettle();
      expectAt('old');
    });

    testWidgets('the next stop is the next memory', (tester) async {
      final all = [_memory('trip', 1, isSummary: true), ...memories(3).skip(1)];
      flight(tester, moments: all);
      expect(motion.nextStop?.moment.id, 'm2');
      motion.jumpTo(all.last);
      expect(motion.nextStop, isNull);
      await tester.pumpAndSettle();
    });

    testWidgets('a ride goes along, and leaves the traveller on a memory', (
      tester,
    ) async {
      flight(tester).play(onEnd: () {});
      await tester.pump();
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(motion.isRiding, isTrue);
      expect(motion.step, greaterThan(0.5));
      expect(
        motion.track!.depthAt(motion.step, motion.depths),
        closeTo(motion.cameraZ, 1e-3),
      );
      motion.stopRide();
      await tester.pumpAndSettle();
      expectAt(focus());
    });

    testWidgets('what is close by in steps is in sight, however many weeks '
        'away', (tester) async {
      final all = [
        _memory('now', 0.2),
        _memory('spring', 40),
        _memory('spring too', 40),
        _memory('winter', 51),
        _memory('winter end', 51.5),
      ];
      flight(tester, moments: all);
      expect(motion.inSight(all), (0, 3));
      motion.jumpTo(all.last);
      expect(motion.inSight(all).$2, 5);
      expect(motion.inSight(const []), (0, 0));
      await tester.pumpAndSettle();
    });

    testWidgets('comes to rest on a memory, and lifts off with the finger', (
      tester,
    ) async {
      flight(tester);
      expect(motion.away, 0);
      expect(motion.focused!.id, 'm1');
      motion.dragStart();
      for (var i = 0; i < 12; i++) {
        motion.dragBy(4);
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(motion.away, greaterThan(0.5));
      final seen = <double>[motion.away];
      motion.dragEnd(0);
      while (motion.isAnimating) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(motion.away);
      }
      // It comes back in small steps, and only then stops.
      for (var i = 1; i < seen.length; i++) {
        expect((seen[i] - seen[i - 1]).abs(), lessThan(0.3));
      }
      expect(motion.away, 0);

      // A jump is there at once.
      motion
        ..dragStart()
        ..dragBy(50);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(motion.away, greaterThan(0));
      motion
        ..setReduceMotion(value: true)
        ..flyTo('m9');
      expect(motion.away, 0);
      expect(motion.focused!.id, 'm9');
      await tester.pumpAndSettle();
      expectAt('m9');
    });

    testWidgets('has no resting view off the track', (tester) async {
      create(tester, List.filled(52, _week(1)));
      motion
        ..dragStart()
        ..dragBy(80);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(motion.away, 0);
      expect(motion.focused, isNull);
      expect(motion.flyToWeek(1), isFalse);
      motion
        ..flyTo('m1')
        ..dragEnd(0);
      await tester.pumpAndSettle();
    });

    testWidgets('flies to a memory over hundreds of others, with at most three '
        'of them up close in a second', (tester) async {
      flight(tester, moments: memories(500, apart: 0.2), years: 2);
      final passed = <String>[];
      motion
        ..onPass = ((it) => passed.add(it.id))
        ..flyTo('m400');
      await tester.pump();
      final close = <String, List<double>>{};
      var clock = 0.0;
      while (motion.isAnimating) {
        await tester.pump(const Duration(milliseconds: 16));
        clock += 0.016;
        final near = motion.focused!;
        if (motion.closenessOf(near) > 0.5) {
          (close[near.id] ??= []).add(clock);
        }
      }
      expectAt('m400');
      final arrivals = [for (final it in close.values) it.first]..sort();
      for (var i = 3; i < arrivals.length; i++) {
        expect(arrivals[i] - arrivals[i - 3], greaterThanOrEqualTo(0.98));
      }
      expect(passed.last, 'm400');
      expect(clock, lessThan(8));
    });

    testWidgets('flies to a week only where it has been read', (tester) async {
      flight(tester);
      expect(motion.flyToWeek(60), isFalse);
      await tester.pumpAndSettle();
      expectAt('m1');
      expect(motion.flyToWeek(12.5), isTrue);
      expect(motion.isAnimating, isTrue);
      await tester.pumpAndSettle();
      expectAt('m13');
    });

    testWidgets('tells of a memory once it is drawn more than half up close, '
        'whichever way it is flown to', (tester) async {
      flight(tester);
      motion.jumpToWeek(20);
      await tester.pumpAndSettle();
      final shares = <double>[];
      motion.onPass = (it) => shares.add(
        motion.closenessOf(it) * tunnelCloseShare(motion.step - it.step),
      );
      for (final way in [-1, 1]) {
        motion.press(way);
        await tester.pumpAndSettle();
      }
      expect(shares, hasLength(2));
      expect(shares, everyElement(greaterThan(0.5)));
    });

    testWidgets('tells of each memory that comes up close in focus, once, and '
        'of none after a jump', (tester) async {
      flight(tester);
      final passed = <String>[];
      motion
        ..onPass = ((it) => passed.add(it.id))
        ..dragStart();
      for (var i = 0; i < 52 * 3; i++) {
        motion.dragBy(2);
        await tester.pump(const Duration(milliseconds: 16));
      }
      motion.dragEnd(0);
      await tester.pumpAndSettle();
      expect(passed, ['m2', 'm3', 'm4']);

      motion.press(-1);
      await tester.pumpAndSettle();
      expect(passed, ['m2', 'm3', 'm4', 'm3']);

      motion.jumpToWeek(20);
      await tester.pumpAndSettle();
      setMemories(memories(35));
      await tester.pumpAndSettle();
      expect(passed, hasLength(4));
      motion.press(1);
      await tester.pumpAndSettle();
      expect(passed.last, 'm21');
    });
  });
}
