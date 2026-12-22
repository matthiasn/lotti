import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/logic/event_cover.dart';

import '../test_data/test_data.dart';

void main() {
  JournalImage photo(String id, DateTime createdAt) => testImageEntry.copyWith(
    meta: testImageEntry.meta.copyWith(id: id, createdAt: createdAt),
  );

  group('defaultEventCover', () {
    test('is the photo linked first, however old each photo is', () {
      final reused = photo('reused', DateTime(2020));
      final first = photo('first', DateTime(2026, 5));
      expect(defaultEventCover([reused, first]), reused);
      expect(
        defaultEventCover(
          [reused, first],
          linkedAt: {'first': DateTime(2026, 5), 'reused': DateTime(2026, 6)},
        ),
        first,
      );
    });

    test('breaks a tie by id, and is null without photos', () {
      final a = photo('a', DateTime(2026));
      final b = photo('b', DateTime(2026));
      expect(defaultEventCover([b, a]), a);
      expect(defaultEventCover([a, b]), a);
      expect(defaultEventCover(const <JournalImage>[]), isNull);
    });
  });

  test('an entry linked twice counts from its earliest link', () {
    expect(
      earliestLinkTimes([
        ('a', DateTime(2026, 3)),
        ('b', DateTime(2026, 2)),
        ('a', DateTime(2026)),
        ('a', DateTime(2026, 4)),
      ]),
      {'a': DateTime(2026), 'b': DateTime(2026, 2)},
    );
  });

  test('a link is dated to the fraction of a second, or by its column when '
      'its payload does not parse', () {
    final at = DateTime(2026, 5, 1, 12, 0, 0, 250);
    final row = linkedDbEntity(
      EntryLink.basic(
        id: 'link',
        fromId: 'event',
        toId: 'photo',
        createdAt: at,
        updatedAt: at,
        vectorClock: null,
      ),
    );
    expect(entryLinkedAt(row), at);
    expect(
      entryLinkedAt(row.copyWith(serialized: 'broken')),
      row.createdAt,
    );
  });
}
