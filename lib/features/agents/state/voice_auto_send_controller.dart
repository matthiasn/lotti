import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/providers/service_providers.dart';

/// Where the choice is remembered on this device; `true` when on.
const voiceAutoSendSettingsKey = 'voice_auto_send';

/// Whether what was dictated to a coach is sent as soon as it is
/// transcribed. Off until someone switches it on: words that leave without
/// being read are the user's choice to make.
final voiceAutoSendProvider =
    AsyncNotifierProvider<VoiceAutoSendController, bool>(
      VoiceAutoSendController.new,
      name: 'voiceAutoSendProvider',
    );

class VoiceAutoSendController extends AsyncNotifier<bool> {
  /// A choice made here, which a read still under way must not undo.
  bool? _chosen;

  @override
  Future<bool> build() async {
    String? stored;
    try {
      stored = await ref
          .read(settingsDbProvider)
          .itemByKey(voiceAutoSendSettingsKey);
    } on Object {
      // A choice that cannot be read leaves it off, as a new install has.
    }
    return _chosen ?? stored == 'true';
  }

  Future<void> set({required bool on}) async {
    _chosen = on;
    state = AsyncData(on);
    try {
      await ref
          .read(settingsDbProvider)
          .saveSettingsItem(voiceAutoSendSettingsKey, '$on');
    } on Object {
      // The choice holds until the app closes; the next start reads the
      // stored one.
    }
  }
}
