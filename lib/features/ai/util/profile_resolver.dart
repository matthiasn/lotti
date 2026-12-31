import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/inference_provider_resolver.dart';
import 'package:lotti/services/domain_logging.dart';

const _logTag = 'ProfileResolver';

/// A category's current `defaultProfileId`, read from the journal's category
/// row — the one read every inheritance step agrees on: an agent that follows
/// its category, a recording's transcription profile, a subject's agent
/// created in the category.
Future<String?> Function(String categoryId) categoryDefaultProfileLookup(
  JournalDb journalDb,
) =>
    (categoryId) async =>
        (await journalDb.getCategoryById(categoryId))?.defaultProfileId;

/// Resolves the inference profile for an agent wake.
///
/// Typed inference setups are authoritative. Legacy agents select their first
/// configured profile id (agent, version, template), then try the legacy model,
/// then the device's Settings default. Standalone agents consult that default
/// before their built-in model, and use the built-in only when none was selected.
///
/// Only the thinking slot is fatal — if it cannot be resolved, `null` is
/// returned and the wake should be aborted. Other slots fail gracefully.
class ProfileResolver {
  const new({
    required this._aiConfigRepository,
    required this._domainLogger,
    this._categoryProfileLookup,
  });

  final AiConfigRepository _aiConfigRepository;

  /// Reads a category's current `defaultProfileId`, so a setup that follows
  /// its category ([AgentInferenceSetupFollowsCategory]) resolves what the
  /// category names at run time. Without it such a setup keeps the profile
  /// copied at creation.
  final Future<String?> Function(String categoryId)? _categoryProfileLookup;

  /// Receives the reasons a profile or model cannot be resolved.
  final DomainLogger _domainLogger;

  /// Resolve a [ResolvedProfile] for the given agent context.
  ///
  /// Returns `null` if the thinking slot cannot be resolved (missing model or
  /// provider), which should abort the wake.
  Future<ResolvedProfile?> resolve({
    required AgentConfig agentConfig,
    required AgentTemplateEntity template,
    required AgentTemplateVersionEntity version,
  }) async {
    final details = await resolveDetailed(
      agentConfig: agentConfig,
      template: template,
      version: version,
    );
    return details.profile;
  }

  /// Resolves both the effective profile and the configuration tier that won.
  ///
  /// Typed setups are authoritative and never fall through to unrelated
  /// template/legacy defaults. Null [AgentConfig.inferenceSetup] preserves the
  /// historic chain for synced agents created by older clients.
  Future<ResolvedAgentSetup> resolveDetailed({
    required AgentConfig agentConfig,
    required AgentTemplateEntity template,
    required AgentTemplateVersionEntity version,
  }) async {
    final setup = agentConfig.inferenceSetup;
    if (setup != null) {
      return resolveSetup(setup);
    }
    return _resolveLegacySetup(
      agentConfig: agentConfig,
      template: template,
      version: version,
    );
  }

  /// Resolves a [ResolvedProfile] directly from a [profileId].
  ///
  /// Unlike [resolve], this does not use the agent/template/version chain and
  /// has no legacy `modelId` fallback. Returns `null` if the profile cannot be
  /// found or the thinking slot cannot be resolved.
  ///
  /// A profile whose thinking slot names an on-device speech model, as the
  /// seeded TinyASR one does, can only transcribe. It counts as unresolvable
  /// unless [allowSpeechOnly] is set, which only a caller that transcribes
  /// may do ([ResolvedProfile.canThink]).
  Future<ResolvedProfile?> resolveByProfileId(
    String profileId, {
    bool allowSpeechOnly = false,
  }) async {
    final config = await _fetchProfile(profileId);
    if (config == null) return null;
    return _buildResolvedProfile(config, allowSpeechOnly: allowSpeechOnly);
  }

  /// Resolves the device's deliberately selected fallback profile, with
  /// [allowSpeechOnly] as in [resolveByProfileId].
  Future<ResolvedProfile?> resolveDefaultProfile({
    bool allowSpeechOnly = false,
  }) async {
    final id = await _aiConfigRepository.getDefaultProfileId();
    return id == null
        ? null
        : resolveByProfileId(id, allowSpeechOnly: allowSpeechOnly);
  }

