import 'dart:io';

import 'package:audio_decoder/audio_decoder.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/util/audio_converter_channel.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/platform.dart' as platform;

import '../../../widget_test_utils.dart';
import '../speech/wav_test_utils.dart';

class _FakeDomainLogger extends Fake implements DomainLogger {
  String? lastEvent;
  Object? lastError;
  StackTrace? lastStackTrace;

  @override
  void log(
    LogDomain domain,
    String message, {
    String? subDomain,
    InsightLevel level = InsightLevel.info,
  }) {
    lastEvent = message;
  }

  @override
  void error(
    LogDomain domain,
    Object error, {
    StackTrace? stackTrace,
    String? subDomain,
    String? message,
    Type? errorType,
  }) {
    lastError = error;
    lastStackTrace = stackTrace;
    lastEvent = message ?? '$error';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.matthiasn.lotti/audio_converter');
  const decoderChannel = MethodChannel('audio_decoder');
  late _FakeDomainLogger fakeLogging;

  void setMockM4aDecoderHandler(
    Future<Object?> Function(MethodCall call) handler,
  ) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, handler)
      ..setMockMethodCallHandler(decoderChannel, handler);
  }

  group('convertWavToM4a', () {
    void onLinux({required bool value}) {
      final before = platform.isLinux;
      addTearDown(() => platform.isLinux = before);
      platform.isLinux = value;
    }

    for (final (written, matcher) in [
      (2000, completes),
      // A few frames of padding or trimming are normal.
      (1700, completes),
      (
        1000,
        throwsA(
          isA<AudioConversionException>().having(
            (error) => error.message,
            'message',
            'The M4A is cut short',
          ),
        ),
      ),
    ]) {
      test('the platform encoder writing $written ms of 2 s', () async {
        onLinux(value: false);
        final directory = Directory.systemTemp.createTempSync('to-m4a-');
        addTearDown(() => directory.deleteSync(recursive: true));
        final wav = File('${directory.path}/a.wav')
          ..writeAsBytesSync(wavBytes(List.filled(32000, 0)));
        final calls = <MethodCall>[];
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              ..setMockMethodCallHandler(decoderChannel, (call) async {
                calls.add(call);
                return call.method == 'convertToM4a'
                    ? '/b.m4a'
                    : {
                        'durationMs': written,
                        'sampleRate': 16000,
                        'channels': 1,
                        'bitRate': 128000,
                        'format': 'aac',
                      };
              });
        addTearDown(
          () => messenger.setMockMethodCallHandler(decoderChannel, null),
        );
        await expectLater(
          convertWavToM4a(inputPath: wav.path, outputPath: '/b.m4a'),
          matcher,
        );
        expect(calls, [
          isMethodCall(
            'convertToM4a',
            arguments: {'inputPath': wav.path, 'outputPath': '/b.m4a'},
          ),
          isMethodCall('getAudioInfo', arguments: {'path': '/b.m4a'}),
        ]);
      });
    }

    for (final (exitCode, matcher) in [
      (0, completes),
      (
        1,
        throwsA(
          isA<AudioConversionException>().having(
            (error) => error.details,
            'details',
            'bad input',
          ),
        ),
      ),
    ]) {
      test('ffmpeg ending with $exitCode', () async {
        onLinux(value: true);
        final runs = <List<String>>[];
        await expectLater(
          convertWavToM4a(
            inputPath: '/a.wav',
            outputPath: '/b.m4a',
            run: (program, arguments) async {
              runs.add([program, ...arguments]);
              return ProcessResult(1, exitCode, '', 'bad input');
            },
          ),
          matcher,
        );
        expect(runs.single, containsAllInOrder(['ffmpeg', '/a.wav', '/b.m4a']));
      });
    }
  });

  group('AudioConverterChannel', () {
    setUp(() async {
      fakeLogging = _FakeDomainLogger();
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..unregister<DomainLogger>()
            ..registerSingleton<DomainLogger>(fakeLogging);
        },
      );
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(decoderChannel, null);
      await tearDownTestGetIt();
    });

    test('converts M4A to WAV through the platform decoder', () async {
      setMockM4aDecoderHandler((call) async {
        expect(call.method, anyOf('convertM4aToWav', 'convertToWav'));
        final args = call.arguments as Map<dynamic, dynamic>;
        expect(args['inputPath'], '/tmp/input.m4a');
        expect(args['outputPath'], '/tmp/output.wav');
        return call.method == 'convertM4aToWav' ? true : '/tmp/output.wav';
      });

      await AudioConverterChannel.convertM4aToWav(
        inputPath: '/tmp/input.m4a',
        outputPath: '/tmp/output.wav',
      );
    });

    test('logs and normalizes platform decoder failures', () async {
      setMockM4aDecoderHandler(
        (_) async => throw PlatformException(
          code: 'CONVERSION_ERROR',
          message: 'AAC decoder unavailable',
        ),
      );

      await expectLater(
        AudioConverterChannel.convertM4aToWav(
          inputPath: '/tmp/input.m4a',
          outputPath: '/tmp/output.wav',
        ),
        throwsA(
          isA<AudioConversionException>().having(
            (error) => error.message,
            'message',
            'AAC decoder unavailable',
          ),
        ),
      );
      expect(fakeLogging.lastEvent, 'Native M4A-to-WAV conversion failed');
      expect(
        fakeLogging.lastError,
        isA<AudioConversionException>().having(
          (error) => error.message,
          'message',
          'AAC decoder unavailable',
        ),
      );
      expect(fakeLogging.lastStackTrace, isNotNull);
    });

    test('logs and rethrows unexpected platform failures', () async {
      await expectLater(
        AudioConverterChannel.convertM4aToWav(
          inputPath: '/tmp/input.m4a',
          outputPath: '/tmp/output.wav',
        ),
        throwsA(isA<MissingPluginException>()),
      );
      expect(fakeLogging.lastEvent, 'Native M4A-to-WAV conversion failed');
      expect(fakeLogging.lastError, isA<MissingPluginException>());
      expect(fakeLogging.lastStackTrace, isNotNull);
    });

    test('temporary conversion uses native defaults and cleans up', () async {
      late String inputPath;
      late String outputPath;
      setMockM4aDecoderHandler((call) async {
        inputPath =
            (call.arguments as Map<dynamic, dynamic>)['inputPath'] as String;
        outputPath =
            (call.arguments as Map<dynamic, dynamic>)['outputPath'] as String;
        await File(outputPath).writeAsBytes([82, 73, 70, 70]);
        return call.method == 'convertM4aToWav' ? true : outputPath;
      });

      final wavBytes = await convertM4aBytesToTemporaryWav(
        Uint8List.fromList([1, 2, 3]),
      );

      expect(wavBytes, [82, 73, 70, 70]);
      expect(File(inputPath).existsSync(), isFalse);
      expect(File(outputPath).existsSync(), isFalse);
    });

    test('temporary M4A conversion always removes scratch files', () async {
      final directory = await Directory.systemTemp.createTemp(
        'lotti_audio_converter_test_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final inputFile = File('${directory.path}/successful.m4a');
      final outputFile = File('${directory.path}/successful.wav');

      final wavBytes = await convertM4aBytesToTemporaryWav(
        Uint8List.fromList([1, 2, 3]),
        temporaryDirectory: directory,
        fileStem: 'successful',
        converter: ({required inputPath, required outputPath}) async {
          expect(File(inputPath).readAsBytesSync(), [1, 2, 3]);
          await File(outputPath).writeAsBytes([82, 73, 70, 70]);
        },
      );

      expect(wavBytes, [82, 73, 70, 70]);
      expect(inputFile.existsSync(), isFalse);
      expect(outputFile.existsSync(), isFalse);
    });

    test('temporary M4A conversion cleans up after failure', () async {
      final directory = await Directory.systemTemp.createTemp(
        'lotti_audio_converter_failure_test_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final inputFile = File('${directory.path}/failed.m4a');
      final outputFile = File('${directory.path}/failed.wav');

      await expectLater(
        convertM4aBytesToTemporaryWav(
          Uint8List.fromList([1, 2, 3]),
          temporaryDirectory: directory,
          fileStem: 'failed',
          converter: ({required inputPath, required outputPath}) async {
            await File(outputPath).writeAsBytes([82, 73, 70, 70]);
            throw AudioConversionException('decode failed');
          },
        ),
        throwsA(isA<AudioConversionException>()),
      );

      expect(inputFile.existsSync(), isFalse);
      expect(outputFile.existsSync(), isFalse);
    });

    test('scratch cleanup continues when one deletion fails', () async {
      final directory = await Directory.systemTemp.createTemp(
        'lotti_audio_converter_cleanup_test_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final attemptedPaths = <String>[];
      final inputFile = File('${directory.path}/cleanup.m4a');
      final outputFile = File('${directory.path}/cleanup.wav');

      final wavBytes = await convertM4aBytesToTemporaryWav(
        Uint8List.fromList([1, 2, 3]),
        temporaryDirectory: directory,
        fileStem: 'cleanup',
        converter: ({required inputPath, required outputPath}) async {
          await File(outputPath).writeAsBytes([82, 73, 70, 70]);
        },
        scratchFileDeleter: (file) {
          attemptedPaths.add(file.path);
          if (file.path.endsWith('.m4a')) {
            throw FileSystemException('simulated cleanup failure', file.path);
          }
          file.deleteSync();
        },
      );

      expect(wavBytes, [82, 73, 70, 70]);
      expect(attemptedPaths, [inputFile.path, outputFile.path]);
      expect(inputFile.existsSync(), isTrue);
      expect(outputFile.existsSync(), isFalse);
    });

    test('temporary M4A conversion rejects missing or empty output', () async {
      final directory = await Directory.systemTemp.createTemp(
        'lotti_audio_converter_missing_output_test_',
      );
      addTearDown(() => directory.delete(recursive: true));

      for (final createEmptyOutput in [false, true]) {
        final stem = createEmptyOutput ? 'empty' : 'missing';
        await expectLater(
          convertM4aBytesToTemporaryWav(
            Uint8List.fromList([1, 2, 3]),
            temporaryDirectory: directory,
            fileStem: stem,
            converter: ({required inputPath, required outputPath}) async {
              if (createEmptyOutput) await File(outputPath).create();
            },
          ),
          throwsA(
            isA<FileSystemException>().having(
              (error) => error.message,
              'message',
              contains('without a valid output file'),
            ),
          ),
        );

        expect(File('${directory.path}/$stem.m4a').existsSync(), isFalse);
        expect(File('${directory.path}/$stem.wav').existsSync(), isFalse);
      }
    });
  });
}
