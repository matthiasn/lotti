import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/documents/logic/document_excerpt.dart';

void main() {
  String? excerpt(String markdown) =>
      documentExcerpt(markdown, title: 'Launch brief');

  test('is the words of the text on one line, without its markdown', () {
    expect(
      excerpt(
        '# Launch brief\n\nThe **new** [ice shelf](https://example.com).\n\n'
        '## Pack\n\n- [ ] fish\n- [x] `pebbles`\n\n---\n\n'
        '```dart\nroll()\n```',
      ),
      'The new ice shelf. fish pebbles roll()',
    );
  });

  test('leaves headings out, unless there is nothing else', () {
    expect(excerpt('# Friday\n\nWe move.'), 'We move.');
    expect(excerpt('# Launch brief\n\n## Friday\n'), 'Friday');
  });

  test('is the heading where the text is nothing but the title', () {
    expect(excerpt('# Launch brief\n'), 'Launch brief');
  });

  test('is null where there are no words', () {
    for (final text in ['', '  \n\n', '---', '```\n```']) {
      expect(excerpt(text), isNull, reason: '"$text"');
    }
  });

  test('reads only the beginning, past any blank lines, and is the same '
      'every time', () {
    final long = '${'\n' * 2000}${'penguin ' * 5000}';
    final first = excerpt(long)!;
    expect(first, startsWith('penguin penguin'));
    expect(first.length, lessThanOrEqualTo(1000));
    expect(excerpt(long), first);
  });
}
