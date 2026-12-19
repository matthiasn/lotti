import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tts/model/read_along_passage.dart';

void main() {
  String said(ReadAlongPassage p, ({int start, int end}) range) =>
      p.text.substring(range.start, range.end);

  group('fromMarkdown', () {
    test('speaks each line without its Markdown, keeping one pause for a '
        'paragraph break', () {
      final passage = ReadAlongPassage.fromMarkdown(
        'Two items **left**.\n\n\n## Goal\n- Ship [the card](https://x).\n'
        '1. Review it.\n\n---\n\nDone.',
      );

      expect(
        passage.text,
        'Two items left.\n\nGoal\nShip the card.\n1. Review it.\n\nDone.',
      );
    });

    test('tells headings, items and paragraphs apart, one block a line', () {
      final passage = ReadAlongPassage.fromMarkdown(
        '# Plan\n\nFirst. Second.\n- One.\n* Two.\n3) Three.',
      );

      expect(passage.blocks.map((b) => b.kind), [
        ReadAlongBlockKind.heading,
        ReadAlongBlockKind.paragraph,
        ReadAlongBlockKind.item,
        ReadAlongBlockKind.item,
        ReadAlongBlockKind.item,
      ]);
      expect(
        passage.blocks.map((b) => passage.text.substring(b.start, b.end)),
        ['Plan', 'First. Second.', 'One.', 'Two.', '3) Three.'],
      );
    });

    test('splits a line into its sentences, never across lines, and keeps '
        'titles and initials inside theirs', () {
      final passage = ReadAlongPassage.fromMarkdown(
        'Dr. Pinguin met J. Doe. Then they left!\nNext line',
      );

      expect(passage.sentences.map((s) => said(passage, s)), [
        'Dr. Pinguin met J. Doe.',
        'Then they left!',
        'Next line',
      ]);
    });

    test('says what a code fence holds as written, without its fences', () {
      final passage = ReadAlongPassage.fromMarkdown(
        'Before.\n~~~text\n---\n# not a heading\n~~~\n```\n**kept**\n```',
      );

      expect(passage.text, 'Before.\n---\n# not a heading\n**kept**');
      expect(
        passage.blocks.map((b) => b.kind),
        everyElement(ReadAlongBlockKind.paragraph),
      );
    });

    test('a fence closes only on a run of its own marker, as long, with '
        'nothing after it', () {
      final passage = ReadAlongPassage.fromMarkdown(
        '~~~text\n~~~not-a-close\n```\n---\n~~~~\nAfter.\n'
        '````\n```\n````',
      );

      expect(passage.text, '~~~not-a-close\n```\n---\nAfter.\n```');
    });

    test('a fence keeps its lines as written, and only an unindented run '
        'closes it', () {
      final passage = ReadAlongPassage.fromMarkdown(
        '```\n  indented\n\n\n    ```\ny\n```\nAfter.',
      );

      expect(passage.text, '  indented\n\n\n    ```\ny\nAfter.');
    });

    test('an empty summary has nothing to read', () {
      final passage = ReadAlongPassage.fromMarkdown('  \n ');
      expect(passage.text, '');
      expect(passage.blocks, isEmpty);
      expect(passage.sentences, isEmpty);
    });
  });

  group('sentenceAt', () {
    final passage = ReadAlongPassage.fromMarkdown('One. Two. Three.');
    // A voice that says a character every 100 ms.
    Duration timeOf(int offset) => Duration(milliseconds: offset * 100);

    test('is the last sentence the voice has started', () {
      expect(passage.sentenceAt(Duration.zero, timeOf), 0);
      expect(passage.sentenceAt(const Duration(milliseconds: 499), timeOf), 0);
      expect(passage.sentenceAt(const Duration(milliseconds: 500), timeOf), 1);
      expect(passage.sentenceAt(const Duration(seconds: 60), timeOf), 2);
    });

    test('is none before the first, or for a track without words', () {
      expect(
        passage.sentenceAt(
          Duration.zero,
          (offset) => Duration(milliseconds: 100 + offset),
        ),
        -1,
      );
      expect(passage.sentenceAt(Duration.zero, (_) => null), -1);
    });
  });
}
