import 'package:glados/glados.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/rating_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:mocktail/mocktail.dart' hide any;
import 'package:mocktail/mocktail.dart' as mocktail show any;

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

final _day = DateTime(2026, 6, 8);

JournalEntry _entry({
  required String id,
  required int startHour,
  int durationMinutes = 60,
  String? categoryId,
  bool deleted = false,
}) {
  final start = _day.add(Duration(hours: startHour));
  return JournalEntity.journalEntry(
    meta: Metadata(
      id: id,
      createdAt: _day,
      updatedAt: _day,
      dateFrom: start,
      dateTo: start.add(Duration(minutes: durationMinutes)),
      categoryId: categoryId,
      deletedAt: deleted ? _day : null,
    ),
    entryText: const EntryText(plainText: 'recorded work'),
  ) as JournalEntry;
}

Task _task({
  required String id,
  String? categoryId,
  bool deleted = false,
}) {
  return JournalEntity.task(
    meta: Metadata(
      id: id,
      createdAt: _day,
      updatedAt: _day,
      dateFrom: _day,
      dateTo: _day,
      categoryId: categoryId,
      deletedAt: deleted ? _day : null,
    ),
    data: TaskData(
      status: TaskStatus.open(
        id: '$id-status',
        createdAt: _day,
        utcOffset: 0,
      ),
      dateFrom: _day,
      dateTo: _day,
      statusHistory: const [],
      title: 'Task $id',
    ),
  ) as Task;
}

JournalEntity _note({required String id, String? categoryId}) {
  return JournalEntity.journalEntry(
    meta: Metadata(
      id: id,
      createdAt: _day,
      updatedAt: _day,
      dateFrom: _day,
      dateTo: _day,
      categoryId: categoryId,
    ),
    entryText: const EntryText(plainText: 'a linked note'),
  );
}

/// An event the way the events page stores it: the span lives on `meta`,
/// the title and status on `data`.
JournalEvent _event({
  required String id,
  required int startHour,
  int durationMinutes = 180,
  String? categoryId,
  EventStatus status = EventStatus.planned,
}) {
  final start = _day.add(Duration(hours: startHour));
  return JournalEntity.event(
    meta: Metadata(
      id: id,
      createdAt: _day,
      updatedAt: _day,
      dateFrom: start,
      dateTo: start.add(Duration(minutes: durationMinutes)),
      categoryId: categoryId,
    ),
    data: EventData(title: 'Dinner', stars: 0, status: status),
  ) as JournalEvent;
}

JournalEntity _rating({required String id}) {
  return JournalEntity.rating(
    meta: Metadata(
      id: id,
      createdAt: _day,
      updatedAt: _day,
      dateFrom: _day,
      dateTo: _day,
    ),
    data: const RatingData(targetId: 'entry', dimensions: []),
  );
}

/// A person, as the People feature stores one.
RelationshipEntry _person({required String id, bool deleted = false}) =>
    testRelationship.copyWith(
      meta: testRelationship.meta.copyWith(
        id: id,
        deletedAt: deleted ? _day : null,
      ),
    );

/// The link that puts [toId] on [fromId]'s timeline — how a meeting planned
/// with a person hangs off them.
EntryLink _personLink({required String fromId, required String toId}) =>
    EntryLink.relationship(
      id: 'rel-$fromId-$toId',
      fromId: fromId,
      toId: toId,
      createdAt: _day,
      updatedAt: _day,
      vectorClock: null,
    );

EntryLink _link({
  required String fromId,
  required String toId,
  bool deleted = false,
}) {
  return EntryLink.basic(
    id: 'link-$fromId-$toId',
    fromId: fromId,
    toId: toId,
    createdAt: _day,
    updatedAt: _day,
    vectorClock: null,
    deletedAt: deleted ? _day : null,
  );
}

/// One generated entry: its duration, tombstone flag, own category, and the
/// kind of linked-from entity its link points at.
class _GeneratedRecordedEntry {
  const new({
    required this.durationMinutes,
    required this.entryDeleted,
    required this.hasOwnCategory,
    required this.linkKind,
    required this.linkDeleted,
  });

