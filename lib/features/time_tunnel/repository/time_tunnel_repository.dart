import 'dart:io';
import 'dart:ui';

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:lotti/features/design_system/theme/accent_hue_tokens.dart';
import 'package:lotti/features/insights/logic/time_bucketing.dart';
import 'package:lotti/features/insights/model/insights_models.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_threads.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/logic/event_cover.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/signals/signal_day_buckets.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/time_range_utils.dart';

/// The stored key of the daily step count, the first scene goal.
const String tunnelStepCountType = 'cumulative_step_count';

const int _pageSize = 500;

/// A year is far below this many events or check-ins; the bound stops a
/// pathological database from being read whole.
const int _maxPages = 20;

/// Something the time of a day was tracked on: a task, or an entry on none.
typedef TunnelDayEntry = ({
  String id,
  String title,
  String? categoryId,
  bool isTask,
  int seconds,
});

/// Reads one year for the time tunnel from the databases on the device, and
/// saves the owner's mark on a memory. Nothing here touches the network.
class TimeTunnelRepository {
  new({
    required JournalDb journalDb,
    required AgentRepository agentRepository,
    required PersistenceLogic persistenceLogic,
    required this._showPrivate,
  }) : _db = journalDb,
       _agents = agentRepository,
       _persistence = persistenceLogic;

  final JournalDb _db;
  final AgentRepository _agents;
  final PersistenceLogic _persistence;
  final bool Function() _showPrivate;

  /// Everything the tunnel draws for the 52 weeks ending with [today].
  Future<TunnelSources> load(DateTime today) async {
    final now = DateTime(today.year, today.month, today.day + 1);
    final yearStart = now.subtract(const Duration(days: 7 * tunnelWeekCount));

    final (
      categories,
      projects,
      people,
      eventEntries,
      checkInEntries,
      timeRows,
      stepEntries,
    ) = await (
      _db.getAllCategories(),
      _db.getVisibleProjects(),
      _db.getRelationships(),
      _entriesSince('JournalEvent', yearStart),
      _entriesSince('CheckIn', yearStart),
      _db.insightsTimeRows(start: yearStart, end: now),
      _db.getQuantitativeByType(
        type: tunnelStepCountType,
        rangeStart: yearStart,
        rangeEnd: now,
      ),
    ).wait;

    final categoryById = {for (final c in categories) c.id: c};
    final places = await _givePlaces();
    final categorySeconds = _secondsByCategory(timeRows, now);
    final events = [
      for (final entry in eventEntries.whereType<JournalEvent>())
        if (eventTookPlace(entry) &&
            !entry.meta.dateFrom.isBefore(yearStart) &&
            entry.meta.dateFrom.isBefore(now))
          entry,
    ];
    final eventIds = {for (final event in events) event.meta.id};

    final (
      projectRows,
      linked,
      peopleByEvent,
      eventReports,
      projectReports,
    ) = await (
      _rowsByProject(timeRows),
      _linkedEntries(eventIds),
      _peopleByEvent(eventIds),
      _reports(eventIds.toList(), AgentLinkTypes.agentEvent),
      _reports([
        for (final project in projects) project.meta.id,
      ], AgentLinkTypes.agentProject),
    ).wait;

    final taskIds = {
      for (final entries in linked.values)
        for (final task in entries.whereType<Task>()) task.meta.id,
    };
    final projectByTask = await _db.getProjectIdMapForTasks(taskIds);
    final photoLinks = await _photoLinkTimes(linked);

    return TunnelSources(
      now: now,
      goalByDay: bucketQuantitativeByDay(stepEntries, tunnelStepCountType),
      daySeconds: _secondsByDay(timeRows, yearStart),
      marks: {
        for (final entry in [...projects, ...events])
          if (entry.meta.memoryMark != null)
            entry.meta.id: switch (entry.meta.memoryMark!) {
              MemoryMark.mattered => TunnelMark.mattered,
              MemoryMark.quiet => TunnelMark.quiet,
            },
      },
      categories: [
        for (final category in categories)
          TunnelCategorySource(
            id: category.id,
            name: category.name,
            color: colorFromCssHex(category.color ?? defaultCategoryColorHex),
            place: places[category.id] ?? 0,
            weekSeconds: categorySeconds[category.id] ?? const [],
          ),
      ],
      projects: [
        for (final project in projects)
          _projectSource(
            project,
            categoryById[project.meta.categoryId],
            projectReports[project.meta.id],
            projectRows[project.meta.id] ?? const [],
            now,
          ),
      ],
      people: [
        for (final person in people)
          TunnelPersonSource(
            id: person.meta.id,
            name: person.data.title,
            color: PersonaAccentHues.forId(person.meta.id, Brightness.dark),
            checkIns: [
              for (final checkIn in checkInEntries.whereType<CheckInEntry>())
                if (checkIn.data.relationshipId == person.meta.id)
                  checkIn.meta.dateFrom,
            ],
          ),
      ],
      events: [
        for (final event in events)
          _eventSource(
            event,
            categoryById[event.meta.categoryId],
            linked[event.meta.id] ?? const [],
            projectByTask,
            peopleByEvent[event.meta.id] ?? const [],
            eventReports[event.meta.id],
            photoLinks[event.meta.id] ?? const {},
          ),
      ],
    );
  }

