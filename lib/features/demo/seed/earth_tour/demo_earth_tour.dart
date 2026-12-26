import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/demo/media/demo_media_catalog.dart';
import 'package:lotti/features/demo/seed/demo_dates.dart';
import 'package:lotti/features/demo/seed/demo_ids.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_details.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_plan.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_text.dart';
import 'package:lotti/utils/geohash.dart';

/// Twelve weeks in which a penguin delegation travels around Earth: what the
/// time tunnel, its map, the events and the people of the demo world show.
///
/// Like `DemoTutorialContent` it is no part of the penguin-logistics fixture,
/// so the manual screenshots stay as they are.
class DemoEarthTour {
  new _({
    required this.categories,
    required this.journalEntities,
    required this.links,
    required this.daySummaries,
  });

  /// Builds the tour told in [text], ending the day before [now].
  factory build({required EarthTourText text, required DateTime now}) =>
      _TourBuilder(text, now).build();

  final List<CategoryDefinition> categories;

  /// Every journal entity, those that others refer to first.
  final List<JournalEntity> journalEntities;
  final List<EntryLink> links;

  /// What the planner wrote about the days, for the agent database.
  final List<DaySummaryEntity> daySummaries;
}

class _TourBuilder {
  new(this._text, this._now) : _dates = DemoDates(_now);

  final EarthTourText _text;
  final DateTime _now;
  final DemoDates _dates;

  final List<JournalEntity> _entities = [];
  final List<EntryLink> _links = [];

  DemoEarthTour build() {
    tourPeople.forEach(_addPerson);
    tourProjects.forEach(_addProject);
    tourEvents.forEach(_addEvent);
    tourTasks.forEach(_addTask);
    return DemoEarthTour._(
      categories: [
        _category(
          earthTourMissionCategoryId,
          _text.mission,
          '#F2A541',
          CategoryIcon.airplane,
        ),
        _category(
          earthTourScienceCategoryId,
          _text.science,
          '#8E7CF0',
          CategoryIcon.science,
        ),
      ],
      journalEntities: List.unmodifiable(_entities),
      links: List.unmodifiable(_links),
      daySummaries: [
        for (final MapEntry(:key, :value) in _text.days.entries)
          _daySummary(key, value),
      ],
    );
  }

  CategoryDefinition _category(
    String id,
    String name,
    String color,
    CategoryIcon icon,
  ) => CategoryDefinition(
    id: id,
    createdAt: _now,
    updatedAt: _now,
    name: name,
    vectorClock: null,
    private: false,
    active: true,
    color: color,
    icon: icon,
  );

  Metadata _meta(
    String id,
    DateTime from, {
    required String categoryId,
    DateTime? to,
  }) => Metadata(
    id: id,
    createdAt: from,
    updatedAt: from,
    dateFrom: from,
    dateTo: to ?? from,
    categoryId: categoryId,
  );

  void _link(String fromId, String toId, DateTime at) => _links.add(
    EntryLink.basic(
      id: demoUuid('link-$fromId-$toId'),
      fromId: fromId,
      toId: toId,
      createdAt: at,
      updatedAt: at,
      vectorClock: null,
    ),
  );

  void _addImage(
    String id,
    DateTime at, {
    String? caption,
    Geolocation? place,
  }) {
    final asset = earthTourMediaAssets.singleWhere((it) => it.id == id);
    _entities.add(
      JournalImage(
        meta: _meta(id, at, categoryId: asset.categoryId),
        data: ImageData(
          capturedAt: at,
          imageId: '$id-file',
          imageFile: asset.fileName,
          imageDirectory: asset.imageDirectory,
          thumbHash: asset.thumbHash,
        ),
        entryText: caption == null ? null : EntryText(plainText: caption),
        geolocation: place,
      ),
    );
  }

  void _addPerson(String key) {
    final (name, about) = _text.people[key]!;
    final id = earthTourPersonId(key);
    final met = _dates.daysAgo(tourEvents.first.day, 8);
    final status = RelationshipStatus.active(
      id: demoUuid('earth-tour-person-status-$key'),
      createdAt: met,
      utcOffset: met.timeZoneOffset.inMinutes,
    );
    _addImage(earthTourPortraitId(key), met);
    _entities.add(
      RelationshipEntry(
        meta: _meta(id, met, categoryId: earthTourMissionCategoryId),
        data: RelationshipData(
          title: name,
          status: status,
          statusHistory: [status],
          avatarImageId: earthTourPortraitId(key),
        ),
        entryText: EntryText(plainText: about),
      ),
    );
  }

