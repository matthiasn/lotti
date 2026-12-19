import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/cache_extension.dart';

/// The tokens that mean "the relationships list may have changed": any
/// relationship write, any check-in write (a check-in changes the list's
/// recency ordering and subtitle), the per-entity update token prefix, and
/// a flip of the private-entries flag.
///
/// The private toggle matters because every relationship read is
/// private-filtered: without it, a list loaded while private entries were
/// shown would keep rendering those names until the next write or restart.
bool _touchesRelationships(Set<String> affectedIds) =>
    affectedIds.contains(relationshipNotification) ||
    affectedIds.contains(checkInNotification) ||
    affectedIds.contains(privateToggleNotification) ||
    // An event, or a person added to or taken off one, can change a row's
    // last contact (ADR 0200).
    affectedIds.contains(eventNotification) ||
    affectedIds.contains(linkNotification) ||
    affectedIds.any((id) => id.startsWith(relationshipEntityUpdatePrefix));

/// All non-deleted relationships with their latest check-in time, most
/// recently interacted-with first. Reloads on relationship and check-in
/// writes (local or synced) without flashing the established list —
/// `AsyncNotifier` keeps the previous value while the refetch runs.
class RelationshipsListController
    extends AsyncNotifier<List<RelationshipListItem>> {
  StreamSubscription<Set<String>>? _subscription;

  @override
  Future<List<RelationshipListItem>> build() {
    _subscription ??= ref.read(updateNotificationsProvider).updateStream.listen(
      (
        affectedIds,
      ) {
        if (_touchesRelationships(affectedIds)) {
          ref.invalidateSelf();
        }
      },
    );
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      _subscription = null;
    });
    return ref.read(relationshipRepositoryProvider).getRelationshipsByRecency();
  }
}

/// A person's name, for a surface outside the People tab that shows one of
/// their check-ins — the Logbook's row. Null while loading, and for a person
/// who is gone or hidden as private: the row then names the kind alone.
///
/// Re-read on the same notifications the person's page listens to — the
/// person changing, and private entries being hidden or shown — so a rename
/// or a private person going out of view reaches a row already on screen.
final FutureProviderFamily<String?, String> relationshipNameProvider =
    FutureProvider.autoDispose.family<String?, String>((
      ref,
      relationshipId,
    ) async {
      final subscription = ref
          .read(updateNotificationsProvider)
          .updateStream
          .listen((
            affectedIds,
          ) {
            if (affectedIds.contains(relationshipId) ||
                affectedIds.contains(privateToggleNotification) ||
                affectedIds.contains(
                  relationshipEntityUpdateNotification(relationshipId),
                )) {
              ref.invalidateSelf();
            }
          });
      ref.onDispose(subscription.cancel);
      final person = await ref
          .watch(relationshipRepositoryProvider)
          .getRelationshipById(relationshipId);
      if (person == null || person.isDeleted) return null;
      return person.data.title;
    }, name: 'relationshipNameProvider');

final relationshipsListControllerProvider =
    AsyncNotifierProvider<
      RelationshipsListController,
      List<RelationshipListItem>
    >(
      RelationshipsListController.new,
      name: 'relationshipsListControllerProvider',
    );

/// One relationship plus its check-ins (newest first), linked tasks and
/// the rest of their timeline.
typedef RelationshipDetail = ({
  RelationshipEntry relationship,
  List<CheckInEntry> checkIns,

  /// Each check-in's comments, recordings and photos, oldest first — the
  /// display read, so a hidden private entry is absent.
  Map<String, List<JournalEntity>> checkInEntries,
  List<Task> linkedTasks,

  /// The notes, voice notes, photos and meetings on the person's timeline
  /// (ADR 0138), in no particular order — `buildPersonTimeline` sorts.
  List<JournalEntity> timelineEntries,

  /// The one line each recording on the page leads with — the newest audio
  /// summary's one-liner, by recording id — read here with the rest of the
  /// detail rather than by each row once it is on screen: a row that fetched
  /// its own line showed its transcript first and shrank when the line
  /// arrived, which under the lazy list made the history drift under the
  /// reader (the stay-while-reload convention).
  Map<String, String> recordingSummaries,
});

/// Detail state for one relationship. Resolves to `null` when the id does
/// not (or no longer) point at a live relationship. Reloads when the
/// relationship, any of its check-ins, any currently linked task or anything
/// else on its timeline changes.
///
/// Auto-disposes with the page that watches it: one instance exists per
/// person id, and each keeps an `UpdateNotifications` subscription alive, so
/// a session that browsed many people would otherwise accumulate a listener
/// per visited id.
class RelationshipDetailController extends AsyncNotifier<RelationshipDetail?> {
  new([String? relationshipId]) : _relationshipId = relationshipId ?? '';

