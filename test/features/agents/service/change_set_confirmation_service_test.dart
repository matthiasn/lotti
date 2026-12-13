import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/service/change_dispatch_intents.dart';
import 'package:lotti/features/agents/service/change_set_confirmation_service.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../test_utils.dart';

part 'change_set_confirmation_service_lifecycle_conformance.dart';
part 'change_set_confirmation_service_model_conformance.dart';

enum _GeneratedCascadeItemKind { matchingMigration, otherMigration, otherTool }

class _GeneratedCascadeSibling {
  const new({
    required this.kind,
    required this.status,
    required this.seed,
  });

  final _GeneratedCascadeItemKind kind;
  final ChangeItemStatus status;
  final int seed;

  bool get shouldCascade =>
      kind == _GeneratedCascadeItemKind.matchingMigration &&
      status == ChangeItemStatus.pending;

  ChangeItem item(String placeholderId) {
    return switch (kind) {
      _GeneratedCascadeItemKind.matchingMigration => ChangeItem(
        toolName: TaskAgentToolNames.migrateChecklistItem,
        args: {
          'id': 'item-$seed',
          'title': 'Generated item $seed',
          'targetTaskId': placeholderId,
        },
        humanSummary: 'Migrate generated item $seed',
        status: status,
      ),
      _GeneratedCascadeItemKind.otherMigration => ChangeItem(
        toolName: TaskAgentToolNames.migrateChecklistItem,
        args: {
          'id': 'item-$seed',
          'title': 'Generated item $seed',
          'targetTaskId': 'other-placeholder-$seed',
        },
        humanSummary: 'Migrate generated item $seed elsewhere',
        status: status,
      ),
      _GeneratedCascadeItemKind.otherTool => ChangeItem(
        toolName: TaskAgentToolNames.updateTaskEstimate,
        args: {'minutes': 15 + seed % 240},
        humanSummary: 'Set estimate for generated item $seed',
        status: status,
      ),
    };
  }

  ChangeItemStatus expectedStatus({required bool createRejected}) {
    if (createRejected && shouldCascade) {
      return ChangeItemStatus.rejected;
    }
    return status;
  }

  @override
  String toString() {
    return '_GeneratedCascadeSibling('
        'kind: $kind, status: $status, seed: $seed)';
  }
}

class _GeneratedCascadeScenario {
  const new({
    required this.createStatus,
    required this.siblings,
  });

  static const placeholderId = 'generated-placeholder';

  final ChangeItemStatus createStatus;
  final List<_GeneratedCascadeSibling> siblings;

  bool get shouldApply => createStatus == ChangeItemStatus.pending;

  List<ChangeItem> get items => [
    ChangeItem(
      toolName: TaskAgentToolNames.createFollowUpTask,
      args: const {
        'title': 'Generated split task',
        '_placeholderTaskId': placeholderId,
      },
      humanSummary: 'Create generated split task',
      status: createStatus,
    ),
    for (final sibling in siblings) sibling.item(placeholderId),
  ];

  List<ChangeItemStatus> get expectedStatuses {
    if (!shouldApply) {
      return items.map((item) => item.status).toList(growable: false);
    }
    return [
      ChangeItemStatus.rejected,
      for (final sibling in siblings)
        sibling.expectedStatus(createRejected: true),
    ];
  }

  int get expectedDecisionCount {
    if (!shouldApply) return 0;
    return 1 + siblings.where((sibling) => sibling.shouldCascade).length;
  }

  ChangeSetStatus? get expectedSetStatus {
    if (!shouldApply) return null;
    final statuses = expectedStatuses;
    final anyResolved = statuses.any(
      (status) => status != ChangeItemStatus.pending,
    );
    if (!anyResolved) return ChangeSetStatus.pending;

    final allResolved = statuses.every(
      (status) => status != ChangeItemStatus.pending,
    );
    return allResolved
        ? ChangeSetStatus.resolved
        : ChangeSetStatus.partiallyResolved;
  }

  @override
  String toString() {
    return '_GeneratedCascadeScenario('
        'createStatus: $createStatus, siblings: $siblings)';
  }
}

extension _AnyGeneratedCascadeScenario on glados.Any {
  glados.Generator<ChangeItemStatus> get changeItemStatus =>
      glados.AnyUtils(this).choose(ChangeItemStatus.values);

  glados.Generator<_GeneratedCascadeItemKind> get cascadeItemKind =>
      glados.AnyUtils(this).choose(_GeneratedCascadeItemKind.values);

  glados.Generator<_GeneratedCascadeSibling> get cascadeSibling =>
      glados.CombinableAny(this).combine3(
        cascadeItemKind,
        changeItemStatus,
        glados.IntAnys(this).intInRange(0, 1000),
        (
          _GeneratedCascadeItemKind kind,
          ChangeItemStatus status,
          int seed,
        ) => _GeneratedCascadeSibling(
          kind: kind,
          status: status,
          seed: seed,
        ),
      );

  glados.Generator<_GeneratedCascadeScenario> get cascadeScenario =>
      glados.CombinableAny(this).combine2(
        changeItemStatus,
        glados.ListAnys(
          this,
        ).listWithLengthInRange(0, 7, cascadeSibling),
        (
          ChangeItemStatus createStatus,
          List<_GeneratedCascadeSibling> siblings,
        ) => _GeneratedCascadeScenario(
          createStatus: createStatus,
          siblings: siblings,
        ),
      );
}

const _inTransaction = #driftLikeTransaction;

/// Transactions as Drift runs them: one at a time, a nested call joining the
/// enclosing one, and a throw rolling the store back to what [save] captured
/// when the transaction began.
Future<T> Function<T>(Future<T> Function() action) driftLikeTransactions<S>({
  required S Function() save,
  required void Function(S snapshot) restore,
}) {
  var tail = Future<void>.value();
  return <T>(action) {
    if (Zone.current[_inTransaction] == true) return action();
    final run = tail.then((_) async {
      final before = save();
      try {
        return await runZoned(action, zoneValues: {_inTransaction: true});
      } catch (_) {
        restore(before);
        rethrow;
      }
    });
    tail = run.then<void>((_) {}, onError: (_) {});
    return run;
  };
}

