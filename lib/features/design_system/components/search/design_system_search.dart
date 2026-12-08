import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_chip_surface.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

enum DesignSystemSearchSize {
  small,
  medium,
}

/// The design-system's search field — a token-styled input with a leading
/// search glyph and a clear affordance.
///
/// Sized by [DesignSystemSearchSize] (small/medium). Drives an external
/// [controller] (or seeds an internal one from [initialText], not both) and an
/// optional [focusNode]. Reports edits via [onChanged]/[onSubmitted], the search
/// glyph tap via [onSearchPressed], and the clear-button tap via [onClear].
/// [enabled] toggles interactivity; [semanticsLabel] labels the field.
class DesignSystemSearch extends StatefulWidget {
  const new({
    required this.hintText,
    this.size = DesignSystemSearchSize.medium,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.initialText,
    this.enabled = true,
    this.glass = false,
    this.semanticsLabel,
    this.onChanged,
    this.onSubmitted,
    this.onSearchPressed,
    this.onClear,
    super.key,
  }) : assert(
         controller == null || initialText == null,
         'Provide either a controller or an initialText, not both.',
       );

  final String hintText;
  final DesignSystemSearchSize size;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Requests focus on first build. Callers should gate this on a pointer/
  /// wide-window check: on a touch device it raises the keyboard over the
  /// results the field is meant to filter.
  final bool autofocus;
  final String? initialText;
  final bool enabled;

  /// Renders the shell as floating glass — for a field that sits over
  /// scrolling content rather than on a surface: the page is blurred behind
  /// it ([DsGlassChipSurface]), the fill is the see-through
  /// [dsGlassCardFill] and the outline the glass hairline
  /// ([dsGlassChipBorder]).
  final bool glass;
  final String? semanticsLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onSearchPressed;
  final VoidCallback? onClear;

  @override
  State<DesignSystemSearch> createState() => _DesignSystemSearchState();
}

class _DesignSystemSearchState extends State<DesignSystemSearch> {
  static const InputBorder _noBorder = InputBorder.none;
  static const TextHeightBehavior _textHeightBehavior = TextHeightBehavior(
    leadingDistribution: ui.TextLeadingDistribution.even,
  );

  /// Whether the text field has focus. Read for the glass variant's ring: a
  /// translucent field has no fill step to show it, so focus is an accent
  /// edge — the glass round button's `outlineColor` treatment.
  bool _focused = false;

