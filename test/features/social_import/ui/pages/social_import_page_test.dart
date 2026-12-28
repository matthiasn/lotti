import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/service/social_import_service.dart';
import 'package:lotti/features/social_import/ui/pages/social_import_page.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_utils/fake_journal_page_controller.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../social_import_fakes.dart';

void main() {
  late FakeZipPicker picker;
  late FakeSocialImportService service;
  late MockNavService nav;
  late FakeJournalPageController logbook;

  setUp(() async {
    picker = FakeZipPicker()..next = [zip('facebook-pip.zip')];
    service = FakeSocialImportService();
    nav = MockNavService();
    logbook = FakeJournalPageController(const JournalPageState());
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<NavService>(nav),
    );
  });
  tearDown(tearDownTestGetIt);

  Future<void> show(WidgetTester tester, {SocialExport? export}) async {
    tester.view.physicalSize = const Size(1000, 5000);
    addTearDown(tester.view.resetPhysicalSize);
    final cache = MockEntitiesCacheService();
    when(() => cache.sortedCategories).thenReturn([
      CategoryTestUtils.createTestCategory(id: 'science', name: 'Science'),
    ]);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const SocialImportPage(),
        overrides: [
          entitiesCacheServiceProvider.overrideWithValue(cache),
          journalPageControllerProvider(false).overrideWith(() => logbook),
          ...socialImportOverrides(
            picker: picker,
            service: service,
            export: export,
          ),
        ],
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  group('choosing', () {
    testWidgets('starts with the way to an export and what happens with it', (
      tester,
    ) async {
      await show(tester);

      expect(find.text('Choose posts, and JSON as the format'), findsOneWidget);
      // X has a way of its own, below Meta's and above the files.
      final headings = [
        '1. Get your export from Facebook or Instagram',
        'Open Accounts Center',
        'Or get your archive from X',
        'Open Settings and privacy',
        'Your account, then Download an archive of your data.',
        'Confirm it’s you and request the archive',
        'Wait for the notice',
        '2. Add the files here',
      ];
      final tops = [
        for (final it in headings) tester.getTopLeft(find.text(it)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(tops.toSet(), hasLength(headings.length));
      expect(find.textContaining('read on this device'), findsOneWidget);
      expect(find.textContaining('GeoNames, CC BY 4.0'), findsOneWidget);
    });

    testWidgets('waits while the files are read', (tester) async {
      await show(tester);
      picker
        ..next = []
        ..gate = Completer<void>();

      await tap(tester, 'Choose ZIP files');
      expect(find.text('Choose ZIP files'), findsNothing);
      expect(find.text('Reading your export…'), findsOneWidget);

      picker.gate!.complete();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Choose ZIP files'), findsOneWidget);
    });

    for (final (file, title) in [
      ('html.zip', 'This export is in HTML'),
      ('beach.zip', 'No posts found'),
      ('crash.zip', 'This file can’t be read'),
    ]) {
      testWidgets('$file: says what is wrong and offers another choice', (
        tester,
      ) async {
        picker.next = [zip(file)];
        await show(tester);

        await tap(tester, 'Choose ZIP files');

        expect(find.text(title), findsOneWidget);
        expect(find.text(file), findsOneWidget);

        picker.next = [zip('facebook-pip.zip')];
        await tap(tester, 'Choose another file');
        expect(find.text('Import 3 posts'), findsOneWidget);
      });
    }
  });

  group('the preview', () {
    testWidgets('says what a first import brings', (tester) async {
      await show(tester, export: penguinExport(undated: 2));

      await tap(tester, 'Choose ZIP files');

      expect(find.text('3 posts'), findsOneWidget);
      expect(find.text('3 photos'), findsOneWidget);
      expect(find.byType(PostsPerYearChart), findsOneWidget);
      expect(find.textContaining('joined on March 14, 2009'), findsOneWidget);
      expect(find.text('1 post has a place'), findsOneWidget);
      expect(find.text('1 post shows its likes'), findsOneWidget);
      expect(find.text('2 posts have no date'), findsOneWidget);
      expect(find.text('facebook-pip.zip'), findsOneWidget);
    });

    testWidgets('says how many stories the export has, also the next time', (
      tester,
    ) async {
      final export = penguinExport();
      SocialExportPost story(String key) => SocialExportPost(
        key: key,
        at: DateTime(2020, 12, 3),
        data: const SocialPostData(
          platform: SocialPlatform.instagram,
          kind: SocialPostKind.story,
        ),
      );
      service.planned = (
        newPosts: 2,
        newPhotos: 2,
        newVideos: 0,
        known: 4,
        deleted: 0,
      );
      await show(
        tester,
        export: (
          posts: [...export.posts, story('story:1'), story('story:2')],
          undated: 0,
          missingPhotos: 0,
          missingVideos: 0,
        ),
      );

      await tap(tester, 'Choose ZIP files');

      expect(find.text('2 new posts'), findsOneWidget);
      expect(find.text('The export has 2 stories'), findsOneWidget);
    });

    testWidgets('says nothing of likes when the export has none', (
      tester,
    ) async {
      await show(tester, export: penguinExport(hasLikes: false));

      await tap(tester, 'Choose ZIP files');

      expect(find.textContaining('likes'), findsNothing);
    });

    testWidgets('a part of an export asks for the others and keeps this one', (
      tester,
    ) async {
      await show(tester, export: penguinExport(missingPhotos: 614));

      await tap(tester, 'Choose ZIP files');
      expect(find.text('614 photos and videos are missing'), findsOneWidget);

      picker.next = [zip('facebook-pip-2.zip')];
      await tap(tester, 'Add another file');
      expect(find.text('facebook-pip.zip'), findsOneWidget);
      expect(find.text('facebook-pip-2.zip'), findsOneWidget);
    });

    testWidgets('a second import counts what is new and leaves the rest', (
      tester,
    ) async {
      service.planned = (
        newPosts: 1,
        newPhotos: 0,
        newVideos: 1,
        known: 2,
        deleted: 1,
      );
      await show(tester);

      await tap(tester, 'Choose ZIP files');

      expect(find.text('1 new post'), findsOneWidget);
      expect(find.text('1 video'), findsOneWidget);
      expect(find.textContaining('2 posts are already here.'), findsOneWidget);
      expect(find.text('1 post you deleted stays deleted.'), findsOneWidget);
      expect(find.byType(PostsPerYearChart), findsNothing);
      expect(find.text('Import 1 post'), findsOneWidget);
    });

    testWidgets('only photos are new: goes on without a category', (
      tester,
    ) async {
      service.planned = (
        newPosts: 0,
        newPhotos: 4,
        newVideos: 0,
        known: 3,
        deleted: 0,
      );
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      expect(find.text('Science'), findsNothing);

      await tap(tester, 'Go on');

      expect(service.runs, 1);
    });

    testWidgets('nothing is new: offers the Logbook instead of an import', (
      tester,
    ) async {
      service.planned = (
        newPosts: 0,
        newPhotos: 0,
        newVideos: 0,
        known: 3,
        deleted: 0,
      );
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      expect(
        find.text('Everything in this export is already here'),
        findsOneWidget,
      );

      await tap(tester, 'Show in the Logbook');

      expect(logbook.singleEntryTypeCalls, ['SocialPost']);
      verify(() => nav.beamToNamed('/journal')).called(1);
    });

    for (final (taps, category) in [(1, 'science'), (2, null)]) {
      testWidgets('a category tapped $taps× gives the posts $category', (
        tester,
      ) async {
        await show(tester);
        await tap(tester, 'Choose ZIP files');

        for (var i = 0; i < taps; i++) {
          await tap(tester, 'Science');
        }
        await tap(tester, 'Import 3 posts');

        expect(service.categoryId, category);
      });
    }
  });

  group('the import', () {
    testWidgets('shows how far it is, stops on request and goes on', (
      tester,
    ) async {
      service.gate = Completer<void>();
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      await tap(tester, 'Import 3 posts');
      expect(find.text('1 post'), findsOneWidget);
      expect(find.text('of 3. Now at 2012.'), findsOneWidget);
      expect(find.textContaining('You can leave this page.'), findsOneWidget);

      await tap(tester, 'Stop the import');
      expect(find.text('Stopping…'), findsOneWidget);

      service.gate!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('2 still to come.'), findsOneWidget);
      expect(find.textContaining('delete the ZIP files'), findsNothing);

      await tap(tester, 'Go on');
      expect(find.text('3 posts'), findsOneWidget);
      expect(find.textContaining('delete the ZIP files'), findsOneWidget);
    });

    testWidgets('that broke off says why and goes on', (tester) async {
      service.breaksAfter = 2;
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      await tap(tester, 'Import 3 posts');
      expect(find.text('The import stopped'), findsOneWidget);
      expect(find.text('2 posts'), findsOneWidget);

      service.breaksAfter = null;
      await tap(tester, 'Go on');
      expect(find.text('The import stopped'), findsNothing);
      expect(find.text('3 posts'), findsOneWidget);
    });

    testWidgets('names what it left out', (tester) async {
      service.leftOut = (missing: 5, unreadable: 2, failed: 1);
      await show(tester, export: penguinExport(undated: 2));
      await tap(tester, 'Choose ZIP files');
      await tap(tester, 'Import 3 posts');

      expect(find.text('10 things could not be imported'), findsOneWidget);
      expect(
        find.text(
          '5 photos or videos are not in the export\n'
          '2 photos or videos can’t be read\n'
          '2 posts have no date\n'
          '1 entry could not be saved',
        ),
        findsOneWidget,
      );
      // The files are still needed, and the first post may be what failed.
      expect(find.textContaining('delete the ZIP files'), findsNothing);
      expect(find.text('Go to the beginning'), findsNothing);
    });

    testWidgets('leads to the first post, then takes another export', (
      tester,
    ) async {
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      await tap(tester, 'Import 3 posts');

      await tap(tester, 'Go to the beginning');
      final first = SocialImportService.postIdOf(
        penguinExport().posts.first,
      );
      verify(() => nav.beamToNamed('/journal/$first')).called(1);

      await tap(tester, 'Import another export');
      expect(find.text('Choose ZIP files'), findsOneWidget);
    });

    testWidgets('does not lead to a first post the user may have deleted', (
      tester,
    ) async {
      service.planned = (
        newPosts: 2,
        newPhotos: 2,
        newVideos: 0,
        known: 0,
        deleted: 1,
      );
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      await tap(tester, 'Import 2 posts');

      expect(find.text('Show in the Logbook'), findsOneWidget);
      expect(find.text('Go to the beginning'), findsNothing);
    });
  });
}
