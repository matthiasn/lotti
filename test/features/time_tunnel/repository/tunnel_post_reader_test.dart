import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_post_reader.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';

import '../../../classes/social_post_fixtures.dart';
import '../../../helpers/fake_video.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUp(() async {
    final documents = Directory.systemTemp.createTempSync('tunnel_posts');
    addTearDown(() => documents.deleteSync(recursive: true));
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(documents),
    );
  });
  tearDown(tearDownTestGetIt);

  TunnelCheckInSource read(
    SocialPostEntry post, [
    List<JournalEntity> linked = const [],
  ]) => tunnelPosts(
    [post],
    linked: {post.meta.id: linked},
    messages: AppLocalizationsEn(),
  ).single;

  JournalImage photo(String id, {bool onDevice = true}) {
    final image = testImageEntry.copyWith(
      meta: testImageEntry.meta.copyWith(id: id),
      data: testImageEntry.data.copyWith(
        imageDirectory: '/images/',
        imageFile: '$id.jpg',
      ),
    );
    if (onDevice) {
      File(getFullImagePath(image)).createSync(recursive: true);
    }
    return image;
  }

  SocialPostEntry wordless({
    String? title,
    String? place,
    List<String> mediaIds = const [],
  }) => socialPostEntry(
    text: null,
    data: SocialPostData(
      platform: SocialPlatform.instagram,
      title: title,
      place: place,
      mediaIds: mediaIds,
    ),
  );

  test('a post is what was said that day, under the name of its platform', () {
    final at = DateTime(2012, 3, 15, 10);
    final post = socialPostEntry(at: at, text: ' The herring have names.\n');
    final it = read(
      post.copyWith(
        meta: post.meta.copyWith(categoryId: 'ice'),
        geolocation: Geolocation(
          createdAt: at,
          latitude: 64.18,
          longitude: -51.72,
          geohashString: '',
        ),
      ),
    );
    expect(it.at, at);
    expect(it.categoryId, 'ice');
    expect(it.place?.latitude, 64.18);
    expect(it.photoPath, isNull);
    final said = it.checkIn;
    expect(said.kind, TunnelCheckInKind.post);
    expect(said.name, 'Facebook');
    expect(said.path, '/journal/post-1');
    expect(said.words, 'The herring have names.');
    expect(said.summary, isNull);
    expect(said.canMark, isTrue);
  });

  test('one without words says what it is of, never its platform twice', () {
    final ids = ['one'];
    final one = [photo('one')];
    expect(
      read(wordless(title: 'Ice', place: 'Nuuk')).checkIn.words,
      'Ice',
    );
    expect(
      read(wordless(place: 'Nuuk', mediaIds: ids), one).checkIn.words,
      'Nuuk',
    );
    expect(read(wordless(mediaIds: ids), one).checkIn.words, 'Photo');
    final film = testVideo('film');
    putVideoFile(film);
    expect(
      read(wordless(mediaIds: ['film']), [film]).checkIn.words,
      'Video',
    );
    expect(read(wordless()).checkIn.words, isNull);
  });

  test('shows the first of its pictures that is on this device', () {
    final film = testVideo('film');
    putVideoFile(film);
    final post = wordless(mediaIds: ['away', 'film', 'one']);
    final own = photo('own');
    final away = photo('away', onDevice: false);
    expect(
      read(post, [own, photo('one'), film, away]).photoPath,
      videoPosterPath(getFullVideoPath(film)),
    );
    // What the user added later is not part of the post.
    expect(read(post, [own, away]).photoPath, isNull);
  });

  test(
    'has a picture, also one that is not here yet or that the user added',
    () {
      final post = wordless(mediaIds: ['away']);
      expect(read(post).isPictured, isFalse);
      expect(read(post, [photo('away', onDevice: false)]).isPictured, isTrue);
      expect(read(post, [photo('own')]).isPictured, isTrue);
      expect(read(post, [testVideo('film')]).isPictured, isTrue);
      expect(read(post, [testTextEntry]).isPictured, isFalse);
    },
  );

  test("a wish on somebody's timeline says on whose", () {
    final wish = read(
      socialPostEntry(
        text: 'Happy birthday!',
        data: const SocialPostData(
          platform: SocialPlatform.facebook,
          title: "Pip wrote on Olive's timeline.",
        ),
      ),
    ).checkIn;
    expect(wish.name, 'Facebook → Olive');
    expect(wish.words, 'Happy birthday!');
  });

  test('a story says that it is one, and is a post like any other', () {
    final story = read(
      socialPostEntry(
        text: 'Seal on the ice',
        data: const SocialPostData(
          platform: SocialPlatform.instagram,
          kind: SocialPostKind.story,
        ),
      ),
    ).checkIn;
    expect(story.name, 'Instagram story');
    expect(story.kind, TunnelCheckInKind.post);
  });

  test('the day of joining is one of its own', () {
    final joined = read(
      socialPostEntry(
        text: null,
        data: const SocialPostData(
          platform: SocialPlatform.facebook,
          kind: SocialPostKind.joined,
        ),
      ),
    ).checkIn;
    expect(joined.kind, TunnelCheckInKind.joined);
    expect(joined.isPost, isTrue);
    expect(joined.words, AppLocalizationsEn().socialPostJoined('Facebook'));
  });
}
