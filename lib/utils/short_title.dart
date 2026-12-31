import 'package:flutter/widgets.dart' show StringCharacters;

/// A title for something nobody named: how [text] begins, cut at a word.
String shortTitle(String text) {
  const longest = 60;
  final line = text.trim().split('\n').first.trim();
  if (line.length <= longest) return line;
  final end = line.lastIndexOf(' ', longest);
  if (end > 0) return '${line.substring(0, end)}…';
  // Never through the middle of an emoji.
  final cut = StringBuffer();
  for (final letter in line.characters) {
    if (cut.length + letter.length > longest) break;
    cut.write(letter);
  }
  return '$cut…';
}
