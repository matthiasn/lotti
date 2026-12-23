import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../ai_consumption/test_utils.dart';

/// One model response filling every slot. Held as a constant so the JSON stays
/// on one logical line — split across adjacent string literals it trips the
/// whitespace lints, and escaping it inline hurts readability more than it
/// helps.
const _fullSlotResponse =
    '{"whatHappened":"Skipped the lunch walk because calls ran over.","committedTo":"take the long route home","blockers":"back-to-back calls","mood":"a bit flat","asks":null}';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockCloudInferenceRepository inference;
  late MockAgentRepository repository;
  late MockAgentSyncService sync;
  late MockDomainLogger logger;
  late List<String> prompts;
  late List<String?> systemMessages;
  late List<String> scripted;
  late List<AgentDomainEntity> written;

  final provider = testInferenceProvider(apiKey: 'k-123');
  final recordedAt = DateTime.utc(2026, 8, 18, 14, 20);

  Stream<ChatStreamEvent> streamOf(String body) => Stream.fromIterable([
    ChatStreamEvent(
      id: 'chunk',
      object: 'chat.completion.chunk',
      created: 0,
      choices: [
        ChatStreamChoice(
          index: 0,
          delta: ChatDelta(content: body),
        ),
      ],
    ),
    // A usage chunk, so the token accounting the pills read is exercised
    // rather than assumed.
    const ChatStreamEvent(
      id: 'usage',
      object: 'chat.completion.chunk',
      created: 0,
      choices: [],
      usage: Usage(
        promptTokens: 120,
        completionTokens: 40,
        totalTokens: 160,
        promptTokensDetails: PromptTokensDetails(cachedTokens: 20),
        completionTokensDetails: CompletionTokensDetails(
          reasoningTokens: 8,
        ),
      ),
    ),
  ]);

  late List<(String, String)> bestMoments;

  setUp(() {
    inference = MockCloudInferenceRepository();
    repository = MockAgentRepository();
    sync = MockAgentSyncService();
    logger = MockDomainLogger();
    prompts = [];
    systemMessages = [];
    scripted = [];
    written = [];
    bestMoments = [];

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
      systemMessages.add(
        invocation.namedArguments[#systemMessage] as String?,
      );
      return streamOf(scripted.removeAt(0));
    });

    when(() => sync.upsertEntity(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
  });

  GoalCheckInCompactor compactor() => GoalCheckInCompactor(
    inferenceRepository: inference,
    repository: repository,
    syncService: sync,
    keepBestMoment: (entryId, quote) async {
      bestMoments.add((entryId, quote));
      return true;
    },
    domainLogger: logger,
  );

  Future<GoalCheckInSummary?> compact({
    String entryId = 'audio-1',
    GoalCheckInWeight weight = GoalCheckInWeight.context,
    GoalCheckInCompactor? by,
  }) => (by ?? compactor()).compact(
    weight: weight,
    agentId: 'goal-1',
    entryId: entryId,
    recordedAt: recordedAt,
    transcript:
        'Skipped the lunch walk, calls ran over. I will take the long '
        'route home instead.',
    goalStatement: 'Walk on five days a week.',
    model: 'test-model',
    provider: provider,
  );

  test('hands on the best moment it is told, which the stored summary does '
      'not carry', () async {
    scripted = [
      jsonEncode({
        'whatHappened': 'Skipped the walk.',
        'bestMoment': ' I will take the long route home instead. ',
      }),
    ];

    await compact();

    expect(bestMoments, [
      ('audio-1', 'I will take the long route home instead.'),
    ]);
    final payload = written.whereType<AgentMessagePayloadEntity>().single;
    expect(payload.content, isNot(contains('bestMoment')));
    expect(systemMessages.single, contains('"bestMoment"'));
    expect(systemMessages.single, contains('copied word for word'));
  });

  test('in the app the best moment goes on the recording', () async {
    final speech = MockSpeechRepository();
    when(
      () => speech.setBestMoment(any(), any()),
    ).thenAnswer((_) async => true);
    final container = ProviderContainer(
      overrides: [
        cloudInferenceRepositoryProvider.overrideWithValue(inference),
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(sync),
        domainLoggerProvider.overrideWithValue(logger),
        speechRepositoryProvider.overrideWithValue(speech),
      ],
    );
    addTearDown(container.dispose);
    scripted = ['{"whatHappened": "No walk.", "bestMoment": "calls ran over"}'];

    await compact(by: container.read(goalCheckInCompactorProvider));
    verify(() => speech.setBestMoment('audio-1', 'calls ran over')).called(1);
  });

  test('a check-in in which nothing stands out has no best moment, and one '
      'that failed hands on none', () async {
    scripted = [
      '{"whatHappened": "Skipped the walk.", "bestMoment": null}',
      '{"whatHappened": "Skipped the walk.", "bestMoment": "null"}',
      '{"bestMoment": "I will take the long route home instead."}',
    ];

    await compact();
    await compact();
    expect(await compact(), isNull);

    expect(bestMoments, isEmpty);
  });

  test('distills the structured slots the coaching turns on', () async {
    scripted = [
      _fullSlotResponse,
    ];

    final summary = await compact();

    expect(summary, isNotNull);
    expect(summary!.committedTo, 'take the long route home');
    expect(summary.blockers, 'back-to-back calls');
    expect(summary.mood, 'a bit flat');
    expect(summary.asks, isNull, reason: 'an explicit null is not a value');
    // The goal is in the prompt: the same recording summarised for two goals
    // should keep different things.
    expect(prompts.single, contains('Walk on five days a week.'));
    expect(prompts.single, contains('Skipped the lunch walk'));
  });

  test('a goal whose check-ins are its substance keeps what was said, and '
      'fingerprints its summaries apart from the context reading', () async {
    const transcript =
        'Skipped the lunch walk, calls ran over. I will take the long '
        'route home instead.';
    scripted = [_fullSlotResponse, _fullSlotResponse];

    final context = await compact();
    final substance = await compact(weight: GoalCheckInWeight.substance);

    expect(systemMessages.first, contains('Keep only what matters to THIS'));
    expect(
      systemMessages.last,
      allOf(
        contains('ARE its substance'),
        contains('up to five sentences'),
        contains('themes, insights, decisions'),
        isNot(contains('Keep only what matters to THIS')),
      ),
    );
    // The context reading hashes the bare words, as every summary stored
    // before weights existed did, so no other goal recompacts.
    expect(context!.sourceDigest, goalCheckInSourceDigest(transcript));
    expect(
      substance!.sourceDigest,
      goalCheckInSourceDigest(transcript, weight: GoalCheckInWeight.substance),
    );
    expect(substance.sourceDigest, isNot(context.sourceDigest));
  });

  test('is keyed by (agent, entry) so a retry converges', () async {
    // Actually retry: comparing the id helper with itself held for any
    // implementation and proved nothing, while the name promised convergence.
    scripted = ['{"whatHappened":"Walked."}', '{"whatHappened":"Walked."}'];
    final first = await compact();
    final second = await compact();

    expect(first!.id, goalCheckInSummaryId('goal-1', 'audio-1'));
    expect(second!.id, first.id);

    // Both runs wrote the SAME row, so a regression that appended a second
    // summary of the same words fails here.
    final messageIds = written
        .whereType<AgentMessageEntity>()
        .map((message) => message.id)
        .toSet();
    expect(messageIds, hasLength(1));
    expect(
      written.whereType<AgentMessagePayloadEntity>().map((p) => p.id).toSet(),
      hasLength(1),
    );

    // A different recording is a different row.
    expect(
      goalCheckInSummaryId('goal-1', 'audio-2'),
      isNot(goalCheckInSummaryId('goal-1', 'audio-1')),
    );
  });

  test('stores the summary against the moment it was recorded', () async {
    scripted = ['{"whatHappened":"Walked."}'];
    await compact();

    final payload = written.whereType<AgentMessagePayloadEntity>().single;
    // Not the moment it was compacted: the agent quotes dates back, so this
    // has to be when the user actually spoke.
    expect(payload.content['recordedAt'], recordedAt.toIso8601String());
    expect(payload.content['sourceEntryId'], 'audio-1');

    final message = written.whereType<AgentMessageEntity>().single;
    expect(message.metadata.toolName, goalCheckInSummaryToolName);
    expect(message.contentEntryId, payload.id);
  });

  group('the days a check-in is about', () {
    final recorded = recordedAt.toLocal();
    String dayBack(int days) => goalDayKey(
      DateTime(recorded.year, recorded.month, recorded.day - days),
    );

    test(
      'the model is told the day and weekday it was recorded on, which '
      'is what "yesterday" is counted back from, and how to name the days',
      () async {
        scripted = ['{"whatHappened":"Walked."}'];
        await compact();

        const weekdays = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
        expect(
          prompts.single,
          contains(
            'Recorded: ${dayBack(0)} (${weekdays[recorded.weekday - 1]})',
          ),
        );
        expect(
          systemMessages.single,
          allOf(
            contains('"aboutDays"'),
            contains('worked out from the Recorded line'),
            // An unclear day is no day: nothing is filed by guessing.
            contains('[] when they name no day, or you cannot tell'),
          ),
        );
      },
    );

    test('keeps the days the words name, and stores them', () async {
      scripted = [
        jsonEncode({
          'whatHappened': 'Walked on both days.',
          'aboutDays': [dayBack(1), dayBack(3)],
        }),
      ];

      final summary = await compact();

      expect(summary!.aboutDays.map(goalDayKey), [dayBack(3), dayBack(1)]);
      expect(
        written
            .whereType<AgentMessagePayloadEntity>()
            .single
            .content['aboutDays'],
        [dayBack(3), dayBack(1)],
      );
    });

    test('drops anything that is no day, and keeps a day further back than '
        'a check-in is filed under: words about two days must not become '
        'words about one', () async {
      scripted = [
        jsonEncode({
          'whatHappened': 'Walked.',
          'aboutDays': [dayBack(9), 'Saturday', dayBack(2), 7],
        }),
      ];

      final summary = await compact();

      expect(summary!.aboutDays.map(goalDayKey), [dayBack(9), dayBack(2)]);
      // Two days named, so the wake files it under neither.
      expect(
        goalCheckInDayToFile(
          recordedAt: summary.recordedAt,
          aboutDays: summary.aboutDays,
        ),
        isNull,
      );
    });

    test('a day ahead of the recording means the days were worked out '
        'wrong: none is kept, so an earlier day named beside it is not '
        'filed as if it were the only one', () async {
      scripted = [
        jsonEncode({
          'whatHappened': 'Walked.',
          'aboutDays': [dayBack(1), dayBack(-1)],
        }),
      ];
      final beside = await compact();
      expect(beside!.aboutDays, isEmpty);
      expect(
        goalCheckInDayToFile(
          recordedAt: beside.recordedAt,
          aboutDays: beside.aboutDays,
        ),
        isNull,
      );

      scripted = [
        jsonEncode({
          'whatHappened': 'Walked.',
          'aboutDays': [dayBack(-1)],
        }),
      ];
      expect((await compact(entryId: 'audio-2'))!.aboutDays, isEmpty);
    });

    test('words that name no day are about no other day', () async {
      scripted = ['{"whatHappened":"Walked.","aboutDays":[]}'];
      expect((await compact())!.aboutDays, isEmpty);

      scripted = ['{"whatHappened":"Walked.","aboutDays":"yesterday"}'];
      expect((await compact(entryId: 'audio-2'))!.aboutDays, isEmpty);
    });
  });

  test('tolerates a fenced JSON response', () async {
    scripted = ['```json\n{"whatHappened":"Walked the long way."}\n```'];

    final summary = await compact();
    expect(summary!.whatHappened, 'Walked the long way.');
  });

  test(
    'an unreadable response writes a durable backoff, not a guess',
    () async {
      scripted = ['I think they went for a walk?'];

      expect(await compact(), isNull);
      final failure = written.whereType<AgentMessageEntity>().single;
      expect(failure.metadata.toolName, goalCheckInCompactionFailureToolName);
      final payload = written.whereType<AgentMessagePayloadEntity>().single;
      expect(payload.content['attempts'], 1);
      expect(
        payload.content['sourceDigest'],
        goalCheckInSourceDigest(
          'Skipped the lunch walk, calls ran over. I will take the long '
          'route home instead.',
        ),
      );
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          any(),
          subDomain: 'goalCheckInCompaction',
          message: 'goal check-in compaction failed for audio-1',
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test('a matching failure blocks only until its retry instant', () {
    final retryAfter = recordedAt.add(const Duration(hours: 6));
    final failure = GoalCheckInCompactionFailure(
      sourceEntryId: 'audio-1',
      sourceDigest: 'digest',
      attempts: 1,
      retryAfter: retryAfter,
    );

    expect(failure.blocks('digest', recordedAt), isTrue);
    expect(failure.blocks('digest', retryAfter), isFalse);
    expect(failure.blocks('changed-digest', recordedAt), isFalse);
  });

  test('repeated failures retain and increment the durable marker', () async {
    final sourceDigest = goalCheckInSourceDigest(
      'Skipped the lunch walk, calls ran over. I will take the long '
      'route home instead.',
    );
    final failureId = goalCheckInCompactionFailureId('goal-1', 'audio-1');
    final payloadId = '$failureId:payload';
    final previousFailure = GoalCheckInCompactionFailure(
      sourceEntryId: 'audio-1',
      sourceDigest: sourceDigest,
      attempts: 2,
      retryAfter: recordedAt,
    );
    final existingPayload = AgentDomainEntity.agentMessagePayload(
      id: payloadId,
      agentId: 'goal-1',
      createdAt: recordedAt,
      vectorClock: null,
      content: previousFailure.toContent(),
    );
    final existingMessage = AgentDomainEntity.agentMessage(
      id: failureId,
      agentId: 'goal-1',
      threadId: failureId,
      kind: AgentMessageKind.action,
      createdAt: recordedAt,
      vectorClock: null,
      contentEntryId: payloadId,
      metadata: const AgentMessageMetadata(
        toolName: goalCheckInCompactionFailureToolName,
      ),
    );
    when(() => repository.getEntity(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      return switch (id) {
        final value when value == failureId => existingMessage,
        final value when value == payloadId => existingPayload,
        _ => null,
      };
    });
    scripted = ['not json'];

    await withClock(Clock.fixed(recordedAt), compact);

    final updated = written.whereType<AgentMessagePayloadEntity>().single;
    expect(updated.content['attempts'], goalCheckInCompactionMaxAttempts);
    expect(
      updated.content['retryAfter'],
      recordedAt.add(const Duration(hours: 24)).toIso8601String(),
    );
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any(),
        subDomain: 'goalCheckInCompaction',
        message:
            'goal check-in compaction blocked after '
            '$goalCheckInCompactionMaxAttempts failures for audio-1',
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('a backoff persistence failure is logged and contained', () async {
    scripted = ['not json'];
    when(() => sync.upsertEntity(any())).thenThrow(StateError('disk full'));

    expect(await compact(), isNull);

    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any(),
        subDomain: 'goalCheckInCompaction',
        message: 'failed to persist check-in compaction backoff for audio-1',
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('a response with no whatHappened is refused', () async {
    scripted = ['{"committedTo":"walk tomorrow"}'];

    // The slot is the record; a summary without it is not a record of
    // anything.
    expect(await compact(), isNull);
    expect(
      written.whereType<AgentMessageEntity>().single.metadata.toolName,
      goalCheckInCompactionFailureToolName,
    );
  });

  test('an empty transcript is never sent for inference', () async {
    final summary = await compactor().compact(
      agentId: 'goal-1',
      entryId: 'audio-1',
      recordedAt: recordedAt,
      transcript: '   ',
      goalStatement: 'Walk more.',
      model: 'test-model',
      provider: provider,
    );

    expect(summary, isNull);
    expect(prompts, isEmpty);
  });

  for (final (name, override) in <(String, Map<String, Object>)>[
    ('non-positive attempts', {'attempts': 0}),
    ('non-string retryAfter', {'retryAfter': 42}),
    ('non-string sourceEntryId', {'sourceEntryId': 42}),
    ('non-string sourceDigest', {'sourceDigest': 42}),
  ]) {
    test('a durable failure marker rejects $name', () {
      expect(
        GoalCheckInCompactionFailure.fromContent({
          'sourceEntryId': 'audio-1',
          'sourceDigest': 'digest',
          'attempts': 1,
          'retryAfter': recordedAt.toIso8601String(),
          ...override,
        }),
        isNull,
      );
    });
  }

  test('compaction is attributed to the goal that paid for it', () async {
    final attribution = AiInteractionCaptureTestBench.create()..register();
    addTearDown(attribution.unregister);
    scripted = ['{"whatHappened":"Walked the long way."}'];

    await compact();

    final start =
        verify(
              () => attribution.service.begin(captureAny()),
            ).captured.single
            as AiAttributionStart;
    expect(start.initiator.type, AiActorType.automation);
    expect(start.initiator.id, 'automation:goal-check-in-compaction');

    final event =
        verify(
              () => attribution.service.recordInteraction(
                attributionId: any(named: 'attributionId'),
                event: captureAny(named: 'event'),
              ),
            ).captured.single
            as AiConsumptionEvent;
    // Without the agent id the row lands with a null agent, and the goal's
    // lifetime cost pills — which total by agent — never show what compaction
    // actually spent.
    expect(event.agentId, 'goal-1');
    expect(event.entryId, 'audio-1');
    expect(event.inputTokens, 120);
    expect(event.outputTokens, 40);
    expect(event.cachedInputTokens, 20);
    expect(event.thoughtsTokens, 8);
    expect(event.totalTokens, 160);
  });

  test('a failing model never throws at the caller', () async {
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
    ).thenThrow(Exception('provider is down'));

    // A check-in that failed to compact is still a check-in the user can play
    // back; the failure must not take the wake down with it.
    expect(await compact(), isNull);
    final payload = written.whereType<AgentMessagePayloadEntity>().single;
    expect(payload.content['attempts'], 1);
  });
}
