import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/features/agents/service/change_dispatch_intents.dart';
import 'package:lotti/features/agents/service/change_item_position.dart';
import 'package:lotti/features/agents/service/change_set_resolution_store.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/services/domain_logging.dart';

/// Dispatch with optional trusted chat approval metadata, outside tool JSON.
typedef ApprovedTaskToolDispatch = Future<ToolExecutionResult> Function(
  String name,
  Map<String, dynamic> args,
  String taskId,
  ChecklistItemProvenance? approval,
);

typedef ConfirmedDecisionCallback = Future<void> Function({
  required ChangeSetEntity changeSet,
  required ChangeItem item,
  required ChangeDecisionEntity decision,
});

typedef ChangeSetResolvedCallback = Future<void> Function(
  ChangeSetEntity changeSet,
);

typedef _ClaimedDecision = ({
  ChangeSetEntity changeSet,
  ChangeDecisionEntity decision,
});

/// Handles user confirmation and rejection of individual change items
/// within a [ChangeSetEntity].
///
/// On confirmation, the corresponding tool call is dispatched via
/// [AgentToolDispatch] and a [ChangeDecisionEntity] is persisted.
/// On rejection, only the decision is persisted (no tool dispatch).
///
/// After each item resolution, the change set's status is updated:
/// - All items resolved → [ChangeSetStatus.resolved]
/// - Some items resolved → [ChangeSetStatus.partiallyResolved]
///
/// Failed confirmations normally revert to [ChangeItemStatus.pending] so the
/// user can retry. A dispatcher can mark a deterministic failure as
/// [ToolExecutionResult.nonRetryable]; such failures are recorded as agent
/// retractions and removed from the open list.
///
/// For task-split workflows, manages cross-item ID resolution:
/// when `create_follow_up_task` succeeds, the placeholder→actual mapping
/// is stored in the [ChangeSetResolutionStore] so subsequent
/// `migrate_checklist_item` items can resolve the target task ID.
class ChangeSetConfirmationService {
  new({
    required this._syncService,
    required this._toolDispatcher,
    required this._labelsRepository,
    this._domainLogger,
    this._onConfirmedDecision,
    this._onChangeSetResolved,
    this.approvedToolDispatcher,
    this._dispatchIntents,
  });

  final AgentSyncService _syncService;
  final AgentToolDispatch _toolDispatcher;
  final ApprovedTaskToolDispatch? approvedToolDispatcher;
  final LabelsRepository _labelsRepository;
  final DomainLogger? _domainLogger;
  final ConfirmedDecisionCallback? _onConfirmedDecision;
  final ChangeSetResolvedCallback? _onChangeSetResolved;

  /// Where this service records the dispatches it has in flight, so that one
  /// the app died in is resumed at the next start ([resumeInterrupted]).
  /// `null` for a service whose dispatches are not resumed.
  final ChangeDispatchIntents? _dispatchIntents;

  static const _sub = 'ChangeSetConfirmation';

  /// Resolution state and persistence side-effects (placeholder→actual ID
  /// capture, sibling propagation, cascade-reject, decision persistence and
  /// the resolved notification), extracted into a standalone collaborator.
  late final ChangeSetResolutionStore _resolution = ChangeSetResolutionStore(
    syncService: _syncService,
    subDomain: _sub,
    domainLogger: _domainLogger,
  );

  /// Confirms the change item the caller saw at [itemIndex] of [changeSet] —
  /// where it sits now, if a merge has moved it, or not at all when it is
  /// gone ([currentIndexOf]) — dispatching its tool call and persisting the
  /// decision.
  ///
  /// Returns the [ToolExecutionResult] from the tool dispatch.
  ///
  /// [onClaimed], when given, learns the effect key the item was claimed and
  /// dispatched under — read from the persisted set, which may have moved on
  /// from [changeSet] (an Undo on another device rekeys it). An Undo that
  /// remembers this confirmation names it by that key (ADR 0097).
  ///
  /// [choices], what the user changed on the item's review card, are
  /// claimed with the item, so a resumed dispatch runs what was approved
  /// ([AgentToolRegistry.withChoices], ADR 0187).
  Future<ToolExecutionResult> confirmItem(
    ChangeSetEntity changeSet,
    int itemIndex, {
    void Function(String effectKey)? onClaimed,
    Map<String, Object?>? choices,
  }) => _confirmItem(
    changeSet,
    itemIndex,
    ChecklistApprovalMode.individual,
    onClaimed: onClaimed,
    choices: choices,
  );