  final String _relationshipId;
  StreamSubscription<Set<String>>? _subscription;

  /// Ids of the tasks the last build saw as linked, so a status or title
  /// edit on the task side refreshes the section without a relationship
  /// write. Link/unlink writes notify the relationship id itself.
  var _linkedTaskIds = const <String>{};

  /// Ids of the check-ins' entries the last build saw, so a transcript
  /// landing on a recording refreshes the row that shows it.
  var _checkInEntryIds = const <String>{};

  /// Ids of the check-ins the last build saw. A link written from one of
  /// them — an entry added through the logbook's Add sheet, which knows
  /// nothing of check-ins — notifies the check-in's id but not the
  /// person's, so without this the new entry would not show.
  var _checkInIds = const <String>{};

  /// Ids of the notes, voice notes, photos and meetings the last build saw
  /// on the timeline, so editing one — or a transcript landing on a voice
  /// note — refreshes its row. Adding or removing one is a link write, which
  /// notifies the person's id.
  var _timelineEntryIds = const <String>{};

  /// Ids of the audio summaries the last build read a one-liner from, so a
  /// summary written again refreshes the row that leads with it. A first
  /// summary is a link write from its recording, whose id is watched above.
  var _summaryIds = const <String>{};

  @override
  Future<RelationshipDetail?> build() async {
    ref
      ..onDispose(() {
        unawaited(_subscription?.cancel());
        _subscription = null;
      })
      ..cacheFor(entryCacheDuration);

    _subscription ??= ref.read(updateNotificationsProvider).updateStream.listen(
      (
        affectedIds,
      ) {
        // A check-in's affectedIds carry its relationship id (the wake-token
        // delta from plan v2 D1), and every entity's affectedIds carry its own
        // id, so the membership tests cover relationship edits, check-in
        // writes, link writes and linked-task edits — local or synced. The
        // private toggle is separate:
        // this page's person and their check-ins are private-filtered reads,
        // so hiding private entries must resolve an open private person to
        // "no longer tracked" straight away.
        if (affectedIds.contains(_relationshipId) ||
            affectedIds.contains(privateToggleNotification) ||
            affectedIds.contains(
              relationshipEntityUpdateNotification(_relationshipId),
            ) ||
            affectedIds.any(_linkedTaskIds.contains) ||
            affectedIds.any(_checkInIds.contains) ||
            affectedIds.any(_checkInEntryIds.contains) ||
            affectedIds.any(_timelineEntryIds.contains) ||
            affectedIds.any(_summaryIds.contains)) {
          ref.invalidateSelf();
        }
      },
    );

    final repository = ref.read(relationshipRepositoryProvider);
    final relationship = await repository.getRelationshipById(_relationshipId);
    if (relationship == null || relationship.isDeleted) return null;
    final checkIns = await repository.getCheckInsForRelationship(
      _relationshipId,
    );
    _checkInIds = {for (final checkIn in checkIns) checkIn.id};
    final checkInEntries = await repository.getEntriesForCheckIns(
      _checkInIds,
    );
    _checkInEntryIds = {
      for (final entries in checkInEntries.values)
        for (final entry in entries) entry.id,
    };
    final linkedTasks = await repository.getLinkedTasks(_relationshipId);
    _linkedTaskIds = {for (final task in linkedTasks) task.id};
    final timelineRepository = ref.read(personTimelineRepositoryProvider);
    final timelineEntries = await timelineRepository.getTimelineEntries(
      _relationshipId,
    );
    _timelineEntryIds = {for (final entry in timelineEntries) entry.id};
    final summaries = await timelineRepository.getRecordingSummaries({
      for (final entries in checkInEntries.values)
        for (final entry in entries)
          if (entry is JournalAudio) entry.id,
      for (final entry in timelineEntries)
        if (entry is JournalAudio) entry.id,
    });
    _summaryIds = summaries.summaryIds;
    return (
      relationship: relationship,
      checkIns: checkIns,
      checkInEntries: checkInEntries,
      linkedTasks: linkedTasks,
      timelineEntries: timelineEntries,
      recordingSummaries: summaries.oneLiners,
    );
  }
}

final AsyncNotifierProviderFamily<
  RelationshipDetailController,
  RelationshipDetail?,
  String
>
relationshipDetailControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RelationshipDetailController, RelationshipDetail?, String>(
      RelationshipDetailController.new,
      name: 'relationshipDetailControllerProvider',
    );
