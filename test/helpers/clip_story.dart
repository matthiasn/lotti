import 'dart:convert';
import 'dart:io';

/// A social clip's story: the demo world's English wording, and the words the
/// clip shows in its place.
///
/// `tools/social_clips` takes the Lotti screens of a clip from the manual's
/// screenshot suites. A clip whose narrator talks about a task of her own
/// names a JSON file of replacements in `LOTTI_CLIP_STORY`, and the suites
/// show that task's words on the same fixture. Unset, there is no story and
/// every text stays as the demo world wrote it.
Map<String, String> clipStoryFromEnvironment(Map<String, String> environment) {
  final path = environment['LOTTI_CLIP_STORY'];
  if (path == null) return const {};
  final story = jsonDecode(File(path).readAsStringSync());
  return (story as Map<String, dynamic>).cast<String, String>();
}

final Map<String, String> _story = clipStoryFromEnvironment(
  Platform.environment,
);

/// Whether this run tells a clip's story.
bool get clipStoryActive => _story.isNotEmpty;

/// [text] in the clip's own words, or as it is when the story has none for it.
// shortcut: a reworded demo text silently falls out of a story; look at the
// captures after changing either side.
String clipStoryText(String text) => _story[text] ?? text;
