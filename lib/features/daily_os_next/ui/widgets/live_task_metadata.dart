import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';

/// Live fields of the task or event a Daily OS plan block is linked to.
class LiveTaskMetadata {
  /// Creates task metadata.
  const new({
    this.title,
    this.coverArtId,
    this.coverArtCropX = 0.5,
    this.categoryId,
    this.categoryName,
    this.categoryColorHex,
    this.missing = false,
    this.closed = false,
    this.eventStatus,
    this.isPrivateEvent = false,
    this.isPrivate = false,
    this.hidden = false,
  });

  /// Live task title, if resolved and non-blank.
  final String? title;

  /// Live task cover-art id, if resolved and non-blank.
  final String? coverArtId;

  /// Cover-art crop origin.
  final double coverArtCropX;

  /// Current category assignment from the linked task.
  final String? categoryId;

  /// Current category name, when its definition resolves.
  final String? categoryName;

  /// Current category color, when its definition resolves.
  final String? categoryColorHex;

  /// True once the linked task provider resolved and found no task.
  final bool missing;

  /// Whether the task is done or rejected.
  final bool closed;

  /// Where the event stands; null for a task.
  final EventStatus? eventStatus;

  /// Whether nothing is left to do about it: the task is closed, or the event
  /// was completed or did not take place.
  bool get isOver => switch (eventStatus) {
    null => closed,
    final status => status == EventStatus.completed || !status.tookPlace,
  };

  /// Whether the task or event is marked as private.
  final bool isPrivate;

  /// Whether this is an event marked as private.
  final bool isPrivateEvent;

  /// Whether this stands for a private event while private entries are hidden:
  /// [title] then says only that, and nothing stored with the block may be
  /// shown in its place.
  final bool hidden;

  /// Applies the live category fields over a persisted Daily OS snapshot.
  ///
  /// The snapshot supplies a safe visual fallback while a category is absent
  /// or has malformed legacy color data. A changed task assignment still
  /// projects its new id immediately, even before a matching definition is
  /// available locally.
  DayAgentCategory categoryOr(DayAgentCategory fallback) {
    final liveId = categoryId?.trim();
    if (liveId == null || liveId.isEmpty) return fallback;

    final liveName = categoryName?.trim();
    final normalizedColor =
        normalizeCategoryColorHex(categoryColorHex) ?? fallback.colorHex;
    return DayAgentCategory(
      id: liveId,
      name: liveName == null || liveName.isEmpty
          ? (fallback.id == liveId ? fallback.name : liveId)
          : liveName,
      colorHex: normalizedColor,
    );
  }
}

/// Keeps the Daily OS task projection current without constructing the much
/// heavier task-detail controller graph.
///
/// Task notifications cover title, cover art, and category reassignment.
/// Category notifications cover category name/color edits. Both paths refetch
/// the task and its current category directly from the database, avoiding a
/// cache-notification race and making updates visible on the next UI frame.
final FutureProviderFamily<LiveTaskMetadata, String> liveTaskMetadataProvider =
    FutureProvider.autoDispose.family<LiveTaskMetadata, String>((
      ref,
      taskId,
    ) async {
      final db = ref.read(journalDbProvider);
      final notifications = ref.read(updateNotificationsProvider);
      final sub = notifications.updateStream.listen((affectedIds) {
        if (affectedIds.contains(taskId) ||
            affectedIds.contains(categoriesNotification)) {
          ref.invalidateSelf();
        }
      });
      ref.onDispose(sub.cancel);

      final entity = await db.journalEntityById(taskId);
      final (title, coverArt, coverArtCropX) = switch (entity) {
        Task(:final data) => (data.title, data.coverArtId, data.coverArtCropX),
        JournalEvent(:final data) => (
          data.title,
          data.coverArtId,
          data.coverArtCropX,
        ),
        _ => (null, null, 0.5),
      };
      if (entity == null || title == null) {
        return const LiveTaskMetadata(missing: true);
      }

      final liveTitle = title.trim();
      final coverArtId = coverArt?.trim();
      final categoryId = entity.meta.categoryId?.trim();
      CategoryDefinition? category;
      if (categoryId != null && categoryId.isNotEmpty) {
        category = await db.getCategoryById(categoryId);
      }
      return LiveTaskMetadata(
        title: liveTitle.isEmpty ? null : liveTitle,
        coverArtId: coverArtId == null || coverArtId.isEmpty
            ? null
            : coverArtId,
        coverArtCropX: coverArtCropX,
        categoryId: categoryId,
        categoryName: category?.name,
        categoryColorHex: category?.color,
        closed: entity is Task && isClosedTask(entity),
        eventStatus: entity is JournalEvent ? entity.data.status : null,
        isPrivate: entity.meta.private == true,
        isPrivateEvent: entity is JournalEvent && entity.meta.private == true,
      );
    });

