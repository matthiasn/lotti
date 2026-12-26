part of 'database_entity_ops_test.dart';

// Model conformance with specs/tla/JournalReplication.tla: one journal entry
// on three devices, each a real in-memory JournalDb, written by the
// product's writers -- an edit or a deletion of the entry the live read
// returns, an edit of an entry a screen read earlier, a restore of a deleted
// entry, the user's resolution of any of the open conflicts at once (the real
// resolveToVersion, refused by the real ConflictVersions.settlesUnshown) and
// the real purge of deleted entries -- and exchanged in generated orders
// through the real write decision, JournalDb.updateJournalEntity. Deliveries repeat, arrive late or
// are lost and recovered from the writer's stored row, as the backfill
// responder serves it. Every version carries the ghost history the model's
// properties are written in; after every step the trace checks
// NoLostSuccessor, NothingDropped and ConflictNotStale, after a resolution
// OnlyShownSettled, and once everything has arrived, Converged.

enum _ReplicaOp {
  edit,
  delete,
  snapshot,
  staleEdit,
  restore,
  resolve,
  purge,
  deliver,
  lose,
  backfill,
}

class _ReplicaStep {
  const new(this.op, this.device, this.arg);

  factory decode(int code) => _ReplicaStep(
    _ReplicaOp.values[code % _ReplicaOp.values.length],
    (code ~/ _ReplicaOp.values.length) % 3,
    code ~/ (_ReplicaOp.values.length * 3),
  );

  final _ReplicaOp op;
  final int device;

  /// Picks the delivery, the lost version to recover, or the versions shown
  /// and the one kept.
  final int arg;

  @override
  String toString() => '${op.name}(d$device, $arg)';
}

extension _AnyReplicaTrace on glados.Any {
  glados.Generator<List<_ReplicaStep>> get replicaTrace =>
      glados.ListAnys(this)
          .listWithLengthInRange(
            1,
            18,
            glados.IntAnys(
              this,
            ).intInRange(0, _ReplicaOp.values.length * 3 * 8),
          )
          .map(
            (codes) => [for (final code in codes) _ReplicaStep.decode(code)],
          );
}

/// Local writes per trace, as the model bounds them (`MaxWrites`), plus two:
/// traces are shorter than the model's exhaustive search.
const _maxReplicaWrites = 5;

const _replicaEntryId = 'replicated';

/// A version as the model sees it: its content, which names the write that
/// made it, and its clock. A deletion is named by its clock alone, since a
/// purge's tombstone of it has no content, and a tombstone applied over a
/// stored copy keeps that copy's (ADR 0095); every write has its own clock.
String _keyOf(JournalEntity v) => v.meta.deletedAt != null
    ? 'deleted|${v.meta.vectorClock?.vclock}'
    : '${v.entryText?.plainText}|${v.meta.vectorClock?.vclock}';

/// [a] is covered by [b], component-wise.
bool _clockLeq(VectorClock? a, VectorClock? b) {
  if (a == null || b == null) return false;
  return a.vclock.entries.every((e) => (b.vclock[e.key] ?? 0) >= e.value);
}

class _ReplicaBench {
  new(this.dbs);

  final List<JournalDb> dbs;
  static const hosts = ['hA', 'hB', 'hC'];

  /// Ghost histories, clocks and deletions, by version key.
  final _hist = <String, Set<int>>{};
  final _clockOf = <String, VectorClock?>{};
  final _deleted = <String, bool>{};

  /// Every version sent, in order, with its writer.
  final _sent = <({int from, JournalEntity version})>[];

  /// Per device: sent versions it received, directly or by backfill.
  final _received = [<int>{}, <int>{}, <int>{}];
  final _lost = [<int>{}, <int>{}, <int>{}];

  /// Per device: keys of the versions received or written there.
  final _seen = [<String>{}, <String>{}, <String>{}];
  final _snapshots = <JournalEntity?>[null, null, null];
  final _counters = [0, 0, 0];
  var _writes = 0;

  /// Resolutions refused because they would settle a version not shown.
  int refused = 0;
  var _serial = 0;

  Future<void> setUp() async {
    final first = JournalEntity.journalEntry(
      meta: Metadata(
        id: _replicaEntryId,
        createdAt: testDate,
        updatedAt: testDate,
        dateFrom: testDate,
        dateTo: testDate,
        vectorClock: const VectorClock({'h0': 1}),
      ),
      entryText: const EntryText(plainText: 'v0'),
    );
    _register(first, {0});
    for (var d = 0; d < dbs.length; d++) {
      await clearAllTables(dbs[d]);
      await dbs[d].updateJournalEntity(first);
      _seen[d].add(_keyOf(first));
    }
  }

