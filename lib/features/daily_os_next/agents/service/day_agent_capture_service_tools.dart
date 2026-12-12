part of 'day_agent_capture_service.dart';

/// Direct-tool dispatch handlers for [DayAgentCaptureService] (driven by
/// its `executeTool`): they parse the JSON tool args, call the service's
/// typed capture/parse/match/triage methods, and shape the result map.
/// Kept in a private extension (not a helper class) because they reach the
/// service's private internals (`_taskFactory`, `_requireIdentity`, etc.).
extension _DayAgentCaptureToolHandlers on DayAgentCaptureService {
  Future<Map<String, Object?>> _submitCaptureTool(
    String agentId,
    Map<String, dynamic> args,
  ) async {
    final transcript = _requiredString(args, 'transcript');
    final rawCapturedAt = args['capturedAt'];
    final parsedCapturedAt = _optionalDateTime(rawCapturedAt);
    if (rawCapturedAt != null && parsedCapturedAt == null) {
      throw const DayAgentCaptureException(
        'capturedAt must be a valid ISO-8601 date-time',
      );
    }
    final capturedAt = parsedCapturedAt ?? clock.now();
    final capture = await submitCapture(
      agentId: agentId,
      transcript: transcript,
      capturedAt: capturedAt,
      dayId: dayAgentIdForDate(capturedAt),
      audioRef: _optionalString(args['audioRef']),
    );
    return {'captureId': capture.id};
  }

  Future<Map<String, Object?>> _parseCaptureTool(
    String agentId,
    Map<String, dynamic> args,
  ) async {
    final captureId = _requiredString(args, 'captureId');
    final rawItems = args['items'];
    if (rawItems is! List) {
      throw const DayAgentCaptureException('items must be an array');
    }
    // An empty array is a real answer: "this capture holds nothing to act on".
    // Rejecting it left a model that had correctly found nothing with no
    // compliant move — invent an item, or end the wake without the call and
    // trip the forced retry. Measured as the second most frequent rejection
    // across the eval runs, and six of seven were the same capture:
    // "Nothing much on today."
    //
    // `persistParsedItems` already means the right thing here: it replaces the
    // capture's parse wholesale, so an empty one clears any earlier items
    // rather than leaving a stale queue behind.

    final items = await persistParsedItems(
      agentId: agentId,
      captureId: captureId,
      rawItems: rawItems,
    );
    return {
      'captureId': captureId,
      'items': [for (final item in items) _parsedItemJson(item)],
    };
  }

  Future<Map<String, Object?>> _matchToCorpusTool(
    String agentId,
    Map<String, dynamic> args,
  ) async {
    final matches = await matchToCorpus(
      agentId: agentId,
      phrase: _requiredString(args, 'phrase'),
      categoryHint: _optionalString(args['categoryHint']),
    );
    return {
      'candidates': [for (final match in matches) match.toJson()],
      'best': matches.isEmpty ? null : matches.first.toJson(),
    };
  }

  Future<Map<String, Object?>> _linkTool(Map<String, dynamic> args) async {
    final item = await linkCapturePhraseToTask(
      captureItemId: _requiredString(args, 'captureItemId'),
      taskId: _requiredString(args, 'taskId'),
    );
    return {'item': _parsedItemJson(item)};
  }

  Future<Map<String, Object?>> _breakLinkTool(Map<String, dynamic> args) async {
    final item = await breakCaptureLink(_requiredString(args, 'captureItemId'));
    return {'item': _parsedItemJson(item)};
  }

  Future<Map<String, Object?>> _surfacePendingDecisionsTool(
    String agentId,
    Map<String, dynamic> args,
  ) async {
    final items = await surfacePendingDecisions(
      agentId: agentId,
      dayId: _requiredString(args, 'dayId'),
    );
    return {
      'items': [for (final item in items) item.toJson()],
    };
  }

  Future<Map<String, Object?>> _applyTriageTool(
    String agentId,
    Map<String, dynamic> args,
  ) async {
    final task = await applyTriage(
      agentId: agentId,
      taskId: _requiredString(args, 'taskId'),
      action: _requiredString(args, 'action'),
      deferTo: _optionalDateTime(args['deferTo']),
    );
    return {
      'taskId': task.id,
      'status': task.data.status.toDbString,
      'due': task.data.due?.toIso8601String(),
    };
  }

