import 'dart:convert';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:openai_dart/openai_dart.dart';

/// Room for the proposal and for the thinking some models do before it:
/// at 800 tokens Mistral Large 4 spent the whole limit thinking and never
/// made the call (1 of 15 proposals; 15 of 15 with this and minimal thinking).
const goalSetupMaxTokens = 4000;

/// What the user answered to the coach's four questions, as said or
/// written. A skipped question is empty.
typedef GoalSetupAnswers = ({
  String want,
  String best,
  String firstStep,
  String hardDays,
});

/// What the coach proposes from the answers, each part open to change
/// before anything is saved.
class GoalSetupProposal {
  const new({
    required this.title,
    this.nextStep = '',
    this.nextStepDue,
    this.routine = '',
    this.routinePerWeek = 0,
    this.promiseWhen = '',
    this.promiseThen = '',
  });

  /// The goal: the outcome, in the user's words.
  final String title;

  /// The one task to do first, or empty.
  final String nextStep;
  final DateTime? nextStepDue;

  /// A habit counted each week, when the goal has one; empty otherwise.
  final String routine;

  /// How often a week [routine] is done, 1 to 7; 0 without a routine.
  final int routinePerWeek;

  /// The promise's two parts; both empty without one.
  final String promiseWhen;
  final String promiseThen;

  bool get hasRoutine => routine.isNotEmpty && routinePerWeek > 0;
  bool get hasPromise => promiseWhen.isNotEmpty && promiseThen.isNotEmpty;

  /// A copy with the named parts replaced. A routine or promise is dropped
  /// by passing its parts empty.
  GoalSetupProposal copyWith({
    String? title,
    String? nextStep,
    String? routine,
    int? routinePerWeek,
    String? promiseWhen,
    String? promiseThen,
  }) => GoalSetupProposal(
    title: title ?? this.title,
    nextStep: nextStep ?? this.nextStep,
    // The day belonged to the step it was proposed for.
    nextStepDue: nextStep == null ? nextStepDue : null,
    routine: routine ?? this.routine,
    routinePerWeek: routinePerWeek ?? this.routinePerWeek,
    promiseWhen: promiseWhen ?? this.promiseWhen,
    promiseThen: promiseThen ?? this.promiseThen,
  );
}

/// Raised when the model's answer holds no usable proposal.
class GoalSetupException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'GoalSetupException: $message';
}

/// Raised when no model is set up to write the proposal with.
class GoalSetupNoModelException implements Exception {
  const new();
}

/// The one tool the model answers through.
const goalSetupToolName = 'propose_goal_setup';

/// The longest goal title, next step or promise part taken from the model.
const goalSetupTextLimit = 160;

const Tool goalSetupTool = Tool(
  type: 'function',
  function: FunctionDefinition(
    name: goalSetupToolName,
    description:
        'Proposes the goal the user described, its first next step, and, '
        'where the answers give them, a weekly routine and a promise.',
    parameters: {
      'type': 'object',
      'properties': {
        'goal_title': {
          'type': 'string',
          'description':
              'The outcome the user wants, in their own words, at most ten '
              'words, without a full stop. Never a number, date or measure '
              'they did not say.',
        },
        'next_step': {
          'type': 'string',
          'description':
              'One small concrete action to do first, from their answer '
              'about the first step. Empty when they named none.',
        },
        'next_step_due': {
          'type': 'string',
          'description':
              'The day the next step is due as YYYY-MM-DD, only when the '
              'user named a day. Otherwise empty.',
        },
        'routine': {
          'type': 'string',
          'description':
              'Only when the goal is reached by repeating one activity: '
              'that activity in two to four words (for example "Run"). '
              'Empty for a goal that is reached by a series of different '
              'steps.',
        },
        'routine_times_per_week': {
          'type': 'integer',
          'description':
              'How often a week the routine is done, 1 to 7. Take the '
              'number the user said; without one, suggest a modest start. '
              '0 without a routine.',
        },
        'promise_when': {
          'type': 'string',
          'description':
              'The hard situation from their last answer, as a clause that '
              'starts with the word for "When" in their language (for '
              'example "When I want to skip a run"). Empty when they '
              'skipped that question.',
        },
        'promise_then': {
          'type': 'string',
          'description':
              'What they said they will do then, as a first-person '
              'sentence without a full stop (for example "I put on my shoes '
              'and walk for ten minutes"). Empty when they skipped that '
              'question.',
        },
      },
      'required': ['goal_title'],
    },
  ),
);

