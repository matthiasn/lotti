import 'dart:convert';

import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_tools.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import 'conflict_test_entities.dart';

void main() {
  // Distinct, concurrent clocks so the merge is observable: neither dominates.
  const localClock = VectorClock({'a': 2, 'b': 1});
  const remoteClock = VectorClock({'a': 1, 'b': 3});
  const mergedClock = VectorClock({'a': 2, 'b': 3});

  String? bodyOf(JournalEntity e) => e.entryText?.plainText;

  group('resolveToSide', () {
    test('keeps the local side, stamped with the merged clock', () {
      final result = resolveToSide(
        local: entryOf(
          text: 'local',
          categoryId: 'cat-l',
          vectorClock: localClock,
        ),
        remote: entryOf(
          text: 'remote',
          categoryId: 'cat-r',
          vectorClock: remoteClock,
        ),
        side: ConflictSide.local,
      );

      expect(bodyOf(result), 'local');
      expect(result.meta.categoryId, 'cat-l');
      expect(result.meta.vectorClock, mergedClock);
    });

    test('keeps the remote side, stamped with the merged clock', () {
      final result = resolveToSide(
        local: entryOf(text: 'local', vectorClock: localClock),
        remote: entryOf(text: 'remote', vectorClock: remoteClock),
        side: ConflictSide.remote,
      );

      expect(bodyOf(result), 'remote');
      expect(result.meta.vectorClock, mergedClock);
    });

    test('the merged clock causally dominates both sides', () {
      final result = resolveToSide(
        local: entryOf(vectorClock: localClock),
        remote: entryOf(vectorClock: remoteClock),
        side: ConflictSide.local,
      );
      final clock = result.meta.vectorClock!;

      expect(VectorClock.compare(clock, localClock), VclockStatus.a_gt_b);
      expect(VectorClock.compare(clock, remoteClock), VclockStatus.a_gt_b);
    });

    test('leaves the clock null when neither side has one', () {
      final noClock = JournalEntry(meta: metaNoClock(text: 'x'));
      final result = resolveToSide(
        local: noClock,
        remote: JournalEntry(meta: metaNoClock(text: 'y')),
        side: ConflictSide.local,
      );
      expect(result.meta.vectorClock, isNull);
    });
  });

  group('a task keeps every applied change either side records (ADR 0098)', () {
    final local = taskOf(
      title: 'local',
      vectorClock: localClock,
      appliedChangeEffects: {'set-1:0'},
    );
    final remote = taskOf(
      title: 'remote',
      vectorClock: remoteClock,
      appliedChangeEffects: {'set-2:0'},
    );

    for (final side in ConflictSide.values) {
      test('keeping the ${side.name} side', () {
        final result =
            resolveToSide(local: local, remote: remote, side: side) as Task;

        expect(
          result.data.title,
          side == ConflictSide.local ? 'local' : 'remote',
        );
        expect(result.data.appliedChangeEffects, {'set-1:0', 'set-2:0'});
      });
    }

    test('combining the two', () {
      final result = buildMergedEntity(
        local: local,
        remote: remote,
        baseSide: ConflictSide.local,
        choices: const {EntryField.title: ConflictSide.remote},
      ) as Task;

      expect(result.data.title, 'remote');
      expect(result.data.appliedChangeEffects, {'set-1:0', 'set-2:0'});
    });
  });

  group('a task tracks pull requests when either side turned it on', () {
    // Turned on on one device while the other edited the title: whichever
    // side the user keeps, the Pull requests section must not vanish.
    final local = taskOf(title: 'local', vectorClock: localClock);
    final remote = taskOf(
      title: 'remote',
      vectorClock: remoteClock,
      tracksPullRequests: true,
    );

    for (final side in ConflictSide.values) {
      test('keeping the ${side.name} side', () {
        final result =
            resolveToSide(local: local, remote: remote, side: side) as Task;

        expect(
          result.data.title,
          side == ConflictSide.local ? 'local' : 'remote',
        );
        expect(result.data.tracksPullRequests, isTrue);
      });
    }

    test('combining the two', () {
      final result = buildMergedEntity(
        local: remote,
        remote: local,
        baseSide: ConflictSide.remote,
        choices: const {EntryField.title: ConflictSide.remote},
      ) as Task;

      expect(result.data.title, 'local');
      expect(result.data.tracksPullRequests, isTrue);
    });

    test('neither side tracking stays not tracking', () {
      final result = resolveToSide(
        local: local,
        remote: taskOf(title: 'remote', vectorClock: remoteClock),
        side: ConflictSide.remote,
      ) as Task;

      expect(result.data.tracksPullRequests, isFalse);
    });
  });

  group('a task keeps every status either side was set to '
      '(TaskFieldWrites.tla, HistoryComplete)', () {
    final opened = TaskStatus.open(
      id: 'st-open',
      createdAt: DateTime(2024, 3, 15, 9),
      utcOffset: 0,
    );
    // Set on this device: the user started the task.
    final started = TaskStatus.inProgress(
      id: 'st-started',
      createdAt: DateTime(2024, 3, 15, 10),
      utcOffset: 0,
    );
    // Set on the other device, later: the agent marked it done.
    final done = TaskStatus.done(
      id: 'st-done',
      createdAt: DateTime(2024, 3, 15, 11),
      utcOffset: 0,
    );
    final local = taskOf(
      title: 'local',
      vectorClock: localClock,
      statusHistory: [opened, started],
    );
    final remote = taskOf(
      title: 'remote',
      vectorClock: remoteClock,
      statusHistory: [opened, done],
    );

    for (final side in ConflictSide.values) {
      test("keeping the ${side.name} side joins both sides' histories, in "
          'the order they were set, and keeps its status', () {
        final result =
            resolveToSide(local: local, remote: remote, side: side) as Task;

        expect(result.data.statusHistory, [opened, started, done]);
        expect(
          result.data.status,
          side == ConflictSide.local ? started : done,
        );
      });
    }

    test('combining the two joins both histories', () {
      final result = buildMergedEntity(
        local: local,
        remote: remote,
        baseSide: ConflictSide.remote,
        choices: const {EntryField.title: ConflictSide.local},
      ) as Task;

      expect(result.data.title, 'local');
      expect(result.data.status, done);
      expect(result.data.statusHistory, [opened, started, done]);
    });
  });

  group(
    'membership lists keep every id either side lists, whichever side is '
    'kept (ADR 0105)',
    () {
      Checklist checklistOf(List<String> items, VectorClock clock) => Checklist(
        meta: metaOf(id: 'checklist-1', vectorClock: clock),
        data: ChecklistData(
          title: 'Todos',
          linkedChecklistItems: items,
          linkedTasks: const ['task-1'],
        ),
      );

      for (final side in ConflictSide.values) {
        test("a task's checklists, keeping the ${side.name} side", () {
          final result = resolveToSide(
            local: taskOf(
              vectorClock: localClock,
              checklistIds: const ['shared', 'mine'],
            ),
            remote: taskOf(
              vectorClock: remoteClock,
              checklistIds: const ['theirs', 'shared'],
            ),
            side: side,
          ) as Task;

          expect(
            result.data.checklistIds,
            side == ConflictSide.local
                ? ['shared', 'mine', 'theirs']
                : ['theirs', 'shared', 'mine'],
          );
        });

        test("a checklist's items, keeping the ${side.name} side", () {
          final result = resolveToSide(
            local: checklistOf(const ['a', 'mine'], localClock),
            remote: checklistOf(const ['theirs', 'a'], remoteClock),
            side: side,
          ) as Checklist;

          expect(
            result.data.linkedChecklistItems,
            side == ConflictSide.local
                ? ['a', 'mine', 'theirs']
                : ['theirs', 'a', 'mine'],
          );
        });
      }

      test('a task no side lists checklists for keeps none', () {
        final result = resolveToSide(
          local: taskOf(vectorClock: localClock),
          remote: taskOf(vectorClock: remoteClock),
          side: ConflictSide.remote,
        ) as Task;

        expect(result.data.checklistIds, isNull);
      });

      test('combining two checklists keeps every item too', () {
        final result = buildMergedEntity(
          local: checklistOf(const ['mine'], localClock),
          remote: checklistOf(const ['theirs'], remoteClock),
          baseSide: ConflictSide.remote,
          choices: const {},
        ) as Checklist;

        expect(result.data.linkedChecklistItems, ['theirs', 'mine']);
      });
    },
  );

  group('buildMergedEntity', () {
    test('overrides the body from the non-base side', () {
      final result = buildMergedEntity(
        local: entryOf(text: 'local body', categoryId: 'cat-l'),
        remote: entryOf(text: 'remote body', categoryId: 'cat-r'),
        baseSide: ConflictSide.local,
        choices: {EntryField.body: ConflictSide.remote},
      );

      expect(bodyOf(result), 'remote body');
      // Category stays the base (local) value — it was not chosen.
      expect(result.meta.categoryId, 'cat-l');
    });

    test('overrides a metadata field from the non-base side', () {
      final result = buildMergedEntity(
        local: entryOf(text: 'local body', categoryId: 'cat-l'),
        remote: entryOf(text: 'remote body', categoryId: 'cat-r'),
        baseSide: ConflictSide.local,
        choices: {EntryField.category: ConflictSide.remote},
      );

      expect(result.meta.categoryId, 'cat-r');
      expect(bodyOf(result), 'local body');
    });

    test('takes the labels of either side, also none', () {
      final local = entryOf(labelIds: ['a'], vectorClock: localClock);
      for (final labels in [
        ['b', 'c'],
        null,
      ]) {
        final remote = entryOf(labelIds: labels, vectorClock: remoteClock);
        for (final (side, expected) in [
          (ConflictSide.local, ['a']),
          (ConflictSide.remote, labels),
        ]) {
          for (final base in ConflictSide.values) {
            expect(
              buildMergedEntity(
                local: local,
                remote: remote,
                baseSide: base,
                choices: {EntryField.labels: side},
              ).meta.labelIds,
              expected,
            );
          }
        }
      }
    });

    test('combines fields from both sides onto the base', () {
      final result = buildMergedEntity(
        local: entryOf(text: 'local body', categoryId: 'cat-l', starred: false),
        remote: entryOf(
          text: 'remote body',
          categoryId: 'cat-r',
          starred: true,
        ),
        baseSide: ConflictSide.local,
        choices: {
          EntryField.body: ConflictSide.remote,
          EntryField.starred: ConflictSide.remote,
          // category not chosen -> stays base (local).
        },
      );

      expect(bodyOf(result), 'remote body');
      expect(result.meta.starred, true);
      expect(result.meta.categoryId, 'cat-l');
    });

    test('a choice equal to the base side is a no-op', () {
      final result = buildMergedEntity(
        local: entryOf(text: 'local body'),
        remote: entryOf(text: 'remote body'),
        baseSide: ConflictSide.local,
        choices: {EntryField.body: ConflictSide.local},
      );
      expect(bodyOf(result), 'local body');
    });

    test(
      'base=remote keeps the remote payload while pulling a field local',
      () {
        final result = buildMergedEntity(
          local: entryOf(text: 'local body', starred: true),
          remote: entryOf(text: 'remote body', starred: false),
          baseSide: ConflictSide.remote,
          choices: {EntryField.starred: ConflictSide.local},
        );

        expect(bodyOf(result), 'remote body');
        expect(result.meta.starred, true);
      },
    );

    test('overrides a structured task title without touching other data', () {
      final result = buildMergedEntity(
        local: taskOf(title: 'Local title', estimate: const Duration(hours: 4)),
        remote: taskOf(
          title: 'Remote title',
          estimate: const Duration(hours: 5),
        ),
        baseSide: ConflictSide.local,
        choices: {EntryField.title: ConflictSide.remote},
      );

      final task = result as Task;
      expect(task.data.title, 'Remote title');
      // The rest of the structured payload follows the base (local) side.
      expect(task.data.estimate, const Duration(hours: 4));
    });

    test('stamps the merged clock on the combined result', () {
      final result = buildMergedEntity(
        local: entryOf(text: 'local', vectorClock: localClock),
        remote: entryOf(text: 'remote', vectorClock: remoteClock),
        baseSide: ConflictSide.local,
        choices: {EntryField.body: ConflictSide.remote},
      );
      expect(result.meta.vectorClock, mergedClock);
    });

    test(
      'overrides private, flag, dateFrom and dateTo from the chosen side',
      () {
        final result = buildMergedEntity(
          local: entryOf(
            flag: EntryFlag.none,
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15, 10),
          ),
          remote: entryOf(
            private: true,
            flag: EntryFlag.followUpNeeded,
            dateFrom: DateTime(2024, 3, 16),
            dateTo: DateTime(2024, 3, 16, 10),
          ),
          baseSide: ConflictSide.local,
          choices: const {
            EntryField.private: ConflictSide.remote,
            EntryField.flag: ConflictSide.remote,
            EntryField.dateFrom: ConflictSide.remote,
            EntryField.dateTo: ConflictSide.remote,
          },
        );
        expect(result.meta.private, true);
        expect(result.meta.flag, EntryFlag.followUpNeeded);
        expect(result.meta.dateFrom, DateTime(2024, 3, 16));
        expect(result.meta.dateTo, DateTime(2024, 3, 16, 10));
      },
    );
  });

  group("buildMergedEntity · a task's fields (ADR 0107)", () {
    final done = TaskStatus.done(
      id: 'st-d',
      createdAt: DateTime(2024, 3, 15, 10),
      utcOffset: 0,
    );
    final local = taskOf(
      estimate: const Duration(minutes: 30),
      priority: TaskPriority.p1High,
      due: DateTime(2024, 4),
    );
    final remote = taskOf(
      status: done,
      estimate: const Duration(hours: 2),
      priority: TaskPriority.p3Low,
      due: DateTime(2024, 5),
    );

    test('takes each field from the side the user picked', () {
      final result = buildMergedEntity(
        local: local,
        remote: remote,
        baseSide: ConflictSide.local,
        choices: const {
          EntryField.status: ConflictSide.remote,
          EntryField.priority: ConflictSide.local,
          EntryField.estimate: ConflictSide.remote,
          EntryField.dueDate: ConflictSide.local,
        },
      ) as Task;

      expect(result.data.status, done);
      expect(result.data.priority, TaskPriority.p1High);
      expect(result.data.estimate, const Duration(hours: 2));
      expect(result.data.due, DateTime(2024, 4));
    });

    test('a field with no choice follows the base side', () {
      final result = buildMergedEntity(
        local: local,
        remote: remote,
        baseSide: ConflictSide.remote,
        choices: const {EntryField.priority: ConflictSide.local},
      ) as Task;

      expect(result.data.status, done);
      expect(result.data.priority, TaskPriority.p1High);
      expect(result.data.estimate, const Duration(hours: 2));
      expect(result.data.due, DateTime(2024, 5));
    });
  });

  group('joinEntryTexts', () {
    final krill = _rich([
      {'insert': 'Krill '},
      {
        'insert': 'fresh',
        'attributes': {'bold': true},
      },
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
    ]);
    final squid = _rich([
      {'insert': 'See '},
      {
        'insert': 'the manifest',
        'attributes': {'link': 'https://example.com/manifest'},
      },
      {'insert': '\n\n'},
    ]);

    test('puts one text after the other, in either order, an empty line '
        'between them', () {
      expect(
        joinEntryTexts(krill, squid).plainText,
        'Krill fresh\n\nSee the manifest\n',
      );
      expect(
        joinEntryTexts(squid, krill).plainText,
        'See the manifest\n\nKrill fresh\n',
      );
    });

    test('keeps lists, bold text and links of both, and no format spreads', () {
      expect(_operationsOf(joinEntryTexts(krill, squid)), [
        {'insert': 'Krill '},
        {
          'insert': 'fresh',
          'attributes': {'bold': true},
        },
        {
          'insert': '\n',
          'attributes': {'list': 'bullet'},
        },
        {'insert': '\nSee '},
        {
          'insert': 'the manifest',
          'attributes': {'link': 'https://example.com/manifest'},
        },
        {'insert': '\n'},
      ]);
    });

    test('its three forms say the same', () {
      for (final joined in [
        joinEntryTexts(krill, squid),
        joinEntryTexts(squid, krill),
      ]) {
        // The Markdown converter leaves out empty lines, as it always has.
        final fromMarkdown = textDocumentOf(
          EntryText(plainText: '', markdown: joined.markdown),
        );
        expect(
          _wordsAndFormats(fromMarkdown),
          _wordsAndFormats(textDocumentOf(joined)),
        );
        expect(
          joined.plainText.split('\n').where((line) => line.isNotEmpty),
          unorderedEquals(['Krill fresh', 'See the manifest']),
        );
        expect(
          joined.markdown,
          allOf(
            contains('**fresh**'),
            contains('[the manifest](https://example.com/manifest)'),
          ),
        );
      }
    });

    test('a text stored without a document is read as Markdown', () {
      final joined = joinEntryTexts(
        const EntryText(plainText: 'Old note'),
        const EntryText(
          plainText: 'three pallets',
          markdown: '**three** pallets',
        ),
      );
      expect(joined.plainText, 'Old note\n\nthree pallets\n');
      expect(
        _operationsOf(joined),
        contains(
          equals({
            'insert': 'three',
            'attributes': {'bold': true},
          }),
        ),
      );
    });

    test('the place stays that of the first', () {
      final here = Geolocation(
        createdAt: DateTime(2024, 3, 15),
        latitude: -77.8,
        longitude: 166.6,
        geohashString: 'p',
      );
      final placed = krill.copyWith(geolocation: here);
      expect(joinEntryTexts(placed, squid).geolocation, here);
      expect(joinEntryTexts(squid, placed).geolocation, isNull);
    });

    test('of an empty text and another the other is left', () {
      const empty = EntryText(plainText: '\n');
      expect(joinEntryTexts(empty, krill).plainText, 'Krill fresh\n');
      expect(joinEntryTexts(krill, empty).plainText, 'Krill fresh\n');
      expect(joinEntryTexts(empty, empty).plainText.trim(), isEmpty);
    });

    test('a text that ends in a picture or a divider is followed all the '
        'same', () {
      final divider = _rich([
        {'insert': 'Before'},
        {'insert': '\n'},
        {
          'insert': {'divider': 'hr'},
        },
        {'insert': '\n'},
      ]);
      final operations = _operationsOf(joinEntryTexts(divider, squid));
      expect(operations[1], {
        'insert': {'divider': 'hr'},
      });
      expect(operations[2], {'insert': '\n\nSee '});
    });
  });

  test('buildMergedEntity takes a finished text over the pick for the text, '
      'and the rest as picked', () {
    final result = buildMergedEntity(
      local: entryOf(text: 'mine', categoryId: 'c1', vectorClock: localClock),
      remote: entryOf(
        text: 'theirs',
        categoryId: 'c2',
        vectorClock: remoteClock,
      ),
      baseSide: ConflictSide.local,
      choices: const {
        EntryField.body: ConflictSide.remote,
        EntryField.category: ConflictSide.remote,
      },
      text: const EntryText(plainText: 'ours'),
    );
    expect(bodyOf(result), 'ours');
    expect(result.meta.categoryId, 'c2');
    expect(result.meta.vectorClock, mergedClock);
  });

  group('buildMergedEntity · structured title across entity types', () {
    final builders = <String, JournalEntity Function(String)>{
      'event': (t) => JournalEvent(
        meta: metaOf(id: 'ev'),
        data: EventData(title: t, stars: 0.5, status: EventStatus.planned),
      ),
      'project': (t) => ProjectEntry(
        meta: metaOf(id: 'pr'),
        data: ProjectData(
          title: t,
          status: ProjectStatus.open(
            id: 's',
            createdAt: DateTime(2024, 3, 15),
            utcOffset: 0,
          ),
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
        ),
      ),
      'checklist': (t) => Checklist(
        meta: metaOf(id: 'cl'),
        data: ChecklistData(
          title: t,
          linkedChecklistItems: const [],
          linkedTasks: const [],
        ),
      ),
      'checklist item': (t) => ChecklistItem(
        meta: metaOf(id: 'ci'),
        data: ChecklistItemData(
          title: t,
          isChecked: false,
          linkedChecklists: const [],
        ),
      ),
    };

    for (final entry in builders.entries) {
      final name = entry.key;
      final build = entry.value;
      test('combines the $name title from the chosen side', () {
        final result = buildMergedEntity(
          local: build('Local title'),
          remote: build('Remote title'),
          baseSide: ConflictSide.local,
          choices: const {EntryField.title: ConflictSide.remote},
        );
        expect(_titleOf(result), 'Remote title');
      });
    }
  });
}

