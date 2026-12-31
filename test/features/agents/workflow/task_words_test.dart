import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/agents/workflow/task_words.dart';

import 'task_agent_workflow_test_helpers.dart';

final _day = DateTime(2024, 3, 15);
final _meta = Metadata(
  id: 'entry',
  createdAt: _day,
  updatedAt: _day,
  dateFrom: _day,
  dateTo: _day,
);

const _english = 'I have to plan the launch of our app and write to the team.';
const _german = 'Ich muss den Start planen und dann noch dem Team schreiben.';

JournalAudio _recording({List<String>? transcripts, String? edited}) =>
    JournalAudio(
      meta: _meta,
      entryText: edited == null ? null : EntryText(plainText: edited),
      data: AudioData(
        dateFrom: _day,
        dateTo: _day,
        duration: const Duration(seconds: 20),
        audioFile: 'a.m4a',
        audioDirectory: '/audio',
        transcripts: [
          for (final text in transcripts ?? const <String>[])
            AudioTranscript(
              created: _day,
              library: 'lib',
              model: 'model',
              detectedLanguage: '-',
              transcript: text,
            ),
        ],
      ),
    );

Task _titled(String title) {
  final task = makeWorkflowTestTask('task-001');
  return task.copyWith(data: task.data.copyWith(title: title));
}

TaskWords _words({
  String? title,
  String? note,
  List<JournalEntity> entries = const [],
}) => TaskWords(
  task: title == null
      ? null
      : _titled(title).copyWith(
          entryText: note == null ? null : EntryText(plainText: note),
        ),
  linkedEntries: entries,
);

void main() {
  group('whose words count', () {
    test("a recording outweighs the title, which may be the agent's", () {
      final words = _words(
        title: _german,
        entries: [
          _recording(transcripts: [_english]),
        ],
      );
      expect(words.language, SupportedLanguage.en);
    });

    test('the newest transcript counts, and an edited text over it', () {
      expect(
        _words(
          entries: [
            _recording(transcripts: [_german, _english]),
          ],
        ).language,
        SupportedLanguage.en,
      );
      expect(
        _words(
          entries: [
            _recording(transcripts: [_english], edited: _german),
          ],
        ).language,
        SupportedLanguage.de,
      );
    });

    test('a note counts', () {
      final note = JournalEntry(
        meta: _meta,
        entryText: const EntryText(plainText: _german),
      );
      expect(_words(entries: [note]).language, SupportedLanguage.de);
    });

    test("the task's own text counts", () {
      expect(
        _words(title: _english, note: _german).language,
        SupportedLanguage.de,
      );
    });

    test('the title stands in while nothing else has words', () {
      final silent = _recording();
      final measured = MeasurementEntry(
        meta: _meta,
        entryText: const EntryText(plainText: _german),
        data: MeasurementData(
          dateFrom: _day,
          dateTo: _day,
          value: 1,
          dataTypeId: 'water',
        ),
      );
      final words = _words(title: _english, entries: [silent, measured]);
      expect(words.language, SupportedLanguage.en);
      expect(_words(title: '  ', entries: [silent]).isEmpty, isTrue);
      expect(_words().isEmpty, isTrue);
    });
  });

  group('languageSection', () {
    String section(TaskWords words, [String locale = 'en']) =>
        words.languageSection(appLocale: Locale(locale));

    test('names the language of the words', () {
      expect(
        section(_words(title: _english), 'de'),
        allOf(startsWith('## Task Language\n'), contains('English (`en`)')),
      );
    });

    test('names the language of the app while nothing was said', () {
      expect(section(_words(), 'de'), contains('German (`de`)'));
      expect(section(_words(), 'xx'), contains('English (`en`)'));
    });

    test('names none when the words leave it open', () {
      final text = section(_words(title: 'Go-to-Market'));
      expect(text, contains('never from names'));
      expect(text, isNot(contains('(`')));
    });
  });

  group('objectionTo', () {
    test('objects to another language, and names the right one', () {
      expect(
        _words(title: _english).objectionTo(' DE '),
        contains('are in English (`en`), not German'),
      );
    });

    test('accepts the right one', () {
      expect(_words(title: _english).objectionTo('en'), isNull);
    });

    test('accepts one it cannot tell apart, and any for unclear words', () {
      expect(_words(title: _english).objectionTo('pcm'), isNull);
      expect(_words(title: _english).objectionTo('??'), isNull);
      expect(_words(title: 'Go-to-Market').objectionTo('de'), isNull);
    });

    test('objects to any while nothing was said', () {
      expect(_words().objectionTo('en'), contains('has not said or written'));
    });
  });
}
