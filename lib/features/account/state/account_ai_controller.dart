import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_controller.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/ai/services/lotti_ai_connection.dart';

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
/// Watched only where [accountAvailableProvider] is true. The app's root does so
/// from the start, so the AI is set up whichever screen a sign-in ends on, and
/// again on the next start if that failed.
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
    return usage;
  }

  /// Asks the service again; what is known stays shown meanwhile.
  void refresh() => ref.invalidateSelf();
}