  Future<Map<String, Object?>> _createTaskFromPhraseTool({
    required String agentId,
    required Map<String, dynamic> args,
  }) async {
    final captureItemId = args['captureItemId'] == null
        ? null
        : _requiredString(args, 'captureItemId');
    if (captureItemId == null) return _createTask(agentId, args, null);

    // Multiple wakes can have different service instances for the same
    // profile. Serialize only this item's writes, and release on failure.
    final key = (journalDb, captureItemId);
    final previous = _pendingCreates[key];
    final done = Completer<void>();
    _pendingCreates[key] = done;
    try {
      if (previous != null) await previous.future;
      return await _createTask(agentId, args, captureItemId);
    } finally {
      if (_pendingCreates[key] == done) _pendingCreates.remove(key);
      done.complete();
    }
  }

  static final _pendingCreates = <(JournalDb, String), Completer<void>>{};

  Future<ParsedItemEntity> _ownedItem(String agentId, String id) async {
    final item = await _requireParsedItem(id);
    if (item.agentId != agentId || item.deletedAt != null) {
      throw DayAgentCaptureException('parsed item $id not found');
    }
    return item;
  }

  // A soft-deleted link records an explicit unlink. Advance to a fresh,
  // deterministic task ID only for that decision, never for a failed write.
  Future<String> _captureTaskId(ParsedItemEntity item) async {
    for (var generation = 0; ; generation++) {
      final id = _uuid.v5(
        Namespace.nil.value,
        jsonEncode([
          'capture-task',
          item.agentId,
          item.id,
          generation,
        ]),
      );
      final link = await agentRepository.getLinkByIdIncludingDeleted(
        'parsed_item_to_task:${item.id}:$id',
      );
      if (link?.deletedAt == null) return id;
    }
  }

