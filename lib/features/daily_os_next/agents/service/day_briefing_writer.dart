import 'dart:convert';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:openai_dart/openai_dart.dart';

/// Name of the tool the day briefing is written through.
const dayBriefingToolName = 'write_day_briefing';

/// Room for the briefing and for the thinking some models do before it
/// (see `goalSetupMaxTokens`).
const dayBriefingMaxTokens = 4000;

/// How many lines each list of the briefing holds at most.
const dayBriefingMaxLines = 5;

/// The briefing the planner's model wrote for a day, as of `writtenAt`.
typedef DayBriefingReport = ({
  String headline,
  String? time,
  List<String> progress,
  List<String> remaining,
  DateTime writtenAt,
});

/// Why a day briefing could not be read from the model's answer.
class DayBriefingException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'DayBriefingException: $message';
}

const Tool dayBriefingTool = Tool(
  type: 'function',
  function: FunctionDefinition(
    name: dayBriefingToolName,
    description:
        'Publish the day briefing. You MUST call this tool exactly once, '
        'and respond with nothing else.',
    parameters: {
      'type': 'object',
      'properties': {
        'headline': {
          'type': 'string',
          'description':
              'One or two plain sentences: where the day stands now and what '
              'matters most in what is left of it.',
        },
        'time': {
          'type': 'string',
          'description':
              'One or two sentences on where the recorded time went and '
              'whether it went to what the day is for (the due work, the '
              'focus, the goals). Empty when no time is recorded yet.',
        },
        'progress': {
          'type': 'array',
          'maxItems': dayBriefingMaxLines,
          'items': {'type': 'string'},
          'description':
              'What got done or substantially moved this day, a short line '
              'each, checked-off checklist items included. Empty when '
              'nothing has.',
        },
        'remaining': {
          'type': 'array',
          'maxItems': dayBriefingMaxLines,
          'items': {'type': 'string'},
          'description':
              'What is still open for the day, most important first, a short '
              'line each, naming the open checklist items that matter.',
        },
      },
      'required': ['headline', 'time', 'progress', 'remaining'],
    },
  ),
);

/// The system message: how the briefing reads, in [languageCode].
String dayBriefingSystemMessage(String languageCode) =>
    'You brief the user on their day in a few plain lines, from the facts '
    'you are given and nothing else. Before any time is recorded it is a '
    'morning briefing: what the day asks of them. Later it says where they '
    'stand and what remains. What the goals ask for today is already shown '
    'to the user above your words, so do not list it again: weigh the day '
    'against it, and say where the day makes room for a goal that needs '
    'them today or crowds it out. Do not repeat the lists back: judge them. '
    'Name tasks by their titles, never by ids. Never invent work, times or '
    'progress. Write in the language with the code "$languageCode", '
    'addressing the user as "you". No markdown. Call $dayBriefingToolName '
    'exactly once.';

/// The prompt: the day's facts, as JSON.
String dayBriefingPrompt(DayBriefingFacts facts) =>
    'The day, as it stands:\n'
    '${const JsonEncoder.withIndent('  ').convert(facts.toJson())}';

/// Writes [facts]' briefing with [profile]'s thinking model, as that model
/// is configured: whichever model and provider the planner's profile names.
///
/// Only [facts] reach the model: see [DayBriefingFacts] for what they can
/// hold.
Future<DayBriefingReport> writeDayBriefing({
  required CloudInferenceRepository repository,
  required ResolvedProfile profile,
  required DayBriefingFacts facts,
  required String languageCode,
  required DateTime writtenAt,
}) async {
  final answer = await repository.generateToolCalls(
    prompt: dayBriefingPrompt(facts),
    systemMessage: dayBriefingSystemMessage(languageCode),
    model: profile.thinkingModelId,
    provider: profile.thinkingProvider,
    temperature: 0.3,
    maxCompletionTokens: dayBriefingMaxTokens,
    geminiThinkingMode: GeminiThinkingMode.minimal,
    reasoningEffort: ReasoningEffort.minimal,
    tools: const [dayBriefingTool],
    toolChoice: forcedToolChoiceFor(
      modelId: profile.thinkingModelId,
      toolName: dayBriefingToolName,
    ),
    attribution: const OneShotGenerationAttribution(
      workType: AiWorkType.textGeneration,
    ),
  );
  return parseDayBriefingToolCall(answer.toolCalls, writtenAt: writtenAt);
}

/// The briefing in [toolCalls]' [dayBriefingToolName] call.
DayBriefingReport parseDayBriefingToolCall(
  List<ToolCall> toolCalls, {
  required DateTime writtenAt,
}) {
  final call = toolCalls
      .where((c) => c.function.name == dayBriefingToolName)
      .firstOrNull;
  if (call == null) {
    throw const DayBriefingException('no $dayBriefingToolName call');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(call.function.arguments);
  } on FormatException {
    throw const DayBriefingException('arguments are not JSON');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const DayBriefingException('arguments are not an object');
  }
  final headline = switch (decoded['headline']) {
    final String text => text.trim(),
    _ => '',
  };
  if (headline.isEmpty) {
    throw const DayBriefingException('no headline');
  }
  List<String> lines(Object? value) => [
    if (value is List)
      for (final line in value)
        if (line is String && line.trim().isNotEmpty) line.trim(),
  ].take(dayBriefingMaxLines).toList();
  final time = switch (decoded['time']) {
    final String text when text.trim().isNotEmpty => text.trim(),
    _ => null,
  };
  return (
    headline: headline,
    time: time,
    progress: lines(decoded['progress']),
    remaining: lines(decoded['remaining']),
    writtenAt: writtenAt,
  );
}
