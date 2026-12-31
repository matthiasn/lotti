/// A title for something nobody named: how [text] begins, cut at a word.
String shortTitle(String text) {
  const longest = 60;
  final line = text.trim().split('\n').first.trim();
  if (line.length <= longest) return line;
  final end = line.lastIndexOf(' ', longest);
  return '${line.substring(0, end > 0 ? end : longest)}…';
}
