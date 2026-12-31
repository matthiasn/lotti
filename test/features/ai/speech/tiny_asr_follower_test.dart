import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/tiny_asr_follower.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tinyasr/tinyasr.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import 'tiny_asr_test_utils.dart';

final _request = TinyAsrLiveRequest(
  modelDirectory: 'models',
  model: tinyAsrEnglish,
  sampleRate: 16000,
  channels: 1,
);

/// Answers each piece of sound with how many bytes it was given.
Future<void> _countingWorker((SendPort, TinyAsrLiveRequest) input) async {
  final sound = ReceivePort();
  input.$1.send(sound.sendPort);
  await for (final bytes in sound) {
    if (bytes is! Uint8List) break;
    input.$1.send('${bytes.length}');
  }
  sound.close();
}

/// Answers the first sound three times, the second time with nothing new.
Future<void> _sameAnswerWorker((SendPort, TinyAsrLiveRequest) input) async {
  final sound = ReceivePort();
  input.$1.send(sound.sendPort);
  await for (final bytes in sound) {
    if (bytes is! Uint8List) break;
    ['same', 'same', 'new'].forEach(input.$1.send);
  }
  sound.close();
}

Future<void> _failingWorker((SendPort, TinyAsrLiveRequest) input) async =>
    input.$1.send(['no model']);

