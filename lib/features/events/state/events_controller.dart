import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/event_cover.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/image_utils.dart';

/// A [JournalEvent] resolved with the bits the overview cards need that don't
/// live on the event itself: its category colour/name and a cover [ImageProvider]
/// (when the event has cover art). Date labels and section grouping are applied
/// in the page, where the locale/localized strings are available.
@immutable
class ResolvedEvent {
  const new({
    required this.event,
    required this.categoryColor,
    this.categoryName,
    this.coverImage,
    this.pendingCoverIds = const {},
  });

  final JournalEvent event;
  final Color categoryColor;
  final String? categoryName;
  final ImageProvider? coverImage;

  /// Ids this event's cover depends on that are not in the database yet: a
  /// `coverArtId`, or a linked entry, whose row has not synced in. Sync can
  /// apply the event→photo link before the photo itself, so the overview
  /// re-resolves the cover when one of these arrives.
  final Set<String> pendingCoverIds;
}

/// What the Events overview lists. Every part narrows on its own, and together
/// they all have to match.
@immutable
class EventsFilter {
  const new({
    this.query = '',
    this.categoryIds = const {},
    this.statusIds = const {},
    this.withoutFinalReport = false,
  });

  /// Stands in [statusIds] for every event that took place, or still may, and
  /// is not completed: the ones the Day page waits for too. One that was called
  /// off is not to be completed.
  static const toCompleteId = 'toComplete';

  /// The search text as typed. Matching trims it; keeping it verbatim lets the
  /// search field round-trip exactly what the user entered.
  final String query;

  /// Selected categories (empty = all; `''` = events without a category).
  final Set<String> categoryIds;

  /// Selected statuses by name, and [toCompleteId]; empty = all but cancelled.
  final Set<String> statusIds;

  /// Only events without a closed report, whatever their status. One that is
  /// still a draft, or was changed since it was closed, is not final.
  final bool withoutFinalReport;

  /// Cancelled events are left out unless their status is picked, or a search
  /// looks for them: one searched for by name must not seem to be gone.
  bool matchesStatus(EventStatus status) {
    if (statusIds.contains(status.name)) return true;
    if (status == EventStatus.cancelled) {
      return statusIds.isEmpty && query.trim().isNotEmpty;
    }
    return statusIds.isEmpty ||
        (statusIds.contains(toCompleteId) &&
            status.tookPlace &&
            status != EventStatus.completed);
  }

  EventsFilter copyWith({
    String? query,
    Set<String>? categoryIds,
    Set<String>? statusIds,
    bool? withoutFinalReport,
  }) => EventsFilter(
    query: query ?? this.query,
    categoryIds: categoryIds ?? this.categoryIds,
    statusIds: statusIds ?? this.statusIds,
    withoutFinalReport: withoutFinalReport ?? this.withoutFinalReport,
  );

  @override
  bool operator ==(Object other) =>
      other is EventsFilter &&
      other.query == query &&
      setEquals(other.categoryIds, categoryIds) &&
      setEquals(other.statusIds, statusIds) &&
      other.withoutFinalReport == withoutFinalReport;

  @override
  int get hashCode => Object.hash(
    query,
    Object.hashAllUnordered(categoryIds),
    Object.hashAllUnordered(statusIds),
    withoutFinalReport,
  );
}

/// One page of the overview, and what the filter keeps off it without having
/// been asked to: how many events match in all but being cancelled. None once
/// a status is picked, which answers for itself.
typedef ResolvedEventsPage = ({
  List<ResolvedEvent> events,
  int cancelled,
});

/// How many events the overview loads per page — the initial load and each
/// subsequent scroll fetch. Keeps the initial load light on accounts with
/// hundreds of events instead of resolving every cover up front.
const eventsPageSize = 60;

/// Loads one page of (non-deleted) events for the overview — newest first,
/// [limit] rows from [offset] — and resolves each one's category styling and
/// cover image. Pure-ish glue: all side effects go through `getIt`, so it is
/// straightforward to test with mocked services.
///
/// The categories of [filter] narrow in the database; `''` stands for events
/// without a category, matching the Tasks filter's "Unassigned".
///
/// The rest of it is matched here over the whole category scope and paged
/// afterwards: the full-text index does not carry event titles (see
/// [eventMatchesQuery]), and no column holds an event's status — which even the
/// default list asks for, as it leaves cancelled events out — or whether its
/// report is closed. Events are few enough that this stays cheap, and only the
/// returned page resolves covers.
Future<ResolvedEventsPage> loadResolvedEventsPage({
  required int limit,
  required int offset,
  EventsFilter filter = const EventsFilter(),
}) async {
  final db = getIt<JournalDb>();
  final cache = getIt<EntitiesCacheService>();
  final showPrivate = cache.showPrivateEntries;
  final categoryIds = filter.categoryIds;

  final entities = await db.getJournalEntities(
    types: const ['JournalEvent'],
    ids: null,
    starredStatuses: const [true, false],
    privateStatuses: showPrivate ? const [true, false] : const [false],
    flaggedStatuses: const [1, 0],
    categoryIds: categoryIds.isEmpty ? null : categoryIds,
    limit: _scanScopeLimit,
  );
  final withFinalReport = filter.withoutFinalReport
      ? await db.getHolderIdsOfClosedDocuments()
      : const <String>{};
  final events = <JournalEvent>[];
  var cancelled = 0;
  for (final event in entities.whereType<JournalEvent>()) {
    if (!eventMatchesQuery(event, filter.query) ||
        withFinalReport.contains(event.meta.id)) {
      continue;
    }
    if (filter.matchesStatus(event.data.status)) {
      events.add(event);
    } else if (filter.statusIds.isEmpty) {
      cancelled++;
    }
  }
  final page = events.skip(offset).take(limit).toList();
  return (
    events: await _resolveEventCovers(db, cache, page),
    cancelled: cancelled,
  );
}

