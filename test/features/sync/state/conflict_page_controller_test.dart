import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_page_controller.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../ui/widgets/conflicts/conflict_test_entities.dart';

/// The stored row and, of a conflict between two versions, the other.
const _here = 0;
const _there = 1;

JournalEntity _version(
  String text,
  Map<String, int> clock, {
  String? category,
  DateTime? at,
}) => entryOf(
  text: text,
  categoryId: category,
  updatedAt: at,
  vectorClock: VectorClock(clock),
);

/// The conflict page of one entry over a mocked store.
class _Bench {
  new(this.stored) {
    when(
      () => db.journalEntityByIdIncludingDeleted(any()),
    ).thenAnswer((_) async => stored);
    when(
      () => db.watchConflictById(any()),
    ).thenAnswer((_) => rows.stream);
    when(() => db.conflictsForEntry(any())).thenAnswer(
      (_) async => after ?? _rowsNow,
    );
    when(clocks.getHost).thenAnswer((_) async => 'own');
    Future<bool> write(Invocation invocation) async {
      written.add(invocation.positionalArguments.first as JournalEntity);
      final applied = await onWrite?.call() ?? true;
      if (applied) _rowsNow = const [];
      return applied;
    }

    when(
      () => persistence.updateJournalEntity(
        any(),
        any(),
        precondition: any(named: 'precondition'),
        keepStoredLabels: false,
      ),
    ).thenAnswer(write);
    when(() => checklists.resolveConflict(any(), any())).thenAnswer(write);
    getIt.registerSingleton<PersistenceLogic>(persistence);
    addTearDown(() async {
      container.dispose();
      await rows.close();
      await getIt.reset();
    });
  }

  final db = MockJournalDb();
  final clocks = MockVectorClockService();
  final persistence = MockPersistenceLogic();
  final checklists = MockChecklistRepository();
  final rows = StreamController<List<Conflict>>.broadcast();
  final written = <JournalEntity>[];

  JournalEntity? stored;

  /// The entry's conflict rows once a save is made; by default none when it
  /// applied, and the ones shown when it was refused.
  List<Conflict>? after;
  var _rowsNow = const <Conflict>[];

  /// Runs in place of the write; false refuses it.
  Future<bool> Function()? onWrite;

  late final ProviderContainer container = ProviderContainer(
    overrides: [
      journalDbProvider.overrideWithValue(db),
      vectorClockServiceProvider.overrideWithValue(clocks),
      checklistRepositoryProvider.overrideWithValue(checklists),
    ],
  );

  static const _key = 'e1';

  ProviderSubscription<ConflictPageState>? _shown;

  ConflictPageController get page =>
      container.read(conflictPageControllerProvider(_key).notifier);
  ConflictPageState get state =>
      container.read(conflictPageControllerProvider(_key));
  ConflictPageReady get ready => state as ConflictPageReady;

  Future<void> open(List<Conflict> conflicts) async {
    _shown = container.listen(conflictPageControllerProvider(_key), (_, _) {});
    _rowsNow = conflicts;
    rows.add(conflicts);
    await pumpEventQueue();
  }

  /// Back to the list: nothing shows the page any more.
  Future<void> leave() async {
    _shown!.close();
    await pumpEventQueue();
  }
}