  /// Resolves agents without templates: explicit setup/profile, Settings
  /// default, then the legacy built-in model only if no default that can think
  /// was selected.
  Future<ResolvedAgentSetup> resolveStandalone({
    required AgentConfig agentConfig,
    required String legacyModelId,
  }) async {
    final setup = agentConfig.inferenceSetup;
    if (setup != null) return resolveSetup(setup);
    final explicitId = agentConfig.profileId;
    if (explicitId != null) {
      final profile = await resolveByProfileId(explicitId);
      if (profile != null) {
        return _resolvedDetails(
          profile: profile,
          source: AgentSetupResolutionSource.legacyAgentProfile,
        );
      }
    }
    final defaultId = await _aiConfigRepository.getDefaultProfileId();
    if (defaultId != null) {
      final profile = await resolveByProfileId(defaultId);
      if (profile != null) {
        return _resolvedDetails(
          profile: profile,
          source: AgentSetupResolutionSource.baseProfile,
        );
      }
    }
    if (defaultId == null || await _isSpeechOnly(defaultId)) {
      final legacy = await _resolveFromModelId(legacyModelId);
      if (legacy != null) {
        return _resolvedDetails(
          profile: legacy,
          source: AgentSetupResolutionSource.legacyModel,
        );
      }
    }
    return const ResolvedAgentSetup(status: AgentSetupResolutionStatus.broken);
  }

  /// Whether [profileId] resolves, but only to transcribe.
  Future<bool> _isSpeechOnly(String profileId) async {
    final profile = await resolveByProfileId(profileId, allowSpeechOnly: true);
    return profile != null && !profile.canThink;
  }

  Future<ResolvedProfile?> _resolveFromProfile(
    String profileId, {
    ResolvedInferenceProvider? thinkingOverride,
  }) async {
    final config = await _fetchProfile(profileId);
    if (config == null) return null;
    return _buildResolvedProfile(config, thinkingOverride: thinkingOverride);
  }

  /// Resolves an authoritative agent setup without requiring a template.
  /// Disabled or broken setups never fall through to legacy/default routes.
  ///
  /// A configured setup that follows its category is resolved fresh on every
  /// call: the category's current profile, else the Settings default — never
  /// the copy taken at creation (see [_resolveCategoryOrDefault]).
  Future<ResolvedAgentSetup> resolveSetup(
    AgentInferenceSetup setup,
  ) async {
    if (setup.mode == AgentInferenceSetupMode.disabled) {
      return ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.disabled,
        setupOrigin: setup.origin,
      );
    }

    final categoryId = setup.originEntityId;
    final categoryLookup = _categoryProfileLookup;
    if (setup.followsCategory && categoryLookup != null) {
      return _resolveCategoryOrDefault(
        categoryId: categoryId,
        lookup: categoryLookup,
        setupOrigin: setup.origin,
      );
    }

    final overrideId = setup.thinkingModelOverrideId;
    final override = overrideId == null
        ? null
        : await resolveInferenceProviderForModelConfigId(
            modelConfigId: overrideId,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          );
    final baseProfile = setup.baseProfileId == null
        ? null
        : await _resolveFromProfile(
            setup.baseProfileId!,
            thinkingOverride: override,
          );

    if (override != null) {
      final profile =
          baseProfile?.withThinkingRoute(
            model: override.model,
            provider: override.provider,
          ) ??
          ResolvedProfile(
            thinkingModelId: override.model.providerModelId,
            thinkingProvider: override.provider,
            thinkingModel: override.model,
          );
      return _resolvedDetails(
        profile: profile,
        source: AgentSetupResolutionSource.directModel,
        setupOrigin: setup.origin,
      );
    }

    if (baseProfile != null) {
      return _resolvedDetails(
        profile: baseProfile,
        source: AgentSetupResolutionSource.baseProfile,
        setupOrigin: setup.origin,
      );
    }

