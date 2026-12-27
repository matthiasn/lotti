import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/utils/disabled_overlay.dart';
import 'package:lotti/utils/intersperse.dart';
import 'package:material_ui/material_ui.dart';

enum DesignSystemChipVisualState {
  idle,
  hover,
  pressed,
  activated,
}

enum DesignSystemChipSize {
  compact,

  /// Matches `ActiveFilterChip`'s metrics — caption label, pill radius, the
  /// same vertical padding — for a chip that shares a row with removable
  /// filter chips. Without it a batch action rendered at [compact] outranked
  /// the filters it acts on, in both type size and corner shape.
  compactPill,

  /// Caption-sized pill with the same minimum target as a touch chip.
  compactPillTouch,

  /// [compactPillTouch] with a taller visible pill inside the same minimum
  /// target, for chips that wrap onto several rows. A [compactPillTouch]
  /// pill fills less than half its target, so two rows of them stand a
  /// target's slack apart — several times the gap between neighbours — and
  /// the second row reads as a group of its own. Here the pill takes most of
  /// the target: rows laid edge to edge stand a little over a
  /// `spacing.step4` apart, so a `Wrap` with that spacing reads as one even
  /// grid, and what can be tapped is closer to what is drawn.
  pillTouch,

  touch,
}

/// The design-system's interactive chip — a rounded, tappable token with an
/// optional leading glyph and removable affordance.
///
/// Shows [label] with either a [leadingIcon] or an [avatar] (not both), and an
/// optional [trailing] accessory or remove "x" when [showRemove] is set.
/// Tracks hover/pressed/activated visuals from design tokens; [selected] pins
/// the activated (selected) look for two-state filter/toggle chips;
/// [forcedState] pins a [DesignSystemChipVisualState] for widgetbook/tests,
/// and a `null` [onPressed] disables it. Requires a visible [label] or a
/// [semanticsLabel].
class DesignSystemChip extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.avatar,
    this.trailing,
    this.showRemove = false,
    this.selected = false,
    this.outlined = false,
    this.quietSelection = false,
    this.mutedLabel = false,
    this.size = DesignSystemChipSize.compact,
    this.semanticsLabel,
    this.forcedState,
    super.key,
  }) : assert(
         label != '' || semanticsLabel != null,
         'Provide either a visible label or a semanticsLabel.',
       ),
       assert(
         leadingIcon == null || avatar == null,
         'Use either leadingIcon or avatar, not both.',
       );

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final Widget? avatar;

  /// Optional trailing content inside the chip, such as a count or status
  /// pill. The caller owns its semantics; wrap decorative or already-announced
  /// content in [ExcludeSemantics].
  final Widget? trailing;

  final bool showRemove;

  /// When true the chip renders its activated (selected) look — the two-state
  /// filter/toggle behaviour. Dominates hover so a selected chip always reads
  /// as selected; a tap still shows the pressed feedback. [forcedState] still
  /// wins for widgetbook/tests.
  final bool selected;

  /// Quiet filter treatment: an outline at rest, with the same selected fill.
  final bool outlined;

  /// A chosen chip in neutral ink: the pressed-strength neutral fill and the
  /// resting outline, never the accent — for a choice that sits beside the
  /// surface's one accented control and must not compete with it.
  final bool quietSelection;

  /// The label in medium-emphasis ink: for a chip that says nothing is set
  /// ("No due date") among chips that carry a value, so what is set is what
  /// the eye lands on. The chip stays as tappable and as legible as its
  /// neighbours' glyphs and chevrons, which wear the same ink.
  final bool mutedLabel;

  /// Visual/tap-target size. Defaults to the compact chip used in dense filter
  /// rows; `touch` is for primary picker choices inside modal sheets.
  final DesignSystemChipSize size;

  final String? semanticsLabel;
  final DesignSystemChipVisualState? forcedState;

  @override
  State<DesignSystemChip> createState() => _DesignSystemChipState();
}

class _DesignSystemChipState extends State<DesignSystemChip> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  void didUpdateWidget(covariant DesignSystemChip oldWidget) {
    super.didUpdateWidget(oldWidget);

    final interactionModeChanged =
        oldWidget.forcedState != widget.forcedState ||
        (oldWidget.onPressed == null) != (widget.onPressed == null);

