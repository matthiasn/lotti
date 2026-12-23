import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_task_notes_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_tracked_work.dart';
import 'package:lotti/features/insights/logic/time_bucketing.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';
import 'package:lotti/utils/time_range_utils.dart';

/// Writes the lines of some tasks with the planner's model, by task id.
typedef DayTaskNotesWrite = Future<Map<String, String>> Function(
  List<DayTaskFacts> tasks,
);

/// Keeps one line per task and day: what the user did on it (ADR 0206).
///
/// The lines are written once a day is over, by the coordinator's morning
/// digest for the day before and by whoever opens an older day, and are
/// stored and synced as one [DayTaskNotesEntity] per day. A task is asked
/// about once: later changes to that day do not rewrite its line.
///
/// Nobody asks for a line by hand, so a task's words go to the model only
/// where its category has automatic inference switched on.
class DayTaskNotesService {
  new({
    required this._db,
    required this._agents,
    required this._sync,
    required this._checklists,
    required this._allowsAutomaticInference,
    required this._writer,
    required this._logger,
  });

  final JournalDb _db;
  final AgentRepository _agents;
  final AgentSyncService _sync;
  final ChecklistRepository _checklists;

  /// Whether the category of a task has automatic inference switched on.
  final Future<bool> Function(String taskId) _allowsAutomaticInference;

  /// The writer on the planner's model, or null while it has none.
  final Future<DayTaskNotesWrite?> Function() _writer;
  final DomainLogger _logger;

  /// The most tasks one call is asked about, those with the most time first.
  static const maxTasks = 20;

  /// The most characters of one note or recording, and of one task, that are
  /// sent.
  static const maxCharsPerText = 1500;
  static const maxCharsPerTask = 5000;

  /// The days being written, so two readers of one day share one call.
  final _running = <String, Future<Map<String, String>>>{};

  /// The lines stored for [day], by task id. Empty ones are left out.
  Future<Map<String, String>> stored(DateTime day) async =>
      _shown((await _entity(day))?.lines ?? const {});

  /// The lines of [day], written now where they are missing. Today is not
  /// over, so nothing is written for it. A failure is logged and leaves what
  /// is stored.
  Future<Map<String, String>> ensure(DateTime day) {
    final dayId = dayAgentIdForDate(day);
    return _running[dayId] ??=
        _ensure(
          localDay(day),
        ).whenComplete(() {
          // A block, so the removed future is not returned and waited for.
          _running.remove(dayId);
        });
  }

