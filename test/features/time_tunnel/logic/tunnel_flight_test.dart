import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

TunnelPlacedMoment _placed(
  String id,
  double tau, {
  bool isLight = false,
  bool hasPhoto = false,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: id,
    at: DateTime(2026, 12, 22).subtract(Duration(hours: (tau * 168).round())),
    title: id,
    cue: '',
    weight: 0.5,
    isLight: isLight,
    photoPath: hasPhoto ? '/nowhere/$id.jpg' : null,
  ),
  tau: tau,
  anchor: const Offset(90, 120),
  color: const Color(0xFFFFFFFF),
);

void main() {
  const size = Size(390, 844);
  final depths = TunnelDepths(List.filled(52, 0.75));

  /// Where [moments] are at [step] and [pace].
  Map<String, TunnelPlacement> layout(
    List<TunnelPlacedMoment> moments,
    double step, {
    double pace = 0,
  }) {
    final track = TunnelTrack.through(moments);
    return tunnelFlightLayout(
      moments,
      TunnelProjection(size: size, cameraZ: track.depthAt(step, depths)),
      depths,
      track: track,
      step: step,
      closeness: (it) => tunnelUpClose(it.level, pace),
    );
  }

  final words = [for (var i = 0; i < 9; i++) _placed('w$i', i * 0.8)];
  final photos = [
    for (var i = 0; i < 9; i++) _placed('p$i', i * 0.8, hasPhoto: true),
  ];

  test('the memory in focus sits high, with room for the month below', () {
    for (final (screen, width, top, words) in [
      (const Size(390, 844), 366.6, 118.2, 450.0),
      (const Size(960, 800), 560.0, 112.0, 585.0),
    ]) {
      final track = TunnelTrack.through(photos);
      final at = tunnelFlightLayout(
        photos,
        TunnelProjection(size: screen, cameraZ: track.depthAt(3, depths)),
        depths,
        track: track,
        step: 3,
        closeness: (_) => 1,
      )['p3']!;
      expect((at.opacity, at.takeover), (1, 1));
      expect(at.scale * tunnelPhotoCardSize.width, closeTo(width, 0.1));
      final high = at.scale * tunnelPhotoCardSize.height;
      expect(at.centre.dx, screen.width / 2);
      expect(at.centre.dy - high / 2, closeTo(top, 0.1));
      expect(tunnelFlightWordsTop(screen), closeTo(words, 1.5));
    }
  });

  group('on the way to its resting place', () {
    const rest = (
      photo: (centre: Offset(195, 300), width: 342.0),
      words: (centre: Offset(195, 390), width: 300.0),
    );
    Map<String, TunnelPlacement> resting(
      List<TunnelPlacedMoment> moments,
      double away, {
      double step = 3,
    }) {
      final track = TunnelTrack.through(moments);
      return tunnelFlightLayout(
        moments,
        TunnelProjection(size: size, cameraZ: track.depthAt(step, depths)),
        depths,
        track: track,
        step: step,
        closeness: (_) => 1,
        rest: rest,
        away: away,
      );
    }

    test('only the photo in focus stays, where the large card has it', () {
      final at = resting(photos, 0);
      expect(at['p3']!.opacity, 1);
      expect(at['p3']!.centre, rest.photo.centre);
      expect(
        at['p3']!.scale * tunnelPhotoCardSize.width,
        closeTo(rest.photo.width, 1e-9),
      );
      for (final MapEntry(:key, :value) in at.entries) {
        if (key != 'p3') expect(value.opacity, 0, reason: key);
      }
      // Words are read on the large card, never twice.
      expect(resting(words, 0)['w3']!.opacity, 0);
    });

    test('the flight takes over without a jump', () {
      for (final moments in [photos, words]) {
        var before = resting(moments, 0, step: 3.2);
        for (var away = 0.01; away <= 1; away += 0.01) {
          final now = resting(moments, away, step: 3.2);
          for (final MapEntry(:key, value: at) in now.entries) {
            final was = before[key]!;
            expect((at.opacity - was.opacity).abs(), lessThan(0.08));
            if (at.opacity < 0.05) continue;
            expect((at.centre - was.centre).distance, lessThan(6));
          }
          before = now;
        }
      }
      final all = resting(photos, 1, step: 3.2);
      final free = layout(photos, 3.2);
      expect(all['p3']!.centre, free['p3']!.centre);
      expect(all['p4']!.opacity, free['p4']!.opacity);
    });
  });

  test('one memory comes after the other, and words never cross words', () {
    for (var step = 0.0; step <= 8; step += 0.02) {
      final shown = layout(
        words,
        step,
      ).values.where((it) => it.opacity > 0.01);
      expect(shown.length, lessThanOrEqualTo(1), reason: 'at $step');
    }
  });

  test('a photo comes out of the dark, grows, and leaves past the edges', () {
    double scaleAt(double step) => layout(photos, step)['p4']!.scale;
    expect(layout(photos, 1.71)['p4']!.opacity, lessThan(0.01));
    expect(layout(photos, 2.5)['p4']!.opacity, greaterThan(0.9));
    expect(scaleAt(3), lessThan(scaleAt(3.5)));
    expect(scaleAt(3.5), lessThan(scaleAt(4)));
    expect(scaleAt(4), lessThan(scaleAt(4.4)));
    expect(layout(photos, 4.56)['p4']!.opacity, lessThan(0.01));
    expect(layout(photos, 5.1)['p4'], isNull);
  });

  test('nothing jumps on the way', () {
    for (final pace in [0.0, 3.0, 9.0, 30.0]) {
      var before = layout(photos, 0, pace: pace);
      for (var step = 0.005; step < 8; step += 0.005) {
        final now = layout(photos, step, pace: pace);
        for (final MapEntry(key: id, value: at) in now.entries) {
          final was = before[id];
          // Neither the card nor its point of light can be seen.
          final light = (1 - at.card) * tunnelCardFade(at.depth);
          if (was == null || at.opacity + light < 0.05) continue;
          expect(
            (at.centre - was.centre).distance,
            lessThan(9),
            reason: '$id at $step and $pace',
          );
          expect((at.opacity - was.opacity).abs(), lessThan(0.03));
        }
        before = now;
      }
    }
  });

  test('at speed only the strongest come up close, the others stream by', () {
    final track = TunnelTrack.through(photos);
    final slowest = track.steps.firstWhere(
      (it) => it.level == 0 && it.step > 2,
    );
    final strongest = track.steps.firstWhere((it) => it.level == 7);
    final middle = size.width / 2;

    final passing = layout(photos, slowest.step, pace: 12)[slowest.id]!;
    expect(passing.takeover, 0);
    expect((passing.centre.dx - middle).abs(), greaterThan(80));
    final close = layout(photos, strongest.step, pace: 12)[strongest.id]!;
    expect(close.takeover, 1);
    expect(close.centre.dx, middle);

    // One after the other, on either side.
    expect(
      [
        for (final it in track.steps.sublist(1, 4))
          layout(photos, it.step, pace: 12)[it.id]!.centre.dx < middle,
      ],
      [false, true, false],
    );
  });

  test('what the flight does not stop at stays a light at its own place', () {
    final moments = [
      ...words.take(3),
      _placed('hushed', 2, isLight: true),
      ...words.skip(3),
    ];
    final track = TunnelTrack.through(moments);
    final at = layout(moments, 1)['hushed']!;
    expect(at.card, 0);
    expect(at.opacity, 0);
    final z = track.depthAt(1, depths);
    final q = TunnelProjection(
      size: size,
      cameraZ: z,
    ).project(90, 120, depths.zOf(2));
    expect(at.centre, within(distance: 1e-9, from: Offset(q.x, q.y)));
    // Gone soon after it has been passed.
    expect(layout(moments, 8)['hushed'], isNull);
  });

  test('a memory far beyond a quiet stretch comes out of the dark', () {
    final apart = [_placed('now', 0), _placed('spring', 40)];
    expect(layout(apart, 0)['spring']!.depth, greaterThan(1));
    final far = layout(apart, 0)['spring']!;
    expect(far.scale, lessThan(0.6));
    expect(layout(apart, 1.7)['spring']!.opacity, 1);
  });
}
