import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/utils/disabled_overlay.dart';
import 'package:material_ui/material_ui.dart';

const _kDefaultBorderAlpha = 0.12;

/// The hairline every design-system field frame draws: the error ink on an
/// error, the accent while focused, the medium ink under a pointer, and a
/// faint high-emphasis ink at rest. Shared by [DesignSystemTextInput] and
/// the multi-line fields that draw their own frame, so a sheet's fields
/// can never disagree about what focus looks like.
Color designSystemFieldBorderColor(
  DsTokens tokens, {
  bool focused = false,
  bool hovered = false,
  bool error = false,
}) {
  if (error) return tokens.colors.alert.error.defaultColor;
  if (focused) return tokens.colors.interactive.enabled;
  if (hovered) return tokens.colors.text.mediumEmphasis;
  return tokens.colors.text.highEmphasis.withValues(
    alpha: _kDefaultBorderAlpha,
  );
}

enum DesignSystemTextInputSize {
  small,
  medium,
}

/// Rounded fields for forms; pill fields for conversation composition.
enum DesignSystemTextInputShape { rounded, pill }

/// The design-system's single-line text field — a token-styled input with
/// label, helper/error text, and optional leading/trailing icons.
///
/// Sized by [DesignSystemTextInputSize] (small/medium). Drives an external
/// [controller] or owns an internal one, reports edits via [onChanged]/
/// [onSubmitted], and tracks focus/hover styling. Supports [obscureText],
/// [autofocus], [keyboardType], [autofillHints], [textCapitalization], a tappable
/// [trailingIcon] via [onTrailingIconTap] (which requires
/// [trailingIconTooltip]), and an [errorText] that switches the field to its
/// error state. [enabled] toggles interactivity.
class DesignSystemTextInput extends StatefulWidget {
  const new({
    this.controller,
    this.focusNode,
    this.size = DesignSystemTextInputSize.medium,
    this.shape = DesignSystemTextInputShape.rounded,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.leadingIcon,
    this.trailingIcon,
    this.emphasizeTrailingIcon = false,
    this.trailingIconBusy = false,
    this.trailingIconBusyLabel,
    this.onTrailingIconTap,
    this.trailingIconTooltip,
    this.trailingIconKey,
    this.enabled = true,
    this.readOnly = false,
    this.filled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.semanticsLabel,
    this.multiline = false,
    super.key,
  }) : assert(
         onTrailingIconTap == null || trailingIcon != null,
         'A trailing icon action requires a trailingIcon.',
       ),
       assert(
         onTrailingIconTap == null || trailingIconTooltip != null,
         'A trailing icon action requires a trailingIconTooltip.',
       );

  final TextEditingController? controller;

  /// Lets the owner move the focus here; without one the field has its own.
  /// Fixed for the field's life.
  final FocusNode? focusNode;
  final DesignSystemTextInputSize size;
  final DesignSystemTextInputShape shape;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  /// Filled action treatment for a composer ready to send: round in a pill
  /// composer; in a rounded field, a rounded square seated inside it, inset
  /// from its border and concentric with its corners.
  final bool emphasizeTrailingIcon;

  /// The trailing action is running: a spinner takes the glyph's place in
  /// the same slot, and the action is inert until it finishes.
  final bool trailingIconBusy;

  /// What a screen reader announces while [trailingIconBusy]: the action it
  /// replaced is gone from the traversal, so the progress says itself.
  final String? trailingIconBusyLabel;
  final VoidCallback? onTrailingIconTap;

  /// Accessible name and tooltip for the actionable [trailingIcon].
  ///
  /// Required when [onTrailingIconTap] is supplied so icon-only actions never
  /// fall back to an icon glyph name in a screen reader.
  final String? trailingIconTooltip;

  /// Optional key on the actionable [trailingIcon] button so feature tests
  /// can target the affordance directly.
  final Key? trailingIconKey;
  final bool enabled;

