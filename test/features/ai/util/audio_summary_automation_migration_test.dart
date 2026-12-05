import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/util/audio_summary_automation_migration.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

AiConfigInferenceProfile _profile(
  String id,
  List<SkillAssignment> assignments,
) => AiConfig.inferenceProfile(
  id: id,
  name: id,
  thinkingModelId: 'thinking',
  skillAssignments: assignments,
  createdAt: DateTime(2026, 12),
) as AiConfigInferenceProfile;

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAiConfigRepository repo;
  late SettingsDb settingsDb;
  late AudioSummaryAutomationMigration migration;

  setUp(() {
    repo = MockAiConfigRepository();
    settingsDb = SettingsDb(inMemoryDatabase: true);
    addTearDown(settingsDb.close);
    migration = AudioSummaryAutomationMigration(
      aiConfigRepository: repo,
      settingsDb: settingsDb,
      domainLogger: MockDomainLogger(),
    );
    when(() => repo.saveConfig(any())).thenAnswer((_) async {});
  });

  void profiles(List<AiConfig> configs) => when(
    () => repo.getConfigsByType(AiConfigType.inferenceProfile),
  ).thenAnswer((_) async => configs);

  List<AiConfigInferenceProfile> saved() => verify(
    () => repo.saveConfig(captureAny()),
  ).captured.cast<AiConfigInferenceProfile>();

  const transcribe = SkillAssignment(
    skillId: skillTranscribeContextId,
    automate: true,
  );
  const summaryOn = SkillAssignment(
    skillId: skillAudioSummaryId,
    automate: true,
  );

  // Saving a profile in the form used to write the summary as off, and a
  // profile made there had none at all: both get it back, nothing else moves.
  test('switches the summary on where it is off or absent', () async {
    profiles([
      _profile('form-saved', const [
        transcribe,
        SkillAssignment(skillId: skillAudioSummaryId),
      ]),
      _profile('user-made', const [transcribe]),
      _profile('already-on', const [transcribe, summaryOn]),
    ]);

    await migration.migrate();

    final written = saved();
    expect(written.map((p) => p.id), ['form-saved', 'user-made']);
    for (final profile in written) {
      expect(profile.skillAssignments, [transcribe, summaryOn]);
    }
    expect(
      await settingsDb.itemByKey(audioSummaryAutomationRestoredSettingsKey),
      isNotNull,
    );
  });

  // Once run, a summary switched off with the new toggle stays off.
  test('runs once per device', () async {
    profiles([_profile('off', const [])]);
    await migration.migrate();
    clearInteractions(repo);

    await migration.migrate();

    verifyNever(() => repo.getConfigsByType(any()));
    verifyNever(() => repo.saveConfig(any()));
  });
}
