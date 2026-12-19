import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/animation/playhead_clock.dart';
import 'package:lotti/features/companion/animation/tone_track.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_mood.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/companion_customization_controller.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_view.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/state/tts_settings_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// The companion, speaking what the on-device voice speaks for [sourceId].
///
/// The host asks the voice to speak under [sourceId], as it would without
/// her. While that utterance plays, she reads its clip once to shape her mouth
/// ([spokenTrackProvider]) — the WAV and the words it was made from, both taken
/// from the playback state, so what the host shows now cannot put other words
/// in her mouth — and each frame her mouth follows the player's playhead.
/// Her face follows the same words ([ToneTrack]): pleased through praise, a
/// different face where they turn to what needs work, a face on each beat,
/// and the last word — with the sass the person chose
/// ([companionCustomizationProvider]).
/// Another source playing, or none, leaves her silent but alive. The voice
/// knows nothing about her.
///
/// She is dressed by [companionLookRollProvider] for [dressedFor], so a
/// rebuild never changes her outfit, and every host that presents the same
/// subject dresses her the same way.
///
/// Only the start and end of an utterance pass through Riverpod; the
/// per-frame playhead is read straight from the playback state, never
/// watched.
class CompanionSpeaker extends ConsumerStatefulWidget {
  const new({
    required this.sourceId,
    this.mood = CompanionMood.calm,
    this.framing = CompanionFraming.full,
    this.stage = false,
    this.ground = true,
    this.controller,
    this.holding,
    this.autoGestures = true,
    this.seed,
    String? dressedFor,
    super.key,
  }) : dressedFor = dressedFor ?? sourceId;

  /// The utterance she speaks: the `sourceId` the host passes to
  /// [TtsPlaybackController.speak].
  final String sourceId;

  final CompanionMood mood;
  final CompanionFraming framing;

  /// Passed through to [CompanionView]: stands her on the dark stage.
  final bool stage;

  /// Passed through to [CompanionView]: whether she paints that stage's
  /// ground herself.
  final bool ground;

  /// Passed through to [CompanionView]: cues a gesture now.
  final CompanionController? controller;

  /// Passed through to [CompanionView]: a gesture she keeps up.
  final GestureName? holding;

  /// Passed through to [CompanionView]: whether she picks talking gestures
  /// on her own while she speaks. Off where a gesture is a cue of its own,
  /// as in her settings.
  final bool autoGestures;

  /// Passed through to [CompanionView]: what her blinks and glances are
  /// drawn from, so two of her side by side do not move as one. The view's
  /// own ([CompanionView.defaultSeed]) when null.
  final int? seed;

  /// The subject her outfit is drawn for ([CompanionLookRoll.draw]):
  /// [sourceId] unless the host names another — the front agent, one figure
  /// across all its conversations.
  final String dressedFor;

  @override
  ConsumerState<CompanionSpeaker> createState() => _CompanionSpeakerState();
}

class _CompanionSpeakerState extends ConsumerState<CompanionSpeaker> {
  PlayheadClock _clock = PlayheadClock();
  ProviderSubscription<TtsClip?>? _clip;
  // Keeps the shared track alive while she speaks it.
  ProviderSubscription<AsyncValue<MouthTrack>>? _trackHold;
  MouthTrack? _track;
  ToneTrack? _tone;

  // Bumped by every utterance start or end, so a slow load for an utterance
  // that is already over never lands.
  int _utterance = 0;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(CompanionSpeaker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sourceId != widget.sourceId) {
      _clip?.close();
      _listen();
    }
  }

  @override
  void dispose() {
    _trackHold?.close();
    super.dispose();
  }

  /// Follows the clip of [CompanionSpeaker.sourceId]'s utterance while it
  /// plays or is paused, null otherwise.
  void _listen() {
    final sourceId = widget.sourceId;
    _clip = ref.listenManual(
      ttsPlaybackControllerProvider.select(
        (s) => _holdsClip(s, sourceId) ? s.clip : null,
      ),
      // Nothing waits for her mouth: the voice plays either way, and
      // [_speak] handles its own failure, so its future is dropped on purpose.
      (_, clip) => _speak(clip).ignore(),
      fireImmediately: true,
    );
  }

  static bool _isSpeaking(TtsPlaybackState state, String sourceId) =>
      state.status == TtsPlaybackStatus.playing && state.sourceId == sourceId;

  /// Paused, she keeps the words, so playing on needs no second load; her
  /// mouth rests meanwhile ([_playhead]).
  static bool _holdsClip(TtsPlaybackState state, String sourceId) =>
      state.sourceId == sourceId &&
      (state.status == TtsPlaybackStatus.playing ||
          state.status == TtsPlaybackStatus.paused);

  /// Takes up the mouth for [clip], or none when it is null. A load that
  /// fails is logged and leaves her silent, while the voice plays on.
  Future<void> _speak(TtsClip? clip) async {
    final utterance = ++_utterance;
    // Each utterance starts its own playhead: two clips can both open at
    // zero, and a clock that kept the first one's report would start the
    // second partway into its words.
    _clock = PlayheadClock();
    MouthTrack? track;
    _trackHold?.close();
    _trackHold = null;
    if (clip != null) {
      final logger = ref.read(domainLoggerProvider);
      try {
        final provider = spokenTrackProvider(clip);
        _trackHold = ref.listenManual(provider, (_, _) {});
        track = await ref.read(provider.future);
      } catch (error, stackTrace) {
        logger.error(
          LogDomain.speech,
          error,
          stackTrace: stackTrace,
          subDomain: 'companionSpeaker',
          message: 'Could not shape her mouth for the clip',
        );
      }
    }
    if (!mounted || utterance != _utterance || identical(track, _track)) {
      return;
    }
    setState(() {
      _track = track;
      // The words' tones, timed as the mouth times them; read with the
      // track so the two never belong to different clips.
      _tone = track == null || clip == null
          ? null
          : ToneTrack.read(clip.text, track);
    });
  }

  Duration? _playhead() {
    final playback = ref.read(ttsPlaybackControllerProvider);
    if (!_isSpeaking(playback, widget.sourceId)) {
      // Held or ended, the voice is not moving: a clock that kept running
      // would put her ahead of it when it plays on.
      if (playback.status == TtsPlaybackStatus.paused) _clock = PlayheadClock();
      return null;
    }
    final speed = ref.read(ttsSettingsControllerProvider).speed;
    return _clock.at(playback.position, speed: speed);
  }

  @override
  Widget build(BuildContext context) => CompanionView(
    look: ref.watch(companionLookRollProvider).draw(widget.dressedFor),
    mood: widget.mood,
    framing: widget.framing,
    stage: widget.stage,
    ground: widget.ground,
    controller: widget.controller,
    holding: widget.holding,
    autoGestures: widget.autoGestures,
    seed: widget.seed ?? CompanionView.defaultSeed,
    track: _track,
    tone: _tone,
    sass: ref.watch(
      companionCustomizationProvider.select((custom) => custom.sass),
    ),
    playhead: _playhead,
  );
}
