import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/features/events/state/events_list_density_controller.dart';
import 'package:lotti/features/events/state/events_overview_controller.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/events_filter_modal.dart';
import 'package:lotti/features/events/ui/widgets/events_overview_view.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';

/// Creates an event and opens it — the one create path shared by the page's
/// floating button and the mobile launcher's docked action.
Future<void> createEventAndOpen() async {
  final event = await createEvent();
  if (event != null) {
    beamToNamed('/events/${event.meta.id}');
  }
}

/// The Events tab's create action, docked on the mobile navigation launcher
/// while the tab is active. A bare glyph: the page's own title already says
/// what the plus makes.
MobileNavDockAction eventsTabDockAction(BuildContext context) =>
    MobileNavDockAction.glyph(
      label: context.messages.eventsNewEvent,
      icon: LottiIcons.add,
      onPressed: () => unawaited(createEventAndOpen()),
    );

/// Route-level page for the Events overview.
///
/// Watches [eventsOverviewControllerProvider] — a paged, searchable,
/// filterable source that loads the archive a page at a time — maps
/// the loaded events into localized cards and time sections, and renders them
/// in [EventsOverviewView]. "Now" for the Upcoming/past split and the relative
/// date labels comes from `clock.now()`, so a pinned clock pins the sections.
/// The header's search field and *Filters* pill drive
/// the controller; scrolling near the bottom fetches the next page. The filter
/// offers every active category (not just the loaded page), so it is stable
/// and complete however far the user has scrolled.
class EventsOverviewPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The labels are worded for the day the list is looked at.
    ref.watch(taskDueDayProvider);
    final asyncEvents = ref.watch(eventsOverviewControllerProvider);
    return asyncEvents.when(
      skipLoadingOnReload: true,
      data: (data) => _content(context, ref, data),
      loading: () => Scaffold(
        backgroundColor: dsPageSurface(context),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        backgroundColor: dsPageSurface(context),
        body: Center(
          child: Icon(
            LottiIcons.error,
            color: context.colorScheme.error,
          ),
        ),
      ),
    );
  }

  /// `Tomorrow`, `In 2 days`: how soon it is, for what comes within a week.
  String? _soonLabel(AppLocalizations messages, DateTime now, DateTime start) {
    final days = now.calendarDaysUntil(start.toLocal());
    return start.isAfter(now) && days < 7 ? messages.eventsInDays(days) : null;
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    EventsOverviewState data,
  ) {
    final messages = context.messages;
    final now = clock.now();
    final locale = Localizations.localeOf(context).toString();
    final fallbackTitle = messages.entryTypeLabelJournalEvent;
    final controller = ref.read(eventsOverviewControllerProvider.notifier);

    final cards = [
      for (final r in data.events)
        eventCardDataFromEvent(
          r.event,
          dateLabel: r.event.meta.dateFrom.isAfter(now)
              ? eventWhenLabel(
                  r.event.meta.dateFrom,
                  now: now,
                  locale: locale,
                  // `12:00 PM` stays together where the line wraps.
                  formatTime: (time) => TimeOfDay.fromDateTime(
                    time,
                  ).format(context).replaceAll(' ', '\u00A0'),
                )
              // The section's heading names the year.
              : eventDateLabel(
                  r.event.meta.dateFrom.toLocal(),
                  r.event.meta.dateFrom.toLocal(),
                  locale: locale,
                ),
          soonLabel: r.event.data.status.tookPlace
              ? _soonLabel(messages, now, r.event.meta.dateFrom)
              : null,
          categoryColor: r.categoryColor,
          categoryName: r.categoryName,
          fallbackTitle: fallbackTitle,
          coverImage: r.coverImage,
        ),
    ];

    final sections = groupEventsIntoSections(
      cards,
      now: now,
      upcomingTitle: messages.eventsSectionUpcoming,
      yearTitle: (year) => '$year',
    );

    final categories = getIt<EntitiesCacheService>().sortedCategories;
    final filter = data.filter;
    final neutral = context.designTokens.colors.decorative.level03;
    void change(EventsFilter Function(EventsFilter) change) =>
        unawaited(controller.changeFilter(change));
    void removeStatus(String id) => change(
      (it) => it.copyWith(statusIds: it.statusIds.difference({id})),
    );
    void removeCategory(String id) => change(
      (it) => it.copyWith(categoryIds: it.categoryIds.difference({id})),
    );
    // Chips follow the filter sheet's order rather than the order things were
    // picked in. A category deleted since it was picked has no chip to show.
    final activeFilters = [
      if (filter.statusIds.contains(EventsFilter.toCompleteId))
        EventsActiveFilter(
          label: messages.eventsFilterToComplete,
          color: neutral,
          onRemove: () => removeStatus(EventsFilter.toCompleteId),
        ),
      for (final status in EventStatus.values)
        if (filter.statusIds.contains(status.name))
          EventsActiveFilter(
            label: status.localizedLabel(context),
            color: neutral,
            onRemove: () => removeStatus(status.name),
          ),
      if (filter.categoryIds.contains(''))
        EventsActiveFilter(
          label: messages.tasksQuickFilterUnassignedLabel,
          color: neutral,
          onRemove: () => removeCategory(''),
        ),
      for (final category in categories)
        if (filter.categoryIds.contains(category.id))
          EventsActiveFilter(
            label: category.name,
            color: colorFromCssHex(category.color),
            onRemove: () => removeCategory(category.id),
          ),
      if (filter.withoutFinalReport)
        EventsActiveFilter(
          label: messages.eventsFilterWithoutFinalReport,
          color: neutral,
          onRemove: () =>
              change((it) => it.copyWith(withoutFinalReport: false)),
        ),
    ];

    return EventsOverviewView(
      sections: sections,
      cancelled: data.cancelled,
      compact: ref.watch(eventsListDensityControllerProvider),
      onToggleCompact: () => unawaited(
        ref.read(eventsListDensityControllerProvider.notifier).toggle(),
      ),
      query: filter.query,
      activeFilters: activeFilters,
      onQueryChanged: (query) => unawaited(controller.setQuery(query)),
      onFilterPressed: () => unawaited(
        showEventsFilterModal(
          context: context,
          filter: controller.requestedFilter,
          categories: categories,
          onApplied: (applied) =>
              change((it) => applied.copyWith(query: it.query)),
        ),
      ),
      onShowCancelled: () => change(
        (it) => it.copyWith(statusIds: {EventStatus.cancelled.name}),
      ),
      onClearFilters: () => unawaited(controller.clearFilters()),
      onOpenEvent: (event) => beamToNamed('/events/${event.id}'),
      onCreate: () => unawaited(createEventAndOpen()),
      onLoadMore: data.hasMore ? controller.loadMore : null,
      isLoadingMore: data.isLoadingMore,
    );
  }
}
