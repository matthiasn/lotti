import 'dart:async';

import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Controller that starts in recording state.
class RecordingTestController extends ChatRecorderController {
  @override
  ChatRecorderState build() {
    return const ChatRecorderState(
      status: ChatRecorderStatus.recording,
      amplitudeHistory: [],
    );
  }

  @override
  List<double> getNormalizedAmplitudeHistory() => [];
}

/// Recording controller that tracks cancel/stop calls.
class RecordingCallbackController extends ChatRecorderController {
  new({
    this.onCancelCalled,
    this.onStopCalled,
    this.initialElapsed = Duration.zero,
  });

  final VoidCallback? onCancelCalled;
  final VoidCallback? onStopCalled;
  final Duration initialElapsed;

  void updateElapsed(Duration elapsed) {
    state = state.copyWith(elapsed: elapsed);
  }

  void updateWords(String words) {
    state = state.copyWith(partialTranscript: words);
  }

  @override
  ChatRecorderState build() {
    return ChatRecorderState(
      status: ChatRecorderStatus.recording,
      amplitudeHistory: const [],
      elapsed: initialElapsed,
    );
  }

  @override
  Future<void> cancel() async {
    onCancelCalled?.call();
    state = state.copyWith(status: ChatRecorderStatus.idle);
  }

  @override
  Future<void> stopAndTranscribe() async {
    onStopCalled?.call();
    state = state.copyWith(status: ChatRecorderStatus.idle);
  }

  @override
  List<double> getNormalizedAmplitudeHistory() => [];
}

/// Controller that starts in processing state.
class ProcessingTestController extends ChatRecorderController {
  new({
    required this._partialTranscript,
    this.onCancelCalled,
  });

  final VoidCallback? onCancelCalled;

  @override
  Future<void> cancel() async {
    onCancelCalled?.call();
    state = const ChatRecorderState.initial();
  }

  final String? _partialTranscript;

  @override
  ChatRecorderState build() {
    return ChatRecorderState(
      status: ChatRecorderStatus.processing,
      amplitudeHistory: const [],
      partialTranscript: _partialTranscript,
    );
  }
}

/// Controller that starts idle and can emit a recording state or transcript.
class TranscriptEmittingController extends ChatRecorderController {
  int clearResultCalls = 0;

  @override
  ChatRecorderState build() {
    return const ChatRecorderState(
      status: ChatRecorderStatus.idle,
      amplitudeHistory: [],
    );
  }

  void emitTranscript(
    String transcript, {
    List<TranscriptCorrection> corrections = const [],
  }) {
    state = state.copyWith(
      status: ChatRecorderStatus.idle,
      transcript: transcript,
      corrections: corrections,
    );
  }

  /// What was heard so far of a take that is still being transcribed.
  void emitPartialTranscript(String partial) {
    state = state.copyWith(
      status: ChatRecorderStatus.processing,
      partialTranscript: partial,
    );
  }

  void emitRecording() {
    state = state.copyWith(status: ChatRecorderStatus.recording);
  }

  void emitError(
    String error, {
    ChatRecorderErrorKind? kind,
    bool keptInJournal = false,
  }) {
    state = state.copyWith(
      status: ChatRecorderStatus.idle,
      error: error,
      errorKind: kind,
      keptInJournal: keptInJournal,
    );
  }

  @override
  void clearResult() {
    clearResultCalls++;
    state = ChatRecorderState(
      status: state.status,
      amplitudeHistory: state.amplitudeHistory,
    );
  }
}

/// Idle controller that tracks start calls.
class IdleCallbackController extends ChatRecorderController {
  new({this.onStartCalled});

  final VoidCallback? onStartCalled;
  ChatTranscriptionTargetResolver? lastTranscriptionTargetResolver;
  ChatCorrectionProposer? lastCorrectionProposer;
  ChatDictionaryCategoryResolver? lastDictionaryCategoryResolver;

  @override
  ChatRecorderState build() {
    return const ChatRecorderState(
      status: ChatRecorderStatus.idle,
      amplitudeHistory: [],
    );
  }

  @override
  Future<void> start({
    ChatTranscriptionTargetResolver? resolveTranscriptionTarget,
    ChatCorrectionProposer? proposeCorrections,
    ChatDictionaryCategoryResolver? resolveDictionaryCategory,
    void Function(SpokenTake take)? onTake,
  }) async {
    lastTranscriptionTargetResolver = resolveTranscriptionTarget;
    lastCorrectionProposer = proposeCorrections;
    lastDictionaryCategoryResolver = resolveDictionaryCategory;
    onStartCalled?.call();
  }
}

/// [TranscriptEmittingController] whose [start] enters recording instead of
/// opening a microphone, counting starts and cancels — for surfaces that
/// must tell a recording they started from one another consumer started.
class StartableTranscriptController extends TranscriptEmittingController {
  int startCalls = 0;
  int cancelCalls = 0;
  int stopCalls = 0;

  /// The route and correction the last take was started with.
  ChatTranscriptionTargetResolver? lastTranscriptionTargetResolver;
  ChatCorrectionProposer? lastCorrectionProposer;
  ChatDictionaryCategoryResolver? lastDictionaryCategoryResolver;

  /// Where set, a take takes until then to start, and does not begin.
  Completer<void>? startGate;

  @override
  Future<void> start({
    ChatTranscriptionTargetResolver? resolveTranscriptionTarget,
    ChatCorrectionProposer? proposeCorrections,
    ChatDictionaryCategoryResolver? resolveDictionaryCategory,
    void Function(SpokenTake take)? onTake,
  }) async {
    startCalls++;
    lastTranscriptionTargetResolver = resolveTranscriptionTarget;
    lastCorrectionProposer = proposeCorrections;
    lastDictionaryCategoryResolver = resolveDictionaryCategory;
    if (startGate case final gate?) return gate.future;
    emitRecording();
  }

  /// Counts every call; like the real recorder, does nothing once disposed.
  @override
  Future<void> cancel() async {
    cancelCalls++;
    if (!ref.mounted) return;
    state = state.copyWith(status: ChatRecorderStatus.idle);
  }

  /// Stops into transcription; a test then emits the transcript.
  @override
  Future<void> stopAndTranscribe() async {
    stopCalls++;
    state = state.copyWith(status: ChatRecorderStatus.processing);
  }

  void updateElapsed(Duration elapsed) {
    state = state.copyWith(elapsed: elapsed);
  }

  @override
  List<double> getNormalizedAmplitudeHistory() => [];
}
