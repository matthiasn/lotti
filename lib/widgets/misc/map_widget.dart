import 'package:collection/collection.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/map/cached_tile_provider.dart';
import 'package:lotti/themes/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A map with a pin on each of [locations] that can be plotted
/// ([GeolocationPlot.isPlottable]), and nothing when none can.
///
/// The camera fits the pins and follows them when they change; a rebuild with
/// the same pins leaves the camera where the user put it.
///
/// Tiles come from OpenStreetMap's own server, whose usage policy requires the
/// attribution to stay visible on the map. It serves no dark style, so a dark
/// theme recolours the same tiles on the device: no second provider learns
/// where the user was, and a theme change requests nothing.
class MapWidget extends StatefulWidget {
  const new({
    required this.locations,
    this.interactionFlags = InteractiveFlag.all,
    super.key,
  });

  final List<Geolocation> locations;

  /// What gestures move the map ([InteractiveFlag]). A map inside a page the
  /// user scrolls leaves out drag and the wheel, which it would swallow.
  final int interactionFlags;

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  static const double _markerSize = 64;

  /// The zoom for a single place, where there is no spread to fit.
  static const double _singlePlaceZoom = 13;

  /// The closest a fit goes: a street block, for pins a few metres apart.
  static const double _maxFitZoom = 17;

  final MapController mapController = MapController();
  late Set<LatLng> _points = _pointsOf(widget.locations);

  /// Entries recorded at the same spot share one pin.
  static Set<LatLng> _pointsOf(List<Geolocation> locations) => {
    for (final location in locations)
      if (location.isPlottable) LatLng(location.latitude, location.longitude),
  };

  // shortcut: pins on both sides of the 180th meridian fit the whole world,
  // fit the shorter way round once events happen there.
  CameraFit get _fit => CameraFit.coordinates(
    coordinates: _points.toList(),
    // Half a pin on every side, plus air: a pin stands on its point.
    padding: EdgeInsets.all(
      _markerSize / 2 + context.designTokens.spacing.step3,
    ),
    maxZoom: _points.length == 1 ? _singlePlaceZoom : _maxFitZoom,
  );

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

    final tokens = context.designTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        child: SizedBox(
          height: 300,
          child: Listener(
            onPointerSignal: (pointerSignal) {
              if (pointerSignal is PointerScrollEvent &&
                  InteractiveFlag.hasScrollWheelZoom(widget.interactionFlags)) {
                if (pointerSignal.scrollDelta.dy < 0) {
                  mapController.move(
                    mapController.camera.center,
                    mapController.camera.zoom + 1,
                  );
                } else {
                  mapController.move(
                    mapController.camera.center,
                    mapController.camera.zoom - 1,
                  );
                }
              }
            },
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: _points.first,
                initialCameraFit: _fit,
                backgroundColor: tokens.colors.background.level02,
                interactionOptions: InteractionOptions(
                  flags: widget.interactionFlags,
                ),
              ),
              children: [
                TileLayer(
                  tileProvider: CachedTileProvider(
                    headers: {
                      'User-Agent': 'com.matthiasn.lotti',
                    },
                  ),
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.matthiasn.lotti',
                  tileBuilder: isDark ? darkModeTileBuilder : null,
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
                SimpleAttributionLayer.singleLink(
                  text: context.messages.mapAttribution,
                  onTap: () async {
                    await launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                  backgroundColor: tokens.colors.background.level02,
                  foregroundColor: tokens.colors.text.highEmphasis,
                  textStyle: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.highEmphasis,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
