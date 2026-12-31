import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/providers/service_providers.dart';

/// Where the choice is remembered on this device; the row id of the model.
String queryChatModelSettingsKey(QueryScope scope) =>
    'query_chat_model:${scope.kind.name}:${scope.id}';

/// The model the user chose for the chats of one scope — also the one that
/// changes a task's documents, which it does in the task's chat. Null leaves
/// the profile's. Kept on this device: a model that runs here need not be on
/// another one.
final AsyncNotifierProviderFamily<QueryChatModelChoice, String?, QueryScope>
queryChatModelChoiceProvider =
    AsyncNotifierProvider.family<QueryChatModelChoice, String?, QueryScope>(
      QueryChatModelChoice.new,
      name: 'queryChatModelChoiceProvider',
    );

class QueryChatModelChoice extends AsyncNotifier<String?> {
  new(this.scope);

  final QueryScope scope;

  @override
  Future<String?> build() =>
      ref.read(settingsDbProvider).itemByKey(queryChatModelSettingsKey(scope));

  /// Remembers [modelId], or goes back to the profile's with null. What cannot
  /// be stored still holds until the app closes.
  Future<void> choose(String? modelId) async {
    // One still being read would come in over it.
    await future;
    state = AsyncData(modelId);
    final settings = ref.read(settingsDbProvider);
    final key = queryChatModelSettingsKey(scope);
    if (modelId == null) {
      await settings.removeSettingsItem(key);
    } else {
      await settings.saveSettingsItem(key, modelId);
    }
  }
}

/// The profile a chat answers with: its owner's, on the model the user chose
/// for the scope's chats. A chosen model that is gone from the settings leaves
/// the profile's.
final FutureProviderFamily<ResolvedProfile?, QueryChatKey>
queryChatProfileProvider = FutureProvider.autoDispose
    .family<ResolvedProfile?, QueryChatKey>(
      (ref, key) async {
        final loading = ref.keepAlive();
        try {
          final profile = await ref.watch(queryProfileProvider(key).future);
          final chosen = await ref.watch(
            queryChatModelChoiceProvider(key.scope).future,
          );
          if (profile == null || chosen == null) return profile;
          final model =
              (await ref.watch(
                    aiConfigByTypeControllerProvider(AiConfigType.model).future,
                  ))
                  .whereType<AiConfigModel>()
                  .where((it) => it.id == chosen)
                  .firstOrNull;
          final provider =
              (await ref.watch(
                    aiConfigByTypeControllerProvider(
                      AiConfigType.inferenceProvider,
                    ).future,
                  ))
                  .whereType<AiConfigInferenceProvider>()
                  .where((it) => it.id == model?.inferenceProviderId)
                  .firstOrNull;
          return model == null || provider == null
              ? profile
              : profile.withChatRoute(model: model, provider: provider);
        } finally {
          loading.close();
        }
      },
      retry: (_, _) => null,
      name: 'queryChatProfileProvider',
    );
