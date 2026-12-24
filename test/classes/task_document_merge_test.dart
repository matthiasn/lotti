import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/classes/vector_clock.dart';

import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'task_document_fixtures.dart';

void main() {
  test(
    "a version's ref carries its id, number and creation time, what the "
    'merge orders by',
    () {
      final version = taskDocumentVersionEntry(number: 3, id: 'v3');

      expect(version.ref, taskDocumentRef(3, id: 'v3'));
    },
  );

  group('compareTaskDocumentVersionRefs -', () {
    test('no version is older than any version', () {
      expect(compareTaskDocumentVersionRefs(null, taskDocumentRef(1)), -1);
      expect(compareTaskDocumentVersionRefs(taskDocumentRef(1), null), 1);
      expect(compareTaskDocumentVersionRefs(null, null), 0);
    });

    test(
      'a higher number is newer even when it was written earlier, so a '
      'device with a skewed clock cannot roll the document back',
      () {
        expect(
          compareTaskDocumentVersionRefs(
            taskDocumentRef(4),
            taskDocumentRef(3, second: 60),
          ),
          greaterThan(0),
        );
      },
    );

    test(
      'two versions with one number, written over the same base on two '
      'devices, are ordered by when they were written, then by id',
      () {
        expect(
          compareTaskDocumentVersionRefs(
            taskDocumentRef(4, second: 2, id: 'a'),
            taskDocumentRef(4, second: 1, id: 'z'),
          ),
          greaterThan(0),
        );
        expect(
          compareTaskDocumentVersionRefs(
            taskDocumentRef(4, id: 'z'),
            taskDocumentRef(4, id: 'a'),
          ),
          greaterThan(0),
        );
      },
    );
  });

  group('mergeConcurrentTaskDocumentVersions -', () {
    test(
      'a rename on one device and a confirmed version on another both '
      'survive, in either order',
      () {
        final renamed = taskDocumentEntry(
          clock: {'a': 2},
          title: 'One-pager for the client',
          current: taskDocumentRef(3),
          editedSecond: 20,
        );
        final confirmed = taskDocumentEntry(
          clock: {'a': 1, 'b': 1},
          current: taskDocumentRef(4, second: 10),
          editedSecond: 10,
        );

        final ab = mergeConcurrentTaskDocumentVersions(renamed, confirmed);
        final ba = mergeConcurrentTaskDocumentVersions(confirmed, renamed);

        expect(ab, ba);
        expect(ab.data.title, 'One-pager for the client');
        expect(ab.data.current, taskDocumentRef(4, second: 10));
        expect(ab.meta.vectorClock, const VectorClock({'a': 2, 'b': 1}));
      },
    );

    test('a rename made on another device while a hand-written version was '
        'being described keeps both the new title and the description, in '
        'either order', () {
      const description = TaskDocumentDescription(
        versionId: 'version-4',
        oneLiner: 'When the colony is fed.',
      );
      // The description is written without moving the edit instant, so the
      // rename at second 20 is the later edit.
      final written = taskDocumentEntry(
        clock: {'a': 1, 'b': 2},
        current: taskDocumentRef(4, second: 10),
        editedSecond: 10,
      );
      final described = written.copyWith(
        data: written.data.copyWith(description: description),
      );
      final renamed = taskDocumentEntry(
        clock: {'a': 2},
        title: 'One-pager for the client',
        current: taskDocumentRef(3),
        editedSecond: 20,
      );

      final ab = mergeConcurrentTaskDocumentVersions(described, renamed);
      final ba = mergeConcurrentTaskDocumentVersions(renamed, described);

      expect(ab, ba);
      expect(ab.data.title, 'One-pager for the client');
      expect(ab.data.current, taskDocumentRef(4, second: 10));
      expect(ab.data.description, description);
    });

    test('a description of a version the merged row does not show is '
        'dropped, whichever side held it', () {
      TaskDocumentEntry describedAs(TaskDocumentEntry entry) => entry.copyWith(
        data: entry.data.copyWith(
          description: const TaskDocumentDescription(
            versionId: 'version-3',
            oneLiner: 'An older text.',
          ),
        ),
      );
      final earlier = taskDocumentEntry(
        clock: {'a': 2},
        current: taskDocumentRef(3),
        editedSecond: 5,
      );
      final later = taskDocumentEntry(
        clock: {'a': 1, 'b': 1},
        current: taskDocumentRef(4, second: 10),
        editedSecond: 10,
      );

      for (final (a, b) in [
        (describedAs(earlier), later),
        (earlier, describedAs(later)),
      ]) {
        final ab = mergeConcurrentTaskDocumentVersions(a, b);

        expect(ab, mergeConcurrentTaskDocumentVersions(b, a));
        expect(ab.data.current?.id, 'version-4');
        expect(ab.data.description, isNull);
      }
    });

    test('two descriptions of the version shown pick the same one on every '
        'device, whatever else differs', () {
      TaskDocumentEntry saying(String oneLiner, {required int second}) {
        final entry = taskDocumentEntry(
          clock: {'a': second},
          current: taskDocumentRef(4),
          editedSecond: second,
        );
        return entry.copyWith(
          data: entry.data.copyWith(
            description: TaskDocumentDescription(
              versionId: 'version-4',
              oneLiner: oneLiner,
            ),
          ),
        );
      }

      // The greater by its JSON, not the one on the later edit.
      final first = saying('When the colony is fed.', second: 9);
      final second = saying('How the colony is fed.', second: 12);

      final ab = mergeConcurrentTaskDocumentVersions(first, second);

      expect(ab, mergeConcurrentTaskDocumentVersions(second, first));
      expect(ab.data.description?.oneLiner, 'When the colony is fed.');
      expect(ab.meta.updatedAt, second.meta.updatedAt);
    });

    test(
      'two versions confirmed over the same base pick the same one on every '
      'device',
      () {
        final onA = taskDocumentEntry(
          clock: {'a': 2},
          current: taskDocumentRef(4, second: 5, id: 'from-a'),
          editedSecond: 5,
        );
        final onB = taskDocumentEntry(
          clock: {'a': 1, 'b': 1},
          current: taskDocumentRef(4, second: 9, id: 'from-b'),
          editedSecond: 9,
        );

        expect(
          mergeConcurrentTaskDocumentVersions(onA, onB).data.current?.id,
          'from-b',
        );
        expect(
          mergeConcurrentTaskDocumentVersions(onB, onA).data.current?.id,
          'from-b',
        );
      },
    );

    test('a deletion on either side survives, in either order', () {
      final deleted = taskDocumentEntry(
        clock: {'a': 2},
        current: taskDocumentRef(3),
        deleted: true,
      );
      final edited = taskDocumentEntry(
        clock: {'a': 1, 'b': 1},
        current: taskDocumentRef(4),
        editedSecond: 30,
      );

      final ab = mergeConcurrentTaskDocumentVersions(deleted, edited);
      final ba = mergeConcurrentTaskDocumentVersions(edited, deleted);

      expect(ab, ba);
      expect(ab.isDeleted, isTrue);
      // The later edit still decides the rest of the row.
      expect(ab.data.current, taskDocumentRef(4));
    });

    test(
      'two edits at the same instant are broken by their content, not by the '
      'clock or by which side the device held',
      () {
        // The clock would pick A (node `a`: 2 > 1); the content picks B.
        final onA = taskDocumentEntry(clock: {'a': 2}, title: 'From A');
        final onB = taskDocumentEntry(clock: {'a': 1, 'b': 1}, title: 'From B');

        final ab = mergeConcurrentTaskDocumentVersions(onA, onB);
        final ba = mergeConcurrentTaskDocumentVersions(onB, onA);

        expect(ab, ba);
        expect(ab.data.title, 'From B');
      },
    );

    test(
      'the later edit is the later instant, not the later-looking clock '
      'face: an edit from a zone ahead names an earlier moment',
      () {
        // As a row reads back: the writer's clock face, without a zone,
        // beside the writer's offset.
        TaskDocumentEntry inZone(TaskDocumentEntry e, int offsetMinutes) {
          final t = e.meta.updatedAt;
          return e.copyWith(
            meta: e.meta.copyWith(
              updatedAt: DateTime(
                t.year,
                t.month,
                t.day,
                t.hour,
                t.minute,
                t.second,
              ),
              utcOffset: offsetMinutes,
            ),
          );
        }

        // 10 s on a clock three hours ahead is before 5 s here.
        final fromEast = inZone(
          taskDocumentEntry(clock: {'a': 2}, title: 'East', editedSecond: 10),
          180,
        );
        final here = inZone(
          taskDocumentEntry(
            clock: {'a': 1, 'b': 1},
            title: 'Here',
            editedSecond: 5,
          ),
          0,
        );

        expect(
          mergeConcurrentTaskDocumentVersions(fromEast, here).data.title,
          'Here',
        );
        expect(
          mergeConcurrentTaskDocumentVersions(here, fromEast).data.title,
          'Here',
        );
      },
    );

    test(
      'two edits without an offset rank the same on every device: their '
      "stamps are read as UTC, not in the reading device's zone",
      () {
        tz_data.initializeTimeZones();
        // An older build's row, as a device in Tokyo parses it: 12:00 with
        // no offset. Read in Tokyo's zone it would be 03:00Z, and lose.
        final legacy = taskDocumentEntry(clock: {'a': 2}, title: 'Legacy');
        final noOffset = legacy.copyWith(
          meta: legacy.meta.copyWith(
            updatedAt: tz.TZDateTime(
              tz.getLocation('Asia/Tokyo'),
              2026,
              3,
              15,
              12,
            ),
            utcOffset: null,
          ),
        );
        final here = taskDocumentEntry(clock: {'a': 1, 'b': 1}, title: 'Here');
        final elevenUtc = here.copyWith(
          meta: here.meta.copyWith(
            updatedAt: DateTime(2026, 3, 15, 11),
            utcOffset: 0,
          ),
        );

        expect(
          mergeConcurrentTaskDocumentVersions(noOffset, elevenUtc).data.title,
          'Legacy',
        );
        expect(
          mergeConcurrentTaskDocumentVersions(elevenUtc, noOffset).data.title,
          'Legacy',
        );
      },
    );

    test(
      'three concurrent versions reach the same row whichever arrives last, '
      'though the joined clock would order the tie differently',
      () {
        // `a` and `c` were edited in the same second, `b` earlier. Joining
        // `b`'s clock into `a` lifts `a`'s clock key above `c`'s, so a
        // clock tie-break kept `a` on one device and `c` on the other,
        // under one clock that never merged again.
        final a = taskDocumentEntry(
          clock: {'A': 1, 'B': 1},
          title: 'a',
          editedSecond: 10,
        );
        final b = taskDocumentEntry(
          clock: {'A': 5},
          title: 'b',
          editedSecond: 5,
        );
        final c = taskDocumentEntry(
          clock: {'A': 1, 'C': 1},
          title: 'c',
          editedSecond: 10,
        );

        final bLast = mergeConcurrentTaskDocumentVersions(
          mergeConcurrentTaskDocumentVersions(a, c),
          b,
        );
        final cLast = mergeConcurrentTaskDocumentVersions(
          mergeConcurrentTaskDocumentVersions(a, b),
          c,
        );

        expect(cLast, bLast);
        expect(bLast.data.title, 'c');
        expect(
          bLast.meta.vectorClock,
          const VectorClock({'A': 5, 'B': 1, 'C': 1}),
        );
      },
    );

    test('every closing of either side stays, in the order they were made, and '
        'of two for one version the earlier', () {
      TaskDocumentClosing at(
        int second,
        String id, [
        String title = 'Brief',
      ]) => TaskDocumentClosing(
        versionId: id,
        title: title,
        closedAt: taskDocFixtureEpoch.add(Duration(seconds: second)),
      );
      for (final (one, other, kept) in [
        ([at(3, 'v1')], null, [at(3, 'v1')]),
        ([at(5, 'v2')], [at(3, 'v1')], [at(3, 'v1'), at(5, 'v2')]),
        ([at(3, 'v2')], [at(3, 'v1')], [at(3, 'v1'), at(3, 'v2')]),
        ([at(3, 'v1', 'B')], [at(3, 'v1', 'A')], [at(3, 'v1', 'A')]),
        (
          [at(3, 'v1'), at(9, 'v3')],
          [at(4, 'v1'), at(5, 'v2')],
          [at(3, 'v1'), at(5, 'v2'), at(9, 'v3')],
        ),
      ]) {
        final a = taskDocumentEntry(clock: {'a': 1}, closings: one);
        final b = taskDocumentEntry(
          clock: {'b': 1},
          current: taskDocumentRef(2),
          editedSecond: 60,
          closings: other,
        );
        for (final merged in [
          mergeConcurrentTaskDocumentVersions(a, b),
          mergeConcurrentTaskDocumentVersions(b, a),
        ]) {
          expect(merged.data.closings, kept);
          expect(merged.data.closing, kept.last);
          expect(merged.data.current?.number, 2);
        }
      }
    });

    test('a report stays closed when the version it shows was confirmed, also '
        'where another one was confirmed later', () {
      TaskDocumentClosing at(int second, int version) => TaskDocumentClosing(
        versionId: taskDocumentRef(version).id,
        title: 'Brief',
        closedAt: taskDocFixtureEpoch.add(Duration(seconds: second)),
      );
      final a = taskDocumentEntry(clock: {'a': 1}, closings: [at(20, 1)]);
      final b = taskDocumentEntry(
        clock: {'b': 1},
        current: taskDocumentRef(2),
        editedSecond: 9,
        closings: [at(10, 2)],
      );
      final merged = mergeConcurrentTaskDocumentVersions(a, b);
      expect(merged.data.isClosed, isTrue);
      expect(merged.data.closing, at(10, 2));

      // Changed since: the one confirmed last is what was closed.
      final changed = merged.data.copyWith(current: taskDocumentRef(3));
      expect(changed.isClosed, isFalse);
      expect(changed.closing, at(20, 1));
    });

    test('two deletions keep the earlier time, in either order', () {
      final early = taskDocumentEntry(clock: {'a': 1}, deleted: true);
      final late = taskDocumentEntry(
        clock: {'b': 1},
        deleted: true,
        editedSecond: 9,
      );

      for (final merged in [
        mergeConcurrentTaskDocumentVersions(early, late),
        mergeConcurrentTaskDocumentVersions(late, early),
      ]) {
        expect(merged.meta.deletedAt, early.meta.deletedAt);
        expect(merged.meta.updatedAt, late.meta.updatedAt);
      }
    });

    glados.Glados2<int, int>(
      glados.any.intInRange(0, 64),
      glados.any.intInRange(0, 64),
    ).test(
      'every device computes the same row, whichever version it held first',
      (left, right) {
        TaskDocumentEntry version(int seed, String host) => taskDocumentEntry(
          clock: {host: 1 + seed % 3},
          title: 'Title ${seed % 4}',
          current: seed % 5 == 0
              ? null
              : taskDocumentRef(
                  1 + seed % 3,
                  second: seed % 4,
                  id: 'v${seed % 6}',
                ),
          editedSecond: seed % 3,
          deleted: seed % 7 == 0,
        );
        final a = version(left, 'a');
        final b = version(right, 'b');

        final ab = mergeConcurrentTaskDocumentVersions(a, b);
        final ba = mergeConcurrentTaskDocumentVersions(b, a);

        expect(ab, ba);
        // The document never goes back to an older version.
        expect(
          compareTaskDocumentVersionRefs(ab.data.current, a.data.current),
          greaterThanOrEqualTo(0),
        );
        expect(
          compareTaskDocumentVersionRefs(ab.data.current, b.data.current),
          greaterThanOrEqualTo(0),
        );
        // A deletion on either side survives.
        expect(ab.isDeleted, a.isDeleted || b.isDeleted);
        // The clock includes both.
        expect(
          ab.meta.vectorClock,
          VectorClock.merge(a.meta.vectorClock, b.meta.vectorClock),
        );
      },
      tags: 'glados',
    );

    glados.Glados3<int, int, int>(
      glados.any.intInRange(0, 64),
      glados.any.intInRange(0, 64),
      glados.any.intInRange(0, 64),
    ).test(
      'three devices reach the same row whatever order the versions arrive in',
      (first, second, third) {
        TaskDocumentEntry version(int seed, String host) => taskDocumentEntry(
          clock: {'shared': seed % 4, host: 1 + seed % 3},
          title: 'Title ${seed % 4}',
          current: seed % 5 == 0
              ? null
              : taskDocumentRef(1 + seed % 3, id: 'v${seed % 6}'),
          editedSecond: seed % 2,
          closings: seed % 3 == 0
              ? null
              : [
                  for (final (order, id) in [seed % 6, 6 + seed % 2].indexed)
                    TaskDocumentClosing(
                      versionId: 'v$id',
                      title: 'Title ${seed % 5}',
                      closedAt: taskDocFixtureEpoch.add(
                        Duration(seconds: seed ~/ 4 % 3 + order),
                      ),
                    ),
                ],
        );
        final a = version(first, 'a');
        final b = version(second, 'b');
        final c = version(third, 'c');
        TaskDocumentEntry merge(TaskDocumentEntry x, TaskDocumentEntry y) =>
            mergeConcurrentTaskDocumentVersions(x, y);

        final reference = merge(merge(a, b), c);
        expect(merge(a, merge(b, c)), reference);
        expect(merge(merge(a, c), b), reference);
        expect(merge(merge(b, c), a), reference);
        expect(merge(reference, b), reference);
      },
      tags: 'glados',
    );
  });

  group('mergeConcurrentTaskDocumentVersionRows -', () {
    // One confirmed proposal applied on two devices before either synced:
    // the same derived id and text, written at different times.
    final early = taskDocumentVersionEntry(
      number: 4,
      clock: {'a': 1},
      writtenSecond: 10,
    );
    final late = taskDocumentVersionEntry(
      number: 4,
      clock: {'b': 1},
      writtenSecond: 20,
    );
    const joined = VectorClock({'a': 1, 'b': 1});

    test('keeps the later write, under the join of both clocks, in either '
        'order', () {
      final merged = mergeConcurrentTaskDocumentVersionRows(early, late);

      expect(mergeConcurrentTaskDocumentVersionRows(late, early), merged);
      expect(merged.meta.updatedAt, late.meta.updatedAt);
      expect(merged.data, late.data);
      expect(merged.meta.vectorClock, joined);
    });

    test('keeps a deleted copy over a live one, even when the live copy is '
        'the later write, in either order (#5255)', () {
      final deleted = taskDocumentVersionEntry(
        number: 4,
        clock: {'b': 1},
        deleted: true,
      );

      final merged = mergeConcurrentTaskDocumentVersionRows(late, deleted);

      expect(mergeConcurrentTaskDocumentVersionRows(deleted, late), merged);
      expect(merged.isDeleted, isTrue);
      expect(merged.meta.updatedAt, deleted.meta.updatedAt);
    });

    test(
      'three copies reach the same row whatever order they arrive in, '
      'though the joined clock would order the tie differently',
      () {
        final a = taskDocumentVersionEntry(
          number: 4,
          clock: {'A': 1, 'B': 1},
          writtenSecond: 10,
        );
        final b = taskDocumentVersionEntry(
          number: 4,
          clock: {'A': 5},
          writtenSecond: 5,
        );
        final c = taskDocumentVersionEntry(
          number: 4,
          clock: {'A': 1, 'C': 1},
          writtenSecond: 10,
          changeSummary: 'from c',
        );
        TaskDocumentVersionEntry merge(
          TaskDocumentVersionEntry x,
          TaskDocumentVersionEntry y,
        ) => mergeConcurrentTaskDocumentVersionRows(x, y);

        expect(merge(merge(a, b), c), merge(merge(a, c), b));
      },
    );

    test('of two writes at the same instant, picks one by content in either '
        'order', () {
      final twin = taskDocumentVersionEntry(
        number: 4,
        clock: {'b': 1},
        writtenSecond: 10,
      );

      expect(
        mergeConcurrentTaskDocumentVersionRows(early, twin),
        mergeConcurrentTaskDocumentVersionRows(twin, early),
      );
    });
  });
}
