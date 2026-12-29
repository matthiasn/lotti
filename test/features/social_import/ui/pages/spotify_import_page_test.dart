import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/social_import/service/spotify_import_service.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/spotify_import_controller.dart';
import 'package:lotti/features/social_import/ui/pages/spotify_import_page.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_utils/fake_journal_page_controller.dart';
import '../../../../widget_test_utils.dart';
import '../../social_import_fakes.dart';
import '../../spotify_fixtures.dart';

void main() {
  late FakeZipPicker picker;
  late FakeSpotifyImportService service;
  late FakeJournalPageController logbook;
  late List<String> went;
  SpotifyHistoryProblem? problem;
  var history = spotifyHistory(const []);

  setUp(() async {
    problem = null;
    history = spotifyHistory([
      spotifyPlay(DateTime(2014, 3), title: 'One'),
      spotifyPlay(DateTime(2019, 6), title: 'Two'),
      spotifyPlay(DateTime(2020, 6), title: 'Three'),
    ]);
    picker = FakeZipPicker()..next = [zip('my_spotify_data.zip')];
    service = FakeSpotifyImportService();
    logbook = FakeJournalPageController(const JournalPageState());
    went = [];
    nav_service.beamToNamedOverride = went.add;
    await setUpTestGetIt(
      additionalSetup: () =>
          getIt.registerSingleton<UserActivityService>(UserActivityService()),
    );
  });
  tearDown(() async {
    nav_service.beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  Future<void> show(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 5000);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const SpotifyImportPage(),
        overrides: [
          journalPageControllerProvider(false).overrideWith(() => logbook),
          zipPickerProvider.overrideWithValue(picker),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          spotifyImportServiceProvider.overrideWithValue(service),
          spotifyHistoryReaderProvider.overrideWithValue((_) async {
            if (problem case final problem?) {
              throw SpotifyHistoryException(problem);
            }
            return history;
          }),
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

  testWidgets('starts with the way to the export and what is not kept', (
    tester,
  ) async {
    await show(tester);

    expect(find.text('Choose Extended streaming history'), findsOneWidget);
    expect(find.textContaining('IP addresses'), findsOneWidget);
  });

  for (final (of, title) in [
    (SpotifyHistoryProblem.accountData, 'This is the other package'),
    (SpotifyHistoryProblem.unknown, 'This is not a Spotify history'),
    (SpotifyHistoryProblem.damaged, 'This file can’t be read'),
  ]) {
    testWidgets('${of.name}: says what is wrong and offers another choice', (
      tester,
    ) async {
      problem = of;
      await show(tester);
      await tap(tester, 'Choose ZIP files');
      expect(find.text(title), findsOneWidget);
      expect(find.text('my_spotify_data.zip'), findsOneWidget);

      problem = null;
      await tap(tester, 'Choose another file');
      expect(find.text('Import 3 plays'), findsOneWidget);
    });
  }

  testWidgets('says what the import brings and what stays out', (tester) async {
    history = spotifyHistory(history.plays, short: 12, unnamed: 1);
    service.there = (known: 1, deleted: 1);
    await show(tester);
    await tap(tester, 'Choose ZIP files');

    expect(find.text('1 play'), findsOneWidget);
    expect(
      find.text('12 plays under 30 seconds are left out.'),
      findsOneWidget,
    );
    expect(
      find.text('1 play with missing details is left out.'),
      findsOneWidget,
    );
    expect(find.text('1 play is already here.'), findsOneWidget);
    expect(find.text('1 play you deleted stays deleted.'), findsOneWidget);
    // One year leaves nothing to choose from.
    expect(find.text('Start with'), findsNothing);
  });

  testWidgets('starts with the year that is chosen, or takes all again', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, 'Choose ZIP files');
    expect(find.text('3 plays'), findsOneWidget);

    await tap(tester, '2019');
    expect(find.text('Import 2 plays'), findsOneWidget);
    await tap(tester, '2014');
    expect(find.text('Import 3 plays'), findsOneWidget);
  });

  testWidgets('has nothing to import when all of it is here', (tester) async {
    service.there = (known: 3, deleted: 0);
    await show(tester);
    await tap(tester, 'Choose ZIP files');

    expect(
      find.text('Everything in this export is already here'),
      findsOneWidget,
    );
    expect(find.textContaining('Import '), findsNWidgets(1));
  });

  testWidgets('another file can be chosen from any preview', (tester) async {
    await show(tester);
    await tap(tester, 'Choose ZIP files');
    history = spotifyHistory(const [], short: 2);
    await tap(tester, 'Choose another file');

    // Nothing of it is here: it was all left out.
    expect(find.text('0 plays'), findsOneWidget);
    expect(find.textContaining('already here'), findsNothing);

    history = spotifyHistory([spotifyPlay(DateTime(2021))]);
    await tap(tester, 'Choose another file');
    expect(find.text('Import 1 play'), findsOneWidget);
  });

  testWidgets('can be stopped and gone on with, then shows them in the '
      'Logbook', (tester) async {
    service.gate = Completer<void>();
    await show(tester);
    await tap(tester, 'Choose ZIP files');
    await tap(tester, 'Import 3 plays');
    expect(find.text('1 play'), findsOneWidget);
    expect(
      tester.widget<PostsPerYearChart>(find.byType(PostsPerYearChart)).done,
      1,
    );

    await tap(tester, 'Stop the import');
    service.gate!.complete();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('2 still to come'), findsOneWidget);

    await tap(tester, 'Go on');
    expect(find.text('3 plays'), findsOneWidget);
    expect(find.textContaining('on the Day page'), findsOneWidget);

    await tap(tester, 'Show in the Logbook');
    expect(logbook.singleEntryTypeCalls, ['Listen']);
    expect(went, ['/journal']);

    await tap(tester, 'Import another export');
    expect(find.text('Choose ZIP files'), findsOneWidget);
  });

  testWidgets('says when it broke off or left some out', (tester) async {
    service
      ..breaksAfter = 2
      ..failed = 1;
    await show(tester);
    await tap(tester, 'Choose ZIP files');
    await tap(tester, 'Import 3 plays');
    expect(find.textContaining('1 still to come'), findsOneWidget);

    service.breaksAfter = null;
    await tap(tester, 'Go on');
    expect(find.text('3 plays'), findsOneWidget);
    // To try those that failed again.
    expect(find.text('Go on'), findsOneWidget);
  });
}