  Future<ToolExecutionResult> _confirmItem(
    ChangeSetEntity changeSet,
    int seenIndex,
    ChecklistApprovalMode approvalMode, {
    void Function(String effectKey)? onClaimed,
    Map<String, Object?>? choices,
  }) async {
    // Re-read persisted state to guard against stale snapshots from the
    // caller (e.g. rapid repeated taps or concurrent clients), and find the
    // item the caller saw, which a merge may have moved.
    final current = await _resolution.freshChangeSet(changeSet);
    final itemIndex = currentIndexOf(changeSet, seenIndex, current);

    if (itemIndex < 0 || itemIndex >= current.items.length) {
      return const ToolExecutionResult(
        success: false,
        output: 'Invalid change item index',
        errorMessage: 'Item index out of range',
      );
    }

    final item = current.items[itemIndex];

    if (item.status != ChangeItemStatus.pending) {
      _domainLogger?.log(
        LogDomain.agentWorkflow,
        'Skipping item $itemIndex (${item.toolName}) — already '
        '${item.status.name}',
        subDomain: _sub,
      );
      return ToolExecutionResult(
        success: false,
        output: 'Item already ${item.status.name}',
        errorMessage: 'Item is not pending',
      );
    }

    // For migration items, resolve the placeholder targetTaskId before
    // dispatch.
    final migratedArgs = _resolveArgsIfNeeded(item, current);
    if (migratedArgs == null) {
      // Resolution failed — target task not yet created.
      return const ToolExecutionResult(
        success: false,
        output:
            'Error: target task has not been created yet. '
            'Confirm the follow-up task first.',
        errorMessage: 'Unresolved placeholder targetTaskId',
      );
    }
    final resolvedArgs = AgentToolRegistry.withChoices(
      item.toolName,
      migratedArgs,
      choices,
    );
    // The claim below is local: another device that has not synced yet can
    // claim and dispatch the same item. The dispatch therefore names the
    // item's effect — the same on every device — so the tool applies it once
    // however often it runs: a created entity gets an id derived from the
    // key, and a field is set only while it holds the value the proposal was
    // made against — the task's, or the edited entity's (ADR 0075, 0097).
    final dispatchArgs = ChangeEffect(
      key: item.effectKeyIn(current.id, itemIndex),
      base: item.base,
      targetBase: item.targetBase,
    ).addTo(resolvedArgs);

    _domainLogger?.log(
      LogDomain.agentWorkflow,
      'Confirming item $itemIndex (${item.toolName}) in change set '
      '${DomainLogger.sanitizeId(current.id)}, '
      '${describeArgsForLog(resolvedArgs)}',
      subDomain: _sub,
    );

    final isChat =
        current.id == '${current.runKey}:actions' &&
        current.runKey.startsWith('query-chat:');
    final approvalHost = isChat && approvedToolDispatcher != null
        ? await _syncService.localHost()
        : null;

    // 0. Record the dispatch before the claim, so that an app dying between
    //    the claim and the dispatch's outcome resumes it at its next start
    //    (resumeInterrupted; `specs/tla/ChangeDispatchRecovery.tla`,
    //    DispatchIntent). A chat set's dispatch carries the user's approval,
    //    which only this caller can give, and is not resumed.
    final intentKey = isChat
        ? null
        : await _dispatchIntents?.record((
            changeSetId: current.id,
            itemIndex: itemIndex,
          ));

    // 1. Claim the item — an atomic pending -> confirmed compare-and-swap —
    //    and persist the decision BEFORE dispatching the tool, in one
    //    transaction: a failed decision write rolls the claim back instead
    //    of stranding the item confirmed but never applied. Of two
    //    concurrent confirms only one claims the item; the other stops here
    //    instead of applying the change a second time. And if the process
    //    dies after a successful dispatch, the item is not left pending to
    //    be re-executed on retry.
    //    A migration resolved from the in-memory placeholder mapping is
    //    claimed with its resolved target, so the follow-up task's sibling
    //    rewrite leaves the claimed item alone.
    final claim = await _claimDecision(
      current,
      itemIndex,
      decided: ChangeItemStatus.confirmed,
      verdict: ChangeDecisionVerdict.confirmed,
      args: identical(resolvedArgs, item.args) ? null : resolvedArgs,
    );
    if (claim == null) {
      // The record names the item, not this call: the confirmation that won
      // the claim recorded it too and clears it once its outcome is written.
      // A claim lost to another device leaves it to the next start, which
      // drops it or finishes that device's dispatch here, idempotently.
      return const ToolExecutionResult(
        success: false,
        output: 'Change item is no longer pending',
        errorMessage: 'Concurrent change set update detected',
      );
    }
    final (changeSet: confirmedSet, :decision) = claim;
    onClaimed?.call(item.effectKeyIn(current.id, itemIndex));

    final approval = approvalHost == null
        ? null
        : ChecklistItemProvenance(
            approvedBy: 'user',
            approvalHost: approvalHost,
            approvedAt: decision.createdAt,
            approvalMode: approvalMode,
            originatingMessageId: current.runKey.substring(
              'query-chat:'.length,
            ),
            conversationId: current.threadId,
            changeSetId: current.id,
            decisionId: decision.id,
            agentId: current.agentId,
          );
    return _dispatchClaimed(
      current: current,
      confirmedSet: confirmedSet,
      itemIndex: itemIndex,
      dispatchArgs: dispatchArgs,
      decision: decision,
      approval: approval,
      intentKey: intentKey,
    );
  }