void main() {
  setUpAll(registerAllFallbackValues);

  group('runTinyAsrLive', () {
    test('sound made before the worker is ready goes to it as one piece, in '
        'whole samples', () async {
      final sound = StreamController<Uint8List>();
      addTearDown(sound.close);
      final heard = StreamIterator(
        runTinyAsrLive(_request, sound.stream, entry: _countingWorker),
      );
      final first = heard.moveNext();
      sound
        ..add(Uint8List(4))
        ..add(Uint8List(3));
      await first;
      expect(heard.current, '6');
      // The odd byte opens the next piece.
      sound.add(Uint8List(3));
      await heard.moveNext();
      expect(heard.current, '4');
      await heard.cancel();
    });

    test('a text that did not change is not sent again', () async {
      final sound = StreamController<Uint8List>();
      addTearDown(sound.close);
      final heard = runTinyAsrLive(
        _request,
        sound.stream,
        entry: _sameAnswerWorker,
      ).take(2).toList();
      sound.add(Uint8List(2));
      expect(await heard, ['same', 'new']);
    });

    test('cancelling before the worker is ready still ends it', () async {
      final sound = StreamController<Uint8List>();
      final subscription = runTinyAsrLive(
        _request,
        sound.stream,
        entry: _countingWorker,
      ).listen((_) {});
      // Completes only once the worker's isolate has ended.
      await subscription.cancel();
      expect(sound.hasListener, isFalse);
    });

    test('a worker that fails is reported', () async {
      final sound = StreamController<Uint8List>();
      addTearDown(sound.close);
      await expectLater(
        runTinyAsrLive(_request, sound.stream, entry: _failingWorker).first,
        throwsA(
          isStateError.having(
            (e) => e.message,
            'message',
            contains('no model'),
          ),
        ),
      );
    });

    test('an isolate that cannot start is reported', () async {
      final sound = StreamController<Uint8List>();
      addTearDown(sound.close);
      final unsendable = ReceivePort();
      addTearDown(unsendable.close);
      await expectLater(
        runTinyAsrLive(
          _request,
          sound.stream,
          entry: (input) async => unsendable.sendPort.send(unsendable),
        ).first,
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('followTinyAsrSpeech', () {
    late MockTinyAsrListener listener;
    late List<int> pushed;

    setUp(() {
      listener = MockTinyAsrListener();
      pushed = [];
    });

    void answers(List<TinyAsrHeard> heard) {
      when(() => listener.push(any())).thenAnswer((call) {
        pushed.add((call.positionalArguments.single as Float32List).length);
        return heard.removeAt(0);
      });
    }

    /// Runs the worker's flow in this isolate over [pieces] of sound.
    Future<List<Object?>> follow(
      List<Uint8List> pieces, {
      TinyAsrLiveRequest? request,
      TinyAsrListener Function(String, TinyAsrModel)? open,
    }) async {
      final messages = ReceivePort();
      final received = <Object?>[];
      final waiting = [...pieces];
      SendPort? sound;
      messages.listen((message) {
        message is SendPort ? sound = message : received.add(message);
        sound?.send(waiting.isEmpty ? null : waiting.removeAt(0));
      });
      await followTinyAsrSpeech((
        messages.sendPort,
        request ?? _request,
      ), open: open ?? (_, _) => listener);
      await pumpEventQueue();
      messages.close();
      return received;
    }

    test('hears a silent lead-in, then each piece at the engine rate, and '
        'answers with the whole text', () async {
      answers([
        (settled: [], open: null),
        (settled: [], open: tinyAsrWords(['Move', 'the'])),
        (
          settled: tinyAsrWords(['Move', 'the', 'fish.']),
          open: tinyAsrWords(['Then']),
        ),
      ]);
      final received = await follow(
        [Uint8List(4 * 4800), Uint8List(4 * 4800)],
        request: TinyAsrLiveRequest(
          model: tinyAsrEnglish,
          modelDirectory: 'models',
          sampleRate: 48000,
          channels: 2,
        ),
      );
      expect(received, ['Move the', 'Move the fish. Then']);
      expect(pushed.first, 8000);
      // 100 ms each, less what the resampler still holds back.
      expect(pushed[1] + pushed[2], inInclusiveRange(3150, 3200));
      verify(listener.close).called(1);
    });

    test('an engine failure is reported and the engine freed', () async {
      when(() => listener.push(any())).thenThrow(StateError('push failed'));
      expect(await follow([]), [
        [contains('push failed')],
      ]);
      verify(listener.close).called(1);
    });

    test('a model that does not open is reported', () async {
      expect(
        await follow([], open: (_, _) => throw StateError('no model')),
        [
          [contains('no model')],
        ],
      );
    });
  });

  group('NativeTinyAsrListener', () {
    late Directory directory;
    late MockTinyAsrModels models;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('tinyasr-live-test-');
      addTearDown(() => directory.deleteSync(recursive: true));
      for (final name in [
        tinyAsrEnglish.recognizerFile,
        TinyAsrModel.vadFile,
        TinyAsrModel.paragraphsFile,
      ]) {
        File('${directory.path}/$name').writeAsBytesSync(gzip.encode([1]));
      }
      models = MockTinyAsrModels();
    });

    NativeTinyAsrListener open() => NativeTinyAsrListener(
      directory.path,
      tinyAsrEnglish,
      load: ({
        required recognizer,
        required vad,
        required paragraphs,
        threads = 1,
      }) => models,
    );

    test('listens for English and frees the session before its models', () {
      final session = MockTinyAsrSession();
      final heard = (settled: tinyAsrWords(['Hi']), open: null);
      when(() => models.listen(language: 'en')).thenReturn(session);
      when(() => session.push(any())).thenReturn(heard);
      final listener = open();
      expect(listener.push(Float32List(2)), heard);
      listener.close();
      verifyInOrder([session.close, models.close]);
    });

    test('frees the models when it cannot listen', () {
      when(
        () => models.listen(language: 'en'),
      ).thenThrow(const TinyAsrException('no such language'));
      expect(open, throwsA(isA<TinyAsrException>()));
      verify(models.close).called(1);
    });
  });

  group('TinyAsrLiveText', () {
    test('open words replace the last open ones; settled ones stay', () {
      final text = TinyAsrLiveText();
      expect(
        text.add((settled: [], open: tinyAsrWords(['Move', 'the', 'dish']))),
        'Move the dish',
      );
      expect(text.add((settled: [], open: null)), 'Move the dish');
      expect(
        text.add((settled: [], open: tinyAsrWords(['Move', 'the', 'fish']))),
        'Move the fish',
      );
      expect(
        text.add((settled: tinyAsrWords(['Move', 'the', 'fish.']), open: [])),
        'Move the fish.',
      );
      expect(
        text.add((
          settled: tinyAsrWords(['Now.']),
          open: tinyAsrWords(['And']),
        )),
        'Move the fish. Now. And',
      );
    });

    test('a paragraph break takes the place of the space', () {
      final text = TinyAsrLiveText()
        ..add((settled: tinyAsrWords(['One.', '\n\n']), open: []));
      expect(
        text.add((settled: tinyAsrWords(['Two.']), open: null)),
        'One.\n\nTwo.',
      );
    });
  });

  test(
    'live words are written without the spaces the language has none of',
    () {
      final text = TinyAsrLiveText();
      expect(
        text.add((settled: [], open: tinyAsrWords(['你', '+好', '+。']))),
        '你好。',
      );
      expect(
        text.add((
          settled: tinyAsrWords(['你', '+好', '+。']),
          open: tinyAsrWords(['今', '+天']),
        )),
        '你好。今天',
      );
    },
  );

  test('parseTinyAsrEvents reads which words are written together', () {
    final heard = parseTinyAsrEvents(
      '[{"type":"commit","words":[{"text":"오"},{"text":"늘","join":true}]}]',
    );
    expect(heard.settled, tinyAsrWords(['오', '+늘']));
  });

  test('parseTinyAsrEvents keeps the last open words and every settled '
      'one', () {
    final nothing = parseTinyAsrEvents('[]');
    expect(nothing.settled, isEmpty);
    expect(nothing.open, isNull);
    final heard = parseTinyAsrEvents(
      '[{"type":"partial","open":[{"text":"old"}],"tail":[]},'
      '{"type":"commit","words":[{"text":"One."}]},'
      '{"type":"eou","at":1.0,"p":0.9},'
      '{"type":"commit","words":[{"text":"Two."}]},'
      '{"type":"partial","open":[{"text":"and"}],"tail":[{"text":"three"}]}]',
    );
    expect(heard.settled, tinyAsrWords(['One.', 'Two.']));
    expect(heard.open, tinyAsrWords(['and', 'three']));
    final closed = parseTinyAsrEvents(
      '[{"type":"partial","open":[{"text":"One"}],"tail":[]},'
      '{"type":"commit","words":[{"text":"One."}]}]',
    );
    expect(closed.open, isEmpty);
  });
}
