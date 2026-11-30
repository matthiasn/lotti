import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/concurrent_content_key.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';

import 'task_document_fixtures.dart';

void main() {
  group('concurrentContentKey -', () {
    test(
      'is the same for two versions that differ only in a left-out field',
      () {
        final onA = taskDocumentEntry(
          clock: {'a': 2},
          current: taskDocumentRef(3),
        );
        final onB = taskDocumentEntry(
          clock: {'b': 1},
          current: taskDocumentRef(4),
          deleted: true,
        );

        String key(TaskDocumentEntry entity) => concurrentContentKey(
          entity,
          metaFields: const {'vectorClock', 'deletedAt'},
          dataFields: const {'current'},
        );

        expect(key(onA), key(onB));
      },
    );

    test('differs, and orders, by a field it keeps', () {
      final first = taskDocumentEntry(clock: {'a': 1}, title: 'Alpha');
      final second = taskDocumentEntry(clock: {'a': 1}, title: 'Beta');

      expect(
        concurrentContentKey(first).compareTo(concurrentContentKey(second)),
        lessThan(0),
      );
    });

    test('keeps the clock unless it is left out', () {
      final onA = taskDocumentEntry(clock: {'a': 1});
      final onB = taskDocumentEntry(clock: {'b': 1});

      expect(concurrentContentKey(onA), isNot(concurrentContentKey(onB)));
      expect(
        concurrentContentKey(onA, metaFields: const {'vectorClock'}),
        concurrentContentKey(onB, metaFields: const {'vectorClock'}),
      );
    });

    test('takes an entity without `data`, such as a plain journal entry', () {
      final entry = JournalEntity.journalEntry(
        meta: taskDocumentEntry(clock: {'a': 1}).meta,
        entryText: const EntryText(plainText: 'Kept'),
      );

      expect(
        concurrentContentKey(entry, dataFields: const {'current'}),
        contains('"plainText":"Kept"'),
      );
    });

    test('sorts keys at every depth, so field order never decides', () {
      final key = concurrentContentKey(
        taskDocumentEntry(clock: {'z': 1, 'a': 1}),
      );

      expect(key.indexOf('"data"'), lessThan(key.indexOf('"meta"')));
      expect(key, contains('"vectorClock":{"a":1,"z":1}'));
      expect(key.indexOf('"createdAt"'), lessThan(key.indexOf('"updatedAt"')));
    });
  });
}
