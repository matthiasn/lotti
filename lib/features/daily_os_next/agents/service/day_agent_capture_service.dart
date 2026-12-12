import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/service/task_agent_assignment.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_reconcile_models.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_reads.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_corpus_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_triage_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';
import 'package:uuid/uuid.dart';

part 'day_agent_capture_service_tools.dart';

const _uuid = Uuid();
const _overdueLookbackDays = 7;

/// Task creation seam for capture-derived NEW items.
typedef DayAgentTaskFactory = Future<Task?> Function({
  required String title,
  required String categoryId,
  required DateTime now,
  int? estimateMinutes,
  DateTime? due,
  String? profileId,
  String? id,
});

/// Backend implementation for Daily OS capture and reconcile tools.
///
/// Owns the capture/parse/link pipeline directly (heavily entangled with the
/// shared instance state) and delegates the cohesive corpus-matching and
/// reconcile-triage flows to the [DayAgentCorpusService] and
/// [DayAgentTriageService] collaborators. Public methods stay one-line
/// delegators so mocks of the service still intercept the surface.
class DayAgentCaptureService {
  /// Creates a capture/reconcile service and wires its collaborators.
  new({
    required this.agentRepository,
    required this.syncService,
    required this.journalDb,
    required this.journalRepository,
    required this.fts5Db,
    required this.outbox,
    required this.domainLogger,
    DayAgentTaskFactory? taskFactory,
    this.taskAgentService,
    this.onPersistedStateChanged,
    this.nudgeProcessing,
  }) : _taskFactory = taskFactory ?? defaultDayAgentTaskFactory,
       _reads = DayAgentCaptureReads(agentRepository: agentRepository) {
    _corpus = DayAgentCorpusService(
      journalDb: journalDb,
      fts5Db: fts5Db,
      reads: _reads,
    );
    _triage = DayAgentTriageService(
      journalDb: journalDb,
      journalRepository: journalRepository,
      reads: _reads,
      onPersistedStateChanged: onPersistedStateChanged,
    );
  }

  /// Agent entity/link repository.
  final AgentRepository agentRepository;

  /// Sync-aware agent writer.
  final AgentSyncService syncService;

  /// Journal DB used for task reads.
  final JournalDb journalDb;

  /// Journal repository used for task mutations.
  final JournalRepository journalRepository;

  /// FTS index used by `match_to_corpus`.
  final Fts5Db fts5Db;

  /// Durable job outbox capture parsing is enqueued on (ADR 0032 phase 1):
  /// the `parseCapture` job survives restarts, and its executor enqueues the
  /// actual wake when the job runs.
  final DayProcessingOutboxRepository outbox;

  /// Structured logger.
  final DomainLogger domainLogger;

  /// Pokes the day-processing runtime to drain newly enqueued jobs
  /// immediately instead of waiting for its next scheduled pass. Deferred
  /// (not the runtime itself) to keep construction acyclic — the runtime's
  /// executor depends on this service.
  final void Function()? nudgeProcessing;

  final DayAgentTaskFactory _taskFactory;

  /// Optional task-agent service used to auto-assign a category default agent
  /// when `create_task_from_phrase` materialises a real task.
  final TaskAgentService? taskAgentService;

  /// Callback fired when persisted state changes.
  final void Function(String id)? onPersistedStateChanged;

  final DayAgentCaptureReads _reads;
  late final DayAgentCorpusService _corpus;
  late final DayAgentTriageService _triage;