  /// The place of every category in the tunnel, hidden ones included, so that
  /// showing private entries moves nothing. A new place goes on the category as
  /// it is stored by then, with its old `updatedAt`, which the save moves by a
  /// millisecond only: an edit made on another device meanwhile is later and
  /// wins, and the category gets its place on the next visit.
  Future<Map<String, int>> _givePlaces() async {
    final categories = await _db.getAllCategoriesIncludingPrivate();
    final places = tunnelPlaces(categories);
    for (final category in categories) {
      final place = places[category.id];
      if (category.tunnelPlace == place) continue;
      await _persistence.updateCategory(
        category.id,
        (stored) {
          final meanwhile = stored.tunnelPlace;
          if (meanwhile == category.tunnelPlace) {
            return stored.copyWith(tunnelPlace: place);
          }
          // One that got a place meanwhile keeps it, on this visit too.
          if (meanwhile != null) places[category.id] = meanwhile;
          return null;
        },
      );
    }
    return places;
  }

  /// Saves the owner's [mark] on the event or project [entryId]. It syncs
  /// like any other edit of the entry. The mark is put on the entry as it is
  /// stored at the moment of the write, so an edit that lands meanwhile is
  /// kept.
  Future<bool> setMark(String entryId, TunnelMark mark) =>
      _persistence.updateEntity(
        entryId,
        (stored) => stored.copyWith(
          meta: stored.meta.copyWith(
            memoryMark: switch (mark) {
              TunnelMark.none => null,
              TunnelMark.mattered => MemoryMark.mattered,
              TunnelMark.quiet => MemoryMark.quiet,
            },
          ),
        ),
      );

  TunnelProjectSource _projectSource(
    ProjectEntry project,
    CategoryDefinition? category,
    AgentReportEntity? report,
    List<InsightsTimeRowRecord> timeRows,
    DateTime now,
  ) {
    final status = project.data.status;
    // A project archived after it was completed ended when it was completed.
    final completed = switch (status) {
      ProjectCompleted() => status,
      ProjectArchived() =>
        project.data.statusHistory.whereType<ProjectCompleted>().lastOrNull,
      _ => null,
    };
    final ended = completed ?? (status is ProjectArchived ? status : null);
    return TunnelProjectSource(
      id: project.meta.id,
      title: project.data.title,
      color: colorFromCssHex(category?.color ?? defaultCategoryColorHex),
      isTrip:
          category?.icon == CategoryIcon.travel ||
          category?.icon == CategoryIcon.airplane,
      categoryId: project.meta.categoryId,
      createdAt: project.meta.dateFrom,
      endedAt: ended?.createdAt,
      completed: completed != null,
      weekSeconds: _weekSeconds(timeRows, now),
      oneLiner: _text(report?.oneLiner),
      summary: _text(report?.tldr),
    );
  }

