import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/persistence_collaborator_base.dart';
import 'package:lotti/logic/persistence_logic.dart' show PersistenceLogic;
import 'package:lotti/logic/services/geolocation_service.dart'
    show GeolocationService;
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';

/// Update, geolocation and definition entry points of [PersistenceLogic].
///
/// Owns the public `updateXxx` wrappers (routing through the facade to the
/// update-ops builders), [addGeolocation], the
/// label-preserving [updateJournalEntity], the core [updateDbEntity] writer
/// and the definition-op wrappers.
class PersistenceUpdates extends PersistenceCollaboratorBase {
  new(super.logic, super.services);

  Future<bool> updateJournalEntityText(
    String journalEntityId,
    EntryText entryText,
    DateTime dateTo,
  ) => logic.updateJournalEntityTextImpl(journalEntityId, entryText, dateTo);

  Future<bool> updateJournalEntry({
    required String journalEntityId,
    EntryText? entryText,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) => logic.updateJournalEntryImpl(
    journalEntityId: journalEntityId,
    entryText: entryText,
    dateFrom: dateFrom,
    dateTo: dateTo,
  );

  Future<Task?> updateTask({
    required String journalEntityId,
    required TaskData Function(TaskData stored) change,
    EntryText? entryText,
    bool Function(Task stored)? onlyIf,
  }) => logic.updateTaskImpl(
    journalEntityId: journalEntityId,
    change: change,
    entryText: entryText,
    onlyIf: onlyIf,
  );

  Future<bool> updateEvent({
    required String journalEntityId,
    required EventData data,
    EntryText? entryText,
  }) => logic.updateEventImpl(
    journalEntityId: journalEntityId,
    data: data,
    entryText: entryText,
  );

  /// Fire-and-forget: add geolocation to entry.
  ///
  /// Delegates to [GeolocationService.addGeolocation], which sets the
  /// geolocation on the entry as stored through the facade's `updateEntity`.
  void addGeolocation(String journalEntityId) {
    geolocationService.addGeolocation(journalEntityId, logic.updateEntity);
  }

  /// [precondition], when given, runs inside the write's transaction; the
  /// write applies only while it holds (see `updateDbEntity`).
  ///
  /// The labels written are the stored row's, whatever [metadata] carries;
  /// only a conflict's resolution, where the user chose among the labels of
  /// two versions, turns [keepStoredLabels] off (ADR 0224).
  Future<bool> updateJournalEntity(
    JournalEntity journalEntity,
    Metadata metadata, {
    Future<bool> Function()? precondition,
    bool keepStoredLabels = true,
  }) async {
    try {
      // Wrap the whole update chain in a VC scope so the counter reserved
      // inside [updateMetadata] rolls back whenever the downstream write is
      // rejected (applied=false) or throws. Nested [withVcScope] calls from
      // [updateDbEntity] participate in this outer scope.
      return await vectorClockService.withVcScope<bool>(
        () async {
          // Preserve existing labels to avoid races with concurrent label
          // assignments. Label changes should go through LabelsRepository;
          // general updates should not override meta.labelIds based on a
          // stale in-memory entity. The stored row is read with its soft
          // deletion, as a resolution over a deletion made here needs it.
          JournalEntity? current;
          try {
            current = await journalDb.journalEntityByIdIncludingDeleted(
              journalEntity.id,
            );
          } catch (_) {
            // If we can't fetch current (e.g., in tests without a stub),
            // proceed without preservation.
            current = null;
          }
          final updatedMeta = await logic.updateMetadata(metadata);
          final labelIds = keepStoredLabels
              ? current?.meta.labelIds
              : metadata.labelIds;
          // A task keeps the agent changes its stored row records as
          // applied (ADR 0098), and its pull request tracking, whatever copy
          // the caller read.
          final written = switch ((journalEntity, current)) {
            (final Task task, final Task stored) => task.copyWith(
              data: task.data
                  .withEffectsOf(stored.data)
                  .withTrackingOf(stored.data),
            ),
            _ => journalEntity,
          };
          final entityWithUpdatedMeta = written.copyWith(
            meta: updatedMeta.copyWith(labelIds: labelIds),
          );
          Future<void> Function()? beforeNotify;
          if (entityWithUpdatedMeta is Task) {
            final task = entityWithUpdatedMeta;
            final priorityChanged =
                current is! Task || current.data.priority != task.data.priority;
            if (priorityChanged) {
              beforeNotify = () => journalDb.updateTaskPriorityColumn(
                id: task.id,
                priority: task.data.priority.short,
                rank: task.data.priority.rank,
              );
            }
          }
          final applied =
              (await logic.updateDbEntity(
                entityWithUpdatedMeta,
                beforeNotify: beforeNotify,
                precondition: precondition,
              )) ??
              false;
          if (applied) {
            await journalDb.addLabeled(entityWithUpdatedMeta);
          }
          return applied;
        },
        commitWhen: (applied) => applied,
      );
    } catch (exception, stackTrace) {
      loggingService.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'updateJournalEntity',
      );
      return false;
    }
  }

