import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/helpers/profile_automation_resolver.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/person_recording_summarizer.dart';
import 'package:lotti/providers/service_providers.dart' show journalDbProvider;
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../test_data/transcript_corrections.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_utils.dart';

/// One run of [CheckInTranscriptionService.transcribe] under fake time.
///
/// Wraps the whole call so no test ever waits on a real timer: [settle]
/// advances the clock, and [result]/[isDone] report where the wait got to.
class _Run {
  new(this._async, this._updates, this._wait) {
    _wait.result.then((value) {
      _isDone = true;
      _result = value;
    });
  }

  final FakeAsync _async;
  final StreamController<Set<String>> _updates;
  final CheckInTranscriptWait _wait;
  var _isDone = false;
  String? _result;

  bool get isDone => _isDone;
  String? get result => _result;
  bool get hasListener => _updates.hasListener;

  void cancel() {
    _wait.cancel();
    settle();
  }

  void notify(Set<String> affectedIds) {
    _updates.add(affectedIds);
    settle();
  }

  void failNotifications() {
    _updates.addError(StateError('notification stream failed'));
    settle();
  }

  void closeNotifications() {
    _updates.close().ignore();
    settle();
  }

  void settle([Duration by = Duration.zero]) {
    _async
      ..elapse(by)
      ..flushMicrotasks();
  }
}

