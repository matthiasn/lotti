import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// The id of the task Create makes for proposal [proposalId]: derived from
/// it, so a retried Create finds the task it made instead of making another.
String dayTaskProposalTaskId(String proposalId) =>
    const Uuid().v5(Namespace.nil.value, proposalId);

/// The tasks the planner proposes in a day's chat, each a change set of one
/// item that waits for the user: Create makes the task — with its category's
/// default agent — and ties the day's untasked blocks of that title to it;
/// Skip leaves the work as a plain block. Nothing is created before Create.
///
/// A proposal is keyed to its day ([ChangeSetEntity.taskId] is the day id,
/// not the plan's), so the plan-diff readers never see it.
class DayAgentTaskProposals {
  new({
    required this.agentRepository,
    required this.syncService,
    required this.journalDb,
    required this.reads,
    required this.blockActions,
    required this.domainLogger,
    this.pendingPlanDiffs,
    this.onPersistedStateChanged,
  });

  final AgentRepository agentRepository;
  final AgentSyncService syncService;
  final JournalDb journalDb;
  final DayAgentPlanReads reads;
  final DayAgentBlockActions blockActions;
  final DomainLogger domainLogger;

  /// The day's plan changes still waiting for a verdict, so Create can tie
  /// the task to a block that is itself still only proposed.
  final Future<List<ChangeSetEntity>> Function({
    required String agentId,
    required String dayId,
  })?
  pendingPlanDiffs;

  final void Function(String id)? onPersistedStateChanged;

  /// Records the planner's proposal of a task named [title] in
  /// [categoryId] for [dayId]. Refuses a day the agent does not own and a
  /// category it may not use or that does not exist.
  Future<ChangeSetEntity> propose({
    required String agentId,
    required String threadId,
    required String runKey,
    required String dayId,
    required String title,
    required String categoryId,
    int? estimateMinutes,
    DateTime? due,
    String? reason,
  }) async {
    final identity = await reads.requireIdentity(agentId);
    if (dateFromDayId(dayId) == null || !ownsDailyOsDay(agentId, dayId)) {
      throw DayAgentCaptureException('$dayId is not a day of this agent');
    }
    final name = title.trim();
    if (name.isEmpty) {
      throw const DayAgentCaptureException('title must not be empty');
    }
    await _requireCategory(categoryId, identity.allowedCategoryIds);
    final changeSet = AgentDomainEntity.changeSet(
      id: '$dayTaskProposalIdPrefix${_uuid.v4()}',
      agentId: agentId,
      taskId: dayId,
      threadId: threadId,
      runKey: runKey,
      status: ChangeSetStatus.pending,
      items: [
        ChangeItem(
          toolName: dayTaskProposalToolName,
          args: {
            'title': name,
            'categoryId': categoryId,
            'estimateMinutes': ?estimateMinutes,
            'due': ?due?.toIso8601String(),
            if (reason?.trim() case final String why when why.isNotEmpty)
              'reason': why,
          },
          humanSummary: name,
        ),
      ],
      createdAt: clock.now(),
      vectorClock: null,
    ) as ChangeSetEntity;
    await syncService.upsertEntity(changeSet);
    onPersistedStateChanged
      ?..call(agentId)
      ..call(changeSet.id);
    return changeSet;
  }

  /// The proposal [id] for [dayId], decided or not; null once it is gone or
  /// is no task proposal of that day.
  Future<ChangeSetEntity?> read(String dayId, String id) async {
    if (!isDayTaskProposalId(id)) return null;
    final entity = await agentRepository.getEntity(id);
    return entity is ChangeSetEntity &&
            entity.deletedAt == null &&
            entity.taskId == dayId &&
            entity.items.length == 1 &&
            entity.items.single.toolName == dayTaskProposalToolName
        ? entity
        : null;
  }

  /// Files the still-pending proposal [id] under [categoryId] instead —
  /// the user's correction before Create, so the task and its agent start
  /// in the right category.
  Future<ChangeSetEntity> recategorize({
    required String dayId,
    required String id,
    required String categoryId,
  }) async {
    final before = await _requirePending(dayId, id);
    final identity = await reads.requireIdentity(before.agentId);
    await _requireCategory(categoryId, identity.allowedCategoryIds);
    // A Create whose verdict failed to save already made the task in the
    // old category: finish that Create first, so the two cannot disagree.
    if (await journalDb.entityByIdIncludingDeleted(
          dayTaskProposalTaskId(id),
        ) !=
        null) {
      throw DayAgentCaptureException(
        'the task of proposal $id already exists; press Create to finish',
      );
    }
    // Checked again where it is written: a verdict saved during the reads
    // above must not be overwritten by a pending copy.
    return syncService.runInTransaction(() async {
      final proposal = await _requirePending(dayId, id);
      final item = proposal.items.single;
      return _save(
        proposal.copyWith(
          items: [
            item.withArgs({...item.args, 'categoryId': categoryId}),
          ],
        ),
      );
    });
  }

