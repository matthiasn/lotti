import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:lotti/widgets/misc/map_gestures.dart';
import 'package:material_ui/material_ui.dart';

/// A map with a dot on each of [locations] that can be plotted
/// ([GeolocationPlot.isPlottable]), joined in their order, and nothing when none can.
/// One that is known only roughly has a ring around it ([GeolocationPlot.reach]).
///
/// The camera fits the places and follows them when they change; a rebuild with
/// the same places leaves the camera where the user put it.
///
/// The map and the dots are what the app draws itself ([MapGround]), in the colours
/// of the theme.
class MapWidget extends StatefulWidget {
  const new({
    required this.locations,
    super.key,
  });

  final List<Geolocation> locations;

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  /// The zoom for a single place, where there is no spread to fit: from here on the
  /// tiles name the smaller streets.
  static const double _singlePlaceZoom = 14;

  /// The closest a fit goes, for places close together: closer up there is no
  /// name left to tell where it is.
  static const double _maxFitZoom = 15;

  /// The tiles end at level 14: enlarged further than this they are only a blur.
  static const double _maxZoom = 17;

  final MapController mapController = MapController();
  late List<LatLng> _trail = _trailOf(widget.locations);
  late Map<LatLng, double> _reaches = _reachesOf(widget.locations);

  /// How far around its dot a place can be, for those known only roughly.
  static Map<LatLng, double> _reachesOf(List<Geolocation> locations) => {
    for (final location in locations)
      if (location.isPlottable)
        LatLng(location.latitude, location.longitude): ?location.reach,
  };

  /// The northernmost and southernmost spot of the ring around [place].
  static List<LatLng> _endsOf(LatLng place, double reach) => [
    for (final way in [reach, -reach])
      LatLng(
        (place.latitude + way / _metresPerDegree).clamp(-85.0, 85.0),
        place.longitude,
      ),
  ];

  static const double _metresPerDegree = 111200;

  /// What was recorded within some 100 m is one place, as in [placesOnMap].
  static List<LatLng> _trailOf(List<Geolocation> locations) {
    final spotByCell = <(int, int), LatLng>{};
    return [
      for (final location in locations)
        if (location.isPlottable)
          spotByCell.putIfAbsent(
            (
              (location.latitude * 1000).round(),
              (location.longitude * 1000).round(),
            ),
            () => LatLng(location.latitude, location.longitude),
          ),
    ];
  }

  /// Where the line between two places is furthest up: the map has to hold it too.
  static LatLng _topOfLine(LatLng before, LatLng place) {
    const crs = Epsg3857();
    final from = crs.latLngToOffset(before, 0);
    final to = crs.latLngToOffset(place, 0);
    return crs.offsetToLatLng((from + topOfWay(from, to) * 2 + to) / 4, 0);
  }

  // shortcut: places on both sides of the 180th meridian fit the whole world,
  // fit the shorter way round once events happen there.
  CameraFit get _fit {
    final isSinglePlace = _trail.toSet().length == 1;
    final side = context.designTokens.spacing.step9;
    return CameraFit.coordinates(
      coordinates: [
        ..._trail,
        for (final (before, place) in _trail.skip(1).indexed)
          _topOfLine(_trail[before], place),
        // Among several, one known only roughly does not move the others away.
        if (isSinglePlace)
          for (final MapEntry(key: place, value: reach) in _reaches.entries)
            ..._endsOf(place, reach),
      ],
      padding: EdgeInsets.fromLTRB(
        side,
        side,
        // Where a mouse brings up the zoom buttons, no place is under them.
        side + (isDesktop && !isSinglePlace ? TapTargets.minimum : 0),
        side,
      ),
      maxZoom: isSinglePlace ? _singlePlaceZoom : _maxFitZoom,
    );
  }

  @override
  void didUpdateWidget(MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (before, reachesBefore) = (_trail, _reaches);
    _trail = _trailOf(widget.locations);
    _reaches = _reachesOf(widget.locations);
    final places = _trail.toSet();
    // Only the ring of a single place decides what the map shows.
    if (const SetEquality<LatLng>().equals(before.toSet(), places) &&
        (places.length > 1 ||
            const MapEquality<LatLng, double>().equals(
              reachesBefore,
              _reaches,
            ))) {
      return;
    }
    // Without places before, the map mounts now and fits itself.
    if (before.isNotEmpty && _trail.isNotEmpty) mapController.fitCamera(_fit);
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_trail.isEmpty) return const Center();