  void _register(JournalEntity v, Set<int> history) {
    final key = _keyOf(v);
    _hist[key] = history;
    _clockOf[key] = v.meta.vectorClock;
    _deleted[key] = v.meta.deletedAt != null;
  }

  Set<int> _histOf(JournalEntity v) => _hist[_keyOf(v)]!;

  Future<JournalEntity> _stored(int d) async =>
      (await dbs[d].journalEntityByIdIncludingDeleted(_replicaEntryId))!;

  /// Device [d]'s open conflicts: every concurrent version it holds, one
  /// row each (ADR 0092), oldest first.
  Future<List<JournalEntity>> _openConflicts(int d) async => [
    for (final conflict in (await dbs[d].conflictsForEntry(
      _replicaEntryId,
    )).reversed)
      if (conflict.status == ConflictStatus.unresolved.index)
        JournalEntity.fromJson(
          jsonDecode(conflict.serialized) as Map<String, dynamic>,
        ),
  ];

  /// A new version device [d] writes on [base]: its clock plus the device's
  /// next counter (MetadataService.updateMetadata), named by a fresh id.
  JournalEntity _versionOn(int d, JournalEntity base, {bool? deleted}) {
    final clock = VectorClock({
      ...?base.meta.vectorClock?.vclock,
      hosts[d]: ++_counters[d],
    });
    final id = ++_serial;
    return base.copyWith(
      meta: base.meta.copyWith(
        vectorClock: clock,
        deletedAt: (deleted ?? base.meta.deletedAt != null)
            ? testDate.add(Duration(minutes: id))
            : null,
      ),
      entryText: EntryText(plainText: 'v$id'),
    );
  }

  /// Device [d] writes [version], built over [bases], through the write
  /// decision; an applied version is sent. Its history: its bases', plus
  /// every version the device knows whose clock it covers (on one device the
  /// last save supersedes an earlier one, as the model's `Covered` says).
  Future<void> _write(
    int d,
    JournalEntity version,
    List<JournalEntity> bases,
  ) async {
    _writes++;
    final clock = version.meta.vectorClock;
    _register(version, {
      for (final b in bases) ..._histOf(b),
      for (final key in _seen[d])
        if (_clockLeq(_clockOf[key], clock)) ..._hist[key]!,
      _serial,
    });
    final result = await _decide(d, version);
    _seen[d].add(_keyOf(version));
    if (result.applied) {
      _sent.add((from: d, version: await _stored(d)));
    }
  }

  /// JournalDb.updateJournalEntity on device [d], keeping the ghost of a
  /// merged deletion.
  Future<JournalUpdateResult> _decide(int d, JournalEntity incoming) async {
    final before = await _stored(d);
    final result = await dbs[d].updateJournalEntity(incoming);
    final after = await _stored(d);
    if (!_hist.containsKey(_keyOf(after))) {
      // Two deletions merged: the winner's fields under the joined clock.
      _register(after, {..._histOf(before), ..._histOf(incoming)});
    }
    return result;
  }

  Future<void> _receive(int d, JournalEntity version) async {
    await _decide(d, version);
    _seen[d].add(_keyOf(version));
  }

  List<int> _pendingFor(int d) => [
    for (var i = 0; i < _sent.length; i++)
      if (_sent[i].from != d && !_lost[d].contains(i)) i,
  ];