    return ResolvedAgentSetup(
      status: AgentSetupResolutionStatus.broken,
      setupOrigin: setup.origin,
    );
  }

  /// The category's current profile, else the Settings default — the
  /// inheritance below an agent that has no profile of its own. Without a
  /// category, or when the category names none or one that no longer
  /// resolves, the default; with neither, the setup is broken.
  Future<ResolvedAgentSetup> _resolveCategoryOrDefault({
    required String? categoryId,
    required Future<String?> Function(String categoryId) lookup,
    required AgentInferenceSetupOrigin setupOrigin,
  }) async {
    final categoryProfileId = categoryId == null
        ? null
        : await lookup(categoryId);
    final profile =
        (categoryProfileId == null
            ? null
            : await resolveByProfileId(categoryProfileId)) ??
        await resolveDefaultProfile();
    if (profile == null) {
      return ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.broken,
        setupOrigin: setupOrigin,
      );
    }
    return _resolvedDetails(
      profile: profile,
      source: AgentSetupResolutionSource.baseProfile,
      setupOrigin: setupOrigin,
    );
  }

  Future<ResolvedAgentSetup> _resolveLegacySetup({
    required AgentConfig agentConfig,
    required AgentTemplateEntity template,
    required AgentTemplateVersionEntity version,
  }) async {
    final (profileId, source) = agentConfig.profileId != null
        ? (
            agentConfig.profileId!,
            AgentSetupResolutionSource.legacyAgentProfile,
          )
        : version.profileId != null
        ? (
            version.profileId!,
            AgentSetupResolutionSource.legacyVersionProfile,
          )
        : template.profileId != null
        ? (
            template.profileId!,
            AgentSetupResolutionSource.legacyTemplateProfile,
          )
        : (null, null);

    if (profileId != null && source != null) {
      final profile = await _resolveFromProfile(profileId);
      if (profile != null) {
        return _resolvedDetails(profile: profile, source: source);
      }
    }

    final legacy = await _resolveFromModelId(
      version.modelId ?? template.modelId,
    );
    if (legacy != null) {
      return _resolvedDetails(
        profile: legacy,
        source: AgentSetupResolutionSource.legacyModel,
      );
    }

    final fallback = await resolveDefaultProfile();
    if (fallback != null) {
      return _resolvedDetails(
        profile: fallback,
        source: AgentSetupResolutionSource.baseProfile,
      );
    }
    return const ResolvedAgentSetup(
      status: AgentSetupResolutionStatus.legacyUnknown,
      source: AgentSetupResolutionSource.legacyModel,
    );
  }

  ResolvedAgentSetup _resolvedDetails({
    required ResolvedProfile profile,
    required AgentSetupResolutionSource source,
    AgentInferenceSetupOrigin? setupOrigin,
  }) {
    return ResolvedAgentSetup(
      status: AgentSetupResolutionStatus.resolved,
      profile: profile,
      source: source,
      setupOrigin: setupOrigin,
    );
  }

  /// Fetches and type-checks a profile config by [profileId].
  ///
  /// Returns `null` if the config is not found or is not an inference profile.
  Future<AiConfigInferenceProfile?> _fetchProfile(String profileId) async {
    final config = await _aiConfigRepository.getConfigById(profileId);
    if (config is! AiConfigInferenceProfile) {
      _domainLogger.log(
        LogDomain.ai,
        'Profile $profileId not found or wrong type',
        subDomain: _logTag,
        level: InsightLevel.warn,
      );
      return null;
    }
    return config;
  }

  Future<ResolvedProfile?> _buildResolvedProfile(
    AiConfigInferenceProfile config, {
    ResolvedInferenceProvider? thinkingOverride,
    bool allowSpeechOnly = false,
  }) async {
    // Resolve thinking slot (fatal if missing).
    final thinkingSlot =
        thinkingOverride ??
        await resolveInferenceProviderForProfileSlot(
          modelId: config.thinkingModelId,
          aiConfigRepository: _aiConfigRepository,
          domainLogger: _domainLogger,
          logTag: _logTag,
        );
    if (thinkingSlot == null) {
      _domainLogger.log(
        LogDomain.ai,
        'Cannot resolve thinking model ${config.thinkingModelId} '
        'for profile ${config.id}',
        subDomain: _logTag,
        level: InsightLevel.warn,
      );
      return null;
    }
    if (!allowSpeechOnly &&
        thinkingSlot.provider.inferenceProviderType.isEmbedded) {
      _domainLogger.log(
        LogDomain.ai,
        'Profile ${config.id} can only transcribe: its thinking slot names an '
        'on-device speech model',
        subDomain: _logTag,
      );
      return null;
    }

    // Resolve optional slots (non-fatal).
    final chatSlot = config.chatModelId == null
        ? null
        : await resolveInferenceProviderForProfileSlot(
            modelId: config.chatModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          );
    final thinkingHighEndSlot = config.thinkingHighEndModelId != null
        ? await resolveInferenceProviderForProfileSlot(
            modelId: config.thinkingHighEndModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          )
        : null;

    final imageRecognitionSlot = config.imageRecognitionModelId != null
        ? await resolveInferenceProviderForProfileSlot(
            modelId: config.imageRecognitionModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          )
        : null;

    final transcriptionSlot = config.transcriptionModelId != null
        ? await resolveInferenceProviderForProfileSlot(
            modelId: config.transcriptionModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          )
        : null;

    final audioPostProcessingSlot = config.audioPostProcessingModelId == null
        ? null
        : await resolveInferenceProviderForProfileSlot(
            modelId: config.audioPostProcessingModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          );

    final imageGenerationSlot = config.imageGenerationModelId != null
        ? await resolveInferenceProviderForProfileSlot(
            modelId: config.imageGenerationModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          )
        : null;

    final speechSlot = config.speechModelId == null
        ? null
        : await resolveInferenceProviderForProfileSlot(
            modelId: config.speechModelId!,
            aiConfigRepository: _aiConfigRepository,
            domainLogger: _domainLogger,
            logTag: _logTag,
          );

    // The profile's level for a slot wins over the model row's saved one. An
    // agent's own thinking-model override is not the profile's model, so it
    // keeps its row's level.
    AiConfigModel? withLevel(AiConfigModel? model, ProfileThinkingSlot slot) {
      final level = config.thinkingLevels[slot];
      return model == null || level == null
          ? model
          : model.copyWith(geminiThinkingMode: level);
    }

    return ResolvedProfile(
      thinkingModelId: thinkingSlot.model.providerModelId,
      thinkingProvider: thinkingSlot.provider,
      thinkingModel: thinkingOverride == null
          ? withLevel(thinkingSlot.model, ProfileThinkingSlot.thinking)
          : thinkingSlot.model,
      chatModelId: chatSlot?.model.providerModelId,
      chatProvider: chatSlot?.provider,
      chatModel: withLevel(chatSlot?.model, ProfileThinkingSlot.chat),
      chatModelUnavailable: config.chatModelId != null && chatSlot == null,
      thinkingHighEndModelId: thinkingHighEndSlot?.model.providerModelId,
      thinkingHighEndProvider: thinkingHighEndSlot?.provider,
      thinkingHighEndModel: withLevel(
        thinkingHighEndSlot?.model,
        ProfileThinkingSlot.thinkingHighEnd,
      ),
      imageRecognitionModelId: imageRecognitionSlot?.model.providerModelId,
      imageRecognitionProvider: imageRecognitionSlot?.provider,
      imageRecognitionModel: withLevel(
        imageRecognitionSlot?.model,
        ProfileThinkingSlot.imageRecognition,
      ),
      transcriptionModelId: transcriptionSlot?.model.providerModelId,
      transcriptionProvider: transcriptionSlot?.provider,
      transcriptionModel: transcriptionSlot?.model,
      audioPostProcessingModelId:
          audioPostProcessingSlot?.model.providerModelId,
      audioPostProcessingProvider: audioPostProcessingSlot?.provider,
      audioPostProcessingModel: withLevel(
        audioPostProcessingSlot?.model,
        ProfileThinkingSlot.audioPostProcessing,
      ),
      audioPostProcessingModelUnavailable:
          config.audioPostProcessingModelId != null &&
          audioPostProcessingSlot == null,
      imageGenerationModelId: imageGenerationSlot?.model.providerModelId,
      imageGenerationProvider: imageGenerationSlot?.provider,
      imageGenerationModel: imageGenerationSlot?.model,
      speechModelId: speechSlot?.model.providerModelId,
      speechProvider: speechSlot?.provider,
      speechModel: speechSlot?.model,
      skillAssignments: config.skillAssignments,
      profileId: config.id,
      profileName: config.name,
    );
  }

  Future<ResolvedProfile?> _resolveFromModelId(String modelId) async {
    final slot = await resolveInferenceProviderWithModel(
      modelId: modelId,
      aiConfigRepository: _aiConfigRepository,
      domainLogger: _domainLogger,
      logTag: _logTag,
    );
    if (slot == null) {
      _domainLogger.log(
        LogDomain.ai,
        'Cannot resolve legacy model $modelId',
        subDomain: _logTag,
        level: InsightLevel.warn,
      );
      return null;
    }

    return ResolvedProfile(
      thinkingModelId: modelId,
      thinkingProvider: slot.provider,
      thinkingModel: slot.model,
    );
  }
}
