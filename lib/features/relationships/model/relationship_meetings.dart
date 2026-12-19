import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:lotti/utils/stored_instant.dart';

/// A meeting's start rebuilt with its stored offset (ADR 0114): a meeting
/// written on a device in another zone is ahead or behind by the same
/// instant on every device.
DateTime relationshipMeetingStart(JournalEvent event) =>
    storedInstant(event.meta.dateFrom, event.meta.utcOffset);

/// Whether [event] is time the user spent with the person by [now]: it has
/// started and took place ([eventTookPlace]: not cancelled, missed or
/// postponed). Such a meeting is contact, and counts toward the cadence the
/// way a check-in does (ADR 0200).
bool relationshipMeetingHappened(JournalEvent event, DateTime now) =>
    eventTookPlace(event) &&
    !relationshipMeetingStart(event).isAfter(now.toUtc());

/// The newest meeting among [entries] that happened by [now], or null.
///
/// Newest by the stored `dateFrom`, as Phase A orders check-ins: the due day
/// is that stored day plus the cadence, so the meeting with the latest
/// stored day must win even where a later instant was written in another
/// zone.
JournalEvent? relationshipLastMeeting(
  Iterable<JournalEntity> entries,
  DateTime now,
) {
  JournalEvent? newest;
  for (final event in entries.whereType<JournalEvent>()) {
    if (!relationshipMeetingHappened(event, now)) continue;
    if (newest == null || _newer(event, newest)) newest = event;
  }
  return newest;
}

/// Whether [a] is newer than [b]: the later stored `dateFrom`, then the
/// later instant, then the greater id — so every device picks the same one
/// whatever order its read returned them in.
bool _newer(JournalEvent a, JournalEvent b) {
  final byDay = a.meta.dateFrom.compareTo(b.meta.dateFrom);
  if (byDay != 0) return byDay > 0;
  final byInstant = relationshipMeetingStart(
    a,
  ).compareTo(relationshipMeetingStart(b));
  if (byInstant != 0) return byInstant > 0;
  return a.meta.id.compareTo(b.meta.id) > 0;
}
