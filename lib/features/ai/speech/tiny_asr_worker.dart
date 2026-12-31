import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:lotti/features/ai/speech/audio_resampler.dart';
import 'package:lotti/features/ai/speech/speech_text_spacing.dart';
import 'package:lotti/features/ai/speech/speech_worker.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';
import 'package:lotti/features/ai/speech/tiny_asr_pauses.dart';
import 'package:lotti/features/ai/speech/wav_reader.dart';
import 'package:path/path.dart' as p;
import 'package:tinyasr/tinyasr.dart';

/// File-only input sent to the worker; model pointers never cross isolates.
class TinyAsrWorkerRequest {
  const new({
    required this.wavPath,
    required this.modelDirectory,
    required this.model,
  });

  final String wavPath;
  final String modelDirectory;

  /// The language to recognize, with its recognizer file.
  final TinyAsrModel model;
}

/// Decodes [request] in a worker isolate, one piece at a time.
Stream<String> runTinyAsrWorker(
  TinyAsrWorkerRequest request, {
  SpeechWorkerEntry<TinyAsrWorkerRequest> entry = tinyAsrWorkerEntry,
}) => runSpeechWorker(request, entry: entry);

/// Worker entry point.
Future<void> tinyAsrWorkerEntry(
  (SendPort, TinyAsrWorkerRequest) input,
) async {
  await decodeTinyAsrPieces(input);
}

/// The engine calls a recording needs, so the worker's flow and clean-up can
/// be tested without a model.
abstract interface class TinyAsrRecognition {
  void push(Float32List samples);
  void finish();
  List<TinyAsrWord>? next();
  void close();
}

/// [TinyAsrModels.load], or a test's stand-in for it.
typedef TinyAsrModelLoader = TinyAsrModels Function({
  required Uint8List recognizer,
  required Uint8List vad,
  required Uint8List paragraphs,
  int threads,
});

/// Loads the downloaded files of [model] in [directory].
TinyAsrModels openTinyAsrModels(
  String directory,
  TinyAsrModel model, {
  TinyAsrModelLoader load = TinyAsrModels.load,
}) {
  Uint8List unpack(String name) => Uint8List.fromList(
    gzip.decode(File(p.join(directory, name)).readAsBytesSync()),
  );
  return load(
    recognizer: unpack(model.recognizerFile),
    vad: unpack(TinyAsrModel.vadFile),
    paragraphs: unpack(TinyAsrModel.paragraphsFile),
    threads: 2,
  );
}

/// [TinyAsrRecognition] by the engine, on downloaded model files. Tests pass
/// a `load` of their own, as the engine needs real models to run.
class NativeTinyAsrRecognition implements TinyAsrRecognition {
  factory(
    String directory,
    TinyAsrModel model, {
    TinyAsrModelLoader load = TinyAsrModels.load,
  }) {
    final models = openTinyAsrModels(directory, model, load: load);
    try {
      return NativeTinyAsrRecognition._(
        models,
        models.transcribe(language: model.code),
      );
    } catch (_) {
      models.close();
      rethrow;
    }
  }

  new _(this._models, this._transcription);

  final TinyAsrModels _models;
  final TinyAsrTranscription _transcription;

  @override
  void push(Float32List samples) => _transcription.push(samples);

  @override
  void finish() => _transcription.finish();

  @override
  List<TinyAsrWord>? next() => _transcription.next();

  @override
  void close() {
    _transcription.close();
    _models.close();
  }
}

/// Owns the recognizer for one recording and answers each command with the
/// text of the next stretch of audio, which is empty where nothing is ready.
Future<void> decodeTinyAsrPieces(
  (SendPort, TinyAsrWorkerRequest) input, {
  TinyAsrRecognition Function(String directory, TinyAsrModel model) open =
      NativeTinyAsrRecognition.new,
}) async {
  final (output, request) = input;
  final commands = ReceivePort();
  WavReader? wav;
  TinyAsrRecognition? recognition;
  try {
    wav = WavReader.open(request.wavPath);
    recognition = open(request.modelDirectory, request.model);
    final texts = tinyAsrTexts(
      wav,
      recognition,
      shortenPauses: !request.model.pack.hearsSentenceEnds,
    ).iterator;
    output.send(commands.sendPort);
    await for (final next in commands) {
      if (next != true || !texts.moveNext()) break;
      output.send(texts.current);
    }
  } catch (error) {
    output.send([error.toString()]);
  } finally {
    recognition?.close();
    wav?.close();
    commands.close();
    output.send(null);
  }
}

/// How much audio is recognized between two chances to cancel.
const _stretch = Duration(seconds: 10);

/// Silence put before the recording. Without it the engine can miss the first
/// words of one that starts in the middle of speech.
const tinyAsrLeadIn = Duration(milliseconds: 500);

int _frames(Duration duration, int sampleRate) =>
    duration.inMilliseconds * sampleRate ~/ 1000;

/// Reads [wav] through [recognition], one text per [_stretch] of audio, with
/// its pauses made short if the recognizer needs that ([TinyAsrPauses]).
Iterable<String> tinyAsrTexts(
  WavReader wav,
  TinyAsrRecognition recognition, {
  bool shortenPauses = false,
}) sync* {
  final joiner = TinyAsrTextJoiner();
  String drain() {
    final words = <TinyAsrWord>[];
    for (var piece = recognition.next(); piece != null;) {
      words.addAll(piece);
      piece = recognition.next();
    }
    return joiner.add(words);
  }

  final resampler = AudioResampler(
    from: wav.sampleRate,
    to: tinyAsrSampleRate,
  );
  final pauses = shortenPauses ? TinyAsrPauses() : null;
  recognition.push(Float32List(_frames(tinyAsrLeadIn, tinyAsrSampleRate)));
  final frames = _frames(_stretch, wav.sampleRate);
  for (var block = wav.read(frames); block != null;) {
    final samples = resampler.add(block);
    recognition.push(pauses?.add(samples) ?? samples);
    yield drain();
    block = wav.read(frames);
  }
  final last = resampler.finish();
  recognition.push(pauses?.add(last) ?? last);
  if (pauses != null) recognition.push(pauses.finish());
  recognition.finish();
  yield drain();
}

/// Joins words into text. A break the engine puts at the end of one text
/// opens the next instead, so it is neither lost nor left trailing.
class TinyAsrTextJoiner {
  String _break = '';

  String add(List<TinyAsrWord> words) {
    final text = StringBuffer();
    var before = '';
    for (final word in words) {
      if (word.text.trim().isEmpty) {
        _break = word.text;
        continue;
      }
      if (_break.isNotEmpty) {
        text.write(_break);
        _break = '';
      } else if (text.isNotEmpty) {
        text.write(tinyAsrGap(before, word));
      }
      before = _withoutSpareStop(word.text);
      text.write(before);
    }
    return text.toString();
  }
}

/// What goes between the text [before] and the [word] after it: nothing where
/// the engine says so, or between two sentences of a script without spaces.
String tinyAsrGap(String before, TinyAsrWord word) =>
    word.joined ? '' : speechTextGap(before, word.text);

/// The engine ends a sentence with a dot unless it has one, and does not count
/// the Japanese and Cantonese full stop.
String _withoutSpareStop(String word) => word.replaceFirst(_spareStop, '');
final _spareStop = RegExp(r'(?<=[。！？])\.$');
