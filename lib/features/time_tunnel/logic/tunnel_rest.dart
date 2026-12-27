import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/utils/date_utils_extension.dart';

/// From this width on the large card has its photo beside its words.
const double tunnelWideRest = 740;

/// How much of the flight a traveller shows who is [off] steps from the nearest
/// memory, at a [pace] of so many memories per second: nothing at rest on one,
/// all of it between two and while they pass.
double tunnelAway(double off, double pace) => math.max(
  tunnelSmoothStep((off - 0.04) / 0.3),
  tunnelSmoothStep((pace - 0.5) / 2),
);

/// How much of the resting view shows while the flight is at [away] of its
/// way out of it, 0 to 1.
double tunnelRestShown(double away) => 1 - tunnelSmoothStep(away / 0.42);

/// How much of the month and the title of a flight shows then.
double tunnelFlightShown(double away) => tunnelSmoothStep((away - 0.35) / 0.5);

/// The distances the resting view keeps, in logical pixels.
typedef TunnelRestSpace = ({
  /// The rows and the large card stay inside this.
  Rect free,

  /// Beside the large card on a phone.
  double edge,

  /// Between the large card and the row above and below it.
  double gap,

  /// Between two cards of a row.
  double between,

  /// What a card of a row needs at least, and what is enough.
  double leastRow,
  double fullRow,
});

/// Where everything is drawn when the flight has stopped.
class TunnelRestLayout {
  /// For a large card [hasPhoto], whose words take [wordsHeight] at a width.
  ///
  /// Where there is not enough room, the rows around the card give way first:
  /// they get lower, then the one below it goes, then the one above. Then the
  /// photo gets lower. The words always stay.
  factory({
    required TunnelRestSpace space,
    required bool hasPhoto,
    required double Function(double width) wordsHeight,
  }) {
    final (:free, :edge, :gap, :between, :leastRow, :fullRow) = space;
    final isWide = free.width >= tunnelWideRest;
    final width = isWide
        ? _wideCard.width
        : math.min(free.width - 2 * edge, _mostWidth);
    final left = free.center.dx - width / 2;
    final photoWide = !hasPhoto
        ? 0.0
        : isWide
        ? _widePhoto
        : width;
    final photoHigh = !hasPhoto
        ? 0.0
        : isWide
        ? _wideCard.height
        : width * _photoShape;
    final words = wordsHeight(isWide ? width - photoWide : width);
    final needed = isWide ? math.max(photoHigh, words) : photoHigh + words;

    double rowFor(int rows) =>
        math.min(fullRow, (free.height - needed) / rows - gap);
    final rows = rowFor(2) >= leastRow
        ? 2
        : rowFor(1) >= leastRow
        ? 1
        : 0;
    final row = rows == 0 ? 0.0 : rowFor(rows);
    // On a tall window the whole of it stands in the middle.
    final least = isWide ? math.max(needed, _wideCard.height) : needed;
    final spare = isWide && rows == 2
        ? math.max<double>(0, free.height - 2 * (row + gap) - least) / 2
        : 0.0;
    final top = free.top + spare + (rows > 0 ? row + gap : 0);
    final bottom = free.bottom - spare - (rows > 1 ? row + gap : 0);

    final room = math.max<double>(0, bottom - top);
    final photo = isWide
        ? math.min(photoHigh, room)
        : math.min(photoHigh, math.max<double>(0, room - words));
    final showsPhoto = photo >= _leastPhoto;
    final height = math.min(
      room,
      isWide
          ? math.max(showsPhoto ? photo : 0.0, words)
          : (showsPhoto ? photo : 0) + words,
    );
    // A photo is always at the same place, so memories change under it.
    final from = showsPhoto && !isWide ? top : top + (room - height) / 2;
    final card = Rect.fromLTWH(left, from, width, height);

    List<Rect> across(double y, List<double> widths) {
      var x = left;
      return [
        for (final wide in widths)
          Rect.fromLTWH((x += wide + between) - wide - between, y, wide, row),
      ];
    }

    List<double> evenly(int count, double room) =>
        List.filled(count, (room - (count - 1) * between) / count);

    final above = rows == 0
        ? const <Rect>[]
        : across(free.top + spare, evenly(isWide ? 3 : 2, width));
    final below = rows < 2
        ? const <Rect>[]
        : across(bottom + gap, [
            if (isWide) ...[
              _wideWeek,
              ...evenly(2, width - _wideWeek - between),
            ] else
              ...evenly(2, width),
          ]);
    return TunnelRestLayout._(
      isWide: isWide,
      card: card,
      photo: !showsPhoto
          ? null
          : isWide
          ? Rect.fromLTWH(left, from, photoWide, height)
          : Rect.fromLTWH(left, from, width, photo),
      before: above,
      after: below.skip(1).toList(),
      week: below.firstOrNull,
    );
  }

  const new _({
    required this.isWide,
    required this.card,
    required this.photo,
    required this.before,
    required this.after,
    required this.week,
  });

  static const Size _wideCard = Size(660, 320);
  static const double _widePhoto = 400;
  static const double _wideWeek = 180;

  /// The widest the card gets with its photo on top.
  static const double _mostWidth = 440;
  static const double _photoShape = 214 / 342;

  /// Lower than this a photo says nothing any more.
  static const double _leastPhoto = 80;

  final bool isWide;
  final Rect card;

  /// The photo's part of [card]. Null without one, or without room for it.
  final Rect? photo;

  /// The memories just before, the nearest first.
  final List<Rect> before;

  /// The memories just after, the nearest first.
  final List<Rect> after;

  /// The hours of that week.
  final Rect? week;
}

/// The check-in that is the voice of the memory [placed]: itself, or what was
/// said on the day of the event. The one with a best moment comes first.
TunnelCheckIn? tunnelVoiceOf(TunnelScene scene, TunnelPlacedMoment placed) {
  final moment = placed.moment;
  if (moment.checkIn case final checkIn?) return checkIn;
  if (!moment.isEvent) return null;
  final day = moment.at.dayAtMidnight;
  TunnelCheckIn? voice;
  for (final TunnelPlacedMoment(moment: other) in scene.moments) {
    final checkIn = other.checkIn;
    if (checkIn == null || checkIn.isPost || other.staysLight) continue;
    if (other.at.dayAtMidnight != day) continue;
    if (checkIn.quote != null) return checkIn;
    voice ??= checkIn;
  }
  return voice;
}

/// The hours of the week [placed] is in, the most first.
List<TunnelTime> tunnelWeekTimesOf(
  TunnelScene scene,
  TunnelPlacedMoment placed,
) {
  final week = placed.tau.floor();
  if (week < 0 || week >= scene.weekTimes.length) return const [];
  return [...scene.weekTimes[week]]
    ..sort((a, b) => b.seconds.compareTo(a.seconds));
}

/// Where [day] is in its calendar year: 0 on its first day, 1 at its end.
double tunnelShareOfYear(DateTime day) {
  final start = DateTime(day.year);
  final end = DateTime(day.year + 1);
  return day.difference(start).inMinutes / end.difference(start).inMinutes;
}
