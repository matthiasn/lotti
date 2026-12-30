import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A small translucent pill rendered over a cover photo. With [dotColor] it
/// reads as a category tag; with [icon] as something to add; without either,
/// as a neutral info chip (e.g. a status). Shared by the overview cards and
/// the detail hero so overlay chrome stays consistent.
class EventOverlayPill extends StatelessWidget {
  const new({
    required this.label,
    this.dotColor,
    this.icon,
    this.highlighted = false,
    super.key,
  });

  /// The pill's black. White caption text on it keeps 4.5:1 even where the
  /// photo beneath is white.
  static const double fillAlpha = 0.55;

  final String label;
  final Color? dotColor;
  final IconData? icon;

  /// Hovered, pressed or keyboard-focused, on a pill that is a control: it
  /// darkens and takes a white edge.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PhotoScrim.color.withValues(
          alpha: highlighted ? 0.8 : fillAlpha,
        ),
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
      ),
      // Over the pill rather than around it, so it does not move its
      // neighbours.
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
          border: highlighted
              ? Border.all(color: PhotoNeutralGlass.glyph)
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.step3,
            vertical: tokens.spacing.step2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: tokens.spacing.step3,
                  height: tokens.spacing.step3,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: tokens.spacing.step2),
              ],
              if (icon != null) ...[
                Icon(icon, size: IconSizes.xs, color: PhotoNeutralGlass.glyph),
                SizedBox(width: tokens.spacing.step2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: PhotoNeutralGlass.glyph,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
