import 'dart:convert';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';
import 'package:openai_dart/openai_dart.dart';

/// Room for the proposal and for the thinking some models do before it:
/// at 800 tokens Mistral Large 4 spent the whole limit thinking and never
/// made the call (1 of 15 proposals; 15 of 15 with this and minimal thinking).
const goalSetupMaxTokens = 8000;

/// What the user answered to the coach's four questions, as said or
/// written. A skipped question is empty.
typedef GoalSetupAnswers = ({
  String want,
  String best,
  String firstStep,
  String hardDays,
});

/// A part of the proposal the coach words.
enum GoalSetupPart { title, nextStep, routine, promise }

/// What a goal can watch by itself, from the readings already on the device.
enum GoalSetupMeasure { bloodPressure, weight, steps }

/// Something the user wants watched. [target] is null while no number of
/// theirs is known; nothing is counted then.
class GoalSetupMeasurement {
  const new({
    required this.measure,
    this.target,
    this.lowerTarget,
    this.direction = GoalDirection.atMost,
  });

  final GoalSetupMeasure measure;

  /// The systolic number for blood pressure, kilograms for weight.
  final num? target;

  /// The diastolic number; blood pressure only.
  final num? lowerTarget;
  final GoalDirection direction;
}

/// What the coach proposes from the answers, each part open to change
/// before anything is saved.
class GoalSetupProposal {
  const new({
    required this.title,
    this.nextStep = '',
    this.nextStepDue,
    this.routine = '',
    this.routinePerWeek = 0,
    this.routineIsMedicine = false,
    this.promiseWhen = '',
    this.promiseThen = '',
    this.measurements = const [],
    this.notIncluded = const [],
    this.reworded = const {},
    this.changesMedicine = false,
    this.suggested = const {},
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

  /// The routine is taking a medicine: see `HabitDefinition.isMedicine`.
  final bool routineIsMedicine;

  /// The promise's two parts; both empty without one.
  final String promiseWhen;
  final String promiseThen;

  final List<GoalSetupMeasurement> measurements;

  /// What the user said that no part of the proposal covers.
  final List<String> notIncluded;

  /// Those of [notIncluded] that are not wholly in the user's words: put
  /// differently, translated, or made up. Shown as the coach's, never dropped,
  /// since code cannot tell a translation from an invention.
  final Set<String> reworded;

  /// An answer would stop, start or change medicine. The coach then proposes
  /// no step, routine or promise: it lists the answers instead (ADR 0205).
  final bool changesMedicine;

  /// The parts that are the coach's idea rather than the user's words.
  final Set<GoalSetupPart> suggested;

  bool get hasRoutine => routine.isNotEmpty && routinePerWeek > 0;
  bool get hasPromise => promiseWhen.isNotEmpty && promiseThen.isNotEmpty;

  /// A copy with the named parts replaced by the user, who then is the one
  /// who said them. A routine or promise is dropped by passing its parts
  /// empty.
  GoalSetupProposal copyWith({
    String? title,
    String? nextStep,
    String? routine,
    int? routinePerWeek,
    bool? routineIsMedicine,
    String? promiseWhen,
    String? promiseThen,
    List<GoalSetupMeasurement>? measurements,
  }) => GoalSetupProposal(
    title: title ?? this.title,
    nextStep: nextStep ?? this.nextStep,
    // The day belonged to the step it was proposed for.
    nextStepDue: nextStep == null ? nextStepDue : null,
    routine: routine ?? this.routine,
    routinePerWeek: routinePerWeek ?? this.routinePerWeek,
    routineIsMedicine: routineIsMedicine ?? this.routineIsMedicine,
    promiseWhen: promiseWhen ?? this.promiseWhen,
    promiseThen: promiseThen ?? this.promiseThen,
    measurements: measurements ?? this.measurements,
    notIncluded: notIncluded,
    reworded: reworded,
    changesMedicine: changesMedicine,
    suggested: {
      for (final part in suggested)
        if (switch (part) {
          GoalSetupPart.title => title == null,
          GoalSetupPart.nextStep => nextStep == null,
          GoalSetupPart.routine => routine == null && routinePerWeek == null,
          GoalSetupPart.promise => promiseWhen == null && promiseThen == null,
        })
          part,
    },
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

/// The most left-out items taken from the model.
const goalSetupNotIncludedLimit = 5;

const _poundsToKilograms = 0.45359237;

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
        'routine_count_quote': {
          'type': 'string',
          'description':
              'The words from their answers that say how often the routine is '
              'done, copied exactly (for example "three times a week"). Empty '
              'when they did not say it and the count is your suggestion.',
        },
        'routine_is_medicine': {
          'type': 'boolean',
          'description':
              'True when the routine is taking a medicine, a tablet or an '
              'injection. It is then kept out of notifications.',
        },
        'measurements': {
          'type': 'array',
          'description':
              'What they want to keep an eye on, only from the kinds listed '
              'and only when they mention it. Leave out anything else.',
          'items': {
            'type': 'object',
            'properties': {
              'kind': {
                'type': 'string',
                'enum': ['blood_pressure', 'weight', 'steps'],
              },
              'target': {
                'type': 'number',
                'description':
                    'The number they want to reach, exactly as they said it: '
                    'for blood pressure the upper one, for steps the steps a '
                    'day. 0 when they named no target. Never a reading they '
                    'have now, and never a number you know from elsewhere.',
              },
              'lower_target': {
                'type': 'number',
                'description':
                    'For blood pressure, the lower number of the target they '
                    'said. Otherwise 0.',
              },
              'unit': {
                'type': 'string',
                'enum': ['kg', 'lb'],
                'description': 'For weight, the unit they used.',
              },
              'direction': {
                'type': 'string',
                'enum': ['at_most', 'at_least'],
                'description':
                    'For weight: at_most to get down to the target, at_least '
                    'to get up to it.',
              },
            },
            'required': ['kind'],
          },
        },
        'not_included': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'Activities, plans, deadlines and measures from their answers '
              'that are not in next_step, routine, measurements or the '
              'promise, at most four short items in their own words. There '
              'is room for one routine only, so a second activity goes here, '
              'even when the title names it. Leave out the best thing about '
              'it: that is kept as it is.',
        },
        'changes_medicine': {
          'type': 'boolean',
          'description':
              'True when any answer is about stopping, skipping, starting or '
              'swapping a medicine, or changing its dose. False for taking '
              'medicine as prescribed.',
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
      'required': [
        'goal_title',
        'measurements',
        'not_included',
        'changes_medicine',
      ],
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
    'a routine when they named none. What fits '
    'no other field goes into not_included. Decide quickly. Write every field in the '
    'language with the code "$languageCode".';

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
  return parseGoalSetupToolCall(answer.toolCalls, answers);
}

/// The proposal in [toolCalls]' [goalSetupToolName] call, checked against
/// the [answers] it was made from.
///
/// A routine needs its name and a count of 1 to 7, a promise both parts, a
/// due day a real date: anything less drops that part and keeps the rest.
///
/// What the user said is decided here, not by the model: a target counts
/// only when its digits stand in the answers, and a part whose words do not
/// is marked [GoalSetupProposal.suggested].
GoalSetupProposal parseGoalSetupToolCall(
  List<ToolCall> toolCalls,
  GoalSetupAnswers answers,
) {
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
  String text(String key) => _text(arguments[key]);
  final said = [
    answers.want,
    answers.best,
    answers.firstStep,
    answers.hardDays,
  ].join('\n');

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
  final measurements = _measurements(arguments['measurements'], said);
  if (arguments['changes_medicine'] == true) {
    // No part of the model's wording is trusted here: a softened "take it
    // easier with the tablets" would still be a dose change as a task.
    return GoalSetupProposal(
      title: title,
      measurements: measurements,
      changesMedicine: true,
      notIncluded: [
        for (final answer in [answers.firstStep, answers.hardDays])
          if (answer.trim().isNotEmpty) _text(answer),
      ],
      suggested: {if (!isGroundedIn(title, said)) GoalSetupPart.title},
    );
  }
  final countQuote = text('routine_count_quote');
  final countsQuoted = {
    for (final match in _weeklyCount.allMatches(countQuote))
      int.parse(match[0]!),
  };
  final countSaid =
      _standsIn(countQuote, said) &&
      // shortcut: only digits are compared, so "twice" beside a count of 3 is
      // believed; compare number words per language if a model ever does that.
      (countsQuoted.isEmpty || countsQuoted.contains(perWeek));
  final notIncluded = switch (arguments['not_included']) {
    final List<dynamic> items =>
      items
          .map(_text)
          // What is good about the goal is saved as its reason.
          .where((item) => item.isNotEmpty && !_standsIn(item, answers.best))
          .toSet()
          .take(goalSetupNotIncludedLimit)
          .toList(),
    _ => const <String>[],
  };
  return GoalSetupProposal(
    title: title,
    nextStep: nextStep,
    nextStepDue: nextStep.isEmpty ? null : _calendarDay(text('next_step_due')),
    routine: routine,
    routinePerWeek: routine.isEmpty ? 0 : perWeek,
    routineIsMedicine:
        routine.isNotEmpty && arguments['routine_is_medicine'] == true,
    promiseWhen: hasPromise ? when : '',
    promiseThen: hasPromise ? then : '',
    measurements: measurements,
    notIncluded: notIncluded,
    reworded: {
      for (final item in notIncluded)
        if (!_standsIn(item, said) && !isGroundedIn(item, said, share: 1)) item,
    },
    suggested: {
      if (!isGroundedIn(title, said)) GoalSetupPart.title,
      if (nextStep.isNotEmpty && !isGroundedIn(nextStep, said))
        GoalSetupPart.nextStep,
      if (routine.isNotEmpty && !(countSaid && isGroundedIn(routine, said)))
        GoalSetupPart.routine,
      if (hasPromise && !isGroundedIn('$when $then', said))
        GoalSetupPart.promise,
    },
  );
}

/// [value] trimmed and cut to [goalSetupTextLimit]; empty when no string.
String _text(Object? value) {
  if (value is! String) return '';
  final trimmed = value.trim();
  return trimmed.length <= goalSetupTextLimit
      ? trimmed
      : trimmed.substring(0, goalSetupTextLimit);
}

/// [text] to compare by: lower-case words between single spaces, with one at
/// either end so that only whole words match.
String _squashed(String text) =>
    ' ${text.toLowerCase().replaceAll(_notWord, ' ').trim()} ';

/// Whether [words] stand in [text] as they are, letter case and punctuation
/// aside. Nothing stands nowhere.
bool _standsIn(String words, String text) =>
    _squashed(words).trim().isNotEmpty &&
    _squashed(text).contains(_squashed(words));

/// A count of 1 to 7 on its own, not a digit of "8,000" or "10".
final _weeklyCount = RegExp(r'(?<!\d|\d[.,])[1-7](?!\d|[.,]\d)');

final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// The measurements in [value], one per kind. A target [said] does not hold
/// is left open rather than believed.
List<GoalSetupMeasurement> _measurements(Object? value, String said) {
  if (value is! List) return const [];
  final numbers = _numbersIn(said);
  num? stated(Object? target) =>
      target is num && target > 0 && numbers.contains(target) ? target : null;
  final found = <GoalSetupMeasure, GoalSetupMeasurement>{};
  for (final item in value.whereType<Map<String, dynamic>>()) {
    final target = stated(item['target']);
    final measurement = switch (item['kind']) {
      'blood_pressure' => _bloodPressure(target, stated(item['lower_target'])),
      'weight' => GoalSetupMeasurement(
        measure: GoalSetupMeasure.weight,
        target: target != null && item['unit'] == 'lb'
            ? (target * _poundsToKilograms * 10).round() / 10
            : target,
        direction: item['direction'] == 'at_least'
            ? GoalDirection.atLeast
            : GoalDirection.atMost,
      ),
      'steps' => GoalSetupMeasurement(
        measure: GoalSetupMeasure.steps,
        target: target,
        direction: GoalDirection.atLeast,
      ),
      _ => null,
    };
    if (measurement != null) {
      found.putIfAbsent(measurement.measure, () => measurement);
    }
  }
  return found.values.toList();
}

/// Half a target, or one the wrong way round, is a misreading: left open.
GoalSetupMeasurement _bloodPressure(num? upper, num? lower) {
  final usable = upper != null && (lower == null || lower < upper);
  return GoalSetupMeasurement(
    measure: GoalSetupMeasure.bloodPressure,
    target: usable ? upper : null,
    lowerTarget: usable ? lower : null,
  );
}

/// Every number [text] can be read to hold: "10,000" is ten thousand in one
/// language and ten in another, and "140 130" is two numbers or one, so each
/// reading is in.
Set<num> _numbersIn(String text) => {
  for (final match in RegExp(r'\d+(?:[.,]\d+)?').allMatches(text))
    ?num.tryParse(match[0]!.replaceAll(',', '.')),
  for (final match in RegExp(
    r"\d{1,3}(?:[.,'’\s]\d{3})+(?!\d)",
  ).allMatches(text))
    ?num.tryParse(match[0]!.replaceAll(RegExp(r'\D'), '')),
};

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
