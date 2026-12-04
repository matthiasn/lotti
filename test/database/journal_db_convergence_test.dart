import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/github/domain/pull_request_write_rule.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/vector_clock_service.dart';

import '../features/github/pull_request_fixtures.dart';
import '../helpers/realistic_history.dart';
import '../mocks/mocks.dart';
import 'test_utils.dart';

/// Journal entries and definitions written and synced along histories that
/// can happen must leave every device with the same row, whatever order the
/// versions arrive in (#5239).
///
/// Every device is its own in-memory [JournalDb]. A write is built on the
/// row the host holds and stamped by the real [MetadataService] (or, for a
/// definition, as `PersistenceDefinitionOps` stamps it); every version is
/// received through the real write path — [JournalDb.updateJournalEntity]
/// and [JournalDb.upsertEntityDefinition].
///
/// Only the versions those paths merge on their own are generated: every
/// pair of task document, version row or pull request versions, and two
/// deletions of any entry. A live edit concurrent with a deletion of a
/// plain entry is a conflict the user resolves, not a merge.
void main() {
  final devices = <String, JournalDb>{};
  final updateNotifications = MockUpdateNotifications();
  final logger = MockDomainLogger();
  // Each run writes entities of its own, so the databases are opened once.
  var run = 0;

  setUpAll(() async {
    registerJournalDbTestFallbacks();
    registerJournalDbTestServices(
      updateNotifications: updateNotifications,
      loggingService: logger,
      documentsDirectory: setupTestDirectory(),
    );
    for (final device in RealisticHistory.devices) {
      devices[device] = JournalDb(inMemoryDatabase: true);
    }
  });

  tearDownAll(() async {
    for (final db in devices.values) {
      await db.close();
    }
    unregisterJournalDbTestServices();
  });

  for (final (name, first, writers, skip) in _journalCases) {
    glados.Glados(
      glados.any.intInRange(0, 1 << 30),
      glados.ExploreConfig(numRuns: 120),
    ).test(
      '$name: every device converges on one row',
      (seed) async {
        final id = '$name-${run++}';
        final history = RealisticHistory<JournalEntity>(Random(seed));
        final firstVersion = first(id);
        for (final db in devices.values) {
          if (firstVersion != null) await db.updateJournalEntity(firstVersion);
        }

        await history.play(
          write: (host, now) async {
            final db = devices[host]!;
            final held = await db.journalEntityByIdIncludingDeleted(id);
            final writer = writers[history.rnd.nextInt(writers.length)];
            final metadata = MetadataService(
              vectorClockService: _HostClock(history, host),
            );
            final version = await withClock(
              Clock.fixed(now),
              () => writer(id, held, now, metadata, history),
            );
            if (version == null) return null;
            await db.updateJournalEntity(version, fromThisDevice: true);
            // Sync sends the stored row.
            return db.journalEntityByIdIncludingDeleted(id);
          },
          receive: (device, version) =>
              devices[device]!.updateJournalEntity(version),
        );

        // The premise `WriteHistory.lean` proves for every history: a
        // version whose clock holds another's is what the merge keeps, so
        // replacing by dominance and merging agree.
        final merger = devices[RealisticHistory.fresh]!;
        for (final a in history.sent) {
          for (final b in history.sent) {
            final order = VectorClock.compare(
              a.meta.vectorClock!,
              b.meta.vectorClock!,
            );
            if (order != VclockStatus.b_gt_a) continue;
            expect(
              merger.mergeConcurrentVersions(a, b),
              b,
              reason: 'a successor ranks below what it edits; seed $seed',
            );
          }
        }

        final reference = await devices[RealisticHistory.fresh]!
            .journalEntityByIdIncludingDeleted(id);
        for (final MapEntry(key: device, value: db) in devices.entries) {
          expect(
            await db.journalEntityByIdIncludingDeleted(id),
            reference,
            reason: '$device diverged; seed $seed',
          );
          // Every pair generated here is merged, never left to the user.
          expect(await db.conflictsForEntry(id), isEmpty, reason: 'seed $seed');
        }
      },
      skip: skip,
      tags: 'glados',
    );
  }

  glados.Glados(
    glados.any.intInRange(0, 1 << 30),
    glados.ExploreConfig(numRuns: 120),
  ).test(
    'definitions: every device converges on one row',
    (seed) async {
      final id = 'category-${run++}';
      final history = RealisticHistory<EntityDefinition>(Random(seed));
      final firstVersion = CategoryDefinition(
        id: id,
        // Category names are unique.
        name: 'Garden $id',
        createdAt: RealisticHistory.epoch,
        updatedAt: RealisticHistory.epoch,
        vectorClock: const VectorClock({'A': 1}),
        private: false,
        active: true,
      );
      for (final db in devices.values) {
        await db.upsertEntityDefinition(firstVersion);
      }

      await history.play(
        write: (host, now) async {
          final db = devices[host]!;
          final held = (await db.definitionById(id))! as CategoryDefinition;
          final edit = switch (history.rnd.nextInt(3)) {
            _ when held.deletedAt != null => null,
            // Names are unique across the shared store: keep this run's apart.
            0 => held.copyWith(name: '$id ${history.label()}', updatedAt: now),
            1 => held.copyWith(active: !held.active, updatedAt: now),
            // A deletion that keeps the old stamp, as some editors save it.
            _ => held.copyWith(deletedAt: now),
          };
          if (edit == null) return null;
          // `PersistenceDefinitionOps._writeLocalEdit`: strictly after the
          // stored stamp, on top of the stored clock.
          final stored = await db.definitionStamp(edit);
          final floor = stored?.updatedAt;
          final stamped = edit.copyWith(
            updatedAt: floor == null || edit.updatedAt.isAfter(floor)
                ? edit.updatedAt
                : floor.add(const Duration(milliseconds: 1)),
            vectorClock: history.nextClock(host, stored?.vectorClock),
          );
          expect(await db.upsertEntityDefinition(stamped), isNot(0));
          return stamped;
        },
        receive: (device, version) =>
            devices[device]!.upsertEntityDefinition(version),
      );

      final reference = await devices[RealisticHistory.fresh]!.definitionById(
        id,
      );
      for (final MapEntry(key: device, value: db) in devices.entries) {
        expect(
          await db.definitionById(id),
          reference,
          reason: '$device diverged; seed $seed',
        );
      }
    },
    tags: 'glados',
  );
}

