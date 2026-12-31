import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/chips/active_filter_chip.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/headers/tab_section_header.dart';
import 'package:lotti/features/design_system/components/layout/detail_content_width.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_tile.dart';
import 'package:lotti/features/notifications/ui/widgets/notification_bell.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';

/// The Events overview: compact event cards grouped into time sections,
/// searchable and filterable.
///
/// Pure/presentational — it takes already-resolved [sections] and renders the
/// shared tab header (title, search field, *Filters* pill), the removable
/// chips of the active filters, and the cards of each section, in up to three
/// columns where there is room. Header and cards share one content column, so
/// the title, the search field and the first card start on the same edge. A page
/// supplies the data; this widget owns only layout.
class EventsOverviewView extends StatelessWidget {
  const new({
    required this.sections,
    this.cancelled = 0,
    this.compact = true,
    this.onToggleCompact,
    this.query = '',
    this.activeFilters = const [],
    this.onQueryChanged,
    this.onFilterPressed,
    this.onClearFilters,
    this.onOpenEvent,
    this.onCreate,
    this.onLoadMore,
    this.onShowCancelled,
    this.isLoadingMore = false,
    super.key,
  });

  final List<EventSection> sections;

  /// How many cancelled events the list leaves out.
  final int cancelled;

  /// Whether events are compact cards, rather than photo tiles.
  final bool compact;
  final VoidCallback? onToggleCompact;

  /// The search text, seeded into the header's field.
  final String query;

  /// What currently narrows the list, rendered as removable chips.
  final List<EventsActiveFilter> activeFilters;

  /// Called on every edit of the search field, and with `''` when cleared.
  final ValueChanged<String>? onQueryChanged;

  /// Opens the filter. Its pill is selected while [activeFilters] is non-empty.
  final VoidCallback? onFilterPressed;

  /// Drops the query and every filter at once.
  final VoidCallback? onClearFilters;

  final ValueChanged<EventCardData>? onOpenEvent;

  /// Creates an event. Floats as the page's action button, unless the mobile
  /// navigation launcher docks it on its own row.
  final VoidCallback? onCreate;

  /// Called when the user scrolls near the bottom and more pages remain. Null
  /// when the full archive is loaded, which also hides the trailing spinner.
  final VoidCallback? onLoadMore;

  /// Lists the [cancelled] events.
  final VoidCallback? onShowCancelled;

  /// Whether the next page is currently being fetched (shows a trailing
  /// progress indicator).
  final bool isLoadingMore;

  /// The least a card takes beside another: a phone's width of it.
  static const double _minCardWidth = 320;

  bool get _isFiltered => activeFilters.isNotEmpty || query.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final gap = tokens.spacing.step3;
    final create = onCreate;