  /// Executes a non-foundation day-agent tool.
  Future<DayAgentDirectToolResult> executeTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required String toolName,
    required Map<String, dynamic> args,
  }) async {
    try {
      final data = switch (toolName) {
        DayAgentToolNames.submitCapture => await _submitCaptureTool(
          agentId,
          args,
        ),
        DayAgentToolNames.parseCaptureToItems => await _parseCaptureTool(
          agentId,
          args,
        ),
        DayAgentToolNames.matchToCorpus => await _matchToCorpusTool(
          agentId,
          args,
        ),
        DayAgentToolNames.linkCapturePhraseToTask => await _linkTool(args),
        DayAgentToolNames.breakCaptureLink => await _breakLinkTool(args),
        DayAgentToolNames.surfacePendingDecisions =>
          await _surfacePendingDecisionsTool(agentId, args),
        DayAgentToolNames.applyTriage => await _applyTriageTool(agentId, args),
        DayAgentToolNames.createTaskFromPhrase =>
          await _createTaskFromPhraseTool(
            agentId: agentId,
            args: args,
          ),
        _ => throw DayAgentCaptureException('unknown tool "$toolName"'),
      };
      return DayAgentDirectToolResult.success(data);
    } on DayAgentCaptureException catch (e) {
      return DayAgentDirectToolResult.failure(e.message);
    } catch (e, s) {
      domainLogger.error(
        LogDomain.agentWorkflow,
        e,
        message: 'day-agent capture tool failed',
        stackTrace: s,
      );
      return DayAgentDirectToolResult.failure(e.toString());
    }
  }

  /// Writes a submitted capture and enqueues its durable parse job.
  ///
  /// [dayId] is the selected planning workspace. It is intentionally
  /// independent of [capturedAt], because Activity may reuse a retained
  /// recording while the user is viewing another calendar day.
  Future<CaptureEntity> submitCapture({
    required String agentId,
    required String transcript,
    required String dayId,
    DateTime? capturedAt,
    String? audioRef,
  }) async {
    final trimmed = transcript.trim();
    if (trimmed.isEmpty) {
      throw const DayAgentCaptureException('transcript must not be empty');
    }

    final now = clock.now();
    final effectiveCapturedAt = capturedAt ?? now;
    final capture = AgentDomainEntity.capture(
      id: 'capture_${_uuid.v4()}',
      agentId: agentId,
      transcript: trimmed,
      capturedAt: effectiveCapturedAt,
      createdAt: now,
      vectorClock: null,
      // Stamp the day workspace explicitly (ADR 0022) so the capture
      // is queryable by day and a parse wake can resolve its day from
      // the capture even when one planner owns many days.
      dayId: dayId,
      audioRef: blankToNull(audioRef),
    ) as CaptureEntity;

    await syncService.runInTransaction(() async {
      await syncService.upsertEntity(capture);
    });

    // Emit the day workspace too (ADR 0022): post-cutover the agentId is the
    // shared planner, so day-keyed providers (capturesForDateProvider) refresh
    // on `dayId`, not the agent id.
    onPersistedStateChanged
      ?..call(agentId)
      ..call(captureDayId(capture))
      ..call(capture.id);

    // Durable parse intent (ADR 0032 phase 1): the job survives restarts;
    // when it runs, the executor resolves the owning agent and enqueues the
    // actual wake, partitioned by the capture's day workspace. One job per
    // capture, so a second capture for the same day never drops the first's
    // still-pending parse.
    await outbox.enqueueParseCapture(
      dayId: captureDayId(capture),
      captureId: capture.id,
    );
    nudgeProcessing?.call();

    return capture;
  }

  /// Fetch a capture by ID.
  Future<CaptureEntity?> getCapture(String captureId) async {
    final entity = await agentRepository.getEntity(captureId);
    return entity?.mapOrNull(capture: (capture) => capture);
  }

  /// Re-enqueues parsing for an already durable capture.
  ///
  /// This is the restart-safe manual continuation path used by Activity: the
  /// capture remains the durable user intent even if the process died. A
  /// still-queued/running parse job attaches; a stuck or terminal one is
  /// re-armed by [DayProcessingOutboxRepository.enqueueParseCapture]. A
  /// successful explicit-empty parse is complete too, so it is recognized by
  /// the capture's durable `parseCompletedAt` marker or its independent
  /// completion link rather than re-running inference whenever Activity
  /// reopens it.
  Future<bool> retryCapture(String captureId) async {
    final entity = await agentRepository.getEntity(captureId);
    if (entity is! CaptureEntity || entity.deletedAt != null) return false;
    if (await _hasSuccessfulCaptureParse(entity)) {
      return true;
    }
    await outbox.enqueueParseCapture(
      dayId: captureDayId(entity),
      captureId: entity.id,
    );
    nudgeProcessing?.call();
    return true;
  }

  /// Whether [captureId] has a successful persisted parse, including an
  /// explicit empty result.
  ///
  /// A deleted capture is terminal too: a recovered parse job must not retry
  /// user intent that was removed while the job was queued.
  ///
  /// The independent basic-link artifact survives marker-less legacy row
  /// rewrites regardless of sync delivery order. Existing parsed items remain
  /// a compatibility signal for captures written before either completion
  /// artifact existed.
  Future<bool> hasCompletedCaptureParse(String captureId) async {
    final capture = await getCapture(captureId);
    if (capture == null) return false;
    if (capture.deletedAt != null) return true;
    return _hasSuccessfulCaptureParse(capture);
  }

  /// Checks every successful-parse artifact, newest to oldest.
  Future<bool> _hasSuccessfulCaptureParse(CaptureEntity capture) async {
    if (capture.parseCompletedAt != null) return true;
    final completionLink = await agentRepository.getLinkById(
      _captureParseCompletionLinkId(capture.id),
    );
    if (completionLink is BasicAgentLink &&
        completionLink.deletedAt == null &&
        completionLink.fromId == capture.id &&
        completionLink.toId == capture.id) {
      return true;
    }
    return (await parsedItemsForCapture(capture.id)).isNotEmpty;
  }

  /// Fetch parsed items linked to [captureId], oldest first.
  Future<List<ParsedItemEntity>> parsedItemsForCapture(String captureId) async {
    final links = await agentRepository.getLinksFrom(
      captureId,
      type: AgentLinkTypes.captureToParsedItem,
    );
    if (links.isEmpty) return const <ParsedItemEntity>[];

    final entities = await agentRepository.getEntitiesByIds(
      links.map((link) => link.toId),
    );
    final items =
        [
          for (final entity in entities.values)
            if (entity is ParsedItemEntity) entity,
        ]..sort((a, b) {
          final byCreatedAt = a.createdAt.compareTo(b.createdAt);
          if (byCreatedAt != 0) return byCreatedAt;
          return a.id.compareTo(b.id);
        });
    return items;
  }

  /// Build the bounded task corpus embedded in capture-triggered wakes;
  /// see [DayAgentCorpusService].
  Future<List<Map<String, Object?>>> buildTaskCorpusSnapshot({
    required Set<String> allowedCategoryIds,
    required DateTime day,
    int limit = DayAgentCorpusService.maxCorpusTasks,
    TaskDependencyResolver? dependencyResolver,
  }) => _corpus.buildTaskCorpusSnapshot(
    allowedCategoryIds: allowedCategoryIds,
    day: day,
    limit: limit,
    dependencyResolver: dependencyResolver,
  );

  /// Finds existing tasks that may match a capture phrase;
  /// see [DayAgentCorpusService].
  Future<List<DayAgentCorpusMatch>> matchToCorpus({
    required String agentId,
    required String phrase,
    String? categoryHint,
  }) => _corpus.matchToCorpus(
    agentId: agentId,
    phrase: phrase,
    categoryHint: categoryHint,
  );

  /// Persist parsed items emitted by the inference tool.
  Future<List<ParsedItemEntity>> persistParsedItems({
    required String agentId,
    required String captureId,
    required List<Object?> rawItems,
  }) async {
    final identity = await _requireIdentity(agentId);
    final capture = await getCapture(captureId);
    // Ownership spans the ADR 0032 cutover: a coordinator-owned capture must
    // stay parseable by the day's agent (and vice versa) — otherwise a
    // cross-device ownership race leaves the capture visible in the panel
    // but permanently unparseable, with retryCapture re-enqueueing a job
    // that can never succeed.
    if (capture == null ||
        !canReadDailyOsDayArtifact(
          readerAgentId: agentId,
          ownerAgentId: capture.agentId,
          dayId: captureDayId(capture),
        )) {
      throw DayAgentCaptureException('capture $captureId not found');
    }

    final now = clock.now();
    final parsedItems = <ParsedItemEntity>[];
    final taskLinks = <AgentLink>[];

    for (final raw in rawItems) {
      final item = await _parseModelItem(
        agentId: agentId,
        captureId: captureId,
        raw: raw,
        allowedCategoryIds: identity.allowedCategoryIds,
        now: now,
      );
      if (item == null) continue;
      parsedItems.add(item.entity);
      if (item.taskLink != null) taskLinks.add(item.taskLink!);
    }

    if (rawItems.isNotEmpty && parsedItems.isEmpty) {
      throw const DayAgentCaptureException(
        'items contained no valid entries in the agent category scope',
      );
    }

    await syncService.runInTransaction(() async {
      // Inference may take long enough for another device or the user to
      // update/delete the capture. Re-read inside the write transaction so
      // this whole-row update preserves the latest fields and never revives a
      // tombstone from the stale pre-inference snapshot.
      final currentCapture = await getCapture(captureId);
      if (currentCapture == null ||
          currentCapture.deletedAt != null ||
          !canReadDailyOsDayArtifact(
            readerAgentId: agentId,
            ownerAgentId: currentCapture.agentId,
            dayId: captureDayId(currentCapture),
          )) {
        throw DayAgentCaptureException('capture $captureId not found');
      }
      await _softDeleteExistingParsedItems(captureId, now);
      await syncService.upsertEntity(
        currentCapture.copyWith(parseCompletedAt: now),
      );
      // A basic self-link is the delivery-order-independent completion
      // artifact. Peers predating parseCompletedAt already understand and
      // preserve this oldest link variant, while parsedItemsForCapture ignores
      // it because it only reads captureToParsedItem links.
      await syncService.upsertLink(
        AgentLink.basic(
          id: _captureParseCompletionLinkId(captureId),
          fromId: captureId,
          toId: captureId,
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
        ),
      );
      for (final parsedItem in parsedItems) {
        await syncService.upsertEntity(parsedItem);
        await syncService.upsertLink(
          AgentLink.captureToParsedItem(
            id:
                'capture_to_parsed_item:${parsedItem.captureId}:'
                '${parsedItem.id}',
            fromId: parsedItem.captureId,
            toId: parsedItem.id,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        );
      }
      for (final link in taskLinks) {
        await syncService.upsertLink(link);
      }
    });

    onPersistedStateChanged
      ?..call(agentId)
      ..call(captureId);
    return parsedItems;
  }

  /// Returns pending decisions for one day.
  Future<List<DayAgentPendingItem>> surfacePendingDecisions({
    required String agentId,
    required String dayId,
  }) async {
    final identity = await _requireIdentity(agentId);
    final day = _dateFromDayId(dayId);
    if (day == null) {
      throw DayAgentCaptureException('invalid dayId "$dayId"');
    }

    final dayStart = localDay(day);
    final dueToday = await journalDb.getTasksDueOn(dayStart);
    final dueOnOrBefore = await journalDb.getTasksDueOnOrBefore(dayStart);
    final overdueCutoff = dayStart.subtract(
      const Duration(days: _overdueLookbackDays),
    );
    final overdue = dueOnOrBefore.where((task) {
      final due = task.data.due;
      return due != null &&
          due.isBefore(dayStart) &&
          !due.isBefore(overdueCutoff);
    });
    final inProgress = await journalDb.getInProgressTasks(
      categoryIds: identity.allowedCategoryIds,
    );
    final missedRecurring = await journalDb.getMissedRecurringTasks(
      asOf: dayStart,
      categoryIds: identity.allowedCategoryIds,
    );

    final items = <DayAgentPendingItem>[
      for (final task in overdue)
        if (categoryAllowed(task.meta.categoryId, identity.allowedCategoryIds))
          pendingItemFromTask(task, DayAgentPendingKind.overdue),
      for (final task in inProgress)
        if (categoryAllowed(task.meta.categoryId, identity.allowedCategoryIds))
          pendingItemFromTask(task, DayAgentPendingKind.inProgress),
      for (final task in missedRecurring)
        if (categoryAllowed(task.meta.categoryId, identity.allowedCategoryIds))
          pendingItemFromTask(task, DayAgentPendingKind.missedRecurring),
      for (final task in dueToday)
        if (categoryAllowed(task.meta.categoryId, identity.allowedCategoryIds))
          pendingItemFromTask(task, DayAgentPendingKind.dueToday),
    ];
    return dedupeAndSortPendingItems(items);
  }

  /// Applies one reconcile triage action to a task;
  /// see [DayAgentTriageService].
  Future<Task> applyTriage({
    required String agentId,
    required String taskId,
    required String action,
    DateTime? deferTo,
  }) => _triage.applyTriage(
    agentId: agentId,
    taskId: taskId,
    action: action,
    deferTo: deferTo,
  );

  /// Links a parsed capture item to an existing task.
  Future<ParsedItemEntity> linkCapturePhraseToTask({
    required String captureItemId,
    required String taskId,
  }) async {
    final parsedItem = await _requireParsedItem(captureItemId);
    final task = await _requireTask(taskId);
    final now = clock.now();
    final updated = parsedItem.copyWith(
      matchedTaskId: task.id,
      categoryId: task.meta.categoryId ?? parsedItem.categoryId,
      kind: parsedItem.kind == ParsedItemKind.newTask
          ? ParsedItemKind.matched
          : parsedItem.kind,
      confidence: ParsedItemConfidence.high,
      lowConfidence: false,
    );

    await syncService.runInTransaction(() async {
      await _softDeleteTaskLinksForParsedItem(captureItemId, now);
      await syncService.upsertEntity(updated);
      await syncService.upsertLink(
        AgentLink.parsedItemToTask(
          id: 'parsed_item_to_task:$captureItemId:$taskId',
          fromId: captureItemId,
          toId: taskId,
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
        ),
      );
    });

    onPersistedStateChanged
      ?..call(parsedItem.agentId)
      ..call(parsedItem.captureId)
      ..call(captureItemId);
    return updated;
  }

  /// Removes the active task link from a parsed capture item.
  Future<ParsedItemEntity> breakCaptureLink(String captureItemId) async {
    final parsedItem = await _requireParsedItem(captureItemId);
    final now = clock.now();
    final updated = parsedItem.copyWith(
      matchedTaskId: null,
      kind: ParsedItemKind.newTask,
      confidence: ParsedItemConfidence.low,
      lowConfidence: false,
    );

    await syncService.runInTransaction(() async {
      await _softDeleteTaskLinksForParsedItem(captureItemId, now);
      await syncService.upsertEntity(updated);
    });

    onPersistedStateChanged
      ?..call(parsedItem.agentId)
      ..call(parsedItem.captureId)
      ..call(captureItemId);
    return updated;
  }

  Future<void> _softDeleteExistingParsedItems(
    String captureId,
    DateTime now,
  ) async {
    final links = await agentRepository.getLinksFrom(
      captureId,
      type: AgentLinkTypes.captureToParsedItem,
    );
    if (links.isEmpty) return;

    final entitiesById = await agentRepository.getEntitiesByIds(
      links.map((link) => link.toId),
    );
    for (final link in links) {
      await syncService.upsertLink(link.softDeleted(now));
    }
    for (final entity in entitiesById.values) {
      if (entity is ParsedItemEntity) {
        await _softDeleteTaskLinksForParsedItem(entity.id, now);
        await syncService.upsertEntity(entity.copyWith(deletedAt: now));
      }
    }
  }

  Future<void> _softDeleteTaskLinksForParsedItem(
    String parsedItemId,
    DateTime now,
  ) async {
    final links = await agentRepository.getLinksFrom(
      parsedItemId,
      type: AgentLinkTypes.parsedItemToTask,
    );
    for (final link in links) {
      await syncService.upsertLink(link.softDeleted(now));
    }
  }

  Future<AgentIdentityEntity> _requireIdentity(String agentId) =>
      _reads.requireIdentity(agentId);

  Future<ParsedItemEntity> _requireParsedItem(String parsedItemId) async {
    final entity = await agentRepository.getEntity(parsedItemId);
    if (entity is ParsedItemEntity) return entity;
    throw DayAgentCaptureException('parsed item $parsedItemId not found');
  }

  Future<Task> _requireTask(String taskId) async {
    final task = await _taskOrNull(taskId);
    if (task != null) return task;
    throw DayAgentCaptureException('task $taskId not found');
  }

  Future<Task?> _taskOrNull(String taskId) async {
    final entity = await journalDb.journalEntityById(taskId);
    return entity is Task ? entity : null;
  }
}

