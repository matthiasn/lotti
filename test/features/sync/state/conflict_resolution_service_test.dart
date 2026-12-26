import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../ui/widgets/conflicts/conflict_test_entities.dart';

const _here = 0;
const _there = 1;

void main() {
  late MockPersistenceLogic persistence;
  late MockJournalDb journalDb;
  late MockVectorClockService clocks;
  late ConflictResolutionService service;

  final local = entryOf(
    text: 'local body',
    categoryId: 'cat-l',
    vectorClock: const VectorClock({'a': 2}),
  );
  final remote = entryOf(
    text: 'remote body',
    categoryId: 'cat-r',
    vectorClock: const VectorClock({'b': 3}),
  );

  JournalEntity capturedWrite() =>
      verify(
            () => persistence.updateJournalEntity(
              captureAny(),
              any(),
              precondition: any(named: 'precondition'),
              keepStoredLabels: false,
            ),
          ).captured.single
          as JournalEntity;

  /// The precondition the resolution's write was made under.
  Future<bool> Function() capturedPrecondition() =>
      verify(
            () => persistence.updateJournalEntity(
              any(),
              any(),
              precondition: captureAny(named: 'precondition'),
              keepStoredLabels: false,
            ),
          ).captured.single
          as Future<bool> Function();

  setUpAll(registerAllFallbackValues);

  setUp(() {
    persistence = MockPersistenceLogic();
    journalDb = MockJournalDb();
    clocks = MockVectorClockService();
    when(clocks.getHost).thenAnswer((_) async => 'a');
    when(
      () => journalDb.conflictsForEntry(any()),
    ).thenAnswer((_) async => [conflictOf(remote)]);
    service = ConflictResolutionService(
      persistenceLogic: persistence,
      journalDb: journalDb,
      vectorClockService: clocks,
      // Entry conflicts never reach the checklist repository.
      checklistRepository: () => throw StateError('no checklist repository'),
    );
    when(
      () => persistence.updateJournalEntity(
        any(),
        any(),
        precondition: any(named: 'precondition'),
        keepStoredLabels: false,
      ),
    ).thenAnswer((_) async => true);
  });

  group('resolution', () {
    late ConflictVersions pair;
    setUp(() {
      pair = ConflictVersions(stored: local, open: [remote]);
    });

    test(
      'keep(local) writes the local side with the merged clock',
      () async {
        final ok = await service.keep(pair, _here);

        expect(ok, isTrue);
        final written = capturedWrite();
        expect(written.entryText?.plainText, 'local body');
        expect(written.meta.vectorClock, const VectorClock({'a': 2, 'b': 3}));
      },
    );

    test('keep(remote) writes the remote side', () async {
      await service.keep(pair, _there);
      expect(capturedWrite().entryText?.plainText, 'remote body');
    });

    test('combine writes the per-field merge of both sides', () async {
      await service.combine(
        pair,
        base: _here,
        choices: {EntryField.category: _there},
      );

      final written = capturedWrite();
      // Body follows the base (local); category was pulled from remote.
      expect(written.entryText?.plainText, 'local body');
      expect(written.meta.categoryId, 'cat-r');
    });
  });

  // A resolution is built on the sides the page showed, and applies only
  // while the stored row is still the local one: a version stored since —
  // the task agent setting a field — is not replaced by the merged clock
  // (`specs/tla/TaskFieldWrites.tla`, ResolveOnStored).
  group('the write is made only over the local side shown', () {
    final pair = ConflictVersions(stored: local, open: [remote]);

    for (final (name, resolve) in [
      (
        'keep',
        () => service.keep(pair, _there),
      ),
      (
        'combine',
        () => service.combine(
          pair,
          base: _here,
          choices: const {},
        ),
      ),
    ]) {
      test('$name: holds while the stored row is the local side', () async {
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(local.id),
        ).thenAnswer((_) async => local);

        await resolve();

        expect(await capturedPrecondition()(), isTrue);
      });

      test('$name: fails once this device stored another version', () async {
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(local.id),
        ).thenAnswer(
          (_) async => local.copyWith(
            meta: local.meta.copyWith(
              vectorClock: const VectorClock({'a': 3}),
            ),
          ),
        );

        await resolve();

        expect(await capturedPrecondition()(), isFalse);
      });
    }

    test('a local side deleted here is the stored row, deleted', () async {
      final deleted = local.copyWith(
        meta: local.meta.copyWith(deletedAt: DateTime(2024, 3, 15)),
      );
      when(
        () => journalDb.journalEntityByIdIncludingDeleted(local.id),
      ).thenAnswer((_) async => deleted);

      await service.keep(
        ConflictVersions(stored: deleted, open: [remote]),
        _there,
      );

      expect(await capturedPrecondition()(), isTrue);
    });

    test('a refused write answers false', () async {
      when(
        () => persistence.updateJournalEntity(
          any(),
          any(),
          precondition: any(named: 'precondition'),
          keepStoredLabels: false,
        ),
      ).thenAnswer((_) async => false);

      expect(await service.keep(pair, _here), isFalse);
    });
  });

  // A version can arrive after the page opened, and be older than the clocks
  // the save joins (`specs/tla/JournalReplication.tla`, RefuseUnshown).
  group('a version the page did not show', () {
    Future<bool> holds(
      List<Conflict> open, {
      List<JournalEntity>? shown,
    }) async {
      when(
        () => journalDb.journalEntityByIdIncludingDeleted(local.id),
      ).thenAnswer((_) async => local);
      when(
        () => journalDb.conflictsForEntry(local.id),
      ).thenAnswer((_) async => open);
      await service.keep(
        ConflictVersions(stored: local, open: shown ?? [remote]),
        _here,
      );
      return capturedPrecondition()();
    }

    Conflict arrived(
      Map<String, int> clock, {
      ConflictStatus status = ConflictStatus.unresolved,
    }) => conflictOf(entryOf(vectorClock: VectorClock(clock)), status: status);

    test('refuses the save that would settle it', () async {
      // Of this device: its next counter is past every one it gave out.
      expect(
        await holds([
          conflictOf(remote),
          arrived({'a': 9}),
        ]),
        isFalse,
      );
      // Of another one, included in what the save joins.
      expect(
        await holds([
          conflictOf(remote),
          arrived({'a': 9, 'b': 3}),
        ]),
        isFalse,
      );
      // Without a clock, which any write settles.
      expect(
        await holds([
          conflictOf(remote),
          conflictOf(
            remote.copyWith(meta: remote.meta.copyWith(vectorClock: null)),
          ),
        ]),
        isFalse,
      );
    });

    test('stays open, and the save is made, when it is not included', () async {
      expect(
        await holds([
          conflictOf(remote),
          arrived({'c': 1}),
        ]),
        isTrue,
      );
      expect(
        await holds([
          conflictOf(remote),
          arrived({'b': 4}),
        ]),
        isTrue,
      );
    });

    test('does not matter once it is resolved', () async {
      expect(
        await holds([
          conflictOf(remote),
          arrived({'a': 1}, status: ConflictStatus.resolved),
        ]),
        isTrue,
      );
    });

    test('is one of those the save settles when it was shown', () async {
      final third = entryOf(vectorClock: const VectorClock({'c': 1}));
      expect(
        await holds(
          [conflictOf(third), conflictOf(remote)],
          shown: [remote, third],
        ),
        isTrue,
      );
    });
  });

  test('a deletion among three versions is kept or not, and its clock is '
      'part of the save either way', () async {
    final deleted = entryOf(
      text: 'gone',
      deletedAt: DateTime(2024, 3, 15),
      vectorClock: const VectorClock({'c': 4}),
    );
    final versions = ConflictVersions(stored: local, open: [remote, deleted]);

    await service.combine(
      versions,
      base: 0,
      choices: const {EntryField.category: 1},
    );
    final kept = capturedWrite();
    await service.keep(versions, 2);
    final gone = capturedWrite();

    expect((kept.isDeleted, gone.isDeleted), (false, true));
    expect(kept.meta.categoryId, 'cat-r');
    for (final written in [kept, gone]) {
      expect(
        written.meta.vectorClock,
        const VectorClock({'a': 2, 'b': 3, 'c': 4}),
      );
    }
  });

  group('a checklist (ADR 0105)', () {
    late MockChecklistRepository checklists;

    Checklist checklistOf(String title, VectorClock clock) => Checklist(
      meta: Metadata(
        id: 'checklist-1',
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        dateFrom: DateTime(2024, 3, 15),
        dateTo: DateTime(2024, 3, 15),
        vectorClock: clock,
      ),
      data: ChecklistData(
        title: title,
        linkedChecklistItems: const [],
        linkedTasks: const ['task-1'],
      ),
    );

    setUp(() {
      checklists = MockChecklistRepository();
      when(() => checklists.resolveConflict(any(), any())).thenAnswer(
        (invocation) =>
            (invocation.positionalArguments[1] as Future<bool> Function())(),
      );
      service = ConflictResolutionService(
        persistenceLogic: persistence,
        checklistRepository: () => checklists,
        journalDb: journalDb,
        vectorClockService: clocks,
      );
    });

    test(
      'is written through ChecklistRepository.resolveConflict, which lists a '
      'kept checklist on its task',
      () async {
        final ok = await service.keep(
          ConflictVersions(
            stored: checklistOf('local', const VectorClock({'a': 2})),
            open: [
              checklistOf('remote', const VectorClock({'b': 3})),
            ],
          ),
          _there,
        );

        expect(ok, isTrue);
        final resolved =
            verify(
                  () => checklists.resolveConflict(captureAny(), any()),
                ).captured.single
                as Checklist;
        expect(resolved.data.title, 'remote');
        expect(capturedWrite(), resolved);
      },
    );

    test('a combined one too', () async {
      await service.combine(
        ConflictVersions(
          stored: checklistOf('local', const VectorClock({'a': 2})),
          open: [
            checklistOf('remote', const VectorClock({'b': 3})),
          ],
        ),
        base: _here,
        choices: const {},
      );

      verify(() => checklists.resolveConflict(any(), any())).called(1);
    });

    test('one with three versions keeps the items of all, in one '
        'write', () async {
      Checklist version(String item, VectorClock clock) {
        final checklist = checklistOf('from $item', clock);
        return checklist.copyWith(
          data: checklist.data.copyWith(linkedChecklistItems: [item]),
        );
      }

      await service.combine(
        ConflictVersions(
          stored: version('a', const VectorClock({'a': 2})),
          open: [
            version('b', const VectorClock({'b': 3})),
            version('c', const VectorClock({'c': 1})),
          ],
        ),
        base: 0,
        choices: const {EntryField.title: 2},
      );

      final written =
          verify(
                () => checklists.resolveConflict(captureAny(), any()),
              ).captured.single
              as Checklist;
      expect(written.data.title, 'from c');
      expect(written.data.linkedChecklistItems.first, 'a');
      expect(written.data.linkedChecklistItems.toSet(), {'a', 'b', 'c'});
      expect(
        written.meta.vectorClock,
        const VectorClock({'a': 2, 'b': 3, 'c': 1}),
      );
    });

    test('any other entry is written directly', () async {
      await service.keep(
        ConflictVersions(stored: local, open: [remote]),
        _here,
      );

      verifyNever(() => checklists.resolveConflict(any(), any()));
      capturedWrite();
    });
  });
}
