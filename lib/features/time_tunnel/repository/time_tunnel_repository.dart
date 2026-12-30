import 'dart:io';
import 'dart:ui';

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/logic/day_tracked_work.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:lotti/features/design_system/theme/accent_hue_tokens.dart';
import 'package:lotti/features/insights/logic/time_bucketing.dart';
import 'package:lotti/features/insights/model/insights_models.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_threads.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_around_reader.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_check_in_reader.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_post_reader.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/device_messages.dart';
import 'package:lotti/logic/event_cover.dart';
import 'package:lotti/logic/event_places.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/project_event_lookup.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/time_range_utils.dart';

/// The most ids asked for in one query.
const int _chunkSize = 500;

/// The 52 weeks that end with [today], or as many that end [yearsBack] times 52
/// weeks before.
({DateTime from, DateTime to}) _yearOf(DateTime today, [int yearsBack = 0]) {
  const year = Duration(days: 7 * tunnelWeekCount);
  final to = _tomorrow(today).subtract(year * yearsBack);
  return (from: to.subtract(year), to: to);
}

DateTime _tomorrow(DateTime day) => DateTime(day.year, day.month, day.day + 1);

/// Whether the tunnel opened on [today] shows [event].
bool tunnelHolds(JournalEvent event, DateTime today) =>
    eventTookPlace(event) && event.meta.dateFrom.isBefore(_tomorrow(today));

/// Something the time of a day was tracked on: a task, or an entry on none.
typedef TunnelDayEntry = ({
  String id,
  String title,
  String? categoryId,
  bool isTask,
  int seconds,
});

/// Reads the years for the time tunnel from the databases on the device, and
/// saves the owner's mark on a memory. Nothing here touches the network.
class TimeTunnelRepository {
  new({
    required JournalDb journalDb,
    required AgentRepository agentRepository,
    required PersistenceLogic persistenceLogic,
    required this._showPrivate,
    this._messages = deviceMessages,
  }) : _db = journalDb,
       _agents = agentRepository,
       _persistence = persistenceLogic;

  final JournalDb _db;
  final AgentRepository _agents;
  final PersistenceLogic _persistence;
  final bool Function() _showPrivate;

  /// The language of the app, for a post that has no words of its own.
  final AppLocalizations Function() _messages;

  /// How far back the entries go for a tunnel opened on [today] that shows
  /// these of the imported [posts].
  Future<TunnelLife> life(
    DateTime today, {
    TunnelPosts posts = TunnelPosts.all,
  }) => _db.getEntryYears(
    before: _tomorrow(today),
    withPosts: posts != TunnelPosts.none,
    onlyPicturedPosts: posts == TunnelPosts.pictured,
    showPrivate: _showPrivate(),
  );

