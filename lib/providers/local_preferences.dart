import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

typedef _Setting = ({String key, String source});

/// The initial value of a device-local setting. Consumers show their default
/// during the read and give any edit made in the meantime precedence. Each
/// key loads independently, even when SettingsDb batches the underlying SQL.
final FutureProviderFamily<String?, _Setting> _initialSetting = FutureProvider
    .autoDispose
    .family<String?, _Setting>((ref, setting) async {
      final logger = ref.read(domainLoggerProvider);
      try {
        return await ref.watch(settingsDbProvider).itemByKey(setting.key);
      } catch (error, stackTrace) {
        logger.error(
          LogDomain.settings,
          error,
          stackTrace: stackTrace,
          subDomain: '${setting.source}.load',
        );
        return null;
      }
    });

/// Preferences that apply immediately and remain usable if storage fails.
/// The source is a fixed diagnostic label. Keys can contain user identifiers.
extension LocalPreferences on Ref {
  String? watchInitialSetting(String key, {required String source}) =>
      watch(_initialSetting((key: key, source: source))).value;

  /// Submit synchronously to the database's ordered queue. Callers can
  /// await the write attempt without losing the session choice on failure.
  Future<void> savePreference(
    String key,
    String value, {
    required String source,
  }) async {
    final logger = read(domainLoggerProvider);
    try {
      await read(settingsDbProvider).saveSettingsItem(key, value);
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.settings,
        error,
        stackTrace: stackTrace,
        subDomain: '$source.persist',
      );
    }
  }
}
