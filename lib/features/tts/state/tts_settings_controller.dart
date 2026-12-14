import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/tts/model/tts_settings.dart';
import 'package:lotti/features/tts/model/tts_voice.dart';
import 'package:lotti/providers/local_preferences.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// Holds the user's TTS preferences — selected voice, model, and playback
/// speed and automatic chat audio preparation — persisted locally via [SettingsDb].
///
/// These are device-local preferences (which voice sounds best on this
/// device, how fast to read), so unlike theming they are intentionally not
/// enqueued for cross-device sync.
final ttsSettingsControllerProvider =
    NotifierProvider<TtsSettingsController, TtsSettings>(
      TtsSettingsController.new,
      name: 'ttsSettingsControllerProvider',
    );

class TtsSettingsController extends Notifier<TtsSettings> {
  // Keep edits separate while the initial read is pending. A speed change
  // must not suppress the stored model, voice, or audio preparation choice.
  final _edited = <String>{};
  final _cloudEdits = <String, String?>{};

  /// The original cloud choices, or null if storage could not be read.
  /// Matching and whole-map writes both need the original preferences.
  late Future<Map<String, String>?> _loaded;
  bool _loadFailed = false;

  @override
  TtsSettings build() {
    // Return defaults synchronously; refine from storage once loaded.
    _loaded = _load();
    return const TtsSettings();
  }

  Future<Map<String, String>?> _load() async {
    _loadFailed = false;
    final logger = ref.read(domainLoggerProvider);
    try {
      final stored = await ref.read(settingsDbProvider).itemsByKeys({
        ttsVoiceIdKey,
        ttsVoicePickedKey,
        ttsModelIdKey,
        ttsSpeedKey,
        ttsAutoPrepareChatAudioKey,
        ttsCloudVoicesKey,
      });
      const defaults = TtsSettings();
      final storedVoice = stored[ttsVoiceIdKey];
      final voiceId = storedVoice ?? defaults.voiceId;
      // A voice stored before picks were noted was chosen by hand — nothing
      // else wrote one then, the default included — and is never matched
      // away. One that followed her character is stored as not picked
      // ([matchVoice]).
      final voicePicked =
          stored[ttsVoicePickedKey] == 'true' ||
          (stored[ttsVoicePickedKey] == null && storedVoice != null);
      final cloud = _decodeVoices(stored[ttsCloudVoicesKey]);
      if (!ref.mounted) return cloud;
      final storedSpeed = double.tryParse(stored[ttsSpeedKey] ?? '');
      final picked = _edited.contains(ttsVoiceIdKey);
      state = state.copyWith(
        autoPrepareChatAudio: _edited.contains(ttsAutoPrepareChatAudioKey)
            ? null
            : stored[ttsAutoPrepareChatAudioKey] == 'true',
        cloudVoiceByLanguage: _mergeVoices(cloud, _cloudEdits),
        voiceId: picked ? null : voiceId,
        voicePicked: picked ? null : voicePicked,
        modelId: _edited.contains(ttsModelIdKey) ? null : stored[ttsModelIdKey],
        speed: _edited.contains(ttsSpeedKey) ? null : storedSpeed,
      );
      return cloud;
    } catch (error, stackTrace) {
      // An unread voice pick or cloud map must not be overwritten.
      _loadFailed = true;
      logger.error(
        LogDomain.settings,
        error,
        stackTrace: stackTrace,
        subDomain: 'ttsSettings.load',
      );
      return null;
    }
  }

  /// Enables device-local preparation without enabling automatic playback.
  Future<void> setAutoPrepareChatAudio({required bool enabled}) {
    _edited.add(ttsAutoPrepareChatAudioKey);
    state = state.copyWith(autoPrepareChatAudio: enabled);
    return ref.savePreference(
      ttsAutoPrepareChatAudioKey,
      enabled.toString(),
      source: 'ttsAutoPrepare',
    );
  }

  /// Selects [voiceId] as the user's own pick and persists it: from now on
  /// the voice no longer follows the companion's character ([matchVoice]).
  Future<void> setVoice(String voiceId) {
    _edited.add(ttsVoiceIdKey);
    state = state.copyWith(voiceId: voiceId, voicePicked: true);
    return _saveVoice(voiceId, picked: true);
  }

