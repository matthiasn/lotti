import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_palette.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How far a tab header's trailing controls reach into the content gutter.
///
/// The bell's 36 px box centres its glyph in the header's
/// [TapTargets.minimum] slot, which leaves 12–15 px of blank target beside it.
/// Bleeding by that much puts the glyph on the gutter the list cards end on
/// instead of a gutter's width further in.
double tabHeaderTrailingBleed(DsTokens tokens) => tokens.spacing.step4;

/// The shared header action button used by tab headers (and their collapsed
/// compact bars): an [IconButton] that carries the design-system "activated"
/// treatment — accent glyph over [DesignSystemListPalette.activatedFill] —
/// while [active] narrows the list.
///
/// One component instead of per-surface copies, so the expanded header and the
/// compact bar can never drift apart in how they announce an active filter.
class TabHeaderIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Whether the control's concern is actively narrowing the list.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final glyph = Icon(
      icon,
      // The control-glyph tier. Both former call sites hardcoded 20, which is
      // off the ramp entirely; `m` is the role these buttons actually play.
      size: IconSizes.m,
      color: active
          ? tokens.colors.interactive.enabled
          : tokens.colors.text.mediumEmphasis,
    );

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: active
          ? IconButton.styleFrom(
              backgroundColor: DesignSystemListPalette.activatedFill(tokens),
            )
          : null,
      icon: glyph,
    );
  }
}

/// The *Filters* pill, for tests and for hosts that focus it.
const Key tabSectionHeaderFiltersKey = ValueKey('tab-section-header-filters');

/// The *Filters* entry every list tab leads its chip lane with, in one shape
/// and size: Tasks draws it beside its due views, the other tabs through
/// [TabSectionHeader]. Selected while any filter narrows the list.
class TabFiltersPill extends StatelessWidget {
  const new({
    required this.active,
    required this.semanticsLabel,
    required this.onTap,
    super.key,
  });

  final bool active;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TabLanePill(
      pillKey: tabSectionHeaderFiltersKey,
      icon: LottiIcons.filter,
      label: context.messages.designSystemTabHeaderFiltersLabel,
      active: active,
      semanticsLabel: semanticsLabel,
      onTap: onTap,
    );
  }
}