String _captureParseCompletionLinkId(String captureId) =>
    'capture_parse_completion:$captureId';

/// JSON-string result for direct day-agent tools.
class DayAgentDirectToolResult {
  const new _({
    required this.success,
    required this.output,
  });

  /// Successful result.
  factory success(Map<String, Object?> data) {
    return DayAgentDirectToolResult._(
      success: true,
      output: const JsonEncoder.withIndent('  ').convert(data),
    );
  }

  /// Failed result.
  factory failure(String error) {
    return DayAgentDirectToolResult._(
      success: false,
      output: 'Error: $error',
    );
  }

  /// Whether the tool completed successfully.
  final bool success;

  /// Tool response text.
  final String output;
}

/// Validation failure for capture/reconcile tools.
class DayAgentCaptureException implements Exception {
  /// Creates a capture/reconcile validation failure.
  const new(this.message);

  /// User/model-visible message.
  final String message;
}

class _ParsedItemWithLink {
  const new({
    required this.entity,
    required this.taskLink,
  });

  final ParsedItemEntity entity;
  final AgentLink? taskLink;
}

// -----------------------------------------------------------------------------
// Pure arg-parsing/task-shaping helpers local to the capture tool dispatch.
// -----------------------------------------------------------------------------

Map<String, Object?> _parsedItemJson(ParsedItemEntity item) => {
  'id': item.id,
  'captureId': item.captureId,
  'kind': item.kind.name,
  'title': item.title,
  'categoryId': item.categoryId,
  'confidence': item.confidence.name,
  'confidenceScore': item.confidenceScore,
  'lowConfidence': item.lowConfidence,
  'spokenPhrase': item.spokenPhrase,
  'matchedTaskId': item.matchedTaskId,
  'estimateMinutes': item.estimateMinutes,
  'timeAnchor': item.timeAnchor,
  'proposedUpdate': item.proposedUpdate,
};

