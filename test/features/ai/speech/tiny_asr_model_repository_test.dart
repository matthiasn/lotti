import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';

void main() {
  test(
    'downloads each file from the pinned revision into its own folder',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'tinyasr-models-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final requested = <Uri>[];
      final repository = TinyAsrModelRepository(
        supportDirectory: () async => directory,
        client: MockClient((request) async {
          requested.add(request.url);
          return http.Response('wrong bytes', 200);
        }),
      );
      addTearDown(repository.close);

      expect(
        await repository.modelDirectory('tinyasr'),
        '${directory.path}/tinyasr_models/tinyasr/${tinyAsrModel.revision}',
      );
      // Bytes that are not the published ones are never kept.
      await expectLater(repository.install('tinyasr'), throwsFormatException);
      expect(await repository.isAvailable('tinyasr'), isFalse);
      expect(
        requested.single.toString(),
        'https://huggingface.co/TelegramMessenger/TinyASR/resolve/'
        '${tinyAsrModel.revision}/models/en-es-it-pt.tzf.gz',
      );
    },
  );

  test('the provider serves the one TinyASR model', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final repository = container.read(tinyAsrModelRepositoryProvider);
    expect(repository.models.map((model) => model.id), ['tinyasr']);
    expect(tinyAsrModel.files.map((file) => file.name), [
      TinyAsrModel.recognizerFile,
      TinyAsrModel.vadFile,
      TinyAsrModel.paragraphsFile,
    ]);
    expect(
      tinyAsrModel.files.map((file) => file.sha256.length),
      everyElement(64),
    );
  });
}