  /// Renders the field as a display value rather than an editable input.
  /// The chrome is identical to the editable state — same label, fill and
  /// outline — so the field keeps one grammar; only the value drops to
  /// medium emphasis, the cursor disappears, and focus/hover states stay
  /// quiet. Unlike `enabled: false` the field is not dimmed and an
  /// actionable [trailingIcon] stays live — the slot for the affordance
  /// that flips the field back to editable.
  final bool readOnly;
  final bool obscureText;
  final bool autofocus;
  final TextInputType? keyboardType;

  /// What the field asks for, so the system can offer to fill it in — an
  /// email address, a one-time code ([AutofillHints]).
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? semanticsLabel;

  /// Lets the text wrap onto further lines, the field growing from its usual
  /// height — for a list typed in one field, where one line would hide all
  /// but its end.
  final bool multiline;

  /// Whether a rounded field paints its own `background.level01` well. A
  /// field inside a modal sheet passes false: the sheet's raised surface
  /// shows through and the hairline alone carries the frame, so the sheet
  /// is not punched with darker wells. Pill composers always keep their
  /// conversation surface.
  final bool filled;

  @override
  State<DesignSystemTextInput> createState() => _DesignSystemTextInputState();
}

class _DesignSystemTextInputState extends State<DesignSystemTextInput> {
  static const InputBorder _noBorder = InputBorder.none;

