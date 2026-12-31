/// Chinese and Japanese characters and their punctuation.
final _unspaced = RegExp('[\u3000-\u30ff\u3400-\u9fff\uff00-\uffef]');

/// What goes between two pieces of recognized speech: nothing between
/// characters of a script that writes no spaces, and a space otherwise.
String speechTextGap(String before, String after) =>
    before.isNotEmpty &&
        _unspaced.hasMatch(before[before.length - 1]) &&
        _unspaced.matchAsPrefix(after) != null
    ? ''
    : ' ';
