import 'package:lotti/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Animates expand/collapse with synchronized size and opacity transitions.
///
/// Uses [SizeTransition] (clips from bottom, no squishing) combined with
/// [FadeTransition] for a smooth reveal/hide effect. A collapsed child stays
/// mounted with its tickers off, which is how a playing video knows to pause.
class CollapsibleBody extends StatefulWidget {
  const new({
    required this.isCollapsed,
    required this.child,
    super.key,
  });

  final bool isCollapsed;
  final Widget child;

  @override
  State<CollapsibleBody> createState() => _CollapsibleBodyState();
}

class _CollapsibleBodyState extends State<CollapsibleBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppTheme.collapseAnimationDuration,
      vsync: this,
      value: widget.isCollapsed ? 0.0 : 1.0,
    );
    // Symmetric smooth easing in BOTH directions. The old easeOutCubic reverse
    // curve front-loaded the collapse (most of the height vanished in the first
    // frames), so it lurched and felt abrupt next to the eased expand;
    // easeInOutCubic both ways gives the same calm accel/decel opening and
    // closing.
    _sizeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    // Tie content opacity to the box being open in BOTH directions (no separate
    // reverse curve): it fades in only once the box has grown on expand, and
    // fades out before the box shrinks on collapse, so the content never
    // visibly squishes as the height changes.
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(CollapsibleBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCollapsed != oldWidget.isCollapsed) {
      if (widget.isCollapsed) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: _sizeAnimation,
      alignment: AlignmentGeometry.topStart,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: TickerMode(enabled: !widget.isCollapsed, child: widget.child),
      ),
    );
  }
}
