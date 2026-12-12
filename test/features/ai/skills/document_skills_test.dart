import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';

void main() {
  test(
    'the defaults keep the four prompt skills under their menu ids, and add '
    'the document-only ones, every id unique',
    () {
      final ids = documentSkillDefaults.map((skill) => skill.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(
        ids,
        containsAll([
          skillPromptGenId,
          skillImagePromptGenId,
          skillDesignPromptId,
          skillResearchPromptId,
          documentSkillGeneralId,
          documentSkillMeetingSummaryId,
          documentSkillStatusReportId,
          documentSkillFollowUpEmailId,
          documentSkillOnePagerId,
        ]),
      );
      expect(ids.first, documentSkillGeneralId);
    },
  );

  test(
    'the document-only defaults stay out of the entry menu and say when to '
    'use them',
    () {
      for (final skill in documentSkillDefaults) {
        expect(skill.description, isNotEmpty, reason: skill.id);
        if (findBuiltInSkill(skill.id) != null) continue;
        expect(skill.skillType, SkillType.promptGeneration);
        expect(skill.contextPolicy, ContextPolicy.fullTask);
        expect(isStoredDocumentSkillId(skill.id), isFalse);
      }
      expect(
        builtInSkills.map((skill) => skill.id),
        isNot(contains(documentSkillMeetingSummaryId)),
      );
    },
  );

  test("a customization's id is derived from its default and leads back", () {
    final id = documentSkillCustomizationId(skillPromptGenId);
    expect(id, documentSkillCustomizationId(skillPromptGenId));
    expect(isStoredDocumentSkillId(id), isTrue);
    expect(documentSkillDefaultIdOf(id), skillPromptGenId);

    final own = newDocumentSkillId();
    expect(isStoredDocumentSkillId(own), isTrue);
    expect(documentSkillDefaultIdOf(own), isNull);
    expect(newDocumentSkillId(), isNot(own));
  });

  test('a default is found by its id, and nothing by another', () {
    expect(
      findDocumentSkillDefault(documentSkillOnePagerId)?.name,
      'One-pager',
    );
    expect(findDocumentSkillDefault(skillTranscribeId), isNull);
  });
}
