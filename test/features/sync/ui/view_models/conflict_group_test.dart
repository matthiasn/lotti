import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import '../widgets/conflicts/conflict_test_entities.dart';

const _mac = VectorClock({'mac': 14, 'phone': 13});
const _phone = VectorClock({'mac': 13, 'phone': 14});

TaskStatus _status(TaskStatus Function(String, DateTime, int) build) =>
    build('st', DateTime(2024, 3, 15, 9), 0);

final TaskStatus _done = _status(
  (id, at, offset) => TaskStatus.done(id: id, createdAt: at, utcOffset: offset),
);
final TaskStatus _inProgress = _status(
  (id, at, offset) =>
      TaskStatus.inProgress(id: id, createdAt: at, utcOffset: offset),
);

void main() {
  group('conflictHost', () {
    String? hostOf(Map<String, int>? clock, List<Map<String, int>?> others) {
      JournalEntity version(Map<String, int>? clock) => JournalEntry(
        meta: metaOf().copyWith(
          vectorClock: clock == null ? null : VectorClock(clock),
        ),
      );
      final subject = version(clock);
      return conflictHost(subject, [subject, ...others.map(version)]);
    }

    test('is the one host whose counter is ahead of every other version', () {
      expect(
        hostOf(
          {'a': 2, 'b': 1},
          [
            {'a': 1, 'b': 2},
          ],
        ),
        'a',
      );
      expect(
        hostOf(
          {'a': 2, 'b': 1, 'c': 1},
          [
            {'a': 1, 'b': 2, 'c': 1},
            {'a': 1, 'b': 1, 'c': 2},
          ],
        ),
        'a',
      );
    });

    test('a host the others have never heard of is ahead', () {
      expect(
        hostOf(
          {'a': 1, 'new': 0},
          [
            {'a': 1, 'b': 1},
          ],
        ),
        'new',
      );
    });

    test('is unknown when several are ahead, or none is', () {
      expect(
        hostOf(
          {'a': 2, 'b': 2},
          [
            {'a': 1, 'b': 1, 'c': 1},
          ],
        ),
        isNull,
      );
      expect(
        hostOf(
          {'a': 1},
          [
            {'a': 1, 'b': 1},
          ],
        ),
        isNull,
      );
      // Ahead of one version only does not single the device out.
      expect(
        hostOf(
          {'a': 2},
          [
            {'a': 1, 'b': 1},
            {'a': 2, 'c': 1},
          ],
        ),
        isNull,
      );
    });

    test('is unknown for a version without a clock', () {
      expect(
        hostOf(null, [
          {'a': 1},
        ]),
        isNull,
      );
      expect(hostOf({'a': 1}, [null]), 'a');
    });
  });

  group('groupConflicts', () {
    test('open versions of one entry are one row, resolved ones are not', () {
      final groups = groupConflicts(
        [
          conflictOf(
            entryOf(vectorClock: _mac),
            createdAt: DateTime(2024, 3, 15, 8),
          ),
          conflictOf(taskOf(), createdAt: DateTime(2024, 3, 15, 9)),
          conflictOf(
            entryOf(vectorClock: _phone),
            createdAt: DateTime(2024, 3, 15, 10),
          ),
          conflictOf(
            entryOf(),
            status: ConflictStatus.resolved,
            createdAt: DateTime(2024, 3, 15, 7),
          ),
          conflictOf(
            entryOf(),
            status: ConflictStatus.resolved,
            createdAt: DateTime(2024, 3, 15, 6),
          ),
        ],
        stored: {'e1': entryOf(text: 'stored')},
        ownHost: 'mac',
      );

      expect(
        [for (final g in groups) (g.id, g.status, g.createdAt.hour)],
        [
          ('e1', ConflictStatus.unresolved, 10),
          ('task-1', ConflictStatus.unresolved, 9),
          ('e1', ConflictStatus.resolved, 7),
          ('e1', ConflictStatus.resolved, 6),
        ],
      );
      expect(groups.first.versions, hasLength(3));
      expect(groups.first.versions.first.entryText?.plainText, 'stored');
      expect(groups.first.ownHost, 'mac');
      // The entry is gone from this device: the conflict's version is left.
      expect(groups[1].stored, isNull);
      expect(groups[1].versions, hasLength(1));
    });

    test('one private version makes the row private', () {
      ConflictGroup group({bool stored = false, bool version = false}) =>
          groupConflicts(
            [conflictOf(entryOf(private: version))],
            stored: {'e1': entryOf(private: stored)},
          ).single;

      expect(group().isPrivate, isFalse);
      expect(group(stored: true).isPrivate, isTrue);
      expect(group(version: true).isPrivate, isTrue);
    });
  });

  group('summarizeConflict', () {
    test("this device leads, even when another's version is newer", () {
      final summary = summarizeConflict([
        entryOf(
          text: 'phone',
          vectorClock: _phone,
          updatedAt: DateTime(2024, 3, 15, 12),
        ),
        entryOf(
          text: 'mac',
          vectorClock: _mac,
          updatedAt: DateTime(2024, 3, 15, 8),
        ),
      ], ownHost: 'mac');

      expect([for (final v in summary.versions) v.host], ['mac', 'phone']);
    });

    test('a refused save of this device goes by its own host', () {
      // The other device's version is the stored one; the save that lost is
      // the open conflict.
      final group = groupConflicts(
        [conflictOf(entryOf(text: 'mine', vectorClock: _mac))],
        stored: {'e1': entryOf(text: 'theirs', vectorClock: _phone)},
        ownHost: 'mac',
      ).single;

      final own = group.summary.versions.first;
      expect(own.host, 'mac');
      expect(own.passage, 'mine');
    });

    test('the newest comes first when this device wrote none of them', () {
      final summary = summarizeConflict([
        entryOf(vectorClock: _phone, updatedAt: DateTime(2024, 3, 15, 8)),
        entryOf(vectorClock: _mac, updatedAt: DateTime(2024, 3, 15, 9)),
      ], ownHost: 'console');

      expect([for (final v in summary.versions) v.host], ['mac', 'phone']);
    });

    test('shows two short fields in order and names the rest', () {
      final summary = summarizeConflict([
        taskOf(
          title: 'A',
          text: 'x',
          status: _done,
          priority: TaskPriority.p0Urgent,
          due: DateTime(2024, 4),
          vectorClock: _mac,
        ),
        taskOf(
          title: 'B',
          text: 'y',
          status: _inProgress,
          vectorClock: _phone,
        ),
      ], ownHost: 'mac');

      expect(summary.versions.first.values, [
        (EntryField.status, 'DONE'),
        (EntryField.priority, 'P0'),
      ]);
      expect(summary.versions.last.values, [
        (EntryField.status, 'IN PROGRESS'),
        (EntryField.priority, 'P2'),
      ]);
      expect(summary.versions.first.passage, isNull);
      expect(summary.rest, [
        EntryField.title,
        EntryField.body,
        EntryField.dueDate,
      ]);
      expect(summary.isIdentical, isFalse);
    });

    test('three versions each keep their own value', () {
      const console = VectorClock({'mac': 13, 'phone': 13, 'console': 14});
      final summary = summarizeConflict([
        taskOf(status: _done, vectorClock: _mac),
        // Agrees with the first in status and differs in the title.
        taskOf(status: _done, title: 'Other', vectorClock: _phone),
        taskOf(status: _inProgress, vectorClock: console),
      ], ownHost: 'mac');

      final byHost = {
        for (final v in summary.versions) v.host: v.values.single.$2,
      };
      expect(byHost, {
        'mac': 'DONE',
        'phone': 'DONE',
        'console': 'IN PROGRESS',
      });
      expect(summary.rest, [EntryField.title]);
    });

    test('where only text differs, the passage from there on is shown', () {
      final summary = summarizeConflict([
        entryOf(
          text: 'Manifest\n38 crates, dented.\nAll shared.',
          vectorClock: _mac,
        ),
        entryOf(
          text: 'Manifest\n40 crates, missing.\nAll shared.',
          vectorClock: _phone,
        ),
      ], ownHost: 'mac');

      expect(summary.name, 'Manifest');
      expect(
        [for (final v in summary.versions) v.passage],
        ['38 crates, dented.', '40 crates, missing.'],
      );
      expect(summary.rest, isEmpty);
    });

    test('a passage one version lacks is empty, not missing', () {
      final summary = summarizeConflict([
        entryOf(text: 'Same start', vectorClock: _mac),
        entryOf(text: 'Same start and more', vectorClock: _phone),
      ], ownHost: 'mac');

      expect(
        [for (final v in summary.versions) v.passage],
        ['', 'and more'],
      );
    });

    test('titles come before texts, which the line below names', () {
      final summary = summarizeConflict([
        taskOf(title: 'Inspect habitat', text: 'x', vectorClock: _mac),
        taskOf(title: 'Launch habitat', text: 'y', vectorClock: _phone),
      ], ownHost: 'mac');

      expect(summary.versions.first.passage, 'Inspect habitat');
      expect(summary.rest, [EntryField.body]);
    });

    test('texts that differ in white space alone have no passage', () {
      final summary = summarizeConflict([
        entryOf(text: 'one two', vectorClock: _mac),
        entryOf(text: 'one  two', vectorClock: _phone),
      ]);

      expect(summary.versions.map((v) => v.passage), everyElement(isNull));
      expect(summary.rest, [EntryField.body]);
      expect(summary.isIdentical, isFalse);
    });

    test('a deletion is one, and the other version names the row', () {
      final deleted = JournalEntry(
        meta: metaOf(deletedAt: DateTime(2024, 3, 15, 13), vectorClock: _mac),
        entryText: const EntryText(plainText: 'Old name'),
      );
      final summary = summarizeConflict([
        deleted,
        entryOf(text: 'New name', vectorClock: _phone),
      ], ownHost: 'mac');

      expect(summary.name, 'New name');
      expect([for (final v in summary.versions) v.isDeleted], [true, false]);
      expect(summary.versions.last.values, isEmpty);
      expect(summary.versions.last.passage, isNull);
      expect(summary.isIdentical, isFalse);
      // Deleted everywhere, the entry still goes by the name it had.
      expect(summarizeConflict([deleted]).name, 'Old name');
      // A purge keeps no name: one that is only deleted is asked first.
      final purged = deleted.toPurgedTombstone(DateTime(2024, 4));
      expect(summarizeConflict([purged, deleted]).name, 'Old name');
      expect(summarizeConflict([purged]).name, '');
    });

    test('versions that agree are identical', () {
      final summary = summarizeConflict([
        entryOf(vectorClock: _mac),
        entryOf(vectorClock: _phone),
      ]);

      expect(summary.isIdentical, isTrue);
      expect(summary.rest, isEmpty);
    });

    test('entries of two types say so', () {
      final summary = summarizeConflict([
        entryOf(vectorClock: _mac),
        audioOf(duration: const Duration(minutes: 1)),
      ]);

      expect(summary.typesDiffer, isTrue);
      expect(summary.isIdentical, isFalse);
    });

    for (final MapEntry(key: label, value: (entity, name))
        in entriesOfEveryType.entries) {
      test('names and compares an entry of type $label', () {
        final mine = entity.copyWith(
          meta: entity.meta.copyWith(starred: true, vectorClock: _mac),
        );
        final theirs = entity.copyWith(
          meta: entity.meta.copyWith(starred: false, vectorClock: _phone),
        );
        final summary = summarizeConflict([theirs, mine], ownHost: 'mac');

        expect(summary.name, name);
        expect(
          [for (final v in summary.versions) v.values],
          [
            [(EntryField.starred, 'true')],
            [(EntryField.starred, 'false')],
          ],
        );
        expect(summary.rest, isEmpty);
      });
    }
  });
}
