import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/model/goal_assessment.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';

/// Builds the goal timeline's item list from the two stores that hold it.
///
/// [entries] are the journal entries linked to the goal; [assessments] are the
/// agent-side daily reflections. Result is **newest first**, which is the way a
/// goal's story is read — the opposite of an event's, which runs forward
/// through a single day. Newest by the day an item is filed under
/// ([GoalTimelineItem.day]), then by when it was said.
///
/// Only the reflection standing for each day appears — a day reflected on
/// three times is one beat — but the history is NOT scoped to
/// [specVersionId]: the rail is the goal's only reflection surface, so a
/// verdict recorded under superseded criteria must survive a spec revision
/// rather than vanish with its notes. A dated rail row carries its own
/// temporal context; only the day STRIP's colouring stays spec-scoped,
/// because there a verdict silently recolours the current criteria's week.
///
/// A **null** [specVersionId] still means the current spec is not known yet,
/// and withholds reflections entirely — reflections rendered before the
/// health resolves would keep standing on a health error.
///
/// Photos stand on the rail too, a day's as one [GoalPhotosItem]. Entries of
/// any other kind are dropped rather than rendered as something they are not
/// — AI responses and tasks are surfaced elsewhere.
List<GoalTimelineItem> goalTimelineItems({
  required List<JournalEntity> entries,
  required List<GoalAssessmentRecord> assessments,
  String? specVersionId,
}) {
  final items = <GoalTimelineItem>[
    for (final entity in entries) ?goalCheckInFrom(entity),
    ..._photosByDay(entries),
    if (specVersionId != null)
      for (final record in latestAssessmentsByDay(assessments).values)
        GoalReflectionItem(record),
  ];

  return items..sort((a, b) {
    // The day first: a recording about Saturday made on Monday sits with
    // Saturday's, in the order it was said.
    final byDay = b.day.compareTo(a.day);
    if (byDay != 0) return byDay;
    final byTime = b.at.compareTo(a.at);
    // Two things recorded in the same second still need a stable order, or
    // the rail reshuffles itself between rebuilds.
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  });
}

Iterable<GoalPhotosItem> _photosByDay(List<JournalEntity> entries) {
  final photos =
      entries
          .whereType<JournalImage>()
          .where((photo) => !photo.isDeleted)
          .toList()
        ..sort((a, b) {
          final byTime = b.meta.dateFrom.compareTo(a.meta.dateFrom);
          return byTime != 0 ? byTime : b.meta.id.compareTo(a.meta.id);
        });
  final byDay = <DateTime, List<JournalImage>>{};
  for (final photo in photos) {
    byDay.putIfAbsent(GoalPhotosItem([photo]).day, () => []).add(photo);
  }
  return byDay.values.map(GoalPhotosItem.new);
}

/// One labelled run of items per day they are filed under
/// ([GoalTimelineItem.day]), in the order [items] arrived, with the day itself — a stable identity, where the label changes
/// when the day turns.
///
/// The label is produced by [labelForDay] so this stays locale-agnostic; the
/// caller decides whether a day reads as "Today" or "Friday, August 15".
List<({DateTime day, String label, List<GoalTimelineItem> items})>
groupGoalItemsByDay(
  List<GoalTimelineItem> items, {
  required String Function(DateTime day) labelForDay,
}) {
  final groups =
      <({DateTime day, String label, List<GoalTimelineItem> items})>[];
  DateTime? currentDay;

  for (final item in items) {
    final day = item.day;
    if (currentDay == null || day != currentDay) {
      currentDay = day;
      groups.add((
        day: day,
        label: labelForDay(day),
        items: <GoalTimelineItem>[],
      ));
    }
    groups.last.items.add(item);
  }
  return groups;
}