void main() {
  setUpAll(registerAllFallbackValues);

  _registerModelConformance();
  _registerLifecycleConformance();

  late MockAgentSyncService mockSyncService;
  late MockTaskToolDispatcher mockToolDispatcher;
  late MockAgentRepository mockRepository;
  late MockLabelsRepository mockLabelsRepository;
  late MockDomainLogger mockDomainLogger;
  late ChangeSetConfirmationService service;

  final testClock = Clock.fixed(DateTime(2024, 6, 15, 12));

  setUp(() {
    mockSyncService = MockAgentSyncService();
    mockToolDispatcher = MockTaskToolDispatcher();
    mockRepository = MockAgentRepository();
    mockLabelsRepository = MockLabelsRepository();
    mockDomainLogger = MockDomainLogger();

    when(() => mockSyncService.repository).thenReturn(mockRepository);

    // Default stub: getEntity returns null so _updateChangeSetItemStatus
    // falls back to the passed-in changeSet. Override in specific tests
    // when testing the re-read behavior.
    when(() => mockRepository.getEntity(any())).thenAnswer((_) async => null);

    // Canonical happy-path stubs shared by most tests (mocktail last-wins
    // lets individual tests re-stub failure paths).
    when(
      () => mockSyncService.upsertEntity(any()),
    ).thenAnswer((_) async {});

    // Stub DomainLogger methods.
    when(
      () => mockDomainLogger.log(
        any(),
        any(),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenReturn(null);
    when(
      () => mockDomainLogger.error(
        any(),
        any(),
        message: any(named: 'message'),
        subDomain: any(named: 'subDomain'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);

    service = ChangeSetConfirmationService(
      syncService: mockSyncService,
      toolDispatcher: mockToolDispatcher.dispatch,
      labelsRepository: mockLabelsRepository,
      domainLogger: mockDomainLogger,
    );
  });

  ChangeSetEntity makeChangeSetWith({
    List<ChangeItem>? items,
  }) {
    return makeTestChangeSet(
      items:
          items ??
          const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 120},
              humanSummary: 'Set estimate to 2 hours',
            ),
            ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'New Title'},
              humanSummary: 'Set title to "New Title"',
            ),
          ],
    );
  }

  /// Makes the repository behave like storage for [initial]: reads return
  /// the last upserted version of the set, so a test does not depend on how
  /// many times the service re-reads it.
  ChangeSetEntity Function() persistUpsertedChangeSets(
    ChangeSetEntity initial, {
    Error? decisionWriteError,
  }) {
    var stored = initial;
    when(
      () => mockRepository.getEntity(initial.id),
    ).thenAnswer((_) async => stored);
    when(() => mockSyncService.upsertEntity(any())).thenAnswer((
      invocation,
    ) async {
      final entity = invocation.positionalArguments.first;
      if (entity is ChangeDecisionEntity && decisionWriteError != null) {
        throw decisionWriteError;
      }
      if (entity is ChangeSetEntity && entity.id == initial.id) {
        stored = entity;
      }
    });
    mockSyncService.transactionDelegate = driftLikeTransactions(
      save: () => stored,
      restore: (snapshot) => stored = snapshot,
    );
    return () => stored;
  }

  group('ChangeSetConfirmationService', () {
    for (final reject in [false, true]) {
      test('committed ${reject ? 'rejection' : 'confirmation'} survives '
          'an outbox flush failure', () async {
        final db = AgentDatabase(inMemoryDatabase: true);
        addTearDown(db.close);
        final repository = AgentRepository(db);
        final outbox = MockOutboxService();
        final vectorClock = MockVectorClockService();
        when(
          () => vectorClock.getNextVectorClock(
            previous: any(named: 'previous'),
            payload: any(named: 'payload'),
          ),
        ).thenAnswer((_) async => const VectorClock({'test-host': 1}));
        when(() => outbox.enqueueMessage(any())).thenAnswer(
          (_) async => throw StateError('outbox unavailable after commit'),
        );
        when(
          () => mockLabelsRepository.suppressLabelOnTask(
            taskId: any(named: 'taskId'),
            labelId: any(named: 'labelId'),
          ),
        ).thenAnswer((_) async => true);
        final changeSet = makeChangeSetWith(
          items: const [
            ChangeItem(
              toolName: TaskAgentToolNames.assignTaskLabel,
              args: {'id': 'label-1'},
              humanSummary: 'Assign label',
            ),
          ],
        );
        await repository.upsertEntity(changeSet);
        var dispatches = 0;
        final resolved = <ChangeSetEntity>[];
        final realService = ChangeSetConfirmationService(
          syncService: AgentSyncService(
            repository: repository,
            outboxService: outbox,
            vectorClockService: vectorClock,
          ),
          toolDispatcher: (_, _, _) async {
            dispatches++;
            return const ToolExecutionResult(success: true, output: 'applied');
          },
          labelsRepository: mockLabelsRepository,
          domainLogger: mockDomainLogger,
          onChangeSetResolved: (set) async => resolved.add(set),
        );
        await withClock(testClock, () async {
          if (reject) {
            expect(await realService.rejectItem(changeSet, 0), isTrue);
            expect(await realService.rejectItem(changeSet, 0), isFalse);
          } else {
            expect(
              (await realService.confirmItem(changeSet, 0)).success,
              isTrue,
            );
            expect(
              (await realService.confirmItem(changeSet, 0)).success,
              isFalse,
            );
          }
        });
        final stored =
            (await repository.getEntity(changeSet.id))! as ChangeSetEntity;
        expect(
          stored.items.single.status,
          reject ? ChangeItemStatus.rejected : ChangeItemStatus.confirmed,
        );
        expect(dispatches, reject ? 0 : 1);
        expect(resolved.single.status, ChangeSetStatus.resolved);
        if (reject) {
          verify(
            () => mockLabelsRepository.suppressLabelOnTask(
              taskId: changeSet.taskId,
              labelId: 'label-1',
            ),
          ).called(1);
        }
        verify(() => outbox.enqueueMessage(any())).called(2);
      });
    }
    for (final mode in ChecklistApprovalMode.values) {
      test(
        'chat confirmation dispatches trusted ${mode.name} approval',
        () async {
          final receipts = <ChecklistItemProvenance>[];
          var current =
              makeChangeSetWith(
                items: const [
                  ChangeItem(
                    toolName: 'update_checklist_item',
                    args: {'id': 'one', 'isChecked': true},
                    humanSummary: 'Check feeder',
                  ),
                  ChangeItem(
                    toolName: 'update_checklist_item',
                    args: {'id': 'two', 'isChecked': true},
                    humanSummary: 'Check sensor',
                  ),
                ],
              ).copyWith(
                id: 'query-chat:question:actions',
                runKey: 'query-chat:question',
                threadId: 'chat',
              );
          when(
            () => mockRepository.getEntity(current.id),
          ).thenAnswer((_) async => current);
          when(() => mockSyncService.upsertEntity(any())).thenAnswer((
            call,
          ) async {
            final entity = call.positionalArguments.first;
            if (entity is ChangeSetEntity) current = entity;
          });
          service = ChangeSetConfirmationService(
            syncService: mockSyncService,
            labelsRepository: mockLabelsRepository,
            toolDispatcher: mockToolDispatcher.dispatch,
            approvedToolDispatcher: (name, args, taskId, approval) async {
              receipts.add(approval!);
              expect(args.containsKey('approvalHistory'), isFalse);
              return const ToolExecutionResult(
                success: true,
                output: 'Applied',
              );
            },
          );
          await withClock(testClock, () async {
            if (mode == ChecklistApprovalMode.individual) {
              await service.confirmItem(current, 0);
            } else {
              await service.confirmAll(current);
            }
          });
          expect(receipts, isNotEmpty);
          final decisions = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<ChangeDecisionEntity>().toList();
          for (final receipt in receipts) {
            expect(receipt.approvedBy, 'user');
            expect(receipt.approvalHost, 'test-host');
            expect(receipt.approvedAt, testClock.now());
            expect(receipt.approvalMode, mode);
            expect(receipt.originatingMessageId, 'question');
            expect(receipt.conversationId, 'chat');
            expect(receipt.changeSetId, current.id);
            expect(
              decisions.any(
                (d) =>
                    d.id == receipt.decisionId &&
                    d.actor == DecisionActor.user &&
                    d.createdAt == receipt.approvedAt,
              ),
              isTrue,
            );
          }
        },
      );
    }

    group('confirmItem', () {
      test(
        "a migration's failed dispatch reverts it although the follow-up "
        "task's sibling rewrite landed while it ran",
        () async {
          // ChangeSetLifecycle.tla, ClaimResolvesTarget: the follow-up task
          // is applied and its placeholder mapped in memory; the migration
          // is claimed, resolved from that mapping; the sibling rewrite then
          // writes the target into the claimed item — a change of the item,
          // one revision later — and the migration's failure could no
          // longer revert its own claim: confirmed, never applied.
          const placeholder = 'placeholder-task';
          final stored = persistUpsertedChangeSets(
            makeChangeSetWith(
              items: const [
                ChangeItem(
                  toolName: TaskAgentToolNames.createFollowUpTask,
                  args: {
                    'title': 'Follow-up',
                    '_placeholderTaskId': placeholder,
                  },
                  humanSummary: 'Create follow-up task',
                ),
                ChangeItem(
                  toolName: TaskAgentToolNames.migrateChecklistItem,
                  args: {'id': 'item-1', 'targetTaskId': placeholder},
                  humanSummary: 'Move checklist item',
                ),
              ],
            ),
          );
          // The sibling rewrite's transaction — the second, after the
          // follow-up task's claim — starts only once the gate opens: after
          // the migration's claim.
          final inner = mockSyncService.transactionDelegate!;
          final gate = Completer<void>();
          var transactions = 0;
          mockSyncService.transactionDelegate = <T>(action) {
            if (Zone.current[_inTransaction] != true && ++transactions == 2) {
              return gate.future.then((_) => inner<T>(action));
            }
            return inner<T>(action);
          };
          final migration = Completer<ToolExecutionResult>();
          when(
            () => mockToolDispatcher.dispatch(
              TaskAgentToolNames.createFollowUpTask,
              any(),
              any(),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'created',
              mutatedEntityId: 'created-task',
            ),
          );
          when(
            () => mockToolDispatcher.dispatch(
              TaskAgentToolNames.migrateChecklistItem,
              any(),
              any(),
            ),
          ).thenAnswer((_) => migration.future);

          await withClock(testClock, () async {
            final followUp = service.confirmItem(stored(), 0);
            await pumpEventQueue();
            final migrate = service.confirmItem(stored(), 1);
            await pumpEventQueue();
            // Claimed with the target it was resolved to.
            expect(stored().items[1].status, ChangeItemStatus.confirmed);
            expect(stored().items[1].args['targetTaskId'], 'created-task');

            gate.complete();
            await followUp;
            migration.complete(
              const ToolExecutionResult(success: false, output: 'failed'),
            );
            await migrate;
          });

          expect(stored().items[1].status, ChangeItemStatus.pending);
          // And it stays resolved for a retry after a restart.
          expect(stored().items[1].args['targetTaskId'], 'created-task');
        },
      );

      test(
        "dispatches the proposal's base and a consolidated copy's original "
        'key, never what the proposal carried under those names',
        () async {
          final stored = persistUpsertedChangeSets(
            makeChangeSetWith(
              items: const [
                ChangeItem(
                  toolName: TaskAgentToolNames.setTaskTitle,
                  args: {
                    'title': 'New',
                    ChangeEffect.keyArg: 'forged',
                    ChangeEffect.baseArg: {'title': 'Forged'},
                  },
                  humanSummary: 'Rename',
                  effectKey: 'cs-older:2',
                  base: {'title': 'Old'},
                ),
                ChangeItem(
                  toolName: TaskAgentToolNames.createTimeEntry,
                  args: {'summary': 'x', ChangeEffect.baseArg: 'forged'},
                  humanSummary: 'Log time',
                ),
              ],
            ),
          );
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(success: true, output: ''),
          );

          await withClock(testClock, () async {
            await service.confirmItem(stored(), 0);
            await service.confirmItem(stored(), 1);
          });

          final dispatched = verify(
            () => mockToolDispatcher.dispatch(any(), captureAny(), any()),
          ).captured;
          expect(dispatched, [
            {
              'title': 'New',
              ChangeEffect.keyArg: 'cs-older:2',
              ChangeEffect.baseArg: {'title': 'Old'},
            },
            {'summary': 'x', ChangeEffect.keyArg: 'cs-001:1'},
          ]);
        },
      );

      test(
        "dispatches the item's target base, never what the proposal carried "
        'under that name (ADR 0097)',
        () async {
          final stored = persistUpsertedChangeSets(
            makeChangeSetWith(
              items: const [
                ChangeItem(
                  toolName: TaskAgentToolNames.updateChecklistItem,
                  args: {
                    'id': 'item-1',
                    'isChecked': true,
                    ChangeEffect.targetBaseArg: {'isChecked': true},
                  },
                  humanSummary: 'Check off: "Book the venue"',
                  targetBase: {'isChecked': false, 'isChecked@': null},
                ),
                ChangeItem(
                  toolName: TaskAgentToolNames.updateTimeEntry,
                  args: {
                    'entryId': 'entry-1',
                    'summary': 'x',
                    ChangeEffect.targetBaseArg: {'summary': 'forged'},
                  },
                  humanSummary: 'Revise time entry text',
                ),
              ],
            ),
          );
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(success: true, output: ''),
          );

          await withClock(testClock, () async {
            await service.confirmItem(stored(), 0);
            await service.confirmItem(stored(), 1);
          });

          final dispatched = verify(
            () => mockToolDispatcher.dispatch(any(), captureAny(), any()),
          ).captured;
          expect(dispatched, [
            {
              'id': 'item-1',
              'isChecked': true,
              ChangeEffect.keyArg: 'cs-001:0',
              ChangeEffect.targetBaseArg: {
                'isChecked': false,
                'isChecked@': null,
              },
            },
            {
              'entryId': 'entry-1',
              'summary': 'x',
              ChangeEffect.keyArg: 'cs-001:1',
            },
          ]);
        },
      );

      test(
        'tells the caller the key the stored item was claimed under, not '
        "the caller's snapshot's (ADR 0097)",
        () async {
          const item = ChangeItem(
            toolName: 'create_task',
            args: {'title': 'Draft the plan'},
            humanSummary: 'Create task',
            revision: 2,
          );
          final snapshot = makeChangeSetWith(items: const [item]);
          // Stored: undone and rekeyed on another device since.
          persistUpsertedChangeSets(
            snapshot.copyWith(items: [item.undoneIn(snapshot.id, 0)]),
          );
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(success: true, output: ''),
          );
          String? claimedKey;

          await withClock(testClock, () async {
            await service.confirmItem(
              snapshot,
              0,
              onClaimed: (key) => claimedKey = key,
            );
          });

          expect(claimedKey, '${snapshot.id}:0/undone@2');
        },
      );

      for (final nonRetryable in [false, true]) {
        test(
          'a failed dispatch leaves a later confirm of the same item alone '
          '(nonRetryable: $nonRetryable)',
          () async {
            // ABA: the first confirm's dispatch was running when the user
            // reopened the item and confirmed it again. The first dispatch
            // then failed and found the item `confirmed` — the second
            // confirm's decision, not its own — and reverted it, so the
            // change the second dispatch applied read pending again.
            var stored = makeChangeSetWith();
            when(
              () => mockRepository.getEntity(stored.id),
            ).thenAnswer((_) async => stored);
            when(() => mockSyncService.upsertEntity(any())).thenAnswer((
              invocation,
            ) async {
              final entity = invocation.positionalArguments.first;
              if (entity is ChangeSetEntity) stored = entity;
            });
            mockSyncService.transactionDelegate = driftLikeTransactions(
              save: () => stored,
              restore: (snapshot) => stored = snapshot,
            );
            when(
              () => mockRepository.getEntitiesByAgentId(
                any(),
                type: any(named: 'type'),
                limit: any(named: 'limit'),
              ),
            ).thenAnswer((_) async => const []);
            final dispatches = <Completer<ToolExecutionResult>>[];
            when(
              () => mockToolDispatcher.dispatch(any(), any(), any()),
            ).thenAnswer((_) {
              final dispatch = Completer<ToolExecutionResult>();
              dispatches.add(dispatch);
              return dispatch.future;
            });

            await withClock(testClock, () async {
              final first = service.confirmItem(stored, 0);
              await pumpEventQueue();
              expect(
                await service.reopenItem(stored, 0, revert: () async => true),
                isTrue,
              );
              final second = service.confirmItem(stored, 0);
              await pumpEventQueue();
              expect(dispatches, hasLength(2));
              dispatches[0].complete(
                ToolExecutionResult(
                  success: false,
                  output: 'failed',
                  nonRetryable: nonRetryable,
                ),
              );
              await first;
              dispatches[1].complete(
                const ToolExecutionResult(success: true, output: 'ok'),
              );
              await second;
            });

            expect(stored.items[0].status, ChangeItemStatus.confirmed);
          },
        );
      }

      test(
        'a non-retryable failure records no retraction for an item reopened '
        'while its dispatch ran',
        () async {
          // The dispatch was running when the user reopened the item. The
          // auto-retraction found it no longer confirmed and left it alone —
          // but its decision had already been written, so the pending item
          // stood beside a record saying the agent retracted it.
          final changeSet = makeChangeSetWith();
          var stored = changeSet;
          final decisions = <ChangeDecisionEntity>[];
          when(
            () => mockRepository.getEntity(changeSet.id),
          ).thenAnswer((_) async => stored);
          when(() => mockSyncService.upsertEntity(any())).thenAnswer((
            invocation,
          ) async {
            final entity = invocation.positionalArguments.first;
            if (entity is ChangeDecisionEntity) decisions.add(entity);
            if (entity is ChangeSetEntity) stored = entity;
          });
          mockSyncService.transactionDelegate = driftLikeTransactions(
            save: () => stored,
            restore: (snapshot) => stored = snapshot,
          );
          final dispatch = Completer<ToolExecutionResult>();
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer((_) => dispatch.future);
          when(
            () => mockRepository.getEntitiesByAgentId(
              any(),
              type: any(named: 'type'),
              limit: any(named: 'limit'),
            ),
          ).thenAnswer((_) async => const []);

          await withClock(testClock, () async {
            final confirm = service.confirmItem(changeSet, 0);
            await pumpEventQueue();
            expect(await service.reopenItem(stored, 0), isTrue);
            dispatch.complete(
              const ToolExecutionResult(
                success: false,
                output: 'failed',
                nonRetryable: true,
              ),
            );
            await confirm;
          });

          expect(
            decisions.map((d) => d.verdict),
            isNot(contains(ChangeDecisionVerdict.retracted)),
          );
          expect(stored.items[0].status, ChangeItemStatus.pending);
        },
      );

      for (final nonRetryable in [false, true]) {
        test(
          'a failed dispatch moves only its own item, never a sibling '
          'confirmed while it ran (nonRetryable: $nonRetryable)',
          () async {
            // ChangeSetLifecycle.tla, AppliedStaysDecided: item 0's dispatch
            // failed and its revert read the set; item 1 was claimed and
            // applied; the revert then wrote its stale copy back, putting
            // item 1 back to pending — a retry would apply it again.
            var stored = makeChangeSetWith();
            final gate = Completer<void>();
            var gateNextRead = false;
            when(() => mockRepository.getEntity(stored.id)).thenAnswer((
              _,
            ) async {
              final snapshot = stored;
              if (gateNextRead) {
                gateNextRead = false;
                await gate.future;
              }
              return snapshot;
            });
            when(() => mockSyncService.upsertEntity(any())).thenAnswer((
              invocation,
            ) async {
              final entity = invocation.positionalArguments.first;
              if (entity is ChangeSetEntity) stored = entity;
            });
            mockSyncService.transactionDelegate = driftLikeTransactions(
              save: () => stored,
              restore: (snapshot) => stored = snapshot,
            );
            final firstDispatch = Completer<ToolExecutionResult>();
            var applied = 0;
            when(
              () => mockToolDispatcher.dispatch(any(), any(), any()),
            ).thenAnswer((invocation) {
              if (invocation.positionalArguments.first ==
                  'update_task_estimate') {
                return firstDispatch.future;
              }
              applied++;
              return Future.syncValue(
                const ToolExecutionResult(success: true, output: 'ok'),
              );
            });

            await withClock(testClock, () async {
              final first = service.confirmItem(stored, 0);
              await pumpEventQueue();
              gateNextRead = true;
              firstDispatch.complete(
                ToolExecutionResult(
                  success: false,
                  output: 'failed',
                  nonRetryable: nonRetryable,
                ),
              );
              await pumpEventQueue();
              final second = service.confirmItem(stored, 1);
              await pumpEventQueue();
              gate.complete();
              await Future.wait([first, second]);
            });

            expect(applied, 1);
            expect(stored.items[1].status, ChangeItemStatus.confirmed);
            expect(
              stored.items[0].status,
              nonRetryable
                  ? ChangeItemStatus.retracted
                  : ChangeItemStatus.pending,
            );
          },
        );
      }

      test(
        'claims the item and persists the decision before dispatch',
        () async {
          final changeSet = makeChangeSetWith();
          final upsertOrder = <String>[];

          when(
            () => mockToolDispatcher.dispatch(
              any(),
              any(),
              any(),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Estimate set to 120 minutes',
            ),
          );

          when(
            () => mockSyncService.upsertEntity(any()),
          ).thenAnswer((invocation) async {
            final entity = invocation.positionalArguments[0];
            if (entity is ChangeDecisionEntity) {
              upsertOrder.add('decision');
            } else if (entity is ChangeSetEntity) {
              upsertOrder.add('changeSet');
            }
          });

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 0);

            expect(result.success, isTrue);
            expect(result.output, 'Estimate set to 120 minutes');

            // The item is claimed (pending -> confirmed) first, so a second
            // confirm cannot dispatch too, then the decision is recorded; both
            // happen BEFORE tool dispatch.
            expect(upsertOrder, ['changeSet', 'decision']);

            // Verify tool dispatch was called with the correct args, naming
            // the item's effect by its position in the set.
            verify(
              () => mockToolDispatcher.dispatch(
                'update_task_estimate',
                {'minutes': 120, ChangeEffect.keyArg: 'cs-001:0'},
                'task-001',
              ),
            ).called(1);

            // Verify decision entity was persisted.
            final decisionCapture = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;

            // Two calls: claimed change set + decision entity.
            expect(decisionCapture, hasLength(2));

            final decision = decisionCapture[1] as ChangeDecisionEntity;
            expect(decision.verdict, ChangeDecisionVerdict.confirmed);
            expect(decision.itemIndex, 0);
            expect(decision.toolName, 'update_task_estimate');

            final updatedChangeSet = decisionCapture[0] as ChangeSetEntity;
            expect(
              updatedChangeSet.items[0].status,
              ChangeItemStatus.confirmed,
            );
            expect(
              updatedChangeSet.status,
              ChangeSetStatus.partiallyResolved,
            );
          });
        },
      );

      test('reverts item to pending when tool dispatch fails', () async {
        final changeSet = makeChangeSetWith();

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: false,
            output: 'Task not found',
            errorMessage: 'Task lookup failed',
          ),
        );

        await withClock(testClock, () async {
          final result = await service.confirmItem(changeSet, 0);

          expect(result.success, isFalse);
          expect(result.output, 'Task not found');

          // Claim + decision were persisted before dispatch, then status
          // was reverted on failure. Expect 3 upsert calls:
          // 1. claimed (confirmed) status, 2. decision, 3. reverted to pending.
          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;

          expect(captured, hasLength(3));

          // First: item claimed as confirmed
          final confirmedSet = captured[0] as ChangeSetEntity;
          expect(
            confirmedSet.items[0].status,
            ChangeItemStatus.confirmed,
          );

          // Second: decision entity
          expect(captured[1], isA<ChangeDecisionEntity>());

          // Third: reverted back to pending
          final revertedSet = captured[2] as ChangeSetEntity;
          expect(
            revertedSet.items[0].status,
            ChangeItemStatus.pending,
          );
        });
      });

      test('retracts a deterministic non-retryable proposal failure', () async {
        final changeSet = makeChangeSetWith(
          items: const [
            ChangeItem(
              toolName: 'propose_goal_revision_v2',
              args: {'baseVersionId': 'goal-1:spec-v1'},
              humanSummary: 'Revise the goal',
            ),
          ],
        );
        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: false,
            output: '',
            nonRetryable: true,
          ),
        );

        await withClock(testClock, () async {
          final result = await service.confirmItem(changeSet, 0);

          expect(result.success, isFalse);
          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          expect(captured, hasLength(4));
          final retractionDecision = captured[3] as ChangeDecisionEntity;
          expect(retractionDecision.verdict, ChangeDecisionVerdict.retracted);
          expect(retractionDecision.actor, DecisionActor.agent);
          expect(
            retractionDecision.retractionReason,
            'Confirmed propose_goal_revision_v2 proposal failed while '
            'applying.',
          );
          final retractedSet = captured[2] as ChangeSetEntity;
          expect(retractedSet.items.single.status, ChangeItemStatus.retracted);
          expect(retractedSet.status, ChangeSetStatus.resolved);
        });
      });

      test(
        'returns failure when reverting failed dispatch to pending cannot '
        'be persisted',
        () async {
          final changeSet = makeChangeSetWith();
          var readCount = 0;

          when(() => mockRepository.getEntity(changeSet.id)).thenAnswer((
            _,
          ) async {
            readCount += 1;
            if (readCount == 3) {
              return changeSet.copyWith(items: const []);
            }
            return null;
          });
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Handler failed',
              errorMessage: 'Handler failed',
            ),
          );

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 0);

            expect(result.success, isFalse);
            expect(
              result.errorMessage,
              'Failed to update failed confirmation status',
            );
            verify(
              () => mockDomainLogger.error(
                LogDomain.agentWorkflow,
                any(that: contains('Failed to revert item 0')),
                subDomain: any(named: 'subDomain'),
                stackTrace: any(named: 'stackTrace'),
              ),
            ).called(1);
          });
        },
      );

      test(
        'keeps a legacy running-timer proposal pending when its failure is '
        'retryable — a stopped timer no longer retracts it',
        () async {
          // The text of an entry applies whether or not a timer runs on it,
          // so "No active timer" is no longer a reason to retract. Only the
          // dispatcher's own non-retryable verdict retracts.
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: TaskAgentToolNames.updateRunningTimer,
                args: {
                  'timerId': 'timer-entry-001',
                  'summary': 'Refined timer text',
                },
                humanSummary: 'Update running timer text',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Error: no timer is currently running',
              errorMessage: 'No active timer',
            ),
          );

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 0);

            expect(result.success, isFalse);
            final captured = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;
            expect(captured, hasLength(3));
            expect(
              (captured[2] as ChangeSetEntity).items.single.status,
              ChangeItemStatus.pending,
            );
            expect(
              captured.whereType<ChangeDecisionEntity>().map((d) => d.verdict),
              isNot(contains(ChangeDecisionVerdict.retracted)),
            );
          });
        },
      );

      test(
        'retracts a time entry update the handler marks non-retryable',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: TaskAgentToolNames.updateTimeEntry,
                args: {'entryId': 'timer-entry-001', 'summary': ''},
                humanSummary: 'Update time entry',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Error: "summary" must be a non-empty string',
              errorMessage: 'Missing, empty, or too-long summary',
              nonRetryable: true,
            ),
          );

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 0);

            expect(result.success, isFalse);
            final captured = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;
            expect(captured, hasLength(4));
            final retraction = captured[3] as ChangeDecisionEntity;
            expect(retraction.verdict, ChangeDecisionVerdict.retracted);
            expect(retraction.actor, DecisionActor.agent);
            expect(
              retraction.retractionReason,
              'Confirmed update_time_entry proposal failed while applying: '
              'Missing, empty, or too-long summary',
            );
            final retractedSet = captured[2] as ChangeSetEntity;
            expect(
              retractedSet.items.single.status,
              ChangeItemStatus.retracted,
            );
            expect(retractedSet.status, ChangeSetStatus.resolved);
          });
        },
      );

      test(
        'returns failure when auto-retract status update cannot be persisted',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: TaskAgentToolNames.updateTimeEntry,
                args: {'entryId': 'timer-1'},
                humanSummary: 'Update time entry',
              ),
            ],
          );
          var readCount = 0;

          when(() => mockRepository.getEntity(changeSet.id)).thenAnswer((
            _,
          ) async {
            readCount += 1;
            if (readCount == 3) {
              return changeSet.copyWith(items: const []);
            }
            return null;
          });
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Error: at least one of summary, startTime, endTime',
              errorMessage: 'No changes specified',
              nonRetryable: true,
            ),
          );

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 0);

            expect(result.success, isFalse);
            expect(
              result.errorMessage,
              'Failed to update failed confirmation status',
            );
            verify(
              () => mockDomainLogger.error(
                LogDomain.agentWorkflow,
                any(that: contains('Failed to mark item 0')),
                subDomain: any(named: 'subDomain'),
                stackTrace: any(named: 'stackTrace'),
              ),
            ).called(1);
          });
        },
      );

      test(
        'reverts a throwing dispatch to pending with a runtimeType-only message',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: TaskAgentToolNames.updateRunningTimer,
                args: {
                  'timerId': 'timer-entry-001',
                  'summary': 'Refined timer text',
                },
                humanSummary: 'Update running timer text',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenThrow(StateError('no timer is currently running right now'));

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 0);

            expect(result.success, isFalse);
            expect(result.errorMessage, 'Tool dispatch failed (StateError)');
            // The raw thrown text must never leak into the result message.
            expect(result.errorMessage, isNot(contains('no timer')));

            final captured = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;
            expect(captured, hasLength(3));
            expect(
              (captured[2] as ChangeSetEntity).items.single.status,
              ChangeItemStatus.pending,
            );
          });
        },
      );

      test('invokes post-confirm callback after successful dispatch', () async {
        final changeSet = makeChangeSetWith(
          items: const [
            ChangeItem(
              toolName: 'recommend_next_steps',
              args: {
                'steps': [
                  {'title': 'Verify rollout'},
                ],
              },
              humanSummary: 'Recommend 1 next step',
            ),
          ],
        );
        ChangeDecisionEntity? capturedDecision;
        ChangeItem? capturedItem;

        final serviceWithCallback = ChangeSetConfirmationService(
          syncService: mockSyncService,
          toolDispatcher: mockToolDispatcher.dispatch,
          labelsRepository: mockLabelsRepository,
          domainLogger: mockDomainLogger,
          onConfirmedDecision:
              ({
                required changeSet,
                required item,
                required decision,
              }) async {
                capturedItem = item;
                capturedDecision = decision;
              },
        );

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'Accepted 1 recommended next step(s)',
          ),
        );

        await withClock(testClock, () async {
          final result = await serviceWithCallback.confirmItem(changeSet, 0);

          expect(result.success, isTrue);
          expect(capturedItem?.toolName, 'recommend_next_steps');
          expect(capturedDecision, isNotNull);
          expect(capturedDecision?.toolName, 'recommend_next_steps');
          expect(capturedDecision?.verdict, ChangeDecisionVerdict.confirmed);
          expect(capturedDecision?.taskId, changeSet.taskId);
        });
      });

      test(
        'notifies post-resolution callback with the confirmed change set',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: 'update_task_estimate',
                args: {'minutes': 45},
                humanSummary: 'Set estimate to 45 minutes',
              ),
            ],
          );
          final resolvedSets = <ChangeSetEntity>[];
          final serviceWithCallback = ChangeSetConfirmationService(
            syncService: mockSyncService,
            toolDispatcher: mockToolDispatcher.dispatch,
            labelsRepository: mockLabelsRepository,
            domainLogger: mockDomainLogger,
            onChangeSetResolved: (changeSet) async {
              resolvedSets.add(changeSet);
            },
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Estimate set to 45 minutes',
            ),
          );

          await serviceWithCallback.confirmItem(changeSet, 0);

          expect(resolvedSets, hasLength(1));
          expect(
            resolvedSets.single.items.single.status,
            ChangeItemStatus.confirmed,
          );
          expect(resolvedSets.single.status, ChangeSetStatus.resolved);
        },
      );

      test(
        'keeps successful confirmation when post-resolution callback fails',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: 'update_task_estimate',
                args: {'minutes': 45},
                humanSummary: 'Set estimate to 45 minutes',
              ),
            ],
          );
          final serviceWithCallback = ChangeSetConfirmationService(
            syncService: mockSyncService,
            toolDispatcher: mockToolDispatcher.dispatch,
            labelsRepository: mockLabelsRepository,
            domainLogger: mockDomainLogger,
            onChangeSetResolved: (_) async {
              throw StateError('notification-sync-boom');
            },
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Estimate set to 45 minutes',
            ),
          );

          final result = await serviceWithCallback.confirmItem(changeSet, 0);

          expect(result.success, isTrue);
          verify(
            () => mockDomainLogger.error(
              LogDomain.agentWorkflow,
              any(),
              message: any(
                named: 'message',
                that: contains('Post-resolution notification sync failed'),
              ),
              subDomain: any(named: 'subDomain'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);
        },
      );

      test(
        'keeps the applied item confirmed when post-confirm callback fails',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: 'recommend_next_steps',
                args: {
                  'steps': [
                    {'title': 'Verify rollout'},
                  ],
                },
                humanSummary: 'Recommend 1 next step',
              ),
            ],
          );

          final serviceWithCallback = ChangeSetConfirmationService(
            syncService: mockSyncService,
            toolDispatcher: mockToolDispatcher.dispatch,
            labelsRepository: mockLabelsRepository,
            domainLogger: mockDomainLogger,
            onConfirmedDecision:
                ({
                  required changeSet,
                  required item,
                  required decision,
                }) async {
                  throw StateError('failed to persist recommendation');
                },
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Accepted 1 recommended next step(s)',
            ),
          );

          await withClock(testClock, () async {
            final result = await serviceWithCallback.confirmItem(changeSet, 0);

            // The tool already applied the change. Reverting to pending would
            // let a retry apply it twice (ChangeSetConfirm.tla,
            // AtMostOnceApply), so the dispatch result stands.
            expect(result.success, isTrue);
            expect(result.output, 'Accepted 1 recommended next step(s)');

            final captured = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;

            // Claim + decision only — no revert to pending.
            expect(captured, hasLength(2));
            expect(
              (captured[0] as ChangeSetEntity).items.first.status,
              ChangeItemStatus.confirmed,
            );
            expect(captured[1], isA<ChangeDecisionEntity>());
            verify(
              () => mockDomainLogger.error(
                LogDomain.agentWorkflow,
                any(),
                message: any(
                  named: 'message',
                  that: contains('stays confirmed'),
                ),
                subDomain: any(named: 'subDomain'),
                stackTrace: any(named: 'stackTrace'),
              ),
            ).called(1);
          });
        },
      );

      test(
        'dispatches create_time_entry args unchanged, with its effect key',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: 'create_time_entry',
                args: {
                  'startTime': '2026-03-17T14:00:00',
                  'endTime': '2026-03-17T15:00:00',
                  'summary': 'Worked on API integration',
                },
                humanSummary:
                    'Time entry 14:00–15:00: "Worked on API integration"',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Created time entry',
            ),
          );

          await withClock(testClock, () async {
            await service.confirmItem(changeSet, 0);

            verify(
              () => mockToolDispatcher.dispatch(
                'create_time_entry',
                {
                  'startTime': '2026-03-17T14:00:00',
                  'endTime': '2026-03-17T15:00:00',
                  'summary': 'Worked on API integration',
                  ChangeEffect.keyArg: 'cs-001:0',
                },
                'task-001',
              ),
            ).called(1);
          });
        },
      );

      test('skips already-confirmed item without dispatching', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 120},
              humanSummary: 'Already done',
              status: ChangeItemStatus.confirmed,
            ),
          ],
        );

        await withClock(testClock, () async {
          final result = await service.confirmItem(changeSet, 0);

          expect(result.success, isFalse);
          expect(result.output, contains('already confirmed'));

          // No tool dispatch or persistence.
          verifyNever(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          );
          verifyNever(
            () => mockSyncService.upsertEntity(any()),
          );
        });
      });

      for (final badIndex in [5, -1]) {
        test('returns failure for invalid item index $badIndex', () async {
          final changeSet = makeChangeSetWith();

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, badIndex);

            expect(result.success, isFalse);
            expect(result.output, 'Invalid change item index');

            verifyNever(
              () => mockToolDispatcher.dispatch(any(), any(), any()),
            );
            verifyNever(
              () => mockSyncService.upsertEntity(any()),
            );
          });
        });
      }

      test(
        'aborts dispatch when concurrent shape change removes confirmed item',
        () async {
          final changeSet = makeChangeSetWith();
          final changedSet = changeSet.copyWith(items: [changeSet.items.first]);
          var reads = 0;

          when(() => mockRepository.getEntity(changeSet.id)).thenAnswer((
            _,
          ) async {
            reads += 1;
            return reads == 1 ? changeSet : changedSet;
          });

          await withClock(testClock, () async {
            final result = await service.confirmItem(changeSet, 1);

            expect(result.success, isFalse);
            expect(
              result.errorMessage,
              'Concurrent change set update detected',
            );
            verifyNever(
              () => mockToolDispatcher.dispatch(any(), any(), any()),
            );
            // The claim fails before anything is written: no decision is
            // recorded for a confirmation that never happened.
            verifyNever(() => mockSyncService.upsertEntity(any()));
          });
        },
      );

      test('a completed transaction body is not proof of commit', () async {
        final changeSet = makeChangeSetWith();
        final error = StateError('commit failed');
        mockSyncService.transactionDelegate = <T>(action) async {
          if (Zone.current[_inTransaction] == true) return action();
          await runZoned(action, zoneValues: {_inTransaction: true});
          // The body finished, but the transaction did not commit. The
          // repository's default null read means its decision did not survive.
          throw error;
        };
        await expectLater(
          service.confirmItem(changeSet, 0),
          throwsA(same(error)),
        );
        verifyNever(() => mockToolDispatcher.dispatch(any(), any(), any()));
        final writes = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final decision = writes.whereType<ChangeDecisionEntity>().single;
        verify(() => mockRepository.getEntity(decision.id)).called(1);
      });

      test('a failed decision write rolls the claim back', () async {
        // Regression: the claim committed on its own, so a decision write
        // that threw left the item confirmed, never applied, and refused
        // on retry because it was no longer pending.
        final changeSet = makeChangeSetWith();
        final current = persistUpsertedChangeSets(
          changeSet,
          decisionWriteError: StateError('disk full'),
        );

        await withClock(testClock, () async {
          await expectLater(
            service.confirmItem(changeSet, 0),
            throwsA(isA<StateError>()),
          );
        });

        expect(current().items[0].status, ChangeItemStatus.pending);
        verifyNever(() => mockToolDispatcher.dispatch(any(), any(), any()));
      });

      test('two concurrent confirms of one item apply it once', () async {
        // Regression for ChangeSetConfirm.tla AtMostOnceApply: both confirms
        // saw the item pending, and both dispatched the tool.
        final changeSet = makeChangeSetWith();
        persistUpsertedChangeSets(changeSet);
        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(success: true, output: 'Ok'),
        );

        await withClock(testClock, () async {
          final results = await Future.wait([
            service.confirmItem(changeSet, 0),
            service.confirmItem(changeSet, 0),
          ]);

          expect(results.where((r) => r.success), hasLength(1));
          expect(
            results.where(
              (r) => r.errorMessage == 'Concurrent change set update detected',
            ),
            hasLength(1),
          );
          verify(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).called(1);
          final decisions = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<ChangeDecisionEntity>();
          expect(decisions, hasLength(1));
        });
      });

      test('marks set as resolved when last item is confirmed', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 60},
              humanSummary: 'Set estimate to 1 hour',
              status: ChangeItemStatus.rejected,
            ),
            ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'Last'},
              humanSummary: 'Set title to "Last"',
            ),
          ],
        );

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'Done',
          ),
        );

        await withClock(testClock, () async {
          await service.confirmItem(changeSet, 1);

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;

          // Two upserts before dispatch: the claim, then the decision.
          expect(captured, hasLength(2));
          expect(captured[1], isA<ChangeDecisionEntity>());

          final updatedChangeSet = captured[0] as ChangeSetEntity;
          expect(updatedChangeSet.status, ChangeSetStatus.resolved);
          expect(updatedChangeSet.resolvedAt, isNotNull);
        });
      });
    });

    group('reopenItem', () {
      ChangeSetEntity decidedSet() => makeChangeSetWith(
        items: [
          const ChangeItem(
            toolName: 'update_task_estimate',
            args: {'minutes': 120},
            humanSummary: 'Set estimate to 2 hours',
            status: ChangeItemStatus.confirmed,
          ),
          const ChangeItem(
            toolName: 'set_task_title',
            args: {'title': 'New Title'},
            humanSummary: 'Set title to "New Title"',
            status: ChangeItemStatus.rejected,
          ),
        ],
      );

      ChangeDecisionEntity decisionFor(
        ChangeSetEntity changeSet,
        int itemIndex, {
        required ChangeDecisionVerdict verdict,
        DecisionActor actor = DecisionActor.user,
        String id = 'decision-1',
        DateTime? createdAt,
      }) => AgentDomainEntity.changeDecision(
        id: id,
        agentId: changeSet.agentId,
        changeSetId: changeSet.id,
        itemIndex: itemIndex,
        toolName: changeSet.items[itemIndex].toolName,
        verdict: verdict,
        actor: actor,
        taskId: changeSet.taskId,
        createdAt: createdAt ?? DateTime(2026, 9, 5, 9),
        vectorClock: const VectorClock({}),
      ) as ChangeDecisionEntity;

      void stubDecisions(List<AgentDomainEntity> decisions) {
        when(
          () => mockRepository.getEntitiesByAgentId(
            any(),
            type: any(named: 'type'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => decisions);
      }

      test(
        'rewrites the standing decision as deferred and reopens the item',
        () async {
          final changeSet = decidedSet();
          // Newest first, as the repository returns them: a stale retry row,
          // an agent retraction and another item's decision must all lose to
          // the newest user decision for this item.
          stubDecisions([
            decisionFor(
              changeSet,
              1,
              verdict: ChangeDecisionVerdict.rejected,
              id: 'other-item',
            ),
            decisionFor(
              changeSet,
              0,
              verdict: ChangeDecisionVerdict.retracted,
              actor: DecisionActor.agent,
              id: 'agent-row',
            ),
            decisionFor(
              changeSet,
              0,
              verdict: ChangeDecisionVerdict.confirmed,
              id: 'standing',
            ),
            decisionFor(
              changeSet,
              0,
              verdict: ChangeDecisionVerdict.rejected,
              id: 'older',
              createdAt: DateTime(2026, 9, 4),
            ),
          ]);

          await withClock(testClock, () async {
            expect(await service.reopenItem(changeSet, 0), isTrue);

            verifyNever(
              () => mockToolDispatcher.dispatch(any(), any(), any()),
            );
            final captured = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;
            expect(captured, hasLength(2));

            // The item first, then the verdict, in one transaction: a
            // concurrent change to the item leaves the verdict alone.
            final reopened = captured[0] as ChangeSetEntity;
            final decision = captured[1] as ChangeDecisionEntity;
            expect(decision.id, 'standing', reason: 'rewritten in place');
            expect(decision.verdict, ChangeDecisionVerdict.deferred);
            expect(decision.createdAt, testClock.now(), reason: 'LWW wins');

            expect(reopened.items[0].status, ChangeItemStatus.pending);
            expect(reopened.items[1].status, ChangeItemStatus.rejected);
            expect(reopened.status, ChangeSetStatus.partiallyResolved);
            expect(reopened.resolvedAt, isNull);
          });
        },
      );

      test('records a fresh deferred decision when none is stored', () async {
        final changeSet = decidedSet();
        stubDecisions(const []);

        await withClock(testClock, () async {
          expect(await service.reopenItem(changeSet, 1), isTrue);
          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          expect(captured, hasLength(2));
          final decision = captured[1] as ChangeDecisionEntity;
          expect(decision.verdict, ChangeDecisionVerdict.deferred);
          expect(decision.actor, DecisionActor.user);
          expect(decision.itemIndex, 1);
          expect(decision.args, {'title': 'New Title'});
          final reopened = captured[0] as ChangeSetEntity;
          expect(reopened.items[1].status, ChangeItemStatus.pending);
        });
      });

      test(
        'runs the revert while the item still shows it confirmed, so it '
        'cannot be confirmed again beside the effect not yet taken back '
        '(ADR 0097)',
        () async {
          // The create-task dispatcher derives the task from the item's key.
          // Were the item reopened — under its new key — before the revert
          // ran, a confirmation in that window would create a second task
          // while the first still exists.
          final stored = persistUpsertedChangeSets(decidedSet());
          stubDecisions([
            decisionFor(
              stored(),
              0,
              verdict: ChangeDecisionVerdict.confirmed,
            ),
          ]);
          ChangeItem? seenByRevert;
          ToolExecutionResult? confirmDuringRevert;

          await withClock(testClock, () async {
            final result = await service.reopenItem(
              stored(),
              0,
              revert: () async {
                seenByRevert = stored().items[0];
                confirmDuringRevert = await service.confirmItem(stored(), 0);
                return true;
              },
            );
            expect(result, isTrue);
          });

          expect(seenByRevert?.status, ChangeItemStatus.confirmed);
          expect(
            seenByRevert?.effectKey,
            decidedSet().items[0].effectKey,
            reason: 'still under the key the effect was applied with',
          );
          expect(confirmDuringRevert?.success, isFalse);
          verifyNever(() => mockToolDispatcher.dispatch(any(), any(), any()));
          // Reopened, under the new key, only after the revert.
          expect(stored().items[0].status, ChangeItemStatus.pending);
          expect(
            stored().items[0].effectKey,
            decidedSet().items[0].undoneIn(stored().id, 0).effectKey,
          );
        },
      );

      test(
        'a revert that succeeded while the item moved on leaves the later '
        'decision alone',
        () async {
          final stored = persistUpsertedChangeSets(decidedSet());
          stubDecisions([
            decisionFor(
              stored(),
              0,
              verdict: ChangeDecisionVerdict.confirmed,
            ),
          ]);
          // Another device undid the same decision and confirmed it again;
          // the item arrives while this device's revert runs.
          final later = decidedSet().items[0]
              .undoneIn(stored().id, 0)
              .withStatus(ChangeItemStatus.confirmed);

          late bool result;
          await withClock(testClock, () async {
            result = await service.reopenItem(
              stored(),
              0,
              revert: () async {
                await mockSyncService.upsertEntity(
                  stored().copyWith(items: [later, stored().items[1]]),
                );
                clearInteractions(mockSyncService);
                return true;
              },
            );
          });

          expect(result, isFalse);
          expect(stored().items[0], later);
          verifyNever(() => mockSyncService.upsertEntity(any()));
        },
      );

      test(
        'an Undo that takes the effect back reopens the item under a new '
        'effect key, the same on every device; a plain reopen keeps it '
        '(ADR 0097)',
        () async {
          final changeSet = decidedSet();
          stubDecisions(const []);
          final item = changeSet.items[0];

          await withClock(testClock, () async {
            expect(
              await service.reopenItem(
                changeSet,
                0,
                revert: () async => true,
              ),
              isTrue,
            );
            expect(await service.reopenItem(changeSet, 1), isTrue);
          });

          final sets = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<ChangeSetEntity>().toList();
          final undone = sets[0].items[0];
          expect(undone.status, ChangeItemStatus.pending);
          expect(
            undone.effectKeyIn(changeSet.id, 0),
            '${item.effectKeyIn(changeSet.id, 0)}/undone@${item.revision ?? 0}',
          );
          // Derived from what both devices read, not from who undid it.
          expect(
            undone.effectKey,
            item.undoneIn(changeSet.id, 0).effectKey,
          );
          final reopened = sets[1].items[1];
          expect(reopened.status, ChangeItemStatus.pending);
          expect(reopened.effectKey, changeSet.items[1].effectKey);
        },
      );

      test(
        'an Undo that names another decision than the item shows reopens '
        'nothing and runs no revert (ADR 0097)',
        () async {
          final changeSet = decidedSet();
          stubDecisions(const []);
          var reverts = 0;
          Future<bool> revert() async {
            reverts++;
            return true;
          }

          // The item shows a decision under the key an Undo on another
          // device gave it; this device's memo is of the one before.
          final later = changeSet.copyWith(
            items: [
              changeSet.items[0].undoneIn(changeSet.id, 0),
              changeSet.items[1],
            ],
          );
          expect(
            await service.reopenItem(
              later,
              0,
              revert: revert,
              effectKey: '${changeSet.id}:0',
            ),
            isFalse,
          );
          expect(reverts, 0);
          verifyNever(() => mockSyncService.upsertEntity(any()));

          await withClock(testClock, () async {
            expect(
              await service.reopenItem(
                changeSet,
                0,
                revert: revert,
                effectKey: '${changeSet.id}:0',
              ),
              isTrue,
            );
          });
          expect(reverts, 1);
        },
      );

      for (final (label, revert) in [
        ('refuses', () async => false),
        ('throws', () async => throw StateError('offline')),
      ]) {
        for (final index in [0, 1]) {
          test(
            'writes nothing when the revert $label: the '
            '${index == 0 ? 'confirmation' : 'rejection'} stands under its '
            'key (ADR 0097)',
            () async {
              final initial = decidedSet();
              final stored = persistUpsertedChangeSets(initial);
              stubDecisions([
                decisionFor(
                  initial,
                  index,
                  verdict: index == 0
                      ? ChangeDecisionVerdict.confirmed
                      : ChangeDecisionVerdict.rejected,
                ),
              ]);

              await withClock(testClock, () async {
                expect(
                  await service.reopenItem(initial, index, revert: revert),
                  isFalse,
                );
              });

              verifyNever(() => mockSyncService.upsertEntity(any()));
              expect(stored(), initial);
              // The item is not claimable: a confirmation still finds it
              // decided and dispatches nothing.
              expect(
                (await service.confirmItem(stored(), index)).success,
                isFalse,
              );
              verifyNever(
                () => mockToolDispatcher.dispatch(any(), any(), any()),
              );
            },
          );
        }
      }

      test(
        'a reopen that fails after its revert succeeded leaves the item '
        'confirmed under its key, and the retry — its revert finding the '
        'effect already taken back — reopens it (ADR 0097)',
        () async {
          final initial = decidedSet();
          final stored = persistUpsertedChangeSets(
            initial,
            decisionWriteError: StateError('agent database unavailable'),
          );
          stubDecisions([
            decisionFor(
              initial,
              0,
              verdict: ChangeDecisionVerdict.confirmed,
            ),
          ]);
          // The effect as an idempotent revert sees it: taken back once,
          // and reported taken back on every later run.
          var effectLive = true;
          var reverts = 0;
          Future<bool> revert() async {
            reverts++;
            effectLive = false;
            return true;
          }

          await withClock(testClock, () async {
            await expectLater(
              service.reopenItem(initial, 0, revert: revert),
              throwsStateError,
            );
          });
          expect(effectLive, isFalse);
          // The transaction rolled back: still confirmed, under its key.
          expect(stored(), initial);

          final retried = persistUpsertedChangeSets(stored());
          await withClock(testClock, () async {
            expect(
              await service.reopenItem(retried(), 0, revert: revert),
              isTrue,
            );
          });
          expect(reverts, 2);
          expect(retried().items[0].status, ChangeItemStatus.pending);
          expect(
            retried().items[0].effectKey,
            initial.items[0].undoneIn(initial.id, 0).effectKey,
          );
        },
      );

      test('refuses a pending or retracted item and a bad index', () async {
        final changeSet = makeChangeSetWith(
          items: [
            const ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'A'},
              humanSummary: 'Pending',
            ),
            const ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'B'},
              humanSummary: 'Retracted',
              status: ChangeItemStatus.retracted,
            ),
          ],
        );
        var reverts = 0;

        for (final index in [0, 1, 2, -1]) {
          expect(
            await service.reopenItem(
              changeSet,
              index,
              revert: () async {
                reverts++;
                return true;
              },
            ),
            isFalse,
          );
        }
        expect(reverts, 0);
        verifyNever(() => mockSyncService.upsertEntity(any()));
      });
    });

    group('rejectItem', () {
      test('persists rejected decision without tool dispatch', () async {
        final changeSet = makeChangeSetWith();

        await withClock(testClock, () async {
          final applied = await service.rejectItem(
            changeSet,
            0,
            reason: 'Not needed',
          );

          expect(applied, isTrue);

          // Verify tool dispatch was NOT called.
          verifyNever(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          );

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;

          // The claim (pending -> rejected), then the decision, in one
          // transaction.
          expect(captured, hasLength(2));

          final decision = captured[1] as ChangeDecisionEntity;
          expect(decision.verdict, ChangeDecisionVerdict.rejected);
          expect(decision.rejectionReason, 'Not needed');

          final updatedChangeSet = captured[0] as ChangeSetEntity;
          expect(
            updatedChangeSet.items[0].status,
            ChangeItemStatus.rejected,
          );
          expect(
            updatedChangeSet.status,
            ChangeSetStatus.partiallyResolved,
          );
        });
      });

      const estimate = ChangeItem(
        toolName: 'update_task_estimate',
        args: {'minutes': 120},
        humanSummary: 'Set estimate to 2 hours',
      );

      test(
        'rejects the proposal the caller saw where a merge moved it, not '
        'the one that now sits at its index (ADR 0177)',
        () async {
          const keep = ChangeItem(
            toolName: 'add_checklist_item',
            args: {'title': 'a'},
            humanSummary: 'Add a',
          );
          const seenItem = ChangeItem(
            toolName: 'add_checklist_item',
            args: {'title': 'z'},
            humanSummary: 'Add z',
          );
          // The card the user saw: z at 1.
          final seen = makeChangeSetWith(items: const [estimate, seenItem]);
          // Another device appended a at 1 too; the merge kept both and
          // moved z to 2.
          final merged = seen.copyWith(
            items: [estimate, keep, seenItem.copyWith(origin: 1)],
          );
          when(
            () => mockRepository.getEntity(seen.id),
          ).thenAnswer((_) async => merged);

          await withClock(testClock, () async {
            expect(await service.rejectItem(seen, 1), isTrue);

            final written =
                verify(
                      () => mockSyncService.upsertEntity(captureAny()),
                    ).captured.first
                    as ChangeSetEntity;
            expect(written.items[1].status, ChangeItemStatus.pending);
            expect(written.items[2].status, ChangeItemStatus.rejected);
          });
        },
      );

      test('refuses when the proposal the caller saw is gone', () async {
        const gone = ChangeItem(
          toolName: 'add_checklist_item',
          args: {'title': 'z'},
          humanSummary: 'Add z',
        );
        final seen = makeChangeSetWith(items: const [estimate, gone]);
        when(() => mockRepository.getEntity(seen.id)).thenAnswer(
          (_) async => seen.copyWith(items: const [estimate]),
        );

        await withClock(testClock, () async {
          expect(await service.rejectItem(seen, 1), isFalse);
          verifyNever(() => mockSyncService.upsertEntity(any()));
        });
      });

      test(
        'notifies post-resolution callback with the rejected change set',
        () async {
          final changeSet = makeChangeSetWith(
            items: const [
              ChangeItem(
                toolName: 'set_task_title',
                args: {'title': 'Skip'},
                humanSummary: 'Set title to "Skip"',
              ),
            ],
          );
          final resolvedSets = <ChangeSetEntity>[];
          final serviceWithCallback = ChangeSetConfirmationService(
            syncService: mockSyncService,
            toolDispatcher: mockToolDispatcher.dispatch,
            labelsRepository: mockLabelsRepository,
            domainLogger: mockDomainLogger,
            onChangeSetResolved: (changeSet) async {
              resolvedSets.add(changeSet);
            },
          );

          final applied = await serviceWithCallback.rejectItem(
            changeSet,
            0,
            reason: 'Not useful',
          );

          expect(applied, isTrue);
          expect(resolvedSets, hasLength(1));
          expect(
            resolvedSets.single.items.single.status,
            ChangeItemStatus.rejected,
          );
          expect(resolvedSets.single.status, ChangeSetStatus.resolved);
        },
      );

      group('edge cases', () {
        test('returns false for out-of-bounds item index', () async {
          final changeSet = makeChangeSetWith();

          await withClock(testClock, () async {
            final applied = await service.rejectItem(changeSet, 10);

            expect(applied, isFalse);
            verifyNever(
              () => mockSyncService.upsertEntity(any()),
            );
          });
        });

        test('skips already-rejected item and returns false', () async {
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'update_task_estimate',
                args: {'minutes': 120},
                humanSummary: 'Already rejected',
                status: ChangeItemStatus.rejected,
              ),
            ],
          );

          await withClock(testClock, () async {
            final applied = await service.rejectItem(changeSet, 0);

            expect(applied, isFalse);
            verifyNever(
              () => mockSyncService.upsertEntity(any()),
            );
          });
        });

        test(
          'returns false when concurrent shape change removes rejected item',
          () async {
            final changeSet = makeChangeSetWith();
            final changedSet = changeSet.copyWith(
              items: [changeSet.items.first],
            );
            var reads = 0;

            when(() => mockRepository.getEntity(changeSet.id)).thenAnswer((
              _,
            ) async {
              reads += 1;
              return reads == 1 ? changeSet : changedSet;
            });

            await withClock(testClock, () async {
              final applied = await service.rejectItem(changeSet, 1);

              expect(applied, isFalse);
              // The claim fails before anything is written: no decision is
              // recorded for a rejection that never happened.
              verifyNever(() => mockSyncService.upsertEntity(any()));
            });
          },
        );

        test('a reject racing a confirm does not overwrite the applied '
            'change', () async {
          // Regression: rejectItem checked `pending` on its own read and then
          // wrote `rejected` unconditionally, so a confirm that claimed and
          // applied the item in between ended up shown as rejected
          // (ChangeSetConfirm.tla, RejectedMeansNotApplied).
          final changeSet = makeChangeSetWith();
          final current = persistUpsertedChangeSets(changeSet);
          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(success: true, output: 'Ok'),
          );

          await withClock(testClock, () async {
            // Both read the item as pending before either writes.
            final results = await Future.wait([
              service.confirmItem(changeSet, 0).then((r) => r.success),
              service.rejectItem(changeSet, 0),
            ]);

            final applied = results[0];
            final rejected = results[1];
            expect(applied != rejected, isTrue, reason: 'exactly one wins');
            expect(
              current().items[0].status,
              applied ? ChangeItemStatus.confirmed : ChangeItemStatus.rejected,
            );
            final decisions = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured.whereType<ChangeDecisionEntity>();
            expect(decisions, hasLength(1));
          });
        });
      });

      group('label suppression', () {
        test(
          'rejecting an assign_task_label item suppresses the label',
          () async {
            final changeSet = makeTestChangeSet(
              items: const [
                ChangeItem(
                  toolName: 'assign_task_label',
                  args: {'id': 'label-bug', 'confidence': 'high'},
                  humanSummary: 'Assign label: "Bug" (high)',
                ),
              ],
            );

            when(
              () => mockLabelsRepository.suppressLabelOnTask(
                taskId: any(named: 'taskId'),
                labelId: any(named: 'labelId'),
              ),
            ).thenAnswer((_) async => true);

            await withClock(testClock, () async {
              final applied = await service.rejectItem(changeSet, 0);

              expect(applied, isTrue);

              // Verify suppress was called with the correct args.
              verify(
                () => mockLabelsRepository.suppressLabelOnTask(
                  taskId: 'task-001',
                  labelId: 'label-bug',
                ),
              ).called(1);
            });
          },
        );

        test(
          'rejecting a non-label item does not call suppressLabelOnTask',
          () async {
            final changeSet = makeTestChangeSet(
              items: const [
                ChangeItem(
                  toolName: 'update_task_estimate',
                  args: {'minutes': 120},
                  humanSummary: 'Set estimate to 2 hours',
                ),
              ],
            );

            await withClock(testClock, () async {
              await service.rejectItem(changeSet, 0);

              verifyNever(
                () => mockLabelsRepository.suppressLabelOnTask(
                  taskId: any(named: 'taskId'),
                  labelId: any(named: 'labelId'),
                ),
              );
            });
          },
        );
      });

      group('cascade rejection of migration items', () {
        test(
          'rejecting create_follow_up_task cascade-rejects sibling migrations',
          () async {
            const placeholderId = 'placeholder-cascade-001';
            final changeSet = makeTestChangeSet(
              items: const [
                ChangeItem(
                  toolName: 'create_follow_up_task',
                  args: {
                    'title': 'Split Task',
                    '_placeholderTaskId': placeholderId,
                  },
                  humanSummary: 'Create follow-up task: "Split Task"',
                ),
                ChangeItem(
                  toolName: 'migrate_checklist_item',
                  args: {
                    'id': 'item-1',
                    'title': 'Buy milk',
                    'targetTaskId': placeholderId,
                  },
                  humanSummary: 'Migrate to follow-up: "Buy milk"',
                ),
                ChangeItem(
                  toolName: 'migrate_checklist_item',
                  args: {
                    'id': 'item-2',
                    'title': 'Walk dog',
                    'targetTaskId': placeholderId,
                  },
                  humanSummary: 'Migrate to follow-up: "Walk dog"',
                ),
              ],
            );

            // _freshChangeSet and _cascadeRejectMigrationItems both call
            // getEntity — return the change set (then progressively updated
            // versions as items are rejected).
            when(
              () => mockRepository.getEntity(changeSet.id),
            ).thenAnswer((_) async => changeSet);

            await withClock(testClock, () async {
              final applied = await service.rejectItem(changeSet, 0);

              expect(applied, isTrue);

              // The create item + 2 migration siblings = 3 decisions + 3 status
              // updates = 6 upserts total.
              final captured = verify(
                () => mockSyncService.upsertEntity(captureAny()),
              ).captured;

              // Count rejected decisions.
              final decisions = captured.whereType<ChangeDecisionEntity>();
              expect(
                decisions.length,
                3,
                reason:
                    'One decision per rejected item (create + 2 migrations)',
              );
              for (final d in decisions) {
                expect(d.verdict, ChangeDecisionVerdict.rejected);
              }
            });
          },
        );

        test(
          'rejecting create_follow_up_task does not reject unrelated items',
          () async {
            const placeholderId = 'placeholder-cascade-002';
            final changeSet = makeTestChangeSet(
              items: const [
                ChangeItem(
                  toolName: 'create_follow_up_task',
                  args: {
                    'title': 'Split Task',
                    '_placeholderTaskId': placeholderId,
                  },
                  humanSummary: 'Create follow-up task: "Split Task"',
                ),
                ChangeItem(
                  toolName: 'migrate_checklist_item',
                  args: {
                    'id': 'item-1',
                    'title': 'Buy milk',
                    'targetTaskId': 'other-placeholder',
                  },
                  humanSummary: 'Migrate to different task',
                ),
                ChangeItem(
                  toolName: 'update_task_estimate',
                  args: {'minutes': 60},
                  humanSummary: 'Set estimate',
                ),
              ],
            );

            when(
              () => mockRepository.getEntity(changeSet.id),
            ).thenAnswer((_) async => changeSet);

            await withClock(testClock, () async {
              await service.rejectItem(changeSet, 0);

              final captured = verify(
                () => mockSyncService.upsertEntity(captureAny()),
              ).captured;

              // Only 1 decision (the create item) — no cascade because
              // the migration targets a different placeholder.
              final decisions = captured.whereType<ChangeDecisionEntity>();
              expect(decisions.length, 1);

              // The change set update should only reject item 0.
              final changeSets = captured.whereType<ChangeSetEntity>();
              final lastCS = changeSets.last;
              expect(lastCS.items[0].status, ChangeItemStatus.rejected);
              expect(lastCS.items[1].status, ChangeItemStatus.pending);
              expect(lastCS.items[2].status, ChangeItemStatus.pending);
            });
          },
        );

        glados.Glados(
          glados.any.cascadeScenario,
          glados.ExploreConfig(numRuns: 180),
        ).test(
          'matches generated cascade rejection semantics',
          (scenario) async {
            final localSyncService = MockAgentSyncService();
            final localRepository = MockAgentRepository();
            final localToolDispatcher = MockTaskToolDispatcher();
            final localLabelsRepository = MockLabelsRepository();
            final localService = ChangeSetConfirmationService(
              syncService: localSyncService,
              toolDispatcher: localToolDispatcher.dispatch,
              labelsRepository: localLabelsRepository,
            );
            final upserts = <AgentDomainEntity>[];
            var persisted = makeTestChangeSet(items: scenario.items);

            when(() => localSyncService.repository).thenReturn(localRepository);
            when(
              () => localRepository.getEntity(persisted.id),
            ).thenAnswer((_) async => persisted);
            when(
              () => localSyncService.upsertEntity(any()),
            ).thenAnswer((invocation) async {
              final entity =
                  invocation.positionalArguments.first as AgentDomainEntity;
              upserts.add(entity);
              if (entity is ChangeSetEntity) {
                persisted = entity;
              }
            });

            await withClock(testClock, () async {
              final applied = await localService.rejectItem(
                persisted,
                0,
                reason: 'generated rejection',
              );

              expect(applied, scenario.shouldApply, reason: '$scenario');
              expect(
                persisted.items.map((item) => item.status),
                scenario.expectedStatuses,
                reason: '$scenario',
              );

              final decisions = upserts.whereType<ChangeDecisionEntity>();
              expect(
                decisions.length,
                scenario.expectedDecisionCount,
                reason: '$scenario',
              );
              for (final decision in decisions) {
                expect(decision.verdict, ChangeDecisionVerdict.rejected);
                expect(decision.rejectionReason, 'generated rejection');
              }

              if (scenario.shouldApply) {
                expect(
                  persisted.status,
                  scenario.expectedSetStatus,
                  reason: '$scenario',
                );
                expect(
                  persisted.resolvedAt,
                  scenario.expectedSetStatus == ChangeSetStatus.resolved
                      ? testClock.now()
                      : null,
                  reason: '$scenario',
                );
              } else {
                expect(upserts, isEmpty, reason: '$scenario');
              }

              verifyNever(
                () => localToolDispatcher.dispatch(any(), any(), any()),
              );
              verifyNever(
                () => localLabelsRepository.suppressLabelOnTask(
                  taskId: any(named: 'taskId'),
                  labelId: any(named: 'labelId'),
                ),
              );
            });
          },
          tags: 'glados',
        );
      });
    });

    group('confirmAll', () {
      test('confirms all pending items and returns results', () async {
        final changeSet = makeChangeSetWith();
        persistUpsertedChangeSets(changeSet);

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'Done',
          ),
        );

        await withClock(testClock, () async {
          final results = await service.confirmAll(changeSet);

          expect(results, hasLength(2));
          expect(results[0].success, isTrue);
          expect(results[1].success, isTrue);

          // Verify two tool dispatches happened.
          verify(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).called(2);
        });
      });

      test('skips already-resolved items', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 60},
              humanSummary: 'Already confirmed',
              status: ChangeItemStatus.confirmed,
            ),
            ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'Pending'},
              humanSummary: 'Still pending',
            ),
          ],
        );

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'Done',
          ),
        );

        when(
          () => mockRepository.getEntity(changeSet.id),
        ).thenAnswer((_) async => changeSet);

        await withClock(testClock, () async {
          final results = await service.confirmAll(changeSet);

          // Only one pending item should be confirmed.
          expect(results, hasLength(1));
          verify(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).called(1);
        });
      });
      test('leaves a status change pending for its own confirm', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: TaskAgentToolNames.setTaskStatus,
              args: {'status': 'DONE'},
              humanSummary: 'Set status to DONE',
            ),
            ChangeItem(
              toolName: TaskAgentToolNames.setTaskTitle,
              args: {'title': 'Pending'},
              humanSummary: 'Still pending',
            ),
          ],
        );
        final stored = persistUpsertedChangeSets(changeSet);
        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(success: true, output: 'Done'),
        );

        await withClock(testClock, () async {
          final results = await service.confirmAll(changeSet);

          expect(results, hasLength(1));
          final dispatched = verify(
            () => mockToolDispatcher.dispatch(captureAny(), any(), any()),
          ).captured;
          expect(dispatched, [TaskAgentToolNames.setTaskTitle]);
          expect(
            stored().items.map((i) => i.status),
            [ChangeItemStatus.pending, ChangeItemStatus.confirmed],
          );
        });
      });

      test('returns empty when no items are pending', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 60},
              humanSummary: 'Already confirmed',
              status: ChangeItemStatus.confirmed,
            ),
            ChangeItem(
              toolName: 'set_task_title',
              args: {'title': 'Rejected'},
              humanSummary: 'Already rejected',
              status: ChangeItemStatus.rejected,
            ),
          ],
        );

        await withClock(testClock, () async {
          final results = await service.confirmAll(changeSet);

          expect(results, isEmpty);
          verifyNever(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          );
          verifyNever(
            () => mockSyncService.upsertEntity(any()),
          );
        });
      });

      test('handles null repo re-read gracefully', () async {
        final changeSet = makeChangeSetWith();

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'Done',
          ),
        );

        // getEntity returns null — confirmAll should still proceed
        // using the passed-in changeSet.
        when(
          () => mockRepository.getEntity(changeSet.id),
        ).thenAnswer((_) async => null);

        await withClock(testClock, () async {
          final results = await service.confirmAll(changeSet);

          // Both items confirmed (second iteration uses original changeSet
          // since repo returned null).
          expect(results, hasLength(2));
        });
      });
    });

    group('placeholder ID resolution', () {
      test(
        'confirmItem resolves placeholder targetTaskId for migration items',
        () async {
          // Create a change set with a create_follow_up_task item followed by
          // a migrate_checklist_item that references a placeholder.
          const placeholderId = 'placeholder-uuid-001';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Follow-Up',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create follow-up task',
              ),
              ChangeItem(
                toolName: 'migrate_checklist_item',
                args: {
                  'id': 'item-001',
                  'title': 'Buy milk',
                  'targetTaskId': placeholderId,
                },
                humanSummary: 'Migrate "Buy milk"',
              ),
            ],
          );

          // First call: create_follow_up_task succeeds with actual ID.
          when(
            () => mockToolDispatcher.dispatch(
              'create_follow_up_task',
              any(),
              any(),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Created follow-up',
              mutatedEntityId: 'actual-task-id-999',
            ),
          );

          // Second call: migrate_checklist_item with resolved targetTaskId.
          when(
            () => mockToolDispatcher.dispatch(
              'migrate_checklist_item',
              any(),
              any(),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Migrated item',
            ),
          );

          persistUpsertedChangeSets(changeSet);

          await withClock(testClock, () async {
            final results = await service.confirmAll(changeSet);

            expect(results, hasLength(2));
            expect(results[0].success, isTrue);
            expect(results[1].success, isTrue);

            // Verify the migration dispatch received the resolved ID.
            final migrateCapture = verify(
              () => mockToolDispatcher.dispatch(
                'migrate_checklist_item',
                captureAny(),
                any(),
              ),
            ).captured;

            final migrateArgs = migrateCapture[0] as Map<String, dynamic>;
            expect(migrateArgs['targetTaskId'], 'actual-task-id-999');
          });
        },
      );

      test(
        'confirmItem returns failure for unresolved migration placeholder',
        () async {
          // Migration item with a create_follow_up_task that hasn't been
          // confirmed yet. The placeholder is in _resolvedIds = {}, so
          // confirmItem should return a clear error without dispatching.
          const placeholderId = 'unresolved-placeholder';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Pending Task',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create pending task',
              ),
              ChangeItem(
                toolName: 'migrate_checklist_item',
                args: {
                  'id': 'item-002',
                  'title': 'Walk dog',
                  'targetTaskId': placeholderId,
                },
                humanSummary: 'Migrate "Walk dog"',
              ),
            ],
          );

          await withClock(testClock, () async {
            // Confirm the migration item (index 1), not the create item.
            final result = await service.confirmItem(changeSet, 1);

            expect(result.success, isFalse);
            expect(
              result.output,
              contains('target task has not been created yet'),
            );
            expect(
              result.errorMessage,
              'Unresolved placeholder targetTaskId',
            );

            // No dispatch should have been attempted.
            verifyNever(
              () => mockToolDispatcher.dispatch(any(), any(), any()),
            );
          });
        },
      );

      test(
        'captureResolvedId stores mapping from placeholder to actual ID',
        () async {
          const placeholderId = 'placeholder-002';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Task B',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create task B',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Created',
              mutatedEntityId: 'resolved-id-002',
            ),
          );

          await withClock(testClock, () async {
            await service.confirmItem(changeSet, 0);

            // Now confirm a migration item that references the placeholder.
            final migrationSet = makeTestChangeSet(
              id: 'cs-002',
              items: const [
                ChangeItem(
                  toolName: 'migrate_checklist_item',
                  args: {
                    'id': 'item-005',
                    'title': 'Test item',
                    'targetTaskId': placeholderId,
                  },
                  humanSummary: 'Migrate test item',
                ),
              ],
            );

            when(
              () => mockRepository.getEntity('cs-002'),
            ).thenAnswer((_) async => null);

            when(
              () => mockToolDispatcher.dispatch(
                'migrate_checklist_item',
                any(),
                any(),
              ),
            ).thenAnswer(
              (_) async => const ToolExecutionResult(
                success: true,
                output: 'Migrated',
              ),
            );

            await service.confirmItem(migrationSet, 0);

            // Verify the resolved ID was used.
            final captured = verify(
              () => mockToolDispatcher.dispatch(
                'migrate_checklist_item',
                captureAny(),
                any(),
              ),
            ).captured;

            final args = captured[0] as Map<String, dynamic>;
            expect(args['targetTaskId'], 'resolved-id-002');
          });
        },
      );

      test(
        'persists resolved targetTaskId to sibling migration items',
        () async {
          const placeholderId = 'placeholder-persist';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Persist Task',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create persist task',
              ),
              ChangeItem(
                toolName: 'migrate_checklist_item',
                args: {
                  'id': 'item-010',
                  'title': 'Migrate me',
                  'targetTaskId': placeholderId,
                },
                humanSummary: 'Migrate "Migrate me"',
              ),
            ],
          );

          final upsertedEntities = <AgentDomainEntity>[];
          when(
            () => mockSyncService.upsertEntity(any()),
          ).thenAnswer((invocation) async {
            upsertedEntities.add(
              invocation.positionalArguments[0] as AgentDomainEntity,
            );
          });

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Created follow-up',
              mutatedEntityId: 'actual-persist-id',
            ),
          );

          await withClock(testClock, () async {
            await service.confirmItem(changeSet, 0);
          });

          // Find the change set upsert that updated sibling args.
          final persistedSets = upsertedEntities
              .whereType<ChangeSetEntity>()
              .toList();

          // The last change set upsert should have the migration item's
          // targetTaskId resolved.
          final lastSet = persistedSets.last;
          final migrationItem = lastSet.items.firstWhere(
            (i) => i.toolName == 'migrate_checklist_item',
          );
          expect(
            migrationItem.args['targetTaskId'],
            'actual-persist-id',
            reason:
                'Sibling migration items should be updated with '
                'the actual task ID',
          );
        },
      );

      test(
        'new service instance confirms migration items with '
        'already-resolved args',
        () async {
          // Simulate a service restart: migration items have already been
          // updated with the real targetTaskId by _persistResolvedIdToSiblings.
          const realTaskId = 'real-task-id-999';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Already Created',
                  '_placeholderTaskId': 'old-placeholder',
                },
                humanSummary: 'Create task',
                status: ChangeItemStatus.confirmed,
              ),
              ChangeItem(
                toolName: 'migrate_checklist_item',
                args: {
                  'id': 'item-020',
                  'title': 'Already resolved',
                  'targetTaskId': realTaskId,
                },
                humanSummary: 'Migrate "Already resolved"',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(
              'migrate_checklist_item',
              any(),
              any(),
            ),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Migrated',
            ),
          );

          // Fresh service instance — _resolvedIds is empty.
          final freshService = ChangeSetConfirmationService(
            syncService: mockSyncService,
            toolDispatcher: mockToolDispatcher.dispatch,
            labelsRepository: mockLabelsRepository,
          );

          await withClock(testClock, () async {
            final result = await freshService.confirmItem(changeSet, 1);

            expect(
              result.success,
              isTrue,
              reason: 'Should dispatch with the already-resolved real ID',
            );

            final captured = verify(
              () => mockToolDispatcher.dispatch(
                'migrate_checklist_item',
                captureAny(),
                any(),
              ),
            ).captured;

            final args = captured[0] as Map<String, dynamic>;
            expect(args['targetTaskId'], realTaskId);
          });
        },
      );
    });

    // A dispatch is recorded before its claim and cleared once its outcome
    // is written, so that one the app died in is finished at the next start
    // (`specs/tla/ChangeDispatchRecovery.tla`, DispatchIntent).
    group('interrupted dispatches', () {
      late SettingsDb settingsDb;
      late ChangeDispatchIntents intents;

      setUp(() {
        settingsDb = SettingsDb(inMemoryDatabase: true);
        intents = ChangeDispatchIntents(
          scope: 'task',
          settingsDb: settingsDb,
        );
      });
      tearDown(() => settingsDb.close());

      ChangeSetConfirmationService recording(
        AgentToolDispatch dispatch, {
        ConfirmedDecisionCallback? onConfirmedDecision,
      }) => ChangeSetConfirmationService(
        syncService: mockSyncService,
        toolDispatcher: dispatch,
        labelsRepository: mockLabelsRepository,
        domainLogger: mockDomainLogger,
        onConfirmedDecision: onConfirmedDecision,
        dispatchIntents: intents,
      );

      Future<ToolExecutionResult> applied(
        String toolName,
        Map<String, dynamic> args,
        String taskId,
      ) async => const ToolExecutionResult(success: true, output: 'Applied');

      group('choices made on a review card (ADR 0187)', () {
        const proposal = ChangeItem(
          toolName: 'propose_document',
          args: {
            'newTitle': 'Roll-call prompt',
            'request': 'Write it.',
            'skillId': 'skill-general',
            'modelId': 'model-old',
          },
          humanSummary: 'Write document "Roll-call prompt"',
        );

        test(
          'replace only the arguments the tool allows, are claimed with the '
          'item, and a resume dispatches what the user approved',
          () async {
            final changeSet = makeChangeSetWith(items: const [proposal]);
            final stored = persistUpsertedChangeSets(changeSet);
            final interrupted = Completer<Map<String, dynamic>>();
            final dying = recording((toolName, args, taskId) {
              interrupted.complete(args);
              return Completer<ToolExecutionResult>().future;
            });

            unawaited(
              withClock(
                testClock,
                () => dying.confirmItem(
                  changeSet,
                  0,
                  choices: {'skillId': 'skill-prompt-gen', 'modelId': null},
                ),
              ),
            );
            final dispatched = await interrupted.future;

            const chosen = {
              'newTitle': 'Roll-call prompt',
              'request': 'Write it.',
              'skillId': 'skill-prompt-gen',
            };
            expect(ChangeEffect.takeFrom(dispatched).args, chosen);
            expect(stored().items[0].args, chosen);

            final resumed = <Map<String, dynamic>>[];
            await withClock(
              testClock,
              recording((toolName, args, taskId) async {
                resumed.add(args);
                return applied(toolName, args, taskId);
              }).resumeInterrupted,
            );
            expect(ChangeEffect.takeFrom(resumed.single).args, chosen);
          },
        );

        test(
          'refuse any other argument before the item is claimed or run',
          () async {
            final changeSet = makeChangeSetWith(items: const [proposal]);
            final stored = persistUpsertedChangeSets(changeSet);
            var dispatches = 0;
            final service = recording((toolName, args, taskId) async {
              dispatches++;
              return applied(toolName, args, taskId);
            });

            await expectLater(
              withClock(
                testClock,
                () => service.confirmItem(
                  changeSet,
                  0,
                  choices: {'request': 'Something else entirely.'},
                ),
              ),
              throwsArgumentError,
            );

            expect(dispatches, 0);
            expect(stored().items[0].status, ChangeItemStatus.pending);
            expect(await intents.pending(), isEmpty);
          },
        );
      });

      test('a dispatch is recorded while its tool runs and cleared once '
          'applied', () async {
        final changeSet = makeChangeSetWith();
        final stored = persistUpsertedChangeSets(changeSet);
        Map<String, ChangeDispatch?>? whileRunning;
        final service = recording((toolName, args, taskId) async {
          whileRunning = await intents.pending();
          return applied(toolName, args, taskId);
        });

        await withClock(testClock, () => service.confirmItem(changeSet, 1));

        expect(whileRunning!.values, [
          (changeSetId: changeSet.id, itemIndex: 1),
        ]);
        expect(await intents.pending(), isEmpty);
        expect(stored().items[1].status, ChangeItemStatus.confirmed);
      });

      test(
        'a failed dispatch puts its item back and clears its record',
        () async {
          final changeSet = makeChangeSetWith();
          final stored = persistUpsertedChangeSets(changeSet);
          final service = recording(
            (toolName, args, taskId) async => const ToolExecutionResult(
              success: false,
              output: 'Error',
              errorMessage: 'failed',
            ),
          );

          await withClock(testClock, () => service.confirmItem(changeSet, 0));

          expect(stored().items[0].status, ChangeItemStatus.pending);
          expect(await intents.pending(), isEmpty);
        },
      );

      test('a confirmation that loses its claim leaves the record to the '
          'one that won it', () async {
        final changeSet = makeChangeSetWith();
        persistUpsertedChangeSets(changeSet);
        final running = Completer<void>();
        final release = Completer<ToolExecutionResult>();
        var dispatches = 0;
        final service = recording((toolName, args, taskId) {
          dispatches++;
          running.complete();
          return release.future;
        });

        // Two confirmations of the item, both reading it pending: one claims
        // it and runs its tool, the other loses the claim.
        final results = withClock(
          testClock,
          () => Future.wait([
            service.confirmItem(changeSet, 0),
            service.confirmItem(changeSet, 0),
          ]),
        );
        await running.future;
        await pumpEventQueue();

        // The winner's tool is still running: its dispatch stays recorded.
        expect(await intents.pending(), hasLength(1));

        release.complete(
          const ToolExecutionResult(success: true, output: 'Applied'),
        );
        final [first, second] = await results;
        expect(
          [first.errorMessage, second.errorMessage],
          contains('Concurrent change set update detected'),
        );
        expect(dispatches, 1);
        expect(await intents.pending(), isEmpty);
      });

      test("a chat set's dispatch, carrying the user's approval, is not "
          'recorded', () async {
        final changeSet = makeChangeSetWith().copyWith(
          id: 'query-chat:question:actions',
          runKey: 'query-chat:question',
        );
        persistUpsertedChangeSets(changeSet);
        Map<String, ChangeDispatch?>? whileRunning;
        final service = recording((toolName, args, taskId) async {
          whileRunning = await intents.pending();
          return applied(toolName, args, taskId);
        });

        await withClock(testClock, () => service.confirmItem(changeSet, 0));

        expect(whileRunning, isEmpty);
      });

      test('an app that died mid-dispatch has it finished at the next start, '
          'under the same effect, once', () async {
        final changeSet = makeChangeSetWith();
        final stored = persistUpsertedChangeSets(changeSet);
        // The first run's tool never returns: the app dies inside it.
        final interrupted = Completer<Map<String, dynamic>>();
        final dying = recording((toolName, args, taskId) {
          interrupted.complete(args);
          return Completer<ToolExecutionResult>().future;
        });
        unawaited(withClock(testClock, () => dying.confirmItem(changeSet, 0)));
        final interruptedArgs = await interrupted.future;
        expect(stored().items[0].status, ChangeItemStatus.confirmed);

        final resumed = <(String, Map<String, dynamic>, String)>[];
        final hooks = <ChangeDecisionEntity>[];
        final restarted = recording(
          (toolName, args, taskId) async {
            resumed.add((toolName, args, taskId));
            return applied(toolName, args, taskId);
          },
          onConfirmedDecision: ({
            required changeSet,
            required item,
            required decision,
          }) async => hooks.add(decision),
        );

        await withClock(testClock, restarted.resumeInterrupted);

        expect(resumed, hasLength(1));
        final (toolName, args, taskId) = resumed.single;
        expect(
          (toolName, taskId),
          (changeSet.items[0].toolName, changeSet.taskId),
        );
        // The same arguments, marked as resumed rather than begun by a
        // gesture: a tool whose effect costs money starts nothing new.
        expect(
          {...args}..remove(ChangeEffect.resumedArg),
          interruptedArgs,
        );
        expect(args[ChangeEffect.resumedArg], isTrue);
        expect(interruptedArgs, isNot(contains(ChangeEffect.resumedArg)));
        expect(
          resumed.single.$2[ChangeEffect.keyArg],
          changeSet.items[0].effectKeyIn(changeSet.id, 0),
        );
        expect(stored().items[0].status, ChangeItemStatus.confirmed);
        expect(await intents.pending(), isEmpty);
        // The decision was persisted with the claim; its hook ran in the
        // run that died or not at all.
        expect(hooks, isEmpty);

        await withClock(testClock, restarted.resumeInterrupted);
        expect(resumed, hasLength(1));
      });

      for (final (name, status) in [
        ('never claimed', ChangeItemStatus.pending),
        ('rejected since', ChangeItemStatus.rejected),
        ('retracted since', ChangeItemStatus.retracted),
      ]) {
        test('a recorded dispatch whose item was $name is dropped, not '
            'run', () async {
          final changeSet = makeChangeSetWith();
          persistUpsertedChangeSets(
            changeSet.copyWith(
              items: [
                changeSet.items[0].copyWith(status: status),
                changeSet.items[1],
              ],
            ),
          );
          await intents.record((changeSetId: changeSet.id, itemIndex: 0));
          var dispatches = 0;
          final service = recording((toolName, args, taskId) async {
            dispatches++;
            return applied(toolName, args, taskId);
          });

          await withClock(testClock, service.resumeInterrupted);

          expect(dispatches, 0);
          expect(await intents.pending(), isEmpty);
        });
      }

      test('a recorded dispatch of a missing set, a missing item or an '
          'unreadable key is dropped, not run', () async {
        final changeSet = makeChangeSetWith();
        persistUpsertedChangeSets(changeSet);
        await intents.record((changeSetId: 'gone', itemIndex: 0));
        await intents.record((changeSetId: changeSet.id, itemIndex: 2));
        await settingsDb.saveSettingsItem(
          '${ChangeDispatchIntents.keyPrefix}task:unreadable',
          '',
        );
        var dispatches = 0;
        final service = recording((toolName, args, taskId) async {
          dispatches++;
          return applied(toolName, args, taskId);
        });

        await withClock(testClock, service.resumeInterrupted);

        expect(dispatches, 0);
        expect(await intents.pending(), isEmpty);
      });

      test('a resume that cannot read its set keeps the record for the next '
          'start', () async {
        final changeSet = makeChangeSetWith();
        when(
          () => mockRepository.getEntity(changeSet.id),
        ).thenThrow(StateError('database closed'));
        final key = await intents.record((
          changeSetId: changeSet.id,
          itemIndex: 0,
        ));
        final service = recording(applied);

        await withClock(testClock, service.resumeInterrupted);

        expect((await intents.pending()).keys, [key]);
        verify(
          () => mockDomainLogger.error(
            any(),
            any(that: isA<StateError>()),
            message: 'Resuming an interrupted dispatch failed',
            subDomain: any(named: 'subDomain'),
            stackTrace: any(named: 'stackTrace'),
          ),
        ).called(1);
      });

      test('a service without a record resumes nothing', () async {
        await intents.record((changeSetId: 'set', itemIndex: 0));

        await service.resumeInterrupted();

        verifyNever(() => mockRepository.getEntity(any()));
        expect(await intents.pending(), hasLength(1));
      });
    });

    group('domain logging', () {
      test('logs skip message for already-confirmed item', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 120},
              humanSummary: 'Already done',
              status: ChangeItemStatus.confirmed,
            ),
          ],
        );

        await withClock(testClock, () async {
          await service.confirmItem(changeSet, 0);

          verify(
            () => mockDomainLogger.log(
              LogDomain.agentWorkflow,
              any(that: contains('Skipping item 0')),
              subDomain: any(named: 'subDomain'),
            ),
          ).called(1);
        });
      });

      test('logs confirming message without tool argument values', () async {
        const privateSummary =
            'Astro setup is complete via Claude Code with server-side notes';
        const timerId = '550a8331-56f3-11f1-abeb-739703ba5291';
        final changeSet = makeChangeSetWith(
          items: const [
            ChangeItem(
              toolName: TaskAgentToolNames.updateRunningTimer,
              args: {
                'summary': privateSummary,
                'timerId': timerId,
              },
              humanSummary: 'Update running timer text',
            ),
          ],
        );

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: true,
            output: 'Done',
          ),
        );

        await withClock(testClock, () async {
          await service.confirmItem(changeSet, 0);

          final captured =
              verify(
                    () => mockDomainLogger.log(
                      LogDomain.agentWorkflow,
                      captureAny(that: contains('Confirming item 0')),
                      subDomain: any(named: 'subDomain'),
                    ),
                  ).captured.single
                  as String;

          expect(captured, contains('knownArgs=[summary,timerId]'));
          expect(captured, isNot(contains(privateSummary)));
          expect(captured, isNot(contains(timerId)));
          expect(captured, isNot(contains('dispatchArgs')));
        });
      });

      test('logs error when tool dispatch fails', () async {
        final changeSet = makeChangeSetWith();

        when(
          () => mockToolDispatcher.dispatch(any(), any(), any()),
        ).thenAnswer(
          (_) async => const ToolExecutionResult(
            success: false,
            output: 'Task not found',
            errorMessage: 'Task lookup failed',
          ),
        );

        await withClock(testClock, () async {
          await service.confirmItem(changeSet, 0);

          verify(
            () => mockDomainLogger.error(
              LogDomain.agentWorkflow,
              any(
                that: allOf(
                  contains('Tool dispatch failed for item 0'),
                  // errorMessage set, not policy-denied -> toolError kind.
                  contains('failureKind=toolError'),
                ),
              ),
              subDomain: any(named: 'subDomain'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);
        });
      });

      test(
        'logs policyDenied failure kind when dispatch is policy-denied',
        () async {
          final changeSet = makeChangeSetWith();

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: false,
              output: 'Denied by category policy',
              policyDenied: true,
            ),
          );

          await withClock(testClock, () async {
            await service.confirmItem(changeSet, 0);

            verify(
              () => mockDomainLogger.error(
                LogDomain.agentWorkflow,
                any(
                  that: allOf(
                    contains('Tool dispatch failed for item 0'),
                    contains('failureKind=policyDenied'),
                  ),
                ),
                subDomain: any(named: 'subDomain'),
                stackTrace: any(named: 'stackTrace'),
              ),
            ).called(1);
          });
        },
      );

      test('logs skip message for already-rejected item on reject', () async {
        final changeSet = makeTestChangeSet(
          items: const [
            ChangeItem(
              toolName: 'update_task_estimate',
              args: {'minutes': 120},
              humanSummary: 'Already rejected',
              status: ChangeItemStatus.rejected,
            ),
          ],
        );

        await withClock(testClock, () async {
          await service.rejectItem(changeSet, 0);

          verify(
            () => mockDomainLogger.log(
              LogDomain.agentWorkflow,
              any(that: contains('Skipping reject for item 0')),
              subDomain: any(named: 'subDomain'),
            ),
          ).called(1);
        });
      });

      test('logs rejecting message', () async {
        final changeSet = makeChangeSetWith();

        await withClock(testClock, () async {
          await service.rejectItem(changeSet, 0);

          verify(
            () => mockDomainLogger.log(
              LogDomain.agentWorkflow,
              any(that: contains('Rejecting item 0')),
              subDomain: any(named: 'subDomain'),
            ),
          ).called(1);
        });
      });

      test(
        'logs placeholder resolution on successful create_follow_up_task',
        () async {
          const placeholderId = 'placeholder-log-test';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Log Task',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create task',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Created',
              mutatedEntityId: 'actual-id-log',
            ),
          );

          await withClock(testClock, () async {
            await service.confirmItem(changeSet, 0);

            verify(
              () => mockDomainLogger.log(
                LogDomain.agentWorkflow,
                any(that: contains('Captured placeholder resolution')),
                subDomain: any(named: 'subDomain'),
              ),
            ).called(1);
          });
        },
      );

      test(
        'logs cascade-reject for sibling migration items',
        () async {
          const placeholderId = 'placeholder-cascade-log';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Cascade Log',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create task',
              ),
              ChangeItem(
                toolName: 'migrate_checklist_item',
                args: {
                  'id': 'item-cascade',
                  'title': 'Migrate me',
                  'targetTaskId': placeholderId,
                },
                humanSummary: 'Migrate item',
              ),
            ],
          );

          when(
            () => mockRepository.getEntity(changeSet.id),
          ).thenAnswer((_) async => changeSet);

          await withClock(testClock, () async {
            await service.rejectItem(changeSet, 0);

            verify(
              () => mockDomainLogger.log(
                LogDomain.agentWorkflow,
                any(that: contains('Cascade-rejected migration item')),
                subDomain: any(named: 'subDomain'),
              ),
            ).called(1);
          });
        },
      );

      test(
        'logs persisted resolved targetTaskId to siblings',
        () async {
          const placeholderId = 'placeholder-persist-log';
          final changeSet = makeTestChangeSet(
            items: const [
              ChangeItem(
                toolName: 'create_follow_up_task',
                args: {
                  'title': 'Persist Log',
                  '_placeholderTaskId': placeholderId,
                },
                humanSummary: 'Create task',
              ),
              ChangeItem(
                toolName: 'migrate_checklist_item',
                args: {
                  'id': 'item-persist',
                  'title': 'Persist item',
                  'targetTaskId': placeholderId,
                },
                humanSummary: 'Migrate item',
              ),
            ],
          );

          when(
            () => mockToolDispatcher.dispatch(any(), any(), any()),
          ).thenAnswer(
            (_) async => const ToolExecutionResult(
              success: true,
              output: 'Created',
              mutatedEntityId: 'actual-persist-log-id',
            ),
          );

          await withClock(testClock, () async {
            await service.confirmItem(changeSet, 0);

            verify(
              () => mockDomainLogger.log(
                LogDomain.agentWorkflow,
                any(that: contains('Persisted resolved targetTaskId')),
                subDomain: any(named: 'subDomain'),
              ),
            ).called(1);
          });
        },
      );
    });
  });
  // ---------------------------------------------------------------------------
  // Glados property for the PII-safe arg formatter (via public helper).
  // ---------------------------------------------------------------------------
  group('describeArgsForLog — properties', () {
    const safeNames = ['id', 'items', 'labels', 'minutes', 'priority'];

    glados.Glados(
      glados.any.list(glados.IntAnys(glados.any).intInRange(0, 1 << 10)),
      // ignore: avoid_redundant_argument_values
      glados.ExploreConfig(numRuns: 100),
    ).test('counts reconcile and unknown keys never leak', (seeds) {
      final args = <String, dynamic>{};
      final expectedKnown = <String>{};
      for (final (i, seed) in seeds.indexed) {
        if (seed.isEven) {
          final name = safeNames[seed % safeNames.length];
          args[name] = 'value-$seed';
          expectedKnown.add(name);
        } else {
          // Unknown keys carry potentially private content.
          args['secret-note-$i'] = 'user authored text $seed';
        }
      }

      final described = ChangeSetConfirmationService.describeArgsForLog(
        args,
      );

      expect(described, contains('argCount=${args.length}'));
      final sortedKnown = expectedKnown.toList()..sort();
      expect(described, contains('knownArgs=[${sortedKnown.join(',')}]'));
      expect(
        described,
        contains('unknownArgCount=${args.length - sortedKnown.length}'),
      );
      // PII guard: no unknown key (or its value) ever appears.
      expect(described, isNot(contains('secret-note')));
      expect(described, isNot(contains('user authored text')));
    }, tags: 'glados');
  });
}
