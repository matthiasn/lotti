import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/state/coach_sound_controller.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Where a coach session's Sound switch is remembered; `false` when off.
/// One choice for every session and for the speech settings
/// ([coachSoundProvider]): the next session opens as the last was left.
const String coachSessionSoundSettingsKey = coachSoundSettingsKey;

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

  /// Sound was switched on from the speech settings: the line that is up is
  /// left unsaid, since this page may not be the one in view.
  var _skipLineUp = false;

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
    // A session left open behind another tab follows the speech settings.
    ref.listenManual(coachSoundProvider, (_, next) {
      final on = next.value;
      if (on == null || !mounted || !soundLoaded || on == sound) return;
      setState(() {
        sound = on;
        _skipLineUp = on;
      });
      if (!on) stopVoice();
    });
    final on = await ref.read(coachSoundProvider.future);
    // A choice made while the stored one was read stands.
    if (!mounted || soundLoaded) return;
    setState(() {
      sound = on;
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
      _skipLineUp = false;
      // Switched back on, she says the line that is up.
      if (!on) _said = null;
    });
    if (!on) stopVoice();
    await ref.read(coachSoundProvider.notifier).set(on: on);
  }

  /// Says [line] once when it is new, after this frame. [about] names what
  /// it is said for (the question it belongs to), so two questions with the
  /// same words are each said.
  void sayWhenNew(String line, TtsCloudRoute? voice, {Object? about}) {
    // Used up by the line that is up, said before or not: the next one is
    // hers to say.
    final skip = _skipLineUp;
    _skipLineUp = false;
    if (_said == (about, line)) return;
    _said = (about, line);
    if (skip) return;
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
