import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';

void main() {
  group('DayAgentToolNames', () {
    const toolNames = <String>[
      DayAgentToolNames.recordObservations,
      DayAgentToolNames.setNextWake,
      DayAgentToolNames.searchMemory,
      DayAgentToolNames.matchToCorpus,
      DayAgentToolNames.draftDayPlan,
      DayAgentToolNames.proposePlanDiff,
      DayAgentToolNames.proposeTask,
      DayAgentToolNames.proposeKnowledge,
      DayAgentToolNames.writeDaySummary,
      DayAgentToolNames.issueDayDirective,
      DayAgentToolNames.raiseDayStatus,
    ];

    test('keeps all wire names distinct', () {
      expect(toolNames.toSet(), hasLength(toolNames.length));
    });

    test('every wire name except recordObservations is workflow-routed', () {
      // recordObservations is the only strategy-local tool; everything else is
      // routed through the workflow handler. Pinning this relationship means a
      // newly added tool that is left out of workflowHandlerTools (or this
      // manual toolNames list) is caught instead of silently passing.
      expect(
        toolNames,
        hasLength(DayAgentToolNames.workflowHandlerTools.length + 1),
      );
      expect(
        toolNames.toSet().difference(DayAgentToolNames.workflowHandlerTools),
        {DayAgentToolNames.recordObservations},
      );
    });

    test('user-verdict tool names stay structurally unreachable from the model '
        '(ADR 0006)', () {
      // accept_diff / revert_diff / commit_day / uncommit_day are the user's
      // verdicts per ADR 0006: the UI invokes the corresponding
      // DayAgentPlanService methods directly, and the model must never see
      // them as tools. String literals are used deliberately — the constants
      // were removed, and this test guards against their reintroduction.
      const userVerdicts = <String>{
        'accept_diff',
        'revert_diff',
        'commit_day',
        'uncommit_day',
      };
      expect(
        DayAgentToolNames.planTools.intersection(userVerdicts),
        isEmpty,
      );
      expect(
        DayAgentToolNames.workflowHandlerTools.intersection(userVerdicts),
        isEmpty,
      );
    });
  });
}
