import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';

ToolCall _call(String name, String arguments) => ToolCall(
  id: 'call-1',
  type: 'function',
  function: FunctionCall(name: name, arguments: arguments),
);

GoalSetupProposal _parse(Map<String, Object?> args) =>
    parseGoalSetupToolCall([_call(goalSetupToolName, jsonEncode(args))]);

const _full = <String, Object?>{
  'goal_title': '  Teach the chicks to dive ',
  'next_step': ' Take them to the shallow pool ',
  'next_step_due': '2027-01-09',
  'routine': 'Diving lesson',
  'routine_times_per_week': 3,
  'promise_when': 'When the water is rough',
  'promise_then': 'I take them to the sheltered bay',
};

const GoalSetupAnswers _answers = (
  want: 'Teach the chicks to dive',
  best: 'Seeing them catch their own krill',
  firstStep: 'The shallow pool on Saturday',
  hardDays: 'Rough water: the sheltered bay',
);

void main() {
  setUpAll(registerAllFallbackValues);

  group('parseGoalSetupToolCall', () {
    test('reads every part, trimmed', () {
      final proposal = _parse(_full);

      expect(proposal.title, 'Teach the chicks to dive');
      expect(proposal.nextStep, 'Take them to the shallow pool');
      expect(proposal.nextStepDue, DateTime(2027, 1, 9));
      expect(proposal.routine, 'Diving lesson');
      expect(proposal.routinePerWeek, 3);
      expect(proposal.hasRoutine, isTrue);
      expect(proposal.promiseWhen, 'When the water is rough');
      expect(proposal.promiseThen, 'I take them to the sheltered bay');
      expect(proposal.hasPromise, isTrue);
    });

    test('a goal alone is a proposal: no step, no routine, no promise', () {
      final proposal = _parse({'goal_title': 'Reach the far colony'});

      expect(proposal.title, 'Reach the far colony');
      expect(proposal.nextStep, isEmpty);
      expect(proposal.nextStepDue, isNull);
      expect(proposal.hasRoutine, isFalse);
      expect(proposal.hasPromise, isFalse);
    });

    test('text past the limit is cut to it', () {
      final proposal = _parse({'goal_title': 'x' * 400});
      expect(proposal.title, hasLength(goalSetupTextLimit));
    });

    for (final count in <Object?>[0, 8, -1, 'three', null]) {
      test('a routine counted $count times a week is no routine', () {
        final proposal = _parse({..._full, 'routine_times_per_week': count});
        expect(proposal.hasRoutine, isFalse);
        expect(proposal.routine, isEmpty);
        expect(proposal.routinePerWeek, 0);
        // The rest of the proposal stands.
        expect(proposal.hasPromise, isTrue);
      });
    }

    test('a count without a name is no routine either', () {
      final proposal = _parse({..._full, 'routine': '  '});
      expect(proposal.hasRoutine, isFalse);
      expect(proposal.routinePerWeek, 0);
    });

    for (final missing in ['promise_when', 'promise_then']) {
      test('a promise without its $missing is no promise', () {
        final proposal = _parse({..._full, missing: ''});
        expect(proposal.hasPromise, isFalse);
        expect(proposal.promiseWhen, isEmpty);
        expect(proposal.promiseThen, isEmpty);
      });
    }

    test('a due day needs a step, and a day that is no date is dropped', () {
      expect(_parse({..._full, 'next_step': ''}).nextStepDue, isNull);
      expect(
        _parse({..._full, 'next_step_due': 'Saturday'}).nextStepDue,
        isNull,
      );
      expect(_parse({..._full, 'next_step_due': 7}).nextStepDue, isNull);
      // No such day: it must not roll over into March.
      expect(
        _parse({..._full, 'next_step_due': '2027-02-30'}).nextStepDue,
        isNull,
      );
      expect(
        _parse({..._full, 'next_step_due': '2027-13-01'}).nextStepDue,
        isNull,
      );
      // A day, not a moment.
      expect(
        _parse({..._full, 'next_step_due': '2027-01-09T10:00'}).nextStepDue,
        isNull,
      );
      expect(
        _parse({..._full, 'next_step_due': '2028-02-29'}).nextStepDue,
        DateTime(2028, 2, 29),
      );
    });

    for (final (name, calls) in [
      ('no call', <ToolCall>[]),
      ('another tool', [_call('other', '{}')]),
      ('arguments that are not JSON', [_call(goalSetupToolName, 'nope')]),
      ('arguments that are a list', [_call(goalSetupToolName, '[]')]),
      ('no goal title', [_call(goalSetupToolName, '{"goal_title": " "}')]),
      (
        'a title that is no text',
        [_call(goalSetupToolName, '{"goal_title": 3}')],
      ),
    ]) {
      test('refuses an answer with $name', () {
        expect(
          () => parseGoalSetupToolCall(calls),
          throwsA(isA<GoalSetupException>()),
        );
      });
    }
  });

  group('GoalSetupProposal.copyWith', () {
    final proposal = _parse(_full);

    test('changing the step drops the day proposed for the old one', () {
      expect(
        proposal.copyWith(title: 'Dive').nextStepDue,
        DateTime(2027, 1, 9),
      );
      final changed = proposal.copyWith(nextStep: 'Walk to the bay');
      expect(changed.nextStep, 'Walk to the bay');
      expect(changed.nextStepDue, isNull);
      expect(changed.title, proposal.title);
    });

    test('a routine or a promise is taken away by emptying it', () {
      final bare = proposal.copyWith(
        routine: '',
        routinePerWeek: 0,
        promiseWhen: '',
        promiseThen: '',
      );
      expect(bare.hasRoutine, isFalse);
      expect(bare.hasPromise, isFalse);
      expect(bare.nextStep, proposal.nextStep);
    });
  });

  test('the prompt carries the four answers and today with its weekday', () {
    final prompt = goalSetupPrompt(_answers, DateTime(2027, 1, 6, 15));

    expect(prompt, startsWith('Today is 2027-01-06 (Wednesday).'));
    final json = jsonDecode(prompt.substring(prompt.indexOf('{'))) as Map;
    expect(json, {
      'what_they_want': 'Teach the chicks to dive',
      'the_best_thing_about_it': 'Seeing them catch their own krill',
      'a_small_first_step_this_week': 'The shallow pool on Saturday',
      'what_they_will_do_when_it_gets_hard': 'Rough water: the sheltered bay',
    });
  });

  group('writeGoalSetup', () {
    late MockCloudInferenceRepository inference;

    setUp(() => inference = MockCloudInferenceRepository());

    test("asks the profile's thinking model through the one tool, in the "
        "user's language, and reads the proposal back", () async {
      when(
        () => inference.generate(
          any(),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: any(named: 'tools'),
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).thenAnswer(
        (_) => Stream.value(
          ChatStreamEvent(
            id: 'chunk',
            object: 'chat.completion.chunk',
            created: 0,
            choices: [
              ChatStreamChoice(
                index: 0,
                delta: ChatDelta(
                  toolCalls: [
                    ToolCallDelta(
                      index: 0,
                      id: 'call-1',
                      type: 'function',
                      function: FunctionCallDelta(
                        name: goalSetupToolName,
                        arguments: jsonEncode(_full),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      final proposal = await writeGoalSetup(
        repository: inference,
        profile: ResolvedProfile(
          thinkingModelId: 'deepseek-v4.1-flash-1017',
          thinkingProvider: testInferenceProvider(
            name: 'Melious',
            inferenceProviderType: InferenceProviderType.melious,
          ),
        ),
        answers: _answers,
        languageCode: 'de',
        today: DateTime(2027, 1, 6),
      );

      expect(proposal.title, 'Teach the chicks to dive');
      expect(proposal.routinePerWeek, 3);
      final sent = verify(
        () => inference.generate(
          captureAny(),
          model: 'deepseek-v4.1-flash-1017',
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: captureAny(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: [goalSetupTool],
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).captured;
      expect(sent[0] as String, contains('Seeing them catch their own krill'));
      expect(sent[0] as String, contains('2027-01-06'));
      expect(sent[1] as String, contains('"de"'));
      expect(sent[1] as String, contains(goalSetupToolName));
    });
  });

  test('an unreadable answer says what was missing', () {
    expect(
      '${const GoalSetupException('no goal title')}',
      'GoalSetupException: no goal title',
    );
  });
}