/// The system message: how the proposal is made, in [languageCode].
String goalSetupSystemMessage(String languageCode) =>
    'You are a warm, plain-spoken coach. A person answered four questions '
    'about something they want. Turn the answers into one proposal by '
    'calling $goalSetupToolName exactly once. Keep their words and their '
    'meaning; tidy spelling and filler only. Never add ambitions, numbers, '
    'deadlines or advice they did not give, apart from the weekly count of '
    'a routine when they named none. Write every field in the language '
    'with the code "$languageCode".';

/// The prompt: the four answers, and today for a day the user named.
String goalSetupPrompt(GoalSetupAnswers answers, DateTime today) =>
    'Today is ${today.toIso8601String().substring(0, 10)} '
    '(${_weekdays[today.weekday - 1]}).\n'
    '${const JsonEncoder.withIndent('  ').convert({
      'what_they_want': answers.want,
      'the_best_thing_about_it': answers.best,
      'a_small_first_step_this_week': answers.firstStep,
      'what_they_will_do_when_it_gets_hard': answers.hardDays,
    })}';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Asks [profile]'s thinking model for the proposal. Only the four answers
/// and today's date reach the model.
Future<GoalSetupProposal> writeGoalSetup({
  required CloudInferenceRepository repository,
  required ResolvedProfile profile,
  required GoalSetupAnswers answers,
  required String languageCode,
  required DateTime today,
}) async {
  final answer = await repository.generateToolCalls(
    prompt: goalSetupPrompt(answers, today),
    systemMessage: goalSetupSystemMessage(languageCode),
    model: profile.thinkingModelId,
    provider: profile.thinkingProvider,
    temperature: 0.2,
    maxCompletionTokens: goalSetupMaxTokens,
    geminiThinkingMode: GeminiThinkingMode.minimal,
    reasoningEffort: ReasoningEffort.minimal,
    tools: const [goalSetupTool],
    toolChoice: forcedToolChoiceFor(
      modelId: profile.thinkingModelId,
      toolName: goalSetupToolName,
    ),
    attribution: const OneShotGenerationAttribution(
      workType: AiWorkType.textGeneration,
    ),
  );
  return parseGoalSetupToolCall(answer.toolCalls);
}

/// The proposal in [toolCalls]' [goalSetupToolName] call.
///
/// A routine needs its name and a count of 1 to 7, a promise both parts, a
/// due day a real date: anything less drops that part and keeps the rest.
GoalSetupProposal parseGoalSetupToolCall(List<ToolCall> toolCalls) {
  final call = toolCalls
      .where((c) => c.function.name == goalSetupToolName)
      .firstOrNull;
  if (call == null) throw const GoalSetupException('no $goalSetupToolName');
  final Object? decoded;
  try {
    decoded = jsonDecode(call.function.arguments);
  } on FormatException {
    throw const GoalSetupException('arguments are not JSON');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const GoalSetupException('arguments are not an object');
  }
  final arguments = decoded;
  String text(String key) {
    final value = arguments[key];
    if (value is! String) return '';
    final trimmed = value.trim();
    return trimmed.length <= goalSetupTextLimit
        ? trimmed
        : trimmed.substring(0, goalSetupTextLimit);
  }

  final title = text('goal_title');
  if (title.isEmpty) throw const GoalSetupException('no goal title');
  final perWeek = switch (arguments['routine_times_per_week']) {
    final num count when count >= 1 && count <= 7 => count.toInt(),
    _ => 0,
  };
  final routine = perWeek == 0 ? '' : text('routine');
  final when = text('promise_when');
  final then = text('promise_then');
  final hasPromise = when.isNotEmpty && then.isNotEmpty;
  final nextStep = text('next_step');
  return GoalSetupProposal(
    title: title,
    nextStep: nextStep,
    nextStepDue: nextStep.isEmpty ? null : _calendarDay(text('next_step_due')),
    routine: routine,
    routinePerWeek: routine.isEmpty ? 0 : perWeek,
    promiseWhen: hasPromise ? when : '',
    promiseThen: hasPromise ? then : '',
  );
}

/// The local day `YYYY-MM-DD` names, or null when it is no such day:
/// `DateTime` would roll the 30th of February over into March.
DateTime? _calendarDay(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final date = DateTime(year, month, day);
  return date.year == year && date.month == month && date.day == day
      ? date
      : null;
}
