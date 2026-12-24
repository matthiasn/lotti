import 'package:intl/intl.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/state/event_chapters.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// Whether [chapter] was changed after the user sealed it.
bool isChangedSinceSealed(TaskDocumentData chapter) =>
    chapter.seal != null && chapter.seal!.versionId != chapter.current?.id;

/// When [chapter] was sealed, and whether it was changed since; null for a
/// draft.
String? chapterSealLabel(AppLocalizations messages, TaskDocumentData chapter) {
  final seal = chapter.seal;
  if (seal == null) return null;
  final date = DateFormat.yMMMd(
    messages.localeName,
  ).format(seal.sealedAt.toLocal());
  return isChangedSinceSealed(chapter)
      ? messages.eventChaptersSealedOnChanged(date)
      : messages.eventChaptersSealedOn(date);
}

/// Why the last try wrote nothing, in the provider's own words where it said
/// something; null when nothing went wrong.
String? chapterProblemLabel(
  AppLocalizations messages,
  ChapterWriting writing,
) => switch (writing.problem) {
  null => null,
  ChapterWriteProblem.noModel => messages.eventChaptersNoModel,
  ChapterWriteProblem.nothingNew => messages.eventChaptersNothingNew,
  ChapterWriteProblem.changed => messages.eventChaptersChanged,
  ChapterWriteProblem.failed => writing.detail ?? messages.eventChaptersFailed,
};
