import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/service_providers.dart';

/// Where the choice is remembered on this device; `false` when off. The key
/// predates the Go through today session and is kept, so a stored choice
/// stays.
const coachSoundSettingsKey = 'goal_setup_sound';

/// Whether the coach asks a session's questions aloud without being asked:
/// the Sound switch of a session and the same switch in the speech settings.
/// On until someone switches it off.
final coachSoundProvider = AsyncNotifierProvider<CoachSoundController, bool>(
  CoachSoundController.new,
  name: 'coachSoundProvider',
);

class CoachSoundController extends AsyncNotifier<bool> {
  /// A choice made here, which a read still under way must not undo.
  bool? _chosen;

  @override
  Future<bool> build() async {
    String? stored;
    try {
      stored = await ref
          .read(settingsDbProvider)
          .itemByKey(coachSoundSettingsKey);
    } on Object {
      // A choice that cannot be read leaves Sound on, as a new install has.
    }
    return _chosen ?? stored != 'false';
  }

  /// Switches Sound and remembers it.
  Future<void> set({required bool on}) async {
    _chosen = on;
    state = AsyncData(on);
    try {
      await ref
          .read(settingsDbProvider)
          .saveSettingsItem(coachSoundSettingsKey, '$on');
    } on Object {
      // The choice holds until the app closes; the next start reads the
      // stored one.
    }
  }
}