  /// Finishes every dispatch of this service that the app died in the
  /// middle of: one recorded ([ChangeDispatchIntents]) whose item is still
  /// confirmed is dispatched again — the tools are idempotent per item, and
  /// a create-style tool completes what an earlier run left
  /// (`specs/tla/ChangeDispatchRecovery.tla`) — and one whose item is no
  /// longer confirmed (the claim never landed, or the outcome was written)
  /// is dropped. Runs once at startup; a resume that throws is logged and
  /// kept for the next start.
  Future<void> resumeInterrupted() async {
    final intents = _dispatchIntents;
    if (intents == null) return;
    for (final MapEntry(:key, value: dispatch)
        in (await intents.pending()).entries) {
      try {
        final changeSet = dispatch == null
            ? null
            : await _syncService.repository.getEntity(dispatch.changeSetId);
        if (dispatch == null ||
            changeSet is! ChangeSetEntity ||
            dispatch.itemIndex >= changeSet.items.length ||
            changeSet.items[dispatch.itemIndex].status !=
                ChangeItemStatus.confirmed) {
          await intents.clear(key);
          continue;
        }
        final item = changeSet.items[dispatch.itemIndex];
        _domainLogger?.log(
          LogDomain.agentWorkflow,
          'Resuming the interrupted dispatch of item ${dispatch.itemIndex} '
          '(${item.toolName}) in change set '
          '${DomainLogger.sanitizeId(changeSet.id)}',
          subDomain: _sub,
        );
        // The claim stored the item's resolved arguments.
        await _dispatchClaimed(
          current: changeSet,
          confirmedSet: changeSet,
          itemIndex: dispatch.itemIndex,
          // Not a gesture: a paid tool stores what it has, starts nothing.
          dispatchArgs: ChangeEffect(
            key: item.effectKeyIn(changeSet.id, dispatch.itemIndex),
            base: item.base,
            targetBase: item.targetBase,
            resumed: true,
          ).addTo(item.args),
          decision: null,
          approval: null,
          intentKey: key,
        );
      } catch (error, stackTrace) {
        _domainLogger?.error(
          LogDomain.agentWorkflow,
          error,
          message: 'Resuming an interrupted dispatch failed',
          subDomain: _sub,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<void> _clearIntent(String? key) async {
    if (key != null) await _dispatchIntents?.clear(key);
  }

  /// Dispatches the tool of the claimed item at [itemIndex] and writes the
  /// outcome: on failure the item reverts to pending or is retracted, on
  /// success the resolved id reaches its siblings and the confirmed-decision
  /// hook runs (when there is a [decision]: a resumed dispatch has none in
  /// hand). The recorded dispatch [intentKey] is cleared once the outcome is
  /// written.
  Future<ToolExecutionResult> _dispatchClaimed({
    required ChangeSetEntity current,
    required ChangeSetEntity confirmedSet,
    required int itemIndex,
    required Map<String, dynamic> dispatchArgs,
    required ChangeDecisionEntity? decision,
    required ChecklistItemProvenance? approval,
    required String? intentKey,
  }) async {
    final item = current.items[itemIndex];

    // 2. Execute the tool call. If dispatch fails, either revert the status
    //    back to pending so the user can retry, or retract non-retryable stale
    //    proposals that can never succeed with their immutable arguments.
    //    Either write moves only this item, and only while it is still the
    //    `confirmed` this claim made it, so it cannot put back a sibling that
    //    was decided while the tool ran.
    late final ToolExecutionResult result;
    try {
      result = approvedToolDispatcher == null
          ? await _toolDispatcher(item.toolName, dispatchArgs, current.taskId)
          : await approvedToolDispatcher!(
              item.toolName,
              dispatchArgs,
              current.taskId,
              approval,
            );
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        message: 'Tool dispatch threw for item $itemIndex (${item.toolName})',
        subDomain: _sub,
        stackTrace: stackTrace,
      );
      result = ToolExecutionResult(
        success: false,
        output: 'Error: failed to apply ${item.toolName}',
        errorMessage: 'Tool dispatch failed (${error.runtimeType})',
      );
    }

    if (!result.success) {
      final shouldAutoRetract = result.nonRetryable;
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        'Tool dispatch failed for item $itemIndex (${item.toolName}): '
        'failureKind=${_failureKindForLog(result)} — '
        '${shouldAutoRetract ? 'auto-retracting' : 'reverting to pending'}',
        subDomain: _sub,
      );
      if (shouldAutoRetract) {
        // The retraction is recorded only if the item was still ours to
        // retract — in the same transaction, so an item reopened meanwhile
        // is not left pending beside a decision saying it was retracted.
        final retractedSet = await _syncService.runInTransaction(() async {
          final retracted = await _resolution.transitionChangeSetItem(
            confirmedSet,
            itemIndex,
            from: const {ChangeItemStatus.confirmed},
            to: ChangeItemStatus.retracted,
            observed: confirmedSet.items[itemIndex],
          );
          if (retracted == null) return null;
          await _resolution.persistDecision(
            changeSet: current,
            itemIndex: itemIndex,
            toolName: item.toolName,
            verdict: ChangeDecisionVerdict.retracted,
            actor: DecisionActor.agent,
            retractionReason: _failedConfirmationRetractionReason(
              item,
              result,
            ),
            humanSummary: item.humanSummary,
            args: item.args,
          );
          return retracted;
        });
        if (retractedSet == null) {
          _domainLogger?.error(
            LogDomain.agentWorkflow,
            'Failed to mark item $itemIndex (${item.toolName}) as retracted '
            'after dispatch failure',
            subDomain: _sub,
          );
          return const ToolExecutionResult(
            success: false,
            output: 'Error: failed to retract stale proposal',
            errorMessage: 'Failed to update failed confirmation status',
          );
        }

        await _clearIntent(intentKey);
        await _resolution.notifyChangeSetResolved(
          retractedSet,
          _onChangeSetResolved,
        );
      } else {
        final revertedSet = await _resolution.transitionChangeSetItem(
          confirmedSet,
          itemIndex,
          from: const {ChangeItemStatus.confirmed},
          to: ChangeItemStatus.pending,
          observed: confirmedSet.items[itemIndex],
        );
        if (revertedSet == null) {
          _domainLogger?.error(
            LogDomain.agentWorkflow,
            'Failed to revert item $itemIndex (${item.toolName}) to pending '
            'after dispatch failure',
            subDomain: _sub,
          );
          return const ToolExecutionResult(
            success: false,
            output: 'Error: failed to revert proposal after dispatch failure',
            errorMessage: 'Failed to update failed confirmation status',
          );
        }
        await _clearIntent(intentKey);
      }
      return result;
    }

    // 3. After successful create_follow_up_task, store the placeholder→actual
    //    mapping for subsequent migration items and persist the resolved ID
    //    into sibling migration items so a service restart doesn't lose it.
    _resolution.captureResolvedId(item, result);
    await _resolution.persistResolvedIdToSiblings(item, result, current);

    if (_onConfirmedDecision != null && decision != null) {
      try {
        await _onConfirmedDecision(
          changeSet: current,
          item: item,
          decision: decision,
        );
      } catch (e, s) {
        // The change has already been applied. Reverting the item to
        // pending would invite a retry that applies it a second time, so it
        // stays confirmed and the bookkeeping failure is only logged.
        _domainLogger?.error(
          LogDomain.agentWorkflow,
          e,
          message:
              'Post-confirmation handling failed for item $itemIndex '
              '(${item.toolName}) — the change was applied and stays '
              'confirmed',
          subDomain: _sub,
          stackTrace: s,
        );
      }
    }

    await _clearIntent(intentKey);
    await _resolution.notifyChangeSetResolved(
      confirmedSet,
      _onChangeSetResolved,
    );

    return result;
  }

  /// Claims and records a decision atomically. A transaction can throw after
  /// committing when its sync outbox flush fails. The newly minted decision ID
  /// is this caller's commit witness: only if it survived may this caller
  /// continue dispatch or rejection side-effects. Another caller's confirmed
  /// status alone would not prove ownership. A rollback leaves no witness and
  /// propagates the original failure without applying anything.
  Future<_ClaimedDecision?> _claimDecision(
    ChangeSetEntity current,
    int itemIndex, {
    required ChangeItemStatus decided,
    required ChangeDecisionVerdict verdict,
    String? rejectionReason,
    Map<String, dynamic>? args,
  }) async {
    _ClaimedDecision? candidate;
    try {
      return await _syncService.runInTransaction(() async {
        final claimed = await _resolution.claimChangeSetItem(
          current,
          itemIndex,
          decided: decided,
          args: args,
        );
        if (claimed == null) return null;
        final item = current.items[itemIndex];
        final decision = await _resolution.persistDecision(
          changeSet: current,
          itemIndex: itemIndex,
          toolName: item.toolName,
          verdict: verdict,
          rejectionReason: rejectionReason,
          humanSummary: item.humanSummary,
          args: item.args,
        );
        return candidate = (changeSet: claimed, decision: decision);
      });
    } catch (error, stackTrace) {
      final claim = candidate;
      if (claim == null ||
          await _syncService.repository.getEntity(claim.decision.id)
              is! ChangeDecisionEntity) {
        rethrow;
      }
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        message:
            'Decision committed despite a post-commit failure; '
            'continuing item $itemIndex (${verdict.name})',
        subDomain: _sub,
        stackTrace: stackTrace,
      );
      return claim;
    }
  }

  static String _failedConfirmationRetractionReason(
    ChangeItem item,
    ToolExecutionResult result,
  ) {
    final detail = (result.errorMessage?.trim().isNotEmpty ?? false)
        ? result.errorMessage!.trim()
        : result.output.trim();
    if (detail.isEmpty) {
      return 'Confirmed ${item.toolName} proposal failed while applying.';
    }
    return 'Confirmed ${item.toolName} proposal failed while applying: '
        '$detail';
  }

  /// Puts the decided item the caller saw at [seenIndex] of [changeSet]
  /// ([currentIndexOf]) back to [ChangeItemStatus.pending] — the user's Undo
  /// on a confirmed or rejected proposal — and neutralises the verdict that
  /// stood for it: the newest user decision for the item is rewritten in
  /// place as [ChangeDecisionVerdict.deferred], dated now so the rewrite wins
  /// last-writer-wins on other devices (feedback extraction reads verdicts
  /// straight off the decisions, so a fresh neutral record next to the old
  /// one would leave the undone verdict training the template). When no
  /// decision can be found — decided on a device that has not synced it —
  /// a fresh deferred decision is recorded instead.
  ///
  /// [revert] undoes whatever a confirmed tool did, and runs first, while
  /// the record still shows the decision: a pending item could be confirmed
  /// meanwhile — on this device or one it syncs to — and its confirmation
  /// would apply the change again beside the effect not yet taken back. If
  /// the revert refuses or throws, nothing has been written: the method
  /// returns `false`, and the effect and the record stay in agreement. After
  /// a revert that succeeded, the item is reopened only while it still holds
  /// the revision read before it; one that moved on meanwhile shows a later
  /// decision, synced from another device, and is left alone.
  /// A reopen that fails after the revert succeeded — the decision read or
  /// the transaction throws — leaves the item confirmed with its effect
  /// already taken back, and the caller's Undo offered again. [revert] must
  /// therefore be idempotent: run again over the state it left, it reports
  /// success, so the retry proceeds to the reopen (ADR 0097).
  /// [effectKey], when given, is the key of the decision [revert] undoes:
  /// the item is reopened only while it still carries that key. An Undo
  /// remembers the decision its own device made, and the item may show a
  /// later one synced from another device — confirmed again after an Undo
  /// there — whose effect [revert] does not know (ADR 0097).
  /// An item reopened with a [revert] gets a new effect key
  /// ([ChangeItemEffect.undoneIn]): its effect is taken back, so the next
  /// confirmation is a new one.
  ///
  /// Returns `false` when the item is out of range, still pending, or
  /// retracted by the agent (nothing of the user's to undo), when [revert]
  /// refused, or when the item changed before it could be reopened.
  Future<bool> reopenItem(
    ChangeSetEntity changeSet,
    int seenIndex, {
    Future<bool> Function()? revert,
    String? effectKey,
  }) async {
    final current = await _resolution.freshChangeSet(changeSet);
    final itemIndex = currentIndexOf(changeSet, seenIndex, current);
    if (itemIndex < 0 || itemIndex >= current.items.length) return false;
    final item = current.items[itemIndex];
    if (item.status != ChangeItemStatus.confirmed &&
        item.status != ChangeItemStatus.rejected) {
      _domainLogger?.log(
        LogDomain.agentWorkflow,
        'Skipping reopen for item $itemIndex (${item.toolName}) — '
        '${item.status.name}',
        subDomain: _sub,
      );
      return false;
    }
    if (effectKey != null &&
        item.effectKeyIn(current.id, itemIndex) != effectKey) {
      _domainLogger?.log(
        LogDomain.agentWorkflow,
        'Skipping reopen for item $itemIndex (${item.toolName}) — it shows '
        'a later decision than the one to undo',
        subDomain: _sub,
      );
      return false;
    }

    _domainLogger?.log(
      LogDomain.agentWorkflow,
      'Reopening ${item.status.name} item $itemIndex (${item.toolName}) in '
      'change set ${DomainLogger.sanitizeId(current.id)}',
      subDomain: _sub,
    );
    // The effect is taken back while the item still shows it decided: a
    // pending item can be confirmed — here or on a device it syncs to —
    // and its confirmation, under the new key, would create a second
    // entity beside the one a slow or refused revert leaves in place
    // (ADR 0097, `RevertFirst` in specs/tla/ChangeSetLifecycle.tla).
    if (revert != null && !await _revertEffect(revert, item, itemIndex)) {
      return false;
    }
    // From here a failure leaves the effect taken back and the item
    // confirmed; the Undo's retry runs [revert] again, which then finds its
    // own result and succeeds (`RevertIdempotent` in the model).
    final standing = await _latestUserDecision(current, itemIndex);
    // The verdict is neutralised in the same transaction that moves the item
    // back to pending, and only while the item still holds the decision this
    // method read: a concurrent change leaves both untouched.
    // An Undo that takes the effect back reopens the item under a key of its
    // own, so confirming it again creates anew instead of finding the
    // tombstone the revert leaves (ADR 0097). A plain reopen keeps the key:
    // its effect stands, and confirming again must not apply it twice.
    final rekey = revert != null;
    final reopened = await _syncService.runInTransaction(() async {
      final moved = await _resolution.transitionChangeSetItem(
        current,
        itemIndex,
        from: {item.status},
        to: ChangeItemStatus.pending,
        observed: item,
        edit: rekey
            ? (reopening) => reopening.undoneIn(current.id, itemIndex)
            : null,
      );
      if (moved == null) return false;
      if (standing == null) {
        await _resolution.persistDecision(
          changeSet: current,
          itemIndex: itemIndex,
          toolName: item.toolName,
          verdict: ChangeDecisionVerdict.deferred,
          humanSummary: item.humanSummary,
          args: item.args,
        );
      } else {
        await _syncService.upsertEntity(
          standing.copyWith(
            verdict: ChangeDecisionVerdict.deferred,
            createdAt: clock.now(),
          ),
        );
      }
      return true;
    });
    if (!reopened && rekey) {
      // The item moved on while the revert ran — a later decision synced
      // from another device. Its effect is not the one taken back.
      _domainLogger?.log(
        LogDomain.agentWorkflow,
        'Reverted item $itemIndex (${item.toolName}), but it changed '
        'meanwhile; leaving its record alone',
        subDomain: _sub,
      );
    }
    return reopened;
  }

  /// Runs an Undo's [revert] of [item]'s effect. A revert that refuses or
  /// throws leaves the effect in place, and the item keeps the decision
  /// that stands for it: nothing has been written yet.
  Future<bool> _revertEffect(
    Future<bool> Function() revert,
    ChangeItem item,
    int itemIndex,
  ) async {
    try {
      if (await revert()) return true;
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        stackTrace: stackTrace,
        subDomain: _sub,
        message: 'Revert threw while reopening item $itemIndex',
      );
    }
    _domainLogger?.log(
      LogDomain.agentWorkflow,
      'Revert refused for item $itemIndex (${item.toolName}); it stays '
      '${item.status.name}',
      subDomain: _sub,
    );
    return false;
  }

