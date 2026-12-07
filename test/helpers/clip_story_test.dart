import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'clip_story.dart';

void main() {
  test('there is no story unless LOTTI_CLIP_STORY names one', () {
    expect(clipStoryFromEnvironment(const {}), isEmpty);
  });

  test('a story is the replacements in the file LOTTI_CLIP_STORY names', () {
    final folder = Directory.systemTemp.createTempSync('clip-story-');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/story.json')
      ..writeAsStringSync('{"Penguin Operations": "Knitting club"}');

    expect(
      clipStoryFromEnvironment({'LOTTI_CLIP_STORY': file.path}),
      {'Penguin Operations': 'Knitting club'},
    );
  });
}