/// A text as the editor stores it, from its Quill operations.
EntryText _rich(List<Map<String, Object?>> operations) =>
    entryTextFromQuillJson(jsonEncode(operations));

/// What a document inserts and how it looks, without its empty lines.
List<Object?> _wordsAndFormats(Delta document) => [
  for (final operation in document.toList())
    if (operation.attributes != null || '${operation.data}'.trim().isNotEmpty)
      (
        '${operation.data}'.replaceAll('\n', ''),
        jsonEncode(operation.attributes),
      ),
];

List<dynamic> _operationsOf(EntryText text) =>
    jsonDecode(text.quill!) as List<dynamic>;

String? _titleOf(JournalEntity e) => switch (e) {
  Task(:final data) => data.title,
  JournalEvent(:final data) => data.title,
  ProjectEntry(:final data) => data.title,
  Checklist(:final data) => data.title,
  ChecklistItem(:final data) => data.title,
  _ => null,
};

/// A metadata block with no vector clock, for the null-clock path.
Metadata metaNoClock({required String text}) => Metadata(
  id: text,
  createdAt: DateTime(2024, 3, 15, 8),
  updatedAt: DateTime(2024, 3, 15, 10),
  dateFrom: DateTime(2024, 3, 15, 9),
  dateTo: DateTime(2024, 3, 15, 11),
);
