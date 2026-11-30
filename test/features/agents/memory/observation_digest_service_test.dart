import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/service/goal_checkin_digest_service.dart';
import 'package:lotti/features/goals/service/goal_observation_digest.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../test_data/ai_config_factories.dart';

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
  late List<ObservationDigest> stored;

  final provider = testInferenceProvider(apiKey: 'k-123');
  const agentId = 'goal-agent-1';
  // Local times throughout: months are the person's calendar months.
  final now = DateTime(2026, 8, 27, 12);

  RecalledObservation note(
    String id,
    DateTime at, {
    bool critical = false,
  }) => (
    id: id,
    at: at,
    text: 'Note $id.',
    priority: critical
        ? ObservationPriority.critical
        : ObservationPriority.routine,
    category: ObservationCategory.operational,
  );

  Stream<CreateChatCompletionStreamResponse> streamOf(String body) =>
      Stream.value(
        CreateChatCompletionStreamResponse(
          id: 'chunk',
          object: 'chat.completion.chunk',
          created: 0,
          choices: [
            ChatCompletionStreamResponseChoice(
              index: 0,
              delta: ChatCompletionStreamResponseDelta(content: body),
            ),
          ],
        ),
      );

  setUp(() {
    inference = MockCloudInferenceRepository();
    repository = MockAgentRepository();
    sync = MockAgentSyncService();
    logger = MockDomainLogger();
    prompts = [];
    systemMessages = [];
    scripted = [];
    written = [];
    stored = [];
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
      final body = scripted.removeAt(0);
      if (body == 'FAIL') return Stream.error(StateError('provider down'));
      return streamOf(body);
    });
    when(() => sync.upsertEntity(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        goalObservationDigestToolName,
      ),
    ).thenAnswer(
      (_) async => [
        for (final digest in stored)
          AgentDomainEntity.agentMessage(
                id: goalObservationDigestId(agentId, digest.month),
                agentId: agentId,
                threadId: goalObservationDigestId(agentId, digest.month),
                kind: AgentMessageKind.action,
                createdAt: digest.writtenAt,
                vectorClock: null,
                metadata: const AgentMessageMetadata(
                  toolName: goalObservationDigestToolName,
                ),
                contentEntryId:
                    '${goalObservationDigestId(agentId, digest.month)}:payload',
              )
              as AgentMessageEntity,
      ],
    );
    when(() => repository.getEntity(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      for (final digest in stored) {
        if ('${goalObservationDigestId(agentId, digest.month)}:payload' == id) {
          return AgentDomainEntity.agentMessagePayload(
            id: id,
            agentId: agentId,
            createdAt: digest.writtenAt,
            vectorClock: null,
            content: digest.toContent(),
          );
        }
      }
      return null;
    });
  });

  GoalCheckInSource said(String id, DateTime at, [String? text]) =>
      GoalCheckInSource(
        entryId: id,
        recordedAt: at,
        text: text ?? 'Said $id.',
      );

  String checkKey(GoalCheckInSource said) =>
      observationCheckKey(goalObservationEvidence(said));

  Future<ObservationDigestSelection> selection(
    List<RecalledObservation> recalled, {
    Set<String> shownVerbatim = const {},
    bool allowInference = true,
    GoalCheckInWeight weight = GoalCheckInWeight.context,
    int tokenBudget = observationDigestTokenBudget,
    List<GoalCheckInSource> checkIns = const [],
  }) => withClock(
    Clock.fixed(now),
    () =>
        ObservationDigestService(
          inferenceRepository: inference,
          repository: repository,
          syncService: sync,
          kind: goalObservationDigestKind,
          domainLogger: logger,
        ).digests(
          agentId: agentId,
          recalled: recalled,
          shownVerbatim: shownVerbatim,
          subject: goalObservationDigestSubject(
            'Journal ten minutes a day about the colony move.',
          ),
          systemMessage: goalObservationDigestSystemMessage(weight),
          model: 'glm-5.2',
          provider: provider,
          allowInference: allowInference,
          tokenBudget: tokenBudget,
          checkIns: checkIns.map(goalObservationEvidence).toList(),
        ),
  );

  Future<List<ObservationDigestFact>> digests(
    List<RecalledObservation> recalled, {
    Set<String> shownVerbatim = const {},
    bool allowInference = true,
    GoalCheckInWeight weight = GoalCheckInWeight.context,
    int tokenBudget = observationDigestTokenBudget,
  }) async => (await selection(
    recalled,
    shownVerbatim: shownVerbatim,
    allowInference: allowInference,
    weight: weight,
    tokenBudget: tokenBudget,
  )).shown;

  test('a finished month is digested from its notes, oldest first, and '
      'stored as an action the retention sweep keeps', () async {
    scripted.add('  July: the ridge, then the shelf.  ');
    final recalled = [
      note('aug-1', DateTime(2026, 8, 20)),
      note('jul-2', DateTime(2026, 7, 21), critical: true),
      note('jul-1', DateTime(2026, 7, 3)),
    ];

    final result = await digests(recalled, shownVerbatim: {'aug-1'});

    // August is still running and the wake shows its one note: only July
    // is digested.
    expect(result, [
      (month: '2026-07', notes: 2, text: 'July: the ridge, then the shelf.'),
    ]);
    expect(prompts.single, contains('Month: 2026-07, 2 notes, oldest first.'));
    expect(
      prompts.single.indexOf('2026-07-03: Note jul-1.'),
      lessThan(prompts.single.indexOf('2026-07-21 (critical): Note jul-2.')),
    );
    expect(prompts.single, isNot(contains('aug-1')));
    expect(systemMessages.single, contains("coach's private notes"));

    final message = written.whereType<AgentMessageEntity>().single;
    expect(message.id, goalObservationDigestId(agentId, '2026-07'));
    expect(message.kind, AgentMessageKind.action);
    expect(message.metadata.toolName, goalObservationDigestToolName);
    final payload = written.whereType<AgentMessagePayloadEntity>().single;
    final digest = ObservationDigest.fromContent(payload.content)!;
    expect(digest.noteIds, ['jul-1', 'jul-2']);
    expect(digest.text, 'July: the ridge, then the shelf.');
  });

  test("a digest is written against the person's own words of that month, "
      'oldest first, and records what it was checked against', () async {
    scripted.add('July: evenings, not mornings.');

    await selection(
      [note('jul-1', DateTime(2026, 7, 3))],
      checkIns: [
        said('c-late', DateTime(2026, 7, 20), 'I only ever write at night.'),
        said('c-june', DateTime(2026, 6, 30), 'June words.'),
        said('c-early', DateTime(2026, 7, 2), 'Mornings never work for me.'),
      ],
    );

    final prompt = prompts.single;
    expect(prompt, contains('What the person said that month'));
    expect(
      prompt.indexOf('2026-07-02: Mornings never work for me.'),
      lessThan(prompt.indexOf('2026-07-20: I only ever write at night.')),
    );
    // The notes come first; the evidence is what they are checked against.
    expect(
      prompt.indexOf('2026-07-03: Note jul-1.'),
      lessThan(prompt.indexOf('What the person said that month')),
    );
    expect(prompt, isNot(contains('June words.')));
    for (final weight in GoalCheckInWeight.values) {
      expect(
        goalObservationDigestSystemMessage(weight),
        contains('their words contradict a note'),
      );
    }
    final digest = ObservationDigest.fromContent(
      written.whereType<AgentMessagePayloadEntity>().single.content,
    )!;
    expect(digest.checkedCheckInIds, [
      checkKey(
        said('c-early', DateTime(2026, 7, 2), 'Mornings never work for me.'),
      ),
      checkKey(
        said('c-late', DateTime(2026, 7, 20), 'I only ever write at night.'),
      ),
    ]);
  });

  test('a month nobody spoke in is digested from its notes alone', () async {
    scripted.add('July.');

    await selection(
      [note('jul-1', DateTime(2026, 7, 3))],
      checkIns: [said('c-june', DateTime(2026, 6, 30))],
    );

    expect(prompts.single, isNot(contains('What the person said')));
    final content = written
        .whereType<AgentMessagePayloadEntity>()
        .single
        .content;
    expect(content.containsKey('checkedCheckInIds'), isFalse);
    expect(
      ObservationDigest.fromContent(content)!.checkedCheckInIds,
      isEmpty,
    );
  });

  test('a digest written before the check is checked once against its '
      "month's words, even with its notes long pruned, and then left "
      'alone', () async {
    stored.add(
      ObservationDigest(
        month: '2025-11',
        noteIds: const ['nov-1', 'nov-2'],
        text: 'November: they prefer mornings.',
        writtenAt: DateTime(2025, 12, 2),
      ),
    );
    scripted.add('November: they write at night.');
    final words = [said('c-nov', DateTime(2025, 11, 9), 'Night is my time.')];

    final first = await selection(const [], checkIns: words);

    expect(first.shown.single.text, 'November: they write at night.');
    expect(prompts.single, contains('Month: 2025-11, 0 notes'));
    expect(prompts.single, contains('November: they prefer mornings.'));
    expect(
      prompts.single,
      contains('keep what it says, unless what the person said contradicts it'),
    );
    expect(prompts.single, contains('2025-11-09: Night is my time.'));
    // Nothing left to condense: the earlier text is only corrected.
    expect(prompts.single, contains('Add no new sentence.'));
    final rewritten = ObservationDigest.fromContent(
      written.whereType<AgentMessagePayloadEntity>().single.content,
    )!;
    // The pruned notes stay counted; the check is recorded.
    expect(rewritten.noteIds, ['nov-1', 'nov-2']);
    expect(rewritten.checkedCheckInIds, [
      checkKey(words.single),
    ]);

    stored
      ..clear()
      ..add(rewritten);
    prompts.clear();
    final second = await selection(const [], checkIns: words);

    expect(second.shown.single.text, 'November: they write at night.');
    expect(prompts, isEmpty);

    // A check-in of that month that turns up later has it checked again.
    scripted.add('November: night, and never before nine.');
    await selection(
      const [],
      checkIns: [...words, said('c-nov-late', DateTime(2025, 11, 28))],
    );
    expect(prompts.single, contains('2025-11-28: Said c-nov-late.'));
  });

  test('a check-in whose words are corrected afterwards has its month '
      'checked again, and only the new wording stays on record', () async {
    final misheard = said(
      'c-nov',
      DateTime(2025, 11, 9),
      'Pim took the count.',
    );
    stored.add(
      ObservationDigest(
        month: '2025-11',
        noteIds: const ['nov-1'],
        text: 'November: their partner is Pim.',
        writtenAt: DateTime(2025, 12, 2),
        checkedCheckInIds: [checkKey(misheard)],
      ),
    );

    await selection(const [], checkIns: [misheard]);
    expect(prompts, isEmpty);

    final corrected = said(
      'c-nov',
      DateTime(2025, 11, 9),
      'Pip took the count.',
    );
    scripted.add('November: their partner is Pip.');
    final result = await selection(const [], checkIns: [corrected]);

    expect(prompts.single, contains('2025-11-09: Pip took the count.'));
    expect(result.shown.single.text, 'November: their partner is Pip.');
    final digest = ObservationDigest.fromContent(
      written.whereType<AgentMessagePayloadEntity>().single.content,
    )!;
    expect(digest.checkedCheckInIds, [checkKey(corrected)]);
  });

  test('a talkative month shares the evidence budget evenly: every '
      'check-in is read in part, the newest included', () async {
    scripted.add('July.');
    final long = 'word ' * 2000;
    final checkIns = [
      for (var day = 1; day <= 30; day++)
        said('c-$day', DateTime(2026, 7, day), 'Day $day began. $long'),
    ];

    await selection([note('jul-1', DateTime(2026, 7, 3))], checkIns: checkIns);

    final evidence = prompts.single.substring(
      prompts.single.indexOf('What the person said that month'),
    );
    expect(
      TextChunker.estimateTokens(evidence),
      lessThan(observationEvidenceTokenBudget + 300),
    );
    for (var day = 1; day <= 30; day++) {
      expect(evidence, contains('Day $day began.'));
    }
    expect(evidence, isNot(contains('more not shown')));
  });

  test('past the floor a month lists what fits and counts the rest, and '
      'every check-in still counts as checked', () async {
    scripted.add('July.');
    final long = 'word ' * 2000;
    final checkIns = [
      for (var n = 0; n < 400; n++)
        said('c-$n', DateTime(2026, 7, 1 + n % 28, n ~/ 28), long),
    ];

    await selection([note('jul-1', DateTime(2026, 7, 3))], checkIns: checkIns);

    final evidence = prompts.single.substring(
      prompts.single.indexOf('What the person said that month'),
    );
    final listed = RegExp(
      r'^2026-07-\d\d: word',
      multiLine: true,
    ).allMatches(evidence).length;
    expect(listed, inInclusiveRange(1, 399));
    expect(evidence, contains('(${400 - listed} more not shown)'));
    expect(
      TextChunker.estimateTokens(evidence),
      lessThan(observationEvidenceTokenBudget + 300),
    );
    final digest = ObservationDigest.fromContent(
      written.whereType<AgentMessagePayloadEntity>().single.content,
    )!;
    expect(digest.checkedCheckInIds, hasLength(400));
  });

  test(
    'a month whose surviving notes are all listed is still shown when '
    'its digest holds a note pruned since: the digest is its only copy',
    () async {
      stored.add(
        ObservationDigest(
          month: '2026-07',
          noteIds: const ['jul-1', 'jul-pruned'],
          text: 'July, with the note that is gone.',
          writtenAt: DateTime(2026, 8, 2),
        ),
      );
      final july = [note('jul-1', DateTime(2026, 7, 3))];

      final result = await digests(july, shownVerbatim: {'jul-1'});

      expect(result, [
        (month: '2026-07', notes: 2, text: 'July, with the note that is gone.'),
      ]);
      // Nothing new to fold in: no call.
      expect(prompts, isEmpty);

      // With every note it lists still shown, the digest adds nothing.
      stored
        ..clear()
        ..add(
          ObservationDigest(
            month: '2026-07',
            noteIds: const ['jul-1'],
            text: 'July.',
            writtenAt: DateTime(2026, 8, 2),
          ),
        );
      expect(await digests(july, shownVerbatim: {'jul-1'}), isEmpty);
    },
  );

  group('the running month', () {
    // `now` is 27 August: August is still being written.
    final august = [
      note('aug-2', DateTime(2026, 8, 20)),
      note('aug-1', DateTime(2026, 8, 5)),
    ];

    test('is not digested while the wake shows all its notes', () async {
      final result = await selection(
        august,
        shownVerbatim: {'aug-1', 'aug-2'},
      );

      expect(prompts, isEmpty);
      expect(result.shown, isEmpty);
    });

    test('is digested once it holds a note the wake does not show, '
        "against this month's words", () async {
      scripted.add('August so far.');

      final result = await selection(
        august,
        shownVerbatim: {'aug-2'},
        checkIns: [said('c-aug', DateTime(2026, 8, 6))],
      );

      expect(result.shown, [
        (month: '2026-08', notes: 2, text: 'August so far.'),
      ]);
      expect(prompts.single, contains('Month: 2026-08, 2 notes'));
      expect(prompts.single, contains('2026-08-06: Said c-aug.'));
    });

    test('is checked again the same day when a new check-in or note '
        'lands, and left alone when nothing has', () async {
      stored.add(
        ObservationDigest(
          month: '2026-08',
          noteIds: const ['aug-1', 'aug-2'],
          text: 'August, this morning.',
          writtenAt: DateTime(2026, 8, 27, 7),
          checkedCheckInIds: [
            checkKey(said('c-aug', DateTime(2026, 8, 6))),
          ],
        ),
      );
      final words = [said('c-aug', DateTime(2026, 8, 6))];

      final unchanged = await selection(
        august,
        shownVerbatim: {'aug-2'},
        checkIns: words,
      );

      expect(prompts, isEmpty);
      expect(unchanged.shown.single.text, 'August, this morning.');

      scripted.add('August, corrected at noon.');
      final afterCheckIn = await selection(
        august,
        shownVerbatim: {'aug-2'},
        checkIns: [...words, said('c-noon', DateTime(2026, 8, 27, 11))],
      );

      // Every note is still listed: written from them, not folded.
      expect(prompts.single, isNot(contains('August, this morning.')));
      expect(prompts.single, contains('2026-08-27: Said c-noon.'));
      expect(afterCheckIn.shown.single.text, 'August, corrected at noon.');

      prompts.clear();
      scripted.add('August, with the new note.');
      final afterNote = await selection(
        [note('aug-3', DateTime(2026, 8, 27, 11)), ...august],
        shownVerbatim: {'aug-3'},
        checkIns: words,
      );

      expect(prompts.single, contains('Note aug-3.'));
      expect(afterNote.shown.single.text, 'August, with the new note.');
    });

    test('a month that has not begun is left alone', () async {
      final result = await selection([note('sep', DateTime(2026, 9, 2))]);

      expect(prompts, isEmpty);
      expect(result.shown, isEmpty);
    });
  });

  test('a rewrite folds the earlier digest in only for notes that are '
      'gone; with every note listed it is written from the notes', () async {
    stored.add(
      ObservationDigest(
        month: '2026-07',
        noteIds: const ['jul-1'],
        text: 'July, as first written.',
        writtenAt: DateTime(2026, 8, 2),
      ),
    );
    scripted.add('July, written again.');

    await selection([
      note('jul-2', DateTime(2026, 7, 21)),
      note('jul-1', DateTime(2026, 7, 3)),
    ]);

    expect(prompts.single, isNot(contains('July, as first written.')));
    expect(prompts.single, isNot(contains('earlier digest')));
    final digest = ObservationDigest.fromContent(
      written.whereType<AgentMessagePayloadEntity>().single.content,
    )!;
    expect(digest.noteIds, unorderedEquals(['jul-1', 'jul-2']));
  });

  test(
    'a digest that ignores its word limit is stored cut, not whole',
    () async {
      scripted.add('word ' * 3000);

      final result = await selection([note('jul-1', DateTime(2026, 7, 3))]);

      final text = result.shown.single.text;
      expect(
        TextChunker.estimateTokens(text),
        lessThanOrEqualTo(observationDigestTextTokens + 5),
      );
      expect(text, startsWith('word word'));
    },
  );

  test('a journal goal digests under the substance prompt', () async {
    scripted.add('Themes: the move.');
    await digests([
      note('jul-1', DateTime(2026, 7, 3)),
    ], weight: GoalCheckInWeight.substance);

    expect(systemMessages.single, contains('their check-ins ARE'));
    expect(
      systemMessages.single,
      goalObservationDigestSystemMessage(GoalCheckInWeight.substance),
    );
  });

  test(
    'a stored digest that covers its notes is read, not rewritten',
    () async {
      stored.add(
        ObservationDigest(
          month: '2026-07',
          noteIds: const ['jul-1'],
          text: 'July, digested.',
          writtenAt: DateTime(2026, 8, 2),
        ),
      );

      final result = await digests([note('jul-1', DateTime(2026, 7, 3))]);

      expect(result.single.text, 'July, digested.');
      expect(prompts, isEmpty);
      expect(written, isEmpty);
    },
  );

  test('a note that syncs in late folds the earlier digest in, and pruned '
      'notes stay counted', () async {
    stored.add(
      ObservationDigest(
        month: '2026-07',
        // jul-0 has since been pruned from the store.
        noteIds: const ['jul-0', 'jul-1'],
        text: 'July: an injury on the 1st.',
        writtenAt: DateTime(2026, 8, 2),
      ),
    );
    scripted.add('July: an injury on the 1st, then a late walk.');

    final result = await digests([
      note('jul-late', DateTime(2026, 7, 30)),
      note('jul-1', DateTime(2026, 7, 3)),
    ]);

    expect(prompts.single, contains('July: an injury on the 1st.'));
    expect(prompts.single, contains('keep what it says'));
    final digest = ObservationDigest.fromContent(
      written.whereType<AgentMessagePayloadEntity>().single.content,
    )!;
    expect(digest.noteIds, unorderedEquals(['jul-0', 'jul-1', 'jul-late']));
    expect(result.single.notes, 3);
  });

  test('a month whose notes are all pruned keeps its digest in view', () async {
    stored.add(
      ObservationDigest(
        month: '2025-11',
        noteIds: const ['nov-1', 'nov-2'],
        text: 'November, long gone from the store.',
        writtenAt: DateTime(2025, 12, 2),
      ),
    );

    final result = await digests(const []);

    expect(result, [
      (month: '2025-11', notes: 2, text: 'November, long gone from the store.'),
    ]);
    expect(prompts, isEmpty);
  });

  test(
    'a month shown verbatim is digested for later, not shown twice',
    () async {
      scripted.add('July, for when it scrolls away.');

      final result = await digests(
        [note('jul-1', DateTime(2026, 7, 3))],
        shownVerbatim: {'jul-1'},
      );

      expect(result, isEmpty);
      expect(written.whereType<AgentMessageEntity>(), hasLength(1));
    },
  );

  test('without inference a missing month is a placeholder and an outdated '
      'one keeps its stale text', () async {
    stored.add(
      ObservationDigest(
        month: '2026-06',
        noteIds: const ['jun-1'],
        text: 'June, before the late note.',
        writtenAt: DateTime(2026, 7, 2),
      ),
    );

    final result = await digests([
      note('jul-1', DateTime(2026, 7, 3)),
      note('jun-late', DateTime(2026, 6, 28)),
      note('jun-1', DateTime(2026, 6, 3)),
    ], allowInference: false);

    expect(result.map((d) => d.text), [
      observationDigestPlaceholder(1),
      'June, before the late note.',
    ]);
    expect(prompts, isEmpty);
  });

  test('a wake writes at most its share of months, newest first', () async {
    scripted.addAll(['July.', 'June.']);

    final result = await digests([
      note('jul', DateTime(2026, 7, 3)),
      note('jun', DateTime(2026, 6, 3)),
      note('may', DateTime(2026, 5, 3)),
    ]);

    expect(prompts, hasLength(observationDigestsPerWake));
    expect(result.map((d) => d.text), [
      'July.',
      'June.',
      observationDigestPlaceholder(1),
    ]);
  });

  test('digests that do not fit the budget are left out', () async {
    scripted.addAll(['July.${' word' * 40}', 'June.']);

    final result = await digests([
      note('jul', DateTime(2026, 7, 3)),
      note('jun', DateTime(2026, 6, 3)),
    ], tokenBudget: 20);

    expect(result.map((d) => d.month), ['2026-06']);
  });

  test('a year of full-length digests shows the newest three and names '
      'the months left out, newest first', () async {
    final words = List.filled(observationDigestWords, 'meltwater').join(
      ' ',
    );
    for (var month = 0; month < 11; month++) {
      final at = DateTime(2025, 9 + month);
      stored.add(
        ObservationDigest(
          month: observationMonth(at),
          noteIds: ['note-$month'],
          text: words,
          writtenAt: at,
        ),
      );
    }

    final result = await selection(const [], allowInference: false);

    expect(result.shown.map((d) => d.month), [
      '2026-07',
      '2026-06',
      '2026-05',
    ]);
    expect(result.monthsNotShown, [
      '2026-04',
      '2026-03',
      '2026-02',
      '2026-01',
      '2025-12',
      '2025-11',
      '2025-10',
      '2025-09',
    ]);
  });

  test('a month already listed verbatim is not a month left out', () async {
    scripted.add('July.');

    final result = await selection(
      [note('jul', DateTime(2026, 7, 3))],
      shownVerbatim: {'jul'},
    );

    expect(result.shown, isEmpty);
    expect(result.monthsNotShown, isEmpty);
  });

  test('a failed write logs and falls back; a failed read costs only the '
      'digests', () async {
    scripted.add('FAIL');
    final fallback = await digests([note('jul', DateTime(2026, 7, 3))]);
    expect(fallback.single.text, observationDigestPlaceholder(1));
    expect(written, isEmpty);

    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        goalObservationDigestToolName,
      ),
    ).thenThrow(StateError('db gone'));
    expect(await digests([note('jul', DateTime(2026, 7, 3))]), isEmpty);
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        any<Object>(),
        subDomain: 'observationDigest',
        message: any(named: 'message'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(2);
  });

  test('a malformed stored digest is ignored', () {
    expect(ObservationDigest.fromContent(const {}), isNull);
    expect(
      ObservationDigest.fromContent({
        'month': '2026-07',
        'noteIds': const <Object?>['a', 3],
        'text': ' ',
        'writtenAt': '2026-08-02T00:00:00.000Z',
      }),
      isNull,
    );
    final digest = ObservationDigest.fromContent({
      'month': '2026-07',
      'noteIds': const <Object?>['a', 3],
      'text': ' July. ',
      'writtenAt': '2026-08-02T00:00:00.000Z',
    })!;
    expect(digest.noteIds, ['a']);
    expect(digest.text, 'July.');
  });

  test('the check-in digest service carries the observation digests', () {
    final service = GoalCheckInDigestService(
      inferenceRepository: inference,
      repository: repository,
      syncService: sync,
    );
    expect(service.observationDigests, same(service.observationDigests));
  });

  test('months are local calendar months', () {
    expect(observationMonth(DateTime(2026, 3, 31, 23)), '2026-03');
    expect(observationMonth(DateTime(987, 12)), '0987-12');
  });
}