/// One pill of a tab header's chip lane, growing with enlarged text.
class TabLanePill extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
    this.active = false,
    this.pillKey,
    super.key,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final bool active;
  final Key? pillKey;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final textScaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: semanticsLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: DsPill(
          key: pillKey,
          variant: DsPillVariant.filled,
          selected: active,
          // Grows the pill and its glyph with enlarged text, which would
          // otherwise fill the shell from edge to edge.
          leading: SizedBox(
            height: textScaler.scale(DsPill.height - 2 * tokens.spacing.step1),
            child: Icon(
              icon,
              // The due pills' glyph size, so the lane has one icon scale.
              size: textScaler.scale(tokens.spacing.step4),
              color: active
                  ? tokens.colors.interactive.enabled
                  : tokens.colors.text.mediumEmphasis,
            ),
          ),
          label: label,
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Compact header used by the Projects, Logbook and Events tabs: a
/// title row (with optional leading and trailing controls), a full-width
/// search row, and [TabFiltersPill] leading the chip lane beneath it.
///
/// The two rows are wrapped in [DetailContentWidth] so they align
/// with the list content below — any full-bleed element (divider, chip row,
/// etc.) is expected to be rendered outside this widget so it can span the
/// full pane width.
class TabSectionHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.query,
    required this.searchHint,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onSearchPressed,
    required this.onFilterPressed,
    required this.filterTooltip,
    this.filtersActive = false,
    this.titleLeading,
    this.titleTrailing,
    this.titleSuffix,
    this.titleAction,
    this.searchFocusNode,
    this.filterChips = const [],
    this.maxWidth = kDetailContentMaxWidth,
    super.key,
  });

  final String title;
  final String query;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final ValueChanged<String> onSearchPressed;
  final VoidCallback onFilterPressed;
  final String filterTooltip;

  /// The control in the title row's square trailing slot — the tab pages
  /// pass the notification bell. The slot keeps its size when empty, so
  /// the title row and the search row still end on one edge.
  final Widget? titleTrailing;
  final Widget? titleLeading;
  final FocusNode? searchFocusNode;

  /// Optional inline suffix rendered after [title].
  final Widget? titleSuffix;

  /// A second control, just before the trailing slot.
  final Widget? titleAction;

  /// The content cap the rows align to; the list below passes the same one.
  final double maxWidth;

  /// Whether any list filter is currently narrowing the results.
  ///
  /// Drives the filter affordance: neutral at rest, accent with a tonal fill
  /// while active — so an invisibly filtered list can't masquerade as the
  /// full feed. Accent is reserved for state, not decoration.
  final bool filtersActive;

  /// Shares the lane with the *Filters* pill, wrapping when it has to: the
  /// chips of what narrows the list.
  final List<Widget> filterChips;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabSectionTitleRow(
          title: title,
          titleLeading: titleLeading,
          titleTrailing: titleTrailing,
          titleSuffix: titleSuffix,
          titleAction: titleAction,
          maxWidth: maxWidth,
        ),
        SizedBox(height: tokens.spacing.step5),
        // The search field keeps the row to itself: nothing in or beside
        // it takes its width. It ends on the edge of the list below; only the
        // title row's glyphs reach past it.
        DetailContentWidth(
          maxWidth: maxWidth,
          child: DesignSystemSearch(
            focusNode: searchFocusNode,
            hintText: searchHint,
            size: DesignSystemSearchSize.small,
            initialText: query,
            onChanged: onSearchChanged,
            onClear: onSearchCleared,
            onSearchPressed: onSearchPressed,
          ),
        ),
        SizedBox(height: tokens.spacing.step3),
        // The filter entry leads the chip lane under the field.
        DetailContentWidth(
          maxWidth: maxWidth,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: tokens.spacing.step3,
              runSpacing: tokens.spacing.step3,
              children: [
                TabFiltersPill(
                  active: filtersActive,
                  semanticsLabel: filterTooltip,
                  onTap: onFilterPressed,
                ),
                ...filterChips,
              ],
            ),
          ),
        ),
        SizedBox(height: tokens.spacing.step3),
      ],
    );
  }
}

/// A tab header's title row: the title (with optional leading control and
/// inline suffix) and the square trailing slot.
///
/// Sits `spacing.step3` (8 px) below the status bar on every width. Phones
/// used to add 20 px here; with the title already centred in a 48 px row
/// that left some 30 px of blank above the glyphs.
class TabSectionTitleRow extends StatelessWidget {
  const new({
    required this.title,
    this.titleLeading,
    this.titleAction,
    this.titleTrailing,
    this.titleSuffix,
    this.maxWidth = kDetailContentMaxWidth,
    super.key,
  });

  final String title;
  final Widget? titleLeading;

  /// A second control, just before the trailing slot — Tasks puts the
  /// search toggle here, beside the bell.
  final Widget? titleAction;

  /// The control in the row's square trailing slot — the tab pages pass the
  /// notification bell. The slot keeps its size when empty.
  final Widget? titleTrailing;

  /// Optional inline suffix rendered after [title] — Tasks names what
  /// narrows its list here ("Tasks · Errands").
  final Widget? titleSuffix;

  /// The content cap the row aligns to.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step3),
      child: DetailContentWidth(
        endBleed: tabHeaderTrailingBleed(tokens),
        maxWidth: maxWidth,
        child: Row(
          children: [
            if (titleLeading != null) ...[
              SizedBox.square(
                dimension: TapTargets.minimum,
                child: Center(child: titleLeading),
              ),
              SizedBox(width: tokens.spacing.step3),
            ],
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.heading.heading3.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                  ),
                  if (titleSuffix != null) ...[
                    SizedBox(width: tokens.spacing.step3),
                    Flexible(child: titleSuffix!),
                  ],
                ],
              ),
            ),
            ?titleAction,
            // Every header row terminates in the SAME square slot, so the
            // trailing controls share one optical right edge instead of
            // ending at whatever inset each control's own padding
            // happens to produce.
            SizedBox.square(
              dimension: TapTargets.minimum,
              child: Center(child: titleTrailing),
            ),
          ],
        ),
      ),
    );
  }
}
