import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/database/ai_api_key_storage.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/services/lotti_ai_connection.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/providers/service_providers.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  const url = 'https://account.example.com/api/v1/ai';
  final createdAt = DateTime(2024, 3, 15);
  late AiConfigRepository repository;
  late LottiAiConnection connection;

  setUp(() async {
    await setUpTestGetIt();
    final db = AiConfigDb(
      inMemoryDatabase: true,
      apiKeyStorage: AiApiKeyStorage.inMemory(),
    );
    repository = AiConfigRepository(db);
    final container = ProviderContainer(
      overrides: [
        aiConfigRepositoryProvider.overrideWithValue(repository),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    addTearDown(repository.close);
    addTearDown(container.dispose);
    connection = container.read(lottiAiConnectionProvider);
  });

  tearDown(tearDownTestGetIt);

  Future<void> connect({
    String baseUrl = url,
    String token = 'token-1',
    bool Function()? stillWanted,
  }) => withClock(
    Clock.fixed(createdAt),
    () => connection.connect(
      baseUrl: baseUrl,
      token: token,
      stillWanted: stillWanted ?? () => true,
    ),
  );

  Future<AiConfigInferenceProvider?> provider() async =>
      await repository.getConfigById(lottiAiProviderId)
          as AiConfigInferenceProvider?;

  Future<Set<String>> modelIds() async => {
    for (final model in await repository.getConfigsByType(AiConfigType.model))
      if (model is AiConfigModel &&
          model.inferenceProviderId == lottiAiProviderId)
        model.id,
  };

  String rowId(String model) => generateModelId(lottiAiProviderId, model);

  Future<AiConfigInferenceProfile?> profile(String id) async =>
      await repository.getConfigById(id) as AiConfigInferenceProfile?;

  group('connect', () {
    test('sets up the provider, its models and a profile that runs on '
        'them', () async {
      await connect();

      expect(
        await provider(),
        AiConfig.inferenceProvider(
          id: lottiAiProviderId,
          baseUrl: url,
          apiKey: 'token-1',
          apiKeyStorageKey: 'ai_provider_api_key:default:$lottiAiProviderId',
          name: 'Lotti AI',
          createdAt: createdAt,
          inferenceProviderType: InferenceProviderType.lotti,
        ),
      );
      expect(await modelIds(), {
        for (final model in lottiAiModels) rowId(model.providerModelId),
      });
      final seeded = await profile(profileLottiId);
      expect(seeded?.thinkingModelId, rowId('deepseek-v4-1-flash-1017'));
      expect(
        seeded?.transcriptionModelId,
        rowId('voxtral-mini-transcribe-3-0'),
      );
      expect(seeded?.speechModelId, rowId('voxtral-mini-tts-3-0'));
    });

    test('a new sign-in changes the credential and nothing else', () async {
      await connect();
      final before = await provider();
      await connect(token: 'token-2');
      expect(await provider(), before?.copyWith(apiKey: 'token-2'));
    });

    test('a service that moved is followed', () async {
      await connect();
      const moved = 'https://new.example.com/api/v1/ai';
      await connect(baseUrl: moved);
      expect((await provider())?.baseUrl, moved);
      expect((await provider())?.apiKey, 'token-1');
      expect((await provider())?.createdAt, createdAt);
    });

    test('comes back whole after the provider was deleted with its '
        'models', () async {
      await connect();
      await repository.deleteInferenceProviderWithModels(lottiAiProviderId);
      expect(await provider(), isNull);
      expect(await modelIds(), isEmpty);

      await connect();
      expect((await provider())?.apiKey, 'token-1');
      expect(await modelIds(), hasLength(lottiAiModels.length));
    });

    test('leaves a model the user deleted deleted', () async {
      await connect();
      final nano = rowId('mistral-5-0-nano');
      await repository.deleteConfig(nano);
      await connect();
      expect(await modelIds(), isNot(contains(nano)));
    });

    test('a deleted profile stays away while signed in, and comes back with '
        'the next sign-in', () async {
      await connect();
      await repository.deleteConfig(profileLottiId);
      await connect();
      expect(await profile(profileLottiId), isNull);

      await connection.disconnect();
      await connect();
      expect(await profile(profileLottiId), isNotNull);
    });

    test("does not move the user's own Mistral profile onto the "
        'account', () async {
      await repository.saveConfig(
        AiTestDataFactory.createTestProvider(
          id: 'own',
          type: InferenceProviderType.mistral,
          apiKey: 'own-key',
          baseUrl: 'https://api.mistral.ai/v1',
        ),
      );
      final own = ProfileSeedingService.defaultProfiles.singleWhere(
        (profile) => profile.id == profileMistralEuId,
      );
      await repository.saveConfig(own);
      final thinking = lottiAiModels.singleWhere(
        (model) => model.providerModelId == own.thinkingModelId,
      );
      await repository.saveConfig(
        thinking.toAiConfigModel(id: 'own-row', inferenceProviderId: 'own'),
      );

      await connect();

      final kept = await profile(profileMistralEuId);
      expect(kept?.thinkingModelId, 'own-row');
      // No row of their own for it: it waits for one rather than taking the
      // account's.
      expect(kept?.speechModelId, own.speechModelId);
    });

    test('does nothing once the sign-in has changed', () async {
      await connect(stillWanted: () => false);
      expect(await provider(), isNull);
      expect(await modelIds(), isEmpty);
    });
  });

  group('disconnect', () {
    test('takes the credential and leaves the rest', () async {
      await connect();
      final before = await provider();
      await connection.disconnect();
      expect(await provider(), before?.copyWith(apiKey: ''));
      expect(await modelIds(), hasLength(lottiAiModels.length));
      expect(await profile(profileLottiId), isNotNull);
    });

    test('without anything set up it does nothing', () async {
      await connection.disconnect();
      expect(await provider(), isNull);
    });

    test('asked for while the AI is being set up, it has the last '
        'word', () async {
      final connecting = connect();
      final disconnecting = connection.disconnect();
      await Future.wait([connecting, disconnecting]);
      expect((await provider())?.apiKey, isEmpty);
    });
  });

  test('a turn that failed does not hold up the next', () async {
    await expectLater(
      connect(stillWanted: () => throw StateError('gone')),
      throwsStateError,
    );
    await connect();
    expect((await provider())?.apiKey, 'token-1');
  });
}
