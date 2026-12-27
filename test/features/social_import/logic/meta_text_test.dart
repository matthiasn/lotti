import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/social_import/logic/meta_text.dart';

/// [text] as Meta's export spells it.
String _garbled(String text) => latin1.decode(utf8.encode(text));

void main() {
  test('puts umlauts, emoji and other scripts back together', () {
    for (final text in ['Grüße vom Eis', '🐧❄️', 'Привет', 'plain', '']) {
      expect(repairMetaText(_garbled(text)), text);
    }
  });

  test('leaves a text alone that was never taken apart', () {
    for (final text in ['Grüße', 'Привет 🐧', 'é']) {
      expect(repairMetaText(text), text);
    }
  });
}