    if (interactionModeChanged) {
      _hovered = false;
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final enabled = widget.onPressed != null;
    final visualState = _resolveVisualState();
    final sizeSpec = _ChipSizeSpec.fromTokens(tokens, widget.size);
    final variantSpec = _ChipVariantSpec.fromTokens(
      tokens: tokens,
      visualState: visualState,
      quietSelection: widget.quietSelection,
      mutedLabel: widget.mutedLabel,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(sizeSpec.cornerRadius),
      side: _focused
          // Drawn where it takes no more room than the resting outline.
          ? BorderSide(
              color: tokens.colors.interactive.enabled,
              width: BorderWidths.emphasis,
              strokeAlign: widget.outlined
                  ? BorderSide.strokeAlignCenter
                  : BorderSide.strokeAlignOutside,
            )
          : widget.outlined
          ? BorderSide(
              color: widget.selected && !widget.quietSelection
                  ? tokens.colors.interactive.enabled
                  : tokens.colors.decorative.level01,
            )
          : BorderSide.none,
    );

    final separateTarget =
        widget.size == DesignSystemChipSize.compactPillTouch ||
        widget.size == DesignSystemChipSize.pillTouch;
    final surface = Ink(
      decoration: ShapeDecoration(
        color:
            widget.outlined && visualState == DesignSystemChipVisualState.idle
            ? Colors.transparent
            : variantSpec.backgroundColor,
        shape: shape,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: sizeSpec.horizontalPadding,
          vertical: widget.outlined && !separateTarget
              ? tokens.spacing.step2
              : sizeSpec.verticalPadding,
        ),
        child: DefaultTextStyle.merge(
          style: sizeSpec.labelStyle.copyWith(color: variantSpec.labelColor),
          child: IconTheme.merge(
            data: IconThemeData(
              color: variantSpec.accessoryColor,
              size: sizeSpec.accessoryIconSize,
            ),
            child: Semantics(
              button: true,
              enabled: enabled,
              selected:
                  widget.selected ||
                  widget.forcedState == DesignSystemChipVisualState.activated,
              // The visible words speak for themselves; a caller's own label
              // replaces them. Both at once read every chip out twice.
              label: widget.semanticsLabel,
              excludeSemantics: widget.semanticsLabel != null,
              child: _ChipContent(
                label: widget.label,
                leadingIcon: widget.leadingIcon,
                avatar: widget.avatar,
                trailing: widget.trailing,
                showRemove: widget.showRemove,
                gap: sizeSpec.itemGap,
                accessoryBoxSize: sizeSpec.accessoryBoxSize,
              ),
            ),
          ),
        ),
      ),
    );
    final chip = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(sizeSpec.cornerRadius),
        // The pill itself answers the pointer, and wears a ring for the
        // keyboard. Ink over the target around it would be a blob twice as
        // high as the pill.
        overlayColor: separateTarget
            ? const WidgetStatePropertyAll(Colors.transparent)
            : null,
        onFocusChange: separateTarget && widget.forcedState == null
            ? (value) => setState(() => _focused = value)
            : null,
        onTap: widget.onPressed,
        onHover: widget.forcedState == null && enabled
            ? (value) => setState(() => _hovered = value)
            : null,
        onHighlightChanged: widget.forcedState == null && enabled
            ? (value) => setState(() => _pressed = value)
            : null,
        child: ConstrainedBox(
          constraints: sizeSpec.minHeight == null
              ? const BoxConstraints()
              : BoxConstraints(minHeight: sizeSpec.minHeight!),
          child: separateTarget
              ? Align(widthFactor: 1, heightFactor: 1, child: surface)
              : surface,
        ),
      ),
    );

    return chip.withDisabledOpacity(
      enabled: enabled,
      disabledOpacity: tokens.colors.text.lowEmphasis.a,
    );
  }

  DesignSystemChipVisualState _resolveVisualState() {
    if (widget.forcedState != null) {
      return widget.forcedState!;
    }
    if (_pressed) {
      return DesignSystemChipVisualState.pressed;
    }
    if (widget.selected) {
      return DesignSystemChipVisualState.activated;
    }
    if (_hovered) {
      return DesignSystemChipVisualState.hover;
    }
    return DesignSystemChipVisualState.idle;
  }
}

class _ChipContent extends StatelessWidget {
  const new({
    required this.label,
    required this.gap,
    required this.accessoryBoxSize,
    this.leadingIcon,
    this.avatar,
    this.trailing,
    this.showRemove = false,
  });