    final brightness = Theme.brightnessOf(context);
    final colors = MapColors.of(brightness);

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        child: SizedBox(
          height: 300,
          child: FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: _trail.first,
              // For the frame before it fits, which asks for tiles too.
              initialZoom: _singlePlaceZoom,
              initialCameraFit: _fit,
              backgroundColor: colors.land,
              minZoom: 0,
              maxZoom: _maxZoom,
              // The rest is [MapGestures].
              interactionOptions: InteractionOptions(
                flags: InteractiveFlag.doubleTapZoom,
                cursorKeyboardRotationOptions:
                    CursorKeyboardRotationOptions.disabled(),
              ),
            ),
            children: [
              // The tiles of the other theme are other pictures.
              _GroundLayer(
                key: ValueKey(brightness),
                brightness: brightness,
                trail: _trail,
                reaches: [
                  for (final MapEntry(key: place, value: reach)
                      in _reaches.entries)
                    (
                      place,
                      // Towards the equator, where the map never ends.
                      place.latitude > 0
                          ? _endsOf(place, reach).last
                          : _endsOf(place, reach).first,
                    ),
                ],
              ),
              const MapGestures(),
              Align(
                alignment: Alignment.bottomRight,
                child: MapCredit(colors: colors),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The [MapGround] and the trail on it as a layer of [FlutterMap], for what its camera
/// shows.
class _GroundLayer extends ConsumerStatefulWidget {
  const new({
    required this.brightness,
    required this.trail,
    required this.reaches,
    super.key,
  });

  final Brightness brightness;
  final List<LatLng> trail;

  /// The middle of each ring and a spot on it.
  final List<(LatLng, LatLng)> reaches;

  @override
  ConsumerState<_GroundLayer> createState() => _GroundLayerState();
}

class _GroundLayerState extends ConsumerState<_GroundLayer> {
  late final MapTiles _tiles = ref.read(mapTilesProvider(widget.brightness));

  /// At rest nothing else asks again for a tile that failed.
  late final Timer _again;

  @override
  void initState() {
    super.initState();
    _again = Timer.periodic(MapTiles.patience, (_) => _load());
  }

  /// Also when the camera has moved.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void dispose() {
    _again.cancel();
    _tiles.leave(this);
    super.dispose();
  }

  static MapView _viewOf(MapCamera camera) => (
    centre: worldPoint(camera.center.latitude, camera.center.longitude),
    span: camera.size.shortestSide / camera.crs.scale(camera.zoom),
  );

  void _load() {
    final camera = MapCamera.of(context);
    final view = _viewOf(camera);
    final level = mapLevel(view, camera.size);
    _tiles.want([
      if (level != null)
        for (final (:tile, turn: _) in mapTilesIn(view, camera.size, level))
          tile,
    ], by: this);
  }

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return CustomPaint(
      size: camera.size,
      painter: _GroundPainter(
        ground: MapGround(
          tiles: ref.watch(mapTilesProvider(widget.brightness)),
          outline: ref.watch(worldOutlineProvider).value,
          textScaler: MediaQuery.textScalerOf(context),
          colors: MapColors.of(widget.brightness),
        ),
        view: _viewOf(camera),
        trail: widget.trail.map(camera.latLngToScreenOffset).toList(),
        rings: [
          for (final (middle, edge) in widget.reaches)
            Rect.fromCircle(
              center: camera.latLngToScreenOffset(middle),
              radius:
                  (camera.latLngToScreenOffset(middle) -
                          camera.latLngToScreenOffset(edge))
                      .distance,
            ),
        ],
      ),
    );
  }
}

class _GroundPainter extends CustomPainter {
  new({
    required this.ground,
    required this.view,
    required this.trail,
    required this.rings,
  }) : super(repaint: ground.tiles);

  final MapGround ground;
  final MapView view;
  final List<Offset> trail;
  final List<Rect> rings;

  @override
  void paint(Canvas canvas, Size size) {
    ground.paint(canvas, size, view);
    // The world goes on past its edge, and the trail with it.
    final world = size.shortestSide / view.span;
    final room = trail
        .map(ground.roomOf)
        .followedBy(rings)
        .reduce((a, b) => a.expandToInclude(b));
    final last = ((size.width - room.left) / world).floor();
    final first = (-room.right / world).ceil();
    for (var turn = first; turn <= last; turn++) {
      for (final ring in rings) {
        ground.paintReach(
          canvas,
          ring.center.translate(turn * world, 0),
          ring.width / 2,
        );
      }
    }
    final taken = [
      for (var turn = first; turn <= last; turn++)
        ...ground.paintTrail(canvas, [
          for (final at in trail) at.translate(turn * world, 0),
        ]),
    ];
    ground.paintNames(canvas, size, view, taken: taken);
  }

  /// It is only built anew when something of it has changed.
  @override
  bool shouldRepaint(_GroundPainter oldDelegate) => true;
}
