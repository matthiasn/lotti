import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_route.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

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

  late final MapTiles _tiles = ref.read(mapTilesProvider(Brightness.dark));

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
    _tiles.want([
      for (final view in route.viewsAround(_traveller.step, _traveller.pace))
        if (mapLevel(view, size) case final level?)
          for (final (:tile, turn: _) in mapTilesIn(view, size, level)) tile,
    ], by: this);
  }

  @override
  void initState() {
    super.initState();
    _traveller = TunnelMapTraveller(widget.route, widget.motion.step);
    widget.motion.addListener(_start);
    _load();
    _again = Timer.periodic(MapTiles.patience, (_) => _load());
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
    _tiles.leave(this);
    _ticker.dispose();
    _traveller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(dsTokensDark.radii.m),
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
                  ground: MapGround(
                    tiles: ref.watch(mapTilesProvider(Brightness.dark)),
                    outline: ref.watch(worldOutlineProvider).value,
                    textScaler: MediaQuery.textScalerOf(context),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: MapCredit(isShort: widget.size == tunnelMapStamp),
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
    required this.ground,
  }) : super(repaint: Listenable.merge([motion, traveller, ground.tiles]));

  final TunnelRoute route;
  final TunnelMotionController motion;
  final TunnelMapTraveller traveller;
  final MapGround ground;

  static double get _dot => dsTokensDark.spacing.step2 + _line / 2;
  static double get _line => dsTokensDark.spacing.step1;

  @override
  void paint(Canvas canvas, Size size) {
    final view = route.viewAt(traveller.step, traveller.pace);
    ground.paint(canvas, size, view);
    Offset toScreen(Offset at) => MapGround.toScreen(at, size, view);
    final isStamp = size.shortestSide <= tunnelMapStamp.shortestSide;
    // On the way the trail of the memory behind them fades as the one ahead comes up.
    final here = route.indexAt(traveller.step);
    final taken = [
      for (final i in {here.floor(), here.ceil()})
        if (route.stops[i] case final stop when stop.trail.length > 1)
          if (TunnelRoute.lightOf(stop, traveller.step, traveller.pace)
              case final light when light > 0)
            ...ground.paintTrail(
              canvas,
              stop.trail.map(toScreen).toList(),
              shown: light,
              // On a stamp they would hide the way between them.
              dot: isStamp ? 0.5 : 1,
            ),
      ground.roomOf(_paintWay(canvas, toScreen)),
    ];
    if (isStamp) return;
    // On the way there is no time to read them, and while the map still zooms other
    // names would come and go.
    final long = route.wayAt(here).long;
    ground.paintNames(
      canvas,
      size,
      view,
      taken: taken,
      shown:
          tunnelRestShown(motion.away) *
          (1 - tunnelSmoothStep(traveller.pace * long / 0.4)),
    );
  }

  /// The traveller, and on the way the line they follow: bright where they have
  /// been, faint where they still have to go. Returns where they are.
  Offset _paintWay(Canvas canvas, Offset Function(Offset at) toScreen) {
    const tokens = dsTokensDark;
    final color = tokens.colors.interactive.enabled;
    final stops = route.stops;
    final here = route.indexAt(traveller.step);
    final from = traveller.from.clamp(0, stops.length - 1);
    final to = (here > from ? here.ceil() : here.floor()).clamp(
      0,
      stops.length - 1,
    );
    final start = toScreen(stops[from].at);
    final end = toScreen(stops[to].at);
    final top = toScreen(topOfWay(stops[from].at, stops[to].at));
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
            Paint()..color = mapDark.land.withValues(alpha: flies),
          )
          ..drawCircle(place, _dot, line(1, _line));
      }
    }

    // A memory without a place is passed on the way, but nobody rests there.
    final isAt = route
        .litAt(traveller.step, 0)
        .values
        .fold<double>(0, math.max);
    ground.paintHere(canvas, at, math.max(flies, isAt));
    return at;
  }

  @override
  bool shouldRepaint(TunnelMapPainter oldDelegate) =>
      oldDelegate.route != route ||
      oldDelegate.motion != motion ||
      oldDelegate.ground.tiles != ground.tiles ||
      oldDelegate.ground.outline != ground.outline ||
      oldDelegate.ground.textScaler != ground.textScaler;
}