/// Upper bound on the events one load scans. Far above any real archive of
/// meaningful moments; it exists so a pathological database cannot turn one
/// keystroke into an unbounded read.
const _scanScopeLimit = 10000;

/// Whether [event] matches the overview search [query]: a case-insensitive
/// substring of its title or its note text, so typing "gal" finds
/// "Launch gala" before the word is finished.
bool eventMatchesQuery(JournalEvent event, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return true;
  if (event.data.title.toLowerCase().contains(needle)) return true;
  final text = event.entryText?.plainText;
  return text != null && text.toLowerCase().contains(needle);
}

/// Resolves category styling and a cover [ImageProvider] for each of [events]:
/// the explicit `coverArtId` image, else [defaultEventCover], else none.
/// Ids referenced for a cover whose rows are missing are reported as
/// [ResolvedEvent.pendingCoverIds].
Future<List<ResolvedEvent>> _resolveEventCovers(
  JournalDb db,
  EntitiesCacheService cache,
  List<JournalEvent> events,
) async {
  // 1) Explicit cover art, resolved by id.
  final coverIds = events
      .map((e) => e.data.coverArtId)
      .whereType<String>()
      .toSet();
  final coverImagesById = <String, JournalImage>{};
  final missingIds = <String>{};
  if (coverIds.isNotEmpty) {
    final images = await db.getJournalEntitiesForIds(coverIds);
    for (final image in images.whereType<JournalImage>()) {
      coverImagesById[image.meta.id] = image;
    }
    missingIds.addAll(
      coverIds.difference(images.map((e) => e.meta.id).toSet()),
    );
  }

  // 2) Fall back to [defaultEventCover] — the photo linked first — when
  //    there's no resolvable cover-art id, as the detail page does, so the
  //    card and the detail never disagree about an event's cover.
  final fallbackEventIds = events
      .where((e) {
        final id = e.data.coverArtId;
        return id == null || !coverImagesById.containsKey(id);
      })
      .map((e) => e.meta.id)
      .toList();
  final fallbackCoverByEventId = <String, JournalImage>{};
  final pendingLinkedIdsByEventId = <String, Set<String>>{};
  final imagesByEventId = <String, List<JournalImage>>{};
  final linkTimesByEventId = <String, List<(String, DateTime)>>{};
  if (fallbackEventIds.isNotEmpty) {
    final links = await db.linksFromIds(fallbackEventIds).get();
    final linkedImagesById = <String, JournalImage>{};
    final toIds = links.map((l) => l.toId).toSet();
    if (toIds.isNotEmpty) {
      final linkedEntities = await db.getJournalEntitiesForIds(toIds);
      for (final entity in linkedEntities.whereType<JournalImage>()) {
        linkedImagesById[entity.meta.id] = entity;
      }
      missingIds.addAll(
        toIds.difference(linkedEntities.map((e) => e.meta.id).toSet()),
      );
    }
    for (final link in links) {
      if (missingIds.contains(link.toId)) {
        pendingLinkedIdsByEventId
            .putIfAbsent(link.fromId, () => {})
            .add(link.toId);
      }
      final image = linkedImagesById[link.toId];
      if (image == null) continue;
      imagesByEventId.putIfAbsent(link.fromId, () => []).add(image);
      if (entryLinkedAt(link) case final linkedAt?) {
        linkTimesByEventId.putIfAbsent(link.fromId, () => []).add((
          image.meta.id,
          linkedAt,
        ));
      }
    }
    for (final MapEntry(key: eventId, value: images)
        in imagesByEventId.entries) {
      fallbackCoverByEventId[eventId] = defaultEventCover(
        images,
        linkedAt: earliestLinkTimes(linkTimesByEventId[eventId] ?? const []),
      )!;
    }
  }

  final documentsDirectory = getIt<Directory>().path;

  return events.map((event) {
    final category = cache.getCategoryById(event.meta.categoryId);
    final coverArtId = event.data.coverArtId;
    final coverImage =
        (coverArtId != null ? coverImagesById[coverArtId] : null) ??
        fallbackCoverByEventId[event.meta.id];
    final pendingCoverIds = {
      if (coverArtId != null && missingIds.contains(coverArtId)) coverArtId,
      ...?pendingLinkedIdsByEventId[event.meta.id],
    };
    return ResolvedEvent(
      event: event,
      categoryColor: colorFromCssHex(category?.color),
      categoryName: category?.name,
      coverImage: coverImage == null
          ? null
          : FileImage(
              File(
                getFullImagePath(
                  coverImage,
                  documentsDirectory: documentsDirectory,
                ),
              ),
            ),
      pendingCoverIds: pendingCoverIds,
    );
  }).toList();
}