  Future<Map<String, String>> _ensure(DateTime day) async {
    try {
      if (day.isBefore(localDay(clock.now()))) await _write(day);
    } on Object catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: 'DayTaskNotesService',
        message: 'writing what was done on the tasks of a day failed',
      );
    }
    return stored(day);
  }

  Future<void> _write(DateTime day) async {
    if (await _activePlanner() == null) return;
    final known = (await _entity(day))?.lines ?? const {};
    final tracked = (await loadDayTracked(_db, day)).groupListsBy(
      (entry) => entry.task?.meta.id,
    )..removeWhere((id, _) => id == null || known.containsKey(id));
    if (tracked.isEmpty) return;
    final write = await _writer();
    if (write == null) return;

    final facts = <DayTaskFacts>[];
    for (final entries in tracked.values) {
      final task = entries.first.task!;
      if (!await _maySend(task.meta.id)) continue;
      if (await _factsOf(day, task, entries) case final found?) {
        facts.add(found);
      }
    }
    facts.sort((a, b) => b.minutes.compareTo(a.minutes));
    final batch = facts.take(maxTasks).toList();
    // Asked again: a switch can have been turned off while the facts were read.
    final maySend = await Future.wait([
      for (final task in batch) _maySend(task.taskId),
    ]);
    final allowed = [
      for (final (index, task) in batch.indexed)
        if (maySend[index]) task,
    ];
    if (allowed.isEmpty) return;
    final lines = await write(allowed);

    // Read again: another device can have written some meanwhile.
    final latest = await _entity(day);
    final now = clock.now();
    final dayId = dayAgentIdForDate(day);
    await _sync.upsertEntity(
      AgentDomainEntity.dayTaskNotes(
        id: dayTaskNotesEntityId(dayId),
        agentId: dailyOsPlannerAgentId,
        dayId: dayId,
        lines: {...lines, ...?latest?.lines},
        createdAt: latest?.createdAt ?? now,
        updatedAt: now,
        vectorClock: latest?.vectorClock,
      ),
    );
  }

  Future<AgentIdentityEntity?> _activePlanner() async {
    final planner = await _agents.getEntity(dailyOsPlannerAgentId);
    return planner is AgentIdentityEntity &&
            planner.deletedAt == null &&
            planner.lifecycle == AgentLifecycle.active
        ? planner
        : null;
  }

  /// Whether the words of a task may go to the model now: the planner is
  /// active and works in the task's category, which allows automatic calls.
  Future<bool> _maySend(String taskId) async {
    final planner = await _activePlanner();
    final task = await _db.journalEntityById(taskId);
    return planner != null &&
        task != null &&
        categoryAllowed(task.meta.categoryId, planner.allowedCategoryIds) &&
        await _allowsAutomaticInference(taskId);
  }

  /// What was recorded on [task] on [day], or null when that says nothing
  /// about what was done. A task with a recording whose corrections wait for
  /// the user is left for later, as its summary is.
  Future<DayTaskFacts?> _factsOf(
    DateTime day,
    Task task,
    List<DayTrackedEntry> tracked,
  ) async {
    bool isThatDay(DateTime? at) => at != null && localDay(at.toLocal()) == day;
    final timeEntries = await _db.getJournalEntitiesForIdsUnordered({
      for (final entry in tracked) entry.entryId,
    });
    final linked = await _db.getBulkLinkedEntities({
      task.meta.id,
      for (final entry in timeEntries) entry.meta.id,
    });
    final records =
        {
              for (final entry in timeEntries) entry.meta.id: entry,
              for (final entry in linked.values.expand((entries) => entries))
                if ((entry is JournalEntry || entry is JournalAudio) &&
                    isThatDay(entry.meta.dateFrom))
                  entry.meta.id: entry,
            }.values
            // A private note under a task that is not would show with it.
            .where((e) => !_isPrivate(e) || _isPrivate(task))
            .sortedBy((entry) => entry.meta.dateFrom);
    if (records.any(
      (entry) => entry is JournalAudio && entry.pendingCorrections.isNotEmpty,
    )) {
      return null;
    }

    final words = <String>[];
    var room = maxCharsPerTask;
    for (final entry in records) {
      final text = _cut(_wordsOf(entry), maxCharsPerText.clamp(0, room));
      if (text.isEmpty) continue;
      words.add(text);
      room -= text.length;
    }
    final checkedOff = [
      for (final item in await _checklists.getChecklistItemsForTask(task: task))
        if (item.data.isChecked &&
            isThatDay(item.data.checkedAt) &&
            (!_isPrivate(item) || _isPrivate(task)))
          item.data.title,
    ];
    final closed = task.data.status;
    final closedAs =
        (closed is TaskDone || closed is TaskRejected) &&
            isThatDay(closed.createdAt)
        ? closed.toDbString
        : null;
    if (words.isEmpty && checkedOff.isEmpty && closedAs == null) return null;
    return (
      taskId: task.meta.id,
      title: task.data.title,
      minutes:
          intervalSeconds(
            mergeOverlappingRanges([for (final e in tracked) e.range]),
          ) ~/
          60,
      closedAs: closedAs,
      checkedOff: checkedOff,
      words: words,
    );
  }

  static bool _isPrivate(JournalEntity entity) => entity.meta.private ?? false;

  static String _wordsOf(JournalEntity entry) {
    final written = entry.entryText?.plainText.trim() ?? '';
    if (written.isNotEmpty || entry is! JournalAudio) return written;
    return entry.newestTranscript?.transcript.trim() ?? '';
  }

  static String _cut(String text, int most) =>
      text.length <= most ? text : text.substring(0, most).trimRight();

  static Map<String, String> _shown(Map<String, String> lines) => {
    for (final MapEntry(key: id, value: line) in lines.entries)
      if (line.isNotEmpty) id: line,
  };

  Future<DayTaskNotesEntity?> _entity(DateTime day) async {
    final entity = await _agents.getEntity(
      dayTaskNotesEntityId(dayAgentIdForDate(day)),
    );
    return entity is DayTaskNotesEntity && entity.deletedAt == null
        ? entity
        : null;
  }
}
