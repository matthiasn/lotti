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

  /// The listed profiles, each read back as [current] holds it — the listed
  /// copy itself unless a test says a newer version arrived since.
  void profiles(
    List<AiConfigInferenceProfile> configs, {
    Map<String, AiConfigInferenceProfile> current = const {},
  }) {
    when(
      () => repo.getConfigsByType(AiConfigType.inferenceProfile),
    ).thenAnswer((_) async => configs);
    for (final config in configs) {
      when(
        () => repo.getConfigById(config.id),
      ).thenAnswer((_) async => current[config.id] ?? config);
    }
  }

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

  // A version synced in after the list was read is the one edited: the
  // pass must not write the list's older copy over it.
  test('edits the profile as it is now, not as it was listed', () async {
    final listed = _profile('synced', const []);
    final renamed = listed.copyWith(name: 'Renamed on another device');
    final gone = _profile('deleted-since', const []);
    profiles([listed, gone], current: {'synced': renamed});
    when(() => repo.getConfigById('deleted-since'))
        .thenAnswer((_) async => null);

    await migration.migrate();

    final written = saved().single;
    expect(written.name, 'Renamed on another device');
    expect(written.skillAssignments, [summaryOn]);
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
