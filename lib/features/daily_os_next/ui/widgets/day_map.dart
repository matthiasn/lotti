import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

/// What of a day's list is on the screen: the entries in view, and whether the map
/// shows the whole day all the same.
typedef DayMapFocus = ({Set<String> inView, bool isWhole});

/// Where a day's [entries] were made, on a map with the way between them.
///
/// It goes to the places of the entries in [focus], which are lit. Where none of
/// them has a place it stays as it is. Without a focus it is all of the day.
class DayMap extends ConsumerStatefulWidget {
  const new({
    required this.entries,
    this.focus = const AlwaysStoppedAnimation(null),
    super.key,
  });

  /// In the order they happened. Those without a place are not on the map.
  final List<DayLogEntry> entries;
  final ValueListenable<DayMapFocus?> focus;

  @override
  ConsumerState<DayMap> createState() => _DayMapState();
}

class _DayMapState extends ConsumerState<DayMap>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _before = Duration.zero;
  final DayMapCamera _camera = DayMapCamera();
  Size _size = Size.zero;
  late List<DayMapStop> _stops = dayMapStops(widget.entries);

  /// At rest nothing else asks again for a tile that failed.
  late final Timer _again;

  @override
  void initState() {
    super.initState();
    widget.focus.addListener(_go);
    _again = Timer.periodic(MapTiles.patience, (_) => _load());
  }

  @override
  void didUpdateWidget(DayMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focus != widget.focus) {
      oldWidget.focus.removeListener(_go);
      widget.focus.addListener(_go);
    }
    if (oldWidget.entries != widget.entries) {
      _stops = dayMapStops(widget.entries);
      _go();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tiles of the other theme.
    Theme.brightnessOf(context);
    _load();
  }

  @override
  void dispose() {
    widget.focus.removeListener(_go);
    _again.cancel();
    _ticker.dispose();
    _camera.dispose();
    super.dispose();
  }

  void _resize(Size size) {
    if (size == _size) return;
    final isFirst = _size.isEmpty;
    _size = size;
    _camera.aim(_stops, widget.focus.value, size);
    // Another shape is no way to go.
    if (isFirst || !_ticker.isActive) _camera.jump();
    _load();
  }

  void _go() {
    if (_size.isEmpty) return;
    _camera.aim(_stops, widget.focus.value, _size);
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
      _camera.jump();
      _load();
    } else if (!_ticker.isActive) {
      _before = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _before).inMicroseconds / 1e6;
    _before = elapsed;
    if (!_camera.follow(math.min(seconds, 0.05))) _ticker.stop();
    _load();
  }

  void _load() {
    if (_size.isEmpty || _stops.isEmpty) return;
    ref.read(mapTilesProvider(Theme.brightnessOf(context))).want({
      // Where it goes to first. On a long way it rushes through its scales, which
      // nobody looks at.
      for (final view in [_camera.target, if (_camera.pace < 2) _camera.view])
        if (mapLevel(view, _size) case final level?)
          for (final (:tile, turn: _) in mapTilesIn(view, _size, level)) tile,
    });
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.brightnessOf(context);
    final colors = MapColors.of(brightness);
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.designTokens.radii.m),
        child: LayoutBuilder(
          builder: (context, constraints) {
            _resize(constraints.biggest);
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: DayMapPainter(
                    stops: _stops,
                    camera: _camera,
                    ground: MapGround(
                      tiles: ref.watch(mapTilesProvider(brightness)),
                      outline: ref.watch(worldOutlineProvider).value,
                      textScaler: MediaQuery.textScalerOf(context),
                      colors: colors,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: MapCredit(colors: colors),
                ),
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Tooltip(
                    message: context.messages.journalHideMapHint,
                    excludeFromSemantics: true,
                    child: DesignSystemButton(
                      label: '',
                      semanticsLabel: context.messages.journalHideMapHint,
                      leadingIcon: LottiIcons.hidden,
                      onPressed: () =>
                          ref.read(dayMapShownProvider.notifier).toggle(),
                      variant: DesignSystemButtonVariant.secondary,
                      size: DesignSystemButtonSize.dense,
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Brings a hidden [DayMap] back.
class ShowDayMapButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DesignSystemButton(
    label: context.messages.journalShowMapHint,
    leadingIcon: LottiIcons.map,
    onPressed: () => ref.read(dayMapShownProvider.notifier).toggle(),
    variant: DesignSystemButtonVariant.secondary,
    size: DesignSystemButtonSize.dense,
  );
}

/// An entry with a place, `at` in the units of [worldPoint].
typedef DayMapStop = ({String id, Offset at});

List<DayMapStop> dayMapStops(List<DayLogEntry> entries) {
  final placed = [
    for (final entry in entries)
      if (entry.place case final place?) (id: entry.id, place: place),
  ];
  final spots = placesOnMap([
    for (final (id: _, :place) in placed)
      (latitude: place.latitude, longitude: place.longitude),
  ]);
  return [for (final (i, at) in spots.indexed) (id: placed[i].id, at: at)];
}

/// What a map of this [size] shows to have all the [places] in it, the closer the
/// nearer they are to each other.
MapView mapViewOf(Iterable<Offset> places, Size size) {
  var bounds = places.first & Size.zero;
  for (final place in places) {
    bounds = bounds.expandToInclude(place & Size.zero);
  }
  const margin = 1.5;
  // Closer up than this many kilometres a street alone tells nobody where it is.
  const least = 1.2;
  final shorter = size.shortestSide;
  return (
    centre: bounds.center,
    span: math.min(
      _widest,
      math.max(
        least / kilometresAround(bounds.center),
        margin *
            math.max(
              bounds.width * shorter / size.width,
              bounds.height * shorter / size.height,
            ),
      ),
    ),
  );
}

/// Never quite the whole world, which would show some of it twice.
const double _widest = 0.9;

/// What a [DayMap] shows, on its way to where it should be: as if on a spring, so it
/// sets off and arrives softly and can be sent elsewhere at any time.
class DayMapCamera extends ChangeNotifier {
  static const double _pull = 5;

  /// How much further out than what is left of its way it goes, and how many times
  /// what it shows it moves by in a second: a long way goes out, on and in.
  static const double _lead = 1.3;
  static const double _most = 2.4;

  /// How much faster it gets in a second, or a long way would begin with a jerk.
  static const double _push = 7;

  /// The same for how it zooms: e times as wide, so many times a second.
  static const double _mostZoom = 6;
  static const double _pushZoom = 18;

  MapView _target = (centre: const Offset(0.5, 0.5), span: _widest);
  Offset _centre = const Offset(0.5, 0.5);
  Offset _speed = Offset.zero;
  double _zoom = math.log(_widest);
  double _zoomSpeed = 0;
  Set<Offset> _lit = const {};
  final Map<Offset, double> _lights = {};
  Set<String> inView = const {};

  MapView get target => _target;
  MapView get view => (centre: _centre, span: math.exp(_zoom));

  /// How fast it goes to the eye: 1 is one doubling, or one width of it, in a second.
  double get pace => _zoomSpeed.abs() / math.ln2 + _speed.distance / view.span;

  /// How much the place [at] is lit, 0 to 1.
  double lightOf(Offset at) => _lights[at] ?? 0;

  void aim(List<DayMapStop> stops, DayMapFocus? focus, Size size) {
    if (stops.isEmpty) return;
    final isWhole = focus == null || focus.isWhole;
    var seen = [
      for (final stop in stops)
        if (focus?.inView.contains(stop.id) ?? true) stop,
    ];
    if (seen.isEmpty) {
      // Without a place in view it stays as it is.
      if (!isWhole) return;
      seen = stops;
    }
    inView = {for (final stop in seen) stop.id};
    _lit = {for (final stop in seen) stop.at};
    _target = mapViewOf([
      for (final stop in isWhole ? stops : seen) stop.at,
    ], size);
  }

  void jump() {
    _centre = _target.centre;
    _zoom = math.log(_target.span);
    _speed = Offset.zero;
    _zoomSpeed = 0;
    _lights
      ..clear()
      ..addAll({for (final at in _lit) at: 1});
    notifyListeners();
  }

  /// Lets [seconds] pass. Returns whether it is still on its way.
  bool follow(double seconds) {
    // A spring that is damped just enough not to swing, solved exactly, so it does
    // not depend on the frame rate.
    final rest = math.exp(-_pull * seconds);
    final off = _centre - _target.centre;
    final span = view.span;
    final goal = math.log(
      math.max(_target.span, math.min(_widest, _lead * off.distance)),
    );
    final zoomOff = _zoom - goal;
    final zoomPush = (_zoomSpeed + zoomOff * _pull) * seconds;
    final zoomFastest = math.min(
      _mostZoom,
      _zoomSpeed.abs() + _pushZoom * seconds,
    );
    final zoomed = goal + (zoomOff + zoomPush) * rest - _zoom;
    _zoomSpeed = (_zoomSpeed - zoomPush * _pull) * rest;
    if (zoomed.abs() > zoomFastest * seconds) {
      _zoomSpeed = zoomed.sign * zoomFastest;
      _zoom += _zoomSpeed * seconds;
    } else {
      _zoom += zoomed;
    }

    final fastest =
        span * math.min(_most, _speed.distance / span + _push * seconds);
    final push = (_speed + off * _pull) * seconds;
    var next = _target.centre + (off + push) * rest;
    _speed = (_speed - push * _pull) * rest;
    final moved = next - _centre;
    if (moved.distance > fastest * seconds) {
      _speed = moved * (fastest / moved.distance);
      next = _centre + _speed * seconds;
    }
    _centre = next;

    var isLighting = false;
    for (final at in {..._lights.keys, ..._lit}) {
      final end = _lit.contains(at) ? 1.0 : 0.0;
      final light = end + (lightOf(at) - end) * math.exp(-9 * seconds);
      if ((light - end).abs() > 0.01) {
        isLighting = true;
        _lights[at] = light;
      } else if (end == 0) {
        _lights.remove(at);
      } else {
        _lights[at] = 1;
      }
    }

    final isOnTheWay =
        isLighting ||
        pace > 0.01 ||
        (_centre - _target.centre).distance > _target.span * 1e-3 ||
        (_zoom - math.log(_target.span)).abs() > 1e-3;
    if (!isOnTheWay) {
      _centre = _target.centre;
      _zoom = math.log(_target.span);
      _speed = Offset.zero;
      _zoomSpeed = 0;
    }
    notifyListeners();
    return isOnTheWay;
  }
}

class DayMapPainter extends CustomPainter {
  new({required this.stops, required this.camera, required this.ground})
    : super(repaint: Listenable.merge([camera, ground.tiles]));

  final List<DayMapStop> stops;
  final DayMapCamera camera;
  final MapGround ground;

  @override
  void paint(Canvas canvas, Size size) {
    final MapColors(:tokens, :land) = ground.colors;
    final spacing = tokens.spacing;
    final color = tokens.colors.interactive.enabled;
    final view = camera.view;
    ground.paint(canvas, size, view);
    Offset toScreen(Offset at) => MapGround.toScreen(at, size, view);

    final line = spacing.step1;
    for (final (i, stop) in stops.skip(1).indexed) {
      final before = stops[i];
      if (before.at == stop.at) continue;
      final from = toScreen(before.at);
      final to = toScreen(stop.at);
      final top = toScreen(topOfWay(before.at, stop.at));
      // Bright between two entries that are both in view.
      final light =
          camera.inView.contains(before.id) && camera.inView.contains(stop.id)
          ? math.min(camera.lightOf(before.at), camera.lightOf(stop.at))
          : 0.0;
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(top.dx, top.dy, to.dx, to.dy),
        Paint()
          ..color = color.withValues(alpha: 0.35 + 0.65 * light)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = line * (0.75 + 0.5 * light),
      );
    }

    final counts = <Offset, int>{};
    for (final (id: _, :at) in stops) {
      counts.update(at, (it) => it + 1, ifAbsent: () => 1);
    }
    // The lit ones above the others.
    final spots = counts.keys.toList()
      ..sort((a, b) => camera.lightOf(a).compareTo(camera.lightOf(b)));
    final taken = [
      // The button that hides the map.
      Rect.fromLTRB(0, 0, spacing.step9, spacing.step8),
      // The way back to the whole day.
      Rect.fromLTRB(
        size.width - spacing.step12 - spacing.step5,
        0,
        size.width,
        spacing.step8,
      ),
    ];
    for (final spot in spots) {
      final light = camera.lightOf(spot);
      final at = toScreen(spot);
      final dot = spacing.step2 + light * line;
      canvas
        ..drawCircle(
          at,
          dot * 2.2,
          Paint()..color = color.withValues(alpha: 0.28 * light),
        )
        ..drawCircle(at, dot + line, Paint()..color = land)
        ..drawCircle(
          at,
          dot,
          Paint()
            ..color = Color.lerp(color.withValues(alpha: 0.5), color, light)!,
        );
      taken.add(Rect.fromCircle(center: at, radius: dot * 2.2));
    }
    for (final spot in spots.reversed) {
      if (counts[spot] case final count? when count > 1) {
        _paintCount(canvas, toScreen(spot), count, camera.lightOf(spot), taken);
      }
    }
    ground.paintNames(
      canvas,
      size,
      view,
      taken: taken,
      // While the map still moves, other names would come and go.
      shown: (1 - camera.pace * 2).clamp(0, 1),
    );
  }

  /// How many entries were made at a place, beside its dot, unless that is taken.
  void _paintCount(
    Canvas canvas,
    Offset at,
    int count,
    double light,
    List<Rect> taken,
  ) {
    final MapColors(:tokens, :land) = ground.colors;
    final spacing = tokens.spacing;
    final words = TextPainter(
      text: TextSpan(
        text: '×$count',
        style: tokens.typography.styles.others.caption.copyWith(
          color: Color.lerp(
            tokens.colors.text.mediumEmphasis,
            tokens.colors.text.highEmphasis,
            light,
          ),
          fontWeight: tokens.typography.weight.semiBold,
        ),
      ),
      textScaler: ground.textScaler,
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromLTWH(
      at.dx + spacing.step4,
      at.dy - spacing.step4 - words.height,
      words.width + spacing.step3,
      words.height,
    );
    if (!taken.any(
      (it) => !it.contains(at) && it.overlaps(box),
    )) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(tokens.radii.s)),
        Paint()..color = land.withValues(alpha: 0.8),
      );
      words.paint(canvas, box.topLeft + Offset(spacing.step3 / 2, 0));
      taken.add(box);
    }
    words.dispose();
  }

  @override
  bool shouldRepaint(DayMapPainter oldDelegate) =>
      oldDelegate.stops != stops ||
      oldDelegate.ground.tiles != ground.tiles ||
      oldDelegate.ground.outline != ground.outline ||
      oldDelegate.ground.colors != ground.colors ||
      oldDelegate.ground.textScaler != ground.textScaler;
}
