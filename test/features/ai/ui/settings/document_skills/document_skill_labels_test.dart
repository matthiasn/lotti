import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/l10n/app_localizations_de.dart';

void main() {
  final messages = AppLocalizationsDe();

  test(
    'every default has a localized name and when-to-use; other ids none',
    () {
      for (final skill in documentSkillDefaults) {
        final name = documentSkillDefaultName(messages, skill.id);
        final when = documentSkillDefaultWhen(messages, skill.id);
        expect(name, isNotNull, reason: skill.id);
        expect(when, isNotNull, reason: skill.id);
      }
      // Nine distinct names: no default borrowed another's label.
      expect(
        documentSkillDefaults
            .map((skill) => documentSkillDefaultName(messages, skill.id))
            .toSet(),
        hasLength(documentSkillDefaults.length),
      );
      expect(documentSkillDefaultName(messages, 'document-skill-own'), isNull);
      expect(documentSkillDefaultWhen(messages, 'document-skill-own'), isNull);
    },
  );

  test("a default as shipped reads in the reader's language; the user's "
      'words stay as written', () {
    final meeting = findDocumentSkillDefault(documentSkillMeetingSummaryId)!;

    expect(
      documentSkillLabels(
        messages,
        DocumentSkill(skill: meeting, defaultSkill: meeting),
      ),
      (
        name: 'Besprechungsprotokoll',
        when: messages.documentSkillDefaultMeetingWhen,
      ),
    );

    final changed = meeting.copyWith(
      id: documentSkillCustomizationId(meeting.id),
      name: 'Standup notes',
      description: 'After the standup',
    );
    expect(
      documentSkillLabels(
        messages,
        DocumentSkill(skill: changed, defaultSkill: meeting),
      ),
      (name: 'Standup notes', when: 'After the standup'),
    );

    final own = meeting.copyWith(
      id: 'document-skill-own',
      name: 'Release notes',
      description: null,
    );
    expect(
      documentSkillLabels(messages, DocumentSkill(skill: own)),
      (name: 'Release notes', when: ''),
    );
  });
}
