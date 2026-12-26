import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/demo/media/demo_media_catalog.dart';
import 'package:lotti/features/demo/seed/earth_tour/demo_earth_tour.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_plan.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_en.dart';
import 'package:lotti/logic/event_places.dart';

void main() {
  // Early in the day: nothing of the tour may lie in the future even then.
  final now = DateTime(2026, 8, 1, 0, 30);
  final tour = DemoEarthTour.build(text: earthTourEn, now: now);
  final byId = {for (final it in tour.journalEntities) it.meta.id: it};
  final events = tour.journalEntities.whereType<JournalEvent>().toList();
  final tasks = tour.journalEntities.whereType<Task>().toList();

  Iterable<JournalEntity> linkedFrom(String id) => [
    for (final link in tour.links)
      if (link.fromId == id) byId[link.toId]!,
  ];

  test('spans two to three months with a stop every few days', () {
    final starts = [for (final event in events) event.meta.dateFrom]..sort();
    expect(events, hasLength(33));
    expect(
      starts.last.difference(starts.first).inDays,
      inInclusiveRange(60, 92),
    );
    for (var i = 1; i < starts.length; i++) {
      expect(starts[i].difference(starts[i - 1]).inDays, lessThanOrEqualTo(5));
    }
  });

  test('ids are unique and every link joins two things that are there', () {
    expect(byId, hasLength(tour.journalEntities.length));
    expect(
      {for (final link in tour.links) link.id},
      hasLength(tour.links.length),
    );
    for (final link in tour.links) {
      expect(byId, contains(link.fromId));
      expect(byId, contains(link.toId));
    }
    final categoryIds = {for (final it in tour.categories) it.id};
    expect(
      tour.journalEntities.where(
        (it) => !categoryIds.contains(it.meta.categoryId),
      ),
      isEmpty,
    );
  });

  test('nothing ends before it starts, and nothing that happened is ahead', () {
    for (final entity in tour.journalEntities) {
      expect(entity.meta.dateTo.isBefore(entity.meta.dateFrom), isFalse);
      expect(entity.meta.dateFrom.isBefore(now), isTrue);
      if (entity is! ProjectEntry) {
        expect(entity.meta.dateTo.isBefore(now), isTrue);
      }
    }
    expect(tour.daySummaries.where((it) => it.createdAt.isAfter(now)), isEmpty);
  });

  test('every event has two to four photos of its own, taken while it lasted '
      'and all on its map', () {
    final seen = <String>{};
    for (final event in events) {
      final photos = linkedFrom(event.meta.id).whereType<JournalImage>();
      expect(photos.length, inInclusiveRange(2, 4), reason: event.data.title);
      expect(event.data.coverArtId, photos.first.meta.id);
      expect(event.data.status, EventStatus.completed);
      expect(event.entryText!.plainText, isNotEmpty);
      for (final photo in photos) {
        expect(seen.add(photo.data.imageFile), isTrue);
        expect(photo.data.thumbHash, isNotNull);
      }
      // What the tunnel and the maps read: every photo has to count.
      expect(
        eventPlaces(event, photos),
        hasLength(photos.length),
        reason: event.data.title,
      );
    }
  });

  test('takes in the four anchor places', () {
    ({double lat, double lon}) at(String key) {
      final event = tourEvents.singleWhere((it) => it.key == key);
      return (lat: event.lat, lon: event.lon);
    }

    void near(String key, double lat, double lon) {
      expect(at(key).lat, closeTo(lat, 0.1), reason: key);
      expect(at(key).lon, closeTo(lon, 0.1), reason: key);
    }

    near('antarctica-briefing', -77.85, 166.67); // McMurdo
    near('nuuk-welcome', 64.18, -51.72);
    near('un-speech', 40.749, -73.968);
    near('liftoff', 5.239, -52.769); // Kourou
  });

  test('tasks belong to a project, hold a checklist and carry time', () {
    for (final task in tasks) {
      expect(
        tour.links.whereType<ProjectLink>().where((it) => it.toId == task.id),
        hasLength(1),
      );
      final checklist = byId[task.data.checklistIds!.single]! as Checklist;
      expect(checklist.data.linkedTasks, [task.id]);
      expect(checklist.data.linkedChecklistItems, isNotEmpty);
      for (final id in checklist.data.linkedChecklistItems) {
        final item = byId[id]! as ChecklistItem;
        expect(item.data.linkedChecklists, [checklist.meta.id]);
        if (task.data.status is TaskDone) expect(item.data.isChecked, isTrue);
      }
      final worked = linkedFrom(task.id).whereType<JournalEntry>();
      expect(worked.isEmpty, task.data.status is TaskOpen);
      expect(byId[task.data.coverArtId], isA<JournalImage>());
    }
    expect({for (final it in tasks) it.data.status.runtimeType}, hasLength(4));
    expect({for (final it in tasks) it.data.priority}, hasLength(4));
  });

  test('only what is still to do is due in the future', () {
    for (final task in tasks) {
      final isClosed =
          task.data.status is TaskDone || task.data.status is TaskRejected;
      expect(task.data.due!.isBefore(now), isClosed, reason: task.data.title);
    }
    expect(
      tour.journalEntities.whereType<ProjectEntry>().where(
        (it) => it.data.status is ProjectActive,
      ),
      hasLength(1),
    );
  });

  test('every photo in the catalog is used', () {
    expect(
      {for (final it in byId.values.whereType<JournalImage>()) it.meta.id},
      {for (final asset in earthTourMediaAssets) asset.id},
    );
  });
}
