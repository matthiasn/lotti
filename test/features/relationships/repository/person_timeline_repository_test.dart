import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../database/test_utils.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../test_data/transcript_corrections.dart';
import '../helpers/test_people.dart';

void main() {
  final at = DateTime(2026, 8, 14, 20);

  late JournalDb db;
  late MockJournalRepository journalRepository;
  late MockPersistenceLogic persistence;
  late PersonTimelineRepository repository;

  Metadata meta(String id, {bool private = false, bool? starred}) => Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
    categoryId: 'cat-1',
    private: private,
    starred: starred,
  );

  final person = testRelationship.copyWith(
    meta: meta('person', private: true),
  );

  Future<void> link(
    String from,
    String to, {
    bool relationship = true,
    DateTime? deletedAt,
  }) => db.upsertEntryLink(
    relationship
        ? EntryLink.relationship(
            id: '$from=>$to',
            fromId: from,
            toId: to,
            createdAt: at,
            updatedAt: at,
            vectorClock: null,
            deletedAt: deletedAt,
          )
        : EntryLink.basic(
            id: '$from->$to',
            fromId: from,
            toId: to,
            createdAt: at,
            updatedAt: at,
            vectorClock: null,
          ),
  );

  setUpAll(() {
    registerAllFallbackValues();
    db = JournalDb(inMemoryDatabase: true);
  });
  tearDownAll(() => db.close());

  setUp(() async {
    await clearAllTables(db);
    await initConfigFlags(db, inMemoryDatabase: true);
    journalRepository = MockJournalRepository();
    persistence = MockPersistenceLogic();
    repository = PersonTimelineRepository(
      journalDb: db,
      journalRepository: journalRepository,
      persistenceLogic: persistence,
    );
  });

  Future<void> showPrivate({required bool shown}) => db.upsertConfigFlag(
    ConfigFlag(
      name: privateFlag,
      description: 'Show private entries?',
      status: shown,
    ),
  );

  group('getTimelineEntries', () {
    setUp(() async {
      final entities = <JournalEntity>[
        JournalEntity.journalEntry(
          meta: meta('note'),
          entryText: const EntryText(plainText: 'Hates calls before 10.'),
        ),
        testAudioEntry.copyWith(meta: meta('voice-note')),
        testImageEntry.copyWith(meta: meta('photo')),
        testImageEntry.copyWith(meta: meta('avatar')),
        testImageEntry.copyWith(meta: meta('private-photo', private: true)),
        JournalEntity.journalEntry(meta: meta('unlinked-note')),
        JournalEntity.journalEntry(meta: meta('removed-note')),
        JournalEntity.event(
          meta: meta('meeting'),
          data: const EventData(
            title: 'Coffee',
            stars: 0,
            status: EventStatus.planned,
          ),
        ),
      ];
      for (final entity in entities) {
        await db.updateJournalEntity(entity);
      }
      for (final id in [
        'note',
        'voice-note',
        'photo',
        'private-photo',
        'meeting',
      ]) {
        await link('person', id);
      }
      // The avatar rides a BasicLink: a picture of the person, not something
      // put on their timeline.
      await link('person', 'avatar', relationship: false);
      await link('person', 'removed-note', deletedAt: at);
      // A link pointing *at* the person is not one of theirs to show.
      await link('unlinked-note', 'person');
    });

    test(
      'returns what RelationshipLinks from the person point at, of the '
      'timeline kinds only, hiding private entries while they are hidden',
      () async {
        await showPrivate(shown: false);

        final entries = await repository.getTimelineEntries('person');

        expect(entries.map((e) => e.id).toSet(), {
          'note',
          'voice-note',
          'photo',
          'meeting',
        });
      },
    );

    test('shows private entries once private entries are shown', () async {
      await showPrivate(shown: true);

      final entries = await repository.getTimelineEntries('person');

      expect(entries.map((e) => e.id), contains('private-photo'));
    });

    test(
      'leaves out check-ins and tasks, which have reads of their own',
      () async {
        await db.updateJournalEntity(
          testTask.copyWith(meta: meta('task')),
        );
        await link('person', 'task');

        final entries = await repository.getTimelineEntries('person');

        expect(entries.map((e) => e.id), isNot(contains('task')));
      },
    );
  });

  group('getRecordingSummaries', () {
    AiResponseEntry summary(
      String id, {
      required DateTime at,
      String? oneLiner = 'The line.',
      AiResponseType type = AiResponseType.audioSummary,
      DateTime? deletedAt,
    }) => JournalEntity.aiResponse(
      meta: meta(id).copyWith(dateFrom: at, deletedAt: deletedAt),
      data: AiResponseData(
        model: 'model',
        systemMessage: '',
        prompt: '',
        thoughts: '',
        response: 'A longer summary.',
        type: type,
        oneLiner: oneLiner,
      ),
    ) as AiResponseEntry;

    setUp(() async {
      final entities = <JournalEntity>[
        testAudioEntry.copyWith(meta: meta('take-1')),
        testAudioEntry.copyWith(meta: meta('take-2')),
        testAudioEntry.copyWith(meta: meta('take-3')),
        testAudioEntry.copyWith(meta: meta('take-4')),
        // Two summaries of one take: the newer leads, whatever order the
        // links were written in.
        summary('old-1', at: at, oneLiner: 'The old line.'),
        summary('new-1', at: at.add(const Duration(hours: 1))),
        // A summary written by a model that gave no one-liner.
        summary('bare-2', at: at, oneLiner: ' '),
        // An analysis is not a summary; a deleted summary is none.
        summary('analysis-3', at: at, type: AiResponseType.imageAnalysis),
        summary('gone-3', at: at, deletedAt: at),
      ];
      for (final entity in entities) {
        await db.updateJournalEntity(entity);
      }
      await link('take-1', 'old-1', relationship: false);
      await link('take-1', 'new-1', relationship: false);
      await link('take-2', 'bare-2', relationship: false);
      await link('take-3', 'analysis-3', relationship: false);
      await link('take-3', 'gone-3', relationship: false);
    });

    test('leads each recording with its newest summary line, and names the '
        'summaries read', () async {
      final summaries = await repository.getRecordingSummaries({
        'take-1',
        'take-2',
        'take-3',
        'take-4',
      });

      expect(summaries.oneLiners, {'take-1': 'The line.'});
      // The bare summary is still the one a later edit would land on.
      expect(summaries.summaryIds, {'new-1', 'bare-2'});
    });

    test('asks nothing for no recordings', () async {
      final summaries = await repository.getRecordingSummaries(const {});

      expect(summaries.oneLiners, isEmpty);
      expect(summaries.summaryIds, isEmpty);
    });
  });

  group('createNote', () {
    setUp(() {
      when(
        () => persistence.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          categoryId: any(named: 'categoryId'),
          private: any(named: 'private'),
          starred: any(named: 'starred'),
        ),
      ).thenAnswer(
        (call) async =>
            meta(
              'new-note',
              private: call.namedArguments[#private] as bool? ?? false,
              starred: call.namedArguments[#starred] as bool?,
            ).copyWith(
              categoryId: call.namedArguments[#categoryId] as String?,
            ),
      );
      when(
        () => persistence.createDbEntity(any()),
      ).thenAnswer((_) async => true);
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => true);
    });

    test("writes a trimmed note in the person's category and privacy and "
        'puts it on their timeline', () async {
      final note = await withClock(
        Clock.fixed(at),
        () => repository.createNote(
          person: person,
          text: '  Met at the ice summit.  ',
          pinned: true,
        ),
      );

      expect(note?.entryText?.plainText, 'Met at the ice summit.');
      expect(note?.meta.categoryId, 'cat-1');
      expect(note?.meta.private, isTrue);
      expect(note?.meta.starred, isTrue);
      verify(
        () => persistence.createLink(
          fromId: 'person',
          toId: 'new-note',
          linkType: EntryLinkType.relationship,
        ),
      ).called(1);
    });

    test('writes nothing for blank words', () async {
      expect(
        await repository.createNote(person: person, text: '   '),
        isNull,
      );
      verifyNever(() => persistence.createDbEntity(any()));
    });

    test('a note that could not be written is none', () async {
      when(
        () => persistence.createDbEntity(any()),
      ).thenAnswer((_) async => false);

      expect(
        await repository.createNote(person: person, text: 'Gift: a scarf'),
        isNull,
      );
      verifyNever(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
    });

    test('a link write that throws is a failed link: the note is removed '
        'again, so a retry cannot write a second copy', () async {
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenThrow(Exception('database locked'));
      when(
        () => persistence.updateMetadata(
          any(),
          deletedAt: any(named: 'deletedAt'),
        ),
      ).thenAnswer(
        (call) async => (call.positionalArguments.first as Metadata).copyWith(
          deletedAt: call.namedArguments[#deletedAt] as DateTime?,
        ),
      );
      when(
        () => persistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(
        await repository.createNote(person: person, text: 'Gift: a scarf'),
        isNull,
      );
      final removed =
          verify(
                () => persistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(removed.meta.deletedAt, isNotNull);
    });

    test('a note whose timeline link fails is removed again, so nothing '
        'about the person is left where their page cannot reach it', () async {
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => false);
      when(
        () => persistence.updateMetadata(
          any(),
          deletedAt: any(named: 'deletedAt'),
        ),
      ).thenAnswer(
        (call) async => (call.positionalArguments.first as Metadata).copyWith(
          deletedAt: call.namedArguments[#deletedAt] as DateTime?,
        ),
      );
      when(
        () => persistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(
        await repository.createNote(person: person, text: 'Gift: a scarf'),
        isNull,
      );
      final removed =
          verify(
                () => persistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(removed.id, 'new-note');
      expect(removed.meta.deletedAt, isNotNull);
    });
  });

  group('createMeeting', () {
    final start = DateTime(2026, 8, 16, 15);

    setUp(() {
      when(
        () => persistence.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          categoryId: any(named: 'categoryId'),
          private: any(named: 'private'),
        ),
      ).thenAnswer(
        (call) async =>
            meta(
              'new-meeting',
              private: call.namedArguments[#private] as bool? ?? false,
            ).copyWith(
              dateFrom: call.namedArguments[#dateFrom] as DateTime,
              dateTo: call.namedArguments[#dateTo] as DateTime,
              categoryId: call.namedArguments[#categoryId] as String?,
            ),
      );
      when(
        () => persistence.createDbEntity(any()),
      ).thenAnswer((_) async => true);
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => persistence.updateMetadata(
          any(),
          deletedAt: any(named: 'deletedAt'),
        ),
      ).thenAnswer(
        (call) async => (call.positionalArguments.first as Metadata).copyWith(
          deletedAt: call.namedArguments[#deletedAt] as DateTime?,
        ),
      );
      when(
        () => persistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);
    });

    test("writes a planned event over the slot, in the person's category "
        'and privacy, and puts it on their timeline', () async {
      final meeting = await repository.createMeeting(
        person: person,
        title: '  Coffee with Pip  ',
        start: start,
        duration: const Duration(minutes: 90),
      );

      expect(meeting?.data.title, 'Coffee with Pip');
      expect(meeting?.data.status, EventStatus.planned);
      expect(meeting?.meta.dateFrom, start);
      expect(meeting?.meta.dateTo, DateTime(2026, 8, 16, 16, 30));
      expect(meeting?.meta.categoryId, 'cat-1');
      expect(meeting?.meta.private, isTrue);
      final written =
          verify(
                () => persistence.createDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(written, isA<JournalEvent>());
      verify(
        () => persistence.createLink(
          fromId: 'person',
          toId: 'new-meeting',
          linkType: EntryLinkType.relationship,
        ),
      ).called(1);
    });

    test('writes nothing for a blank title or a slot of no length', () async {
      for (final (title, duration) in [
        ('   ', const Duration(hours: 1)),
        ('Coffee', Duration.zero),
        ('Coffee', const Duration(minutes: -5)),
      ]) {
        expect(
          await repository.createMeeting(
            person: person,
            title: title,
            start: start,
            duration: duration,
          ),
          isNull,
          reason: '$title / $duration',
        );
      }
      verifyNever(() => persistence.createDbEntity(any()));
    });

    test('a meeting that could not be written is none, and is never '
        'linked', () async {
      when(
        () => persistence.createDbEntity(any()),
      ).thenAnswer((_) async => null);

      expect(
        await repository.createMeeting(
          person: person,
          title: 'Coffee',
          start: start,
          duration: const Duration(hours: 1),
        ),
        isNull,
      );
      verifyNever(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
    });

    test('a meeting whose timeline link fails is removed again', () async {
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => false);

      expect(
        await repository.createMeeting(
          person: person,
          title: 'Coffee',
          start: start,
          duration: const Duration(hours: 1),
        ),
        isNull,
      );
      final removed =
          verify(
                () => persistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(removed, isA<JournalEvent>());
      expect(removed.id, 'new-meeting');
      expect(removed.meta.deletedAt, isNotNull);
    });
  });

  group('deleteNote', () {
    test('saves the note again, stamped deleted, and answers whether it was '
        'saved', () async {
      when(
        () => persistence.updateMetadata(
          any(),
          deletedAt: any(named: 'deletedAt'),
        ),
      ).thenAnswer(
        (call) async => (call.positionalArguments.first as Metadata).copyWith(
          deletedAt: call.namedArguments[#deletedAt] as DateTime?,
        ),
      );
      when(
        () => persistence.updateDbEntity(any()),
      ).thenAnswer((_) async => null);
      final note = JournalEntity.journalEntry(
        meta: meta('note-1'),
        entryText: const EntryText(plainText: 'Gift: a scarf'),
      ) as JournalEntry;

      final deleted = await withClock(
        Clock.fixed(at),
        () => repository.deleteNote(note),
      );

      expect(deleted, isFalse, reason: 'a save that answers nothing failed');
      final saved =
          verify(
                () => persistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(saved.id, 'note-1');
      expect(saved.meta.deletedAt, at);
    });
  });

  group('saveRecordingSummary', () {
    test("writes the line as the recording's audio summary, linked from "
        'it, and answers whether it was written', () async {
      when(
        () => persistence.createAiResponseEntry(
          data: any(named: 'data'),
          linkedId: any(named: 'linkedId'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((_) async => null);

      expect(
        await repository.saveRecordingSummary(
          audioId: 'audio-1',
          summary: 'Pip wants a crew send-off.',
          modelId: 'glm-5.2',
          categoryId: 'cat-1',
        ),
        isFalse,
      );
      final data =
          verify(
                () => persistence.createAiResponseEntry(
                  data: captureAny(named: 'data'),
                  linkedId: 'audio-1',
                  categoryId: 'cat-1',
                ),
              ).captured.single
              as AiResponseData;
      expect(data.type, AiResponseType.audioSummary);
      expect(data.oneLiner, 'Pip wants a crew send-off.');
      expect(data.response, 'Pip wants a crew send-off.');
      expect(data.model, 'glm-5.2');
    });
  });

  test('saveRecordingSummary refuses a recording whose words are still to be '
      'decided', () async {
    await db.updateJournalEntity(correctedRecording());

    expect(
      await repository.saveRecordingSummary(
        audioId: 'audio-1',
        summary: 'Uses Opus 4.5.',
        modelId: 'glm-5.2',
        categoryId: 'cat-1',
      ),
      isFalse,
    );
    verifyNever(
      () => persistence.createAiResponseEntry(
        data: any(named: 'data'),
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    );
  });

  group('getPeopleOn', () {
    RelationshipEntry personAt(
      String id,
      String title, {
      bool private = false,
    }) => makeTestPerson(id: id, title: title).copyWith(
      meta: meta(id, private: private),
    );

    test('answers the people whose live RelationshipLink runs to the entry, '
        'by name', () async {
      await db.updateJournalEntity(personAt('rocko', 'Rocko'));
      await db.updateJournalEntity(personAt('pip', 'pip penguin'));
      await db.updateJournalEntity(personAt('gone', 'Gone'));
      await db.updateJournalEntity(personAt('plain', 'Plain'));
      await link('rocko', 'event');
      await link('pip', 'event');
      await link('gone', 'event', deletedAt: at);
      await link('plain', 'event', relationship: false);
      // A person linked to something else is not on this event.
      await link('pip', 'other');

      final people = await repository.getPeopleOn('event');

      expect(people.map((p) => p.meta.id), ['pip', 'rocko']);
    });

    test(
      'a private person is left out while private entries are hidden',
      () async {
        await db.updateJournalEntity(
          personAt('secret', 'Secret', private: true),
        );
        await link('secret', 'event');

        await showPrivate(shown: false);
        expect(await repository.getPeopleOn('event'), isEmpty);

        await showPrivate(shown: true);
        expect(
          (await repository.getPeopleOn('event')).map((p) => p.meta.id),
          ['secret'],
        );
      },
    );

    test('answers nothing for an entry no one holds', () async {
      expect(await repository.getPeopleOn('event'), isEmpty);
    });

    test('a link to a deleted person does not bring them back', () async {
      await db.updateJournalEntity(
        personAt('gone', 'Gone').copyWith(
          meta: meta('gone').copyWith(deletedAt: at),
        ),
      );
      await link('gone', 'event');

      expect(await repository.getPeopleOn('event'), isEmpty);
    });
  });

  group('setPeopleOn', () {
    setUp(() {
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => journalRepository.updateLink(any()),
      ).thenAnswer((_) async => true);
    });

    test('links each person added and unlinks each one dropped, leaving '
        'the rest untouched', () async {
      await link('kept', 'event');
      await link('dropped', 'event');

      final saved = await repository.setPeopleOn(
        entryId: 'event',
        currentIds: {'kept', 'dropped'},
        personIds: {'kept', 'added'},
      );

      expect(saved, isTrue);
      verify(
        () => persistence.createLink(
          fromId: 'added',
          toId: 'event',
          linkType: EntryLinkType.relationship,
        ),
      ).called(1);
      verifyNever(
        () => persistence.createLink(
          fromId: 'kept',
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
      final tombstones = verify(
        () => journalRepository.updateLink(captureAny()),
      ).captured.cast<EntryLink>();
      expect(tombstones.map((l) => l.fromId).toSet(), {'dropped'});
    });

    test('an unchanged set writes nothing', () async {
      expect(
        await repository.setPeopleOn(
          entryId: 'event',
          currentIds: {'a'},
          personIds: {'a'},
        ),
        isTrue,
      );
      verifyNever(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
        ),
      );
      verifyNever(() => journalRepository.updateLink(any()));
    });

    test(
      'answers false when a write fails, and still makes the others',
      () async {
        when(
          () => persistence.createLink(
            fromId: 'refused',
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
          ),
        ).thenAnswer((_) async => false);

        final saved = await repository.setPeopleOn(
          entryId: 'event',
          currentIds: const {},
          personIds: {'refused', 'accepted'},
        );

        expect(saved, isFalse);
        verify(
          () => persistence.createLink(
            fromId: 'accepted',
            toId: 'event',
            linkType: EntryLinkType.relationship,
          ),
        ).called(1);
      },
    );
  });

  group('isOnTimeline', () {
    test('is true only while a live RelationshipLink runs from the person '
        'to the entry', () async {
      await link('person', 'on');
      await link('person', 'plain', relationship: false);
      await link('person', 'gone', deletedAt: at);

      expect(
        await repository.isOnTimeline(personId: 'person', entryId: 'on'),
        isTrue,
      );
      for (final id in ['plain', 'gone', 'never']) {
        expect(
          await repository.isOnTimeline(personId: 'person', entryId: id),
          isFalse,
          reason: id,
        );
      }
    });
  });

  group('personTimelineLinksChangedAt', () {
    Future<void> linkAt(String to, DateTime updatedAt, {DateTime? deletedAt}) =>
        db.upsertEntryLink(
          EntryLink.relationship(
            id: 'person=>$to',
            fromId: 'person',
            toId: to,
            createdAt: at,
            updatedAt: updatedAt,
            vectorClock: null,
            deletedAt: deletedAt,
          ),
        );

    test('is null for a person with no timeline links', () async {
      expect(await personTimelineLinksChangedAt(db, 'person'), isNull);
    });

    test("is the newest write to the person's own links, a tombstone "
        'included — taking an entry off is a change too', () async {
      final added = DateTime(2026, 8, 15, 9);
      final removed = DateTime(2026, 8, 16, 18);
      await linkAt('note', added);
      await linkAt('photo', removed, deletedAt: removed);
      // A link pointing at the person is not theirs, however new.
      await db.upsertEntryLink(
        EntryLink.relationship(
          id: 'other=>person',
          fromId: 'other',
          toId: 'person',
          createdAt: at,
          updatedAt: DateTime(2026, 9),
          vectorClock: null,
        ),
      );

      expect(await personTimelineLinksChangedAt(db, 'person'), removed);
    });
  });

  group('touch', () {
    test('saves the entry again so its updatedAt advances', () async {
      final photo = testImageEntry.copyWith(meta: meta('photo'));
      await db.updateJournalEntity(photo);
      final later = DateTime(2026, 8, 20, 8);
      when(() => persistence.updateMetadata(any())).thenAnswer(
        (call) async => (call.positionalArguments.first as Metadata).copyWith(
          updatedAt: later,
        ),
      );
      when(
        () => persistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(await repository.touch('photo'), isTrue);

      final saved =
          verify(
                () => persistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(saved.id, 'photo');
      expect(saved.meta.updatedAt, later);
    });

    test('touches nothing that is gone', () async {
      expect(await repository.touch('missing'), isFalse);
      verifyNever(() => persistence.updateDbEntity(any()));
    });
  });

  group('setPinned', () {
    test('stars or unstars the note and saves it', () async {
      // A note always has words: one emptied in its sheet is deleted there.
      final note = JournalEntity.journalEntry(
        meta: meta('note', starred: false),
        entryText: const EntryText(plainText: 'Loves krill.'),
      ) as JournalEntry;
      when(() => persistence.updateMetadata(any())).thenAnswer(
        (call) async => call.positionalArguments.first as Metadata,
      );
      when(
        () => persistence.updateDbEntity(any()),
      ).thenAnswer((_) async => true);

      expect(await repository.setPinned(note, pinned: true), isTrue);

      final saved =
          verify(
                () => persistence.updateDbEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(saved.meta.starred, isTrue);
      expect(saved.entryText?.plainText, 'Loves krill.');
    });
  });

  group('removeFromTimeline', () {
    test('tombstones the RelationshipLinks between the person and the entry '
        'in either direction, and no other link', () async {
      await link('person', 'note');
      await link('note', 'person');
      await link('person', 'note', relationship: false);
      when(
        () => journalRepository.updateLink(any()),
      ).thenAnswer((_) async => true);

      expect(
        await repository.removeFromTimeline(
          personId: 'person',
          entryId: 'note',
        ),
        isTrue,
      );

      final tombstones = verify(
        () => journalRepository.updateLink(captureAny()),
      ).captured.cast<EntryLink>();
      expect(tombstones.map((l) => l.id).toSet(), {
        'person=>note',
        'note=>person',
      });
      expect(tombstones.every((l) => l.deletedAt != null), isTrue);
      expect(tombstones.every((l) => l.hidden ?? false), isTrue);
    });

    test('answers false when the entry is not on the timeline', () async {
      expect(
        await repository.removeFromTimeline(personId: 'person', entryId: 'x'),
        isFalse,
      );
      verifyNever(() => journalRepository.updateLink(any()));
    });

    test('answers false when a tombstone is rejected', () async {
      await link('person', 'note');
      when(
        () => journalRepository.updateLink(any()),
      ).thenAnswer((_) async => false);

      expect(
        await repository.removeFromTimeline(
          personId: 'person',
          entryId: 'note',
        ),
        isFalse,
      );
    });
  });
}
