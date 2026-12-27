import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

import 'social_post_fixtures.dart';

JournalEntity _stored(JournalEntity entity) => JournalEntity.fromJson(
  jsonDecode(jsonEncode(entity)) as Map<String, dynamic>,
);

void main() {
  final messages = AppLocalizationsEn();

  test('a post keeps its comments, likes and links when stored', () {
    final post = socialPostEntry(
      data: SocialPostData(
        platform: SocialPlatform.instagram,
        title: 'Ice shelf',
        links: const ['https://example.com'],
        comments: [
          SocialComment(
            text: 'Lovely!',
            author: 'Pingu Example',
            at: DateTime.utc(2012, 3, 16),
          ),
          const SocialComment(text: 'No name in the export'),
        ],
        likes: 0,
        place: 'Café Aurora, Nuuk',
        people: const ['Pip'],
        mediaIds: const ['photo-1'],
      ),
    );

    expect(_stored(post), post);
  });

  test('an export without likes is told apart from a post without any', () {
    final unknown = _stored(socialPostEntry()) as SocialPostEntry;
    expect(unknown.data.likes, isNull);
    expect(unknown.data.comments, isEmpty);
    expect(unknown.data.kind, SocialPostKind.post);
  });

  test('the day the user joined is a kind of post', () {
    final joined = socialPostEntry(
      text: null,
      data: const SocialPostData(
        platform: SocialPlatform.facebook,
        kind: SocialPostKind.joined,
      ),
    );
    expect(_stored(joined), joined);
  });

  test('knows on whose timeline a post is', () {
    SocialPostData post(String? title) =>
        SocialPostData(platform: SocialPlatform.facebook, title: title);
    for (final (title, name) in [
      ("Pip wrote on Olive's timeline.", 'Olive'),
      ('Pip Penguin posted on Dr. Flipper’s timeline.', 'Dr. Flipper'),
      ("Pip shared a link to Olive's timeline.", 'Olive'),
      ("Pip wrote on Silas' timeline.", 'Silas'),
      ('Pip hat in die Chronik von Olive geschrieben.', 'Olive'),
      ('Pip hat in Olives Chronik geschrieben.', 'Olive'),
      ('Pip hat etwas in Silas’ Chronik gepostet.', 'Silas'),
      ("Pip posted on Pip's timeline.", null),
      ('Pip updated his status.', null),
      ('Pip added a new photo.', null),
      ('Südpol', null),
      (null, null),
    ]) {
      expect(post(title).onTimelineOf, name, reason: title);
    }
    expect(post(null).whereabouts(messages), 'Facebook');
    expect(
      post("Pip wrote on Olive's timeline.").whereabouts(messages),
      'Facebook → Olive',
    );
  });

  test('a story says that it is one, also once stored', () {
    final story = socialPostEntry(
      data: const SocialPostData(
        platform: SocialPlatform.instagram,
        kind: SocialPostKind.story,
      ),
    );
    final data = (_stored(story) as SocialPostEntry).data;
    expect(data.platformName(messages), 'Instagram story');
    expect(data.whereabouts(messages), 'Instagram story');
  });
}
