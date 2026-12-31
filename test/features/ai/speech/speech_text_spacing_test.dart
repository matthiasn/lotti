import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/speech_text_spacing.dart';

void main() {
  for (final (before, after, gap) in [
    ('Hello.', 'There.', ' '),
    ('你好。', '今天', ''),
    ('こんにちは。', 'リンゴ', ''),
    ('用', 'iPhone', ' '),
    ('iPhone', '拍', ' '),
    // Korean writes spaces between words.
    ('안녕하세요.', '오늘', ' '),
    ('', '今天', ' '),
    ('你好。', '', ' '),
  ]) {
    test('"$before" and "$after" are written with "$gap" between', () {
      expect(speechTextGap(before, after), gap);
    });
  }
}
