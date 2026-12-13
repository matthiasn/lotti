import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/utils/relative_age_label.dart';

/// Who wrote [version], in words: the user by hand, the user restoring an
/// older version, or the agent (ADR 0167) — named by its writing skill when a
/// default skill wrote the version (ADR 0186).
String taskDocumentAuthorship(
  AppLocalizations messages,
  TaskDocumentVersionEntry version,
) {
  if (version.data.restoredFromVersionId != null) {
    return messages.taskDocumentsRestoredByYou;
  }
  return switch (version.data.author) {
    TaskDocumentAuthor.user => messages.taskDocumentsWrittenByYou,
    TaskDocumentAuthor.agent => switch (version.data.skillId) {
      final String id => switch (documentSkillDefaultName(messages, id) ??
          _retiredSkillName(messages, id)) {
        final String skill => messages.taskDocumentsWrittenWithSkill(skill),
        null => messages.taskDocumentsWrittenByAgent,
      },
      null => messages.taskDocumentsWrittenByAgent,
    },
  };
}

/// Who wrote [version] and how long ago — "Written by you · 2 h ago" — for
/// a line that stands beside the version's number rather than repeating it.
String taskDocumentAuthorLine(
  AppLocalizations messages,
  TaskDocumentVersionEntry version, {
  required DateTime now,
}) =>
    '${taskDocumentAuthorship(messages, version)} · '
    '${relativeAgeOrDateLabel(messages, at: version.meta.createdAt, now: now)}';

/// One line about [version]: its number, who wrote it and how long ago —
/// "v3 · Written by you · 2 h ago".
String taskDocumentVersionLine(
  AppLocalizations messages,
  TaskDocumentVersionEntry version, {
  required DateTime now,
}) =>
    '${messages.taskDocumentsVersion(version.data.number)} · '
    '${taskDocumentAuthorLine(messages, version, now: now)}';

/// The name of a writing skill that no longer ships, for the documents it
/// wrote before it was retired.
String? _retiredSkillName(AppLocalizations messages, String id) => switch (id) {
  retiredDesignPromptSkillId => messages.designPromptGenerationCardTitle,
  retiredResearchPromptSkillId => messages.researchPromptGenerationCardTitle,
  _ => null,
};

/// What a writing skill said [version]'s text is, for under [document]'s
/// title — or null when it gave none, or gave the title back: a line that
/// repeats the title says nothing.
String? taskDocumentOneLiner(
  TaskDocumentEntry document,
  TaskDocumentVersionEntry? version,
) {
  final oneLiner = version?.data.oneLiner?.trim();
  if (oneLiner == null || oneLiner.isEmpty) return null;
  String words(String text) => text.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
    '',
  );
  return words(oneLiner) == words(document.data.title) ? null : oneLiner;
}
