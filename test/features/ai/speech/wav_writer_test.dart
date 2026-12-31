import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/wav_writer.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import 'wav_test_utils.dart';

void main() {
  late File file;

  setUp(() {
    final directory = Directory.systemTemp.createTempSync('wav-writer-test-');
    addTearDown(() => directory.deleteSync(recursive: true));
    file = File('${directory.path}/take.wav');
  });

  Uint8List pcm(List<int> samples) =>
      Int16List.fromList(samples).buffer.asUint8List();

  test('blocks added one by one make one complete file', () {
    WavWriter(file.path, sampleRate: 48000, channels: 1)
      ..add(pcm([1, -2]))
      ..add(pcm([300]))
      ..close();
    expect(
      file.readAsBytesSync(),
      wavBytes([1, -2, 300], sampleRate: 48000),
    );
  });

  test('the header says the format known at the end', () {
    WavWriter(file.path, sampleRate: 48000, channels: 1)
      ..add(pcm([1, 2, 3, 4]))
      ..sampleRate = 44100
      ..channels = 2
      ..close();
    expect(
      file.readAsBytesSync(),
      wavBytes([1, 2, 3, 4], sampleRate: 44100, channels: 2),
    );
  });

  test('a file whose header cannot be written is closed again', () {
    final open = MockRandomAccessFile();
    when(
      () => open.writeFromSync(any()),
    ).thenThrow(const FileSystemException('disk full'));
    final onDisk = MockIoFile();
    when(() => onDisk.openSync(mode: FileMode.write)).thenReturn(open);
    expect(
      () => IOOverrides.runZoned(
        () => WavWriter(file.path, sampleRate: 48000, channels: 1),
        createFile: (_) => onDisk,
      ),
      throwsA(isA<FileSystemException>()),
    );
    verify(open.closeSync).called(1);
  });

  test('closing twice changes nothing', () {
    final writer = WavWriter(file.path, sampleRate: 16000, channels: 1)
      ..add(pcm([7]))
      ..close();
    expect(writer.close, returnsNormally);
    expect(file.readAsBytesSync(), wavBytes([7]));
  });
}
