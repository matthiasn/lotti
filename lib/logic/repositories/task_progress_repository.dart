import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_progress_state.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/utils/time_range_utils.dart';
import 'package:meta/meta.dart';

/// Keep-alive provider exposing the singleton [TaskProgressRepository].
///
/// Kept alive so the per-microtask batching state (pending ids, in-flight
/// futures) is shared across every `TaskProgressController` instance instead
/// of being rebuilt per task.
final taskProgressRepositoryProvider = Provider<TaskProgressRepository>(
  taskProgressRepository,
  name: 'taskProgressRepositoryProvider',
);
TaskProgressRepository taskProgressRepository(Ref ref) {
  return TaskProgressRepository();
}

/// Computes a task's recorded time-spent and time-estimate from the DB.
///
/// The expensive part is reading estimates and linked time spans, so
/// [getTaskProgressData] does not query per task: it registers the id, lets
/// concurrent callers within the same event loop pile up, and flushes them in
/// a single microtask via two bulk queries (`getTaskEstimatesByIds` /
/// `getBulkLinkedTimeSpans`). Identical in-flight requests for the same id
/// share one [Future] (request coalescing). Time-spent is the *union* of all
/// counting ranges so overlapping entries are not double-counted.
class TaskProgressRepository {
  final Map<String, Future<(Duration?, Map<String, TimeRange>)?>>
  _inFlightProgressData = {};
  final Set<String> _pendingTaskIds = <String>{};
  final Map<String, List<Completer<(Duration?, Map<String, TimeRange>)?>>>
  _pendingCompleters = {};
  bool _batchScheduled = false;

  JournalDb get _db => getIt<JournalDb>();

  /// Determines if an entity's duration should count toward time spent.
  ///
  /// Excludes the following entity types:
  /// - [Task]: represents task structure, not logged work
  /// - [AiResponseEntry]: represents AI outputs, not logged work
  /// - [JournalAudio]: audio recording duration should not count as time spent,
  ///   as it would cause double-counting (e.g., recording a 1-hour meeting
  ///   while also logging a 1-hour time entry for the same meeting)
  static bool _shouldCountDuration(JournalEntity entity) =>
      entity is! Task && entity is! AiResponseEntry && entity is! JournalAudio;

  /// Calculate total time spent from a list of entities.
  ///
  /// Uses [_shouldCountDuration] to filter out entities that don't represent
  /// logged work, then calculates the union of their time ranges to prevent
  /// double-counting overlapping entries.
  ///
  /// This is the canonical implementation of time-spent calculation logic.
  /// Both [getTaskProgressData] and `calculateTimeSpentFromEntities`
  /// use this same filtering logic.
  static Duration sumTimeSpentFromEntities(List<JournalEntity> entities) {
    return calculateUnionDuration(
      entities
          .where(_shouldCountDuration)
          .map(
            (entity) => TimeRange(
              start: entity.meta.dateFrom,
              end: entity.meta.dateTo,
            ),
          )
          .toList(),
    );
  }

  /// Time spent across [spans], which may come from several tasks: an entry
  /// linked to two of them, or two entries that overlap, count once.
  static Duration timeSpentFromSpans(Iterable<LinkedEntityTimeSpan> spans) =>
      calculateUnionDuration([
        for (final span in spans)
          TimeRange(start: span.dateFrom, end: span.dateTo),
      ]);

  /// Total time tracked on [taskIds], as [timeSpentFromSpans] counts it.
  Future<Duration> getTimeSpentOnTasks(Set<String> taskIds) async {
    final spansByTask = await _db.getBulkLinkedTimeSpans(taskIds);
    return timeSpentFromSpans(spansByTask.values.expand((spans) => spans));
  }

