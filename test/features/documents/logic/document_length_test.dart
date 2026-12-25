import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/documents/logic/document_length.dart';

void main() {
  test('counts words, not spaces or line breaks', () {
    expect(wordCount('  Eleven seals,\n\nbefore  breakfast. '), 4);
    expect(wordCount(' \n'), 0);
  });

  test('a text gets a few words more than were said, and less and less of it '
      'the longer somebody talked', () {
    expect(wordsMadeOf(10), 30);
    // From here on every fifth word.
    expect(wordsMadeOf(40), 58);
    expect(wordsMadeOf(300), 110);
  });
}
