import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/service/moment_maker.dart';
import 'package:lotti/features/events/state/moment_controller.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../relationships/helpers/test_people.dart';
import '../moment_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final messages = AppLocalizationsEn();
  late MockMomentMaker maker;
  late MockAppleMoments moments;
  late MockJournalRepository journal;
  late MockLoggingService logging;
  late List<(EntryText, DateTime)> answers;
  late JournalEntity? answered;
  late ProviderContainer container;

  setUp(() {
    maker = MockMomentMaker();
    moments = MockAppleMoments();
    journal = MockJournalRepository();
    logging = MockLoggingService();
    answers = [];
    answered = testTextEntry;
    when(() => moments.discard(any())).thenAnswer((_) async {});
    when(journal.getRelationships).thenAnswer(
      (_) async => [
        makeTestPerson(id: 'pebble', title: 'Pebble'),
        makeTestPerson(id: 'pip', title: 'Pip Frostbeak', nickname: 'Pip'),
        makeTestPerson(id: 'skua', title: 'Dr. Skua Brightwing'),
      ],
    );
    container = ProviderContainer(
      overrides: [
        momentMakerProvider.overrideWithValue(maker),
        appleMomentsProvider.overrideWithValue(moments),
        journalRepositoryProvider.overrideWithValue(journal),
        loggingServiceProvider.overrideWithValue(logging),
        momentAnswerWriterProvider.overrideWithValue((
          text, {
          required started,
        }) async {
          answers.add((text, started));
          return answered;
        }),
      ],
    );
    addTearDown(container.dispose);
  });

  MomentController controller() =>
      container.read(momentControllerProvider.notifier);
  MomentDraft? draft() => container.read(momentControllerProvider);

  /// What the maker is asked for, answered by [reply].
  List<Map<Symbol, dynamic>> stubMaker(
    FutureOr<MomentMade?> Function() reply,
  ) {
    final asked = <Map<Symbol, dynamic>>[];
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
      return reply();
    });
    return asked;
  }

  test('starts with all there is, but nobody chosen', () async {
    await controller().start(launchPadMoment, messages, categoryId: 'trips');
    final it = draft()!;
    expect(it.title, 'Evening at the launch pad');
    expect(it.categoryId, 'trips');
    expect(it.hasPlace, isTrue);
    // By name or nickname, in any case; the others are a line of the note.
    expect(it.known.map((it) => it.meta.id), ['pip', 'skua']);
    expect(it.personIds, isEmpty);
    expect(it.notes, 'With: Oona\n8,214 steps');
    // In the order they were taken.
    expect(it.photos.map((it) => it.path), [
      '/nowhere/early.jpg',
      '/nowhere/late.jpg',
    ]);
    expect(it.canSave, isTrue);
    expect(it.isQuestion, isFalse);
  });

  test('the same person is known once', () async {
    await controller().start(
      const AppleMoment(title: '', people: ['Pip', 'Pip Frostbeak']),
      messages,
    );
    expect(draft()!.known, hasLength(1));
  });

  test('without a date it is at that of its photos, or now', () {
    final [early, late] = [
      DateTime(2026, 7, 16, 19),
      DateTime(2026, 7, 16, 20),
    ];
    MomentDraft of(AppleMoment moment) => MomentDraft(moment: moment);
    expect(
      of(AppleMoment(title: '', photos: launchPadMoment.photos)).span,
      (from: early, to: late),
    );
    withClock(Clock.fixed(early), () {
      expect(of(questionMoment).span, (from: early, to: early));
    });
    // An end before the start is none.
    expect(
      of(AppleMoment(title: '', from: late, to: early)).span,
      (from: late, to: late),
    );
  });

  test('saves the event as it was left', () async {
    final asked = stubMaker(
      () => (event: testRehearsalEvent, missingPhotos: 1, missingPeople: 0),
    );
    await controller().start(launchPadMoment, messages, categoryId: 'trips');
    controller().change(
      draft()!.copyWith(
        title: ' Launch night ',
        notes: ' We waved. ',
        photos: [launchPadMoment.photos.first],
        personIds: {'pip'},
        category: (id: null),
      ),
    );
    final saved = await controller().save(messages);
    expect(saved, (
      route: '/events/${testRehearsalEvent.meta.id}',
      missingPhotos: 1,
      missingPeople: 0,
    ));
    final event = asked.single;
    expect(event[#title], 'Launch night');
    expect(event[#notes], 'Place: Ice pad 4\nWe waved.');
    expect(event[#span], (
      from: launchPadMoment.from,
      to: launchPadMoment.to,
    ));
    expect(event[#categoryId], isNull);
    expect(event[#coordinates], launchPadMoment.coordinates);
    expect(event[#personIds], {'pip'});
    expect(event[#photos], [launchPadMoment.photos.first]);
    // The draft is gone, and with it the copies of all its photos.
    expect(draft(), isNull);
    verify(() => moments.discard(launchPadMoment)).called(1);
    expect(await controller().finished(), saved);
    expect(await controller().finished(), isNull);
  });

  test('keeps nothing of a place that was taken out, and the name of the '
      'moment for a cleared one', () async {
    final asked = stubMaker(
      () => (event: testRehearsalEvent, missingPhotos: 0, missingPeople: 0),
    );
    await controller().start(launchPadMoment, messages);
    controller().change(
      draft()!.copyWith(title: ' ', notes: '', hasPlace: false),
    );
    await controller().save(messages);
    expect(asked.single[#title], 'Evening at the launch pad');
    expect(asked.single[#notes], isEmpty);
    expect(asked.single[#coordinates], isNull);
  });

  test('a double tap saves once, and says which photo is on', () async {
    final done = Completer<MomentMade?>();
    final asked = stubMaker(() => done.future);
    await controller().start(launchPadMoment, messages);
    final saves = [controller().save(messages), controller().save(messages)];
    expect(draft()!.isSaving, isTrue);
    expect(draft()!.canSave, isFalse);
    (asked.single[#onPhoto] as void Function(int))(2);
    expect(draft()!.savingPhoto, 2);
    done.complete((
      event: testRehearsalEvent,
      missingPhotos: 0,
      missingPeople: 0,
    ));
    expect((await saves.first)!.route, (await saves.last)!.route);
    expect(asked, hasLength(1));
  });

  test('one that could not be saved is kept to try again', () async {
    var tries = 0;
    stubMaker(
      () => switch (++tries) {
        1 => null,
        2 => throw StateError('disk full'),
        _ => (event: testRehearsalEvent, missingPhotos: 0, missingPeople: 0),
      },
    );
    await controller().start(launchPadMoment, messages);
    for (var i = 0; i < 2; i++) {
      expect(await controller().save(messages), isNull);
      expect(draft()!.hasFailed, isTrue);
      expect(draft()!.canSave, isTrue);
    }
    verify(
      () => logging.captureException(
        any<Object>(),
        domain: 'EVENTS',
        subDomain: 'moment.save',
        stackTrace: any<StackTrace>(named: 'stackTrace'),
      ),
    ).called(1);
    verifyNever(() => moments.discard(any()));
    expect(await controller().save(messages), isNotNull);
  });

  test('another moment takes the place of a draft, whose photos go; one '
      'being saved is waited for', () async {
    final done = Completer<MomentMade?>();
    stubMaker(() => done.future);
    await controller().start(launchPadMoment, messages);
    unawaited(controller().save(messages));
    final next = controller().start(questionMoment, messages);
    await pumpEventQueue();
    verifyNever(() => moments.discard(any()));
    done.complete((
      event: testRehearsalEvent,
      missingPhotos: 0,
      missingPeople: 0,
    ));
    await next;
    verify(() => moments.discard(launchPadMoment)).called(1);
    expect(draft()!.moment, questionMoment);

    await controller().start(launchPadMoment, messages);
    verify(() => moments.discard(questionMoment)).called(1);
  });

  test('of two started at once the later one stays, and the photos of the '
      'other go', () async {
    final people = Completer<List<RelationshipEntry>>();
    when(journal.getRelationships).thenAnswer((_) => people.future);
    final first = controller().start(launchPadMoment, messages);
    expect(await controller().start(questionMoment, messages), isTrue);
    people.complete([]);
    expect(await first, isFalse);
    expect(draft()!.moment, questionMoment);
    verify(() => moments.discard(launchPadMoment)).called(1);
    verifyNever(() => moments.discard(questionMoment));
  });

  test('one overtaken while it clears the photos before is not the draft '
      'either', () async {
    await controller().start(launchPadMoment, messages);
    final cleared = Completer<void>();
    when(
      () => moments.discard(launchPadMoment),
    ).thenAnswer((_) => cleared.future);
    const second = AppleMoment(title: 'Fish market');
    final overtaken = controller().start(second, messages);
    await pumpEventQueue();
    expect(await controller().start(questionMoment, messages), isTrue);
    cleared.complete();
    expect(await overtaken, isFalse);
    expect(draft()!.moment, questionMoment);
  });

  test('waits for a save that starts while the people are read', () async {
    final done = Completer<MomentMade?>();
    stubMaker(() => done.future);
    await controller().start(launchPadMoment, messages);
    final people = Completer<List<RelationshipEntry>>();
    when(journal.getRelationships).thenAnswer((_) => people.future);
    const second = AppleMoment(title: 'Fish market', people: ['Pip']);
    final started = controller().start(second, messages);
    final saved = controller().save(messages);
    people.complete([]);
    await pumpEventQueue();
    // The photos of the first are still needed.
    verifyNever(() => moments.discard(launchPadMoment));
    done.complete((
      event: testRehearsalEvent,
      missingPhotos: 0,
      missingPeople: 0,
    ));
    await saved;
    expect(await started, isTrue);
    expect(draft()!.moment, second);
  });

  test('when the people cannot be read, the contacts are in the '
      'note', () async {
    when(journal.getRelationships).thenThrow(StateError('closed'));
    expect(await controller().start(launchPadMoment, messages), isTrue);
    expect(draft()!.known, isEmpty);
    expect(
      draft()!.notes,
      startsWith('With: Pip, dr. skua brightwing, Oona\n'),
    );
    verify(
      () => logging.captureException(
        any<Object>(),
        domain: 'EVENTS',
        subDomain: 'moment.people',
        stackTrace: any<StackTrace>(named: 'stackTrace', that: isNotNull),
      ),
    ).called(1);
  });

  test('what is changed while it is being saved, or after, is not taken '
      'over', () async {
    final done = Completer<MomentMade?>();
    stubMaker(() => done.future);
    await controller().start(launchPadMoment, messages);
    final stale = draft()!;
    final saved = controller().save(messages);
    controller().change(stale.copyWith(title: 'Late'));
    expect(draft()!.isSaving, isTrue);
    expect(draft()!.title, launchPadMoment.title);
    done.complete((
      event: testRehearsalEvent,
      missingPhotos: 0,
      missingPeople: 0,
    ));
    await saved;
    controller().change(stale);
    expect(draft(), isNull);
  });

  test('a question is saved with its answer, once there is one', () async {
    await controller().start(questionMoment, messages);
    expect(draft()!.isQuestion, isTrue);
    expect(draft()!.canSave, isFalse);
    controller().change(draft()!.copyWith(notes: ' Pebble cooked. '));
    expect(draft()!.canSave, isTrue);
    final now = DateTime(2026, 7, 17, 8);
    answered = null;
    await withClock(Clock.fixed(now), () => controller().save(messages));
    expect(draft()!.hasFailed, isTrue);

    answered = testTextEntry;
    final saved = await withClock(
      Clock.fixed(now),
      () => controller().save(messages),
    );
    expect(saved!.route, '/journal/${testTextEntry.meta.id}');
    expect(answers.last, (
      const EntryText(
        plainText: 'What made this week easier?\n\nPebble cooked.',
      ),
      now,
    ));
    // Nobody is looked up for it.
    verifyNever(journal.getRelationships);
  });

  test('as wired, a photo that is gone is missed, not fatal', () async {
    final persistence = MockPersistenceLogic();
    when(
      () => persistence.createEventEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        geolocation: any(named: 'geolocation'),
      ),
    ).thenAnswer((_) async => testRehearsalEvent);
    final container = ProviderContainer(
      overrides: [
        persistenceLogicProvider.overrideWithValue(persistence),
        personTimelineRepositoryProvider.overrideWithValue(
          MockPersonTimelineRepository(),
        ),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        videoImporterProvider.overrideWithValue(MockVideoImporter()),
        journalRepositoryProvider.overrideWithValue(journal),
      ],
    );
    addTearDown(container.dispose);
    final made = await container
        .read(momentMakerProvider)
        .make(
          title: 'Launch',
          notes: '',
          span: (from: DateTime(2026), to: DateTime(2026)),
          photos: [launchPadMoment.photos.first],
        );
    expect(made!.missingPhotos, 1);
    expect(
      container.read(momentAnswerWriterProvider),
      JournalRepository.createTextEntry,
    );
  });
}
