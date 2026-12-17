import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model/inference_provider_form_state.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/model_prepopulation_service.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

final AsyncNotifierProviderFamily<
  InferenceProviderFormController,
  InferenceProviderFormState?,
  ({String? configId, InferenceProviderType? preselectedType})
>
_inferenceProviderFormControllerFamily = AsyncNotifierProvider.autoDispose
    .family<
      InferenceProviderFormController,
      InferenceProviderFormState?,
      ({String? configId, InferenceProviderType? preselectedType})
    >(
      InferenceProviderFormController.new,
      name: 'inferenceProviderFormControllerProvider',
    );

AsyncNotifierProvider<
  InferenceProviderFormController,
  InferenceProviderFormState?
>
inferenceProviderFormControllerProvider({
  required String? configId,
  InferenceProviderType? preselectedType,
}) {
  return _inferenceProviderFormControllerFamily(
    (
      configId: configId,
      preselectedType: preselectedType,
    ),
  );
}

class InferenceProviderFormController
    extends AsyncNotifier<InferenceProviderFormState?> {
  new(this._providerArgs);

  final ({String? configId, InferenceProviderType? preselectedType})
  _providerArgs;
  String? get configId => _providerArgs.configId;
  InferenceProviderType? get preselectedType => _providerArgs.preselectedType;

  final nameController = TextEditingController();
  final apiKeyController = TextEditingController();
  final baseUrlController = TextEditingController();
  final descriptionController = TextEditingController();

  AiConfigInferenceProvider? _config;

  @override
  Future<InferenceProviderFormState?> build() async {
    final configId = this.configId;
    _config = configId != null
        ? (await ref.read(aiConfigRepositoryProvider).getConfigById(configId)
              as AiConfigInferenceProvider?)
        : null;

    nameController.text = _config?.name ?? '';
    apiKeyController.text = _config?.apiKey ?? '';
    baseUrlController.text = _config?.baseUrl ?? '';
    descriptionController.text = _config?.description ?? '';

    ref.onDispose(() {
      nameController.dispose();
      apiKeyController.dispose();
      baseUrlController.dispose();
      descriptionController.dispose();
    });

    if (_config != null) {
      return InferenceProviderFormState(
        id: _config!.id,
        name: ApiKeyName.pure(_config!.name),
        apiKey: ApiKeyValue.pure(
          _config!.apiKey,
          _config!.inferenceProviderType,
        ),
        baseUrl: BaseUrl.pure(_config!.baseUrl),
        description: DescriptionValue.pure(_config!.description ?? ''),
        inferenceProviderType: _config!.inferenceProviderType,
      );
    }

    // For new providers, use preselectedType if provided
    final providerType = preselectedType ?? InferenceProviderType.genericOpenAi;

    // Only set defaults when preselectedType is explicitly provided
    // This maintains backward compatibility with manual provider type selection
    if (preselectedType != null) {
      final defaultName = ProviderConfig.getDefaultName(providerType);
      final defaultBaseUrl = ProviderConfig.getDefaultBaseUrl(providerType);

      if (defaultName.isNotEmpty) {
        nameController.text = defaultName;
      }
      if (defaultBaseUrl.isNotEmpty) {
        baseUrlController.text = defaultBaseUrl;
      }

      return InferenceProviderFormState(
        name: ApiKeyName.pure(defaultName),
        apiKey: ApiKeyValue.pure('', providerType),
        baseUrl: BaseUrl.pure(defaultBaseUrl),
        inferenceProviderType: providerType,
      );
    }

    // Default state for manual provider selection (no preselectedType)
    return InferenceProviderFormState(
      apiKey: ApiKeyValue.pure('', providerType),
    );
  }

  void _setAllFields({
    String? name,
    String? apiKey,
    String? baseUrl,
    InferenceProviderType? inferenceProviderType,
  }) {
    final prev = state.value;
    if (prev == null) return;

    // Check if any non-FormzInput field is being changed
    final isNonFormzFieldChanging =
        inferenceProviderType != null &&
        inferenceProviderType != prev.inferenceProviderType;

    // Create a completely new state object to force Riverpod to detect the change
    final newState = InferenceProviderFormState(
      id: prev.id,
      name: name != null ? ApiKeyName.dirty(name) : prev.name,
      apiKey: apiKey != null
          ? ApiKeyValue.dirty(
              apiKey,
              inferenceProviderType ?? prev.inferenceProviderType,
            )
          : (inferenceProviderType != null &&
                    inferenceProviderType != prev.inferenceProviderType
                ? ApiKeyValue.dirty(prev.apiKey.value, inferenceProviderType)
                : prev.apiKey),
      baseUrl: baseUrl != null ? BaseUrl.dirty(baseUrl) : prev.baseUrl,
      description: isNonFormzFieldChanging && prev.description.isPure
          ? DescriptionValue.dirty(prev.description.value)
          : prev.description,
      isSubmitting: prev.isSubmitting,
      submitFailed: prev.submitFailed,
      inferenceProviderType:
          inferenceProviderType ?? prev.inferenceProviderType,
    );

    state = AsyncData(newState);
  }

  void nameChanged(String value) {
    if (nameController.text != value) {
      nameController.text = value;
    }
    _setAllFields(name: value);
  }

  void apiKeyChanged(String value) {
    if (apiKeyController.text != value) {
      apiKeyController.text = value;
    }
    _setAllFields(apiKey: value);
  }

  void baseUrlChanged(String value) {
    if (baseUrlController.text != value) {
      baseUrlController.text = value;
    }
    _setAllFields(baseUrl: value);
  }

  void inferenceProviderTypeChanged(InferenceProviderType value) {
    final prev = state.value;

    // If we have a previous state and the provider type hasn't changed, don't do anything
    if (prev != null && prev.inferenceProviderType == value) {
      return;
    }

    String? newBaseUrl;
    String? newName;
    String? newApiKey;

    // Get default configuration from constants
    final defaultBaseUrl = ProviderConfig.getDefaultBaseUrl(value);

    // For new configs (when ID is null) or when the default is different from current
    // Always set the base URL for new configs, or when it would actually change
    if (defaultBaseUrl.isNotEmpty &&
        (prev?.id == null || baseUrlController.text != defaultBaseUrl)) {
      newBaseUrl = defaultBaseUrl;
      baseUrlController.text = newBaseUrl;
    }

    // Only update name if it's empty and we have a default name
    if (nameController.text.isEmpty) {
      final defaultName = ProviderConfig.getDefaultName(value);
      if (defaultName.isNotEmpty) {
        newName = defaultName;
        nameController.text = newName;
      }
    }

    // Clear API key for providers that don't require it
    if (!ProviderConfig.requiresApiKey(value)) {
      newApiKey = '';
      apiKeyController.text = '';
    }

    // If we don't have a previous state yet, create initial state with the new provider type
    if (prev == null) {
      state = AsyncData(
        InferenceProviderFormState(
          apiKey: ApiKeyValue.pure(newApiKey ?? '', value),
          baseUrl: BaseUrl.pure(newBaseUrl ?? ''),
          name: ApiKeyName.pure(newName ?? ''),
          inferenceProviderType: value,
        ),
      );
    } else {
      _setAllFields(
        inferenceProviderType: value,
        baseUrl: newBaseUrl,
        name: newName,
        apiKey: newApiKey,
      );
    }
  }

  /// Add a new configuration
  Future<void> addConfig(AiConfig config) async {
    final repository = ref.read(aiConfigRepositoryProvider);
    final domainLogger = ref.read(domainLoggerProvider);
    await repository.saveConfig(config);

    // Pre-populate known models for this provider
    if (config is AiConfigInferenceProvider) {
      final prepopulationService = ModelPrepopulationService(
        repository: repository,
        domainLogger: domainLogger,
      );
      final modelsCreated = await prepopulationService
          .prepopulateModelsForProvider(config);

      // Log the number of models created for debugging
      if (modelsCreated > 0) {
        domainLogger.log(
          LogDomain.ai,
          'Pre-populated $modelsCreated models for provider ${config.id} '
          '(${config.inferenceProviderType.name})',
          subDomain: 'InferenceProviderForm',
        );
      }

      // Seed the profile(s) this provider unlocks before healing existing
      // ones — profile seeding is gated on a usable provider of the matching
      // type, so this save may be the moment the profile becomes eligible.
      await _seedAndUpgradeProfiles(repository, domainLogger);
    }
  }

  /// Update an existing configuration
  Future<void> updateConfig(AiConfig config) async {
    final repository = ref.read(aiConfigRepositoryProvider);
    final domainLogger = ref.read(domainLoggerProvider);
    final stamped = config.copyWith(
      id: _config?.id ?? config.id,
      createdAt: _config?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    // Emptying a key that was there is the user removing it, which the peers
    // must follow; an empty key on the wire otherwise reads as a keychain
    // read that came back empty, and they keep theirs.
    final loadedKey = _config?.apiKey ?? '';
    await repository.saveConfig(
      stamped is AiConfigInferenceProvider
          ? stamped.copyWith(
              apiKeyCleared: stamped.apiKey.isEmpty && loadedKey.isNotEmpty,
              // Not a field of the form: an edit keeps the choice as it was.
              watchNewModels: switch (_config) {
                AiConfigInferenceProvider(:final watchNewModels) =>
                  watchNewModels,
                _ => false,
              },
            )
          : stamped,
    );

    // Editing a provider can flip it usable (e.g. adding the API key to a
    // draft) — seed its gated default profile(s) now and heal existing ones
    // so the profile appears immediately, not on the next app launch.
    if (config is AiConfigInferenceProvider) {
      await _seedAndUpgradeProfiles(repository, domainLogger);
    }
  }

  /// Best-effort profile seeding + healing after a provider save.
  ///
  /// The provider row is already persisted when this runs, so a failure here
  /// must not bubble into the page's save handler — that would turn a
  /// successful save into an error toast and block navigation. The next
  /// startup pass retries the same work anyway.
  Future<void> _seedAndUpgradeProfiles(
    AiConfigRepository repository,
    DomainLogger domainLogger,
  ) async {
    try {
      final seedingService = ProfileSeedingService(
        aiConfigRepository: repository,
        domainLogger: domainLogger,
      );
      await seedingService.seedDefaults();
      await seedingService.upgradeExisting();
    } catch (error, stackTrace) {
      domainLogger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: 'InferenceProviderForm',
        message: 'Profile seeding after provider save failed',
      );
    }
  }
}
