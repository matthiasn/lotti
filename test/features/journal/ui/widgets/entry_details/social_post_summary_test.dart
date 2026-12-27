import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/social_post_summary.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/entry_video_widget.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../../classes/social_post_fixtures.dart';
import '../../../../../helpers/fake_entry_controller.dart';
import '../../../../../helpers/fake_video.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';

class _Links extends LinkedEntriesController {
  new(this.links) : super('post-1');

  final List<EntryLink> links;

  @override
  Future<List<EntryLink>> build() async => links;
}

void main() {
  late Directory folder;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('social_post');
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<Directory>(folder)
        ..registerSingleton<EditorStateService>(MockEditorStateService()),
    );
  });
  tearDown(() async {
    await tearDownTestGetIt();
    folder.deleteSync(recursive: true);
  });

  JournalImage photo(String id) =>
      testImageEntry.copyWith(meta: testImageEntry.meta.copyWith(id: id));

  Future<void> showAttachments(
    WidgetTester tester, {
    List<JournalEntity> media = const [],
    List<JournalEntity> added = const [],
    int? likes,
    List<String> links = const [],
    List<SocialComment> comments = const [],
  }) async {
    final linked = [...media, ...added];
    await tester.pumpWidget(
      makeTestableWidget(
        Material(
          child: SocialPostAttachments(
            socialPostEntry(
              data: SocialPostData(
                platform: SocialPlatform.facebook,
                mediaIds: [for (final it in media) it.meta.id],
                likes: likes,
                links: links,
                comments: comments,
              ),
            ),
          ),
        ),
        overrides: [
          linkedEntriesControllerProvider('post-1').overrideWith(
            () => _Links([
              for (final it in linked)
                EntryLink.basic(
                  id: 'link-${it.meta.id}',
                  fromId: 'post-1',
                  toId: it.meta.id,
                  createdAt: it.meta.createdAt,
                  updatedAt: it.meta.createdAt,
                  vectorClock: null,
                ),
            ]),
          ),
          for (final it in linked)
            entryControllerProvider(
              it.meta.id,
            ).overrideWith(() => FakeEntryController(it)),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('above the text', () {
    testWidgets('stand platform, place, album and the people tagged', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          SocialPostHeading(
            socialPostEntry(
              data: const SocialPostData(
                platform: SocialPlatform.facebook,
                place: 'Giza, Egypt',
                title: 'Camels',
                people: ['Olive', 'Dr. Flipper'],
              ),
            ),
          ),
        ),
      );

      for (final text in [
        'Facebook',
        'Giza, Egypt',
        'Camels',
        'with Olive, Dr. Flipper',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('stands that it was a story', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          SocialPostHeading(
            socialPostEntry(
              data: const SocialPostData(
                platform: SocialPlatform.instagram,
                kind: SocialPostKind.story,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Instagram story'), findsOneWidget);
    });

    testWidgets('stands that the user joined on that day', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          SocialPostHeading(
            socialPostEntry(
              data: const SocialPostData(
                platform: SocialPlatform.facebook,
                kind: SocialPostKind.joined,
              ),
            ),
          ),
        ),
      );

      expect(find.text('You joined Facebook'), findsOneWidget);
      expect(find.textContaining('with '), findsNothing);
    });
  });

  group('below the text', () {
    testWidgets('a single photo shows whole', (tester) async {
      await showAttachments(tester, media: [photo('a')]);

      expect(find.byType(EntryImageWidget), findsOneWidget);
      expect(find.byType(SocialPostPhotos), findsNothing);
    });

    testWidgets('several are squares, without what the user added later', (
      tester,
    ) async {
      await showAttachments(
        tester,
        media: [photo('a'), photo('b'), photo('c')],
        added: [photo('mine')],
      );

      expect(
        tester
            .widgetList<CoverArtThumbnail>(find.byType(CoverArtThumbnail))
            .map((it) => it.imageId),
        ['a', 'b', 'c'],
      );
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('a deleted photo is gone', (tester) async {
      final gone = photo('b');
      await showAttachments(
        tester,
        media: [
          photo('a'),
          gone.copyWith(
            meta: gone.meta.copyWith(deletedAt: DateTime(2024, 3, 15)),
          ),
        ],
      );

      expect(find.byType(EntryImageWidget), findsOneWidget);
    });

    testWidgets('of a long album the last square counts the rest, and it '
        'opens with all of them', (tester) async {
      await showAttachments(
        tester,
        media: [for (var i = 0; i < 30; i++) photo('p$i')],
      );
      expect(find.byType(CoverArtThumbnail), findsNWidgets(12));
      expect(find.text('+18'), findsOneWidget);

      await tester.ensureVisible(find.text('+18'));
      await tester.tap(find.text('+18'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final viewer = tester.widget<HeroPhotoViewRouteWrapper>(
        find.byType(HeroPhotoViewRouteWrapper),
      );
      expect(viewer.gallery, hasLength(30));
      expect(viewer.initialIndex, 11);
    });

    testWidgets('videos can be played', (tester) async {
      await showAttachments(tester, media: [testVideo('fjord')]);

      expect(find.byType(EntryVideoWidget), findsOneWidget);
    });

    testWidgets('a video keeps its player when the one above it goes', (
      tester,
    ) async {
      final [first, second] = [testVideo('fjord'), testVideo('seal')];
      State<StatefulWidget> stateOf(JournalVideo video) => tester.state(
        find.byWidgetPredicate(
          (it) => it is EntryVideoWidget && it.video.meta.id == video.meta.id,
        ),
      );
      await showAttachments(tester, media: [first, second]);
      final before = stateOf(second);

      await showAttachments(tester, media: [second], added: [first]);

      expect(find.byType(EntryVideoWidget), findsOneWidget);
      expect(stateOf(second), same(before));
    });

    testWidgets('likes and comments, with name and date where known', (
      tester,
    ) async {
      await showAttachments(
        tester,
        likes: 27,
        comments: [
          SocialComment(
            author: 'Pip',
            text: 'I have never fallen that elegantly.',
            at: DateTime(2011, 12, 27, 17),
          ),
          const SocialComment(text: 'For the record: 14 falls.'),
        ],
      );

      expect(find.text('27 likes'), findsOneWidget);
      final line = tester.widget<Text>(find.textContaining('Pip · 12/27/2011'));
      final comment = tester.widget<Text>(
        find.text('I have never fallen that elegantly.'),
      );
      expect(find.text('For the record: 14 falls.'), findsOneWidget);
      expect(line.style!.fontSize, lessThan(comment.style!.fontSize!));
    });

    testWidgets('a link opens', (tester) async {
      final before = UrlLauncherPlatform.instance;
      registerFallbackValue(FakeLaunchOptions());
      final launcher = MockUrlLauncher();
      when(
        () => launcher.launchUrl(any(), any()),
      ).thenAnswer((_) async => true);
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = before);
      await showAttachments(tester, links: ['https://example.com/ice']);

      final link = tester.widget<Text>(find.text('https://example.com/ice'));
      expect(link.style!.color, dsTokensLight.colors.interactive.enabled);
      await tester.tap(find.text('https://example.com/ice'));
      await tester.pump();

      verify(
        () => launcher.launchUrl('https://example.com/ice', any()),
      ).called(1);
    });
  });
}
