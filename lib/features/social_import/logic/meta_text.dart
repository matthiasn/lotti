import 'dart:convert';

/// Facebook and Instagram write each UTF-8 byte of a text as a character of its
/// own, so "é" arrives as "Ã©". This puts them back together, and leaves a text
/// alone that was never taken apart.
String repairMetaText(String text) {
  // A character that is no single byte: the text is as it should be.
  if (text.codeUnits.any((unit) => unit > 0xFF)) return text;
  try {
    return utf8.decode(latin1.encode(text));
  } on FormatException {
    return text;
  }
}
