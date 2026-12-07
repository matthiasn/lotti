import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Lays out [children] in a column and plays a one-time staggered entrance:
/// each child fades in and rises a few pixels, offset from the previous by
/// [interval], so a freshly loaded surface reads as *arriving* rather than
/// hard-appearing.
///
/// The motion runs once on first mount — flutter_animate keeps its controller
/// in element state, so a later rebuild from a background data refresh does not
/// replay it (the page must not re-animate when sync or a DB notification
/// fires). Inter-section spacing should be baked into the children (e.g. a
/// leading [Padding]) so every entry is a real section and the cascade timing
/// stays even.
///
/// A keyed child keeps its state when its position shifts — give a key to
/// every child that can come and go, and to those after it.
///
/// Under reduced motion the children render immediately with no animation.
class StaggeredEntrance extends StatelessWidget {
  const new({
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.interval = const Duration(milliseconds: 70),
    this.duration = const Duration(milliseconds: 360),
    this.rise = 12.0,
    this.initialOpacity = 0,
    super.key,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  /// Delay added per child, so they cascade rather than arrive together.
  final Duration interval;

  /// Duration of each child's fade + rise.
  final Duration duration;

  /// Pixels each child rises into place.
  final double rise;

  /// Starting opacity for each animated child. Keep the default at fully
  /// transparent for normal screen entrances; surfaces that must never read as
  /// empty during their first frame can opt into a visible floor.
  final double initialOpacity;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return Column(
        crossAxisAlignment: crossAxisAlignment,
        children: children,
      );
    }
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        for (var i = 0; i < children.length; i++)
          children[i]
              // Keyed by the child's own key, so a child that appears or
              // leaves ahead of it moves this entrance with its child
              // instead of remounting the child into the next one.
              .animate(key: _entranceKey(children[i]), delay: interval * i)
              .fadeIn(
                begin: initialOpacity,
                duration: duration,
                curve: Curves.easeOutCubic,
              )
              .moveY(
                begin: rise,
                end: 0,
                duration: duration,
                curve: Curves.easeOutCubic,
              ),
      ],
    );
  }

  /// The key of [child]'s entrance: its own key wrapped, so the two never
  /// compare equal and a finder for the child still finds one widget.
  static Key? _entranceKey(Widget child) {
    final key = child.key;
    return key == null ? null : ValueKey<Key>(key);
  }
}