  /// Returns `(estimate, timeRangesByEntityId)` for the task [id], or `null`
  /// when the task has no estimate row (treated as "not a known task").
  ///
  /// Coalesces concurrent requests for the same [id] onto one [Future] and
  /// defers the actual DB read to the next microtask, where it is bundled with
  /// every other id requested in the same turn (see
  /// [_flushPendingTaskProgressBatch]). The returned map keys time ranges by
  /// the linked entity id; callers union them via [getTaskProgress].
  Future<(Duration?, Map<String, TimeRange>)?> getTaskProgressData({
    required String id,
  }) async {
    final inFlight = _inFlightProgressData[id];
    if (inFlight != null) {
      return inFlight;
    }

    final completer = Completer<(Duration?, Map<String, TimeRange>)?>();
    _pendingTaskIds.add(id);
    _pendingCompleters
        .putIfAbsent(
          id,
          () => <Completer<(Duration?, Map<String, TimeRange>)?>>[],
        )
        .add(completer);

    if (!_batchScheduled) {
      _batchScheduled = true;
      scheduleMicrotask(_flushPendingTaskProgressBatch);
    }

    late final Future<(Duration?, Map<String, TimeRange>)?> future;
    future = completer.future.whenComplete(() {
      if (identical(_inFlightProgressData[id], future)) {
        _inFlightProgressData.remove(id);
      }
    });
    _inFlightProgressData[id] = future;
    return future;
  }

  /// Folds the per-entity [timeRanges] from [getTaskProgressData] into a
  /// [TaskProgressState] by taking the union duration of all ranges as the
  /// recorded progress; a missing [estimate] becomes [Duration.zero].
  TaskProgressState getTaskProgress({
    required Map<String, TimeRange> timeRanges,
    Duration? estimate,
  }) {
    final progress = calculateUnionDuration(timeRanges.values.toList());

    return TaskProgressState(
      progress: progress,
      estimate: estimate ?? Duration.zero,
    );
  }

  /// Drains every id queued since the batch was scheduled.
  ///
  /// The queue is never empty here and never needs a follow-up flush: an id is
  /// only ever queued by [getTaskProgressData], which schedules a flush in the
  /// same synchronous step whenever none is pending, and this method clears
  /// the queue and the scheduled flag together before its first `await`. So
  /// "queued ids imply a scheduled flush" holds at every suspension point.
  Future<void> _flushPendingTaskProgressBatch() async {
    final taskIds = _pendingTaskIds.toSet();
    final completersById =
        <String, List<Completer<(Duration?, Map<String, TimeRange>)?>>>{};
    for (final taskId in taskIds) {
      completersById[taskId] = _pendingCompleters.remove(taskId) ?? [];
    }
    _pendingTaskIds.removeAll(taskIds);
    _batchScheduled = false;

    try {
      final db = _db;
      final estimatesByTaskId = await db.getTaskEstimatesByIds(taskIds);
      final linkedTimeSpansByTaskId = await db.getBulkLinkedTimeSpans(taskIds);

      for (final taskId in taskIds) {
        final result = !estimatesByTaskId.containsKey(taskId)
            ? null
            : (
                estimatesByTaskId[taskId],
                buildTimeRanges(linkedTimeSpansByTaskId[taskId] ?? const []),
              );

        for (final completer
            in completersById[taskId] ??
                const <Completer<(Duration?, Map<String, TimeRange>)?>>[]) {
          if (!completer.isCompleted) {
            completer.complete(result);
          }
        }
      }
    } catch (error, stackTrace) {
      for (final completers in completersById.values) {
        for (final completer in completers) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        }
      }
    }
  }

  /// Visible for property testing: maps each span's id to its [TimeRange];
  /// for duplicate ids the later span wins (map overwrite).
  @visibleForTesting
  static Map<String, TimeRange> buildTimeRanges(
    List<LinkedEntityTimeSpan> timeSpans,
  ) {
    final timeRanges = <String, TimeRange>{};

    for (final timeSpan in timeSpans) {
      timeRanges[timeSpan.id] = TimeRange(
        start: timeSpan.dateFrom,
        end: timeSpan.dateTo,
      );
    }

    return timeRanges;
  }
}