  /// The newest decision a user recorded for the item at [itemIndex] of
  /// [changeSet], or `null` when none is stored locally.
  Future<ChangeDecisionEntity?> _latestUserDecision(
    ChangeSetEntity changeSet,
    int itemIndex,
  ) async {
    final entities = await _syncService.repository.getEntitiesByAgentId(
      changeSet.agentId,
      type: AgentEntityTypes.changeDecision,
      limit: _decisionLookupLimit,
    );
    // Newest first.
    return entities.whereType<ChangeDecisionEntity>().firstWhereOrNull(
      (decision) =>
          decision.changeSetId == changeSet.id &&
          itemIndex < changeSet.items.length &&
          changeSet.items[itemIndex].isDecidedBy(
            itemIndex,
            decisionIndex: decision.itemIndex,
            decidedTool: decision.toolName,
            decidedSummary: decision.humanSummary,
          ) &&
          decision.actor == DecisionActor.user,
    );
  }

  /// How far back the newest-first decision read looks for an item's
  /// standing verdict; a decided item's decision is always recent.
  static const _decisionLookupLimit = 200;

  /// Rejects the change item the caller saw at [seenIndex] of [changeSet]
  /// ([currentIndexOf]) without dispatching any tool call.
  ///
  /// Returns `true` if the rejection was applied, `false` if the item
  /// was already resolved (no-op).
  Future<bool> rejectItem(
    ChangeSetEntity changeSet,
    int seenIndex, {
    String? reason,
  }) async {
    // Re-read persisted state to guard against stale snapshots, and find the
    // item the caller saw, which a merge may have moved.
    final current = await _resolution.freshChangeSet(changeSet);
    final itemIndex = currentIndexOf(changeSet, seenIndex, current);

    if (itemIndex < 0 || itemIndex >= current.items.length) {
      return false;
    }

    final item = current.items[itemIndex];

    if (item.status != ChangeItemStatus.pending) {
      _domainLogger?.log(
        LogDomain.agentWorkflow,
        'Skipping reject for item $itemIndex (${item.toolName}) — already '
        '${item.status.name}',
        subDomain: _sub,
      );
      return false;
    }

    _domainLogger?.log(
      LogDomain.agentWorkflow,
      'Rejecting item $itemIndex (${item.toolName}) in change set '
      '${DomainLogger.sanitizeId(current.id)}',
      subDomain: _sub,
    );

    // 1. Claim the item — pending -> rejected — and persist the decision in
    //    one transaction (no tool dispatch for rejections). A confirm that
    //    claimed the item after this method read it wins: the rejection
    //    must not overwrite a change that was applied.
    final claim = await _claimDecision(
      current,
      itemIndex,
      decided: ChangeItemStatus.rejected,
      verdict: ChangeDecisionVerdict.rejected,
      rejectionReason: reason,
    );
    final rejectedSet = claim?.changeSet;
    if (rejectedSet == null) {
      _domainLogger?.log(
        LogDomain.agentWorkflow,
        'Skipping reject for item $itemIndex (${item.toolName}) — no longer '
        'pending',
        subDomain: _sub,
      );
      return false;
    }

    // 3. For rejected label assignments, automatically suppress the label
    //    so the agent does not re-propose it in future wakes.
    if (item.toolName == TaskAgentToolNames.assignTaskLabel) {
      final labelId = item.args['id'];
      if (labelId is String) {
        await _labelsRepository.suppressLabelOnTask(
          taskId: current.taskId,
          labelId: labelId,
        );
      }
    }

    // 4. For rejected follow-up tasks, cascade-reject sibling migration
    //    items that reference this task's placeholder — they can never
    //    succeed without the target task.
    if (item.toolName == TaskAgentToolNames.createFollowUpTask) {
      final placeholderId = item.args['_placeholderTaskId'];
      if (placeholderId is String) {
        await _resolution.cascadeRejectMigrationItems(
          current,
          placeholderId,
          reason,
        );
      }
    }

    await _resolution.notifyChangeSetResolved(
      rejectedSet,
      _onChangeSetResolved,
    );

    return true;
  }

