import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/service/subject_agent_lookup.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/service/task_document_dictation.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final harness = RealJournalPersistence();
  final taskId = testTask.meta.id;
  final audioId = testAudioEntry.meta.id;
  late TaskDocumentRepository repository;
  late MockSubjectAgentResolver resolver;
  late MockWakeOrchestrator orchestrator;
  late MockDomainLogger logger;

  /// The transcriptions asked for, in order.
  late List<TriggerSkillParams> transcribed;

  /// What a transcription does; nothing by default — the recording keeps
  /// the words it has.
  late Future<void> Function() transcription;

  setUp(() async {
    await harness.setUp();
    repository = TaskDocumentRepository(
      journalDb: harness.journalDb,
      persistenceLogic: harness.persistenceLogic,
      journalRepository: harness.journalRepository(),
    );
    resolver = MockSubjectAgentResolver();
    orchestrator = MockWakeOrchestrator();
    logger = MockDomainLogger();
    transcribed = [];
    transcription = () async {};
    when(() => resolver(any())).thenAnswer((_) async => null);
    when(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        initiator: any(named: 'initiator'),
      ),
    ).thenReturn('run-1');
    await harness.persistenceLogic.createDbEntity(testTask);
  });

  tearDown(harness.tearDown);

  /// Stores the recording, its words being [words].
  Future<void> recording(String? words) =>
      harness.persistenceLogic.createDbEntity(
        testAudioEntry.copyWith(
          entryText: words == null ? null : EntryText(plainText: words),
        ),
      );

  Future<TaskDocumentDictationOutcome> start({
    String? forTask,
    TaskDocumentRepository? store,
    JournalDb? journalDb,
  }) {
    final container = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(journalDb ?? harness.journalDb),
        taskDocumentRepositoryProvider.overrideWithValue(store ?? repository),
        subjectAgentResolverProvider.overrideWithValue(resolver),
        wakeOrchestratorProvider.overrideWithValue(orchestrator),
        domainLoggerProvider.overrideWithValue(logger),
        triggerSkillProvider.overrideWith((ref, params) async {
          transcribed.add(params);
          await transcription();
        }),
      ],
    );
    addTearDown(container.dispose);
    return container
        .read(taskDocumentDictationProvider)
        .start(
          taskId: forTask ?? taskId,
          audioId: audioId,
          title: 'Dictated document',
        );
  }

  void expectLogged(String message) => verify(
    () => logger.error(
      LogDomain.general,
      any<Object>(),
      stackTrace: any(named: 'stackTrace'),
      subDomain: 'TaskDocumentDictation',
      message: message,
    ),
  ).called(1);

  group('transcribing', () {
    test('transcribes the recording with the task as its context', () async {
      await recording('so the launch is on friday');

      await start();

      expect(transcribed.single.entityId, audioId);
      expect(transcribed.single.skillId, skillTranscribeContextId);
      expect(transcribed.single.linkedTaskId, taskId);
    });

    test('the words the transcription lands are what the document starts '
        'with, trimmed', () async {
      await recording(null);
      transcription = () => harness.persistenceLogic.updateDbEntity(
        testAudioEntry.copyWith(
          entryText: const EntryText(
            plainText: '  so the launch is on friday \n',
          ),
        ),
      );

      final outcome = await start() as TaskDocumentDictated;

      final document = (await repository.document(outcome.documentId))!;
      final version = (await repository.currentVersion(document))!;
      expect(version.data.markdown, 'so the launch is on friday');
    });

    for (final (label, words) in [
      ('no words', null),
      ('only blanks', '  \n '),
    ]) {
      test('a recording with $label starts no document', () async {
        await recording(words);

        expect(await start(), isA<TaskDocumentNotTranscribed>());
        expect(await repository.forTask(taskId), isEmpty);
      });
    }

    test('a recording that is gone starts no document', () async {
      expect(await start(), isA<TaskDocumentNotTranscribed>());
      expect(await repository.forTask(taskId), isEmpty);
    });

    test('a recording that cannot be read after transcribing starts no '
        'document, and says why in the log', () async {
      final db = MockJournalDb();
      when(() => db.journalEntityById(audioId)).thenThrow(Exception('db'));

      expect(await start(journalDb: db), isA<TaskDocumentNotTranscribed>());
      expect(await repository.forTask(taskId), isEmpty);
      expectLogged('Failed to transcribe a dictated document');
    });

    test('a transcription that throws starts no document, and says why in '
        'the log', () async {
      await recording('so the launch is on friday');
      transcription = () async => throw Exception('provider down');

      expect(await start(), isA<TaskDocumentNotTranscribed>());
      expect(await repository.forTask(taskId), isEmpty);
      expectLogged('Failed to transcribe a dictated document');
    });
  });

  group('the document', () {
    test('is on the task, under the given title, its first version the '
        "user's, naming the recording", () async {
      await recording('so the launch is on friday');

      final outcome = await start() as TaskDocumentDictated;

      final document = (await repository.forTask(taskId)).single;
      expect(document.id, outcome.documentId);
      expect(document.data.title, 'Dictated document');
      final version = (await repository.currentVersion(document))!;
      expect(version.data.number, 1);
      expect(version.data.author, TaskDocumentAuthor.user);
      expect(version.data.recordingId, audioId);
    });

    test('is not made for a task that is gone', () async {
      await recording('so the launch is on friday');

      expect(
        await start(forTask: 'no-such-task'),
        isA<TaskDocumentDictationFailed>(),
      );
    });

    test('whose first version cannot be stored is deleted again', () async {
      await recording('so the launch is on friday');
      final store = MockTaskDocumentRepository();
      final document = TaskDocumentEntry(
        meta: testTask.meta.copyWith(id: 'doc-1'),
        data: const TaskDocumentData(title: 'Dictated document'),
      );
      when(
        () => store.create(
          taskId: any(named: 'taskId'),
          title: any(named: 'title'),
        ),
      ).thenAnswer((_) async => document);
      when(
        () => store.writeVersion(
          documentId: any(named: 'documentId'),
          markdown: any(named: 'markdown'),
          author: any(named: 'author'),
          baseVersionId: any(named: 'baseVersionId'),
          recordingId: any(named: 'recordingId'),
        ),
      ).thenAnswer(
        (_) async => (status: TaskDocumentWriteStatus.failed, version: null),
      );
      when(() => store.document('doc-1')).thenAnswer((_) async => document);
      when(() => store.delete('doc-1')).thenAnswer((_) async => true);

      expect(await start(store: store), isA<TaskDocumentDictationFailed>());
      verify(() => store.delete('doc-1')).called(1);
    });

    test(
      'that someone else wrote meanwhile is kept, with what they wrote',
      () async {
        await recording('so the launch is on friday');
        final store = _storeWhoseWriteThrows();
        when(() => store.document('doc-1')).thenAnswer(
          (_) async => TaskDocumentEntry(
            meta: testTask.meta.copyWith(id: 'doc-1'),
            data: TaskDocumentData(
              title: 'Dictated document',
              current: TaskDocumentVersionRef(
                id: 'their-version',
                number: 1,
                createdAt: testTask.meta.createdAt,
              ),
            ),
          ),
        );

        expect(await start(store: store), isA<TaskDocumentDictationFailed>());
        verifyNever(() => store.delete(any()));
      },
    );

    test('whose first version throws is deleted again, and says why in the '
        'log', () async {
      await recording('so the launch is on friday');
      final store = _storeWhoseWriteThrows();
      when(() => store.delete('doc-1')).thenAnswer((_) async => true);

      expect(await start(store: store), isA<TaskDocumentDictationFailed>());
      verify(() => store.delete('doc-1')).called(1);
      expectLogged('Failed to store a dictated document');
    });

    test(
      'that cannot be deleted again is left, and says why in the log',
      () async {
        await recording('so the launch is on friday');
        final store = _storeWhoseWriteThrows();
        when(() => store.delete('doc-1')).thenThrow(Exception('disk full'));

        expect(await start(store: store), isA<TaskDocumentDictationFailed>());
        expectLogged('Failed to delete an empty dictated document');
      },
    );

    test(
      'that throws while stored is a failure, and says why in the log',
      () async {
        await recording('so the launch is on friday');
        final store = MockTaskDocumentRepository();
        when(
          () => store.create(
            taskId: any(named: 'taskId'),
            title: any(named: 'title'),
          ),
        ).thenThrow(Exception('disk full'));

        expect(await start(store: store), isA<TaskDocumentDictationFailed>());
        expectLogged('Failed to store a dictated document');
      },
    );
  });

  group("the task's agent", () {
    test("is woken to write it up, at the user's request, with the task, "
        'the recording and the document', () async {
      await recording('so the launch is on friday');
      when(
        () => resolver(taskId),
      ).thenAnswer((_) async => makeTestIdentity(agentId: 'agent-1'));

      final outcome = await start() as TaskDocumentDictated;

      expect(outcome.agentWriting, isTrue);
      verify(
        () => orchestrator.enqueueManualWake(
          agentId: 'agent-1',
          reason: WakeReason.transcriptionComplete.name,
          triggerTokens: {taskId, audioId, outcome.documentId},
          initiator: WakeInitiator.user,
        ),
      ).called(1);
    });

    test('is not there: the document stands as dictated', () async {
      await recording('so the launch is on friday');

      final outcome = await start() as TaskDocumentDictated;

      expect(outcome.agentWriting, isFalse);
      verifyNever(
        () => orchestrator.enqueueManualWake(
          agentId: any(named: 'agentId'),
          reason: any(named: 'reason'),
          triggerTokens: any(named: 'triggerTokens'),
          initiator: any(named: 'initiator'),
        ),
      );
    });

    test('the user paused is not woken: the dictation stands', () async {
      await recording('so the launch is on friday');
      when(() => resolver(taskId)).thenAnswer(
        (_) async => makeTestIdentity(lifecycle: AgentLifecycle.dormant),
      );

      final outcome = await start() as TaskDocumentDictated;

      expect(outcome.agentWriting, isFalse);
      verifyNever(
        () => orchestrator.enqueueManualWake(
          agentId: any(named: 'agentId'),
          reason: any(named: 'reason'),
          triggerTokens: any(named: 'triggerTokens'),
          initiator: any(named: 'initiator'),
        ),
      );
    });

    test('of another kind is not woken', () async {
      await recording('so the launch is on friday');
      when(() => resolver(taskId)).thenAnswer(
        (_) async => makeTestIdentity(kind: 'project_agent'),
      );

      final outcome = await start() as TaskDocumentDictated;

      expect(outcome.agentWriting, isFalse);
    });

    test(
      'that cannot be found keeps the document, and says why in the log',
      () async {
        await recording('so the launch is on friday');
        when(() => resolver(taskId)).thenThrow(Exception('agent db'));

        final outcome = await start() as TaskDocumentDictated;

        expect(outcome.agentWriting, isFalse);
        expect(await repository.document(outcome.documentId), isNotNull);
        expectLogged('Failed to wake the agent for a dictation');
      },
    );
  });
}

/// A repository that creates the document and then throws writing its
/// first version.
MockTaskDocumentRepository _storeWhoseWriteThrows() {
  final store = MockTaskDocumentRepository();
  when(
    () => store.create(
      taskId: any(named: 'taskId'),
      title: any(named: 'title'),
    ),
  ).thenAnswer(
    (_) async => TaskDocumentEntry(
      meta: testTask.meta.copyWith(id: 'doc-1'),
      data: const TaskDocumentData(title: 'Dictated document'),
    ),
  );
  when(
    () => store.writeVersion(
      documentId: any(named: 'documentId'),
      markdown: any(named: 'markdown'),
      author: any(named: 'author'),
      baseVersionId: any(named: 'baseVersionId'),
      recordingId: any(named: 'recordingId'),
    ),
  ).thenThrow(Exception('version row refused'));
  // Still empty when it is taken back.
  when(() => store.document('doc-1')).thenAnswer(
    (_) async => TaskDocumentEntry(
      meta: testTask.meta.copyWith(id: 'doc-1'),
      data: const TaskDocumentData(title: 'Dictated document'),
    ),
  );
  return store;
}
