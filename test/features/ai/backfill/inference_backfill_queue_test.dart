import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/features/ai/backfill/inference_backfill.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_detector.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_queue.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../test_utils.dart';
import 'backfill_fixtures.dart';

const _taskId = 'task-1';
const _eventId = 'event-1';

final _event = JournalEntity.event(
  meta: Metadata(
    id: _eventId,
    createdAt: testFixedDate,
    updatedAt: testFixedDate,
    dateFrom: testFixedDate,
    dateTo: testFixedDate,
  ),
  data: const EventData(
    title: 'Picnic',
    stars: 0,
    status: EventStatus.completed,
  ),
);

InferenceBackfillCandidate _candidate(
  String entryId, [
  InferenceBackfillKind kind = InferenceBackfillKind.imageAnalysis,
]) => InferenceBackfillCandidate(
  entryId: entryId,
  kind: kind,
  capturedAt: testFixedDate,
  createdAt: testFixedDate,
);

/// A handled result whose profile names [modelId], so a test can tell which
/// resolution a run was given.
AutomationResult _handled(String modelId) => AutomationResult(
  handled: true,
  skill: findBuiltInSkill(skillImageAnalysisContextId),
  resolvedProfile: ResolvedProfile(
    thinkingModelId: modelId,
    thinkingProvider: AiTestDataFactory.createTestProvider(),
  ),
);

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(_candidate('fallback'));
    registerFallbackValue(AutomationResult.notHandled);
  });

  late MockInferenceBackfillDetector detector;
  late MockProfileAutomationService automation;
  late MockSkillInferenceRunner runner;
  late MockDomainLogger logger;
  late MockJournalDb db;
  late ProviderContainer container;

  InferenceBackfillQueue queue() =>
      container.read(inferenceBackfillQueueProvider.notifier);

  setUp(() {
    detector = MockInferenceBackfillDetector();
    automation = MockProfileAutomationService();
    runner = MockSkillInferenceRunner();
    logger = MockDomainLogger();
    db = MockJournalDb();
    container = ProviderContainer(
      overrides: [
        inferenceBackfillDetectorProvider.overrideWithValue(detector),
        profileAutomationServiceProvider.overrideWithValue(automation),
        skillInferenceRunnerProvider.overrideWithValue(runner),
        domainLoggerProvider.overrideWithValue(logger),
        journalDbProvider.overrideWithValue(db),
      ],
    );
    addTearDown(container.dispose);

    when(
      () => db.journalEntityById(_taskId),
    ).thenAnswer((_) async => TestTaskFactory.create(id: _taskId));
    when(
      () => db.journalEntityById(_eventId),
    ).thenAnswer((_) async => _event);

    when(() => detector.isStillMissing(any())).thenAnswer((_) async => true);
    when(
      () => automation.tryAnalyzeImage(subjectId: any(named: 'subjectId')),
    ).thenAnswer((_) async => _handled('vision-model'));
    when(
      () => runner.runImageAnalysis(
        imageEntryId: any(named: 'imageEntryId'),
        automationResult: any(named: 'automationResult'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((_) async {});
  });

  void verifySkipped(String reason) => verify(
    () => logger.log(
      LogDomain.ai,
      any(that: contains(reason)),
      subDomain: 'inferenceBackfill',
    ),
  ).called(1);

  test('runs an accepted image analysis in task context with the model the '
      'task resolves to', () async {
    final result = _handled('vision-model');
    when(
      () => automation.tryAnalyzeImage(subjectId: _taskId),
    ).thenAnswer((_) async => result);

    expect(
      queue().enqueue(subjectId: _taskId, candidate: _candidate('img')),
      isTrue,
    );
    await queue().idle;

    verify(
      () => runner.runImageAnalysis(
        imageEntryId: 'img',
        automationResult: result,
        linkedTaskId: _taskId,
      ),
    ).called(1);
    expect(container.read(inferenceBackfillQueueProvider), isEmpty);
  });

  test('runs transcription and summaries through their own runs', () async {
    final transcription = _handled('speech-model');
    final summary = _handled('thinking-model');
    when(
      () => automation.tryTranscribe(subjectId: _taskId),
    ).thenAnswer((_) async => transcription);
    when(
      () => automation.trySummarizeAudio(subjectId: _taskId),
    ).thenAnswer((_) async => summary);
    when(
      () => runner.runTranscription(
        audioEntryId: any(named: 'audioEntryId'),
        automationResult: any(named: 'automationResult'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => runner.runAudioSummary(
        audioEntryId: any(named: 'audioEntryId'),
        automationResult: any(named: 'automationResult'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((_) async {});

    queue()
      ..enqueue(
        subjectId: _taskId,
        candidate: _candidate('rec', InferenceBackfillKind.transcription),
      )
      ..enqueue(
        subjectId: _taskId,
        candidate: _candidate('long', InferenceBackfillKind.audioSummary),
      );
    await queue().idle;

    verify(
      () => runner.runTranscription(
        audioEntryId: 'rec',
        automationResult: transcription,
        linkedTaskId: _taskId,
      ),
    ).called(1);
    verify(
      () => runner.runAudioSummary(
        audioEntryId: 'long',
        automationResult: summary,
        linkedTaskId: _taskId,
      ),
    ).called(1);
  });

  test(
    'an event frames its photo but is never passed as the task of a recording',
    () async {
      final transcription = _handled('speech-model');
      when(
        () => automation.tryTranscribe(subjectId: _eventId),
      ).thenAnswer((_) async => transcription);
      when(
        () => runner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((_) async {});

      queue()
        ..enqueue(subjectId: _eventId, candidate: _candidate('photo'))
        ..enqueue(
          subjectId: _eventId,
          candidate: _candidate('memo', InferenceBackfillKind.transcription),
        );
      await queue().idle;

      verify(
        () => automation.tryAnalyzeImage(subjectId: _eventId),
      ).called(1);
      verify(
        () => runner.runImageAnalysis(
          imageEntryId: 'photo',
          automationResult: any(named: 'automationResult'),
          linkedTaskId: _eventId,
        ),
      ).called(1);
      verify(
        () => runner.runTranscription(
          audioEntryId: 'memo',
          automationResult: transcription,
          // ignore: avoid_redundant_argument_values
          linkedTaskId: null,
        ),
      ).called(1);
    },
  );

  group('enqueueAllMissing', () {
    test('queues every candidate the scan finds, without asking', () async {
      when(() => detector.scan(_eventId, includePrivate: true)).thenAnswer(
        (_) async => InferenceBackfillScan(
          candidates: [_candidate('a'), _candidate('b')],
          watchedIds: const {_eventId, 'a', 'b'},
        ),
      );

      await queue().enqueueAllMissing(_eventId);
      await queue().idle;

      for (final id in ['a', 'b']) {
        verify(
          () => runner.runImageAnalysis(
            imageEntryId: id,
            automationResult: any(named: 'automationResult'),
            linkedTaskId: _eventId,
          ),
        ).called(1);
      }
    });

    test('a catch-up replayed while the first is queued — the category set '
        'twice in a row — runs each photo once', () async {
      when(() => detector.scan(_eventId, includePrivate: true)).thenAnswer(
        (_) async => InferenceBackfillScan(
          candidates: [_candidate('a')],
          watchedIds: const {_eventId, 'a'},
        ),
      );
      // Once its analysis has run, the photo is no longer missing one.
      var analysed = false;
      when(
        () => detector.isStillMissing(any()),
      ).thenAnswer((_) async => !analysed);
      when(
        () => runner.runImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((_) async {
        analysed = true;
      });

      await queue().enqueueAllMissing(_eventId);
      await queue().enqueueAllMissing(_eventId);
      await queue().idle;

      verify(
        () => runner.runImageAnalysis(
          imageEntryId: 'a',
          automationResult: any(named: 'automationResult'),
          linkedTaskId: _eventId,
        ),
      ).called(1);
    });

    test('with an entry, queues that entry alone', () async {
      when(() => detector.scan(_eventId, includePrivate: true)).thenAnswer(
        (_) async => InferenceBackfillScan(
          candidates: [_candidate('a'), _candidate('b')],
          watchedIds: const {_eventId, 'a', 'b'},
        ),
      );

      await queue().enqueueAllMissing(_eventId, entryId: 'b');
      await queue().idle;

      verify(
        () => runner.runImageAnalysis(
          imageEntryId: 'b',
          automationResult: any(named: 'automationResult'),
          linkedTaskId: _eventId,
        ),
      ).called(1);
      verifyNever(
        () => runner.runImageAnalysis(
          imageEntryId: 'a',
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      );
    });

    test('an event without photos queues nothing', () async {
      when(
        () => detector.scan(_eventId, includePrivate: true),
      ).thenAnswer((_) async => InferenceBackfillScan.empty);

      await queue().enqueueAllMissing(_eventId);
      await queue().idle;

      expect(container.read(inferenceBackfillQueueProvider), isEmpty);
      verifyNever(
        () => runner.runImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      );
    });

    test('logs a failed scan instead of throwing', () async {
      when(() => detector.scan(_eventId, includePrivate: true))
          .thenThrow(StateError('db closed'));

      await queue().enqueueAllMissing(_eventId);

      verify(
        () => logger.error(
          LogDomain.ai,
          any<Object>(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'inferenceBackfill',
        ),
      ).called(1);
      expect(container.read(inferenceBackfillQueueProvider), isEmpty);
    });
  });

  test('accept-all queues every suggestion and runs them one at a time, in '
      'order', () async {
    final releases = <String, Completer<void>>{};
    final started = <String>[];
    when(
      () => runner.runImageAnalysis(
        imageEntryId: any(named: 'imageEntryId'),
        automationResult: any(named: 'automationResult'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((invocation) {
      final id = invocation.namedArguments[#imageEntryId] as String;
      started.add(id);
      return (releases[id] = Completer<void>()).future;
    });

    for (final id in ['a', 'b', 'c']) {
      queue().enqueue(subjectId: _taskId, candidate: _candidate(id));
    }
    expect(container.read(inferenceBackfillQueueProvider), {
      'imageAnalysis:a',
      'imageAnalysis:b',
      'imageAnalysis:c',
    });

    await pumpEventQueue();
    expect(started, ['a'], reason: 'b and c wait for a');

    releases['a']!.complete();
    await pumpEventQueue();
    expect(started, ['a', 'b']);
    expect(container.read(inferenceBackfillQueueProvider), {
      'imageAnalysis:b',
      'imageAnalysis:c',
    });

    releases['b']!.complete();
    await pumpEventQueue();
    releases['c']!.complete();
    await queue().idle;

    expect(started, ['a', 'b', 'c']);
    expect(container.read(inferenceBackfillQueueProvider), isEmpty);
  });

  test('accepting a queued suggestion again does not run it twice', () async {
    expect(
      queue().enqueue(subjectId: _taskId, candidate: _candidate('img')),
      isTrue,
    );
    expect(
      queue().enqueue(subjectId: _taskId, candidate: _candidate('img')),
      isFalse,
    );
    await queue().idle;

    verify(
      () => runner.runImageAnalysis(
        imageEntryId: 'img',
        automationResult: any(named: 'automationResult'),
        linkedTaskId: _taskId,
      ),
    ).called(1);
  });

  test(
    'resolves the model when the job runs, not when it was accepted',
    () async {
      final first = Completer<void>();
      when(
        () => runner.runImageAnalysis(
          imageEntryId: 'a',
          automationResult: any(named: 'automationResult'),
          linkedTaskId: _taskId,
        ),
      ).thenAnswer((_) => first.future);

      queue()
        ..enqueue(subjectId: _taskId, candidate: _candidate('a'))
        ..enqueue(subjectId: _taskId, candidate: _candidate('b'));
      await pumpEventQueue();

      // The task's profile changes while b waits its turn.
      final switched = _handled('new-vision-model');
      when(
        () => automation.tryAnalyzeImage(subjectId: _taskId),
      ).thenAnswer((_) async => switched);
      first.complete();
      await queue().idle;

      verify(
        () => runner.runImageAnalysis(
          imageEntryId: 'b',
          automationResult: switched,
          linkedTaskId: _taskId,
        ),
      ).called(1);
    },
  );

  for (final (kind, runningType) in [
    (InferenceBackfillKind.imageAnalysis, AiResponseType.imageAnalysis),
    (InferenceBackfillKind.transcription, AiResponseType.audioTranscription),
    (InferenceBackfillKind.audioSummary, AiResponseType.audioTranscription),
  ]) {
    test('skips ${kind.name} while ${runningType.name} is already running for '
        'the entry', () async {
      final status = (id: 'entry', aiResponseType: runningType);
      final keepAlive = container.listen(
        inferenceStatusControllerProvider(status),
        (_, _) {},
      );
      addTearDown(keepAlive.close);
      container
          .read(inferenceStatusControllerProvider(status).notifier)
          .setStatus(InferenceStatus.running);

      queue().enqueue(subjectId: _taskId, candidate: _candidate('entry', kind));
      await queue().idle;

      verifySkipped('already running');
      verifyNever(() => detector.isStillMissing(any()));
      expect(container.read(inferenceBackfillQueueProvider), isEmpty);
    });
  }

  test('skips an entry whose inference landed after it was offered', () async {
    when(() => detector.isStillMissing(any())).thenAnswer((_) async => false);

    queue().enqueue(subjectId: _taskId, candidate: _candidate('img'));
    await queue().idle;

    verifySkipped('no longer missing');
    verifyNever(
      () => automation.tryAnalyzeImage(subjectId: any(named: 'subjectId')),
    );
  });

  test('runs nothing once automation stops handling it — e.g. the category '
      'switched automatic inference off', () async {
    when(
      () => automation.tryAnalyzeImage(subjectId: _taskId),
    ).thenAnswer((_) async => AutomationResult.notHandled);

    queue().enqueue(subjectId: _taskId, candidate: _candidate('img'));
    await queue().idle;

    verifySkipped('no longer handles it');
    verifyNever(
      () => runner.runImageAnalysis(
        imageEntryId: any(named: 'imageEntryId'),
        automationResult: any(named: 'automationResult'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    );
  });

  test('a failing job is logged and the queue carries on', () async {
    final failure = StateError('provider down');
    when(
      () => runner.runImageAnalysis(
        imageEntryId: 'a',
        automationResult: any(named: 'automationResult'),
        linkedTaskId: _taskId,
      ),
    ).thenAnswer((_) async => throw failure);

    queue()
      ..enqueue(subjectId: _taskId, candidate: _candidate('a'))
      ..enqueue(subjectId: _taskId, candidate: _candidate('b'));
    await queue().idle;

    verify(
      () => logger.error(
        LogDomain.ai,
        failure,
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'inferenceBackfill',
      ),
    ).called(1);
    verify(
      () => runner.runImageAnalysis(
        imageEntryId: 'b',
        automationResult: any(named: 'automationResult'),
        linkedTaskId: _taskId,
      ),
    ).called(1);
    expect(container.read(inferenceBackfillQueueProvider), isEmpty);
  });

  test('inferenceBackfillDetectorProvider scans through the app journal and '
      'automation service', () async {
    final db = MockJournalDb();
    final service = MockProfileAutomationService();
    final wired = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(db),
        profileAutomationServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(wired.dispose);
    when(
      () => db.journalEntityById(_taskId),
    ).thenAnswer((_) async => TestTaskFactory.create(id: _taskId));
    when(
      () => db.getLinkedEntities(_taskId),
    ).thenAnswer((_) async => [backfillImage(id: 'img')]);
    when(
      () => db.getBulkLinkedEntitiesIncludingPrivate({'img'}),
    ).thenAnswer((_) async => const {});
    when(
      () => service.hasAutomatedSkillType(
        subjectId: _taskId,
        skillType: InferenceBackfillKind.imageAnalysis.skillType,
      ),
    ).thenAnswer((_) async => true);

    final scan = await wired
        .read(inferenceBackfillDetectorProvider)
        .scan(
          _taskId,
        );

    expect(scan.candidates.map((c) => c.entryId), ['img']);
  });

  group('an event given its category late, against a real database', () {
    const category = 'cat-late';
    late JournalDb realDb;
    late MockProfileAutomationResolver resolver;
    late MockSkillInferenceRunner realRunner;
    late ProviderContainer wired;

    InferenceBackfillQueue wiredQueue() =>
        wired.read(inferenceBackfillQueueProvider.notifier);

    Future<void> put(JournalEntity entity, {String? linkedFrom}) async {
      await realDb.upsertJournalDbEntity(toDbEntity(entity));
      if (linkedFrom == null) return;
      await realDb.upsertEntryLink(
        EntryLink.basic(
          id: 'link-${entity.meta.id}',
          fromId: linkedFrom,
          toId: entity.meta.id,
          createdAt: testFixedDate,
          updatedAt: testFixedDate,
          vectorClock: null,
        ),
      );
    }

    /// The category, its automatic-inference switch at [automatic].
    Future<void> fileIn({required bool? automatic}) =>
        realDb.upsertCategoryDefinition(
          categoryMindfulness.copyWith(
            id: category,
            automaticInferenceEnabled: automatic,
          ),
        );

    /// The event's profile automates image analysis and transcription.
    void profileAutomatesBoth() {
      when(() => resolver.resolveForSubject(_eventId)).thenAnswer(
        (_) async => ResolvedProfile(
          thinkingModelId: 'thinking-model',
          thinkingProvider: AiTestDataFactory.createTestProvider(),
          imageRecognitionModelId: 'vision-model',
          imageRecognitionProvider: AiTestDataFactory.createTestProvider(),
          transcriptionModelId: 'speech-model',
          transcriptionProvider: AiTestDataFactory.createTestProvider(),
          skillAssignments: const [
            SkillAssignment(skillId: skillImageAnalysisId, automate: true),
            SkillAssignment(skillId: skillTranscribeId, automate: true),
          ],
        ),
      );
    }

    void verifyNothingRan() {
      verifyNever(
        () => realRunner.runImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      );
      verifyNever(
        () => realRunner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      );
    }

    setUp(() async {
      realDb = JournalDb(inMemoryDatabase: true);
      await initConfigFlags(realDb, inMemoryDatabase: true);
      resolver = MockProfileAutomationResolver();
      realRunner = MockSkillInferenceRunner();
      final aiConfig = MockAiConfigRepository();
      // No profile beyond what a test gives the event, and no Settings
      // default or category profile to transcribe through instead.
      when(
        () => resolver.resolveForSubject(any()),
      ).thenAnswer((_) async => null);
      when(
        () => resolver.resolveAutomationFallbacks(any()),
      ).thenAnswer((_) async => const []);
      when(() => resolver.categoryOfSubject(any())).thenAnswer(
        (_) async => category,
      );
      when(
        () => resolver.resolveTranscriptionProfile(
          categoryId: any(named: 'categoryId'),
          subjectId: any(named: 'subjectId'),
        ),
      ).thenAnswer((_) async => null);
      when(resolver.resolveDefaultProfile).thenAnswer((_) async => null);
      when(
        () => realRunner.runImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((invocation) async {
        // What the run leaves: an analysis linked from the photo.
        await put(
          backfillResponse(AiResponseType.imageAnalysis, id: 'analysis'),
          linkedFrom: invocation.namedArguments[#imageEntryId] as String,
        );
      });
      when(
        () => realRunner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((invocation) async {
        // What the run leaves: the memo's transcript.
        await put(
          backfillAudio(
            id: invocation.namedArguments[#audioEntryId] as String,
            transcript: longTranscript,
          ),
        );
      });
      wired = ProviderContainer(
        overrides: [
          journalDbProvider.overrideWithValue(realDb),
          profileAutomationResolverProvider.overrideWithValue(resolver),
          aiConfigRepositoryProvider.overrideWithValue(aiConfig),
          skillInferenceRunnerProvider.overrideWithValue(realRunner),
          domainLoggerProvider.overrideWithValue(logger),
        ],
      );

      // What the category move leaves: the event, its note, photo and voice
      // memo — the memo marked private while private entries are hidden —
      // all in the category, the media never analysed or transcribed.
      JournalEntity filed(JournalEntity entity, {bool private = false}) =>
          entity.copyWith(
            meta: entity.meta.copyWith(categoryId: category, private: private),
          );
      await put(filed(_event));
      await put(
        filed(
          testTextEntryNoGeo.copyWith(
            meta: testTextEntryNoGeo.meta.copyWith(id: 'note'),
          ),
        ),
        linkedFrom: _eventId,
      );
      await put(filed(backfillImage(id: 'photo')), linkedFrom: _eventId);
      await put(
        filed(backfillAudio(id: 'memo'), private: true),
        linkedFrom: _eventId,
      );
      final shown = await realDb.getConfigFlagByName(privateFlag);
      await realDb.upsertConfigFlag(shown!.copyWith(status: false));
    });

    tearDown(() async {
      wired.dispose();
      await realDb.close();
    });

    test('analyses the photo and transcribes the memo, each once however '
        'often it is caught up', () async {
      await fileIn(automatic: true);
      profileAutomatesBoth();

      await wiredQueue().enqueueAllMissing(_eventId);
      await wiredQueue().enqueueAllMissing(_eventId);
      await wiredQueue().idle;
      await wiredQueue().enqueueAllMissing(_eventId);
      await wiredQueue().idle;

      verify(
        () => realRunner.runImageAnalysis(
          imageEntryId: 'photo',
          automationResult: any(named: 'automationResult'),
          linkedTaskId: _eventId,
        ),
      ).called(1);
      verify(
        () => realRunner.runTranscription(
          audioEntryId: 'memo',
          automationResult: any(named: 'automationResult'),
          // ignore: avoid_redundant_argument_values
          linkedTaskId: null,
        ),
      ).called(1);
    });

    for (final automatic in [false, null]) {
      test('runs nothing while the category has automatic inference '
          '${automatic == null ? 'unset' : 'off'}', () async {
        await fileIn(automatic: automatic);
        profileAutomatesBoth();

        await wiredQueue().enqueueAllMissing(_eventId);
        await wiredQueue().idle;

        verifyNothingRan();
        verifyNever(() => resolver.resolveForSubject(any()));
      });
    }

    test('a private photo already analysed — its analysis private too, while '
        'private entries are hidden — is not analysed again', () async {
      await fileIn(automatic: true);
      profileAutomatesBoth();
      final photo = await realDb.journalEntityById('photo');
      await put(
        photo!.copyWith(meta: photo.meta.copyWith(private: true)),
      );
      final analysis = backfillResponse(
        AiResponseType.imageAnalysis,
        id: 'earlier-analysis',
      );
      await put(
        analysis.copyWith(meta: analysis.meta.copyWith(private: true)),
        linkedFrom: 'photo',
      );

      await wiredQueue().enqueueAllMissing(_eventId);
      await wiredQueue().idle;

      verifyNever(
        () => realRunner.runImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      );
      // The memo, private and never transcribed, still catches up.
      verify(
        () => realRunner.runTranscription(
          audioEntryId: 'memo',
          automationResult: any(named: 'automationResult'),
          // ignore: avoid_redundant_argument_values
          linkedTaskId: null,
        ),
      ).called(1);
    });

    test('runs nothing when no profile automates either', () async {
      await fileIn(automatic: true);

      await wiredQueue().enqueueAllMissing(_eventId);
      await wiredQueue().idle;

      verifyNothingRan();
    });
  });
}