  /// Everything the tunnel draws for the 52 weeks ending with [today], or for as
  /// many that end [yearsBack] times 52 weeks before, but for the goal that
  /// lights them; see `TunnelGoalReader`.
  Future<TunnelSources> load(DateTime today, {int yearsBack = 0}) async {
    final (from: yearStart, to: now) = _yearOf(today, yearsBack);

    final (
      categories,
      projects,
      people,
      eventEntries,
      checkInEntries,
      postEntries,
      timeRows,
    ) = await (
      _db.getAllCategories(),
      _db.getVisibleProjects(),
      _db.getRelationships(),
      _entries('JournalEvent', yearStart, now),
      _entries('CheckIn', yearStart, now),
      _entries('SocialPost', yearStart, now),
      // Whole days: where the clocks change, a year ends an hour off midnight.
      _db.insightsTimeRows(
        start: DateTime(yearStart.year, yearStart.month, yearStart.day),
        end: _tomorrow(now.subtract(const Duration(microseconds: 1))),
      ),
    ).wait;

    final categoryById = {for (final c in categories) c.id: c};
    final places = await _givePlaces();
    final categorySeconds = _secondsByCategory(timeRows, now);
    final events = [
      for (final entry in eventEntries.whereType<JournalEvent>())
        if (eventTookPlace(entry)) entry,
    ];
    final eventIds = {for (final event in events) event.meta.id};

    final (
      projectRows,
      linked,
      peopleByEvent,
      eventReports,
      projectReports,
      personReports,
      (:projectByEvent, :firstEvents),
    ) = await (
      _rowsByProject(timeRows),
      _linkedEntries(eventIds),
      _peopleByEvent(eventIds),
      _reports(eventIds.toList(), AgentLinkTypes.agentEvent),
      _reports([
        for (final project in projects) project.meta.id,
      ], AgentLinkTypes.agentProject),
      _latestReports({
        for (final person in people) relationshipAgentIdFor(person.meta.id),
      }),
      _eventsOfProjects({for (final project in projects) project.meta.id}),
    ).wait;

    final taskIds = {
      for (final entries in linked.values)
        for (final task in entries.whereType<Task>()) task.meta.id,
    };
    final checkIns = checkInEntries.whereType<CheckInEntry>().toList();
    final postIds = {for (final post in postEntries) post.meta.id};
    final (
      projectByTask,
      photoLinks,
      closedReports,
      said,
      ofPosts,
      inEvents,
    ) = await (
      _db.getProjectIdMapForTasks(taskIds),
      _photoLinkTimes(linked),
      readTunnelReports(_db, linked),
      TunnelCheckInReader(db: _db, agents: _agents).read(
        from: yearStart,
        to: now,
        withPeople: checkIns,
        names: {for (final person in people) person.meta.id: person.data.title},
      ),
      _linkedEntries(postIds),
      _postsInEvents(postIds),
    ).wait;
    final spoken = [
      ...said,
      ...tunnelPosts(
        [
          for (final post in postEntries.whereType<SocialPostEntry>())
            // The event stands for it.
            if (!inEvents.contains(post.meta.id)) post,
        ],
        linked: ofPosts,
        messages: _messages(),
      ),
    ];

    return TunnelSources(
      now: now,
      daySeconds: _secondsByDay(timeRows, yearStart, now),
      marks: {
        for (final (id, mark) in [
          for (final entry in [...projects, ...events])
            (entry.meta.id, tunnelMarkOf(entry)),
          for (final source in spoken) (source.id, source.mark),
        ])
          if (mark != TunnelMark.none) id: mark,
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
            firstEvents[project.meta.id],
          ),
      ],
      people: [
        for (final person in people)
          TunnelPersonSource(
            id: person.meta.id,
            name: person.data.title,
            color: PersonaAccentHues.forId(person.meta.id, Brightness.dark),
            checkIns: [
              for (final checkIn in checkIns)
                if (checkIn.data.relationshipId == person.meta.id)
                  checkIn.meta.dateFrom,
            ],
            oneLiner: _text(
              personReports[relationshipAgentIdFor(person.meta.id)]?.oneLiner,
            ),
            summary: _text(
              personReports[relationshipAgentIdFor(person.meta.id)]?.tldr,
            ),
          ),
      ],
      events: [
        for (final event in events)
          _eventSource(
            event,
            categoryById[event.meta.categoryId],
            linked[event.meta.id] ?? const [],
            projectByEvent[event.meta.id],
            projectByTask,
            peopleByEvent[event.meta.id] ?? const [],
            eventReports[event.meta.id],
            photoLinks[event.meta.id] ?? const {},
            closedReports[event.meta.id],
          ),
      ],
      checkIns: spoken,
    );
  }

  /// Which of [projectIds] each event is linked with directly, and when the
  /// first event of each took place. All of them are read whatever the year, so
  /// a line begins in the same place before and after an older one is read. An
  /// event of a project that is not among [projectIds], such as one the user
  /// may not see right now, is as good as in none.
  Future<
    ({Map<String, String> projectByEvent, Map<String, DateTime> firstEvents})
  >
  _eventsOfProjects(Set<String> projectIds) async {
    final links = await _db.typedLinksForTaskIds(
      projectIds,
      types: const {'BasicLink'},
    );
    final projectByEvent =
        await projectsOfEvents({
            for (final link in links) ...[link.fromId, link.toId],
          }, journalDb: _db)
          ..removeWhere((_, projectId) => !projectIds.contains(projectId));
    final firstEvents = <String, DateTime>{};
    for (final event in await _db.getLiveEntitiesOfTypesByIds(
      projectByEvent.keys.toSet(),
      types: const {'JournalEvent'},
    )) {
      if (event is! JournalEvent || !eventTookPlace(event)) continue;
      final at = event.meta.dateFrom;
      firstEvents.update(
        projectByEvent[event.meta.id]!,
        (first) => at.isBefore(first) ? at : first,
        ifAbsent: () => at,
      );
    }
    return (projectByEvent: projectByEvent, firstEvents: firstEvents);
  }

  /// Which of [postIds] an event that took place holds, as far as the owner may see
  /// that right now.
  Future<Set<String>> _postsInEvents(Set<String> postIds) async {
    final postsByOther = <String, Set<String>>{};
    for (final chunk in _chunks(postIds.toList())) {
      for (final link in await _db.typedLinksForTaskIds(
        chunk.toSet(),
        types: const {'BasicLink'},
      )) {
        if (postIds.contains(link.toId)) {
          postsByOther.putIfAbsent(link.fromId, () => {}).add(link.toId);
        }
      }
    }
    final inEvents = <String>{};
    for (final chunk in _chunks(postsByOther.keys.toList())) {
      for (final event in await _db.getLiveEntitiesOfTypesByIds(
        chunk.toSet(),
        types: const {'JournalEvent'},
      )) {
        if (event is JournalEvent &&
            eventTookPlace(event) &&
            (_showPrivate() || event.meta.private != true)) {
          inEvents.addAll(postsByOther[event.meta.id]!);
        }
      }
    }
    return inEvents;
  }

  /// Everything around the event [eventId], from as long ago and as lately as there is
  /// anything about it. Null when there is no such event to see.
  Future<TunnelAround?> loadAround(String eventId) => TunnelAroundReader(
    db: _db,
    photoOnDevice: _photoOnDevice,
    messages: _messages,
  ).read(eventId);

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

  /// Saves the owner's [mark] on the event, project or check-in [entryId]. It syncs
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

  /// Saves the best moment the owner chose on the recording [recordingId].
  /// False when that is no recording.
  Future<bool> setHighlight(
    String recordingId,
    AudioHighlight highlight,
  ) async {
    var isRecording = false;
    final stored = await _persistence.updateEntity(recordingId, (stored) {
      isRecording = stored is JournalAudio;
      return stored is JournalAudio
          ? stored.copyWith(data: stored.data.copyWith(highlight: highlight))
          : null;
    });
    return stored && isRecording;
  }

  TunnelProjectSource _projectSource(
    ProjectEntry project,
    CategoryDefinition? category,
    AgentReportEntity? report,
    List<InsightsTimeRowRecord> timeRows,
    DateTime now,
    DateTime? firstEventAt,
  ) {
    final end = project.data.end;
    return TunnelProjectSource(
      id: project.meta.id,
      title: project.data.title,
      color: colorFromCssHex(category?.color ?? defaultCategoryColorHex),
      isTrip:
          category?.icon == CategoryIcon.travel ||
          category?.icon == CategoryIcon.airplane,
      categoryId: project.meta.categoryId,
      createdAt: project.meta.dateFrom,
      firstEventAt: firstEventAt,
      endedAt: end?.createdAt,
      completed: end is ProjectCompleted,
      weekSeconds: _weekSeconds(timeRows, now),
      oneLiner: _text(report?.oneLiner),
      summary: _story(report),
    );
  }

  TunnelEventSource _eventSource(
    JournalEvent event,
    CategoryDefinition? category,
    List<JournalEntity> linked,
    String? ownProjectId,
    Map<String, String> projectByTask,
    List<String> personIds,
    AgentReportEntity? report,
    Map<String, DateTime> photoLinkedAt,
    TunnelReport? closedReport,
  ) {
    final images = linked.whereType<JournalImage>();
    final posts = linked.whereType<SocialPostEntry>();
    // The cover the Events pages show: the owner's pick, or the photo linked
    // first.
    final cover =
        images
            .where((image) => image.meta.id == event.data.coverArtId)
            .firstOrNull ??
        defaultEventCover(images, linkedAt: photoLinkedAt);
    final photoPath = cover == null ? null : _photoOnDevice(cover);
    var projectId = ownProjectId;
    var media = 0;
    for (final entry in linked) {
      if (entry is JournalAudio || entry is JournalImage) media++;
      if (entry is Task) projectId ??= projectByTask[entry.meta.id];
    }
    final oneLiner = _text(report?.oneLiner);
    final account = _story(report);
    return TunnelEventSource(
      id: event.meta.id,
      at: event.meta.dateFrom,
      until: event.meta.dateTo,
      title: event.data.title,
      projectId: projectId,
      categoryId: event.meta.categoryId,
      personIds: personIds,
      oneLiner: oneLiner,
      // Without a word of its agent, what the user wrote on it themselves.
      summary:
          account ??
          (oneLiner == null ? _text(event.entryText?.plainText) : null),
      // Without one the card falls back to the one line.
      isSummaryByAgent: account != null || oneLiner != null,
      report: closedReport,
      hasAround:
          media > 0 ||
          closedReport != null ||
          linked.any(
            (it) =>
                (it is JournalEntry || it is SocialPostEntry) &&
                _text(it.entryText?.plainText) != null,
          ),
      mediaCount: media,
      stars: event.data.stars,
      novelty: event.data.novelty,
      intensity: event.data.intensity,
      color: category?.color == null ? null : colorFromCssHex(category!.color),
      photoPath: photoPath,
      awaitedPhoto: cover == null || photoPath != null
          ? null
          : (id: cover.meta.id, path: getFullImagePath(cover)),
      places: eventPlaces(event, linked),
      postPlaces: posts.isEmpty
          ? null
          : [
              for (final post in posts)
                ?tunnelPlaceOf(post, post.meta.dateFrom),
            ],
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

  /// What a card opens to: the paragraph written to be read again, or the
  /// short recap of a report from before there was one.
  static String? _story(AgentReportEntity? report) =>
      _text(report?.episode) ?? _text(report?.tldr);

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Whether something can be looked back on in the days from [from] up to [to]:
  /// an event that took place, or a check-in with words. The summary of a day
  /// that the app wrote is none.
  Future<bool> holdsMemories(DateTime from, DateTime to) async {
    final events = await _entries('JournalEvent', from, to);
    if (events.whereType<JournalEvent>().any(eventTookPlace)) {
      return true;
    }
    final (people, checkIns) = await (
      _db.getRelationships(),
      _entries('CheckIn', from, to),
    ).wait;
    final said = await TunnelCheckInReader(db: _db, agents: _agents).read(
      from: from,
      to: to,
      withPeople: checkIns.whereType<CheckInEntry>().toList(),
      names: {for (final person in people) person.meta.id: person.data.title},
    );
    return said.any((it) => it.checkIn.ownWords != null);
  }

  /// The entries of [type] made from [from] up to [to], newest first.
  Future<List<JournalEntity>> _entries(
    String type,
    DateTime from,
    DateTime to,
  ) => _db.getEntriesMadeBetween(
    type: type,
    from: from,
    to: to,
    showPrivate: _showPrivate(),
  );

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
    DateTime from,
    DateTime to,
  ) {
    final buckets = bucketize([
      for (final row in rows)
        InsightsTimeRow(
          dateFrom: row.dateFrom,
          dateTo: row.dateTo,
          categoryId: row.categoryId,
        ),
    ], windowStartDay: epochDay(from));
    return {
      for (final MapEntry(key: day, value: cells) in buckets.days.entries)
        // A day belongs to the year its noon is in.
        if (dayStart(day).add(const Duration(hours: 12)) case final noon
            when !noon.isBefore(from) && noon.isBefore(to))
          dayStart(day): {
            for (final MapEntry(key: id, value: cell) in cells.entries)
              id: cell.seconds,
          },
    };
  }

  /// The seconds tracked in each category in [month], without private entries
  /// whatever the app shows.
  Future<Map<String, int>> loadOpenTime(DateTime month) async {
    final end = DateTime(month.year, month.month + 1);
    final rows = await _db.insightsTimeRows(
      start: month,
      end: end,
      withPrivate: false,
    );
    final sums = <String, int>{};
    for (final day in _secondsByDay(rows, month, end).values) {
      for (final MapEntry(key: id, value: seconds) in day.entries) {
        if (id != null) sums[id] = (sums[id] ?? 0) + seconds;
      }
    }
    return sums;
  }

  /// What the time of [day] was tracked on, the most first: its tasks, and
  /// the entries on none that have words of their own.
  Future<List<TunnelDayEntry>> loadDay(DateTime day) async {
    final tracked = await loadDayTracked(_db, day);
    final loose = {
      for (final entry in await _db.getJournalEntitiesForIdsUnordered({
        for (final entry in tracked)
          if (entry.task == null) entry.entryId,
      }))
        entry.meta.id: entry,
    };
    final entries = <(String, String?), TunnelDayEntry>{};
    final ranges = <(String, String?), List<TimeRange>>{};
    for (final (:entryId, :categoryId, :range, :task) in tracked) {
      final title =
          task?.data.title ??
          loose[entryId]?.entryText?.plainText.trim().split('\n').first;
      if (title == null || title.isEmpty) continue;
      final id = task?.meta.id ?? entryId;
      final key = (id, categoryId);
      final ofKey = ranges.putIfAbsent(key, () => [])..add(range);
      entries[key] = (
        id: id,
        title: title,
        categoryId: categoryId,
        isTask: task != null,
        // Two timers at once are one here too, as in the total above it.
        seconds: intervalSeconds(mergeOverlappingRanges(ofKey)),
      );
    }
    return entries.values.toList()
      ..sort((a, b) => b.seconds.compareTo(a.seconds));
  }

  /// The recorded time of each project: a time entry belongs to the project
  /// of the task it is logged on. Only a task the owner may see right now
  /// counts, so time on a hidden private task lights up nothing.
  Future<Map<String, List<InsightsTimeRowRecord>>> _rowsByProject(
    List<InsightsTimeRowRecord> rows,
  ) async {
    if (rows.isEmpty) return const {};
    final (:links, :tasks) = await linkedTasksOf(_db, {
      for (final row in rows) row.entryId,
    });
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
    Set<String> ids,
  ) async {
    final linked = <String, List<JournalEntity>>{};
    for (final chunk in _chunks(ids.toList())) {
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
    final reports = await _latestReports(agentByEntry.values.toSet());
    return {
      for (final entry in agentByEntry.entries)
        if (reports[entry.value] != null) entry.key: reports[entry.value]!,
    };
  }

  /// The latest report of each agent, by agent id.
  Future<Map<String, AgentReportEntity>> _latestReports(
    Set<String> agentIds,
  ) async {
    final reports = <String, AgentReportEntity>{};
    for (final chunk in _chunks(agentIds.toList())) {
      reports.addAll(
        await _agents.getLatestReportsByAgentIds(
          chunk,
          AgentReportScopes.current,
        ),
      );
    }
    return reports;
  }

  static Iterable<List<String>> _chunks(List<String> ids) sync* {
    for (var i = 0; i < ids.length; i += _chunkSize) {
      yield ids.sublist(i, (i + _chunkSize).clamp(0, ids.length));
    }
  }
}