  Future<void> run(_ReplicaStep step) async {
    final d = step.device;
    final writesLeft = _writes < _maxReplicaWrites;
    switch (step.op) {
      case _ReplicaOp.edit || _ReplicaOp.delete:
        final live = await dbs[d].journalEntityById(_replicaEntryId);
        if (!writesLeft || live == null) return;
        await _write(
          d,
          _versionOn(d, live, deleted: step.op == _ReplicaOp.delete),
          [live],
        );
      case _ReplicaOp.snapshot:
        _snapshots[d] = await dbs[d].journalEntityById(_replicaEntryId);
      case _ReplicaOp.staleEdit:
        final snapshot = _snapshots[d];
        if (!writesLeft || snapshot == null) return;
        await _write(
          d,
          _versionOn(d, snapshot, deleted: step.arg.isOdd),
          [snapshot],
        );
      case _ReplicaOp.restore:
        final stored = await _stored(d);
        // A purged entry is no longer what it was, so the dispatcher creates
        // one under the id instead; the model leaves that out too.
        if (!writesLeft ||
            stored.meta.deletedAt == null ||
            stored.isPurgedTombstone) {
          return;
        }
        await _write(d, _versionOn(d, stored, deleted: false), [stored]);
      case _ReplicaOp.resolve:
        final open = await _openConflicts(d);
        if (!writesLeft || open.isEmpty) return;
        // The page shows any of the open versions: the others came in since.
        final shown = 1 + step.arg % ((1 << open.length) - 1);
        final versions = ConflictVersions(
          stored: await _stored(d),
          open: [
            for (final (i, version) in open.indexed)
              if (shown & (1 << i) != 0) version,
          ],
        );
        if (versions.settlesUnshown(open, ownHost: hosts[d])) {
          refused++;
          return;
        }
        final chosen = resolveToVersion(
          versions.all,
          step.arg % versions.all.length,
        );
        await _write(d, _versionOn(d, chosen), versions.all);
        final left = {for (final v in await _openConflicts(d)) _keyOf(v)};
        expect(
          left,
          {
            for (final version in open)
              if (!versions.all.contains(version)) _keyOf(version),
          },
          reason: 'OnlyShownSettled on ${hosts[d]}: $step',
        );
      case _ReplicaOp.purge:
        // JournalDb.purgeDeleted: the deletion stays, as its tombstone.
        await dbs[d].purgeDeleted(backup: false).drain<void>();
      case _ReplicaOp.deliver:
        final pending = _pendingFor(d);
        if (pending.isEmpty) return;
        final index = pending[step.arg % pending.length];
        _received[d].add(index);
        await _receive(d, _sent[index].version);
      case _ReplicaOp.lose:
        final pending = [
          for (final i in _pendingFor(d))
            if (!_received[d].contains(i)) i,
        ];
        if (pending.isEmpty) return;
        _lost[d].add(pending[step.arg % pending.length]);
      case _ReplicaOp.backfill:
        if (_lost[d].isEmpty) return;
        await _backfill(d, _lost[d].elementAt(step.arg % _lost[d].length));
    }
  }

  /// The writer of the lost version answers with its stored row, deletion
  /// included, when that still carries the requested counter.
  Future<void> _backfill(int d, int index) async {
    _lost[d].remove(index);
    _received[d].add(index);
    final lost = _sent[index];
    final host = hosts[lost.from];
    final answer = await _stored(lost.from);
    final counter = answer.meta.vectorClock?.vclock[host] ?? 0;
    if (counter < lost.version.meta.vectorClock!.vclock[host]!) return;
    await _receive(d, answer);
  }

  /// Every version reaches every device: the lost ones by backfill, the
  /// rest directly.
  Future<void> settle() async {
    for (var d = 0; d < dbs.length; d++) {
      for (final index in _lost[d].toList()) {
        await _backfill(d, index);
      }
      for (final index in _pendingFor(d)) {
        if (_received[d].add(index)) {
          await _receive(d, _sent[index].version);
        }
      }
    }
  }

  /// [v] keeps the version [key]: it follows it, or both delete the entry.
  bool _keeps(JournalEntity v, String key) =>
      _histOf(v).containsAll(_hist[key]!) ||
      (v.meta.deletedAt != null && _deleted[key]!);

  static bool _replaced(Set<int> v, Set<int> m) =>
      v.length < m.length && m.containsAll(v);

  Future<void> checkStep(Object trace) async {
    for (var d = 0; d < dbs.length; d++) {
      final row = await _stored(d);
      final open = await _openConflicts(d);
      final host = hosts[d];
      for (final key in _seen[d]) {
        expect(
          _replaced(_histOf(row), _hist[key]!),
          isFalse,
          reason: 'NoLostSuccessor on $host ($key): $trace',
        );
        expect(
          _keeps(row, key) || open.any((c) => _keeps(c, key)),
          isTrue,
          reason: 'NothingDropped on $host ($key): $trace',
        );
        for (final conflict in open) {
          expect(
            _replaced(_histOf(conflict), _hist[key]!),
            isFalse,
            reason: 'ConflictNotStale on $host ($key): $trace',
          );
        }
      }
      for (final conflict in open) {
        expect(
          _histOf(row).containsAll(_histOf(conflict)),
          isFalse,
          reason: 'ConflictNotStale on $host: $trace',
        );
      }
    }
  }

