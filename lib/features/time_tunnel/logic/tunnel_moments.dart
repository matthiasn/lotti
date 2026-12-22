import 'dart:math' as math;
import 'dart:ui';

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

/// The bands at the top and bottom of the screen that belong to the
/// controls: cards and names stay out of them.
const double tunnelTopBand = 96;
const double tunnelBottomBand = 128;

/// Radius of the point of light a far moment shows as.
const double tunnelPointRadius = 10;
const double tunnelSummaryPointRadius = 15;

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

/// A crowded card moves this far along the path, which is as far as a card
/// is still in view after it has been in focus.
const double _crowdedStep = tunnelCalendarWeekDepth;

/// shortcut: steps run out at half a year of calendar time, so beyond about
/// 80 memories within a few days some share a spot; group them if that comes
/// up.
const int _crowdedSteps = 26;

/// A moment with its place in the scene.
class TunnelPlacedMoment {
  const new({
    required this.moment,
    required this.tau,
    required this.anchor,
    required this.color,
    this.shift = 0,
    this.threadEnd,
    this.current,
  });

  final TunnelMoment moment;

  /// Weeks back from now.
  final double tau;

  /// How far along the path it is moved from its own time, because the
  /// memories of the same days already fill the screen there.
  final double shift;

  /// Its depth in the scene.
  double depthIn(TunnelDepths depths) => depths.zOf(tau) + shift;

  /// Centre of the point of light and of the card, in design units.
  final Offset anchor;

  /// Where the thread meets the current. Null for a free-floating moment.
  final Offset? threadEnd;
  final TunnelCurrent? current;
  final Color color;

  Size get cardSize => _cardSize(moment);
}

Size _cardSize(TunnelMoment moment) => moment.isSummary
    ? tunnelSummaryCardSize
    : moment.photoPath != null
    ? tunnelPhotoCardSize
    : tunnelCardSize;

/// Places every moment of [year] that falls inside it, newest first.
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
  for (final moment in moments) {
    final tau = year.weeksBack(moment.at);
    if (tau < 0 || tau > year.weeks.length) continue;
    final size = _cardSize(moment);
    final room = _room(size);
    final path = moment.currentId == null ? null : paths[moment.currentId];
    final onCurrent = path?.positionAt(tau);
    final List<Offset> wishes;
    if (path == null) {
      wishes = [
        Offset(
          room.left + tunnelUnit(moment.id, 11) * room.width,
          room.top + tunnelUnit(moment.id, 12) * room.height,
        ),
      ];
    } else {
      final index = perCurrent.update(
        path.current.id,
        (count) => count + 1,
        ifAbsent: () => 0,
      );
      wishes = [
        for (var i = 0; i < _besideCurrent.length; i++)
          onCurrent! + _besideCurrent[(index + i) % _besideCurrent.length],
      ];
    }
    final spot = _clearSpot(
      wishes,
      tau,
      // Away from the nearer end of the year, so the camera can get there.
      tau < year.weeks.length / 2 ? _crowdedStep : -_crowdedStep,
      size,
      placed,
    );
    placed.add(
      TunnelPlacedMoment(
        moment: moment,
        tau: tau,
        current: path?.current,
        color: path?.current.color ?? moment.color ?? freeColor,
        threadEnd: onCurrent,
        anchor: spot.anchor,
        shift: spot.shift,
      ),
    );
  }
  return placed;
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

