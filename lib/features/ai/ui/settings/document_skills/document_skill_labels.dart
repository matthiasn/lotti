import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// The default writing skill [id]'s name in the reader's language, or null
/// for an id that names no default.
String? documentSkillDefaultName(AppLocalizations messages, String id) =>
    switch (id) {
      documentSkillGeneralId => messages.documentSkillDefaultGeneralName,
      skillPromptGenId => messages.documentSkillDefaultCodingName,
      skillImagePromptGenId => messages.documentSkillDefaultImageName,
      skillDesignPromptId => messages.documentSkillDefaultDesignName,
      skillResearchPromptId => messages.documentSkillDefaultResearchName,
      documentSkillMeetingSummaryId => messages.documentSkillDefaultMeetingName,
      documentSkillStatusReportId => messages.documentSkillDefaultStatusName,
      documentSkillFollowUpEmailId => messages.documentSkillDefaultEmailName,
      documentSkillOnePagerId => messages.documentSkillDefaultOnePagerName,
      _ => null,
    };

/// When to use the default writing skill [id], in the reader's language, or
/// null for an id that names no default.
String? documentSkillDefaultWhen(AppLocalizations messages, String id) =>
    switch (id) {
      documentSkillGeneralId => messages.documentSkillDefaultGeneralWhen,
      skillPromptGenId => messages.documentSkillDefaultCodingWhen,
      skillImagePromptGenId => messages.documentSkillDefaultImageWhen,
      skillDesignPromptId => messages.documentSkillDefaultDesignWhen,
      skillResearchPromptId => messages.documentSkillDefaultResearchWhen,
      documentSkillMeetingSummaryId => messages.documentSkillDefaultMeetingWhen,
      documentSkillStatusReportId => messages.documentSkillDefaultStatusWhen,
      documentSkillFollowUpEmailId => messages.documentSkillDefaultEmailWhen,
      documentSkillOnePagerId => messages.documentSkillDefaultOnePagerWhen,
      _ => null,
    };

/// [skill]'s name and when to use it as the library shows them: a default
/// the user has not changed reads in the reader's language; the user's own
/// words stay as they wrote them.
({String name, String when}) documentSkillLabels(
  AppLocalizations messages,
  DocumentSkill skill,
) {
  final shipped = skill.defaultSkill != null && !skill.isCustomized;
  return (
    name:
        (shipped ? documentSkillDefaultName(messages, skill.id) : null) ??
        skill.skill.name,
    when:
        (shipped ? documentSkillDefaultWhen(messages, skill.id) : null) ??
        skill.skill.description ??
        '',
  );
}