  final String label;
  final double gap;
  final double accessoryBoxSize;
  final IconData? leadingIcon;
  final Widget? avatar;
  final Widget? trailing;
  final bool showRemove;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];

    if (avatar != null) {
      items.add(
        SizedBox.square(
          dimension: accessoryBoxSize,
          child: ClipOval(child: avatar),
        ),
      );
    } else if (leadingIcon != null) {
      items.add(
        SizedBox.square(
          dimension: accessoryBoxSize,
          child: Center(child: Icon(leadingIcon)),
        ),
      );
    }

    if (label.isNotEmpty) {
      items.add(
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    if (trailing != null) {
      items.add(trailing!);
    }

    if (showRemove) {
      items.add(
        SizedBox.square(
          dimension: accessoryBoxSize,
          child: const Center(
            child: Icon(LottiIcons.closeCircled),
          ),
        ),
      );
    }

    final children = items.isEmpty
        ? const <Widget>[]
        : items.intersperse(SizedBox(width: gap)).toList();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

class _ChipSizeSpec {
  const new({
    required this.labelStyle,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.itemGap,
    required this.cornerRadius,
    required this.accessoryBoxSize,
    required this.accessoryIconSize,
    required this.minHeight,
  });

  factory fromTokens(
    DsTokens tokens,
    DesignSystemChipSize size,
  ) {
    return switch (size) {
      DesignSystemChipSize.compact => _ChipSizeSpec(
        labelStyle: tokens.typography.styles.body.bodySmall,
        horizontalPadding: tokens.spacing.step3,
        verticalPadding: tokens.spacing.step1,
        itemGap: tokens.spacing.step2,
        cornerRadius: tokens.radii.s,
        accessoryBoxSize: tokens.typography.lineHeight.bodySmall,
        accessoryIconSize: tokens.typography.lineHeight.caption,
        minHeight: null,
      ),
      DesignSystemChipSize.compactPill ||
      DesignSystemChipSize.compactPillTouch ||
      DesignSystemChipSize.pillTouch => _ChipSizeSpec(
        labelStyle: tokens.typography.styles.others.caption,
        // The taller pill is as generous at its ends as above and below.
        horizontalPadding: size == DesignSystemChipSize.pillTouch
            ? tokens.spacing.step3
            : tokens.spacing.step2 + tokens.spacing.step1,
        verticalPadding: size == DesignSystemChipSize.pillTouch
            ? tokens.spacing.step3
            : tokens.spacing.step1,
        itemGap: tokens.spacing.step2,
        cornerRadius: tokens.radii.badgesPills,
        accessoryBoxSize: tokens.typography.lineHeight.caption,
        accessoryIconSize: tokens.typography.lineHeight.caption,
        minHeight: size == DesignSystemChipSize.compactPill
            ? null
            : tokens.spacing.step9,
      ),
      DesignSystemChipSize.touch => _ChipSizeSpec(
        labelStyle: tokens.typography.styles.body.bodyMedium,
        horizontalPadding: tokens.spacing.step4,
        verticalPadding: tokens.spacing.step3,
        itemGap: tokens.spacing.step2,
        cornerRadius: tokens.radii.l,
        accessoryBoxSize: tokens.typography.lineHeight.bodyMedium,
        accessoryIconSize: tokens.typography.lineHeight.bodySmall,
        minHeight: tokens.spacing.step9,
      ),
    };
  }

  final TextStyle labelStyle;
  final double horizontalPadding;
  final double verticalPadding;
  final double itemGap;
  final double cornerRadius;
  final double accessoryBoxSize;
  final double accessoryIconSize;
  final double? minHeight;
}

class _ChipVariantSpec {
  const new({
    required this.backgroundColor,
    required this.labelColor,
    required this.accessoryColor,
  });

  factory fromTokens({
    required DsTokens tokens,
    required DesignSystemChipVisualState visualState,
    bool quietSelection = false,
    bool mutedLabel = false,
  }) {
    final backgroundColor = switch (visualState) {
      DesignSystemChipVisualState.idle => tokens.colors.surface.enabled,
      DesignSystemChipVisualState.hover => tokens.colors.surface.hover,
      DesignSystemChipVisualState.pressed => tokens.colors.surface.focusPressed,
      DesignSystemChipVisualState.activated =>
        quietSelection
            ? tokens.colors.surface.focusPressed
            : tokens.colors.surface.active,
    };

    return _ChipVariantSpec(
      backgroundColor: backgroundColor,
      labelColor: mutedLabel
          ? tokens.colors.text.mediumEmphasis
          : tokens.colors.text.highEmphasis,
      accessoryColor: tokens.colors.text.mediumEmphasis,
    );
  }

  final Color backgroundColor;
  final Color labelColor;
  final Color accessoryColor;
}
