import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';
import 'package:openai_dart/openai_dart.dart';

/// Name of the one tool a planning turn answers through.
const eveningPlanTurnToolName = 'record_planning_turn';

/// The most a planning turn may answer with: a reply of two sentences and a
/// handful of short fields.
const eveningPlanTurnMaxTokens = 700;

/// How many of the session's latest turns the model is shown.
const eveningPlanTurnHistory = 6;

/// The planning agent's standing instructions. Static, so every turn of
/// every session shares one cacheable prefix.
const eveningPlanTurnSystemMessage =
    'You help the user plan tomorrow in a short evening chat that should take '
    'about three minutes. The app shows the cards and asks the questions. '
    'You read what the user just said or typed and report it by calling '
    '$eveningPlanTurnToolName exactly once, and respond with nothing else.\n'
    '\n'
    'Rules:\n'
    '- Fill every field the words answer, also for steps the app has not '
    'asked yet, so those steps can be skipped. Leave out every field the '
    'words do not answer.\n'
    "- Item titles are the user's own wording, shortened only by dropping "
    'filler. Never invent an item, an estimate, an appointment or a first '
    'step.\n'
    '- Refer to a leftover, candidate or plan item by its id when it has '
    'one.\n'
    '- reply: at most two short sentences, supportive and matter-of-fact, in '
    'the language the user speaks, and never a question. Leave it out when '
    'nothing needs saying.\n'
    '- follow_up: one single-sentence question, only when the current step '
    'cannot be settled from what was said. Never more than one.\n'
    "- When the user talks about something that is not tomorrow's plan, put "
    'it in note in their words and use reply to return to the plan.\n'
    '- confirm is true only when the app has read the whole plan back and '
    'the user clearly approves it. stop is true when the user wants to stop '
    'for now.\n'
    '- A dropped or moved leftover is a neutral decision; do not comment on '
    'it.';

/// The planning turn's tool: every card's answer as a typed field.
const ChatCompletionTool eveningPlanTurnTool = ChatCompletionTool(
  type: ChatCompletionToolType.function,
  function: FunctionObject(
    name: eveningPlanTurnToolName,
    description:
        'Report what the user just said about tomorrow. You MUST call this '
        'tool exactly once, and respond with nothing else.',
    parameters: {
      'type': 'object',
      'properties': {
        EveningPlanTurnArgs.reply: {
          'type': 'string',
          'description': 'At most two short sentences back to the user.',
        },
        EveningPlanTurnArgs.followUp: {
          'type': 'string',
          'description': 'One single-sentence question, only when needed.',
        },
        EveningPlanTurnArgs.itemsNamed: {
          'type': 'array',
          'description':
              'Everything the user named for tomorrow that is not listed '
              'yet, in their wording.',
          'items': {
            'type': 'object',
            'properties': {
              EveningPlanTurnArgs.title: {'type': 'string'},
              EveningPlanTurnArgs.minutes: {
                'type': 'integer',
                'description': 'Only when the user gave an estimate.',
              },
            },
            'required': [EveningPlanTurnArgs.title],
          },
        },
        EveningPlanTurnArgs.carryOvers: {
          'type': 'array',
          'description': "Decisions on today's leftovers.",
          'items': {
            'type': 'object',
            'properties': {
              EveningPlanTurnArgs.id: {'type': 'string'},
              EveningPlanTurnArgs.decision: {
                'type': 'string',
                'enum': ['tomorrow', 'move', 'drop'],
              },
              EveningPlanTurnArgs.movedTo: {
                'type': 'string',
                'description': 'YYYY-MM-DD, for a move to a named day.',
              },
            },
            'required': [
              EveningPlanTurnArgs.id,
              EveningPlanTurnArgs.decision,
            ],
          },
        },
        EveningPlanTurnArgs.mustDo: {
          'type': 'string',
          'description':
              'The one item that has to happen tomorrow: an id, or the '
              "user's wording for a new one.",
        },
        EveningPlanTurnArgs.furtherItems: {
          'type': 'array',
          'description':
              'Every item wanted beside the must-do, by id or wording. '
              'An empty list means nothing more.',
          'items': {'type': 'string'},
        },
        EveningPlanTurnArgs.estimates: {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              EveningPlanTurnArgs.item: {'type': 'string'},
              EveningPlanTurnArgs.minutes: {'type': 'integer'},
            },
            'required': [
              EveningPlanTurnArgs.item,
              EveningPlanTurnArgs.minutes,
            ],
          },
        },
        EveningPlanTurnArgs.startCue: {
          'type': 'string',
          'description': 'What the must-do comes after, e.g. "after lunch".',
        },
        EveningPlanTurnArgs.firstStep: {
          'type': 'string',
          'description': 'The first small step of the must-do.',
        },
        EveningPlanTurnArgs.outcomes: {
          'type': 'array',
          'description': 'Plan items the user reports on.',
          'items': {
            'type': 'object',
            'properties': {
              EveningPlanTurnArgs.item: {'type': 'string'},
              EveningPlanTurnArgs.outcome: {
                'type': 'string',
                'enum': ['open', 'done', 'moved', 'dropped'],
              },
            },
            'required': [
              EveningPlanTurnArgs.item,
              EveningPlanTurnArgs.outcome,
            ],
          },
        },
        EveningPlanTurnArgs.removeItems: {
          'type': 'array',
          'description': 'Plan items the user takes out of the plan.',
          'items': {'type': 'string'},
        },
        EveningPlanTurnArgs.note: {
          'type': 'string',
          'description': 'Something said that is not about the plan.',
        },
        EveningPlanTurnArgs.confirm: {'type': 'boolean'},
        EveningPlanTurnArgs.stop: {'type': 'boolean'},
      },
    },
  ),
);

