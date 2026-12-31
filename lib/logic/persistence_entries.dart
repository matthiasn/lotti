import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/logic/blocks_cycle_guard.dart';
import 'package:lotti/logic/entry_link_creation.dart';
import 'package:lotti/logic/persistence_collaborator_base.dart';
import 'package:lotti/logic/persistence_logic.dart' show PersistenceLogic;
import 'package:lotti/logic/services/metadata_service.dart'
    show MetadataService;
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';

/// Metadata, link and entry-creation entry points of [PersistenceLogic].
///
/// Owns [createMetadata]/[updateMetadata] (delegating to [MetadataService]),
/// the public `createXxxEntry` wrappers (routing through the facade to the
/// create-ops builders), [createLink] and the core [createDbEntity] writer.
class PersistenceEntries extends PersistenceCollaboratorBase {
  new(super.logic, super.services);

  /// Creates a [Metadata] object with either a random UUID v1 ID or a
  /// deterministic UUID v5 ID.
  ///
  /// Delegates to [MetadataService.createMetadata].
  Future<Metadata> createMetadata({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? uuidV5Input,
    bool? private,
    List<String>? labelIds,
    String? categoryId,
    bool? starred,
    EntryFlag? flag,
    String? id,
  }) => metadataService.createMetadata(
    dateFrom: dateFrom,
    dateTo: dateTo,
    uuidV5Input: uuidV5Input,
    private: private,
    labelIds: labelIds,
    categoryId: categoryId,
    starred: starred,
    flag: flag,
    id: id,
  );