  TunnelEventSource _eventSource(
    JournalEvent event,
    CategoryDefinition? category,
    List<JournalEntity> linked,
    Map<String, String> projectByTask,
    List<String> personIds,
    AgentReportEntity? report,
    Map<String, DateTime> photoLinkedAt,
  ) {
    final images = linked.whereType<JournalImage>();
    // The cover the Events pages show: the owner's pick, or the photo linked
    // first.
    final cover =
        images
            .where((image) => image.meta.id == event.data.coverArtId)
            .firstOrNull ??
        defaultEventCover(images, linkedAt: photoLinkedAt);
    String? projectId;
    var media = 0;
    for (final entry in linked) {
      if (entry is JournalAudio || entry is JournalImage) media++;
      if (entry is Task) projectId ??= projectByTask[entry.meta.id];
    }
    final oneLiner = _text(report?.oneLiner);
    return TunnelEventSource(
      id: event.meta.id,
      at: event.meta.dateFrom,
      title: event.data.title,
      projectId: projectId,
      categoryId: event.meta.categoryId,
      personIds: personIds,
      oneLiner: oneLiner,
      // Without a word of its agent, what the user wrote on it themselves.
      summary:
          _text(report?.tldr) ??
          (oneLiner == null ? _text(event.entryText?.plainText) : null),
      mediaCount: media,
      stars: event.data.stars,
      novelty: event.data.novelty,
      color: category?.color == null ? null : colorFromCssHex(category!.color),
      photoPath: cover == null ? null : _photoOnDevice(cover),
    );
  }

  /// Where [image] is stored, or null while its file has not synced: the
  /// event then keeps its plain card.
  String? _photoOnDevice(JournalImage image) {
    final path = getFullImagePath(image);
    return File(path).existsSync() ? path : null;
  }

  /// When each photo was linked to each event that has more than one.
  Future<Map<String, Map<String, DateTime>>> _photoLinkTimes(
    Map<String, List<JournalEntity>> linked,
  ) async {
    final several = [
      for (final MapEntry(:key, :value) in linked.entries)
        if (value.whereType<JournalImage>().length > 1) key,
    ];
    final times = <String, List<(String, DateTime)>>{};
    for (final chunk in _chunks(several)) {
      for (final link in await _db.linksFromIds(chunk).get()) {
        if (entryLinkedAt(link) case final linkedAt?) {
          times.putIfAbsent(link.fromId, () => []).add((link.toId, linkedAt));
        }
      }
    }
    return times.map((id, links) => MapEntry(id, earliestLinkTimes(links)));
  }

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Entries of [type] from [since] on, newest first, read page by page.
  Future<List<JournalEntity>> _entriesSince(String type, DateTime since) async {
    final showPrivate = _showPrivate();
    final entries = <JournalEntity>[];
    for (var page = 0; page < _maxPages; page++) {
      final batch = await _db.getJournalEntities(
        types: [type],
        ids: null,
        starredStatuses: const [true, false],
        privateStatuses: showPrivate ? const [true, false] : const [false],
        flaggedStatuses: const [1, 0],
        offset: page * _pageSize,
      );
      entries.addAll(batch);
      if (batch.length < _pageSize) break;
      if (batch.last.meta.dateFrom.isBefore(since)) break;
    }
    return entries;
  }

  List<int> _weekSeconds(List<InsightsTimeRowRecord> rows, DateTime now) =>
      tunnelWeekSeconds([
        for (final row in rows) (from: row.dateFrom, to: row.dateTo),
      ], now);

