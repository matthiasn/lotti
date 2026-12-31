import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/events/service/post_event_maker.dart';
import 'package:lotti/features/events/state/post_event_controller.dart';
import 'package:lotti/features/speech/helpers/automatic_prompt_trigger.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../map/place_test_data.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../relationships/helpers/check_in_speech_fakes.dart';
import '../post_event_fixtures.dart';

class _MockMaker extends Mock implements PostEventMaker;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(nuukPost());
  });

  final post = nuukPost(categoryId: 'trips');
  final made = (
    event: testRehearsalEvent,
    missingPhotos: 0,
  );
  late _MockMaker maker;
  late MockJournalDb db;
  late MockLoggingService logging;
  late FakePhotoLibrary library;
  late FakeAudioRecorderController recorder;
  late ProviderContainer container;

  void start({String? recordingFor}) {
    final files = MockPlaceFiles();
    when(files.load).thenAnswer((_) async => realPlaces());
    recorder = FakeAudioRecorderController(runningFor: recordingFor);
    container = ProviderContainer(
      overrides: [
        postEventMakerProvider.overrideWithValue(maker),
        journalDbProvider.overrideWithValue(db),
        loggingServiceProvider.overrideWithValue(logging),
        photoLibraryProvider.overrideWithValue(library),
        audioRecorderControllerProvider.overrideWith(() => recorder),
        placeFilesProvider.overrideWithValue(files),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
  }

  setUp(() {
    maker = _MockMaker();
    db = MockJournalDb();
    logging = MockLoggingService();
    library = FakePhotoLibrary();
    when(
      () => db.getBulkLinkedEntities(any()),
    ).thenAnswer((_) async => {post.meta.id: []});
    start();
  });

  /// Answers with [answer] and returns what the maker was asked.
  void whenMade(FutureOr<PostEventMade?> Function(Invocation it) answer) =>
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
      ).thenAnswer((it) async => answer(it));

  PostEventController controller() =>
      container.read(postEventControllerProvider(post.meta.id).notifier);
  PostEventDraft draft() =>
      container.read(postEventControllerProvider(post.meta.id));
  Future<PostEventMade?> save() =>
      controller().save(post, suggestedTitle: 'Nuuk');

  test('saves what was chosen, with the recordings on the post', () async {
    final asked = <Map<Symbol, dynamic>>[];
    final numbers = <int?>[];
    whenMade((it) {
      asked.add(it.namedArguments);
      final onPhoto = it.namedArguments[#onPhoto] as void Function(int);
      onPhoto(1);
      numbers.add(draft().savingPhoto);
      return made;
    });
    when(() => db.getBulkLinkedEntities({post.meta.id})).thenAnswer(
      (_) async => {
        post.meta.id: [testImageEntry, testAudioEntry],
      },
    );
    final [first, second] = library.photos.take(2).toList();
    controller()
      ..toggle(first)
      ..toggle(second)
      ..toggle(first)
      ..change(
        draft().copyWith(title: ' Five penguins ', category: (id: null)),
      );

    expect(await save(), made);
    final it = asked.single;
    expect(it[#title], 'Five penguins');
    expect(it[#photos], [second]);
    expect(it[#library], library);
    expect(it[#notes], [testAudioEntry]);
    // The user took the category of the post away.
    expect(it[#categoryId], isNull);
    expect(numbers, [1]);
    // The next event of this post starts from nothing.
    expect(draft().photos, isEmpty);
    expect(draft().isSaving, isFalse);
    expect(await controller().finished(), made);
    expect(await controller().finished(), isNull);
  });

  test('without a name it has the suggested one, in the category of the '
      'post', () async {
    final asked = <Map<Symbol, dynamic>>[];
    whenMade((it) {
      asked.add(it.namedArguments);
      return made;
    });
    controller().change(draft().copyWith(title: '  '));
    await save();
    expect(asked.single[#title], 'Nuuk');
    expect(asked.single[#categoryId], 'trips');
  });

  test('a double tap makes one event', () async {
    var count = 0;
    final slow = Completer<PostEventMade?>();
    whenMade((_) {
      count++;
      return slow.future;
    });
    final both = [save(), save()];
    expect(draft().isSaving, isTrue);
    slow.complete(made);
    expect(await Future.wait(both), [made, made]);
    expect(count, 1);
  });

  test(
    'one that failed keeps what was chosen and can be saved again',
    () async {
      whenMade((_) => null);
      controller().toggle(library.photos.first);
      expect(await save(), isNull);
      expect(draft().hasFailed, isTrue);
      expect(draft().isSaving, isFalse);
      expect(draft().photos, hasLength(1));
      expect(await controller().finished(), isNull);

      whenMade((_) => throw StateError('locked'));
      expect(await save(), isNull);
      verify(
        () => logging.captureException(
          any<Object>(),
          domain: 'EVENTS',
          subDomain: 'savePostEvent',
          stackTrace: any<StackTrace>(named: 'stackTrace'),
        ),
      ).called(1);

      whenMade((_) => made);
      expect(await save(), made);
    },
  );

  test('a recording that still runs is saved first', () async {
    start(recordingFor: post.meta.id);
    whenMade((_) {
      expect(recorder.stopCalls, 1);
      return made;
    });
    expect(await save(), made);

    // One that is lost would be missing without a word.
    start(recordingFor: post.meta.id);
    recorder.stopResult = null;
    expect(await save(), isNull);
    expect(draft().hasFailed, isTrue);

    // One of another entry goes on.
    start(recordingFor: 'elsewhere');
    whenMade((_) => made);
    await save();
    expect(recorder.stopCalls, 0);
  });

  test('looks for photos two weeks before and after the post', () async {
    final it = await container.read(
      photosAroundPostProvider(nuukPostAt).future,
    );
    expect(library.asked.single, (
      from: DateTime(2019, 9, 5),
      to: DateTime(2019, 10, 4),
    ));
    expect(it!.photos, library.photos);
  });

  test('knows which photos were taken near the post', () async {
    final [paris, here, unknown, ...] = library.photos.skip(1).toList();
    library.places.addAll({
      paris.id: (latitude: 48.85, longitude: 2.35),
      here.id: (latitude: 64.2, longitude: -51.7),
    });
    final near = await container.read(
      photosNearPostProvider((
        at: nuukPostAt,
        place: nuuk(nuukPostAt),
        days: (from: DateTime(2019, 9, 17), to: DateTime(2019, 9, 21)),
      )).future,
    );
    expect(near, {here.id});
    expect(near, isNot(contains(unknown.id)));
  });

  test('names the town of a place, and none where there is none', () async {
    Future<String?> town(Geolocation place) =>
        container.read(townOfPostProvider(place).future);
    expect(await town(nuuk(nuukPostAt)), 'Nuuk');
    expect(
      await town(nuuk(nuukPostAt).copyWith(latitude: 0, longitude: 0)),
      isNull,
    );
  });

  test('the maker gives the event the agent of its category, and has notes '
      'written down', () async {
    final persistence = MockPersistenceLogic();
    final event = testRehearsalEvent.copyWith(
      data: const EventData(
        title: 'Nuuk',
        status: EventStatus.completed,
        stars: 0,
      ),
    );
    when(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        private: any(named: 'private'),
      ),
    ).thenAnswer((_) async => event);
    when(
      () => persistence.createLink(
        fromId: any(named: 'fromId'),
        toId: any(named: 'toId'),
      ),
    ).thenAnswer((_) async => true);
    final moves = MockEntryCategoryMove();
    when(
      () => moves.adoptInto(any(), subjectId: any(named: 'subjectId')),
    ).thenAnswer((_) async {});
    final agents = MockEventAgentService();
    final trigger = MockAutomaticPromptTrigger();
    when(
      () => trigger.triggerAutomaticPrompts(
        any(),
        linkedSubjectId: any(named: 'linkedSubjectId'),
      ),
    ).thenAnswer((_) async {});
    final wired = ProviderContainer(
      overrides: [
        persistenceLogicProvider.overrideWithValue(persistence),
        journalRepositoryProvider.overrideWithValue(MockJournalRepository()),
        entryCategoryMoveProvider.overrideWithValue(moves),
        eventAgentServiceProvider.overrideWithValue(agents),
        automaticPromptTriggerProvider.overrideWithValue(trigger),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    addTearDown(wired.dispose);
    final it = await wired
        .read(postEventMakerProvider)
        .make(
          post: post,
          title: 'Nuuk',
          notes: [testAudioEntry.copyWith(entryText: null)],
        );
    expect(it!.event, event);
    verify(
      () => trigger.triggerAutomaticPrompts(
        testAudioEntry.meta.id,
        linkedSubjectId: event.meta.id,
      ),
    ).called(1);
    // An event without a category has no agent to get.
    verifyZeroInteractions(agents);
  });
}
