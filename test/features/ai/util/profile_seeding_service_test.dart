import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../test_utils.dart';

/// Usable provider rows for [types] — non-blank API key for cloud types,
/// non-blank base URL for keyless local types — so the seeding gate is open
/// for exactly those provider types.
List<AiConfig> _usableProvidersFor(Iterable<InferenceProviderType> types) => [
  for (final type in types)
    AiTestDataFactory.createTestProvider(
      id: 'provider-${type.name}',
      type: type,
      apiKey: ProviderConfig.requiresApiKey(type) ? 'test-api-key' : '',
      baseUrl: 'http://localhost:1234',
    ),
];

void main() {
  late MockAiConfigRepository mockRepo;
  late ProfileSeedingService service;

  setUpAll(() {
    registerFallbackValue(
      AiConfig.inferenceProfile(
        id: 'fallback',
        name: 'Fallback',
        thinkingModelId: 'fallback-model',
        createdAt: DateTime(2024),
      ),
    );
  });

  setUp(() {
    mockRepo = MockAiConfigRepository();
    service = ProfileSeedingService(
      aiConfigRepository: mockRepo,
      domainLogger: MockDomainLogger(),
    );

    // Default: all profiles missing (return null for any ID lookup).
    when(
      () => mockRepo.getConfigById(
        any(),
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => mockRepo.getConfigsByType(
        AiConfigType.model,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => const <AiConfig>[]);
    when(
      () => mockRepo.getConfigsByType(
        AiConfigType.inferenceProfile,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer((_) async => const <AiConfig>[]);
    // Default: a usable provider exists for every mapped provider type, so
    // the seeding gate is open for the whole catalog unless a test narrows it.
    when(
      () => mockRepo.getConfigsByType(
        AiConfigType.inferenceProvider,
        includeDeleted: any(named: 'includeDeleted'),
      ),
    ).thenAnswer(
      (_) async => _usableProvidersFor(
        ProfileSeedingService.providerTypeByProfileId.values.toSet(),
      ),
    );
    when(() => mockRepo.saveConfig(any())).thenAnswer((_) async {});
    when(
      () => mockRepo.hardDeleteConfig(
        any(),
        fromSync: any(named: 'fromSync'),
      ),
    ).thenAnswer((_) async {});
  });

  group('ProfileSeedingService', () {
    // The revival bug: seeding writes any template whose row is missing, and
    // runs at startup and after every provider save — so a hard delete would
    // be undone within the session. A soft-deleted row is still a row, which
    // is what makes the deletion stick.
    group('deleted seeds stay deleted', () {
      test('a soft-deleted profile is not re-seeded', () async {
        when(
          () => mockRepo.getConfigById(
            profileGeminiFlashId,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => ProfileSeedingService.defaultProfiles
              .firstWhere((profile) => profile.id == profileGeminiFlashId)
              .copyWith(deletedAt: DateTime(2026, 7, 25)),
        );

        await service.seedDefaults();

        final seeded = verify(() => mockRepo.saveConfig(captureAny())).captured
            .cast<AiConfigInferenceProfile>()
            .map((profile) => profile.id);
        expect(seeded, isNot(contains(profileGeminiFlashId)));
        // Only the deleted one is withheld.
        expect(seeded, contains(profileGeminiProId));
      });

      // Seeding must ask for deleted rows explicitly, or it sees "missing"
      // where the user meant "removed".
      test('seeding reads include deleted rows', () async {
        await service.seedDefaults();

        verify(
          () => mockRepo.getConfigById(any(), includeDeleted: true),
        ).called(greaterThan(0));
      });
    });

    test('seeds all default profiles when none exist', () async {
      await service.seedDefaults();

      verify(
        () => mockRepo.saveConfig(any()),
      ).called(ProfileSeedingService.defaultProfiles.length);
    });

    test('skips profiles that already exist', () async {
      // Gemini Flash already exists with all fields matching the seed target.
      when(
        () => mockRepo.getConfigById(
          profileGeminiFlashId,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => AiConfig.inferenceProfile(
          id: profileGeminiFlashId,
          name: 'Gemini Flash',
          thinkingModelId: 'models/gemini-3-flash-preview',
          imageRecognitionModelId: 'models/gemini-3-flash-preview',
          transcriptionModelId: 'models/gemini-3-flash-preview',
          imageGenerationModelId: 'models/gemini-3-pro-image-preview',
          skillAssignments: const [
            SkillAssignment(
              skillId: skillTranscribeContextId,
              automate: true,
            ),
            SkillAssignment(
              skillId: skillImageAnalysisContextId,
              automate: true,
            ),
          ],
          isDefault: true,
          createdAt: DateTime(2026),
        ),
      );

      await service.seedDefaults();

      // Only the missing profiles should be saved (Gemini Flash skipped).
      verify(
        () => mockRepo.saveConfig(any()),
      ).called(ProfileSeedingService.defaultProfiles.length - 1);
    });

    test(
      'is fully idempotent — no saves when all profiles already exist',
      () async {
        // Any non-null result from getConfigById short-circuits the seed.
        // The seeder is strictly seed-on-create; existing rows are never
        // touched regardless of their contents.
        when(
          () => mockRepo.getConfigById(
            any(),
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: 'existing',
            name: 'Existing',
            thinkingModelId: 'some-model',
            createdAt: DateTime(2026),
          ),
        );

        await service.seedDefaults();

        verifyNever(() => mockRepo.saveConfig(any()));
      },
    );

    test(
      'preserves user-edited model IDs on existing default profile — '
      'seed-on-create only, never overwrites',
      () async {
        // Local profile exists with a user-swapped thinking model that
        // does NOT match the seed target. Pre-change, this would have
        // been clobbered back to the bundled default on every restart.
        when(
          () => mockRepo.getConfigById(
            profileLocalId,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: profileLocalId,
            name: 'Local (Ollama)',
            thinkingModelId: 'qwen3:8b', // user-edited, drifts from seed
            imageRecognitionModelId: 'qwen3.5:9b',
            isDefault: true,
            desktopOnly: true,
            createdAt: DateTime(2026),
          ),
        );

        await service.seedDefaults();

        // Only the missing profiles get written. The existing Local
        // profile is left untouched — user edit survives.
        verify(
          () => mockRepo.saveConfig(any()),
        ).called(ProfileSeedingService.defaultProfiles.length - 1);
        verifyNever(
          () => mockRepo.saveConfig(
            any(
              that: isA<AiConfigInferenceProfile>().having(
                (p) => p.id,
                'id',
                profileLocalId,
              ),
            ),
          ),
        );
      },
    );

    test(
      'preserves user-toggled isDefault flag on existing profile',
      () async {
        // User flipped isDefault off on the Local profile. Seed target
        // has isDefault: true — must not be re-asserted.
        when(
          () => mockRepo.getConfigById(
            profileLocalId,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: profileLocalId,
            name: 'Local (Ollama)',
            thinkingModelId: 'qwen3.5:9b',
            imageRecognitionModelId: 'qwen3.5:9b',
            desktopOnly: true,
            createdAt: DateTime(2026),
            // isDefault defaults to false.
          ),
        );

        await service.seedDefaults();

        // Missing profiles only — the Local profile is not re-asserted to
        // isDefault: true.
        verify(
          () => mockRepo.saveConfig(any()),
        ).called(ProfileSeedingService.defaultProfiles.length - 1);
      },
    );

    test('seeds profiles with correct IDs', () async {
      await service.seedDefaults();

      // Verify each well-known ID was checked.
      for (final id in [
        profileGeminiFlashId,
        profileGeminiProId,
        profileOpenAiId,
        profileMistralEuId,
        profileMeliousId,
        profileAlibabaId,
        profileAnthropicId,
        profileLocalId,
        profileLocalPowerId,
        profileLocalGemmaOmlxId,
        profileLocalGemmaId,
        profileLocalGemmaPowerId,
        profileTinyAsrId,
      ]) {
        verify(
          () => mockRepo.getConfigById(
            id,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).called(1);
      }
    });

    test(
      'does not touch existing default profile, drift or no drift',
      () async {
        // Existing profile drifts on imageRecognitionModelId — pre-change
        // this would have been reconciled. Now: left alone.
        when(
          () => mockRepo.getConfigById(
            profileLocalId,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: profileLocalId,
            name: 'Local (Ollama)',
            thinkingModelId: 'qwen3.5:9b',
            imageRecognitionModelId: 'old-vision-model', // drifted
            isDefault: true,
            desktopOnly: true,
            createdAt: DateTime(2026),
          ),
        );

        await service.seedDefaults();

        // Missing profiles only — Local profile preserved as-is.
        verify(
          () => mockRepo.saveConfig(any()),
        ).called(ProfileSeedingService.defaultProfiles.length - 1);
      },
    );

    test('Mistral (EU) binds DeepSeek V4.1 Flash, Large 4 and Voxtral 3, '
        'exactly the models Mistral FTUE installs', () {
      final profile = ProfileSeedingService.defaultProfiles.singleWhere(
        (p) => p.id == profileMistralEuId,
      );

      expect(profile.thinkingModelId, 'deepseek-v4-1-flash-1017');
      expect(profile.imageRecognitionModelId, 'deepseek-v4-1-flash-1017');
      expect(profile.thinkingHighEndModelId, 'mistral-large-4-0');
      expect(profile.transcriptionModelId, 'voxtral-mini-transcribe-3-0');
      expect(profile.speechModelId, 'voxtral-mini-tts-3-0');
      expect(profile.imageGenerationModelId, isNull);
      // Every bound slot must have an FTUE-installed row behind it, or the
      // slot dangles right after onboarding.
      expect(
        {
          profile.thinkingModelId,
          profile.thinkingHighEndModelId,
          profile.imageRecognitionModelId,
          profile.transcriptionModelId,
          profile.speechModelId,
        },
        {
          ftueMistralThinkingModelId,
          ftueMistralHighEndThinkingModelId,
          ftueMistralTranscriptionModelId,
          ftueMistralSpeechModelId,
        },
      );
    });

    test('Mistral (EU) and Lotti AI read aloud with Voxtral TTS 3; other '
        'profiles name no read-aloud model', () async {
      final capturedConfigs = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        capturedConfigs.add(invocation.positionalArguments.first as AiConfig);
      });

      await service.seedDefaults();

      final profiles = capturedConfigs.whereType<AiConfigInferenceProfile>();
      final mistral = profiles.singleWhere((p) => p.id == profileMistralEuId);
      expect(mistral.speechModelId, 'voxtral-mini-tts-3-0');
      expect(mistral.transcriptionModelId, 'voxtral-mini-transcribe-3-0');
      // Everywhere else read-aloud stays on the on-device voice.
      expect(
        profiles
            .where(
              (p) => p.id != profileMistralEuId && p.id != profileLottiId,
            )
            .map(
              (p) => p.speechModelId,
            ),
        everyElement(isNull),
      );
    });

    test("Lotti AI is Mistral's line-up, every slot of it a model the account "
        'may use', () {
      AiConfigInferenceProfile seeded(String id) =>
          ProfileSeedingService.defaultProfiles.singleWhere((p) => p.id == id);
      final account = seeded(profileLottiId);
      final mistral = seeded(profileMistralEuId);

      expect(
        account.copyWith(id: mistral.id, name: mistral.name),
        mistral.copyWith(createdAt: account.createdAt),
      );
      expect(
        lottiAiModels.map((model) => model.providerModelId),
        containsAll(<String?>{
          account.thinkingModelId,
          account.thinkingHighEndModelId,
          account.imageRecognitionModelId,
          account.transcriptionModelId,
          account.speechModelId,
        }),
      );
    });

    test('local power profile has correct configuration', () async {
      final capturedConfigs = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        capturedConfigs.add(
          invocation.positionalArguments.first as AiConfig,
        );
      });

      await service.seedDefaults();

      final powerProfile = capturedConfigs
          .whereType<AiConfigInferenceProfile>()
          .where((p) => p.id == profileLocalPowerId)
          .first;

      expect(powerProfile.desktopOnly, isTrue);
      expect(powerProfile.name, 'Local Power (oMLX)');
      expect(powerProfile.thinkingModelId, omlxRecommendedMultimodalModelId);
      expect(
        powerProfile.imageRecognitionModelId,
        omlxRecommendedMultimodalModelId,
      );
      expect(
        powerProfile.transcriptionModelId,
        omlxWhisperLargeV3TurboModelId,
      );
      expect(
        powerProfile.skillAssignments.map((a) => a.skillId),
        containsAll([
          skillTranscribeContextId,
          skillImageAnalysisContextId,
        ]),
      );
      expect(powerProfile.isDefault, isFalse);
    });

    test(
      'Melious profile wires GLM 5.2 thinking, Kimi K3 high-end and vision, '
      'Flux Klein, and Whisper Large v3',
      () async {
        final capturedConfigs = <AiConfig>[];
        when(
          () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
        ).thenAnswer((invocation) async {
          capturedConfigs.add(
            invocation.positionalArguments.first as AiConfig,
          );
        });

        await service.seedDefaults();

        final meliousProfile = capturedConfigs
            .whereType<AiConfigInferenceProfile>()
            .where((p) => p.id == profileMeliousId)
            .first;

        expect(meliousProfile.name, 'Melious.ai');
        expect(
          meliousProfile.thinkingModelId,
          meliousGlm52ModelId,
        );
        expect(
          meliousProfile.thinkingHighEndModelId,
          meliousKimiK3ModelId,
        );
        expect(
          meliousProfile.imageRecognitionModelId,
          meliousKimiK3ModelId,
        );
        expect(
          meliousProfile.transcriptionModelId,
          meliousWhisperLargeV3ModelId,
        );
        expect(
          meliousProfile.imageGenerationModelId,
          meliousFlux2Klein9BModelId,
        );
        expect(meliousProfile.isDefault, isTrue);
        expect(
          meliousProfile.seedGeneration,
          meliousProfileSeedGeneration2,
          reason:
              'a freshly seeded profile is already current, so the '
              'generation-2 migration must never reconsider it',
        );
      },
    );

    test('local Gemma 4 oMLX profile has correct configuration', () async {
      final capturedConfigs = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        capturedConfigs.add(
          invocation.positionalArguments.first as AiConfig,
        );
      });

      await service.seedDefaults();

      final gemmaProfile = capturedConfigs
          .whereType<AiConfigInferenceProfile>()
          .where((p) => p.id == profileLocalGemmaOmlxId)
          .first;

      expect(gemmaProfile.desktopOnly, isTrue);
      expect(gemmaProfile.name, 'Local Gemma 4 (oMLX)');
      expect(
        gemmaProfile.thinkingModelId,
        omlxGemma426BA4BItQatMlx4BitModelId,
      );
      expect(
        gemmaProfile.imageRecognitionModelId,
        omlxGemma426BA4BItQatMlx4BitModelId,
      );
      expect(
        gemmaProfile.transcriptionModelId,
        omlxWhisperLargeV3TurboModelId,
      );
      expect(
        gemmaProfile.skillAssignments.map((a) => a.skillId),
        containsAll([
          skillTranscribeContextId,
          skillImageAnalysisContextId,
        ]),
      );
      expect(gemmaProfile.isDefault, isFalse);
    });

    test('local profile is marked as desktopOnly', () async {
      final capturedConfigs = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        capturedConfigs.add(
          invocation.positionalArguments.first as AiConfig,
        );
      });

      await service.seedDefaults();

      final localProfile = capturedConfigs
          .whereType<AiConfigInferenceProfile>()
          .where((p) => p.id == profileLocalId)
          .first;

      expect(localProfile.desktopOnly, isTrue);
      expect(localProfile.name, 'Local (Ollama)');
      expect(localProfile.thinkingModelId, 'qwen3.5:9b');
    });

    test(
      'all default profiles are marked as isDefault except opt-in ones',
      () async {
        final capturedConfigs = <AiConfig>[];
        when(
          () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
        ).thenAnswer((invocation) async {
          capturedConfigs.add(
            invocation.positionalArguments.first as AiConfig,
          );
        });

        await service.seedDefaults();

        for (final config in capturedConfigs) {
          final profile = config as AiConfigInferenceProfile;
          if (profile.id == profileLocalPowerId ||
              profile.id == profileLocalGemmaOmlxId ||
              profile.id == profileLocalGemmaPowerId) {
            // Power profiles are opt-in (require large models).
            expect(
              profile.isDefault,
              isFalse,
              reason: '${profile.name} should be opt-in',
            );
          } else {
            expect(
              profile.isDefault,
              isTrue,
              reason: '${profile.name} isDefault',
            );
          }
        }
      },
    );

    test('the TinyASR profile transcribes automatically and asks nothing '
        'else of its model', () {
      final profile = ProfileSeedingService.defaultProfiles.singleWhere(
        (p) => p.id == profileTinyAsrId,
      );
      expect(profile.transcriptionModelId, 'tinyasr');
      expect(profile.imageRecognitionModelId, isNull);
      expect(profile.skillAssignments, const [
        SkillAssignment(skillId: skillTranscribeId, automate: true),
      ]);
      expect(
        ProfileSeedingService.providerTypeByProfileId[profileTinyAsrId],
        InferenceProviderType.tinyAsr,
      );
    });

    test('all default profiles have skillAssignments', () async {
      final capturedConfigs = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        capturedConfigs.add(
          invocation.positionalArguments.first as AiConfig,
        );
      });

      await service.seedDefaults();

      for (final config in capturedConfigs) {
        final profile = config as AiConfigInferenceProfile;
        // Power profiles have no skill assignments (opt-in profiles).
        if (profile.id == profileLocalGemmaPowerId) continue;
        expect(
          profile.skillAssignments,
          isNotEmpty,
          reason: '${profile.name} skillAssignments',
        );
      }
    });

    test(
      'Gemini Flash has transcription and image analysis assignments',
      () async {
        final capturedConfigs = <AiConfig>[];
        when(
          () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
        ).thenAnswer((invocation) async {
          capturedConfigs.add(
            invocation.positionalArguments.first as AiConfig,
          );
        });

        await service.seedDefaults();

        final geminiFlash = capturedConfigs
            .whereType<AiConfigInferenceProfile>()
            .firstWhere((p) => p.id == profileGeminiFlashId);

        final skillIds = geminiFlash.skillAssignments
            .map((a) => a.skillId)
            .toSet();
        expect(skillIds, contains(skillTranscribeContextId));
        expect(skillIds, contains(skillImageAnalysisContextId));
      },
    );

    test('Local (Ollama) has only image analysis assignment', () async {
      final capturedConfigs = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        capturedConfigs.add(
          invocation.positionalArguments.first as AiConfig,
        );
      });

      await service.seedDefaults();

      final localProfile = capturedConfigs
          .whereType<AiConfigInferenceProfile>()
          .firstWhere((p) => p.id == profileLocalId);

      expect(localProfile.skillAssignments, hasLength(1));
      expect(
        localProfile.skillAssignments.first.skillId,
        skillImageAnalysisContextId,
      );
    });
  });

  group('provider-gated seeding', () {
    test('seeds nothing when no providers exist', () async {
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => const <AiConfig>[]);

      await service.seedDefaults();

      verifyNever(() => mockRepo.saveConfig(any()));
    });

    test('seeds only the profiles of the one usable provider type', () async {
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => _usableProvidersFor([InferenceProviderType.melious]),
      );
      final captured = <AiConfig>[];
      when(
        () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
      ).thenAnswer((invocation) async {
        captured.add(invocation.positionalArguments.first as AiConfig);
      });

      await service.seedDefaults();

      // Melious is the one provider type that seeds more than one profile:
      // the standard stack and the cheap-thinking Flash variant. Nothing of
      // any other provider type may appear.
      expect(captured.map((c) => c.id), [
        profileMeliousId,
        profileMeliousFlashId,
      ]);
    });

    test(
      'the Melious Flash profile thinks and sees on DeepSeek V4.1 Flash',
      () {
        final flash = ProfileSeedingService.defaultProfiles.firstWhere(
          (profile) => profile.id == profileMeliousFlashId,
        );
        expect(flash.thinkingModelId, meliousDeepseekV41Flash1017ModelId);
        expect(
          flash.imageRecognitionModelId,
          meliousDeepseekV41Flash1017ModelId,
        );
        expect(flash.thinkingHighEndModelId, meliousKimiK3ModelId);
        expect(
          meliousModels.map((model) => model.providerModelId),
          contains(meliousDeepseekV41Flash1017ModelId),
        );
      },
    );

    test(
      'a draft provider without an API key does not open the gate',
      () async {
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => [
            AiTestDataFactory.createTestProvider(
              id: 'melious-draft',
              type: InferenceProviderType.melious,
              apiKey: '',
            ),
          ],
        );

        await service.seedDefaults();

        verifyNever(() => mockRepo.saveConfig(any()));
      },
    );

    test(
      'a keyless local provider with a base URL opens the Ollama gate',
      () async {
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => _usableProvidersFor([InferenceProviderType.ollama]),
        );
        final captured = <AiConfig>[];
        when(
          () => mockRepo.saveConfig(captureAny(that: isA<AiConfig>())),
        ).thenAnswer((invocation) async {
          captured.add(invocation.positionalArguments.first as AiConfig);
        });

        await service.seedDefaults();

        expect(captured.map((c) => c.id).toSet(), {
          profileLocalId,
          profileLocalGemmaId,
          profileLocalGemmaPowerId,
        });
      },
    );

    test('every default profile template has a provider-type mapping', () {
      expect(
        ProfileSeedingService.providerTypeByProfileId.keys.toSet(),
        ProfileSeedingService.defaultProfiles.map((p) => p.id).toSet(),
      );
    });
  });

  group('removeOrphanedDefaultSeeds', () {
    AiConfigInferenceProfile templateFor(String id) =>
        ProfileSeedingService.defaultProfiles.firstWhere((p) => p.id == id);

    test(
      'removes an untouched seed whose provider type has no usable provider',
      () async {
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => _usableProvidersFor([InferenceProviderType.gemini]),
        );
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => [templateFor(profileMeliousId)]);

        await service.removeOrphanedDefaultSeeds();

        verify(
          () => mockRepo.hardDeleteConfig(profileMeliousId, fromSync: true),
        ).called(1);
      },
    );

    test('keeps the seed while a usable same-type provider exists', () async {
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => _usableProvidersFor([InferenceProviderType.melious]),
      );
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProfile,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => [templateFor(profileMeliousId)]);

      await service.removeOrphanedDefaultSeeds();

      verifyNever(
        () => mockRepo.hardDeleteConfig(
          any(),
          fromSync: any(named: 'fromSync'),
        ),
      );
    });

    for (final (edit, touch)
        in <
          (
            String,
            AiConfigInferenceProfile Function(AiConfigInferenceProfile),
          )
        >[
          ('a renamed seed', (p) => p.copyWith(name: 'My cloud profile')),
          (
            'a seed with an audio post-processing model chosen',
            (p) => p.copyWith(audioPostProcessingModelId: 'chosen-model'),
          ),
        ]) {
      test('keeps $edit — user-touched rows are never removed', () async {
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => const <AiConfig>[]);
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => [touch(templateFor(profileMeliousId))]);

        await service.removeOrphanedDefaultSeeds();

        verifyNever(
          () => mockRepo.hardDeleteConfig(
            any(),
            fromSync: any(named: 'fromSync'),
          ),
        );
      });
    }

    test(
      'keeps a seed rewired to a usable provider of another type',
      () async {
        // Anthropic has no usable provider, but the user pointed the
        // transcription slot at a model row owned by a usable Gemini
        // provider — the profile can still serve requests, so it stays.
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => _usableProvidersFor([InferenceProviderType.gemini]),
        );
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.model,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => [
            AiTestDataFactory.createTestModel(
              id: 'gemini-flash-row',
              providerModelId: 'models/gemini-3-flash-preview',
              inferenceProviderId: 'provider-gemini',
            ),
          ],
        );
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => [
            templateFor(
              profileAnthropicId,
            ).copyWith(transcriptionModelId: 'gemini-flash-row'),
          ],
        );

        await service.removeOrphanedDefaultSeeds();

        verifyNever(
          () => mockRepo.hardDeleteConfig(
            any(),
            fromSync: any(named: 'fromSync'),
          ),
        );
      },
    );

    test(
      'removes the legacy-named Local Power seed when oMLX is gone',
      () async {
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProvider,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => const <AiConfig>[]);
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer(
          (_) async => [
            templateFor(
              profileLocalPowerId,
            ).copyWith(name: 'Local Power (Ollama)'),
          ],
        );

        await service.removeOrphanedDefaultSeeds();

        verify(
          () => mockRepo.hardDeleteConfig(profileLocalPowerId, fromSync: true),
        ).called(1);
      },
    );

    test('keeps seeds with any user-touched metadata', () async {
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => const <AiConfig>[]);
      final template = templateFor(profileMeliousId);
      final touchedVariants = <String, AiConfigInferenceProfile>{
        'description': template.copyWith(description: 'my notes'),
        'pinnedHostId': template.copyWith(pinnedHostId: 'host-1'),
        'isDefault': template.copyWith(isDefault: false),
        'desktopOnly': template.copyWith(desktopOnly: true),
      };

      for (final entry in touchedVariants.entries) {
        when(
          () => mockRepo.getConfigsByType(
            AiConfigType.inferenceProfile,
            includeDeleted: any(named: 'includeDeleted'),
          ),
        ).thenAnswer((_) async => [entry.value]);

        await service.removeOrphanedDefaultSeeds();

        verifyNever(
          () => mockRepo.hardDeleteConfig(
            any(),
            fromSync: any(named: 'fromSync'),
          ),
        );
      }
    });

    test('never touches user-created (non-template) profiles', () async {
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProvider,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => const <AiConfig>[]);
      when(
        () => mockRepo.getConfigsByType(
          AiConfigType.inferenceProfile,
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (_) async => [
          AiTestDataFactory.createTestProfile(
            id: 'user-profile',
            name: 'Mine',
            description: null,
          ),
        ],
      );

      await service.removeOrphanedDefaultSeeds();

      verifyNever(
        () => mockRepo.hardDeleteConfig(
          any(),
          fromSync: any(named: 'fromSync'),
        ),
      );
    });
  });

  group('hasSlotForSkillType (slot matrix)', () {
    // Model rows backing every slot value used below, so the matrix tests
    // slot *presence* while the resolution-specific cases live in the
    // 'ProfileSeedingService.hasSlotForSkillType' group.
    final slotModels = [
      for (final id in ['thinking-model', 'tm', 'irm', 'igm'])
        AiTestDataFactory.createTestModel(id: id, providerModelId: 'w-$id'),
    ];

    AiConfigInferenceProfile buildProfile({
      String? transcriptionModelId,
      String? imageRecognitionModelId,
      String? imageGenerationModelId,
    }) => AiConfig.inferenceProfile(
      id: 'profile-slots',
      name: 'Slots',
      thinkingModelId: 'thinking-model',
      transcriptionModelId: transcriptionModelId,
      imageRecognitionModelId: imageRecognitionModelId,
      imageGenerationModelId: imageGenerationModelId,
      createdAt: DateTime(2026),
    ) as AiConfigInferenceProfile;

    test('every skill type maps to exactly its required model slot', () {
      final empty = buildProfile();
      final full = buildProfile(
        transcriptionModelId: 'tm',
        imageRecognitionModelId: 'irm',
        imageGenerationModelId: 'igm',
      );

      const expectedWithEmpty = {
        SkillType.transcription: false,
        SkillType.imageAnalysis: false,
        SkillType.imageGeneration: false,
        // Thinking-model-backed skills are always available.
        SkillType.promptGeneration: true,
        SkillType.imagePromptGeneration: true,
        SkillType.audioSummary: true,
      };
      for (final skillType in SkillType.values) {
        expect(
          ProfileSeedingService.hasSlotForSkillType(
            empty,
            skillType,
            slotModels,
          ),
          expectedWithEmpty[skillType],
          reason: 'empty profile, $skillType',
        );
        expect(
          ProfileSeedingService.hasSlotForSkillType(
            full,
            skillType,
            slotModels,
          ),
          isTrue,
          reason: 'fully-slotted profile, $skillType',
        );
      }

      // Each slot gates only its own skill type.
      expect(
        ProfileSeedingService.hasSlotForSkillType(
          buildProfile(imageGenerationModelId: 'igm'),
          SkillType.imageGeneration,
          slotModels,
        ),
        isTrue,
      );
      expect(
        ProfileSeedingService.hasSlotForSkillType(
          buildProfile(imageGenerationModelId: 'igm'),
          SkillType.transcription,
          slotModels,
        ),
        isFalse,
      );
    });
  });
}
