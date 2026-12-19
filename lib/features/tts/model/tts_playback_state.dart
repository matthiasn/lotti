import 'package:flutter/foundation.dart';

/// Lifecycle of a single TTS utterance, from request to playback end.
///
/// ```text
/// idle ─▶ downloadingModel ─▶ synthesizing ─▶ playing ─▶ stopped ─▶ idle
///   └────────────────────────▶ synthesizing (model already present)
/// playing ⇄ paused; paused ─▶ stopped
/// idle ─▶ stopped (model missing, download declined or not offered)
/// any ─▶ error ─▶ idle
/// ```
///
/// [TtsPlaybackStatus.downloadingModel] is only ever entered after the user
/// agreed to the download.
enum TtsPlaybackStatus {
  /// Nothing is playing or being prepared.
  idle,

  /// Fetching the ONNX model from Hugging Face, after the user agreed to.
  downloadingModel,

  /// Running ONNX inference to produce the WAV.
  synthesizing,

  /// Audio is playing back.
  playing,

  /// The clip is held where the listener paused it, ready to play on.
  paused,

  /// Playback finished or was stopped by the user.
  stopped,

  /// Something failed; [TtsPlaybackState.errorMessage] carries the detail.
  error,
}

/// A clip the voice plays: the WAV at `path`, synthesized from `text`.
typedef TtsClip = ({String path, String text});

/// Sentinel distinguishing "leave unchanged" from "set to null" in
/// [TtsPlaybackState.copyWith] for the nullable fields.
const Object _undefined = Object();

/// Immutable snapshot of the app-wide TTS player.
///
/// [sourceId] identifies what is being spoken (e.g. a task id) so a header
/// only renders the busy/playing affordance when *its own* content is active —
/// otherwise every visible card would react to a single utterance.
@immutable
class TtsPlaybackState {
  const new({
    this.status = TtsPlaybackStatus.idle,
    this.sourceId,
    this.downloadProgress = 0,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.clip,
    this.available,
    this.finishedSourceId,
    this.errorMessage,
  });

  final TtsPlaybackStatus status;

  /// Id of the content currently being prepared/played, or `null` when idle.
  final String? sourceId;

  /// Model download progress in `[0, 1]`, meaningful only while
  /// [status] is [TtsPlaybackStatus.downloadingModel].
  final double downloadProgress;

  /// Current playhead position, updated from the player while
  /// [status] is [TtsPlaybackStatus.playing]; reset to zero on stop.
  final Duration position;

  /// Total length of the synthesized clip, reported by the player once the
  /// WAV is opened.
  final Duration duration;

  /// The clip being played, set only while [status] is
  /// [TtsPlaybackStatus.playing] or [TtsPlaybackStatus.paused]. A listener
  /// that needs the audio itself — the companion shapes her mouth from its
  /// loudness and its words — reads it from here. The path and the words come and go together, so the words are
  /// always the ones the WAV was made from, whatever the screen shows now; the
  /// file is deleted once playback ends.
  final TtsClip? clip;

  /// How much of a clip that is still being made exists so far, or null
  /// once the clip is whole. Seeking stops at it; until then [duration] is
  /// an estimate.
  final Duration? available;

  /// The source whose utterance last played to its end, so its control can
  /// offer to play it again; cleared by the next utterance or a stop.
  final String? finishedSourceId;

  /// Whether [duration] is the clip's real length rather than an estimate
  /// for a clip that is still being made.
  bool get durationIsFinal => available == null;

  /// Human-readable error detail, set only when [status] is
  /// [TtsPlaybackStatus.error].
  final String? errorMessage;

  /// True while the player holds an utterance for some source — preparing,
  /// playing or paused — used to disable re-entrant play taps and to show a
  /// busy affordance.
  bool get isBusy =>
      status == TtsPlaybackStatus.downloadingModel ||
      status == TtsPlaybackStatus.synthesizing ||
      status == TtsPlaybackStatus.playing ||
      status == TtsPlaybackStatus.paused;

  /// Whether [candidateSourceId] is the source this state is currently
  /// busy with.
  bool isActiveFor(String candidateSourceId) =>
      isBusy && sourceId == candidateSourceId;

  TtsPlaybackState copyWith({
    TtsPlaybackStatus? status,
    Object? sourceId = _undefined,
    double? downloadProgress,
    Duration? position,
    Duration? duration,
    Object? clip = _undefined,
    Object? available = _undefined,
    Object? finishedSourceId = _undefined,
    Object? errorMessage = _undefined,
  }) {
    return TtsPlaybackState(
      status: status ?? this.status,
      sourceId: sourceId == _undefined ? this.sourceId : sourceId as String?,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      clip: clip == _undefined ? this.clip : clip as TtsClip?,
      available: available == _undefined
          ? this.available
          : available as Duration?,
      finishedSourceId: finishedSourceId == _undefined
          ? this.finishedSourceId
          : finishedSourceId as String?,
      errorMessage: errorMessage == _undefined
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TtsPlaybackState &&
      other.status == status &&
      other.sourceId == sourceId &&
      other.downloadProgress == downloadProgress &&
      other.position == position &&
      other.duration == duration &&
      other.clip == clip &&
      other.available == available &&
      other.finishedSourceId == finishedSourceId &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(
    status,
    sourceId,
    downloadProgress,
    position,
    duration,
    clip,
    available,
    finishedSourceId,
    errorMessage,
  );
}

/// About how long a voice takes to say [text] at its natural pace, from the
/// fifteen or so characters a second speech runs at: the length shown for a
/// passage before it is spoken, and while its clip is still being made.
// shortcut: one rate for every voice and language; time each voice's clips
// if the guess misleads.
Duration estimatedSpeechLength(String text) =>
    Duration(milliseconds: text.length * 1000 ~/ 15);
