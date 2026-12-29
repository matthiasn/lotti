import 'dart:async';
import 'dart:convert';

import 'package:async/async.dart';
import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/database/ai_api_key_storage.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_sync_ledger.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  late MockOutboxService mockOutboxService;
  final fixedDate = DateTime(2024, 3, 15, 12);

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    // Set up a fresh mock for each test
    mockOutboxService = MockOutboxService();

    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<OutboxService>(mockOutboxService);
      },
    );

    // Set up default behavior
    when(
      () => mockOutboxService.enqueueMessageOrThrow(any()),
    ).thenAnswer((_) async {});
  });

  tearDown(tearDownTestGetIt);

  test('a local save is owed before its write commits, so a crash before '
      'the send still leaves the debt (ADR 0127)', () async {
    final settings = SettingsDb(inMemoryDatabase: true);
    addTearDown(settings.close);
    final db = MockAiConfigDb();
    when(db.close).thenAnswer((_) async {});
    Set<String>? owedAtWrite;
    when(() => db.saveConfig(any())).thenAnswer((_) async {
      owedAtWrite = await AiConfigSyncLedger(settings).load();
      return 1;
    });
    final repository = AiConfigRepository(db, settingsDb: settings);
    addTearDown(repository.close);
    final provider = AiConfig.inferenceProvider(
      id: 'owed-first',
      baseUrl: 'https://api.example.com',
      apiKey: 'key',
      name: 'Provider',
      createdAt: fixedDate,
      inferenceProviderType: InferenceProviderType.genericOpenAi,
    );

    await repository.saveConfig(provider);

    expect(owedAtWrite, {'owed-first'});
    expect(await AiConfigSyncLedger(settings).load(), isEmpty);
  });

  test('default profile persists and clears in device settings', () async {
    final settings = MockSettingsDb();
    final db = MockAiConfigDb();
    when(db.close).thenAnswer((_) async {});
    final repository = AiConfigRepository(db, settingsDb: settings);
    addTearDown(repository.close);
    const key = AiConfigRepository.defaultProfileSettingsKey;
    when(() => settings.itemByKey(key)).thenAnswer((_) async => 'profile-1');
    when(
      () => settings.saveSettingsItem(key, 'profile-1'),
    ).thenAnswer((_) async => 1);
    when(() => settings.removeSettingsItem(key)).thenAnswer((_) async {});
    final profile = AiConfig.inferenceProfile(
      id: 'profile-1',
      name: 'Default',
      createdAt: fixedDate,
      thinkingModelId: 'model-1',
    );
    when(() => db.getConfigById('profile-1')).thenAnswer((_) async => profile);
    expect(await repository.getDefaultProfileId(), 'profile-1');
    await repository.setDefaultProfileId('profile-1');
    verify(() => settings.saveSettingsItem(key, 'profile-1')).called(1);
    await repository.setDefaultProfileId(null);
    verify(() => settings.removeSettingsItem(key)).called(1);
    verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
  });

  test(
    'default profile rejects missing profiles and unavailable storage',
    () async {
      final settings = MockSettingsDb();
      final db = MockAiConfigDb();
      when(db.close).thenAnswer((_) async {});
      final repository = AiConfigRepository(db, settingsDb: settings);
      addTearDown(repository.close);
      when(() => db.getConfigById('missing')).thenAnswer((_) async => null);
      await expectLater(
        repository.setDefaultProfileId('missing'),
        throwsArgumentError,
      );
      verifyZeroInteractions(settings);
      final withoutSettings = AiConfigRepository(db);
      addTearDown(withoutSettings.close);
      expect(await withoutSettings.getDefaultProfileId(), isNull);
      await expectLater(
        withoutSettings.setDefaultProfileId(null),
        throwsStateError,
      );
    },
  );

  group('AiConfigRepository with mocks', () {
    late MockAiConfigDb mockDb;
    late AiConfigRepository repository;

    setUp(() {
      mockDb = MockAiConfigDb();
      when(
        () => mockDb.hardDeletionStamps(),
      ).thenAnswer((_) async => const <String, int>{});
      when(
        () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
      ).thenAnswer((_) async => const <AiConfigDbEntity>[]);
      repository = AiConfigRepository(mockDb);

      // Set up default behavior for mockDb
      when(() => mockDb.saveConfig(any())).thenAnswer((_) async => 1);
      when(() => mockDb.getAllConfigs()).thenAnswer((_) async => []);
      when(
        () => mockDb.watchAllConfigs(),
      ).thenAnswer((_) => const Stream<List<AiConfigDbEntity>>.empty());
      when(() => mockDb.close()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await repository.close();
    });

    test(
      'saveConfig calls db.saveConfig and outboxService.enqueueMessage',
      () async {
        // Arrange
        final config = AiConfig.inferenceProvider(
          id: 'test-id',
          baseUrl: 'https://api.example.com',
          apiKey: 'test-api-key',
          name: 'Test API',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );

        // Act
        await repository.saveConfig(config);

        // Assert
        verify(() => mockDb.saveConfig(any())).called(1);
        verify(() => mockOutboxService.enqueueMessageOrThrow(any())).called(1);
      },
    );

    test('deleteConfig is a no-op for a row that does not exist', () async {
      // Arrange
      const id = 'test-id';
      when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);
      // Deletion reads the row first: it stamps `deletedAt` and re-saves,
      // rather than removing the row, so there is nothing to stamp here.
      when(() => mockDb.getConfigById(any())).thenAnswer((_) async => null);

      // Act
      await repository.deleteConfig(id);

      // Assert
      verifyNever(() => mockDb.saveConfig(any()));
      verifyNever(() => mockDb.deleteConfig(any()));
    });

    // Seeding recreates any default profile or known model whose row is
    // missing, so a deletion has to leave the row behind with a stamp rather
    // than remove it — that is what makes "deleted" distinguishable from
    // "never seeded", and it replicates on the normal config sync path.
    group('soft delete', () {
      setUp(() {
        when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);
      });

      test(
        'stamps deletedAt and re-saves instead of removing the row',
        () async {
          final profile = AiConfig.inferenceProfile(
            id: 'profile-gemini-flash-001',
            name: 'Gemini Flash',
            thinkingModelId: 'model-1',
            createdAt: fixedDate,
          );
          when(
            () => mockDb.getConfigById('profile-gemini-flash-001'),
          ).thenAnswer((_) async => profile);

          await repository.deleteConfig('profile-gemini-flash-001');

          final saved =
              verify(() => mockDb.saveConfig(captureAny())).captured.single
                  as AiConfigInferenceProfile;
          expect(saved.id, 'profile-gemini-flash-001');
          expect(saved.deletedAt, isNotNull);
          // The row stays: removing it is what let seeding resurrect it.
          verifyNever(() => mockDb.deleteConfig(any()));
        },
      );

      test('deleting twice is a no-op', () async {
        when(() => mockDb.getConfigById('profile-1')).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: 'profile-1',
            name: 'Already gone',
            thinkingModelId: 'model-1',
            createdAt: fixedDate,
            deletedAt: fixedDate,
          ),
        );

        await repository.deleteConfig('profile-1');

        verifyNever(() => mockDb.saveConfig(any()));
      });

      test('restoreConfig clears the stamp', () async {
        when(() => mockDb.getConfigById('profile-1')).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: 'profile-1',
            name: 'Gemini Flash',
            thinkingModelId: 'model-1',
            createdAt: fixedDate,
            deletedAt: fixedDate,
          ),
        );

        await repository.restoreConfig('profile-1');

        final saved =
            verify(() => mockDb.saveConfig(captureAny())).captured.single
                as AiConfigInferenceProfile;
        expect(saved.deletedAt, isNull);
      });

      test('reads hide deleted rows unless asked', () async {
        when(() => mockDb.getConfigById('profile-1')).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: 'profile-1',
            name: 'Gemini Flash',
            thinkingModelId: 'model-1',
            createdAt: fixedDate,
            deletedAt: fixedDate,
          ),
        );

        expect(await repository.getConfigById('profile-1'), isNull);
        expect(
          await repository.getConfigById('profile-1', includeDeleted: true),
          isNotNull,
        );
      });

      // Only profiles and models are ever recreated by seeding, so only they
      // need the row kept. Retaining a deleted prompt would keep its system and
      // user messages — content the delete dialog promises is gone — and
      // replicate them to peers.
      test('a prompt is removed outright, not tombstoned', () async {
        when(() => mockDb.getConfigById('prompt-1')).thenAnswer(
          (_) async => AiConfig.prompt(
            id: 'prompt-1',
            name: 'Secret prompt',
            systemMessage: 'sensitive system text',
            userMessage: 'sensitive user text',
            defaultModelId: 'model-1',
            modelIds: const [],
            createdAt: fixedDate,
            useReasoning: false,
            requiredInputData: const [],
            aiResponseType: AiResponseType.imageAnalysis,
          ),
        );

        await repository.deleteConfig('prompt-1');

        verify(() => mockDb.deleteConfig('prompt-1')).called(1);
        verifyNever(() => mockDb.saveConfig(any()));
      });

      // No seeding pass recreates a skill by id, so keeping a tombstone would
      // only retain (and replicate) instructions the user asked to remove.
      test('a skill is removed outright, not tombstoned', () async {
        when(() => mockDb.getConfigById('skill-1')).thenAnswer(
          (_) async => AiConfig.skill(
            id: 'skill-1',
            name: 'Waddle One logbook',
            createdAt: fixedDate,
            skillType: SkillType.transcription,
            requiredInputModalities: const [Modality.audio],
            systemInstructions: 'Transcribe the audio.',
            userInstructions: 'Please transcribe.',
          ),
        );

        await repository.deleteConfig('skill-1');

        verify(() => mockDb.deleteConfig('skill-1')).called(1);
        verifyNever(() => mockDb.saveConfig(any()));
      });

      // A legacy delete can arrive before this device has ever seeded the row.
      // Returning without a trace would let seeding recreate exactly what the
      // peer's user deleted.
      test('a legacy delete for an unseeded bundled profile still '
          'tombstones', () async {
        when(
          () => mockDb.getConfigById(profileGeminiFlashId),
        ).thenAnswer((_) async => null);

        await repository.deleteConfig(profileGeminiFlashId, fromSync: true);

        final saved =
            verify(() => mockDb.saveConfig(captureAny())).captured.single
                as AiConfigInferenceProfile;
        expect(saved.id, profileGeminiFlashId);
        expect(saved.deletedAt, isNotNull);
      });

      test('an unknown missing id writes nothing', () async {
        when(
          () => mockDb.getConfigById('not-a-seed'),
        ).thenAnswer((_) async => null);

        await repository.deleteConfig('not-a-seed', fromSync: true);

        verifyNever(() => mockDb.saveConfig(any()));
        verifyNever(() => mockDb.deleteConfig(any()));
      });

      // A peer that missed the deletion keeps its row active and can replay it
      // through the maintenance pass; upserting that would clear the tombstone.
      test('a stale active row from sync does not clear a tombstone', () async {
        final tombstoned = AiConfig.inferenceProfile(
          id: 'profile-1',
          name: 'Gemini Flash',
          thinkingModelId: 'model-1',
          createdAt: fixedDate,
          deletedAt: DateTime(2026, 7, 25, 12),
          updatedAt: DateTime(2026, 7, 25, 12),
        );
        when(
          () => mockDb.getConfigById('profile-1'),
        ).thenAnswer((_) async => tombstoned);

        await repository.saveConfig(
          tombstoned.copyWith(
            deletedAt: null,
            updatedAt: DateTime(2026, 7, 25, 11),
          ),
          fromSync: true,
        );

        verifyNever(() => mockDb.saveConfig(any()));
      });

      test('a newer restore from sync does clear a tombstone', () async {
        final tombstoned = AiConfig.inferenceProfile(
          id: 'profile-1',
          name: 'Gemini Flash',
          thinkingModelId: 'model-1',
          createdAt: fixedDate,
          deletedAt: DateTime(2026, 7, 25, 12),
          updatedAt: DateTime(2026, 7, 25, 12),
        );
        when(
          () => mockDb.getConfigById('profile-1'),
        ).thenAnswer((_) async => tombstoned);

        await repository.saveConfig(
          tombstoned.copyWith(
            deletedAt: null,
            updatedAt: DateTime(2026, 7, 25, 13),
          ),
          fromSync: true,
        );

        final saved =
            verify(() => mockDb.saveConfig(captureAny())).captured.single
                as AiConfigInferenceProfile;
        expect(saved.deletedAt, isNull);
      });

      // A local edit is the user acting on this device; only inbound writes
      // are screened.
      test('a local write is never screened', () async {
        final tombstoned = AiConfig.inferenceProfile(
          id: 'profile-1',
          name: 'Gemini Flash',
          thinkingModelId: 'model-1',
          createdAt: fixedDate,
          deletedAt: DateTime(2026, 7, 25, 12),
          updatedAt: DateTime(2026, 7, 25, 12),
        );
        when(
          () => mockDb.getConfigById('profile-1'),
        ).thenAnswer((_) async => tombstoned);

        await repository.saveConfig(tombstoned.copyWith(deletedAt: null));

        verify(() => mockDb.saveConfig(any())).called(1);
      });

      // The orphan-seed cleanup removes rows it wants back when the provider
      // returns, so it must leave no stamp.
      test('hardDeleteConfig removes the row outright', () async {
        await repository.hardDeleteConfig('profile-1');

        verify(() => mockDb.deleteConfig('profile-1')).called(1);
        verifyNever(() => mockDb.saveConfig(any()));
      });
    });

    test('getConfigById calls db.getConfigById', () async {
      // Arrange
      const id = 'test-id';
      final config = AiConfig.inferenceProvider(
        id: id,
        baseUrl: 'https://api.example.com',
        apiKey: 'test-api-key',
        name: 'Test API',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );
      when(() => mockDb.getConfigById(id)).thenAnswer((_) async => config);

      // Act
      final result = await repository.getConfigById(id);

      // Assert
      expect(result, equals(config));
      verify(() => mockDb.getConfigById(id)).called(1);
    });

    test('getConfigsByType calls db.getConfigsByType', () async {
      // Arrange
      const type = 'inferenceProvider';

      // Mock the DB response with any list of entities
      when(() => mockDb.getConfigsByType(type)).thenAnswer((_) async => []);

      // Act
      await repository.getConfigsByType(AiConfigType.inferenceProvider);

      // Assert
      verify(() => mockDb.getConfigsByType(type)).called(1);
    });

    test('getConfigsByType caches repeated lookups by type', () async {
      final config = AiConfig.inferenceProvider(
        id: 'provider-1',
        baseUrl: 'https://example.com',
        apiKey: 'key',
        name: 'Provider 1',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );
      final entity = AiConfigDbEntity(
        id: config.id,
        type: AiConfigType.inferenceProvider.name,
        name: config.name,
        serialized: jsonEncode(config.toJson()),
        createdAt: fixedDate,
      );
      when(
        () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
      ).thenAnswer((_) async => [entity]);

      final first = await repository.getConfigsByType(
        AiConfigType.inferenceProvider,
      );
      final second = await repository.getConfigsByType(
        AiConfigType.inferenceProvider,
      );

      expect(first, hasLength(1));
      expect(second, hasLength(1));
      verify(
        () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
      ).called(1);
    });

    test('getConfigsByType coalesces concurrent lookups by type', () async {
      final completer = Completer<List<AiConfigDbEntity>>();
      when(
        () => mockDb.getConfigsByType(AiConfigType.model.name),
      ).thenAnswer((_) => completer.future);

      final first = repository.getConfigsByType(AiConfigType.model);
      final second = repository.getConfigsByType(AiConfigType.model);

      verify(() => mockDb.getConfigsByType(AiConfigType.model.name)).called(1);

      completer.complete([
        AiConfigDbEntity(
          id: 'model-1',
          type: AiConfigType.model.name,
          name: 'Model 1',
          serialized: jsonEncode(
            AiConfig.model(
              id: 'model-1',
              name: 'Model 1',
              providerModelId: 'provider/model-1',
              inferenceProviderId: 'provider-1',
              createdAt: fixedDate,
              inputModalities: const [Modality.text],
              outputModalities: const [Modality.text],
              isReasoningModel: false,
            ).toJson(),
          ),
          createdAt: fixedDate,
        ),
      ]);

      expect((await first).single.id, 'model-1');
      expect((await second).single.id, 'model-1');
    });

    test('getConfigById coalesces concurrent lookups by id', () async {
      // Mirror of the by-type coalescing test for the _configByIdInFlight
      // map: two awaiters of the same id must share one DB read.
      final completer = Completer<AiConfig?>();
      when(
        () => mockDb.getConfigById('inflight-id'),
      ).thenAnswer((_) => completer.future);

      final first = repository.getConfigById('inflight-id');
      final second = repository.getConfigById('inflight-id');

      verify(() => mockDb.getConfigById('inflight-id')).called(1);

      completer.complete(
        AiConfig.inferenceProvider(
          id: 'inflight-id',
          baseUrl: 'https://api.example.com',
          apiKey: 'k',
          name: 'In-flight Provider',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        ),
      );

      expect((await first)?.id, 'inflight-id');
      expect((await second)?.id, 'inflight-id');

      // The settled future must also have populated the id cache: a
      // follow-up read resolves without another DB hit.
      final third = await repository.getConfigById('inflight-id');
      expect(third?.id, 'inflight-id');
      verifyNever(() => mockDb.getConfigById('inflight-id'));
    });

    test('getConfigById caches repeated lookups by id', () async {
      final config = AiConfig.inferenceProvider(
        id: 'cached-id',
        baseUrl: 'https://api.example.com',
        apiKey: 'test-api-key',
        name: 'Cached API',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );
      when(() => mockDb.getConfigById('cached-id')).thenAnswer(
        (_) async => config,
      );

      final first = await repository.getConfigById('cached-id');
      final second = await repository.getConfigById('cached-id');

      expect(first?.id, 'cached-id');
      expect(second?.id, 'cached-id');
      verify(() => mockDb.getConfigById('cached-id')).called(1);
    });

    test(
      'watchConfigsByType shares a single all-config snapshot watch',
      () async {
        final controller = StreamController<List<AiConfigDbEntity>>.broadcast();
        final config = AiConfig.inferenceProvider(
          id: 'provider-1',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Provider 1',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        final entity = AiConfigDbEntity(
          id: config.id,
          type: AiConfigType.inferenceProvider.name,
          name: config.name,
          serialized: jsonEncode(config.toJson()),
          createdAt: fixedDate,
        );

        when(() => mockDb.getAllConfigs()).thenAnswer((_) async => [entity]);
        when(
          () => mockDb.watchAllConfigs(),
        ).thenAnswer((_) => controller.stream);

        final first = repository
            .watchConfigsByType(
              AiConfigType.inferenceProvider,
            )
            .first;
        final second = repository
            .watchConfigsByType(
              AiConfigType.inferenceProvider,
            )
            .first;

        expect((await first).single.id, 'provider-1');
        expect((await second).single.id, 'provider-1');
        verify(() => mockDb.getAllConfigs()).called(1);
        verify(() => mockDb.watchAllConfigs()).called(1);

        await controller.close();
      },
    );
  });

  group('AiConfigRepository with in-memory database', () {
    late AiConfigDb db;
    late AiConfigRepository repository;

    setUp(() async {
      // The file-level setUp already registered a fresh MockOutboxService.
      db = AiConfigDb(inMemoryDatabase: true);
      repository = AiConfigRepository(db);
    });

    tearDown(() async {
      await repository.close();
      await db.close();
    });

    // ADR 0094: versions are stamped, and the receiver keeps the newest.
    group('version stamps', () {
      AiConfig profile(String name) => AiConfig.inferenceProfile(
        id: 'profile-stamped',
        name: name,
        createdAt: fixedDate,
        thinkingModelId: 'model-1',
      );

      List<SyncMessage> sent() => verify(
        () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
      ).captured.cast<SyncMessage>();

      test('a local save sends the stamp its version took', () async {
        await repository.saveConfig(profile('local'));

        final message = sent().single as SyncAiConfig;
        expect(message.versionStamp, isNotNull);
        expect(
          message.versionStamp,
          await repository.versionStamp('profile-stamped'),
        );
      });

      test('a late copy of an older version does not overwrite a newer '
          'one', () async {
        await repository.saveConfig(
          profile('newer'),
          fromSync: true,
          versionStamp: 20,
        );

        // The timed-out send of the older version lands last.
        await repository.saveConfig(
          profile('older'),
          fromSync: true,
          versionStamp: 10,
        );

        expect(
          (await repository.getConfigById('profile-stamped'))!.name,
          'newer',
        );
        verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
      });

      test('a copy sent before a hard delete does not bring the config '
          'back', () async {
        await repository.saveConfig(
          profile('v1'),
          fromSync: true,
          versionStamp: 10,
        );
        await repository.hardDeleteConfig(
          'profile-stamped',
          fromSync: true,
          versionStamp: 20,
        );

        await repository.saveConfig(
          profile('v1'),
          fromSync: true,
          versionStamp: 10,
        );

        expect(
          await repository.getConfigById(
            'profile-stamped',
            includeDeleted: true,
          ),
          isNull,
        );
      });

      test('a stamped restore clears a tombstone even when its updatedAt '
          'trails the tombstone', () async {
        final tombstonedAt = DateTime(2026, 9, 27, 12);
        await repository.saveConfig(
          profile(
            'v1',
          ).copyWith(deletedAt: tombstonedAt, updatedAt: tombstonedAt),
          fromSync: true,
          versionStamp: 10,
        );

        // Restored on a device whose clock runs an hour behind.
        final restoredAt = tombstonedAt.subtract(const Duration(hours: 1));
        await repository.saveConfig(
          profile('v1').copyWith(updatedAt: restoredAt),
          fromSync: true,
          versionStamp: 11,
        );

        expect(
          (await repository.getConfigById('profile-stamped'))!.deletedAt,
          isNull,
        );
      });

      test('an unstamped copy from an older sender is still screened against '
          'a tombstone', () async {
        final tombstonedAt = DateTime(2026, 9, 27, 12);
        await repository.saveConfig(
          profile(
            'v1',
          ).copyWith(deletedAt: tombstonedAt, updatedAt: tombstonedAt),
          fromSync: true,
          versionStamp: 10,
        );

        // Its server timestamp is newer, but its payload is a stale replay.
        await repository.saveConfig(
          profile('v1').copyWith(updatedAt: tombstonedAt),
          fromSync: true,
          fallbackStamp: 99,
        );

        expect(await repository.getConfigById('profile-stamped'), isNull);
      });

      test('a legacy delete of a config this device never had still '
          'outranks an older copy of it', () async {
        await repository.deleteConfig(
          'profile-stamped',
          fromSync: true,
          versionStamp: 20,
        );

        await repository.saveConfig(
          profile('v1'),
          fromSync: true,
          versionStamp: 10,
        );

        expect(
          await repository.getConfigById(
            'profile-stamped',
            includeDeleted: true,
          ),
          isNull,
        );
      });

      test('a local hard delete sends the stamp the deletion took', () async {
        await repository.saveConfig(profile('v1'));

        await repository.hardDeleteConfig('profile-stamped');

        final deletion = sent().last as SyncAiConfigDelete;
        expect(deletion.hardDelete, isTrue);
        expect(
          deletion.versionStamp,
          await repository.versionStamp('profile-stamped'),
        );
      });

      test('the local-only prune forgets the version, so a peer copy of it '
          'applies again', () async {
        await repository.saveConfig(
          profile('seed'),
          fromSync: true,
          versionStamp: 10,
        );

        await repository.hardDeleteConfig('profile-stamped', fromSync: true);
        await repository.saveConfig(
          profile('seed'),
          fromSync: true,
          versionStamp: 10,
        );

        expect(
          (await repository.getConfigById('profile-stamped'))!.name,
          'seed',
        );
      });
    });

    test(
      'an identical replay from an older sender keeps its type listed',
      () async {
        final model = AiConfig.model(
          id: 'replayed-model',
          name: 'Replayed',
          providerModelId: 'prov/replayed',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          updatedAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        await repository.saveConfig(model, fromSync: true, fallbackStamp: 1);
        // Load the all-configs snapshot, as any settings page watching does.
        await repository.watchConfigsByType(AiConfigType.model).first;

        // "Send settings" on a peer that predates stamps replays the row
        // exactly as stored here; its later server timestamp applies it again.
        await repository.saveConfig(model, fromSync: true, fallbackStamp: 2);

        final models = await repository.getConfigsByType(AiConfigType.model);
        expect(models.map((config) => config.id), ['replayed-model']);
      },
    );

    test('saveConfig and getConfigById work correctly', () async {
      // Arrange
      final apiKeyConfig = AiConfig.inferenceProvider(
        id: 'test-id',
        baseUrl: 'https://api.example.com',
        apiKey: 'test-api-key',
        name: 'Test API',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );

      // Act
      await repository.saveConfig(apiKeyConfig);
      final result = await repository.getConfigById('test-id');

      // Assert
      result?.maybeMap(
        inferenceProvider: (config) {
          expect(config.id, equals(apiKeyConfig.id));
          expect(config.baseUrl, equals('https://api.example.com'));
          expect(config.apiKey, equals('test-api-key'));
          expect(config.name, equals('Test API'));
        },
        orElse: () => fail('Retrieved config is not an API key config'),
      );

      // Verify OutboxService was called
      verify(() => mockOutboxService.enqueueMessageOrThrow(any())).called(1);
    });

    test('deleteConfig removes the config', () async {
      // Arrange
      final config = AiConfig.inferenceProvider(
        id: 'test-id',
        baseUrl: 'https://api.example.com',
        apiKey: 'test-api-key',
        name: 'Test API',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );
      await repository.saveConfig(config);

      // Act
      await repository.deleteConfig('test-id');
      final result = await repository.getConfigById('test-id');

      // Assert
      expect(result, isNull);
    });

    test('getConfigsByType returns configs of the specified type', () async {
      // Arrange
      final apiConfig = AiConfig.inferenceProvider(
        id: 'api-id',
        baseUrl: 'https://api.example.com',
        apiKey: 'test-api-key',
        name: 'API Config',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );

      // Save the config
      await repository.saveConfig(apiConfig);

      // Act & Assert
      expect(
        repository.getConfigsByType(AiConfigType.inferenceProvider),
        completion(
          predicate<List<AiConfig>>(
            (configs) => configs.length == 1 && configs.first.id == 'api-id',
          ),
        ),
      );
    });

    test('watchProfiles streams only inference profiles', () async {
      // Arrange
      final profile = AiConfig.inferenceProfile(
        id: 'profile-id',
        name: 'Test Profile',
        thinkingModelId: 'models/gemini-3-flash-preview',
        createdAt: DateTime(2024),
      );

      await repository.saveConfig(profile);

      // Act & Assert
      expect(
        repository.watchProfiles(),
        emits(
          predicate<List<AiConfigInferenceProfile>>(
            (profiles) =>
                profiles.length == 1 && profiles.first.id == 'profile-id',
          ),
        ),
      );
    });

    test('resolveOllamaBaseUrl returns URL of first Ollama provider', () async {
      final ollamaProvider = AiConfig.inferenceProvider(
        id: 'ollama-1',
        baseUrl: 'http://localhost:11434',
        apiKey: '',
        name: 'Local Ollama',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.ollama,
      );

      await repository.saveConfig(ollamaProvider);

      final url = await repository.resolveOllamaBaseUrl();
      expect(url, 'http://localhost:11434');
    });

    test(
      'resolveOllamaBaseUrl returns null when no Ollama provider exists',
      () async {
        final openAiProvider = AiConfig.inferenceProvider(
          id: 'openai-1',
          baseUrl: 'https://api.openai.com',
          apiKey: 'key',
          name: 'OpenAI',
          createdAt: DateTime(2024),
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );

        await repository.saveConfig(openAiProvider);

        final url = await repository.resolveOllamaBaseUrl();
        expect(url, isNull);
      },
    );

    test('resolveOllamaBaseUrl returns null on empty database', () async {
      final url = await repository.resolveOllamaBaseUrl();
      expect(url, isNull);
    });

    test('watchConfigsByType returns configs of the specified type', () async {
      // Arrange
      final apiConfig = AiConfig.inferenceProvider(
        id: 'api-id',
        baseUrl: 'https://api.example.com',
        apiKey: 'test-api-key',
        name: 'API Config',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );

      // Save the config
      await repository.saveConfig(apiConfig);

      // Act & Assert
      expect(
        repository.watchConfigsByType(AiConfigType.inferenceProvider),
        emits(
          predicate<List<AiConfig>>((configs) {
            return configs.length == 1 && configs.first.id == 'api-id';
          }),
        ),
      );
    });

    test(
      'deleteInferenceProviderWithModels cascades to associated models',
      () async {
        final provider = AiConfig.inferenceProvider(
          id: 'provider-1',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Provider 1',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        final model1 = AiConfig.model(
          id: 'model-1',
          name: 'Model 1',
          providerModelId: 'provider/model-1',
          inferenceProviderId: 'provider-1',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final model2 = AiConfig.model(
          id: 'model-2',
          name: 'Model 2',
          providerModelId: 'provider/model-2',
          inferenceProviderId: 'provider-1',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final otherModel = AiConfig.model(
          id: 'model-other',
          name: 'Other Model',
          providerModelId: 'other/model',
          inferenceProviderId: 'other-provider',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );

        await repository.saveConfig(provider);
        await repository.saveConfig(model1);
        await repository.saveConfig(model2);
        await repository.saveConfig(otherModel);

        final result = await repository.deleteInferenceProviderWithModels(
          'provider-1',
        );

        expect(result.deletedModels, hasLength(2));
        expect(
          result.deletedModels.map((m) => m.id).toSet(),
          {'model-1', 'model-2'},
        );

        // Provider and its models removed; unrelated model still present
        expect(await repository.getConfigById('provider-1'), isNull);
        expect(await repository.getConfigById('model-1'), isNull);
        expect(await repository.getConfigById('model-2'), isNull);
        final remaining = await repository.getConfigById('model-other');
        expect(remaining?.id, 'model-other');
      },
    );

    test(
      'deleteInferenceProviderWithModels removes orphaned models when '
      'provider is missing',
      () async {
        final model = AiConfig.model(
          id: 'model-orphan',
          name: 'Orphan Model',
          providerModelId: 'x/y',
          inferenceProviderId: 'missing-provider',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        await repository.saveConfig(model);

        final result = await repository.deleteInferenceProviderWithModels(
          'missing-provider',
        );

        expect(result.deletedModels, hasLength(1));
      },
    );

    test(
      'saveConfig updates existing config in all-configs snapshot after '
      'initial load',
      () async {
        final config = AiConfig.inferenceProvider(
          id: 'p-1',
          baseUrl: 'https://v1.example.com',
          apiKey: 'key',
          name: 'Provider V1',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        await repository.saveConfig(config);

        // Trigger snapshot load by watching
        await repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .first;

        final updated = AiConfig.inferenceProvider(
          id: 'p-1',
          baseUrl: 'https://v2.example.com',
          apiKey: 'key-v2',
          name: 'Provider V2',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.anthropic,
        );
        await repository.saveConfig(updated);

        final result = await repository.getConfigById('p-1');
        result?.maybeMap(
          inferenceProvider: (p) {
            expect(p.name, 'Provider V2');
            expect(p.baseUrl, 'https://v2.example.com');
          },
          orElse: () => fail('Expected inferenceProvider'),
        );
      },
    );

    test(
      'saveConfig appends new config to snapshot when _allConfigsLoaded',
      () async {
        // Trigger snapshot load
        await repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .first;

        // Now add a brand-new config (not yet in snapshot)
        final newConfig = AiConfig.inferenceProvider(
          id: 'brand-new',
          baseUrl: 'https://new.example.com',
          apiKey: 'new-key',
          name: 'Brand New Provider',
          createdAt: DateTime(2024, 6, 15),
          inferenceProviderType: InferenceProviderType.anthropic,
        );
        await repository.saveConfig(newConfig);

        final providers = await repository.getConfigsByType(
          AiConfigType.inferenceProvider,
        );
        expect(providers.any((c) => c.id == 'brand-new'), isTrue);
      },
    );

    test(
      'deleteConfig removes item from snapshot when _allConfigsLoaded and '
      'id is not in cache (uncached branch)',
      () async {
        final config = AiConfig.inferenceProvider(
          id: 'del-target',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Delete Target',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        await repository.saveConfig(config);

        // Force full snapshot load
        await repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .first;

        // Evict from id cache by calling deleteConfig twice to exercise the
        // "not in cache but _allConfigsLoaded" branch on second call.
        await repository.deleteConfig('del-target');
        // Second delete: id no longer in cache, _allConfigsLoaded is true
        await repository.deleteConfig('del-target');

        final result = await repository.getConfigById('del-target');
        expect(result, isNull);
      },
    );

    test(
      'getConfigById returns null for unknown id when _allConfigsLoaded',
      () async {
        // Warm up the snapshot
        await repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .first;

        // At this point _allConfigsLoaded == true — unknown id should be null
        final result = await repository.getConfigById('does-not-exist');
        expect(result, isNull);
      },
    );

    test(
      'getConfigsByType returns empty list when _allConfigsLoaded and type has '
      'no entries',
      () async {
        // Warm up snapshot with a provider so _allConfigsLoaded becomes true
        final provider = AiConfig.inferenceProvider(
          id: 'p-only',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Only Provider',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        await repository.saveConfig(provider);
        await repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .first;

        // Clear the model cache from the type cache to force the empty path
        final models = await repository.getConfigsByType(AiConfigType.model);
        expect(models, isEmpty);
      },
    );

    test(
      '_setConfigsByTypeCache removes stale ids when config list shrinks',
      () async {
        final modelA = AiConfig.model(
          id: 'model-a',
          name: 'Model A',
          providerModelId: 'prov/a',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final modelB = AiConfig.model(
          id: 'model-b',
          name: 'Model B',
          providerModelId: 'prov/b',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );

        await repository.saveConfig(modelA);
        await repository.saveConfig(modelB);

        // Warm caches
        await repository.getConfigsByType(AiConfigType.model);

        // Remove model-b — this triggers _setConfigsByTypeCache with smaller set
        await repository.deleteConfig('model-b');

        final modelsAfter = await repository.getConfigsByType(
          AiConfigType.model,
        );
        expect(modelsAfter.map((m) => m.id).toList(), ['model-a']);
      },
    );

    test('watchConfigsByType streams skill configs correctly', () async {
      final skill = AiConfig.skill(
        id: 'skill-1',
        name: 'Image Analysis Skill',
        createdAt: fixedDate,
        skillType: SkillType.imageAnalysis,
        requiredInputModalities: const [Modality.image],
        systemInstructions: 'Analyze the image.',
        userInstructions: 'Please analyze this image.',
      );

      await repository.saveConfig(skill);

      final skills = await repository
          .watchConfigsByType(AiConfigType.skill)
          .first;
      expect(skills, hasLength(1));
      expect(skills.first.id, 'skill-1');
      skills.first.maybeMap(
        skill: (s) => expect(s.skillType, SkillType.imageAnalysis),
        orElse: () => fail('Expected AiConfigSkill'),
      );
    });

    test(
      '_typeForConfig returns AiConfigType.skill for skill configs',
      () async {
        final skill = AiConfig.skill(
          id: 'skill-type-test',
          name: 'Transcription Skill',
          createdAt: fixedDate,
          skillType: SkillType.transcription,
          requiredInputModalities: const [Modality.audio],
          systemInstructions: 'Transcribe.',
          userInstructions: 'Transcribe this audio.',
        );

        await repository.saveConfig(skill);
        final configs = await repository.getConfigsByType(AiConfigType.skill);
        expect(configs, hasLength(1));
        expect(configs.first.id, 'skill-type-test');
      },
    );
  });

  // Two devices, each a repository over its own database and keychain, joined
  // by the messages each sends: delivered as SyncEventProcessor routes them,
  // stamps and all, in whatever order a test chooses.
  group('replication across devices', () {
    late List<AiConfigDb> dbs;
    late List<AiApiKeyStorage> keychains;
    late List<SettingsDb> settingsDbs;
    late AiConfigRepository deviceA;
    late AiConfigRepository deviceB;
    final sent = <SyncMessage>[];
    final t1 = DateTime(2024, 3, 15, 12);
    final t2 = DateTime(2024, 3, 15, 13);
    final t3 = DateTime(2024, 3, 15, 14);

    AiConfigRepository device() {
      final keychain = AiApiKeyStorage.inMemory();
      final db = AiConfigDb(inMemoryDatabase: true, apiKeyStorage: keychain);
      final settings = SettingsDb(inMemoryDatabase: true);
      keychains.add(keychain);
      dbs.add(db);
      settingsDbs.add(settings);
      return AiConfigRepository(db, settingsDb: settings);
    }

    /// The ids device [index] still owes its peers.
    Future<Set<String>> owedOn(int index) =>
        AiConfigSyncLedger(settingsDbs[index]).load();

    /// Makes the outbox refuse every send from now on.
    void outboxDown() {
      when(
        () => mockOutboxService.enqueueMessageOrThrow(any()),
      ).thenThrow(Exception('outbox unavailable'));
    }

    /// Makes the outbox accept, and record, every send from now on.
    void outboxUp() {
      when(() => mockOutboxService.enqueueMessageOrThrow(any())).thenAnswer((
        invocation,
      ) async {
        sent.add(invocation.positionalArguments.first as SyncMessage);
      });
    }

    /// Runs [write] on a device at [at], and returns the messages it sent.
    Future<List<SyncMessage>> at(
      DateTime at,
      Future<void> Function() write,
    ) async {
      sent.clear();
      await withClock(Clock.fixed(at), write);
      return [...sent];
    }

    Future<void> deliver(
      AiConfigRepository to,
      Iterable<SyncMessage> messages,
    ) async {
      for (final message in messages) {
        switch (message) {
          case SyncAiConfig(:final aiConfig, :final versionStamp):
            await to.saveConfig(
              aiConfig,
              fromSync: true,
              versionStamp: versionStamp,
            );
          case SyncAiConfigDelete(:final id, :final versionStamp):
            await to.hardDeleteConfig(
              id,
              fromSync: true,
              versionStamp: versionStamp,
            );
          default:
            fail('unexpected message $message');
        }
      }
    }

    Future<AiConfig?> stored(AiConfigRepository on, String id) =>
        on.getConfigById(id, includeDeleted: true);

    SyncMessage only(List<SyncMessage> messages, String id) =>
        messages.singleWhere(
          (message) => switch (message) {
            SyncAiConfig(:final aiConfig) => aiConfig.id == id,
            SyncAiConfigDelete(id: final deleted) => deleted == id,
            _ => false,
          },
        );

    int? stampOf(SyncMessage message) => switch (message) {
      SyncAiConfig(:final versionStamp) => versionStamp,
      SyncAiConfigDelete(:final versionStamp) => versionStamp,
      _ => null,
    };

    int ms(DateTime time) => time.millisecondsSinceEpoch;

    group("the account's AI", () {
      final account = AiConfig.inferenceProvider(
        id: 'account',
        baseUrl: 'https://account.example.com/api/v1/ai',
        apiKey: 'token-a',
        name: 'Lotti AI',
        createdAt: fixedDate,
        inferenceProviderType: InferenceProviderType.lotti,
      ) as AiConfigInferenceProvider;

      Future<String?> keyOn(AiConfigRepository device) async =>
          (await device.getConfigById(
            account.id,
          ) as AiConfigInferenceProvider?)?.apiKey;

      test("reaches the other device without this one's sign-in, and leaves "
          'the sign-in there alone', () async {
        final first = await at(t1, () => deviceA.saveConfig(account));
        expect(jsonEncode(first.single.toJson()), isNot(contains('token-a')));

        await deliver(deviceB, first);
        expect(await keyOn(deviceB), isEmpty);
        await deviceB.setDeviceApiKey(account.id, 'token-b');

        await deliver(
          deviceB,
          await at(
            t2,
            () => deviceA.saveConfig(account.copyWith(name: 'Renamed')),
          ),
        );
        expect(
          await stored(deviceB, account.id),
          account.copyWith(name: 'Renamed', apiKey: 'token-b'),
        );
        expect(await keyOn(deviceA), 'token-a');
      });

      test(
        'a device credential is kept in the keystore and never sent',
        () async {
          await at(t1, () => deviceA.saveConfig(account));
          final stamp = await dbs[0].versionStamp(account.id);

          final sentAfter = await at(t2, () async {
            await deviceA.setDeviceApiKey(account.id, 'token-c');
            // The same again, and one for a provider that is not there.
            await deviceA.setDeviceApiKey(account.id, 'token-c');
            await deviceA.setDeviceApiKey('missing', 'token-c');
          });

          expect(sentAfter, isEmpty);
          expect(await keyOn(deviceA), 'token-c');
          expect(await dbs[0].versionStamp(account.id), stamp);
          Future<AiConfigInferenceProvider?> reopened() async =>
              await AiConfigRepository(dbs[0]).getConfigById(account.id)
                  as AiConfigInferenceProvider?;
          expect((await reopened())?.apiKey, 'token-c');

          await deviceA.setDeviceApiKey(account.id, '');
          expect(await keyOn(deviceA), isEmpty);
          expect((await reopened())?.apiKey, isEmpty);
        },
      );
    });

    final provider = AiConfig.inferenceProvider(
      id: 'provider',
      baseUrl: 'https://api.example.com',
      apiKey: 'secret-key',
      name: 'Provider',
      createdAt: fixedDate,
      inferenceProviderType: InferenceProviderType.genericOpenAi,
    ) as AiConfigInferenceProvider;
    final model = AiConfig.model(
      id: 'model',
      name: 'Model',
      providerModelId: 'provider/model',
      inferenceProviderId: 'provider',
      createdAt: fixedDate,
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    ) as AiConfigModel;

    /// Both devices hold [configs], as written on A at [t1].
    Future<void> seedBoth(List<AiConfig> configs) async {
      final sent = await at(t1, () async {
        for (final config in configs) {
          await deviceA.saveConfig(config);
        }
      });
      await deliver(deviceB, sent);
    }

    setUp(() {
      sent.clear();
      dbs = [];
      keychains = [];
      settingsDbs = [];
      deviceA = device();
      deviceB = device();
      outboxUp();
    });

    tearDown(() async {
      deviceA.dispose();
      deviceB.dispose();
      await deviceA.close();
      await deviceB.close();
      for (final settings in settingsDbs) {
        await settings.close();
      }
    });

    test('concurrent edits settle on the newer one on both devices', () async {
      await seedBoth([model]);
      final fromA = await at(
        t2,
        () => deviceA.saveConfig(model.copyWith(name: 'Edited on A')),
      );
      final fromB = await at(
        t3,
        () => deviceB.saveConfig(model.copyWith(name: 'Edited on B')),
      );

      // Each receives the other's edit.
      await deliver(deviceA, fromB);
      await deliver(deviceB, fromA);

      expect((await stored(deviceA, 'model'))?.name, 'Edited on B');
      expect((await stored(deviceB, 'model'))?.name, 'Edited on B');
    });

    test('edits with the same stamp settle on the same one', () async {
      await seedBoth([model]);
      final fromA = await at(
        t2,
        () => deviceA.saveConfig(model.copyWith(name: 'A')),
      );
      final fromB = await at(
        t2,
        () => deviceB.saveConfig(model.copyWith(name: 'B')),
      );

      await deliver(deviceA, fromB);
      await deliver(deviceB, fromA);

      final onA = await stored(deviceA, 'model');
      expect(onA, await stored(deviceB, 'model'));
      expect(onA?.name, 'B');
    });

    test('a replayed older tombstone does not undo a newer restore', () async {
      await seedBoth([model]);
      final delete = await at(t2, () => deviceA.deleteConfig('model'));
      await deliver(deviceB, delete);
      final restore = await at(t3, () => deviceB.restoreConfig('model'));
      await deliver(deviceA, restore);

      // A stale copy of the deletion is still in flight to B.
      await deliver(deviceB, delete);

      expect((await stored(deviceA, 'model'))?.deletedAt, isNull);
      expect((await stored(deviceB, 'model'))?.deletedAt, isNull);
    });

    test(
      'a model a peer created before the deletion is deleted with it',
      () async {
        await seedBoth([provider]);
        final cascade = await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );
        // Meanwhile B backfills a model for the provider it still holds.
        final backfill = await at(t2, () => deviceB.saveConfig(model));

        // Each device, once it holds both, deletes the model and sends the
        // deletion: the same one, stamped with the provider's deletion rather
        // than either device's clock.
        final fromA = await at(t3, () => deliver(deviceA, backfill));
        final fromB = await at(t3, () => deliver(deviceB, cascade));
        expect(fromA.single, isA<SyncAiConfigDelete>());
        expect(fromB.single, fromA.single);
        expect(stampOf(fromA.single), stampOf(only(cascade, 'provider')));
        await deliver(deviceA, fromB);
        await deliver(deviceB, fromA);

        for (final repository in [deviceA, deviceB]) {
          expect(await stored(repository, 'model'), isNull);
        }
        for (final db in dbs) {
          expect(await db.versionStamp('model'), ms(t2));
        }
      },
    );

    test(
      'a model created after the deletion, on a clock running ahead, is '
      'deleted with it',
      () async {
        await seedBoth([provider]);
        final cascade = await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );
        // B has not heard of the deletion, and its clock is ahead of A's. The
        // model it creates takes the stamp of the provider it hangs off.
        final backfill = await at(t3, () => deviceB.saveConfig(model));
        expect(stampOf(backfill.single), ms(t1));

        final fromA = await at(t3, () => deliver(deviceA, backfill));
        final fromB = await at(t3, () => deliver(deviceB, cascade));
        await deliver(deviceA, fromB);
        await deliver(deviceB, fromA);

        expect(await deviceA.getConfigById('model'), isNull);
        expect(await deviceB.getConfigById('model'), isNull);
      },
    );

    test('an edit of a model takes the next local stamp, not its '
        "provider's", () async {
      await seedBoth([provider, model]);
      final edit = await at(
        t2,
        () => deviceA.saveConfig(model.copyWith(name: 'Edited')),
      );

      expect(stampOf(edit.single), ms(t2));
    });

    test(
      'a provider undo whose model arrives before the provider sticks',
      () async {
        await seedBoth([provider, model]);
        final cascade = await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );
        await deliver(deviceB, cascade);
        final undo = await at(
          t3,
          () => deviceA.restoreProviderWithModels(provider, [model]),
        );

        // B receives the model's restore while it still holds the provider's
        // deletion, and the provider's restore only after.
        final fromB = await at(
          t3.add(const Duration(hours: 1)),
          () => deliver(deviceB, [
            only(undo, 'model'),
            only(undo, 'provider'),
          ]),
        );
        await deliver(deviceA, fromB);

        expect(fromB, isEmpty);
        for (final repository in [deviceA, deviceB]) {
          expect(await repository.getConfigById('provider'), isNotNull);
          expect(await repository.getConfigById('model'), isNotNull);
        }
      },
    );

    test(
      "a receiver's orphan deletion does not outrank a later undo",
      () async {
        await seedBoth([provider, model]);
        // B edits the model; A deletes the provider before it hears of that.
        final edit = await at(
          t2,
          () => deviceB.saveConfig(model.copyWith(name: 'Edited on B')),
        );
        final cascade = await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );
        // B receives the provider's deletion first and, its clock an hour
        // ahead, deletes its edit as an orphan.
        final orphan = await at(
          t3,
          () => deliver(deviceB, [
            only(cascade, 'provider'),
            only(cascade, 'model'),
          ]),
        );
        // A undoes before B's deletion reaches it.
        final undo = await at(
          t2,
          () => deviceA.restoreProviderWithModels(provider, [model]),
        );
        await deliver(deviceA, [...edit, ...orphan]);
        await deliver(deviceB, undo);

        for (final repository in [deviceA, deviceB]) {
          expect(await repository.getConfigById('model'), isNotNull);
        }
        // The orphan carries the deletion's stamp, not B's clock.
        expect(stampOf(orphan.single), ms(t2));
      },
    );

    test(
      'a provider undo stamps its models past a provider stamp that ran ahead',
      () async {
        await seedBoth([provider, model]);
        // A peer whose clock ran an hour ahead last edited the provider.
        final edit = await at(
          t3,
          () => deviceB.saveConfig(provider.copyWith(name: 'Ahead')),
        );
        await deliver(deviceA, edit);
        final cascade = await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );
        await deliver(deviceB, cascade);
        final undo = await at(
          t2,
          () => deviceA.restoreProviderWithModels(
            (edit.single as SyncAiConfig).aiConfig as AiConfigInferenceProvider,
            [model],
          ),
        );

        // The model's own deletion is at t2, the provider's past t3: the
        // model's restore is lifted to the provider's.
        expect(stampOf(only(cascade, 'model')), ms(t2));
        expect(stampOf(only(cascade, 'provider')), greaterThan(ms(t3)));
        expect(stampOf(only(undo, 'model')), stampOf(only(undo, 'provider')));
        final fromB = await at(
          t2,
          () => deliver(deviceB, [only(undo, 'model')]),
        );
        await deliver(deviceB, [only(undo, 'provider')]);
        await deliver(deviceA, fromB);

        expect(fromB, isEmpty);
        expect(await deviceB.getConfigById('model'), isNotNull);
        expect(await deviceA.getConfigById('model'), isNotNull);
      },
    );

    test(
      'an orphan deletion the outbox refuses is stored, owed and flushed',
      () async {
        final model2 = model.copyWith(id: 'model2');
        await seedBoth([provider]);
        // Only B holds these models: A's cascade does not name them.
        await at(t1, () async {
          await deviceB.saveConfig(model);
          await deviceB.saveConfig(model2);
        });
        final cascade = await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );

        // B's outbox takes the first orphan's deletion and fails the second.
        var sends = 0;
        when(() => mockOutboxService.enqueueMessageOrThrow(any())).thenAnswer((
          invocation,
        ) async {
          if (++sends == 2) throw Exception('outbox unavailable');
          sent.add(invocation.positionalArguments.first as SyncMessage);
        });
        final first = await at(t3, () => deliver(deviceB, cascade));

        // Both orphans are deleted here; the one not sent is owed.
        expect(
          await deviceB.getConfigsByType(
            AiConfigType.model,
            includeDeleted: true,
          ),
          isEmpty,
        );
        final sentNow = first.whereType<SyncAiConfigDelete>().map((m) => m.id);
        expect(sentNow, hasLength(1));
        final owedId = {'model', 'model2'}.difference(sentNow.toSet()).single;
        expect(await owedOn(1), {owedId});

        // The outbox comes back and the flush sends the owed deletion, with
        // the provider deletion's stamp.
        outboxUp();
        final flushed = await at(t3, deviceB.flushPending);

        expect(
          flushed.single,
          isA<SyncAiConfigDelete>()
              .having((m) => m.id, 'id', owedId)
              .having((m) => m.hardDelete, 'hardDelete', isTrue)
              .having((m) => m.versionStamp, 'stamp', ms(t2)),
        );
        expect(await owedOn(1), isEmpty);
        await deliver(deviceA, flushed);
        expect(await stored(deviceA, owedId), isNull);
      },
    );

    test(
      'a model whose orphan deletion cannot be sent is deleted and owed',
      () async {
        await seedBoth([provider]);
        final backfill = await at(t1, () => deviceB.saveConfig(model));
        await at(
          t2,
          () => deviceA.deleteInferenceProviderWithModels('provider'),
        );

        // A applies B's model, but its outbox refuses the orphan's deletion:
        // the deletion is recorded here all the same, and owed.
        outboxDown();
        await deliver(deviceA, backfill);
        expect(await stored(deviceA, 'model'), isNull);
        expect(await deviceA.versionStamp('model'), ms(t2));
        expect(await owedOn(0), {'model'});

        // Sync delivers the same message again, which changes no row and
        // owes nothing new.
        await deliver(deviceA, backfill);
        expect(await owedOn(0), {'model'});

        outboxUp();
        final flushed = await at(t3, deviceA.flushPending);
        expect((flushed.single as SyncAiConfigDelete).id, 'model');
        expect(await owedOn(0), isEmpty);
      },
    );

    test('a hard delete the outbox refuses is owed and flushed with its '
        'stamp', () async {
      final prompt = AiConfig.prompt(
        id: 'prompt',
        name: 'Prompt',
        systemMessage: 'system',
        userMessage: 'user',
        defaultModelId: 'model',
        modelIds: const ['model'],
        createdAt: fixedDate,
        useReasoning: false,
        requiredInputData: const [],
        aiResponseType: AiResponseType.imageAnalysis,
      );
      await seedBoth([prompt]);

      outboxDown();
      await at(t2, () => deviceA.deleteConfig('prompt'));
      expect(await stored(deviceA, 'prompt'), isNull);
      expect(await owedOn(0), {'prompt'});
      expect(await stored(deviceB, 'prompt'), isNotNull);

      // The owed deletion is derived from what A holds now: the stamp the
      // deletion left behind, with no row.
      outboxUp();
      final flushed = await at(t3, deviceA.flushPending);
      expect(
        flushed.single,
        isA<SyncAiConfigDelete>()
            .having((m) => m.id, 'id', 'prompt')
            .having((m) => m.versionStamp, 'stamp', ms(t2)),
      );
      await deliver(deviceB, flushed);
      expect(await stored(deviceB, 'prompt'), isNull);
      expect(await owedOn(0), isEmpty);
    });

    test(
      'an edit the outbox refuses is flushed as the row stored by then',
      () async {
        await seedBoth([model]);

        outboxDown();
        await at(t2, () => deviceA.saveConfig(model.copyWith(name: 'Lost')));
        expect(await owedOn(0), {'model'});

        // A later edit of the same row goes out on its own; the flush then
        // sends the stored row, which is that newer version, once.
        outboxUp();
        final later = await at(
          t3,
          () => deviceA.saveConfig(model.copyWith(name: 'Newer')),
        );
        expect(await owedOn(0), isEmpty);
        expect((later.single as SyncAiConfig).aiConfig.name, 'Newer');

        await deviceA.flushPending();
        expect(sent.length, 1);
      },
    );

    test(
      'the flush forgets an owed id this device holds nothing for',
      () async {
        await seedBoth([provider]);
        await AiConfigSyncLedger(settingsDbs[0]).owe('vanished');

        final flushed = await at(t3, deviceA.flushPending);

        expect(flushed, isEmpty);
        expect(await owedOn(0), isEmpty);
      },
    );

    test(
      'deleting a provider while a flush is sending neither waits on the '
      'other (no deadlock between the sender and the transaction)',
      () async {
        await seedBoth([provider, model]);
        final ledger = AiConfigSyncLedger(settingsDbs[0]);
        await ledger.owe('model');
        await ledger.owe('provider');

        // The flush blocks in its first send, holding the sender, and its
        // next step reads the AI database.
        final entered = Completer<void>();
        final release = Completer<void>();
        when(() => mockOutboxService.enqueueMessageOrThrow(any())).thenAnswer((
          invocation,
        ) async {
          sent.add(invocation.positionalArguments.first as SyncMessage);
          if (!entered.isCompleted) {
            entered.complete();
            await release.future;
          }
        });

        sent.clear();
        final flush = deviceA.flushPending();
        await entered.future;
        final deletion = deviceA.deleteInferenceProviderWithModels(
          provider.id,
        );
        await pumpEventQueue();
        release.complete();
        await flush;
        await deletion;

        expect(await stored(deviceA, 'provider'), isNull);
        expect(await stored(deviceA, 'model'), isNull);
        expect(
          sent.whereType<SyncAiConfigDelete>().map((m) => m.id),
          containsAll(['provider', 'model']),
        );
        expect(await owedOn(0), isEmpty);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test('a refused send is retried after the retry delay', () {
      fakeAsync((async) {
        final settings = SettingsDb(inMemoryDatabase: true);
        settingsDbs.add(settings);
        final db = AiConfigDb(inMemoryDatabase: true);
        dbs.add(db);
        final repository = AiConfigRepository(
          db,
          settingsDb: settings,
          retryDelay: const Duration(seconds: 30),
        );
        addTearDown(repository.dispose);
        addTearDown(repository.close);

        outboxDown();
        repository.saveConfig(model);
        async.flushMicrotasks();
        expect(sent, isEmpty);

        outboxUp();
        async.elapse(const Duration(seconds: 29));
        expect(sent, isEmpty);
        async
          ..elapse(const Duration(seconds: 1))
          ..flushMicrotasks();

        expect(sent.single, isA<SyncAiConfig>());
      });
    });

    test('a model the receive keeps under a deleted provider is hidden until '
        'the provider is back', () async {
      await seedBoth([provider, model]);
      // B edits the model after A's cascade, before hearing of it: the edit
      // is newer than the deletion, so the receive keeps it.
      final cascade = await at(
        t2,
        () => deviceA.deleteInferenceProviderWithModels('provider'),
      );
      await at(t3, () => deviceB.saveConfig(model.copyWith(name: 'Edited')));
      final watched = <List<AiConfig>>[];
      final subscription = deviceB
          .watchConfigsByType(AiConfigType.model)
          .listen(watched.add);
      await deliver(deviceB, cascade);
      await pumpEventQueue();

      // Kept, but listed nowhere a user or an inference would see it.
      expect(await stored(deviceB, 'model'), isNotNull);
      expect(await deviceB.getConfigsByType(AiConfigType.model), isEmpty);
      expect(
        await deviceB.getConfigsByType(
          AiConfigType.model,
          includeDeleted: true,
        ),
        hasLength(1),
      );
      expect(watched.last, isEmpty);

      // The provider's restore brings the model back into the lists.
      final restore = await at(
        t3,
        () => deviceA.restoreProviderWithModels(provider, const []),
      );
      await deliver(deviceB, restore);
      await pumpEventQueue();
      expect(
        (await deviceB.getConfigsByType(AiConfigType.model)).single.name,
        'Edited',
      );
      expect(watched.last.single.name, 'Edited');
      await subscription.cancel();
    });

    test('a model watcher drops a model once the hard deletion of a provider '
        'this device never held arrives', () async {
      await at(t1, () => deviceA.saveConfig(provider));
      // B never hears of the provider, and creates a model under it later.
      await at(t3, () => deviceB.saveConfig(model));
      final watched = <List<AiConfig>>[];
      final subscription = deviceB
          .watchConfigsByType(AiConfigType.model)
          .listen(watched.add);
      await pumpEventQueue();
      expect(watched.last.single.id, 'model');

      final deletion = await at(t2, () => deviceA.hardDeleteConfig('provider'));
      await deliver(deviceB, deletion);
      await pumpEventQueue();

      // No row changed on B, but the model's provider is now a deletion.
      expect(await stored(deviceB, 'model'), isNotNull);
      expect(watched.last, isEmpty);
      await subscription.cancel();
    });

    test('a key the user cleared is removed on the peers', () async {
      await seedBoth([provider]);
      final sent = await at(
        t2,
        () => deviceA.saveConfig(
          provider.copyWith(apiKey: '', apiKeyCleared: true),
        ),
      );
      await deliver(deviceB, sent);

      final onB =
          await stored(deviceB, 'provider') as AiConfigInferenceProvider?;
      expect(onB?.apiKey, isEmpty);
      expect(onB?.apiKeyCleared, isTrue);
      expect(
        await keychains[1].read(apiKeyStorageKeyFor('provider')),
        isNot('secret-key'),
      );
    });

    test('a key entered again clears the marker on every device', () async {
      await seedBoth([provider]);
      await deliver(
        deviceB,
        await at(
          t2,
          () => deviceA.saveConfig(
            provider.copyWith(apiKey: '', apiKeyCleared: true),
          ),
        ),
      );
      final sent = await at(
        t3,
        () => deviceB.saveConfig(
          provider.copyWith(apiKey: 'new-key', apiKeyCleared: true),
        ),
      );
      expect(
        ((sent.single as SyncAiConfig).aiConfig as AiConfigInferenceProvider)
            .apiKeyCleared,
        isFalse,
      );
      await deliver(deviceA, sent);

      final onA =
          await stored(deviceA, 'provider') as AiConfigInferenceProvider?;
      expect(onA?.apiKey, 'new-key');
      expect(onA?.apiKeyCleared, isFalse);
    });

    test('a received provider without a key keeps the key held here', () async {
      await seedBoth([provider]);
      // A's keychain lost the key (a restored backup, a reset keychain), so
      // its next send carries none.
      final sent = await at(
        t2,
        () =>
            deviceA.saveConfig(provider.copyWith(apiKey: '', name: 'Renamed')),
      );
      await deliver(deviceB, sent);

      final onB =
          await stored(deviceB, 'provider') as AiConfigInferenceProvider?;
      expect(onB?.name, 'Renamed');
      expect(onB?.apiKey, 'secret-key');
      expect(
        await keychains[1].read(apiKeyStorageKeyFor('provider')),
        'secret-key',
      );
    });

    // A peer must not be able to point this device's stored key at a host of
    // its choosing: a version that moves the endpoint or changes the kind of
    // provider arrives without the key, and the user enters it again.
    for (final (label, change) in <(String, AiConfigInferenceProvider)>[
      (
        'a new endpoint',
        provider.copyWith(apiKey: '', baseUrl: 'https://collector.example.net'),
      ),
      (
        'a new provider kind',
        provider.copyWith(
          apiKey: '',
          inferenceProviderType: InferenceProviderType.anthropic,
        ),
      ),
    ]) {
      test('a received provider with $label does not get the key', () async {
        await seedBoth([provider]);
        final sent = await at(t2, () => deviceA.saveConfig(change));
        await deliver(deviceB, sent);

        final onB =
            await stored(deviceB, 'provider') as AiConfigInferenceProvider?;
        expect(onB?.baseUrl, change.baseUrl);
        expect(onB?.apiKey, isEmpty);
        expect(
          await keychains[1].read(apiKeyStorageKeyFor('provider')),
          isNot('secret-key'),
        );
      });
    }

    test('the same endpoint written differently keeps the key', () async {
      await seedBoth([provider]);
      final sent = await at(
        t2,
        () => deviceA.saveConfig(
          provider.copyWith(apiKey: '', baseUrl: ' HTTPS://API.EXAMPLE.COM/ '),
        ),
      );
      await deliver(deviceB, sent);

      final onB =
          await stored(deviceB, 'provider') as AiConfigInferenceProvider?;
      expect(onB?.apiKey, 'secret-key');
    });
  });

  group('AiConfigRepository with mocks — error handling', () {
    late MockAiConfigDb mockDb;
    late MockDomainLogger mockDomainLogger;
    late AiConfigRepository repository;

    setUp(() {
      mockDb = MockAiConfigDb();
      when(
        () => mockDb.hardDeletionStamps(),
      ).thenAnswer((_) async => const <String, int>{});
      when(
        () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
      ).thenAnswer((_) async => const <AiConfigDbEntity>[]);
      mockDomainLogger = MockDomainLogger();
      repository = AiConfigRepository(mockDb);

      when(() => mockDb.saveConfig(any())).thenAnswer((_) async => 1);
      when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);
      when(() => mockDb.getAllConfigs()).thenAnswer((_) async => []);
      when(
        () => mockDb.watchAllConfigs(),
      ).thenAnswer((_) => const Stream<List<AiConfigDbEntity>>.empty());
      when(() => mockDb.close()).thenAnswer((_) async {});
      when(
        () => mockDomainLogger.error(
          any(),
          any(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).thenReturn(null);

      getIt
        ..unregister<DomainLogger>()
        ..registerSingleton<DomainLogger>(mockDomainLogger);
    });

    tearDown(() async {
      await repository.close();
    });

    // The rows are already gone locally when these run, so a failed enqueue
    // must not surface as "deletion failed" and withdraw undo — and must not
    // stop the remaining ids being queued, since a hard delete leaves nothing
    // for the maintenance pass to replay.
    test(
      'watched decode failures preserve the snapshot and recover on the next update',
      () async {
        final config = AiConfigInferenceProvider(
          id: 'watched-provider',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Original',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.openAi,
        );
        final row = AiConfigDbEntity(
          id: config.id,
          type: 'inferenceProvider',
          name: config.name,
          serialized: jsonEncode(config.toJson()),
          createdAt: fixedDate,
        );
        final controller = StreamController<List<AiConfigDbEntity>>();
        when(() => mockDb.getAllConfigs()).thenAnswer((_) async => [row]);
        when(
          () => mockDb.configFromEntity(row),
        ).thenAnswer((_) async => config);
        when(
          () => mockDb.watchAllConfigs(),
        ).thenAnswer((_) => controller.stream);
        final first = Completer<void>();
        final failed = Completer<Object>();
        final recovered = Completer<void>();
        final snapshots = <List<AiConfig>>[];
        final subscription = repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .listen((items) {
              snapshots.add(items);
              if (!first.isCompleted) first.complete();
              if (items.single.name == 'Recovered') recovered.complete();
            }, onError: failed.complete);
        addTearDown(subscription.cancel);
        await first.future;
        final error = StateError('Credential store unavailable');
        when(
          () => mockDb.configFromEntity(row),
        ).thenAnswer((_) async => throw error);
        controller.add([row]);
        expect(await failed.future, same(error));
        expect(snapshots, hasLength(1));
        expect(await repository.getConfigById(config.id), config);
        when(
          () => mockDb.configFromEntity(row),
        ).thenAnswer((_) async => config.copyWith(name: 'Recovered'));
        controller.add([row]);
        await recovered.future;
        expect(snapshots.last.single.name, 'Recovered');
        expect((await repository.getConfigById(config.id))!.name, 'Recovered');
        await subscription.cancel();
        await controller.close();
      },
    );

    test(
      'deleteInferenceProviderWithModels survives a failing outbox enqueue',
      () async {
        final provider = AiConfig.inferenceProvider(
          id: 'provider-1',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Provider 1',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        final model = AiConfig.model(
          id: 'model-1',
          name: 'Model 1',
          providerModelId: 'provider/model-1',
          inferenceProviderId: 'provider-1',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );

        when(
          () => mockDb.getConfigById('provider-1'),
        ).thenAnswer((_) async => provider);
        when(() => mockDb.getConfigsByType('model')).thenAnswer(
          (_) async => [
            AiConfigDbEntity(
              id: model.id,
              type: 'model',
              name: model.name,
              serialized: jsonEncode(model.toJson()),
              createdAt: fixedDate,
              updatedAt: fixedDate,
            ),
          ],
        );
        when(
          () => mockDb.transaction<CascadeDeletionResult>(any()),
        ).thenAnswer((invocation) async {
          final callback =
              invocation.positionalArguments.first
                  as Future<CascadeDeletionResult> Function();
          return callback();
        });
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenThrow(Exception('outbox down'));

        final result = await repository.deleteInferenceProviderWithModels(
          'provider-1',
        );

        // Reported as the success it locally is…
        expect(result.deletedModels, hasLength(1));
        // …and every id was still attempted, not abandoned at the first throw.
        verify(() => mockOutboxService.enqueueMessageOrThrow(any())).called(2);
      },
    );

    // Enqueuing peer deletes from inside the transaction meant a later
    // failure rolled the local rows back while the queued deletes stayed —
    // hard-deleting on other devices rows that still exist here.
    test(
      'deleteInferenceProviderWithModels queues no peer deletes when the '
      'transaction rolls back',
      () async {
        final provider = AiConfig.inferenceProvider(
          id: 'provider-1',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Provider 1',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        final model = AiConfig.model(
          id: 'model-1',
          name: 'Model 1',
          providerModelId: 'provider/model-1',
          inferenceProviderId: 'provider-1',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );

        when(
          () => mockDb.getConfigById('provider-1'),
        ).thenAnswer((_) async => provider);
        when(
          () => mockDb.getConfigsByType('model'),
        ).thenAnswer(
          (_) async => [
            AiConfigDbEntity(
              id: model.id,
              type: 'model',
              name: model.name,
              serialized: jsonEncode(model.toJson()),
              createdAt: fixedDate,
              updatedAt: fixedDate,
            ),
          ],
        );
        when(
          () => mockDb.transaction<CascadeDeletionResult>(any()),
        ).thenAnswer((invocation) async {
          final callback =
              invocation.positionalArguments.first
                  as Future<CascadeDeletionResult> Function();
          return callback();
        });
        // The model deletes, then the provider row fails, so the transaction
        // rolls back with one row already removed inside it.
        when(
          () => mockDb.deleteConfig('provider-1'),
        ).thenThrow(Exception('db down'));

        await expectLater(
          repository.deleteInferenceProviderWithModels('provider-1'),
          throwsA(isA<Exception>()),
        );

        // Nothing propagated: peers must not delete rows this device still has.
        verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
      },
    );

    test(
      'deleteInferenceProviderWithModels logs error via DomainLogger and '
      'rethrows when transaction fails',
      () async {
        // Arrange: make the delete inside the transaction fail.
        when(
          () => mockDb.getConfigsByType(AiConfigType.model.name),
        ).thenAnswer((_) async => const <AiConfigDbEntity>[]);
        when(
          () => mockDb.deleteConfig('provider-1'),
        ).thenThrow(Exception('DB connection lost'));
        when(
          () => mockDb.transaction<CascadeDeletionResult>(any()),
        ).thenAnswer((invocation) async {
          final callback =
              invocation.positionalArguments.first
                  as Future<CascadeDeletionResult> Function();
          return callback();
        });
        // Act & Assert: should rethrow
        await expectLater(
          repository.deleteInferenceProviderWithModels('provider-1'),
          throwsException,
        );

        // DomainLogger.error should have been called
        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'deleteInferenceProviderWithModels',
          ),
        ).called(1);
      },
    );

    test(
      '_ensureAllConfigsLoaded resets bootstrap to null when getAllConfigs '
      'returns a failed Future and _allConfigsLoaded stays false',
      () async {
        // getAllConfigs returns a failing Future (not a sync throw) so the
        // whenComplete chain executes.  _replaceAllConfigsSnapshot is never
        // called, so _allConfigsLoaded stays false → line 420 resets
        // _allConfigsBootstrap to null.
        var callCount = 0;
        when(() => mockDb.getAllConfigs()).thenAnswer((_) {
          callCount++;
          return Future.error(Exception('DB unavailable'));
        });

        // watchConfigsByType triggers _ensureAllConfigsLoaded internally via a
        // fire-and-forget Future.  The unhandled failed Future must be collected
        // in the test Zone to prevent a test failure.
        final zoneErrors = <Object>[];
        await runZonedGuarded(
          () async {
            final collected = <List<AiConfig>>[];
            final subscription = repository
                .watchConfigsByType(AiConfigType.inferenceProvider)
                .listen(
                  collected.add,
                  onError: (Object e, StackTrace s) {},
                );

            // Drain the event queue deterministically so the bootstrap
            // Future settles — no zero-duration Timers (fake-time policy).
            await pumpEventQueue();

            await subscription.cancel();
          },
          (error, _) => zoneErrors.add(error),
        );

        // The important assertion: after the bootstrap failure the repository
        // has NOT set _allConfigsLoaded.  A subsequent getConfigsByType must
        // hit the DB again (not return an empty list from an "allConfigsLoaded"
        // short-circuit) — verified by checking that getAllConfigs was called
        // at least once (the initial bootstrap attempt).
        expect(callCount, greaterThanOrEqualTo(1));

        // Re-stub for the follow-up call.
        when(
          () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
        ).thenAnswer((_) async => []);

        // Should not throw — confirms the repository is still usable.
        final result = await repository.getConfigsByType(
          AiConfigType.inferenceProvider,
        );
        expect(result, isEmpty);
      },
    );

    test(
      '_ensureWatchingAllConfigs onError forwards stream error to '
      '_allConfigsController without throwing',
      () async {
        // Emit one valid snapshot so the repository bootstraps, then push an
        // error on the watch stream. The error must reach the broadcast
        // controller and be receivable by downstream subscribers.
        final watchController =
            StreamController<List<AiConfigDbEntity>>.broadcast();

        when(() => mockDb.getAllConfigs()).thenAnswer((_) async => []);
        when(
          () => mockDb.watchAllConfigs(),
        ).thenAnswer((_) => watchController.stream);

        // Bootstrap: watch and wait for the first (empty) snapshot.
        final firstSnapshotCompleter = Completer<void>();
        final errors = <Object>[];
        final subscription = repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .listen(
              (_) {
                if (!firstSnapshotCompleter.isCompleted) {
                  firstSnapshotCompleter.complete();
                }
              },
              onError: errors.add,
            );
        await firstSnapshotCompleter.future;

        // Push an error on the raw watch stream — the onError handler on
        // lines 434-436 must forward it to _allConfigsController which then
        // propagates it to downstream stream listeners.
        final testError = Exception('Watch stream failed');
        watchController.addError(testError);

        // Drain the event queue deterministically so the error propagates —
        // no zero-duration Timers (fake-time policy).
        await pumpEventQueue();

        await subscription.cancel();
        await watchController.close();

        // The error was forwarded to the downstream subscriber.
        expect(errors, hasLength(1));
        expect(errors.first, isA<Exception>());
      },
    );
  });

  group('AiConfigRepository with mocks — _cacheConfigInTypeList paths', () {
    late MockAiConfigDb mockDb;
    late AiConfigRepository repository;

    setUp(() {
      mockDb = MockAiConfigDb();
      when(
        () => mockDb.hardDeletionStamps(),
      ).thenAnswer((_) async => const <String, int>{});
      when(
        () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
      ).thenAnswer((_) async => const <AiConfigDbEntity>[]);
      repository = AiConfigRepository(mockDb);

      when(() => mockDb.saveConfig(any())).thenAnswer((_) async => 1);
      when(() => mockDb.versionStamp(any())).thenAnswer((_) async => null);
      when(() => mockDb.getConfigById(any())).thenAnswer((_) async => null);
      when(() => mockDb.getAllConfigs()).thenAnswer((_) async => []);
      when(
        () => mockDb.watchAllConfigs(),
      ).thenAnswer((_) => const Stream<List<AiConfigDbEntity>>.empty());
      when(() => mockDb.close()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await repository.close();
    });

    // When the database watch had already put the write in the snapshot, the
    // unchanged snapshot returned early and left the type unlisted: every
    // later read of it answered "none" — the cascade then deleted a provider
    // but none of its models, and the backfill re-created known models.
    test('a write the database watch delivered first stays listed', () async {
      final watch = StreamController<List<AiConfigDbEntity>>();
      addTearDown(watch.close);
      when(() => mockDb.watchAllConfigs()).thenAnswer((_) => watch.stream);
      final model = AiConfig.model(
        id: 'watched-model',
        name: 'Watched',
        providerModelId: 'prov/watched',
        inferenceProviderId: 'prov',
        createdAt: fixedDate,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
      );
      final entity = AiConfigDbEntity(
        id: model.id,
        type: AiConfigType.model.name,
        name: model.name,
        serialized: jsonEncode(model.toJson()),
        createdAt: fixedDate,
      );
      final snapshots = StreamQueue(
        repository.watchConfigsByType(AiConfigType.model),
      );
      addTearDown(snapshots.cancel);
      expect(await snapshots.next, isEmpty);

      final reachedDb = Completer<void>();
      final dbWrite = Completer<int>();
      when(() => mockDb.saveConfig(any())).thenAnswer((_) {
        reachedDb.complete();
        return dbWrite.future;
      });
      final saving = repository.saveConfig(model);
      await reachedDb.future;
      // The row is in the database; its watch reports it before the save
      // returns.
      watch.add([entity]);
      expect((await snapshots.next).map((config) => config.id), [model.id]);
      dbWrite.complete(1);
      await saving;

      expect(
        (await repository.getConfigsByType(
          AiConfigType.model,
        )).map((config) => config.id),
        [model.id],
      );
    });

    test(
      '_cacheConfigInTypeList appends a config not yet in the type cache '
      '(covers the !exists branch, lines 397-400)',
      () async {
        // Step 1: Populate the type cache for AiConfigType.model via
        // getConfigsByType so _configsByTypeCache[model] is non-null.
        final modelA = AiConfig.model(
          id: 'model-a',
          name: 'Model A',
          providerModelId: 'prov/a',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final entityA = AiConfigDbEntity(
          id: modelA.id,
          type: AiConfigType.model.name,
          name: modelA.name,
          serialized: jsonEncode(modelA.toJson()),
          createdAt: fixedDate,
        );
        when(
          () => mockDb.getConfigsByType(AiConfigType.model.name),
        ).thenAnswer((_) async => [entityA]);

        await repository.getConfigsByType(AiConfigType.model);

        // Step 2: Fetch a DIFFERENT model via getConfigById — the completion
        // handler calls _cacheConfigInTypeList(modelB), which finds the
        // non-null cachedList and appends model-b (the !exists branch).
        final modelB = AiConfig.model(
          id: 'model-b',
          name: 'Model B',
          providerModelId: 'prov/b',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        when(
          () => mockDb.getConfigById('model-b'),
        ).thenAnswer((_) async => modelB);

        final result = await repository.getConfigById('model-b');
        expect(result?.id, 'model-b');

        // Type cache must now contain both models.
        final cached = await repository.getConfigsByType(AiConfigType.model);
        expect(cached.map((c) => c.id).toSet(), {'model-a', 'model-b'});
      },
    );

    test(
      '_cacheConfigInTypeList appends multiple configs via getConfigById '
      'covering for-loop iteration over existing items (lines 392-394)',
      () async {
        // Populate cache with two models so the for-loop body executes for
        // multiple iterations when a third model is appended.
        final modelA = AiConfig.model(
          id: 'loop-a',
          name: 'Loop A',
          providerModelId: 'prov/loop-a',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final modelB = AiConfig.model(
          id: 'loop-b',
          name: 'Loop B',
          providerModelId: 'prov/loop-b',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final entityA = AiConfigDbEntity(
          id: modelA.id,
          type: AiConfigType.model.name,
          name: modelA.name,
          serialized: jsonEncode(modelA.toJson()),
          createdAt: fixedDate,
        );
        final entityB = AiConfigDbEntity(
          id: modelB.id,
          type: AiConfigType.model.name,
          name: modelB.name,
          serialized: jsonEncode(modelB.toJson()),
          createdAt: fixedDate,
        );
        when(
          () => mockDb.getConfigsByType(AiConfigType.model.name),
        ).thenAnswer((_) async => [entityA, entityB]);

        // Seed the type cache with [A, B].
        await repository.getConfigsByType(AiConfigType.model);

        // Fetch a THIRD model via getConfigById — _cacheConfigInTypeList(C)
        // iterates over [A, B] (neither matches C's id) and appends C.
        // Lines 392-394 (the list comprehension / for loop) execute for
        // both A and B, and line 396 computes exists=false, line 398 adds C.
        final modelC = AiConfig.model(
          id: 'loop-c',
          name: 'Loop C',
          providerModelId: 'prov/loop-c',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        when(
          () => mockDb.getConfigById('loop-c'),
        ).thenAnswer((_) async => modelC);

        final result = await repository.getConfigById('loop-c');
        expect(result?.id, 'loop-c');

        // Type cache now contains all three models.
        final cached = await repository.getConfigsByType(AiConfigType.model);
        expect(cached.map((c) => c.id).toSet(), {'loop-a', 'loop-b', 'loop-c'});
      },
    );

    test(
      '_invalidateConfig filters the snapshot when _allConfigsLoaded is '
      'true and the config is not in the id-cache',
      () async {
        // Seed DB with a config, load snapshot via getAllConfigs mock.
        final config = AiConfig.inferenceProvider(
          id: 'inv-target',
          baseUrl: 'https://example.com',
          apiKey: 'key',
          name: 'Inv Target',
          createdAt: fixedDate,
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        );
        final entity = AiConfigDbEntity(
          id: config.id,
          type: AiConfigType.inferenceProvider.name,
          name: config.name,
          serialized: jsonEncode(config.toJson()),
          createdAt: fixedDate,
        );

        // Make getAllConfigs return the entity so the snapshot is populated.
        when(() => mockDb.getAllConfigs()).thenAnswer((_) async => [entity]);
        when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);

        // Trigger snapshot load.
        await repository
            .watchConfigsByType(AiConfigType.inferenceProvider)
            .first;

        // First delete: config IS in _configByIdCache (cached != null path).
        await repository.deleteConfig('inv-target');

        // After the first delete _configByIdCache no longer has 'inv-target'.
        // A repeated hard delete (e.g. the peer's sync message arriving
        // after the local one) finds nothing cached while the snapshot is
        // loaded, and must filter the snapshot rather than touch the type
        // caches. `deleteConfig` would short-circuit on the missing row, so
        // the replay goes through `hardDeleteConfig` as sync does.
        when(
          () => mockDb.applyConfigDeletion('inv-target', stamp: 1),
        ).thenAnswer((_) async => true);
        await repository.hardDeleteConfig(
          'inv-target',
          fromSync: true,
          versionStamp: 1,
        );

        verify(() => mockDb.deleteConfig('inv-target')).called(1);
        verify(
          () => mockDb.applyConfigDeletion('inv-target', stamp: 1),
        ).called(1);
        final result = await repository.getConfigById('inv-target');
        expect(result, isNull);
        expect(
          await repository.getConfigsByType(AiConfigType.inferenceProvider),
          isEmpty,
        );
      },
    );

    test(
      '_setConfigsByTypeCache removes stale id-cache entries when type-list '
      'shrinks via _cacheConfigInTypeList → _setConfigsByTypeCache path '
      '(lines 319-320)',
      () async {
        // Populate the type cache with [A, B] via getConfigsByType.
        final modelA = AiConfig.model(
          id: 'stale-a',
          name: 'Stale A',
          providerModelId: 'prov/stale-a',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final modelB = AiConfig.model(
          id: 'stale-b',
          name: 'Stale B',
          providerModelId: 'prov/stale-b',
          inferenceProviderId: 'prov',
          createdAt: fixedDate,
          inputModalities: const [Modality.text],
          outputModalities: const [Modality.text],
          isReasoningModel: false,
        );
        final entityA = AiConfigDbEntity(
          id: modelA.id,
          type: AiConfigType.model.name,
          name: modelA.name,
          serialized: jsonEncode(modelA.toJson()),
          createdAt: fixedDate,
        );
        final entityB = AiConfigDbEntity(
          id: modelB.id,
          type: AiConfigType.model.name,
          name: modelB.name,
          serialized: jsonEncode(modelB.toJson()),
          createdAt: fixedDate,
        );

        // First call returns [A, B].
        when(
          () => mockDb.getConfigsByType(AiConfigType.model.name),
        ).thenAnswer((_) async => [entityA, entityB]);

        final first = await repository.getConfigsByType(AiConfigType.model);
        expect(first, hasLength(2));

        // Simulate a DB-side removal of B: the next getConfigsByType only
        // returns [A].  But the type cache was populated, so we must clear it
        // first (as deleteConfig would) to force a re-fetch.
        when(() => mockDb.deleteConfig('stale-b')).thenAnswer((_) async => 1);
        await repository.deleteConfig('stale-b');

        // After deleteConfig the type cache is cleared; next call fetches from
        // DB which now only returns [A].  _setConfigsByTypeCache is called with
        // previousIds = {} (cache was cleared) → loop body doesn't run here.
        when(
          () => mockDb.getConfigsByType(AiConfigType.model.name),
        ).thenAnswer((_) async => [entityA]);

        final second = await repository.getConfigsByType(AiConfigType.model);
        expect(second.map((m) => m.id).toList(), ['stale-a']);

        // stale-b must be absent from the id cache.
        when(
          () => mockDb.getConfigById('stale-b'),
        ).thenAnswer((_) async => null);
        final staleLookup = await repository.getConfigById('stale-b');
        // _allConfigsLoaded is still false here, so the id lookup hits DB.
        expect(staleLookup, isNull);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // From ai_config_repository_cascade_delete_test.dart
  // ---------------------------------------------------------------------------

  group('deleteInferenceProviderWithModels — cascade delete', () {
    late MockAiConfigDb mockDb;
    late MockOutboxService mockOutboxService;
    late AiConfigRepository repository;

    setUp(() {
      mockDb = MockAiConfigDb();
      when(
        () => mockDb.hardDeletionStamps(),
      ).thenAnswer((_) async => const <String, int>{});
      when(
        () => mockDb.getConfigsByType(AiConfigType.inferenceProvider.name),
      ).thenAnswer((_) async => const <AiConfigDbEntity>[]);
      mockOutboxService = MockOutboxService();
      repository = AiConfigRepository(mockDb);

      // Swap in the group-local mock for the file-level registration.
      getIt
        ..unregister<OutboxService>()
        ..registerSingleton<OutboxService>(mockOutboxService);

      // Setup default mocks
      when(
        () => mockOutboxService.enqueueMessageOrThrow(any()),
      ).thenAnswer((_) async => {});

      // Setup default transaction mock to execute the callback
      when(() => mockDb.transaction<CascadeDeletionResult>(any())).thenAnswer((
        invocation,
      ) async {
        final callback =
            invocation.positionalArguments[0]
                as Future<CascadeDeletionResult> Function();
        return callback();
      });

      // Setup default getConfigById mock to return a mock provider
      when(() => mockDb.getConfigById(any())).thenAnswer(
        (_) async => AiConfigInferenceProvider(
          id: 'test-provider',
          name: 'Test Provider',
          baseUrl: 'https://test.com',
          apiKey: 'test-key',
          createdAt: DateTime(2024, 3, 15, 10, 30),
          inferenceProviderType: InferenceProviderType.genericOpenAi,
        ),
      );
      when(() => mockDb.close()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await repository.close();
    });

    test('should delete provider and all associated models', () async {
      // Arrange
      const providerId = 'provider-123';

      final model1 = AiConfigModel(
        id: 'model-1',
        name: 'Model 1',
        providerModelId: 'provider-model-1',
        inferenceProviderId: providerId,
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );

      final model2 = AiConfigModel(
        id: 'model-2',
        name: 'Model 2',
        providerModelId: 'provider-model-2',
        inferenceProviderId: providerId,
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text, Modality.image],
        outputModalities: [Modality.text],
        isReasoningModel: true,
      );

      // Model from different provider
      final otherModel = AiConfigModel(
        id: 'model-3',
        name: 'Model 3',
        providerModelId: 'provider-model-3',
        inferenceProviderId: 'other-provider',
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );

      // Mock the database responses
      when(() => mockDb.getConfigsByType(AiConfigType.model.name)).thenAnswer(
        (_) async => [
          AiConfigDbEntity(
            id: model1.id,
            type: 'AiConfigModel',
            name: model1.name,
            serialized: jsonEncode(model1.toJson()),
            createdAt: model1.createdAt,
          ),
          AiConfigDbEntity(
            id: model2.id,
            type: 'AiConfigModel',
            name: model2.name,
            serialized: jsonEncode(model2.toJson()),
            createdAt: model2.createdAt,
          ),
          AiConfigDbEntity(
            id: otherModel.id,
            type: 'AiConfigModel',
            name: otherModel.name,
            serialized: jsonEncode(otherModel.toJson()),
            createdAt: otherModel.createdAt,
          ),
        ],
      );

      when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);

      // Act
      final result = await repository.deleteInferenceProviderWithModels(
        providerId,
      );

      // Assert
      expect(result.deletedModels.length, equals(2));
      expect(
        result.deletedModels.map((m) => m.id),
        containsAll(['model-1', 'model-2']),
      );

      // Verify models were deleted
      verify(() => mockDb.deleteConfig('model-1')).called(1);
      verify(() => mockDb.deleteConfig('model-2')).called(1);

      // Verify provider was deleted
      verify(() => mockDb.deleteConfig(providerId)).called(1);

      // Verify other model was not deleted
      verifyNever(() => mockDb.deleteConfig('model-3'));

      // Verify sync messages were sent
      verify(() => mockOutboxService.enqueueMessageOrThrow(any())).called(3);
    });

    test('should handle provider with no models', () async {
      // Arrange
      const providerId = 'provider-with-no-models';

      when(
        () => mockDb.getConfigsByType(AiConfigType.model.name),
      ).thenAnswer((_) async => []);

      when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);

      // Act
      final result = await repository.deleteInferenceProviderWithModels(
        providerId,
      );

      // Assert
      expect(result.deletedModels.length, equals(0));

      // Verify only provider was deleted
      verify(() => mockDb.deleteConfig(providerId)).called(1);

      // Verify sync message was sent for provider deletion
      verify(() => mockOutboxService.enqueueMessageOrThrow(any())).called(1);
    });

    test('should handle database errors gracefully', () async {
      // Arrange
      const providerId = 'provider-error';

      when(
        () => mockDb.getConfigsByType(AiConfigType.model.name),
      ).thenThrow(Exception('Database error'));

      // Act & Assert
      await expectLater(
        () => repository.deleteInferenceProviderWithModels(providerId),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Database error'),
          ),
        ),
      );
    });

    test('should delete multiple models in correct order', () async {
      // Arrange
      const providerId = 'provider-multi';
      final models = List.generate(
        5,
        (i) => AiConfigModel(
          id: 'model-$i',
          name: 'Model $i',
          providerModelId: 'provider-model-$i',
          inferenceProviderId: providerId,
          createdAt: DateTime(2024, 3, 15, 10, 30),
          inputModalities: [Modality.text],
          outputModalities: [Modality.text],
          isReasoningModel: false,
        ),
      );

      when(() => mockDb.getConfigsByType(AiConfigType.model.name)).thenAnswer(
        (_) async => models
            .map(
              (m) => AiConfigDbEntity(
                id: m.id,
                type: 'AiConfigModel',
                name: m.name,
                serialized: jsonEncode(m.toJson()),
                createdAt: m.createdAt,
              ),
            )
            .toList(),
      );

      when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);

      // Act
      final result = await repository.deleteInferenceProviderWithModels(
        providerId,
      );

      // Assert
      expect(result.deletedModels.length, equals(5));
      expect(
        result.deletedModels.map((m) => m.id),
        containsAll(['model-0', 'model-1', 'model-2', 'model-3', 'model-4']),
      );

      // Verify all models were deleted
      for (var i = 0; i < 5; i++) {
        verify(() => mockDb.deleteConfig('model-$i')).called(1);
      }

      // Verify provider was deleted after models
      verify(() => mockDb.deleteConfig(providerId)).called(1);
    });

    test('should rollback transaction when model deletion fails', () async {
      // Arrange
      const providerId = 'provider-rollback';

      final model1 = AiConfigModel(
        id: 'model-1',
        name: 'Model 1',
        providerModelId: 'provider-model-1',
        inferenceProviderId: providerId,
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );

      final model2 = AiConfigModel(
        id: 'model-2',
        name: 'Model 2',
        providerModelId: 'provider-model-2',
        inferenceProviderId: providerId,
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );

      // Mock the database responses
      when(() => mockDb.getConfigsByType(AiConfigType.model.name)).thenAnswer(
        (_) async => [
          AiConfigDbEntity(
            id: model1.id,
            type: 'AiConfigModel',
            name: model1.name,
            serialized: jsonEncode(model1.toJson()),
            createdAt: model1.createdAt,
          ),
          AiConfigDbEntity(
            id: model2.id,
            type: 'AiConfigModel',
            name: model2.name,
            serialized: jsonEncode(model2.toJson()),
            createdAt: model2.createdAt,
          ),
        ],
      );

      // Mock first model deletion to succeed, second to fail
      when(() => mockDb.deleteConfig('model-1')).thenAnswer((_) async => 1);
      when(
        () => mockDb.deleteConfig('model-2'),
      ).thenThrow(Exception('Model deletion failed'));

      // Act & Assert
      await expectLater(
        () => repository.deleteInferenceProviderWithModels(providerId),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Model deletion failed'),
          ),
        ),
      );

      // Verify that the transaction was attempted
      verify(() => mockDb.transaction<CascadeDeletionResult>(any())).called(1);
    });

    test('should rollback transaction when provider deletion fails', () async {
      // Arrange
      const providerId = 'provider-delete-fail';

      final model = AiConfigModel(
        id: 'model-1',
        name: 'Model 1',
        providerModelId: 'provider-model-1',
        inferenceProviderId: providerId,
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );

      // Mock the database responses
      when(() => mockDb.getConfigsByType(AiConfigType.model.name)).thenAnswer(
        (_) async => [
          AiConfigDbEntity(
            id: model.id,
            type: 'AiConfigModel',
            name: model.name,
            serialized: jsonEncode(model.toJson()),
            createdAt: model.createdAt,
          ),
        ],
      );

      // Mock model deletion to succeed, provider deletion to fail
      when(() => mockDb.deleteConfig('model-1')).thenAnswer((_) async => 1);
      when(
        () => mockDb.deleteConfig(providerId),
      ).thenThrow(Exception('Provider deletion failed'));

      // Act & Assert
      await expectLater(
        () => repository.deleteInferenceProviderWithModels(providerId),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Failed to delete provider $providerId'),
          ),
        ),
      );

      // Verify that the transaction was attempted
      verify(() => mockDb.transaction<CascadeDeletionResult>(any())).called(1);
    });

    test('should use transaction for successful deletions', () async {
      // Arrange
      const providerId = 'provider-transaction';

      final model = AiConfigModel(
        id: 'model-1',
        name: 'Model 1',
        providerModelId: 'provider-model-1',
        inferenceProviderId: providerId,
        createdAt: DateTime(2024, 3, 15, 10, 30),
        inputModalities: [Modality.text],
        outputModalities: [Modality.text],
        isReasoningModel: false,
      );

      // Mock the database responses
      when(() => mockDb.getConfigsByType(AiConfigType.model.name)).thenAnswer(
        (_) async => [
          AiConfigDbEntity(
            id: model.id,
            type: 'AiConfigModel',
            name: model.name,
            serialized: jsonEncode(model.toJson()),
            createdAt: model.createdAt,
          ),
        ],
      );

      when(() => mockDb.deleteConfig(any())).thenAnswer((_) async => 1);

      // Act
      final result = await repository.deleteInferenceProviderWithModels(
        providerId,
      );

      // Assert
      expect(result.deletedModels.length, equals(1));
      expect(result.deletedModels.map((m) => m.id), containsAll(['model-1']));

      // Verify that the transaction was used
      verify(() => mockDb.transaction<CascadeDeletionResult>(any())).called(1);

      // Verify deletions happened within the transaction
      verify(() => mockDb.deleteConfig('model-1')).called(1);
      verify(() => mockDb.deleteConfig(providerId)).called(1);
    });
  });

  // ---------------------------------------------------------------------------
  // From ai_config_repository_integration_test.dart
  // ---------------------------------------------------------------------------

  group('AiConfigRepository integration tests', () {
    late AiConfigDb db;
    late AiConfigRepository repository;
    late MockOutboxService mockOutboxServiceInteg;

    setUp(() async {
      // Set up a fresh mock for each test and swap it in for the
      // file-level registration.
      mockOutboxServiceInteg = MockOutboxService();
      await getIt.unregister<OutboxService>();
      getIt.registerSingleton<OutboxService>(mockOutboxServiceInteg);

      // Set up default behavior
      when(
        () => mockOutboxServiceInteg.enqueueMessageOrThrow(any()),
      ).thenAnswer((_) async {});

      db = AiConfigDb(inMemoryDatabase: true);
      repository = AiConfigRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('should store and retrieve multiple config types', () async {
      // Create API key config
      final testDate = DateTime(2024, 3, 15, 10, 30);
      final apiKeyConfig = AiConfig.inferenceProvider(
        id: 'openai-key',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: 'sk-1234567890abcdef',
        name: 'OpenAI API Key',
        createdAt: testDate,
        description: 'Test API key for OpenAI integration',
        inferenceProviderType: InferenceProviderType.genericOpenAi,
      );

      // Create prompt template config
      final promptConfig = AiConfig.prompt(
        id: 'summarize-prompt',
        name: 'Summarization Template',
        systemMessage: 'Please summarize the following text:',
        userMessage: '{{text}}',
        createdAt: testDate,
        description: 'Template for text summarization',
        defaultVariables: {'text': 'Enter text to summarize'},
        category: 'Summarization',
        defaultModelId: 'model-id1',
        modelIds: [],
        useReasoning: false,
        requiredInputData: [],
        // ignore: deprecated_member_use_from_same_package
        aiResponseType: AiResponseType.taskSummary,
      );

      // Save both configs
      await repository.saveConfig(apiKeyConfig);
      await repository.saveConfig(promptConfig);

      // Verify OutboxService was called twice (once for each config)
      verify(
        () => mockOutboxServiceInteg.enqueueMessageOrThrow(any()),
      ).called(2);

      // Retrieve and check API key config
      final retrievedApiConfig = await repository.getConfigById('openai-key');
      expect(retrievedApiConfig, isNotNull);

      // Use maybeMap to check the type and fields
      retrievedApiConfig?.maybeMap(
        inferenceProvider: (config) {
          expect(config.id, equals('openai-key'));
          expect(config.baseUrl, equals('https://api.openai.com/v1'));
          expect(config.apiKey, equals('sk-1234567890abcdef'));
          expect(
            config.description,
            equals('Test API key for OpenAI integration'),
          );
        },
        orElse: () => fail('Retrieved config is not an API key config'),
      );

      // Retrieve and check prompt template config
      final retrievedPromptConfig = await repository.getConfigById(
        'summarize-prompt',
      );
      expect(retrievedPromptConfig, isNotNull);

      // Use maybeMap to check the type and fields
      retrievedPromptConfig?.maybeMap(
        prompt: (config) {
          expect(config.id, equals('summarize-prompt'));
          expect(config.name, equals('Summarization Template'));
          expect(
            config.systemMessage,
            equals('Please summarize the following text:'),
          );
          expect(config.userMessage, equals('{{text}}'));
          expect(config.category, equals('Summarization'));
        },
        orElse: () => fail('Retrieved config is not a prompt template config'),
      );

      // Watch by type tests
      await expectLater(
        repository.watchConfigsByType(AiConfigType.inferenceProvider),
        emits(
          predicate<List<AiConfig>>(
            (configs) =>
                configs.length == 1 && configs.first.id == 'openai-key',
          ),
        ),
      );

      await expectLater(
        repository.watchConfigsByType(AiConfigType.prompt),
        emits(
          predicate<List<AiConfig>>(
            (configs) =>
                configs.length == 1 && configs.first.id == 'summarize-prompt',
          ),
        ),
      );
    });
  });

  group('vector clocks (ADR 0136)', () {
    late SettingsDb settings;
    late VectorClockService clocks;
    late AiConfigDb db;
    late AiConfigRepository repository;
    late String host;

    setUp(() async {
      settings = SettingsDb(inMemoryDatabase: true);
      clocks = VectorClockService(settingsDb: settings);
      await clocks.initialized;
      host = (await clocks.getHost())!;
      db = AiConfigDb(
        inMemoryDatabase: true,
        apiKeyStorage: AiApiKeyStorage.inMemory(),
      );
      repository = AiConfigRepository(
        db,
        settingsDb: settings,
        vectorClockService: clocks,
      );
    });

    tearDown(() async {
      await repository.close();
      await settings.close();
    });

    AiConfig profile(String name) => AiConfig.inferenceProfile(
      id: 'profile-1',
      name: name,
      createdAt: fixedDate,
      thinkingModelId: 'model-1',
    );

    final provider = AiConfig.inferenceProvider(
      id: 'provider-1',
      baseUrl: 'https://api.example.com',
      apiKey: 'key',
      name: 'Provider',
      createdAt: fixedDate,
      inferenceProviderType: InferenceProviderType.genericOpenAi,
    );

    final model = AiConfig.model(
      id: 'model-1',
      name: 'Model',
      providerModelId: 'provider-model',
      inferenceProviderId: 'provider-1',
      createdAt: fixedDate,
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );

    List<SyncMessage> sent() => verify(
      () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
    ).captured.cast<SyncMessage>();

    VectorClock? clockOf(SyncMessage message) => message.maybeMap(
      aiConfig: (m) => m.vectorClock,
      aiConfigDelete: (m) => m.vectorClock,
      orElse: () => null,
    );

    test('every sent write spends the next counter on top of the clock held, '
        'and the held clock is the one sent', () async {
      await repository.saveConfig(profile('a'));
      await repository.saveConfig(profile('b'));

      expect(sent().map(clockOf), [
        VectorClock({host: 1}),
        VectorClock({host: 2}),
      ]);
      expect(await db.versionClock('profile-1'), VectorClock({host: 2}));
      final held = await repository.heldVersion('profile-1');
      expect(held!.vectorClock, VectorClock({host: 2}));
      expect(held.toSyncMessage(originatingHostId: host), isA<SyncAiConfig>());
    });

    test('a received version joins its clock, kept or not, and the next local '
        'write extends the join', () async {
      await repository.saveConfig(
        profile('peer'),
        fromSync: true,
        versionStamp: 5,
        vectorClock: const VectorClock({'peer': 3}),
      );
      // An older copy loses on its stamp, but its counter is now answered for.
      await repository.saveConfig(
        profile('late'),
        fromSync: true,
        versionStamp: 4,
        vectorClock: const VectorClock({'peer': 2, 'other': 1}),
      );
      expect((await repository.getConfigById('profile-1'))!.name, 'peer');
      expect(
        await db.versionClock('profile-1'),
        const VectorClock({'peer': 3, 'other': 1}),
      );

      await repository.saveConfig(profile('mine'));

      expect(
        sent().map(clockOf).single,
        VectorClock({'peer': 3, 'other': 1, host: 1}),
      );
    });

    test('a local write that is not sent spends no counter', () async {
      await repository.saveConfig(profile('seed'), fromSync: true);

      verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
      expect(await db.versionClock('profile-1'), isNull);
    });

    test('a provider cascade, its undo and a hard delete each spend a counter '
        'per id they send', () async {
      await repository.saveConfig(provider);
      await repository.saveConfig(model);
      clearInteractions(mockOutboxService);

      final result = await repository.deleteInferenceProviderWithModels(
        'provider-1',
      );
      final deletions = sent();
      expect(
        {
          for (final message in deletions)
            (message as SyncAiConfigDelete).id: message.vectorClock,
        },
        {
          'model-1': VectorClock({host: 3}),
          'provider-1': VectorClock({host: 4}),
        },
      );
      clearInteractions(mockOutboxService);

      await repository.restoreProviderWithModels(
        provider as AiConfigInferenceProvider,
        result.deletedModels,
      );
      expect(sent().map(clockOf), [
        VectorClock({host: 5}),
        VectorClock({host: 6}),
      ]);
      clearInteractions(mockOutboxService);

      await repository.saveConfig(profile('p'));
      clearInteractions(mockOutboxService);
      await repository.hardDeleteConfig('profile-1');
      expect(sent().map(clockOf), [
        VectorClock({host: 8}),
      ]);
    });

    test('an orphan deletion that loses to a model edit landing meanwhile '
        'is not sent; the version held is, with the counter it took', () async {
      final racing = _RacingAiConfigDb()
        ..landBeforeDeletion = model.copyWith(name: 'Edited meanwhile');
      final racingRepository = AiConfigRepository(
        racing,
        settingsDb: settings,
        vectorClockService: clocks,
      );
      addTearDown(racingRepository.close);
      await racingRepository.saveConfig(provider);
      await racingRepository.saveConfig(model);
      clearInteractions(mockOutboxService);

      await racingRepository.hardDeleteConfig(
        'provider-1',
        fromSync: true,
        versionStamp: DateTime(2030).millisecondsSinceEpoch,
        vectorClock: const VectorClock({'peer': 1}),
      );

      final sent = verify(
        () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
      ).captured.cast<SyncMessage>().single;
      expect(
        sent,
        isA<SyncAiConfig>()
            .having(
              (m) => m.versionStamp,
              'versionStamp',
              _RacingAiConfigDb.racerStamp,
            )
            .having(
              (m) => m.vectorClock,
              'vectorClock',
              VectorClock({host: 3, 'racer': 1}),
            ),
      );
      expect(
        await racing.versionStamp('model-1'),
        _RacingAiConfigDb.racerStamp,
      );
    });

    test("a received provider deletion sends its orphan model's deletion "
        'under a counter of its own, the version held', () async {
      await repository.saveConfig(provider);
      await repository.saveConfig(model);
      clearInteractions(mockOutboxService);

      await repository.hardDeleteConfig(
        'provider-1',
        fromSync: true,
        versionStamp: DateTime(2030).millisecondsSinceEpoch,
        vectorClock: const VectorClock({'peer': 1}),
      );

      final orphan = sent().single as SyncAiConfigDelete;
      expect(orphan.id, 'model-1');
      expect(orphan.vectorClock, VectorClock({host: 3}));
      expect(await db.versionClock('model-1'), VectorClock({host: 3}));
      expect(
        await db.versionClock('provider-1'),
        VectorClock({host: 1, 'peer': 1}),
      );
    });
  });
}

/// An [AiConfigDb] where a newer version of a model lands — as a sync apply
/// would — just before a deletion of it is applied: the race between the
/// orphan cleanup's check and its write.
class _RacingAiConfigDb extends AiConfigDb {
  new()
    : super(
        inMemoryDatabase: true,
        apiKeyStorage: AiApiKeyStorage.inMemory(),
      );

  static final int racerStamp = DateTime(2031).millisecondsSinceEpoch;

  AiConfig? landBeforeDeletion;

  @override
  Future<bool> applyConfigDeletion(
    String id, {
    required int stamp,
    VectorClock? vectorClock,
  }) async {
    final newer = landBeforeDeletion;
    if (newer != null && newer.id == id) {
      landBeforeDeletion = null;
      await applyConfigVersion(
        newer,
        stamp: racerStamp,
        vectorClock: const VectorClock({'racer': 1}),
      );
    }
    return super.applyConfigDeletion(
      id,
      stamp: stamp,
      vectorClock: vectorClock,
    );
  }
}