/// A local write by a host on the row it [held] (null when it holds none),
/// at [now], or null when the writer would write nothing.
typedef _Writer = Future<JournalEntity?> Function(
  String id,
  JournalEntity? held,
  DateTime now,
  MetadataService metadata,
  RealisticHistory<JournalEntity> history,
);

/// The deletion `JournalRepository.deleteJournalEntity` writes over a live
/// row: it reads no deleted one.
Future<JournalEntity?> _delete(
  String id,
  JournalEntity? held,
  DateTime now,
  MetadataService metadata,
  RealisticHistory<JournalEntity> history,
) async {
  if (held == null || held.isDeleted) return null;
  return held.copyWith(
    meta: await metadata.updateMetadata(held.meta, deletedAt: now),
  );
}

/// Each case: its name, its first version (null when none is stored before
/// the history starts), its writers, and why it is skipped, if it is.
final List<(String, JournalEntity? Function(String id), List<_Writer>, String?)>
_journalCases = [
  (
    'two deletions',
    (id) => JournalEntity.journalEntry(
      meta: _firstMeta(id),
      entryText: const EntryText(plainText: 'Water the tomatoes'),
    ),
    [_delete],
    null,
  ),
  (
    'task documents',
    (id) => TaskDocumentEntry(
      meta: _firstMeta(id),
      data: TaskDocumentData(
        title: 'Rollout plan',
        current: TaskDocumentVersionRef(
          id: 'version-1',
          number: 1,
          createdAt: RealisticHistory.epoch,
        ),
      ),
    ),
    [
      // `TaskDocumentRepository.writeVersion` points the document at the
      // version it wrote over the one it showed.
      (id, held, now, metadata, history) async {
        if (held is! TaskDocumentEntry || held.isDeleted) return null;
        return held.copyWith(
          meta: await metadata.updateMetadata(held.meta),
          data: held.data.copyWith(
            current: TaskDocumentVersionRef(
              id: history.label(),
              number: (held.data.current?.number ?? 0) + 1,
              createdAt: now,
            ),
          ),
        );
      },
      // `TaskDocumentRepository.rename`.
      (id, held, now, metadata, history) async {
        if (held is! TaskDocumentEntry || held.isDeleted) return null;
        return held.copyWith(
          meta: await metadata.updateMetadata(held.meta),
          data: held.data.copyWith(title: history.label()),
        );
      },
      _delete,
    ],
    null,
  ),
  (
    'task document version rows',
    // One chat write applied on several devices: each derives the same id.
    (id) => null,
    [
      // `TaskDocumentRepository.writeVersion` writes a copy only where none
      // is stored, deleted or not.
      (id, held, now, metadata, history) async {
        if (held != null) return null;
        return TaskDocumentVersionEntry(
          meta: await metadata.createMetadata(id: id),
          data: const TaskDocumentVersionData(
            documentId: 'task-document',
            number: 2,
            markdown: '# Rollout\n\nShip to the beta group first.',
            author: TaskDocumentAuthor.agent,
            baseVersionId: 'version-1',
          ),
        );
      },
      // The document was deleted with every version.
      _delete,
    ],
    null,
  ),
  (
    'pull requests',
    (id) => prEntry(clock: const {'A': 1}, snapshot: prSnapshot(), id: id),
    [
      // `PullRequestRepository.persistObservation` stores a newer fetch.
      (id, held, now, metadata, history) async {
        if (held is! PullRequestEntry) return null;
        final current = held.data.snapshot!;
        final observation = current.copyWith(
          observedAt: now,
          title: history.label(),
          headSha: history.label(),
          // A merged pull request stays merged.
          status: current.status == PullRequestStatus.merged
              ? PullRequestStatus.merged
              : PullRequestStatus.values[history.rnd.nextInt(3)],
        );
        if (!shouldWritePullRequestObservation(held, observation)) return null;
        return held.copyWith(
          meta: await metadata.updateMetadata(held.meta),
          data: held.data.copyWith(snapshot: observation),
        );
      },
      // The user unlinks it.
      _delete,
    ],
    null,
  ),
];

Metadata _firstMeta(String id) => Metadata(
  id: id,
  createdAt: RealisticHistory.epoch,
  updatedAt: RealisticHistory.epoch,
  dateFrom: RealisticHistory.epoch,
  dateTo: RealisticHistory.epoch,
  vectorClock: const VectorClock({'A': 1}),
);

/// A host's [VectorClockService]: its next host-global counter on top of
/// the previous clock.
class _HostClock extends Fake implements VectorClockService {
  new(this.history, this.host);

  final RealisticHistory<JournalEntity> history;
  final String host;

  @override
  Future<VectorClock> getNextVectorClock({
    VectorClock? previous,
    VcPayloadRef? payload,
  }) async => history.nextClock(host, previous);
}
