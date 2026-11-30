import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_contract.dart';
import 'package:lotti/features/relationships/workflow/relationship_facts_renderer.dart';
import 'package:lotti/features/relationships/workflow/relationship_memory.dart';
import 'package:lotti/features/relationships/workflow/relationship_observation_memory.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/agent_test_device.dart';

void main() {
  const agentId = 'relationship_agent:person-1';

  setUpAll(registerAllFallbackValues);

  Metadata meta(String id, DateTime at, {bool? pinned}) => Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
    starred: pinned,
  );

  CheckInEntry checkIn(
    String id,
    DateTime at, {
    String? narrative,
    CheckInSentiment? sentiment,
    List<String> topics = const [],
    String? payAttentionTo,
    String? avoid,
  }) => CheckInEntry(
    meta: meta(id, at),
    data: CheckInData(
      relationshipId: 'person-1',
      interactionType: CheckInInteractionType.call,
      sentiment: sentiment,
      topics: topics,
      payAttentionTo: payAttentionTo,
      avoid: avoid,
    ),
    entryText: narrative == null ? null : EntryText(plainText: narrative),
  );

  JournalEntity note(String id, DateTime at, String text, {bool? pinned}) =>
      JournalEntity.journalEntry(
        meta: meta(id, at, pinned: pinned),
        entryText: EntryText(plainText: text),
      );

  JournalEntity voice(String id, DateTime at, [String? transcript]) =>
      JournalEntity.journalAudio(
        meta: meta(id, at),
        data: AudioData(
          dateFrom: at,
          dateTo: at.add(const Duration(minutes: 1)),
          audioFile: '$id.aac',
          audioDirectory: '/audio/',
          duration: const Duration(minutes: 1),
        ),
        entryText: transcript == null ? null : EntryText(plainText: transcript),
      );

  JournalEntity photo(String id, DateTime at, [String? text]) =>
      testImageEntry.copyWith(
        meta: meta(id, at),
        entryText: text == null ? null : EntryText(plainText: text),
      );

  JournalEntity meeting(String id, DateTime at) => JournalEntity.event(
    meta: meta(id, at),
    data: const EventData(
      title: 'Coffee',
      stars: 0,
      status: EventStatus.planned,
    ),
  );

  Map<String, Object?> content(InputEvent event) => event.inlineContent!;

  group('relationshipMemoryEvents', () {
    test('a check-in reads in full: how it went, what the user set on it, '
        'its text and the words of every entry in order', () {
      final march = DateTime(2026, 3, 14, 19);
      final events = relationshipMemoryEvents(
        checkIns: [
          checkIn(
            'ci-1',
            march,
            narrative: '  We talked about the move to the north ridge.  ',
            sentiment: CheckInSentiment.good,
            topics: const ['move', 'chicks'],
            payAttentionTo: 'her knee',
            avoid: 'the seal rocks',
          ),
        ],
        checkInEntries: {
          'ci-1': [
            voice('rec', march, 'She wants the elders to vote first.'),
            photo('pic', march, 'The wind gap on the ridge.'),
            note('cmt', march, 'Follow up on Thursday.'),
            // No words yet: nothing to recall.
            voice('silent', march),
          ],
        },
        timelineEntries: const [],
      );

      final event = events.single;
      expect(event.contentEntryId, 'ci-1');
      expect(event.position.at, march);
      expect(content(event)['entryType'], RelationshipMemoryEntryTypes.checkIn);
      expect(
        content(event)['text'],
        'call | sentiment(user-set)=good | topics=move, chicks\n'
        'payAttentionTo: her knee\n'
        'avoid: the seal rocks\n'
        'We talked about the move to the north ridge.\n'
        'recording: She wants the elders to vote first.\n'
        'photo: The wind gap on the ridge.\n'
        'comment: Follow up on Thursday.',
      );
    });

    test('a bare check-in is still one entry, by how it happened', () {
      final events = relationshipMemoryEvents(
        checkIns: [checkIn('ci-1', DateTime(2026, 3, 14))],
        checkInEntries: const {},
        timelineEntries: const [],
      );

      expect(content(events.single)['text'], 'call');
    });

    test('notes, voice notes and photos with words are entries of their own '
        'kind; wordless ones and meetings are left out', () {
      final at = DateTime(2026, 4, 2, 9);
      final events = relationshipMemoryEvents(
        checkIns: const [],
        checkInEntries: const {},
        timelineEntries: [
          note('n1', at, 'Allergic to krill.'),
          voice('v1', at, 'She sounded tired on the phone.'),
          photo('p1', at, 'At the ice shelf.'),
          voice('v0', at),
          photo('p0', at),
          note('n0', at, '   '),
          meeting('m1', at),
        ],
      );

      expect(
        {
          for (final event in events)
            event.contentEntryId: content(event)['entryType'],
        },
        {
          'n1': RelationshipMemoryEntryTypes.note,
          'v1': RelationshipMemoryEntryTypes.voiceNote,
          'p1': RelationshipMemoryEntryTypes.photo,
        },
      );
      expect(content(events.first)['text'], 'Allergic to krill.');
    });

    test("a photo's words are its image analysis, then its caption — on the "
        'timeline and inside a check-in, with or without a caption', () {
      final at = DateTime(2026, 4, 2, 9);
      final events = relationshipMemoryEvents(
        checkIns: [checkIn('ci-1', at)],
        checkInEntries: {
          'ci-1': [photo('in-ci', at)],
        },
        timelineEntries: [
          photo('bare', at),
          photo('captioned', at, 'Her new sled.'),
        ],
        imageDescriptions: const {
          'in-ci': 'A whiteboard with the moving plan.',
          'bare': ' Two penguins on an ice floe. ',
          'captioned': 'A red sled.',
        },
      );

      expect(
        {
          for (final event in events)
            event.contentEntryId: content(event)['text'],
        },
        {
          'ci-1': 'call\nphoto: A whiteboard with the moving plan.',
          'bare': 'Two penguins on an ice floe.',
          'captioned': 'A red sled. — Her new sled.',
        },
      );
    });
  });

  group('relationshipHasHistoryBeyondFacts', () {
    final day = DateTime(2026, 3);
    List<CheckInEntry> checkIns(int count) => [
      for (var n = 0; n < count; n++) checkIn('ci-$n', day),
    ];
    bool beyond({
      int checkInCount = 0,
      List<JournalEntity> timeline = const [],
    }) => relationshipHasHistoryBeyondFacts(
      checkIns: checkIns(checkInCount),
      timelineEntries: timeline,
    );

    test('months of older notes FACTS do not show are history too', () {
      expect(
        relationshipHasHistoryBeyondFacts(
          checkIns: const [],
          timelineEntries: const [],
          olderNotes: true,
        ),
        isTrue,
      );
    });

    test('nothing past what FACTS list is nothing to recall', () {
      expect(beyond(), isFalse);
      expect(
        beyond(
          checkInCount: relationshipCheckInLookback,
          timeline: [
            for (var n = 0; n < relationshipNoteLookback; n++)
              note('n$n', day, 'note'),
            for (var n = 0; n < relationshipNoteLookback; n++)
              note('pin$n', day, 'pinned', pinned: true),
            for (var n = 0; n < relationshipTimelineMediaLookback; n++)
              voice('v$n', day, 'said'),
            for (var n = 0; n < relationshipTimelineMediaLookback; n++)
              photo('p$n', day, 'seen'),
            meeting('m', day),
          ],
        ),
        isFalse,
      );
    });

    test('one check-in, note, pinned note, voice note or photo past its '
        'section is history beyond FACTS', () {
      expect(beyond(checkInCount: relationshipCheckInLookback + 1), isTrue);
      expect(
        beyond(
          timeline: [
            for (var n = 0; n <= relationshipNoteLookback; n++)
              note('n$n', day, 'note'),
          ],
        ),
        isTrue,
      );
      expect(
        beyond(
          timeline: [
            for (var n = 0; n <= relationshipNoteLookback; n++)
              note('pin$n', day, 'pinned', pinned: true),
          ],
        ),
        isTrue,
      );
      expect(
        beyond(
          timeline: [
            for (var n = 0; n <= relationshipTimelineMediaLookback; n++)
              voice('v$n', day, 'said'),
          ],
        ),
        isTrue,
      );
      expect(
        beyond(
          timeline: [
            for (var n = 0; n <= relationshipTimelineMediaLookback; n++)
              photo('p$n', day, 'seen'),
          ],
        ),
        isTrue,
      );
    });
  });

  test('the recall tool joins the fixed tools only when there is history '
      'beyond FACTS', () {
    List<String> names({required bool beyond}) => [
      for (final tool in relationshipAgentToolsFor(
        hasHistoryBeyondFacts: beyond,
      ))
        tool.name,
    ];
    final fixed = [for (final tool in relationshipAgentTools) tool.name];

    expect(names(beyond: false), fixed);
    expect(names(beyond: true), [...fixed, 'search_relationship_memory']);
    expect(relationshipMemorySearchTool.name, relationshipMemorySearchToolName);
  });

  group('relationshipMemoryRecall', () {
    late AgentTestDevice device;
    late MockRelationshipRepository repository;
    late MockDomainLogger logger;

    final old = checkIn(
      'ci-old',
      DateTime(2025, 11, 3, 18),
      narrative: 'She promised to visit the colony in spring.',
    );
    final recent = checkIn(
      'ci-new',
      DateTime(2026, 7, 9, 18),
      narrative: 'Short call, nothing new.',
    );

    setUp(() async {
      device = AgentTestDevice('host-a', background: false);
      repository = MockRelationshipRepository();
      logger = MockDomainLogger();
      when(() => repository.getAllEntriesForCheckIns(any())).thenAnswer(
        (_) async => {
          'ci-old': [
            voice('rec-old', old.meta.dateFrom, 'Spring, after the thaw.'),
            photo('pic-old', old.meta.dateFrom),
          ],
        },
      );
      when(() => repository.getImageDescriptions(any())).thenAnswer(
        (_) async => const {'pic-old': 'A map of the spring route.'},
      );
      await persistAgentObservations(
        device.sync,
        agentId: agentId,
        threadId: 'thread',
        runKey: 'run-0',
        now: DateTime(2026, 2),
        observations: const [
          ObservationRecord(text: 'Her name is Pip, not Pim.'),
        ],
      );
    });

    tearDown(() => device.db.close());

    test('reaches an old check-in with its entries, a note, and the '
        "agent's own observation; reads the entries once, for every "
        'check-in, and only when asked', () async {
      final recall = relationshipMemoryRecall(
        syncService: device.sync,
        repository: repository,
        agentId: agentId,
        logger: logger,
        checkIns: [old, recent],
        timelineEntries: [
          note('n1', DateTime(2026, 1, 5), 'Pip is allergic to krill.'),
          photo('pic-line', DateTime(2026, 1, 6)),
        ],
      );
      verifyNever(() => repository.getAllEntriesForCheckIns(any()));

      final spring = await recall({'query': 'spring'});
      expect(spring, contains('(checkIn) (id: ci-old)'));
      expect(spring, contains('She promised to visit the colony in spring.'));
      expect(spring, contains('recording: Spring, after the thaw.'));
      // A photo with no caption is found by its image analysis.
      expect(spring, contains('photo: A map of the spring route.'));
      expect(spring, isNot(contains('ci-new')));

      // A note and the agent's own observation in one search: three
      // recalls are all a wake gets.
      final byWord = await recall({'query': 'Pip'});
      expect(byWord, contains('(note) (id: n1)'));
      expect(byWord, contains('(observation)'));

      // By period: the autumn it happened, not the day it is asked.
      final autumn = await recall({'from': '2025-11-01', 'to': '2025-11-30'});
      expect(autumn, contains('Found 1 memory match(es) for from 2025-11-01'));
      expect(autumn, contains('ci-old'));

      final asked =
          verify(
                () => repository.getAllEntriesForCheckIns(captureAny()),
              ).captured.single
              as Set<String>;
      expect(asked, {'ci-old', 'ci-new'});
      // Descriptions are read once too, for the photos in check-ins and on
      // the timeline.
      expect(
        verify(
          () => repository.getImageDescriptions(captureAny()),
        ).captured.single,
        {'pic-old', 'pic-line'},
      );
    });
    test("finds a month digest of the agent's notes by its month, when the "
        'notes behind it are gone (ADR 0176)', () async {
      final id = relationshipObservationDigestKind.id(agentId, '2025-09');
      await device.sync.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: '$id:payload',
          agentId: agentId,
          createdAt: DateTime(2025, 10, 2),
          vectorClock: null,
          content: ObservationDigest(
            month: '2025-09',
            noteIds: const ['gone-1', 'gone-2'],
            text: 'She dislikes being called before nine.',
            writtenAt: DateTime(2025, 10, 2),
          ).toContent(),
        ),
      );
      await device.sync.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: id,
          agentId: agentId,
          threadId: id,
          kind: AgentMessageKind.action,
          createdAt: DateTime(2025, 10, 2),
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: relationshipObservationDigestToolName,
          ),
          contentEntryId: '$id:payload',
        ),
      );
      final recall = relationshipMemoryRecall(
        syncService: device.sync,
        repository: repository,
        agentId: agentId,
        logger: logger,
        checkIns: const [],
        timelineEntries: const [],
      );

      final september = await recall({
        'from': '2025-09-01',
        'to': '2025-09-30',
      });

      expect(september, contains('(observationDigest)'));
      expect(
        september,
        contains(
          'My notes of 2025-09, condensed (2 notes): She dislikes being '
          'called before nine.',
        ),
      );
    });
  });
}
