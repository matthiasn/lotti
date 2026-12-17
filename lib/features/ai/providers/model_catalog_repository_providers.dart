import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/gemini_models_repository.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/omlx_inference_repository.dart';
import 'package:lotti/features/ai/repository/openai_models_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/providers/service_providers.dart';

// The repositories live model catalogs are fetched through. Each is closed
// when nothing listens to it any more.

/// Every repository a live model catalog can come from. A surface that
/// fetches a catalog again and again — the provider form, with its retry —
/// watches them all, so one client serves each fetch for as long as it shows.
final modelCatalogRepositoryProviders = <ProviderListenable<Object>>[
  meliousInferenceRepositoryProvider,
  omlxInferenceRepositoryProvider,
  mistralInferenceRepositoryProvider,
  geminiModelsRepositoryProvider,
  openAiModelsRepositoryProvider,
];

/// The models [provider] lists right now, read from its own catalog endpoint.
///
/// Empty for a provider type without a live catalog. The repository is held
/// for the length of the call and released after it, so a caller that outlives
/// a page — the new-model check — never leaves a client open. A failure is
/// the repository's own exception.
Future<List<KnownModel>> fetchProviderModelCatalog(
  Ref ref,
  AiConfigInferenceProvider provider,
) {
  final baseUrl = provider.baseUrl.trim().isEmpty
      ? ProviderConfig.getDefaultBaseUrl(provider.inferenceProviderType)
      : provider.baseUrl.trim();
  final apiKey = provider.apiKey;

  Future<List<KnownModel>> through<R>(
    ProviderListenable<R> repository,
    Future<List<KnownModel>> Function(R repository) list,
  ) async {
    final held = ref.listen(repository, (_, _) {});
    try {
      return await list(held.read());
    } finally {
      held.close();
    }
  }

  return switch (provider.inferenceProviderType) {
    InferenceProviderType.melious => through(
      meliousInferenceRepositoryProvider,
      (repository) => repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
    ),
    InferenceProviderType.omlx => through(
      omlxInferenceRepositoryProvider,
      (repository) => repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
    ),
    InferenceProviderType.mistral => through(
      mistralInferenceRepositoryProvider,
      (repository) => repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
    ),
    InferenceProviderType.gemini => through(
      geminiModelsRepositoryProvider,
      (repository) => repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
    ),
    InferenceProviderType.openAi => through(
      openAiModelsRepositoryProvider,
      (repository) => repository.listModels(baseUrl: baseUrl, apiKey: apiKey),
    ),
    _ => Future.syncValue(const <KnownModel>[]),
  };
}

// Riverpod 3 keeps the concrete auto-dispose provider type internal.
// ignore: specify_nonobvious_property_types
final meliousInferenceRepositoryProvider =
    Provider.autoDispose<MeliousInferenceRepository>((ref) {
      final repository = MeliousInferenceRepository(
        domainLogger: ref.watch(domainLoggerProvider),
      );
      ref.onDispose(repository.close);
      return repository;
    });

// Riverpod 3 keeps the concrete auto-dispose provider type internal.
// ignore: specify_nonobvious_property_types
final omlxInferenceRepositoryProvider =
    Provider.autoDispose<OmlxInferenceRepository>((ref) {
      final repository = OmlxInferenceRepository(
        domainLogger: ref.watch(domainLoggerProvider),
      );
      ref.onDispose(repository.close);
      return repository;
    });

// Riverpod 3 keeps the concrete auto-dispose provider type internal.
// ignore: specify_nonobvious_property_types
final mistralInferenceRepositoryProvider =
    Provider.autoDispose<MistralInferenceRepository>((ref) {
      final repository = MistralInferenceRepository(
        domainLogger: ref.watch(domainLoggerProvider),
      );
      ref.onDispose(repository.close);
      return repository;
    });

// Riverpod 3 keeps the concrete auto-dispose provider type internal.
// ignore: specify_nonobvious_property_types
final geminiModelsRepositoryProvider =
    Provider.autoDispose<GeminiModelsRepository>((ref) {
      final repository = GeminiModelsRepository(
        domainLogger: ref.watch(domainLoggerProvider),
      );
      ref.onDispose(repository.close);
      return repository;
    });

// Riverpod 3 keeps the concrete auto-dispose provider type internal.
// ignore: specify_nonobvious_property_types
final openAiModelsRepositoryProvider =
    Provider.autoDispose<OpenAiModelsRepository>((ref) {
      final repository = OpenAiModelsRepository(
        domainLogger: ref.watch(domainLoggerProvider),
      );
      ref.onDispose(repository.close);
      return repository;
    });
