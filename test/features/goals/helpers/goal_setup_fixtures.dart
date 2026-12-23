import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';

/// A setup session held at [initial]; its calls are recorded in [calls]
/// instead of reaching a model or the journal.
class FixedGoalSetup extends GoalSetupController {
  new(this.initial);

  final GoalSetupState initial;
  final calls = <String>[];

  @override
  GoalSetupState build() => initial;

  @override
  void answer(String text, {required String languageCode}) =>
      calls.add('answer:$text:$languageCode');

  @override
  void back() => calls.add('back');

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
