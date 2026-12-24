import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/events/logic/event_report_draft.dart';

void main() {
  const sources = [
    (id: 'event', text: 'The event itself'),
    (id: 'memo', text: 'Voice memo'),
    (id: 'photo', text: 'Photo'),
  ];

  group('parseEventReport', () {
    test('reads paragraphs of sentences with the entries they rest on, past '
        'whatever stands around the answer', () {
      final text = parseEventReport(r'''
Here you go:
```json
{"paragraphs": [
  [{"text": "We rowed  out\nat six.", "sources": [1, 2, 2]}, {"text": "It rained.", "sources": []}],
  [],
  [{"text": "Then the sun came.", "sources": ["3", 9, 0, null]}, {"text": " "}, 7]
]}
```''', sources)!;

      expect(
        text.markdown,
        'We rowed out at six. It rained.\n\nThen the sun came.',
      );
      expect(text.passages, const [
        DocumentPassage(
          text: 'We rowed out at six.',
          sourceIds: ['event', 'memo'],
        ),
        DocumentPassage(text: 'It rained.'),
        DocumentPassage(text: 'Then the sun came.', sourceIds: ['photo']),
      ]);
    });

    test('is null for an answer without a sentence', () {
      for (final answer in [
        'I cannot do that.',
        '{"paragraphs": []}',
        '{"paragraphs": "none"}',
        '{"text": }',
      ]) {
        expect(parseEventReport(answer, sources), isNull, reason: answer);
      }
    });
  });

  const rowed = DocumentPassage(text: 'We rowed out.', sourceIds: ['old']);
  const rained = DocumentPassage(text: 'It rained.', confirmed: true);
  const home = DocumentPassage(text: 'We went home.', sourceIds: ['old']);
  const report = (
    markdown:
        'We rowed out. It rained. Best day ever!\n\nMy own paragraph.\n\n'
        'We went home.',
    passages: [rowed, rained, home],
  );

  test('a report is numbered by what a change can stand after, and says which '
      'parts the user wrote', () {
    expect(
      numberedEventReport(report),
      '1. We rowed out.\n'
      "2. It rained. [the user's own words]\n"
      "3. Best day ever! [the user's own words]\n"
      "4. My own paragraph. [the user's own words]\n"
      '5. We went home.',
    );
  });

  group('reviseEventReport', () {
    EventReportText? revise(String changes) =>
        reviseEventReport(report, '{"changes": $changes}', sources);
    const own = 'Best day ever!';

    test('adds sentences where they belong and keeps every other word', () {
      final text = revise('''
[
  {"after": 0, "sentences": [{"text": "Up at five.", "sources": [2]}]},
  {"after": 3, "sentences": [{"text": "Even the oars broke.", "sources": [2]}]},
  {"after": 5, "newParagraph": true, "sentences": [{"text": "What a night.", "sources": []}]}
]''')!;

      expect(
        text.markdown,
        'Up at five. We rowed out. It rained. Best day ever! Even the oars '
        'broke.\n\nMy own paragraph.\n\nWe went home.\n\nWhat a night.',
      );
      expect(text.passages, const [
        DocumentPassage(text: 'Up at five.', sourceIds: ['memo']),
        rowed,
        rained,
        DocumentPassage(text: 'Even the oars broke.', sourceIds: ['memo']),
        home,
        DocumentPassage(text: 'What a night.'),
      ]);
    });

    test('puts a sentence of its own right, and forgets where the old one came '
        'from', () {
      final text = revise(
        '[{"replace": 1, "sentences": [{"text": "We sailed out.", '
        '"sources": [2]}]}]',
      )!;

      expect(text.markdown, startsWith('We sailed out. It rained.'));
      expect(text.passages, const [
        DocumentPassage(text: 'We sailed out.', sourceIds: ['memo']),
        rained,
        home,
      ]);
    });

    test('never takes away what the user wrote or confirmed: the correction '
        'stands behind it', () {
      for (final (number, kept) in [
        (2, 'It rained. No, it poured.'),
        (3, 'Best day ever! No, it poured.'),
        (4, 'My own paragraph. No, it poured.'),
      ]) {
        final text = revise(
          '[{"replace": $number, "sentences": [{"text": "No, it poured.", '
          '"sources": [2]}]}]',
        )!;
        expect(text.markdown, contains(kept));
      }
    });

    test("does not say the user's own words again, which would then pass for "
        "the model's", () {
      final text = revise(
        '[{"after": 5, "sentences": [{"text": "Best day ever!", '
        '"sources": [2]}, {"text": "Skipper sang.", "sources": [2]}]}]',
      )!;
      expect(text.markdown, endsWith('We went home. Skipper sang.'));
      expect('Best day ever!'.allMatches(text.markdown), hasLength(1));
      expect(text.passages.map((it) => it.text), isNot(contains(own)));

      // Nothing else to say: read, and left as it is.
      final same = revise(
        '[{"after": 5, "sentences": [{"text": "$own", "sources": [2]}]}]',
      )!;
      expect(same.markdown, report.markdown);
      expect(same.passages, report.passages);
    });

    test("takes out its own sentence where the user's words already say it "
        'right', () {
      final text = revise(
        '[{"replace": 1, "sentences": [{"text": "$own", "sources": [2]}]}, '
        '{"replace": 5, "sentences": [{"text": "$own", "sources": [2]}]}]',
      )!;
      expect(text.markdown, 'It rained. $own\n\nMy own paragraph.');
      expect(text.passages, [rained]);

      // What the user confirmed stays also then.
      final kept = revise(
        '[{"replace": 2, "sentences": [{"text": "$own", "sources": [2]}]}]',
      )!;
      expect(kept.markdown, report.markdown);
    });

    test('puts what is asked for past the end at the end', () {
      for (final place in ['"after": 99', '"after": 1, "replace": 99']) {
        final text = revise(
          '[{$place, "sentences": [{"text": "Not lost.", "sources": [2]}]}]',
        )!;
        expect(text.markdown, contains('Not lost.'), reason: place);
      }
      expect(
        revise('[{"after": 99, "sentences": [{"text": "Not lost."}]}]')!
            .markdown,
        endsWith('We went home. Not lost.'),
      );
    });

    test('gives a sentence that stays word for word the source it lacked', () {
      const alone = (
        markdown: 'It poured.',
        passages: [DocumentPassage(text: 'It poured.')],
      );
      final text = reviseEventReport(
        alone,
        '{"changes": [{"replace": 1, "sentences": '
        '[{"text": "It poured.", "sources": [2]}]}]}',
        sources,
      )!;

      expect(text.markdown, 'It poured.');
      expect(text.passages, const [
        DocumentPassage(text: 'It poured.', sourceIds: ['memo']),
      ]);
    });

    test('leaves the report as it is when no change is asked for, and is null '
        'when none of those asked for can be made or the answer cannot be '
        'read', () {
      for (final changes in [
        '[{"after": -1, "sentences": [{"text": "Lost."}]}]',
        '[{"sentences": [{"text": "Lost."}]}, 3, {"after": 1}]',
      ]) {
        expect(revise(changes), isNull, reason: changes);
      }
      final text = revise('[]')!;
      expect(text.markdown, report.markdown);
      expect(text.passages, report.passages);
      expect(reviseEventReport(report, 'Nothing to add.', sources), isNull);
    });
  });
}
