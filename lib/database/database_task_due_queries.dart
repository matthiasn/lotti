part of 'database.dart';

/// Due-date and day-agent task reads for [JournalDb]: tasks-due range
/// queries (with microtask coalescing shared across the DailyOS prefetch
/// window), day-agent status selects, and the `_selectTasksDue` hot path
/// pinned to `idx_journal_tasks_due_open`.
mixin _JournalDbTaskDueQueries on _$JournalDb, _JournalDbConfigFlags {
  /// Returns tasks that are due on or before the specified date.
  /// Excludes completed (DONE) and rejected (REJECTED) tasks.
  /// This includes both tasks due on the specified day and overdue tasks.
  Future<List<Task>> getTasksDueOnOrBefore(DateTime date) async {
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    final privateStatuses = await _visiblePrivateStatuses();
    final superset = await _coalesceOpenTasksDueUpTo(endOfDay, privateStatuses);
    return _filterTasks(
      superset,
      endInclusive: endOfDay,
    );
  }

  /// Returns tasks that are due on the specified date only.
  /// Excludes completed (DONE) and rejected (REJECTED) tasks.
  /// Does NOT include overdue tasks from previous days.
  Future<List<Task>> getTasksDueOn(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    final privateStatuses = await _visiblePrivateStatuses();
    final superset = await _coalesceOpenTasksDueUpTo(endOfDay, privateStatuses);
    return _filterTasks(
      superset,
      startInclusive: startOfDay,
      endInclusive: endOfDay,
    );
  }

  /// Returns every task due on [date]'s local day, whatever its status, from
  /// every category — done ones included, rejected ones left out. Unlike
  /// [getTasksDueOn] this is not limited to open tasks: the Daily OS agenda
  /// shows what a day had due and which of it got done.
  Future<List<Task>> getTasksDueOnAnyStatus(DateTime date) async {
    final privateStatuses = await _visiblePrivateStatuses();
    final rows = await _pinnedToIndex('idx_journal_tasks_due', (indexedBy) {
      final variables = <Variable<Object>>[
        Variable<DateTime>(DateTime(date.year, date.month, date.day)),
        Variable<DateTime>(DateTime(date.year, date.month, date.day + 1)),
      ];
      final buffer = StringBuffer()
        ..write('SELECT * FROM journal ')
        ..write(indexedBy != null ? 'INDEXED BY $indexedBy ' : '')
        ..write("WHERE type = 'Task' ")
        ..write('AND task = 1 ')
        ..write('AND deleted = FALSE ')
        ..write("AND task_status != 'REJECTED' ")
        // The partial index's own predicate, so the pin can be proven.
        ..write('AND due_at IS NOT NULL ')
        ..write('AND due_at >= ?1 ')
        ..write('AND due_at < ?2 ');
      if (!_matchesAllPrivateStates(privateStatuses)) {
        buffer.write('AND private IN (');
        for (var i = 0; i < privateStatuses.length; i++) {
          if (i > 0) buffer.write(', ');
          variables.add(Variable<bool>(privateStatuses[i]));
          buffer.write('?${variables.length}');
        }
        buffer.write(') ');
      }
      return customSelect(
        buffer.toString(),
        variables: variables,
        readsFrom: {journal},
      ).asyncMap(journal.mapFromRow).get();
    });
    return rows.map(fromDbEntity).whereType<Task>().toList(growable: false);
  }

  /// Ids of the open tasks [filter] admits on [now]'s local day: due today
  /// for [TaskDueFilter.dueToday], due on an earlier day for
  /// [TaskDueFilter.overdue].
  ///
  /// The task list and the smart-view counts intersect their own predicates
  /// with this set, so both read due-ness from the same day bounds as
  /// [getTasksDueOn]. It shares that method's coalesced superset fetch: the
  /// two smart views resolving in one frame cost one indexed query.
  Future<Set<String>> getOpenTaskIdsForDueFilter(
    TaskDueFilter filter, {
    required DateTime now,
  }) async {
    if (filter == TaskDueFilter.all) {
      throw ArgumentError.value(filter, 'filter', 'has no due-date constraint');
    }
    final windows = await getOpenTaskIdsByDueWindow(now: now);
    return filter == TaskDueFilter.dueToday
        ? windows.dueToday
        : windows.overdue;
  }

  /// Both due windows of [now]'s local day from **one** read of the open
  /// tasks due up to tonight: the ids overdue (due before today) and the ids
  /// due today. Disjoint by construction — the split is local midnight.
  ///
  /// Callers that need both windows — the smart-view counts, the saved-filter
  /// urgency markers — take them from here rather than asking
  /// [getOpenTaskIdsForDueFilter] twice.
  Future<({Set<String> overdue, Set<String> dueToday})>
  getOpenTaskIdsByDueWindow({required DateTime now}) async {
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    final privateStatuses = await _visiblePrivateStatuses();
    final superset = await _coalesceOpenTasksDueUpTo(endOfDay, privateStatuses);
    final overdue = <String>{};
    final dueToday = <String>{};
    for (final task in _filterTasks(superset, endInclusive: endOfDay)) {
      (task.data.due!.isBefore(startOfDay) ? overdue : dueToday).add(
        task.meta.id,
      );
    }
    return (overdue: overdue, dueToday: dueToday);
  }

  /// Tasks of any status whose row changed at or after [since] — the
  /// candidates for "closed in a window" when a task closed inside it may
  /// have been reopened since: its status history, not this read, decides.
  Future<List<Task>> getTasksUpdatedSince(DateTime since) async {
    final privateStatuses = await _visiblePrivateStatuses();
    final variables = <Variable<Object>>[Variable<DateTime>(since)];
    final buffer = StringBuffer()
      ..write('SELECT * FROM journal ')
      ..write("WHERE type = 'Task' ")
      ..write('AND task = 1 ')
      ..write('AND deleted = FALSE ')
      ..write('AND updated_at >= ?1 ');
    if (!_matchesAllPrivateStates(privateStatuses)) {
      buffer.write('AND private IN (');
      for (var i = 0; i < privateStatuses.length; i++) {
        if (i > 0) buffer.write(', ');
        variables.add(Variable<bool>(privateStatuses[i]));
        buffer.write('?${variables.length}');
      }
      buffer.write(') ');
    }
    final rows = await customSelect(
      buffer.toString(),
      variables: variables,
      readsFrom: {journal},
    ).asyncMap(journal.mapFromRow).get();
    return rows.map(fromDbEntity).whereType<Task>().toList(growable: false);
  }

  /// Returns open task-corpus rows for Daily OS day-agent matching.
  ///
  /// The day-agent prompt embeds a bounded corpus snapshot, so this query
  /// intentionally returns only active task states and honors the same private
  /// visibility gate as user-facing task lists.
  Future<List<Task>> getOpenTasksForDayAgentCorpus({
    Set<String> categoryIds = const {},
    int limit = 200,
  }) {
    return _selectTasksByStatusForDayAgent(
      statuses: const ['OPEN', 'GROOMED', 'IN PROGRESS', 'BLOCKED', 'ON HOLD'],
      categoryIds: categoryIds,
      limit: limit,
    );
  }

  /// Returns in-progress task rows for Daily OS reconcile decisions.
  Future<List<Task>> getInProgressTasks({
    Set<String> categoryIds = const {},
    int limit = 200,
  }) {
    return _selectTasksByStatusForDayAgent(
      statuses: const ['IN PROGRESS'],
      categoryIds: categoryIds,
      limit: limit,
    );
  }

  /// Returns missed recurring tasks for Daily OS reconcile decisions.
  ///
  /// The current task model does not yet persist recurrence metadata. Returning
  /// an empty list keeps the phase-2 query contract explicit without inventing
  /// a recurrence source that cannot be derived from stored task rows.
  Future<List<Task>> getMissedRecurringTasks({
    required DateTime asOf,
    int lookbackDays = 7,
    Set<String> categoryIds = const {},
  }) async {
    return const <Task>[];
  }

  Future<List<Task>> _selectTasksByStatusForDayAgent({
    required List<String> statuses,
    required Set<String> categoryIds,
    required int limit,
  }) async {
    if (statuses.isEmpty || limit <= 0) return const <Task>[];

    final privateStatuses = await _visiblePrivateStatuses();
    if (privateStatuses.isEmpty) return const <Task>[];
    final matchesAllPrivateStates = _matchesAllPrivateStates(privateStatuses);

    final variables = <Variable<Object>>[];
    final buffer = StringBuffer()
      ..write('SELECT * FROM journal ')
      ..write("WHERE type = 'Task' ")
      ..write('AND task = 1 ')
      ..write('AND deleted = FALSE ')
      ..write('AND task_status IN (');

    for (var i = 0; i < statuses.length; i++) {
      if (i > 0) buffer.write(', ');
      variables.add(Variable<String>(statuses[i]));
      buffer.write('?${variables.length}');
    }
    buffer.write(') ');

    if (!matchesAllPrivateStates) {
      buffer.write('AND private IN (');
      for (var i = 0; i < privateStatuses.length; i++) {
        if (i > 0) buffer.write(', ');
        variables.add(Variable<bool>(privateStatuses[i]));
        buffer.write('?${variables.length}');
      }
      buffer.write(') ');
    }

    if (categoryIds.isNotEmpty) {
      final sortedCategoryIds = categoryIds.toList()..sort();
      buffer.write('AND category IN (');
      for (var i = 0; i < sortedCategoryIds.length; i++) {
        if (i > 0) buffer.write(', ');
        variables.add(Variable<String>(sortedCategoryIds[i]));
        buffer.write('?${variables.length}');
      }
      buffer.write(') ');
    }

    variables.add(Variable<int>(limit));
    buffer
      ..write('ORDER BY due_at IS NULL ASC, due_at ASC, ')
      ..write('task_priority_rank ASC, date_from DESC, id ASC ')
      ..write('LIMIT ?${variables.length}');

    final rows = await customSelect(
      buffer.toString(),
      variables: variables,
      readsFrom: {journal},
    ).asyncMap(journal.mapFromRow).get();

    return rows.map(fromDbEntity).whereType<Task>().toList(growable: false);
  }

  // Microtask-coalescing state for `_coalesceOpenTasksDueUpTo`.
  //
  // The DailyOS prefetch window fires `getTasksDueOn` / `getTasksDueOnOrBefore`
  // once per date in a synchronous sweep. Instead of N round-trips through
  // `_selectTasksDue`, we share the widest `due <= max(endOfDay)` superset
  // across the whole wave and let each caller filter its own range
  // client-side from the in-memory list.
  //
  // The coalescer is keyed by the private-status shape so that private-filter
  // changes mid-wave (very rare but theoretically possible) still produce a
  // correct batch per shape.
  final Map<String, _PendingDueWave> _pendingDueWaves = {};

  /// Single-shot query executed by the tasks-due coalescer. Extracted as a
  /// protected seam so tests can count round-trips and inject failures
  /// without depending on a query interceptor.
  @protected
  @visibleForTesting
  Future<List<Task>> runTasksDueFetch({
    required DateTime endInclusive,
    required List<bool> privateStatuses,
  }) async {
    final rows = await _selectTasksDue(
      endInclusive: endInclusive,
      privateStatuses: privateStatuses,
    );
    return rows.map(fromDbEntity).whereType<Task>().toList(growable: false);
  }

  Future<List<Task>> _coalesceOpenTasksDueUpTo(
    DateTime endInclusive,
    List<bool> privateStatuses,
  ) {
    final key = privateStatuses.join(',');
    final existing = _pendingDueWaves[key];
    if (existing != null) {
      // Extend the existing wave's upper bound so the superset covers the
      // latest caller as well. Filtering happens per caller, so a slightly
      // wider range is free.
      if (endInclusive.isAfter(existing.endInclusive)) {
        existing.endInclusive = endInclusive;
      }
      return existing.completer.future;
    }

    final wave = _PendingDueWave(
      endInclusive: endInclusive,
      privateStatuses: List<bool>.unmodifiable(privateStatuses),
    );
    _pendingDueWaves[key] = wave;
    scheduleMicrotask(() async {
      _pendingDueWaves.remove(key);
      try {
        final tasks = await runTasksDueFetch(
          endInclusive: wave.endInclusive,
          privateStatuses: wave.privateStatuses,
        );
        wave.completer.complete(tasks);
      } catch (error, stack) {
        wave.completer.completeError(error, stack);
      }
    });
    return wave.completer.future;
  }

  // Drift SQL doesn't support `INDEXED BY`, so keep the due-date hot path in
  // raw SQL to force the partial `idx_journal_tasks_due_open` on large
  // journal tables. The index is keyed on the denormalized `due_at` column
  // (added in v41), so the planner can stream `ORDER BY due_at ASC` from
  // the index without parsing JSON per row.
  //
  // The fallback path is preserved as belt-and-suspenders for one release.
  // With a real column the pin should always resolve, so any fallback
  // firing is a signal that the migration silently failed on a device and
  // we need to investigate via the warning log.
  Future<List<JournalDbEntity>> _selectTasksDue({
    required DateTime endInclusive,
    required List<bool> privateStatuses,
  }) async {
    Future<List<JournalDbEntity>> runQuery(String? indexedBy) {
      final variables = <Variable<Object>>[];
      final query = _buildSelectTasksDue(
        endInclusive: endInclusive,
        privateStatuses: privateStatuses,
        variables: variables,
        indexedBy: indexedBy,
      );
      return customSelect(
        query,
        variables: variables,
        readsFrom: {journal},
      ).asyncMap(journal.mapFromRow).get();
    }

    return _pinnedToIndex('idx_journal_tasks_due_open', runQuery);
  }

  /// Runs [query] pinned to [index] with `INDEXED BY`, since without
  /// statistics the planner prefers the broad `idx_journal_browse`. When
  /// SQLite rejects the pin — "no query solution" (it cannot be proven) or
  /// "no such index" (it is missing) — logs it and runs [query] unpinned.
  /// Drift may wrap `SqliteException` when running in a background isolate,
  /// so the printed message is matched as well as the type. The index
  /// reconcile that ends every upgrade recreates a missing index.
  Future<T> _pinnedToIndex<T>(
    String index,
    Future<T> Function(String? indexedBy) query,
  ) async {
    try {
      return await query(index);
    } catch (e, stack) {
      final isSqliteError =
          (e is SqliteException && e.resultCode == 1) ||
          e.toString().contains('SqliteException(1)');
      if (!isSqliteError) rethrow;
      DevLogger.error(
        name: 'JournalDb',
        message:
            'INDEXED BY $index rejected by SQLite — falling back to an '
            'unpinned query. The index should always resolve, so this '
            'likely means a migration did not complete on this device.',
        error: e,
        stackTrace: stack,
      );
      return query(null);
    }
  }

  String _buildSelectTasksDue({
    required DateTime endInclusive,
    required List<bool> privateStatuses,
    required List<Variable<Object>> variables,
    required String? indexedBy,
  }) {
    final buffer = StringBuffer()
      ..write('SELECT * FROM journal ')
      ..write(indexedBy != null ? 'INDEXED BY $indexedBy ' : '')
      ..write("WHERE type = 'Task' ")
      ..write('AND task = 1 ')
      ..write('AND deleted = FALSE ')
      ..write("AND task_status NOT IN ('DONE', 'REJECTED') ")
      ..write('AND due_at IS NOT NULL ');

    variables.add(Variable<DateTime>(endInclusive));
    buffer
      ..write('AND due_at <= ?${variables.length} ')
      ..write('AND private IN (');

    for (var i = 0; i < privateStatuses.length; i++) {
      if (i > 0) {
        buffer.write(', ');
      }
      variables.add(Variable<bool>(privateStatuses[i]));
      buffer.write('?${variables.length}');
    }

    buffer
      ..write(') ')
      ..write('ORDER BY due_at ASC');

    return buffer.toString();
  }
}

List<Task> _filterTasks(
  List<Task> superset, {
  required DateTime endInclusive,
  DateTime? startInclusive,
}) {
  return [
    for (final task in superset)
      if (task.data.due != null &&
          !task.data.due!.isAfter(endInclusive) &&
          (startInclusive == null || !task.data.due!.isBefore(startInclusive)))
        task,
  ];
}

/// In-flight coalescing wave for the open-task-due-date superset fetch.
/// Every caller in the same microtask wave that shares a private-status
/// shape joins the same wave; the wave issues a single `_selectTasksDue`
/// covering the widest `endInclusive` seen before the microtask fires.
class _PendingDueWave {
  new({
    required this.endInclusive,
    required this.privateStatuses,
  });

  DateTime endInclusive;
  final List<bool> privateStatuses;
  final Completer<List<Task>> completer = Completer<List<Task>>.sync();
}
