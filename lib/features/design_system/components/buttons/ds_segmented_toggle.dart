import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One option of a [DsSegmentedToggle].
///
/// Renders [label] as text by default. When [icon] is supplied the segment
/// shows the glyph instead (with [activeIcon] swapped in while selected, and
/// the teal tint carrying the selected state), and [label] becomes the
/// tooltip + accessibility label — e.g. the theming mode switch's sun / auto /
/// moon icons.
class DsSegment<T> {
  const new(this.value, this.label, {this.icon, this.activeIcon});

  final T value;
  final String label;

  /// Optional glyph; when set the segment renders this icon instead of the
  /// text [label]. [label] still drives the tooltip + semantics.
  final IconData? icon;

  /// Optional glyph used while the segment is selected (falls back to [icon]).
  final IconData? activeIcon;
}

/// Pill-shaped segmented control for switching between mutually exclusive
/// views or modes. The selected segment carries a teal-tinted fill and a
/// semibold label, teal in dark mode and dark in light mode; the rest stay
/// quiet medium-emphasis.
///
/// Each segment reserves its selected (bold) width via an invisible ghost, so
/// toggling never changes the control's width — callers may measure it for
/// layout, and the row never jumps when a segment is tapped. Shared by the
/// Daily OS plan view switch and the Time Analysis chart-mode toggle so both
/// speak one visual language.
class DsSegmentedToggle<T> extends StatelessWidget {
  const new({
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expand = false,
    this.touch = false,
    this.quiet = false,
    super.key,
  });

  final List<DsSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// When true, segments share the parent's width equally and the control
  /// fills it (`MainAxisSize.max`), with tighter per-segment padding. Use for
  /// controls with more segments than fit at natural width (e.g. a 7-step
  /// speed picker); the control must be given a bounded width (e.g. inside a
  /// stretch column). Defaults to false — the shrink-wrap behavior the 2–3
  /// mode switches use, where each segment hugs its label.
  final bool expand;

  /// Makes the control as high as a touch target. For one that stands alone
  /// at the edge of a phone's screen, such as the switch between two views.
  final bool touch;

  /// Marks the selected segment in neutral instead of teal: for a filter on a
  /// page whose views are switched by a control like this one.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Container(
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final segment in segments)
            if (expand)
              Expanded(
                child: _DsSegmentItem(
                  label: segment.label,
                  icon: segment.icon,
                  activeIcon: segment.activeIcon,
                  isSelected: segment.value == selected,
                  onTap: () => onChanged(segment.value),
                  dense: true,
                  touch: touch,
                  quiet: quiet,
                ),
              )
            else
              _DsSegmentItem(
                label: segment.label,
                icon: segment.icon,
                activeIcon: segment.activeIcon,
                isSelected: segment.value == selected,
                onTap: () => onChanged(segment.value),
                touch: touch,
                quiet: quiet,
              ),
        ],
      ),
    );
  }
}

class _DsSegmentItem extends StatelessWidget {
  const new({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.quiet,
    this.icon,
    this.activeIcon,
    this.dense = false,
    this.touch = false,
  });

  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  /// Tighter horizontal padding for fill-width (`expand`) toggles, where many
  /// equal-width segments leave little room per label.
  final bool dense;

  /// As high as a touch target, without the frame around it.
  final bool touch;

  /// Neutral instead of teal while selected.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final teal = tokens.colors.interactive.enabled;
    final selectedInk = quiet ? tokens.colors.text.highEmphasis : teal;
    final selectedStyle = tokens.typography.styles.body.bodySmall.copyWith(
      // Teal on its own tint is too faint for small text in light mode.
      color: Theme.of(context).brightness == Brightness.light
          ? tokens.colors.text.highEmphasis
          : selectedInk,
      fontWeight: FontWeight.w600,
    );
    final unselectedStyle = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
      fontWeight: FontWeight.w500,
    );

    final Widget content;
    if (icon != null) {
      // Icon segment: the teal tint + fill carry the selected state and the
      // active glyph swaps in while selected. No ghost is needed — the icon's
      // footprint is identical in both states.
      content = Icon(
        isSelected ? (activeIcon ?? icon!) : icon!,
        size: tokens.spacing.step6,
        color: isSelected ? selectedInk : tokens.colors.text.mediumEmphasis,
      );
    } else {
      final labelStack = Stack(
        alignment: Alignment.center,
        children: [
          // Invisible ghost at the selected weight reserves the width so the
          // control's size never changes with the selection (a bold label is
          // wider) — callers can measure it and the row won't jump on tap.
          // Hidden from semantics so the label isn't read twice.
          ExcludeSemantics(
            child: Opacity(
              opacity: 0,
              child: Text(
                label,
                style: selectedStyle,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
          Text(
            label,
            style: isSelected ? selectedStyle : unselectedStyle,
            maxLines: 1,
            softWrap: false,
          ),
        ],
      );
      // Expanded segments divide the available width equally. Some localized
      // labels are a few pixels wider than their share on a phone; scale those
      // labels down just enough to remain complete instead of clipping their
      // trailing characters. Natural-width toggles keep their normal type size.
      content = dense
          ? FittedBox(fit: BoxFit.scaleDown, child: labelStack)
          : labelStack;
    }

    // Material + InkWell + Semantics (the codebase's button pattern) so each
    // segment is Tab-focusable, Enter/Space-activatable, and announced as a
    // selected/unselected button — GestureDetector alone gave none of that.
    // Icon segments carry no visible text, so the label rides the semantics +
    // a tooltip instead.
    final segment = Semantics(
      button: true,
      selected: isSelected,
      label: icon != null ? label : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            constraints: touch
                ? const BoxConstraints(minHeight: kMinInteractiveDimension)
                : null,
            padding: EdgeInsets.symmetric(
              horizontal: dense ? tokens.spacing.step2 : tokens.spacing.step4,
              vertical: tokens.spacing.step2,
            ),
            decoration: BoxDecoration(
              color: !isSelected
                  ? Colors.transparent
                  : quiet
                  ? tokens.colors.surface.focusPressed
                  : teal.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
            ),
            child: touch
                ? Center(widthFactor: 1, heightFactor: 1, child: content)
                : content,
          ),
        ),
      ),
    );

    return icon != null ? Tooltip(message: label, child: segment) : segment;
  }
}
