import 'package:lotti/classes/transcript_correction.dart';

/// Lifecycle of the shared voice recorder used by AI-assisted input surfaces.
///
/// `recording` captures audio to a file; `processing` covers post-stop batch
/// transcription.
enum ChatRecorderStatus { idle, recording, processing }

/// Why a voice capture ended in [ChatRecorderState.error].
///
/// The message beside it is diagnostic English written for the log; the kind
/// is what the UI localizes. A toast that says only "Recording failed" leaves
/// the user no way to tell a denied microphone from a missing transcription
/// model, so every failure path names its kind.
enum ChatRecorderErrorKind {
  /// The OS refused microphone access.
  permissionDenied,

  /// Another start/stop is already running.
  busy,

  /// The recorder itself could not start.
  startFailed,

  /// Recording stopped with no audio file to transcribe.
  noAudioFile,

  /// No audio-capable model is configured to transcribe with.
  noAudioModel,

  /// The transcription request itself failed or came back empty.
  transcriptionFailed,

  /// The month's AI of the Lotti account is used up.
  accountLimitReached,

  /// The Lotti account is no longer signed in.
  accountSignedOut,
}

/// Immutable snapshot of the shared voice recorder for the UI.
///
/// Carries the [status], the rolling dBFS [amplitudeHistory] for the waveform,
/// and at most one of [transcript] (finished, awaiting consumption) /
/// [partialTranscript] (in-progress streaming text) / [error] plus its
/// [errorKind] and whether the take was [keptInJournal]. Produced by
/// `ChatRecorderController`.
class ChatRecorderState {
  // Constructors first per lint
  const new({
    required this.status,
    required this.amplitudeHistory,
    this.transcript,
    this.corrections = const [],
    this.partialTranscript,
    this.error,
    this.errorKind,
    this.keptInJournal = false,
    this.elapsed = Duration.zero,
  });

  const new initial()
    : status = ChatRecorderStatus.idle,
      amplitudeHistory = const <double>[],
      transcript = null,
      corrections = const [],
      partialTranscript = null,
      error = null,
      errorKind = null,
      keptInJournal = false,
      elapsed = Duration.zero;

  // Fields
  final ChatRecorderStatus status;

  /// Wall-clock capture duration, updated with amplitude samples.
  final Duration elapsed;
  final List<double> amplitudeHistory; // dBFS history
  final String? transcript; // last finished transcript waiting to be consumed

  /// The corrections proposed for [transcript], which holds the words as
  /// heard; their offsets are into it.
  final List<TranscriptCorrection> corrections;
  final String? partialTranscript; // in-progress transcript during streaming
  final String? error;

  /// The localizable reason behind [error]; null whenever [error] is null.
  final ChatRecorderErrorKind? errorKind;

  /// Whether the take behind a failed transcription was saved to the journal
  /// as a recording. A recording is the user's own: it is never thrown away
  /// because its words could not be read. False whenever [error] is null.
  final bool keptInJournal;

  // Methods
  /// Footgun: [transcript], [corrections], [partialTranscript], [error], [errorKind] and
  /// [keptInJournal] are
  /// NOT preserved when omitted — passing nothing resets them to null. This is
  /// deliberate (each new status implies a fresh result), so callers that want
  /// to keep a value must pass it explicitly (e.g. re-passing
  /// `partialTranscript: state.partialTranscript`). [status] and
  /// [amplitudeHistory] use the usual keep-on-omit semantics.
  ChatRecorderState copyWith({
    ChatRecorderStatus? status,
    List<double>? amplitudeHistory,
    String? transcript,
    List<TranscriptCorrection> corrections = const [],
    String? partialTranscript,
    String? error,
    ChatRecorderErrorKind? errorKind,
    bool keptInJournal = false,
    Duration? elapsed,
  }) {
    return ChatRecorderState(
      status: status ?? this.status,
      elapsed: elapsed ?? this.elapsed,
      amplitudeHistory: amplitudeHistory ?? this.amplitudeHistory,
      transcript: transcript,
      corrections: corrections,
      partialTranscript: partialTranscript,
      error: error,
      errorKind: errorKind,
      keptInJournal: keptInJournal,
    );
  }
}

/// Tuning for the batch (file-based) recording path.
///
/// [sampleRate] is the recorder's; [amplitudeIntervalMs] throttles waveform
/// sampling. There is no cap on a take's length: it runs until the user ends
/// it, as a recording on a task does.
class ChatRecorderConfig {
  const new({
    this.sampleRate = 48000,
    this.amplitudeIntervalMs = 100,
  });

  final int sampleRate;
  final int amplitudeIntervalMs;
}