  /// The user's verdict on the pending proposal [id]: [create] makes the
  /// task — returned — and ties the day's untasked blocks of its title to
  /// it; otherwise the proposal is skipped and null returned. Either way the
  /// verdict is recorded, as a plan change's is, for the planner to learn
  /// from.
  Future<String?> resolve({
    required String dayId,
    required String id,
    required bool create,
  }) async {
    final proposal = await _requirePending(dayId, id);
    final item = proposal.items.single;
    var args = item.args;
    String? taskId;
    if (create) {
      final title = args['title'] as String;
      final categoryId = args['categoryId'] as String;
      // The category may have gone while the proposal waited.
      final identity = await reads.requireIdentity(proposal.agentId);
      await _requireCategory(categoryId, identity.allowedCategoryIds);
      final task = await blockActions.createTask(
        // Derived from the proposal: a Create retried after a failed
        // verdict write finds the task it made instead of making another.
        id: dayTaskProposalTaskId(proposal.id),
        title: title,
        categoryId: categoryId,
        estimateMinutes: args['estimateMinutes'] as int?,
        due: switch (args['due']) {
          final String due => DateTime.tryParse(due),
          _ => null,
        },
      );
      if (task == null) {
        throw DayAgentCaptureException('could not create the task "$title"');
      }
      taskId = task.meta.id;
      args = {...args, 'createdTaskId': taskId};
      await _linkBlocks(proposal: proposal, title: title, taskId: taskId);
    }
    final now = clock.now();
    final status = create
        ? ChangeItemStatus.confirmed
        : ChangeItemStatus.rejected;
    final decided = item.withArgs(args).copyWith(status: status);
    final items = [decided];
    final setStatus = ChangeItem.deriveSetStatus(items);
    await syncService.runInTransaction(() async {
      // Another verdict may have been saved meanwhile: the first one stands.
      final proposal = await _requirePending(dayId, id);
      await _save(
        proposal.copyWith(
          items: items,
          status: setStatus,
          resolvedAt: ChangeItem.deriveResolvedAt(
            newStatus: setStatus,
            existingStatus: proposal.status,
            existingResolvedAt: proposal.resolvedAt,
            now: now,
          ),
        ),
      );
      await syncService.upsertEntity(
        AgentDomainEntity.changeDecision(
          id: '${proposal.id}:decision:0',
          agentId: proposal.agentId,
          changeSetId: proposal.id,
          itemIndex: 0,
          toolName: dayTaskProposalToolName,
          verdict: create
              ? ChangeDecisionVerdict.confirmed
              : ChangeDecisionVerdict.rejected,
          createdAt: now,
          vectorClock: null,
          taskId: dayId,
          humanSummary: item.humanSummary,
          args: args,
        ),
      );
    });
    return taskId;
  }

  /// Ties every untasked block on the day's plan named [title] to the new
  /// task, and every still-pending added block of that name, so it carries
  /// the task when it is accepted. A block that cannot be tied is logged and
  /// left as it is: the task exists either way.
  Future<void> _linkBlocks({
    required ChangeSetEntity proposal,
    required String title,
    required String taskId,
  }) async {
    final dayId = proposal.taskId;
    final plan = await reads.draftPlanForDay(
      agentId: proposal.agentId,
      dayId: dayId,
    );
    final wanted = title.trim().toLowerCase();
    for (final block in plan?.data.plannedBlocks ?? const <PlannedBlock>[]) {
      if ((block.taskId?.trim().isNotEmpty ?? false) ||
          block.title?.trim().toLowerCase() != wanted) {
        continue;
      }
      try {
        await blockActions.linkTask(
          agentId: proposal.agentId,
          dayId: dayId,
          blockId: block.id,
          taskId: taskId,
          // A task the user tied meanwhile stays.
          requireUnlinked: true,
        );
      } on Object catch (error, stackTrace) {
        _logUntied(taskId, block.id, error, stackTrace);
      }
    }
    await _tiePendingAdds(
      agentId: proposal.agentId,
      dayId: dayId,
      wanted: wanted,
      taskId: taskId,
    );
  }

  Future<void> _tiePendingAdds({
    required String agentId,
    required String dayId,
    required String wanted,
    required String taskId,
  }) async {
    final read = pendingPlanDiffs;
    if (read == null) return;
    try {
      for (final set in await read(agentId: agentId, dayId: dayId)) {
        var changed = false;
        final items = [
          for (final item in set.items)
            if (item.toolName == 'add_block' &&
                item.status == ChangeItemStatus.pending &&
                item.args['taskId'] == null &&
                '${item.args['title'] ?? ''}'.trim().toLowerCase() == wanted)
              () {
                changed = true;
                return item.withArgs({...item.args, 'taskId': taskId});
              }()
            else
              item,
        ];
        if (changed) await _save(set.copyWith(items: items));
      }
    } on Object catch (error, stackTrace) {
      _logUntied(taskId, 'pending in a plan change', error, stackTrace);
    }
  }

  void _logUntied(
    String taskId,
    String block,
    Object error,
    StackTrace stackTrace,
  ) => domainLogger.error(
    LogDomain.agentWorkflow,
    error,
    stackTrace: stackTrace,
    message: 'Created task $taskId but could not tie block $block',
  );

  Future<ChangeSetEntity> _requirePending(String dayId, String id) async {
    final proposal = await read(dayId, id);
    if (proposal == null) {
      throw DayAgentCaptureException('no task proposal $id for $dayId');
    }
    if (proposal.items.single.status != ChangeItemStatus.pending) {
      throw DayAgentCaptureException('task proposal $id is already decided');
    }
    return proposal;
  }

  Future<void> _requireCategory(String categoryId, Set<String> allowed) async {
    if (!categoryAllowed(categoryId, allowed)) {
      throw DayAgentCaptureException('category $categoryId is not allowed');
    }
    final category = await journalDb.getCategoryById(categoryId);
    if (category == null || category.deletedAt != null) {
      throw DayAgentCaptureException(
        'category $categoryId does not exist; use the id of a listed category',
      );
    }
  }

  Future<ChangeSetEntity> _save(ChangeSetEntity proposal) async {
    await syncService.upsertEntity(proposal);
    onPersistedStateChanged
      ?..call(proposal.agentId)
      ..call(proposal.id)
      ..call(proposal.taskId);
    return proposal;
  }
}
