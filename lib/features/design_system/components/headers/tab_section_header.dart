import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_palette.dart';
import 'package:lotti/features/design_system/components/search/design_system_search.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How far a tab header's trailing controls reach into the content gutter.
///
/// The bell's 36 px box and the funnel's 40 px button centre their glyphs in
/// the header's [TapTargets.minimum] slots, which leaves 12–15 px of blank
/// target beside each glyph. Bleeding by that much puts the glyphs on the
/// gutter the list cards end on instead of a gutter's width further in.
double tabHeaderTrailingBleed(DsTokens tokens) => tokens.spacing.step4;

/// The shared header action button used by tab headers (and their collapsed
/// compact bars): an [IconButton] that carries the design-system "activated"
/// treatment — accent glyph over [DesignSystemListPalette.activatedFill] —
/// while [active] narrows the list.
///
/// One component instead of per-surface copies, so the expanded header and the
/// compact bar can never drift apart in how they announce an active filter.
class TabHeaderIconButton extends StatelessWidget {
  const TabHeaderIconButton({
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

/// Compact header used by the Tasks, Projects, Logbook and Events tabs: a
/// title row (with optional leading and trailing controls), a full-width
/// search row, and a *Filters* chip leading the chip lane beneath it.
///
/// The two rows are wrapped in [DetailContentWidth] so they align
/// with the list content below — any full-bleed element (divider, chip row,
/// etc.) is expected to be rendered outside this widget so it can span the
/// full pane width.
/// The header's *Filters* chip, for tests and for hosts that focus it.
const Key tabSectionHeaderFiltersKey = ValueKey('tab-section-header-filters');

class TabSectionHeader extends StatelessWidget {
  const TabSectionHeader({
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
    this.searchFocusNode,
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

  /// Whether any list filter is currently narrowing the results.
  ///
  /// Drives the filter affordance: neutral at rest, accent with a tonal fill
  /// while active — so an invisibly filtered list can't masquerade as the
  /// full feed. Accent is reserved for state, not decoration.
  final bool filtersActive;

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
        ),
        SizedBox(height: tokens.spacing.step5),
        // The search field keeps the row to itself: nothing in or beside
        // it takes its width.
        DetailContentWidth(
          endBleed: tabHeaderTrailingBleed(tokens),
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
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TabSectionFiltersChip(
              filterTooltip: filterTooltip,
              filtersActive: filtersActive,
              onFilterPressed: onFilterPressed,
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
  const TabSectionTitleRow({
    required this.title,
    this.titleLeading,
    this.titleAction,
    this.titleTrailing,
    this.titleSuffix,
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step3),
      child: DetailContentWidth(
        endBleed: tabHeaderTrailingBleed(tokens),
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

/// The *Filters* chip that leads a tab header's chip lane, selected while
/// any filter narrows the list.
class TabSectionFiltersChip extends StatelessWidget {
  const TabSectionFiltersChip({
    required this.filterTooltip,
    required this.onFilterPressed,
    this.filtersActive = false,
    super.key,
  });

  final String filterTooltip;
  final VoidCallback onFilterPressed;

  /// Whether any list filter is currently narrowing the results: neutral at
  /// rest, accent with a tonal fill while active — so an invisibly filtered
  /// list can't masquerade as the full feed.
  final bool filtersActive;

  @override
  Widget build(BuildContext context) {
    return DesignSystemChip(
      key: tabSectionHeaderFiltersKey,
      label: context.messages.designSystemTabHeaderFiltersLabel,
      semanticsLabel: filterTooltip,
      leadingIcon: LottiIcons.filter,
      selected: filtersActive,
      size: DesignSystemChipSize.compactPill,
      onPressed: onFilterPressed,
    );
  }
}
