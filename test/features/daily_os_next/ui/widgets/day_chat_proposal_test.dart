import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_plan_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/task_proposal_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';
import '../pages/day_page_test_helpers.dart';

final _day = DateTime(2026, 6, 8);

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

PlanDiff _diff(String id) => PlanDiff(
  id: id,
  changes: [
    PlanDiffChange(
      id: '${id}_0',
      kind: PlanDiffChangeKind.dropped,
      title: '$id: sardines',
      category: _category,
      reason: '',
      itemIndex: 0,
    ),
  ],
  currentPlan: DraftPlan.emptyForDay(_day),
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    List<String> proposalIds, {
    Map<String, DayTaskProposal>? tasks,
  }) async {
    await tester.pumpWidget(
      wrapDayPage(
        Material(
          child: Column(
            children: [
              for (final id in proposalIds)
                DayChatProposal(day: _day, proposalId: id),
            ],
          ),
        ),
        size: const Size(480, 900),
        overrides: [
          dayAgentProvider.overrideWithValue(
            RecordingDayAgent(taskProposals: tasks),
          ),
          planDiffProvider.overrideWith(
            (ref, key) async => [
              _diff('a'),
              _diff('b'),
              _diff('day_task:legal'),
            ].where((diff) => diff.id == key.$2).firstOrNull,
          ),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets("a reply's proposal shows its own changes alone, and nothing "
      'once they are gone', (tester) async {
    await pump(tester, ['b', 'gone']);

    expect(
      tester
          .widgetList<DayPlanCard>(find.byType(DayPlanCard))
          .map((card) => card.diff.id),
      ['b'],
    );
    expect(find.text('b: sardines'), findsOneWidget);
  });

  testWidgets("a reply's task proposal is drawn as the proposed task, not as "
      'a plan change', (tester) async {
    await pump(
      tester,
      ['day_task:legal'],
      tasks: {
        'day_task:legal': const DayTaskProposal(
          id: 'day_task:legal',
          title: 'Ask Legal whether a penguin is a passenger',
          category: _category,
          decision: PlanDiffChangeDecision.pending,
        ),
      },
    );

    expect(find.byType(DayPlanCard), findsNothing);
    expect(
      tester
          .widget<TaskProposalCard>(find.byType(TaskProposalCard))
          .proposal
          .title,
      'Ask Legal whether a penguin is a passenger',
    );
  });
}
