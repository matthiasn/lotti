import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_store.dart';
import 'package:lotti/features/profiles/state/profile_providers.dart';
import 'package:lotti/providers/service_providers.dart';

/// Base URL of the account service, set per build:
/// `--dart-define=LOTTI_ACCOUNT_API_URL=https://api.example.com/`.
const String _apiUrl = String.fromEnvironment('LOTTI_ACCOUNT_API_URL');

/// The service base URL for [raw], or null when the build names none. Only
/// an `https://` URL counts, so a typo in a build define cannot send a
/// sign-in in clear.
Uri? accountServiceBaseUrl(String raw) {
  final uri = Uri.tryParse(raw);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  // A trailing slash makes `resolve` append rather than replace the path.
  return uri.path.endsWith('/') ? uri : uri.replace(path: '${uri.path}/');
}

final accountBaseUrlProvider = Provider<Uri?>(
  (ref) => accountServiceBaseUrl(_apiUrl),
  name: 'accountBaseUrlProvider',
);

/// Whether the app offers an account at all. Not in a demo world: the
/// keystore is shared with the user's own, so signing out or deleting there
/// would reach the real account.
final accountAvailableProvider = Provider<bool>(
  (ref) =>
      ref.watch(accountBaseUrlProvider) != null &&
      !ref.watch(demoModeActiveProvider),
  name: 'accountAvailableProvider',
);

/// The client; read only where [accountAvailableProvider] is true.
final accountApiProvider = Provider<AccountApi>((ref) {
  final api = AccountApi(baseUrl: ref.watch(accountBaseUrlProvider)!);
  ref.onDispose(api.close);
  return api;
}, name: 'accountApiProvider');

final accountStoreProvider = Provider<AccountStore>(
  (ref) => AccountStore(ref.watch(secureStorageProvider)),
  name: 'accountStoreProvider',
);
