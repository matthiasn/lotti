import 'dart:math' as math;

/// How many words [text] has.
int wordCount(String text) => RegExp(r'\S+').allMatches(text).length;

/// How many words a text has at most that is made of [said] spoken words: a few
/// more than were said, and less and less of it the longer somebody talked.
int wordsMadeOf(int said) => math.min(said + 20, 50 + said ~/ 5);
