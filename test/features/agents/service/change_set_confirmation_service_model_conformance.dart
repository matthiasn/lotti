part of 'change_set_confirmation_service_test.dart';

// Model conformance: the real confirmation service, driven through generated
// interleavings, must keep the invariants `specs/tla/ChangeSetConfirm.tla`
// model-checks. TLC proves the design; these traces check that the Dart code
// behaves like it. Confirms run concurrently over one stored change set, with
// transactions serialized as Drift serializes them, and a crash is a fresh
// service over the same store.

enum _ConfirmOp {
  start,
  reject,
  dispatchOk,
  dispatchOkHookThrows,
  dispatchFails,
  crash,
}

class _ConfirmStep {
  const new(this.op, this.arg);

  factory decode(int code) => _ConfirmStep(
    _ConfirmOp.values[code % _ConfirmOp.values.length],
    code ~/ _ConfirmOp.values.length,
  );

  final _ConfirmOp op;

  /// Picks among the dispatches in flight, modulo how many there are.
  final int arg;

  @override
  String toString() => '${op.name}($arg)';
}

extension _AnyConfirmTrace on glados.Any {
  glados.Generator<List<_ConfirmStep>> get confirmTrace => glados.ListAnys(this)
      .listWithLengthInRange(
        1,
        14,
        glados.IntAnys(this).intInRange(0, _ConfirmOp.values.length * 3),
      )
      .map((codes) => [for (final code in codes) _ConfirmStep.decode(code)]);
}

