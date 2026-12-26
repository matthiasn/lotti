import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_labels.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_anchor.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:lotti/widgets/misc/map_gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Where on a day its reader is. All by the ids of entries.
class DayMapFocus {
  const new({
    this.inView = const {},
    this.isWhole = false,
    this.isHeld = false,
    this.selected,
    this.current,
  });

  /// The entries on the screen, and whether the map shows the whole day all the same.
  final Set<String> inView;
  final bool isWhole;

  /// The map was moved by hand, and stays there.
  final bool isHeld;

  /// The one that was picked. It goes before those in view.
  final String? selected;

  /// The one the day flight is at: the one that was picked, or the first in view.
  final String? current;

  /// The same place in the list, with nothing picked and the map let go unless said.
  DayMapFocus put({String? selected, bool isHeld = false}) => DayMapFocus(
    inView: inView,
    isWhole: isWhole,
    isHeld: isHeld,
    selected: selected,
    current: selected ?? current,
  );
}

/// Where a day's [entries] were made, on a map with the way between them.
///
/// All of them are always on it. It goes to the places of the entries in [focus],
/// which are lit. Where none of them has a place it stays as it is. Without a focus it
/// shows the whole day, with none lit.
class DayMap extends ConsumerStatefulWidget {
  const new({
    required this.entries,
    this.focus = const AlwaysStoppedAnimation(null),
    this.onPick,
    this.onMove,
    this.isInPage = true,
    this.staysWide = false,
    super.key,
  }) : isMini = false;

  /// The day flight: a small map that only follows the entry it is at.
  const new mini({required this.entries, required this.focus, super.key})
    : onPick = null,
      onMove = null,
      isInPage = true,
      staysWide = false,
      isMini = true;

  /// In the order they happened. Those without a place are not on the map.
  final List<DayLogEntry> entries;
  final ValueListenable<DayMapFocus?> focus;

  /// Called with the entry whose dot was tapped. Without it the dots are no buttons.
  final ValueChanged<DayLogEntry>? onPick;

  /// Called whenever the map is moved by hand, which has to come back as
  /// [DayMapFocus.isHeld]. Without it the map cannot be moved.
  final VoidCallback? onMove;

  /// Whether it is in a page that scrolls, see `MapGestureLayer.isInPage`.
  final bool isInPage;

  /// Beside a [DayMap.mini] it keeps its overview for an entry that was picked, and
  /// moves only as far as it must to show it.
  final bool staysWide;
  final bool isMini;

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

  /// Those of the theme it was last shown in.
  MapTiles? _tiles;

  /// At rest nothing else asks again for a tile that failed.
  late final Timer _again;

