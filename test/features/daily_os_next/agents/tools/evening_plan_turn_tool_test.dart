import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/agents/tools/evening_plan_turn_tool.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:openai_dart/openai_dart.dart';

ChatCompletionMessageToolCall _call(String name, String arguments) =>
    ChatCompletionMessageToolCall(
      id: 'call-1',
      type: ChatCompletionMessageToolCallType.function,
      function: ChatCompletionMessageFunctionCall(
        name: name,
        arguments: arguments,
      ),
    );

void main() {
  group('parseEveningPlanTurnCall', () {
    test('returns the arguments of the planning call among others', () {
      final args = parseEveningPlanTurnCall([
        _call('something_else', '{}'),
        _call(eveningPlanTurnToolName, '{"reply":"Got it.","confirm":true}'),
      ]);

      expect(args, {'reply': 'Got it.', 'confirm': true});
    });

    test('a refusal says in a log line what was wrong', () {
      expect(
        () => parseEveningPlanTurnCall([]),
        throwsA(
          isA<EveningPlanTurnException>().having(
            (e) => '$e',
            'log line',
            allOf(startsWith('EveningPlanTurnException('), contains(' ')),
          ),
        ),
      );
    });

    test('refuses an answer without a readable call', () {
      for (final calls in [
        <ChatCompletionMessageToolCall>[],
        [_call('something_else', '{}')],
        [_call(eveningPlanTurnToolName, 'not json')],
        [_call(eveningPlanTurnToolName, '["a list"]')],
      ]) {
        expect(
          () => parseEveningPlanTurnCall(calls),
          throwsA(isA<EveningPlanTurnException>()),
        );
      }
    });
  });

  test('the tool is pinned, except for a model that answers a pin in '
      'prose', () {
    expect(eveningPlanTurnToolChoiceFor('mistral-large-4-0'), isNotNull);
    expect(eveningPlanTurnToolChoiceFor('deepseek-v4.1-flash'), isNull);
  });

  group('renderEveningPlanTurnPrompt', () {
    final plan = EveningPlanData(
      planDate: DateTime(2024, 3, 16),
      freeMinutes: 300,
      openerDone: true,
      items: const [
        EveningPlanItem(
          id: 'report',
          title: 'Finish the report',
          estimateMinutes: 60,
          startCue: 'after breakfast',
          firstStep: 'open the draft',
        ),
        EveningPlanItem(
          id: 'call',
          title: 'Call the plumber',
          outcome: EveningPlanItemOutcome.dropped,
        ),
      ],
      candidates: const [EveningPlanItem(id: 'taxes', title: 'Tax papers')],
      carryOvers: const [
        EveningCarryOver(id: 'old-1', title: 'Water the plants'),
        EveningCarryOver(
          id: 'old-2',
          title: 'Old idea',
          decision: EveningCarryOverDecision.drop,
        ),
      ],
      turns: [
        for (var turn = 1; turn <= 8; turn++)
          EveningPlanTurn(
            step: 'opener',
            text: 'turn $turn',
            fromUser: turn.isOdd,
          ),
      ],
    );
    final prompt = renderEveningPlanTurnPrompt(
      plan: plan,
      context: EveningPlanContext(
        appointments: [
          (
            title: 'Dentist',
            start: DateTime(2024, 3, 16, 9, 5),
            end: DateTime(2024, 3, 16, 10, 30),
          ),
        ],
        suggestions: const [
          EveningPlanItem(id: 'due', title: 'Renew passport', taskId: 't1'),
        ],
      ),
      said: '  Move the plants to tomorrow.  ',
    );

    test('states the day as the app knows it', () {
      expect(prompt, startsWith('Plan for: 2024-03-16 (Saturday)\n'));
      expect(prompt, contains('Free time: 300 minutes'));
      expect(prompt, contains('- 09:05–10:30 Dentist'));
      expect(prompt, contains('- old-1 — Water the plants — undecided'));
      expect(prompt, contains('- old-2 — Old idea — drop'));
      expect(prompt, contains('- taxes — Tax papers'));
      expect(prompt, contains('- due — Renew passport'));
      expect(
        prompt,
        contains(
          '- report — Finish the report — 60 min — starts after breakfast '
          '— first step: open the draft',
        ),
      );
      expect(prompt, contains('- call — Call the plumber — dropped'));
    });

    test('shows only the latest turns, then the question and the words', () {
      expect(prompt, isNot(contains('turn 2\n')));
      expect(prompt, contains('User: turn 3\nYou: turn 4\n'));
      expect(prompt, contains('You: turn 8\n'));
      expect(
        prompt,
        endsWith(
          "The app just asked: What happens with each of today's unfinished "
          'items: tomorrow, move or drop?\n'
          '\n'
          'The user now says:\n'
          'Move the plants to tomorrow.',
        ),
      );
    });

    test('tells the model what the app just asked, at every step', () {
      final day = DateTime(2024, 3, 16);
      const item = EveningPlanItem(id: 'a', title: 'A');
      final sized = item.copyWith(estimateMinutes: 30);
      final ready = sized.copyWith(startCue: 'after coffee', firstStep: 'open');
      final asked = {
        'How did today go': EveningPlanData(planDate: day),
        'If only one thing gets done tomorrow': EveningPlanData(
          planDate: day,
          openerDone: true,
        ),
        'Roughly how long will this item take': EveningPlanData(
          planDate: day,
          openerDone: true,
          items: const [item],
        ),
        'What else should fit in tomorrow': EveningPlanData(
          planDate: day,
          openerDone: true,
          items: [sized],
        ),
        'What does the must-do come after': EveningPlanData(
          planDate: day,
          openerDone: true,
          furtherItemsDone: true,
          items: [sized],
        ),
        'Here is the whole plan. Save it?': EveningPlanData(
          planDate: day,
          openerDone: true,
          furtherItemsDone: true,
          items: [ready],
        ),
        'The plan is saved.': EveningPlanData(
          planDate: day,
          openerDone: true,
          furtherItemsDone: true,
          items: [ready],
          confirmedAt: DateTime(2024, 3, 15, 21),
        ),
      };

      for (final MapEntry(key: question, value: plan) in asked.entries) {
        expect(
          renderEveningPlanTurnPrompt(
            plan: plan,
            context: const EveningPlanContext(),
            said: 'x',
          ),
          contains('The app just asked: $question'),
          reason: '${eveningPlanStep(plan)}',
        );
      }
    });

    test('says so when the day and the plan are empty', () {
      final empty = renderEveningPlanTurnPrompt(
        plan: EveningPlanData(planDate: DateTime(2024, 3, 18)),
        context: const EveningPlanContext(),
        said: 'Nothing much.',
      );

      expect(empty, contains('Plan for: 2024-03-18 (Monday)'));
      expect(empty, contains('Free time: unknown'));
      expect(empty, contains('Appointments:\n- none'));
      expect(empty, contains('decision):\n- none'));
      expect(empty, contains('Candidates (id — title):\n- none'));
      expect(empty, contains('must-do):\n- empty'));
      expect(empty, isNot(contains('Said so far:')));
      expect(
        empty,
        contains('The app just asked: How did today go, and what is on your'),
      );
    });
  });
}