/// One stored single-item change set, and every process that confirms it.
class _ConfirmBench {
  new() {
    when(() => repository.getEntity(any())).thenAnswer((_) async => stored);
    when(() => syncService.repository).thenReturn(repository);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first;
      if (entity is ChangeSetEntity) stored = entity;
    });
    syncService.transactionDelegate = driftLikeTransactions(
      save: () => stored,
      restore: (snapshot) => stored = snapshot,
    );
    when(
      () => logger.log(any(), any(), subDomain: any(named: 'subDomain')),
    ).thenReturn(null);
    when(
      () => logger.error(
        any(),
        any(),
        message: any(named: 'message'),
        subDomain: any(named: 'subDomain'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    boot();
  }

  final syncService = MockAgentSyncService();
  final repository = MockAgentRepository();
  final logger = MockDomainLogger();

  ChangeSetEntity stored = makeTestChangeSet(
    items: const [
      ChangeItem(
        toolName: 'update_task_estimate',
        args: {'minutes': 30},
        humanSummary: 'Set estimate to 30 minutes',
      ),
    ],
  );

  late ChangeSetConfirmationService service;

  /// Dispatches waiting for the trace to decide their outcome.
  final inFlight = <Completer<ToolExecutionResult>>[];

  /// Confirms of the current process that have not returned yet.
  int running = 0;

  /// Ghost: how many times the change took effect.
  int applied = 0;
  bool crashed = false;
  bool hookThrows = false;

  void boot() {
    inFlight.clear();
    running = 0;
    service = ChangeSetConfirmationService(
      syncService: syncService,
      toolDispatcher: (_, _, _) {
        final dispatch = Completer<ToolExecutionResult>();
        inFlight.add(dispatch);
        return dispatch.future;
      },
      labelsRepository: MockLabelsRepository(),
      domainLogger: logger,
      onConfirmedDecision:
          ({required changeSet, required item, required decision}) async {
            if (hookThrows) throw StateError('hook failed');
          },
    );
  }

  Future<void> run(_ConfirmStep step) async {
    if (step.op == _ConfirmOp.start) {
      // A tap on "confirm" with whatever the UI last showed. Not pumped:
      // consecutive taps overlap, like a double tap or a "confirm all"
      // racing a single confirm.
      final process = service;
      running++;
      unawaited(
        process.confirmItem(stored, 0).whenComplete(() {
          if (identical(process, service)) running--;
        }),
      );
      return;
    }
    if (step.op == _ConfirmOp.reject) {
      // A swipe-reject racing the confirms, unpumped like them.
      final process = service;
      running++;
      unawaited(
        process.rejectItem(stored, 0).whenComplete(() {
          if (identical(process, service)) running--;
        }),
      );
      return;
    }
    // Let every confirm started so far reach its dispatch, or give up.
    await pumpEventQueue();
    switch (step.op) {
      case _ConfirmOp.dispatchOk:
      case _ConfirmOp.dispatchOkHookThrows:
        if (inFlight.isEmpty) return;
        applied++;
        hookThrows = step.op == _ConfirmOp.dispatchOkHookThrows;
        inFlight
            .removeAt(step.arg % inFlight.length)
            .complete(const ToolExecutionResult(success: true, output: 'ok'));
      case _ConfirmOp.dispatchFails:
        if (inFlight.isEmpty) return;
        inFlight
            .removeAt(step.arg % inFlight.length)
            .complete(
              const ToolExecutionResult(success: false, output: 'failed'),
            );
      case _ConfirmOp.crash:
        // Dispatches in flight never return; the store survives.
        crashed = true;
        boot();
      case _ConfirmOp.start:
      case _ConfirmOp.reject:
        break;
    }
    await pumpEventQueue();
    hookThrows = false;
  }

  void checkInvariants(List<_ConfirmStep> trace) {
    final status = stored.items.single.status;
    expect(applied, lessThanOrEqualTo(1), reason: 'AtMostOnceApply: $trace');
    // A pending item has never taken effect: a failure reverts only a
    // dispatch that had none.
    if (status == ChangeItemStatus.pending) {
      expect(applied, 0, reason: 'pending but applied: $trace');
    }
    if (status == ChangeItemStatus.rejected) {
      expect(applied, 0, reason: 'RejectedMeansNotApplied: $trace');
    }
    // ConfirmedMeansApplied, once no confirm is mid-way. A crash between the
    // claim and the dispatch is the documented residual.
    if (!crashed && running == 0 && status == ChangeItemStatus.confirmed) {
      expect(applied, 1, reason: 'ConfirmedMeansApplied: $trace');
    }
  }
}

// Model conformance with `specs/tla/ChangeSetLifecycle.tla`'s Undo (ADR
// 0097): the real confirmation service confirms, reopens and undoes one
// create-style item, and a fake journal stands in for the tool — it creates
// the entity the dispatch's effect key names unless that entity exists, as a
// tombstone included, the way `ChangeEffect.created` reads the journal. An
// Undo removes the entity its confirmation created, in two steps as the
// model's UndoBegin and UndoRevert/UndoReopen: the Undo starts, and its
// revert is held until a later step lets it succeed or refuses it, so a
// confirmation can run in between (`RevertFirst`). After every step, as
// `NoDuplicateEffects` and `ConfirmedIsLive` say: at most one live entity,
// and a settled confirmation has one.

enum _UndoOp {
  confirm,
  dispatchOk,
  dispatchFails,
  undo,
  revertOk,
  revertRefused,
  reopen,
}

class _UndoBench {
  new() {
    when(() => repository.getEntity(any())).thenAnswer((_) async => stored);
    when(() => syncService.repository).thenReturn(repository);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first;
      if (entity is ChangeSetEntity) stored = entity;
    });
    when(
      () => repository.getEntitiesByAgentId(
        any(),
        type: any(named: 'type'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const []);
    syncService.transactionDelegate = driftLikeTransactions(
      save: () => stored,
      restore: (snapshot) => stored = snapshot,
    );
    service = ChangeSetConfirmationService(
      syncService: syncService,
      toolDispatcher: (_, args, _) {
        final dispatch = (
          key: args[ChangeEffect.keyArg] as String,
          result: Completer<ToolExecutionResult>(),
        );
        inFlight.add(dispatch);
        return dispatch.result.future;
      },
      labelsRepository: MockLabelsRepository(),
    );
  }

  final syncService = MockAgentSyncService();
  final repository = MockAgentRepository();
  late final ChangeSetConfirmationService service;

  ChangeSetEntity stored = makeTestChangeSet(
    items: const [
      ChangeItem(
        toolName: 'create_task',
        args: {'title': 'Draft the rollout plan'},
        humanSummary: 'Create task: Draft the rollout plan',
      ),
    ],
  );

  final inFlight = <({String key, Completer<ToolExecutionResult> result})>[];
  int running = 0;

  /// The fake journal: every entity id ever written, and the deleted ones.
  final written = <String>{};
  final deleted = <String>{};

  /// What the last successful confirmation created — the Undo's memo.
  String? memo;

  /// The held revert of the Undo in progress: completed with its outcome.
  Completer<bool>? reverting;

  /// Undos started and not yet returned.
  int undoing = 0;

  Set<String> get live => written.difference(deleted);

  Future<void> run(_UndoOp op, int arg) async {
    switch (op) {
      case _UndoOp.confirm:
        running++;
        unawaited(service.confirmItem(stored, 0).whenComplete(() => running--));
      case _UndoOp.dispatchOk:
        await pumpEventQueue();
        if (inFlight.isEmpty) return;
        final dispatch = inFlight.removeAt(arg % inFlight.length);
        // An entity under this id, deleted or not, is the effect applied.
        written.add(dispatch.key);
        memo = dispatch.key;
        dispatch.result.complete(
          ToolExecutionResult(
            success: true,
            output: 'ok',
            mutatedEntityId: dispatch.key,
          ),
        );
      case _UndoOp.dispatchFails:
        await pumpEventQueue();
        if (inFlight.isEmpty) return;
        inFlight
            .removeAt(arg % inFlight.length)
            .result
            .complete(
              const ToolExecutionResult(success: false, output: 'failed'),
            );
      case _UndoOp.undo:
        await pumpEventQueue();
        final created = memo;
        if (created == null || reverting != null) return;
        final outcome = reverting = Completer<bool>();
        undoing++;
        unawaited(
          service
              .reopenItem(
                stored,
                0,
                revert: () async {
                  final reverted = await outcome.future;
                  if (reverted) deleted.add(created);
                  return reverted;
                },
                // The Undo names the decision whose entity it deletes.
                effectKey: created,
              )
              .then((reopened) {
                if (reopened && memo == created) memo = null;
              })
              .whenComplete(() {
                undoing--;
                // Refused before its revert ran: nothing is held any more.
                if (identical(reverting, outcome)) reverting = null;
              }),
        );
      case _UndoOp.revertOk || _UndoOp.revertRefused:
        await pumpEventQueue();
        final outcome = reverting;
        if (outcome == null) return;
        reverting = null;
        outcome.complete(op == _UndoOp.revertOk);
      case _UndoOp.reopen:
        // Reopened without taking the effect back: it stands.
        await pumpEventQueue();
        await service.reopenItem(stored, 0);
    }
    await pumpEventQueue();
  }

  void checkInvariants(List<(_UndoOp, int)> trace) {
    expect(
      live.length,
      lessThanOrEqualTo(1),
      reason: 'NoDuplicateEffects: $trace',
    );
    if (running == 0 &&
        inFlight.isEmpty &&
        undoing == 0 &&
        stored.items.single.status == ChangeItemStatus.confirmed) {
      expect(live, isNotEmpty, reason: 'ConfirmedIsLive: $trace');
    }
  }
}

extension _AnyUndoTrace on glados.Any {
  glados.Generator<List<(_UndoOp, int)>> get undoTrace =>
      glados.ListAnys(this)
          .listWithLengthInRange(
            1,
            16,
            glados.IntAnys(this).intInRange(0, _UndoOp.values.length * 2),
          )
          .map(
            (codes) => [
              for (final code in codes)
                (
                  _UndoOp.values[code % _UndoOp.values.length],
                  code ~/ _UndoOp.values.length,
                ),
            ],
          );
}

void _registerModelConformance() {
  group('model conformance with specs/tla/ChangeSetLifecycle.tla Undo', () {
    Future<_UndoBench> replay(List<(_UndoOp, int)> trace) async {
      final bench = _UndoBench();
      await withClock(Clock.fixed(DateTime(2024, 6, 15, 12)), () async {
        for (final (op, arg) in trace) {
          await bench.run(op, arg);
          bench.checkInvariants(trace);
        }
      });
      return bench;
    }

    test(
      'a confirmation undone and confirmed again creates the entity anew',
      () async {
        final bench = await replay(const [
          (_UndoOp.confirm, 0),
          (_UndoOp.dispatchOk, 0),
          (_UndoOp.undo, 0),
          (_UndoOp.revertOk, 0),
          (_UndoOp.confirm, 0),
          (_UndoOp.dispatchOk, 0),
        ]);
        expect(bench.stored.items.single.status, ChangeItemStatus.confirmed);
        expect(bench.written, hasLength(2));
        expect(bench.live, hasLength(1));
      },
    );

    // The RevertFirst counterexample: as first written, the Undo reopened
    // the item under its new key before the revert ran; the confirmation in
    // between created a second entity, and the refused revert could no
    // longer put the item back — two live entities for good.
    test(
      'a confirmation while an Undo reverts creates nothing, and a refused '
      'revert leaves the item confirmed under its key (RevertFirst)',
      () async {
        final bench = await replay(const [
          (_UndoOp.confirm, 0),
          (_UndoOp.dispatchOk, 0),
          (_UndoOp.undo, 0),
          (_UndoOp.confirm, 0),
          (_UndoOp.dispatchOk, 0),
          (_UndoOp.revertRefused, 0),
        ]);
        final item = bench.stored.items.single;
        expect(item.status, ChangeItemStatus.confirmed);
        expect(item.effectKeyIn(bench.stored.id, 0), bench.memo);
        expect(bench.written, hasLength(1));
        expect(bench.live, hasLength(1));
        expect(bench.undoing, 0);
      },
    );

    glados.Glados(
      glados.any.undoTrace,
      glados.ExploreConfig(numRuns: 150),
    ).test(
      'generated confirms, undos — their reverts held, then let through or '
      'refused — and reopens keep NoDuplicateEffects and ConfirmedIsLive',
      (trace) async {
        final bench = _UndoBench();
        await withClock(Clock.fixed(DateTime(2024, 6, 15, 12)), () async {
          try {
            for (final (op, arg) in trace) {
              await bench.run(op, arg);
              bench.checkInvariants(trace);
            }
          } finally {
            await bench.run(_UndoOp.revertRefused, 0);
            for (var i = 0; i < 8 && bench.inFlight.isNotEmpty; i++) {
              await bench.run(_UndoOp.dispatchFails, 0);
            }
          }
          expect(bench.running, 0, reason: 'a confirm never returned: $trace');
          expect(bench.undoing, 0, reason: 'an Undo never returned: $trace');
          bench.checkInvariants(trace);
        });
      },
      tags: 'glados',
    );
  });

  group('model conformance with specs/tla/ChangeSetConfirm.tla', () {
    glados.Glados(
      glados.any.confirmTrace,
      glados.ExploreConfig(numRuns: 150),
    ).test(
      'generated interleavings keep AtMostOnceApply, RejectedMeansNotApplied '
      'and ConfirmedMeansApplied',
      (trace) async {
        final bench = _ConfirmBench();
        await withClock(Clock.fixed(DateTime(2024, 6, 15, 12)), () async {
          try {
            for (final step in trace) {
              await bench.run(step);
              bench.checkInvariants(trace);
            }
          } finally {
            // Settle whatever is still racing — also after a failure, so no
            // confirm of this input leaks into the next one.
            for (var i = 0; i < 8 && bench.running > 0; i++) {
              await bench.run(const _ConfirmStep(_ConfirmOp.dispatchFails, 0));
            }
          }
          expect(bench.running, 0, reason: 'a confirm never returned: $trace');
          bench.checkInvariants(trace);
        });
      },
      tags: 'glados',
    );
  });
}
