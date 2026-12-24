import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The way a map inside a scrolling page is moved, as a layer of [FlutterMap].
///
/// It follows what web pages with an embedded map have taught everyone:
/// scrolling belongs to the page, everything else to the map.
///
/// - **Mouse, and a trackpad's click:** a drag moves the map; the wheel zooms
///   with Cmd or Ctrl held; `+` and `-` show while the pointer is on the map.
/// - **Trackpad:** a pinch zooms at the pointer; two fingers scroll the page.
/// - **Touch:** two fingers move and zoom; one scrolls the page.
///
/// The map's own flags cannot say this, because they do not tell one kind of
/// pointer from another. A double tap stays with the map itself
/// ([InteractiveFlag.doubleTapZoom]).
class MapGestures extends StatefulWidget {
  const new({super.key});

  @override
  State<MapGestures> createState() => _MapGesturesState();
}

class _MapGesturesState extends State<MapGestures> {
  /// Wheel pixels per zoom level.
  static const double _wheelPixelsPerZoom = 200;

  bool _isPointedAt = false;

  /// Where the running gesture took hold: the place, its spot on the map, the
  /// zoom it had, and what kind of pointer holds it.
  late LatLng _heldPlace;
  late Offset _heldAt;
  late double _heldZoom;
  PointerDeviceKind? _heldBy;

  MapController get _controller => MapController.of(context);

  LatLng _placeAt(Offset position) {
    final camera = _controller.camera;
    return camera.unprojectAtZoom(camera.pixelOrigin + position);
  }

  /// Moves the camera so that [place] is at [position].
  void _put(LatLng place, Offset position, double zoom) {
    final camera = _controller.camera;
    final clamped = camera.clampZoom(zoom);
    final fromCenter = position - camera.size.center(Offset.zero);
    _controller.move(
      camera.unprojectAtZoom(
        camera.projectAtZoom(place, clamped) - fromCenter,
        clamped,
      ),
      clamped,
    );
  }

  void _zoomBy(double levels, {Offset? at}) {
    final camera = _controller.camera;
    final position = at ?? camera.size.center(Offset.zero);
    _put(_placeAt(position), position, camera.zoom + levels);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _heldPlace = _placeAt(details.localFocalPoint);
    _heldAt = details.localFocalPoint;
    _heldZoom = _controller.camera.zoom;
    _heldBy = details.kind;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    // One finger is scrolling the page.
    if (_heldBy != PointerDeviceKind.mouse && details.pointerCount < 2) return;
    _put(
      _heldPlace,
      // A pinch stays where the pointer is; sliding fingers scroll the page.
      _heldBy == PointerDeviceKind.trackpad ? _heldAt : details.localFocalPoint,
      _heldZoom + math.log(details.scale) / math.ln2,
    );
  }

  void _onPointerSignal(PointerSignalEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is! PointerScrollEvent ||
        !(keyboard.isMetaPressed || keyboard.isControlPressed)) {
      return;
    }
    // Claimed, or the page would scroll as well.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _zoomBy(
        -event.scrollDelta.dy / _wheelPixelsPerZoom,
        at: event.localPosition,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;

    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      onEnter: (_) => setState(() => _isPointedAt = true),
      onExit: (_) => setState(() => _isPointedAt = false),
      child: Listener(
        onPointerSignal: _onPointerSignal,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              gestures: {
                _MapScaleGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      _MapScaleGestureRecognizer
                    >(
                      _MapScaleGestureRecognizer.new,
                      (recognizer) => recognizer
                        ..onStart = _onScaleStart
                        ..onUpdate = _onScaleUpdate,
                    ),
              },
            ),
            if (_isPointedAt)
              Positioned(
                top: tokens.spacing.step3,
                right: tokens.spacing.step3,
                child: Material(
                  color: tokens.colors.background.level02,
                  borderRadius: BorderRadius.circular(tokens.radii.s),
                  child: Column(
                    children: [
                      DesignSystemIconAction(
                        icon: LottiIcons.add,
                        tooltip: messages.viewMenuZoomIn,
                        onPressed: () => _zoomBy(1),
                      ),
                      DesignSystemIconAction(
                        icon: LottiIcons.remove,
                        tooltip: messages.viewMenuZoomOut,
                        onPressed: () => _zoomBy(-1),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Takes the map as soon as a second finger lands on it. Waiting for movement
/// would lose every vertical two-finger drag to the page, which needs less of
/// it to start scrolling.
class _MapScaleGestureRecognizer extends ScaleGestureRecognizer {
  @override
  void handleEvent(PointerEvent event) {
    super.handleEvent(event);
    if (event is PointerDownEvent && pointerCount >= 2) {
      resolve(GestureDisposition.accepted);
    }
  }
}