double _requiredScore(Map<String, dynamic> args) {
  final raw = args['confidenceScore'] ?? args['confidence'];
  final score = raw is num ? raw.toDouble() : null;
  if (score == null || score.isNaN || score < 0 || score > 1) {
    throw const DayAgentCaptureException(
      'confidenceScore must be a number between 0 and 1',
    );
  }
  return score;
}

String _requiredString(Map<String, dynamic> args, String key) {
  final value = _optionalString(args[key]);
  if (value == null) {
    throw DayAgentCaptureException('$key must not be empty');
  }
  return value;
}

String? _optionalString(Object? value) {
  if (value is! String) return null;
  return blankToNull(value);
}

int? _optionalInt(Object? value) {
  if (value is int) return value;
  if (value is num && value.isFinite && value % 1 == 0) return value.toInt();
  return null;
}

DateTime? _optionalDateTime(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) return null;
  return DateTime.tryParse(raw.trim());
}

/// The due date a `dueAnchor` names — `today`, `tomorrow` or an ISO-8601
/// date-time — relative to [now]; null for none. Throws
/// [DayAgentCaptureException] for anything else.
DateTime? dueFromAnchor(String? raw, DateTime now) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  final due = switch (trimmed.toLowerCase()) {
    'today' => endOfDay(now),
    'tomorrow' => endOfDay(now.dateOnly.addCalendarDays(1)),
    _ => _parseDueDate(trimmed),
  };
  if (due == null) {
    // Surfacing this as a structured failure (rather than silently dropping
    // the anchor) prevents `create_task_from_phrase` from persisting an
    // undated task when the model produces a malformed `dueAnchor`.
    throw DayAgentCaptureException(
      'dueAnchor must be "today", "tomorrow", or a valid ISO-8601 '
      'date-time; got "$raw"',
    );
  }
  return due;
}

