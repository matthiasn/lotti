import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/misc/map_gestures.dart';
import 'package:material_ui/material_ui.dart';

/// What stands on a day's map: the card of the entry it is at, over the place `at` or at
/// the foot of the map where it has none, and what was recorded at the other places, by where they are.
typedef DayMapStanding = ({
  Rect? card,
  Offset? at,
  Map<Offset, ({Rect room, bool hasPhoto})> places,
});

/// What stands at a place, what says most first.
enum DayMapForm {
  /// A photo, and how long the stay was.
  photo,

  /// A small one, and how long the stay was.
  thumb,

  /// How long the stay was.
  stay,

  /// The same at the rim, for a place further on.
  rim,
}

/// What was recorded at one place of a day: a photo from there, or only when that was,
/// from the first entry to the end of the last.
///
/// The map takes the taps on it, or it could not be moved by a drag that starts here.
class DayMapPlace extends StatelessWidget {
  const new({
    required this.entries,
    required this.onTap,
    this.photoSize,
    this.isNamed = false,
    this.isShort = false,
    this.isCurrent = false,
    this.position,
    this.towards,
    super.key,
  });

  /// In the order they happened.
  final List<DayLogEntry> entries;

  /// Without it there is no photo.
  final Size? photoSize;

  /// Whether the photo has the task that was worked on there, or else its own words.
  final bool isNamed;

  /// Without AM and PM, as on a small map: the hours are right below it.
  final bool isShort;

  /// Whether the entry it is at was made here.
  final bool isCurrent;

  /// Which of the entries here it is at, where nothing else says so.
  final String? position;

