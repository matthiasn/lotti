import 'dart:math' as math;
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:lotti/features/design_system/theme/accent_hue_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Card sizes in design units at the plane in focus. The heights are what
/// the layout keeps clear.
///
/// shortcut: a face at a large text size grows taller than this, so cards
/// can touch there; measure the faces if that turns out to matter.
const Size tunnelCardSize = Size(184, 108);
const Size tunnelPhotoCardSize = Size(212, 158);
const Size tunnelSummaryCardSize = Size(212, 118);
const Size tunnelCheckInCardSize = Size(184, 100);

/// The bands at the top and bottom of the screen that belong to the
/// controls: cards and names stay out of them.
const double tunnelTopBand = 96;
const double tunnelBottomBand = 178;

/// Radius of the point of light a far moment shows as.
const double tunnelPointRadius = 10;
const double tunnelSummaryPointRadius = 15;
const double tunnelCheckInPointRadius = 6;

/// Below this screen scale a moment is only a point of light.
const double tunnelCardAppearScale = 0.44;

/// The scale range over which the point hands over to the card.
const double tunnelCardAppearRange = 0.14;

/// Where successive moments on one current sit relative to it: alternating
/// sides, 60 to 100 units away, so a trip reads as a cluster around its line.
const List<Offset> _besideCurrent = [
  Offset(64, -60),
  Offset(-58, 66),
  Offset(72, 54),
  Offset(-66, -58),
  Offset(12, -98),
  Offset(-8, 100),
];

const double _cardMargin = 8;

/// The most cards of the same days. More would be too much to look at, and
/// leave no room to tap the points of light between them.
const int tunnelMostCards = 4;

/// Two cards nearer to each other in time than this, in calendar depth, are
/// in view together, so they need room side by side.
const double _togetherDepth = tunnelCalendarWeekDepth;

/// A moment with its place in the scene.
class TunnelPlacedMoment {
  const new({
    required this.moment,
    required this.tau,
    required this.anchor,
    required this.color,
    this.isCrowded = false,
    this.threadEnd,
    this.current,
  });

  final TunnelMoment moment;

  /// Weeks back from now.
  final double tau;

  /// Whether stronger memories of the same days already fill the screen, so
  /// this one has no room for a card. It keeps its place in time.
  final bool isCrowded;

  /// Whether it stays a point of light, which opens on a tap.
  bool get isPoint => isCrowded || moment.staysLight;

  /// Its depth in the scene: its date, and nothing else, so the order along
  /// the path is always the order in time.
  double depthIn(TunnelDepths depths) => depths.zOf(tau);

  /// Centre of the point of light and of the card, in design units.
  final Offset anchor;

  /// Where the thread meets the current. Null for a free-floating moment.
  final Offset? threadEnd;
  final TunnelCurrent? current;
  final Color color;

  Size get cardSize => _cardSize(moment);

  /// This memory where it has a place of its own, however full the canvas is.
  TunnelPlacedMoment uncrowded() => crowded(isCrowded: false);

  /// This memory with or without room for a card.
  TunnelPlacedMoment crowded({required bool isCrowded}) => TunnelPlacedMoment(
    moment: moment,
    tau: tau,
    anchor: anchor,
    color: color,
    isCrowded: isCrowded,
    threadEnd: threadEnd,
    current: current,
  );
}

Size _cardSize(TunnelMoment moment) => moment.photoPath != null
    ? tunnelPhotoCardSize
    : moment.checkIn != null
    ? tunnelCheckInCardSize
    : moment.isSummary
    ? tunnelSummaryCardSize
    : tunnelCardSize;

