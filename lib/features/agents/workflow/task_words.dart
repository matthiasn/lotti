import 'dart:ui';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/agents/util/language_of_words.dart';

/// Reads the language the app is shown in.
typedef AppLocaleReader = Future<Locale> Function();

/// The device's language, which the app follows unless the user chose another.
Future<Locale> platformLocale() async => PlatformDispatcher.instance.locale;

/// What the user said and wrote for a task, and the language it is in.
///
/// A model left to find the language on its own sometimes answers in another
/// one: an English voice note got a German title and report. So while a task
/// has no language, the wake is told which one the user's words are in
/// ([languageSection]) and the first choice is checked against them
/// ([objectionTo]).
class TaskWords {
  /// The words of [task] and its [linkedEntries], or the task's title where
  /// there are none: next to a recording the title may be the agent's own.
  factory({
    required Task? task,
    required List<JournalEntity> linkedEntries,
  }) {
    final title = task?.data.title;
    final said = [
      for (final entry in [?task, ...linkedEntries]) ?_wordsOf(entry),
    ];
    return TaskWords._(said.isEmpty ? (title ?? '').trim() : said.join('\n'));
  }

  new _(this._text) : language = languageOfWords(_text);

  final String _text;

  /// The language the words are in, or null when that isn't clear.
  final SupportedLanguage? language;

  bool get isEmpty => _text.isEmpty;

  /// Tells the agent of a task without a language which one to write in.
  /// [appLocale] stands in until the user has said something.
  String languageSection({required Locale appLocale}) {
    final String text;
    if (isEmpty) {
      final app =
          SupportedLanguage.fromCode(appLocale.languageCode) ??
          SupportedLanguage.en;
      text =
          'The task has no language yet and the user has not said or written '
          'anything. Write in ${app.name} (`${app.code}`), the language of '
          'their app, and do not call `set_task_language`.';
    } else if (language case final language?) {
      text =
          "The task has no language yet. The user's own words are in "
          '${language.name} (`${language.code}`): write the title and every '
          'report field in ${language.name} and set the language to '
          '`${language.code}`, unless the user asks for another one.';
    } else {
      text =
          'The task has no language yet. Take it from the words the user said '
          'or wrote, never from names, places or dates, and write the title '
          'and every report field in it.';
    }
    return '## Task Language\n$text\n\n';
  }

  /// Why [languageCode] can't be right for these words, or null when it can.
  ///
  /// Only a language [languageOfWords] tells apart is objected to, so a close
  /// relative it doesn't know is left to the model.
  String? objectionTo(String languageCode) {
    if (isEmpty) {
      return 'Not set: the user has not said or written anything yet, so there '
          'is no language to detect. Only if they asked for this one, repeat '
          'this call.';
    }
    final claimed = SupportedLanguage.fromCode(
      languageCode.trim().toLowerCase(),
    );
    final heard = language;
    if (heard == null || claimed == heard) return null;
    if (!recognizedLanguages.contains(claimed)) return null;
    return "Not set: the user's own words are in ${heard.name} "
        '(`${heard.code}`), not ${claimed!.name}. Call set_task_language with '
        '`${heard.code}` and write the title and the report in ${heard.name}. '
        'Only if the user asked for ${claimed.name}, repeat this call.';
  }

  static String? _wordsOf(JournalEntity entry) {
    final written = entry.entryText?.plainText;
    // An edited text stands for the recording, as in the task log.
    final words = switch (entry) {
      JournalAudio(:final data) =>
        written ?? data.transcripts?.lastOrNull?.transcript,
      JournalEntry() || JournalImage() || Task() => written,
      _ => null,
    }?.trim();
    return words == null || words.isEmpty ? null : words;
  }
}
