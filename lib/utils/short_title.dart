import 'package:flutter/widgets.dart' show StringCharacters;

/// A title for something nobody named: how [text] begins, cut at a word.
String shortTitle(String text) {
  const longest = 60;
  final line = text.trim().split('\n').first.trim();
  if (line.length <= longest) return line;
  final end = line.lastIndexOf(' ', longest);
  // Never through the middle of an emoji.
  final cut = end > 0 ? line.substring(0, end) : line.characters.take(longest);
  return '$cut…';
}