/// Places every moment of [year] that falls inside it, newest first. Where
/// the days hold more memories than the screen has room for, the strongest
/// become cards. The years take their places one after the other, the last one
/// first, so that an older one moves nothing.
/// [freeColor] tints a moment that hangs on no current.
List<TunnelPlacedMoment> placeTunnelMoments(
  TunnelYear year,
  Map<String, TunnelCurrentPath> paths, {
  required Color freeColor,
}) {
  final moments = [...year.moments]
    ..sort((a, b) {
      final byDate = b.at.compareTo(a.at);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  final perCurrent = <String, int>{};
  final placed = <TunnelPlacedMoment>[];
  for (final ofYear in moments.slicesByYear(year)) {
    placed.addAll(
      _placeYear(year, paths, ofYear, perCurrent, placed, freeColor),
    );
  }
  return placed;
}

extension on List<TunnelMoment> {
  /// These, newest first, by the year they are in.
  Iterable<List<TunnelMoment>> slicesByYear(TunnelYear year) {
    // Its first midnight is in a year, not where the one before it ends.
    int yearOf(TunnelMoment it) =>
        (year.weeksBack(it.at) / tunnelWeekCount).ceil();
    return splitBetween((a, b) => yearOf(a) != yearOf(b));
  }
}

/// Places the [moments] of one year, newest first, clear of those [before] them.
List<TunnelPlacedMoment> _placeYear(
  TunnelYear year,
  Map<String, TunnelCurrentPath> paths,
  List<TunnelMoment> moments,
  Map<String, int> perCurrent,
  List<TunnelPlacedMoment> before,
  Color freeColor,
) {
  final wishes = <TunnelMoment, List<Offset>>{};
  for (final moment in moments) {
    final tau = year.weeksBack(moment.at);
    if (tau < 0 || tau > year.weeks.length) continue;
    final path = moment.currentId == null ? null : paths[moment.currentId];
    if (path == null) {
      final room = _room(_cardSize(moment));
      wishes[moment] = [
        Offset(
          room.left + tunnelUnit(moment.id, 11) * room.width,
          room.top + tunnelUnit(moment.id, 12) * room.height,
        ),
      ];
      continue;
    }
    final index = perCurrent.update(
      path.current.id,
      (count) => count + 1,
      ifAbsent: () => 0,
    );
    final onCurrent = path.positionAt(tau);
    wishes[moment] = [
      for (var i = 0; i < _besideCurrent.length; i++)
        onCurrent + _besideCurrent[(index + i) % _besideCurrent.length],
    ];
  }
  // The strongest choose first; of two alike, the newer one.
  final byRank = wishes.keys.toList();
  final newest = {for (final (i, moment) in byRank.indexed) moment: i};
  byRank.sort((a, b) {
    final order = _placingRank(b).compareTo(_placingRank(a));
    return order != 0 ? order : newest[a]!.compareTo(newest[b]!);
  });
  // Of the years before, only the last days are close enough to matter.
  final edge = moments.isEmpty ? 0.0 : year.weeksBack(moments.first.at);
  final close = before.reversed.takeWhile(
    (it) => (edge - it.tau) * tunnelCalendarWeekDepth < _togetherDepth,
  );
  final cards = [...close.where((it) => !it.isPoint)];
  final points = [...close.where((it) => it.isPoint)];
  final placed = <TunnelPlacedMoment>[];
  for (final moment in byRank) {
    final tau = year.weeksBack(moment.at);
    final path = moment.currentId == null ? null : paths[moment.currentId];
    final spots = _spots(wishes[moment]!, _cardSize(moment));
    final clear = moment.staysLight
        ? null
        : _clearSpot(spots, tau, _cardSize(moment), cards);
    final it = TunnelPlacedMoment(
      moment: moment,
      tau: tau,
      current: path?.current,
      // A check-in is a warm light wherever it hangs.
      color: moment.checkIn != null
          ? TunnelSceneHues.warm
          : path?.current.color ?? moment.color ?? freeColor,
      threadEnd: path?.positionAt(tau),
      anchor: clear ?? _pointSpot(moment, tau, cards, points),
      isCrowded: clear == null && !moment.staysLight,
    );
    placed.add(it);
    (clear == null ? points : cards).add(it);
  }
  return placed..sort((a, b) => newest[a.moment]!.compareTo(newest[b.moment]!));
}

/// Who has a place first. Finished projects: they are few, and events would
/// crowd them out. Then the events with a photo or a mark, which are what a
/// year is looked at for. Then one check-in of each week, which the other
/// events would leave no room.
double _placingRank(TunnelMoment moment) {
  final group = switch (moment) {
    TunnelMoment(isSummary: true) => 3,
    TunnelMoment(isEvent: true)
        when moment.photoPath != null || moment.mark == TunnelMark.mattered =>
      2,
    TunnelMoment(leadsWeek: true) => 1,
    _ => 0,
  };
  return 100.0 * group + tunnelMomentRank(moment);
}

/// Where the centre of a card of [size] can be with the whole card on the
/// design frame, clear of the controls.
Rect _room(Size size) {
  const frame = tunnelDesignSize;
  final middle = frame.height * tunnelCenterShare;
  return Rect.fromLTRB(
    -frame.width / 2 + size.width / 2 + _cardMargin,
    tunnelTopBand + size.height / 2 - middle,
    frame.width / 2 - size.width / 2 - _cardMargin,
    frame.height - tunnelBottomBand - size.height / 2 - middle,
  );
}

/// Where a card of [size] could go: its [wishes], then one of three rows at
/// either side.
List<Offset> _spots(List<Offset> wishes, Size size) {
  final room = _room(size);
  return [
    for (final wish in wishes)
      Offset(
        wish.dx.clamp(room.left, room.right),
        wish.dy.clamp(room.top, room.bottom),
      ),
    for (final y in [room.bottom, room.center.dy, room.top])
      for (final x in [room.left, room.right]) Offset(x, y),
  ];
}

/// The first of [spots] where no card of the same days covers one of [size],
/// or null when they are all taken.
Offset? _clearSpot(
  List<Offset> spots,
  double tau,
  Size size,
  List<TunnelPlacedMoment> cards,
) {
  final near = [
    for (final other in cards)
      if ((other.tau - tau).abs() * tunnelCalendarWeekDepth < _togetherDepth)
        Rect.fromCenter(
          center: other.anchor,
          width: other.cardSize.width,
          height: other.cardSize.height,
        ),
  ];
  if (near.length >= tunnelMostCards) return null;
  for (final spot in spots) {
    final rect = Rect.fromCenter(
      center: spot,
      width: size.width,
      height: size.height,
    );
    if (near.every((other) => tunnelOverlap(rect, other) == 0)) return spot;
  }
  return null;
}

/// The space a point of light has to itself, so that it can be tapped.
const double _pointRoom = 48;

/// Where a moment without a card has its point: at a place drawn from its id
/// that is clear of the cards and the other points of the same days, or else
/// wherever there is most room.
Offset _pointSpot(
  TunnelMoment moment,
  double tau,
  List<TunnelPlacedMoment> cards,
  List<TunnelPlacedMoment> points,
) {
  bool isNear(TunnelPlacedMoment other) =>
      (other.tau - tau).abs() * tunnelCalendarWeekDepth < _togetherDepth;
  final room = _room(const Size.square(_pointRoom));
  final taken = [
    for (final card in cards)
      if (isNear(card))
        Rect.fromCenter(
          center: card.anchor,
          width: card.cardSize.width + _pointRoom,
          height: card.cardSize.height + _pointRoom,
        ),
  ];
  final others = [
    for (final point in points)
      if (isNear(point)) point.anchor,
  ];
  var best = room.center;
  var bestScore = double.negativeInfinity;
  final spots = [
    for (var i = 0; i < 12; i++)
      Offset(
        room.left + tunnelUnit(moment.id, 40 + 2 * i) * room.width,
        room.top + tunnelUnit(moment.id, 41 + 2 * i) * room.height,
      ),
    for (var y = room.top; y <= room.bottom; y += _pointRoom / 4)
      for (var x = room.left; x <= room.right; x += _pointRoom / 4)
        Offset(x, y),
  ];
  for (final spot in spots) {
    var score = room.longestSide;
    for (final other in others) {
      // The spaces are squares, so they are clear once one side is.
      final apart = other - spot;
      score = math.min(score, math.max(apart.dx.abs(), apart.dy.abs()));
    }
    if (taken.any((card) => card.contains(spot))) score -= 2 * room.longestSide;
    if (score >= _pointRoom) return spot;
    if (score > bestScore) {
      best = spot;
      bestScore = score;
    }
  }
  return best;
}

/// How far a moment has turned from a point of light into its card at
/// [screenScale]: 0 below 0.44, 1 above 0.58.
double tunnelCardNearness(double screenScale) => tunnelSmoothStep(
  (screenScale - tunnelCardAppearScale) / tunnelCardAppearRange,
);

/// From this depth ahead a memory grows into the frame.
const double _takeoverReach = 1.4;

/// It gives way to a stronger memory closer to it than this.
const double _takeoverRoom = 0.7;

/// Memories of about one day whose ranks are this close are equals: neither
/// takes the frame from the other, and they are read side by side.
const double _equalRank = 0.3;
const double _oneDay = 0.3;

/// Words alone grow no further than this.
const double _wordsTakeover = 1.4;

/// How much larger than its card [moment] is when it has the screen: a photo
/// takes nearly the full width, or two thirds of the height.
double tunnelTakeoverScale(TunnelProjection projection, TunnelMoment moment) {
  final size = _cardSize(moment);
  final width = tunnelDesignSize.width * projection.wallSpread;
  final fits = math.min(
    0.92 * width / size.width,
    0.66 * tunnelDesignSize.height / size.height,
  );
  return math.max(
    1,
    moment.photoPath == null ? math.min(_wordsTakeover, fits) : fits,
  );
}

/// The middle of the free part of the screen, where such a memory sits.
Offset tunnelTakeoverCentre(TunnelProjection projection) => Offset(
  projection.centerX,
  (projection.size.height +
          (tunnelTopBand - tunnelBottomBand) * math.min(1, projection.unitX)) /
      2,
);

/// How far a memory at depth [r] has grown from a card into the whole frame,
/// starting at [reach] ahead. It keeps its size once in focus, so it leaves
/// past the edges.
double _takeover(double r, double reach) => tunnelSmoothStep(1 - r / reach);

/// Where [placed] starts to grow. With words to read in front of it, no
/// earlier than it pushes them aside: they would lie on top of it.
double _reachOf(
  TunnelPlacedMoment placed,
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths,
) {
  final z = placed.depthIn(depths);
  var reach = _takeoverReach;
  for (final other in moments) {
    if (other.isPoint || other.moment.checkIn == null) continue;
    final ahead = z - other.depthIn(depths);
    if (ahead > 0) reach = math.min(reach, ahead);
  }
  return math.max(reach, _takeoverRoom);
}

/// Where a moment is drawn right now.
///
/// `card` is how far it has turned from a point of light into its card, 0 to
/// 1; `opacity` is the card's own; `takeover` is how far it has grown
/// into the middle of the frame, 0 to 1.
typedef TunnelPlacement = ({
  Offset centre,
  double scale,
  double card,
  double opacity,
  double depth,
  double takeover,
});

/// The memories a ride is about, by id, and how much of every `other` one
/// shows as a card: 0 leaves them all points of light.
typedef TunnelFocus = ({Set<String> ids, double others});

double _awake(TunnelPlacedMoment placed, TunnelFocus? focus) =>
    focus == null || focus.ids.contains(placed.moment.id) ? 1 : focus.others;

/// Which of [moments], newest first, can show with the camera at [cameraZ] or
/// change how another one does: from the first up to, not including, the second
/// index. A frame looks at no others, however many years there are.
(int, int) tunnelMomentsInSight(
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths,
  double cameraZ,
) {
  const beside = _takeoverReach + 0.1;
  final near = depths.tauOf(
    math.max(0, cameraZ - tunnelEyeDistance - beside),
  );
  final far = depths.tauOf(
    math.min(depths.total, cameraZ + tunnelFarDepth + beside),
  );
  return (
    tunnelMomentsBefore(moments, near),
    // Weeks can be without depth, and lie all at one place.
    tunnelMomentsBefore(moments, far + 1),
  );
}

/// How many of [moments], newest first, are nearer than [tau].
int tunnelMomentsBefore(List<TunnelPlacedMoment> moments, double tau) {
  var from = 0;
  var to = moments.length;
  while (from < to) {
    final middle = (from + to) ~/ 2;
    if (moments[middle].tau < tau) {
      from = middle + 1;
    } else {
      to = middle;
    }
  }
  return from;
}

/// Where every moment in view is drawn, by id.
///
/// The one place that decides what shows as a card: the card layer, the
/// painter and the keyboard all read it. A card stays inside the free part
/// of the screen, and one that would lie under a nearer card stays a point
/// of light until the nearer one has passed. Nearer always wins, and by how
/// much follows the overlap and the nearer card's own opacity, so nothing
/// jumps while travelling. The one exception is a memory coming into focus:
/// weaker cards in front of it make way. With a [focus] the memories outside
/// it stay points of light.
Map<String, TunnelPlacement> tunnelLayout(
  List<TunnelPlacedMoment> moments,
  TunnelProjection projection,
  TunnelDepths depths, {
  TunnelFocus? focus,
}) {
  final raw = [
    for (final placed in moments)
      if (_place(placed, moments, projection, depths, focus)
          case final placement?)
        (placed: placed, at: placement),
  ]..sort((a, b) => a.at.depth.compareTo(b.at.depth));
  final layout = <String, TunnelPlacement>{};
  final shown = <({Rect rect, double opacity, double rank})>[];
  final claims = [
    for (final (:placed, :at) in raw)
      if (_claim(placed, at) case final claim when claim > 0)
        (
          rect: tunnelCardRect(placed, at),
          depth: at.depth,
          rank: tunnelMomentRank(placed.moment),
          claim: at.opacity * claim,
        ),
  ];
  for (final (:placed, :at) in raw) {
    if (at.card <= 0.01) {
      layout[placed.moment.id] = at;
      continue;
    }
    final rect = tunnelCardRect(placed, at);
    final rank = placed.moment.isEvent
        ? tunnelMomentRank(placed.moment)
        // At now there is no way further to the front, so what is right behind
        // it waits.
        : placed.moment.isPerson
        ? double.infinity
        : 0.0;
    final own = _claim(placed, at);
    var free = 1.0;
    for (final nearer in shown) {
      final held = nearer.rank < rank ? 1 - own : 1;
      free *= tunnelFree(rect, nearer.rect, nearer.opacity * held);
    }
    for (final other in claims) {
      if (other.depth <= at.depth || other.rank <= rank) continue;
      free *= tunnelFree(rect, other.rect, other.claim);
    }
    final opacity = at.opacity * free;
    layout[placed.moment.id] = (
      centre: at.centre,
      scale: at.scale,
      card: at.card * free,
      opacity: opacity,
      depth: at.depth,
      takeover: at.takeover,
    );
    if (opacity > 0.01) {
      shown.add((rect: rect, opacity: opacity, rank: rank));
    }
  }
  return layout;
}

/// The space the card of [placed] takes on screen at [at].
Rect tunnelCardRect(TunnelPlacedMoment placed, TunnelPlacement at) =>
    Rect.fromCenter(
      center: at.centre,
      width: placed.cardSize.width * at.scale,
      height: placed.cardSize.height * at.scale,
    );

/// How far a memory pushes weaker cards in front of it aside: not at all from
/// afar, fully once in focus. Only an event does.
double _claim(TunnelPlacedMoment placed, TunnelPlacement at) =>
    placed.moment.isEvent ? tunnelSmoothStep(1 - at.depth / _takeoverRoom) : 0;

/// The share of a takeover [placed] keeps beside the memories around it: only
/// the strongest of those close together gets the frame, and none does among
/// equals of one day. 0 for everything but an event with a card.
double _takeoverShare(
  TunnelPlacedMoment placed,
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths,
  TunnelFocus? focus,
) {
  if (!placed.moment.isEvent || placed.isPoint) return 0;
  final z = placed.depthIn(depths);
  final rank = tunnelMomentRank(placed.moment);
  var share = 1.0;
  for (final other in moments) {
    if (identical(other, placed)) continue;
    if (other.isPoint || !other.moment.isEvent) continue;
    final apart = (other.depthIn(depths) - z).abs();
    if (apart >= 2 * _takeoverRoom) continue;
    final awake = _awake(other, focus);
    final otherRank = tunnelMomentRank(other.moment);
    if ((rank - otherRank).abs() < _equalRank) {
      share *= 1 - awake * (1 - tunnelSmoothStep((apart - _oneDay) / 0.2));
    }
    // Of two alike the newer one, which comes first in the list.
    if (otherRank < rank) continue;
    if (otherRank == rank && other.moment.at.isBefore(placed.moment.at)) {
      continue;
    }
    share *= 1 - awake * (1 - tunnelSmoothStep(apart / _takeoverRoom - 1));
  }
  return share;
}

/// The share of its light something at [rect] keeps beside a card at [card].
/// What lies under a card waits until the card is nearly gone, so the two
/// are never read through each other.
double tunnelFree(Rect rect, Rect card, double cardOpacity) =>
    1 - tunnelSmoothStep(cardOpacity / 0.4) * tunnelOverlap(rect, card);

/// How much [rect] is in the way of [other]: 0 when they are apart, 1 once a
/// tenth of [rect] is covered.
double tunnelOverlap(Rect rect, Rect other) {
  final shared = rect.intersect(other);
  if (shared.width <= 0 || shared.height <= 0) return 0;
  final area = rect.width * rect.height;
  if (area <= 0) return 0;
  return tunnelSmoothStep(shared.width * shared.height / area / 0.1);
}

/// The cards drawn right now, in the order of [moments].
List<TunnelPlacedMoment> tunnelDrawnCards(
  List<TunnelPlacedMoment> moments,
  Map<String, TunnelPlacement> layout,
) => [
  for (final placed in moments)
    if (tunnelIsCard(layout[placed.moment.id])) placed,
];

/// Whether [placement] is drawn as a card at all.
bool tunnelIsCard(TunnelPlacement? placement) =>
    placement != null && placement.opacity > 0.01;

/// Whether [placed] stays a point of light and is near enough to be tapped:
/// it opens like a card.
bool tunnelIsOpenPoint(TunnelPlacedMoment placed, TunnelPlacement? at) =>
    placed.isPoint &&
    at != null &&
    tunnelCardNearness(TunnelProjection.scaleAt(at.depth)) > 0.5;

/// The card to open from the keyboard: of the cards drawn right now, the
/// most legible one, and of two alike the nearer. Null when none is drawn.
TunnelPlacedMoment? tunnelFrontCard(
  List<TunnelPlacedMoment> moments,
  Map<String, TunnelPlacement> layout,
) {
  TunnelPlacedMoment? front;
  var best = (opacity: 0.0, depth: double.infinity);
  for (final placed in tunnelDrawnCards(moments, layout)) {
    final placement = layout[placed.moment.id]!;
    if (placement.opacity > best.opacity ||
        (placement.opacity == best.opacity && placement.depth < best.depth)) {
      front = placed;
      best = (opacity: placement.opacity, depth: placement.depth);
    }
  }
  return front;
}

/// Where one moment floats, before other cards have a say. Null while it is
/// out of view.
TunnelPlacement? _place(
  TunnelPlacedMoment placed,
  List<TunnelPlacedMoment> moments,
  TunnelProjection projection,
  TunnelDepths depths,
  TunnelFocus? focus,
) {
  final z = placed.depthIn(depths);
  final r = z - projection.cameraZ;
  final fade = tunnelCardFade(r);
  if (r > tunnelFarDepth || fade <= 0.01) return null;
  final q = projection.project(placed.anchor.dx, placed.anchor.dy, z);
  final grown = r < _takeoverReach
      ? _takeover(r, _reachOf(placed, moments, depths)) *
            _awake(placed, focus) *
            _takeoverShare(placed, moments, depths, focus)
      : 0.0;
  final scale =
      q.scale *
      projection.unitX *
      (1 + grown * (tunnelTakeoverScale(projection, placed.moment) - 1));
  // The hand-over goes by distance alone, so it is the same on any screen.
  final card = placed.isPoint
      ? 0.0
      : tunnelCardNearness(q.scale) * _awake(placed, focus);
  final at = Offset(q.x, q.y);
  final size = placed.cardSize * scale;
  // As a card it slides inside the free part of the screen; as a point it
  // sits where it is, and once passed it flies off to where it belongs.
  // On a small screen the margins shrink with the cards, so cards placed
  // clear of each other stay clear.
  final share = math.min(1, projection.unitX);
  final held = card * (1 - tunnelSmoothStep(-r / 0.7));
  final inside = Offset(
    _within(
      at.dx,
      size.width / 2,
      _cardMargin * share,
      projection.size.width - _cardMargin * share,
    ),
    _within(
      at.dy,
      size.height / 2,
      tunnelTopBand * share,
      projection.size.height - tunnelBottomBand * share,
    ),
  );
  // A memory with the whole frame sits in its middle, and passes there too.
  final middle = tunnelTakeoverCentre(projection);
  return (
    centre: Offset.lerp(Offset.lerp(at, inside, held), middle, grown)!,
    scale: scale,
    card: card,
    // Full until it has nearly passed, then gone quickly.
    opacity: tunnelSmoothStep(fade / 0.55) * card,
    depth: r,
    takeover: grown,
  );
}

/// [value] moved so that a span of [half] to either side of it stays between
/// [from] and [to], or in the middle of them when it is too wide.
double _within(double value, double half, double from, double to) =>
    to - from <= 2 * half
    ? (from + to) / 2
    : value.clamp(from + half, to - half);
