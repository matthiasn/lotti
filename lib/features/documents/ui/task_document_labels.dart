import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/utils/relative_age_label.dart';

/// Who wrote [version], in words: the user by hand, the user restoring an
/// older version, or the agent (ADR 0167) — named by its writing skill when
/// the version is a coding prompt.
String taskDocumentAuthorship(
  AppLocalizations messages,
  TaskDocumentVersionEntry version,
) {
  if (version.data.restoredFromVersionId != null) {
    return messages.taskDocumentsRestoredByYou;
  }
  return switch (version.data.author) {
    TaskDocumentAuthor.user => messages.taskDocumentsWrittenByYou,
    TaskDocumentAuthor.agent when version.data.skillId == skillPromptGenId =>
      messages.taskDocumentsWrittenAsCodingPrompt,
    TaskDocumentAuthor.agent => messages.taskDocumentsWrittenByAgent,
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
