import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';

/// Settings key of [dayMapPreciseProvider].
const dayMapPreciseSettingsKey = 'DAILY_OS_DAY_MAP_PRECISE';

const _source = 'day_map_precise';

/// Whether the Map tab of this device leaves rough places out on a day that has
/// precise ones. On until it is turned off.
final NotifierProvider<DayMapPrecise, bool> dayMapPreciseProvider =
    NotifierProvider<DayMapPrecise, bool>(DayMapPrecise.new);

class DayMapPrecise extends Notifier<bool> {
  bool? _picked;

  @override
  bool build() {
    final stored = ref.watchInitialSetting(
      dayMapPreciseSettingsKey,
      source: _source,
    );
    return _picked ?? stored != 'false';
  }

  Future<void> toggle() {
    state = _picked = !state;
    return ref.savePreference(
      dayMapPreciseSettingsKey,
      '$state',
      source: _source,
    );
  }
}
