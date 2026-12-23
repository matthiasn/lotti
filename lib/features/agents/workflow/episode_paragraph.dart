import 'package:lotti/classes/project_data.dart';

/// The `episode` argument of a report: the paragraph an event or a finished
/// project is remembered by. The time tunnel shows it on the opened card.
const episodeArgDescription =
    'One paragraph of plain prose to read again years from now: when it was, '
    'who was along, how long it took, where, and what went wrong on the way. '
    'Only what the record says; leave out what it does not.';

/// How both agents write it.
const episodeRules = '''
The episode is one paragraph the user reads again years from now, in the time
tunnel. Two to six sentences of plain prose: no heading, list, link or emoji.

- Say when it was, who was along, how long it took and where, woven into the
  story. Write dates and times as people say them: "a Saturday in March",
  "four hours instead of two".
- Tell what went wrong on the way and how it turned out, when the record says
  so. The wrong boots are often what brings a day back. Say it kindly, and
  blame nobody.
- Speak to the user as "you": they were there, and it is their memory. Call
  everybody else by name, and use no pronoun that guesses their gender.
- Use only what you were given. What it does not say stays out without a word:
  never write that something is unknown, not recorded or missing, and never
  mention the record, a photo or a voice memo as such. Two sentences are fine
  when there is little.
- Never guess or hint at a place from a photo. Never turn the time a photo or
  recording was made into a time or a length of the event, and give no length
  when no duration is recorded or told.
- Do not judge or draw a lesson.''';

/// The paragraph as the model passed it, on one line, or null without one.
String? episodeFrom(Object? raw) {
  if (raw is! String) return null;
  final text = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  return text.isEmpty ? null : text;
}

/// Whether [status] is an end, after which a project can be told as a whole.
bool isFinishedProject(ProjectStatus? status) =>
    status is ProjectCompleted || status is ProjectArchived;

/// Asks for the paragraph a report lost that the one before it had, in a request
/// of its own once the run is over. The report is kept as it is, also when that
/// fails; the model may pass it again, whole.
const episodeMissingPrompt =
    'Saved, but without `episode`, which the report before had. Unless there '
    'is nothing left to tell, call this tool once more with all the same '
    'fields and a new `episode`.';

/// The weekday of [at] for a prompt, which a model gets wrong when it works it
/// out. Spelled out, as a formatter needs its locale loaded.
String promptWeekday(DateTime at) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][at.weekday - 1];
