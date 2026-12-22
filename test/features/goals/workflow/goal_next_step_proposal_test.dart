import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';

ChangeSetEntity _pending(String toolName, ChangeItemStatus status) =>
    AgentDomainEntity.changeSet(
      id: 'set-$toolName-${status.name}',
      agentId: 'goal-1',
      taskId: 'goal-1',
      threadId: 'thread',
      runKey: 'run',
      status: ChangeSetStatus.pending,
      items: [
        ChangeItem(
          toolName: toolName,
          args: const {'title': 'Buy shoes'},
          humanSummary: 'Next step: Buy shoes',
          status: status,
        ),
      ],
      createdAt: DateTime(2027),
      vectorClock: null,
    ) as ChangeSetEntity;

void main() {
  group('parseGoalNextStepDay', () {
    test('reads a calendar day', () {
      expect(parseGoalNextStepDay('2027-01-09'), DateTime(2027, 1, 9));
      expect(parseGoalNextStepDay(' 2028-02-29 '), DateTime(2028, 2, 29));
    });

    test('refuses anything that is not a real day', () {
      for (final value in <Object?>[
        '2027-02-31',
        '2027-13-01',
        '2027-1-9',
        '2027-01-09T10:00:00',
        'Saturday',
        '',
        20270109,
        null,
      ]) {
        expect(parseGoalNextStepDay(value), isNull, reason: '$value');
      }
    });
  });

  group('parseGoalNextStep', () {
    test('keeps the trimmed title and the day', () {
      final result = parseGoalNextStep({
        'title': '  Buy running shoes ',
        'due': '2027-01-09',
      });

      expect(result.error, isNull);
      expect(result.proposal, (
        title: 'Buy running shoes',
        due: DateTime(2027, 1, 9),
      ));
    });

    test('a due day is optional', () {
      final result = parseGoalNextStep({'title': 'Buy running shoes'});

      expect(result.proposal, (title: 'Buy running shoes', due: null));
    });

    test('refuses a missing, blank or overlong title', () {
      for (final title in <Object?>[
        null,
        '   ',
        42,
        'x' * (goalNextStepTitleLimit + 1),
      ]) {
        final result = parseGoalNextStep({'title': title});
        expect(result.proposal, isNull, reason: '$title');
        expect(result.error, contains('"title"'), reason: '$title');
      }
      expect(
        parseGoalNextStep({'title': 'x' * goalNextStepTitleLimit}).proposal,
        isNotNull,
      );
    });

    test('refuses a due value it cannot read rather than dropping it', () {
      final result = parseGoalNextStep({'title': 'Buy shoes', 'due': 'soon'});

      expect(result.proposal, isNull);
      expect(result.error, contains('"due"'));
    });
  });

  test('the stored arguments parse back to the same proposal', () {
    for (final proposal in <GoalNextStepProposal>[
      (title: 'Buy running shoes', due: DateTime(2027, 1, 9)),
      (title: 'Buy running shoes', due: null),
    ]) {
      final args = goalNextStepArgs(proposal);
      expect(parseGoalNextStep(args).proposal, proposal);
    }
    expect(goalNextStepArgs((title: 'Walk', due: null)), {'title': 'Walk'});
  });

  group('goalNextStepAllowed', () {
    const none = <String, Object?>{'nextStep': null};

    test('only while the goal has no next step', () {
      expect(goalNextStepAllowed(work: none, pending: const []), isTrue);
      expect(
        goalNextStepAllowed(
          work: const {
            'nextStep': {'title': 'Buy shoes'},
          },
          pending: const [],
        ),
        isFalse,
      );
    });

    test('beside an open next step when the user is asking', () {
      expect(
        goalNextStepAllowed(
          work: const {
            'nextStep': {'title': 'Buy shoes'},
          },
          pending: const [],
          asking: true,
        ),
        isTrue,
      );
      expect(
        goalNextStepAllowed(work: null, pending: const [], asking: true),
        isFalse,
      );
    });

    test('not without the work section: the agent would propose blind', () {
      expect(goalNextStepAllowed(work: null, pending: const []), isFalse);
    });

    test('not while an earlier proposal still waits for the user', () {
      expect(
        goalNextStepAllowed(
          work: none,
          pending: [
            _pending(goalNextStepToolName, ChangeItemStatus.pending),
          ],
        ),
        isFalse,
      );
    });

    test('a decided proposal or another kind of proposal does not block', () {
      expect(
        goalNextStepAllowed(
          work: none,
          pending: [
            _pending(goalNextStepToolName, ChangeItemStatus.rejected),
            _pending('propose_goal_revision_v2', ChangeItemStatus.pending),
          ],
        ),
        isTrue,
      );
    });
  });
}
