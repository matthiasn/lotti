import 'package:tinyasr/tinyasr.dart';

/// Recognized words from their texts; one that starts with `+` is written
/// without a space before it.
List<TinyAsrWord> tinyAsrWords(List<String> texts) => [
  for (final text in texts)
    if (text.startsWith('+'))
      (text: text.substring(1), joined: true)
    else
      (text: text, joined: false),
];
