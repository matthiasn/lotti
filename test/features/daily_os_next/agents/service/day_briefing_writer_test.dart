import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/ai_config_factories.dart';

final _day = DateTime(2026, 6, 8);
final _now = DateTime(2026, 6, 8, 12);

/// What a recording said: words that must never reach the model.
const _transcript = 'the colony vet said the chick has a cough';

ToolCall _call(String name, String arguments) => ToolCall(
  id: 'call-1',
  type: 'function',
  function: FunctionCall(name: name, arguments: arguments),
);

String _args(Map<String, Object?> args) => jsonEncode(args);

void main() {
  setUpAll(registerAllFallbackValues);

  final facts = DayBriefingFacts.of(
    day: _day,
    now: _now,
    due: (
      notDone: [
        // A task whose text is what a recording said.
        TestTaskFactory.create(
          id: 'feed',
          title: 'Feed the emperor penguins',
          plainText: _transcript,
        ),
        TestTaskFactory.create(id: 'ice', title: 'Order ice blocks'),
      ],
      done: const [],
    ),
    otherTasks: const [],
    draft: DraftPlan.emptyForDay(_day),
    actual: [
      // An untitled recording's session, titled by its transcript.
      TimeBlock(
        id: 'rec',
        title: _transcript,
        start: DateTime(2026, 6, 8, 9),
        end: DateTime(2026, 6, 8, 9, 20),
        type: TimeBlockType.manual,
        state: TimeBlockState.completed,
        category: const DayAgentCategory(
          id: 'ops',
          name: 'Penguin Ops',
          colorHex: '5ED4B7',
        ),
      ),
    ],
    goals: (
      open: [
        for (final id in ['swim', 'sleep'])
          (
            agentId: id,
            title: id,
            measured: null,
            verdict: null,
            progress: null,
          ),
      ],
      achieved: const [],
    ),
    checklists: const {},
  );

  group('parseDayBriefingToolCall', () {
    DayBriefingData parse(List<ToolCall> calls) => parseDayBriefingToolCall(
      calls,
      facts: facts,
      mayNamePrivate: true,
    );

    test('puts each line and hour back to its task or goal, trimmed', () {
      final briefing = parse([
        _call(
          dayBriefingToolName,
          _args({
            'lead': '  Two tasks left.  ',
            'tasks': [
              {'task': 2, 'line': ' Call the ice plant. '},
              {'task': 1, 'line': 'The fish is thawed.'},
            ],
            'goals': [
              {'goal': 1, 'line': 'Before lunch.', 'from': '00:00'},
              {'goal': 2, 'line': 'Lights out by ten.', 'from': '20:30'},
            ],
          }),
        ),
      ]);

      expect(
        briefing,
        const DayBriefingData(
          lead: 'Two tasks left.',
          mayNamePrivate: true,
          taskLines: {
            'feed': 'The fish is thawed.',
            'ice': 'Call the ice plant.',
          },
          goalLines: {'swim': 'Before lunch.', 'sleep': 'Lights out by ten.'},
          goalsFrom: {'swim': 0, 'sleep': 20 * 60 + 30},
        ),
      );
    });

    test('leaves out a line on nothing it was told of, an empty one, and '
        'an hour that is none', () {
      final briefing = parse([
        _call(
          dayBriefingToolName,
          _args({
            'lead': 'Two tasks left.',
            'tasks': [
              {'task': 0, 'line': 'Below.'},
              {'task': 3, 'line': 'Above.'},
              {'task': 'feed', 'line': 'By id.'},
              {'task': 1, 'line': '  '},
              {'task': 2, 'line': 7},
              'words',
            ],
            'goals': [
              {'goal': 1, 'line': 'Before lunch.', 'from': 'evening'},
              {'goal': 2, 'line': 'Lights out.', 'from': '24:10'},
            ],
          }),
        ),
      ]);

      expect(briefing.taskLines, isEmpty);
      expect(briefing.goalLines, hasLength(2));
      expect(briefing.goalsFrom, isEmpty);
    });

    test('the lead alone is a briefing', () {
      final briefing = parse([
        _call(
          dayBriefingToolName,
          _args({'lead': 'A quiet day.', 'tasks': 'none', 'goals': 7}),
        ),
      ]);
      expect(briefing.lead, 'A quiet day.');
      expect(briefing.taskLines, isEmpty);
      expect(briefing.goalLines, isEmpty);
    });

    for (final (name, calls) in [
      ('no call', <ToolCall>[]),
      ('another tool', [_call('other', '{}')]),
      ('not JSON', [_call(dayBriefingToolName, '{')]),
      ('not an object', [_call(dayBriefingToolName, '[]')]),
      ('no lead', [_call(dayBriefingToolName, '{"lead":" "}')]),
      ('a lead that is no text', [_call(dayBriefingToolName, '{"lead":3}')]),
    ]) {
      test('refuses an answer with $name', () {
        expect(() => parse(calls), throwsA(isA<DayBriefingException>()));
      });
    }
  });

  group('writeDayBriefing', () {
    late MockCloudInferenceRepository inference;

    setUp(() => inference = MockCloudInferenceRepository());

    test("sends only the day's facts, in the user's language, through the "
        "profile's thinking model, and reads the briefing back", () async {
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
                        name: dayBriefingToolName,
                        arguments: _args({
                          'lead': 'The feeding is still open.',
                          'tasks': [
                            {'task': 1, 'line': 'The fish is thawed.'},
                          ],
                          'goals': <Object>[],
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      final report = await writeDayBriefing(
        repository: inference,
        profile: ResolvedProfile(
          thinkingModelId: 'deepseek-v4.1-flash-1017',
          thinkingProvider: testInferenceProvider(
            name: 'Melious',
            inferenceProviderType: InferenceProviderType.melious,
          ),
        ),
        facts: facts,
        languageCode: 'de',
        mayNamePrivate: false,
      );

      expect(report.lead, 'The feeding is still open.');
      expect(report.taskLines, {'feed': 'The fish is thawed.'});
      expect(report.mayNamePrivate, isFalse);
      final sent = verify(
        () => inference.generate(
          captureAny(),
          model: 'deepseek-v4.1-flash-1017',
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: captureAny(named: 'systemMessage'),
          maxCompletionTokens: dayBriefingMaxTokens,
          provider: any(named: 'provider'),
          tools: [dayBriefingTool],
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: GeminiThinkingMode.minimal,
          reasoningEffort: ReasoningEffort.minimal,
          impactCollector: any(named: 'impactCollector'),
        ),
      ).captured;
      final prompt = sent[0] as String;
      final system = sent[1] as String;
      expect(prompt, contains('Feed the emperor penguins'));
      expect(prompt, contains('"minutesRecordedTotal": 20'));
      for (final payload in [prompt, system]) {
        expect(payload, isNot(contains(_transcript)));
        expect(payload, isNot(contains('cough')));
      }
      expect(system, contains('"de"'));
      // Status, times and checklist stand beside her lines on the page.
      expect(system, contains('do not repeat those'));
    });
  });

  test('an unreadable answer says what was missing', () {
    expect(
      '${const DayBriefingException('no write_day_briefing call')}',
      'DayBriefingException: no write_day_briefing call',
    );
  });
}
