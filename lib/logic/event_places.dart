import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';

/// Whether [entity] and its location were both recorded while [event] ran, its
/// first and last instant included.
///
/// Both times count because either alone can put the user's home on the event:
/// a note typed at home afterwards can be dated back into it, and keeps the
/// location, and the time, of where it was typed. An event without a span — a
/// new one starts and ends at the same instant — holds nothing.
bool wasRecordedDuring(JournalEvent event, JournalEntity entity) {
  final Metadata(dateFrom: start, dateTo: end) = event.meta;
  if (!end.isAfter(start)) return false;
  return [entity.meta.dateFrom, ?entity.geolocation?.createdAt].every(
    (moment) => !moment.isBefore(start) && !moment.isAfter(end),
  );
}

/// The one place that stands for [event]: where the first of its [linked] entries
/// was recorded while it ran. Null when none was, rather than a guess: its own
/// location is only where it was typed in.
Geolocation? eventPlace(JournalEvent event, Iterable<JournalEntity> linked) {
  final there = [
    for (final entity in linked)
      if (entity.geolocation case final place?
          when place.isPlottable && wasRecordedDuring(event, entity))
        place,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return there.firstOrNull;
}