// DateTime.tryParse normalizes impossible dates. Check the original calendar
// fields before an explicit offset can shift the result to a different day.
final _isoCalendarDate = RegExp(r'^([+-]?\d{4,6})-?(\d\d)-?(\d\d)(?=[ T]|$)');

DateTime? _parseDueDate(String value) {
  final fields = _isoCalendarDate.firstMatch(value);
  if (fields == null) return null;
  final year = int.parse(fields[1]!);
  final month = int.parse(fields[2]!);
  final day = int.parse(fields[3]!);
  // Midnight UTC can be outside Dart's range even when the instant after
  // applying the supplied offset is representable.
  // Extreme six-digit years can wrap in Dart's microsecond conversion.
  // Leave the exact boundary instant to the offset-aware parser.
  if (year < -271821 || year > 275760) return null;
  final leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
  final lastDay = switch (month) {
    2 => leap ? 29 : 28,
    4 || 6 || 9 || 11 => 30,
    >= 1 && <= 12 => 31,
    _ => 0,
  };
  if (day < 1 || day > lastDay) return null;
  return DateTime.tryParse(value);
}

/// The production [DayAgentTaskFactory]: an open task through
/// [PersistenceLogic.createTaskEntry].
Future<Task?> defaultDayAgentTaskFactory({
  required String title,
  required String categoryId,
  required DateTime now,
  int? estimateMinutes,
  DateTime? due,
  String? profileId,
  String? id,
}) {
  return getIt<PersistenceLogic>().createTaskEntry(
    id: id,
    data: TaskData(
      status: TaskStatus.open(
        id: _uuid.v4(),
        createdAt: now,
        utcOffset: now.timeZoneOffset.inMinutes,
      ),
      title: title,
      statusHistory: const [],
      dateTo: now,
      dateFrom: now,
      estimate: Duration(minutes: estimateMinutes ?? 0),
      due: due,
      profileId: profileId,
    ),
    entryText: EntryText(plainText: title, markdown: title),
    categoryId: categoryId,
  );
}

DateTime? _dateFromDayId(String dayId) {
  const prefix = 'dayplan-';
  if (!dayId.startsWith(prefix)) return null;
  return DateTime.tryParse(dayId.substring(prefix.length));
}
