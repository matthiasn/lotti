import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/events/state/events_controller.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The local calendar day, renewed as it changes and when the app comes back:
/// "Tomorrow" must not outlive the night on a window left open.
final Provider<DateTime> eventsTodayProvider = Provider.autoDispose<DateTime>((
  ref,
) {
  final now = clock.now();
  final timer = Timer(
    // A hair past midnight, so the clock is already on the new day.
    DateTime(now.year, now.month, now.day + 1).difference(now) +
        const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
  return DateTime(now.year, now.month, now.day);
});

/// Paged, filterable state for the Events overview: the events loaded so far
/// (newest first), whether more pages remain, the in-flight flag for the next
/// page, and the active filter.
///
/// The overview appends pages as the user scrolls rather than loading the whole
/// archive up front, so an account with hundreds of events doesn't query — or
/// resolve a cover for — every event on open.
@immutable
class EventsOverviewState {
  const new({
    required this.events,
    required this.hasMore,
    this.cancelled = 0,
    this.isLoadingMore = false,
    this.filter = const EventsFilter(),
  });

  final List<ResolvedEvent> events;
  final bool hasMore;

  /// How many cancelled events the default list leaves out, over the whole
  /// archive ([ResolvedEventsPage]).
  final int cancelled;
  final bool isLoadingMore;

  /// Applied at load time so filtering is correct across the whole archive,
  /// not just the pages already loaded.
  final EventsFilter filter;

  EventsOverviewState copyWith({
    List<ResolvedEvent>? events,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return EventsOverviewState(
      events: events ?? this.events,
      hasMore: hasMore ?? this.hasMore,
      cancelled: cancelled,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      filter: filter,
    );
  }
}

final eventsOverviewControllerProvider =
    AsyncNotifierProvider<EventsOverviewController, EventsOverviewState>(
      EventsOverviewController.new,
    );

class EventsOverviewController extends AsyncNotifier<EventsOverviewState> {
  /// Bumped whenever a reload supersedes in-flight work (a filter change, or a
  /// sync refresh) and again when a reload commits, so a late
  /// page — from `loadMore`, from an earlier keystroke, or from a refresh —
  /// can't overwrite the newer state with a stale list.
  int _generation = 0;

  /// The filter the user last asked for, which runs ahead of the committed
  /// state while a reload is in flight. Filter changes merge and dedupe
  /// against this, not against [state], so overlapping edits (typing, then
  /// picking a category before the query's load lands) never drop one
  /// dimension, and a clear typed before the load lands is never mistaken
  /// for a no-op.
  EventsFilter _requested = const EventsFilter();

  /// Page loads currently awaiting the database, and the ids notified while
  /// any was. A photo can arrive after a load has already read it as missing
  /// but before that load commits — the listener then judges it against the
  /// older state, which was not waiting for it. Each committed state is
  /// checked against these ids so such an arrival still reloads the cover.
  int _loadsInFlight = 0;
  final Set<String> _notifiedDuringLoad = {};

  @override
  Future<EventsOverviewState> build() async {
    _requested = const EventsFilter();
    listenSelf((_, next) {
      final pending = next.value?.events.expand(
        (resolved) => resolved.pendingCoverIds,
      );
      if (pending != null && pending.any(_notifiedDuringLoad.contains)) {
        _notifiedDuringLoad.clear();
        // After the committing load has finished its own bookkeeping: it
        // bumps the generation once its state is set, which would otherwise
        // mark this refresh stale before it starts.
        scheduleMicrotask(() {
          if (ref.mounted) _startRefresh();
        });
      }
    });
    final sub = ref.read(updateNotificationsProvider).updateStream.listen((
      affected,
    ) {
      if (_loadsInFlight > 0) _notifiedDuringLoad.addAll(affected);
      final loaded = state.value?.events ?? const <ResolvedEvent>[];
      final loadedEventIds = loaded
          .map((resolved) => resolved.event.meta.id)
          .toSet();
      final affectsLoadedEventLink =
          affected.contains(linkNotification) &&
          affected.any(loadedEventIds.contains);
      // A cover photo whose link synced in before the photo itself: its
      // arrival notifies only the photo's own id.
      final pendingCoverArrived = loaded.any(
        (resolved) => resolved.pendingCoverIds.any(affected.contains),
      );
      // A report closed, changed, deleted or unlinked, which need not write
      // its event, and that event may not be on the list.
      final changesReports =
          _requested.withoutFinalReport &&
          (affected.contains(taskDocumentNotification) ||
              affected.contains(linkNotification));
      if (affected.contains(eventNotification) ||
          affectsLoadedEventLink ||
          changesReports ||
          pendingCoverArrived) {
        _startRefresh();
      }
    });
    ref.onDispose(sub.cancel);
    return _loadFirstPage(_requested);
  }

  Future<EventsOverviewState> _loadFirstPage(EventsFilter filter) async {
    final page = await _loadPage(
      limit: eventsPageSize,
      offset: 0,
      filter: filter,
    );
    return EventsOverviewState(
      events: page.events,
      hasMore: page.events.length == eventsPageSize,
      cancelled: page.cancelled,
      filter: filter,
    );
  }

  /// [loadResolvedEventsPage], counted in [_loadsInFlight]. The first of
  /// overlapping loads starts a fresh [_notifiedDuringLoad]: anything notified
  /// before it began is already in what it reads.
  Future<ResolvedEventsPage> _loadPage({
    required int limit,
    required int offset,
    required EventsFilter filter,
  }) async {
    if (_loadsInFlight++ == 0) _notifiedDuringLoad.clear();
    try {
      return await loadResolvedEventsPage(
        limit: limit,
        offset: offset,
        filter: filter,
      );
    } finally {
      _loadsInFlight--;
    }
  }

  /// Appends the next page. A no-op while a fetch is in flight or no more pages
  /// remain, so the scroll-triggered caller can fire it freely.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    final generation = _generation;
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final (events: next, cancelled: _) = await _loadPage(
        limit: eventsPageSize,
        offset: current.events.length,
        filter: current.filter,
      );
      // Drop a page that arrived after a filter change / refresh, or after the
      // notifier was disposed — it would otherwise clobber newer state.
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(
        current.copyWith(
          events: [...current.events, ...next],
          hasMore: next.length == eventsPageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      // Always clear the in-flight flag so a failed page doesn't deadlock
      // pagination; keep the events already shown.
      if (ref.mounted && generation == _generation) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      }
    }
  }

  /// Replaces the search query and reloads from the first page. Called on
  /// every keystroke, like the Tasks search; the generation guard drops the
  /// result of any keystroke a later one has already superseded.
  Future<void> setQuery(String query) =>
      changeFilter((filter) => filter.copyWith(query: query));

  /// The filter asked for last, for a sheet that opens while its list loads.
  EventsFilter get requestedFilter => _requested;

  /// Drops the query and every filter, restoring the full archive.
  Future<void> clearFilters() => changeFilter((_) => const EventsFilter());

  /// Reloads the first page for what [change] makes of the filter asked for
  /// last. The previous data stays on screen during the (fast, local) reload, so
  /// there is no full-screen spinner flash while typing.
  Future<void> changeFilter(EventsFilter Function(EventsFilter) change) async {
    final filter = change(_requested);
    if (filter == _requested) return;
    _requested = filter;
    final generation = ++_generation;
    final next = await AsyncValue.guard(() => _loadFirstPage(filter));
    if (!ref.mounted || generation != _generation) return;
    state = next;
    // A `loadMore` that started while this load was in flight read the old
    // list and the old filter; its page must not land on the new one.
    _generation++;
  }

  /// Starts [_refresh] without waiting for it: it is triggered by
  /// notifications, and a failure keeps the current list (see [_refresh]).
  void _startRefresh() => unawaited(_refresh());

  /// Re-fetches the currently-loaded window after a sync/db change, so new or
  /// edited events show up without losing the user's scroll depth.
  Future<void> _refresh() async {
    final current = state.value;
    if (current == null) return;
    final generation = ++_generation;
    final count = current.events.length < eventsPageSize
        ? eventsPageSize
        : current.events.length;
    // The requested filter, not the committed one: a refresh that lands while
    // a filter change is in flight supersedes it, so it must carry it.
    final filter = _requested;
    try {
      final reloaded = await _loadPage(
        limit: count,
        offset: 0,
        filter: filter,
      );
      if (!ref.mounted || generation != _generation) return;
      state = AsyncData(
        EventsOverviewState(
          events: reloaded.events,
          hasMore: reloaded.events.length == count,
          cancelled: reloaded.cancelled,
          filter: filter,
        ),
      );
      _generation++;
    } catch (_) {
      // A background refresh failure keeps the current list rather than
      // flashing an error over established content.
    }
  }
}