  TextEditingController? _internalController;
  TextEditingController get _controller =>
      widget.controller ??
      (_internalController ??= TextEditingController(text: widget.initialText));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant DesignSystemSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final oldInternalController = _internalController;
      oldWidget.controller?.removeListener(_handleControllerChanged);
      oldInternalController?.removeListener(_handleControllerChanged);
      if (widget.controller == null) {
        _internalController = TextEditingController(text: widget.initialText);
      } else {
        _internalController = null;
        oldInternalController?.dispose();
      }
      _controller.addListener(_handleControllerChanged);
    } else if (widget.controller == null &&
        oldWidget.initialText != widget.initialText) {
      _syncInternalControllerText(widget.initialText ?? '');
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spec = _SearchSpec.fromTokens(tokens, widget.size);
    final textScaler = MediaQuery.textScalerOf(context);
    final hasText = _controller.text.isNotEmpty;
    final baseFontSize = spec.resolvedFontSize;
    final textStyle = spec.textStyle.copyWith(
      color: widget.enabled
          ? tokens.colors.text.highEmphasis
          : tokens.colors.text.lowEmphasis,
      leadingDistribution: ui.TextLeadingDistribution.even,
      textBaseline: TextBaseline.alphabetic,
    );
    final hintStyle = spec.textStyle.copyWith(
      color: tokens.colors.text.lowEmphasis,
      leadingDistribution: ui.TextLeadingDistribution.even,
      textBaseline: TextBaseline.alphabetic,
    );
    final baseTextHeight = spec.resolvedLineHeight;
    final lineHeightMultiplier = baseFontSize == 0
        ? 1.0
        : baseTextHeight / baseFontSize;
    final scaledFontSize = textScaler.scale(baseFontSize);
    final scaledTextHeight = scaledFontSize * lineHeightMultiplier;
    final preservedVerticalSpace =
        spec.minHeight - math.max(spec.iconSize, baseTextHeight);
    final minHeight = math.max(
      spec.minHeight,
      math.max(spec.iconSize, scaledTextHeight) + preservedVerticalSpace,
    );
    final radius = BorderRadius.circular(spec.borderRadius);
    final shell = DecoratedBox(
      key: const Key('design-system-search-shell'),
      decoration: BoxDecoration(
        // An elevation-aware translucent overlay rather than an absolute
        // background level: this keeps the field a touch LIGHTER than whatever
        // surface it sits on in dark mode (instead of a dark sunken hole on an
        // elevated surface), and a subtle inset in light mode.
        color: widget.glass
            ? dsGlassCardFill(tokens)
            : tokens.colors.surface.enabled,
        borderRadius: radius,
        border: widget.glass
            ? _focused
                  ? Border.all(color: tokens.colors.interactive.enabled)
                  : dsGlassChipBorder(tokens)
            : Border.all(color: tokens.colors.decorative.level01),
      ),
      child: Focus(
        // Listens only: the text field stays the focus owner.
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) {
          if (widget.glass && focused != _focused) {
            setState(() => _focused = focused);
          }
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spec.horizontalPadding,
              vertical: spec.verticalPadding,
            ),
            child: Row(
              children: [
                _SearchActionButton(
                  size: spec,
                  enabled: widget.enabled,
                  semanticsLabel: MaterialLocalizations.of(
                    context,
                  ).searchFieldLabel,
                  onPressed: widget.enabled && widget.onSearchPressed != null
                      ? _handleSearchPressed
                      : null,
                ),
                SizedBox(width: spec.gap),
                Expanded(
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (!hasText)
                        IgnorePointer(
                          child: ExcludeSemantics(
                            child: Text(
                              widget.hintText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: hintStyle,
                              textHeightBehavior: _textHeightBehavior,
                            ),
                          ),
                        ),
                      Semantics(
                        container: true,
                        label: widget.semanticsLabel ?? widget.hintText,
                        child: TextSelectionTheme(
                          data: TextSelectionThemeData(
                            cursorColor: tokens.colors.interactive.enabled,
                            selectionColor: tokens.colors.interactive.enabled
                                .withValues(alpha: 0.3),
                            selectionHandleColor:
                                tokens.colors.interactive.enabled,
                          ),
                          child: TextField(
                            controller: _controller,
                            focusNode: widget.focusNode,
                            autofocus: widget.autofocus,
                            enabled: widget.enabled,
                            onChanged: widget.onChanged,
                            onSubmitted: widget.onSubmitted,
                            textInputAction: TextInputAction.search,
                            // Material's default caret and selection are a lilac
                            // that belongs to no token in this system, and it was
                            // the only unowned hue on any surface using this field.
                            cursorColor: tokens.colors.interactive.enabled,
                            cursorHeight: scaledTextHeight,
                            selectionHeightStyle: ui.BoxHeightStyle.tight,
                            strutStyle: StrutStyle.fromTextStyle(
                              textStyle,
                              forceStrutHeight: true,
                            ),
                            style: textStyle,
                            textAlignVertical: const TextAlignVertical(y: -0.3),
                            decoration: const InputDecoration(
                              hint: ExcludeSemantics(
                                child: SizedBox.shrink(),
                              ),
                              border: _noBorder,
                              enabledBorder: _noBorder,
                              disabledBorder: _noBorder,
                              focusedBorder: _noBorder,
                              errorBorder: _noBorder,
                              focusedErrorBorder: _noBorder,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasText) ...[
                  SizedBox(width: spec.gap),
                  _SearchClearButton(
                    size: spec,
                    enabled: widget.enabled,
                    color: tokens.colors.text.highEmphasis,
                    semanticsLabel:
                        context.messages.designSystemSearchClearLabel,
                    onPressed: widget.enabled ? _handleClearPressed : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return widget.glass
        ? DsGlassChipSurface(radius: radius, blurred: true, child: shell)
        : shell;
  }

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleSearchPressed() {
    widget.onSearchPressed?.call(_controller.text);
  }

  void _syncInternalControllerText(String nextText) {
    final controller = _internalController;
    if (controller == null || controller.text == nextText) {
      return;
    }

    controller.value = controller.value.copyWith(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
      composing: TextRange.empty,
    );
  }

  void _handleClearPressed() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }
}

class _SearchActionButton extends StatelessWidget {
  const new({
    required this.size,
    required this.enabled,
    required this.semanticsLabel,
    this.onPressed,
  });

  final _SearchSpec size;
  final bool enabled;
  final String semanticsLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return Semantics(
      button: onPressed == null ? null : true,
      enabled: onPressed == null ? null : enabled,
      label: onPressed == null ? null : semanticsLabel,
      excludeSemantics: onPressed == null,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onPressed,
          radius: size.iconTapRadius,
          child: SizedBox.square(
            dimension: size.iconSize,
            child: Center(
              child: Icon(
                LottiIcons.search,
                size: size.iconSize,
                color: enabled
                    ? tokens.colors.text.mediumEmphasis
                    : tokens.colors.text.lowEmphasis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchClearButton extends StatelessWidget {
  const new({
    required this.size,
    required this.enabled,
    required this.color,
    required this.semanticsLabel,
    this.onPressed,
  });

  final _SearchSpec size;
  final bool enabled;
  final Color color;
  final String semanticsLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onPressed,
          radius: size.clearButtonHeight / 2,
          child: SizedBox(
            width: size.clearButtonWidth,
            height: size.clearButtonHeight,
            child: Center(
              child: Icon(
                LottiIcons.closeCircled,
                size: size.clearIconSize,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchSpec {
  const new({
    required this.minHeight,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.gap,
    required this.borderRadius,
    required this.iconSize,
    required this.iconTapRadius,
    required this.clearButtonWidth,
    required this.clearButtonHeight,
    required this.clearIconSize,
    required this.textStyle,
  });

  factory fromTokens(
    DsTokens tokens,
    DesignSystemSearchSize size,
  ) {
    return switch (size) {
      DesignSystemSearchSize.small => _SearchSpec(
        minHeight: 48,
        horizontalPadding: 12,
        verticalPadding: 4,
        gap: tokens.spacing.step3,
        borderRadius: tokens.radii.l,
        iconSize: 20,
        iconTapRadius: 18,
        clearButtonWidth: 32,
        clearButtonHeight: 36,
        clearIconSize: 20,
        textStyle: tokens.typography.styles.body.bodySmall,
      ),
      DesignSystemSearchSize.medium => _SearchSpec(
        minHeight: 56,
        horizontalPadding: 12,
        verticalPadding: 8,
        gap: tokens.spacing.step3,
        borderRadius: tokens.radii.m,
        iconSize: 24,
        iconTapRadius: 20,
        clearButtonWidth: 32,
        clearButtonHeight: 36,
        clearIconSize: 20,
        textStyle: tokens.typography.styles.body.bodyMedium,
      ),
    };
  }

  final double minHeight;
  final double horizontalPadding;
  final double verticalPadding;
  final double gap;
  final double borderRadius;
  final double iconSize;
  final double iconTapRadius;
  final double clearButtonWidth;
  final double clearButtonHeight;
  final double clearIconSize;
  final TextStyle textStyle;

  double get resolvedFontSize => textStyle.fontSize ?? 0;
  double get resolvedLineHeight =>
      (textStyle.fontSize ?? 0) * (textStyle.height ?? 1);
}
