import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';

import '../test_utils.dart';

void main() {
  /// The resting view of a phone or a desktop, in a [height] between the header
  /// and the controls, for words that take [words].
  TunnelRestLayout layout({
    bool isWide = false,
    bool hasPhoto = true,
    double? height,
    double words = 120,
  }) => TunnelRestLayout(
    space: isWide
        ? (
            free: Rect.fromLTWH(0, 76, 960, height ?? 588),
            edge: 24,
            gap: 24,
            between: 12,
            leastRow: 48,
            fullRow: 96,
          )
        : (
            free: Rect.fromLTWH(0, 76, 390, height ?? 630),
            edge: 24,
            gap: 16,
            between: 12,
            leastRow: 48,
            fullRow: 84,
          ),
    hasPhoto: hasPhoto,
    wordsHeight: (_) => words,
  );

  test('stands on a phone as it was drawn', () {
    final at = layout();
    expect(at.isWide, isFalse);
    expect(at.photo, const Rect.fromLTWH(24, 176, 342, 214));
    expect(at.card, const Rect.fromLTWH(24, 176, 342, 214 + 120));
    expect(at.before, const [
      Rect.fromLTWH(24, 76, 165, 84),
      Rect.fromLTWH(201, 76, 165, 84),
    ]);
    expect(at.week, const Rect.fromLTWH(24, 622, 165, 84));
    expect(at.after, const [Rect.fromLTWH(201, 622, 165, 84)]);
  });

  test('without a photo the words are in the middle of that room', () {
    final at = layout(hasPhoto: false);
    expect(at.photo, isNull);
    expect(at.card.height, 120);
    expect(at.card.center.dy, (176 + 606) / 2);
  });

  test('stands on a desktop as it was drawn', () {
    final at = layout(isWide: true);
    expect(at.isWide, isTrue);
    expect(at.card.size, const Size(660, 320));
    expect(at.card.left, 150);
    expect(at.photo, Rect.fromLTWH(150, at.card.top, 400, 320));
    expect(at.before.map((it) => (it.left, it.width)), [
      (150, 212),
      (374, 212),
      (598, 212),
    ]);
    expect(at.before.first.bottom, at.card.top - 24);
    expect(at.week!.topLeft, Offset(150, at.card.bottom + 24));
    expect(at.week!.width, 180);
    expect(at.after.map((it) => (it.left, it.width)), [
      (342, 228),
      (582, 228),
    ]);
    // Words alone keep the place of the large card.
    final words = layout(isWide: true, hasPhoto: false);
    expect(words.before, at.before);
    expect(words.card.center, at.card.center);
  });

  test('what is around gives way first, then the photo, never the words', () {
    var before = layout(height: 900);
    var rows = 2;
    for (var height = 900.0; height >= 100; height -= 5) {
      final at = layout(height: height);
      final now = (at.before.isEmpty ? 0 : 1) + (at.week == null ? 0 : 1);
      expect(now, lessThanOrEqualTo(rows));
      // The row above is the last to go.
      if (now == 1) expect(at.before, isNotEmpty);
      final photo = at.photo?.height ?? 0;
      if (now > 0) expect(photo, 214, reason: 'at $height');
      expect(photo, lessThanOrEqualTo(before.photo?.height ?? 0));
      if (height >= 120) {
        expect(at.card.height - photo, 120, reason: 'at $height');
      }
      for (final it in [at.card, ...at.before, ...at.after, ?at.week]) {
        expect(it.top, greaterThanOrEqualTo(76));
        expect(it.bottom, lessThanOrEqualTo(76 + height + 1e-9));
      }
      for (final it in [...at.before, ...at.after, ?at.week]) {
        expect(it.height, inInclusiveRange(48, 84));
        expect(it.overlaps(at.card), isFalse);
      }
      before = at;
      rows = now;
    }
    expect(rows, 0);
    expect(before.photo, isNull);
  });

  test('the flight and the resting view hand over to each other', () {
    expect((tunnelRestShown(0), tunnelFlightShown(0)), (1, 0));
    expect((tunnelRestShown(1), tunnelFlightShown(1)), (0, 1));
    for (var away = 0.0; away <= 1; away += 0.01) {
      // Never two texts over each other that can both be read.
      expect(
        tunnelRestShown(away) * tunnelFlightShown(away),
        lessThan(0.02),
      );
    }
    expect(tunnelAway(0, 0), 0);
    expect(tunnelAway(0.5, 0), 1);
    expect(tunnelAway(0, 3), 1);
  });

  group('of the penguin year', () {
    final scene = TunnelScene(
      penguinTunnelYear(checkIns: penguinCheckIns()),
      freeMomentColor: const Color(0xFFFFFFFF),
    );
    TunnelPlacedMoment placed(String id) =>
        scene.moments.firstWhere((it) => it.moment.id == id);

    test('the voice of an event is what was said that day', () {
      expect(tunnelVoiceOf(scene, placed('market'))?.quote, contains('Pebble'));
      expect(
        tunnelVoiceOf(scene, placed('said-krill'))?.summary,
        'Too much krill and too little sleep.',
      );
      expect(tunnelVoiceOf(scene, placed('summit')), isNull);
      // A finished trip has a day it ended, but no voice.
      expect(tunnelVoiceOf(scene, placed('ice-shelf')), isNull);
    });

    test('a post is never the voice of an event', () {
      final scene = TunnelScene(
        penguinTunnelYear(
          checkIns: [penguinPost('post', DateTime(2026, 12, 12, 20))],
        ),
        freeMomentColor: const Color(0xFFFFFFFF),
      );
      TunnelPlacedMoment placed(String id) =>
          scene.moments.firstWhere((it) => it.moment.id == id);
      expect(tunnelVoiceOf(scene, placed('market')), isNull);
      expect(
        tunnelVoiceOf(scene, placed('post'))?.words,
        'The herring have names.',
      );
    });

    test('the hours of its week come with the most first', () {
      final times = tunnelWeekTimesOf(scene, placed('market'));
      expect(times, isNotEmpty);
      final seconds = [for (final it in times) it.seconds];
      expect(seconds, [...seconds]..sort((a, b) => b.compareTo(a)));
      expect(
        seconds.fold(0, (a, b) => a + b),
        scene.weekTimes[placed('market').tau.floor()].fold(
          0,
          (sum, it) => sum + it.seconds,
        ),
      );
    });
  });

  test('a day has its true place in its year', () {
    expect(tunnelShareOfYear(DateTime(2026)), 0);
    expect(tunnelShareOfYear(DateTime(2026, 7, 2, 12)), closeTo(0.5, 1e-3));
    expect(tunnelShareOfYear(DateTime(2024, 12, 31, 23)), closeTo(1, 1e-3));
  });
}
