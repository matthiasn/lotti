import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/utils/disabled_overlay.dart';
import 'package:material_ui/material_ui.dart';

/// One reply an agent offers to tap, drawn full width so a stack of them
/// reads as a short menu of answers.
///
/// The [suggested] reply — the one the agent recommends — is framed in the
/// accent; the others have a neutral frame. Hover and press change colours only: the
/// box, its radius and the ink's shape stay the same, so nothing grows or
/// changes corners under the pointer. A long label wraps instead of being cut
/// off. A `null` [onPressed] dims it and makes it inert.
class AgentQuickReplyButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.suggested = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Whether this is the agent's recommended reply.
  final bool suggested;

  @override
  State<AgentQuickReplyButton> createState() => _AgentQuickReplyButtonState();
}

class _AgentQuickReplyButtonState extends State<AgentQuickReplyButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant AgentQuickReplyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A reply that was disabled while hovered or pressed gets no exit event
    // from its inert ink, so it would come back stuck in that look.
    if ((oldWidget.onPressed == null) != (widget.onPressed == null)) {
      _hovered = false;
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final enabled = widget.onPressed != null;
    final interactive = tokens.colors.interactive;

    // Every reply rests on the same surface; the suggested one is told apart
    // by a frame in the accent, so it stands out without a full fill.
    final fill = _pressed
        ? tokens.colors.surface.focusPressed
        : _hovered
        ? tokens.colors.surface.hover
        : tokens.colors.surface.enabled;
    final borderColor = widget.suggested
        ? (_hovered || _pressed ? interactive.hover : interactive.enabled)
        : (_hovered || _pressed
              ? tokens.colors.decorative.level03
              : tokens.colors.decorative.level02);
    final inkColor = tokens.colors.text.highEmphasis;
    final glyphColor = widget.suggested
        ? interactive.enabled
        : tokens.colors.text.lowEmphasis;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radii.l),
      side: BorderSide(color: borderColor),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: widget.onPressed,
          onHover: enabled ? (value) => setState(() => _hovered = value) : null,
          onHighlightChanged: enabled
              ? (value) => setState(() => _pressed = value)
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tokens.spacing.step9),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.step4,
                vertical: tokens.spacing.step3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: tokens.typography.styles.body.bodyMedium.copyWith(
                        color: inkColor,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spacing.step3),
                  Icon(
                    LottiIcons.forward,
                    size: tokens.typography.lineHeight.bodyMedium,
                    color: glyphColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).withDisabledOpacity(
      enabled: enabled,
      disabledOpacity: tokens.colors.text.lowEmphasis.a,
    );
  }
}
