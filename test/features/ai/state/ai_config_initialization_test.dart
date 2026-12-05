import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/ai_config_initialization.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/ai/util/seed_tombstone_migration.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart' show MockDomainLogger;
import '../test_utils.dart';
import '../util/seed_tombstone_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAiConfigRepository repo;
  late MockDomainLogger logger;

  setUp(() async {
    repo = MockAiConfigRepository();
    logger = MockDomainLogger();
    when(() => repo.saveConfig(any())).thenAnswer((_) async {});
    when(
      () => repo.hardDeleteConfig(
        any(),
        fromSync: any(named: 'fromSync'),
      ),
    ).thenAnswer((_) async {});
    // Seeding consults the tombstone ledger, which lives in the settings db.
    await getIt.reset();
    getIt.registerSingleton<SettingsDb>(SettingsDb(inMemoryDatabase: true));
  });

  tearDown(() async {
    await getIt<SettingsDb>().close();
    await getIt.reset();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        aiConfigRepositoryProvider.overrideWithValue(repo),
        domainLoggerProvider.overrideWithValue(logger),
      ]),
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Verifies that the phase which failed with [message] logged its error
  /// once, with the exception and its stack trace.
  void verifyPhaseError(String message) {
    verify(
      () => logger.error(
        LogDomain.ai,
        any<Object>(that: isA<Exception>()),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'aiConfigInitialization',
        message: message,
      ),
    ).called(1);
  }

  /// All saved configs captured from `saveConfig` calls.
  List<AiConfig> savedConfigs() {
    final captured = verify(() => repo.saveConfig(captureAny())).captured;
    return captured.cast<AiConfig>();
  }

  group('aiConfigInitialization', () {
    test('seeds no profiles on first run when no providers exist', () async {
      when(
        () => repo.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => null);
      // No providers configured -> backfill saves no models and the
      // usable-provider gate keeps every default profile unseeded.
      when(
        () => repo.getConfigsByType(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => []);

      final container = createContainer();
      await container.read(aiConfigInitializationProvider.future);

      verifyNever(() => repo.saveConfig(any()));
      verifyNever(() => repo.deleteConfig(any()));
    });

    test(
      'seeds only the profiles of an existing usable provider and '
      'backfills its known models',
      () async {
        when(
          () => repo.getConfigById(
            any(),
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => null);

        final provider = AiTestDataFactory.createTestProvider();
        when(
          () => repo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => [provider]);
        // No models exist yet -> every known model for the provider is created.
        when(
          () => repo.getConfigsByType(
            AiConfigType.model,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => []);
        when(
          () => repo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => []);

        final container = createContainer();
        await container.read(aiConfigInitializationProvider.future);

        final saved = savedConfigs();
        final seededProfiles = saved
            .whereType<AiConfigInferenceProfile>()
            .toList();
        final backfilledModels = saved.whereType<AiConfigModel>().toList();

        // The default anthropic test provider gates in exactly the Anthropic
        // profile; the rest of the catalog stays unseeded.
        expect(
          seededProfiles.map((p) => p.id),
          [profileAnthropicId],
        );
        expect(backfilledModels, isNotEmpty);
        expect(
          backfilledModels.every((m) => m.inferenceProviderId == provider.id),
          isTrue,
        );
      },
    );

    test('skips seeding when the gated profile already exists', () async {
      // The Anthropic profile ID already resolves to an existing config.
      when(
        () => repo.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((invocation) async {
        final id = invocation.positionalArguments.first as String;
        return AiTestDataFactory.createTestProfile(id: id);
      });
      when(
        () => repo.getConfigsByType(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [AiTestDataFactory.createTestProvider()]);

      final container = createContainer();
      await container.read(aiConfigInitializationProvider.future);

      // No profile is written — seed-on-create leaves the existing row alone
      // (model backfill still writes the provider's known models).
      expect(savedConfigs().whereType<AiConfigInferenceProfile>(), isEmpty);
    });

    test(
      'removes an orphaned untouched default seed when its provider '
      'type has no usable provider',
      () async {
        when(
          () => repo.getConfigById(
            any(),
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => null);
        when(
          () => repo.getConfigsByType(
            any(),
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => []);
        final meliousSeed = ProfileSeedingService.defaultProfiles.firstWhere(
          (p) => p.id == profileMeliousId,
        );
        when(
          () => repo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => [meliousSeed]);

        final container = createContainer();
        await container.read(aiConfigInitializationProvider.future);

        verify(
          () => repo.hardDeleteConfig(profileMeliousId, fromSync: true),
        ).called(1);
      },
    );

    // The legacy-tombstone migration runs first; a failure there must not take
    // down the rest of startup, or a bad settings row would block seeding for
    // good.
    test('completes normally when the tombstone migration throws', () async {
      when(
        () => repo.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => null);
      when(
        () => repo.getConfigsByType(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => []);
      // A legacy ledger entry the migration will try to convert…
      await getIt<SettingsDb>().saveSettingsItem(
        legacySeedTombstonesSettingsKey,
        jsonEncode([
          TestSeedTombstoneIdentities.profile(profileGeminiFlashId),
        ]),
      );
      // …whose write fails.
      when(() => repo.saveConfig(any())).thenThrow(Exception('db unavailable'));

      final container = createContainer();

      await expectLater(
        container.read(aiConfigInitializationProvider.future),
        completes,
      );
      // …and the passes that would resurrect the unconverted deletions are
      // skipped for this launch, leaving the ledger to retry next time.
      verifyNever(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      );
      verifyPhaseError('Failed to migrate legacy seed tombstones');
    });

    test('completes normally and attempts every phase when provider reads '
        'throw', () async {
      when(
        () => repo.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => null);
      when(
        () => repo.getConfigsByType(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => []);
      // Every initialization phase reads the inference-provider configs.
      // Make that shared dependency throw so the test can verify that each
      // guarded phase is still attempted.
      when(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenThrow(Exception('db unavailable'));

      final container = createContainer();

      // The provider future resolves without surfacing the errors
      // (they are caught and logged step by step).
      await expectLater(
        container.read(aiConfigInitializationProvider.future),
        completes,
      );

      verifyNever(() => repo.saveConfig(any()));

      // Rename migration, backfill, seeding, upgrade, and orphan cleanup each
      // reached their provider read instead of an earlier failure aborting
      // initialization.
      verify(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).called(5);
      verifyPhaseError('Failed to migrate renamed model ids');
      verifyPhaseError('Failed to backfill known models');
      verifyPhaseError('Failed to seed inference profiles');
      verifyPhaseError('Failed to upgrade inference profiles');
      verifyPhaseError('Failed to remove orphaned default profiles');
    });

    test('completes normally and still seeds profiles when the profile '
        'upgrade throws', () async {
      when(
        () => repo.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => null);
      when(
        () => repo.getConfigsByType(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [AiTestDataFactory.createTestProvider()]);
      // upgradeExisting() and the orphan cleanup read inference profiles.
      when(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProfile,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenThrow(Exception('db unavailable'));

      final container = createContainer();

      await expectLater(
        container.read(aiConfigInitializationProvider.future),
        completes,
      );

      // Backfill and gated seeding both completed before the upgrade failure.
      expect(
        savedConfigs().whereType<AiConfigInferenceProfile>().map((p) => p.id),
        [profileAnthropicId],
      );
      verifyPhaseError('Failed to upgrade inference profiles');
      verifyPhaseError('Failed to remove orphaned default profiles');
    });

    test('switches the recording summary back on in a saved profile', () async {
      final profile = AiConfig.inferenceProfile(
        id: 'user-profile',
        name: 'Mine',
        thinkingModelId: 'thinking',
        createdAt: DateTime(2026, 12),
      ) as AiConfigInferenceProfile;
      when(
        () => repo.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => null);
      when(
        () => repo.getConfigsByType(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getConfigsByType(
          AiConfigType.inferenceProfile,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [profile]);
      when(
        () => repo.getConfigById(
          'user-profile',
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => profile);

      final container = createContainer();
      await container.read(aiConfigInitializationProvider.future);

      final saved = savedConfigs().whereType<AiConfigInferenceProfile>().single;
      expect(saved.skillAssignments, const [
        SkillAssignment(skillId: skillAudioSummaryId, automate: true),
      ]);
    });
  });
}
