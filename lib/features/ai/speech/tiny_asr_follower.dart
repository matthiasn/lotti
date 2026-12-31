import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:lotti/features/ai/speech/audio_resampler.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';
import 'package:lotti/features/ai/speech/tiny_asr_worker.dart';
import 'package:lotti/features/ai/speech/wav_reader.dart';
import 'package:tinyasr/tinyasr.dart';

/// What the live worker needs to know before the first sound.
class TinyAsrLiveRequest {
  const new({
    required this.modelDirectory,
    required this.model,
    required this.sampleRate,
    required this.channels,
  });

  final String modelDirectory;
  final TinyAsrModel model;
  final int sampleRate;
  final int channels;
}

typedef TinyAsrLiveEntry = Future<void> Function(
  (SendPort, TinyAsrLiveRequest),
);

/// The words heard so far in [pcm], 16-bit audio that is still being
/// recorded: each event is the whole text, whose end may still change.
///
/// Recognition runs in a worker isolate, which is given everything recorded
/// since its last answer at once. So a slow device catches up in bigger steps
/// instead of falling ever further behind, and cancelling waits for one step
/// at most. The stream ends only when it is cancelled.
Stream<String> runTinyAsrLive(
  TinyAsrLiveRequest request,
  Stream<Uint8List> pcm, {
  TinyAsrLiveEntry entry = tinyAsrLiveEntry,
}) {
  final messages = ReceivePort();
  final exited = ReceivePort();
  final waiting = BytesBuilder();
  final frameBytes = request.channels * 2;
  late final StreamController<String> words;
  late final StreamSubscription<Uint8List> sound;
  late final Future<bool> spawned;
  SendPort? worker;
  var idle = false;
  var cancelled = false;
  var last = '';

  void feed() {
    final whole = waiting.length - waiting.length % frameBytes;
    if (!idle || cancelled || whole == 0) return;
    idle = false;
    final bytes = waiting.takeBytes();
    waiting.add(Uint8List.sublistView(bytes, whole));
    worker!.send(bytes.sublist(0, whole));
  }

  void answer(Object? message) {
    if (message is SendPort) {
      worker = message;
      idle = true;
      if (cancelled) message.send(null);
      feed();
    } else if (message is String) {
      idle = true;
      if (message != last && !cancelled) words.add(last = message);
      feed();
    } else if (message is List && !cancelled) {
      words.addError(StateError('Live transcription failed: ${message.first}'));
    }
  }

  words = StreamController<String>(
    onListen: () {
      messages.listen(answer);
      sound = pcm.listen((bytes) {
        waiting.add(bytes);
        feed();
      });
      spawned =
          Isolate.spawn(
            entry,
            (messages.sendPort, request),
            onExit: exited.sendPort,
            onError: messages.sendPort,
          ).then(
            (_) => true,
            onError: (Object error, StackTrace stackTrace) {
              if (!cancelled) words.addError(error, stackTrace);
              return false;
            },
          );
    },
    onCancel: () async {
      cancelled = true;
      await sound.cancel();
      worker?.send(null);
      // The worker frees its native memory before it ends; killing it would
      // leak that.
      if (await spawned) await exited.first;
      messages.close();
      exited.close();
    },
  );
  return words.stream;
}

/// Worker entry point.
Future<void> tinyAsrLiveEntry((SendPort, TinyAsrLiveRequest) input) =>
    followTinyAsrSpeech(input);

/// The engine calls live words need, so the worker can be tested without a
/// model.
abstract interface class TinyAsrListener {
  TinyAsrHeard push(Float32List samples);
  void close();
}

/// [TinyAsrListener] by the engine, on downloaded model files.
class NativeTinyAsrListener implements TinyAsrListener {
  factory(
    String directory,
    TinyAsrModel model, {
    TinyAsrModelLoader load = TinyAsrModels.load,
  }) {
    final models = openTinyAsrModels(directory, model, load: load);
    try {
      return NativeTinyAsrListener._(
        models,
        models.listen(language: model.code),
      );
    } catch (_) {
      models.close();
      rethrow;
    }
  }

  new _(this._models, this._session);

  final TinyAsrModels _models;
  final TinyAsrSession _session;

  @override
  TinyAsrHeard push(Float32List samples) => _session.push(samples);

  @override
  void close() {
    _session.close();
    _models.close();
  }
}

/// Owns the engine for one take. It sends the port it takes audio on, answers
/// each piece of audio with the text heard so far, and ends on null.
Future<void> followTinyAsrSpeech(
  (SendPort, TinyAsrLiveRequest) input, {
  TinyAsrListener Function(String directory, TinyAsrModel model) open =
      NativeTinyAsrListener.new,
}) async {
  final (output, request) = input;
  final sound = ReceivePort();
  TinyAsrListener? listener;
  try {
    listener = open(request.modelDirectory, request.model);
    // On its own, so a listener that fails here is still closed.
    final leadIn = tinyAsrLeadIn.inMilliseconds * tinyAsrSampleRate ~/ 1000;
    listener.push(Float32List(leadIn));
    final resampler = AudioResampler(
      from: request.sampleRate,
      to: tinyAsrSampleRate,
    );
    final text = TinyAsrLiveText();
    output.send(sound.sendPort);
    await for (final bytes in sound) {
      if (bytes is! Uint8List) break;
      final samples = monoFromPcm16(bytes, channels: request.channels);
      output.send(text.add(listener.push(resampler.add(samples))));
    }
  } catch (error) {
    output.send([error.toString()]);
  } finally {
    listener?.close();
    sound.close();
  }
}

/// Puts what the engine reports together as one text.
class TinyAsrLiveText {
  final _joiner = TinyAsrTextJoiner();
  String _settled = '';
  List<TinyAsrWord> _open = const [];

  String add(TinyAsrHeard heard) {
    _settled = _after(_settled, heard.settled, _joiner);
    _open = heard.open ?? _open;
    return _after(_settled, _open, TinyAsrTextJoiner()).trim();
  }

  /// [text] with [words] after it.
  static String _after(
    String text,
    List<TinyAsrWord> words,
    TinyAsrTextJoiner joiner,
  ) {
    final added = joiner.add(words);
    if (added.isEmpty) return text;
    final gap = text.isEmpty || added.startsWith('\n')
        ? ''
        : tinyAsrGap(text, (text: added, joined: words.first.joined));
    return '$text$gap$added';
  }
}
