import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Where a coach session's Sound switch is remembered; `false` when off.
/// One choice for every session: the next one opens as the last was left.
const coachSessionSoundSettingsKey = 'goal_setup_sound';

/// The coach's voice in a session page: she says each new line once while
/// Sound is on, and anything that answers her, or leaving, ends her line.
///
/// The page decides when she may speak (a voice is set up, no screen reader)
/// and calls [sayWhenNew] from its build; it calls [stopVoice] on every
/// answer and [holdVoice] once a voice exists, so leaving can silence it.
mixin CoachSessionVoice<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// The utterance her lines are spoken under.
  String get coachSpeechSourceId;

  /// Whether she speaks her lines by herself.
  bool sound = true;

  /// Whether the remembered Sound choice is known; she says nothing before.
  bool soundLoaded = false;

  /// The voice, held once it exists so that leaving can still silence it.
  TtsPlaybackController? _voice;

  /// Counts her turns: a line waiting to be said is dropped once anything
  /// has silenced her since.
  var _voiceTurn = 0;

  /// The line she last said by herself, with what it was said for, so a
  /// rebuild does not repeat it.
  (Object?, String)? _said;

  @override
  void dispose() {
    // A system back leaves without a tap; her line ends here too.
    if (_voice case final voice?) {
      Future.microtask(() => voice.stop(sourceId: coachSpeechSourceId));
    }
    super.dispose();
  }

  /// Reads the remembered Sound choice. Not awaited by the page: she waits
  /// for it before her first line.
  Future<void> loadSound() async {
    String? stored;
    try {
      stored = await ref
          .read(settingsDbProvider)
          .itemByKey(coachSessionSoundSettingsKey);
    } on Object {
      // A choice that cannot be read leaves Sound on, as a new install has.
    }
    // A choice made while the stored one was read stands.
    if (!mounted || soundLoaded) return;
    setState(() {
      sound = stored != 'false';
      soundLoaded = true;
    });
  }

  /// Keeps the voice so [dispose] can reach it; her own play control can
  /// start her without the page.
  void holdVoice() => _voice = ref.read(ttsPlaybackControllerProvider.notifier);

  /// Ends her line and drops one still waiting to be said.
  void stopVoice() {
    _voiceTurn++;
    if (!ref.read(ttsPlaybackControllerProvider.exists)) return;
    // Not awaited: nothing here waits for her to fall silent.
    ref
        .read(ttsPlaybackControllerProvider.notifier)
        .stop(sourceId: coachSpeechSourceId);
  }

  /// Switches Sound and remembers it.
  Future<void> setSound({required bool on}) async {
    setState(() {
      sound = on;
      soundLoaded = true;
      // Switched back on, she says the line that is up.
      if (!on) _said = null;
    });
    if (!on) stopVoice();
    try {
      await ref
          .read(settingsDbProvider)
          .saveSettingsItem(coachSessionSoundSettingsKey, '$on');
    } on Object {
      // The choice holds for this session; the next one opens as stored.
    }
  }

  /// Says [line] once when it is new, after this frame. [about] names what
  /// it is said for (the question it belongs to), so two questions with the
  /// same words are each said.
  void sayWhenNew(String line, TtsCloudRoute? voice, {Object? about}) {
    if (_said == (about, line)) return;
    _said = (about, line);
    final turn = ++_voiceTurn;
    final language = Localizations.localeOf(context).languageCode;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || turn != _voiceTurn) return;
      final tts = ref.read(ttsPlaybackControllerProvider.notifier);
      // `speak` does nothing while anything is still playing: her line
      // before, or what another page was reading when this one opened.
      await tts.stop();
      // An answer or a newer line may have come meanwhile.
      if (!mounted || turn != _voiceTurn) return;
      await tts.speak(
        sourceId: coachSpeechSourceId,
        text: line,
        language: language,
        cloudRoute: voice,
      );
    });
  }
}