  /// To choose among the entries of a spot.
  final MenuController _choice = MenuController();
  Set<String> _choices = const {};
  bool _isOnDot = false;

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
    _tiles?.leave(this);
    _ticker.dispose();
    _camera.dispose();
    super.dispose();
  }

  void _resize(Size size) {
    if (size == _size) return;
    final isFirst = _size.isEmpty;
    _size = size;
    _aim();
    // Another shape is no way to go.
    if (isFirst || !_ticker.isActive) _camera.jump();
    _load();
  }

  void _aim() => _camera.aim(
    _stops,
    widget.isMini
        ? DayMapFocus(selected: _lastPlaced(widget.focus.value?.current))
        : widget.focus.value,
    _size,
    staysWide: widget.staysWide,
  );

  /// The entry [id], or the one with a place before it: that is where one still was as
  /// far as anyone knows. Before the first place it is that.
  String? _lastPlaced(String? id) {
    final until = widget.entries.indexWhere((it) => it.id == id);
    return (widget.entries
                .take(until + 1)
                .lastWhereOrNull((it) => it.place != null) ??
            widget.entries.firstWhereOrNull((it) => it.place != null))
        ?.id;
  }

  void _go() {
    if (_size.isEmpty) return;
    _aim();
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

  MapMove _hold(Offset spot) {
    final held = _camera.view;
    return (at, levels) {
      _ticker.stop();
      _camera.hold(held, spot, at, levels, _size);
      _load();
      widget.onMove?.call();
    };
  }

  void _zoomBy(double levels) {
    final centre = _size.center(Offset.zero);
    _hold(centre)(centre, levels);
  }

  /// The entries of the dot at [spot], and of those that touch it.
  List<DayLogEntry> _entriesAt(Offset spot) {
    Offset place(DayMapStop stop) =>
        MapGround.toScreen(stop.at, _size, _camera.view);
    final nearest = _stops.isEmpty
        ? null
        : place(
            minBy(_stops, (stop) => (place(stop) - spot).distanceSquared)!,
          );
    if (nearest == null || (nearest - spot).distance > TapTargets.minimum / 2) {
      return const [];
    }
    final ids = {
      for (final stop in _stops)
        if ((place(stop) - nearest).distance <
            context.designTokens.spacing.step4)
          stop.id,
    };
    return [
      for (final entry in widget.entries)
        if (ids.contains(entry.id)) entry,
    ];
  }

  void _tap(Offset spot) {
    final found = _entriesAt(spot);
    if (found.length == 1) widget.onPick!(found.single);
    if (found.length < 2) return;
    setState(() => _choices = {for (final entry in found) entry.id});
    _choice.open(position: spot);
  }

  void _hover(Offset spot) {
    final isOnDot = _entriesAt(spot).isNotEmpty;
    if (isOnDot != _isOnDot) setState(() => _isOnDot = isOnDot);
  }

  void _load() {
    if (_size.isEmpty || _stops.isEmpty) return;
    final tiles = ref.read(mapTilesProvider(Theme.brightnessOf(context)));
    if (_tiles != tiles) _tiles?.leave(this);
    _tiles = tiles;
    tiles.want({
      // Where it goes to first. On a long way it rushes through its scales, which
      // nobody looks at.
      for (final view in [_camera.target, if (_camera.pace < 2) _camera.view])
        if (mapLevel(view, _size) case final level?)
          for (final (:tile, turn: _) in mapTilesIn(view, _size, level)) tile,
    }, by: this);
  }

  bool get _hasZoomButtons => widget.onMove != null && isDesktop;

  /// What stands on the map, where a name could not be read.
  List<Rect> _covered() {
    final spacing = context.designTokens.spacing;
    final Size(:width, :height) = _size;
    return [
      if (!widget.isMini) ...[
        // The button that hides the map.
        Rect.fromLTRB(0, 0, spacing.step9, spacing.step8),
        // The way back to the whole day.
        Rect.fromLTRB(
          width - spacing.step12 - spacing.step5,
          0,
          width,
          spacing.step8,
        ),
      ],
      if (_hasZoomButtons)
        Rect.fromLTRB(
          width - spacing.step3 - TapTargets.minimum,
          height - spacing.step7 - 2 * TapTargets.minimum,
          width,
          height,
        ),
      // The entry that was picked, where there is no mini map beside it.
      if (widget.onPick != null &&
          !widget.staysWide &&
          widget.focus.value?.selected != null)
        Rect.fromLTRB(
          0,
          height - spacing.step6 - TapTargets.minimum,
          width,
          height,
        ),
    ];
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
            final spacing = context.designTokens.spacing;
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: DayMapPainter(
                    stops: _stops,
                    camera: _camera,
                    covered: _covered(),
                    ground: MapGround(
                      tiles: ref.watch(mapTilesProvider(brightness)),
                      outline: ref.watch(worldOutlineProvider).value,
                      textScaler: MediaQuery.textScalerOf(context),
                      colors: colors,
                    ),
                  ),
                ),
                if (widget.onMove != null)
                  DesignSystemContextMenuAnchor(
                    controller: _choice,
                    fitContent: true,
                    outlined: true,
                    consumeOutsideTap: true,
                    items: [
                      for (final entry in widget.entries.where(
                        (it) => _choices.contains(it.id),
                      ))
                        DesignSystemContextMenuItem(
                          label:
                              '${formatClock(context, entry.at)} · '
                              '${dayLogTitle(context, entry)}',
                          icon: dayLogIcon(entry.kind),
                          isSelected: entry.id == widget.focus.value?.selected,
                          onTap: () => widget.onPick!(entry),
                        ),
                    ],
                    builder: (context, {required toggle, required isOpen}) =>
                        MapGestureLayer(
                          hold: _hold,
                          isInPage: widget.isInPage,
                          onTap: widget.onPick == null ? null : _tap,
                          onHover: widget.onPick == null ? null : _hover,
                          cursor: _isOnDot
                              ? SystemMouseCursors.click
                              : SystemMouseCursors.grab,
                        ),
                  ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: MapCredit(colors: colors, isShort: widget.isMini),
                ),
                if (_hasZoomButtons)
                  Positioned(
                    right: spacing.step3,
                    bottom: spacing.step7,
                    child: MapZoomButtons(onZoom: _zoomBy),
                  ),
                if (!widget.isMini)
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

/// As close as it can be moved by hand, in kilometres: the tiles end at level 14, and
/// closer up they are only a blur.
const double _closest = 0.2;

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
  Offset? _from;

  /// How far the map had to go when the light set off from there.
  double _way = 0;

  MapView get target => _target;
  MapView get view => (centre: _centre, span: math.exp(_zoom));

  /// How fast it goes to the eye: 1 is one doubling, or one width of it, in a second.
  double get pace => _zoomSpeed.abs() / math.ln2 + _speed.distance / view.span;

  /// Where it is on the line from the one place that was lit to the next, while it
  /// goes there with the map.
  Offset? get traveller {
    final from = _from;
    if (from == null) return null;
    final to = _target.centre;
    final done = (1 - (_centre - to).distance / _way).clamp(
      0,
      1,
    );
    final top = topOfWay(from, to);
    return Offset.lerp(
      Offset.lerp(from, top, done.toDouble()),
      Offset.lerp(top, to, done.toDouble()),
      done.toDouble(),
    );
  }

  /// How much the place [at] is lit, 0 to 1.
  double lightOf(Offset at) => _lights[at] ?? 0;

  void aim(
    List<DayMapStop> stops,
    DayMapFocus? focus,
    Size size, {
    bool staysWide = false,
  }) {
    if (stops.isEmpty) return;
    final selected = focus?.selected;
    final isWhole = focus == null || focus.isWhole && selected == null;
    final seen = {
      for (final stop in stops)
        if (selected == null
            ? focus?.inView.contains(stop.id) ?? false
            : selected == stop.id)
          stop.at,
    };
    // Without a place in view it stays as it is.
    if (seen.isEmpty && !isWhole) return;
    final before = _lit;
    final at = traveller ?? before.singleOrNull;
    _lit = seen;
    if (focus?.isHeld ?? false) return;
    _target = selected != null && staysWide
        ? _withPlace(seen.single, size)
        : mapViewOf(isWhole ? [for (final stop in stops) stop.at] : seen, size);
    if (setEquals(before, seen) && _from != null) return;
    final to = seen.singleOrNull;
    _way = (_centre - _target.centre).distance;
    _from = to != null && to == _target.centre && at != to && _way > 0
        ? at
        : null;
  }

  /// What it shows, moved to [place] where that is not well inside of it.
  MapView _withPlace(Offset place, Size size) {
    final shown = Rect.fromCenter(
      center: _target.centre,
      width: _target.span * size.width / size.shortestSide * 0.8,
      height: _target.span * size.height / size.shortestSide * 0.8,
    );
    return shown.contains(place)
        ? _target
        : (centre: place, span: _target.span);
  }

  /// Moves the place that was at [spot] of the [held] view to [at], so many [levels]
  /// closer up, at once.
  void hold(MapView held, Offset spot, Offset at, double levels, Size size) {
    final span = (held.span / math.pow(2, levels)).clamp(
      _closest / kilometresAround(held.centre),
      _widest,
    );
    final middle = size.center(Offset.zero);
    final centre =
        held.centre +
        (spot - middle) * (held.span / size.shortestSide) -
        (at - middle) * (span / size.shortestSide);
    _target = (
      centre: Offset(centre.dx, centre.dy.clamp(0, 1)),
      span: span,
    );
    jump();
  }

  void jump() {
    _centre = _target.centre;
    _zoom = math.log(_target.span);
    _speed = Offset.zero;
    _zoomSpeed = 0;
    _from = null;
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
      _from = null;
    }
    notifyListeners();
    return isOnTheWay;
  }
}

