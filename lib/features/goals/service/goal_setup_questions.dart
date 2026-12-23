import 'dart:convert';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:openai_dart/openai_dart.dart';

/// The coach's first question, as the model reads it. The page asks it in the
/// user's language.
const goalSetupOpener = 'What do you want?';

/// The most questions one setup asks, the first included.
const goalSetupQuestionLimit = 4;

/// The one tool the model asks through.
const goalSetupQuestionToolName = 'ask_goal_setup_question';

/// The longest question shown; more is a speech, not a question.
const goalSetupQuestionLengthLimit = 220;

const Tool goalSetupQuestionTool = Tool(
  type: 'function',
  function: FunctionDefinition(
    name: goalSetupQuestionToolName,
    description:
        'Asks the person one more question about their goal, or says that '
        'enough is known.',
    parameters: {
      'type': 'object',
      'properties': {
        'enough': {
          'type': 'boolean',
          'description':
              'True when the goal can be set up from what they said and '
              'another question would only slow them down.',
        },
        'question': {
          'type': 'string',
          'description':
              'The one question, at most twenty-five words, plain and '
              'friendly. Empty when enough is true.',
        },
      },
      'required': ['enough', 'question'],
    },
  ),
);

/// How the next question is chosen, in [languageCode].
String goalSetupQuestionSystemMessage(String languageCode) =>
    'You are a warm, plain-spoken coach helping a person set up a goal. Read '
    'the conversation and call $goalSetupQuestionToolName exactly once: ask '
    'the one question whose answer helps most, or say that enough is known.\n'
    'First decide whether the work is already under way.\n'
    'If it is, ask about keeping track of it: which of the things they named '
    'they want counted, how often each should happen, or on which recent '
    'days they already did it. Never ask for a small first step.\n'
    'If it is not, ask what they will do first, or how often, or why it '
    'matters to them, whichever is missing.\n'
    'Ask what they will do when it gets hard only when the rest is clear.\n'
    'Speak of what they said, by its name, and of habits_they_have or '
    'their_measurements where they fit. Never ask what they already '
    'answered, never ask two things, never give advice, and never ask them '
    'to change a medicine. When they gave activities with how often, one '
    'question about recent days is plenty, then enough is true. Decide '
    'quickly. Write the question in the language with the code '
    '"$languageCode".';

/// Asks [profile]'s thinking model for the next question; null when enough
/// is known. What reaches it is [goalSetupPrompt] and nothing else.
Future<String?> askGoalSetupQuestion({
  required CloudInferenceRepository repository,
  required ResolvedProfile profile,
  required GoalSetupInput input,
  required String languageCode,
  required DateTime today,
}) async {
  final answer = await repository.generateToolCalls(
    prompt: goalSetupPrompt(input, today),
    systemMessage: goalSetupQuestionSystemMessage(languageCode),
    model: profile.thinkingModelId,
    provider: profile.thinkingProvider,
    temperature: 0.3,
    // Room for the thinking some models do first; see `goalSetupMaxTokens`.
    maxCompletionTokens: 4000,
    geminiThinkingMode: GeminiThinkingMode.minimal,
    reasoningEffort: ReasoningEffort.minimal,
    tools: const [goalSetupQuestionTool],
    toolChoice: forcedToolChoiceFor(
      modelId: profile.thinkingModelId,
      toolName: goalSetupQuestionToolName,
    ),
    attribution: const OneShotGenerationAttribution(
      workType: AiWorkType.textGeneration,
    ),
  );
  return parseGoalSetupQuestion(answer.toolCalls, input.turns);
}

/// The question in [toolCalls], or null for enough, for no usable question,
/// and for one that was asked before: the proposal comes next then.
String? parseGoalSetupQuestion(
  List<ToolCall> toolCalls,
  List<GoalSetupTurn> turns,
) {
  final call = toolCalls
      .where((c) => c.function.name == goalSetupQuestionToolName)
      .firstOrNull;
  if (call == null) return null;
  final Object? decoded;
  try {
    decoded = jsonDecode(call.function.arguments);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, dynamic> || decoded['enough'] == true) {
    return null;
  }
  final raw = decoded['question'];
  final question = raw is String ? raw.trim() : '';
  if (question.isEmpty ||
      question.length > goalSetupQuestionLengthLimit ||
      turns.any((turn) => turn.question == question)) {
    return null;
  }
  return question;
}
