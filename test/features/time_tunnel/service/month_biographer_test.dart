import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/time_tunnel/logic/month_biographer_prompt.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/agent_test_device.dart';
import '../../agents/test_data/ai_config_factories.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final harness = RealJournalPersistence();
  final november = DateTime(2026, 11);
  final notesId = tunnelMonthNotesId(november);
  final agentId = monthBiographerId(november);
  const words = (
    languageCode: 'en',
    monthName: 'November 2026',
    writeNow: 'Write it now',
    shorter: 'Make it shorter',
    ready: 'This is how it could read.',
  );
  final month = TunnelMonth(november, [
    TunnelMoment(
      id: 'seals',
      at: DateTime(2026, 11, 5),
      title: 'The far shelf',
      cue: '',
      body: 'Eleven seals before breakfast.',
      weight: 1,
    ),
  ], const []);

  late AgentTestDevice device;
  late TaskDocumentRepository documents;
  late MockCloudInferenceRepository inference;
  late MonthBiographer biographer;
  late MockDomainLogger logger;
  late List<String> changed;
  late List<({String prompt, List<String> tools})> sent;

  /// What the model answers next, and what happens while it thinks.
  late List<(String, Map<String, Object?>)> answers;
  Future<void> Function()? meanwhile;
  late Map<String, int> time;
  ResolvedProfile? profile;

  (String, Map<String, Object?>) question(String text) =>
      (askAboutMonthToolName, {'question': text});
  (String, Map<String, Object?>) chapter(String text, [String reply = 'So.']) =>
      (writeMonthChapterToolName, {'chapter': text, 'reply': reply});

  Future<void> store(JournalEntity entry, {String? on}) =>
      harness.persistenceLogic.createDbEntity(
        entry,
        linkedId: on,
        shouldAddGeolocation: false,
      );
  JournalEntity note(String id, String text, {bool? private}) =>
      testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(id: id, private: private),
        entryText: EntryText(plainText: text),
      );
  Future<void> edit(String id, Metadata Function(Metadata) change) async {
    final stored = (await harness.journalDb.journalEntityById(id))!;
    await harness.persistenceLogic.updateDbEntity(
      stored.copyWith(
        meta: await harness.persistenceLogic.updateMetadata(
          change(stored.meta),
        ),
      ),
    );
  }

  MonthBiographer biographerWith(TaskDocumentRepository documents) =>
      MonthBiographer(
        agents: AgentService(
          repository: device.repository,
          orchestrator: MockWakeOrchestrator(),
          syncService: device.sync,
          domainLogger: MockDomainLogger(),
        ),
        repository: device.repository,
        sync: device.sync,
        documents: documents,
        journal: harness.journalDb,
        access: QuerySourceAccess(
          journal: harness.journalDb,
          readLockdown: () => LockdownState.inactive,
        ),
        timeOf: (_) async => time,
        inference: inference,
        resolveProfile: () async => profile,
        logger: logger,
        onChanged: changed.add,
      );

  setUp(() async {
    await harness.setUp();
    device = AgentTestDevice('here', background: false);
    await store(
      testRehearsalEvent.copyWith(
        meta: testRehearsalEvent.meta.copyWith(id: 'seals', categoryId: null),
      ),
    );
    documents = TaskDocumentRepository(
      journalDb: harness.journalDb,
      persistenceLogic: harness.persistenceLogic,
      journalRepository: harness.journalRepository(),
    );
    inference = MockCloudInferenceRepository();
    sent = [];
    answers = [];
    changed = [];
    logger = MockDomainLogger();
    meanwhile = null;
    time = {};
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
        tools: any(named: 'tools'),
        toolChoice: any(named: 'toolChoice'),
        geminiThinkingMode: any(named: 'geminiThinkingMode'),
        reasoningEffort: any(named: 'reasoningEffort'),
        impactCollector: any(named: 'impactCollector'),
      ),
    ).thenAnswer((call) async* {
      sent.add((
        prompt: call.positionalArguments.first as String,
        tools: [
          for (final it in call.namedArguments[#tools] as List<Tool>)
            it.function.name,
        ],
      ));
      await meanwhile?.call();
      if (answers.isEmpty) throw StateError('offline');
      final (tool, arguments) = answers.removeAt(0);
      yield ChatStreamEvent(
        id: 'chunk',
        object: 'chat.completion.chunk',
        created: 0,
        choices: [
          ChatStreamChoice(
            index: 0,
            delta: ChatDelta(
              toolCalls: [
                ToolCallDelta(
                  index: 0,
                  id: 'call',
                  type: 'function',
                  function: FunctionCallDelta(
                    name: tool,
                    arguments: jsonEncode(arguments),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
    profile = ResolvedProfile(
      thinkingModelId: 'models/thinking',
      thinkingProvider: testInferenceProvider(),
    );
    biographer = biographerWith(documents);
  });
  tearDown(() async {
    await device.close();
    await harness.tearDown();
  });

  Future<List<AgentChatMessage>> chat() =>
      loadAgentChatMessages(device.repository, agentId);
  Future<List<String>> said() async => [
    for (final it in await chat()) '${it.role.name}: ${it.text}',
  ];
  Future<List<Object?>> repliesOffered() async {
    final surface =
        (await chat()).last.surface!.message['createSurface']! as Map;
    return [
      for (final it
          in (surface['components'] as List).cast<Map<Object?, Object?>>())
        if (it['component'] == 'QuickReplies') ...it['options']! as List,
    ];
  }

  Future<String?> shown([DateTime? of]) async {
    final document = await documents.chapterOf(
      tunnelMonthNotesId(of ?? november),
    );
    return document == null
        ? null
        : (await documents.currentVersion(document))?.data.markdown;
  }

  Matcher fails(MonthBiographerProblem problem) => throwsA(
    isA<MonthBiographerException>().having((it) => it.problem, '', problem),
  );

  test('begins with one question that knows the month, once', () async {
    answers = [question('What about the seals?')];
    await biographer.open(month, words);
    expect(await said(), ['agent: What about the seals?']);
    expect(sent.single.tools, [askAboutMonthToolName]);
    expect(sent.single.prompt, contains('Eleven seals before breakfast.'));
    expect(changed, [agentId]);

    await biographer.open(month, words);
    expect(sent, hasLength(1));
    expect(
      await device.repository.getEntity(agentId),
      isA<AgentIdentityEntity>().having(
        (it) => it.kind,
        'kind',
        AgentKinds.biographerAgent,
      ),
    );
  });

  test('writes from what was said, and not from what was recorded', () async {
    answers = [question('What about the seals?'), chapter('They came close.')];
    await biographer.open(month, words);
    await biographer.say(month, ' They came close. ', words);

    expect(sent.last.tools, [
      askAboutMonthToolName,
      writeMonthChapterToolName,
    ]);
    expect(sent.last.prompt, contains('They: They came close.'));
    expect(sent.last.prompt, isNot(contains('before breakfast')));
    expect(await shown(), 'They came close.');
    expect(await said(), [
      'agent: What about the seals?',
      'user: They came close.',
      'agent: So.',
    ]);
    final document = (await documents.chapterOf(notesId))!;
    // Not the user's before they say so.
    expect(document.data.isClosed, isFalse);
    expect((await chat()).last.surface!.idsOf('Proposals'), [document.id]);
    expect(await repliesOffered(), ['Make it shorter']);
  });

  test('asks three questions at most, and none once told to write', () async {
    answers = [
      question('One?'),
      question('Two?'),
      question('Three?'),
      chapter('Seals.'),
    ];
    await biographer.open(month, words);
    await biographer.say(month, 'Seals.', words);
    expect(await repliesOffered(), ['Write it now']);
    await biographer.say(month, 'Cold.', words);
    await biographer.say(month, 'Long.', words);
    expect(sent.last.tools, [writeMonthChapterToolName]);
  });

  test('writes when it is told to', () async {
    answers = [question('One?'), question('Two?'), chapter('Seals.', '')];
    await biographer.open(month, words);
    await biographer.say(month, 'Seals.', words);
    await biographer.say(month, words.writeNow, words);
    expect(sent.last.tools, [writeMonthChapterToolName]);
    // It had nothing to say beside it.
    expect((await said()).last, 'agent: This is how it could read.');
    // The chapter says which model wrote it.
    final written = (await documents.chapterOf(notesId))!;
    expect(
      (await documents.currentVersion(written))!.data.modelId,
      'models/thinking',
    );
  });

  test('what became private is not sent a second time', () async {
    await store(note('open', 'Cold.'), on: notesId);
    answers = [chapter('word ' * 80), chapter('Cold.')];
    meanwhile = () => edit('open', (it) => it.copyWith(private: true));
    await expectLater(
      biographer.say(month, 'Cold.', words),
      fails(MonthBiographerProblem.changed),
    );
    expect(sent, hasLength(1));
  });

  test('a question of before is not sent once something it knew of is private, '
      'the words of the user are', () async {
    await harness.journalDb.upsertCategoryDefinition(
      categoryMindfulness.copyWith(id: 'colony', private: false),
    );
    time = {'colony': 3600};
    answers = [
      question('What about the seals?'),
      question('And the cold?'),
      question('And?'),
      question('Well?'),
    ];
    await biographer.open(month, words);
    await biographer.say(month, 'They came close.', words);
    expect(sent.last.prompt, contains('You: What about the seals?'));
    expect(sent.last.prompt, contains('- Tracked time: '));

    await harness.journalDb.upsertCategoryDefinition(
      categoryMindfulness.copyWith(id: 'colony', private: true),
    );
    await biographer.say(month, 'It was cold.', words);
    expect(sent.last.prompt, isNot(contains('You: ')));
    expect(sent.last.prompt, isNot(contains('Tracked time')));
    expect(sent.last.prompt, contains('They: They came close.'));
    // They are in the conversation all the same.
    expect(await said(), contains('agent: What about the seals?'));
  });

  test('nor is a question that came from such a question', () async {
    await harness.journalDb.upsertCategoryDefinition(
      categoryMindfulness.copyWith(id: 'colony', private: false),
    );
    time = {'colony': 3600};
    answers = [
      question('What about the colony?'),
      question('And who was there in the colony?'),
      question('Well?'),
    ];
    await biographer.open(month, words);
    // The month itself no longer has it when the second one is asked.
    time = {};
    await biographer.say(month, 'It grew.', words);
    await harness.journalDb.upsertCategoryDefinition(
      categoryMindfulness.copyWith(id: 'colony', private: true),
    );
    await biographer.say(month, 'All of them.', words);
    expect(sent.last.prompt, isNot(contains('You: ')));
    expect(sent.last.prompt, contains('They: It grew.'));
  });

  test('time that became private is not sent a second time, and a timer that '
      'runs on stops nothing', () async {
    await harness.journalDb.upsertCategoryDefinition(
      categoryMindfulness.copyWith(id: 'colony', private: false),
    );
    time = {'colony': 7200};
    answers = [chapter('word ' * 80), chapter('Cold.')];
    meanwhile = () async => time = {'colony': 3600};
    await expectLater(
      biographer.say(month, 'Cold.', words),
      fails(MonthBiographerProblem.changed),
    );
    expect(sent, hasLength(1));

    answers = [chapter('Cold.')];
    meanwhile = () async => time = {'colony': 3660};
    await biographer.answer(month, (await chat()).last.id, words);
    expect(await shown(), 'Cold.');
  });

  test('one that got far too long is written again', () async {
    answers = [chapter('word ' * 60), chapter('Seals.')];
    await biographer.say(month, 'Seals.', words);
    expect(await shown(), 'Seals.');
    expect(sent.last.prompt, contains('It has 60 words, and 21 is the most'));
    expect(sent.last.tools, [writeMonthChapterToolName]);
  });

  test('changes a chapter the user confirmed when asked to, and keeps the one '
      'they confirmed', () async {
    answers = [chapter('Seals and snow.'), chapter('Seals.')];
    await biographer.say(month, 'Seals and snow.', words);
    var document = (await documents.chapterOf(notesId))!;
    await documents.close(
      documentId: document.id,
      versionId: document.data.current!.id,
    );
    await biographer.say(month, 'Leave out the snow.', words);

    expect(sent.last.prompt, contains('<chapter>\nSeals and snow.'));
    expect(await shown(), 'Seals.');
    document = (await documents.chapterOf(notesId))!;
    expect(document.data.isClosed, isFalse);
    expect(
      (await documents.version(document.data.closing!.versionId))!
          .data
          .markdown,
      'Seals and snow.',
    );
  });

  test('knows the chapters confirmed before, not drafts', () async {
    Future<void> earlier(int number, String text, {bool confirm = true}) async {
      final document = (await documents.createChapter(
        monthId: tunnelMonthNotesId(DateTime(2026, number)),
        title: '',
      ))!;
      final version = (await documents.writeVersion(
        documentId: document.id,
        markdown: text,
        author: TaskDocumentAuthor.user,
        baseVersionId: null,
      )).version!;
      if (confirm) {
        await documents.close(
          documentId: document.id,
          versionId: version.id,
        );
      }
    }

    await earlier(8, 'The concert.');
    await earlier(9, 'A draft.', confirm: false);
    await earlier(10, 'The ridge.');
    await earlier(12, 'Too late.');
    answers = [question('And?')];
    await biographer.open(month, words);
    expect(
      sent.single.prompt,
      contains(
        '<earlier month="August 2026">\nThe concert.\n</earlier>\n\n'
        '<earlier month="October 2026">\nThe ridge.\n</earlier>',
      ),
    );
    expect(sent.single.prompt, isNot(contains('A draft.')));
    expect(sent.single.prompt, isNot(contains('Too late.')));
  });

  test('reads the notes on the month, but no private ones', () async {
    await store(note('open', 'Cold, and worth it.'), on: notesId);
    await store(note('hidden', 'Hush.', private: true), on: notesId);
    answers = [question('And?')];
    await biographer.open(month, words);
    expect(sent.single.prompt, contains('<note>\nCold, and worth it.'));
    expect(sent.single.prompt, isNot(contains('Hush.')));
    // There is something to write from already.
    expect(await repliesOffered(), ['Write it now']);
  });

  for (final (name, id, change)
      in <(String, String, Metadata Function(Metadata))>[
        ('a note became private', 'open', (it) => it.copyWith(private: true)),
        (
          'a note moved to a private category',
          'open',
          (it) => it.copyWith(categoryId: 'hidden'),
        ),
        (
          'an event became private',
          'seals',
          (it) => it.copyWith(private: true),
        ),
        (
          'an event was made quiet',
          'seals',
          (it) => it.copyWith(memoryMark: MemoryMark.quiet),
        ),
      ]) {
    test('keeps nothing when $name meanwhile', () async {
      await harness.journalDb.upsertCategoryDefinition(
        categoryMindfulness.copyWith(id: 'hidden', private: true),
      );
      await store(note('open', 'Cold.'), on: notesId);
      answers = [chapter('Cold.')];
      meanwhile = () => edit(id, change);
      await expectLater(
        biographer.say(month, 'Cold.', words),
        fails(MonthBiographerProblem.changed),
      );
      expect(await shown(), isNull);
      expect(await said(), ['user: Cold.']);
    });
  }

  test('does not ask about a chapter the user changed meanwhile', () async {
    answers = [chapter('Seals.'), chapter('', 'It stays.')];
    await biographer.say(month, 'Seals.', words);
    meanwhile = () async {
      final document = (await documents.chapterOf(notesId))!;
      await documents.writeVersion(
        documentId: document.id,
        markdown: 'By hand.',
        author: TaskDocumentAuthor.user,
        baseVersionId: document.data.current!.id,
      );
    };
    await expectLater(
      biographer.say(month, 'Thanks.', words),
      fails(MonthBiographerProblem.changed),
    );
    expect((await said()).last, 'user: Thanks.');
  });

  test('a turn that was cut off after its chapter goes on from what the user '
      'made of that', () async {
    await biographer.open(month, words).then((_) {}, onError: (_) {});
    answers = [chapter('Seals.'), chapter('Eleven seals.')];
    String? messageId;
    meanwhile = () async {
      messageId = (await chat()).last.id;
      // Its reply cannot be stored, the chapter can.
      device.failClockFor = const Uuid().v5(
        Namespace.nil.value,
        '$messageId:reply',
      );
    };
    await expectLater(
      biographer.say(month, 'Seals.', words),
      fails(MonthBiographerProblem.failed),
    );
    expect(await shown(), 'Seals.');
    device.failClockFor = null;
    meanwhile = null;
    final document = (await documents.chapterOf(notesId))!;
    await documents.writeVersion(
      documentId: document.id,
      markdown: 'By hand.',
      author: TaskDocumentAuthor.user,
      baseVersionId: document.data.current!.id,
    );
    await biographer.answer(month, messageId!, words);
    expect(await shown(), 'Eleven seals.');
  });

  test('words that are stored but not on their way to the other devices are '
      'answered, and told to the app', () async {
    answers = [chapter('Seals.')];
    device.outboxFails = true;
    // Making the agent fails the same way, once.
    await biographer.open(month, words).then((_) {}, onError: (_) {});
    changed.clear();
    answers = [chapter('Seals.')];
    await biographer.say(month, 'Seals.', words);
    expect(await said(), ['user: Seals.', 'agent: So.']);
    expect(changed, [agentId, agentId]);
  });

  test('does not write over what the user wrote meanwhile', () async {
    answers = [chapter('Seals.'), chapter('Snow.')];
    await biographer.say(month, 'Seals.', words);
    meanwhile = () async {
      final document = (await documents.chapterOf(notesId))!;
      await documents.writeVersion(
        documentId: document.id,
        markdown: 'By hand.',
        author: TaskDocumentAuthor.user,
        baseVersionId: document.data.current!.id,
      );
    };
    await expectLater(
      biographer.say(month, 'Snow.', words),
      fails(MonthBiographerProblem.changed),
    );
    expect(await shown(), 'By hand.');
  });

  test('an answer without a chapter is none where there is none', () async {
    answers = [chapter('')];
    await expectLater(
      biographer.say(month, 'Seals.', words),
      fails(MonthBiographerProblem.failed),
    );
    expect(await said(), ['user: Seals.']);
  });

  test('says nothing of a chapter that could not be stored', () async {
    final refusing = MockTaskDocumentRepository();
    when(() => refusing.chapterOf(any())).thenAnswer((_) async => null);
    when(
      () => refusing.createChapter(
        monthId: any(named: 'monthId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((_) async => null);
    answers = [chapter('Seals.')];
    await expectLater(
      biographerWith(refusing).say(month, 'Seals.', words),
      fails(MonthBiographerProblem.failed),
    );
    expect(await said(), ['user: Seals.']);
  });

  test('the same chapter again is no new version', () async {
    answers = [chapter('Seals.'), chapter('Seals.', 'As it was.')];
    await biographer.say(month, 'Seals.', words);
    await biographer.say(month, 'Hm.', words);
    final document = (await documents.chapterOf(notesId))!;
    expect(await documents.versions(document.id), hasLength(1));
    expect((await chat()).last.surface!.idsOf('Proposals'), [document.id]);
  });

  test('a turn that failed keeps the words, and is answered once', () async {
    final messageId = await biographer
        .say(month, 'Seals.', words)
        .then<String?>(
          (_) => null,
          onError: (Object it) => (it as MonthBiographerException).messageId,
        );
    expect(await said(), ['user: Seals.']);

    answers = [chapter('Seals.'), chapter('Again.')];
    await biographer.answer(month, messageId!, words);
    await biographer.answer(month, messageId, words);
    expect(await said(), ['user: Seals.', 'agent: So.']);
    // The second time nobody was asked.
    expect(answers, hasLength(1));
    expect(await shown(), 'Seals.');
  });

  test('words left without an answer get it when it is opened again', () async {
    await expectLater(
      biographer.say(month, 'Seals.', words),
      fails(MonthBiographerProblem.failed),
    );
    answers = [question('And?')];
    await biographer.open(month, words);
    expect(await said(), ['user: Seals.', 'agent: And?']);
  });

  test('says so when no model is set up, and sends nothing', () async {
    profile = null;
    await expectLater(
      biographer.open(month, words),
      fails(MonthBiographerProblem.noModel),
    );
    expect(sent, isEmpty);
  });

  test('does not begin about a chapter the user wrote, and sends no empty '
      'words', () async {
    final document = (await documents.createChapter(
      monthId: notesId,
      title: '',
    ))!;
    await documents.writeVersion(
      documentId: document.id,
      markdown: 'By hand.',
      author: TaskDocumentAuthor.user,
      baseVersionId: null,
    );
    await biographer.open(month, words);
    await biographer.say(month, ' ', words);
    expect(sent, isEmpty);

    // A word of thanks changes nothing.
    answers = [chapter('', 'It stays.')];
    await biographer.say(month, 'I like it.', words);
    expect(await shown(), 'By hand.');
    expect((await said()).last, 'agent: It stays.');
  });
}
