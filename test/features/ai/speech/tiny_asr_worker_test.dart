import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';
import 'package:lotti/features/ai/speech/tiny_asr_worker.dart';
import 'package:lotti/features/ai/speech/wav_reader.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tinyasr/tinyasr.dart';

import '../../../mocks/mocks.dart';
import 'tiny_asr_test_utils.dart';
import 'wav_test_utils.dart';

Future<void> _fakeWorker((SendPort, TinyAsrWorkerRequest) input) async {
  final (output, request) = input;
  final commands = ReceivePort();
  output.send(commands.sendPort);
  var sent = false;
  await for (final next in commands) {
    if (next != true || sent) break;
    sent = true;
    output.send(request.modelDirectory);
  }
  commands.close();
  output.send(null);
}

void main() {
  late Directory directory;
  late MockTinyAsrRecognition recognition;

  /// What the engine was given, in samples per call, with 'finish' last.
  late List<Object> calls;

  /// The pieces each call makes ready.
  late List<List<List<TinyAsrWord>>> ready;
  late List<List<TinyAsrWord>> pending;

  setUpAll(() => registerFallbackValue(Float32List(0)));
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('tinyasr-worker-test-');
    recognition = MockTinyAsrRecognition();
    calls = [];
    ready = [];
    pending = [];
    void called(Object call) {
      calls.add(call);
      if (ready.isNotEmpty) pending.addAll(ready.removeAt(0));
    }

    when(() => recognition.push(any())).thenAnswer(
      (call) => called((call.positionalArguments.single as Float32List).length),
    );
    when(recognition.finish).thenAnswer((_) => called('finish'));
    when(
      recognition.next,
    ).thenAnswer((_) => pending.isEmpty ? null : pending.removeAt(0));
  });
  tearDown(() => directory.delete(recursive: true));

  String wav(int seconds) {
    final file = File('${directory.path}/audio.wav')
      ..writeAsBytesSync(wavBytes(List.filled(seconds * 16000, 1000)));
    return file.path;
  }

  /// Runs the worker's flow in this isolate, asking for at most [take] texts.
  Future<List<Object?>> decode({
    required String path,
    int? take,
    String modelDirectory = 'models',
    TinyAsrModel? model,
    TinyAsrRecognition Function(String, TinyAsrModel)? open,
  }) async {
    final messages = ReceivePort();
    final received = <Object?>[];
    final done = Completer<void>();
    SendPort? commands;
    messages.listen((message) {
      if (message is SendPort) {
        commands = message;
      } else {
        received.add(message);
      }
      if (message == null) {
        done.complete();
      } else {
        commands?.send(take == null || received.length < take);
      }
    });
    await decodeTinyAsrPieces((
      messages.sendPort,
      TinyAsrWorkerRequest(
        wavPath: path,
        modelDirectory: modelDirectory,
        model: model ?? tinyAsrEnglish,
      ),
    ), open: open ?? (_, _) => recognition);
    await done.future;
    messages.close();
    return received;
  }

  test('the request reaches the isolate and its texts come back', () async {
    final texts = await runTinyAsrWorker(
      TinyAsrWorkerRequest(
        wavPath: '',
        modelDirectory: 'from-isolate',
        model: tinyAsrEnglish,
      ),
      entry: _fakeWorker,
    ).toList();
    expect(texts, ['from-isolate']);
  });

  test('reads the whole recording after a silent lead-in', () async {
    ready = [
      [],
      [
        tinyAsrWords(['Hello', 'there.']),
        tinyAsrWords(['How']),
      ],
      [],
      [],
      [
        tinyAsrWords(['are', 'you?']),
      ],
    ];
    expect(await decode(path: wav(25)), [
      'Hello there. How',
      '',
      '',
      'are you?',
      null,
    ]);
    expect(calls.first, 8000);
    expect(calls.last, 'finish');
    expect(
      calls.whereType<int>().fold(0, (sum, n) => sum + n),
      26 * 16000 - 8000,
    );
    verify(recognition.close).called(1);
  });

  test('a pack that hears no sentence end gets its pauses shortened', () async {
    final path = '${directory.path}/paused.wav';
    final speech = List.filled(16000, 1000);
    File(path).writeAsBytesSync(
      wavBytes([...speech, ...List.filled(32000, 0), ...speech]),
    );
    int heard() => calls.whereType<int>().fold(0, (sum, n) => sum + n) - 8000;

    await decode(path: path);
    expect(heard(), 64000);
    calls.clear();
    await decode(
      path: path,
      model: tinyAsrModels.firstWhere((model) => model.tag == 'ro'),
    );
    // 320 ms of the two silent seconds are left.
    expect(heard(), 32000 + 5120);
    expect(calls.last, 'finish');
  });

  test('cancelling stops reading and frees the engine', () async {
    ready = [
      [],
      [
        tinyAsrWords(['first']),
      ],
    ];
    expect(await decode(path: wav(60), take: 1), ['first', null]);
    expect(calls, isNot(contains('finish')));
    expect(calls, hasLength(2));
    verify(recognition.close).called(1);
  });

  test('an engine failure is reported and the engine freed', () async {
    when(() => recognition.push(any())).thenThrow(StateError('decode failed'));
    final received = await decode(path: wav(1));
    expect(received.first, [contains('decode failed')]);
    expect(received.last, isNull);
    verify(recognition.close).called(1);
  });

  test('an unreadable recording fails before a model is loaded', () async {
    final path = '${directory.path}/broken.wav';
    File(path).writeAsStringSync('not audio');
    final received = await decode(
      path: path,
      open: (_, _) => throw StateError('loaded'),
    );
    expect(received.first, [contains('Not a WAV file')]);
  });

  test('missing model files fail as an error', () async {
    final received = await decode(
      path: wav(1),
      modelDirectory: directory.path,
      open: NativeTinyAsrRecognition.new,
    );
    expect(received.first, [contains('en-es-it-pt.tzf.gz')]);
    expect(received.last, isNull);
  });

  test('model files the engine cannot read fail as an error', () async {
    for (final name in [
      tinyAsrEnglish.recognizerFile,
      TinyAsrModel.vadFile,
      TinyAsrModel.paragraphsFile,
    ]) {
      File('${directory.path}/$name').writeAsBytesSync(gzip.encode([1, 2, 3]));
    }
    // Through the worker's own isolate and the compiled engine.
    await expectLater(
      runTinyAsrWorker(
        TinyAsrWorkerRequest(
          wavPath: wav(1),
          modelDirectory: directory.path,
          model: tinyAsrEnglish,
        ),
      ).toList(),
      throwsStateError,
    );
  });

  group('NativeTinyAsrRecognition', () {
    late MockTinyAsrModels models;
    late Map<String, Object> loaded;

    setUp(() {
      models = MockTinyAsrModels();
      loaded = {};
      for (final (index, name) in [
        tinyAsrEnglish.recognizerFile,
        TinyAsrModel.vadFile,
        TinyAsrModel.paragraphsFile,
      ].indexed) {
        File('${directory.path}/$name').writeAsBytesSync(gzip.encode([index]));
      }
    });

    NativeTinyAsrRecognition open() => NativeTinyAsrRecognition(
      directory.path,
      tinyAsrEnglish,
      load:
          ({
            required recognizer,
            required vad,
            required paragraphs,
            threads = 1,
          }) {
            loaded = {
              'recognizer': recognizer,
              'vad': vad,
              'paragraphs': paragraphs,
            };
            return models;
          },
    );

    test('unpacks each file, recognizes English, and frees the recording '
        'before its models', () {
      final transcription = MockTinyAsrTranscription();
      when(
        () => models.transcribe(language: 'en'),
      ).thenReturn(transcription);
      when(transcription.next).thenReturn(tinyAsrWords(['Hello']));
      final samples = Float32List(3);

      final native = open()
        ..push(samples)
        ..finish();
      expect(native.next(), tinyAsrWords(['Hello']));
      native.close();

      expect(loaded, {
        'recognizer': [0],
        'vad': [1],
        'paragraphs': [2],
      });
      verifyInOrder([
        () => transcription.push(samples),
        transcription.finish,
        transcription.next,
        transcription.close,
        models.close,
      ]);
    });

    test('frees the models when the recording cannot start', () {
      when(
        () => models.transcribe(language: 'en'),
      ).thenThrow(const TinyAsrException('no such language'));

      expect(open, throwsA(isA<TinyAsrException>()));
      verify(models.close).called(1);
    });
  });

  test('texts are made as they are asked for, not ahead', () {
    final reader = WavReader.open(wav(60));
    addTearDown(reader.close);
    final texts = tinyAsrTexts(reader, recognition).iterator..moveNext();
    expect(calls, hasLength(2));
    texts.moveNext();
    expect(calls, hasLength(3));
  });

  group('TinyAsrTextJoiner', () {
    test('a paragraph break replaces the space between words', () {
      expect(
        TinyAsrTextJoiner().add(
          tinyAsrWords(['One.', '\n\n', 'Two', 'three.']),
        ),
        'One.\n\nTwo three.',
      );
    });

    test('a break at the end of a text opens the next', () {
      final joiner = TinyAsrTextJoiner();
      expect(joiner.add(tinyAsrWords(['One.', '\n\n'])), 'One.');
      expect(joiner.add([]), '');
      expect(joiner.add(tinyAsrWords(['Two.'])), '\n\nTwo.');
      expect(joiner.add(tinyAsrWords(['Three.'])), 'Three.');
    });

    test('joins what the engine splits inside a word', () {
      expect(
        TinyAsrTextJoiner().add(tinyAsrWords(['오', '+늘', '날', '+씨.'])),
        '오늘 날씨.',
      );
      expect(
        TinyAsrTextJoiner().add(
          tinyAsrWords(['用', 'iPhone', '拍', '+照。', '今', '+天']),
        ),
        '用 iPhone 拍照。今天',
      );
    });

    test('drops the dot the engine puts after a full stop', () {
      expect(
        TinyAsrTextJoiner().add(tinyAsrWords(['そうです。.', '行く！.', 'No.'])),
        'そうです。行く！ No.',
      );
    });
  });
}
