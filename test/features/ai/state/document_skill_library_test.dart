import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  final now = DateTime(2026, 12, 12, 9);
  final codingPrompt = findDocumentSkillDefault(skillPromptGenId)!;
  final customizedCoding = codingPrompt.copyWith(
    id: documentSkillCustomizationId(skillPromptGenId),
    name: 'Coding prompt for the penguin app',
    systemInstructions: 'Always name the Flutter version.',
    createdAt: DateTime(2026, 12),
  );
  final own = codingPrompt.copyWith(
    id: '${documentSkillIdPrefix}own-1',
    name: 'roll-call brief',
  );
  final ownEarlier = own.copyWith(
    id: '${documentSkillIdPrefix}own-2',
    name: 'Ice report',
  );

  late MockAiConfigRepository repository;
  late DocumentSkillLibrary library;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    repository = MockAiConfigRepository();
    library = DocumentSkillLibrary(repository);
    when(() => repository.saveConfig(any())).thenAnswer((_) async {});
    when(() => repository.deleteConfig(any())).thenAnswer((_) async {});
  });

  void stored(List<AiConfig> configs) => when(
    () => repository.getConfigsByType(AiConfigType.skill),
  ).thenAnswer((_) async => configs);

  AiConfigSkill saved() =>
      verify(() => repository.saveConfig(captureAny())).captured.single
          as AiConfigSkill;

  group('mergeDocumentSkills', () {
    test(
      "lists the defaults in order, each in the user's version where one is "
      'stored, then their own skills by name',
      () {
        final skills = mergeDocumentSkills([own, customizedCoding, ownEarlier]);

        expect(
          skills.map((skill) => skill.id),
          [
            ...documentSkillDefaults.map((skill) => skill.id),
            ownEarlier.id,
            own.id,
          ],
        );
        final coding = skills.firstWhere((s) => s.id == skillPromptGenId);
        expect(coding.skill, customizedCoding);
        expect(coding.isCustomized, isTrue);
        expect(coding.isDeletable, isFalse);
        final general = skills.first;
        expect(general.isCustomized, isFalse);
        expect(skills.last.isDeletable, isTrue);
        expect(skills.last.isCustomized, isFalse);
      },
    );

    test('ignores deleted rows and skills of another kind', () {
      final skills = mergeDocumentSkills([
        own.copyWith(deletedAt: now),
        findBuiltInSkill(skillTranscribeId)!,
        fallbackAiConfig,
      ]);

      expect(skills, hasLength(documentSkillDefaults.length));
      expect(skills.any((skill) => skill.isCustomized), isFalse);
    });

    test(
      "keeps the user's version of a default that no longer ships as a skill "
      'of their own, so the design prompt they edited does not vanish',
      () {
        final editedDesign = own.copyWith(
          id: documentSkillCustomizationId(retiredDesignPromptSkillId),
          name: 'Design brief for the penguin app',
        );

        final skills = mergeDocumentSkills([editedDesign]);

        expect(skills, hasLength(documentSkillDefaults.length + 1));
        final kept = skills.last;
        expect(kept.skill, editedDesign);
        expect(kept.isDeletable, isTrue);
        expect(kept.isCustomized, isFalse);
      },
    );
  });

  group('DocumentSkillLibrary', () {
    test('finds a skill by the id documents record, else null', () async {
      stored([customizedCoding]);

      expect((await library.find(skillPromptGenId))?.skill, customizedCoding);
      expect(await library.find('skill-unknown'), isNull);
    });

    test('watches the stored skills as the merged list', () async {
      when(
        () => repository.watchConfigsByType(AiConfigType.skill),
      ).thenAnswer((_) => Stream.value([own]));

      final skills = await library.watch().first;

      expect(skills.last.skill, own);
    });

    test(
      "saving a default stores the user's version under the derived id, "
      'leaving the shipped one untouched',
      () async {
        await withClock(Clock.fixed(now), () async {
          await library.save(
            DocumentSkill(skill: codingPrompt, defaultSkill: codingPrompt),
            name: 'Coding prompt',
            description: 'When to use it',
            instructions: 'Name the Flutter version.',
            preferredModelId: 'model-1',
          );
        });

        final skill = saved();
        expect(skill.id, documentSkillCustomizationId(skillPromptGenId));
        expect(skill.name, 'Coding prompt');
        expect(skill.description, 'When to use it');
        expect(skill.systemInstructions, 'Name the Flutter version.');
        expect(skill.userInstructions, codingPrompt.userInstructions);
        expect(skill.preferredModelId, 'model-1');
        expect(skill.isPreconfigured, isFalse);
        expect(skill.createdAt, now);
        expect(skill.updatedAt, now);
      },
    );

    test(
      "saving the user's version again keeps its id and creation time",
      () async {
        await withClock(Clock.fixed(now), () async {
          await library.save(
            DocumentSkill(skill: customizedCoding, defaultSkill: codingPrompt),
            name: 'Renamed',
            description: '',
            instructions: 'x',
            preferredModelId: null,
          );
        });

        final skill = saved();
        expect(skill.id, customizedCoding.id);
        expect(skill.createdAt, customizedCoding.createdAt);
        expect(skill.preferredModelId, isNull);
      },
    );

    test('saving their own skill keeps its id', () async {
      await library.save(
        DocumentSkill(skill: own),
        name: 'Roll-call brief',
        description: 'd',
        instructions: 'i',
        preferredModelId: null,
      );

      expect(saved().id, own.id);
    });

    test('creates a skill of their own under a fresh id', () async {
      final id = await withClock(
        Clock.fixed(now),
        () => library.create(
          name: 'Fish delivery note',
          description: 'For delivery notes',
          instructions: 'List the fish.',
          preferredModelId: null,
        ),
      );

      final skill = saved();
      expect(skill.id, id);
      expect(isStoredDocumentSkillId(id), isTrue);
      expect(documentSkillDefaultIdOf(id), isNull);
      expect(skill.systemInstructions, 'List the fish.');
      expect(skill.isPreconfigured, isFalse);
      expect(skill.createdAt, now);
    });

    test('duplicates a skill under a fresh id and the given name', () async {
      final id = await library.duplicate(
        DocumentSkill(skill: customizedCoding, defaultSkill: codingPrompt),
        name: 'Coding prompt (copy)',
      );

      final skill = saved();
      expect(skill.id, id);
      expect(id, isNot(customizedCoding.id));
      expect(skill.name, 'Coding prompt (copy)');
      expect(skill.systemInstructions, customizedCoding.systemInstructions);
    });

    test('deletes their own skill', () async {
      await library.delete(DocumentSkill(skill: own));

      verify(() => repository.deleteConfig(own.id)).called(1);
    });

    test(
      "resets a customized default by deleting the user's version, and "
      'leaves an unchanged default alone, deleted or reset',
      () async {
        final customized = DocumentSkill(
          skill: customizedCoding,
          defaultSkill: codingPrompt,
        );
        await library.reset(customized);
        verify(() => repository.deleteConfig(customizedCoding.id)).called(1);

        await library.delete(customized);
        verify(() => repository.deleteConfig(customizedCoding.id)).called(1);

        final shipped = DocumentSkill(
          skill: codingPrompt,
          defaultSkill: codingPrompt,
        );
        await library.reset(shipped);
        await library.delete(shipped);
        verifyNever(() => repository.deleteConfig(skillPromptGenId));
      },
    );
  });
}