class DayMapPainter extends CustomPainter {
  new({
    required this.stops,
    required this.camera,
    required this.ground,
    this.covered = const [],
  }) : super(repaint: Listenable.merge([camera, ground.tiles]));

  final List<DayMapStop> stops;
  final DayMapCamera camera;
  final MapGround ground;

  /// Kept free of names.
  final List<Rect> covered;

  @override
  void paint(Canvas canvas, Size size) {
    final view = camera.view;
    ground.paint(canvas, size, view);
    Offset toScreen(Offset at) => MapGround.toScreen(at, size, view);

    final taken = [
      ...covered,
      ...ground.paintTrail(canvas, [
        for (final stop in stops) toScreen(stop.at),
      ]),
    ];
    if (camera.traveller case final at?) {
      ground.paintHere(canvas, toScreen(at), 1);
    } else {
      for (final spot in {for (final stop in stops) stop.at}) {
        final light = camera.lightOf(spot);
        if (light > 0) ground.paintHere(canvas, toScreen(spot), light);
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

  @override
  bool shouldRepaint(DayMapPainter oldDelegate) =>
      oldDelegate.stops != stops ||
      !listEquals(oldDelegate.covered, covered) ||
      oldDelegate.ground.tiles != ground.tiles ||
      oldDelegate.ground.outline != ground.outline ||
      oldDelegate.ground.colors != ground.colors ||
      oldDelegate.ground.textScaler != ground.textScaler;
}
