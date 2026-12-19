import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/relationships/model/relationship_meetings.dart';

void main() {
  final now = DateTime.utc(2026, 8, 20, 12);

  JournalEvent event(
    String id,
    DateTime at, {
    EventStatus status = EventStatus.completed,
  }) => JournalEvent(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: EventData(title: id, stars: 0, status: status),
  );

  group('relationshipMeetingHappened', () {
    test('an event that has begun and took place happened', () {
      for (final status in [
        EventStatus.tentative,
        EventStatus.planned,
        EventStatus.ongoing,
        EventStatus.completed,
        EventStatus.rescheduled,
      ]) {
        expect(
          relationshipMeetingHappened(
            event('e', DateTime.utc(2026, 8, 18), status: status),
            now,
          ),
          isTrue,
          reason: status.name,
        );
      }
      // Starting this very instant counts: it has begun.
      expect(relationshipMeetingHappened(event('e', now), now), isTrue);
    });

    test('an event called off, or not begun yet, did not happen', () {
      for (final status in [
        EventStatus.cancelled,
        EventStatus.missed,
        EventStatus.postponed,
      ]) {
        expect(
          relationshipMeetingHappened(
            event('e', DateTime.utc(2026, 8, 18), status: status),
            now,
          ),
          isFalse,
          reason: status.name,
        );
      }
      expect(
        relationshipMeetingHappened(event('e', DateTime.utc(2026, 8, 21)), now),
        isFalse,
      );
    });
  });

  group('relationshipLastMeeting', () {
    test('is the newest event that happened, ignoring every other entry', () {
      final older = event('older', DateTime.utc(2026, 8, 10));
      final newest = event('newest', DateTime.utc(2026, 8, 18));
      final entries = <JournalEntity>[
        older,
        JournalEntity.journalEntry(
          meta: Metadata(
            id: 'note',
            createdAt: now,
            updatedAt: now,
            dateFrom: now,
            dateTo: now,
          ),
          entryText: const EntryText(plainText: 'A note is not contact.'),
        ),
        newest,
        event(
          'cancelled',
          DateTime.utc(2026, 8, 19),
          status: EventStatus.cancelled,
        ),
        event('ahead', DateTime.utc(2026, 8, 22)),
      ];

      expect(relationshipLastMeeting(entries, now), newest);
    });

    // The due day is the stored day plus the cadence, so the stored day
    // decides — not the instant, which another zone's offset moves.
    test('is the newest by stored date, whatever offset each was written '
        'with', () {
      JournalEvent at(String id, DateTime stored, int utcOffset) {
        final e = event(id, stored);
        return e.copyWith(meta: e.meta.copyWith(utcOffset: utcOffset));
      }

      // 23:00 at −02:00 is 01:00 UTC on the 19th; 00:00 at +02:00 is 22:00
      // UTC on the 18th. The later stored day still wins.
      final west = at('west', DateTime(2026, 8, 18, 23), -120);
      final east = at('east', DateTime(2026, 8, 19), 120);

      expect(relationshipLastMeeting([west, east], now), east);
      expect(relationshipLastMeeting([east, west], now), east);
    });

    // Devices read the timeline in no fixed order, so a tie on the stored
    // date must not leave the choice to it.
    test('breaks a tie on the stored date by instant, then by id, in any '
        'order', () {
      JournalEvent at(String id, int utcOffset) {
        final e = event(id, DateTime(2026, 8, 18, 19));
        return e.copyWith(meta: e.meta.copyWith(utcOffset: utcOffset));
      }

      // The same stored 19:00, written west (later instant) and east.
      final west = at('west', -120);
      final east = at('east', 120);
      expect(relationshipLastMeeting([west, east], now), west);
      expect(relationshipLastMeeting([east, west], now), west);

      final a = at('a', 0);
      final b = at('b', 0);
      expect(relationshipLastMeeting([a, b], now), b);
      expect(relationshipLastMeeting([b, a], now), b);
    });

    test('is null when no event happened', () {
      expect(relationshipLastMeeting(const [], now), isNull);
      expect(
        relationshipLastMeeting([event('ahead', DateTime.utc(2026, 9))], now),
        isNull,
      );
    });
  });
}