void main() {
  late MockJournalDb journalDb;
  late MockRelationshipRepository relationships;
  late MockProfileAutomationResolver resolver;
  late ResolvedProfile defaultProfile;
  late MockSkillInferenceRunner runner;
  late MockDomainLogger logger;

  /// Verifies the service reported exactly one [T] failure as [message].
  void verifyLoggedError<T>(String message) => verify(
    () => logger.error(
      LogDomain.speech,
      any<Object>(that: isA<T>()),
      stackTrace: any(named: 'stackTrace', that: isNotNull),
      subDomain: 'CheckInTranscriptionService',
      message: message,
    ),
  ).called(1);

  const audioEntryId = 'audio-1';
  final personId = testRelationship.id;

  JournalAudio audioWith(String? transcript) => testAudioEntry.copyWith(
    entryText: transcript == null ? null : EntryText(plainText: transcript),
  );

  void stubEntity(JournalEntity? entity) {
    when(
      () => journalDb.journalEntityById(audioEntryId),
    ).thenAnswer((_) async => entity);
  }

  /// Runs [body] against a service whose stream lives inside the fake zone —
  /// a controller built outside it would never settle under `fakeAsync`.
  ///
  /// With [watchOnly] the wait comes from `watch` — listening, no request.
  void withRun(
    void Function(_Run run) body, {
    bool watchOnly = false,
    bool summarize = false,
    PersonRecordingSummarizer? summarizer,
  }) {
    fakeAsync((async) {
      final updates = StreamController<Set<String>>.broadcast();
      final notifications = MockUpdateNotifications();
      when(
        () => notifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      final service = CheckInTranscriptionService(
        journalDb,
        notifications,
        resolver,
        runner,
        relationships,
        logger,
        summarizer,
      );

      final wait = watchOnly
          ? service.watch(audioEntryId: audioEntryId)
          : service.transcribe(
              audioEntryId: audioEntryId,
              relationshipId: personId,
              summarize: summarize,
            );
      final run = _Run(async, updates, wait)..settle();
      body(run);
      // Drain the deadline so fakeAsync does not report a pending timer.
      run.settle(checkInTranscriptTimeout);
      updates.close().ignore();
    });
  }

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(AutomationResult.notHandled);
    registerFallbackValue(SkillType.transcription);
  });

  ResolvedProfile profile({bool model = true, bool provider = true}) =>
      ResolvedProfile(
        thinkingModelId: 'thinking-model',
        thinkingProvider: testInferenceProvider(),
        transcriptionModelId: model ? 'selected-transcription-model' : null,
        transcriptionProvider: provider ? testInferenceProvider() : null,
      );

  /// What [ProfileAutomationResolver.resolveTranscriptionProfile] answers —
  /// for any category; which category was asked is verified where it matters.
  void stubResolved(ResolvedProfile? value) {
    when(
      () => resolver.resolveTranscriptionProfile(
        categoryId: any(named: 'categoryId'),
        subjectId: any(named: 'subjectId'),
      ),
    ).thenAnswer((_) async => value);
  }

  /// Every People request names the person as the subject, so the rule asks
  /// their agent's profile before their category's and the default.
  void verifyResolvedFor(String? categoryId, {int times = 1}) => verify(
    () => resolver.resolveTranscriptionProfile(
      subjectId: personId,
      categoryId: categoryId,
    ),
  ).called(times);

  setUp(() {
    logger = MockDomainLogger();
    journalDb = MockJournalDb();
    relationships = MockRelationshipRepository();
    when(
      () => relationships.touchCheckInsHolding(any()),
    ).thenAnswer((_) async {});
    resolver = MockProfileAutomationResolver();
    defaultProfile = profile();
    runner = MockSkillInferenceRunner();
    when(
      () => runner.runTranscription(
        audioEntryId: any(named: 'audioEntryId'),
        automationResult: any(named: 'automationResult'),
        linkedTaskId: any(named: 'linkedTaskId'),
        overrideModelId: any(named: 'overrideModelId'),
        geminiThinkingMode: any(named: 'geminiThinkingMode'),
        onError: any(named: 'onError'),
        knownTerms: any(named: 'knownTerms'),
      ),
    ).thenAnswer((_) async {});
    stubResolved(defaultProfile);
    stubEntity(audioWith(null));
    when(
      () => journalDb.journalEntityById(personId),
    ).thenAnswer((_) async => null);
    when(() => journalDb.getRelationships()).thenAnswer((_) async => []);
  });

  test('notification stream failure ends the transcript wait', () {
    withRun((run) {
      run.failNotifications();
      expect(run.isDone, isTrue);
      expect(run.result, isNull);
      expect(run.hasListener, isFalse);
    }, watchOnly: true);
    verifyLoggedError<StateError>('Check-in transcript notifications failed');
  });

  test('closed notification stream ends the transcript wait', () {
    withRun((run) {
      run.closeNotifications();
      expect(run.isDone, isTrue);
      expect(run.result, isNull);
      expect(run.hasListener, isFalse);
    }, watchOnly: true);
  });

  test('database read failure ends the wait without an unhandled error', () {
    when(() => journalDb.journalEntityById(audioEntryId)).thenAnswer(
      (_) async => throw StateError('database closed'),
    );
    withRun((run) {
      expect(run.isDone, isTrue);
      expect(run.result, isNull);
      expect(run.hasListener, isFalse);
    }, watchOnly: true);
    verifyLoggedError<StateError>('Could not read the check-in transcript');
  });

  group('transcript already present', () {
    test('resolves on the first read, with no notification', () {
      stubEntity(audioWith('We talked about her job search.'));

      withRun((run) {
        expect(run.isDone, isTrue);
        expect(run.result, 'We talked about her job search.');
      });
    });

    test('trims surrounding whitespace', () {
      stubEntity(audioWith('  padded transcript \n'));

      withRun((run) => expect(run.result, 'padded transcript'));
    });
  });

  group('transcript arrives later', () {
    // A take put back by Undo: its request is still running, so a second
    // one would run inference twice.
    test('watch listens for the words without asking for them', () {
      withRun((run) {
        expect(run.isDone, isFalse);
        stubEntity(audioWith('Late transcript.'));
        run.notify({audioEntryId});
        expect(run.result, 'Late transcript.');
      }, watchOnly: true);
      verifyNever(
        () => runner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
          overrideModelId: any(named: 'overrideModelId'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          onError: any(named: 'onError'),
          knownTerms: any(named: 'knownTerms'),
        ),
      );
    });

    test('resolves on a notification carrying the entry id', () {
      withRun((run) {
        expect(run.isDone, isFalse, reason: 'nothing written yet');

        stubEntity(audioWith('Late transcript.'));
        run.notify({audioEntryId});

        expect(run.result, 'Late transcript.');
      }, watchOnly: true);
    });

    // Every entity write notifies; only this entry's writes are worth a read.
    test('ignores notifications for other entries', () {
      var reads = 0;
      when(() => journalDb.journalEntityById(audioEntryId)).thenAnswer((
        _,
      ) async {
        reads++;
        return audioWith(null);
      });

      withRun((run) {
        final before = reads;
        run.notify({'someone-else'});

        expect(run.isDone, isFalse);
        expect(reads, before, reason: 'another entry changed, not this one');
      }, watchOnly: true);
    });
  });

  group('nothing to offer', () {
    // The audio entry's own creation notification fires before any run; an
    // empty entryText must not be mistaken for a finished transcription.
    test('an empty transcript reads as not-yet', () {
      stubEntity(audioWith('   '));

      withRun((run) {
        run.notify({audioEntryId});

        expect(run.isDone, isFalse);
      }, watchOnly: true);
    });

    test('an entry that is not audio never resolves a transcript', () {
      stubEntity(testTask);

      withRun((run) => expect(run.isDone, isFalse), watchOnly: true);
    });

    test('an entry that vanished never resolves a transcript', () {
      stubEntity(null);

      withRun((run) => expect(run.isDone, isFalse), watchOnly: true);
    });
  });

  group('timeout', () {
    test('gives up only once the whole wait has elapsed', () {
      withRun((run) {
        run.settle(checkInTranscriptTimeout - const Duration(seconds: 1));
        expect(run.isDone, isFalse, reason: 'still within the wait');

        run.settle(const Duration(seconds: 2));
        expect(run.isDone, isTrue);
        expect(run.result, isNull);
      }, watchOnly: true);
    });

    test('waits five minutes by default', () {
      expect(checkInTranscriptTimeout, const Duration(minutes: 5));
    });
  });

  group('subscription hygiene', () {
    // The sheet can be opened and dismissed repeatedly; a leaked listener
    // would keep reading the database for every entry write in the session.
    test('detaches its listener once a transcript resolves', () {
      stubEntity(audioWith('done'));

      withRun((run) => expect(run.hasListener, isFalse));
    });

    test('detaches its listener when the wait times out', () {
      withRun((run) {
        expect(run.hasListener, isTrue, reason: 'still waiting');

        run.settle(checkInTranscriptTimeout);

        expect(run.hasListener, isFalse);
      }, watchOnly: true);
    });
  });

  group('provider', () {
    test('builds the service from the journal db and the update bus', () async {
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);

      final container = ProviderContainer(
        overrides: withServiceOverrides([
          journalDbProvider.overrideWithValue(journalDb),
          profileAutomationResolverProvider.overrideWithValue(resolver),
          skillInferenceRunnerProvider.overrideWithValue(runner),
          relationshipRepositoryProvider.overrideWithValue(relationships),
        ]),
      );
      addTearDown(container.dispose);

      expect(
        await container
            .read(checkInTranscriptionServiceProvider)
            .canTranscribe(relationshipId: personId),
        isTrue,
      );
    });
  });

  group('profile routing', () {
    test(
      'asks the transcription rule for the person and their category — the '
      "person's agent first, so a person filed under a category is never "
      'sent past either to the default',
      () {
        when(() => journalDb.journalEntityById(personId)).thenAnswer(
          (_) async => testRelationship.copyWith(
            meta: testRelationship.meta.copyWith(categoryId: 'people'),
          ),
        );

        withRun((run) {
          verifyResolvedFor('people');
          verifyNoMoreInteractions(resolver);
          verify(
            () => logger.log(
              LogDomain.speech,
              'transcribing ${DomainLogger.sanitizeId(audioEntryId)} through '
              'profile ${DomainLogger.sanitizeId('')} (category '
              '${DomainLogger.sanitizeId('people')})',
              subDomain: 'CheckInTranscriptionService',
            ),
          ).called(1);
        });
      },
    );

    test(
      'runs only the resolved transcription slot, as a manual request',
      () {
        withRun((run) {
          // The person cannot be read here, so no category is asked for and
          // the resolver falls to the Settings default.
          verifyResolvedFor(null);
          verifyNoMoreInteractions(resolver);
          final request =
              verify(
                    () => runner.runTranscription(
                      audioEntryId: audioEntryId,
                      automationResult: captureAny(named: 'automationResult'),
                      onError: any(named: 'onError'),
                    ),
                  ).captured.single
                  as AutomationResult;
          expect(request.resolvedProfile, same(defaultProfile));
          expect(request.skill!.id, skillTranscribeContextId);
          expect(
            request.skillAssignment,
            isNull,
            reason: 'A manual check-in must not start automated summary skills',
          );
          expect(
            run.result,
            isNull,
            reason: 'a run that left no words ends the wait at once',
          );
          expect(run.isDone, isTrue);
        });
      },
    );

    test("corrects against the person's names and their category", () {
      final frida = testRelationship.copyWith(
        meta: testRelationship.meta.copyWith(categoryId: 'penguin-operations'),
        data: testRelationship.data.copyWith(
          title: 'Frida Kjellsen',
          knownTerms: const ['Wanja'],
        ),
      );
      final crewmate = testRelationship.copyWith(
        meta: testRelationship.meta.copyWith(
          id: 'crewmate',
          categoryId: 'penguin-operations',
        ),
        data: testRelationship.data.copyWith(title: 'Pingo Floe'),
      );
      when(
        () => journalDb.journalEntityById(personId),
      ).thenAnswer((_) async => frida);
      when(
        () => journalDb.getRelationships(),
      ).thenAnswer((_) async => [frida, crewmate]);

      withRun((run) {
        final captured = verify(
          () => runner.runTranscription(
            audioEntryId: audioEntryId,
            automationResult: any(named: 'automationResult'),
            onError: any(named: 'onError'),
            knownTerms: captureAny(named: 'knownTerms'),
          ),
        ).captured;
        expect(captured.single, ['Frida Kjellsen', 'Wanja', 'Pingo Floe']);
      });
    });

    // Terms only sharpen the words; failing to read them must never cost
    // the transcript itself.
    test('still transcribes when the person cannot be read', () {
      when(
        () => journalDb.journalEntityById(personId),
      ).thenAnswer((_) async => throw StateError('database closed'));

      withRun((run) {
        final captured = verify(
          () => runner.runTranscription(
            audioEntryId: audioEntryId,
            automationResult: any(named: 'automationResult'),
            onError: any(named: 'onError'),
            knownTerms: captureAny(named: 'knownTerms'),
          ),
        ).captured;
        expect(captured.single, isEmpty);
        expect(run.result, isNull, reason: 'the run left no words');
        // An unreadable person is filed under no category: the default
        // still transcribes.
        verifyResolvedFor(null);
      });
      verifyLoggedError<StateError>(
        'Could not read known terms for ${DomainLogger.sanitizeId(personId)}',
      );
      verifyLoggedError<StateError>(
        'Could not read the category of ${DomainLogger.sanitizeId(personId)}',
      );
    });

    // Words that arrive after the check-in was saved are new evidence: the
    // check-in holding the recording is saved again so its briefing goes
    // stale — whether or not anyone is still waiting in the composer.
    test('a landed transcript marks the check-in holding it as changed', () {
      stubEntity(audioWith('Pip hauled the krill.'));

      withRun((run) {
        verify(
          () => relationships.touchCheckInsHolding(audioEntryId),
        ).called(1);
      });
    });

    // CodeRabbit review on #4347: the runner writes nothing for an empty
    // response, so a run ending without an error is no proof of words.
    group("a check-in's recording, once its words are in", () {
      late MockPersonRecordingSummarizer summarizer;

      setUp(() {
        summarizer = MockPersonRecordingSummarizer();
        when(
          () => summarizer.summarize(
            person: any(named: 'person'),
            audioId: any(named: 'audioId'),
            transcript: any(named: 'transcript'),
          ),
        ).thenAnswer((_) async => true);
        stubEntity(audioWith('Pip hauled the krill.'));
      });

      test('is summarized for the person when the caller asks', () {
        when(
          () => journalDb.journalEntityById(personId),
        ).thenAnswer((_) async => testRelationship);

        withRun(
          (run) {
            verify(
              () => summarizer.summarize(
                person: testRelationship,
                audioId: audioEntryId,
                transcript: 'Pip hauled the krill.',
              ),
            ).called(1);
          },
          summarize: true,
          summarizer: summarizer,
        );
      });

      test('a summary that fails is logged on its own; the words still '
          'reach the wait', () {
        when(
          () => journalDb.journalEntityById(personId),
        ).thenThrow(StateError('database locked'));

        withRun(
          (run) {
            expect(run.result, 'Pip hauled the krill.');
            verify(
              () => logger.error(
                LogDomain.speech,
                any<Object>(),
                stackTrace: any<StackTrace?>(named: 'stackTrace'),
                subDomain: any<String>(named: 'subDomain'),
                message: any<String>(
                  named: 'message',
                  that: startsWith('Could not summarize'),
                ),
              ),
            ).called(1);
          },
          summarize: true,
          summarizer: summarizer,
        );
      });

      group('with corrections to decide', () {
        setUp(() {
          when(
            () => journalDb.journalEntityById(personId),
          ).thenAnswer((_) async => testRelationship);
        });

        void verifySummarized(int times) => verify(
          () => summarizer.summarize(
            person: testRelationship,
            audioId: audioEntryId,
            transcript: correctedRecordingWords,
          ),
        ).called(times);

        test('waits for them, though its words are offered', () {
          stubEntity(correctedRecording());
          withRun(
            (run) => expect(run.result, correctedRecordingWords),
            summarize: true,
            summarizer: summarizer,
          );
          verifyNever(
            () => summarizer.summarize(
              person: any(named: 'person'),
              audioId: any(named: 'audioId'),
              transcript: any(named: 'transcript'),
            ),
          );
        });

        for (final summarize in [true, false]) {
          test('once decided, the check-ins holding it changed'
              '${summarize ? ', and it is summarized' : ''}', () async {
            stubEntity(correctedRecording(corrections: const []));
            final service = CheckInTranscriptionService(
              journalDb,
              MockUpdateNotifications(),
              resolver,
              runner,
              relationships,
              logger,
              summarizer,
            );

            await service.correctionsSettled(
              audioEntryId: audioEntryId,
              relationshipId: personId,
              summarize: summarize,
            );

            verify(
              () => relationships.touchCheckInsHolding(audioEntryId),
            ).called(1);
            if (summarize) {
              verifySummarized(1);
            } else {
              verifyZeroInteractions(summarizer);
            }
          });
        }

        test(
          'a check-in that cannot be marked still gets its summary',
          () async {
            stubEntity(correctedRecording(corrections: const []));
            when(
              () => relationships.touchCheckInsHolding(any()),
            ).thenThrow(StateError('database locked'));

            await CheckInTranscriptionService(
              journalDb,
              MockUpdateNotifications(),
              resolver,
              runner,
              relationships,
              logger,
              summarizer,
            ).correctionsSettled(
              audioEntryId: audioEntryId,
              relationshipId: personId,
              summarize: true,
            );

            verifySummarized(1);
          },
        );
      });

      test('is not summarized unasked, nor for a person who cannot be '
          'read', () {
        withRun((run) {}, summarizer: summarizer);
        withRun((run) {}, summarize: true, summarizer: summarizer);
        withRun((run) {}, summarize: true);
        verifyNever(
          () => summarizer.summarize(
            person: any(named: 'person'),
            audioId: any(named: 'audioId'),
            transcript: any(named: 'transcript'),
          ),
        );
      });
    });

    test('a run that ends without words changes no check-in', () {
      withRun((run) {
        verifyNever(() => relationships.touchCheckInsHolding(any()));
      });
    });

    test('a failed run changes no check-in', () {
      when(
        () => runner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
          overrideModelId: any(named: 'overrideModelId'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          onError: any(named: 'onError'),
          knownTerms: any(named: 'knownTerms'),
        ),
      ).thenAnswer((invocation) async {
        (invocation.namedArguments[#onError] as void Function(Object)?)?.call(
          Exception('HTTP 503'),
        );
      });

      withRun((run) {
        verifyNever(() => relationships.touchCheckInsHolding(any()));
      });
    });

    test('never passes a task id for a person', () {
      withRun((run) {
        final captured = verify(
          () => runner.runTranscription(
            audioEntryId: any(named: 'audioEntryId'),
            automationResult: any(named: 'automationResult'),
            linkedTaskId: captureAny(named: 'linkedTaskId'),
            onError: any(named: 'onError'),
          ),
        ).captured;
        expect(captured.single, isNull);
      });
    });
  });

  group('giving up early', () {
    // Without this the sheet spins for the full five minutes over a
    // configuration problem that was known in milliseconds.
    test('resolves immediately when no model can be resolved', () {
      stubResolved(null);

      withRun((run) {
        expect(run.isDone, isTrue);
        expect(run.result, isNull);
        expect(run.hasListener, isFalse);
      });
    });

    test('resolves immediately when resolving the request throws', () {
      when(
        () => resolver.resolveTranscriptionProfile(
          categoryId: any(named: 'categoryId'),
          subjectId: any(named: 'subjectId'),
        ),
      ).thenAnswer((_) async => throw Exception('profile unavailable'));

      withRun((run) {
        expect(run.isDone, isTrue);
        expect(run.result, isNull);
      });
      // The profile read fails inside a parallel `.wait`, which wraps it.
      verifyLoggedError<ParallelWaitError<Object?, Object?>>(
        'Requested transcription failed for '
        '${DomainLogger.sanitizeId(audioEntryId)}',
      );
    });

    // The blocker a real HTTP 503 exposed. `runTranscription` reports an
    // inference failure through its status controllers and returns
    // *normally*, so the service's own try/catch never sees it — before the
    // `onError` hook existed the sheet sat on "Transcribing…" for the full
    // five minutes over a provider outage that was known in seconds.
    test('resolves immediately when the run reports a failure', () {
      when(
        () => runner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
          overrideModelId: any(named: 'overrideModelId'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          onError: any(named: 'onError'),
          knownTerms: any(named: 'knownTerms'),
        ),
      ).thenAnswer((invocation) async {
        (invocation.namedArguments[#onError] as void Function(Object)?)?.call(
          Exception('HTTP 503'),
        );
      });

      withRun((run) {
        expect(run.isDone, isTrue, reason: 'must not wait out the timeout');
        expect(run.result, isNull);
        expect(run.hasListener, isFalse);
      });
    });

    // A failure arriving after the transcript already landed must not undo
    // it: `finish` is first-write-wins, and the transcript won that race.
    test('a late failure cannot discard a transcript already resolved', () {
      stubEntity(audioWith('We talked about her job search.'));
      late void Function(Object) reportFailure;
      when(
        () => runner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
          overrideModelId: any(named: 'overrideModelId'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          onError: any(named: 'onError'),
          knownTerms: any(named: 'knownTerms'),
        ),
      ).thenAnswer((invocation) async {
        reportFailure =
            invocation.namedArguments[#onError] as void Function(Object);
      });

      withRun((run) {
        expect(run.result, 'We talked about her job search.');

        reportFailure(Exception('too late'));
        run.settle();

        expect(run.result, 'We talked about her job search.');
      });
    });
  });

  group('canTranscribe', () {
    late CheckInTranscriptionService service;

    setUp(() {
      service = CheckInTranscriptionService(
        journalDb,
        MockUpdateNotifications(),
        resolver,
        runner,
        relationships,
        logger,
      );
    });

    test(
      'uses the resolved profile even without automated skill assignments',
      () async {
        expect(await service.canTranscribe(relationshipId: personId), isTrue);
        verifyResolvedFor(null);
        verifyNoMoreInteractions(resolver);
      },
    );

    // Which profiles can transcribe at all is the resolver's rule
    // (`resolveTranscriptionProfile` passes over a slot without a model or
    // provider); here only its "nothing" answer matters.
    test('no transcription profile refuses capture and never tries another '
        'route', () async {
      stubResolved(null);
      expect(await service.canTranscribe(relationshipId: personId), isFalse);
      // The probe itself leaves no trace; only the run below logs.
      verifyNever(
        () => logger.log(any(), any(), subDomain: any(named: 'subDomain')),
      );
      withRun((run) {
        expect(run.isDone, isTrue);
        expect(run.result, isNull);
        expect(run.hasListener, isFalse);
      });
      verifyZeroInteractions(runner);
      verifyResolvedFor(null, times: 2);
      verifyNoMoreInteractions(resolver);
    });
  });

  // People and goals share one transcription rule. Run over the real
  // resolver, a person whose agent is assigned the Voxtral profile is heard by
  // Voxtral even though their category names Whisper — the regression a goal
  // agent hit, which People must not reproduce.
  group('route over the shared transcription rule', () {
    ResolvedProfile named(String profileId, String model, String provider) =>
        ResolvedProfile(
          profileId: profileId,
          thinkingModelId: 'thinking',
          thinkingProvider: testInferenceProvider(),
          transcriptionModelId: model,
          transcriptionModel: testAiModel(id: model).copyWith(name: model),
          transcriptionProvider: testInferenceProvider(
            id: provider,
          ).copyWith(name: provider),
        );

    test("the person's agent profile outranks their category's", () async {
      when(() => journalDb.journalEntityById(personId)).thenAnswer(
        (_) async => testRelationship.copyWith(
          meta: testRelationship.meta.copyWith(categoryId: 'people'),
        ),
      );
      // No template, and the profile the user picked in the agent's setup
      // sheet — a copy of the category's would follow the category instead.
      final agent = makeTestIdentity(
        agentId: 'person-agent',
        config: const AgentConfig(
          profileId: 'mistral-eu',
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            baseProfileId: 'mistral-eu',
          ),
        ),
      );
      final templates = MockAgentTemplateService();
      final profiles = MockProfileResolver();
      when(
        () => profiles.resolveByProfileId(
          'mistral-eu',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).thenAnswer(
        (_) async => named('mistral-eu', 'Voxtral Mini Transcribe', 'Mistral'),
      );
      when(
        () => profiles.resolveByProfileId(
          'melious',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).thenAnswer(
        (_) async => named('melious', 'Whisper large v3', 'Melious'),
      );
      final service = CheckInTranscriptionService(
        journalDb,
        MockUpdateNotifications(),
        ProfileAutomationResolver(
          subjectAgentLookup: (subjectId) async =>
              subjectId == personId ? agent : null,
          templateService: templates,
          profileResolver: profiles,
          domainLogger: logger,
          categoryProfileLookup: (categoryId) async =>
              categoryId == 'people' ? 'melious' : null,
        ),
        runner,
        relationships,
        logger,
      );

      expect(await service.canTranscribe(relationshipId: personId), isTrue);
      verify(
        () => profiles.resolveByProfileId(
          'mistral-eu',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      ).called(1);
      verifyNever(
        () => profiles.resolveByProfileId(
          'melious',
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      );
      verifyNever(
        () => profiles.resolveDefaultProfile(
          allowSpeechOnly: any(named: 'allowSpeechOnly'),
        ),
      );
    });
  });

  group('a requested transcription answers from the finished run', () {
    // Built when the run starts, inside the fake zone: one built in setUp
    // would never settle under fakeAsync.
    late Completer<void> runDone;

    setUp(() {
      when(
        () => runner.runTranscription(
          audioEntryId: any(named: 'audioEntryId'),
          automationResult: any(named: 'automationResult'),
          linkedTaskId: any(named: 'linkedTaskId'),
          overrideModelId: any(named: 'overrideModelId'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          onError: any(named: 'onError'),
          knownTerms: any(named: 'knownTerms'),
        ),
      ).thenAnswer((_) => (runDone = Completer<void>()).future);
    });

    // A speech-to-text transcript writes its words before the summary call
    // has said where they may be misheard.
    test('the words landing first do not answer; those stored once the run '
        'returns do', () {
      withRun((run) {
        stubEntity(audioWith('We met Cuban Eddies.'));
        run.notify({audioEntryId});
        expect(run.isDone, isFalse, reason: 'the run is still going');

        stubEntity(audioWith('We met Kubernetes.'));
        runDone.complete();
        run.settle();

        expect(run.result, 'We met Kubernetes.');
      });
    });

    test('a run that never returns gives up at the timeout', () {
      withRun((run) {
        run.settle(checkInTranscriptTimeout - const Duration(seconds: 1));
        expect(run.isDone, isFalse);

        run.settle(const Duration(seconds: 2));
        expect(run.isDone, isTrue);
        expect(run.result, isNull);
      });
    });

    test('cancelling answers null at once, and the run ending later changes '
        'nothing', () {
      withRun((run) {
        run.cancel();
        expect(run.result, isNull);
        expect(run.isDone, isTrue);

        stubEntity(audioWith('too late'));
        runDone.complete();
        run.settle();
        expect(run.result, isNull);
      });
    });
  });

  group('cancellation', () {
    // A dismissed sheet must stop reading the database on every write for
    // the rest of the timeout.
    test('cancelling resolves null and detaches the listener', () {
      withRun((run) {
        expect(run.isDone, isFalse);

        run.cancel();

        expect(run.isDone, isTrue);
        expect(run.result, isNull);
        expect(run.hasListener, isFalse);
      }, watchOnly: true);
    });

    test('a transcript that lands after cancelling is ignored', () {
      withRun((run) {
        run.cancel();

        stubEntity(audioWith('too late'));
        run.notify({audioEntryId});

        expect(run.result, isNull);
      });
    });
  });
}
