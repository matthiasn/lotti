import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The way a map inside a scrolling page is moved, as a layer of [FlutterMap]:
/// a [MapGestureLayer] that belongs to the page, with [MapZoomButtons] while the
/// pointer is on the map.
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
  bool _isPointedAt = false;

  /// Keeps the place at [spot] under wherever that is moved to.
  MapMove _hold(Offset spot) {
    final controller = MapController.of(context);
    final held = controller.camera;
    final place = held.unprojectAtZoom(held.pixelOrigin + spot);
    return (at, levels) {
      final camera = controller.camera;
      final zoom = camera.clampZoom(held.zoom + levels);
      final fromCenter = at - camera.size.center(Offset.zero);
      controller.move(
        camera.unprojectAtZoom(
          camera.projectAtZoom(place, zoom) - fromCenter,
          zoom,
        ),
        zoom,
      );
    };
  }

  void _zoomBy(double levels) {
    final centre = MapController.of(context).camera.size.center(Offset.zero);
    _hold(centre)(centre, levels);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isPointedAt = true),
      onExit: (_) => setState(() => _isPointedAt = false),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MapGestureLayer(hold: _hold),
          if (_isPointedAt)
            Positioned(
              top: 0,
              right: 0,
              child: MapZoomButtons(onZoom: _zoomBy),
            ),
        ],
      ),
    );
  }
}

/// Puts the place that was taken hold of [at] another spot of the map, and the map
/// so many [levels] closer than it was then.
typedef MapMove = void Function(Offset at, double levels);

/// How a map is moved with each kind of pointer, whatever draws it.
///
/// Inside a page that scrolls ([isInPage]) it follows what web pages with an
/// embedded map have taught everyone: scrolling belongs to the page, everything
/// else to the map.
///
/// - **Mouse, and a trackpad's click:** a drag moves the map; the wheel zooms
///   with Cmd or Ctrl held.
/// - **Trackpad:** a pinch zooms at the pointer; two fingers scroll the page.
/// - **Touch:** two fingers move and zoom; one scrolls the page.
///
/// A map with nothing to scroll around it takes the rest too: the wheel zooms by
/// itself, two fingers on a trackpad move the map, and so does one on a screen.
class MapGestureLayer extends StatefulWidget {
  const new({
    required this.hold,
    this.isInPage = true,
    this.onTap,
    this.onOneFinger,
    this.cursor = SystemMouseCursors.grab,
    super.key,
  });

  /// Takes hold of the place at a spot of the map.
  final MapMove Function(Offset spot) hold;
  final bool isInPage;

  /// Where the map was tapped, or clicked: never the end of a move.
  final ValueChanged<Offset>? onTap;

  /// One finger went sideways, which moves neither the map nor the page.
  final VoidCallback? onOneFinger;
  final MouseCursor cursor;

  @override
  State<MapGestureLayer> createState() => _MapGestureLayerState();
}

class _MapGestureLayerState extends State<MapGestureLayer> {
  /// Wheel pixels per zoom level.
  static const double _wheelPixelsPerZoom = 200;

  /// Where the running gesture took hold, how, and with what kind of pointer.
  late Offset _heldAt;
  late MapMove _move;
  PointerDeviceKind? _heldBy;

  void _onScaleStart(ScaleStartDetails details) {
    _heldAt = details.localFocalPoint;
    _move = widget.hold(_heldAt);
    _heldBy = details.kind;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    // One finger is scrolling the page.
    if (widget.isInPage &&
        _heldBy != PointerDeviceKind.mouse &&
        details.pointerCount < 2) {
      if (_heldBy == PointerDeviceKind.touch) widget.onOneFinger?.call();
      return;
    }
    _move(
      // A pinch stays where the pointer is; sliding fingers scroll the page.
      widget.isInPage && _heldBy == PointerDeviceKind.trackpad
          ? _heldAt
          : details.localFocalPoint,
      math.log(details.scale) / math.ln2,
    );
  }

