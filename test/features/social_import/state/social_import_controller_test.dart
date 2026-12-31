import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../map/place_test_data.dart';
import '../../../mocks/mocks.dart';
import '../social_export_fixtures.dart';
import '../social_import_fakes.dart';

void main() {
  late FakeZipPicker picker;
  late FakeSocialImportService service;
  late ProviderContainer container;
  late List<List<String>> read;

  setUp(() {
    picker = FakeZipPicker();
    service = FakeSocialImportService();
    read = [];
    container = ProviderContainer(
      overrides: socialImportOverrides(
        picker: picker,
        service: service,
        onRead: read.add,
      ),
    );
    addTearDown(container.dispose);
  });

  SocialImportState state() => container.read(socialImportControllerProvider);
  SocialImportController controller() =>
      container.read(socialImportControllerProvider.notifier);

  test('shows what the chosen files hold before anything is stored', () async {
    picker.next = [zip('one.zip')];

    final choosing = controller().chooseFiles();
    expect(state(), isA<SocialImportReading>());
    await choosing;

    final preview = state() as SocialImportPreview;
    expect(read, [
      ['/zips/one.zip'],
    ]);
    expect(preview.plan.newPosts, 3);
    expect(service.runs, 0);
  });

  test(
    'a further part joins the first, one chosen again replaces it',
    () async {
      picker.next = [zip('one.zip')];
      await controller().chooseFiles();
      picker.next = [zip('one.zip'), zip('two.zip')];
      await controller().chooseFiles(adding: true);

      expect(picker.kept.last.single.name, 'one.zip');
      expect(read.last, ['/zips/one.zip', '/zips/two.zip']);
      // The first copy of it is of no use any more.
      expect(picker.forgotten.single.name, 'one.zip');
    },
  );

  test('files are read without their towns when those cannot be had', () async {
    final files = MockPlaceFiles();
    final places = <PlaceData?>[];
    ProviderContainer reading() {
      final container = ProviderContainer(
        overrides: socialImportOverrides(
          picker: picker,
          service: service,
          onPlaces: places.add,
          placeFiles: files,
        ),
      );
      addTearDown(container.dispose);
      return container;
    }

    Future<SocialImportState> choose() async {
      picker.next = [zip('one.zip')];
      final container = reading();
      await container
          .read(socialImportControllerProvider.notifier)
          .chooseFiles();
      return container.read(socialImportControllerProvider);
    }

    when(files.load).thenAnswer((_) async => realPlaces());
    await choose();
    expect(places.single, isNotNull);

    when(files.load).thenThrow(const SocketException('offline'));
    expect(await choose(), isA<SocialImportPreview>());
    expect(places.last, isNull);
  });

  test('closing the dialog leaves everything as it was', () async {
    await controller().chooseFiles();
    expect(state(), isA<SocialImportStart>());

    picker.next = [zip('one.zip')];
    await controller().chooseFiles();
    final preview = state();
    picker.next = [];
    await controller().chooseFiles(adding: true);
    expect(state(), same(preview));
  });

  test('says what is wrong with the files', () async {
    picker.next = [zip('html.zip')];
    await controller().chooseFiles();
    expect(
      (state() as SocialImportStart).problem,
      SocialExportProblem.html,
    );

    picker.next = [zip('crash.zip')];
    await controller().chooseFiles();
    expect(
      (state() as SocialImportStart).problem,
      SocialExportProblem.damaged,
    );

    picker.fault = const FileSystemException('No space left on device');
    await controller().chooseFiles();
    expect(
      (state() as SocialImportStart).problem,
      SocialExportProblem.damaged,
    );
  });

  test('imports into the chosen category and lets go of the files', () async {
    picker.next = [zip('one.zip')];
    await controller().chooseFiles();
    controller().selectCategory('memories');
    final seen = <SocialImportState>[];
    container.listen(
      socialImportControllerProvider,
      (_, next) => seen.add(next),
    );

    await controller().run();

    expect(service.categoryId, 'memories');
    expect(
      [
        for (final it in seen)
          if (it is SocialImportRunning) it.done,
      ],
      [0, 1, 2, 3],
    );
    final finished = state() as SocialImportFinished;
    expect((finished.end, finished.done), (SocialImportEnd.complete, 3));
    expect((finished.result.posts, finished.result.photos), (3, 3));
    expect(picker.forgotten.single.name, 'one.zip');
  });

  test('a further part keeps the category, another import does not', () async {
    picker.next = [zip('one.zip')];
    await controller().chooseFiles();
    controller().selectCategory('memories');
    picker.next = [zip('two.zip')];

    await controller().chooseFiles(adding: true);
    expect((state() as SocialImportPreview).categoryId, 'memories');

    await controller().chooseFiles();
    expect((state() as SocialImportPreview).categoryId, isNull);
  });

  test('goes on where it was stopped and counts both runs', () async {
    picker.next = [zip('one.zip')];
    await controller().chooseFiles();
    service.gate = Completer<void>();
    final running = controller().run();
    await pumpEventQueue();

    controller().stop();
    expect((state() as SocialImportRunning).isStopping, isTrue);
    service.gate!.complete();
    await running;

    final stopped = state() as SocialImportFinished;
    expect((stopped.end, stopped.result.posts), (SocialImportEnd.stopped, 1));
    expect(picker.forgotten, isEmpty);

    service.gate = null;
    await controller().run();
    final finished = state() as SocialImportFinished;
    expect(finished.end, SocialImportEnd.complete);
    expect(finished.result.posts, 3);
    // The next import starts to count anew.
    await controller().chooseFiles();
    await controller().run();
    expect(service.countedBefore, [
      <String>{},
      {'photo 1'},
      <String>{},
    ]);
  });

  test('an import that breaks off keeps its count and can go on', () async {
    picker.next = [zip('one.zip')];
    await controller().chooseFiles();
    service.breaksAfter = 2;
    await controller().run();

    final broken = state() as SocialImportFinished;
    expect((broken.end, broken.done), (SocialImportEnd.broken, 2));
    expect(broken.result.posts, 2);

    service.breaksAfter = null;
    await controller().run();
    expect((state() as SocialImportFinished).result.posts, 3);
  });

  test('a copy that cannot be deleted does not undo the import', () async {
    picker
      ..next = [zip('one.zip')]
      ..keepsCopies = true;
    await controller().chooseFiles();
    await controller().run();

    expect(
      (state() as SocialImportFinished).end,
      SocialImportEnd.complete,
    );
  });

  test('an Instagram export ends up in the journal', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerAllFallbackValues();
    final real = RealJournalPersistence();
    await real.setUp();
    addTearDown(real.tearDown);
    final folder = Directory.systemTemp.createTempSync('instagram_import');
    addTearDown(() => folder.deleteSync(recursive: true));
    // Without the video, whose length only the player can tell.
    final path = writeZip(
      folder,
      'instagram.zip',
      instagramExport()..removeWhere((name, _) => name.endsWith('.mp4')),
    );
    picker.next = [(name: 'instagram.zip', path: path, bytes: 1)];
    // All but the file dialog and the download is as in the app.
    container = ProviderContainer(
      overrides: [
        zipPickerProvider.overrideWithValue(picker),
        journalDbProvider.overrideWithValue(real.journalDb),
        persistenceLogicProvider.overrideWithValue(real.persistenceLogic),
        placeFilesProvider.overrideWithValue(fakePlaceFiles()),
      ],
    );
    addTearDown(container.dispose);

    await controller().chooseFiles();
    final preview = state() as SocialImportPreview;
    expect((preview.plan.newPosts, preview.export.missingVideos), (4, 1));
    await controller().run();

    final result = (state() as SocialImportFinished).result;
    expect((result.posts, result.photos, result.missing), (4, 3, 1));
    final posts = (await real.journalDb.getJournalEntities(
      types: ['SocialPost'],
      starredStatuses: const [true, false],
      privateStatuses: const [true, false],
      flaggedStatuses: const [0, 1],
      ids: null,
    )).cast<SocialPostEntry>();
    final kayak = posts.singleWhere((it) => it.data.likes == 27);
    expect(kayak.entryText?.plainText, 'Kajak um elf 🛶\n');
    expect(kayak.data.place, 'Nuuk, Greenland');
    expect(
      await real.journalDb.getLinkedEntities(kayak.meta.id),
      [isA<JournalImage>()],
    );
  });

  test('starts over, and does nothing out of turn', () async {
    await controller().run();
    controller()
      ..stop()
      ..selectCategory('memories');
    expect(state(), isA<SocialImportStart>());

    picker.next = [zip('one.zip')];
    await controller().chooseFiles();
    await controller().run();
    controller().startOver();
    expect(state(), isA<SocialImportStart>());
  });
}
