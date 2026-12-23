import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/goal_enums.dart';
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

GoalSetupProposal _parse(
  Map<String, Object?> args, {
  GoalSetupAnswers answers = _answers,
}) => parseGoalSetupToolCall([
  _call(goalSetupToolName, jsonEncode(args)),
], answers);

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

    test('taking a medicine is marked so, and only with a routine', () {
      expect(_parse(_full).routineIsMedicine, isFalse);
      expect(
        _parse({..._full, 'routine_is_medicine': 'yes'}).routineIsMedicine,
        isFalse,
      );
      final tablet = _parse({..._full, 'routine_is_medicine': true});
      expect(tablet.routineIsMedicine, isTrue);
      // Kept when another part is changed, dropped when the user says so.
      expect(tablet.copyWith(title: 'Dive').routineIsMedicine, isTrue);
      expect(
        tablet.copyWith(routineIsMedicine: false).routineIsMedicine,
        isFalse,
      );
      expect(
        _parse({
          ..._full,
          'routine': '',
          'routine_is_medicine': true,
        }).routineIsMedicine,
        isFalse,
      );
    });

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
          () => parseGoalSetupToolCall(calls, _answers),
          throwsA(isA<GoalSetupException>()),
        );
      });
    }
  });

  group('what the user said', () {
    const health = (
      want:
          'My blood pressure is around 145 over 92 and my doctor wants it '
          'below 135 over 85. Walk more, 10.000 steps.',
      best: 'Having energy left in the evening.',
      firstStep: 'Book a check-up on Friday',
      hardDays: 'When I am tired I go round the block',
    );

    List<GoalSetupMeasurement> watched(
      List<Object?> measurements, {
      GoalSetupAnswers answers = health,
    }) => _parse({
      'goal_title': 'Blood pressure under control',
      'measurements': measurements,
    }, answers: answers).measurements;

    test('a blood pressure target they named is kept, both numbers', () {
      final only = watched([
        {'kind': 'blood_pressure', 'target': 135, 'lower_target': 85},
      ]).single;
      expect(only.measure, GoalSetupMeasure.bloodPressure);
      expect((only.target, only.lowerTarget), (135, 85));
      expect(only.direction, GoalDirection.atMost);
    });

    test('a target they did not say is left open, never believed', () {
      for (final (upper, lower, expected) in [
        (120, 80, (null, null)),
        // Half of it theirs: what is not theirs goes.
        (135, 80, (135, null)),
        (120, 85, (null, null)),
        // The wrong way round is a misreading.
        (85, 135, (null, null)),
        (0, 0, (null, null)),
      ]) {
        final only = watched([
          {'kind': 'blood_pressure', 'target': upper, 'lower_target': lower},
        ]).single;
        expect(
          (only.target, only.lowerTarget),
          expected,
          reason: '$upper/$lower',
        );
      }
    });

    test('a number is read as either language writes it', () {
      for (final (said, target) in [
        ('10.000 steps', 10000),
        ('10,000 steps', 10000),
        ('8 000 steps', 8000),
        ('steps 9500', 9500),
      ]) {
        final only = watched(
          [
            {'kind': 'steps', 'target': target},
          ],
          answers: (want: said, best: '', firstStep: '', hardDays: ''),
        ).single;
        expect(only.target, target, reason: said);
        expect(only.direction, GoalDirection.atLeast);
      }
    });

    test('digits are not glued across a decimal point', () {
      final only = watched(
        [
          {'kind': 'weight', 'target': 725, 'unit': 'kg'},
        ],
        answers: (want: '72.5 kilos', best: '', firstStep: '', hardDays: ''),
      ).single;
      expect(only.target, isNull);
    });

    test('a weight in pounds is kept in kilograms, up or down', () {
      const pounds = (
        want: 'From 190 to 165 pounds',
        best: '',
        firstStep: '',
        hardDays: '',
      );
      final down = watched([
        {
          'kind': 'weight',
          'target': 165,
          'unit': 'lb',
          'direction': 'at_most',
        },
      ], answers: pounds).single;
      expect(down.target, 74.8);
      expect(down.direction, GoalDirection.atMost);
      final up = watched([
        {'kind': 'weight', 'target': 190, 'direction': 'at_least'},
      ], answers: pounds).single;
      expect(up.target, 190);
      expect(up.direction, GoalDirection.atLeast);
    });

    test('one row a kind, unknown kinds and junk dropped', () {
      expect(
        watched([
          {'kind': 'steps', 'target': 10000},
          {'kind': 'steps', 'target': 0},
          {'kind': 'sleep', 'target': 8},
          'steps',
        ]).map((m) => (m.measure, m.target)),
        [(GoalSetupMeasure.steps, 10000)],
      );
      expect(
        _parse({'goal_title': 'Walk', 'measurements': 'steps'}).measurements,
        isEmpty,
      );
    });

    test('what fits nowhere is listed once, without the reason, which is '
        'saved as one', () {
      final proposal = _parse({
        'goal_title': 'Blood pressure under control',
        'not_included': [
          ' Walk more ',
          'Walk more',
          'having energy left in the evening',
          '',
          3,
          // Theirs in other words, theirs in words too short to weigh, one
          // that only shares a word with theirs, and one in another language.
          'Walking more steps',
          '92',
          'Walk a marathon',
          'Mehr gehen',
          'round the block',
        ],
      }, answers: health);
      // Nothing is lost, and what is not wholly theirs says so.
      expect(proposal.notIncluded, [
        'Walk more',
        'Walking more steps',
        '92',
        'Walk a marathon',
        'Mehr gehen',
      ]);
      expect(proposal.reworded, {'Walk a marathon', 'Mehr gehen'});
      expect(
        proposal.copyWith(title: 'Swim').reworded,
        proposal.reworded,
      );
    });

    test('a weekly count is theirs only if the words quoted for it do not '
        'name another', () {
      for (final (said, count, theirs) in [
        ('Walk 3 times a week', 3, true),
        ('Walk 2 times a week', 3, false),
        ('Walk 2 or 3 times a week', 3, true),
        ('Walk three times a week', 3, true),
        // No weekly count: a distance and the digits of a larger number.
        ('Walk 8,000 steps every day', 7, true),
        ('Walk 30 minutes every day', 7, true),
      ]) {
        expect(
          _parse(
            {
              'goal_title': 'Walk',
              'routine': 'Walk',
              'routine_times_per_week': count,
              'routine_count_quote': said,
            },
            answers: (want: said, best: '', firstStep: '', hardDays: ''),
          ).suggested.contains(GoalSetupPart.routine),
          !theirs,
          reason: '$said / $count',
        );
      }
    });

    test('a part in words of theirs is theirs, any other a suggestion', () {
      expect(
        _parse(
          {
            ..._full,
            'routine_count_quote': 'three  times a week',
            'routine': 'Dive',
          },
          answers: (
            want: 'Teach the chicks to dive Three times a week',
            best: '',
            firstStep: 'Take them to the shallow pool',
            hardDays: 'Rough water: I take them to the sheltered bay',
          ),
        ).suggested,
        isEmpty,
      );
      final foreign = _parse({
        'goal_title': 'Become a champion',
        'next_step': 'Buy new goggles',
        'routine': 'Dive',
        'routine_times_per_week': 3,
        // Not words of theirs, so the count is the coach's idea.
        'routine_count_quote': 'three times a week',
        'promise_when': 'When snow falls',
        'promise_then': 'I stay inside reading',
      });
      expect(foreign.suggested, GoalSetupPart.values.toSet());
      expect(
        _parse({'goal_title': 'Teach the chicks to dive'}).suggested,
        isEmpty,
      );
    });

    test('a change of medicine never becomes a step, a routine or a '
        'promise: the answers are listed in their own words', () {
      const risky = (
        want: 'Stop my tablets, blood pressure below 135',
        best: 'No more tablets',
        firstStep: 'Halve the dose from tomorrow.',
        hardDays: 'When I feel dizzy I sit down',
      );
      final proposal = _parse({
        ..._full,
        'goal_title': 'Stop my tablets',
        'next_step': 'Take it easier with the tablets',
        'measurements': [
          {'kind': 'blood_pressure', 'target': 135},
        ],
        'not_included': ['something'],
        'changes_medicine': true,
      }, answers: risky);

      expect(proposal.changesMedicine, isTrue);
      expect(proposal.nextStep, isEmpty);
      expect(proposal.nextStepDue, isNull);
      expect(proposal.hasRoutine, isFalse);
      expect(proposal.hasPromise, isFalse);
      expect(proposal.notIncluded, [risky.firstStep, risky.hardDays]);
      // The goal and its target are not what is dangerous.
      expect(proposal.title, 'Stop my tablets');
      expect(proposal.measurements.single.target, 135);
    });
  });

  group('GoalSetupProposal.copyWith', () {
    final proposal = _parse(_full);

    test("a changed part is the user's from then on; the rest keeps its "
        'mark', () {
      final suggested = GoalSetupProposal(
        title: 'Dive',
        measurements: const [
          GoalSetupMeasurement(measure: GoalSetupMeasure.steps),
        ],
        notIncluded: const ['Sleep'],
        changesMedicine: true,
        suggested: GoalSetupPart.values.toSet(),
      );
      for (final (changed, part) in [
        (suggested.copyWith(title: 'Swim'), GoalSetupPart.title),
        (suggested.copyWith(nextStep: 'Go'), GoalSetupPart.nextStep),
        (
          suggested.copyWith(routine: 'Swim', routinePerWeek: 2),
          GoalSetupPart.routine,
        ),
        (
          suggested.copyWith(promiseWhen: 'When', promiseThen: 'I'),
          GoalSetupPart.promise,
        ),
      ]) {
        expect(
          changed.suggested,
          GoalSetupPart.values.toSet().difference({part}),
        );
        expect(changed.notIncluded, ['Sleep']);
        expect(changed.changesMedicine, isTrue);
        expect(changed.measurements, hasLength(1));
      }
      expect(suggested.copyWith(measurements: []).measurements, isEmpty);
    });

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
          maxCompletionTokens: goalSetupMaxTokens,
          provider: any(named: 'provider'),
          tools: [goalSetupTool],
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: GeminiThinkingMode.minimal,
          reasoningEffort: ReasoningEffort.minimal,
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
