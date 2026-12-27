import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';

import 'social_post_fixtures.dart';

JournalEntity _stored(JournalEntity entity) => JournalEntity.fromJson(
  jsonDecode(jsonEncode(entity)) as Map<String, dynamic>,
);

void main() {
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
}
