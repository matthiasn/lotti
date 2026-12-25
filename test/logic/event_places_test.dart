import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/event_places.dart';

final _start = DateTime(2026, 5, 13, 9);
final _end = DateTime(2026, 5, 13, 17);

Geolocation _at(DateTime at, double latitude) => Geolocation(
  createdAt: at,
  latitude: latitude,
  longitude: 10,
  geohashString: '',
);

Metadata _meta(String id, DateTime from, DateTime to) => Metadata(
  id: id,
  createdAt: from,
  updatedAt: from,
  dateFrom: from,
  dateTo: to,
);

JournalEvent _event({Geolocation? place, DateTime? end}) => JournalEntity.event(
  meta: _meta('event', _start, end ?? _end),
  data: const EventData(
    title: 'Launch day',
    stars: 0,
    status: EventStatus.completed,
  ),
  geolocation: place,
) as JournalEvent;

/// A note of [at], whose location was taken at [located].
JournalEntity _note(DateTime at, double latitude, {DateTime? located}) =>
    JournalEntity.journalEntry(
      meta: _meta('note-$latitude', at, at),
      geolocation: _at(located ?? at, latitude),
    );

void main() {
  final noon = DateTime(2026, 5, 13, 12);
  final later = DateTime(2026, 5, 13, 22);

  test('an event was where things were recorded while it ran, in order', () {
    final places = eventPlaces(_event(), [
      _note(later, 1),
      _note(noon, 2),
      _note(_start, 3),
      _note(_start.subtract(const Duration(hours: 1)), 4),
    ]);
    expect([for (final it in places) it.latitude], [3, 2]);
  });

  test('its own location is only where it was typed in', () {
    expect(eventPlaces(_event(place: _at(noon, 5)), []), isEmpty);
  });

  test('a place is never guessed', () {
    // Dated back into the event, but typed at home.
    expect(eventPlaces(_event(), [_note(noon, 1, located: later)]), isEmpty);
    // What a source without a fix reports, and what is on no globe.
    expect(eventPlaces(_event(), [_note(noon, 0)]), isEmpty);
    expect(eventPlaces(_event(), [_note(noon, double.nan)]), isEmpty);
    // Without a span nothing was during it.
    expect(eventPlaces(_event(end: _start), [_note(_start, 1)]), isEmpty);
  });
}
