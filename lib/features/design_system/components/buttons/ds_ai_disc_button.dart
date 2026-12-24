import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Calm, round glyph control for agent surfaces — a query's *Chat* entry, the
/// companion stage's controls and the play control on an agent card's edge
/// wear the same disc, so they read as one set of utilities.
///
/// A [hitSize] target wrapping a ~36px tonal disc. Idle stays a whispered
/// utility (`subtleWash` fill, `metaText` glyph) so the header keeps a single
/// accent — the sparkle badge; [active] earns the accent pair (`accentSoft`
/// fill, `accent` glyph) while the control is doing something. [ring] is
/// painted behind the disc, hugging it — the TTS control's progress arc —
/// and becomes its edge: the disc drops its border, so the two never stack
/// into a bezel.
///
/// The visible button is the disc, not the hit circle — a hover fill over the
/// hit area haloed the disc with a phantom ring — so the disc answers
/// hover/focus/press itself: its border firms a step and the idle glyph
/// brightens.
///
/// Sizes here are fixed control / accessibility dimensions (not layout
/// spacing); layout gaps around the control come from `tokens.spacing`.
class DsAiDiscButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
    this.compact = false,
    this.ring,
    super.key,
  });

  final IconData icon;

  /// Tooltip and screen-reader label; the disc has no visible text.
  final String label;
  final VoidCallback onPressed;

  /// Whether the control is busy on the user's behalf (preparing, playing).
  final bool active;

  /// Draws the disc smaller, for the pill on an agent card's edge. The target
  /// stays [hitSize].
  final bool compact;

  /// Drawn behind the disc, one ring stroke larger on each side.
  final Widget? ring;

  static const double hitSize = TapTargets.compact;
  static const double _discSize = 36;
  static const double _compactDiscSize = 28;
  static const double _glyphSize = 20;

  /// The disc plus one ring stroke each side, so the arc hugs its edge.
  static const double ringSize = _discSize + 2 * BorderWidths.emphasis;
  static const double _compactRingSize =
      _compactDiscSize + 2 * BorderWidths.emphasis;

  @override
  Widget build(BuildContext context) {
    final ai = context.designTokens.colors.aiCard;
    final discSize = compact ? _compactDiscSize : _discSize;
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: DsQuietInk(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          builder: (context, highlighted) => SizedBox(
            width: hitSize,
            height: hitSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (ring case final ring?)
                  SizedBox.square(
                    dimension: compact ? _compactRingSize : ringSize,
                    child: ring,
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: active ? ai.accentSoft : ai.subtleWash,
                    shape: BoxShape.circle,
                    border: ring != null && !highlighted
                        ? null
                        : Border.all(
                            color: active
                                ? (highlighted ? ai.accent : ai.border)
                                : (highlighted ? ai.border : ai.subtleBorder),
                          ),
                  ),
                  child: SizedBox(
                    width: discSize,
                    height: discSize,
                    child: Icon(
                      icon,
                      size: compact ? IconSizes.s : _glyphSize,
                      color: active
                          ? ai.accent
                          : (highlighted ? ai.bodyText : ai.metaText),
                    ),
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