void main() {
  setUpAll(registerAllFallbackValues);

  final newer = DateTime(2024, 3, 15, 10, 5);
  final local = _version('mine', {'a': 1}, category: 'c1', at: newer);
  final remote = _version('theirs', {'b': 1}, category: 'c2');

  test('opens on the newest version and names this device', () async {
    final bench = _Bench(local);
    await bench.open([conflictOf(remote)]);

    expect(bench.ready.decision.start, _here);
    expect(bench.ready.ownHost, 'own');
    expect(bench.ready.isResolved, isFalse);
  });

  group('a text of the user', () {
    const ours = EntryText(plainText: 'ours', markdown: 'ours\n');

    test('is written as it is shown: edited, or both', () async {
      for (final (make, text)
          in <(void Function(ConflictPageController), String)>[
            ((page) => page.edit(ours), 'ours'),
            ((page) => page.useAllTexts(useAll: true), 'mine\n\ntheirs\n'),
          ]) {
        final bench = _Bench(local);
        await bench.open([conflictOf(remote)]);
        make(bench.page);
        final shown = bench.ready.decision.merged;

        expect(await bench.page.save(), ConflictSaveOutcome.saved);
        expect(bench.written, [shown]);
        expect(shown.entryText?.plainText, text);
        bench.container.dispose();
        await getIt.reset();
      }
    });

    test(
      'and the picks are there again after going back to the list',
      () async {
        final bench = _Bench(local);
        await bench.open([conflictOf(remote)]);
        bench.page
          ..pick(EntryField.category, _there)
          ..edit(ours);
        final left = bench.ready.decision;
        await bench.leave();

        await bench.open([conflictOf(remote)]);
        expect(bench.ready.decision, same(left));

        // Not for another version of the entry.
        await bench.leave();
        await bench.open([
          conflictOf(_version('later', {'c': 1})),
        ]);
        expect(bench.ready.decision.editedText, isNull);
      },
    );

    test('is shown against the entry as it is on coming back', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page.edit(ours);
      await bench.leave();
      bench.stored = _version('mine', {'a': 2}, category: 'c3', at: newer);

      await bench.open([conflictOf(remote)]);
      expect(bench.ready.decision.editedText, ours);
      expect(bench.ready.decision.versions.stored, bench.stored);
      expect(
        bench.ready.decision.moved!.single.field,
        EntryField.category,
      );
    });

    test('is forgotten once the conflict is settled, here or '
        'elsewhere', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page.edit(ours);
      final drafts = bench.container.read(conflictDraftsProvider);
      expect(drafts, hasLength(1));
      await bench.page.save();
      expect(drafts, isEmpty);

      bench.container.dispose();
      await getIt.reset();
      final other = _Bench(local);
      await other.open([conflictOf(remote)]);
      other.page.edit(ours);
      other.rows.add([conflictOf(remote, status: ConflictStatus.resolved)]);
      await pumpEventQueue();
      expect(other.ready.isResolved, isTrue);
      expect(other.ready.decision.merged.entryText?.plainText, 'mine');
      expect(other.container.read(conflictDraftsProvider), isEmpty);
    });

    group('written while another version is being read', () {
      final next = _version('later', {'c': 1});

      /// A page on [remote] that has started to read [next].
      Future<(_Bench, Completer<JournalEntity?>)> between() async {
        final bench = _Bench(local);
        await bench.open([conflictOf(remote)]);
        final read = Completer<JournalEntity?>();
        when(
          () => bench.db.journalEntityByIdIncludingDeleted(any()),
        ).thenAnswer((_) => read.future);
        bench.rows.add([conflictOf(next)]);
        await pumpEventQueue();
        expect(bench.ready.decision.versions[1], remote);
        return (bench, read);
      }

      test('goes with the conflict it was written for', () async {
        final (bench, read) = await between();
        bench.page.edit(ours);
        read.complete(local);
        await pumpEventQueue();

        expect(bench.ready.decision.versions[1], next);
        expect(bench.ready.decision.editedText, isNull);
        expect(bench.container.read(conflictDraftsProvider), isEmpty);
      });

      test('and saved then, is saved before the other one shows', () async {
        final (bench, read) = await between();
        final written = Completer<bool>();
        bench
          ..onWrite = (() => written.future)
          ..page.edit(ours);
        final save = bench.page.save();
        read.complete(local);
        await pumpEventQueue();
        expect(bench.ready.isSaving, isTrue);
        expect(bench.ready.decision.versions[1], remote);

        written.complete(false);
        expect(await save, ConflictSaveOutcome.failed);
        await pumpEventQueue();
        expect(bench.ready.decision.versions[1], next);
        expect(bench.ready.isSaving, isFalse);
      });

      test('and saved then, is followed by the newest version that '
          'arrived', () async {
        final (bench, read) = await between();
        final written = Completer<bool>();
        bench.onWrite = () => written.future;
        final save = bench.page.save();
        final newest = _version('latest', {'d': 1});
        bench.rows.add([conflictOf(newest)]);
        await pumpEventQueue();
        read.complete(local);
        await pumpEventQueue();

        written.complete(false);
        await save;
        await pumpEventQueue();
        expect(bench.ready.decision.versions[1], newest);
      });
    });

    test('outlives the deletion of the entry, when it is kept', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page.edit(ours);
      bench.onWrite = () async {
        bench.stored = local.copyWith(
          meta: local.meta.copyWith(
            deletedAt: newer,
            vectorClock: const VectorClock({'a': 2}),
          ),
        );
        return false;
      };
      expect(await bench.page.save(), ConflictSaveOutcome.changed);
      bench.onWrite = null;

      expect(await bench.page.save(), ConflictSaveOutcome.saved);
      expect(bench.written.last.isDeleted, isFalse);
      expect(bench.written.last.entryText?.plainText, 'ours');
    });
  });

  test('saves the picks of the page, once', () async {
    final bench = _Bench(local);
    await bench.open([conflictOf(remote)]);
    bench.page.pick(EntryField.category, _there);
    final shown = bench.ready.decision.merged;

    final first = bench.page.save();
    expect(bench.ready.isSaving, isTrue);
    // While it is written nothing moves, and nothing is written twice.
    bench.page.startFrom(_there);
    expect(await bench.page.save(), ConflictSaveOutcome.failed);

    expect(await first, ConflictSaveOutcome.saved);
    expect(bench.written, [shown]);
    expect(shown.entryText?.plainText, 'mine');
    expect(shown.meta.categoryId, 'c2');
  });

  // What the page draws is what a save writes, for every type of entry and
  // whichever part comes from where.
  for (final MapEntry(key: type, value: (entity, _))
      in entriesOfEveryType.entries) {
    test('$type: the entry shown is the entry written', () async {
      final meta = metaOf().copyWith(id: 'e1');
      final a = entity.copyWith(
        meta: meta.copyWith(
          vectorClock: const VectorClock({'a': 1}),
          categoryId: 'c1',
          labelIds: ['l1', 'l2'],
          starred: true,
        ),
        entryText: const EntryText(plainText: 'mine'),
      );
      final b = entity.copyWith(
        meta: meta.copyWith(
          vectorClock: const VectorClock({'b': 1}),
          categoryId: 'c2',
          labelIds: ['l3'],
          private: true,
        ),
        entryText: const EntryText(plainText: 'theirs'),
      );
      final fields = [
        EntryField.body,
        EntryField.category,
        EntryField.labels,
        EntryField.starred,
      ];
      for (var picks = 0; picks < 1 << fields.length; picks++) {
        final bench = _Bench(a);
        final choices = {
          for (final (i, field) in fields.indexed)
            field: picks & (1 << i) == 0 ? _here : _there,
        };
        await bench.open([conflictOf(b)]);
        choices.forEach(bench.page.pick);
        final shown = bench.ready.decision.merged;

        expect(await bench.page.save(), ConflictSaveOutcome.saved);

        expect(bench.written, [shown]);
        for (final MapEntry(key: field, value: side) in choices.entries) {
          expect(
            entryFieldValue(field, shown),
            entryFieldValue(field, side == _here ? a : b),
            reason: '$field from $side',
          );
        }
        bench.container.dispose();
        await getIt.reset();
      }
      expect(mergeableFields, containsAll(fields));
    });
  }

  group('a refused save', () {
    test('shows the stored row as it is now, with the picks', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page
        ..pick(EntryField.body, _there)
        ..see([EntryField.body, EntryField.category]);
      bench.onWrite = () async {
        bench.stored = _version('mine', {'a': 2}, category: 'c3', at: newer);
        return false;
      };

      expect(await bench.page.save(), ConflictSaveOutcome.changed);

      final ConflictPageReady(:decision, :isSaving) = bench.ready;
      expect(isSaving, isFalse);
      expect(decision.versions.stored.meta.categoryId, 'c3');
      expect(decision.sideOf(EntryField.body), _there);
      expect(decision.unseen, [EntryField.category]);
      expect(decision.moved!.single.field, EntryField.category);
    });

    test('with the row unchanged is a failure, and changes nothing', () async {
      final bench = _Bench(local)..onWrite = () async => false;
      await bench.open([conflictOf(remote)]);
      final before = bench.ready.decision;

      expect(await bench.page.save(), ConflictSaveOutcome.failed);
      expect(bench.ready.decision, same(before));
      expect(bench.ready.isSaving, isFalse);
    });

    test('because another device settled the conflict shows it as '
        'resolved', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      final settled = _version('settled', {'a': 1, 'b': 2}, at: newer);
      bench.onWrite = () async {
        bench
          ..stored = settled
          ..rows.add([conflictOf(remote, status: ConflictStatus.resolved)]);
        await pumpEventQueue();
        return false;
      };

      expect(await bench.page.save(), ConflictSaveOutcome.changed);

      expect(bench.ready.isResolved, isTrue);
      expect(bench.ready.isSaving, isFalse);
      expect(bench.ready.decision.merged.entryText?.plainText, 'settled');
    });

    test('keeps the picks when the conflict was only reported again', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page.pick(EntryField.body, _there);
      bench.onWrite = () async {
        bench
          ..stored = _version('mine', {'a': 2}, category: 'c3', at: newer)
          ..rows.add([conflictOf(remote)]);
        await pumpEventQueue();
        return false;
      };

      expect(await bench.page.save(), ConflictSaveOutcome.changed);
      expect(bench.ready.isResolved, isFalse);
      expect(bench.ready.decision.sideOf(EntryField.body), _there);
      expect(bench.ready.decision.moved, isNotEmpty);
    });

    test('that throws can be tried again', () async {
      final bench = _Bench(local)
        ..onWrite = () => Future.error(StateError('disk full'));
      await bench.open([conflictOf(remote)]);

      await expectLater(bench.page.save(), throwsStateError);
      expect(bench.ready.isSaving, isFalse);

      bench.onWrite = null;
      expect(await bench.page.save(), ConflictSaveOutcome.saved);
    });
  });

  group('an entry with several open versions', () {
    final third = _version('from c', {'c': 1}, category: 'c3');
    final merged = _version('merged', {'a': 2, 'b': 1}, at: newer);

    test('is decided and saved as one', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(third), conflictOf(remote)]);
      expect(bench.ready.decision.versions.all, [local, remote, third]);

      bench.page
        ..pick(EntryField.category, 2)
        ..pick(EntryField.body, 1);
      expect(await bench.page.save(), ConflictSaveOutcome.saved);

      final written = bench.written.single;
      expect(written.meta.categoryId, 'c3');
      expect(written.entryText?.plainText, 'theirs');
      expect(
        written.meta.vectorClock,
        const VectorClock({'a': 1, 'b': 1, 'c': 1}),
      );
    });

    test('does not move while the user decides, and one that came in '
        'meanwhile is the next conflict', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page.pick(EntryField.body, _there);
      final shown = bench.ready.decision;
      bench.rows.add([conflictOf(third), conflictOf(remote)]);
      await pumpEventQueue();
      expect(bench.ready.decision, same(shown));

      bench
        ..after = [
          conflictOf(third),
          conflictOf(remote, status: ConflictStatus.resolved),
        ]
        ..onWrite = () async {
          bench.stored = merged;
          return true;
        };
      expect(await bench.page.save(), ConflictSaveOutcome.savedNextVersion);

      expect(bench.ready.decision.versions.all, [merged, third]);
      expect(bench.ready.decision.moved, isNull);
      expect(bench.ready.isSaving, isFalse);
      expect(await bench.page.save(), ConflictSaveOutcome.savedNextVersion);
    });

    test('shows one that a save would have settled unseen, with the picks '
        'kept', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(remote)]);
      bench.page
        ..pick(EntryField.body, _there)
        ..see([EntryField.body, EntryField.category]);
      bench
        ..after = [conflictOf(third), conflictOf(remote)]
        ..onWrite = () async => false;

      expect(await bench.page.save(), ConflictSaveOutcome.changed);

      final decision = bench.ready.decision;
      expect(decision.versions.all, [local, remote, third]);
      expect(decision.arrived, [2]);
      expect(decision.moved, isEmpty);
      expect(decision.merged.entryText?.plainText, 'theirs');
      expect(decision.unseen, [EntryField.body, EntryField.category]);

      // Reported by the database now, it changes nothing any more.
      bench.rows.add([conflictOf(third), conflictOf(remote)]);
      await pumpEventQueue();
      expect(bench.ready.decision, same(decision));
    });

    test('goes on with the rest once another device settled one', () async {
      final bench = _Bench(local);
      await bench.open([conflictOf(third), conflictOf(remote)]);
      bench.page.pick(EntryField.category, 2);
      bench
        ..stored = merged
        ..rows.add([
          conflictOf(third),
          conflictOf(remote, status: ConflictStatus.resolved),
        ]);
      await pumpEventQueue();

      final decision = bench.ready.decision;
      expect(decision.versions.all, [merged, third]);
      expect(decision.merged.meta.categoryId, 'c3');
      expect(decision.moved, isNotEmpty);
    });

    test('asks about a deletion first, then about the parts', () async {
      final deleted = third.copyWith(
        meta: third.meta.copyWith(deletedAt: newer),
      );
      final bench = _Bench(local);
      await bench.open([conflictOf(deleted), conflictOf(remote)]);
      expect(bench.ready.decision.question, ConflictQuestion.deletion);
      expect(bench.ready.decision.keepingAsks, isTrue);

      bench.page.keepEntry();
      expect(bench.ready.decision.question, ConflictQuestion.parts);
      bench.page.pick(EntryField.body, 1);
      expect(await bench.page.save(), ConflictSaveOutcome.saved);

      final written = bench.written.single;
      expect(written.isDeleted, isFalse);
      expect(written.entryText?.plainText, 'theirs');
      expect(
        written.meta.vectorClock,
        const VectorClock({'a': 1, 'b': 1, 'c': 1}),
      );
    });
  });

  test('a save stays a save when the rows cannot be read after it', () async {
    final bench = _Bench(local);
    await bench.open([conflictOf(remote)]);
    when(
      () => bench.db.conflictsForEntry(any()),
    ).thenAnswer((_) => Future.error(StateError('locked')));

    expect(await bench.page.save(), ConflictSaveOutcome.saved);
    expect(bench.written, hasLength(1));
  });

  test('keeping one side of a deletion writes that side', () async {
    final deleted = local.copyWith(
      meta: local.meta.copyWith(deletedAt: newer),
    );
    for (final (stored, incoming) in [
      (deleted, remote),
      (remote, deleted),
    ]) {
      for (final isDeleted in [true, false]) {
        final bench = _Bench(stored);
        await bench.open([conflictOf(incoming)]);

        expect(
          await (isDeleted ? bench.page.deleteEverywhere() : bench.page.save()),
          ConflictSaveOutcome.saved,
        );
        expect(bench.written.single.isDeleted, isDeleted);
        expect(
          bench.written.single.entryText?.plainText,
          isDeleted ? 'mine' : 'theirs',
        );
        bench.container.dispose();
        await getIt.reset();
      }
    }
  });

  test('a resolved conflict shows the entry as it is stored, and nothing '
      'about it can be decided', () async {
    // The other version is the newer one.
    final bench = _Bench(remote);
    await bench.open([conflictOf(local, status: ConflictStatus.resolved)]);

    expect(bench.ready.isResolved, isTrue);
    expect(bench.ready.decision.merged.entryText?.plainText, 'theirs');
    bench.page.pick(EntryField.body, _there);
    expect(bench.ready.decision.merged.entryText?.plainText, 'theirs');
  });

  test('says when there is no conflict, no entry, or no answer', () async {
    final none = _Bench(local);
    expect(none.state, isA<ConflictPageLoading>());
    await none.open(const []);
    expect(none.state, isA<ConflictPageNotFound>());
    expect(await none.page.save(), ConflictSaveOutcome.failed);

    none.stored = null;
    none.rows.add([conflictOf(remote)]);
    await pumpEventQueue();
    expect(none.state, isA<ConflictPageEntryNotFound>());

    none.rows.addError(StateError('gone'));
    await pumpEventQueue();
    expect((none.state as ConflictPageFailed).error, isStateError);
  });

  test('the next conflict follows the order of the list, around its end', () {
    const open = ['a', 'b', 'c'];
    expect(nextConflictAfter('a', open), 'b');
    expect(nextConflictAfter('c', open), 'a');
    expect(nextConflictAfter('c', ['c']), isNull);
    expect(nextConflictAfter('c', const []), isNull);
    // Settled already, and gone from the list.
    expect(nextConflictAfter('x', open), 'a');
  });

  test('the open conflicts are listed once per entry, in list order', () async {
    final bench = _Bench(local);
    JournalEntity entry(String id, String host) =>
        _version(id, {host: 1}).copyWith(
          meta: metaOf(id: id, vectorClock: VectorClock({host: 1})),
        );
    when(
      () => bench.db.watchConflicts(ConflictStatus.unresolved),
    ).thenAnswer(
      (_) => Stream.value([
        conflictOf(entry('x', 'b')),
        conflictOf(entry('y', 'b')),
        conflictOf(entry('x', 'c')),
      ]),
    );
    bench.container.listen(openConflictEntriesProvider, (_, _) {});

    expect(
      await bench.container.read(openConflictEntriesProvider.future),
      ['x', 'y'],
    );
  });

  test('the last conflict settled is said until it is cleared', () {
    final bench = _Bench(local);
    final last = bench.container.read(lastSettledConflictProvider.notifier);
    expect(bench.container.read(lastSettledConflictProvider), isNull);

    last.settle((name: 'Ship', isDeletion: false));
    expect(bench.container.read(lastSettledConflictProvider)?.name, 'Ship');

    last.clear();
    expect(bench.container.read(lastSettledConflictProvider), isNull);
  });
}
