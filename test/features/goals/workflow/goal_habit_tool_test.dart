import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/features/goals/workflow/goal_habit_tool.dart';

import '../../agents/test_utils.dart';

const _said =
    'I want at least one PR a day. I opened one every day for the past week.';

void main() {
  late ProposalLedger ledger;

  setUp(() => ledger = const ProposalLedger(open: [], resolved: []));

  GoalHabitAsk ask({bool interactive = false}) => GoalHabitAsk(
    said: _said,
    today: DateTime(2027, 3, 10, 21),
    interactive: interactive,
    ledger: () async => ledger,
  );

  LedgerEntry asked(ChangeItemStatus status) => makeLedgerEntry(
    changeSetId: 'set-1',
    toolName: goalHabitToolName,
    args: const {'title': 'PR open', 'perWeek': 5},
    status: status,
  );

  const pr = {
    'title': 'Open PR',
    'timesPerWeek': 7,
    'countQuote': 'at least one PR a day',
    'doneFrom': '2027-03-04',
    'doneTo': '2027-03-10',
    'doneQuote': 'every day for the past week',
  };

  test(
    'takes the habit with its count and the past days the user said',
    () async {
      final on = ask();
      final result = await on.propose(pr);

      expect((result.proposed, result.invalid), (true, false));
      expect(result.answer, contains('nothing is made or recorded yet'));
      final habit = on.proposals.single;
      expect(habit.perWeek, 7);
      expect(habit.days, hasLength(7));
      expect(habit.daysSaid, 'every day for the past week');
    },
  );

  test('the same habit twice is one, as said last', () async {
    final on = ask();
    await on.propose(pr);
    await on.propose({...pr, 'title': 'PR open', 'timesPerWeek': 5});
    expect(on.proposals.single.perWeek, 5);
  });

  test('past days nobody said are left out, and the model is told', () async {
    final on = ask();
    final result = await on.propose({...pr, 'doneQuote': 'all of last month'});
    expect(on.proposals.single.days, isEmpty);
    expect(result.answer, contains('The past days were left out'));

    // With nothing else to propose, the call is wrong.
    final empty = await ask().propose({
      'title': 'Open PR',
      'doneDays': ['2027-03-09'],
      'doneQuote': 'on Tuesday',
    });
    expect((empty.proposed, empty.invalid), (false, true));
    expect(empty.answer, contains('ask them'));
  });

  test('a call without a name or a count has to be made again', () async {
    for (final args in [
      {'timesPerWeek': 3},
      {'title': 'Open PR'},
      {'title': 'Open PR', 'timesPerWeek': 9},
    ]) {
      final on = ask();
      final result = await on.propose(args);
      expect((result.proposed, result.invalid), (false, true), reason: '$args');
      expect(on.proposals, isEmpty);
    }
  });

  test('one that waits for the user is not proposed again', () async {
    ledger = ProposalLedger(
      open: [asked(ChangeItemStatus.pending)],
      resolved: const [],
    );
    final on = ask();
    final result = await on.propose(pr);
    expect(on.proposals, isEmpty);
    expect(result.proposed, isTrue);
    expect(result.answer, contains('already waits'));
  });

  test('one the user declined comes back only when they ask for it', () async {
    ledger = ProposalLedger(
      open: const [],
      resolved: [asked(ChangeItemStatus.rejected)],
    );
    final alone = ask();
    final result = await alone.propose(pr);
    expect(alone.proposals, isEmpty);
    expect((result.proposed, result.invalid), (false, false));

    final answering = ask(interactive: true);
    await answering.propose(pr);
    expect(answering.proposals, hasLength(1));
  });
}
