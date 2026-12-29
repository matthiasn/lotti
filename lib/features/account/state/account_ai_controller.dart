import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_controller.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/services/lotti_ai_connection.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';

final AsyncNotifierProvider<AccountAiController, AccountAiUsage?>
accountAiControllerProvider =
    AsyncNotifierProvider<AccountAiController, AccountAiUsage?>(
      AccountAiController.new,
      name: 'accountAiControllerProvider',
      // The screens offer to try again.
      retry: (_, _) => null,
    );

/// The signed-in account's AI: what is used of it, or null when nobody is
/// signed in or the service has none. By the time it has a value, the app's AI
/// is set up to match ([LottiAiConnection]).
///
/// Watched only where [accountAvailableProvider] is true, by the screens a
/// sign-in ends on.
class AccountAiController extends AsyncNotifier<AccountAiUsage?> {
  @override
  Future<AccountAiUsage?> build() async {
    final session = await ref.watch(accountControllerProvider.future);
    // [AccountController] turned the AI off as it dropped the sign-in.
    if (session == null) return null;
    final api = ref.read(accountApiProvider);
    final connection = ref.read(lottiAiConnectionProvider);
    bool stillSignedIn() =>
        ref.mounted && ref.read(accountControllerProvider).value == session;

    final usage = await api.aiUsage(session.token);
    if (usage == null) {
      await connection.disconnect();
      return null;
    }
    await connection.connect(
      baseUrl: '${api.aiBaseUrl}',
      token: session.token,
      stillWanted: stillSignedIn,
    );
    if (stillSignedIn()) await _useByDefault();
    return usage;
  }

  /// Asks the service again; what is known stays shown meanwhile.
  void refresh() => ref.invalidateSelf();

  /// What has no profile of its own runs on the Settings default, which is
  /// the account's AI until the user chooses one.
  Future<void> _useByDefault() async {
    final chosen = ref.read(defaultInferenceProfileControllerProvider.notifier);
    final configs = ref.read(aiConfigRepositoryProvider);
    if (await configs.getDefaultProfileId() != null ||
        await configs.getConfigById(profileLottiId) == null) {
      return;
    }
    await chosen.selectProfile(profileLottiId);
  }
}
