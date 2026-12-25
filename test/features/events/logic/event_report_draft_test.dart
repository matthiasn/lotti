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

  group('a change of the report', () {
    EventReportText? change(String paragraphs) => parseEventReport(
      '{"paragraphs": $paragraphs}',
      sources,
      current: report,
    );
    const own = 'Best day ever!';

    test('keeps the parts it names as they are, and what it does not name is '
        'gone', () {
      final text = change('''
[[{"keep": 1}, {"keep": "3"}, {"text": "Even the oars broke.", "sources": [2]}],
 [{"keep": 4}, {"keep": 1}, {"keep": 99}]]''')!;

      expect(
        text.markdown,
        'We rowed out. Best day ever! Even the oars broke.\n\n'
        'My own paragraph.',
      );
      expect(text.passages, const [
        rowed,
        DocumentPassage(text: 'Even the oars broke.', sourceIds: ['memo']),
      ]);
    });

    test('a sentence made from others rests on what they rested on', () {
      final text = change(
        '[[{"text": "Out and home again.", "from": [1, 5, 9, 0], '
        '"sources": [2]}]]',
      )!;
      expect(text.passages, const [
        DocumentPassage(
          text: 'Out and home again.',
          sourceIds: ['old', 'memo'],
        ),
      ]);
    });

    test('a sentence that comes back word for word is the one it was, with '
        'the source it lacked', () {
      final text = change(
        '[[{"text": "We  rowed out.", "sources": [2]}, '
        '{"text": "It rained.", "sources": []}, '
        '{"text": "$own", "sources": [2]}]]',
      )!;
      expect(text.markdown, 'We rowed out. It rained. $own');
      expect(text.passages, const [
        DocumentPassage(text: 'We rowed out.', sourceIds: ['old', 'memo']),
        rained,
      ]);
    });

    test("does not say the user's own words again, which would then pass for "
        "the model's", () {
      final text = change(
        '[[{"keep": 3}, {"text": "Best day", "sources": [2]}, '
        '{"text": "Skipper sang.", "sources": [2]}]]',
      )!;
      expect(text.markdown, '$own Skipper sang.');
      expect(text.passages.map((it) => it.text), ['Skipper sang.']);
    });

    test('is none when only the space between the sentences would differ', () {
      EventReportText? read(String paragraphs) => parseEventReport(
        '{"paragraphs": $paragraphs}',
        sources,
        current: (markdown: 'One.  Two.\n\n\nThree.', passages: const []),
      );
      expect(
        read('[[{"keep": 1}], [{"keep": 2}]]')!.markdown,
        'One.  Two.\n\n\nThree.',
      );
      expect(
        read('[[{"keep": 1}, {"keep": 2}]]')!.markdown,
        'One.  Two. Three.',
      );
    });

    test("leaves a heading and a list of the user's alone in their "
        'paragraph', () {
      final text = parseEventReport(
        '{"paragraphs": [[{"text": "So."}, {"keep": 1}, {"keep": 2}, '
        '{"text": "Done."}]]}',
        sources,
        current: (markdown: '# Oars\n\n- one\n- two', passages: const []),
      )!;
      expect(text.markdown, 'So.\n\n# Oars\n\n- one\n- two\n\nDone.');
    });

    test('reads one paragraph without the list around it', () {
      expect(
        change('[{"keep": 1}, {"keep": 5}]')!.markdown,
        'We rowed out. We went home.',
      );
    });
  });
}
