import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:material_ui/material_ui.dart';

/// A slot [height] high and as wide as the bust window, holding [child] in
/// its full head-to-toe frame, centred and overhanging both sides by the
/// difference.
class CompanionSlot extends StatelessWidget {
  const new({required this.height, required this.child, super.key});

  final double height;
  final Widget child;

  /// How far her full frame overhangs each side of a slot [height] high.
  static double overhang(double height) {
    final full = CompanionFraming.full.window;
    final slot = CompanionFraming.bust.window;
    return (full.width - slot.width) / 2 * height / full.height;
  }

  @override
  Widget build(BuildContext context) {
    final frameWidth = height * CompanionFraming.full.aspectRatio;
    return SizedBox(
      width: frameWidth - 2 * overhang(height),
      height: height,
      child: OverflowBox(
        minWidth: frameWidth,
        maxWidth: frameWidth,
        child: child,
      ),
    );
  }
}
