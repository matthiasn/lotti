import 'dart:async';
import 'dart:isolate';

/// A worker isolate's entry point: where to send its messages, and what to
/// transcribe.
typedef SpeechWorkerEntry<R> = Future<void> Function((SendPort, R));

/// Runs native decoding outside Flutter's UI isolate. The worker first sends
/// the port it takes commands on, then one text per `true` it receives, an
/// error as a list, and null when it is done. It decodes one part per
/// request, so cancellation frees native resources after the active part
/// instead of starting the remainder of a long recording.
Stream<String> runSpeechWorker<R>(
  R request, {
  required SpeechWorkerEntry<R> entry,
}) async* {
  final messages = ReceivePort();
  final exited = ReceivePort();
  SendPort? commands;
  Isolate? isolate;
  try {
    isolate = await Isolate.spawn(
      entry,
      (messages.sendPort, request),
      onExit: exited.sendPort,
      onError: messages.sendPort,
    );
    await for (final message in messages) {
      if (message is SendPort) {
        commands = message..send(true);
      } else if (message is String) {
        if (message.isNotEmpty) yield message;
        commands?.send(true);
      } else if (message == null) {
        break;
      } else if (message is List) {
        throw StateError('Embedded transcription failed: ${message.first}');
      }
    }
  } finally {
    commands?.send(false);
    // Allow the native decode to finish and release its recognizer before the
    // caller deletes the WAV file. Killing an isolate would leak FFI pointers.
    if (isolate != null) await exited.first;
    messages.close();
    exited.close();
  }
}
