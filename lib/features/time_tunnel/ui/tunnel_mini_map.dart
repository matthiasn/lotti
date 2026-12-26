import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_route.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_map_tiles.dart';
import 'package:lotti/map/vector_tile.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Where the map stands in the [free] part of the screen: in the corner beside the
/// resting view, or on a phone across the screen below it. Null where the resting
/// view needs all the room, and the map is a stamp among the controls.
Rect? tunnelMapPlace(Rect free, Size screen) {
  final spacing = dsTokensDark.spacing;
  if (free.width >= tunnelWideRest) {
    // Beside the photos that fly past, too.
    final photo = tunnelFlightSlot(screen, tunnelPhotoCardSize, isPhoto: true);
    final width = math.min(
      free.width -
          math.max(tunnelWideRest, photo.centre.dx + photo.width / 2) -
          spacing.step5,
      2 * spacing.step13,
    );
    final height = math.min(free.height, width * 0.85);
    return height < spacing.step12
        ? null
        : Rect.fromLTWH(
            free.right - spacing.step5 - width,
            free.top,
            width,
            height,
          );
  }
  final width = free.width - 2 * spacing.step6;
  final height = spacing.step12 + spacing.step6;
  // Above it a photo and its words still fit; the rows of cards give way.
  return free.height - height - spacing.step5 < 0.9 * width
      ? null
      : Rect.fromLTWH(
          spacing.step6,
          free.bottom - height,
          width,
          height,
        );
}

/// The map where there is no other room, no higher than the bar of controls.
final Size tunnelMapStamp = Size(
  dsTokensDark.spacing.step10,
  dsTokensDark.spacing.step9 + dsTokensDark.spacing.step3,
);

/// Where in the world the flight is: a map that goes out from the place of one
/// memory and in again on the next, with the traveller on the way between them.
///
/// A drag on it moves the tunnel. A screen reader passes it by, but for the
/// attribution: it knows no name of a place to say.
class TunnelMiniMap extends ConsumerStatefulWidget {
  const new({
    required this.route,
    required this.motion,
    required this.size,
    super.key,
  });

  final TunnelRoute route;
  final TunnelMotionController motion;
  final Size size;

  @override
  ConsumerState<TunnelMiniMap> createState() => _TunnelMiniMapState();
}