  Future<void> checkConverged(Object trace) async {
    final rows = [for (var d = 0; d < dbs.length; d++) await _stored(d)];
    final open = [for (var d = 0; d < dbs.length; d++) await _openConflicts(d)];
    final same = rows.every((r) => _keyOf(r) == _keyOf(rows.first));
    final allDeleted = rows.every((r) => r.meta.deletedAt != null);
    expect(
      same || allDeleted || open.any((c) => c.isNotEmpty),
      isTrue,
      reason: 'Converged: $trace',
    );
  }
}

void registerJournalReplicationConformance(List<JournalDb> Function() dbs) {
  Future<_ReplicaBench> replay(List<_ReplicaStep> trace) async {
    final bench = _ReplicaBench(dbs());
    await bench.setUp();
    for (final step in trace) {
      await bench.run(step);
      await bench.checkStep(trace);
    }
    return bench;
  }

  // Everyone edits the entry, and the first device receives both others.
  const forked = [
    _ReplicaStep(_ReplicaOp.edit, 0, 0),
    _ReplicaStep(_ReplicaOp.edit, 1, 0),
    _ReplicaStep(_ReplicaOp.edit, 2, 0),
    _ReplicaStep(_ReplicaOp.deliver, 0, 0),
    _ReplicaStep(_ReplicaOp.deliver, 0, 1),
  ];

  test('one resolution settles every version shown, on every device '
      '(specs/tla/JournalReplication.tla)', () async {
    final bench = await replay(const [
      ...forked,
      // Bits 0 and 1: both open versions are shown.
      _ReplicaStep(_ReplicaOp.resolve, 0, 2),
    ]);
    await bench.settle();
    await bench.checkConverged(forked);

    final rows = [for (var d = 0; d < 3; d++) await bench._stored(d)];
    expect(rows.map(_keyOf).toSet(), hasLength(1));
    for (var d = 0; d < 3; d++) {
      expect(await bench._openConflicts(d), isEmpty);
    }
  });

  test('a version that came in while the user decided stays open, and is '
      'decided next', () async {
    final bench = await replay(const [
      ...forked,
      _ReplicaStep(_ReplicaOp.resolve, 0, 0),
    ]);
    expect(bench.refused, 0);
    expect(await bench._openConflicts(0), hasLength(1));

    await bench.run(const _ReplicaStep(_ReplicaOp.resolve, 0, 0));
    expect(await bench._openConflicts(0), isEmpty);
  });

  // The trace the model finds with RefuseUnshown off. A save of an editor
  // that held the entry as it was before, (hB: 2), is refused and kept as a
  // conflict; then the newer save of the other device arrives. A resolution
  // over that one alone, under (hA: 2, hB: 3), includes the first too.
  test('a resolution that would settle a version the page did not show is '
      'refused (RefuseUnshown)', () async {
    final bench = await replay(const [
      _ReplicaStep(_ReplicaOp.snapshot, 1, 0),
      _ReplicaStep(_ReplicaOp.edit, 0, 0),
      _ReplicaStep(_ReplicaOp.deliver, 1, 0),
      _ReplicaStep(_ReplicaOp.edit, 1, 0),
      _ReplicaStep(_ReplicaOp.staleEdit, 1, 0),
      _ReplicaStep(_ReplicaOp.edit, 0, 0),
      _ReplicaStep(_ReplicaOp.deliver, 1, 1),
    ]);
    final open = await bench._openConflicts(1);
    expect(open, hasLength(2));
    // Bit 1: only the version that arrived last is shown.
    await bench.run(const _ReplicaStep(_ReplicaOp.resolve, 1, 1));
    expect(bench.refused, 1);
    expect(await bench._openConflicts(1), hasLength(2));

    await bench.run(const _ReplicaStep(_ReplicaOp.resolve, 1, 2));
    expect(await bench._openConflicts(1), isEmpty);
  });

  glados.Glados(
    glados.any.replicaTrace,
    glados.ExploreConfig(numRuns: 400),
  ).test(
    'a journal entry edited, deleted, restored, resolved and purged on three '
    'devices '
    'never diverges silently, and nothing received is dropped without a '
    'conflict (specs/tla/JournalReplication.tla)',
    (trace) async {
      final bench = await replay(trace);
      await bench.settle();
      await bench.checkStep(trace);
      await bench.checkConverged(trace);
    },
    // Four hundred traces: fewer miss the late copy that regresses an open
    // conflict (KeepNewerConflict).
    timeout: const Timeout(Duration(minutes: 3)),
    tags: 'glados',
  );
}
