import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/chat/chat_streamed_take.dart';
import 'package:lotti/features/ai/speech/wav_writer.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart' as record;

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../ai/speech/wav_test_utils.dart';

void main() {
  late File file;
  late MockAudioRecorder recorder;
  late StreamController<Uint8List> microphone;
  late StreamController<String> words;
  late List<({int sampleRate, int channels})> formats;
  late List<Uint8List> spoken;
  late List<String> shown;
  late List<Object> errors;
  late int cutShort;
  late void Function(record.RecordConfig) configChanged;

  const config = record.RecordConfig(
    encoder: record.AudioEncoder.pcm16bits,
    sampleRate: 48000,
    numChannels: 1,
  );

  setUpAll(registerAllFallbackValues);
  setUp(() {
    final directory = Directory.systemTemp.createTempSync('streamed-take-');
    addTearDown(() => directory.deleteSync(recursive: true));
    file = File('${directory.path}/take.wav');
    microphone = StreamController<Uint8List>(sync: true);
    words = StreamController<String>(sync: true);
    formats = [];
    spoken = [];
    shown = [];
    errors = [];
    cutShort = 0;
    recorder = MockAudioRecorder();
    when(() => recorder.setOnConfigChanged(any())).thenAnswer((call) async {
      configChanged =
          call.positionalArguments.single as void Function(record.RecordConfig);
    });
    when(
      () => recorder.startStream(any()),
    ).thenAnswer((_) async => microphone.stream);
  });

  Future<ChatStreamedTake> start({
    WavWriterFactory createFile = WavWriter.new,
  }) => ChatStreamedTake.start(
    recorder: recorder,
    config: config,
    path: file.path,
    transcribe: (pcm, {required sampleRate, required channels}) {
      formats.add((sampleRate: sampleRate, channels: channels));
      pcm.listen(spoken.add);
      return words.stream;
    },
    onWords: shown.add,
    onError: (error, _) => errors.add(error),
    onCutShort: () => cutShort++,
    createFile: createFile,
  );

  Uint8List pcm(List<int> samples) =>
      Int16List.fromList(samples).buffer.asUint8List();

  test('one microphone stream makes both the file and the words', () async {
    final take = await start();
    expect(formats, isEmpty);
    microphone
      ..add(pcm([1, 2]))
      ..add(pcm([3]));
    words.add('Hello');
    await pumpEventQueue();
    expect(formats, [(sampleRate: 48000, channels: 1)]);
    expect(spoken, [
      pcm([1, 2]),
      pcm([3]),
    ]);
    expect(shown, ['Hello']);

    unawaited(microphone.close());
    await take.finish();
    expect(words.hasListener, isFalse);
    expect(file.readAsBytesSync(), wavBytes([1, 2, 3], sampleRate: 48000));
    expect(errors, isEmpty);
  });

  test('sound that arrives as the recorder stops is still in the file, though '
      'no longer followed', () async {
    final take = await start();
    microphone.add(pcm([1]));
    final finishing = take.finish();
    microphone.add(pcm([2]));
    unawaited(microphone.close());
    await finishing;
    expect(file.readAsBytesSync(), wavBytes([1, 2], sampleRate: 48000));
    expect(spoken, isNot(contains(pcm([2]))));
  });

  test('a recorder that never ends its stream is waited for two seconds', () {
    fakeAsync((async) {
      // Of this clock, so that cancelling it settles on this clock.
      microphone = StreamController<Uint8List>(onCancel: () async {});
      late ChatStreamedTake take;
      unawaited(start().then((started) => take = started));
      async.flushMicrotasks();
      var finished = false;
      unawaited(take.finish().then((_) => finished = true));
      async.elapse(const Duration(milliseconds: 1999));
      expect(finished, isFalse);
      async.elapse(const Duration(milliseconds: 1));
      expect(finished, isTrue);
    });
  });

  test('finishing waits for the transcriber to end, two seconds at most', () {
    for (final ends in [true, false]) {
      fakeAsync((async) {
        final ended = Completer<void>();
        microphone = StreamController<Uint8List>(
          sync: true,
          onCancel: () async {},
        );
        words = StreamController<String>(onCancel: () => ended.future);
        late ChatStreamedTake take;
        unawaited(start().then((started) => take = started));
        async.flushMicrotasks();
        microphone.add(pcm([1]));
        unawaited(microphone.close());
        var finished = false;
        unawaited(take.finish().then((_) => finished = true));
        async.elapse(const Duration(milliseconds: 1999));
        expect(finished, isFalse);
        if (ends) {
          ended.complete();
          async.flushMicrotasks();
        } else {
          async.elapse(const Duration(milliseconds: 1));
        }
        expect(finished, isTrue);
      });
    }
  });

  test('closing an unwanted take does not wait for the transcriber', () {
    fakeAsync((async) {
      microphone = StreamController<Uint8List>(
        sync: true,
        onCancel: () async {},
      );
      words = StreamController<String>(
        onCancel: () => Completer<void>().future,
      );
      late ChatStreamedTake take;
      unawaited(start().then((started) => take = started));
      async.flushMicrotasks();
      microphone.add(pcm([1]));
      var closed = false;
      unawaited(take.close().then((_) => closed = true));
      // No time passes: the microphone is let go of right after this.
      async.flushMicrotasks();
      expect(closed, isTrue);
      expect(words.hasListener, isFalse);
    });
  });

  test('words that fail stop, and the recording goes on', () async {
    final take = await start();
    microphone.add(pcm([1]));
    words.addError(StateError('no model'));
    microphone.add(pcm([2]));
    unawaited(microphone.close());
    await take.finish();
    expect(errors, [isStateError]);
    expect(file.readAsBytesSync(), wavBytes([1, 2], sampleRate: 48000));
  });

  test('a microphone error is reported', () async {
    final take = await start();
    microphone.addError(StateError('unplugged'));
    expect(errors, [isStateError]);
    await take.close();
  });

  group('a microphone that gives another format', () {
    const other = record.RecordConfig(
      encoder: record.AudioEncoder.pcm16bits,
    );

    test('is followed and written in it', () async {
      final take = await start();
      configChanged(other);
      microphone.add(pcm([1, 2]));
      unawaited(microphone.close());
      await take.finish();
      expect(formats, [(sampleRate: 44100, channels: 2)]);
      expect(
        file.readAsBytesSync(),
        wavBytes([1, 2], sampleRate: 44100, channels: 2),
      );
    });

    test('after the first sound, never relabels what is written', () async {
      final take = await start();
      microphone.add(pcm([1, 2]));
      // Another device in the same format is no change.
      configChanged(config);
      expect(errors, isEmpty);
      configChanged(other);
      expect(errors, [isStateError]);
      expect(words.hasListener, isTrue);
      unawaited(microphone.close());
      await take.finish();
      expect(file.readAsBytesSync(), wavBytes([1, 2], sampleRate: 48000));
    });
  });

  test('a full disk ends the take: its file is complete up to there, its '
      'words stop, and finishing says why', () async {
    final take = await start(createFile: _FullDisk.new);
    microphone.add(pcm([1]));
    expect(cutShort, 0);
    microphone
      ..add(pcm([2]))
      ..add(pcm([3]));
    expect(cutShort, 1);
    expect(words.hasListener, isFalse);
    unawaited(microphone.close());
    await expectLater(take.finish(), throwsA(isA<FileSystemException>()));
    expect(file.readAsBytesSync(), wavBytes([1], sampleRate: 48000));
  });

  test(
    'a recorder that cannot stream throws and lets go of the file',
    () async {
      when(() => recorder.startStream(any()))
          .thenThrow(StateError('no stream'));
      await expectLater(start(), throwsStateError);
      expect(file.readAsBytesSync(), wavBytes([], sampleRate: 48000));
    },
  );
}

/// A file on a disk that is full after the first block.
class _FullDisk extends WavWriter {
  new(super.path, {required super.sampleRate, required super.channels});

  bool _written = false;

  @override
  void add(Uint8List pcm) {
    if (_written) throw const FileSystemException('disk full');
    _written = true;
    super.add(pcm);
  }
}
