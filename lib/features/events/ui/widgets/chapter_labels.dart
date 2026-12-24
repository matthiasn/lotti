import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/state/event_chapters.dart';
import 'package:lotti/l10n/app_localizations.dart';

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