  /// The seconds per week of [rows] for each category they count for.
  Map<String, List<int>> _secondsByCategory(
    List<InsightsTimeRowRecord> rows,
    DateTime now,
  ) {
    final byCategory = <String, List<InsightsTimeRowRecord>>{};
    for (final row in rows) {
      if (row.categoryId case final id?) {
        byCategory.putIfAbsent(id, () => []).add(row);
      }
    }
    return {
      for (final MapEntry(:key, :value) in byCategory.entries)
        key: _weekSeconds(value, now),
    };
  }

  /// The seconds of each day by category, counted as the time analysis counts
  /// them: two timers at once in one category are one.
  Map<DateTime, Map<String?, int>> _secondsByDay(
    List<InsightsTimeRowRecord> rows,
    DateTime yearStart,
  ) {
    final buckets = bucketize([
      for (final row in rows)
        InsightsTimeRow(
          dateFrom: row.dateFrom,
          dateTo: row.dateTo,
          categoryId: row.categoryId,
        ),
    ], windowStartDay: epochDay(yearStart));
    return {
      for (final MapEntry(key: day, value: cells) in buckets.days.entries)
        dayStart(day): {
          for (final MapEntry(key: id, value: cell) in cells.entries)
            id: cell.seconds,
        },
    };
  }

  /// What the time of [day] was tracked on, the most first: its tasks, and
  /// the entries on none that have words of their own.
  Future<List<TunnelDayEntry>> loadDay(DateTime day) async {
    final end = nextLocalMidnight(day);
    final rows = await _db.insightsTimeRows(start: day, end: end);
    if (rows.isEmpty) return const [];
    final (:links, :tasks) = await _linkedTasks(rows);
    // The task that gives an entry its category: the newest one that has any,
    // as in the query of the rows.
    final taskByEntry = <String, Task>{};
    for (final link in links) {
      final task = tasks[link.fromId];
      if (task == null) continue;
      final current = taskByEntry[link.toId];
      if (current == null || _comesFirst(task, current)) {
        taskByEntry[link.toId] = task;
      }
    }
    final loose = {
      for (final entry in await _db.getJournalEntitiesForIdsUnordered({
        for (final row in rows)
          if (!taskByEntry.containsKey(row.entryId)) row.entryId,
      }))
        entry.meta.id: entry,
    };
    final entries = <(String, String?), TunnelDayEntry>{};
    final ranges = <(String, String?), List<TimeRange>>{};
    for (final row in rows) {
      final task = taskByEntry[row.entryId];
      final title =
          task?.data.title ??
          loose[row.entryId]?.entryText?.plainText.trim().split('\n').first;
      if (title == null || title.isEmpty) continue;
      final from = row.dateFrom.isBefore(day) ? day : row.dateFrom;
      final to = row.dateTo.isAfter(end) ? end : row.dateTo;
      final id = task?.meta.id ?? row.entryId;
      final key = (id, row.categoryId);
      final tracked = ranges.putIfAbsent(key, () => [])
        ..add(TimeRange(start: from, end: to));
      entries[key] = (
        id: id,
        title: title,
        categoryId: row.categoryId,
        isTask: task != null,
        // Two timers at once are one here too, as in the total above it.
        seconds: intervalSeconds(mergeOverlappingRanges(tracked)),
      );
    }
    return entries.values.toList()
      ..sort((a, b) => b.seconds.compareTo(a.seconds));
  }

  static bool _comesFirst(Task a, Task b) {
    final categorized = (b.meta.categoryId == null ? 1 : 0).compareTo(
      a.meta.categoryId == null ? 1 : 0,
    );
    if (categorized != 0) return categorized > 0;
    final byDate = a.meta.dateFrom.compareTo(b.meta.dateFrom);
    return byDate != 0 ? byDate > 0 : a.meta.id.compareTo(b.meta.id) < 0;
  }

