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

/// A map with a pin on each of [locations] that can be plotted
/// ([GeolocationPlot.isPlottable]), and nothing when none can.
///
/// The camera fits the pins and follows them when they change; a rebuild with
/// the same pins leaves the camera where the user put it.
///
/// The map under the pins is the one the app draws itself ([MapGround]), in the
/// colours of the theme.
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
  static const double _markerSize = 64;

  /// The zoom for a single place, where there is no spread to fit.
  static const double _singlePlaceZoom = 13;

  /// The closest a fit goes, for pins a few metres apart: closer up there is no
  /// name left to tell where it is.
  static const double _maxFitZoom = 15;

  /// The tiles end at level 14: enlarged further than this they are only a blur.
  static const double _maxZoom = 17;

  final MapController mapController = MapController();
  late Set<LatLng> _points = _pointsOf(widget.locations);

  /// Entries recorded at the same spot share one pin.
  static Set<LatLng> _pointsOf(List<Geolocation> locations) => {
    for (final location in locations)
      if (location.isPlottable) LatLng(location.latitude, location.longitude),
  };

  // shortcut: pins on both sides of the 180th meridian fit the whole world,
  // fit the shorter way round once events happen there.
  CameraFit get _fit {
    final isSinglePlace = _points.length == 1;
    // Half a pin on every side, plus air: a pin stands on its point.
    final side = _markerSize / 2 + context.designTokens.spacing.step3;
    return CameraFit.coordinates(
      coordinates: _points.toList(),
      padding: EdgeInsets.fromLTRB(
        side,
        side,
        // Where a mouse brings up the zoom buttons, no pin sits under them.
        side + (isDesktop && !isSinglePlace ? TapTargets.minimum : 0),
        side,
      ),
      maxZoom: isSinglePlace ? _singlePlaceZoom : _maxFitZoom,
    );
  }

  @override
  void didUpdateWidget(MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final points = _pointsOf(widget.locations);
    if (const SetEquality<LatLng>().equals(points, _points)) return;
    // Without pins before, the map mounts now and fits itself.
    final isMounted = _points.isNotEmpty;
    _points = points;
    if (isMounted && points.isNotEmpty) mapController.fitCamera(_fit);
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_points.isEmpty) return const Center();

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
              initialCenter: _points.first,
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
                pins: _points,
              ),
              MarkerLayer(
                markers: [
                  for (final point in _points)
                    Marker(
                      width: _markerSize,
                      height: _markerSize,
                      point: point,
                      child: const Image(
                        image: AssetImage(
                          'assets/images/map/728975_location_map_marker_pin_place_icon.png',
                        ),
                      ),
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

/// The [MapGround] as a layer of [FlutterMap], for what its camera shows.
class _GroundLayer extends ConsumerStatefulWidget {
  const new({required this.brightness, required this.pins, super.key});

  final Brightness brightness;

  /// Names keep clear of them.
  final Set<LatLng> pins;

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
        pins: [
          for (final pin in widget.pins)
            Rect.fromCenter(
              center: camera.latLngToScreenOffset(pin),
              width: _MapWidgetState._markerSize,
              height: _MapWidgetState._markerSize,
            ),
        ],
      ),
    );
  }
}

class _GroundPainter extends CustomPainter {
  new({required this.ground, required this.view, required this.pins})
    : super(repaint: ground.tiles);

  final MapGround ground;
  final MapView view;
  final List<Rect> pins;

  @override
  void paint(Canvas canvas, Size size) => ground
    ..paint(canvas, size, view)
    ..paintNames(canvas, size, view, taken: pins);

  /// It is only built anew when something of it has changed.
  @override
  bool shouldRepaint(_GroundPainter oldDelegate) => true;
}
