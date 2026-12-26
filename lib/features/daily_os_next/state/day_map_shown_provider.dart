import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';
import 'package:lotti/providers/service_providers.dart';

const dayMapShownSettingsKey = 'DAILY_OS_DAY_MAP_SHOWN';

/// Whether the map of a day is shown on this device, which it is until it is hidden.
///
/// It has no value until that has been read: a map asks a server for its tiles, so a
/// hidden one must not come up even for a moment.
class DayMapShown extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref.watch(settingsDbProvider).itemByKey(dayMapShownSettingsKey) !=
      'false';

  Future<void> toggle() async {
    final isShown = !(state.value ?? true);
    state = AsyncData(isShown);
    await ref.savePreference(
      dayMapShownSettingsKey,
      '$isShown',
      source: 'day_map_shown',
    );
  }
}

final dayMapShownProvider = AsyncNotifierProvider<DayMapShown, bool>(
  DayMapShown.new,
);