  Future<bool?> updateDbEntity(
    JournalEntity journalEntity, {
    String? linkedId,
    bool enqueueSync = true,
    Future<void> Function()? beforeNotify,
    Future<bool> Function()? precondition,
  }) async {
    try {
      return await vectorClockService.withVcScope<bool?>(
        () async {
          final updateResult = await journalDb.updateJournalEntity(
            journalEntity,
            fromThisDevice: true,
            precondition: precondition,
          );
          final applied = updateResult.applied;

          if (!applied) {
            // The incoming entity carries a VC counter that was reserved by
            // the caller (typically via [updateMetadata]) BEFORE entering
            // this scope, so the scope itself has nothing to release on
            // rejection. Burn it explicitly so the counter does not linger
            // as plain `reserved`, outside the startup recovery path.
            await vectorClockService.burnUnboundVectorClock(
              journalEntity.meta.vectorClock,
              reason: 'updateDbEntity write rejected id=${journalEntity.id}',
            );
            return false;
          }

          if (beforeNotify != null) {
            try {
              await beforeNotify();
            } catch (exception, stackTrace) {
              loggingService.error(
                LogDomain.persistence,
                exception,
                stackTrace: stackTrace,
                subDomain: 'updateDbEntity.beforeNotify',
              );
            }
          }

          // Include parent linked entry IDs so that agents subscribed to a
          // parent (e.g. a task) are notified when a child entry is edited.
          // Parent IDs are wrapped with [propagatedNotification] so the
          // wake orchestrator can distinguish "the parent itself was
          // edited" (direct match → 120 s throttle) from "a child of the
          // parent was edited" (propagated match → defer to next 06:00).
          // UI providers continue to react to either form via the parent
          // ID matching helpers.
          var parentIds = await journalDb
              .parentLinkedEntityIds(journalEntity.id)
              .get();
          if (parentIds.isNotEmpty) {
            // The query leaves goal links out by their type (ADR 0194).
            // One an older build stored as a basic link is known only by
            // its derived id, so it is left out here.
            final goalIds = await journalDb.goalLinkSources(journalEntity.id);
            if (goalIds.isNotEmpty) {
              parentIds = [
                for (final id in parentIds)
                  if (!goalIds.contains(id)) id,
              ];
            }
          }

          // When running inside an agent execution zone, route the
          // notification through notifyUiOnly so the wake orchestrator
          // does not re-trigger the agent on its own writes.
          final ids = {
            ...journalEntity.affectedIds,
            ?linkedId,
            ...parentIds,
            for (final id in parentIds) propagatedNotification(id),
            if (journalEntity is JournalImage)
              for (final id in parentIds) linkedPhotoNotification(id),
            labelUsageNotification,
          };
          if (isAgentExecution) {
            updateNotifications.notifyUiOnly(ids);
          } else {
            updateNotifications.notify(ids);
          }

          if (enqueueSync) {
            try {
              await outboxService.enqueueMessage(
                SyncMessage.journalEntity(
                  id: journalEntity.id,
                  vectorClock: journalEntity.meta.vectorClock,
                  jsonPath: relativeEntityPath(journalEntity),
                  status: SyncEntryStatus.update,
                  originatingHostId: await vectorClockService.getHost(),
                ),
              );
            } catch (exception, stackTrace) {
              // See [createDbEntity]: once the DB accepted the row, the VC
              // is claimed on disk. An outbox failure here must NOT release
              // the counter (that would let a subsequent reservation reuse
              // the same counter for a different entity).
              loggingService.error(
                LogDomain.sync,
                exception,
                message:
                    'outbox enqueue failed after updateDbEntity; '
                    'VC already committed',
                stackTrace: stackTrace,
                subDomain: 'updateDbEntity.enqueue',
              );
            }
          }

          await notificationService.updateBadge();

          return applied;
        },
        // Commit iff the local write actually landed. applied=false is the
        // VC comparison rejecting a stale/concurrent update (e.g. an
        // incoming sync already advanced this entity) — the row on disk
        // never took the reserved counter, so a rewind is safe. When
        // applied=true the VC is baked into the persisted row and MUST
        // commit, even if enqueueSync=false or the outbox enqueue above
        // threw.
        commitWhen: (applied) => applied ?? false,
      );
    } catch (exception, stackTrace) {
      loggingService.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'updateDbEntity',
      );
    }
    return null;
  }

  Future<int> upsertEntityDefinition(EntityDefinition entityDefinition) =>
      logic.upsertEntityDefinitionImpl(entityDefinition);

  Future<int> upsertDashboardDefinition(DashboardDefinition dashboard) =>
      logic.upsertDashboardDefinitionImpl(dashboard);

  Future<void> setConfigFlag(ConfigFlag configFlag) =>
      logic.setConfigFlagImpl(configFlag);

  Future<int> deleteDashboardDefinition(DashboardDefinition dashboard) =>
      logic.deleteDashboardDefinitionImpl(dashboard);
}
