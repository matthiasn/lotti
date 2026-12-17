import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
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
final _writtenAt = DateTime(2026, 6, 8, 12);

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

  group('parseDayBriefingToolCall', () {
    test('reads the headline, time and lists, trimmed and capped', () {
      final report = parseDayBriefingToolCall(
        [
          _call(
            dayBriefingToolName,
            _args({
              'headline': '  Two tasks left.  ',
              'time': ' Mostly on the feeder. ',
              'progress': ['Review done', '  ', 7],
              'remaining': [for (var i = 0; i < 8; i++) 'Open $i'],
            }),
          ),
        ],
        writtenAt: _writtenAt,
      );

      expect(report.headline, 'Two tasks left.');
      expect(report.time, 'Mostly on the feeder.');
      expect(report.progress, ['Review done']);
      expect(report.remaining, hasLength(dayBriefingMaxLines));
      expect(report.writtenAt, _writtenAt);
    });

    test('an empty time says nothing about time', () {
      final report = parseDayBriefingToolCall(
        [
          _call(
            dayBriefingToolName,
            _args({
              'headline': 'Nothing recorded yet.',
              'time': '  ',
              'progress': <String>[],
              'remaining': <String>[],
            }),
          ),
        ],
        writtenAt: _writtenAt,
      );

      expect(report.time, isNull);
      expect(report.progress, isEmpty);
    });

    for (final (name, calls) in [
      ('no call', <ToolCall>[]),
      ('another tool', [_call('other', '{}')]),
      ('not JSON', [_call(dayBriefingToolName, '{')]),
      ('not an object', [_call(dayBriefingToolName, '[]')]),
      ('no headline', [_call(dayBriefingToolName, '{"headline":" "}')]),
    ]) {
      test('refuses an answer with $name', () {
        expect(
          () => parseDayBriefingToolCall(calls, writtenAt: _writtenAt),
          throwsA(isA<DayBriefingException>()),
        );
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
                          'headline': 'The feeding is still open.',
                          'time': '',
                          'progress': <String>[],
                          'remaining': ['Feed the emperor penguins'],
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
      // A task whose text is what a recording said, and an untitled
      // recording's session titled by its transcript.
      final task = TestTaskFactory.create(
        id: 'feed',
        title: 'Feed the emperor penguins',
        plainText: _transcript,
      );
      final start = DateTime(2026, 6, 8, 9);
      final facts = DayBriefingFacts.of(
        day: _day,
        now: _writtenAt,
        due: (notDone: [task], done: const []),
        otherTasks: const [],
        draft: DraftPlan(
          dayDate: _day,
          blocks: const [],
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: 0,
        ),
        actual: [
          TimeBlock(
            id: 'rec',
            title: _transcript,
            start: start,
            end: start.add(const Duration(minutes: 20)),
            type: TimeBlockType.manual,
            state: TimeBlockState.completed,
            category: const DayAgentCategory(
              id: 'ops',
              name: 'Penguin Ops',
              colorHex: '5ED4B7',
            ),
          ),
        ],
        goals: (open: const [], achieved: const []),
        checklists: const {},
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
        writtenAt: _writtenAt,
      );

      expect(report.headline, 'The feeding is still open.');
      expect(report.remaining, ['Feed the emperor penguins']);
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
          tools: [dayBriefingTool],
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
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
      // The goals stand above her words on the card: she weighs the day
      // against them instead of listing them a second time.
      expect(system, contains('already shown'));
      expect(system, contains('do not list it again'));
    });
  });

  test('an unreadable answer says what was missing', () {
    expect(
      '${const DayBriefingException('no write_day_briefing call')}',
      'DayBriefingException: no write_day_briefing call',
    );
  });
}