  late TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _ownsController = false;
  bool _focused = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChanged);
    _bindController();
  }

  void _bindController() {
    if (widget.controller case final controller?) {
      _controller = controller;
      _ownsController = false;
    } else {
      _controller = TextEditingController();
      _ownsController = true;
    }
  }

  // A reparented element (GlobalKey moves, list reorders) keeps this State
  // but hands it a new widget whose controller may differ — or whose old
  // controller was disposed by its previous owner. Rebind instead of
  // trusting the initState-era reference.
  @override
  void didUpdateWidget(covariant DesignSystemTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previousOwned = _ownsController ? _controller : null;
      _bindController();
      previousOwned?.dispose();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    _focusNode.removeListener(_onFocusChanged);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (widget.enabled) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spec = _TextInputSpec.fromTokens(tokens, widget.size);
    final hasError = widget.errorText != null;
    final borderColor = _resolveBorderColor(tokens, hasError);

    final accessibleFieldLabel = [
      widget.semanticsLabel ?? widget.label ?? widget.hintText,
      if (_hasExtraInfo)
        if (hasError) widget.errorText else widget.helperText,
    ].nonNulls.join(', ');

    final input = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          ExcludeSemantics(
            child: Text(
              widget.label!,
              style: spec.labelStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(height: spec.labelGap),
        ],
        MouseRegion(
          onEnter: widget.enabled && !widget.readOnly
              ? (_) => setState(() => _hovered = true)
              : null,
          onExit: widget.enabled && !widget.readOnly
              ? (_) => setState(() => _hovered = false)
              : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              // Rounded fields use level01; pill composers use the quieter
              // conversation surface. Both keep the typing area visible.
              color: widget.shape == DesignSystemTextInputShape.pill
                  ? tokens.colors.surface.enabled
                  : widget.filled
                  ? tokens.colors.background.level01
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(
                widget.shape == DesignSystemTextInputShape.pill
                    ? tokens.radii.badgesPills
                    : spec.borderRadius,
              ),
              border: Border.all(
                color: borderColor,
                width: _borderWidth,
              ),
            ),
            child: ConstrainedBox(
              // Editable fields keep their fixed height; a read-only display
              // value may wrap rather than clip what it is confirming.
              constraints: widget.readOnly || widget.multiline
                  ? BoxConstraints(minHeight: spec.fieldHeight)
                  : BoxConstraints.tightFor(height: spec.fieldHeight),
              child: Center(
                child: Semantics(
                  label: accessibleFieldLabel,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    enabled: widget.enabled,
                    readOnly: widget.readOnly,
                    showCursor: !widget.readOnly,
                    maxLines:
                        (widget.readOnly || widget.multiline) &&
                            !widget.obscureText
                        ? null
                        : 1,
                    obscureText: widget.obscureText,
                    autofocus: widget.autofocus,
                    keyboardType: widget.keyboardType,
                    autofillHints: widget.autofillHints,
                    textCapitalization: widget.textCapitalization,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    style: widget.readOnly
                        ? spec.textStyle.copyWith(
                            color: tokens.colors.text.mediumEmphasis,
                          )
                        : spec.textStyle,
                    cursorColor: tokens.colors.text.mediumEmphasis,
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      hint: widget.hintText == null
                          ? null
                          : ExcludeSemantics(
                              child: Text(
                                widget.hintText!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: spec.hintStyle,
                              ),
                            ),
                      contentPadding: spec.contentPadding,
                      isDense: true,
                      border: _noBorder,
                      enabledBorder: _noBorder,
                      disabledBorder: _noBorder,
                      focusedBorder: _noBorder,
                      errorBorder: _noBorder,
                      focusedErrorBorder: _noBorder,
                      prefixIcon: widget.leadingIcon != null
                          ? Icon(
                              widget.leadingIcon,
                              size: spec.iconSize,
                              color: tokens.colors.text.mediumEmphasis,
                            )
                          : null,
                      suffixIcon: _buildTrailingIcon(tokens, spec),
                      // A seated action gets a slot as wide as the field is
                      // tall. Left to the decorator, the slot follows the
                      // platform's density: narrower on desktop, where the
                      // action then sat almost on the border beside it.
                      suffixIconConstraints: _seatsAction
                          ? BoxConstraints.tight(
                              Size.square(spec.fieldHeight),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_hasExtraInfo) ...[
          SizedBox(height: spec.extraInfoGap),
          Semantics(
            container: true,
            label: hasError ? widget.errorText : null,
            liveRegion: hasError,
            child: ExcludeSemantics(
              child: Text(
                hasError ? widget.errorText! : widget.helperText!,
                style: hasError ? spec.errorStyle : spec.helperStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ],
    );

    return input.withDisabledOpacity(
      enabled: widget.enabled,
      disabledOpacity: tokens.colors.text.lowEmphasis.a,
    );
  }

  /// The border is painted inside the field, so its width is part of how much
  /// room an action seated in the field has.
  double get _borderWidth => _focused && !widget.readOnly ? 2 : 1;

  /// A rounded field holds its emphasized action inside its border.
  bool get _seatsAction =>
      widget.emphasizeTrailingIcon &&
      widget.shape == DesignSystemTextInputShape.rounded &&
      widget.trailingIcon != null;

  double _actionInset(DsTokens tokens) => _borderWidth + tokens.spacing.step2;

  bool get _hasExtraInfo =>
      widget.helperText != null || widget.errorText != null;

  Widget? _buildTrailingIcon(DsTokens tokens, _TextInputSpec spec) {
    final iconData = widget.trailingIcon;
    if (iconData == null) return null;

    if (widget.trailingIconBusy) {
      // In the action's own slot — a square at the field's end — so
      // progress lands on the centre the action held.
      return SizedBox.square(
        dimension: spec.fieldHeight,
        child: Center(
          // One node carries both the label and the live region, so the
          // label is what gets announced.
          child: Semantics(
            container: true,
            liveRegion: true,
            label: widget.trailingIconBusyLabel,
            child: ExcludeSemantics(
              child: DesignSystemSpinner(size: spec.iconSize),
            ),
          ),
        ),
      );
    }

    final icon = Icon(
      iconData,
      size: spec.iconSize,
      color: widget.emphasizeTrailingIcon
          ? tokens.colors.text.onInteractiveAlert
          : tokens.colors.text.mediumEmphasis,
    );
    final onTap = widget.onTrailingIconTap;
    if (onTap == null) {
      // An icon without a callback is visual context, not a disabled and
      // unexplained button in the screen-reader traversal.
      return ExcludeSemantics(child: icon);
    }

    final label = widget.trailingIconTooltip!;
    return Semantics(
      key: widget.trailingIconKey,
      button: true,
      enabled: widget.enabled,
      label: label,
      onTap: widget.enabled ? onTap : null,
      child: ExcludeSemantics(
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: switch ((widget.emphasizeTrailingIcon, widget.shape)) {
            // A rounded field seats its action a step2 clear of the border's
            // inner edge all round, whichever width the border has (it
            // thickens in focus), its corners the field's less that inset so
            // the gap is the same at the corners too. Centred in its slot, a
            // square of the field's height on every platform: left to fill
            // the slot, the fill would stretch over that border.
            (true, DesignSystemTextInputShape.rounded) => Center(
              widthFactor: 1,
              heightFactor: 1,
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: tokens.colors.interactive.enabled,
                  foregroundColor: tokens.colors.text.onInteractiveAlert,
                  fixedSize: Size.square(
                    spec.fieldHeight - _actionInset(tokens) * 2,
                  ),
                  minimumSize: Size.square(
                    spec.fieldHeight - _actionInset(tokens) * 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      spec.borderRadius - _actionInset(tokens),
                    ),
                  ),
                ),
                padding: EdgeInsets.zero,
                icon: icon,
                onPressed: widget.enabled ? onTap : null,
              ),
            ),
            // A pill composer keeps its round send button.
            (true, DesignSystemTextInputShape.pill) => IconButton(
              style: IconButton.styleFrom(
                backgroundColor: tokens.colors.interactive.enabled,
                foregroundColor: tokens.colors.text.onInteractiveAlert,
              ),
              padding: EdgeInsets.zero,
              icon: icon,
              onPressed: widget.enabled ? onTap : null,
            ),
            (false, _) => IconButton(
              padding: EdgeInsets.zero,
              icon: icon,
              onPressed: widget.enabled ? onTap : null,
            ),
          },
        ),
      ),
    );
  }

  Color _resolveBorderColor(DsTokens tokens, bool hasError) =>
      designSystemFieldBorderColor(
        tokens,
        error: hasError,
        focused: _focused && !widget.readOnly,
        hovered: _hovered && !widget.readOnly,
      );
}

class _TextInputSpec {
  const new({
    required this.fieldHeight,
    required this.borderRadius,
    required this.contentPadding,
    required this.iconSize,
    required this.labelGap,
    required this.extraInfoGap,
    required this.textStyle,
    required this.hintStyle,
    required this.labelStyle,
    required this.helperStyle,
    required this.errorStyle,
  });

  factory fromTokens(
    DsTokens tokens,
    DesignSystemTextInputSize size,
  ) {
    final isSmall = size == DesignSystemTextInputSize.small;

    return _TextInputSpec(
      fieldHeight: isSmall ? tokens.spacing.step8 : tokens.spacing.step9,
      borderRadius: tokens.radii.l,
      contentPadding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step4,
        vertical: tokens.spacing.step2,
      ),
      iconSize: isSmall
          ? tokens.typography.lineHeight.subtitle2
          : tokens.spacing.step6,
      labelGap: tokens.spacing.step2,
      extraInfoGap: tokens.spacing.step2,
      textStyle:
          (isSmall
                  ? tokens.typography.styles.body.bodySmall
                  : tokens.typography.styles.body.bodyMedium)
              .copyWith(color: tokens.colors.text.highEmphasis),
      hintStyle:
          (isSmall
                  ? tokens.typography.styles.body.bodySmall
                  : tokens.typography.styles.body.bodyMedium)
              .copyWith(color: tokens.colors.text.lowEmphasis),
      labelStyle: tokens.typography.styles.subtitle.subtitle2.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
      helperStyle: tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
      errorStyle: tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.alert.error.ink,
      ),
    );
  }

  final double fieldHeight;
  final double borderRadius;
  final EdgeInsets contentPadding;
  final double iconSize;
  final double labelGap;
  final double extraInfoGap;
  final TextStyle textStyle;
  final TextStyle hintStyle;
  final TextStyle labelStyle;
  final TextStyle helperStyle;
  final TextStyle errorStyle;
}
