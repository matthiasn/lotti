import 'dart:async';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/gemini_models_repository.dart';
import 'package:lotti/features/ai/repository/openai_models_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';

import '../../../mocks/mocks.dart';

final _ref = Provider<Ref>((ref) => ref);

AiConfigInferenceProvider _provider(
  InferenceProviderType type, {
  String baseUrl = 'https://example.test/v1',
}) => AiConfig.inferenceProvider(
  id: 'provider',
  baseUrl: baseUrl,
  apiKey: 'secret',
  name: 'Provider',
  createdAt: DateTime(2024, 3, 15),
  inferenceProviderType: type,
) as AiConfigInferenceProvider;

const _listed = KnownModel(
  providerModelId: 'listed-model',
  name: 'Listed Model',
  inputModalities: [Modality.text],
  outputModalities: [Modality.text],
  isReasoningModel: false,
  description: '',
);

void main() {
  /// A container whose `Ref` the fetch runs through, as a provider's would.
  ProviderContainer containerWith(List<Override> overrides) {
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    return container;
  }

  group('fetchProviderModelCatalog', () {
    test(
      'asks the Mistral repository with the provider base URL and key',
      () async {
        final repository = FakeMistralInferenceRepository([
          () async => [_listed],
        ]);
        final container = containerWith([
          mistralInferenceRepositoryProvider.overrideWithValue(repository),
        ]);

        final models = await fetchProviderModelCatalog(
          container.read(_ref),
          _provider(InferenceProviderType.mistral),
        );

        expect(models, [_listed]);
        expect(repository.calls, [
          (baseUrl: 'https://example.test/v1', apiKey: 'secret'),
        ]);
      },
    );

    test('asks the Melious repository', () async {
      final repository = FakeMeliousInferenceRepository([
        () async => [_listed],
      ]);
      final container = containerWith([
        meliousInferenceRepositoryProvider.overrideWithValue(repository),
      ]);

      final models = await fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.melious),
      );

      expect(models, [_listed]);
      expect(repository.calls.single.apiKey, 'secret');
    });

    test('asks the oMLX repository', () async {
      final repository = FakeOmlxInferenceRepository([
        () async => [_listed],
      ]);
      final container = containerWith([
        omlxInferenceRepositoryProvider.overrideWithValue(repository),
      ]);

      final models = await fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.omlx),
      );

      expect(models, [_listed]);
      expect(repository.calls.single.baseUrl, 'https://example.test/v1');
    });

    test('asks the Gemini catalog endpoint', () async {
      final requested = <Uri>[];
      final container = containerWith([
        geminiModelsRepositoryProvider.overrideWithValue(
          GeminiModelsRepository(
            domainLogger: MockDomainLogger(),
            httpClient: MockClient((request) async {
              requested.add(request.url);
              return http.Response(
                jsonEncode({
                  'models': [
                    {'name': 'models/gemini-test-model'},
                  ],
                }),
                200,
              );
            }),
          ),
        ),
      ]);

      final models = await fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.gemini),
      );

      expect(models.single.providerModelId, contains('gemini-test-model'));
      expect(requested.single.host, 'example.test');
    });

    test('asks the OpenAI catalog endpoint', () async {
      final requested = <http.Request>[];
      final container = containerWith([
        openAiModelsRepositoryProvider.overrideWithValue(
          OpenAiModelsRepository(
            domainLogger: MockDomainLogger(),
            httpClient: MockClient((request) async {
              requested.add(request);
              return http.Response(
                jsonEncode({
                  'data': [
                    {'id': 'gpt-test-model'},
                  ],
                }),
                200,
              );
            }),
          ),
        ),
      ]);

      final models = await fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.openAi),
      );

      expect(models.single.providerModelId, 'gpt-test-model');
      expect(requested.single.url.path, '/v1/models');
      expect(requested.single.headers['Authorization'], 'Bearer secret');
    });

    test("a provider with no base URL of its own is asked at its kind's "
        'default one', () async {
      final repository = FakeMistralInferenceRepository([
        () async => [_listed],
      ]);
      final container = containerWith([
        mistralInferenceRepositoryProvider.overrideWithValue(repository),
      ]);

      await fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.mistral, baseUrl: '  '),
      );

      expect(
        repository.calls.single.baseUrl,
        ProviderConfig.getDefaultBaseUrl(InferenceProviderType.mistral),
      );
      expect(repository.calls.single.baseUrl, isNotEmpty);
    });

    test('a provider kind without a live catalog lists nothing and asks no '
        'repository', () async {
      final repository = FakeMistralInferenceRepository([
        () async => [_listed],
      ]);
      final container = containerWith([
        mistralInferenceRepositoryProvider.overrideWithValue(repository),
      ]);

      final models = await fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.anthropic),
      );

      expect(models, isEmpty);
      expect(repository.calls, isEmpty);
    });

    test('the repository is held for the call and released after it', () async {
      var built = 0;
      var released = 0;
      final answer = Completer<List<KnownModel>>();
      final container = containerWith([
        mistralInferenceRepositoryProvider.overrideWith((ref) {
          built++;
          ref.onDispose(() => released++);
          return FakeMistralInferenceRepository([() => answer.future]);
        }),
      ]);

      final fetch = fetchProviderModelCatalog(
        container.read(_ref),
        _provider(InferenceProviderType.mistral),
      );
      await container.pump();
      await pumpEventQueue();

      expect(built, 1);
      expect(released, 0, reason: 'still held while the provider answers');

      answer.complete([_listed]);
      expect(await fetch, [_listed]);
      await container.pump();

      expect(released, 1);
    });

    test("a failed listing is the repository's own error, and still "
        'releases the repository', () async {
      var released = 0;
      final container = containerWith([
        mistralInferenceRepositoryProvider.overrideWith((ref) {
          ref.onDispose(() => released++);
          return FakeMistralInferenceRepository([
            () async => throw StateError('catalog down'),
          ]);
        }),
      ]);

      await expectLater(
        fetchProviderModelCatalog(
          container.read(_ref),
          _provider(InferenceProviderType.mistral),
        ),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', 'catalog down'),
        ),
      );
      await container.pump();

      expect(released, 1);
    });
  });
}
