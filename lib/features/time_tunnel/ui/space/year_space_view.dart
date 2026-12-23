import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_companion.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_world.dart';

/// The year in space, filling its box: a drag up or down travels, a drag
/// across looks around her, and a tap opens a memory or greets her.
class YearSpaceView extends StatefulWidget {
  const new({
    required this.scene,
    required this.memories,
    required this.motion,
    required this.look,
    required this.whenLineFor,
    required this.monthNameFor,
    required this.onOpen,
    this.failed = const SizedBox.shrink(),
    super.key,
  });

  final TunnelScene scene;

  /// The memories of [scene] that get a pane.
  final List<TunnelPlacedMoment> memories;
  final TunnelMotionController motion;
  final CompanionLook look;
  final String Function(TunnelPlacedMoment placed) whenLineFor;
  final String Function(DateTime month) monthNameFor;
  final ValueChanged<TunnelPlacedMoment> onOpen;

  /// Shows where the device cannot draw the world.
  final Widget failed;

  @override
  State<YearSpaceView> createState() => _YearSpaceViewState();
}

class _YearSpaceViewState extends State<YearSpaceView> {
  YearSpaceWorld? _world;
  bool _failed = false;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final world = await YearSpaceWorld.load(
        motion: widget.motion,
        whenLineFor: widget.whenLineFor,
        monthNameFor: widget.monthNameFor,
        look: widget.look,
      );
      if (!mounted) return world.dispose();
      world.show(widget.scene, widget.memories);
      setState(() => _world = world);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(YearSpaceView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) {
      _world?.show(widget.scene, widget.memories);
    }
  }

  @override
  void dispose() {
    _world?.dispose();
    super.dispose();
  }

  void _tap(TapUpDetails details) {
    final touched = _world?.touched(details.localPosition, _size);
    if (touched?.memory case final memory?) {
      widget.onOpen(memory);
    } else if (touched?.her ?? false) {
      _world?.wave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final world = _world;
    if (_failed) return widget.failed;
    if (world == null) return const SizedBox.expand();
    final motion = widget.motion;
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          // The page has a button for the memory at hand.
          excludeFromSemantics: true,
          onTapUp: _tap,
          onVerticalDragStart: (_) => motion.dragStart(),
          onVerticalDragUpdate: (details) => motion.dragBy(details.delta.dy),
          onVerticalDragEnd: (details) =>
              motion.dragEnd(details.velocity.pixelsPerSecond.dy),
          onVerticalDragCancel: () => motion.dragEnd(0),
          onHorizontalDragUpdate: (details) => world.turnBy(details.delta),
          onHorizontalDragEnd: (_) => world.release(),
          onHorizontalDragCancel: world.release,
          child: Stack(
            children: [
              YearSpaceCompanionDrawing(companion: world.companion),
              Positioned.fill(
                child: SceneView(
                  world.scene,
                  warmUp: true,
                  onTick: (_, dt) => world.step(dt, _size),
                  cameraBuilder: (_) => world.camera,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
