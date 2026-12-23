import 'dart:convert';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';
import 'package:openai_dart/openai_dart.dart';

/// Room for the proposal and for the thinking some models do before it:
/// at 800 tokens Mistral Large 4 spent the whole limit thinking and never
/// made the call (1 of 15 proposals; 15 of 15 with this and minimal thinking).
const goalSetupMaxTokens = 8000;

/// A part of the proposal the coach words.
enum GoalSetupPart { title, nextStep, promise }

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
    this.about = '',
    this.why = '',
    this.nextStep = '',
    this.nextStepDue,
    this.habits = const [],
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

  /// What they said about the goal, tidied: a dictated answer carries every
  /// false start, and the goal page shows this for good.
  final String about;

  /// Why it matters to them; empty when they did not say.
  final String why;

  /// The one task to do first, or empty.
  final String nextStep;
  final DateTime? nextStepDue;

  /// What they do over and over, each counted by the week.
  final List<GoalHabitProposal> habits;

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
  /// no step, habit or promise: it lists the answers instead (ADR 0205).
  final bool changesMedicine;

  /// The parts that are the coach's idea rather than the user's words. A
  /// habit says so itself ([GoalHabitProposal.suggested]).
  final Set<GoalSetupPart> suggested;

  bool get hasPromise => promiseWhen.isNotEmpty && promiseThen.isNotEmpty;

  /// A copy with the named parts replaced by the user, who then is the one
  /// who said them. A promise is dropped by passing its parts empty.
  GoalSetupProposal copyWith({
    String? title,
    String? nextStep,
    List<GoalHabitProposal>? habits,
    String? promiseWhen,
    String? promiseThen,
    List<GoalSetupMeasurement>? measurements,
    List<String>? notIncluded,
  }) => GoalSetupProposal(
    title: title ?? this.title,
    about: about,
    why: why,
    nextStep: nextStep ?? this.nextStep,
    // The day belonged to the step it was proposed for.
    nextStepDue: nextStep == null ? nextStepDue : null,
    habits: habits ?? this.habits,
    promiseWhen: promiseWhen ?? this.promiseWhen,
    promiseThen: promiseThen ?? this.promiseThen,
    measurements: measurements ?? this.measurements,
    notIncluded: notIncluded ?? this.notIncluded,
    reworded: reworded,
    changesMedicine: changesMedicine,
    suggested: {
      for (final part in suggested)
        if (switch (part) {
          GoalSetupPart.title => title == null,
          GoalSetupPart.nextStep => nextStep == null,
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

/// The longest tidied account of the goal, or of why it matters.
const goalSetupAboutLimit = 400;

/// The most habits taken from one conversation.
const goalSetupHabitLimit = 10;

/// The weekly count a habit starts from when neither the user nor the model
/// gave one.
const goalSetupDefaultPerWeek = 3;

/// The most left-out items taken from the model.
const goalSetupNotIncludedLimit = 5;

const _poundsToKilograms = 0.45359237;

const Tool goalSetupTool = Tool(
  type: 'function',
  function: FunctionDefinition(
    name: goalSetupToolName,
    description:
        'Proposes the goal the user described, the habits that carry it, its '
        'next step and, where the answers give one, a promise.',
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
        'about': {
          'type': 'string',
          'description':
              'What they said about the goal, in one to three tidy sentences: '
              'their words and meaning without filler, false starts and '
              'repetition. No commitments that are in habits.',
        },
        'why': {
          'type': 'string',
          'description':
              'Why it matters to them, in one tidy sentence of theirs. Empty '
              'when they did not say.',
        },
        'next_step': {
          'type': 'string',
          'description':
              'One concrete action they said they will do once, next. Empty '
              'when they named none. Never something they do repeatedly.',
        },
        'next_step_due': {
          'type': 'string',
          'description':
              'The day the next step is due as YYYY-MM-DD, only when the '
              'user named a day. Otherwise empty.',
        },
        'habits': {
          'type': 'array',
          'description':
              'Everything they do, or want to do, over and over: one habit for '
              'each activity with its own count. "One release on iOS and one '
              'on Android every week" is two habits. Something they already do '
              'and want tracked is a habit too. Empty when there is none.',
          'items': {
            'type': 'object',
            'properties': {
              ...goalHabitFields,
              'measurable': {
                'type': 'string',
                'description':
                    'The name of the one of their_measurements that records '
                    'this activity, copied exactly. Otherwise empty.',
              },
            },
            'required': ['title', 'timesPerWeek'],
          },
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
              'Plans, deadlines and measures from their answers that no other '
              'field holds, at most four short items in their own words. '
              'Anything repeated belongs in habits, not here. Leave out '
              'what is in about or why.',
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
              'The hard situation they said they have a plan for, as a clause '
              'that starts with the word for "When" in their language (for '
              'example "When I want to skip a run"). Empty when they named '
              'none.',
        },
        'promise_then': {
          'type': 'string',
          'description':
              'What they said they will do then, as a first-person '
              'sentence without a full stop (for example "I put on my shoes '
              'and walk for ten minutes"). Empty when they named none.',
        },
      },
      'required': [
        'goal_title',
        'about',
        'habits',
        'measurements',
        'not_included',
        'changes_medicine',
      ],
    },
  ),
);

/// The system message: how the proposal is made, in [languageCode].
String goalSetupSystemMessage(String languageCode) =>
    'You are a warm, plain-spoken coach. A person told you about something '
    'they want. Turn the conversation into one proposal by calling '
    '$goalSetupToolName exactly once. Keep their words and their meaning; '
    'tidy spelling and filler only. Never add ambitions, numbers, deadlines '
    'or advice they did not give, apart from the weekly count of a habit '
    'when they named none. Something they already do is a habit to track, '
    'not a first step to take. Days they say they already did it on go into '
    "that habit's done fields. What fits no other field goes into "
    'not_included. Decide quickly. Write every field in the language with '
    'the code "$languageCode".';

/// Asks [profile]'s thinking model for the proposal. What reaches it is
/// [goalSetupPrompt] and nothing else.
Future<GoalSetupProposal> writeGoalSetup({
  required CloudInferenceRepository repository,
  required ResolvedProfile profile,
  required GoalSetupInput input,
  required String languageCode,
  required DateTime today,
}) async {
  final answer = await repository.generateToolCalls(
    prompt: goalSetupPrompt(input, today),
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
  return parseGoalSetupToolCall(answer.toolCalls, input, today: today);
}

/// The proposal in [toolCalls]' [goalSetupToolName] call, checked against
/// the [input] it was made from.
///
/// A habit needs its name, a promise both parts, a due day a real date:
/// anything less drops that part and keeps the rest.
///
/// What the user said is decided here, not by the model: a target counts
/// only when its digits stand in the answers, and a part whose words do not
/// is marked [GoalSetupProposal.suggested].
GoalSetupProposal parseGoalSetupToolCall(
  List<ToolCall> toolCalls,
  GoalSetupInput input, {
  required DateTime today,
}) {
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
  final said = input.said;

  final title = text('goal_title');
  if (title.isEmpty) throw const GoalSetupException('no goal title');
  final when = text('promise_when');
  final then = text('promise_then');
  final hasPromise = when.isNotEmpty && then.isNotEmpty;
  final nextStep = text('next_step');
  final measurements = _measurements(arguments['measurements'], said);
  final about = _text(arguments['about'], limit: goalSetupAboutLimit);
  final why = _text(arguments['why'], limit: goalSetupAboutLimit);
  if (arguments['changes_medicine'] == true) {
    // No part of the model's wording is trusted here: a softened "take it
    // easier with the tablets" would still be a dose change as a task.
    return GoalSetupProposal(
      title: title,
      about: input.turns.first.answer,
      why: standsInWords(why, said) ? why : '',
      measurements: measurements,
      changesMedicine: true,
      notIncluded: [
        for (final turn in input.turns.skip(1))
          if (turn.answer.trim().isNotEmpty) _text(turn.answer),
      ],
      suggested: {if (!isGroundedIn(title, said)) GoalSetupPart.title},
    );
  }
  final habits = <GoalHabitProposal>[];
  if (arguments['habits'] case final List<dynamic> items) {
    for (final item in items.whereType<Map<String, dynamic>>()) {
      final habit = _habit(item, input, today: today);
      if (habit != null && !habits.any(habit.sameHabit)) habits.add(habit);
      if (habits.length == goalSetupHabitLimit) break;
    }
  }
  final notIncluded = switch (arguments['not_included']) {
    final List<dynamic> items =>
      items
          .map(_text)
          // What the goal's own words hold is not left out of it.
          .where(
            (item) =>
                item.isNotEmpty &&
                !standsInWords(item, about) &&
                !standsInWords(item, why),
          )
          .toSet()
          .take(goalSetupNotIncludedLimit)
          .toList(),
    _ => const <String>[],
  };
  return GoalSetupProposal(
    title: title,
    // Words that are not theirs are no account of what they said.
    about: isGroundedIn(about, said) ? about : input.turns.first.answer,
    why: isGroundedIn(why, said) ? why : '',
    nextStep: nextStep,
    nextStepDue: nextStep.isEmpty ? null : parseGoalDay(text('next_step_due')),
    habits: habits,
    promiseWhen: hasPromise ? when : '',
    promiseThen: hasPromise ? then : '',
    measurements: measurements,
    notIncluded: notIncluded,
    reworded: {
      for (final item in notIncluded)
        if (!standsInWords(item, said) && !isGroundedIn(item, said, share: 1))
          item,
    },
    suggested: {
      if (!isGroundedIn(title, said)) GoalSetupPart.title,
      if (nextStep.isNotEmpty && !isGroundedIn(nextStep, said))
        GoalSetupPart.nextStep,
      if (hasPromise && !isGroundedIn('$when $then', said))
        GoalSetupPart.promise,
    },
  );
}

/// The habit in [item], counted by the week. One of the measurables the user
/// chose checks it off when the model names it; any other name is ignored.
GoalHabitProposal? _habit(
  Map<String, dynamic> item,
  GoalSetupInput input, {
  required DateTime today,
}) {
  final habit = parseGoalHabit(item, today: today, said: input.said);
  if (habit == null) return null;
  final measurable = input.measurables
      .where((chosen) => chosen.name == _text(item['measurable']))
      .firstOrNull;
  return GoalHabitProposal(
    title: habit.title,
    perWeek: habit.perWeek == 0 ? goalSetupDefaultPerWeek : habit.perWeek,
    isMedicine: habit.isMedicine,
    days: habit.days,
    daysSaid: habit.daysSaid,
    searchWords: habit.searchWords,
    checkedBy: measurable == null
        ? null
        : AutoCompleteRule.measurable(
            dataTypeId: measurable.id,
            title: measurable.name,
          ),
    suggested: habit.suggested || habit.perWeek == 0,
  );
}

/// [value] trimmed and cut to [limit]; empty when no string.
String _text(Object? value, {int limit = goalSetupTextLimit}) {
  if (value is! String) return '';
  final trimmed = value.trim();
  return trimmed.length <= limit ? trimmed : trimmed.substring(0, limit);
}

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
