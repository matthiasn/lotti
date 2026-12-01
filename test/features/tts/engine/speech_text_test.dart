import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';

void main() {
  group('withoutEmoji', () {
    test('drops emoji and the space they leave', () {
      expect(withoutEmoji('Great job 🎉!'), 'Great job!');
      expect(withoutEmoji('🐧 Penguins swim'), 'Penguins swim');
      expect(withoutEmoji('Fish ⭐ ice ⌚ snow ☀️'), 'Fish ice snow');
    });

    test('drops a sequence whole: joiners, skin tones, flags, selectors', () {
      // A zero-width-joined profession, a toned thumb, a flag and a heart
      // with its variation selector leave nothing a voice could stumble on.
      expect(withoutEmoji('Done 👩🏽‍💻 👍🏽 🇩🇪 ❤️ now'), 'Done now');
      expect(withoutEmoji('a\u200Db'), 'ab');
    });

    test('a keycap keeps its digit, plain digits and symbols stay', () {
      expect(withoutEmoji('Step 1️⃣ first'), 'Step 1 first');
      expect(withoutEmoji('Room #4, 2 * 3'), 'Room #4, 2 * 3');
    });

    test('keeps line breaks, which decide where a voice pauses', () {
      expect(
        withoutEmoji('Done 🎉 \n\n 🐧 Next up'),
        'Done\n\nNext up',
      );
    });

    test('leaves text without emoji exactly as it was', () {
      const text = '  Grüß dich,  さようなら — fine. ';
      expect(identical(withoutEmoji(text), text), isTrue);
    });

    test('nothing but emoji leaves nothing to say', () {
      expect(withoutEmoji(' 🎉🐧 👍🏽 '), isEmpty);
    });
  });

  group('withoutMarkdown', () {
    test('a link or an image says its label', () {
      expect(
        withoutMarkdown('Due: [Feed the penguins](lotti://task/t-1).'),
        'Due: Feed the penguins.',
      );
      expect(withoutMarkdown('![a penguin](https://x/p.png)'), 'a penguin');
    });

    test('emphasis and code say their words', () {
      expect(
        withoutMarkdown('**Two** left, *one* soon, __now__ `rookery-map`'),
        'Two left, one soon, now rookery-map',
      );
    });

    test(
      'heading, quote and bullet markers are not read, line breaks stay',
      () {
        expect(
          withoutMarkdown('## Today\n- Feed\n* Count\n> Note\n1. First'),
          'Today\nFeed\nCount\nNote\n1. First',
        );
      },
    );

    test('leaves arithmetic, snake_case and lone marks alone', () {
      const text = 'Room #4, 2 * 3 = 6, file_name_here, 5 - 2';
      expect(withoutMarkdown(text), text);
    });
  });

  group('withoutDocumentMarkdown', () {
    test('a fenced block is left out whole, whatever its fence', () {
      expect(
        withoutDocumentMarkdown(
          'Before.\n\n```dart\nprint(1);\n```\n\nBetween.\n\n'
          '~~~mermaid\ngraph TD; A-->B;\n~~~\n\nAfter.',
        ),
        'Before.\n\nBetween.\n\nAfter.',
      );
    });

    test('a fence closes only on its own kind', () {
      expect(
        withoutDocumentMarkdown('```\n~~~\nstill code\n```\nAfter.'),
        'After.',
      );
    });

    test('a longer fence is closed only by a run at least as long', () {
      expect(
        withoutDocumentMarkdown(
          'Before.\n\n````md\n```dart\ninner();\n```\n````\n\nAfter.',
        ),
        'Before.\n\nAfter.',
      );
    });

    test('a line that only starts with the fence is code, not its close', () {
      expect(
        withoutDocumentMarkdown('```\n```still code\nmore\n```\nAfter.'),
        'After.',
      );
    });

    test('a fence never closed takes the rest with it', () {
      expect(withoutDocumentMarkdown('Before.\n```\ncode\nmore'), 'Before.');
    });

    test('a rule is not read, in any of its spellings', () {
      expect(
        withoutDocumentMarkdown('One.\n\n---\n\nTwo.\n\n* * *\n\nThree.\n___'),
        'One.\n\nTwo.\n\nThree.',
      );
    });

    test('a table says its cells and not its lines', () {
      expect(
        withoutDocumentMarkdown(
          '| Penguin | Fish |\n|:--------|-----:|\n| Pip | 3 |\n| Ada | 5 |',
        ),
        'Penguin, Fish\nPip, 3\nAda, 5',
      );
    });

    test('a table without edge bars says its cells too, from its header '
        'down to the first line without a bar', () {
      expect(
        withoutDocumentMarkdown(
          'Penguin | Fish\n--- | ---\nPip | 3\nAda | 5\n\nEither a | b here.',
        ),
        'Penguin, Fish\nPip, 3\nAda, 5\n\nEither a | b here.',
      );
    });

    test('a rule or a fence ends a table, so a sentence after it keeps '
        'its bar', () {
      expect(
        withoutDocumentMarkdown(
          'A | B\n--- | ---\n1 | 2\n***\nEither a | b here.',
        ),
        'A, B\n1, 2\nEither a | b here.',
      );
      expect(
        withoutDocumentMarkdown(
          'A | B\n--- | ---\n1 | 2\n```\ncode\n```\nEither a | b here.',
        ),
        'A, B\n1, 2\nEither a | b here.',
      );
    });

    test('inside a table a row of dashes is cells, not a second delimiter', () {
      expect(
        withoutDocumentMarkdown('A | B\n--- | ---\n--- | ---'),
        'A, B\n---, ---',
      );
    });

    test('a bar inside a sentence is no table', () {
      expect(
        withoutDocumentMarkdown('Either a | b here.'),
        'Either a | b here.',
      );
    });

    test('a task-list item says its words without its box', () {
      expect(
        withoutDocumentMarkdown('- [ ] Feed\n- [x] Count\n* [X] Nap'),
        'Feed\nCount\nNap',
      );
    });

    test('an autolink says its address, struck text its words', () {
      expect(
        withoutDocumentMarkdown(
          'See <https://example.com/a>, ~~not~~ <mailto:pip@example.com>.',
        ),
        'See https://example.com/a, not mailto:pip@example.com.',
      );
    });

    test('inline marks and line markers go as in withoutMarkdown', () {
      expect(
        withoutDocumentMarkdown('## Today\n\n- **Feed** the [colony](x://y)'),
        'Today\n\nFeed the colony',
      );
    });

    test('plain prose is returned as it is, trimmed', () {
      expect(withoutDocumentMarkdown('\nOne.\n\nTwo.\n'), 'One.\n\nTwo.');
    });
  });
}
