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
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import 'conflict_test_entities.dart';

const _here = 0;
const _there = 1;

/// The resolution of a conflict between two versions.
JournalEntity _keepOne({
  required JournalEntity local,
  required JournalEntity remote,
  required int side,
}) => resolveToVersion([local, remote], side);

JournalEntity _mergeTwo({
  required JournalEntity local,
  required JournalEntity remote,
  required int base,
  required Map<EntryField, int> choices,
  EntryText? text,
}) => buildMergedEntity(
  versions: [local, remote],
  base: base,
  choices: choices,
  text: text,
);

void main() {
  // Distinct, concurrent clocks so the merge is observable: neither dominates.
  const localClock = VectorClock({'a': 2, 'b': 1});
  const remoteClock = VectorClock({'a': 1, 'b': 3});
  const mergedClock = VectorClock({'a': 2, 'b': 3});

  String? bodyOf(JournalEntity e) => e.entryText?.plainText;

  group('resolveToSide', () {
    test('keeps the local side, stamped with the merged clock', () {
      final result = _keepOne(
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
        side: _here,
      );

      expect(bodyOf(result), 'local');
      expect(result.meta.categoryId, 'cat-l');
      expect(result.meta.vectorClock, mergedClock);
    });

    test('keeps the remote side, stamped with the merged clock', () {
      final result = _keepOne(
        local: entryOf(text: 'local', vectorClock: localClock),
        remote: entryOf(text: 'remote', vectorClock: remoteClock),
        side: _there,
      );

      expect(bodyOf(result), 'remote');
      expect(result.meta.vectorClock, mergedClock);
    });

    test('the merged clock causally dominates both sides', () {
      final result = _keepOne(
        local: entryOf(vectorClock: localClock),
        remote: entryOf(vectorClock: remoteClock),
        side: _here,
      );
      final clock = result.meta.vectorClock!;

      expect(VectorClock.compare(clock, localClock), VclockStatus.a_gt_b);
      expect(VectorClock.compare(clock, remoteClock), VclockStatus.a_gt_b);
    });

    test('leaves the clock null when neither side has one', () {
      final noClock = JournalEntry(meta: metaNoClock(text: 'x'));
      final result = _keepOne(
        local: noClock,
        remote: JournalEntry(meta: metaNoClock(text: 'y')),
        side: _here,
      );
      expect(result.meta.vectorClock, isNull);
    });
  });

  group('three versions', () {
    const clocks = [
      VectorClock({'a': 2, 'b': 1}),
      VectorClock({'a': 1, 'b': 3}),
      VectorClock({'a': 1, 'b': 1, 'c': 4}),
    ];
    TaskStatus status(String id, int minute) => TaskStatus.inProgress(
      id: id,
      createdAt: DateTime(2024, 3, 15, 9, minute),
      utcOffset: 0,
    );
    final tasks = [
      for (final (i, clock) in clocks.indexed)
        taskOf(
          title: 'from $i',
          vectorClock: clock,
          appliedChangeEffects: {'set-$i:0'},
          statusHistory: [status('st-0', 0), status('st-$i', 5 - i)],
          checklistIds: ['shared', 'list-$i'],
          tracksPullRequests: i == 2,
        ),
    ];
    final checklists = [
      for (final (i, clock) in clocks.indexed)
        Checklist(
          meta: metaOf(vectorClock: clock),
          data: ChecklistData(
            title: 'from $i',
            linkedChecklistItems: ['shared', 'item-$i'],
            linkedTasks: const [],
          ),
        ),
    ];
    const orders = [
      [0, 1, 2],
      [0, 2, 1],
      [1, 0, 2],
      [1, 2, 0],
      [2, 0, 1],
      [2, 1, 0],
    ];

    test('are joined the same way in any order', () {
      for (var kept = 0; kept < 3; kept++) {
        final results = [
          for (final order in orders)
            resolveToVersion(
              [for (final i in order) tasks[i]],
              order.indexOf(kept),
            ) as Task,
        ];
        expect(results.toSet(), hasLength(1));
        final Task(:data, :meta) = results.first;
        expect(data.title, 'from $kept');
        expect(meta.vectorClock, const VectorClock({'a': 2, 'b': 3, 'c': 4}));
        expect(data.appliedChangeEffects, {'set-0:0', 'set-1:0', 'set-2:0'});
        expect(data.statusHistory.map((s) => s.id).toSet(), {
          'st-0',
          'st-1',
          'st-2',
        });
        expect(data.checklistIds!.take(2), ['shared', 'list-$kept']);
        expect(data.checklistIds, hasLength(4));
        expect(data.tracksPullRequests, isTrue);
      }
    });

    test('of a checklist keep the items all of them list', () {
      final results = {
        for (final order in orders)
          resolveToVersion(
            [for (final i in order) checklists[i]],
            order.indexOf(1),
          ) as Checklist,
      };
      expect(results, hasLength(1));
      final items = results.single.data.linkedChecklistItems;
      expect(items.take(2), ['shared', 'item-1']);
      expect(items.toSet(), {'shared', 'item-0', 'item-1', 'item-2'});
    });

    test('give a part each', () {
      final merged = buildMergedEntity(
        versions: tasks,
        base: 0,
        choices: const {EntryField.title: 1, EntryField.status: 2},
      ) as Task;
      expect(merged.data.title, 'from 1');
      expect(merged.data.status.id, 'st-2');
      expect(merged.data.checklistIds!.first, 'shared');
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

    for (final side in const [_here, _there]) {
      test('keeping the ${side == _here ? 'local' : 'remote'} side', () {
        final result =
            _keepOne(local: local, remote: remote, side: side) as Task;

        expect(
          result.data.title,
          side == _here ? 'local' : 'remote',
        );
        expect(result.data.appliedChangeEffects, {'set-1:0', 'set-2:0'});
      });
    }

    test('combining the two', () {
      final result = _mergeTwo(
        local: local,
        remote: remote,
        base: _here,
        choices: const {EntryField.title: _there},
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

    for (final side in const [_here, _there]) {
      test('keeping the ${side == _here ? 'local' : 'remote'} side', () {
        final result =
            _keepOne(local: local, remote: remote, side: side) as Task;

        expect(
          result.data.title,
          side == _here ? 'local' : 'remote',
        );
        expect(result.data.tracksPullRequests, isTrue);
      });
    }

    test('combining the two', () {
      final result = _mergeTwo(
        local: remote,
        remote: local,
        base: _there,
        choices: const {EntryField.title: _there},
      ) as Task;

      expect(result.data.title, 'local');
      expect(result.data.tracksPullRequests, isTrue);
    });

    test('neither side tracking stays not tracking', () {
      final result = _keepOne(
        local: local,
        remote: taskOf(title: 'remote', vectorClock: remoteClock),
        side: _there,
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

    for (final side in const [_here, _there]) {
      test(
        "keeping the ${side == _here ? 'local' : 'remote'} side joins both sides' histories, in "
        'the order they were set, and keeps its status',
        () {
          final result =
              _keepOne(local: local, remote: remote, side: side) as Task;

          expect(result.data.statusHistory, [opened, started, done]);
          expect(
            result.data.status,
            side == _here ? started : done,
          );
        },
      );
    }

    test('combining the two joins both histories', () {
      final result = _mergeTwo(
        local: local,
        remote: remote,
        base: _there,
        choices: const {EntryField.title: _here},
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

      for (final side in const [_here, _there]) {
        test(
          "a task's checklists, keeping the ${side == _here ? 'local' : 'remote'} side",
          () {
            final result = _keepOne(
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
              side == _here
                  ? ['shared', 'mine', 'theirs']
                  : ['theirs', 'shared', 'mine'],
            );
          },
        );

        test(
          "a checklist's items, keeping the ${side == _here ? 'local' : 'remote'} side",
          () {
            final result = _keepOne(
              local: checklistOf(const ['a', 'mine'], localClock),
              remote: checklistOf(const ['theirs', 'a'], remoteClock),
              side: side,
            ) as Checklist;

            expect(
              result.data.linkedChecklistItems,
              side == _here ? ['a', 'mine', 'theirs'] : ['theirs', 'a', 'mine'],
            );
          },
        );
      }

      test('a task no side lists checklists for keeps none', () {
        final result = _keepOne(
          local: taskOf(vectorClock: localClock),
          remote: taskOf(vectorClock: remoteClock),
          side: _there,
        ) as Task;

        expect(result.data.checklistIds, isNull);
      });

      test('combining two checklists keeps every item too', () {
        final result = _mergeTwo(
          local: checklistOf(const ['mine'], localClock),
          remote: checklistOf(const ['theirs'], remoteClock),
          base: _there,
          choices: const {},
        ) as Checklist;

        expect(result.data.linkedChecklistItems, ['theirs', 'mine']);
      });
    },
  );

  group('buildMergedEntity', () {
    test('overrides the body from the non-base side', () {
      final result = _mergeTwo(
        local: entryOf(text: 'local body', categoryId: 'cat-l'),
        remote: entryOf(text: 'remote body', categoryId: 'cat-r'),
        base: _here,
        choices: {EntryField.body: _there},
      );

      expect(bodyOf(result), 'remote body');
      // Category stays the base (local) value — it was not chosen.
      expect(result.meta.categoryId, 'cat-l');
    });

    test('overrides a metadata field from the non-base side', () {
      final result = _mergeTwo(
        local: entryOf(text: 'local body', categoryId: 'cat-l'),
        remote: entryOf(text: 'remote body', categoryId: 'cat-r'),
        base: _here,
        choices: {EntryField.category: _there},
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
          (_here, ['a']),
          (_there, labels),
        ]) {
          for (final base in const [_here, _there]) {
            expect(
              _mergeTwo(
                local: local,
                remote: remote,
                base: base,
                choices: {EntryField.labels: side},
              ).meta.labelIds,
              expected,
            );
          }
        }
      }
    });

    test('combines fields from both sides onto the base', () {
      final result = _mergeTwo(
        local: entryOf(text: 'local body', categoryId: 'cat-l', starred: false),
        remote: entryOf(
          text: 'remote body',
          categoryId: 'cat-r',
          starred: true,
        ),
        base: _here,
        choices: {
          EntryField.body: _there,
          EntryField.starred: _there,
          // category not chosen -> stays base (local).
        },
      );

      expect(bodyOf(result), 'remote body');
      expect(result.meta.starred, true);
      expect(result.meta.categoryId, 'cat-l');
    });

    test('a choice equal to the base side is a no-op', () {
      final result = _mergeTwo(
        local: entryOf(text: 'local body'),
        remote: entryOf(text: 'remote body'),
        base: _here,
        choices: {EntryField.body: _here},
      );
      expect(bodyOf(result), 'local body');
    });

    test(
      'base=remote keeps the remote payload while pulling a field local',
      () {
        final result = _mergeTwo(
          local: entryOf(text: 'local body', starred: true),
          remote: entryOf(text: 'remote body', starred: false),
          base: _there,
          choices: {EntryField.starred: _here},
        );

        expect(bodyOf(result), 'remote body');
        expect(result.meta.starred, true);
      },
    );

    test('overrides a structured task title without touching other data', () {
      final result = _mergeTwo(
        local: taskOf(title: 'Local title', estimate: const Duration(hours: 4)),
        remote: taskOf(
          title: 'Remote title',
          estimate: const Duration(hours: 5),
        ),
        base: _here,
        choices: {EntryField.title: _there},
      );

      final task = result as Task;
      expect(task.data.title, 'Remote title');
      // The rest of the structured payload follows the base (local) side.
      expect(task.data.estimate, const Duration(hours: 4));
    });

    test('stamps the merged clock on the combined result', () {
      final result = _mergeTwo(
        local: entryOf(text: 'local', vectorClock: localClock),
        remote: entryOf(text: 'remote', vectorClock: remoteClock),
        base: _here,
        choices: {EntryField.body: _there},
      );
      expect(result.meta.vectorClock, mergedClock);
    });

    test(
      'overrides private, flag, dateFrom and dateTo from the chosen side',
      () {
        final result = _mergeTwo(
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
          base: _here,
          choices: const {
            EntryField.private: _there,
            EntryField.flag: _there,
            EntryField.dateFrom: _there,
            EntryField.dateTo: _there,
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
      final result = _mergeTwo(
        local: local,
        remote: remote,
        base: _here,
        choices: const {
          EntryField.status: _there,
          EntryField.priority: _here,
          EntryField.estimate: _there,
          EntryField.dueDate: _here,
        },
      ) as Task;

      expect(result.data.status, done);
      expect(result.data.priority, TaskPriority.p1High);
      expect(result.data.estimate, const Duration(hours: 2));
      expect(result.data.due, DateTime(2024, 4));
    });

    test('a field with no choice follows the base side', () {
      final result = _mergeTwo(
        local: local,
        remote: remote,
        base: _there,
        choices: const {EntryField.priority: _here},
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
    final result = _mergeTwo(
      local: entryOf(text: 'mine', categoryId: 'c1', vectorClock: localClock),
      remote: entryOf(
        text: 'theirs',
        categoryId: 'c2',
        vectorClock: remoteClock,
      ),
      base: _here,
      choices: const {
        EntryField.body: _there,
        EntryField.category: _there,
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
        final result = _mergeTwo(
          local: build('Local title'),
          remote: build('Remote title'),
          base: _here,
          choices: const {EntryField.title: _there},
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