  String _projectId(String key) => demoUuid('earth-tour-project-$key');

  void _addProject(TourProject project) {
    final (title, about) = _text.projects[project.key]!;
    final from = _dates.daysAgo(project.from, 8);
    final to = project.to;
    final active = ProjectStatus.active(
      id: demoUuid('earth-tour-project-active-${project.key}'),
      createdAt: from,
      utcOffset: from.timeZoneOffset.inMinutes,
    );
    final end = to == null ? _dates.inDays(14, 18) : _dates.daysAgo(to, 21);
    final status = to == null
        ? active
        : ProjectStatus.completed(
            id: demoUuid('earth-tour-project-completed-${project.key}'),
            createdAt: end,
            utcOffset: end.timeZoneOffset.inMinutes,
          );
    _entities.add(
      ProjectEntry(
        meta: _meta(
          _projectId(project.key),
          from,
          to: end,
          categoryId: earthTourCategoryOf(project.key),
        ),
        data: ProjectData(
          title: title,
          status: status,
          statusHistory: [active, if (to != null) status],
          dateFrom: from,
          dateTo: end,
          targetDate: end,
        ),
        entryText: EntryText(plainText: about),
      ),
    );
  }

  void _addEvent(TourEvent event) {
    final (title, text, captions) = _text.events[event.key]!;
    final (stars, novelty, intensity) = tourRatings[event.key]!;
    final id = earthTourEventId(event.key);
    final categoryId = earthTourCategoryOf(event.project);
    final from = _dates.daysAgo(event.day, event.hour);
    // Counted in minutes so that both ends of the event hold a photo.
    final step = event.hours * 60 ~/ (event.photos + 1);

    _entities.add(
      JournalEvent(
        meta: _meta(
          id,
          from,
          to: from.add(Duration(hours: event.hours)),
          categoryId: categoryId,
        ),
        data: EventData(
          title: title,
          stars: stars,
          status: EventStatus.completed,
          coverArtId: earthTourPhotoId(event.key, 1),
          novelty: novelty,
          intensity: intensity,
        ),
        entryText: EntryText(plainText: text),
      ),
    );
    for (var index = 0; index < event.photos; index++) {
      final photoId = earthTourPhotoId(event.key, index + 1);
      final at = from.add(Duration(minutes: step * (index + 1)));
      // Two hundred metres on for each photo: the map joins them to a walk.
      final latitude = event.lat + index * 0.0018;
      final longitude = event.lon + index * 0.0012;
      _addImage(
        photoId,
        at,
        caption: captions[index],
        // The time tunnel puts an event where its photos were taken.
        place: Geolocation(
          createdAt: at,
          latitude: latitude,
          longitude: longitude,
          geohashString: getGeoHash(latitude: latitude, longitude: longitude),
          utcOffset: at.timeZoneOffset.inMinutes,
        ),
      );
      _link(id, photoId, at);
    }
    _link(_projectId(event.project), id, from);
    for (final person in event.people) {
      final personId = earthTourPersonId(person);
      _links.add(
        EntryLink.relationship(
          id: demoUuid('link-$personId-$id'),
          fromId: personId,
          toId: id,
          createdAt: from,
          updatedAt: from,
          vectorClock: null,
        ),
      );
    }
  }

