import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/goals/logic/goal_today_briefing.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';

import '../../agents/test_data/entity_factories.dart';

const today = '2026-08-15';

void main() {
  AgentReportEntity report({
    List<Object?>? steps,
    String? specVersionId = 'spec-v1',
    String periodKey = today,
  }) {
    return makeTestReport(
      provenance: {
        'periodKey': periodKey,
        'specVersionId': ?specVersionId,
        GoalReportProvenanceKeys.sections: {
          GoalReportSectionKeys.nextActions: ?steps,
        },
      },
    );
  }

  group('goalReportNextSteps', () {
    test('reads the stored steps in order, dropping blanks and non-text', () {
      expect(
        goalReportNextSteps(
          report(steps: [' Walk after lunch. ', '', 7, 'Log tonight.']),
        ),
        ['Walk after lunch.', 'Log tonight.'],
      );
    });

    test('a report without sections or steps has none', () {
      expect(goalReportNextSteps(makeTestReport()), isEmpty);
      expect(goalReportNextSteps(report()), isEmpty);
    });
  });
}
