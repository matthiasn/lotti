import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/event_agent_context_builder.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../mocks/mocks.dart';
import '../../relationships/helpers/test_people.dart';
import '../test_utils.dart';

void main() {
  late MockAgentRepository agentRepository;
  late MockJournalRepository journalRepository;
  late List<({String message, Object? error})> loggedErrors;
  late EventAgentContextBuilder builder;

  final eventTime = DateTime(2026, 6, 20, 19, 30);

  Metadata meta(String id) => Metadata(
    id: id,
    createdAt: eventTime,
    updatedAt: eventTime,
    dateFrom: eventTime,
    dateTo: eventTime.add(const Duration(hours: 4)),
  );

  JournalEntity eventEntity({
    String title = "Maya's 30th",
    EventStatus status = EventStatus.completed,
    double stars = 4.5,
    String? note,
  }) {
    return JournalEntity.event(
      meta: meta('event-001'),
      data: EventData(title: title, stars: stars, status: status),
      entryText: note == null
          ? null
          : EntryText(plainText: note, markdown: note),
    );
  }

  JournalEntity image({
    String id = 'img-1',
    String? caption,
    DateTime? capturedAt,
    DateTime? gpsTimestamp,
  }) {
    return JournalEntity.journalImage(
      meta: meta(id),
      data: ImageData(
        capturedAt: capturedAt ?? eventTime,
        imageId: id,
        imageFile: '$id.jpg',
        imageDirectory: '/images/',
        gpsTimestamp: gpsTimestamp,
        geolocation: Geolocation(
          createdAt: eventTime,
          latitude: 52.520008,
          longitude: 13.404954,
          geohashString: 'u33dc0cpke7v',
        ),
      ),
      entryText: caption == null
          ? null
          : EntryText(plainText: caption, markdown: caption),
    );
  }

  JournalEntity audio({
    required String transcript,
    String id = 'aud-1',
    DateTime? recordedAt,
  }) {
    return JournalEntity.journalAudio(
      meta: meta(id),
      data: AudioData(
        dateFrom: recordedAt ?? eventTime,
        dateTo: recordedAt ?? eventTime,
        audioFile: '$id.m4a',
        audioDirectory: '/audio/',
        duration: const Duration(seconds: 30),
      ),
      entryText: EntryText(plainText: transcript, markdown: transcript),
    );
  }

  JournalEntity note({required String text, String id = 'note-1'}) {
    return JournalEntity.journalEntry(
      meta: meta(id),
      entryText: EntryText(plainText: text, markdown: text),
    );
  }

  Task taskEntity({
    String id = 'task-1',
    String title = 'Book the venue',
    TaskStatus? status,
  }) {
    return Task(
      meta: meta(id),
      data: TaskData(
        title: title,
        status:
            status ??
            TaskStatus.done(
              id: 's',
              createdAt: eventTime,
              utcOffset: 0,
            ),
        dateFrom: eventTime,
        dateTo: eventTime,
        statusHistory: const [],
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(<String>{});
  });

  setUp(() {
    agentRepository = MockAgentRepository();
    journalRepository = MockJournalRepository();
    loggedErrors = [];
    // No photo carries an analysis unless a test says so.
    when(
      () => journalRepository.getBulkLinkedEntities(any()),
    ).thenAnswer((_) async => {});
    // …and no one is linked to the event unless a test says so.
    when(
      () => journalRepository.getTypedLinksForTaskIds(
        any(),
        linkTypes: any(named: 'linkTypes'),
      ),
    ).thenAnswer((_) async => const []);
    builder = EventAgentContextBuilder(
      agentRepository: agentRepository,
      journalRepository: journalRepository,
      logError: (message, {error, stackTrace}) =>
          loggedErrors.add((message: message, error: error)),
    );
  });

  group('buildSystemPrompt', () {
    test('returns the event scaffold only when version is null', () {
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('You are an Event Agent'));
      expect(prompt, contains('## User Sovereignty'));
      expect(prompt, contains('Never comment on them'));
      // How it finds the people the event names and suggests them.
      expect(prompt, contains('## People'));
      expect(prompt, contains('call\n`list_people`'));
      expect(prompt, contains('call `suggest_person`'));
      // Everything it writes is in the event's language, which it sets from
      // the first voice memo and never changes once set.
      expect(prompt, contains('## Language'));
      expect(prompt, contains('call `set_event_language` first'));
      expect(
        prompt,
        contains("Never change a language that is set; that is the user's."),
      );
      // A note of what happened is proposed, never written on its own.
      expect(prompt, contains('## Notes'));
      expect(prompt, contains('propose one with `suggest_note`'));
      expect(prompt, isNot(contains('## Report Directive')));
      expect(prompt, isNot(contains('## Your Personality')));
    });

    test('asks for the episode, from the record alone', () {
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('## Episode'));
      expect(prompt, contains(episodeRules));
      expect(prompt, contains('Never guess or hint at a place from a photo'));
    });

    test('allows a duration only from a named day, trusted photo times and '
        'what the user says', () {
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('## Duration'));
      expect(prompt, contains('No voice memo names a day: suggest nothing.'));
      expect(prompt, contains('What the user says comes first'));
      expect(prompt, contains('never use a screenshot'));
      expect(prompt, contains('do not make a birthday last longer'));
    });

    test('defines the complete record by the tools that reach it, and when '
        'to stop', () {
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('`list_event_people`'));
      expect(prompt, contains('## Follow-ups'));
      expect(prompt, contains('`suggest_follow_up_task`'));
      expect(prompt, contains('## A complete record'));
      expect(prompt, contains('every photo is analysed or captioned'));
      expect(prompt, contains('do what is still open and stop'));
      // What it cannot do itself, it leaves to the user — and says nothing
      // up when there is nothing to say.
      expect(prompt, contains('never guess what it shows'));
      expect(prompt, contains('publish a short\nrecap that says so'));
    });

    test(
      'appends the legacy combined heading for a directives-only version',
      () {
        final prompt = builder.buildSystemPrompt(
          version: makeTestTemplateVersion(directives: 'Be warm and brief.'),
          soulVersion: null,
        );

        expect(prompt, contains('## Your Personality & Directives'));
        expect(prompt, contains('Be warm and brief.'));
      },
    );

    test('renders report + general directive sections', () {
      final prompt = builder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          reportDirective: 'Lead with the highlight.',
          generalDirective: 'Stay grounded in the photos.',
        ),
        soulVersion: null,
      );

      expect(prompt, contains('## Report Directive'));
      expect(prompt, contains('Lead with the highlight.'));
      expect(prompt, contains('## Your Personality & Directives'));
      expect(prompt, contains('Stay grounded in the photos.'));
    });
  });

  group('buildToolDefinitions', () {
    test('exposes the narrate, observe, people, language, note, '
        'follow-up and duration tools', () {
      final tools = builder.buildToolDefinitions();

      expect(tools, hasLength(9));
      final names = tools.map((t) => t.function.name).toSet();
      expect(names, {
        EventAgentToolNames.updateReport,
        EventAgentToolNames.recordObservations,
        EventAgentToolNames.listPeople,
        EventAgentToolNames.listEventPeople,
        EventAgentToolNames.setEventLanguage,
        EventAgentToolNames.suggestPerson,
        EventAgentToolNames.suggestFollowUpTask,
        EventAgentToolNames.suggestNote,
        EventAgentToolNames.suggestEventDuration,
      });
    });
  });

  group('buildUserMessage', () {
    test('renders event metadata, linked block, recap, observations, '
        'triggers — and never the rating', () {
      final report = makeTestReport(content: '# Earlier recap\nNice night.');
      final observation = makeTestRecalledObservation(
        'send the album to the group',
        at: DateTime(2026, 9, 1, 21),
      );

      final message = builder.buildUserMessage(
        eventEntity: eventEntity(note: 'My note about the night.'),
        lastReport: report,
        observations: [observation],
        linkedEntriesContext: '### Photos (3)\n- toast on the rooftop',
        triggerTokens: {'event-001', 'img-1'},
        tookPlace: true,
      );

      expect(message, contains("**Title**: Maya's 30th"));
      expect(message, contains('**Status**: ${EventStatus.completed.name}'));
      expect(message, contains('**Language**: not set'));
      expect(message, contains('### Event note'));
      expect(message, contains('My note about the night.'));
      expect(message, contains('### Photos (3)'));
      expect(message, contains('## Previous Recap'));
      expect(message, contains('Nice night.'));
      expect(
        message,
        contains('- [2026-09-01T21:00:00.000] send the album to the group'),
      );
      expect(message, contains('## Trigger Tokens'));
      // Rating/cover are deliberately never surfaced to the model.
      expect(message, isNot(contains('4.5')));
      expect(message.toLowerCase(), isNot(contains('star')));
      expect(message.toLowerCase(), isNot(contains('cover')));
    });

    test("names the event's language with its English name", () {
      final message = builder.buildUserMessage(
        eventEntity: JournalEntity.event(
          meta: meta('event-001'),
          data: const EventData(
            title: 'Gala',
            stars: 0,
            status: EventStatus.completed,
            languageCode: 'de',
          ),
        ),
        lastReport: null,
        observations: const [],
        linkedEntriesContext: '',
        triggerTokens: const {},
        tookPlace: true,
      );

      expect(message, contains('- **Language**: de (German)'));
    });

    test('says when the event has no duration yet', () {
      String when_(JournalEntity event) => builder.buildUserMessage(
        eventEntity: event,
        lastReport: null,
        observations: const [],
        linkedEntriesContext: '',
        triggerTokens: const {},
        tookPlace: true,
      );
      final event = eventEntity();

      expect(when_(event), isNot(contains('(no duration recorded)')));
      expect(
        when_(
          event.copyWith(
            meta: event.meta.copyWith(dateTo: event.meta.dateFrom),
          ),
        ),
        contains('(no duration recorded)'),
      );
    });

    test('eventLanguageLine keeps a code this build does not know', () {
      expect(EventAgentContextBuilder.eventLanguageLine('tlh'), 'tlh');
      expect(EventAgentContextBuilder.eventLanguageLine(' '), 'not set');
      expect(EventAgentContextBuilder.eventLanguageLine(null), 'not set');
    });

    test('ends with the episode when there is something to tell', () {
      String prompt({
        String? note,
        String linked = '',
        bool tookPlace = true,
      }) => builder.buildUserMessage(
        eventEntity: eventEntity(note: note),
        lastReport: null,
        observations: const [],
        linkedEntriesContext: linked,
        triggerTokens: const {'img-1'},
        tookPlace: tookPlace,
      );
      final asks = endsWith('Pass `episode` with this recap.\n');
      expect(prompt(note: 'A night.'), asks);
      expect(prompt(linked: '### Photos (1)'), asks);
      expect(prompt(), isNot(asks));
      expect(prompt(note: 'Bring boots.', tookPlace: false), isNot(asks));
    });

    test('omits empty sections', () {
      final message = builder.buildUserMessage(
        eventEntity: eventEntity(),
        lastReport: null,
        observations: const [],
        linkedEntriesContext: '',
        triggerTokens: const {},
        tookPlace: true,
      );

      expect(message, isNot(contains('## Linked Entries')));
      expect(message, isNot(contains('## Previous Recap')));
      expect(message, isNot(contains('## Recent Observations')));
      expect(message, isNot(contains('## Trigger Tokens')));
    });

    test('falls back to a bare entity line for a non-event entity', () {
      // Defensive: the slot should always point at an event, but if it ever
      // resolves to a different journal entity the builder must not blow up.
      final message = builder.buildUserMessage(
        eventEntity: note(text: 'not an event', id: 'note-x'),
        lastReport: null,
        observations: const [],
        linkedEntriesContext: '',
        triggerTokens: const {},
        tookPlace: true,
      );

      expect(message, contains('Event entity: note-x'));
      expect(message, isNot(contains('**Title**')));
    });
  });

  group('buildLinkedEntriesContext', () {
    test(
      'summarizes photos (with captions), notes, audio, and tasks',
      () async {
        when(
          () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
        ).thenAnswer(
          (_) async => [
            image(caption: 'toast on the rooftop'),
            image(id: 'img-2'), // no caption → only its time
            note(text: 'best night in months'),
            audio(transcript: 'we sang happy birthday twice'),
            taskEntity(),
          ],
        );

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context, contains('### Photos (2)'));
        expect(context, contains('] toast on the rooftop'));
        expect(context, contains('### Notes'));
        expect(context, contains('- best night in months'));
        expect(context, contains('### Voice memos'));
        expect(context, contains('] we sang happy birthday twice'));
        expect(context, contains('### Linked tasks'));
        expect(context, contains('- Book the venue (done)'));
      },
    );

    test('each photo carries whether its time is from GPS, and never '
        'where it was taken', () async {
      final taken = DateTime(2026, 6, 20, 18, 5);
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
      ).thenAnswer(
        (_) async => [
          // Has a location like the other, but no GPS time.
          image(id: 'saved', caption: 'saved from the chat'),
          image(
            id: 'camera',
            caption: 'the cake',
            capturedAt: DateTime(2026, 6, 23, 9),
            gpsTimestamp: taken.toUtc(),
          ),
        ],
      );

      final context = await builder.buildLinkedEntriesContext('event-001');

      // Oldest first, and the GPS time rather than the one it was saved at.
      expect(
        context,
        contains(
          '- [2026-06-20T18:05, isTimestampFromGps: true] the cake\n'
          '- [2026-06-20T19:30, isTimestampFromGps: false] '
          'saved from the chat\n',
        ),
      );
      for (final location in ['52.5', '13.4', 'u33dc', 'atitude', 'geo']) {
        expect(context, isNot(contains(location)));
      }
    });

    test('voice memos say when they were recorded, oldest first', () async {
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
      ).thenAnswer(
        (_) async => [
          audio(
            id: 'correction',
            transcript: 'actually, it started earlier',
            recordedAt: DateTime(2026, 6, 22, 8),
          ),
          audio(transcript: 'the party was on the 20th'),
        ],
      );

      expect(
        await builder.buildLinkedEntriesContext('event-001'),
        contains(
          '- [recorded 2026-06-20T19:30] the party was on the 20th\n'
          '- [recorded 2026-06-22T08:00] actually, it started earlier\n',
        ),
      );
    });

    group('photo analyses', () {
      AiResponseEntry analysis({
        required String id,
        String? oneLiner,
        String? tldr,
        AiResponseType type = AiResponseType.imageAnalysis,
        DateTime? at,
      }) {
        final response = TestAiResponseFactory.create(
          id: id,
          response: 'The full analysis text, never rendered in the digest.',
          type: type,
          dateFrom: at ?? eventTime,
        );
        return response.copyWith(
          data: response.data.copyWith(oneLiner: oneLiner, tldr: tldr),
        );
      }

      void linkPhotos(List<JournalEntity> photos) => when(
        () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
      ).thenAnswer((_) async => photos);

      test("renders what each photo's analysis saw beside its caption", () async {
        linkPhotos([
          image(caption: 'toast on the rooftop'),
          image(id: 'img-2'),
          image(id: 'img-3'),
        ]);
        when(
          () => journalRepository.getBulkLinkedEntities({
            'img-1',
            'img-2',
            'img-3',
          }),
        ).thenAnswer(
          (_) async => {
            'img-1': [
              analysis(id: 'a-1', oneLiner: 'Four friends raising glasses'),
            ],
            'img-2': [
              analysis(id: 'a-2', oneLiner: 'A cake with thirty candles'),
            ],
          },
        );

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context, contains('### Photos (3)'));
        expect(
          context,
          contains(
            '] toast on the rooftop (photo shows: Four friends raising glasses)',
          ),
        );
        expect(context, contains('] Photo shows: A cake with thirty candles'));
        // The full analysis is the photo's own record; the digest stays short.
        expect(context, isNot(contains('never rendered in the digest')));
        // img-3 has neither caption nor analysis: only its time is listed —
        // and it is named as waiting for its analysis, which the card offers.
        expect(
          context,
          contains('- [2026-06-20T19:30, isTimestampFromGps: false]\n'),
        );
        expect(
          context,
          contains(
            'Not analysed yet: 1 of 3 — the event card offers the user to '
            'run it. Never guess what they show.',
          ),
        );
        expect(loggedErrors, isEmpty);
      });

      test('an analysis without a summary still counts as analysed', () async {
        linkPhotos([image(caption: 'the cake')]);
        when(
          () => journalRepository.getBulkLinkedEntities({'img-1'}),
        ).thenAnswer(
          (_) async => {
            'img-1': [analysis(id: 'a-1')],
          },
        );

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context, contains('] the cake\n'));
        expect(context, isNot(contains('Not analysed yet')));
      });

      test('uses the newest image analysis, and its TLDR when it has no '
          'one-liner', () async {
        linkPhotos([image()]);
        when(
          () => journalRepository.getBulkLinkedEntities({'img-1'}),
        ).thenAnswer(
          (_) async => {
            'img-1': [
              analysis(
                id: 'old',
                oneLiner: 'An earlier reading',
                at: eventTime,
              ),
              analysis(
                id: 'new',
                tldr: 'Guests dancing under string lights.',
                at: eventTime.add(const Duration(hours: 1)),
              ),
            ],
          },
        );

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(
          context,
          contains('] Photo shows: Guests dancing under string lights.'),
        );
        expect(context, isNot(contains('An earlier reading')));
      });

      test('ignores responses that are not image analyses', () async {
        linkPhotos([image(caption: 'the cake')]);
        when(
          () => journalRepository.getBulkLinkedEntities({'img-1'}),
        ).thenAnswer(
          (_) async => {
            'img-1': [
              analysis(
                id: 'prompt',
                oneLiner: 'A generated prompt',
                type: AiResponseType.promptGeneration,
              ),
            ],
          },
        );

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context, contains('] the cake\n'));
        expect(context, isNot(contains('A generated prompt')));
      });

      test('an analysis lookup failure keeps the captions and logs', () async {
        linkPhotos([
          image(caption: 'toast on the rooftop'),
          note(text: 'kept'),
        ]);
        when(
          () => journalRepository.getBulkLinkedEntities(any()),
        ).thenThrow(Exception('db down'));

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context, contains('### Photos (1)'));
        expect(context, contains('] toast on the rooftop'));
        expect(context, contains('- kept'));
        // Unknown, so not claimed missing.
        expect(context, isNot(contains('Not analysed yet')));
        expect(loggedErrors.single.message, contains('image analyses'));
      });

      test('reads no analyses when no photo is linked', () async {
        when(
          () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
        ).thenAnswer((_) async => [note(text: 'just words')]);

        await builder.buildLinkedEntriesContext('event-001');

        verifyNever(() => journalRepository.getBulkLinkedEntities(any()));
      });
    });

    group('people', () {
      JournalEntity person(String id, String title, {String? nickname}) =>
          makeTestPerson(id: id, title: title, nickname: nickname);

      EntryLink relationshipLink(
        String personId, {
        String toId = 'event-001',
        bool hidden = false,
        DateTime? deletedAt,
      }) => EntryLink.relationship(
        id: 'link-$personId',
        fromId: personId,
        toId: toId,
        createdAt: eventTime,
        updatedAt: eventTime,
        vectorClock: null,
        hidden: hidden,
        deletedAt: deletedAt,
      );

      void linkPeople(List<EntryLink> links) => when(
        () => journalRepository.getTypedLinksForTaskIds(
          {'event-001'},
          linkTypes: {'RelationshipLink'},
        ),
      ).thenAnswer((_) async => links);

      test('lists who was there first, by name, with a differing '
          'nickname', () async {
        when(
          () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
        ).thenAnswer((_) async => [note(text: 'best night in months')]);
        linkPeople([
          relationshipLink('p-rocko'),
          relationshipLink('p-pip'),
          relationshipLink('p-gone', deletedAt: eventTime),
          relationshipLink('p-hidden', hidden: true),
          // A link from the event to someone else is not this event's people.
          relationshipLink('p-other', toId: 'other-event'),
        ]);
        when(
          () => journalRepository.getJournalEntitiesByIds({'p-rocko', 'p-pip'}),
        ).thenAnswer(
          (_) async => [
            person('p-rocko', 'Rocko', nickname: 'Rocko'),
            person('p-pip', 'Pip Penguin', nickname: 'Pip'),
          ],
        );

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(
          context,
          startsWith('### People\n- Pip Penguin (Pip)\n- Rocko\n'),
        );
        expect(context, contains('### Notes'));
        expect(loggedErrors, isEmpty);
      });

      test('people alone are worth a context block', () async {
        when(
          () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
        ).thenAnswer((_) async => []);
        linkPeople([relationshipLink('p-pip')]);
        when(
          () => journalRepository.getJournalEntitiesByIds({'p-pip'}),
        ).thenAnswer((_) async => [person('p-pip', 'Pip Penguin')]);

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context.trim(), '### People\n- Pip Penguin');
      });

      test('a failed people lookup keeps the rest and logs', () async {
        when(
          () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
        ).thenAnswer((_) async => [note(text: 'kept')]);
        when(
          () => journalRepository.getTypedLinksForTaskIds(
            any(),
            linkTypes: any(named: 'linkTypes'),
          ),
        ).thenThrow(Exception('db down'));

        final context = await builder.buildLinkedEntriesContext('event-001');

        expect(context, isNot(contains('### People')));
        expect(context, contains('- kept'));
        expect(loggedErrors.single.message, contains('people'));
      });
    });

    test('labels a linked task by its status (rejected)', () async {
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
      ).thenAnswer(
        (_) async => [
          taskEntity(
            title: 'Cancel the caterer',
            status: TaskStatus.rejected(
              id: 's',
              createdAt: eventTime,
              utcOffset: 0,
            ),
          ),
        ],
      );

      final context = await builder.buildLinkedEntriesContext('event-001');

      expect(context, contains('- Cancel the caterer (rejected)'));
    });

    test('excludes soft-deleted linked entries', () async {
      final deletedNote = JournalEntity.journalEntry(
        meta: meta('note-del').copyWith(deletedAt: eventTime),
        entryText: const EntryText(plainText: 'gone', markdown: 'gone'),
      );
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
      ).thenAnswer((_) async => [deletedNote, note(text: 'kept')]);

      final context = await builder.buildLinkedEntriesContext('event-001');

      expect(context, contains('- kept'));
      expect(context, isNot(contains('gone')));
    });

    test('returns empty string and logs on repository failure', () async {
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'event-001'),
      ).thenThrow(Exception('db down'));

      final context = await builder.buildLinkedEntriesContext('event-001');

      expect(context, isEmpty);
      expect(loggedErrors, hasLength(1));
    });
  });
}