/// A place for a card that no card near it in depth covers: the first of
/// [wishes] that is clear, else one of three rows at either side, else the
/// same again a [step] along the path. Without this, memories of one day
/// could hide each other for good, since neither passes before the other.
({Offset anchor, double shift}) _clearSpot(
  List<Offset> wishes,
  double tau,
  double step,
  Size size,
  List<TunnelPlacedMoment> placed,
) {
  final room = _room(size);
  final spots = [
    for (final wish in wishes)
      Offset(
        wish.dx.clamp(room.left, room.right),
        wish.dy.clamp(room.top, room.bottom),
      ),
    for (final y in [room.bottom, room.center.dy, room.top])
      for (final x in [room.left, room.right]) Offset(x, y),
  ];
  for (var i = 0; i <= _crowdedSteps; i++) {
    final shift = i * step;
    final near = [
      for (final other in placed)
        if (((other.tau - tau) * tunnelCalendarWeekDepth + other.shift - shift)
                .abs() <
            _crowdedStep)
          Rect.fromCenter(
            center: other.anchor,
            width: other.cardSize.width,
            height: other.cardSize.height,
          ),
    ];
    for (final spot in spots) {
      final rect = Rect.fromCenter(
        center: spot,
        width: size.width,
        height: size.height,
      );
      if (near.every((other) => tunnelOverlap(rect, other) == 0)) {
        return (anchor: spot, shift: shift);
      }
    }
  }
  return (anchor: spots.first, shift: 0);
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

/// How far a memory at depth [r] has grown from a card into the whole frame.
/// It keeps its size once in focus, so it leaves past the edges.
double _takeover(double r) => tunnelSmoothStep(1 - r / _takeoverReach);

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

/// Where every moment in view is drawn, by id.
///
/// The one place that decides what shows as a card: the card layer, the
/// painter and the keyboard all read it. A card stays inside the free part
/// of the screen, and one that would lie under a nearer card stays a point
/// of light until the nearer one has passed. Nearer always wins, and by how
/// much follows the overlap and the nearer card's own opacity, so nothing
/// jumps while travelling. The one exception is a memory coming into focus:
/// weaker cards in front of it make way.
Map<String, TunnelPlacement> tunnelLayout(
  List<TunnelPlacedMoment> moments,
  TunnelProjection projection,
  TunnelDepths depths,
) {
  final raw = [
    for (final placed in moments)
      if (_place(placed, moments, projection, depths) case final placement?)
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
    final rank = placed.moment.isSummary
        ? 0.0
        : tunnelMomentRank(placed.moment);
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
/// afar, fully once in focus. A finished project never does.
double _claim(TunnelPlacedMoment placed, TunnelPlacement at) =>
    placed.moment.isSummary
    ? 0
    : tunnelSmoothStep(1 - at.depth / _takeoverRoom);

/// The share of a takeover [placed] keeps beside the memories around it: only
/// the strongest of those close together gets the frame, and none does among
/// equals of one day. 0 for a finished
/// project and a quiet memory.
double _takeoverShare(
  TunnelPlacedMoment placed,
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths,
) {
  if (placed.moment.isSummary || placed.moment.isQuiet) return 0;
  final z = placed.depthIn(depths);
  final rank = tunnelMomentRank(placed.moment);
  var share = 1.0;
  for (final other in moments) {
    if (identical(other, placed)) continue;
    if (other.moment.isQuiet || other.moment.isSummary) continue;
    final apart = (other.depthIn(depths) - z).abs();
    if (apart >= 2 * _takeoverRoom) continue;
    final otherRank = tunnelMomentRank(other.moment);
    if ((rank - otherRank).abs() < _equalRank) {
      share *= tunnelSmoothStep((apart - _oneDay) / 0.2);
    }
    // Of two alike the newer one, which comes first in the list.
    if (otherRank < rank) continue;
    if (otherRank == rank && other.moment.at.isBefore(placed.moment.at)) {
      continue;
    }
    share *= tunnelSmoothStep(apart / _takeoverRoom - 1);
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

/// Whether [placed] is kept quiet and near enough to be tapped: a point of
/// light that opens like a card.
bool tunnelIsQuietPoint(TunnelPlacedMoment placed, TunnelPlacement? at) =>
    placed.moment.isQuiet &&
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
) {
  final z = placed.depthIn(depths);
  final r = z - projection.cameraZ;
  final fade = tunnelCardFade(r);
  if (r > tunnelFarDepth || fade <= 0.01) return null;
  final q = projection.project(placed.anchor.dx, placed.anchor.dy, z);
  final grown = r < _takeoverReach
      ? _takeover(r) * _takeoverShare(placed, moments, depths)
      : 0.0;
  final scale =
      q.scale *
      projection.unitX *
      (1 + grown * (tunnelTakeoverScale(projection, placed.moment) - 1));
  // The hand-over goes by distance alone, so it is the same on any screen.
  final card = placed.moment.isQuiet ? 0.0 : tunnelCardNearness(q.scale);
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
  final middle = Offset(
    projection.centerX,
    (projection.size.height + (tunnelTopBand - tunnelBottomBand) * share) / 2,
  );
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