  /// Confirms all pending items in the change set, returning the results
  /// of each tool dispatch. Items in
  /// [AgentToolRegistry.individualConfirmTools] stay pending: they are only
  /// ever applied by their own [confirmItem].
  Future<List<ToolExecutionResult>> confirmAll(
    ChangeSetEntity changeSet,
  ) async {
    final results = <ToolExecutionResult>[];

    // Re-read the latest change set state before iterating so we don't
    // accidentally re-confirm already-resolved items.
    var current = await _resolution.freshChangeSet(changeSet);

    for (var i = 0; i < current.items.length; i++) {
      if (current.items[i].status == ChangeItemStatus.pending &&
          !AgentToolRegistry.individualConfirmTools.contains(
            current.items[i].toolName,
          )) {
        final result = await _confirmItem(
          current,
          i,
          ChecklistApprovalMode.confirmAll,
        );
        results.add(result);

        // Re-read the updated change set from the persisted state
        // so subsequent iterations see the latest item statuses.
        final updated = await _syncService.repository.getEntity(current.id);
        if (updated is ChangeSetEntity) {
          current = updated;
        }
      }
    }

    return results;
  }

  /// Resolves args for migration items that reference a placeholder
  /// targetTaskId.
  ///
  /// Returns the (possibly modified) args map, or `null` if the placeholder
  /// cannot be resolved (target task not yet created).
  ///
  /// Distinguishes three cases for targetTaskId:
  /// 1. In-memory resolved → substitute with actual ID.
  /// 2. Known placeholder (a matching create_follow_up_task exists in the
  ///    change set) but not yet resolved → return `null` to block dispatch.
  /// 3. Already a real ID (e.g. persisted by
  ///    [ChangeSetResolutionStore.persistResolvedIdToSiblings] in a prior
  ///    service instance) → return args as-is.
  Map<String, dynamic>? _resolveArgsIfNeeded(
    ChangeItem item,
    ChangeSetEntity changeSet,
  ) {
    final contextualArgs = item.args;

    if (item.toolName != TaskAgentToolNames.migrateChecklistItem) {
      return contextualArgs;
    }

    final targetTaskId = contextualArgs['targetTaskId'];
    if (targetTaskId is! String || targetTaskId.isEmpty) {
      return contextualArgs;
    }

    // Case 1: in-memory resolution from this service instance.
    final resolved = _resolution.resolvedIdFor(targetTaskId);
    if (resolved != null) {
      return {...contextualArgs, 'targetTaskId': resolved};
    }

    // Case 2: check if targetTaskId is a known placeholder in this change set.
    final isPlaceholder = changeSet.items.any(
      (i) =>
          i.toolName == TaskAgentToolNames.createFollowUpTask &&
          i.args['_placeholderTaskId'] == targetTaskId,
    );
    if (isPlaceholder) {
      // Block: the follow-up task must be confirmed first.
      return null;
    }

    // Case 3: targetTaskId is a real ID (already resolved by a prior
    // service instance via ChangeSetResolutionStore.persistResolvedIdToSiblings).
    return contextualArgs;
  }

  static const _safeLogArgNames = {
    '_placeholderTaskId',
    'dueDate',
    'endTime',
    'entryId',
    'id',
    'items',
    'labels',
    'languageCode',
    'minutes',
    'priority',
    'reason',
    'relation',
    'startTime',
    'status',
    'summary',
    'targetTaskId',
    'timerId',
    'title',
  };

  static String describeArgsForLog(Map<String, dynamic> args) {
    final knownNames =
        args.keys
            .where((key) => _safeLogArgNames.contains(key))
            .cast<String>()
            .toList()
          ..sort();
    final unknownCount = args.length - knownNames.length;
    return 'argCount=${args.length}, '
        'knownArgs=[${knownNames.join(',')}], '
        'unknownArgCount=$unknownCount';
  }

  static String _failureKindForLog(ToolExecutionResult result) {
    if (result.policyDenied) return 'policyDenied';
    if (result.errorMessage != null) return 'toolError';
    return 'toolFailure';
  }
}