  void _onPointerSignal(PointerSignalEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final isZoom = keyboard.isMetaPressed || keyboard.isControlPressed;
    if (event is! PointerScrollEvent || (widget.isInPage && !isZoom)) return;
    final at = event.localPosition;
    // Claimed, or the page would scroll as well.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => event.kind == PointerDeviceKind.trackpad && !isZoom
          // Where two fingers on a trackpad come as a wheel.
          ? widget.hold(at)(at - event.scrollDelta, 0)
          : widget.hold(at)(at, -event.scrollDelta.dy / _wheelPixelsPerZoom),
    );
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: widget.cursor,
    child: Listener(
      onPointerSignal: _onPointerSignal,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          _MapScaleGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<_MapScaleGestureRecognizer>(
                _MapScaleGestureRecognizer.new,
                (recognizer) => recognizer
                  ..onStart = _onScaleStart
                  ..onUpdate = _onScaleUpdate,
              ),
          if (widget.onTap case final onTap?)
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  TapGestureRecognizer.new,
                  (recognizer) =>
                      recognizer.onTapUp = (details) =>
                          onTap(details.localPosition),
                ),
        },
      ),
    ),
  );
}

/// The ground of what stands on a map, where streets would run through it.
class MapPlate extends StatelessWidget {
  const new({
    required this.child,
    this.radius,
    this.tint,
    super.key,
  });

  final Widget child;

  /// Over its own colour, as while it is pointed at or the current one.
  final Color? tint;

  /// That of a button unless said.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Material(
      color: switch (tint) {
        final tint? => Color.alphaBlend(tint, tokens.colors.background.level02),
        null => tokens.colors.background.level02,
      },
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: tokens.colors.decorative.level02),
        borderRadius: BorderRadius.circular(radius ?? tokens.radii.s),
      ),
      child: child,
    );
  }
}

/// A button on a map, smaller to the eye than to the finger.
class MapPlateButton extends StatefulWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.hasLabel = true,
    super.key,
  });

  final IconData icon;
  final String label;

  /// Without it nothing can be done now.
  final VoidCallback? onPressed;

  /// Whether the [label] is on it, or only told by it.
  final bool hasLabel;

  @override
  State<MapPlateButton> createState() => _MapPlateButtonState();
}

class _MapPlateButtonState extends State<MapPlateButton> {
  /// By the pointer or the keyboard. Seen on the plate, not on all that can be hit.
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final MapPlateButton(:icon, :label, :onPressed, :hasLabel) = widget;
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final color = onPressed == null
        ? tokens.colors.text.lowEmphasis
        : tokens.colors.text.highEmphasis;
    final button = Semantics(
      button: true,
      enabled: onPressed != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          onHover: (it) => setState(() => _isHovered = it),
          onFocusChange: (it) => setState(() => _isFocused = it),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: TapTargets.minimum),
            child: Padding(
              padding: EdgeInsets.all(spacing.step3),
              child: MapPlate(
                tint: _isHovered || _isFocused
                    ? tokens.colors.surface.hover
                    : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.step3,
                    vertical: spacing.step2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: spacing.step2,
                    children: [
                      Icon(
                        icon,
                        size: tokens.typography.lineHeight.caption,
                        color: color,
                      ),
                      if (hasLabel)
                        Text(
                          label,
                          style: tokens.typography.styles.others.caption
                              .copyWith(
                                color: color,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return hasLabel
        ? button
        : Semantics(
            container: true,
            button: true,
            enabled: onPressed != null,
            label: label,
            onTap: onPressed,
            child: ExcludeSemantics(
              child: Tooltip(message: label, child: button),
            ),
          );
  }
}

/// Zooms a map one level closer or further out.
class MapZoomButtons extends StatelessWidget {
  const new({required this.onZoom, super.key});

  final ValueChanged<double> onZoom;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MapPlateButton(
          icon: LottiIcons.add,
          label: context.messages.viewMenuZoomIn,
          hasLabel: false,
          onPressed: () => onZoom(1),
        ),
        MapPlateButton(
          icon: LottiIcons.remove,
          label: context.messages.viewMenuZoomOut,
          hasLabel: false,
          onPressed: () => onZoom(-1),
        ),
      ],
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
