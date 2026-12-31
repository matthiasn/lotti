import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/local_preferences.dart';

/// SettingsDb key for how the Events overview shows its events ('false' =
/// photo tiles).
const eventsListCompactSettingsKey = 'EVENTS_LIST_COMPACT';

/// Whether the Events overview shows compact cards, rather than photo tiles.
///
/// Kept apart from the filter, as on the Tasks tab: it is how events are shown,
/// not which ones. Applies at once and is remembered on the device.
class EventsListDensityController extends Notifier<bool> {
  static const _source = 'eventsListDensity';

  bool? _choice;

  @override
  bool build() =>
      _choice ??
      ref.watchInitialSetting(eventsListCompactSettingsKey, source: _source) !=
          'false';

  Future<void> toggle() {
    state = _choice = !state;
    return ref.savePreference(
      eventsListCompactSettingsKey,
      '$state',
      source: _source,
    );
  }
}

final eventsListDensityControllerProvider =
    NotifierProvider<EventsListDensityController, bool>(
      EventsListDensityController.new,
      name: 'eventsListDensityControllerProvider',
    );
