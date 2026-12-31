import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/logic/rewrite_word_marks.dart';

void main() {
  test('every paragraph, heading, list item and open question is a line; what '
      'is nested stays with its item, a table and code stay whole', () {
    expect(
      splitDocumentLines(
        '# Letter\n\n'
        'Two lines of\none paragraph.\n\n'
        '- One\n  - nested\n- Two\n\n'
        '1. First\n2. Second\n\n'
        '| a | b |\n|---|---|\n| 1 | 2 |\n\n'
        '```\ncode\n\nmore\n```\n\n'
        '> [!question] Who?\n> [!question] When?',
      ),
      [
        '# Letter',
        'Two lines of\none paragraph.',
        '- One\n  - nested',
        '- Two',
        '1. First',
        '2. Second',
        '| a | b |\n|---|---|\n| 1 | 2 |',
        '```\ncode\n\nmore\n```',
        '> [!question] Who?',
        '> [!question] When?',
      ],
    );
  });

  test('without a base nothing is marked', () {
    final lines = documentLines('One.\n\nTwo.');
    expect(lines.map((line) => line.text), ['One.', 'Two.']);
    expect(lines.any((line) => line.isChanged), isFalse);
  });

  test('a changed line shows the words that went and the words that came, and '
      'only that line', () {
    final lines = documentLines(
      '- A thermostat\n- Two spare heaters for the nursery',
      base: '- A thermostat\n- One spare heaters for the nursery',
    );
    expect(lines.map((line) => line.isChanged), [false, true]);
    final shown = lines.last.shown!;
    expect(shown, contains('${droppedWordMarkOpen}One'));
    expect(shown, contains('${rewriteWordMarkOpen}Two'));
    // What is pointed at and quoted is the document's own words.
    expect(lines.last.source, '- Two spare heaters for the nursery');
    expect(lines.last.words, 'Two spare heaters for the nursery');
  });

  test('a line that went is shown and cannot be pointed at', () {
    final lines = documentLines('Kept.', base: 'Kept.\n\nGone for good.');
    expect(lines, hasLength(2));
    expect(lines.last.source, isNull);
    expect(lines.last.text, contains('Gone for good.'));
    expect(lines.last.isChanged, isTrue);
    expect(lines.last.words, '');
  });

  test('numbered items are drawn with the number they have in their list', () {
    List<String> drawn(String markdown, {String? base}) =>
        drawnLines(documentLines(markdown, base: base));

    expect(drawn('1. Ice\n1. Fish\n1. Heater'), [
      '1. Ice',
      '2. Fish',
      '3. Heater',
    ]);
    expect(drawn('4) Ice\n9) Fish'), ['4) Ice', '5) Fish']);
    expect(drawn('1. Ice\n\nAnd then\n\n1. Fish'), [
      '1. Ice',
      'And then',
      '1. Fish',
    ]);
    // What went neither ends the list nor counts.
    expect(
      drawn(
        '1. Ice\n1. Heater',
        base: '1. Ice\n\nBetween\n\n1. Heater',
      ).last,
      '2. Heater',
    );
    expect(
      drawn('1. Ice\n1. Heater', base: '1. Ice\n1. Fish\n1. Heater').last,
      '2. Heater',
    );
  });

  test(
    'changed code is marked as a whole, code that went stays to be read',
    () {
      const after = '```\nnew\n```';
      final changed = documentLines(after, base: '```\nold\n```');
      expect(
        changed.where((line) => line.source == after).single.isReplaced,
        isTrue,
      );
      final gone = documentLines('Text.', base: 'Text.\n\n```\nold\n```');
      expect(gone.map((line) => line.source), ['Text.', null]);
      expect(gone.last.text, '```\nold\n```');
      expect(gone.last.isReplaced, isTrue);
      // Nor can a word of a link be marked.
      final link = documentLines('Text.', base: 'Text.\n\n[ice](a.md)').last;
      expect(link.isReplaced, isTrue);
    },
  );

  test('an item that only moved in its list has not changed', () {
    final lines = documentLines(
      '1. Ice\n2. Fish\n3. Heater',
      base: '1. Ice\n2. Heater',
    );
    expect(lines.map((line) => line.isChanged), [false, true, false]);
    expect(lines.map((line) => line.source), [
      '1. Ice',
      '2. Fish',
      '3. Heater',
    ]);
  });

  test('lines that read the same are told apart, each where it stands', () {
    const text = 'Same.\n\nOther, not the Same.\n\nSame.';
    final [first, _, last] = documentLines(text);
    expect(first, isNot(last));
    expect(first, documentLines(text).first);
    expect(documentLineEnd(text, first), 'Same.'.length);
    expect(documentLineEnd(text, last), text.length);
    expect(documentLineEnd(text, const DocumentLine('Gone.')), 0);

    const windows = 'One.\r\nTwo.\r\n\r\nThree.\r\n';
    final lines = documentLines(windows);
    expect(documentLineEnd(windows, lines.first), windows.indexOf('Two.') + 4);
    expect(
      documentLineEnd(windows, lines.last),
      windows.indexOf('Three.') + 6,
    );
  });

  test('what looks like an open question in code is code', () {
    const code = '```\n> [!question] Who?\n```';
    expect(documentLines(code).single.openQuestion, isNull);
    expect(documentLines(code).single.text, code);
    expect(
      withoutOpenQuestionMarks('> [!question] A?\n\n$code'),
      '> A?\n\n$code',
    );
  });

  test('an open question is read without its sign', () {
    final line = documentLines('> [!QUESTION] **Who** opens?').single;
    expect(line.openQuestion, '**Who** opens?');
    expect(line.text, '**Who** opens?');
    expect(line.words, 'Who opens?');
    expect(documentLines('> a quote').single.openQuestion, isNull);
  });

  test('knows items and headings', () {
    final lines = documentLines('## Head\n\n- item\n\n3) item\n\ntext');
    expect(lines.map((line) => line.isHeading), [true, false, false, false]);
    expect(lines.map((line) => line.isItem), [false, true, true, false]);
  });

  test('withoutOpenQuestionMarks leaves a plain quote', () {
    expect(
      withoutOpenQuestionMarks('a\n\n> [!question] Who?\n> [!question]  When?'),
      'a\n\n> Who?\n> When?',
    );
  });
}
