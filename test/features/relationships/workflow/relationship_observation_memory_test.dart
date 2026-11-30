import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/relationships/workflow/relationship_facts_renderer.dart';
import 'package:lotti/features/relationships/workflow/relationship_observation_memory.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/agent_test_device.dart';
import '../../agents/test_data/ai_config_factories.dart';

void main() {
  const agentId = 'relationship_agent:person-1';
  // Local times throughout: months are the user's calendar months.
  final now = DateTime(2026, 8, 27, 12);
  final provider = testInferenceProvider(apiKey: 'k-123');

  late AgentTestDevice device;
  late MockRelationshipRepository relationships;
  late MockCloudInferenceRepository inference;
  late List<String> prompts;
  late List<String?> systemMessages;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    device = AgentTestDevice('host-a', background: false);
    relationships = MockRelationshipRepository();
    inference = MockCloudInferenceRepository();
    prompts = [];
    systemMessages = [];
    when(() => relationships.getAllEntriesForCheckIns(any())).thenAnswer(
      (_) async => {
        'ci-july': [
          JournalEntity.journalEntry(
            meta: Metadata(
              id: 'comment',
              createdAt: DateTime(2026, 7, 9, 20),
              updatedAt: DateTime(2026, 7, 9, 20),
              dateFrom: DateTime(2026, 7, 9, 20),
              dateTo: DateTime(2026, 7, 9, 20),
            ),
            entryText: const EntryText(plainText: 'The interview is on 12th.'),
          ),
          testImageEntry.copyWith(
            meta: testImageEntry.meta.copyWith(id: 'pic'),
            entryText: null,
          ),
        ],
      },
    );
    when(() => relationships.getImageDescriptions(any())).thenAnswer(
      (_) async => const {'pic': 'A calendar with the 12th circled.'},
    );
    when(
      () => inference.generate(
        any(),
        model: any(named: 'model'),
        temperature: any(named: 'temperature'),
        baseUrl: any(named: 'baseUrl'),
        apiKey: any(named: 'apiKey'),
        systemMessage: any(named: 'systemMessage'),
        maxCompletionTokens: any(named: 'maxCompletionTokens'),
        provider: any(named: 'provider'),
        geminiThinkingMode: GeminiThinkingMode.minimal,
        reasoningEffort: ReasoningEffort.minimal,
        impactCollector: any(named: 'impactCollector'),
      ),
    ).thenAnswer((invocation) {
      prompts.add(invocation.positionalArguments.first as String);
      systemMessages.add(invocation.namedArguments[#systemMessage] as String?);
      return Stream.value(
        CreateChatCompletionStreamResponse(
          id: 'chunk',
          object: 'chat.completion.chunk',
          created: 0,
          choices: [
            ChatCompletionStreamResponseChoice(
              index: 0,
              delta: ChatCompletionStreamResponseDelta(
                content: 'Digest ${prompts.length}.',
              ),
            ),
          ],
        ),
      );
    });
  });

  tearDown(() => device.db.close());

  /// [count] notes, one a day from [first], each written on its own wake.
  Future<void> notes(DateTime first, int count, String label) async {
    for (var n = 0; n < count; n++) {
      await persistAgentObservations(
        device.sync,
        agentId: agentId,
        threadId: 'thread',
        runKey: '$label-$n',
        now: first.add(Duration(days: n)),
        observations: [ObservationRecord(text: 'Note $label $n.')],
      );
    }
  }

  CheckInEntry checkIn(String id, DateTime at, String text) => CheckInEntry(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: const CheckInData(
      relationshipId: 'person-1',
      interactionType: CheckInInteractionType.call,
    ),
    entryText: EntryText(plainText: text),
  );

  Future<RelationshipObservationMemory> memory({
    List<CheckInEntry> checkIns = const [],
  }) => withClock(
    Clock.fixed(now),
    () => relationshipObservationMemory(
      repository: device.sync.repository,
      syncService: device.sync,
      relationshipRepository: relationships,
      inference: inference,
      logger: MockDomainLogger(),
      agentId: agentId,
      personName: 'Pip',
      checkIns: checkIns,
      model: 'glm-5.2',
      provider: provider,
    ),
  );

  test('while every note is listed in FACTS nothing is digested: no call to '
      "the model, and the check-ins' entries are not read", () async {
    await notes(DateTime(2026, 7, 1, 21), relationshipObservationLookback, 'j');

    final result = await memory(
      checkIns: [checkIn('ci-july', DateTime(2026, 7, 9, 20), 'Call.')],
    );

    expect(result.recent, hasLength(relationshipObservationLookback));
    expect(result.recent.first.text, 'Note j 19.');
    expect(result.digests, isEmpty);
    expect(result.digestMonthsNotShown, isEmpty);
    expect(result.olderNotes, isFalse);
    expect(prompts, isEmpty);
    verifyNever(() => relationships.getAllEntriesForCheckIns(any()));
  });

  test(
    'the notes past the newest twenty are digested by month, under the '
    "relationship prompt, checked against that month's check-ins with the "
    'words of their entries, and stored for the retention sweep to find',
    () async {
      // June: five notes, all past the listed twenty. July and August: the
      // twenty FACTS list, and five of July's that they do not.
      await notes(DateTime(2026, 6, 1, 21), 5, 'june');
      await notes(DateTime(2026, 7, 1, 21), 15, 'july');
      await notes(DateTime(2026, 8, 1, 21), 10, 'aug');

      final result = await memory(
        checkIns: [
          checkIn('ci-july', DateTime(2026, 7, 9, 20), 'Video call with Pip.'),
          checkIn('ci-june', DateTime(2026, 6, 3, 20), 'Coffee at the floe.'),
        ],
      );

      expect(result.recent, hasLength(relationshipObservationLookback));
      expect(result.recent.last.text, 'Note july 5.');
      // Newest month first; August is listed whole, so it needs no digest.
      expect(result.digests, [
        (month: '2026-07', notes: 15, text: 'Digest 1.'),
        (month: '2026-06', notes: 5, text: 'Digest 2.'),
      ]);
      expect(result.digestMonthsNotShown, isEmpty);

      expect(systemMessages, [
        relationshipObservationDigestSystemMessage,
        relationshipObservationDigestSystemMessage,
      ]);
      final july = prompts.first;
      expect(july, startsWith("The user's relationship with: Pip\n"));
      expect(july, contains('2026-07-01: Note july 0.'));
      // The check-in as the recall reads it: how it happened, its text, and
      // the words of its entries — July's only.
      expect(july, contains('2026-07-09: call\nVideo call with Pip.'));
      expect(july, contains('comment: The interview is on 12th.'));
      // A photo reads as its image analysis, as in FACTS.
      expect(july, contains('photo: A calendar with the 12th circled.'));
      expect(result.olderNotes, isTrue);
      expect(july, isNot(contains('Coffee at the floe.')));
      expect(prompts.last, contains('2026-06-03: call\nCoffee at the floe.'));

      final stored = await readObservationDigests(
        device.sync.repository,
        agentId,
        relationshipObservationDigestKind,
      );
      expect(stored.keys, {'2026-07', '2026-06'});
      expect(stored['2026-06']!.noteIds, hasLength(5));
      final rows = await device.sync.repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        relationshipObservationDigestToolName,
      );
      expect(rows.map((row) => row.id), {
        'relationship_observation_digest:$agentId:2026-07',
        'relationship_observation_digest:$agentId:2026-06',
      });

      // The next wake reads them back and writes nothing: no note or check-in
      // is new.
      final again = await memory(
        checkIns: [
          checkIn('ci-july', DateTime(2026, 7, 9, 20), 'Video call with Pip.'),
          checkIn('ci-june', DateTime(2026, 6, 3, 20), 'Coffee at the floe.'),
        ],
      );
      expect(again.digests, result.digests);
      expect(prompts, hasLength(2));
    },
  );

  test(
    'when the older notes cannot be read the wake keeps the notes it '
    'lists, is still told there are more, and the failure is logged',
    () async {
      await notes(DateTime(2026, 7, 1, 21), 25, 'july');
      when(
        () => relationships.getAllEntriesForCheckIns(any()),
      ).thenThrow(StateError('journal locked'));
      final logger = MockDomainLogger();

      final result = await withClock(
        Clock.fixed(now),
        () => relationshipObservationMemory(
          repository: device.sync.repository,
          syncService: device.sync,
          relationshipRepository: relationships,
          inference: inference,
          logger: logger,
          agentId: agentId,
          personName: 'Pip',
          checkIns: const [],
          model: 'glm-5.2',
          provider: provider,
        ),
      );

      expect(result.recent, hasLength(relationshipObservationLookback));
      expect(result.digests, isEmpty);
      expect(result.olderNotes, isTrue);
      expect(prompts, isEmpty);
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          any(that: isA<StateError>()),
          subDomain: 'relationshipObservationMemory',
          message: 'older notes unavailable for this wake',
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test('a stored digest of notes since pruned still counts as older notes '
      'when the evidence cannot be read', () async {
    final id = relationshipObservationDigestKind.id(agentId, '2026-02');
    await device.sync.upsertEntity(
      AgentDomainEntity.agentMessagePayload(
        id: '$id:payload',
        agentId: agentId,
        createdAt: DateTime(2026, 3, 2),
        vectorClock: null,
        content: ObservationDigest(
          month: '2026-02',
          noteIds: const ['gone'],
          text: 'Pip prefers a call.',
          writtenAt: DateTime(2026, 3, 2),
        ).toContent(),
      ),
    );
    await device.sync.upsertEntity(
      AgentDomainEntity.agentMessage(
        id: id,
        agentId: agentId,
        threadId: id,
        kind: AgentMessageKind.action,
        createdAt: DateTime(2026, 3, 2),
        vectorClock: null,
        metadata: const AgentMessageMetadata(
          toolName: relationshipObservationDigestToolName,
        ),
        contentEntryId: '$id:payload',
      ),
    );
    when(
      () => relationships.getAllEntriesForCheckIns(any()),
    ).thenThrow(StateError('journal locked'));

    final result = await memory();

    expect(result.recent, isEmpty);
    expect(result.digests, isEmpty);
    expect(result.olderNotes, isTrue);
  });

  test('the prompt says whose words the evidence is and that a correction '
      'the user made stands over the check-in it corrects', () {
    expect(
      relationshipObservationDigestSystemMessage,
      allOf(
        contains('those lines are the check-ins the user recorded'),
        contains(
          'a note recording a correction the user made stands over the '
          'check-in it corrects',
        ),
        contains('is not yours to add'),
      ),
    );
  });
}