  /// Stores the voice and whether it is the user's own pick as one: a
  /// voice is never stored under another voice's pick.
  Future<void> _saveVoice(String voiceId, {required bool picked}) async {
    final logger = ref.read(domainLoggerProvider);
    try {
      await ref.read(settingsDbProvider).saveSettingsItems({
        ttsVoiceIdKey: voiceId,
        ttsVoicePickedKey: picked.toString(),
      });
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.settings,
        error,
        stackTrace: stackTrace,
        subDomain: 'ttsVoice.persist',
      );
    }
  }

  /// Has the voice follow a companion of [gender] — the grandpa speaks with
  /// a male voice, Lotti with a female one — keeping the voice's number.
  /// Nothing changes once the user picked a voice themselves, or when the
  /// voice is of [gender] already.
  ///
  /// Waits for storage first: a pick is only known once it was read, and a
  /// match made on the defaults would overwrite it — so where storage could
  /// not be read, nothing is matched. The match is stored as not picked, so
  /// after a restart the voice goes on following.
  Future<void> matchVoice(TtsVoiceGender gender) async {
    if (await _loaded == null || !ref.mounted || state.voicePicked) return;
    final matched = ttsVoiceOfGender(state.voiceId, gender).id;
    if (matched == state.voiceId) return;
    state = state.copyWith(voiceId: matched);
    await _saveVoice(matched, picked: false);
  }

  /// Selects [modelId] and persists it.
  Future<void> setModel(String modelId) {
    _edited.add(ttsModelIdKey);
    state = state.copyWith(modelId: modelId);
    return ref.savePreference(ttsModelIdKey, modelId, source: 'ttsModel');
  }

  /// Chooses [voiceId] as the cloud voice for [languageCode] on [provider],
  /// or clears the choice when it is `null` so the language's default voice
  /// speaks again. Another provider's choice for the language is left as it
  /// is.
  Future<void> setCloudVoice(
    AiConfigInferenceProvider provider,
    String languageCode,
    String? voiceId,
  ) async {
    final key = cloudVoiceChoiceKey(provider, languageCode);
    _cloudEdits[key] = voiceId;
    final edits = Map.of(_cloudEdits);
    state = state.copyWith(
      cloudVoiceByLanguage: _mergeVoices(state.cloudVoiceByLanguage, {
        key: voiceId,
      }),
    );
    // Snapshot each edit before waiting so rapid selections reach the
    // SettingsDb write queue in order, even during startup.
    final db = ref.read(settingsDbProvider);
    final logger = ref.read(domainLoggerProvider);
    // Retry an unavailable map on the next edit. Concurrent edits share
    // that retry and keep their original submission order.
    if (_loadFailed) _loaded = _load();
    final stored = await _loaded;
    if (stored == null) return;
    try {
      await db.saveSettingsItem(
        ttsCloudVoicesKey,
        jsonEncode(_mergeVoices(stored, edits)),
      );
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.settings,
        error,
        stackTrace: stackTrace,
        subDomain: 'ttsCloudVoices.persist',
      );
    }
  }

  static Map<String, String> _mergeVoices(
    Map<String, String> stored,
    Map<String, String?> edits,
  ) {
    final voices = Map.of(stored);
    for (final MapEntry(:key, value: voice) in edits.entries) {
      if (voice == null) {
        voices.remove(key);
      } else {
        voices[key] = voice;
      }
    }
    return voices;
  }

  static Map<String, String> _decodeVoices(String? stored) {
    if (stored == null) return const <String, String>{};
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map) return const <String, String>{};
      return <String, String>{
        for (final MapEntry(:key, :value) in decoded.entries)
          if (key is String && value is String) key: value,
      };
    } on FormatException {
      return const <String, String>{};
    }
  }

  /// Sets the playback [speed] (clamped to the supported range) and persists
  /// it.
  Future<void> setSpeed(double speed) {
    _edited.add(ttsSpeedKey);
    final clamped = TtsSettings.clampSpeed(speed);
    state = state.copyWith(speed: clamped);
    return ref.savePreference(
      ttsSpeedKey,
      clamped.toString(),
      source: 'ttsSpeed',
    );
  }
}
