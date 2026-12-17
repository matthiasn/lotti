import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/documents/service/task_document_summarizer.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';

void main() {
  late MockSkillInferenceRunner runner;
  late MockTaskDocumentRepository repository;
  late MockDomainLogger logger;
  late List<String> resolvedFor;
  late List<String> consentAskedFor;
  late bool automaticInference;
  ResolvedProfile? profile;

  final version = taskDocumentVersionEntry(
    number: 2,
    markdown: 'Feed the colony at noon.',
  );
  TaskDocumentEntry showing(int number) => taskDocumentEntry(
    clock: {'a': 1},
    title: 'Feeding plan',
    current: taskDocumentRef(number),
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    runner = MockSkillInferenceRunner();
    repository = MockTaskDocumentRepository();
    logger = MockDomainLogger();
    resolvedFor = [];
    consentAskedFor = [];
    automaticInference = true;
    profile = ResolvedProfile(
      thinkingModelId: 'models/thinking',
      thinkingProvider: testInferenceProvider(),
      profileId: 'profile-penguin',
    );
    when(
      () => repository.document('task-document'),
    ).thenAnswer((_) async => showing(2));
    when(
      () => repository.taskIdOf('task-document'),
    ).thenAnswer((_) async => 'task-1');
    when(
      () => repository.describe(
        documentId: any(named: 'documentId'),
        versionId: any(named: 'versionId'),
        oneLiner: any(named: 'oneLiner'),
        summary: any(named: 'summary'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => runner.summarizeTaskDocument(
        profile: any(named: 'profile'),
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
        markdown: any(named: 'markdown'),
        output: any(named: 'output'),
      ),
    ).thenAnswer(
      (_) async => (
        oneLiner: 'When the colony is fed.',
        summary: 'The colony is fed at noon.',
      ),
    );
  });

  TaskDocumentSummarizer summarizer() => TaskDocumentSummarizer(
    runner: runner,
    repository: repository,
    allowsAutomaticInference: (taskId) async {
      consentAskedFor.add(taskId);
      return automaticInference;
    },
    resolveProfile: (taskId) async {
      resolvedFor.add(taskId);
      return profile;
    },
    logger: logger,
  );

  void verifyNothingSent() => verifyNever(
    () => runner.summarizeTaskDocument(
      profile: any(named: 'profile'),
      taskId: any(named: 'taskId'),
      title: any(named: 'title'),
      markdown: any(named: 'markdown'),
      output: any(named: 'output'),
    ),
  );

  void verifyNothingStored() => verifyNever(
    () => repository.describe(
      documentId: any(named: 'documentId'),
      versionId: any(named: 'versionId'),
      oneLiner: any(named: 'oneLiner'),
      summary: any(named: 'summary'),
    ),
  );

  test("describes the version with the task's profile, from the title and "
      'the text, and stores the answer on the document', () async {
    expect(await summarizer().summarize(version), isTrue);

    // Before anything is resolved, and again right before sending.
    expect(consentAskedFor, ['task-1', 'task-1']);
    expect(resolvedFor, ['task-1']);
    verify(
      () => runner.summarizeTaskDocument(
        profile: profile!,
        taskId: 'task-1',
        title: 'Feeding plan',
        markdown: 'Feed the colony at noon.',
        // The call's cost belongs to the version it describes.
        output: const AiArtifactReference(
          type: AiArtifactType.journalEntry,
          id: 'version-2',
        ),
      ),
    ).called(1);
    verify(
      () => repository.describe(
        documentId: 'task-document',
        versionId: 'version-2',
        oneLiner: 'When the colony is fed.',
        summary: 'The colony is fed at noon.',
      ),
    ).called(1);
  });

  test('says whether the document took the description: one that moved on '
      'during the call did not', () async {
    when(
      () => repository.describe(
        documentId: any(named: 'documentId'),
        versionId: any(named: 'versionId'),
        oneLiner: any(named: 'oneLiner'),
        summary: any(named: 'summary'),
      ),
    ).thenAnswer((_) async => false);

    expect(await summarizer().summarize(version), isFalse);
  });

  group('sends nothing and stores nothing', () {
    test('for a document that is gone', () async {
      when(
        () => repository.document('task-document'),
      ).thenAnswer((_) async => null);

      expect(await summarizer().summarize(version), isFalse);
      verifyNothingSent();
      verifyNothingStored();
    });

    test('for a deleted document', () async {
      when(() => repository.document('task-document')).thenAnswer(
        (_) async => taskDocumentEntry(
          clock: {'a': 1},
          current: taskDocumentRef(2),
          deleted: true,
        ),
      );

      expect(await summarizer().summarize(version), isFalse);
      verifyNothingSent();
    });

    test('for a version the document no longer shows', () async {
      when(
        () => repository.document('task-document'),
      ).thenAnswer((_) async => showing(3));

      expect(await summarizer().summarize(version), isFalse);
      verifyNothingSent();
      verifyNothingStored();
    });

    test('for a version replaced while the profile was resolved: whether '
        'the document still shows it is read last', () async {
      var current = 2;
      when(
        () => repository.document('task-document'),
      ).thenAnswer((_) async => showing(current));
      final summarizer = TaskDocumentSummarizer(
        runner: runner,
        repository: repository,
        allowsAutomaticInference: (_) async => true,
        resolveProfile: (_) async {
          current = 3;
          return profile;
        },
        logger: logger,
      );

      expect(await summarizer.summarize(version), isFalse);
      verifyNothingSent();
      verifyNothingStored();
    });

    test("where the task's category has automatic inference off: saving a "
        'document asks for no model call', () async {
      automaticInference = false;

      expect(await summarizer().summarize(version), isFalse);
      expect(consentAskedFor, ['task-1']);
      // Not even a profile is looked up without that consent.
      expect(resolvedFor, isEmpty);
      verifyNothingSent();
      verifyNothingStored();
    });

    test('where automatic inference was switched off while the profile '
        'was resolved: the switch governs the sending', () async {
      final summarizer = TaskDocumentSummarizer(
        runner: runner,
        repository: repository,
        allowsAutomaticInference: (_) async => automaticInference,
        resolveProfile: (_) async {
          automaticInference = false;
          return profile;
        },
        logger: logger,
      );

      expect(await summarizer.summarize(version), isFalse);
      verifyNothingSent();
      verifyNothingStored();
    });

    test('for a version replaced while the switch was asked the second '
        'time: nothing is awaited between that read and the call', () async {
      var current = 2;
      var asked = 0;
      when(
        () => repository.document('task-document'),
      ).thenAnswer((_) async => showing(current));
      final summarizer = TaskDocumentSummarizer(
        runner: runner,
        repository: repository,
        allowsAutomaticInference: (_) async {
          if (++asked == 2) current = 3;
          return true;
        },
        resolveProfile: (_) async => profile,
        logger: logger,
      );

      expect(await summarizer.summarize(version), isFalse);
      expect(asked, 2);
      verifyNothingSent();
      verifyNothingStored();
    });

    test('for a document no task holds', () async {
      when(
        () => repository.taskIdOf('task-document'),
      ).thenAnswer((_) async => null);

      expect(await summarizer().summarize(version), isFalse);
      verifyNothingSent();
      expect(consentAskedFor, isEmpty);
      expect(resolvedFor, isEmpty);
    });

    test('for a task no profile drives', () async {
      profile = null;

      expect(await summarizer().summarize(version), isFalse);
      expect(resolvedFor, ['task-1']);
      verifyNothingSent();
      verifyNothingStored();
    });
  });

  test('stores nothing when the model said nothing usable', () async {
    when(
      () => runner.summarizeTaskDocument(
        profile: any(named: 'profile'),
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
        markdown: any(named: 'markdown'),
        output: any(named: 'output'),
      ),
    ).thenAnswer((_) async => (oneLiner: null, summary: null));

    expect(await summarizer().summarize(version), isFalse);
    verifyNothingStored();
  });

  test('keeps a one-liner that came without a summary', () async {
    when(
      () => runner.summarizeTaskDocument(
        profile: any(named: 'profile'),
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
        markdown: any(named: 'markdown'),
        output: any(named: 'output'),
      ),
    ).thenAnswer((_) async => (oneLiner: 'Feeding times.', summary: null));

    expect(await summarizer().summarize(version), isTrue);
    verify(
      () => repository.describe(
        documentId: 'task-document',
        versionId: 'version-2',
        oneLiner: 'Feeding times.',
      ),
    ).called(1);
  });

  test('a failed call is logged and fails nothing: the edit is already '
      'saved', () async {
    final failure = StateError('offline');
    when(
      () => runner.summarizeTaskDocument(
        profile: any(named: 'profile'),
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
        markdown: any(named: 'markdown'),
        output: any(named: 'output'),
      ),
    ).thenThrow(failure);

    expect(await summarizer().summarize(version), isFalse);

    verify(
      () => logger.error(
        LogDomain.ai,
        failure,
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'TaskDocumentSummarizer',
        message: 'describing a hand-written document version failed',
      ),
    ).called(1);
    verifyNothingStored();
  });
}
