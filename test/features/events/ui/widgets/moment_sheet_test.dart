import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/events/service/moment_maker.dart';
import 'package:lotti/features/events/state/moment_controller.dart';
import 'package:lotti/features/events/ui/widgets/moment_sheet.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../../relationships/helpers/test_people.dart';
import '../../moment_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockMomentMaker maker;
  late MockAppleMoments moments;
  late List<Map<Symbol, dynamic>> asked;
  late MomentMade? made;
  late List<EntryText> answers;
  late JournalEntity? answer;
  late Future<void>? saving;
  late List<String> routes;

  /// The videos a preview picture was asked of.
  late List<String> posters;
  late Future<void>? making;

  setUp(() async {
    await setUpTestGetIt();
    maker = MockMomentMaker();
    moments = MockAppleMoments();
    asked = [];
    made = (event: testRehearsalEvent, missingPhotos: 0, missingPeople: 0);
    answers = [];
    answer = testTextEntry;
    saving = null;
    routes = [];
    posters = [];
    making = null;
    beamToNamedOverride = routes.add;
    when(() => moments.discard(any())).thenAnswer((_) async {});
    when(
      () => maker.make(
        title: any(named: 'title'),
        notes: any(named: 'notes'),
        span: any(named: 'span'),
        categoryId: any(named: 'categoryId'),
        coordinates: any(named: 'coordinates'),
        personIds: any(named: 'personIds'),
        photos: any(named: 'photos'),
        onPhoto: any(named: 'onPhoto'),
      ),
    ).thenAnswer((it) async {
      asked.add(it.namedArguments);
      if (saving case final saving?) await saving;
      return made;
    });
  });
  tearDown(() async {
    beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  Future<void> open(
    WidgetTester tester, {
    required Future<AppleMoment?> Function() pick,
  }) async {
    const size = Size(390, 844);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(moments.pick).thenAnswer((_) => pick());
    final journal = MockJournalRepository();
    when(journal.getRelationships).thenAnswer(
      (_) async => [
        makeTestPerson(id: 'pip', title: 'Pip Frostbeak', nickname: 'Pip'),
        makeTestPerson(id: 'skua', title: 'Dr. Skua Brightwing'),
      ],
    );
    final cache = MockEntitiesCacheService();
    final categories = [
      CategoryTestUtils.createTestCategory(id: 'trips', name: 'Trips'),
      CategoryTestUtils.createTestCategory(id: 'penguins', name: 'Penguins'),
    ];
    for (final it in categories) {
      when(() => cache.getCategoryById(it.id)).thenReturn(it);
    }
    when(() => cache.sortedCategories).thenReturn(categories);
    // The category picker reads it from there.
    if (!getIt.isRegistered<EntitiesCacheService>()) {
      getIt.registerSingleton<EntitiesCacheService>(cache);
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          momentMakerProvider.overrideWithValue(maker),
          appleMomentsProvider.overrideWithValue(moments),
          videoPosterMakerProvider.overrideWithValue((path) async {
            posters.add(path);
            if (making case final making?) await making;
          }),
          journalRepositoryProvider.overrideWithValue(journal),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          loggingServiceProvider.overrideWithValue(MockLoggingService()),
          momentAnswerWriterProvider.overrideWithValue((
            text, {
            required started,
          }) async {
            answers.add(text);
            return answer;
          }),
        ],
        child: makeTestableWidget2(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => const PickMomentItem(categoryId: 'trips'),
                ),
                child: const Text('add'),
              ),
            ),
          ),
          mediaQueryData: const MediaQueryData(size: size),
        ),
      ),
    );
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick a moment'));
    await tester.pumpAndSettle();
  }

  final save = find.byKey(const ValueKey('momentSave'));
  final saveButton = find.descendant(
    of: save,
    matching: find.byType(DesignSystemButton),
  );
  DesignSystemButton button(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(saveButton);
  Finder photo(int number) => find.bySemanticsLabel('Leave out photo $number');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('makes an event of what is left in the draft, and opens '
      'it', (tester) async {
    await open(tester, pick: () async => launchPadMoment);
    expect(find.text('Pick a moment'), findsNothing);
    expect(find.text('Make it an event'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (it) =>
            it is TextField &&
            it.controller?.text == 'Evening at the launch pad',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Thu, 16 Jul 2026'), findsOneWidget);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('Ice pad 4'), findsOneWidget);
    expect(button(tester).label, 'Save event with 2 photos');
    // Offered, but nobody is put on the event unasked.
    for (final chip in tester.widgetList<DesignSystemChip>(
      find.byWidgetPredicate(
        (it) =>
            it is DesignSystemChip &&
            it.key.toString().contains('momentPerson'),
      ),
    )) {
      expect(chip.selected, isFalse);
    }

    await tester.enterText(
      find.byKey(const ValueKey('momentTitle')),
      'Launch night',
    );
    await tap(tester, photo(1));
    expect(button(tester).label, 'Save event with 1 photo');
    await tap(tester, find.byTooltip('Leave out the place'));
    expect(find.text('Ice pad 4'), findsNothing);
    await tap(tester, find.text('Pip Frostbeak'));
    await tap(tester, find.text('Dr. Skua Brightwing'));
    await tap(tester, find.text('Dr. Skua Brightwing'));
    final notes = find.descendant(
      of: find.byKey(const ValueKey('momentNotes')),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(notes).controller!.text, contains('Oona'));
    await tester.enterText(notes, 'We waved.');
    await tap(tester, saveButton);

    final event = asked.single;
    expect(event[#title], 'Launch night');
    expect(event[#notes], 'We waved.');
    expect(event[#categoryId], 'trips');
    expect(event[#personIds], {'pip'});
    expect(event[#photos], [launchPadMoment.photos.first]);
    expect(event[#coordinates], isNull);
    expect(find.byType(MomentEventForm), findsNothing);
    expect(routes, ['/events/${testRehearsalEvent.meta.id}']);
  });

  testWidgets('a draft that was closed can be reopened as it was', (
    tester,
  ) async {
    await open(tester, pick: () async => launchPadMoment);
    await tester.enterText(
      find.byKey(const ValueKey('momentTitle')),
      'Launch night',
    );
    Navigator.of(tester.element(find.byType(MomentEventForm))).pop();
    await tester.pumpAndSettle();
    expect(asked, isEmpty);
    expect(routes, isEmpty);
    expect(find.text('The draft is not saved.'), findsOneWidget);

    await tester.tap(find.text('Reopen'));
    await tester.pumpAndSettle();
    expect(find.text('Launch night'), findsOneWidget);
    expect(find.text('The draft is not saved.'), findsNothing);
  });

  testWidgets('says what could not be saved, and what is missing', (
    tester,
  ) async {
    made = null;
    await open(
      tester,
      pick: () async => AppleMoment(
        title: 'Ice walk',
        from: DateTime(2026, 7, 16, 9),
        missingPhotos: 2,
        coordinates: (latitude: 64.18, longitude: -51.72),
      ),
    );
    expect(find.text('2 photos or videos could not be added'), findsOneWidget);
    // One without a name.
    expect(find.text('A place on the map'), findsOneWidget);
    expect(button(tester).label, 'Save event');
    await tap(tester, saveButton);
    expect(find.text('The event could not be saved'), findsOneWidget);

    made = (event: testRehearsalEvent, missingPhotos: 1, missingPeople: 1);
    await tap(tester, saveButton);
    expect(routes, hasLength(1));
    expect(find.text('1 photo or video could not be added'), findsOneWidget);
    ScaffoldMessenger.of(
      tester.element(find.text('add')),
    ).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    expect(find.text('1 person could not be added'), findsOneWidget);
  });

  testWidgets('its category can be changed, and a photo whose copy is gone '
      'shows as broken', (tester) async {
    await open(
      tester,
      pick: () async => const AppleMoment(
        title: 'Ice walk',
        // Of its own: a read that another test left pending stays in the cache.
        photos: [(path: '/nowhere/gone.jpg', at: null, isVideo: false)],
      ),
    );
    final broken = find.byIcon(LottiIcons.imageBroken);
    for (var i = 0; i < 10 && broken.evaluate().isEmpty; i++) {
      // One real IO round-trip lets the pending file read report back.
      await tester.runAsync(
        // ignore: avoid_slow_async_io
        () => File('/nowhere/gone.jpg').exists(),
      );
      await tester.pump();
    }
    expect(broken, findsWidgets);

    await tap(tester, find.text('Trips'));
    await tester.tap(find.text('Penguins').last);
    await tester.pumpAndSettle();
    expect(find.text('Trips'), findsNothing);
    await tap(tester, saveButton);
    expect(asked.single[#categoryId], 'penguins');
  });

  testWidgets('a video is shown with a play mark, and can be left '
      'out', (tester) async {
    final done = Completer<void>();
    saving = done.future;
    await open(
      tester,
      pick: () async => const AppleMoment(
        title: 'Ice walk',
        photos: [
          (path: '/nowhere/walk.jpg', at: null, isVideo: false),
          (path: '/nowhere/slide.mov', at: null, isVideo: true),
          (path: '/nowhere/splash.mov', at: null, isVideo: true),
        ],
        missingPhotos: 1,
      ),
    );
    expect(find.text('Photos and videos'), findsOneWidget);
    expect(find.text('1 photo or video could not be added'), findsOneWidget);
    expect(find.byType(VideoPlayMark), findsNWidgets(2));
    expect(posters, ['/nowhere/slide.mov', '/nowhere/splash.mov']);
    expect(button(tester).label, 'Save event');

    await tap(tester, find.bySemanticsLabel('Leave out video 2'));
    expect(find.byType(VideoPlayMark), findsOneWidget);
    await tester.tap(saveButton);
    await tester.pump();
    expect(asked.single[#photos], [
      (path: '/nowhere/walk.jpg', at: null, isVideo: false),
      (path: '/nowhere/splash.mov', at: null, isVideo: true),
    ]);
    (asked.single[#onPhoto] as void Function(int))(2);
    await tester.pump();
    expect(button(tester).label, 'Adding 2 of 2');
    done.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a preview picture that is ready only after its draft has ended '
      'does not stay', (tester) async {
    final folder = Directory.systemTemp.createTempSync('moment');
    addTearDown(() => folder.deleteSync(recursive: true));
    final video = File('${folder.path}/slide.mov')..writeAsStringSync('video');
    final made = Completer<void>();
    making = made.future;
    await open(
      tester,
      pick: () async => AppleMoment(
        title: 'Ice walk',
        photos: [(path: video.path, at: null, isVideo: true)],
      ),
    );
    await tap(tester, saveButton);
    video.deleteSync();
    File('${video.path}.jpg').writeAsStringSync('picture');
    made.complete();
    await tester.pumpAndSettle();
    expect(folder.listSync(), isEmpty);
  });

  testWidgets('says which photo is being added, and an answer that was not '
      'saved', (tester) async {
    final done = Completer<void>();
    saving = done.future;
    await open(tester, pick: () async => launchPadMoment);
    await tester.tap(saveButton);
    await tester.pump();
    (asked.single[#onPhoto] as void Function(int))(2);
    await tester.pump();
    expect(button(tester).label, 'Adding photo 2 of 2');
    // Nothing can be typed that would be lost.
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.enabled, isFalse);
    }
    done.complete();
    await tester.pumpAndSettle();
    expect(find.byType(MomentEventForm), findsNothing);

    answer = null;
    await open(tester, pick: () async => questionMoment);
    await tester.enterText(find.byType(TextField), 'Pebble cooked.');
    await tester.pumpAndSettle();
    await tap(tester, saveButton);
    expect(find.textContaining('That didn'), findsOneWidget);
  });

  testWidgets('asks who is coming to one that is still ahead', (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 7, 16, 9)), () async {
      await open(tester, pick: () async => launchPadMoment);
      expect(find.text('Who is coming?'), findsOneWidget);
      expect(find.text('Who was there?'), findsNothing);
    });
  });

  testWidgets('a question takes an answer, and becomes an entry', (
    tester,
  ) async {
    await open(tester, pick: () async => questionMoment);
    expect(find.text('A question for you'), findsOneWidget);
    expect(find.text('What made this week easier?'), findsOneWidget);
    expect(button(tester).onPressed, isNull);
    Navigator.of(tester.element(find.byType(MomentQuestionForm))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Your answer is not saved.'), findsOneWidget);
    await tester.tap(find.text('Reopen'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Pebble cooked.');
    await tester.pumpAndSettle();
    expect(button(tester).label, 'Save entry');
    await tap(tester, saveButton);
    expect(
      answers.single.plainText,
      'What made this week easier?\n\nPebble cooked.',
    );
    expect(routes, ['/journal/${testTextEntry.meta.id}']);
  });

  testWidgets('without a choice nothing happens', (tester) async {
    await open(tester, pick: () async => null);
    expect(find.byType(MomentEventForm), findsNothing);
    expect(find.text('add'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('says when the picker cannot be opened', (tester) async {
    await open(tester, pick: () async => throw StateError('no window'));
    expect(find.text('The suggestions could not be opened'), findsOneWidget);
    expect(find.byType(MomentEventForm), findsNothing);
  });
}