  Future<Map<String, Object?>> _createTask(
    String agentId,
    Map<String, dynamic> args,
    String? captureItemId,
  ) async {
    final identity = await _requireIdentity(agentId);
    final phrase = _requiredString(args, 'phrase');
    final categoryId = _requiredString(args, 'category');
    if (!categoryAllowed(categoryId, identity.allowedCategoryIds)) {
      throw DayAgentCaptureException('category $categoryId is not allowed');
    }
    final now = clock.now();
    final category = await journalDb.getCategoryById(categoryId);
    if (category == null || category.deletedAt != null) {
      throw DayAgentCaptureException(
        'category $categoryId does not exist; use the id of a listed category',
      );
    }
    final item = captureItemId == null
        ? null
        : await _ownedItem(agentId, captureItemId);
    final id = item == null ? null : await _captureTaskId(item);
    if (item?.matchedTaskId != null && item?.matchedTaskId != id) {
      throw const DayAgentCaptureException(
        'capture item already linked to another task',
      );
    }
    final existing = id == null
        ? null
        : await journalDb.journalEntityByIdIncludingDeleted(id);
    final Task task;
    final TaskAgentAssignmentResult assignment;
    if (existing != null || item?.matchedTaskId != null) {
      if (existing is! Task ||
          existing.isDeleted ||
          existing.meta.categoryId != categoryId) {
        throw const DayAgentCaptureException(
          'capture task is unavailable or has changed category',
        );
      }
      task = existing;
      // A crash can leave the journal write ahead of both agent writes.
      // Respect any prior assignment, even one the user later removed.
      // createTaskAgent rechecks uniqueness in its own transaction.
      final needsAssignment =
          item?.matchedTaskId == null &&
          taskAgentService != null &&
          category.defaultTemplateId != null &&
          (await agentRepository.getLinksTouchingIncludingDeleted(
            [task.id],
            type: AgentLinkTypes.agentTask,
          )).isEmpty;
      assignment = needsAssignment
          ? await _assignCategoryAgentForTask(task: task, category: category)
          : const TaskAgentAssignmentResult.skipped();
    } else {
      final created = await _taskFactory(
        id: id,
        title: phrase,
        categoryId: categoryId,
        now: now,
        estimateMinutes: _optionalInt(args['estimate']),
        due: dueFromAnchor(_optionalString(args['dueAnchor']), now),
        profileId: category.defaultProfileId,
      );
      if (created == null) {
        throw const DayAgentCaptureException('failed to create task');
      }
      task = created;
      assignment = await _assignCategoryAgentForTask(
        task: task,
        category: category,
      );
    }

    if (item != null && item.matchedTaskId == null) {
      await syncService.runInTransaction(() async {
        final current = await _ownedItem(agentId, item.id);
        if (current.matchedTaskId == task.id) return;
        if (current.matchedTaskId != null ||
            await _captureTaskId(current) != task.id) {
          throw const DayAgentCaptureException(
            'capture link changed during creation',
          );
        }
        await syncService.upsertEntity(
          current.copyWith(
            matchedTaskId: task.id,
            categoryId: task.meta.categoryId ?? categoryId,
            kind: ParsedItemKind.matched,
            confidence: ParsedItemConfidence.high,
            lowConfidence: false,
          ),
        );
        await _softDeleteTaskLinksForParsedItem(item.id, now);
        await syncService.upsertLink(
          AgentLink.parsedItemToTask(
            id: 'parsed_item_to_task:${item.id}:${task.id}',
            fromId: item.id,
            toId: task.id,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        );
      });
    }

    onPersistedStateChanged
      ?..call(agentId)
      ..call(task.id);
    if (captureItemId != null) {
      onPersistedStateChanged?.call(captureItemId);
    }
    return {
      'taskId': task.id,
      'title': task.data.title,
      'categoryId': task.meta.categoryId,
      'estimateMinutes': task.data.estimate?.inMinutes,
      'due': task.data.due?.toIso8601String(),
      'agentAssignmentStatus': assignment.status.name,
      'agentAssigned': assignment.assigned,
      'agentId': assignment.agent?.agentId,
    };
  }

  Future<TaskAgentAssignmentResult> _assignCategoryAgentForTask({
    required Task task,
    required CategoryDefinition? category,
  }) async {
    final service = taskAgentService;
    if (service == null) {
      return const TaskAgentAssignmentResult.skipped();
    }
    final result = await assignCategoryDefaultTaskAgent(
      service: service,
      task: task,
      category: category,
      awaitContent: false,
    );
    if (result.status == TaskAgentAssignmentStatus.failed) {
      domainLogger.error(
        LogDomain.agentWorkflow,
        result.error!,
        message: 'failed to auto-assign task agent for capture-created task',
        stackTrace: result.stackTrace,
      );
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Capture/parse persistence helpers.
  // ---------------------------------------------------------------------------

  Future<_ParsedItemWithLink?> _parseModelItem({
    required String agentId,
    required String captureId,
    required Object? raw,
    required Set<String> allowedCategoryIds,
    required DateTime now,
  }) async {
    if (raw is! Map) return null;
    final data = raw.cast<String, dynamic>();
    final title = _requiredString(data, 'title');
    final categoryId = _requiredString(data, 'categoryId');
    if (!categoryAllowed(categoryId, allowedCategoryIds)) return null;

    final score = _requiredScore(data);
    final classification = classifyParsedItemMatch(score);
    var matchedTaskId = _optionalString(data['matchedTaskId']);
    final rawKind = _optionalString(data['kind']);
    final parsedKind = rawKind == null
        ? null
        : parseEnumByName(ParsedItemKind.values, rawKind);
    if (rawKind != null && parsedKind == null) {
      throw DayAgentCaptureException(
        'kind must be one of '
        '${ParsedItemKind.values.map((value) => value.name).join(', ')}',
      );
    }
    var kind = parsedKind ?? ParsedItemKind.newTask;
    var confidence = classification.confidence;
    var lowConfidence = classification.lowConfidence;

    if (!classification.shouldAutoLink) {
      matchedTaskId = null;
      kind = ParsedItemKind.newTask;
    }

    Task? matchedTask;
    if (matchedTaskId != null) {
      matchedTask = await _taskOrNull(matchedTaskId);
      if (matchedTask == null ||
          isClosedTask(matchedTask) ||
          !categoryAllowed(matchedTask.meta.categoryId, allowedCategoryIds)) {
        matchedTaskId = null;
        matchedTask = null;
        kind = ParsedItemKind.newTask;
        confidence = ParsedItemConfidence.low;
        lowConfidence = true;
      } else if (kind == ParsedItemKind.newTask) {
        kind = ParsedItemKind.matched;
      }
    }

    final item = AgentDomainEntity.parsedItem(
      id: 'parsed_${_uuid.v4()}',
      agentId: agentId,
      captureId: captureId,
      kind: kind,
      title: title,
      categoryId: matchedTask?.meta.categoryId ?? categoryId,
      confidence: confidence,
      confidenceScore: score,
      createdAt: now,
      vectorClock: null,
      lowConfidence: lowConfidence,
      spokenPhrase: _optionalString(data['spokenPhrase']),
      matchedTaskId: matchedTaskId,
      estimateMinutes: _optionalInt(data['estimateMinutes']),
      timeAnchor: _optionalString(data['timeAnchor']),
      proposedUpdate: _optionalString(data['proposedUpdate']),
    ) as ParsedItemEntity;

    final link = matchedTaskId == null
        ? null
        : AgentLink.parsedItemToTask(
            id: 'parsed_item_to_task:${item.id}:$matchedTaskId',
            fromId: item.id,
            toId: matchedTaskId,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          );
    return _ParsedItemWithLink(entity: item, taskLink: link);
  }
}