  /// Which way the place is from here, for one that is off the map.
  final Offset? towards;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final photo = photoSize == null ? null : photoOf(entries);
    final style = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.highEmphasis,
      fontFeatures: dayFigures,
    );
    final arrow = switch (towards) {
      final towards? => Transform.rotate(
        angle: towards.direction,
        // As narrow as a needle: with three equal sides it could point three ways.
        child: Transform.scale(
          scaleY: 0.6,
          child: Icon(
            // Neither the arrowhead of the way, which may go the other way, nor what
            // opens a page.
            LottiIconsFilled.play,
            size: tokens.typography.size.subtitle2,
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ),
      null => null,
    };
    final time = isStay(entries)
        ? formatClockRange(context, entries.first.at, _endOf(entries))
        : formatClock(context, entries.first.at);
    final isOnward = (towards?.dx ?? 0) > 0;
    // What was done there, or what the photo is of.
    final tracked = entries.firstWhereOrNull((it) => it.kind == .time);
    final task = tracked?.task?.data.title;
    final name = isNamed && photo != null ? task ?? photo.words : '';
    // What there is, where it cannot be seen and there is room to say so.
    final hasIcon = photo == null && !isShort;
    final kind = (photoOf(entries) ?? entries.first).kind;
    return Semantics(
      button: onTap != null,
      selected: isCurrent,
      onTap: onTap,
      label: [
        for (final entry in entries)
          '${formatClock(context, entry.at)}, ${dayLogTitle(context, entry)}',
      ].join('; '),
      excludeSemantics: true,
      child: IgnorePointer(
        child: MapPlate(
          tint: isCurrent ? tokens.colors.surface.selected : null,
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (photo?.entity case final JournalImage image)
                  DayPhoto(
                    image,
                    frame: (photo) =>
                        SizedBox.fromSize(size: photoSize, child: photo),
                  ),
                if (name.isNotEmpty)
                  Container(
                    // About as wide as the time under it.
                    constraints: BoxConstraints(maxWidth: spacing.step12),
                    padding: EdgeInsets.only(
                      left: spacing.step2,
                      right: spacing.step2,
                      top: spacing.step1,
                    ),
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      // As in the list only a task stands out.
                      style: task == null
                          ? style
                          : style.copyWith(
                              fontWeight: tokens.typography.weight.semiBold,
                            ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(
                    left: hasIcon ? spacing.step2 : spacing.step3,
                    right: spacing.step3,
                    top: spacing.step1,
                    bottom: spacing.step1,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: hasIcon ? spacing.step2 : spacing.step1,
                    children: [
                      if (!isOnward) ?arrow,
                      if (hasIcon)
                        Icon(
                          dayLogIcon(kind),
                          size: tokens.typography.size.caption,
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      Text(
                        [
                          if (isShort) withoutPeriods(context, time) else time,
                          ?position,
                        ].join(' · '),
                        style: style,
                      ),
                      if (isOnward) ?arrow,
                      // As on a card, whose number asks for another one too.
                      if (position != null)
                        Icon(
                          LottiIcons.expandBoth,
                          size: tokens.typography.size.caption,
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                    ],
                  ),
                ),
                // As under the hours.
                if (tracked != null)
                  ColoredBox(
                    color: dayLogColor(context, tracked),
                    child: SizedBox(height: spacing.step1),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static DateTime _endOf(List<DayLogEntry> entries) => entries
      .map((it) => it.at.add(it.tracked))
      .reduce((end, it) => it.isAfter(end) ? it : end);

  /// Whether more is known of it than when it began.
  static bool isStay(List<DayLogEntry> entries) =>
      _endOf(entries).difference(entries.first.at).inMinutes > 0;

  /// The photo that stands for a place.
  static DayLogEntry? photoOf(List<DayLogEntry> entries) =>
      entries.firstWhereOrNull((it) => it.kind == .photo);
}

/// Which of the [_spots] what was recorded at each place stands at, and as what. Null
/// for one that has no room at all.
typedef DayMapSides = Map<Offset, ({int side, DayMapForm form})?>;

/// How it all stands to the dots, found once for where the map goes to, or it would jump
/// about on the way there. It outlives the layout, which is another one for each focus.
class DayMapArrangement {
  /// How much of the width of the card is before its dot.
  double lean = 0.5;
  DayMapSides sides = const {};

  /// What it was found for.
  ({
    MapView view,
    Offset? at,
    Set<Offset> dots,
    Map<(Offset, DayMapForm), Size> sizes,
    Size? card,
  })?
  found;
}

/// Where something can stand by its dot: what part `of` it is there, which way it is
/// `off` it, and by how many `gaps`. By more than one it is on a stem.
final List<({Offset of, Offset off, double gaps})> _spots = [
  for (final gaps in const [1.0, 3.0, 5.0, 9.0, 13.0]) ...[
    for (final x in [
      0.5,
      if (gaps > 1) ...[0.2, 0.8, 0.05, 0.95],
    ]) ...[
      (of: Offset(x, 1), off: const Offset(0, -1), gaps: gaps),
      (of: Offset(x, 0), off: const Offset(0, 1), gaps: gaps),
    ],
    for (final y in [
      0.5,
      if (gaps == 1) ...[0.0, 1.0],
    ]) ...[
      (of: Offset(0, y), off: const Offset(1, 0), gaps: gaps),
      (of: Offset(1, y), off: const Offset(-1, 0), gaps: gaps),
    ],
  ],
];

/// Where something can stand, with the stem it needs there.
typedef _Side = ({
  int side,
  DayMapForm form,
  Rect room,
  Rect? stem,
  double cost,
});

/// Keeps the card of an entry over its dot and what was recorded at the [places] beside
/// theirs, wherever the map goes.
class DayMapLayout extends MultiChildLayoutDelegate {
  new({
    required this.camera,
    required this.places,
    required this.trail,
    required this.covered,
    required this.at,
    required this.most,
    required this.isBelow,
    required this.footRoom,
    required this.gap,
    required this.near,
    required this.standing,
    required this.arrangement,
  }) : super(relayout: camera);

  /// The ids of the card among the children, and of that of an entry without a place,
  /// which is at the foot. The others are by their place and their form.
  static const String card = 'card';
  static const String foot = 'foot';

  final DayMapCamera camera;
  final Set<Offset> places;

  /// The way of the day, which is better not stood on.
  final List<Offset> trail;

  /// Kept free.
  final List<Rect> covered;

  /// The place of the card, and how large it may be.
  final Offset? at;
  final Size most;

  /// Whether the card hangs under its dot, as where the way comes and goes above it.
  final bool isBelow;

  /// The room for the one at the foot.
  final Rect footRoom;

  /// How far from its dot the card is, and a place from its own.
  final double gap;
  final double near;
  final ValueNotifier<DayMapStanding> standing;
  final DayMapArrangement arrangement;

  /// Over its dot or under it, and all on the map.
  Rect _cardAt(Offset dot, Size card, Size size, double lean) =>
      Offset(
        (dot.dx - card.width * lean).clamp(
          gap,
          math.max(
            gap,
            // The buttons that zoom are down there.
            (isBelow ? footRoom.right : size.width - gap) - card.width,
          ),
        ),
        isBelow ? dot.dy + gap : dot.dy - card.height - gap,
      ) &
      card;

  /// From a dot to a [room] straight off it.
  Rect _stem(Offset dot, Rect room) => Rect.fromPoints(
    dot,
    Offset(
      dot.dx.clamp(room.left, room.right),
      dot.dy.clamp(room.top, room.bottom),
    ),
  ).inflate(near / 4);

  /// Whether the way goes from [place] straight to that of the card, or back.
  bool _isBeside(Offset place) => trail
      .skip(1)
      .indexed
      .any(
        (it) =>
            trail[it.$1] == at && it.$2 == place ||
            it.$2 == at && trail[it.$1] == place,
      );

  /// The way of the day in short pieces, on the map it goes to.
  List<({Offset at, double length})> _way(Size size) => [
    for (final (before, to) in trail.skip(1).indexed)
      for (var i = 1; i < 48; i++)
        (
          at: MapGround.toScreen(
            onWayOf(trail[before], to, i / 48),
            size,
            camera.target,
          ),
          // Where it comes and goes tells most, and the legs that are looked at.
          length:
              (i < 12 || i > 36 ? 3 : 1) *
              (at != null && (trail[before] == at || to == at) ? 4 : 1) *
              (to - trail[before]).distance *
              size.shortestSide /
              camera.target.span /
              48,
        ),
  ];

  static double _under(Rect room, List<({Offset at, double length})> way) =>
      way.fold(0, (sum, it) => sum + (room.contains(it.at) ? it.length : 0));

  /// At one of the [_spots] by its dot, moved along that so that it is all on the map.
  Rect _beside(Offset dot, int side, Size place, Size size) {
    final (:of, :off, :gaps) = _spots[side];
    final at =
        dot -
        Offset(place.width * of.dx, place.height * of.dy) +
        off * near * gaps;
    double within(double at, double own, double all) =>
        at.clamp(near, math.max(near, all - own - near));
    return (off.dx == 0
            ? Offset(within(at.dx, place.width, size.width), at.dy)
            : Offset(at.dx, within(at.dy, place.height, size.height))) &
        place;
  }

  /// Where the way from the card to the places before and after it leaves the map, for
  /// those that are not on it: how long the stay there was says where it comes from.
  Map<Offset, Rect> _atRim(
    MapView view,
    Size size,
    Map<(Offset, DayMapForm), Size> sizes,
    List<Rect> kept,
  ) {
    final from = at;
    if (from == null) return const {};
    final map = Offset.zero & size;
    final found = <Offset, Rect>{};
    final dots = [for (final it in trail) MapGround.toScreen(it, size, view)];
    for (final (before, to) in trail.skip(1).indexed) {
      final since = trail[before];
      if ((since == from) == (to == from)) continue;
      final place = since == from ? to : since;
      // To and fro is the same way.
      if (found.containsKey(place)) continue;
      final own = sizes[(place, DayMapForm.rim)];
      if (own == null || map.contains(MapGround.toScreen(place, size, view))) {
        continue;
      }
      const parts = 96;
      final spots = [
        for (var i = parts; i > 0; i--)
          MapGround.toScreen(
            onWayOf(since, to, since == from ? i / parts : 1 - i / parts),
            size,
            view,
          ),
      ].where(map.contains);
      if (spots.isEmpty) continue;
      // Where the way leaves the map, beside it if need be, or as near to that as can be.
      final apart = own.height + near;
      final rooms = [
        for (final spot in [
          for (final by in [0, 1, -1, 2, -2, 3, -3])
            spots.first + Offset(0, by * apart),
          ...spots,
        ])
          Offset(
                (spot.dx - own.width / 2).clamp(
                  near,
                  size.width - own.width - near,
                ),
                (spot.dy - own.height / 2).clamp(
                  near,
                  size.height - own.height - near,
                ),
              ) &
              own,
      ];
      final free = rooms.firstWhereOrNull(
        (it) =>
            ![...kept, ...found.values].any(it.inflate(near).overlaps) &&
            !dots.any(it.inflate(near).contains),
      );
      if (free != null) found[place] = free;
    }
    return found;
  }

  /// The [dots] of the places that are on the map it goes to.
  ///
  /// Each has at least when it was where there is any room for that, then as little of
  /// the way as can be is stood on, and then there are as many photos as can be.
  DayMapSides _arrange(
    Map<Offset, Offset> dots,
    Size size,
    Map<(Offset, DayMapForm), Size> sizes,
    List<Rect> kept,
    List<({Offset at, double length})> way,
  ) {
    final map = Offset.zero & size;
    // How near a place is to a dot, as from its own.
    double off(Rect room, Offset dot) =>
        (dot -
                Offset(
                  dot.dx.clamp(room.left, room.right),
                  dot.dy.clamp(room.top, room.bottom),
                ))
            .distance;
    // On each side of its dot, and what speaks against it there, in pixels of the way
    // under it. Never where it would be off the map or on another dot.
    List<_Side> sidesOf(
      Offset place,
      DayMapForm form,
    ) {
      final own = sizes[(place, form)];
      if (own == null) return const [];
      final others = [
        for (final MapEntry(:key, :value) in dots.entries)
          if (key != place) value,
      ];
      return [
        for (final (side, spot) in _spots.indexed)
          // What is short is better near its dot.
          if (form == .photo || form == .thumb || spot.gaps <= 5)
            if (_beside(dots[place]!, side, own, size) case final room
                when room.inflate(near / 2).expandToInclude(map) == map &&
                    !kept.any(room.overlaps) &&
                    !kept.any((it) => it.contains(dots[place]!)) &&
                    !others.any((it) => off(room, it) < 0.75 * near))
              (
                side: side,
                form: form,
                room: room,
                stem: spot.gaps == 1 ? null : _stem(dots[place]!, room),
                cost:
                    // Nor is a stem to go over the way, but where that begins.
                    (spot.gaps > 1 &&
                            way.any(
                              (it) =>
                                  (it.at - dots[place]!).distance > 2 * near &&
                                  // The pieces of a long way are far apart.
                                  _stem(
                                    dots[place]!,
                                    room,
                                  ).inflate(near).contains(it.at),
                            )
                        ? 10 * near
                        : 0) +
                    2 * _under(room, way) +
                    // It would be taken for that of the other.
                    (others.any((it) => off(room, it) < 2 * near)
                        ? 10 * near
                        : 0) +
                    (others.any(
                          (it) =>
                              off(room, it) < 4 * near &&
                              (it - room.center).distance <
                                  1.2 * (dots[place]! - room.center).distance,
                        )
                        ? 100 * near
                        : 0) +
                    (form == .thumb ? 4 * near : 0) +
                    2 * (spot.gaps - 1) * near,
              ),
      ];
    }

    final photo = {
      for (final place in dots.keys)
        if (sizes.containsKey((place, DayMapForm.thumb)))
          place: [...sidesOf(place, .photo), ...sidesOf(place, .thumb)],
    };
    final time = {
      for (final place in dots.keys) place: sidesOf(place, .stay),
    };
    final photos = [...photo.keys];

    var best = <Offset, ({int side, DayMapForm form})?>{};
    var least = double.infinity;
    void attempt(
      Set<Offset> withPhoto, {
      required bool isPhotoFirst,
      Offset? first,
    }) {
      final taken = <Rect>[];
      final found = <Offset, ({int side, DayMapForm form})?>{};
      // What a missing photo and a missing time are worth, in pixels of the way.
      var cost = (photos.length - withPhoto.length) * 50 * near;
      final left = [...dots.keys];
      while (left.isNotEmpty) {
        final free = {
          for (final place in left)
            place: [
              for (final it
                  in (withPhoto.contains(place) ? photo : time)[place]!)
                if (!taken.any(
                  (own) =>
                      own.overlaps(it.room) ||
                      (it.stem?.overlaps(own) ?? false),
                ))
                  it,
            ],
        };
        // The one with the least choice first.
        final next = minBy(
          left,
          (it) => it == first
              ? -1
              : (withPhoto.contains(it) == isPhotoFirst ? 0 : _spots.length) +
                    free[it]!.length,
        )!;
        left.remove(next);
        // Two that touch would be taken for one.
        double costOf(_Side it) =>
            it.cost +
            (taken.any(it.room.inflate(near).overlaps) ? 4 * near : 0);
        final side = minBy(free[next]!, costOf);
        found[next] = side == null ? null : (side: side.side, form: side.form);
        cost += side == null ? 1000 * near : costOf(side);
        if (side != null) taken.addAll([side.room, ?side.stem]);
      }
      if (cost < least) (best, least) = (found, cost);
    }

    attempt(const {}, isPhotoFirst: true);
    // Each may be the one that is in the way, or that has to go first, but a day of
    // dozens is not to stop the map while all of that is tried.
    var tries = 200;
    for (var count = photos.length; count > 0; count--) {
      for (var out = 0; out < photos.length; out++) {
        final withPhoto = {
          for (var i = 1; i <= count; i++) photos[(out + i) % photos.length],
        };
        for (final first in [null, ...dots.keys]) {
          for (final isPhotoFirst in [true, false]) {
            if (tries-- <= 0) return best;
            attempt(withPhoto, isPhotoFirst: isPhotoFirst, first: first);
          }
        }
        if (count == photos.length) break;
      }
    }
    return best;
  }

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints.loose(size);
    final sizes = {
      for (final place in places)
        for (final form in DayMapForm.values)
          if (hasChild((place, form)))
            (place, form): layoutChild((place, form), loose),
    };
    final cardSize = at == null
        ? null
        : layoutChild(
            card,
            BoxConstraints(
              minWidth: most.width,
              maxWidth: most.width,
              maxHeight: most.height,
            ),
          );
    Rect? low;
    if (hasChild(foot)) {
      final own = layoutChild(
        foot,
        BoxConstraints(
          minWidth: footRoom.width,
          maxWidth: footRoom.width,
          maxHeight: footRoom.height,
        ),
      );
      low = footRoom.bottomLeft - Offset(0, own.height) & own;
      positionChild(foot, low.topLeft);
    }
    Rect? cardIn(MapView view) => cardSize == null
        ? null
        : _cardAt(
            MapGround.toScreen(at!, size, view),
            cardSize,
            size,
            arrangement.lean,
          );
    final view = camera.view;
    final goal = camera.target;
    final dots = {
      for (final place in places)
        if (MapGround.toScreen(place, size, goal) case final dot
            when (Offset.zero & size).contains(dot))
          place: dot,
    };
    final before = arrangement.found;
    // While it is moved by hand it all stays on its side.
    final isMoved =
        before != null &&
        before.at == at &&
        (goal == before.view || goal == view && goal.span == before.view.span);
    if (!isMoved ||
        !setEquals(before.dots, dots.keys.toSet()) ||
        !mapEquals(before.sizes, sizes) ||
        before.card != (cardSize ?? low?.size)) {
      final way = _way(size);
      if (cardSize != null && !isMoved) {
        // To where it covers the least of the way.
        final dot = MapGround.toScreen(at!, size, goal);
        arrangement.lean = minBy(
          [0.5, 0.75, 0.25, 0.62, 0.38, 0.85, 0.15, 0.95, 0.05],
          (it) {
            final room = _cardAt(dot, cardSize, size, it);
            // The place before or after under it is worse than any of the way, and
            // that is worse than one further on, of which half could be seen.
            return _under(room, way) +
                dots.entries
                    .where((it) => room.inflate(near).contains(it.value))
                    .map(
                      (it) => _isBeside(it.key)
                          ? 1000
                          : room.deflate(near).contains(it.value)
                          ? 10 * near
                          : 20 * near,
                    )
                    .sum;
          },
        )!;
      }
      arrangement
        ..sides = _arrange(
          dots,
          size,
          sizes,
          [
            ...covered,
            ?cardIn(goal)?.inflate(near),
            ?low?.inflate(near),
            ..._atRim(goal, size, sizes, [...covered, ?cardIn(goal)]).values,
          ],
          way,
        )
        ..found = (
          view: goal,
          at: at,
          dots: dots.keys.toSet(),
          sizes: sizes,
          card: cardSize ?? low?.size,
        );
    }

    final over = cardIn(view) ?? low;
    if (cardSize != null) positionChild(card, over!.topLeft);
    final rim = camera.rest < 1
        ? const <Offset, Rect>{}
        : _atRim(view, size, sizes, [...covered, ?over]);
    final shown = <Offset, ({Rect room, bool hasPhoto})>{};
    for (final MapEntry(key: (place, form), value: own) in sizes.entries) {
      final dot = MapGround.toScreen(place, size, view);
      final room = switch (arrangement.sides[place]) {
        (:final side, form: final it) when it == form => _beside(
          dot,
          side,
          own,
          size,
        ),
        _ => null,
      };
      if (rim[place] case final room? when form == .rim) {
        shown[place] = (room: room, hasPhoto: false);
        positionChild((place, form), room.topLeft);
        continue;
      }
      final isShown =
          room != null &&
          (Offset.zero & size).contains(dot) &&
          !covered.any(room.overlaps) &&
          !(over?.overlaps(room) ?? false) &&
          !(over?.contains(dot) ?? false) &&
          !shown.values.any((it) => it.room.overlaps(room));
      if (isShown) {
        shown[place] = (
          room: room,
          hasPhoto: form == .photo || form == .thumb,
        );
      }
      // Off the map, where it is neither seen nor read out.
      positionChild(
        (place, form),
        isShown ? room.topLeft : size.bottomRight(Offset.zero) * 2,
      );
    }
    standing.value = (card: over, at: at, places: shown);
  }

  @override
  bool shouldRelayout(DayMapLayout oldDelegate) => true;
}