  /// Updates existing [Metadata] with a new vector clock and optional field
  /// changes.
  ///
  /// Delegates to [MetadataService.updateMetadata].
  Future<Metadata> updateMetadata(
    Metadata metadata, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? categoryId,
    bool clearCategoryId = false,
    DateTime? deletedAt,
    List<String>? labelIds,
    bool clearLabelIds = false,
  }) => metadataService.updateMetadata(
    metadata,
    dateFrom: dateFrom,
    dateTo: dateTo,
    categoryId: categoryId,
    clearCategoryId: clearCategoryId,
    deletedAt: deletedAt,
    labelIds: labelIds,
    clearLabelIds: clearLabelIds,
  );

  Future<QuantitativeEntry?> createQuantitativeEntry(QuantitativeData data) =>
      logic.createQuantitativeEntryImpl(data);

  Future<WorkoutEntry?> createWorkoutEntry(WorkoutData data) =>
      logic.createWorkoutEntryImpl(data);

  Future<bool> createSurveyEntry({
    required SurveyData data,
    String? linkedId,
  }) => logic.createSurveyEntryImpl(data: data, linkedId: linkedId);

  Future<MeasurementEntry?> createMeasurementEntry({
    required MeasurementData data,
    required bool private,
    String? linkedId,
    String? comment,
  }) => logic.createMeasurementEntryImpl(
    data: data,
    private: private,
    linkedId: linkedId,
    comment: comment,
  );

  Future<HabitCompletionEntry?> createHabitCompletionEntry({
    required HabitCompletionData data,
    required HabitDefinition? habitDefinition,
    String? linkedId,
    String? comment,
    Future<bool> Function()? precondition,
  }) => logic.createHabitCompletionEntryImpl(
    precondition: precondition,
    data: data,
    habitDefinition: habitDefinition,
    linkedId: linkedId,
    comment: comment,
  );

  Future<Task?> createTaskEntry({
    required TaskData data,
    required EntryText entryText,
    String? linkedId,
    String? categoryId,
    List<String>? labelIds,
    bool? private,
    String? id,
    String? uuidV5Input,
  }) => logic.createTaskEntryImpl(
    data: data,
    entryText: entryText,
    linkedId: linkedId,
    categoryId: categoryId,
    labelIds: labelIds,
    private: private,
    id: id,
    uuidV5Input: uuidV5Input,
  );

  Future<AiResponseEntry?> createAiResponseEntry({
    required AiResponseData data,
    DateTime? dateFrom,
    String? linkedId,
    String? categoryId,
    String? id,
  }) => logic.createAiResponseEntryImpl(
    data: data,
    dateFrom: dateFrom,
    linkedId: linkedId,
    categoryId: categoryId,
    id: id,
  );

  Future<JournalEvent?> createEventEntry({
    required EventData data,
    required EntryText entryText,
    String? linkedId,
    String? categoryId,
    DateTime? dateFrom,
    DateTime? dateTo,
    bool? private,
    Geolocation? geolocation,
  }) => logic.createEventEntryImpl(
    data: data,
    entryText: entryText,
    linkedId: linkedId,
    categoryId: categoryId,
    dateFrom: dateFrom,
    dateTo: dateTo,
    private: private,
    geolocation: geolocation,
  );

  /// Links [fromId] to [toId]; false when nothing was written, as the link is
  /// there already or [precondition], which runs in the write's transaction,
  /// does not hold. Without one, a link that was removed comes back.
  Future<bool> createLink({
    required String fromId,
    required String toId,
    bool collapsed = false,
    bool hidden = false,
    EntryLinkType linkType = EntryLinkType.basic,
    Future<bool> Function()? precondition,
    Set<String> alsoNotify = const {},
  }) async {
    // Creation-time cycle guard (ADR 0042 §5), checked here as a fast path
    // before a clock is reserved, and again inside the write's transaction
    // below (ADR 0106). A cycle can still be created by concurrent offline
    // writes on two devices; the readers report it (`findBlockersInCycle`).
    final guardCycle = linkType == EntryLinkType.blocks;
    if (guardCycle &&
        await wouldCreateBlocksCycle(fromId: fromId, toId: toId)) {
      return false;
    }

    // Invariant: once the link upsert hits disk, the VC counter is claimed on
    // disk and MUST commit. If the upsert reports "no row changed", the
    // counter has no payload and must be burnt instead.
    return vectorClockService.withVcScope<bool>(
      () async {
        final now = DateTime.now();

        // The link's derived id, or the next version of a removed or hidden
        // row of the same link (see [linkCreationBase]). None when the link
        // is already live here.
        final base = await linkCreationBase(
          journalDb,
          fromId: fromId,
          toId: toId,
          type: entryLinkTypeDbName(linkType),
        );
        if (base == null) return false;
        final (:id, :predecessor) = base;

        final link = linkType.buildLink(
          id: id,
          fromId: fromId,
          toId: toId,
          createdAt: now,
          updatedAt: linkEditTimestamp(predecessor, now),
          hidden: hidden,
          collapsed: collapsed,
          vectorClock: await vectorClockService.getNextVectorClock(
            previous: predecessor?.vectorClock,
            payload: (id: id, type: SyncSequencePayloadType.entryLink),
          ),
        );

        // The check before the write ran outside any transaction, so another
        // writer on this device — the user and the task agent's link tool —
        // can have stored a link since that closes a cycle with this one.
        // Checked again in the write's transaction, the check and the write
        // are one step (ADR 0106).
        Future<bool> isRefused() async =>
            guardCycle &&
                await wouldCreateBlocksCycle(fromId: fromId, toId: toId) ||
            precondition != null && !await precondition();
        final res = guardCycle || precondition != null
            ? await journalDb.transaction(
                () async =>
                    await isRefused() ? 0 : journalDb.upsertEntryLink(link),
              )
            : await journalDb.upsertEntryLink(link);
        if (res == 0) return false;
        updateNotifications.notify({
          link.fromId,
          link.toId,
          linkNotification,
          ...alsoNotify,
        });

        try {
          await outboxService.enqueueMessage(
            SyncMessage.entryLink(
              entryLink: link,
              status: predecessor == null
                  ? SyncEntryStatus.initial
                  : SyncEntryStatus.update,
            ),
          );
        } catch (exception, stackTrace) {
          // Swallow to preserve the commit-on-write invariant: the VC is
          // already baked into the persisted link row and must not be
          // rewound just because the outbox write failed transiently.
          loggingService.error(
            LogDomain.sync,
            exception,
            message:
                'outbox enqueue failed after createLink; VC already committed',
            stackTrace: stackTrace,
            subDomain: 'createLink.enqueue',
          );
        }
        return true;
      },
      commitWhen: (created) => created,
    );
  }

  Future<bool?> createDbEntity(
    JournalEntity journalEntity, {
    bool shouldAddGeolocation = true,
    bool enqueueSync = true,
    String? linkedId,
    bool linkCollapsed = false,
    Future<bool> Function()? precondition,
  }) async {
    // Set once the entity write *and* any requested link have landed, so the
    // catch below can tell those failures from ancillary post-commit work
    // that threw. Once the row and its link are in the database the create
    // succeeded, whatever the badge update or geolocation call does
    // afterwards — reporting failure there leaves the caller believing
    // nothing was stored and retrying into a duplicate.
    bool? applied;
    try {
      JournalEntity? linked;
      Set<String>? affectedIds;

      final saved = await vectorClockService.withVcScope<bool?>(
        () async {
          if (linkedId != null) {
            linked = await journalDb.journalEntityById(linkedId);
          }

          final withContext = journalEntity.copyWith(
            meta: journalEntity.meta.copyWith(
              // Fall back to what the entity already carries. Written as a
              // bare `linked?.meta.private`, a link-free write passed an
              // explicit null into copyWith and *erased* privacy the caller
              // had set — so a task built private persisted public. A linked
              // parent still wins when it has an opinion, which is the
              // original intent.
              private: linked?.meta.private ?? journalEntity.meta.private,
              categoryId: journalEntity.categoryId ?? linked?.categoryId,
            ),
          );

          final res = await journalDb.updateJournalEntity(
            withContext,
            overwrite: false,
            precondition: precondition,
          );

          final saved = res.applied;

          if (!saved) {
            await vectorClockService.burnUnboundVectorClock(
              withContext.meta.vectorClock,
              reason: 'createDbEntity write rejected id=${withContext.id}',
            );
          }

          if (saved && enqueueSync) {
            try {
              await outboxService.enqueueMessage(
                SyncMessage.journalEntity(
                  id: journalEntity.id,
                  vectorClock: withContext.meta.vectorClock,
                  jsonPath: relativeEntityPath(journalEntity),
                  status: SyncEntryStatus.initial,
                  originatingHostId: await vectorClockService.getHost(),
                ),
              );
            } catch (exception, stackTrace) {
              // Local write already committed the counter to disk — do not
              // let an outbox failure trigger a release that would re-hand
              // the counter to a different entity. Log and move on; the
              // receiver will observe a transient gap that backfill fills.
              loggingService.error(
                LogDomain.sync,
                exception,
                message:
                    'outbox enqueue failed after createDbEntity; '
                    'VC already committed',
                stackTrace: stackTrace,
                subDomain: 'createDbEntity.enqueue',
              );
            }
          }

          affectedIds = withContext.affectedIds;

          if (linkedId != null) {
            affectedIds!.add(linkedId);
            if (journalEntity is JournalImage) {
              affectedIds!.add(linkedPhotoNotification(linkedId));
            }
          }

          return saved;
        },
        // Commit iff the local entity write succeeded. A rejected write never
        // bound the input VC to this payload; that counter is burnt explicitly
        // above and any scoped reservations are released by commitWhen=false.
        // enqueueSync intentionally does not gate the commit: if the DB
        // accepted the row, the VC is baked into persisted state.
        commitWhen: (saved) => saved ?? false,
      );

      // A conditional creation refused by the journal has no link,
      // notifications or geolocation to publish.
      if (precondition != null && saved != true) return saved;

      // Keep link creation outside the entity VC scope. A link write claims a
      // separate counter and must be finalized by createLink's own scope even
      // when the entity write above was skipped.
      final fromId =
          linked?.meta.id ??
          // A month is no entry, yet its notes hang on its id.
          (linkedId != null && isTunnelMonthNotesId(linkedId)
              ? linkedId
              : null);
      if (fromId != null) {
        await createLink(
          fromId: fromId,
          toId: journalEntity.meta.id,
          collapsed: linkCollapsed,
          alsoNotify: {
            if (journalEntity is JournalImage) linkedPhotoNotification(fromId),
          },
        );
      }

      // Only now. A caller that asked for a link did not get what it asked
      // for if the link write threw, so that must still surface as failure —
      // the verdict is preserved for *ancillary* post-commit work (badge,
      // geolocation), not for the link itself.
      applied = saved;

      updateNotifications.notify({
        ...?affectedIds,
        labelUsageNotification,
      });

      await notificationService.updateBadge();

      if (shouldAddGeolocation) {
        logic.addGeolocation(journalEntity.id);
      }

      return saved;
    } catch (exception, stackTrace) {
      loggingService.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'createDbEntity',
      );
    }
    // null only when the write itself never reported a verdict.
    return applied;
  }
}
