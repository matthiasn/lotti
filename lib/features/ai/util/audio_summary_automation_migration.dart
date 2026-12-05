import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/services/domain_logging.dart';

/// Settings key marking that [AudioSummaryAutomationMigration] has run on
/// this device.
const audioSummaryAutomationRestoredSettingsKey =
    'ai_audio_summary_automation_restored';

const _logTag = 'AudioSummaryAutomationMigration';

/// One-shot pass that switches the recording summary back on in every
/// inference profile where it is off.
///
/// Until the profile form showed a toggle for it, saving a profile there
/// silently set the summary's automation to off, so no profile's "off" was
/// ever the user's choice. Once per device, after which the key keeps a
/// summary switched off with the new toggle off.
class AudioSummaryAutomationMigration {
  const new({
    required AiConfigRepository aiConfigRepository,
    required this._settingsDb,
    required this._domainLogger,
  }) : _repo = aiConfigRepository;

  final AiConfigRepository _repo;
  final SettingsDb _settingsDb;

  /// Receives the count of profiles switched back on.
  final DomainLogger _domainLogger;

  Future<void> migrate() async {
    if (await _settingsDb.itemByKey(
          audioSummaryAutomationRestoredSettingsKey,
        ) !=
        null) {
      return;
    }

    var restored = 0;
    final profiles = await _repo.getConfigsByType(
      AiConfigType.inferenceProfile,
    );
    for (final listed in profiles.whereType<AiConfigInferenceProfile>()) {
      // Re-read right before the write, so a version synced in while earlier
      // profiles were saved is the one edited, not the list's older copy.
      final profile = await _repo.getConfigById(listed.id);
      if (profile is! AiConfigInferenceProfile) continue;
      final assignments = profile.skillAssignments;
      if (assignments.any(
        (a) => a.skillId == skillAudioSummaryId && a.automate,
      )) {
        continue;
      }
      await _repo.saveConfig(
        profile.copyWith(
          skillAssignments: [
            ...assignments.where((a) => a.skillId != skillAudioSummaryId),
            const SkillAssignment(skillId: skillAudioSummaryId, automate: true),
          ],
        ),
      );
      restored++;
    }

    await _settingsDb.saveSettingsItem(
      audioSummaryAutomationRestoredSettingsKey,
      'true',
    );
    _domainLogger.log(
      LogDomain.ai,
      'Switched the recording summary back on in $restored profiles',
      subDomain: _logTag,
    );
  }
}
