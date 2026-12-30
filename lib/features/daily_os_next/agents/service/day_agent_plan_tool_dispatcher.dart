import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_drafts.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_editor.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_writer.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_task_proposals.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';

/// Translates raw day-plan tool calls into [DayAgentPlanWriter] /
/// [DayAgentPlanEditor] operations and wraps the result for the agent loop.
class DayAgentPlanToolDispatcher {
  /// Creates the plan tool dispatcher collaborator.
  new({
    required this.writer,
    required this.editor,
    required this.drafts,
    required this.taskProposals,
    required this.domainLogger,
  });

  /// Persistence-side collaborator for drafting/summarizing.
  final DayAgentPlanWriter writer;

  /// In-place editing collaborator for plan diffs.
  final DayAgentPlanEditor editor;

  /// The day drafted in the chat, waiting for the user to save it.
  final DayAgentPlanDrafts drafts;

  /// The tasks the planner proposes for the user's Create or Skip.
  final DayAgentTaskProposals taskProposals;

  /// Structured logger.
  final DomainLogger domainLogger;

  /// Executes a foundation day-plan tool. With [draftWaits] — in the day
  /// chat — a drafted day waits for the user to save it instead of becoming
  /// the plan.
  Future<DayAgentDirectToolResult> executeTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required String toolName,
    required Map<String, dynamic> args,
    DayAgentConfig planningConfig = const DayAgentConfig(),
    DateTime? planningSnapshotAt,
    DayPlanEntity? planningBaselinePlan,
    bool draftWaits = false,
  }) async {
    try {
      final data = switch (toolName) {
        DayAgentToolNames.draftDayPlan => await _draftDayPlanTool(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          args: args,
          planningConfig: planningConfig,
          planningSnapshotAt: planningSnapshotAt,
          planningBaselinePlan: planningBaselinePlan,
          draftWaits: draftWaits,
        ),
        DayAgentToolNames.proposePlanDiff => await _proposePlanDiffTool(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          args: args,
        ),
        DayAgentToolNames.proposeTask => await _proposeTaskTool(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          args: args,
        ),
        _ => throw DayAgentCaptureException('unknown tool "$toolName"'),
      };
      return DayAgentDirectToolResult.success(data);
    } on DayAgentCaptureException catch (e) {
      return DayAgentDirectToolResult.failure(e.message);
    } catch (e, s) {
      domainLogger.error(
        LogDomain.agentWorkflow,
        e,
        message: 'day-agent plan tool failed',
        stackTrace: s,
      );
      return DayAgentDirectToolResult.failure(e.toString());
    }
  }

  Future<Map<String, Object?>> _draftDayPlanTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required Map<String, dynamic> args,
    required DayAgentConfig planningConfig,
    required DateTime? planningSnapshotAt,
    required DayPlanEntity? planningBaselinePlan,
    required bool draftWaits,
  }) async {
    final dayId = requiredStringArg(args, 'dayId');
    final planDate =
        optionalDateTimeArg(args['dayDate']) ?? dateFromDayId(dayId);
    if (planDate == null) {
      throw const DayAgentCaptureException(
        'dayDate must be a valid ISO-8601 date-time',
      );
    }
    final rawBlocks = objectListArg(args['blocks'], 'blocks');
    final plan = await writer.persistDraftPlan(
      persist: !draftWaits,
      agentId: agentId,
      dayId: dayId,
      planDate: planDate,
      captureId: optionalStringArg(args['captureId']),
      decidedTaskIds: stringListArg(args['decidedTaskIds']),
      rawBlocks: rawBlocks,
      rawEnergyBands: objectListArg(args['energyBands'], 'energyBands'),
      // Capacity is planner configuration, not model authority. The tool may
      // echo capacityMinutes, but it cannot enlarge the budget it was given.
      capacityMinutes: planningConfig.capacityMinutes,
      dayLabel: optionalStringArg(args['dayLabel']),
      runKey: runKey,
      planningSnapshotAt: planningSnapshotAt,
      planningBaselinePlan: planningBaselinePlan,
    );
    if (!draftWaits) return planJson(plan);
    final draft = await drafts.propose(
      agentId: agentId,
      threadId: threadId,
      runKey: runKey,
      drafted: plan,
      userTimedBlockIds: _userTimed(rawBlocks, plan.data.plannedBlocks),
    );
    return {
      'changeSetId': draft.id,
      'status': 'notSaved',
      'blocks': planJson(plan)['blocks'],
    };
  }

  /// The blocks whose start the user gave. The writer names a block the model
  /// gave no id, so one is found again by its start and title.
  static Set<String> _userTimed(List<Object?> raw, List<PlannedBlock> blocks) =>
      {
        for (final entry in raw)
          if (entry is Map && optionalStringArg(entry['userTime']) != null)
            for (final block in blocks)
              if (block.startTime == optionalDateTimeArg(entry['start']) &&
                  block.title == optionalStringArg(entry['title']))
                block.id,
      };

  Future<Map<String, Object?>> _proposePlanDiffTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required Map<String, dynamic> args,
  }) async {
    final dayId = requiredStringArg(args, 'dayId');
    final changeSet = await editor.proposePlanDiff(
      agentId: agentId,
      threadId: threadId,
      runKey: runKey,
      dayId: dayId,
      rawChanges: objectListArg(args['changes'], 'changes'),
      baselinePlanId: optionalStringArg(args['baselinePlanId']),
      captureId: optionalStringArg(args['captureId']),
    );
    return {
      'changeSetId': changeSet.id,
      'items': [
        for (var i = 0; i < changeSet.items.length; i++)
          <String, Object?>{
            'index': i,
            'toolName': changeSet.items[i].toolName,
            'summary': changeSet.items[i].humanSummary,
            'reason': changeSet.items[i].args['reason'],
          },
      ],
    };
  }

  Future<Map<String, Object?>> _proposeTaskTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required Map<String, dynamic> args,
  }) async {
    final dayId = requiredStringArg(args, 'dayId');
    final dueDate = optionalStringArg(args['dueDate']);
    final proposal = await taskProposals.propose(
      agentId: agentId,
      threadId: threadId,
      runKey: runKey,
      dayId: dayId,
      title: requiredStringArg(args, 'title'),
      categoryId: requiredStringArg(args, 'category'),
      estimateMinutes: optionalIntArg(args['estimate']),
      due: dueDate == null ? _dueOnDay(dayId) : dueFromArgument(dueDate),
      reason: optionalStringArg(args['reason']),
    );
    return {
      'proposalId': proposal.id,
      'title': proposal.items.single.args['title'],
      'due': proposal.items.single.args['due'],
      'status': 'waitingForUser',
    };
  }

  /// Work proposed while planning a day is due on that day. On a day gone by
  /// it would be overdue from the start, so it gets no due date.
  DateTime? _dueOnDay(String dayId) {
    final day = dateFromDayId(dayId);
    return day == null || day.isBefore(localDay(clock.now()))
        ? null
        : endOfDay(day);
  }
}