class _TunnelMiniMapState extends ConsumerState<TunnelMiniMap>
    with SingleTickerProviderStateMixin {
  late final TunnelMapTraveller _traveller;
  late final Ticker _ticker = createTicker(_tick);
  Duration _before = Duration.zero;

  /// At rest nothing else asks again for a tile that failed.
  late final Timer _again;

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _before).inMicroseconds / 1e6;
    _before = elapsed;
    final TunnelMiniMap(:route, :motion) = widget;
    if (!_traveller.follow(route, motion.step, math.min(seconds, 0.05))) {
      _ticker.stop();
    }
    _load();
  }

  void _start() {
    final isOnTheWay = _ticker.isActive;
    if (!isOnTheWay && _traveller.step == widget.motion.step) return;
    if (widget.motion.reduceMotion) return _jump();
    if (isOnTheWay) return;
    _before = Duration.zero;
    _ticker.start();
  }

  void _jump() {
    _ticker.stop();
    _traveller.jumpTo(widget.route, widget.motion.step);
    _load();
  }

  void _load() {
    final TunnelMiniMap(:route, :size) = widget;
    ref.read(tunnelMapTilesProvider).want([
      for (final view in route.viewsAround(_traveller.step, _traveller.pace))
        if (tunnelMapLevel(view, size) case final level?)
          for (final (:tile, turn: _) in tunnelMapTilesIn(view, size, level))
            tile,
    ]);
  }

  @override
  void initState() {
    super.initState();
    _traveller = TunnelMapTraveller(widget.route, widget.motion.step);
    widget.motion.addListener(_start);
    _load();
    _again = Timer.periodic(TunnelMapTiles.patience, (_) => _load());
  }

  @override
  void didUpdateWidget(TunnelMiniMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Other memories at the same steps are no way to fly. An older year that has
    // been read only adds some, and can change how much shows.
    final step = _traveller.step;
    if (oldWidget.route.around(step) != widget.route.around(step)) {
      _jump();
    } else if (oldWidget.route != widget.route ||
        oldWidget.size != widget.size) {
      _load();
    }
  }

  @override
  void dispose() {
    widget.motion.removeListener(_start);
    _again.cancel();
    _ticker.dispose();
    _traveller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tokens = dsTokensDark;
    final spacing = tokens.spacing;
    final isStamp = widget.size == tunnelMapStamp;
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.radii.m),
        child: SizedBox.fromSize(
          size: widget.size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: TunnelMapPainter(
                  route: widget.route,
                  motion: widget.motion,
                  traveller: _traveller,
                  tiles: ref.watch(tunnelMapTilesProvider),
                  outline: ref.watch(worldOutlineProvider).value,
                  textScaler: MediaQuery.textScalerOf(context),
                ),
              ),
              // The server's usage policy asks for it, in sight.
              Align(
                alignment: Alignment.bottomRight,
                child: Semantics(
                  link: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      await launchUrl(
                        Uri.parse('https://www.openstreetmap.org/copyright'),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        spacing.step5,
                        spacing.step5,
                        spacing.step3,
                        spacing.step2,
                      ),
                      child: Text(
                        isStamp ? '© OSM' : '© OpenStreetMap',
                        // As small as it can be read: it says nothing of the
                        // memory.
                        textScaler: const TextScaler.linear(2 / 3),
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The traveller as the map has them: they follow the tunnel as if on a spring,
/// so they set off and arrive softly, and turn without a jerk.
class TunnelMapTraveller extends ChangeNotifier {
  new(TunnelRoute route, this._step) : _from = route.indexAt(_step).round();

  /// How stiff the spring is. In a town they arrive half a second after the
  /// tunnel, as the large card does. A long way takes longer, or the map would
  /// rush through its scales.
  static double _pullOn(double long) => 9 - 4 * tunnelSmoothStep(long / 12);

  double _step;
  double _speed = 0;
  int _from;

  /// Where they are on the track, and how many memories a second pass them.
  double get step => _step;
  double get pace => _speed.abs();

  /// The stop they were at last, however they turn on the way.
  int get from => _from;

  void jumpTo(TunnelRoute route, double step) {
    _step = step;
    _speed = 0;
    _from = route.indexAt(step).round();
    notifyListeners();
  }

  /// Lets [seconds] pass on the way to [target]. Returns whether they are still
  /// on it.
  bool follow(TunnelRoute route, double target, double seconds) {
    final before = route.indexAt(_step);
    // A spring that is damped just enough not to swing, solved exactly, so it
    // does not depend on the frame rate.
    final pull = _pullOn(route.wayAt(before).long);
    final off = _step - target;
    final push = (_speed + pull * off) * seconds;
    final rest = math.exp(-pull * seconds);
    _step = target + (off + push) * rest;
    _speed = (_speed - pull * push) * rest;
    final isOnTheWay = (_step - target).abs() > 1e-4 || pace > 1e-3;
    if (!isOnTheWay) {
      _step = target;
      _speed = 0;
    }
    final now = route.indexAt(_step);
    final passed = now > before ? now.floor() : now.ceil();
    if (now > before ? passed >= before : passed <= before) _from = passed;
    notifyListeners();
    return isOnTheWay;
  }
}

class TunnelMapPainter extends CustomPainter {
  new({
    required this.route,
    required this.motion,
    required this.traveller,
    required this.tiles,
    required this.outline,
    required this.textScaler,
  }) : super(repaint: Listenable.merge([motion, traveller, tiles]));

  final TunnelRoute route;
  final TunnelMotionController motion;
  final TunnelMapTraveller traveller;
  final TunnelMapTiles tiles;

  /// Null until it has been read.
  final WorldOutline? outline;
  final TextScaler textScaler;

  /// The coastlines are true to a few kilometres. Between these shares of the
  /// world, some 100 and 30 km, they fade: closer up they would be wrong.
  static const double _sharpSpan = 100 / 40075;
  static const double _bluntSpan = 30 / 40075;

  /// How many levels closer up a tile still helps out, on the way to a
  /// continent.
  static const int _closerUp = 5;

  static double get _dot => dsTokensDark.spacing.step2 + _line / 2;
  static double get _line => dsTokensDark.spacing.step1;

  @override
  void paint(Canvas canvas, Size size) {
    final view = route.viewAt(traveller.step, traveller.pace);
    final scale = size.shortestSide / view.span;
    canvas.drawRect(Offset.zero & size, Paint()..color = tunnelMapLand);
    _paintWorld(canvas, size, view, scale);
    _paintTiles(canvas, size, view, scale);
    Offset toScreen(Offset at) =>
        size.center(Offset.zero) + (at - view.centre) * scale;
    final isStamp = size.shortestSide <= tunnelMapStamp.shortestSide;
    final marks = [
      // On a stamp they would hide the way between them.
      ..._paintTrails(canvas, toScreen, isStamp ? _dot / 2 : _dot),
      _paintWay(canvas, toScreen),
    ];
    if (!isStamp) _paintNames(canvas, size, view, scale, marks);
  }

  /// Everywhere the memory was that the traveller is at, with a line from each place
  /// to the next. On the way that of the memory behind them fades as the one ahead
  /// comes up. Returns where the places are.
  List<Offset> _paintTrails(
    Canvas canvas,
    Offset Function(Offset at) toScreen,
    double dot,
  ) {
    final color = dsTokensDark.colors.interactive.enabled;
    final here = route.indexAt(traveller.step);
    final marks = <Offset>[];
    for (final i in {here.floor(), here.ceil()}) {
      final stop = route.stops[i];
      final light = TunnelRoute.lightOf(stop, traveller.step, traveller.pace);
      if (stop.trail.length < 2 || light == 0) continue;
      // As one, so that a way gone twice is no brighter.
      final line = Path();
      for (final (before, at) in stop.trail.skip(1).indexed) {
        final from = stop.trail[before];
        final start = toScreen(from);
        final top = toScreen(TunnelRoute.topOf(from, at));
        final end = toScreen(at);
        line
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(top.dx, top.dy, end.dx, end.dy);
      }
      canvas.drawPath(
        line,
        Paint()
          ..color = color.withValues(alpha: 0.7 * light)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = _line,
      );
      for (final at in stop.trail.toSet().map(toScreen)) {
        canvas
          ..drawCircle(
            at,
            dot + _line / 2,
            Paint()..color = tunnelMapLand.withValues(alpha: light),
          )
          ..drawCircle(
            at,
            dot,
            Paint()..color = color.withValues(alpha: light),
          );
        marks.add(at);
      }
    }
    return marks;
  }

  void _paintWorld(Canvas canvas, Size size, TunnelMapView view, double scale) {
    final outline = this.outline;
    final shown = tunnelSmoothStep(
      (view.span - _bluntSpan) / (_sharpSpan - _bluntSpan),
    );
    if (outline == null || shown == 0) return;
    final land = Paint()..color = tunnelMapLand.withValues(alpha: shown);
    final border = Paint()
      ..color = dsTokensDark.colors.decorative.level02.withValues(
        alpha: dsTokensDark.colors.decorative.level02.a * shown,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / scale;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = tunnelMapWater.withValues(alpha: shown),
    );
    final seen = Rect.fromCenter(
      center: view.centre,
      width: size.width / scale,
      height: size.height / scale,
    );
    // Smaller than this on the screen nothing is seen of it.
    final least = 1.5 / scale;
    for (var turn = seen.left.floor(); turn <= seen.right.floor(); turn++) {
      final inView = seen.translate(-turn.toDouble(), 0);
      bool shows(WorldLine line) =>
          line.bounds.longestSide > least && line.bounds.overlaps(inView);
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2)
        ..scale(scale)
        ..translate(turn - view.centre.dx, -view.centre.dy);
      // As one, so that a sea inside of a continent stays water.
      final whole = Path()..fillType = PathFillType.evenOdd;
      for (final line in outline.land.where(shows)) {
        whole.addPath(line.path, Offset.zero);
      }
      canvas.drawPath(whole, land);
      for (final line in outline.borders.where(shows)) {
        canvas.drawPath(line.path, border);
      }
      canvas.restore();
    }
  }

  /// The tiles in view. Where one is missing, the ones further out and closer up
  /// that are still here from the way.
  void _paintTiles(Canvas canvas, Size size, TunnelMapView view, double scale) {
    final level = tunnelMapLevel(view, size);
    if (level == null) return;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    void draw(int level) {
      final side = scale / (1 << level);
      for (final (:tile, :turn) in tunnelMapTilesIn(view, size, level)) {
        final ready = tiles[tile];
        if (ready == null) continue;
        final at =
            (Offset(
                  tile.x + turn * (1 << level).toDouble(),
                  tile.y.toDouble(),
                ) *
                side) -
            view.centre * scale +
            size.center(Offset.zero);
        canvas.drawImageRect(
          ready.image,
          Offset.zero &
              Size(
                ready.image.width.toDouble(),
                ready.image.height.toDouble(),
              ),
          // A hair wider, or the ground shows between two of them.
          (at & Size.square(side)).inflate(0.25),
          paint,
        );
      }
    }

    final isWhole = tunnelMapTilesIn(
      view,
      size,
      level,
    ).every((it) => tiles[it.tile] != null);
    if (!isWhole) {
      // Further out than this it is only a blur.
      for (
        var out = math.max(tunnelMapFurthestLevel, level - 3);
        out < level;
        out++
      ) {
        draw(out);
      }
      for (var near = _closerUp; near > 0; near--) {
        draw(level + near);
      }
    }
    draw(level);
  }

  /// The traveller, and on the way the line they follow: bright where they have
  /// been, faint where they still have to go. Returns where they are.
  Offset _paintWay(Canvas canvas, Offset Function(Offset at) toScreen) {
    const tokens = dsTokensDark;
    final color = tokens.colors.interactive.enabled;
    final light = tokens.colors.text.highEmphasis;
    final stops = route.stops;
    final here = route.indexAt(traveller.step);
    final from = traveller.from.clamp(0, stops.length - 1);
    final to = (here > from ? here.ceil() : here.floor()).clamp(
      0,
      stops.length - 1,
    );
    final start = toScreen(stops[from].at);
    final end = toScreen(stops[to].at);
    final top = toScreen(TunnelRoute.topOf(stops[from].at, stops[to].at));
    final (at: spot, :share, view: _, long: _) = route.wayAt(here);
    final at = toScreen(spot);
    // The way is counted from the newer stop, and they may come from the other.
    final done = from == to
        ? 0.0
        : to > from
        ? share
        : 1 - share;
    final bend = Offset.lerp(start, top, done)!;
    // Also held halfway by a finger they are on the way.
    final flies = math.max(
      tunnelSmoothStep(traveller.pace),
      math.min(
        tunnelSmoothStep(motion.away / 0.5),
        tunnelSmoothStep((here - here.round()).abs() / 0.15),
      ),
    );

    if (start != end && flies > 0) {
      Paint line(double alpha, double width) => Paint()
        ..color = color.withValues(alpha: alpha * flies)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width;
      Path curve(Offset top, Offset end) => Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(top.dx, top.dy, end.dx, end.dy);
      canvas
        ..drawPath(curve(top, end), line(0.4, _line * 0.75))
        ..drawPath(curve(bend, at), line(1, _line * 1.5));
      for (final place in [start, end]) {
        canvas
          ..drawCircle(
            place,
            _dot,
            Paint()..color = tunnelMapLand.withValues(alpha: flies),
          )
          ..drawCircle(place, _dot, line(1, _line));
      }
    }

    // A memory without a place is passed on the way, but nobody rests there.
    final isAt = route
        .litAt(traveller.step, 0)
        .values
        .fold<double>(0, math.max);
    final shown = math.max(flies, isAt);
    final glow = _dot * 3;
    canvas
      ..drawCircle(
        at,
        glow,
        Paint()
          ..shader = ui.Gradient.radial(at, glow, [
            color.withValues(alpha: 0.7 * shown),
            color.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(
        at,
        _dot,
        Paint()..color = light.withValues(alpha: light.a * shown),
      );
    return at;
  }

  /// A few names around the traveller at rest, the largest places first. On the
  /// way there is no time to read them.
  void _paintNames(
    Canvas canvas,
    Size size,
    TunnelMapView view,
    double scale,
    List<Offset> marks,
  ) {
    const tokens = dsTokensDark;
    final spacing = tokens.spacing;
    // While the map still zooms, other names would come and go.
    final long = route.wayAt(route.indexAt(traveller.step)).long;
    final shown =
        tunnelRestShown(motion.away) *
        (1 - tunnelSmoothStep(traveller.pace * long / 0.4));
    final level = tunnelMapLevel(view, size);
    if (shown == 0 || level == null) return;
    final count = 1 << level;
    final names = [
      for (final (:tile, :turn) in tunnelMapTilesIn(view, size, level))
        for (final (:at, :name, :rank)
            in tiles[tile]?.labels ?? const <VectorTileLabel>[])
          (
            at:
                (Offset(tile.x + at.dx + turn * count, tile.y + at.dy) /
                            count.toDouble() -
                        view.centre) *
                    scale +
                size.center(Offset.zero),
            name: name,
            rank: rank,
          ),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    final room = (Offset.zero & size).deflate(spacing.step3);
    final taken = [
      for (final mark in marks)
        Rect.fromCircle(center: mark, radius: spacing.step5),
      // The attribution.
      Rect.fromLTRB(
        size.width - spacing.step11 - spacing.step5,
        size.height - spacing.step5,
        size.width,
        size.height,
      ),
    ];
    final most = taken.length + 6;
    for (final (:at, :name, :rank) in names) {
      if (taken.length >= most) return;
      if (!room.contains(at)) continue;
      final isTown = rank < 4;
      final color = isTown
          ? tokens.colors.text.highEmphasis
          : tokens.colors.text.mediumEmphasis;
      final words = TextPainter(
        text: TextSpan(
          text: name,
          style: tokens.typography.styles.others.caption.copyWith(
            color: color.withValues(alpha: color.a * shown),
            fontWeight: isTown ? tokens.typography.weight.semiBold : null,
          ),
        ),
        textScaler: textScaler,
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromCenter(
        center: at,
        width: words.width,
        height: words.height,
      );
      if (room.expandToInclude(box) == room &&
          !taken.any(box.inflate(spacing.step2).overlaps)) {
        taken.add(box);
        words.paint(canvas, box.topLeft);
      }
      words.dispose();
    }
  }

  @override
  bool shouldRepaint(TunnelMapPainter oldDelegate) =>
      oldDelegate.route != route ||
      oldDelegate.motion != motion ||
      oldDelegate.tiles != tiles ||
      oldDelegate.outline != outline ||
      oldDelegate.textScaler != textScaler;
}
