import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_transcription_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import 'wav_test_utils.dart';

void main() {
  late Directory directory;
  late MockTinyAsrModelRepository models;
  final wav = wavBytes([1, 2, 3]);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('tinyasr-transcribe-');
    models = MockTinyAsrModelRepository();
    when(() => models.isInstalled('tinyasr')).thenAnswer((_) async => true);
    when(() => models.model('tinyasr')).thenReturn(tinyAsrEnglish);
    when(
      () => models.modelDirectory('tinyasr'),
    ).thenAnswer((_) async => '/models');
  });
  tearDown(() => directory.delete(recursive: true));

  test('keeps paragraph breaks between the texts it streams', () async {
    final repository = TinyAsrTranscriptionRepository(
      models: models,
      temporaryDirectory: directory,
      decode: (request) async* {
        expect(File(request.wavPath).readAsBytesSync(), wav);
        expect(request.modelDirectory, '/models');
        expect(request.model, tinyAsrEnglish);
        yield '\n\nFirst.';
        yield 'Second.';
        yield '\n\nThird.';
      },
    );
    final events = await repository
        .transcribeAudio(model: 'tinyasr', audioBase64: base64Encode(wav))
        .toList();
    expect(
      events.map((event) => event.choices!.single.delta.content).join(),
      'First. Second.\n\nThird.',
    );
    expect(directory.listSync(), isEmpty);
  });

  test('puts no space between Chinese sentences', () async {
    final repository = TinyAsrTranscriptionRepository(
      models: models,
      temporaryDirectory: directory,
      decode: (request) => Stream.fromIterable(['你好。', '今天很好。']),
    );
    final events = await repository
        .transcribeAudio(model: 'tinyasr', audioBase64: base64Encode(wav))
        .toList();
    expect(
      events.map((event) => event.choices!.single.delta.content).join(),
      '你好。今天很好。',
    );
  });

  test('the provider refuses a model that is not on this device', () async {
    when(() => models.isInstalled('tinyasr')).thenAnswer((_) async => false);
    final container = ProviderContainer(
      overrides: [tinyAsrModelRepositoryProvider.overrideWithValue(models)],
    );
    addTearDown(container.dispose);
    await expectLater(
      container
          .read(tinyAsrTranscriptionRepositoryProvider)
          .transcribeAudio(model: 'tinyasr', audioBase64: base64Encode(wav))
          .toList(),
      throwsA(
        isA<TranscriptionException>().having(
          (error) => error.provider,
          'provider',
          'tinyasr',
        ),
      ),
    );
  });
}