  final int durationMinutes;
  final bool entryDeleted;
  final bool hasOwnCategory;
  final String linkKind;
  final bool linkDeleted;

  @override
  String toString() =>
      '_GeneratedRecordedEntry(minutes: $durationMinutes, '
      'entryDeleted: $entryDeleted, ownCategory: $hasOwnCategory, '
      'link: $linkKind, linkDeleted: $linkDeleted)';
}

extension _AnyRecordedEntry on Any {
  Generator<_GeneratedRecordedEntry> get recordedEntry => combine5(
    intInRange(0, 200),
    this.bool,
    this.bool,
    choose(const ['none', 'task', 'categorylessTask', 'rating', 'note']),
    this.bool,
    (
      int durationMinutes,
      bool entryDeleted,
      bool hasOwnCategory,
      String linkKind,
      bool linkDeleted,
    ) => _GeneratedRecordedEntry(
      durationMinutes: durationMinutes,
      entryDeleted: entryDeleted,
      hasOwnCategory: hasOwnCategory,
      linkKind: linkKind,
      linkDeleted: linkDeleted,
    ),
  );
}

void main() {
  setUpAll(registerAllFallbackValues);

  group('loadRecordedTimeInputs', () {
    test(
      'reads the range, its links and the entities they come from',
      () async {
        final db = MockJournalDb();
        final entry = _entry(id: 'e1', startHour: 9, categoryId: 'own');
        final task = _task(id: 't1', categoryId: 'work');
        final rangeEnd = _day.add(const Duration(days: 1));
        when(
          () => db.sortedCalendarEntries(rangeStart: _day, rangeEnd: rangeEnd),
        ).thenAnswer((_) async => [entry]);
        when(
          () => db.basicLinksForEntryIds({'e1'}),
        ).thenAnswer((_) async => [_link(fromId: 't1', toId: 'e1')]);
        when(
          () => db.getJournalEntitiesForIdsUnordered({'t1'}),
        ).thenAnswer((_) async => [task]);

        final inputs = await loadRecordedTimeInputs(
          db,
          rangeStart: _day,
          rangeEnd: rangeEnd,
        );
        final resolved = inputs.resolve(eventsEnabled: false).single;

        expect(inputs.linkedFromById, {'t1': task});
        expect(resolved.taskId, 't1');
        // The linked task's category wins over the entry's own.
        expect(resolved.categoryId, 'work');
      },
    );

    test("reads the person → meeting links of the range's events, so a "
        'meeting with a person shows with the Events feature off', () async {
      final db = MockJournalDb();
      final meeting = _event(id: 'evt-1', startHour: 15);
      final person = _person(id: 'person-1');
      final rangeEnd = _day.add(const Duration(days: 1));
      when(
        () => db.sortedCalendarEntries(rangeStart: _day, rangeEnd: rangeEnd),
      ).thenAnswer((_) async => [meeting, _entry(id: 'e1', startHour: 9)]);
      when(
        () => db.basicLinksForEntryIds({'evt-1', 'e1'}),
      ).thenAnswer((_) async => []);
      when(
        () => db.typedLinksForTaskIds(
          {'evt-1'},
          types: {'RelationshipLink'},
        ),
      ).thenAnswer(
        (_) async => [
          _personLink(fromId: 'person-1', toId: 'evt-1'),
          // The query reads both directions; a link *from* the event is
          // none of the meeting's business and is not followed.
          _personLink(fromId: 'evt-1', toId: 'elsewhere'),
        ],
      );
      when(
        () => db.getJournalEntitiesForIdsUnordered({'person-1'}),
      ).thenAnswer((_) async => [person]);

      final inputs = await loadRecordedTimeInputs(
        db,
        rangeStart: _day,
        rangeEnd: rangeEnd,
      );

      expect(inputs.linkedFromById, {'person-1': person});
      expect(
        inputs.resolve(eventsEnabled: false).map((pair) => pair.entry.meta.id),
        ['evt-1', 'e1'],
      );
    });

    test('a range without links never queries for linked entities', () async {
      final db = MockJournalDb();
      final rangeEnd = _day.add(const Duration(days: 1));
      when(
        () => db.sortedCalendarEntries(rangeStart: _day, rangeEnd: rangeEnd),
      ).thenAnswer((_) async => [_entry(id: 'e1', startHour: 9)]);
      when(
        () => db.basicLinksForEntryIds(mocktail.any()),
      ).thenAnswer((_) async => []);

      final inputs = await loadRecordedTimeInputs(
        db,
        rangeStart: _day,
        rangeEnd: rangeEnd,
      );

      expect(inputs.linkedFromById, isEmpty);
      expect(inputs.resolve(eventsEnabled: false).single.taskId, isNull);
      verifyNever(
        () => db.getJournalEntitiesForIdsUnordered(mocktail.any()),
      );
    });
  });

  group('checkInOwnerLinks', () {
    final at = DateTime(2026, 9, 6, 12);
    final note = JournalEntity.journalEntry(
      meta: Metadata(
        id: 'note',
        createdAt: at,
        updatedAt: at,
        dateFrom: at,
        dateTo: at.add(const Duration(hours: 1)),
      ),
    );
    final call = CheckInEntry(
      meta: Metadata(
        id: 'call',
        createdAt: at,
        updatedAt: at,
        dateFrom: at,
        dateTo: at.add(const Duration(minutes: 15)),
      ),
      data: const CheckInData(
        relationshipId: 'person',
        interactionType: CheckInInteractionType.call,
      ),
    );

    test('derives one person → check-in link per check-in, from its '
        'relationshipId, and none for anything else', () {
      final links = checkInOwnerLinks([note, call]);

      expect(links, hasLength(1));
      expect(links.single, isA<RelationshipLink>());
      expect(links.single.fromId, 'person');
      expect(links.single.toId, 'call');
    });

    test('resolves the check-in to its person even with no stored link', () {
      final person = JournalEntity.journalEntry(
        meta: Metadata(
          id: 'person',
          createdAt: at,
          updatedAt: at,
          dateFrom: at,
          dateTo: at,
        ),
      );

      final resolved = resolveTimeEntries(
        entries: [call],
        links: checkInOwnerLinks([call]),
        linkedFromById: {'person': person},
        eventsEnabled: true,
      );

      expect(resolved.single.linkedFrom?.meta.id, 'person');
    });
  });

  group('resolveTimeEntries', () {
    test('pairs an entry with its linked task and derives projections', () {
      final task = _task(id: 'task-1', categoryId: 'cat-work');
      final entry = _entry(id: 'e1', startHour: 9, durationMinutes: 90);

      final resolved = resolveTimeEntries(
        entries: [entry],
        links: [_link(fromId: 'task-1', toId: 'e1')],
        linkedFromById: {'task-1': task},
        eventsEnabled: true,
      );

      final pair = resolved.single;
      expect(pair.entry.meta.id, 'e1');
      expect(pair.linkedFrom?.meta.id, 'task-1');
      expect(pair.duration, const Duration(minutes: 90));
      expect(pair.categoryId, 'cat-work');
      expect(pair.taskId, 'task-1');
      expect(pair.start, _day.add(const Duration(hours: 9)));
    });

    test('falls back to the entry category when the link has none', () {
      final task = _task(id: 'task-1');
      final entry = _entry(id: 'e1', startHour: 9, categoryId: 'cat-own');

      final pair = resolveTimeEntries(
        entries: [entry],
        links: [_link(fromId: 'task-1', toId: 'e1')],
        linkedFromById: {'task-1': task},
        eventsEnabled: true,
      ).single;

      expect(pair.categoryId, 'cat-own');
      expect(pair.taskId, 'task-1');
    });

    test('skips deleted entries, zero durations, and deleted links', () {
      final task = _task(id: 'task-1', categoryId: 'cat-work');
      final deleted = _entry(id: 'e-del', startHour: 8, deleted: true);
      final zero = _entry(id: 'e-zero', startHour: 9, durationMinutes: 0);
      final linkedViaDeletedLink = _entry(id: 'e-live', startHour: 10);

      final resolved = resolveTimeEntries(
        entries: [deleted, zero, linkedViaDeletedLink],
        links: [_link(fromId: 'task-1', toId: 'e-live', deleted: true)],
        linkedFromById: {'task-1': task},
        eventsEnabled: true,
      );

      // Only the live entry survives, and its tombstoned link contributes no
      // linked-from resolution.
      final pair = resolved.single;
      expect(pair.entry.meta.id, 'e-live');
      expect(pair.linkedFrom, isNull);
      expect(pair.taskId, isNull);
      expect(pair.categoryId, isNull);
    });

    test('a non-task linked-from yields its category but no taskId', () {
      final note = _note(id: 'note-1', categoryId: 'cat-note');
      final entry = _entry(id: 'e1', startHour: 9);

      final pair = resolveTimeEntries(
        entries: [entry],
        links: [_link(fromId: 'note-1', toId: 'e1')],
        linkedFromById: {'note-1': note},
        eventsEnabled: true,
      ).single;

      expect(pair.linkedFrom?.meta.id, 'note-1');
      expect(pair.categoryId, 'cat-note');
      expect(pair.taskId, isNull);
    });

    test('an event counts on its own: own category, never attributed to the '
        'task it hangs off', () {
      final task = _task(id: 'task-1', categoryId: 'cat-work');
      final event = _event(
        id: 'evt-1',
        startHour: 18,
        categoryId: 'cat-social',
      );

      final pair = resolveTimeEntries(
        entries: [event],
        links: [_link(fromId: 'task-1', toId: 'evt-1')],
        linkedFromById: {'task-1': task},
        eventsEnabled: true,
      ).single;

      expect(pair.entry.meta.id, 'evt-1');
      expect(pair.linkedFrom, isNull);
      expect(pair.taskId, isNull);
      expect(pair.categoryId, 'cat-social');
      expect(pair.duration, const Duration(hours: 3));
      expect(pair.start, _day.add(const Duration(hours: 18)));
    });

    test('a zero-length event is a point in time, not recorded time', () {
      final resolved = resolveTimeEntries(
        entries: [_event(id: 'evt-0', startHour: 18, durationMinutes: 0)],
        links: const [],
        linkedFromById: const {},
        eventsEnabled: true,
      );

      expect(resolved, isEmpty);
    });

    test('an event of several days says when a trip was, not where the hours '
        'went', () {
      List<String> resolved(int minutes) => [
        for (final it in resolveTimeEntries(
          entries: [
            _event(id: 'evt-1', startHour: 9, durationMinutes: minutes),
          ],
          links: const [],
          linkedFromById: const {},
          eventsEnabled: true,
        ))
          it.entry.meta.id,
      ];

      expect(resolved(24 * 60), ['evt-1']);
      expect(resolved(24 * 60 + 1), isEmpty);
    });

    test('an event survives only in the statuses where it took place', () {
      for (final status in EventStatus.values) {
        final resolved = resolveTimeEntries(
          entries: [_event(id: 'evt-1', startHour: 18, status: status)],
          links: const [],
          linkedFromById: const {},
          eventsEnabled: true,
        );
        final tookPlace =
            status != EventStatus.cancelled &&
            status != EventStatus.missed &&
            status != EventStatus.postponed;
        expect(resolved, hasLength(tookPlace ? 1 : 0), reason: '$status');
      }
    });

    test('events are dropped while the Events feature is off; recordings '
        'are kept', () {
      final entry = _entry(id: 'e1', startHour: 9);
      final event = _event(id: 'evt-1', startHour: 18);

      final resolved = resolveTimeEntries(
        entries: [event, entry],
        links: const [],
        linkedFromById: const {},
        eventsEnabled: false,
      );

      expect(resolved.map((pair) => pair.entry.meta.id), ['e1']);
    });

    test('a meeting planned with a person shows with the Events feature '
        'off, on its own category and title', () {
      final meeting = _event(id: 'evt-1', startHour: 15, categoryId: 'cat-p');

      final pair = resolveTimeEntries(
        entries: [meeting],
        links: [_personLink(fromId: 'person-1', toId: 'evt-1')],
        linkedFromById: {'person-1': _person(id: 'person-1')},
        eventsEnabled: false,
      ).single;

      expect(pair.entry.meta.id, 'evt-1');
      expect(pair.linkedFrom, isNull);
      expect(pair.categoryId, 'cat-p');
    });

    test('with the Events feature off, an event is not a meeting when its '
        'person is deleted or what it hangs off is no person', () {
      final resolved = resolveTimeEntries(
        entries: [
          _event(id: 'evt-gone', startHour: 9),
          _event(id: 'evt-task', startHour: 13),
        ],
        links: [
          _personLink(fromId: 'person-gone', toId: 'evt-gone'),
          _link(fromId: 'task-1', toId: 'evt-task'),
        ],
        linkedFromById: {
          'person-gone': _person(id: 'person-gone', deleted: true),
          'task-1': _task(id: 'task-1'),
        },
        eventsEnabled: false,
      );

      expect(resolved, isEmpty);
    });

    test('a meeting with a person that was called off still leaves the '
        'lane', () {
      final resolved = resolveTimeEntries(
        entries: [
          _event(id: 'evt-1', startHour: 15, status: EventStatus.cancelled),
        ],
        links: [_personLink(fromId: 'person-1', toId: 'evt-1')],
        linkedFromById: {'person-1': _person(id: 'person-1')},
        eventsEnabled: false,
      );

      expect(resolved, isEmpty);
    });

    test('the fallback pick is invariant to the link list order '
        '(the backing query has no ORDER BY)', () {
      final noteA = _note(id: 'note-a', categoryId: 'cat-a');
      final noteB = _note(id: 'note-b', categoryId: 'cat-b');
      final entry = _entry(id: 'e1', startHour: 9);
      // note-b's link row was created FIRST, so it must win the fallback
      // pick regardless of the order the query happens to return the rows.
      final linkToB = EntryLink.basic(
        id: 'link-b',
        fromId: 'note-b',
        toId: 'e1',
        createdAt: _day.add(const Duration(hours: 1)),
        updatedAt: _day,
        vectorClock: null,
      );
      final linkToA = EntryLink.basic(
        id: 'link-a',
        fromId: 'note-a',
        toId: 'e1',
        createdAt: _day.add(const Duration(hours: 2)),
        updatedAt: _day,
        vectorClock: null,
      );

      for (final permutation in [
        [linkToA, linkToB],
        [linkToB, linkToA],
      ]) {
        final pair = resolveTimeEntries(
          entries: [entry],
          links: permutation,
          linkedFromById: {'note-a': noteA, 'note-b': noteB},
          eventsEnabled: true,
        ).single;
        expect(
          pair.linkedFrom?.meta.id,
          'note-b',
          reason: 'order: ${permutation.map((l) => l.id)}',
        );
      }
    });

    Glados<List<_GeneratedRecordedEntry>>(
      any.list(any.recordedEntry),
      ExploreConfig(numRuns: 140),
    ).test(
      'matches the declarative oracle for any entry/link population',
      (
        specs,
      ) {
        final entries = <JournalEntity>[];
        final links = <EntryLink>[];
        final linkedFromById = <String, JournalEntity>{};

        for (var i = 0; i < specs.length; i++) {
          final spec = specs[i];
          final entryId = 'e$i';
          entries.add(
            _entry(
              id: entryId,
              startHour: 0,
              durationMinutes: spec.durationMinutes,
              deleted: spec.entryDeleted,
              categoryId: spec.hasOwnCategory ? 'own-$i' : null,
            ),
          );
          if (spec.linkKind == 'none') continue;
          final linkedId = '${spec.linkKind}-$i';
          links.add(
            _link(fromId: linkedId, toId: entryId, deleted: spec.linkDeleted),
          );
          linkedFromById[linkedId] = switch (spec.linkKind) {
            'task' => _task(id: linkedId, categoryId: 'linked-$i'),
            'categorylessTask' => _task(id: linkedId),
            'rating' => _rating(id: linkedId),
            _ => _note(id: linkedId, categoryId: 'linked-$i'),
          };
        }

        final resolved = resolveTimeEntries(
          entries: entries,
          links: links,
          linkedFromById: linkedFromById,
          eventsEnabled: true,
        );

        // Oracle: live entries with positive duration survive, in input order.
        final surviving = <int>[
          for (var i = 0; i < specs.length; i++)
            if (!specs[i].entryDeleted && specs[i].durationMinutes > 0) i,
        ];
        expect(
          resolved.map((p) => p.entry.meta.id),
          surviving.map((i) => 'e$i'),
          reason: 'specs=$specs',
        );

        for (final pair in resolved) {
          final i = int.parse(pair.entry.meta.id.substring(1));
          final spec = specs[i];
          final reason = 'spec[$i]=$spec';
          // A live link resolves to its entity unless it is a rating.
          final effectiveKind = (spec.linkDeleted || spec.linkKind == 'rating')
              ? 'none'
              : spec.linkKind;
          switch (effectiveKind) {
            case 'none':
              expect(pair.linkedFrom, isNull, reason: reason);
              expect(pair.taskId, isNull, reason: reason);
              expect(
                pair.categoryId,
                spec.hasOwnCategory ? 'own-$i' : null,
                reason: reason,
              );
            case 'task':
              expect(pair.taskId, 'task-$i', reason: reason);
              expect(pair.categoryId, 'linked-$i', reason: reason);
            case 'categorylessTask':
              expect(pair.taskId, 'categorylessTask-$i', reason: reason);
              // Linked task carries no category → entry's own category wins.
              expect(
                pair.categoryId,
                spec.hasOwnCategory ? 'own-$i' : null,
                reason: reason,
              );
            case 'note':
              expect(pair.taskId, isNull, reason: reason);
              expect(pair.categoryId, 'linked-$i', reason: reason);
          }
          expect(
            pair.duration,
            Duration(minutes: spec.durationMinutes),
            reason: reason,
          );
        }
      },
      tags: 'glados',
    );
  });

  group('eventTookPlace', () {
    test('is false for cancelled, missed and postponed, true for every other '
        'status', () {
      final didNotHappen = {
        for (final status in EventStatus.values)
          if (!eventTookPlace(_event(id: 'evt', startHour: 18, status: status)))
            status,
      };

      expect(didNotHappen, {
        EventStatus.cancelled,
        EventStatus.missed,
        EventStatus.postponed,
      });
    });
  });

  group('resolveLinkedFrom', () {
    test('returns null for null candidate ids', () {
      expect(
        resolveLinkedFrom(linkedFromIds: null, linkedFromById: const {}),
        isNull,
      );
    });

    Glados<List<String>>(
      any.list(
        any.choose(const [
          'task-a',
          'task-b',
          'note-a',
          'note-b',
          'rating',
          'deleted-task',
          'missing',
        ]),
      ),
      ExploreConfig(numRuns: 140),
    ).test(
      'prefers tasks, never surfaces ratings or tombstones, falls back to '
      'the first surviving non-task',
      (kinds) {
        // Two live tasks and two live notes make the FIRST-survivor
        // semantics observable: "any task" or "last non-rating" would
        // diverge from the oracle for multi-candidate inputs.
        final pool = <String, JournalEntity>{
          'task-a': _task(id: 'task-a'),
          'task-b': _task(id: 'task-b'),
          'note-a': _note(id: 'note-a'),
          'note-b': _note(id: 'note-b'),
          'rating': _rating(id: 'rating'),
          'deleted-task': _task(id: 'deleted-task', deleted: true),
        };
        final ids = <String>{...kinds};

        final result = resolveLinkedFrom(
          linkedFromIds: ids,
          linkedFromById: pool,
        );

        // Oracle: first surviving Task wins; else first non-rating survivor.
        JournalEntity? expected;
        for (final id in ids) {
          final entity = pool[id];
          if (entity == null || entity.meta.deletedAt != null) continue;
          if (entity is Task) {
            expected = entity;
            break;
          }
          if (entity is RatingEntry) continue;
          expected ??= entity;
        }

        expect(result?.meta.id, expected?.meta.id, reason: 'kinds=$kinds');
        expect(result is RatingEntry, isFalse, reason: 'kinds=$kinds');
        expect(result?.meta.deletedAt, isNull, reason: 'kinds=$kinds');
      },
      tags: 'glados',
    );
  });
}