/// Pins the model to [eveningPlanTurnTool], or null for a model that answers
/// a pin in prose (see [forcedToolChoiceFor]).
ChatCompletionToolChoiceOption? eveningPlanTurnToolChoiceFor(String modelId) =>
    forcedToolChoiceFor(modelId: modelId, toolName: eveningPlanTurnToolName);

/// Thrown when the model's answer holds no readable planning turn.
class EveningPlanTurnException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'EveningPlanTurnException($message)';
}

/// The arguments of the [eveningPlanTurnToolName] call among [toolCalls].
///
/// Throws [EveningPlanTurnException] when there is no such call or its
/// arguments are not a JSON object; what is inside is checked field by field
/// when it is applied (`applyEveningPlanTurn`).
Map<String, Object?> parseEveningPlanTurnCall(
  List<ChatCompletionMessageToolCall> toolCalls,
) {
  final call = toolCalls.firstWhereOrNull(
    (call) => call.function.name == eveningPlanTurnToolName,
  );
  if (call == null) {
    throw const EveningPlanTurnException('no $eveningPlanTurnToolName call');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(call.function.arguments);
  } on FormatException {
    throw const EveningPlanTurnException('arguments are not JSON');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const EveningPlanTurnException('arguments are not an object');
  }
  return decoded;
}

/// What the app asked at [step], in words for the model.
String _asked(EveningPlanStep step) => switch (step) {
  EveningPlanStep.opener =>
    'How did today go, and what is on your mind for tomorrow?',
  EveningPlanStep.leftovers =>
    "What happens with each of today's unfinished items: tomorrow, move or "
        'drop?',
  EveningPlanStep.mustDo => 'If only one thing gets done tomorrow, which one?',
  EveningPlanStep.furtherItems => 'What else should fit in tomorrow?',
  EveningPlanStep.estimates => 'Roughly how long will this item take?',
  EveningPlanStep.startCue =>
    'What does the must-do come after, and what is its first small step?',
  EveningPlanStep.confirm => 'Here is the whole plan. Save it?',
  EveningPlanStep.done =>
    'The plan is saved. The user may report on items or change the plan.',
};

// Written out rather than formatted by `intl`: the prompt is for the model,
// in English, and is built where no locale data may be loaded.
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _clock(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// The user message of one planning turn: the planned day as the app knows
/// it, the plan so far, what the app just asked, and what the user said.
String renderEveningPlanTurnPrompt({
  required EveningPlanData plan,
  required EveningPlanContext context,
  required String said,
}) {
  final date = plan.planDate;
  final step = eveningPlanStep(plan);
  final buffer = StringBuffer()
    ..writeln(
      'Plan for: ${date.toIso8601String().substring(0, 10)} '
      '(${_weekdays[date.weekday - 1]})',
    )
    ..writeln(
      'Free time: '
      '${plan.freeMinutes == null ? 'unknown' : '${plan.freeMinutes} minutes'}',
    )
    ..writeln()
    ..writeln('Appointments:');
  if (context.appointments.isEmpty) buffer.writeln('- none');
  for (final appointment in context.appointments) {
    buffer.writeln(
      '- ${_clock(appointment.start)}–${_clock(appointment.end)} '
      '${appointment.title}',
    );
  }
  buffer
    ..writeln()
    ..writeln('Leftovers from today (id — title — decision):');
  if (plan.carryOvers.isEmpty) buffer.writeln('- none');
  for (final carryOver in plan.carryOvers) {
    buffer.writeln(
      '- ${carryOver.id} — ${carryOver.title} — '
      '${carryOver.decision?.name ?? 'undecided'}',
    );
  }
  buffer
    ..writeln()
    ..writeln('Candidates (id — title):');
  final candidates = eveningPlanCandidates(
    plan,
    suggestions: context.suggestions,
  );
  if (candidates.isEmpty) buffer.writeln('- none');
  for (final candidate in candidates) {
    buffer.writeln('- ${candidate.id} — ${candidate.title}');
  }
  buffer
    ..writeln()
    ..writeln('Plan so far (id — title; the first is the must-do):');
  if (plan.items.isEmpty) buffer.writeln('- empty');
  for (final item in plan.items) {
    buffer.writeln(
      [
        '- ${item.id} — ${item.title}',
        if (item.estimateMinutes != null) '${item.estimateMinutes} min',
        if (item.startCue != null) 'starts ${item.startCue}',
        if (item.firstStep != null) 'first step: ${item.firstStep}',
        if (item.outcome != EveningPlanItemOutcome.open) item.outcome.name,
      ].join(' — '),
    );
  }
  final recent = plan.turns.length > eveningPlanTurnHistory
      ? plan.turns.sublist(plan.turns.length - eveningPlanTurnHistory)
      : plan.turns;
  if (recent.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('Said so far:');
    for (final turn in recent) {
      buffer.writeln('${turn.fromUser ? 'User' : 'You'}: ${turn.text}');
    }
  }
  buffer
    ..writeln()
    ..writeln('The app just asked: ${_asked(step)}')
    ..writeln()
    ..writeln('The user now says:')
    ..write(said.trim());
  return buffer.toString();
}
