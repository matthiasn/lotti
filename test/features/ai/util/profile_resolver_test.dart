import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../agents/test_utils.dart';
import 'profile_resolver_test_helpers.dart';

void main() {
  late MockAiConfigRepository mockAiConfig;
  late ProfileResolver resolver;

  setUpAll(() {
    registerFallbackValue(AiConfigType.model);
  });

  setUp(() {
    mockAiConfig = MockAiConfigRepository();
    resolver = ProfileResolver(
      aiConfigRepository: mockAiConfig,
      domainLogger: MockDomainLogger(),
    );
  });

  /// Stubs model lookup and provider resolution for the given [modelId].
  void stubModelResolution({
    String modelId = 'models/gemini-3-flash-preview',
    String providerId = 'provider-1',
    String apiKey = 'test-key',
  }) {
    when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
      (_) async => [
        testAiModel(
          providerModelId: modelId,
          inferenceProviderId: providerId,
        ),
      ],
    );
    when(() => mockAiConfig.getConfigById(providerId)).thenAnswer(
      (_) async => testInferenceProvider(id: providerId, apiKey: apiKey),
    );
  }

  /// Stubs a profile lookup by ID.
  void stubProfile(AiConfigInferenceProfile profile) {
    when(
      () => mockAiConfig.getConfigById(profile.id),
    ).thenAnswer((_) async => profile);
  }

  for (final chatState in [
    'unset',
    'available',
    'missing-model',
    'missing-provider',
  ]) {
    test(
      'chat slot $chatState preserves independent agent overrides',
      () async {
        final thinking = testAiModel(
          id: 'thinking-row',
          providerModelId: 'thinking-native',
          inferenceProviderId: 'agent-provider',
        );
        final override = testAiModel(
          id: 'override-row',
          providerModelId: 'override-native',
          inferenceProviderId: 'agent-provider',
        );
        final chat = testAiModel(
          id: 'chat-row',
          providerModelId: 'chat-native',
          inferenceProviderId: 'chat-provider',
        );
        final profile = testInferenceProfile(
          id: 'profile',
          thinkingModelId: thinking.id,
        ).copyWith(chatModelId: chatState == 'unset' ? null : chat.id);
        final configs = <String, AiConfig>{
          profile.id: profile,
          thinking.id: thinking,
          override.id: override,
          if (chatState != 'missing-model') chat.id: chat,
          'agent-provider': testInferenceProvider(id: 'agent-provider'),
          if (chatState != 'missing-provider')
            'chat-provider': testInferenceProvider(id: 'chat-provider'),
        };
        when(
          () => mockAiConfig.getConfigById(any()),
        ).thenAnswer((call) async => configs[call.positionalArguments.first]);
        when(
          () => mockAiConfig.getConfigsByType(AiConfigType.model),
        ).thenAnswer(
          (_) async => configs.values.whereType<AiConfigModel>().toList(),
        );
        final setup = await resolver.resolveSetup(
          const AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            baseProfileId: 'profile',
            thinkingModelOverrideId: 'override-row',
          ),
        );
        final resolved = setup.profile!;
        expect(setup.status, AgentSetupResolutionStatus.resolved);
        expect(resolved.thinkingModelId, 'override-native');
        expect(resolved.chatModelUnavailable, chatState.startsWith('missing'));
        if (chatState == 'available') {
          expect(resolved.chatModelId, 'chat-native');
          expect(resolved.chatModel, chat);
          expect(resolved.chatProvider?.id, 'chat-provider');
        } else if (chatState == 'unset') {
          expect(resolved.effectiveChatModelId, 'override-native');
          expect(resolved.effectiveChatModel, override);
          expect(resolved.effectiveChatProvider.id, 'agent-provider');
        }
      },
    );
  }

  for (final slotState in [
    'unset',
    'available',
    'missing-model',
    'missing-provider',
  ]) {
    test(
      'audio post-processing slot $slotState resolves on its own route, '
      'falls back to thinking only when unset, and flags an unresolvable one',
      () async {
        final thinking = testAiModel(
          id: 'thinking-row',
          providerModelId: 'thinking-native',
          inferenceProviderId: 'thinking-provider',
        );
        final postProcessing = testAiModel(
          id: 'post-row',
          providerModelId: 'post-native',
          inferenceProviderId: 'post-provider',
        );
        final profile =
            testInferenceProfile(
              id: 'profile',
              thinkingModelId: thinking.id,
            ).copyWith(
              audioPostProcessingModelId: slotState == 'unset'
                  ? null
                  : postProcessing.id,
            );
        final configs = <String, AiConfig>{
          profile.id: profile,
          thinking.id: thinking,
          if (slotState != 'missing-model') postProcessing.id: postProcessing,
          'thinking-provider': testInferenceProvider(id: 'thinking-provider'),
          if (slotState != 'missing-provider')
            'post-provider': testInferenceProvider(id: 'post-provider'),
        };
        when(
          () => mockAiConfig.getConfigById(any()),
        ).thenAnswer((call) async => configs[call.positionalArguments.first]);
        when(
          () => mockAiConfig.getConfigsByType(AiConfigType.model),
        ).thenAnswer(
          (_) async => configs.values.whereType<AiConfigModel>().toList(),
        );

        final resolved = (await resolver.resolveByProfileId('profile'))!;

        expect(
          resolved.audioPostProcessingModelUnavailable,
          slotState.startsWith('missing'),
        );
        if (slotState == 'available') {
          expect(resolved.effectiveAudioPostProcessingModelId, 'post-native');
          expect(resolved.effectiveAudioPostProcessingModel, postProcessing);
          expect(
            resolved.effectiveAudioPostProcessingProvider.id,
            'post-provider',
          );
        } else {
          expect(resolved.audioPostProcessingModelId, isNull);
          expect(
            resolved.effectiveAudioPostProcessingModelId,
            'thinking-native',
          );
        }
      },
    );
  }

  for (final slotState in [
    'unset',
    'available',
    'missing-model',
    'missing-provider',
  ]) {
    test('speech slot $slotState resolves on its own route and never borrows '
        'the thinking model', () async {
      final thinking = testAiModel(
        id: 'thinking-row',
        providerModelId: 'thinking-native',
        inferenceProviderId: 'thinking-provider',
      );
      final speech = testAiModel(
        id: 'speech-row',
        providerModelId: 'voxtral-mini-tts-3-0',
        inferenceProviderId: 'speech-provider',
      );
      final profile = testInferenceProfile(
        id: 'profile',
        thinkingModelId: thinking.id,
      ).copyWith(speechModelId: slotState == 'unset' ? null : speech.id);
      final configs = <String, AiConfig>{
        profile.id: profile,
        thinking.id: thinking,
        if (slotState != 'missing-model') speech.id: speech,
        'thinking-provider': testInferenceProvider(id: 'thinking-provider'),
        if (slotState != 'missing-provider')
          'speech-provider': testInferenceProvider(id: 'speech-provider'),
      };
      when(
        () => mockAiConfig.getConfigById(any()),
      ).thenAnswer((call) async => configs[call.positionalArguments.first]);
      when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => configs.values.whereType<AiConfigModel>().toList(),
      );

      final resolved = (await resolver.resolveByProfileId('profile'))!;

      if (slotState == 'available') {
        expect(resolved.speechModelId, 'voxtral-mini-tts-3-0');
        expect(resolved.speechModel, speech);
        expect(resolved.speechProvider?.id, 'speech-provider');
      } else {
        expect(resolved.speechModelId, isNull);
        expect(resolved.speechModel, isNull);
        expect(resolved.speechProvider, isNull);
      }
      // The profile itself still resolves: speech is optional.
      expect(resolved.thinkingModelId, 'thinking-native');
    });
  }

  group('ProfileResolver', () {
    test(
      'standalone agents use Settings default and preserve explicit routes',
      () async {
        stubModelResolution(modelId: 'chosen-model');
        stubProfile(
          testInferenceProfile(id: 'default', thinkingModelId: 'chosen-model'),
        );
        when(
          mockAiConfig.getDefaultProfileId,
        ).thenAnswer((_) async => 'default');
        final fallback = await resolver.resolveStandalone(
          agentConfig: const AgentConfig(),
          legacyModelId: 'glm-5.2',
        );
        expect(fallback.profile?.thinkingModelId, 'chosen-model');
        expect(fallback.source, AgentSetupResolutionSource.baseProfile);
        stubProfile(
          testInferenceProfile(id: 'explicit', thinkingModelId: 'chosen-model'),
        );
        clearInteractions(mockAiConfig);
        final explicit = await resolver.resolveStandalone(
          agentConfig: const AgentConfig(profileId: 'explicit'),
          legacyModelId: 'glm-5.2',
        );
        expect(explicit.source, AgentSetupResolutionSource.legacyAgentProfile);
        verifyNever(mockAiConfig.getDefaultProfileId);
        final disabled = await resolver.resolveStandalone(
          agentConfig: const AgentConfig(
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.disabled,
              origin: AgentInferenceSetupOrigin.user,
            ),
          ),
          legacyModelId: 'glm-5.2',
        );
        expect(disabled.status, AgentSetupResolutionStatus.disabled);
        verifyNever(mockAiConfig.getDefaultProfileId);
      },
    );

    group('a profile whose thinking slot names an on-device speech model', () {
      setUp(() {
        when(() => mockAiConfig.getConfigsByType(AiConfigType.model))
            .thenAnswer(
              (_) async => [
                testAiModel(
                  id: 'speech-row',
                  providerModelId: 'tinyasr',
                  inferenceProviderId: 'speech',
                ),
                testAiModel(
                  id: 'built-in',
                  providerModelId: 'glm-5.2',
                  inferenceProviderId: 'cloud',
                ),
              ],
            );
        when(() => mockAiConfig.getConfigById('speech')).thenAnswer(
          (_) async => testInferenceProvider(
            id: 'speech',
            apiKey: '',
            inferenceProviderType: InferenceProviderType.tinyAsr,
          ),
        );
        when(
          () => mockAiConfig.getConfigById('cloud'),
        ).thenAnswer((_) async => testInferenceProvider(id: 'cloud'));
        stubProfile(
          testInferenceProfile(
            id: 'speech-only',
            thinkingModelId: 'speech-row',
            transcriptionModelId: 'speech-row',
          ),
        );
        when(
          mockAiConfig.getDefaultProfileId,
        ).thenAnswer((_) async => 'speech-only');
      });

      test(
        'resolves for a caller that transcribes, and for no other',
        () async {
          for (final resolve in [
            ({bool allow = false}) => resolver.resolveByProfileId(
              'speech-only',
              allowSpeechOnly: allow,
            ),
            ({bool allow = false}) =>
                resolver.resolveDefaultProfile(allowSpeechOnly: allow),
          ]) {
            expect(await resolve(), isNull);
            final speech = await resolve(allow: true);
            expect(speech?.transcriptionModelId, 'tinyasr');
            expect(speech?.canThink, isFalse);
            // Nothing summarizes or corrects on it either.
            expect(speech?.transcriptCorrectionRoute, isNull);
          }
        },
      );

      test('as the Settings default leaves a standalone agent its built-in '
          'model', () async {
        final result = await resolver.resolveStandalone(
          agentConfig: const AgentConfig(),
          legacyModelId: 'glm-5.2',
        );
        expect(result.status, AgentSetupResolutionStatus.resolved);
        expect(result.profile?.thinkingModelId, 'glm-5.2');
        expect(result.profile?.canThink, isTrue);
      });
    });

    test(
      'missing selected Settings default never switches to the built-in model',
      () async {
        stubModelResolution(modelId: 'glm-5.2');
        when(
          mockAiConfig.getDefaultProfileId,
        ).thenAnswer((_) async => 'missing');
        when(
          () => mockAiConfig.getConfigById('missing'),
        ).thenAnswer((_) async => null);
        final result = await resolver.resolveStandalone(
          agentConfig: const AgentConfig(),
          legacyModelId: 'glm-5.2',
        );
        expect(result.status, AgentSetupResolutionStatus.broken);
        expect(result.profile, isNull);
        verifyNever(() => mockAiConfig.getConfigsByType(AiConfigType.model));
      },
    );

    test(
      'template agents without a usable legacy route use the Settings default',
      () async {
        stubModelResolution(modelId: 'chosen-model');
        stubProfile(
          testInferenceProfile(id: 'default', thinkingModelId: 'chosen-model'),
        );
        when(
          mockAiConfig.getDefaultProfileId,
        ).thenAnswer((_) async => 'default');
        final result = await resolver.resolveDetailed(
          agentConfig: const AgentConfig(),
          template: makeTestTemplate(modelId: 'unavailable'),
          version: makeTestTemplateVersion(modelId: 'unavailable'),
        );
        expect(result.profile?.thinkingModelId, 'chosen-model');
        expect(result.source, AgentSetupResolutionSource.baseProfile);
      },
    );

    test('typed disabled setup blocks every legacy fallback', () async {
      final result = await resolver.resolveDetailed(
        agentConfig: const AgentConfig(
          profileId: 'legacy-agent-profile',
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.disabled,
            origin: AgentInferenceSetupOrigin.user,
          ),
        ),
        template: makeTestTemplate(profileId: 'legacy-template-profile'),
        version: makeTestTemplateVersion(profileId: 'legacy-version-profile'),
      );

      expect(result.status, AgentSetupResolutionStatus.disabled);
      expect(result.setupOrigin, AgentInferenceSetupOrigin.user);
      expect(result.profile, isNull);
      verifyNever(() => mockAiConfig.getConfigById(any()));
    });

    test(
      'typed direct model resolves by config id without a profile',
      () async {
        final model = testAiModel(
          id: 'model-config-id',
          providerModelId: 'provider-model-id',
        );
        when(
          () => mockAiConfig.getConfigById('model-config-id'),
        ).thenAnswer((_) async => model);
        when(
          () => mockAiConfig.getConfigById('provider-1'),
        ).thenAnswer((_) async => testInferenceProvider());

        final result = await resolver.resolveDetailed(
          agentConfig: const AgentConfig(
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.user,
              thinkingModelOverrideId: 'model-config-id',
            ),
          ),
          template: makeTestTemplate(),
          version: makeTestTemplateVersion(),
        );

        expect(result.status, AgentSetupResolutionStatus.resolved);
        expect(result.source, AgentSetupResolutionSource.directModel);
        expect(result.profile?.thinkingModelId, 'provider-model-id');
      },
    );

    test('direct model reports a missing selected base profile', () async {
      final model = testAiModel(
        id: 'model-config-id',
        providerModelId: 'provider-model-id',
      );
      when(
        () => mockAiConfig.getConfigById('missing-profile'),
      ).thenAnswer((_) async => null);
      when(
        () => mockAiConfig.getConfigById('model-config-id'),
      ).thenAnswer((_) async => model);
      when(
        () => mockAiConfig.getConfigById('provider-1'),
      ).thenAnswer((_) async => testInferenceProvider());

      final result = await resolver.resolveDetailed(
        agentConfig: const AgentConfig(
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            baseProfileId: 'missing-profile',
            thinkingModelOverrideId: 'model-config-id',
          ),
        ),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result.status, AgentSetupResolutionStatus.resolved);
      expect(result.source, AgentSetupResolutionSource.directModel);
      expect(result.profile?.thinkingModelId, 'provider-model-id');
    });

    test('typed direct model replaces only the base thinking slot', () async {
      final profile = testInferenceProfile(
        id: 'base-profile',
        thinkingModelId: 'missing-base-thinking',
        transcriptionModelId: 'transcription',
      );
      stubProfile(profile);
      when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => [
          testAiModel(
            id: 'transcription-model',
            providerModelId: 'transcription',
            inferenceProviderId: 'transcription-provider',
          ),
        ],
      );
      when(
        () => mockAiConfig.getConfigById('base-provider'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'base-provider'));
      when(
        () => mockAiConfig.getConfigById('transcription-provider'),
      ).thenAnswer(
        (_) async => testInferenceProvider(id: 'transcription-provider'),
      );
      final overrideModel = testAiModel(
        id: 'override-model',
        providerModelId: 'override-thinking',
        inferenceProviderId: 'override-provider',
      );
      when(
        () => mockAiConfig.getConfigById('override-model'),
      ).thenAnswer((_) async => overrideModel);
      when(
        () => mockAiConfig.getConfigById('override-provider'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'override-provider'));

      final result = await resolver.resolveDetailed(
        agentConfig: const AgentConfig(
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.categorySnapshot,
            baseProfileId: 'base-profile',
            thinkingModelOverrideId: 'override-model',
          ),
        ),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result.profile?.thinkingModelId, 'override-thinking');
      expect(result.profile?.transcriptionModelId, 'transcription');
      expect(result.setupOrigin, AgentInferenceSetupOrigin.categorySnapshot);
    });

    test('broken direct model visibly falls back to configured base', () async {
      final profile = testInferenceProfile(id: 'base-profile');
      stubProfile(profile);
      stubModelResolution();
      when(
        () => mockAiConfig.getConfigById('missing-override'),
      ).thenAnswer((_) async => null);

      final result = await resolver.resolveDetailed(
        agentConfig: const AgentConfig(
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            baseProfileId: 'base-profile',
            thinkingModelOverrideId: 'missing-override',
          ),
        ),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result.status, AgentSetupResolutionStatus.resolved);
      expect(result.source, AgentSetupResolutionSource.baseProfile);
    });

    test(
      'typed setup with no usable route is broken without legacy fallback',
      () async {
        when(
          () => mockAiConfig.getConfigById('missing-profile'),
        ).thenAnswer((_) async => null);

        final result = await resolver.resolveDetailed(
          agentConfig: const AgentConfig(
            inferenceSetup: AgentInferenceSetup(
              mode: AgentInferenceSetupMode.configured,
              origin: AgentInferenceSetupOrigin.templateSnapshot,
              baseProfileId: 'missing-profile',
            ),
          ),
          template: makeTestTemplate(),
          version: makeTestTemplateVersion(),
        );

        expect(result.status, AgentSetupResolutionStatus.broken);
        expect(result.profile, isNull);
        verifyNever(() => mockAiConfig.getConfigsByType(AiConfigType.model));
      },
    );

    test('resolves profile from agent config profileId', () async {
      final profile = testInferenceProfile(id: 'profile-agent');
      stubProfile(profile);
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-agent'),
        template: makeTestTemplate(profileId: 'profile-template'),
        version: makeTestTemplateVersion(profileId: 'profile-version'),
      );

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'models/gemini-3-flash-preview');
      // Verify it used the agent-level profileId, not the version or template.
      verify(() => mockAiConfig.getConfigById('profile-agent')).called(1);
    });

    test('falls back to version profileId when agent has none', () async {
      final profile = testInferenceProfile(id: 'profile-version');
      stubProfile(profile);
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(),
        template: makeTestTemplate(profileId: 'profile-template'),
        version: makeTestTemplateVersion(profileId: 'profile-version'),
      );

      expect(result, isNotNull);
      verify(() => mockAiConfig.getConfigById('profile-version')).called(1);
    });

    test('falls back to template profileId when version has none', () async {
      final profile = testInferenceProfile(id: 'profile-template');
      stubProfile(profile);
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(),
        template: makeTestTemplate(profileId: 'profile-template'),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      verify(() => mockAiConfig.getConfigById('profile-template')).called(1);
    });

    test('uses legacy modelId fallback when no profileId anywhere', () async {
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'models/gemini-3-flash-preview');
      // No profile lookup should have been made.
      verifyNever(() => mockAiConfig.getConfigById('profile-agent'));
    });

    test('falls back to legacy when profile not found', () async {
      when(
        () => mockAiConfig.getConfigById('profile-missing'),
      ).thenAnswer((_) async => null);
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-missing'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'models/gemini-3-flash-preview');
    });

    test('returns null when thinking model cannot be resolved', () async {
      final profile = testInferenceProfile(
        id: 'profile-bad',
        thinkingModelId: 'nonexistent-model',
      );
      stubProfile(profile);
      when(
        () => mockAiConfig.getConfigsByType(AiConfigType.model),
      ).thenAnswer((_) async => []);

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-bad'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNull);
    });

    test('resolves profile with all slots populated', () async {
      final profile = testInferenceProfile(
        id: 'profile-full',
        thinkingModelId: 'thinking-model',
        thinkingHighEndModelId: 'thinking-pro-model',
        imageRecognitionModelId: 'vision-model',
        transcriptionModelId: 'audio-model',
        imageGenerationModelId: 'image-gen-model',
      );
      stubProfile(profile);

      // Stub models and providers for each slot.
      when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => [
          testAiModel(
            id: 'm1',
            providerModelId: 'thinking-model',
            inferenceProviderId: 'p1',
          ),
          testAiModel(
            id: 'm1-pro',
            providerModelId: 'thinking-pro-model',
            inferenceProviderId: 'p1-pro',
          ),
          testAiModel(
            id: 'm2',
            providerModelId: 'vision-model',
            inferenceProviderId: 'p2',
          ),
          testAiModel(
            id: 'm3',
            providerModelId: 'audio-model',
            inferenceProviderId: 'p3',
          ),
          testAiModel(
            id: 'm4',
            providerModelId: 'image-gen-model',
            inferenceProviderId: 'p4',
          ),
        ],
      );
      when(
        () => mockAiConfig.getConfigById('p1'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'p1'));
      when(
        () => mockAiConfig.getConfigById('p1-pro'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'p1-pro'));
      when(
        () => mockAiConfig.getConfigById('p2'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'p2'));
      when(
        () => mockAiConfig.getConfigById('p3'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'p3'));
      when(
        () => mockAiConfig.getConfigById('p4'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'p4'));

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-full'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'thinking-model');
      expect(result.thinkingProvider.id, 'p1');
      expect(result.thinkingHighEndModelId, 'thinking-pro-model');
      expect(result.thinkingHighEndProvider, isNotNull);
      expect(result.thinkingHighEndProvider!.id, 'p1-pro');
      expect(result.imageRecognitionModelId, 'vision-model');
      expect(result.imageRecognitionProvider, isNotNull);
      expect(result.transcriptionModelId, 'audio-model');
      expect(result.transcriptionProvider, isNotNull);
      expect(result.imageGenerationModelId, 'image-gen-model');
      expect(result.imageGenerationProvider, isNotNull);
    });

    test('high-end thinking slot fails gracefully when not set', () async {
      final profile = testInferenceProfile(
        id: 'profile-no-highend',
        thinkingModelId: 'thinking-model',
      );
      stubProfile(profile);
      stubModelResolution(modelId: 'thinking-model');

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-no-highend'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.thinkingHighEndModelId, isNull);
      expect(result.thinkingHighEndProvider, isNull);
      // Fallback accessors should return regular thinking slot.
      expect(result.effectiveHighEndModelId, 'thinking-model');
    });

    test('non-thinking slots fail gracefully when model missing', () async {
      final profile = testInferenceProfile(
        id: 'profile-partial',
        thinkingModelId: 'thinking-model',
        imageRecognitionModelId: 'nonexistent-vision',
      );
      stubProfile(profile);

      when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => [
          testAiModel(
            providerModelId: 'thinking-model',
            inferenceProviderId: 'p1',
          ),
        ],
      );
      when(
        () => mockAiConfig.getConfigById('p1'),
      ).thenAnswer((_) async => testInferenceProvider(id: 'p1'));

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-partial'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'thinking-model');
      // Vision model wasn't found, so it should be null (non-fatal).
      expect(result.imageRecognitionProvider, isNull);
    });

    test('carries skill assignments through to resolved profile', () async {
      const assignments = [
        SkillAssignment(skillId: 'skill-transcribe-001', automate: true),
        SkillAssignment(skillId: 'skill-image-analysis-001'),
      ];

      final profile = testInferenceProfile(
        id: 'profile-skills',
        skillAssignments: assignments,
      );
      stubProfile(profile);
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-skills'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.skillAssignments, hasLength(2));
      expect(result.skillAssignments[0].skillId, 'skill-transcribe-001');
      expect(result.skillAssignments[0].automate, isTrue);
      expect(result.skillAssignments[1].skillId, 'skill-image-analysis-001');
      expect(result.skillAssignments[1].automate, isFalse);
    });

    test('legacy fallback has empty skill assignments', () async {
      stubModelResolution();

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.skillAssignments, isEmpty);
    });

    test('resolves local provider with empty API key', () async {
      final profile = testInferenceProfile(
        id: 'profile-local',
        thinkingModelId: 'qwen3.5:9b',
      );
      stubProfile(profile);

      when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => [
          testAiModel(
            providerModelId: 'qwen3.5:9b',
            inferenceProviderId: 'provider-local',
          ),
        ],
      );
      when(
        () => mockAiConfig.getConfigById('provider-local'),
      ).thenAnswer((_) async => testLocalInferenceProvider());

      final result = await resolver.resolve(
        agentConfig: const AgentConfig(profileId: 'profile-local'),
        template: makeTestTemplate(),
        version: makeTestTemplateVersion(),
      );

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'qwen3.5:9b');
      expect(
        result.thinkingProvider.inferenceProviderType,
        InferenceProviderType.ollama,
      );
    });
  });

  group('a setup that follows its category', () {
    // Two profiles on distinct thinking models, so the winner is visible in
    // the resolved route: the category's copy at creation (Melious Whisper
    // in the field) and what the category or Settings names today.
    late Map<String, AiConfig> configs;
    late Map<String, String?> categoryProfiles;
    late ProfileResolver following;

    AiConfigInferenceProfile profileOn(String id) =>
        testInferenceProfile(id: id, thinkingModelId: '$id-thinking');

    setUp(() {
      configs = {
        'provider': testInferenceProvider(id: 'provider'),
        for (final id in ['snapshot', 'current', 'settings-default']) ...{
          id: profileOn(id),
          '$id-thinking': testAiModel(
            id: '$id-thinking',
            providerModelId: '$id-native',
            inferenceProviderId: 'provider',
          ),
        },
      };
      categoryProfiles = {'family': 'current'};
      when(
        () => mockAiConfig.getConfigById(any()),
      ).thenAnswer((call) async => configs[call.positionalArguments.first]);
      when(
        () => mockAiConfig.getConfigsByType(AiConfigType.model),
      ).thenAnswer(
        (_) async => configs.values.whereType<AiConfigModel>().toList(),
      );
      when(
        mockAiConfig.getDefaultProfileId,
      ).thenAnswer((_) async => 'settings-default');
      following = ProfileResolver(
        aiConfigRepository: mockAiConfig,
        domainLogger: MockDomainLogger(),
        categoryProfileLookup: (categoryId) async =>
            categoryProfiles[categoryId],
      );
    });

    AgentInferenceSetup setup({
      AgentInferenceSetupOrigin origin =
          AgentInferenceSetupOrigin.categorySnapshot,
      String? thinkingModelOverrideId,
      AgentInferenceSetupMode mode = AgentInferenceSetupMode.configured,
    }) => AgentInferenceSetup(
      mode: mode,
      origin: origin,
      baseProfileId: 'snapshot',
      thinkingModelOverrideId: thinkingModelOverrideId,
      originEntityId: 'family',
    );

    test("runs on the category's profile as it is now, not the copy taken "
        'at creation', () async {
      final result = await following.resolveSetup(setup());

      expect(result.status, AgentSetupResolutionStatus.resolved);
      expect(result.profile?.profileId, 'current');
      expect(result.profile?.thinkingModelId, 'current-native');
      expect(result.source, AgentSetupResolutionSource.baseProfile);
      expect(result.setupOrigin, AgentInferenceSetupOrigin.categorySnapshot);
    });

    test('a later change to the category moves the agent on its next run, '
        'with no write to the agent', () async {
      final agentSetup = setup();
      expect(
        (await following.resolveSetup(agentSetup)).profile?.profileId,
        'current',
      );

      categoryProfiles['family'] = 'snapshot';

      expect(
        (await following.resolveSetup(agentSetup)).profile?.profileId,
        'snapshot',
      );
    });

    test('falls back to the Settings default when the category names no '
        'profile, or one that no longer resolves', () async {
      categoryProfiles['family'] = null;
      expect(
        (await following.resolveSetup(setup())).profile?.profileId,
        'settings-default',
      );

      categoryProfiles['family'] = 'deleted-profile';
      expect(
        (await following.resolveSetup(setup())).profile?.profileId,
        'settings-default',
      );
    });

    test('is broken, never the stale copy, when neither the category nor '
        'Settings name a profile that resolves', () async {
      categoryProfiles['family'] = null;
      when(mockAiConfig.getDefaultProfileId).thenAnswer((_) async => null);

      final result = await following.resolveSetup(setup());

      expect(result.status, AgentSetupResolutionStatus.broken);
      expect(result.profile, isNull);
    });

    test('an explicit choice on the agent outranks the category', () async {
      final userPicked = await following.resolveSetup(
        setup(origin: AgentInferenceSetupOrigin.user),
      );
      expect(userPicked.profile?.profileId, 'snapshot');

      final modelPicked = await following.resolveSetup(
        setup(thinkingModelOverrideId: 'settings-default-thinking'),
      );
      expect(modelPicked.source, AgentSetupResolutionSource.directModel);
      expect(modelPicked.profile?.thinkingModelId, 'settings-default-native');
    });

    test(
      'a disabled setup stays disabled whatever the category names',
      () async {
        final result = await following.resolveSetup(
          setup(mode: AgentInferenceSetupMode.disabled),
        );

        expect(result.status, AgentSetupResolutionStatus.disabled);
        expect(result.profile, isNull);
      },
    );

    test('resolveStandalone (goal agents) follows the category too', () async {
      final result = await following.resolveStandalone(
        agentConfig: AgentConfig(inferenceSetup: setup()),
        legacyModelId: 'unused',
      );

      expect(result.profile?.profileId, 'current');
    });

    test('a setup written for a category that named no profile follows it '
        'too: the Settings default, then the category once it names one, and '
        'the default alone without a category', () async {
      const bare = AgentInferenceSetup(
        mode: AgentInferenceSetupMode.configured,
        origin: AgentInferenceSetupOrigin.categorySnapshot,
        originEntityId: 'family',
      );
      categoryProfiles['family'] = null;
      expect(
        (await following.resolveSetup(bare)).profile?.profileId,
        'settings-default',
      );

      categoryProfiles['family'] = 'current';
      expect(
        (await following.resolveSetup(bare)).profile?.profileId,
        'current',
      );

      final noCategory = await following.resolveSetup(
        const AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.categorySnapshot,
        ),
      );
      expect(noCategory.profile?.profileId, 'settings-default');
    });

    test('without a category lookup the stored copy is used', () async {
      final result = await resolver.resolveSetup(setup());

      expect(result.profile?.profileId, 'snapshot');
    });
  });

  group('profile thinking levels', () {
    final thinking = testAiModel(
      id: 'thinking-row',
      providerModelId: 'deepseek-v4.1-flash-1017',
    );
    final highEnd = testAiModel(
      id: 'high-end-row',
      providerModelId: 'mistral-large-4-0',
    );
    final override = testAiModel(
      id: 'override-row',
      providerModelId: 'deepseek-v4.1-flash-1214',
    );
    final profile =
        testInferenceProfile(
          id: 'profile',
          thinkingModelId: thinking.id,
        ).copyWith(
          thinkingHighEndModelId: highEnd.id,
          imageRecognitionModelId: thinking.id,
          thinkingLevels: const {
            ProfileThinkingSlot.thinking: GeminiThinkingMode.high,
            ProfileThinkingSlot.thinkingHighEnd: GeminiThinkingMode.medium,
          },
        );

    setUp(() {
      final configs = <String, AiConfig>{
        profile.id: profile,
        thinking.id: thinking,
        highEnd.id: highEnd,
        override.id: override,
        'provider-1': testInferenceProvider(),
      };
      when(
        () => mockAiConfig.getConfigById(any()),
      ).thenAnswer((call) async => configs[call.positionalArguments.first]);
      when(() => mockAiConfig.getConfigsByType(AiConfigType.model)).thenAnswer(
        (_) async => configs.values.whereType<AiConfigModel>().toList(),
      );
    });

    test("put each slot's level on that slot's model", () async {
      final resolved = (await resolver.resolveByProfileId(profile.id))!;

      expect(
        resolved.thinkingModel?.geminiThinkingMode,
        GeminiThinkingMode.high,
      );
      expect(
        resolved.thinkingHighEndModel?.geminiThinkingMode,
        GeminiThinkingMode.medium,
      );
      // No level of its own: the same row, at the row's saved level.
      expect(resolved.imageRecognitionModel, thinking);
      // An empty chat slot runs on the thinking model, level included.
      expect(
        resolved.effectiveChatModel?.geminiThinkingMode,
        GeminiThinkingMode.high,
      );
    });

    test("leave an agent's own thinking model at its row's level", () async {
      final setup = await resolver.resolveSetup(
        AgentInferenceSetup(
          mode: AgentInferenceSetupMode.configured,
          origin: AgentInferenceSetupOrigin.user,
          baseProfileId: profile.id,
          thinkingModelOverrideId: override.id,
        ),
      );

      expect(setup.profile?.thinkingModel, override);
      expect(
        setup.profile?.thinkingHighEndModel?.geminiThinkingMode,
        GeminiThinkingMode.medium,
      );
    });
  });

  group('resolveByProfileId', () {
    test('resolves valid profile by ID', () async {
      final profile = testInferenceProfile(
        id: 'direct-profile',
        name: 'Penguin vision',
      );
      stubProfile(profile);
      stubModelResolution();

      final result = await resolver.resolveByProfileId('direct-profile');

      expect(result, isNotNull);
      expect(result!.thinkingModelId, 'models/gemini-3-flash-preview');
      // The route remembers which profile it came from, by id and by name,
      // so the output it produces can say so.
      expect(result.profileId, 'direct-profile');
      expect(result.profileName, 'Penguin vision');
      expect(result.agentId, isNull);
      verify(() => mockAiConfig.getConfigById('direct-profile')).called(1);
    });

    test('returns null when profile not found', () async {
      when(
        () => mockAiConfig.getConfigById('missing-profile'),
      ).thenAnswer((_) async => null);

      final result = await resolver.resolveByProfileId('missing-profile');

      expect(result, isNull);
    });

    test('returns null when profile is wrong type', () async {
      when(
        () => mockAiConfig.getConfigById('wrong-type'),
      ).thenAnswer(
        (_) async => testAiModel(
          id: 'wrong-type',
          providerModelId: 'some-model',
          inferenceProviderId: 'p1',
        ),
      );

      final result = await resolver.resolveByProfileId('wrong-type');

      expect(result, isNull);
    });

    test('carries skill assignments through', () async {
      const assignments = [
        SkillAssignment(skillId: 'skill-1', automate: true),
      ];
      final profile = testInferenceProfile(
        id: 'profile-with-skills',
        skillAssignments: assignments,
      );
      stubProfile(profile);
      stubModelResolution();

      final result = await resolver.resolveByProfileId('profile-with-skills');

      expect(result, isNotNull);
      expect(result!.skillAssignments, hasLength(1));
      expect(result.skillAssignments[0].automate, isTrue);
    });

    glados.Glados(
      glados.any.profileSlotScenario,
      glados.ExploreConfig(numRuns: 160),
    ).test(
      'matches generated profile slot resolution semantics',
      (scenario) async {
        when(
          () => mockAiConfig.getConfigsByType(AiConfigType.model),
        ).thenAnswer((_) async => scenario.models());
        when(
          () => mockAiConfig.getConfigById(any()),
        ).thenAnswer((invocation) async {
          final id = invocation.positionalArguments.single as String;
          return scenario.configById(id);
        });

        final result = await resolver.resolveByProfileId('generated-profile');

        if (!scenario.thinkingResolves) {
          expect(result, isNull, reason: '$scenario');
          return;
        }

        expect(result, isNotNull, reason: '$scenario');
        expect(result!.thinkingModelId, 'generated-thinking');
        expect(result.thinkingProvider.id, 'provider-thinking');
        expect(result.skillAssignments, hasLength(1));
        expect(result.skillAssignments.single.skillId, 'generated-skill');

        expect(
          result.thinkingHighEndModelId,
          scenario.highEndResolves ? 'generated-high-end' : isNull,
          reason: '$scenario',
        );
        expect(
          result.imageRecognitionModelId,
          scenario.visionResolves ? 'generated-vision' : isNull,
          reason: '$scenario',
        );
        expect(
          result.transcriptionModelId,
          scenario.transcriptionResolves ? 'generated-transcription' : isNull,
          reason: '$scenario',
        );
        expect(
          result.imageGenerationModelId,
          scenario.imageGenerationResolves
              ? 'generated-image-generation'
              : isNull,
          reason: '$scenario',
        );
      },
      tags: 'glados',
    );
  });
}
