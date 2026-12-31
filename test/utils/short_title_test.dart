import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/utils/short_title.dart';

void main() {
  test('is the first line, trimmed', () {
    expect(shortTitle('  Fish order \nfour crates'), 'Fish order');
    expect(shortTitle('   '), '');
  });

  test('is cut at a word once it is long, and mid-word only where there is '
      'no other place', () {
    final cut = shortTitle('penguin ' * 12);
    expect(cut, '${('penguin ' * 7).trim()}…');
    expect(shortTitle('p' * 80), '${'p' * 60}…');
    expect(shortTitle('${'p' * 59}🐧🐧'), '${'p' * 59}🐧…');
  });
}
