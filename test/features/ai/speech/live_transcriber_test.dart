import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/speech/live_transcriber.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockTinyAsrModelRepository models;
  late LiveTranscriberLookup lookup;
  late Future<bool> Function() canFollow;

  setUp(() {
    models = MockTinyAsrModelRepository();
    when(() => models.isAvailable(any())).thenAnswer((_) async => false);
    when(() => models.isAvailable('tinyasr')).thenAnswer((_) async => true);
    when(() => models.models).thenReturn(tinyAsrModels);
    when(() => models.model('tinyasr')).thenReturn(tinyAsrEnglish);
    final container = ProviderContainer(
      overrides: [tinyAsrModelRepositoryProvider.overrideWithValue(models)],
    );
    addTearDown(container.dispose);
    lookup = container.read(liveTranscriberProvider);
    canFollow = container.read(canTranscribeLiveProvider);
  });

  test('other providers read finished recordings only', () async {
    for (final type in InferenceProviderType.values) {
      if (type == InferenceProviderType.tinyAsr) continue;
      expect(await lookup(type, 'tinyasr'), isNull, reason: type.name);
    }
    verifyNever(() => models.isAvailable(any()));
  });

  test('speech can be followed once TinyASR is on this device', () async {
    expect(await canFollow(), isTrue);
    when(() => models.isAvailable('tinyasr')).thenAnswer((_) async => false);
    expect(await canFollow(), isFalse);
    when(() => models.isAvailable('tinyasr-de')).thenAnswer((_) async => true);
    expect(await canFollow(), isTrue);
  });

  test('TinyASR needs its model on this device', () async {
    when(() => models.isAvailable('tinyasr')).thenAnswer((_) async => false);
    expect(await lookup(InferenceProviderType.tinyAsr, 'tinyasr'), isNull);
  });

  test('a language is followed with its own recognizer', () async {
    final directory = Directory.systemTemp.createTempSync('live-lookup-');
    addTearDown(() => directory.deleteSync(recursive: true));
    when(() => models.isAvailable('tinyasr-de')).thenAnswer((_) async => true);
    when(() => models.model('tinyasr-de')).thenReturn(
      tinyAsrModels.firstWhere((model) => model.tag == 'de'),
    );
    when(
      () => models.modelDirectory('tinyasr-de'),
    ).thenAnswer((_) async => directory.path);
    final transcribe = await lookup(
      InferenceProviderType.tinyAsr,
      'tinyasr-de',
    );
    final sound = StreamController<Uint8List>();
    addTearDown(sound.close);
    await expectLater(
      transcribe!(sound.stream, sampleRate: 48000, channels: 1).first,
      throwsA(
        isStateError.having(
          (error) => error.message,
          'message',
          contains('fr-de.tzf.gz'),
        ),
      ),
    );
  });

  test('TinyASR listens with the model in its directory', () async {
    final directory = Directory.systemTemp.createTempSync('live-lookup-');
    addTearDown(() => directory.deleteSync(recursive: true));
    when(
      () => models.modelDirectory('tinyasr'),
    ).thenAnswer((_) async => directory.path);
    final transcribe = await lookup(InferenceProviderType.tinyAsr, 'tinyasr');
    final sound = StreamController<Uint8List>();
    addTearDown(sound.close);
    // The directory is empty, so the real worker names the file it wanted.
    await expectLater(
      transcribe!(sound.stream, sampleRate: 48000, channels: 1).first,
      throwsA(
        isStateError.having(
          (error) => error.message,
          'message',
          allOf(contains(directory.path), contains('en-es-it-pt.tzf.gz')),
        ),
      ),
    );
  });
}
