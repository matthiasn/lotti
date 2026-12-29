import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/service/spotify_import_service.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/features/social_import/state/spotify_import_controller.dart';
import 'package:lotti/providers/service_providers.dart';

import '../../../mocks/mocks.dart';
import '../social_import_fakes.dart';
import '../spotify_fixtures.dart';

void main() {
  late FakeZipPicker picker;
  late FakeSpotifyImportService service;
  late ProviderContainer container;
  Exception? fault;
  final plays = [
    spotifyPlay(DateTime(2014, 3), title: 'One'),
    spotifyPlay(DateTime(2019, 6), title: 'Two'),
    spotifyPlay(DateTime(2020, 6), title: 'Three'),
  ];

  setUp(() {
    fault = null;
    picker = FakeZipPicker()..next = [zip('my.zip')];
    service = FakeSpotifyImportService();
    container = ProviderContainer(
      overrides: [
        zipPickerProvider.overrideWithValue(picker),
        spotifyImportServiceProvider.overrideWithValue(service),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        spotifyHistoryReaderProvider.overrideWithValue((paths) async {
          expect(paths, ['/zips/my.zip']);
          if (fault case final fault?) throw fault;
          return spotifyHistory(plays, short: 4);
        }),
      ],
    );
    addTearDown(container.dispose);
  });

  SpotifyImportState state() => container.read(spotifyImportControllerProvider);
  SpotifyImportController controller() =>
      container.read(spotifyImportControllerProvider.notifier);

  test('shows what the files hold before anything is stored', () async {
    final choosing = controller().chooseFiles();
    expect(state(), isA<SpotifyImportReading>());
    await choosing;

    final preview = state() as SpotifyImportPreview;
    expect(preview.plays, plays);
    expect(preview.history.short, 4);
    expect(service.runs, isEmpty);
  });

  test('closing the dialog leaves everything as it was', () async {
    await controller().chooseFiles();
    final before = state();
    picker.next = [];
    await controller().chooseFiles();
    expect(state(), same(before));
  });

  test('leaves the files of a social media import alone, which reads its '
      'photos from them while it runs', () async {
    final social = FakeSocialImportService()..gate = Completer<void>();
    final both = ProviderContainer(
      overrides: [
        ...socialImportOverrides(picker: picker, service: social),
        spotifyImportServiceProvider.overrideWithValue(service),
        spotifyHistoryReaderProvider.overrideWithValue(
          (_) async => spotifyHistory(plays),
        ),
      ],
    );
    addTearDown(both.dispose);
    picker.next = [zip('facebook-pip.zip')];
    final posts = both.read(socialImportControllerProvider.notifier);
    await posts.chooseFiles();
    final running = posts.run();
    await pumpEventQueue();
    expect(
      both.read(socialImportControllerProvider),
      isA<SocialImportRunning>(),
    );

    picker.next = [zip('my.zip')];
    await both.read(spotifyImportControllerProvider.notifier).chooseFiles();

    // What a choice does not keep, Android deletes.
    expect(picker.kept.last.single.name, 'facebook-pip.zip');
    social.gate!.complete();
    await running;
  });

  test('a social media import leaves the files alone that are being '
      'read', () async {
    final reading = Completer<SpotifyHistory>();
    final both = ProviderContainer(
      overrides: [
        ...socialImportOverrides(
          picker: picker,
          service: FakeSocialImportService(),
        ),
        spotifyImportServiceProvider.overrideWithValue(service),
        spotifyHistoryReaderProvider.overrideWithValue((_) => reading.future),
      ],
    );
    addTearDown(both.dispose);
    final spotify = both
        .read(spotifyImportControllerProvider.notifier)
        .chooseFiles();
    await pumpEventQueue();

    final posts = both.read(socialImportControllerProvider.notifier);
    picker.next = [zip('facebook-pip.zip')];
    await posts.chooseFiles();
    expect(picker.kept.last.single.name, 'my.zip');

    reading.complete(spotifyHistory(plays));
    await spotify;
    await posts.chooseFiles();
    expect(picker.kept.last, isEmpty, reason: 'read, so no longer needed');
  });

  test('says what is wrong with the files', () async {
    fault = const SpotifyHistoryException(SpotifyHistoryProblem.accountData);
    await controller().chooseFiles();
    var start = state() as SpotifyImportStart;
    expect(start.problem, SpotifyHistoryProblem.accountData);
    expect(start.files.single.name, 'my.zip');

    fault = Exception('no idea');
    await controller().chooseFiles();
    start = state() as SpotifyImportStart;
    expect(start.problem, SpotifyHistoryProblem.damaged);
  });

  test('leaves out what is older than the year it starts with', () async {
    await controller().chooseFiles();
    controller().importFrom(2019);
    expect((state() as SpotifyImportPreview).plays, plays.skip(1));

    await controller().run();
    expect(service.runs.single, plays.skip(1));

    await controller().chooseFiles();
    controller()
      ..importFrom(2019)
      ..importFrom(null);
    expect((state() as SpotifyImportPreview).plays, plays);
  });

  test('lets go of the copies as soon as they are read', () async {
    await controller().chooseFiles();
    expect(picker.forgotten.single.name, 'my.zip');

    fault = const SpotifyHistoryException(.unknown);
    await controller().chooseFiles();
    expect(
      picker.forgotten,
      hasLength(2),
      reason: 'also of what is no history',
    );
  });

  test('stores them all', () async {
    await controller().chooseFiles();
    await controller().run();

    final finished = state() as SpotifyImportFinished;
    expect((finished.added, finished.failed, finished.done), (3, 0, 3));
    expect(finished.end, SocialImportEnd.complete);

    controller().startOver();
    expect(state(), isA<SpotifyImportStart>());
  });

  test('a copy that cannot be deleted does not spoil the import', () async {
    picker.keepsCopies = true;
    await controller().chooseFiles();
    await controller().run();
    expect(
      (state() as SpotifyImportFinished).end,
      SocialImportEnd.complete,
    );
  });

  test('stops when asked to, and goes on from there', () async {
    service.gate = Completer<void>();
    await controller().chooseFiles();
    final running = controller().run();
    await pumpEventQueue();
    expect((state() as SpotifyImportRunning).done, 1);

    controller().stop();
    expect((state() as SpotifyImportRunning).isStopping, isTrue);
    service.gate!.complete();
    await running;
    var finished = state() as SpotifyImportFinished;
    expect(finished.end, SocialImportEnd.stopped);
    expect((finished.added, finished.done), (1, 1));

    await controller().run();
    finished = state() as SpotifyImportFinished;
    expect(finished.end, SocialImportEnd.complete);
    expect(finished.added, 3, reason: 'over both runs');
  });

  test('says when it broke off, with what was stored until then', () async {
    service.breaksAfter = 2;
    await controller().chooseFiles();
    await controller().run();

    final finished = state() as SpotifyImportFinished;
    expect(finished.end, SocialImportEnd.broken);
    expect((finished.added, finished.done), (2, 2));
  });

  test('has nothing to run, stop or cut before files are chosen', () async {
    await controller().run();
    controller()
      ..stop()
      ..importFrom(2019);
    expect(state(), isA<SpotifyImportStart>());
    expect(service.runs, isEmpty);
  });
}
