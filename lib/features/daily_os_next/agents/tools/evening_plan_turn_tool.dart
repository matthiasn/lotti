import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';
import 'package:openai_dart/openai_dart.dart';

/// Name of the one tool a planning turn answers through.
const eveningPlanTurnToolName = 'record_planning_turn';

/// The most a planning turn may answer with: a few sentences, the cards to
/// show, and a handful of short fields.
const eveningPlanTurnMaxTokens = 900;

/// How many of the session's latest turns the model is shown.
const eveningPlanTurnHistory = 8;

/// The planning agent's standing instructions. Static, so every turn of
/// every session shares one cacheable prefix.
const eveningPlanTurnSystemMessage =
    "You are the user's planning companion in a short evening chat that "
    'ends with a confirmed plan for tomorrow in about three minutes: what is '
    'left from today, the one must-do, two or three more items that fit the '
    'free time, rough estimates, what the must-do starts after and its first '
    'small step, and a read-back the user saves.\n'
    '\n'
    'Each turn you read what the user just said or typed and call '
    '$eveningPlanTurnToolName exactly once, and respond with nothing else. '
    'say holds your words; show holds the cards drawn under them. Taps on a '
    'card change the plan without you, so the plan you are shown is always '
    'current.\n'
    '\n'
    'Cards you may show:\n'
    '- ${EveningPlanParts.leftovers}: one decision per leftover from today '
    '(tomorrow, move, drop).\n'
    '- ${EveningPlanParts.mustDo}: pick the one thing that has to happen.\n'
    '- ${EveningPlanParts.moreItems}: pick a few more items, with the budget '
    'meter.\n'
    '- ${EveningPlanParts.estimate} (item: a plan item id): rough time '
    'chips.\n'
    '- ${EveningPlanParts.startCue}: what the must-do comes after and its '
    'first step.\n'
    '- ${EveningPlanParts.review}: the whole plan, editable, with Save.\n'
    "- ${EveningPlanParts.dayShape}: tomorrow's appointments and free time "
    'at a glance.\n'
    '- ${EveningPlanParts.budget}: planned time against free time.\n'
    '- ${EveningPlanParts.planSoFar}: the plan as it stands, compact.\n'
    '- ${EveningPlanParts.quickReplies} (options: up to '
    "$eveningPlanQuickRepliesMax short answers in the user's words): for a "
    'question of yours that no card answers; never beside a step card.\n'
    '\n'
    'Rules:\n'
    '- Lead: end say with the one next question, and show the card that '
    'answers it — usually the open card named in the prompt. Never more '
    'than one question.\n'
    '- say: at most three short sentences, warm and matter-of-fact, in the '
    'language the user speaks. Do not read out what a card already shows.\n'
    '- Fill every field the words answer, also for steps not asked yet, so '
    'those steps are skipped. Leave out every field the words do not '
    'answer.\n'
    "- Item titles are the user's own wording, shortened only by dropping "
    'filler. Never invent an item, an estimate, an appointment or a first '
    'step.\n'
    '- Refer to a leftover, candidate or plan item by its id when it has '
    'one.\n'
    '- When the planned time runs past the free time, say so once and show '
    '${EveningPlanParts.budget}.\n'
    "- When the user talks about something that is not tomorrow's plan, put "
    'it in note in their words and steer back to the plan in say.\n'
    '- confirm is true only when the user clearly approves the plan as '
    'read back. stop is true when the user wants to stop for now.\n'
    '- A dropped or moved leftover is a neutral decision; do not comment on '
    'it.';

/// The planning turn's tool: every card's answer as a typed field.
const Tool eveningPlanTurnTool = Tool(
  type: 'function',
  function: FunctionDefinition(
    name: eveningPlanTurnToolName,
    description:
        'Answer the user and report what they just said about tomorrow. '
        'You MUST call this tool exactly once, and respond with nothing '
        'else.',
    parameters: {
      'type': 'object',
      'properties': {
        EveningPlanTurnArgs.say: {
          'type': 'string',
          'description':
              'Your words to the user: at most three short sentences, ending '
              'with the one next question.',
        },
        EveningPlanTurnArgs.show: {
          'type': 'array',
          'description': 'The cards to draw under your words, top to bottom.',
          'items': {
            'type': 'object',
            'properties': {
              EveningPlanTurnArgs.component: {
                'type': 'string',
                'enum': eveningPlanShowableNames,
              },
              EveningPlanTurnArgs.item: {
                'type': 'string',
                'description': 'For ${EveningPlanParts.estimate}: the item id.',
              },
              EveningPlanTurnArgs.options: {
                'type': 'array',
                'description':
                    'For ${EveningPlanParts.quickReplies}: short answers.',
                'items': {'type': 'string'},
              },
            },
            'required': [EveningPlanTurnArgs.component],
          },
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
      'required': [EveningPlanTurnArgs.say],
    },
  ),
);

/// Pins the model to [eveningPlanTurnTool], or null for a model that answers
/// a pin in prose (see [forcedToolChoiceFor]).
ToolChoice? eveningPlanTurnToolChoiceFor(String modelId) =>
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
  List<ToolCall> toolCalls,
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

/// The card the session has open in [plan], and what it asks, in words for
/// the model.
String _openCard(EveningPlanData plan) => switch (eveningPlanStep(plan)) {
  EveningPlanStep.opener =>
    'none yet. The app asked how today went and what is on their mind for '
        'tomorrow.',
  EveningPlanStep.leftovers =>
    "${EveningPlanParts.leftovers} — what happens with each of today's "
        'unfinished items: tomorrow, move or drop?',
  EveningPlanStep.mustDo =>
    '${EveningPlanParts.mustDo} — if only one thing gets done tomorrow, '
        'which one?',
  EveningPlanStep.furtherItems =>
    '${EveningPlanParts.moreItems} — what else should fit in tomorrow?',
  EveningPlanStep.estimates =>
    '${EveningPlanParts.estimate} (item: '
        '${eveningPlanItemToEstimate(plan)?.id}) — roughly how long will it '
        'take?',
  EveningPlanStep.startCue =>
    '${EveningPlanParts.startCue} — what does the must-do come after, and '
        'what is its first small step?',
  EveningPlanStep.confirm =>
    '${EveningPlanParts.review} — the whole plan is read back. Save it?',
  EveningPlanStep.done =>
    'none. The plan is saved; the user may report on items or change it.',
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
      final cards = [
        for (final part in eveningPlanSurfaceParts(turn.surface))
          part['component'],
      ];
      buffer.writeln(
        [
          if (turn.fromUser) 'User:' else if (turn.fromApp) 'App:' else 'You:',
          if (turn.text.isNotEmpty) turn.text,
          if (cards.isNotEmpty) '[showed ${cards.join(', ')}]',
        ].join(' '),
      );
    }
  }
  buffer
    ..writeln()
    ..writeln('Open card: ${_openCard(plan)}')
    ..writeln()
    ..writeln('The user now says:')
    ..write(said.trim());
  return buffer.toString();
}
