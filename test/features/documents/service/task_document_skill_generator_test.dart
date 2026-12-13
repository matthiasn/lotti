import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/documents/service/task_document_skill_generator.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';

void main() {
  late MockSkillInferenceRunner runner;
  late MockDocumentSkillLibrary library;
  late List<String?> resolvedProfileIds;
  ResolvedProfile? profile;

  final codingDefault = findBuiltInSkill(skillPromptGenId)!;
  final coding = DocumentSkill(
    skill: codingDefault.copyWith(
      id: documentSkillCustomizationId(skillPromptGenId),
      preferredModelId: 'model-writer',
    ),
    defaultSkill: codingDefault,
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    runner = MockSkillInferenceRunner();
    library = MockDocumentSkillLibrary();
    resolvedProfileIds = [];
    profile = ResolvedProfile(
      thinkingModelId: 'models/thinking',
      thinkingProvider: testInferenceProvider(),
      profileId: 'profile-penguin',
    );
    when(() => library.find(any())).thenAnswer((_) async => null);
    when(() => library.find(skillPromptGenId)).thenAnswer((_) async => coding);
    when(
      () => runner.generateTaskDocument(
        skill: any(named: 'skill'),
        profile: any(named: 'profile'),
        taskId: any(named: 'taskId'),
        request: any(named: 'request'),
        output: any(named: 'output'),
      ),
    ).thenAnswer(
      (_) async =>
          const SkillDocumentDraft(markdown: 'Recount.', summary: 'Summary.'),
    );
  });

  TaskDocumentSkillGenerator generator() => TaskDocumentSkillGenerator(
    runner: runner,
    skills: library,
    resolveProfile: (id) async {
      resolvedProfileIds.add(id);
      return profile;
    },
  );

  Future<TaskDocumentGeneration> generate({
    String? skillId = skillPromptGenId,
    String? modelId,
  }) => generator().generate(
    taskId: 'task-1',
    skillId: skillId,
    modelId: modelId,
    profileId: 'profile-penguin',
    request: 'Describe the bug.',
    versionId: 'version-9',
  );

  AiConfigSkill writtenWith() =>
      verify(
            () => runner.generateTaskDocument(
              skill: captureAny(named: 'skill'),
              profile: profile!,
              taskId: 'task-1',
              request: 'Describe the bug.',
              output: const AiArtifactReference(
                type: AiArtifactType.journalEntry,
                id: 'version-9',
              ),
            ),
          ).captured.single
          as AiConfigSkill;

  test(
    "writes with the user's version of the skill and the proposal's "
    'profile, recorded under the default skill id',
    () async {
      final outcome = await generate();

      expect(outcome, isA<TaskDocumentGenerated>());
      final generated = outcome as TaskDocumentGenerated;
      expect(generated.markdown, 'Recount.');
      expect(generated.summary, 'Summary.');
      expect(generated.skillId, skillPromptGenId);
      expect(writtenWith().preferredModelId, 'model-writer');
      expect(resolvedProfileIds, ['profile-penguin']);
    },
  );

  test(
    'a model chosen on the proposal writes this one document',
    () async {
      await generate(modelId: 'model-local');

      expect(writtenWith().preferredModelId, 'model-local');
    },
  );

  for (final (name, setup, skillId, reason) in [
    ('no skill chosen', () {}, null, 'no writing skill is chosen'),
    (
      'a skill no longer held',
      () {},
      'skill-gone',
      'no longer available',
    ),
    (
      'no profile',
      () => profile = null,
      skillPromptGenId,
      'no inference profile',
    ),
    (
      'no model to write with',
      () =>
          when(
            () => runner.generateTaskDocument(
              skill: any(named: 'skill'),
              profile: any(named: 'profile'),
              taskId: any(named: 'taskId'),
              request: any(named: 'request'),
              output: any(named: 'output'),
            ),
          ).thenThrow(
            const DocumentModelUnavailable(DocumentModelProblem.noHighEndModel),
          ),
      skillPromptGenId,
      'choose one',
    ),
  ]) {
    test('refuses with $name', () async {
      setup();

      final outcome = await generate(skillId: skillId);

      expect(
        outcome,
        isA<TaskDocumentGenerationRefused>().having(
          (r) => r.reason,
          'reason',
          contains(reason),
        ),
      );
    });
  }
}