  /// The links into the entries of [rows], and the tasks among their sources.
  Future<({List<EntryLink> links, Map<String, Task> tasks})> _linkedTasks(
    List<InsightsTimeRowRecord> rows,
  ) async {
    final links = await _db.basicLinksForEntryIds({
      for (final row in rows) row.entryId,
    });
    // A link can come from anything; the lookup returns only what is live
    // and visible under the private switch.
    final tasks = <String, Task>{};
    for (final chunk in _chunks({for (final l in links) l.fromId}.toList())) {
      final sources = await _db.getJournalEntitiesForIdsUnordered(
        chunk.toSet(),
      );
      for (final task in sources.whereType<Task>()) {
        tasks[task.meta.id] = task;
      }
    }
    return (links: links, tasks: tasks);
  }

  /// The recorded time of each project: a time entry belongs to the project
  /// of the task it is logged on. Only a task the owner may see right now
  /// counts, so time on a hidden private task lights up nothing.
  Future<Map<String, List<InsightsTimeRowRecord>>> _rowsByProject(
    List<InsightsTimeRowRecord> rows,
  ) async {
    if (rows.isEmpty) return const {};
    final (:links, :tasks) = await _linkedTasks(rows);
    final projectByTask = await _db.getProjectIdMapForTasks(
      tasks.keys.toSet(),
    );
    // An entry on several project tasks counts once, for the first by id.
    final taskByEntry = <String, String>{};
    for (final link in links) {
      if (!projectByTask.containsKey(link.fromId)) continue;
      final current = taskByEntry[link.toId];
      if (current == null || link.fromId.compareTo(current) < 0) {
        taskByEntry[link.toId] = link.fromId;
      }
    }
    final byProject = <String, List<InsightsTimeRowRecord>>{};
    for (final row in rows) {
      final projectId = projectByTask[taskByEntry[row.entryId]];
      if (projectId == null) continue;
      byProject.putIfAbsent(projectId, () => []).add(row);
    }
    return byProject;
  }

  Future<Map<String, List<JournalEntity>>> _linkedEntries(
    Set<String> eventIds,
  ) async {
    final linked = <String, List<JournalEntity>>{};
    for (final chunk in _chunks(eventIds.toList())) {
      linked.addAll(await _db.getBulkLinkedEntities(chunk.toSet()));
    }
    return linked;
  }

  /// The people each event is on the timeline of.
  Future<Map<String, List<String>>> _peopleByEvent(Set<String> eventIds) async {
    final people = <String, List<String>>{};
    for (final chunk in _chunks(eventIds.toList())) {
      final links = await _db.typedLinksForTaskIds(
        chunk.toSet(),
        types: const {'RelationshipLink'},
      );
      for (final link in links) {
        if (!eventIds.contains(link.toId)) continue;
        people.putIfAbsent(link.toId, () => []).add(link.fromId);
      }
    }
    for (final ids in people.values) {
      ids.sort();
    }
    return people;
  }

  /// The latest agent report of each of [entryIds], by entry id.
  Future<Map<String, AgentReportEntity>> _reports(
    List<String> entryIds,
    String linkType,
  ) async {
    final agentByEntry = <String, String>{};
    for (final chunk in _chunks(entryIds)) {
      final links = await _agents.getLinksToMultiple(chunk, type: linkType);
      for (final entry in links.entries) {
        if (entry.value.isEmpty) continue;
        agentByEntry[entry.key] = entry.value.selectPrimary().fromId;
      }
    }
    if (agentByEntry.isEmpty) return const {};
    final reports = <String, AgentReportEntity>{};
    for (final chunk in _chunks(agentByEntry.values.toSet().toList())) {
      reports.addAll(
        await _agents.getLatestReportsByAgentIds(
          chunk,
          AgentReportScopes.current,
        ),
      );
    }
    return {
      for (final entry in agentByEntry.entries)
        if (reports[entry.value] != null) entry.key: reports[entry.value]!,
    };
  }

  static Iterable<List<String>> _chunks(List<String> ids) sync* {
    for (var i = 0; i < ids.length; i += _pageSize) {
      yield ids.sublist(i, (i + _pageSize).clamp(0, ids.length));
    }
  }
}
