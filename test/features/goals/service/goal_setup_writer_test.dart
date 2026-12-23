import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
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
  GoalSetupInput input = _input,
}) => parseGoalSetupToolCall(
  [_call(goalSetupToolName, jsonEncode(args))],
  input,
  today: _today,
);

/// A conversation in which the user said [answers], one after the other.
GoalSetupInput _saying(List<String> answers) => GoalSetupInput(
  turns: [
    for (final (index, answer) in answers.indexed)
      (question: 'Question $index', answer: answer),
  ],
);

/// The day the answers were given: a Wednesday.
final _today = DateTime(2027, 1, 6, 15);

const _dive = <String, Object?>{
  'title': 'Diving lesson',
  'timesPerWeek': 3,
  'countQuote': 'Diving lesson three times a week',
};

const _full = <String, Object?>{
  'goal_title': '  Teach the chicks to dive ',
  'next_step': ' Take them to the shallow pool ',
  'next_step_due': '2027-01-09',
  'habits': [_dive],
  'promise_when': 'When the water is rough',
  'promise_then': 'I take them to the sheltered bay',
};

const _input = GoalSetupInput(
  turns: [
    (question: goalSetupOpener, answer: 'Teach the chicks to dive'),
    (question: 'Why?', answer: 'Seeing them catch their own krill'),
    (
      question: 'How often?',
      answer: 'A diving lesson three times a week, in the shallow pool',
    ),
    (question: 'When it is hard?', answer: 'Rough water: the sheltered bay'),
  ],
);

