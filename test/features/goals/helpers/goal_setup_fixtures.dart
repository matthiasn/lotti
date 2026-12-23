import 'dart:convert';

import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../mocks/mocks.dart';

/// A setup session held at [initial]; its calls are recorded in [calls]
/// instead of reaching a model or the journal.
class FixedGoalSetup extends GoalSetupController {
  new(this.initial);

  final GoalSetupState initial;
  final calls = <String>[];

  @override
  GoalSetupState build() => initial;

  @override
  Future<void> answer(String text, {required String languageCode}) async =>
      calls.add('answer:$text:$languageCode');

  @override
  Future<void> finish(String text, {required String languageCode}) async =>
      calls.add('finish:$text:$languageCode');

  @override
  void back() => calls.add('back');

  /// Each choice of measurables the page handed on.
  final shown = <List<GoalSetupMeasurable>>[];

  @override
  void showMeasurables(List<GoalSetupMeasurable> chosen) => shown.add(chosen);

  @override
  Future<void> retry(String languageCode) async =>
      calls.add('retry:$languageCode');

  @override
  Future<void> accept(String languageCode) async =>
      calls.add('accept:$languageCode');

  /// Publishes [next], as the real controller does when a step is done.
  // ignore: use_setters_to_change_properties
  void show(GoalSetupState next) => state = next;
}

/// Has [inference] answer every request with a call of [tool] with
/// [arguments]; what it was sent is in the list this answers.
List<({String prompt, String system})> stubGoalSetupToolCall(
  MockCloudInferenceRepository inference,
  String tool,
  Map<String, Object?> arguments,
) {
  final sent = <({String prompt, String system})>[];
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
  ).thenAnswer((call) {
    sent.add((
      prompt: call.positionalArguments.first as String,
      system: call.namedArguments[#systemMessage] as String,
    ));
    return Stream.value(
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
                    name: tool,
                    arguments: jsonEncode(arguments),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });
  return sent;
}

/// The app-wide voice, saying nothing: what it was asked to say is in
/// [spoken], and each stop in [stops].
class SilentGoalSetupVoice extends TtsPlaybackController {
  final spoken = <String>[];
  int stops = 0;

  /// The source each stop named, null for one that stops whatever plays.
  final stopSources = <String?>[];

  @override
  TtsPlaybackState build() => const TtsPlaybackState();

  @override
  Future<void> speak({
    required String sourceId,
    required String text,
    String language = kDefaultTtsLanguage,
    Future<bool> Function()? canPlay,
    TtsModelDownloadConsent? confirmModelDownload,
    TtsCloudRoute? cloudRoute,
  }) async => spoken.add('$sourceId:$language:$text');

  @override
  Future<void> stop({String? sourceId}) async {
    stops++;
    stopSources.add(sourceId);
  }
}