    return LayoutBuilder(
      builder: (context, constraints) {
        // What the [SafeArea] below leaves, a phone's notch in landscape off.
        final width =
            constraints.maxWidth - MediaQuery.paddingOf(context).horizontal;
        final insets = detailContentInsets(
          context,
          availableWidth: width,
          maxWidth: kEventsContentMaxWidth,
        );
        final contentWidth = width - insets.horizontal;
        final columns = (contentWidth / _minCardWidth).floor().clamp(1, 3);
        // A floating button would stand at the window's corner, far from the
        // cards, so a wide pane has it beside the title.
        final floats =
            create != null && !mobileNavigationLauncherOwnsPageActions(context);
        final createInHeader = floats && width >= kEventsWideMinWidth;
        final showFab = floats && !createInHeader;

        return Scaffold(
          backgroundColor: dsPageSurface(context),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: showFab
              ? DesignSystemBottomNavigationFabPadding(
                  // A bare glyph, like Projects: the page title already says
                  // what the plus makes (see [MobileNavDockAction]).
                  child: DesignSystemFloatingActionButton(
                    semanticLabel: context.messages.eventsNewEvent,
                    onPressed: create,
                  ),
                )
              : null,
          body: SafeArea(
            bottom: false,
            child: NotificationListener<ScrollNotification>(
              // Fetch the next page as the user nears the bottom. The controller
              // ignores repeat calls while a fetch is in flight or the archive
              // is fully loaded, so firing on every scroll tick is safe.
              onNotification: (notification) {
                final loadMore = onLoadMore;
                // depth == 0 keeps nested scrollables (the search field's own
                // horizontal text scroll) from triggering pagination.
                if (loadMore != null &&
                    notification.depth == 0 &&
                    notification.metrics.axis == Axis.vertical &&
                    notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent - 600) {
                  loadMore();
                }
                return false;
              },
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  // Leaves and returns with the scroll, as on the Tasks tab,
                  // so search and filters are never a whole archive away.
                  SliverFloatingHeader(
                    snapMode: FloatingHeaderSnapMode.overlay,
                    animationStyle: MediaQuery.disableAnimationsOf(context)
                        ? AnimationStyle.noAnimation
                        : const AnimationStyle(
                            duration: MotionDurations.medium1,
                            reverseDuration: MotionDurations.medium1,
                            curve: MotionCurves.standard,
                            reverseCurve: MotionCurves.standard,
                          ),
                    child: ColoredBox(
                      color: dsPageSurface(context),
                      child: TabSectionHeader(
                        maxWidth: kEventsContentMaxWidth,
                        titleTrailing: const NotificationBell(),
                        titleAction: createInHeader
                            ? DesignSystemButton(
                                label: context.messages.eventsNewEvent,
                                leadingIcon: LottiIcons.add,
                                tapTargetSize: MaterialTapTargetSize.padded,
                                onPressed: create,
                              )
                            : null,
                        title: context.messages.eventsPageTitle,
                        query: query,
                        searchHint: context.messages.eventsSearchHint,
                        filterTooltip: context.messages.eventsFilterTooltip,
                        filtersActive: activeFilters.isNotEmpty,
                        filterChips: _filterChips(context),
                        onSearchChanged: (value) => onQueryChanged?.call(value),
                        onSearchCleared: () => onQueryChanged?.call(''),
                        onSearchPressed: (value) => onQueryChanged?.call(value),
                        onFilterPressed: () => onFilterPressed?.call(),
                      ),
                    ),
                  ),
                  if (sections.isEmpty &&
                      !_isFiltered &&
                      cancelled == 0 &&
                      !isLoadingMore)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: DesignSystemEmptyState(
                        icon: LottiIcons.calendar,
                        title: context.messages.eventsEmptyTitle,
                        action: create == null
                            ? null
                            : DesignSystemButton(
                                label: context.messages.eventsNewEvent,
                                variant: DesignSystemButtonVariant.secondary,
                                onPressed: create,
                              ),
                      ),
                    ),
                  if (sections.isEmpty && (_isFiltered || cancelled > 0))
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: DesignSystemEmptyState(
                        icon: LottiIcons.searchOff,
                        title: context.messages.eventsNoResults,
                        action: onClearFilters == null || !_isFiltered
                            ? null
                            : DesignSystemButton(
                                label: context.messages.tasksFilterClearAll,
                                variant: DesignSystemButtonVariant.secondary,
                                onPressed: onClearFilters,
                              ),
                      ),
                    ),
                  for (final (index, section) in sections.indexed)
                    // The heading stays at the top while its events scroll
                    // under it: a card's date leaves the year to it.
                    SliverMainAxisGroup(
                      slivers: [
                        if (index > 0)
                          SliverToBoxAdapter(
                            child: SizedBox(height: tokens.spacing.step5),
                          ),
                        PinnedHeaderSliver(
                          child: _SectionHeading(
                            section: section,
                            insets: insets,
                            // Switches the whole list, so it stands once.
                            trailing: index == 0 && onToggleCompact != null
                                ? _LayoutSwitch(
                                    compact: compact,
                                    onToggle: onToggleCompact!,
                                  )
                                : null,
                          ),
                        ),
                        SliverPadding(
                          padding: insets,
                          sliver: _cardsSliver(
                            section,
                            columns: columns,
                            width: contentWidth / columns,
                            gap: gap,
                          ),
                        ),
                      ],
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: tokens.spacing.step6,
                      ),
                      child: Center(
                        child: isLoadingMore
                            ? const CircularProgressIndicator()
                            // Clears the floating action button, so the last
                            // row of cards can scroll out from under it.
                            : SizedBox(height: tokens.spacing.step10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The active filters as removable chips, as on the Tasks and Projects tabs.
  /// From two narrowings up (the search query counts as one), a "Clear all"
  /// chip ends the whole filter session in one tap. Last, how many cancelled
  /// events are left out; a tap lists them.
  List<Widget> _filterChips(BuildContext context) {
    final clearAll = onClearFilters;
    final narrowings = activeFilters.length + (query.trim().isNotEmpty ? 1 : 0);
    return [
      for (final filter in activeFilters)
        ActiveFilterChip(
          label: filter.label,
          accentColor: filter.color,
          onRemove: filter.onRemove,
        ),
      if (clearAll != null && activeFilters.isNotEmpty && narrowings >= 2)
        DesignSystemChip(
          size: DesignSystemChipSize.compactPill,
          label: context.messages.tasksFilterClearAll,
          leadingIcon: LottiIcons.close,
          onPressed: clearAll,
        ),
      if (cancelled > 0)
        TabLanePill(
          icon: EventStatus.cancelled.icon,
          label: context.messages.eventsCancelledCount(cancelled),
          semanticsLabel: context.messages.eventsCancelledCount(cancelled),
          onTap: onShowCancelled,
        ),
    ];
  }

  /// The section's cards as a lazy [SliverList] of rows: only rows near the
  /// viewport are built, so hundreds of events never instantiate hundreds of
  /// cards (and decode hundreds of cover photos) at once — the cause of the
  /// mobile OOM crash. The events of a row share its height.
  Widget _cardsSliver(
    EventSection section, {
    required int columns,
    required double width,
    required double gap,
  }) {
    final events = section.events;
    final open = onOpenEvent;
    Widget card(EventCardData event) {
      final onTap = open == null ? null : () => open(event);
      return compact
          ? EventCard(
              data: event,
              upcoming: section.upcoming,
              showNote: query.trim().isNotEmpty,
              onTap: onTap,
            )
          : EventTile(
              data: event,
              width: width,
              upcoming: section.upcoming,
              onTap: onTap,
            );
    }

    return SliverList.builder(
      itemCount: (events.length / columns).ceil(),
      itemBuilder: (context, row) => Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = row * columns; i < (row + 1) * columns; i++) ...[
                if (i > row * columns) SizedBox(width: gap),
                Expanded(
                  child: i < events.length
                      ? card(events[i])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Switches the list between compact cards and photo tiles. Its glyph and its
/// name are the look a tap brings.
class _LayoutSwitch extends StatelessWidget {
  const new({required this.compact, required this.onToggle});

  final bool compact;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: compact
        ? context.messages.eventsPhotoTilesTooltip
        : context.messages.tasksListCompactModeTooltip,
    onPressed: onToggle,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(
      minWidth: TapTargets.minimum,
      minHeight: TapTargets.minimum,
    ),
    icon: Icon(
      compact ? LottiIcons.photoLibrary : LottiIcons.viewRows,
      size: MediaQuery.textScalerOf(context).scale(IconSizes.m),
      color: context.designTokens.colors.text.mediumEmphasis,
    ),
  );
}

/// A section's title on the page's own surface, fading out below, so that cards
/// do not end in a hard cut under it while it is pinned.
class _SectionHeading extends StatelessWidget {
  const new({required this.section, required this.insets, this.trailing});

  final EventSection section;
  final EdgeInsets insets;

  /// A glyph-only control at the line's end, under the header's bell.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final surface = dsPageSurface(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: surface,
          child: Padding(
            padding: insets.copyWith(
              top: 0,
              bottom: 0,
              right: trailing == null
                  ? null
                  : insets.right - tabHeaderTrailingBleed(tokens),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: tokens.spacing.step8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      section.title,
                      style: tokens.typography.styles.subtitle.subtitle1
                          .copyWith(color: tokens.colors.text.highEmphasis),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [surface, surface.withValues(alpha: 0)],
            ),
          ),
          child: SizedBox(height: tokens.spacing.step2),
        ),
      ],
    );
  }
}