void main() {
  setUpAll(registerAllFallbackValues);

  group('parseGoalSetupToolCall', () {
    test('reads every part, trimmed', () {
      final proposal = _parse(_full);

      expect(proposal.title, 'Teach the chicks to dive');
      expect(proposal.nextStep, 'Take them to the shallow pool');
      expect(proposal.nextStepDue, DateTime(2027, 1, 9));
      expect(proposal.habits.single.title, 'Diving lesson');
      expect(proposal.habits.single.perWeek, 3);
      expect(proposal.promiseWhen, 'When the water is rough');
      expect(proposal.promiseThen, 'I take them to the sheltered bay');
      expect(proposal.hasPromise, isTrue);
    });

    test('a goal alone is a proposal: no step, no habit, no promise', () {
      final proposal = _parse({'goal_title': 'Reach the far colony'});

      expect(proposal.title, 'Reach the far colony');
      expect(proposal.nextStep, isEmpty);
      expect(proposal.nextStepDue, isNull);
      expect(proposal.habits, isEmpty);
      expect(proposal.hasPromise, isFalse);
    });

    test('text past the limit is cut to it', () {
      final proposal = _parse({'goal_title': 'x' * 400});
      expect(proposal.title, hasLength(goalSetupTextLimit));
    });

    for (final count in <Object?>[0, 8, -1, 'three', null]) {
      test('a habit counted $count times a week starts from a suggested '
          'count', () {
        final proposal = _parse({
          ..._full,
          'habits': [
            {..._dive, 'timesPerWeek': count},
          ],
        });
        expect(proposal.habits.single.perWeek, goalSetupDefaultPerWeek);
        expect(proposal.habits.single.suggested, isTrue);
      });
    }

    test('each activity with its own count is a habit of its own; the same '
        'one twice, one without a name and junk are not', () {
      const said =
          'At least one PR a day, one iOS release every week and one Linux '
          'release every week';
      final habits = _parse(
        {
          'goal_title': 'Get the app out',
          'habits': [
            {
              'title': 'Open a PR',
              'timesPerWeek': 7,
              'countQuote': 'At least one PR a day',
            },
            {
              'title': 'iOS release',
              'timesPerWeek': 1,
              'countQuote': 'one iOS release every week',
            },
            {
              'title': 'Linux release',
              'timesPerWeek': 1,
              'countQuote': 'one Linux release every week',
            },
            {'title': 'ios release', 'timesPerWeek': 2},
            {'title': ' ', 'timesPerWeek': 2},
            'Linux release',
          ],
        },
        input: _saying([said]),
      ).habits;

      expect(habits.map((h) => (h.title, h.perWeek, h.suggested)), [
        ('Open a PR', 7, false),
        ('iOS release', 1, false),
        ('Linux release', 1, false),
      ]);
    });

    test('days they said they already did it on come with the habit; days '
        'nobody spoke of do not', () {
      const said = 'I went diving every day last week';
      Map<String, Object?> dive(String quote) => {
        'goal_title': 'Dive',
        'habits': [
          {
            'title': 'Diving',
            'timesPerWeek': 7,
            'doneFrom': '2026-12-28',
            'doneTo': '2027-01-03',
            'doneQuote': quote,
          },
        ],
      };
      final heard = _parse(
        dive('every day last week'),
        input: _saying([said]),
      ).habits.single;
      expect(heard.days, [
        for (var day = 28; day <= 34; day++) DateTime(2026, 12, day),
      ]);
      expect(heard.daysSaid, 'every day last week');
      expect(
        _parse(
          dive('every day in December'),
          input: _saying([said]),
        ).habits.single.days,
        isEmpty,
      );
    });

    test('a measurable checks a habit off only when the user chose it', () {
      const chosen = GoalSetupInput(
        turns: [(question: goalSetupOpener, answer: 'Dive more')],
        measurables: [(id: 'm-1', name: 'Krill caught', unit: 'g')],
      );
      AutoCompleteRule? rule(String name) => _parse({
        'goal_title': 'Dive more',
        'habits': [
          {..._dive, 'measurable': name},
        ],
      }, input: chosen).habits.single.checkedBy;

      expect(
        rule('Krill caught'),
        const AutoCompleteRule.measurable(
          dataTypeId: 'm-1',
          title: 'Krill caught',
        ),
      );
      expect(rule('Blood sugar'), isNull);
      expect(rule(''), isNull);
    });

    test('taking a medicine is marked so', () {
      expect(_parse(_full).habits.single.isMedicine, isFalse);
      expect(
        _parse({
          ..._full,
          'habits': [
            {..._dive, 'medicine': true},
          ],
        }).habits.single.isMedicine,
        isTrue,
      );
    });

    test('what they said is kept tidied, and in their own words where the '
        'model strayed', () {
      final tidy = _parse({
        ..._full,
        'about': 'Teach the chicks to dive in the shallow pool.',
        'why': 'Seeing them catch their own krill.',
        'not_included': ['the shallow pool', 'Rough water'],
      });
      expect(tidy.about, 'Teach the chicks to dive in the shallow pool.');
      expect(tidy.why, 'Seeing them catch their own krill.');
      // Said in the goal's own words already.
      expect(tidy.notIncluded, ['Rough water']);

      final strayed = _parse({
        ..._full,
        'about': 'Become a world champion swimmer.',
        'why': 'Fame and glory.',
      });
      expect(strayed.about, 'Teach the chicks to dive');
      expect(strayed.why, isEmpty);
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
          () => parseGoalSetupToolCall(calls, _input, today: _today),
          throwsA(isA<GoalSetupException>()),
        );
      });
    }
  });

  group('what the user said', () {
    final health = _saying([
      '''
My blood pressure is around 145 over 92 and my doctor wants it below
135 over 85. Walk more, 10.000 steps.''',
      'Having energy left in the evening.',
      'Book a check-up on Friday',
      'When I am tired I go round the block',
    ]);

    List<GoalSetupMeasurement> watched(
      List<Object?> measurements, {
      GoalSetupInput? input,
    }) => _parse({
      'goal_title': 'Blood pressure under control',
      'measurements': measurements,
    }, input: input ?? health).measurements;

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
          input: _saying([said]),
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
        input: _saying(['72.5 kilos']),
      ).single;
      expect(only.target, isNull);
    });

    test('a weight in pounds is kept in kilograms, up or down', () {
      final pounds = _saying(['From 190 to 165 pounds']);
      final down = watched([
        {
          'kind': 'weight',
          'target': 165,
          'unit': 'lb',
          'direction': 'at_most',
        },
      ], input: pounds).single;
      expect(down.target, 74.8);
      expect(down.direction, GoalDirection.atMost);
      final up = watched([
        {'kind': 'weight', 'target': 190, 'direction': 'at_least'},
      ], input: pounds).single;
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
        'why': 'Having energy left in the evening.',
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
      }, input: health);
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

    test('a part in words of theirs is theirs, any other a suggestion', () {
      expect(
        _parse(
          _full,
          input: _saying([
            'Teach the chicks to dive',
            'Take them to the shallow pool',
            'Rough water: I take them to the sheltered bay',
          ]),
        ).suggested,
        isEmpty,
      );
      final foreign = _parse({
        'goal_title': 'Become a champion',
        'next_step': 'Buy new goggles',
        'promise_when': 'When snow falls',
        'promise_then': 'I stay inside reading',
      });
      expect(foreign.suggested, GoalSetupPart.values.toSet());
      expect(
        _parse({'goal_title': 'Teach the chicks to dive'}).suggested,
        isEmpty,
      );
    });

    test('a change of medicine never becomes a step, a habit or a '
        'promise: the answers are listed in their own words', () {
      const answers = [
        'Stop my tablets, blood pressure below 135',
        'Halve the dose from tomorrow.',
        'When I feel dizzy I sit down',
      ];
      final proposal = _parse({
        ..._full,
        'goal_title': 'Stop my tablets',
        'next_step': 'Take it easier with the tablets',
        'measurements': [
          {'kind': 'blood_pressure', 'target': 135},
        ],
        'not_included': ['something'],
        'changes_medicine': true,
      }, input: _saying(answers));

      expect(proposal.changesMedicine, isTrue);
      expect(proposal.nextStep, isEmpty);
      expect(proposal.nextStepDue, isNull);
      expect(proposal.habits, isEmpty);
      expect(proposal.hasPromise, isFalse);
      expect(proposal.notIncluded, answers.skip(1));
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

    test('habits, leftovers and the promise are taken away by emptying '
        'them', () {
      final bare = proposal.copyWith(
        habits: [],
        notIncluded: [],
        promiseWhen: '',
        promiseThen: '',
      );
      expect(bare.habits, isEmpty);
      expect(bare.notIncluded, isEmpty);
      expect(bare.hasPromise, isFalse);
      expect(bare.nextStep, proposal.nextStep);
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
        input: _input,
        languageCode: 'de',
        today: DateTime(2027, 1, 6),
      );

      expect(proposal.title, 'Teach the chicks to dive');
      expect(proposal.habits.single.perWeek, 3);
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
