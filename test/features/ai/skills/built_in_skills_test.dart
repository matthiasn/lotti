import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/consts.dart';

void main() {
  group('built_in_skills', () {
    test('every skill has a unique, non-empty ID', () {
      final ids = builtInSkills.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'duplicate skill IDs');
      for (final id in ids) {
        expect(id, isNotEmpty);
      }
    });

    test('every skill has non-empty name and instructions', () {
      for (final s in builtInSkills) {
        expect(s.name, isNotEmpty, reason: '${s.id} has empty name');
        expect(
          s.systemInstructions,
          isNotEmpty,
          reason: '${s.id} has empty systemInstructions',
        );
        expect(
          s.userInstructions,
          isNotEmpty,
          reason: '${s.id} has empty userInstructions',
        );
      }
    });

    test('the spec skill asks for a spec: no role for the reader to play, and '
        'what is undecided stays a question', () {
      final spec = findBuiltInSkill(skillPromptGenId)!;
      expect(spec.name, 'Spec');
      expect(spec.systemInstructions, startsWith('Write a spec'));
      expect(
        spec.systemInstructions,
        allOf(
          contains('Never open with a role'),
          contains('Out of scope, Done when, Open questions'),
          contains('Decide nothing the task and the request leave open'),
        ),
      );
    });

    test('every skill is marked preconfigured', () {
      for (final s in builtInSkills) {
        expect(
          s.isPreconfigured,
          isTrue,
          reason: '${s.id} should be preconfigured',
        );
      }
    });

    test('findBuiltInSkill returns the matching skill', () {
      for (final s in builtInSkills) {
        // same() checks non-null and identity in one assertion.
        expect(findBuiltInSkill(s.id), same(s));
      }
    });

    test('the registry contains exactly the expected skills', () {
      // One row per built-in skill: a silent deletion or a type/modality
      // drift fails here by id.
      const registry = <String, (SkillType, List<Modality>)>{
        skillTranscribeId: (SkillType.transcription, [Modality.audio]),
        skillTranscribeContextId: (
          SkillType.transcription,
          [Modality.audio],
        ),
        skillImageAnalysisId: (SkillType.imageAnalysis, [Modality.image]),
        skillImageAnalysisContextId: (
          SkillType.imageAnalysis,
          [Modality.image],
        ),
        skillImageGenId: (SkillType.imageGeneration, [Modality.text]),
        skillImageGenFluxId: (SkillType.imageGeneration, [Modality.text]),
        skillPromptGenId: (SkillType.promptGeneration, [Modality.text]),
        skillImagePromptGenId: (
          SkillType.imagePromptGeneration,
          [Modality.text],
        ),
        // Audio, not text: the modality selects the source ENTRY type, and
        // the summary reads a recording's transcript. Text would also match
        // notes, tasks and images.
        skillAudioSummaryId: (SkillType.audioSummary, [Modality.audio]),
      };

      expect(
        builtInSkills.map((s) => s.id).toSet(),
        registry.keys.toSet(),
      );
      for (final skill in builtInSkills) {
        final (type, modalities) = registry[skill.id]!;
        expect(skill.skillType, type, reason: skill.id);
        expect(skill.requiredInputModalities, modalities, reason: skill.id);
      }
    });

    test('findBuiltInSkill returns null for unknown ID', () {
      expect(findBuiltInSkill('skill-does-not-exist-xyz'), isNull);
    });

    test('findBuiltInSkill returns null for an empty ID', () {
      // No skill uses '' as its id, so the linear scan must fall through.
      expect(findBuiltInSkill(''), isNull);
    });

    test('ships no design or research prompt skill: those are skills a user '
        'writes for themselves', () {
      expect(findBuiltInSkill(retiredDesignPromptSkillId), isNull);
      expect(findBuiltInSkill(retiredResearchPromptSkillId), isNull);
    });

    group('Flux cover art skill', () {
      late AiConfigSkill skill;

      setUp(() {
        final found = findBuiltInSkill(skillImageGenFluxId);
        expect(found, isNotNull, reason: 'Flux cover art skill missing');
        skill = found!;
      });

      test('is an imageGeneration skill on text modality', () {
        expect(skill.skillType, SkillType.imageGeneration);
        expect(skill.requiredInputModalities, [Modality.text]);
      });

      test('uses compact taskSummary context instead of fullTask JSON', () {
        expect(skill.contextPolicy, ContextPolicy.taskSummary);
        expect(
          skill.description,
          contains('short visual scene prompt'),
        );
      });

      test('instructions forbid text and UI artifacts', () {
        final instructions =
            '${skill.systemInstructions}\n${skill.userInstructions}'
                .toLowerCase();

        expect(instructions, contains('no readable text'));
        expect(instructions, contains('ui'));
        expect(instructions, contains('watermark'));
      });

      test('instructions keep the main action square-crop safe', () {
        final instructions =
            '${skill.systemInstructions}\n${skill.userInstructions}'
                .toLowerCase();

        expect(instructions, contains('16:9'));
        expect(instructions, contains('central square-safe area'));
        expect(instructions, contains('1:1 thumbnail crop'));
      });
    });

    test(
      'prompt-generation skills require text modality (not audio-only)',
      () {
        final promptSkills = builtInSkills.where(
          (s) => s.skillType == SkillType.promptGeneration,
        );
        for (final s in promptSkills) {
          expect(
            s.requiredInputModalities,
            [Modality.text],
            reason: '${s.id} should accept text-bearing entries',
          );
        }
      },
    );
  });

  group('skillRegistryProvider', () {
    test('defaults to the built-in skill set', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(skillRegistryProvider), same(builtInSkills));
    });

    test('can be overridden with a custom skill list', () {
      final custom = [builtInSkills.first];
      final container = ProviderContainer(
        overrides: [skillRegistryProvider.overrideWithValue(custom)],
      );
      addTearDown(container.dispose);

      expect(container.read(skillRegistryProvider), same(custom));
    });
  });
}