  void _addTask(TourTask task) {
    final (title, text, steps) = _text.tasks[task.key]!;
    final id = demoUuid('earth-tour-task-${task.key}');
    final checklistId = demoUuid('earth-tour-checklist-${task.key}');
    final categoryId = earthTourCategoryOf(task.project);
    final due = _dates.inDays(-task.due, 17);
    final from = task.sessions.isEmpty
        ? _dates.daysAgo(2, 12)
        : _dates.daysAgo(task.sessions.first.$1, 8);
    final (coverEvent, coverNumber) = task.cover;
    final coverId = earthTourPhotoId(coverEvent, coverNumber);
    final isDone = task.state == TourTaskState.done;
    final closedAt = task.sessions.isEmpty ? from : _endOf(task.sessions.last);

    final statusId = demoUuid('earth-tour-status-${task.key}');
    final offset = closedAt.timeZoneOffset.inMinutes;
    final opened = TaskStatus.open(
      id: '$statusId-open',
      createdAt: from,
      utcOffset: from.timeZoneOffset.inMinutes,
    );
    final status = switch (task.state) {
      TourTaskState.open => opened,
      TourTaskState.inProgress => TaskStatus.inProgress(
        id: statusId,
        createdAt: from,
        utcOffset: from.timeZoneOffset.inMinutes,
      ),
      TourTaskState.done => TaskStatus.done(
        id: statusId,
        createdAt: closedAt,
        utcOffset: offset,
      ),
      TourTaskState.rejected => TaskStatus.rejected(
        id: statusId,
        createdAt: closedAt,
        utcOffset: offset,
      ),
    };
    final checked = switch (task.state) {
      TourTaskState.open => 0,
      TourTaskState.inProgress => steps.length ~/ 2,
      TourTaskState.done || TourTaskState.rejected => steps.length,
    };
    final itemIds = [
      for (final (index, _) in steps.indexed)
        demoUuid('earth-tour-item-${task.key}-$index'),
    ];
    for (final (index, step) in steps.indexed) {
      _entities.add(
        ChecklistItem(
          meta: _meta(itemIds[index], from, categoryId: categoryId),
          data: ChecklistItemData(
            id: itemIds[index],
            title: step,
            isChecked: index < checked,
            linkedChecklists: [checklistId],
            checkedAt: index < checked ? closedAt : null,
          ),
        ),
      );
    }
    final estimate = Duration(
      minutes: task.sessions.isEmpty
          ? 60
          : task.sessions.fold(0, (sum, it) => sum + it.$3) ~/ 30 * 30,
    );
    _entities
      ..add(
        Checklist(
          meta: _meta(checklistId, from, categoryId: categoryId),
          data: ChecklistData(
            title: title,
            linkedChecklistItems: itemIds,
            linkedTasks: [id],
          ),
        ),
      )
      ..add(
        Task(
          meta: _meta(
            id,
            from,
            to: isDone ? closedAt : null,
            categoryId: categoryId,
          ),
          data: TaskData(
            title: title,
            dateFrom: from,
            dateTo: isDone ? closedAt : from,
            status: status,
            statusHistory: [opened, if (status != opened) status],
            checklistIds: [checklistId],
            estimate: estimate,
            due: due,
            priority: task.priority,
            coverArtId: coverId,
          ),
          entryText: EntryText(plainText: text),
        ),
      );
    _link(id, coverId, from);
    if (task.event case final event?) {
      _link(earthTourEventId(event), id, from);
    }
    _links.add(
      EntryLink.project(
        id: demoUuid('link-${_projectId(task.project)}-$id'),
        fromId: _projectId(task.project),
        toId: id,
        createdAt: from,
        updatedAt: from,
        vectorClock: null,
      ),
    );
    for (final (index, session) in task.sessions.indexed) {
      final sessionId = demoUuid('earth-tour-session-${task.key}-$index');
      final start = _dates.daysAgo(session.$1, session.$2);
      _entities.add(
        JournalEntry(
          meta: _meta(
            sessionId,
            start,
            to: _endOf(session),
            categoryId: categoryId,
          ),
          // As the timer saves it when nothing was typed.
          entryText: const EntryText(plainText: ''),
        ),
      );
      _link(id, sessionId, start);
    }
  }

  DateTime _endOf(TourSession session) =>
      _dates.daysAgo(session.$1, session.$2).add(Duration(minutes: session.$3));

  DaySummaryEntity _daySummary(int daysAgo, String text) {
    final written = _dates.daysAgo(daysAgo, 21);
    final dayId = dayAgentIdForDate(written);
    return DaySummaryEntity(
      id: dayAgentSummaryEntityId(dayId),
      agentId: perDayAgentId(dayId),
      dayId: dayId,
      text: text,
      createdAt: written,
      updatedAt: written,
      vectorClock: null,
    );
  }
}
