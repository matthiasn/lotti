import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../helpers/goal_setup_fixtures.dart';

const _turns = <GoalSetupTurn>[
  (question: goalSetupOpener, answer: 'Get the app out: one PR a day'),
];

ToolCall _call(Object? arguments, {String name = goalSetupQuestionToolName}) =>
    ToolCall(
      id: 'call-1',
      type: 'function',
      function: FunctionCall(
        name: name,
        arguments: arguments is String ? arguments : jsonEncode(arguments),
      ),
    );

void main() {
  setUpAll(registerAllFallbackValues);

  group('parseGoalSetupQuestion', () {
    test('answers the question, trimmed', () {
      expect(
        parseGoalSetupQuestion([
          _call({'enough': false, 'question': ' Which days did you do it? '}),
        ], _turns),
        'Which days did you do it?',
      );
    });

    for (final (name, calls) in [
      (
        'enough is known',
        [
          _call({'enough': true, 'question': 'And?'}),
        ],
      ),
      ('there is no call', <ToolCall>[]),
      (
        'another tool was called',
        [
          _call({'question': 'And?'}, name: 'other'),
        ],
      ),
      ('the arguments are not JSON', [_call('nope')]),
      ('the arguments are a list', [_call('[]')]),
      (
        'the question is empty',
        [
          _call({'enough': false, 'question': ' '}),
        ],
      ),
      (
        'the question is a speech',
        [
          _call({
            'enough': false,
            'question': 'x' * (goalSetupQuestionLengthLimit + 1),
          }),
        ],
      ),
      (
        'it was asked before',
        [
          _call({'enough': false, 'question': goalSetupOpener}),
        ],
      ),
    ]) {
      test('asks nothing more when $name', () {
        expect(parseGoalSetupQuestion(calls, _turns), isNull);
      });
    }
  });

  test('the question is asked of the thinking model with the conversation '
      'alone, in the language of the user', () async {
    final inference = MockCloudInferenceRepository();
    final sent = stubGoalSetupToolCall(
      inference,
      goalSetupQuestionToolName,
      {'enough': false, 'question': 'An welchen Tagen?'},
    );

    final question = await askGoalSetupQuestion(
      repository: inference,
      profile: ResolvedProfile(
        thinkingModelId: 'deepseek-v4.1-flash-1017',
        thinkingProvider: testInferenceProvider(
          name: 'Melious',
          inferenceProviderType: InferenceProviderType.melious,
        ),
      ),
      input: const GoalSetupInput(turns: _turns),
      languageCode: 'de',
      today: DateTime(2027, 1, 6),
    );

    expect(question, 'An welchen Tagen?');
    expect(
      sent.single.prompt,
      goalSetupPrompt(
        const GoalSetupInput(turns: _turns),
        DateTime(2027, 1, 6),
      ),
    );
    expect(sent.single.system, contains('"de"'));
    // Work under way is asked about as such, never for a small first step.
    expect(sent.single.system, contains('Never ask for a small first step'));
  });
}
