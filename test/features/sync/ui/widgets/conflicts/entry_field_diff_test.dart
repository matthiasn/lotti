import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' show Glados, Glados2, StringAnys, any;
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/history/state/history_title_resolver.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import 'conflict_test_entities.dart';

FieldDiff _fieldFor(EntryDiff diff, EntryField field) =>
    diff.fields.firstWhere((f) => f.field == field);

void main() {
  group('computeEntryDiff — shape', () {
    test(
      'identical content is identical despite differing clock/updatedAt',
      () {
        final diff = computeEntryDiff(
          entryOf(
            vectorClock: const VectorClock({'a': 1}),
            updatedAt: DateTime(2024, 3, 15, 10),
          ),
          entryOf(
            vectorClock: const VectorClock({'b': 2}),
            updatedAt: DateTime(2024, 3, 15, 12),
          ),
        );

        expect(diff.shape, ConflictShape.identical);
        expect(diff.fields, isEmpty);
        // body + dateFrom + dateTo present and equal on both sides.
        expect(diff.identicalFieldCount, 3);
      },
    );

    test('different entity types are reported as typeChanged', () {
      final diff = computeEntryDiff(entryOf(), taskOf());
      expect(diff.shape, ConflictShape.typeChanged);
      expect(diff.fields, isEmpty);
      expect(diff.identicalFieldCount, 0);
    });

    test('soft-delete on the remote side is classified, not diffed', () {
      final diff = computeEntryDiff(
        entryOf(text: 'hello'),
        entryOf(text: 'hello', deletedAt: DateTime(2024, 3, 15, 13)),
      );
      expect(diff.shape, ConflictShape.deletedOnRemote);
      expect(diff.fields, isEmpty);
    });

    test("a purge's tombstone against an edit of another type is a "
        'deletion, not a type change (ADR 0095)', () {
      final deletedAt = DateTime(2024, 3, 15, 13);
      final tombstone = taskOf()
          .copyWith(meta: taskOf().meta.copyWith(deletedAt: deletedAt))
          .toPurgedTombstone(DateTime(2024, 3, 16));

      final local = computeEntryDiff(tombstone, taskOf());
      final remote = computeEntryDiff(taskOf(), tombstone);

      expect(tombstone, isA<JournalEntry>());
      expect(local.shape, ConflictShape.deletedOnLocal);
      expect(local.fields, isEmpty);
      expect(remote.shape, ConflictShape.deletedOnRemote);
      expect(remote.fields, isEmpty);
    });

    test('two tombstones of one entry are not a type change either', () {
      final tombstone = entryOf(
        deletedAt: DateTime(2024, 3, 15, 13),
      ).toPurgedTombstone(DateTime(2024, 3, 16));

      final diff = computeEntryDiff(tombstone, tombstone);

      expect(diff.shape, ConflictShape.identical);
    });

    test('soft-delete on the local side is classified, not diffed', () {
      final diff = computeEntryDiff(
        entryOf(text: 'hello', deletedAt: DateTime(2024, 3, 15, 13)),
        entryOf(text: 'hello'),
      );
      expect(diff.shape, ConflictShape.deletedOnLocal);
      expect(diff.fields, isEmpty);
    });
  });

  group('computeEntryDiff — text fields', () {
    test('body change yields a changed field with a word diff', () {
      final diff = computeEntryDiff(
        entryOf(text: 'hello world'),
        entryOf(text: 'hello brave world'),
      );

      expect(diff.shape, ConflictShape.edited);
      expect(diff.fields.map((f) => f.field), [EntryField.body]);
      final body = _fieldFor(diff, EntryField.body);
      expect(body.kind, FieldDiffKind.changed);
      expect(body.localValue, 'hello world');
      expect(body.remoteValue, 'hello brave world');
      expect(body.wordDiff, isNotNull);
      // dateFrom + dateTo match.
      expect(diff.identicalFieldCount, 2);
    });

    test('body present on one side only is onlyLocal with no word diff', () {
      final diff = computeEntryDiff(entryOf(text: 'hello'), entryOf(text: ''));
      final body = _fieldFor(diff, EntryField.body);
      expect(body.kind, FieldDiffKind.onlyLocal);
      expect(body.localValue, 'hello');
      expect(body.remoteValue, isNull);
      expect(body.wordDiff, isNull);
    });

    test('task title is diffed from structured data, not the body', () {
      final diff = computeEntryDiff(
        taskOf(title: 'My task'),
        taskOf(title: 'My new task'),
      );
      expect(diff.fields.map((f) => f.field), [EntryField.title]);
      final title = _fieldFor(diff, EntryField.title);
      expect(title.kind, FieldDiffKind.changed);
      expect(title.localValue, 'My task');
      expect(title.remoteValue, 'My new task');
      expect(title.wordDiff, isNotNull);
    });
  });

  group('computeEntryDiff — scalar fields', () {
    test('category added on the remote side', () {
      final diff = computeEntryDiff(entryOf(), entryOf(categoryId: 'cat-1'));
      final field = _fieldFor(diff, EntryField.category);
      expect(field.kind, FieldDiffKind.onlyRemote);
      expect(field.localValue, isNull);
      expect(field.remoteValue, 'cat-1');
    });

    test('null vs empty string is not reported as a change', () {
      final diff = computeEntryDiff(entryOf(), entryOf(categoryId: ''));
      expect(
        diff.fields.where((f) => f.field == EntryField.category),
        isEmpty,
      );
    });

    test('category changed between two values', () {
      final diff = computeEntryDiff(
        entryOf(categoryId: 'cat-a'),
        entryOf(categoryId: 'cat-b'),
      );
      final field = _fieldFor(diff, EntryField.category);
      expect(field.kind, FieldDiffKind.changed);
      expect(field.localValue, 'cat-a');
      expect(field.remoteValue, 'cat-b');
    });

    test('starred toggled', () {
      final diff = computeEntryDiff(
        entryOf(starred: true),
        entryOf(starred: false),
      );
      final field = _fieldFor(diff, EntryField.starred);
      expect(field.localValue, 'true');
      expect(field.remoteValue, 'false');
    });

    test('private toggled', () {
      final diff = computeEntryDiff(
        entryOf(private: false),
        entryOf(private: true),
      );
      final field = _fieldFor(diff, EntryField.private);
      expect(field.localValue, 'false');
      expect(field.remoteValue, 'true');
    });

    test('flag changed', () {
      final diff = computeEntryDiff(
        entryOf(flag: EntryFlag.none),
        entryOf(flag: EntryFlag.followUpNeeded),
      );
      final field = _fieldFor(diff, EntryField.flag);
      expect(field.localValue, 'none');
      expect(field.remoteValue, 'followUpNeeded');
    });

    test('dateFrom changed', () {
      final diff = computeEntryDiff(
        entryOf(dateFrom: DateTime(2024, 3, 15, 9)),
        entryOf(dateFrom: DateTime(2024, 3, 16, 9)),
      );
      final field = _fieldFor(diff, EntryField.dateFrom);
      expect(field.kind, FieldDiffKind.changed);
      expect(field.localValue, isNot(field.remoteValue));
    });

    test('dateTo changed', () {
      final diff = computeEntryDiff(
        entryOf(dateTo: DateTime(2024, 3, 15, 11)),
        entryOf(dateTo: DateTime(2024, 3, 15, 18)),
      );
      expect(_fieldFor(diff, EntryField.dateTo).kind, FieldDiffKind.changed);
    });

    test('audio duration changed is formatted for display', () {
      final diff = computeEntryDiff(
        audioOf(duration: const Duration(seconds: 60)),
        audioOf(duration: const Duration(seconds: 90)),
      );
      final field = _fieldFor(diff, EntryField.audioDuration);
      expect(field.localValue, '1:00');
      expect(field.remoteValue, '1:30');
    });
  });

  group('computeEntryDiff — labels', () {
    test('are a field of their own, not one of the other details', () {
      final diff = computeEntryDiff(
        entryOf(labelIds: ['b', 'a']),
        entryOf(labelIds: ['c']),
      );

      final field = diff.fields.single;
      expect(field.field, EntryField.labels);
      expect((field.localValue, field.remoteValue), ('a,b', 'c'));
    });

    test('assigned in another order, or none and an empty list, are the '
        'same', () {
      expect(
        computeEntryDiff(
          entryOf(labelIds: ['b', 'a']),
          entryOf(labelIds: ['a', 'b']),
        ).fields,
        isEmpty,
      );
      expect(
        computeEntryDiff(entryOf(labelIds: []), entryOf()).fields,
        isEmpty,
      );
    });
  });

  group('computeEntryDiff — formatting', () {
    final bold = jsonEncode([
      {'insert': 'Seal'},
      {
        'insert': ' the',
        'attributes': {'bold': true},
      },
      {'insert': ' hatch\n'},
    ]);
    const plain = r'[{"insert":"Seal the hatch\n"}]';

    EntryDiff diffOf(EntryText a, EntryText b) => computeEntryDiff(
      entryOf().copyWith(entryText: a),
      entryOf().copyWith(entryText: b),
    );

    test('bold on one side only is a difference of the text', () {
      final field = diffOf(
        EntryText(plainText: 'Seal the hatch', quill: bold),
        const EntryText(plainText: 'Seal the hatch', quill: plain),
      ).fields.single;

      expect(field.field, EntryField.body);
      expect(field.kind, FieldDiffKind.changed);
      expect(field.formattingDiffers, isTrue);
      expect(field.isFormattingOnly, isTrue);
    });

    test('a divider is not the text that reads like one', () {
      const divider = EntryText(
        plainText: 'x',
        quill: r'[{"insert":{"divider":"hr"}},{"insert":"\n"}]',
      );
      const typed = EntryText(
        plainText: 'x',
        quill: r'[{"insert":"{\"divider\":\"hr\"}\n"}]',
      );
      expect(sameEntryText(divider, typed), isFalse);
      expect(
        sameEntryText(
          divider,
          const EntryText(
            plainText: 'x',
            quill: r'[{"insert":{"divider":"hr"}},{"insert":"\n\n"}]',
          ),
        ),
        isTrue,
      );
    });

    test('beside other words it is said as well', () {
      final field = diffOf(
        EntryText(plainText: 'Seal the hatch', quill: bold),
        const EntryText(plainText: 'Seal the hatch now'),
      ).fields.single;

      expect(field.formattingDiffers, isTrue);
      expect(field.isFormattingOnly, isFalse);
    });

    test('the same bold word beside other plain words is no difference in '
        'formatting', () {
      final field = diffOf(
        EntryText(plainText: 'Seal the hatch', quill: bold),
        EntryText(
          plainText: 'Close the door',
          quill: bold
              .replaceFirst('Seal', 'Close')
              .replaceFirst('hatch', 'door'),
        ),
      ).fields.single;

      expect(field.formattingDiffers, isFalse);
    });

    test('the same look is the same, whoever wrote it down how', () {
      for (final other in const [
        EntryText(plainText: 'Seal the hatch', markdown: 'Seal the hatch'),
        EntryText(plainText: 'Seal the hatch'),
        // Cut up by another editor.
        EntryText(
          plainText: 'Seal the hatch',
          quill: r'[{"insert":"Seal"},{"insert":" the hatch\n"}]',
        ),
        // Unreadable: it falls back to its plain text.
        EntryText(plainText: 'Seal the hatch', quill: '[{'),
      ]) {
        expect(
          diffOf(
            const EntryText(plainText: 'Seal the hatch', quill: plain),
            other,
          ).fields,
          isEmpty,
          reason: '$other',
        );
      }
    });
  });

  group('computeEntryDiff — completeness guard', () {
    test('an unmodelled field change surfaces as EntryField.other', () {
      final diff = computeEntryDiff(
        taskOf(languageCode: 'de'),
        taskOf(languageCode: 'fr'),
      );
      expect(diff.shape, ConflictShape.edited);
      expect(diff.fields.map((f) => f.field), [EntryField.other]);
    });

    test('other is appended after modelled fields', () {
      final diff = computeEntryDiff(
        taskOf(title: 'My task', languageCode: 'de'),
        taskOf(title: 'Renamed', languageCode: 'fr'),
      );
      expect(
        diff.fields.map((f) => f.field),
        [EntryField.title, EntryField.other],
      );
    });
  });

  group("computeEntryDiff — a task's fields (ADR 0107)", () {
    TaskStatus blocked(String reason) => TaskStatus.blocked(
      id: 'st-b',
      createdAt: DateTime(2024, 3, 15, 10),
      utcOffset: 0,
      reason: reason,
    );

    test('status, priority, estimate and due date are each shown, with '
        'their raw values, and nothing is left to other', () {
      final diff = computeEntryDiff(
        taskOf(
          estimate: const Duration(minutes: 30),
          priority: TaskPriority.p1High,
          due: DateTime(2024, 4),
        ),
        taskOf(
          status: TaskStatus.done(
            id: 'st-d',
            createdAt: DateTime(2024, 3, 15, 10),
            utcOffset: 0,
          ),
          estimate: const Duration(hours: 2),
          priority: TaskPriority.p3Low,
          due: DateTime(2024, 5),
        ),
      );

      expect(diff.shape, ConflictShape.edited);
      expect(
        {for (final f in diff.fields) f.field: (f.localValue, f.remoteValue)},
        {
          EntryField.status: ('OPEN', 'DONE'),
          EntryField.priority: ('P1', 'P3'),
          EntryField.estimate: (
            const Duration(minutes: 30).inMicroseconds.toString(),
            const Duration(hours: 2).inMicroseconds.toString(),
          ),
          EntryField.dueDate: ('2024-04-01', '2024-05-01'),
        },
      );
    });

    test('two reasons behind the same status are a difference to show', () {
      final diff = computeEntryDiff(
        taskOf(status: blocked('waiting on design')),
        taskOf(status: blocked('waiting on review')),
      );

      expect(diff.fields.single.field, EntryField.status);
      expect(diff.fields.single.localValue, 'BLOCKED: waiting on design');
      expect(diff.fields.single.remoteValue, 'BLOCKED: waiting on review');
    });

    test('an estimate differing below the minute is still a difference', () {
      final diff = computeEntryDiff(
        taskOf(estimate: const Duration(minutes: 90)),
        taskOf(estimate: const Duration(minutes: 90, seconds: 30)),
      );

      expect(diff.fields.single.field, EntryField.estimate);
    });

    test('two times on the same due day are not a difference', () {
      final diff = computeEntryDiff(
        // The date picker's midnight, and the day agent's end of day.
        taskOf(due: DateTime(2024, 4, 2)),
        taskOf(due: DateTime(2024, 4, 2, 23, 59, 59, 999)),
      );

      expect(diff.shape, ConflictShape.identical);
      expect(diff.fields, isEmpty);
    });

    test('a due date set on one side only is onlyLocal / onlyRemote', () {
      final diff = computeEntryDiff(
        taskOf(due: DateTime(2024, 4)),
        taskOf(),
      );

      expect(diff.fields.single.field, EntryField.dueDate);
      expect(diff.fields.single.kind, FieldDiffKind.onlyLocal);
    });

    test('a difference only in what the resolution joins — the status '
        'history, the applied changes — is not reported at all', () {
      final open = TaskStatus.open(
        id: 'st-1',
        createdAt: DateTime(2024, 3, 15, 9),
        utcOffset: 0,
      );
      final diff = computeEntryDiff(
        taskOf(
          status: open,
          statusHistory: [open],
          appliedChangeEffects: {'a'},
        ),
        taskOf(status: open, appliedChangeEffects: {'b'}),
      );

      expect(diff.shape, ConflictShape.identical);
      expect(diff.fields, isEmpty);
    });

    test('a difference only in pull request tracking, which the resolution '
        'joins, is not reported', () {
      final diff = computeEntryDiff(
        taskOf(tracksPullRequests: true),
        taskOf(),
      );

      expect(diff.shape, ConflictShape.identical);
      expect(diff.fields, isEmpty);
    });

    test('a difference only in the checklist list, which the resolution '
        'joins, is not reported', () {
      final diff = computeEntryDiff(
        taskOf(checklistIds: ['c1']),
        taskOf(checklistIds: ['c1', 'c2']),
      );

      expect(diff.shape, ConflictShape.identical);
    });

    test("an event's status is not a task field: it stays in other", () {
      JournalEntity event(EventStatus status) => JournalEvent(
        meta: metaOf(id: 'ev'),
        data: EventData(title: 'Launch', stars: 0.5, status: status),
      );

      final diff = computeEntryDiff(
        event(EventStatus.planned),
        event(EventStatus.completed),
      );

      expect(diff.fields.map((f) => f.field), [EntryField.other]);
    });
  });

  group('value equality', () {
    test('equal diffs are equal including word diffs', () {
      final a = computeEntryDiff(
        entryOf(text: 'hello world'),
        entryOf(text: 'hello brave world'),
      );
      final b = computeEntryDiff(
        entryOf(text: 'hello world'),
        entryOf(text: 'hello brave world'),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('diffs over different content are unequal', () {
      final a = computeEntryDiff(entryOf(text: 'a'), entryOf(text: 'b'));
      final b = computeEntryDiff(entryOf(text: 'a'), entryOf(text: 'c'));
      expect(a == b, isFalse);
    });

    test('FieldDiff.toString surfaces field, kind and both values', () {
      final field = _fieldFor(
        computeEntryDiff(entryOf(categoryId: 'cat-a'), entryOf()),
        EntryField.category,
      );
      expect(
        field.toString(),
        'FieldDiff(category, onlyLocal, local: cat-a, remote: null)',
      );
    });
  });

  group('properties', () {
    Glados<String>(any.letterOrDigits).test(
      'identical content always resolves to an identical diff',
      (text) {
        final diff = computeEntryDiff(
          entryOf(text: text, vectorClock: const VectorClock({'a': 1})),
          entryOf(text: text, vectorClock: const VectorClock({'b': 9})),
        );
        expect(diff.shape, ConflictShape.identical);
        expect(diff.fields, isEmpty);
      },
      tags: 'glados',
    );

    Glados2<String, String>(any.letterOrDigits, any.letterOrDigits).test(
      'the diff is symmetric under swapping the two sides',
      (t1, t2) {
        final ab = computeEntryDiff(entryOf(text: t1), entryOf(text: t2));
        final ba = computeEntryDiff(entryOf(text: t2), entryOf(text: t1));

        expect(
          ab.fields.map((f) => f.field).toSet(),
          ba.fields.map((f) => f.field).toSet(),
        );

        if (ab.fields.any((f) => f.field == EntryField.body)) {
          final f1 = _fieldFor(ab, EntryField.body);
          final f2 = _fieldFor(ba, EntryField.body);
          expect(f1.localValue, f2.remoteValue);
          expect(f1.remoteValue, f2.localValue);
        }
      },
      tags: 'glados',
    );
  });

  test('without word diffs a text still differs, at no cost of comparing', () {
    final field = computeEntryDiff(
      entryOf(text: 'one two'),
      entryOf(text: 'one three'),
      wordDiffs: false,
    ).fields.single;

    expect(field.field, EntryField.body);
    expect(field.kind, FieldDiffKind.changed);
    expect((field.localValue, field.remoteValue), ('one two', 'one three'));
    expect(field.wordDiff, isNull);
  });

  for (final MapEntry(key: type, value: (entity, name))
      in entriesOfEveryType.entries) {
    if (name.isEmpty || type == 'Pull request') continue;
    test('a title-only difference of type $type is seen and combined', () {
      final renamed = withTitle(entity, 'Renamed');
      final field = computeEntryDiff(entity, renamed).fields.single;

      expect(field.field, EntryField.title);
      expect((field.localValue, field.remoteValue), (name, 'Renamed'));
      expect(
        historyTitleOf(
          buildMergedEntity(
            local: entity,
            remote: renamed,
            baseSide: ConflictSide.local,
            choices: const {EntryField.title: ConflictSide.remote},
          ),
        ),
        'Renamed',
      );
    });
  }
}