/// Watches live task metadata for [rawTaskId].
///
/// With [isEvent] the id is an event's, which may be private: it stays unnamed
/// until it is known that it may be shown, and when it is not found.
///
/// Widget tests often render Daily OS cards without a registered journal DB, so
/// this helper preserves the existing no-op behavior when live task resolution
/// is unavailable.
LiveTaskMetadata watchLiveTaskMetadata(
  WidgetRef ref,
  String? rawTaskId, {
  bool isEvent = false,
}) {
  final taskId = rawTaskId?.trim();
  if (taskId == null || taskId.isEmpty || !canResolveLiveTaskMetadata()) {
    return const LiveTaskMetadata();
  }

  final lookup = ref.watch(liveTaskMetadataProvider(taskId));
  final live = lookup.value;
  final unknown = live == null || live.missing;
  if (unknown ? !isEvent : !live.isPrivateEvent) {
    return live ?? const LiveTaskMetadata();
  }
  // As in the Agenda's events: hidden at once when the flag flips.
  final showsPrivate = ref.watch(configFlagProvider(privateFlag));
  if (showsPrivate.value ?? false) return live ?? const LiveTaskMetadata();
  final pending =
      !showsPrivate.hasValue && showsPrivate.isLoading ||
      live == null && lookup.isLoading;
  return LiveTaskMetadata(
    title: pending ? '' : ref.context.messages.conflictListPrivateEntry,
    eventStatus: live?.eventStatus,
    isPrivateEvent: !unknown,
    hidden: true,
  );
}

/// The items of [draft]'s agenda, those whose linked task or event is over by
/// now marked done. The plan knows only its blocks, and a task finished on its
/// own page leaves them as they were.
List<AgendaItem> watchLiveAgendaItems(WidgetRef ref, DraftPlan draft) => [
  for (final item in draft.agendaItems)
    if (watchLiveTaskMetadata(
      ref,
      item.linkedId,
      isEvent: item.eventId != null,
    ).isOver)
      item.copyWith(state: AgendaItemState.done)
    else
      item,
];

/// The live title of [rawTaskId], read once for a moment no build watches —
/// a tap that acts on whatever is current then. Null when the id is blank,
/// live task rows cannot be resolved, the read fails, or the task has no
/// title. The provider
/// is held for the read, so an auto-disposing family does not drop it
/// mid-flight.
Future<String?> readLiveTaskTitle(
  WidgetRef ref,
  String? rawTaskId, {
  bool isEvent = false,
}) async {
  final taskId = rawTaskId?.trim();
  if (taskId == null || taskId.isEmpty || !canResolveLiveTaskMetadata()) {
    return null;
  }
  final hiddenTitle = ref.context.messages.conflictListPrivateEntry;
  final db = ref.read(journalDbProvider);
  final provider = liveTaskMetadataProvider(taskId);
  final hold = ref.listenManual(provider, (_, _) {});
  try {
    final live = await ref.read(provider.future);
    final mayBePrivate = live.isPrivateEvent || isEvent && live.missing;
    return mayBePrivate && !await db.getConfigFlag(privateFlag)
        ? hiddenTitle
        : live.title;
  } on Object {
    // As [watchLiveTaskMetadata] does: a failed read is no live title, so
    // the caller keeps the snapshot it has — but for an event, which may be
    // private.
    return isEvent ? hiddenTitle : null;
  } finally {
    hold.close();
  }
}

/// Whether the getIt graph can resolve live task rows.
bool canResolveLiveTaskMetadata() {
  return getIt.isRegistered<JournalDb>() &&
      getIt.isRegistered<UpdateNotifications>();
}
