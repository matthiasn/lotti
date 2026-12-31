import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/events/service/post_event_maker.dart';
import 'package:lotti/features/events/state/post_event_controller.dart';
import 'package:lotti/features/events/ui/widgets/post_event_photos.dart';
import 'package:lotti/features/events/ui/widgets/post_event_sheet.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/speech/state/app_settings_opener.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_utils/broken_image_provider.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../../relationships/helpers/check_in_speech_fakes.dart';
import '../../post_event_fixtures.dart';

class _MockMaker extends Mock implements PostEventMaker;

void main() {
  setUpAll(() async {
    registerAllFallbackValues();
    registerFallbackValue(nuukPost());
    await loadAppFonts();
  });

  late _MockMaker maker;
  late FakePhotoLibrary? library;
  late FakeAudioRecorderController recorder;
  late List<JournalEntity> linked;
  late Future<String?>? answer;
  var settingsOpened = 0;
  late List<Map<Symbol, dynamic>> asked;
  late FutureOr<PostEventMade?> Function() made;

  setUp(() async {
    await setUpTestGetIt(
      additionalSetup: () =>
          getIt.registerSingleton<Directory>(Directory.systemTemp),
    );
    maker = _MockMaker();
    library = FakePhotoLibrary();
    recorder = FakeAudioRecorderController();
    linked = [];
    answer = null;
    asked = [];
    made = () => (event: testRehearsalEvent, missingPhotos: 0);
    when(
      () => maker.make(
        post: any(named: 'post'),
        title: any(named: 'title'),
        categoryId: any(named: 'categoryId'),
        photos: any(named: 'photos'),
        library: any(named: 'library'),
        notes: any(named: 'notes'),
        onPhoto: any(named: 'onPhoto'),
      ),
    ).thenAnswer((it) async {
      asked.add(it.namedArguments);
      return made();
    });
  });
  tearDown(tearDownTestGetIt);

  Future<void> open(
    WidgetTester tester, {
    SocialPostEntry? post,
    String? town = 'Nuuk',
    double textScale = 1,
  }) async {
    const size = Size(390, 844);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = MockJournalDb();
    when(() => db.getBulkLinkedEntities(any())).thenAnswer((_) async => {});
    final cache = MockEntitiesCacheService();
    final trips = CategoryTestUtils.createTestCategory(
      id: 'trips',
      name: 'Trips',
    );
    when(() => cache.getCategoryById('trips')).thenReturn(trips);
    when(() => cache.sortedCategories).thenReturn([trips]);
    // The category picker reads it from there.
    getIt.registerSingleton<EntitiesCacheService>(cache);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  answer = showPostEventSheet(context, post ?? nuukPost()),
              child: const Text('open'),
            ),
          ),
        ),
        overrides: [
          postEventMakerProvider.overrideWithValue(maker),
          photoLibraryProvider.overrideWithValue(library),
          townOfPostProvider.overrideWith((ref, _) => town),
          resolvedOutgoingLinkedEntriesProvider.overrideWith(
            (ref, _) => linked,
          ),
          audioRecorderControllerProvider.overrideWith(() => recorder),
          journalDbProvider.overrideWithValue(db),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          loggingServiceProvider.overrideWithValue(MockLoggingService()),
          appSettingsOpenerProvider.overrideWithValue(() async {
            settingsOpened++;
            return true;
          }),
        ],
        mediaQueryData: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder photo(String day) =>
      find.bySemanticsLabel(RegExp('^Photo, $day'), skipOffstage: false);
  final save = find.descendant(
    of: find.byKey(const ValueKey('postEventSave')),
    matching: find.byType(DesignSystemButton),
  );
  final title = find.descendant(
    of: find.byKey(const ValueKey('postEventTitle')),
    matching: find.byType(TextField),
  );
  String saveLabel(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(save).label;
  String name(WidgetTester tester) =>
      tester.widget<TextField>(title).controller!.text;
  Set<String> shown(WidgetTester tester) => {
    for (final it
        in tester
            .widget<PostEventPhotoStrip>(
              find.byType(PostEventPhotoStrip),
            )
            .photos)
      it.id,
  };

  testWidgets('has the post, a name and the photos of the trip ready, and '
      'saves what is chosen', (tester) async {
    await open(tester);
    expect(find.text('Instagram · Sep 19, 2019'), findsOneWidget);
    expect(find.text('The whole harbour came out to wave.'), findsOneWidget);
    expect(name(tester), 'Nuuk');
    expect(find.text('Thu, 19 Sep 2019'), findsOneWidget);
    // The run of days with many photos, not the one from the week before.
    expect(find.text('17–21 Sep'), findsOneWidget);
    expect(shown(tester), hasLength(28));
    // Starts at the day of the post.
    expect(find.text('Thu, 19 Sep'), findsOneWidget);
    expect(saveLabel(tester), 'Save event');

    await tester.tap(photo('Sep 19').at(0));
    await tester.tap(photo('Sep 19').at(1));
    await tester.pumpAndSettle();
    expect(saveLabel(tester), 'Save event with 2 photos');
    expect(find.text('2 chosen'), findsOneWidget);
    await tester.tap(photo('Sep 19').at(1));
    await tester.pumpAndSettle();
    expect(saveLabel(tester), 'Save event with 1 photo');

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(await answer, testRehearsalEvent.meta.id);
    expect(find.byType(PostEventForm), findsNothing);
    expect(asked.single[#title], 'Nuuk');
    expect(asked.single[#photos], hasLength(1));
  });

  testWidgets('photos of more days make the event longer', (tester) async {
    await open(tester);
    await tester.tap(photo('Sep 19').at(0));
    await tester.pump();
    await tester.drag(find.byType(PostEventPhotoStrip), const Offset(1300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Tue, 17 Sep'), findsOneWidget);
    await tester.tap(photo('Sep 17').at(0));
    await tester.pumpAndSettle();
    expect(find.text('Tue, 17 Sep – Thu, 19 Sep 2019'), findsOneWidget);
  });

  testWidgets('other days can be looked at, and what is chosen stays '
      'chosen', (tester) async {
    await open(tester);
    await tester.tap(photo('Sep 19').at(0));
    await tester.pump();
    await tester.tap(find.text('That day'));
    await tester.pumpAndSettle();
    expect(shown(tester), hasLength(6));
    expect(find.text('1 chosen'), findsOneWidget);
    await tester.ensureVisible(find.text('± 1 week'));
    await tester.tap(find.text('± 1 week'));
    await tester.pumpAndSettle();
    expect(shown(tester), hasLength(28));
  });

  testWidgets('photos can be narrowed to the town of the post', (tester) async {
    final there = library!.photos[14];
    library!.places[there.id] = (latitude: 64.18, longitude: -51.72);
    await open(tester);
    final only = find.text('Only Nuuk');
    await tester.ensureVisible(only);
    await tester.tap(only);
    await tester.pumpAndSettle();
    expect(shown(tester), {there.id});
    await tester.tap(only);
    await tester.pumpAndSettle();
    expect(shown(tester), hasLength(28));
  });

  testWidgets('the photos of the town stay while they are read again', (
    tester,
  ) async {
    library = FakePhotoLibrary(access: PhotoAccess.some);
    final there = library!.photos[14];
    library!.places[there.id] = (latitude: 64.18, longitude: -51.72);
    await open(tester);
    final only = find.text('Only Nuuk');
    await tester.ensureVisible(only);
    await tester.tap(only);
    await tester.pumpAndSettle();
    final strip = tester.state(find.byType(PostEventPhotoStrip));

    final places = Completer<void>();
    library!.placesWait = places.future;
    final asked = library!.asked.length;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(library!.asked.length, greaterThan(asked));
    expect(shown(tester), {there.id});

    places.complete();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(PostEventPhotoStrip)), same(strip));
  });

  testWidgets('days without a photo say so', (tester) async {
    library = FakePhotoLibrary(photos: []);
    await open(tester);
    expect(find.text('No photos from these days.'), findsOneWidget);
    expect(saveLabel(tester), 'Save event');
  });

  testWidgets('a photo library that cannot be read is no photos', (
    tester,
  ) async {
    library = _BrokenLibrary();
    await open(tester);
    expect(find.text('No photos from these days.'), findsOneWidget);
  });

  testWidgets('without access it leads to the settings, and looks again on '
      'the way back', (tester) async {
    library = FakePhotoLibrary(access: PhotoAccess.none);
    await open(tester);
    expect(find.byType(PostEventPhotoStrip), findsNothing);
    await tester.tap(find.text('Allow access'));
    await tester.pumpAndSettle();
    expect(library!.askedForMore, [PhotoAccess.none]);

    library!.access = PhotoAccess.some;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(PostEventPhotoStrip), findsOneWidget);
    final more = find.text('Choose more');
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(library!.askedForMore.last, PhotoAccess.some);
  });

  testWidgets('where there is no photo library the rest is there', (
    tester,
  ) async {
    library = null;
    await open(tester);
    expect(find.byType(PostEventPhotos), findsNothing);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(await answer, testRehearsalEvent.meta.id);
  });

  testWidgets('closed by accident it opens as it was left', (tester) async {
    await open(tester);
    await tester.enterText(title, 'Five penguins');
    await tester.tap(photo('Sep 19').at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(await answer, isNull);
    expect(asked, isEmpty);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(name(tester), 'Five penguins');
    expect(saveLabel(tester), 'Save event with 1 photo');
  });

  testWidgets('says what went wrong and can be saved again', (tester) async {
    made = () => null;
    await open(tester);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      find.text('The event could not be saved'),
      findsOneWidget,
    );
    made = () => (event: testRehearsalEvent, missingPhotos: 2);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.byType(PostEventForm), findsNothing);
    expect(find.text('2 photos could not be added'), findsOneWidget);
  });

  testWidgets('says which photo it is at, and a sheet closed meanwhile still '
      'answers', (tester) async {
    final slow = Completer<PostEventMade?>();
    made = () => slow.future;
    await open(tester);
    await tester.tap(photo('Sep 19').at(0));
    await tester.pump();
    await tester.tap(save);
    await tester.pump();
    (asked.single[#onPhoto] as void Function(int))(1);
    await tester.pump();
    expect(saveLabel(tester), 'Adding photo 1 of 1');
    expect(tester.widget<DesignSystemButton>(save).onPressed, isNull);

    Navigator.of(tester.element(save)).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    slow.complete((event: testRehearsalEvent, missingPhotos: 0));
    await tester.pumpAndSettle();
    expect(await answer, testRehearsalEvent.meta.id);
  });

  group('in your own words', () {
    final speak = find.byKey(const ValueKey('postEventSpeak'));

    Future<void> tapSpeak(WidgetTester tester) async {
      await tester.ensureVisible(speak);
      await tester.tap(speak);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('a recording goes on the post, and is there to listen '
        'to', (tester) async {
      await open(tester);
      expect(find.byType(RecordingPlayback), findsNothing);
      await tapSpeak(tester);
      expect(recorder.recordCalls.single.linkedId, 'nuuk-post');
      final it = tester.widget<InlineRecorder>(find.byType(InlineRecorder));
      it.onRecorded('audio-1', const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(InlineRecorder), findsNothing);
    });

    testWidgets('shows what was said before, and takes more', (tester) async {
      final earlier = testAudioEntry.meta.dateFrom.subtract(
        const Duration(days: 1),
      );
      linked = [
        testAudioEntry,
        testAudioEntry.copyWith(
          meta: testAudioEntry.meta.copyWith(id: 'first', dateFrom: earlier),
        ),
      ];
      await open(tester);
      final played = tester.widgetList<RecordingPlayback>(
        find.byType(RecordingPlayback, skipOffstage: false),
      );
      expect(played.map((it) => it.key), [
        const ValueKey('first'),
        ValueKey(testAudioEntry.meta.id),
      ]);
      expect(find.text('Say more'), findsOneWidget);
    });

    testWidgets('a recording that is thrown away leaves the button', (
      tester,
    ) async {
      await open(tester);
      await tapSpeak(tester);
      tester.widget<InlineRecorder>(find.byType(InlineRecorder)).onDiscarded();
      await tester.pumpAndSettle();
      expect(speak, findsOneWidget);
    });

    testWidgets('one that is running when the sheet opens is shown', (
      tester,
    ) async {
      recorder = FakeAudioRecorderController(runningFor: 'nuuk-post');
      await open(tester);
      expect(find.byType(InlineRecorder), findsOneWidget);
      // Closing the sheet does not end it.
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(recorder.stopCalls, 0);
      expect(recorder.cancelCalls, 0);
      expect(recorder.inlineHostVisibleLog.last, isFalse);
    });

    testWidgets('without the microphone it leads to the settings', (
      tester,
    ) async {
      settingsOpened = 0;
      recorder = FakeAudioRecorderController(
        recordFailure: AudioRecordingFailure.permissionDenied,
      );
      await open(tester);
      await tapSpeak(tester);
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(AppLocalizationsEn().checkInOpenSettingsButton),
      );
      await tester.pumpAndSettle();
      expect(settingsOpened, 1);
      expect(speak, findsOneWidget);
    });

    testWidgets('one that could not be saved says so', (tester) async {
      await open(tester);
      await tapSpeak(tester);
      tester
          .widget<InlineRecorder>(find.byType(InlineRecorder))
          .onFailed(InlineRecordingFailure.notSaved);
      await tester.pumpAndSettle();
      expect(
        find.text(AppLocalizationsEn().checkInRecordingNotSavedTitle),
        findsOneWidget,
      );
    });

    testWidgets('one that could not start says so', (tester) async {
      recorder = FakeAudioRecorderController(
        recordFailure: AudioRecordingFailure.startFailed,
      );
      await open(tester);
      await tapSpeak(tester);
      await tester.pumpAndSettle();
      expect(find.byType(InlineRecorder), findsNothing);
      expect(
        find.text(AppLocalizationsEn().checkInRecordingFailedTitle),
        findsOneWidget,
      );
    });
  });

  testWidgets('without a town it is named after its words, in the category '
      'of the post', (tester) async {
    await open(
      tester,
      town: null,
      post: nuukPost(categoryId: 'trips', text: 'Waves!\nAnd wind.'),
    );
    expect(name(tester), 'Waves');
    expect(find.text('Trips'), findsOneWidget);
    expect(find.textContaining('Only '), findsNothing);
  });

  testWidgets('the event can be filed in a category, and taken out of '
      'it', (tester) async {
    await open(tester);
    await tester.tap(find.text('Unassigned'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('Unassigned'), findsNothing);

    // Closing the picker changes nothing.
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(195, 10));
    await tester.pumpAndSettle();
    expect(find.text('Trips'), findsOneWidget);

    made = () => null;
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(asked.single[#categoryId], 'trips');

    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(asked.last[#categoryId], isNull);
  });

  testWidgets('shows the photo the post came with', (tester) async {
    linked = [
      testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(id: 'added later'),
      ),
      testImageEntry.copyWith(meta: testImageEntry.meta.copyWith(id: 'own')),
    ];
    await open(tester, post: nuukPost(mediaIds: ['own']));
    final shown = find.descendant(
      of: find.byType(PostEventForm),
      matching: find.byWidgetPredicate(
        (it) => it is Image && it.image is ResizeImage,
      ),
    );
    expect(shown, findsOneWidget);
    expect(find.byType(PostEventPhotoStrip), findsOneWidget);
  });

  testWidgets('a picture that cannot be shown leaves its place, and a trip '
      'over the end of a month says both', (tester) async {
    library = FakePhotoLibrary(
      photos: [
        for (final day in [DateTime(2019, 8, 31), DateTime(2019, 9)])
          for (var hour = 9; hour < 13; hour++)
            libraryPhoto(
              day.add(Duration(hours: hour)),
              image: const BrokenImageProvider(),
            ),
      ],
    );
    await open(tester, post: nuukPost(at: DateTime(2019, 9, 1, 14)));
    expect(find.text('31 Aug – 1 Sep'), findsOneWidget);
    expect(find.byIcon(LottiIcons.imageBroken), findsWidgets);
  });

  testWidgets('fits with large text', (tester) async {
    await open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(save.hitTestable(), findsOneWidget);
  });
}

class _BrokenLibrary extends FakePhotoLibrary {
  @override
  Future<PhotosThen> between(DateTime from, DateTime to) =>
      throw StateError('no library');
}
