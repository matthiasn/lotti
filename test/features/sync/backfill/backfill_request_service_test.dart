// ignore_for_file: cascade_invocations, avoid_redundant_argument_values

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/backfill/backfill_request_service.dart';
import 'package:lotti/features/sync/instrumentation/sync_cost_meter.dart';
import 'package:lotti/features/sync/onboarding/onboarding_sync_service.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/queue_pipeline_coordinator.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../mocks/mocks.dart';
import 'sync_head_conformance.dart';

/// Minimal base subclass of [IOOverrides] that lets the outer [IOOverrides]
/// scope call the default (real) file factory without re-entering the zone and
/// causing infinite recursion.
base class _BaseIO extends IOOverrides;

/// A [File] wrapper whose [existsSync] always returns `true` and whose
/// [deleteSync] always throws a [FileSystemException].  All other calls are
/// forwarded to the real [File] delegate.  Used to exercise the catch branch
/// inside `_sweepLocalFiles` without any chmod / external-process dependency.
class _UndeletableFile implements File {
  new(this._real);
  final File _real;

  @override
  String get path => _real.path;

  @override
  bool existsSync() => true;

  @override
  void deleteSync({bool recursive = false}) =>
      throw FileSystemException('injected failure in test', path);

  @override
  dynamic noSuchMethod(Invocation i) => _real.noSuchMethod(i);
}

class _GeneratedBackfillCandidate {
  const new({
    required this.useAliceHost,
    required this.alreadyQueued,
  });

  final bool useAliceHost;
  final bool alreadyQueued;

  String hostId({
    required String aliceHostId,
    required String bobHostId,
  }) {
    return useAliceHost ? aliceHostId : bobHostId;
  }

  @override
  String toString() {
    return '_GeneratedBackfillCandidate('
        'useAliceHost: $useAliceHost, '
        'alreadyQueued: $alreadyQueued'
        ')';
  }
}

class _BackfillSelectionScenario {
  const new({
    required this.maxBatchSize,
    required this.candidates,
  });

  final int maxBatchSize;
  final List<_GeneratedBackfillCandidate> candidates;

  List<SyncSequenceLogItem> missingItems({
    required String aliceHostId,
    required String bobHostId,
  }) {
    return [
      for (var index = 0; index < candidates.length; index++)
        _createMissingLogItem(
          candidates[index].hostId(
            aliceHostId: aliceHostId,
            bobHostId: bobHostId,
          ),
          index + 1,
        ),
    ];
  }

  Set<({String hostId, int counter})> queuedEntries({
    required String aliceHostId,
    required String bobHostId,
  }) {
    return {
      for (var index = 0; index < candidates.length; index++)
        if (candidates[index].alreadyQueued)
          (
            hostId: candidates[index].hostId(
              aliceHostId: aliceHostId,
              bobHostId: bobHostId,
            ),
            counter: index + 1,
          ),
    };
  }

  List<({String hostId, int counter})> expectedRequested({
    required String aliceHostId,
    required String bobHostId,
  }) {
    return [
      for (var index = 0; index < candidates.length; index++)
        if (!candidates[index].alreadyQueued)
          (
            hostId: candidates[index].hostId(
              aliceHostId: aliceHostId,
              bobHostId: bobHostId,
            ),
            counter: index + 1,
          ),
    ].take(maxBatchSize).toList();
  }

  @override
  String toString() {
    return '_BackfillSelectionScenario('
        'maxBatchSize: $maxBatchSize, '
        'candidates: $candidates'
        ')';
  }
}

class _AutomaticBackfillSelectionScenario {
  const new({
    required this.maxBatchSize,
    required this.bypassDebounce,
    required this.bridgeInFlight,
    required this.candidates,
  });

  final int maxBatchSize;
  final bool bypassDebounce;
  final bool bridgeInFlight;
  final List<_GeneratedBackfillCandidate> candidates;

  List<SyncSequenceLogItem> missingItems({
    required String aliceHostId,
    required String bobHostId,
  }) {
    return [
      for (var index = 0; index < candidates.length; index++)
        _createMissingLogItem(
          candidates[index].hostId(
            aliceHostId: aliceHostId,
            bobHostId: bobHostId,
          ),
          index + 1,
        ),
    ];
  }

  Set<({String hostId, int counter})> queuedEntries({
    required String aliceHostId,
    required String bobHostId,
  }) {
    return {
      for (var index = 0; index < candidates.length; index++)
        if (candidates[index].alreadyQueued)
          (
            hostId: candidates[index].hostId(
              aliceHostId: aliceHostId,
              bobHostId: bobHostId,
            ),
            counter: index + 1,
          ),
    };
  }

  List<({String hostId, int counter})> expectedRequested({
    required String aliceHostId,
    required String bobHostId,
  }) {
    if (bridgeInFlight) return const [];
    return [
      for (var index = 0; index < candidates.length; index++)
        if (!candidates[index].alreadyQueued)
          (
            hostId: candidates[index].hostId(
              aliceHostId: aliceHostId,
              bobHostId: bobHostId,
            ),
            counter: index + 1,
          ),
    ].take(maxBatchSize).toList();
  }

  @override
  String toString() {
    return '_AutomaticBackfillSelectionScenario('
        'maxBatchSize: $maxBatchSize, '
        'bypassDebounce: $bypassDebounce, '
        'bridgeInFlight: $bridgeInFlight, '
        'candidates: $candidates'
        ')';
  }
}

extension _AnyBackfillSelectionScenario on glados.Any {
  glados.Generator<_GeneratedBackfillCandidate>
  get generatedBackfillCandidate => glados.CombinableAny(this).combine2(
    glados.BoolAny(this).bool,
    glados.BoolAny(this).bool,
    (bool useAliceHost, bool alreadyQueued) => _GeneratedBackfillCandidate(
      useAliceHost: useAliceHost,
      alreadyQueued: alreadyQueued,
    ),
  );

  glados.Generator<_BackfillSelectionScenario> get backfillSelectionScenario =>
      glados.CombinableAny(this).combine2(
        glados.IntAnys(this).intInRange(1, 7),
        glados.ListAnys(
          this,
        ).listWithLengthInRange(1, 15, generatedBackfillCandidate),
        (
          int maxBatchSize,
          List<_GeneratedBackfillCandidate> candidates,
        ) => _BackfillSelectionScenario(
          maxBatchSize: maxBatchSize,
          candidates: candidates,
        ),
      );

  glados.Generator<_AutomaticBackfillSelectionScenario>
  get automaticBackfillSelectionScenario => glados.CombinableAny(this).combine4(
    glados.IntAnys(this).intInRange(1, 7),
    glados.BoolAny(this).bool,
    glados.BoolAny(this).bool,
    glados.ListAnys(
      this,
    ).listWithLengthInRange(1, 15, generatedBackfillCandidate),
    (
      int maxBatchSize,
      bool bypassDebounce,
      bool bridgeInFlight,
      List<_GeneratedBackfillCandidate> candidates,
    ) => _AutomaticBackfillSelectionScenario(
      maxBatchSize: maxBatchSize,
      bypassDebounce: bypassDebounce,
      bridgeInFlight: bridgeInFlight,
      candidates: candidates,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  registerSyncHeadConformanceTests();

  late MockSyncSequenceLogService mockSequenceService;
  late MockSyncDatabase mockSyncDatabase;
  late MockOutboxService mockOutboxService;
  late MockVectorClockService mockVcService;
  late MockDomainLogger mockLogging;

  const myHostId = 'my-host-uuid';
  const aliceHostId = 'alice-host-uuid';
  const bobHostId = 'bob-host-uuid';

  setUpAll(() {
    registerFallbackValue(
      const SyncMessage.backfillRequest(
        entries: [],
        requesterId: '',
      ),
    );
    registerFallbackValue(<({String hostId, int counter})>[]);
    registerFallbackValue(() async => false);
    registerFallbackValue(Duration.zero);
  });

  /// Builds a [BackfillRequestService] on the shared mocks, forwarding only
  /// the knobs a test overrides (nulls fall through to SyncTuning defaults)
  /// and registering disposal automatically.
  BackfillRequestService buildService({
    Directory? documentsDirectory,
    QueuePipelineCoordinator? queueCoordinator,
    InboundQueue? queue,
    DomainLogger? domainLogger,
    Duration? requestInterval,
    int? maxBatchSize,
    Duration? missingDebounce,
    Duration? amnestyWindow,
    OnboardingSyncService? onboardingSyncService,
    SyncCostMeter? costMeter,
  }) {
    final service = BackfillRequestService(
      sequenceLogService: mockSequenceService,
      syncDatabase: mockSyncDatabase,
      outboxService: mockOutboxService,
      vectorClockService: mockVcService,
      loggingService: mockLogging,
      documentsDirectory: documentsDirectory,
      queueCoordinator: queueCoordinator,
      queue: queue,
      domainLogger: domainLogger,
      requestInterval: requestInterval,
      maxBatchSize: maxBatchSize,
      missingDebounce: missingDebounce,
      amnestyWindow: amnestyWindow,
      onboardingSyncService: onboardingSyncService,
      costMeter: costMeter,
    );
    addTearDown(service.dispose);
    return service;
  }

  setUp(() {
    // Set up SharedPreferences with backfill enabled
    SharedPreferences.setMockInitialValues({'backfill_enabled': true});

    mockSequenceService = MockSyncSequenceLogService();
    mockSyncDatabase = MockSyncDatabase();
    mockOutboxService = MockOutboxService();
    mockVcService = MockVectorClockService();
    mockLogging = MockDomainLogger();

    when(() => mockVcService.getHost()).thenAnswer((_) async => myHostId);
    // Default: no pending backfill entries in outbox
    when(
      () => mockSyncDatabase.getPendingBackfillEntries(),
    ).thenAnswer((_) async => {});
    // Default: actionable rows exist so the service runs the full body.
    // Individual tests that exercise the empty-table early-exit override
    // this stub explicitly.
    when(
      () => mockSequenceService.hasActionableEntries(),
    ).thenAnswer((_) async => true);
    // Default: nothing to retire on each cycle. The request service calls
    // this at the top of every `_processBackfillRequests` pass to let the
    // contiguous-prefix watermark advance past permanently stuck counters.
    when(
      () => mockSequenceService.retireExhaustedRequestedEntries(
        maxRequestCount: any(named: 'maxRequestCount'),
      ),
    ).thenAnswer((_) async => 0);
    when(
      () => mockSequenceService.retireAgedOutRequestedEntries(
        amnestyWindow: any(named: 'amnestyWindow'),
      ),
    ).thenAnswer((_) async => 0);
    when(
      () => mockLogging.log(
        any<LogDomain>(),
        any<String>(),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenReturn(null);
    when(
      () => mockLogging.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
  });

  group('BackfillRequestService', () {
    test('stopAndDrain joins depth cancellation even after dispose', () async {
      final queue = MockInboundQueue();
      final cancelled = Completer<void>();
      final depths = StreamController<QueueDepthSignal>(
        onCancel: () => cancelled.future,
      );
      addTearDown(depths.close);
      when(() => queue.depthChanges).thenAnswer((_) => depths.stream);
      final service = buildService(queue: queue);
      final async = FakeAsync()..run((_) => service.start());
      expect(depths.hasListener, isTrue);
      service.dispose();
      expect(async.pendingTimers, isEmpty);

      var stopped = false;
      final stop = service.stopAndDrain().then((_) => stopped = true);
      await pumpEventQueue();
      expect(depths.hasListener, isFalse);
      expect(stopped, isFalse);
      cancelled.complete();
      await stop;
      expect(stopped, isTrue);
    });

    test('stopAndDrain waits for an active automatic pass before closing', () {
      fakeAsync((async) {
        final pending = Completer<bool>();
        when(
          mockSequenceService.hasActionableEntries,
        ).thenAnswer((_) => pending.future);
        final service = buildService();
        service.nudge();
        async.flushMicrotasks();
        verify(mockSequenceService.hasActionableEntries).called(1);

        var drained = false;
        unawaited(service.stopAndDrain().then((_) => drained = true));
        async.elapse(const Duration(seconds: 4));
        expect(drained, isFalse);
        pending.complete(false);
        async.flushMicrotasks();
        expect(drained, isTrue);
        service.nudge();
        async.flushMicrotasks();
        verifyNever(mockSequenceService.hasActionableEntries);
      });
    });

    test(
      'announces only the settled own head and honors the enabled gate',
      () async {
        when(() => mockVcService.initialized).thenAnswer((_) async {});
        when(
          () => mockSyncDatabase.highestSettledCounterForHost(myHostId),
        ).thenAnswer((_) async => 3);
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        final service = buildService();

        await service.announceOwnSequenceHead();
        final message =
            verify(
                  () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
                ).captured.single
                as SyncBackfillRequest;
        expect(message.requesterId, myHostId);
        expect(message.requesterSequenceHead, 3);
        expect(message.entries, isEmpty);

        SharedPreferences.setMockInitialValues({'backfill_enabled': false});
        await service.announceOwnSequenceHead();
        verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
        await service.stopAndDrain();
      },
    );

    test(
      'automatic queue-drain requests exclude the active onboarding range',
      () async {
        final onboarding = MockOnboardingSyncService();
        final requestSent = Completer<SyncBackfillRequest>();
        final markedRequested =
            Completer<List<({String hostId, int counter})>>();
        final service = buildService(
          maxBatchSize: 2,
          domainLogger: mockLogging,
          onboardingSyncService: onboarding,
        );
        when(
          onboarding.hasActiveInboundPreflight,
        ).thenAnswer((_) async => false);
        _stubPassThroughSuppression(onboarding);
        when(onboarding.activeInboundCoverage).thenAnswer(
          (_) async => {aliceHostId: 10},
        );
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            suppressedCoverage: {aliceHostId: 10},
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((invocation) async {
          final offset = invocation.namedArguments[#offset] as int;
          if (offset > 0) return [];
          return [
            _createMissingLogItem(aliceHostId, 5),
            _createMissingLogItem(bobHostId, 5),
          ];
        });
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
        ).thenAnswer((invocation) async {
          requestSent.complete(
            invocation.positionalArguments.single as SyncBackfillRequest,
          );
        });
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((invocation) async {
          markedRequested.complete(
            invocation.positionalArguments.single
                as List<({String hostId, int counter})>,
          );
        });

        service.nudgeAfterDrain();
        final request = await requestSent.future;
        final marked = await markedRequested.future;

        expect(
          request.entries,
          const [BackfillRequestEntry(hostId: bobHostId, counter: 5)],
        );
        expect(marked, [(hostId: bobHostId, counter: 5)]);
        verify(onboarding.activeInboundCoverage).called(2);
        verify(
          () => mockLogging.log(
            LogDomain.sync,
            'processBackfillRequests: filtered onboarding-suppressed=1 '
            'already-queued=0 entries',
            subDomain: 'backfill.process',
          ),
        ).called(1);
      },
    );

    test(
      'automatic queue-drain sends zero batches before onboarding Begin',
      () async {
        final onboarding = MockOnboardingSyncService();
        final outcome = Completer<String>();
        final service = buildService(
          domainLogger: mockLogging,
          onboardingSyncService: onboarding,
        );
        when(
          onboarding.hasActiveInboundPreflight,
        ).thenAnswer((_) async => true);
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => [_createMissingLogItem(aliceHostId, 5)]);
        when(
          () => mockLogging.log(
            LogDomain.sync,
            'processBackfillRequests: onboarding preflight active, skipping',
            subDomain: 'backfill.onboardingPreflight',
          ),
        ).thenAnswer((_) {
          if (!outcome.isCompleted) outcome.complete('skipped');
        });
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
        ).thenAnswer((_) async {
          if (!outcome.isCompleted) outcome.complete('sent');
        });

        service.nudgeAfterDrain();
        expect(await outcome.future, 'skipped');

        verify(onboarding.hasActiveInboundPreflight).called(1);
        verifyNever(onboarding.activeInboundCoverage);
        verifyNever(
          () => mockSequenceService.retireExhaustedRequestedEntries(
            maxRequestCount: any(named: 'maxRequestCount'),
          ),
        );
        verifyNever(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        );
        verifyNever(
          () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
        );
        verifyNever(() => mockSequenceService.markAsRequested(any()));
      },
    );

    test(
      'automatic pass rechecks a preflight installed while loading gaps',
      () async {
        final onboarding = MockOnboardingSyncService();
        final outcome = Completer<String>();
        final service = buildService(
          domainLogger: mockLogging,
          onboardingSyncService: onboarding,
        );
        var preflightChecks = 0;
        when(onboarding.hasActiveInboundPreflight).thenAnswer(
          (_) async => preflightChecks++ > 0,
        );
        _stubPassThroughSuppression(onboarding);
        when(onboarding.activeInboundCoverage).thenAnswer((_) async => {});
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => [_createMissingLogItem(aliceHostId, 5)]);
        when(
          () => mockLogging.log(
            LogDomain.sync,
            'processBackfillRequests: onboarding preflight became active '
            'before dispatch, skipping',
            subDomain: 'backfill.onboardingPreflight',
          ),
        ).thenAnswer((_) {
          if (!outcome.isCompleted) outcome.complete('skipped');
        });
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
        ).thenAnswer((_) async {
          if (!outcome.isCompleted) outcome.complete('sent');
        });

        service.nudgeAfterDrain();
        expect(await outcome.future, 'skipped');

        verify(onboarding.hasActiveInboundPreflight).called(2);
        verify(onboarding.activeInboundCoverage).called(1);
        verifyNever(
          () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
        );
        verifyNever(() => mockSequenceService.markAsRequested(any()));
      },
    );

    test(
      'serialized final check removes coverage installed during the load',
      () async {
        final onboarding = MockOnboardingSyncService();
        final requestSent = Completer<SyncBackfillRequest>();
        final markedRequested =
            Completer<List<({String hostId, int counter})>>();
        final service = buildService(
          maxBatchSize: 2,
          domainLogger: mockLogging,
          onboardingSyncService: onboarding,
        );
        var coverageReads = 0;
        when(
          onboarding.hasActiveInboundPreflight,
        ).thenAnswer((_) async => false);
        when(onboarding.activeInboundCoverage).thenAnswer(
          (_) async => coverageReads++ == 0 ? {} : {aliceHostId: 10},
        );
        _stubPassThroughSuppression(onboarding);
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer(
          (_) async => [
            _createMissingLogItem(aliceHostId, 5),
            _createMissingLogItem(bobHostId, 5),
          ],
        );
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
        ).thenAnswer((invocation) async {
          requestSent.complete(
            invocation.positionalArguments.single as SyncBackfillRequest,
          );
        });
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((invocation) async {
          markedRequested.complete(
            invocation.positionalArguments.single
                as List<({String hostId, int counter})>,
          );
        });

        service.nudgeAfterDrain();
        final request = await requestSent.future;
        final marked = await markedRequested.future;

        expect(
          request.entries,
          const [BackfillRequestEntry(hostId: bobHostId, counter: 5)],
        );
        verify(
          () => mockLogging.log(
            LogDomain.sync,
            'processBackfillRequests: final onboarding race check '
            'suppressed=1 entries',
            subDomain: 'backfill.onboardingPreflight',
          ),
        ).called(1);
        expect(marked, [(hostId: bobHostId, counter: 5)]);
      },
    );

    test('enqueue failure does not start the retry cooldown', () async {
      final service = buildService();
      when(
        () => mockSequenceService.getMissingEntries(
          limit: any(named: 'limit'),
          maxRequestCount: any(named: 'maxRequestCount'),
          offset: any(named: 'offset'),
        ),
      ).thenAnswer((_) async => [_createMissingLogItem(aliceHostId, 5)]);
      when(
        () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
      ).thenThrow(StateError('enqueue failed'));

      expect(await service.processFullBackfill(), 0);

      verify(
        () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
      ).called(1);
      verifyNever(() => mockSequenceService.markAsRequested(any()));
    });

    test(
      'manual full backfill deliberately ignores onboarding suppression',
      () async {
        final onboarding = MockOnboardingSyncService();
        final service = buildService(onboardingSyncService: onboarding);
        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((_) async => []);

        await service.processFullBackfill();

        verifyNever(onboarding.hasActiveInboundPreflight);
        verifyNever(onboarding.activeInboundCoverage);
      },
    );

    test(
      'retires exhausted requested entries before loading the missing batch '
      'so a permanently stuck gap does not block the watermark indefinitely',
      () async {
        final service = buildService();

        // `processFullBackfill` runs with `useLimits: false`, which calls
        // `getMissingEntries` (not the `WithLimits` variant); stub the
        // right selector and assert the retirement fires *before* the
        // batch load so an exhausted row is flipped to `unresolvable`
        // before a new backfill cycle picks it up.
        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((_) async => []);

        await service.processFullBackfill();

        verifyInOrder([
          () => mockSequenceService.retireExhaustedRequestedEntries(
            maxRequestCount: any(named: 'maxRequestCount'),
          ),
          () => mockSequenceService.retireAgedOutRequestedEntries(
            amnestyWindow: any(named: 'amnestyWindow'),
          ),
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ]);
      },
    );

    test(
      'short-circuits the periodic tick when the sequence log has no '
      'actionable rows so neither retire pass nor the missing-batch load '
      'touches sync_db (avoids the 2-minute no-op storm captured in the '
      '2026-05-12 desktop slow-query log)',
      () async {
        final service = buildService();

        when(
          () => mockSequenceService.hasActionableEntries(),
        ).thenAnswer((_) async => false);

        final count = await service.processFullBackfill();

        expect(count, 0);

        verify(() => mockSequenceService.hasActionableEntries()).called(1);
        verifyNever(
          () => mockSequenceService.retireExhaustedRequestedEntries(
            maxRequestCount: any(named: 'maxRequestCount'),
          ),
        );
        verifyNever(
          () => mockSequenceService.retireAgedOutRequestedEntries(
            amnestyWindow: any(named: 'amnestyWindow'),
          ),
        );
        verifyNever(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        );
        verifyNever(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        );
        verifyNever(() => mockSyncDatabase.getPendingBackfillEntries());
        verifyNever(
          () => mockOutboxService.enqueueMessageOrThrow(
            any<SyncMessage>(),
          ),
        );
      },
    );

    test(
      'runs the age-based retirement alongside exhaustion-based retirement on '
      'every sweep, so rows that slip into `requested` via backfill-response '
      'hints (request_count bumped but last_requested_at never set) or that '
      'age out of the request window before hitting the cap still get retired',
      () async {
        final service = buildService(
          amnestyWindow: const Duration(days: 3),
        );

        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((_) async => []);

        await service.processFullBackfill();

        verify(
          () => mockSequenceService.retireAgedOutRequestedEntries(
            amnestyWindow: const Duration(days: 3),
          ),
        ).called(1);
      },
    );

    test('timer fires at configured interval', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 30),
        );

        // Automatic backfill uses getMissingEntriesWithLimits
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => []);

        service.start();
        async.flushMicrotasks();

        // Elapse first interval
        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();

        verify(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).called(1);

        // Elapse second interval
        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();

        verify(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).called(1);

        service.dispose();
      });
    });

    test(
      'passes missingDebounce (from SyncTuning) to the sequence log so '
      'rows freshly detected as missing are held back for 10 minutes — '
      'lets the standard sync path deliver out-of-order entries before '
      'backfill fires',
      () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(seconds: 10),
          );

          when(
            () => mockSequenceService.getMissingEntriesWithLimits(
              limit: any(named: 'limit'),
              maxRequestCount: any(named: 'maxRequestCount'),
              maxAge: any(named: 'maxAge'),
              minAge: any(named: 'minAge'),
              requestedMinAge: any(named: 'requestedMinAge'),
              maxPerHost: any(named: 'maxPerHost'),
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((_) async => []);

          service.start();
          async
            ..elapse(const Duration(seconds: 10))
            ..flushMicrotasks();

          verify(
            () => mockSequenceService.getMissingEntriesWithLimits(
              limit: any(named: 'limit'),
              maxRequestCount: any(named: 'maxRequestCount'),
              maxAge: any(named: 'maxAge'),
              minAge: SyncTuning.backfillMissingDebounce,
              requestedMinAge: SyncTuning.backfillRequestRetryCooldown,
              maxPerHost: any(named: 'maxPerHost'),
              offset: any(named: 'offset'),
            ),
          ).called(1);

          service.dispose();
        });
      },
    );

    test(
      'processFullBackfill bypasses the debounce — a user-initiated '
      'full backfill must not be silently held back for 10 minutes',
      () async {
        final service = buildService();

        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((_) async => []);

        await service.processFullBackfill();

        // getMissingEntries (not the WithLimits variant) is called without
        // any minAge — the manual path does NOT debounce.
        verify(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).called(1);
        verifyNever(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        );
      },
    );

    test('sends backfill requests for missing entries', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 10),
        );

        final missingEntries = [
          _createMissingLogItem(aliceHostId, 3),
          _createMissingLogItem(aliceHostId, 4),
        ];

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => missingEntries);

        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});

        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 10));
        async.flushMicrotasks();

        // Should have enqueued 1 batched backfill request containing 2 entries
        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;
        expect(captured.length, 1);
        final request = captured[0] as SyncBackfillRequest;
        expect(request.entries.length, 2);
        expect(request.entries[0].hostId, aliceHostId);
        expect(request.entries[0].counter, 3);
        expect(request.entries[1].hostId, aliceHostId);
        expect(request.entries[1].counter, 4);

        // Should have marked entries as requested
        verify(() => mockSequenceService.markAsRequested(any())).called(1);

        service.dispose();
      });
    });

    glados.Glados(
      _AnyBackfillSelectionScenario(glados.any).backfillSelectionScenario,
      glados.ExploreConfig(numRuns: 80),
    ).test(
      'manual full backfill requests the generated first unqueued batch',
      (scenario) async {
        final service = buildService(
          maxBatchSize: scenario.maxBatchSize,
        );

        final missingItems = scenario.missingItems(
          aliceHostId: aliceHostId,
          bobHostId: bobHostId,
        );
        final expected = scenario.expectedRequested(
          aliceHostId: aliceHostId,
          bobHostId: bobHostId,
        );
        final enqueuedRequests = <SyncBackfillRequest>[];
        final markedRequested = <List<({String hostId, int counter})>>[];

        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((invocation) async {
          final limit = invocation.namedArguments[#limit] as int;
          final offset = invocation.namedArguments[#offset] as int;
          return missingItems.skip(offset).take(limit).toList();
        });
        when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
          (_) async => scenario.queuedEntries(
            aliceHostId: aliceHostId,
            bobHostId: bobHostId,
          ),
        );
        when(() => mockOutboxService.enqueueMessageOrThrow(any())).thenAnswer((
          invocation,
        ) async {
          enqueuedRequests.add(
            invocation.positionalArguments.single as SyncBackfillRequest,
          );
        });
        when(() => mockSequenceService.markAsRequested(any())).thenAnswer((
          invocation,
        ) async {
          markedRequested.add(
            (invocation.positionalArguments.single
                    as List<({String hostId, int counter})>)
                .toList(),
          );
        });

        try {
          final processed = await service.processFullBackfill();

          expect(processed, expected.length);
          if (expected.isEmpty) {
            expect(enqueuedRequests, isEmpty);
            expect(markedRequested, isEmpty);
          } else {
            expect(enqueuedRequests, hasLength(1));
            expect(enqueuedRequests.single.requesterId, myHostId);
            expect(
              enqueuedRequests.single.entries
                  .map(
                    (entry) => (
                      hostId: entry.hostId,
                      counter: entry.counter,
                    ),
                  )
                  .toList(),
              expected,
            );
            expect(markedRequested, [expected]);
          }
        } finally {
          service.dispose();
        }
      },
      tags: 'glados',
    );

    glados.Glados(
      _AnyBackfillSelectionScenario(
        glados.any,
      ).automaticBackfillSelectionScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'automatic backfill requests the generated first unqueued bounded batch',
      (scenario) {
        fakeAsync((async) {
          final coordinator = MockQueuePipelineCoordinator();
          when(
            () => coordinator.isBridgeInFlight,
          ).thenReturn(scenario.bridgeInFlight);

          final service = buildService(
            queueCoordinator: coordinator,
            maxBatchSize: scenario.maxBatchSize,
            missingDebounce: const Duration(minutes: 7),
          );

          final missingItems = scenario.missingItems(
            aliceHostId: aliceHostId,
            bobHostId: bobHostId,
          );
          final expected = scenario.expectedRequested(
            aliceHostId: aliceHostId,
            bobHostId: bobHostId,
          );
          final enqueuedRequests = <SyncBackfillRequest>[];
          final markedRequested = <List<({String hostId, int counter})>>[];
          final minAges = <Duration>[];

          when(
            () => mockSequenceService.getMissingEntriesWithLimits(
              limit: any(named: 'limit'),
              maxRequestCount: any(named: 'maxRequestCount'),
              maxAge: any(named: 'maxAge'),
              minAge: any(named: 'minAge'),
              requestedMinAge: any(named: 'requestedMinAge'),
              maxPerHost: any(named: 'maxPerHost'),
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((invocation) async {
            final limit = invocation.namedArguments[#limit] as int;
            final offset = invocation.namedArguments[#offset] as int;
            minAges.add(invocation.namedArguments[#minAge] as Duration);
            return missingItems.skip(offset).take(limit).toList();
          });
          when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
            (_) async => scenario.queuedEntries(
              aliceHostId: aliceHostId,
              bobHostId: bobHostId,
            ),
          );
          when(() => mockOutboxService.enqueueMessageOrThrow(any())).thenAnswer(
            (
              invocation,
            ) async {
              enqueuedRequests.add(
                invocation.positionalArguments.single as SyncBackfillRequest,
              );
            },
          );
          when(() => mockSequenceService.markAsRequested(any())).thenAnswer((
            invocation,
          ) async {
            markedRequested.add(
              (invocation.positionalArguments.single
                      as List<({String hostId, int counter})>)
                  .toList(),
            );
          });

          try {
            if (scenario.bypassDebounce) {
              service.nudgeAfterDrain();
            } else {
              service.nudge();
            }
            async.flushMicrotasks();

            if (scenario.bridgeInFlight || expected.isEmpty) {
              expect(enqueuedRequests, isEmpty);
              expect(markedRequested, isEmpty);
            } else {
              expect(enqueuedRequests, hasLength(1));
              expect(enqueuedRequests.single.requesterId, myHostId);
              expect(
                enqueuedRequests.single.entries
                    .map(
                      (entry) => (
                        hostId: entry.hostId,
                        counter: entry.counter,
                      ),
                    )
                    .toList(),
                expected,
              );
              expect(markedRequested, [expected]);
            }

            if (scenario.bridgeInFlight) {
              expect(minAges, isEmpty);
            } else {
              expect(minAges, isNotEmpty);
              expect(
                minAges.toSet(),
                {
                  if (scenario.bypassDebounce)
                    Duration.zero
                  else
                    const Duration(minutes: 7),
                },
              );
            }
          } finally {
            service.dispose();
          }
        });
      },
      tags: 'glados',
    );

    test('nudge sends backfill requests immediately', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(minutes: 10),
        );

        final missingEntries = [
          _createMissingLogItem(aliceHostId, 3),
          _createMissingLogItem(aliceHostId, 4),
        ];

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => missingEntries);
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});

        service.nudge();
        async.flushMicrotasks();

        verify(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).called(1);
        verify(() => mockSequenceService.markAsRequested(any())).called(1);

        service.dispose();
      });
    });

    test('respects maxBatchSize limit', () {
      fakeAsync((async) {
        const maxBatch = 2;
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
          maxBatchSize: maxBatch,
        );

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: maxBatch,
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer(
          (_) async => [
            _createMissingLogItem(aliceHostId, 1),
            _createMissingLogItem(aliceHostId, 2),
          ],
        );

        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        verify(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: maxBatch,
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).called(1);

        service.dispose();
      });
    });

    test('each automatic pass is timed in the sync cost summary', () async {
      final meterLogger = MockDomainLogger();
      when(() => meterLogger.enabledDomains).thenReturn({LogDomain.sync});
      final meter = SyncCostMeter(logger: meterLogger);
      final service = buildService(costMeter: meter);
      when(
        () => mockSequenceService.getMissingEntriesWithLimits(
          limit: any(named: 'limit'),
          maxRequestCount: any(named: 'maxRequestCount'),
          maxAge: any(named: 'maxAge'),
          minAge: any(named: 'minAge'),
          requestedMinAge: any(named: 'requestedMinAge'),
          maxPerHost: any(named: 'maxPerHost'),
          offset: any(named: 'offset'),
        ),
      ).thenAnswer((_) async => []);

      expect(await service.processAutomaticBackfill(), 0);
      // The pass a drained queue triggers is the same section: it is the
      // one that runs at the end of a catch-up.
      service.nudgeAfterDrain();
      await pumpEventQueue();

      expect(meter.summary(), matches(RegExp(r'backfill \d+ms/2 ')));
    });

    test('skips processing when no host ID available', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer(
          (_) async => [
            _createMissingLogItem(aliceHostId, 1),
          ],
        );

        // Return null for host ID
        when(() => mockVcService.getHost()).thenAnswer((_) async => null);

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Should not enqueue any messages
        verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));

        service.dispose();
      });
    });

    test('does not process if already processing', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        var callCount = 0;
        final processing = Completer<List<SyncSequenceLogItem>>();
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async {
          callCount++;
          return processing.future;
        });

        service.start();
        async.flushMicrotasks();

        // Trigger first processing at 5s
        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Timer fires again at 10s while still processing - should be ignored
        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Complete the first processing.
        processing.complete([]);
        async.flushMicrotasks();

        // Only one call should have been made despite two timer fires
        expect(callCount, 1);

        service.dispose();
      });
    });

    test('does not run after dispose', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => []);

        service.start();
        async.flushMicrotasks();

        service.dispose();

        // Try to start again after dispose - should not work
        service.start();
        async.flushMicrotasks();

        // Elapse time - timer should not fire after dispose
        async.elapse(const Duration(seconds: 10));
        async.flushMicrotasks();

        verifyNever(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        );
      });
    });

    test('handles errors gracefully', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenThrow(Exception('Database error'));

        service.start();
        async.flushMicrotasks();

        // Should not throw
        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Should log the exception
        verify(
          () => mockLogging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).called(1);

        // Service should still be running - verify by elapsing another interval
        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Exception should be logged again (timer still firing)
        verify(
          () => mockLogging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).called(1);

        service.dispose();
      });
    });

    test('processFullBackfill uses getMissingEntries without host filtering', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(minutes: 5),
        );

        final missingEntries = [
          _createMissingLogItem(aliceHostId, 1),
          _createMissingLogItem(aliceHostId, 2),
        ];

        // Full backfill should use getMissingEntries (no host activity filter)
        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((_) async => missingEntries);

        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});

        // Call processFullBackfill (ignores enabled flag)
        service.processFullBackfill();
        async.flushMicrotasks();

        // Should use getMissingEntries (no host activity filter)
        verify(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).called(1);

        // Should NOT use getMissingEntriesWithLimits (that's for automatic backfill)
        verifyNever(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        );

        service.dispose();
      });
    });

    test('skips processing when backfill is disabled', () {
      fakeAsync((async) {
        // Disable backfill
        SharedPreferences.setMockInitialValues({'backfill_enabled': false});

        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Should not fetch missing entries when disabled
        verifyNever(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        );

        service.dispose();
      });
    });

    test('filters out already-queued entries from outbox', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        final missingEntries = [
          _createMissingLogItem(aliceHostId, 1),
          _createMissingLogItem(aliceHostId, 2),
          _createMissingLogItem(aliceHostId, 3),
        ];

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => missingEntries);

        // Entry 2 is already in outbox
        when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
          (_) async => {(hostId: aliceHostId, counter: 2)},
        );

        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Should only request entries 1 and 3 (entry 2 filtered out)
        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;
        expect(captured.length, 1);
        final request = captured[0] as SyncBackfillRequest;
        expect(request.entries.length, 2);
        expect(request.entries.map((e) => e.counter), containsAll([1, 3]));
        expect(request.entries.map((e) => e.counter), isNot(contains(2)));

        service.dispose();
      });
    });

    test('returns zero when all entries already queued', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
        );

        final missingEntries = [
          _createMissingLogItem(aliceHostId, 1),
        ];

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => missingEntries);

        // Entry 1 is already in outbox
        when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
          (_) async => {(hostId: aliceHostId, counter: 1)},
        );

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        // Should not enqueue any message
        verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));

        service.dispose();
      });
    });

    test('automatic backfill paginates past a fully queued first page', () {
      fakeAsync((async) {
        final service = buildService(
          requestInterval: const Duration(seconds: 5),
          maxBatchSize: 2,
        );

        final batch1 = [
          _createMissingLogItem(aliceHostId, 1),
          _createMissingLogItem(aliceHostId, 2),
        ];
        final batch2 = [
          _createMissingLogItem(aliceHostId, 3),
        ];

        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((inv) async {
          final offset = inv.namedArguments[#offset] as int;
          if (offset == 0) return batch1;
          if (offset == 2) return batch2;
          return [];
        });

        when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
          (_) async => {
            (hostId: aliceHostId, counter: 1),
            (hostId: aliceHostId, counter: 2),
          },
        );
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});

        service.start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        final captured = verify(
          () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
        ).captured;
        final request = captured.single as SyncBackfillRequest;
        expect(request.entries.map((e) => e.counter).toList(), [3]);

        service.dispose();
      });
    });

    group('processReRequest', () {
      test('sends backfill requests for entries in requested status', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 50,
          );

          final requestedEntries = [
            _createRequestedLogItem(aliceHostId, 10),
            _createRequestedLogItem(aliceHostId, 11),
          ];

          // Second call returns empty to stop pagination
          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            if (offset == 0) return requestedEntries;
            return [];
          });

          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          service.processReRequest();
          async.flushMicrotasks();

          // Should have reset request counts
          verify(() => mockSequenceService.resetRequestCounts(any())).called(1);

          // Should have sent backfill request
          final captured = verify(
            () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
          ).captured;
          expect(captured.length, 1);
          final request = captured[0] as SyncBackfillRequest;
          expect(request.entries.length, 2);
          expect(request.requesterId, myHostId);

          // Should have marked as requested again
          verify(() => mockSequenceService.markAsRequested(any())).called(1);

          service.dispose();
        });
      });

      test(
        'enqueue failure does not reset or mark a re-request as sent',
        () async {
          final service = buildService(maxBatchSize: 50);
          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((_) async => [_createRequestedLogItem(aliceHostId, 10)]);
          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
          ).thenThrow(StateError('enqueue failed'));

          expect(await service.processReRequest(), 0);

          verify(
            () => mockOutboxService.enqueueMessageOrThrow(any<SyncMessage>()),
          ).called(1);
          verifyNever(() => mockSequenceService.resetRequestCounts(any()));
          verifyNever(() => mockSequenceService.markAsRequested(any()));
        },
      );

      test('returns zero when no requested entries', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
          );

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((_) async => []);

          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          expect(result, 0);
          verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));

          service.dispose();
        });
      });

      test('skips entries already queued in outbox', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 50,
          );

          final requestedEntries = [
            _createRequestedLogItem(aliceHostId, 10),
            _createRequestedLogItem(aliceHostId, 11),
            _createRequestedLogItem(aliceHostId, 12),
          ];

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            return offset == 0 ? requestedEntries : [];
          });

          // Entry 11 is already queued
          when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
            (_) async => {(hostId: aliceHostId, counter: 11)},
          );

          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          service.processReRequest();
          async.flushMicrotasks();

          // Should only request entries 10 and 12 (entry 11 filtered out)
          final captured = verify(
            () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
          ).captured;
          expect(captured.length, 1);
          final request = captured[0] as SyncBackfillRequest;
          expect(request.entries.length, 2);
          expect(request.entries.map((e) => e.counter), containsAll([10, 12]));
          expect(request.entries.map((e) => e.counter), isNot(contains(11)));

          service.dispose();
        });
      });

      test('paginates past a fully queued first page', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 2,
          );

          final batch1 = [
            _createRequestedLogItem(aliceHostId, 10),
            _createRequestedLogItem(aliceHostId, 11),
          ];
          final batch2 = [
            _createRequestedLogItem(aliceHostId, 12),
          ];

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 2,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            if (offset == 0) return batch1;
            if (offset == 2) return batch2;
            return [];
          });

          when(() => mockSyncDatabase.getPendingBackfillEntries()).thenAnswer(
            (_) async => {
              (hostId: aliceHostId, counter: 10),
              (hostId: aliceHostId, counter: 11),
            },
          );

          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          expect(result, 1);
          final captured = verify(
            () => mockOutboxService.enqueueMessageOrThrow(captureAny()),
          ).captured;
          final request = captured.single as SyncBackfillRequest;
          expect(request.entries.map((e) => e.counter).toList(), [12]);

          service.dispose();
        });
      });

      test('returns zero when no host ID available', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
          );

          when(() => mockVcService.getHost()).thenAnswer((_) async => null);

          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          expect(result, 0);
          verifyNever(
            () => mockSequenceService.getRequestedEntries(
              limit: any(named: 'limit'),
              offset: any(named: 'offset'),
            ),
          );

          service.dispose();
        });
      });

      test('handles errors gracefully and returns partial count', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 50,
          );

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenThrow(Exception('Database error'));

          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          expect(result, 0);

          // Should log the exception
          verify(
            () => mockLogging.error(
              any<LogDomain>(),
              any<Object>(),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: any(named: 'subDomain'),
            ),
          ).called(1);

          service.dispose();
        });
      });

      test('does not process if already processing', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(seconds: 5),
            maxBatchSize: 50,
          );

          var getRequestedCallCount = 0;
          final requested = Completer<List<SyncSequenceLogItem>>();
          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((_) async {
            getRequestedCallCount++;
            return requested.future;
          });

          // Start first processReRequest
          service.processReRequest();
          async.flushMicrotasks();

          // Try to start another while first is processing - should return 0
          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          // Second call returns 0 immediately since processing is in progress
          expect(result, 0);

          // Complete the first processing
          requested.complete([]);
          async.flushMicrotasks();

          // Only one call to getRequestedEntries (second was rejected)
          expect(getRequestedCallCount, 1);

          service.dispose();
        });
      });

      test('does not run after dispose', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
          );

          service.dispose();

          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          expect(result, 0);
          verifyNever(() => mockVcService.getHost());

          // Already disposed, no need to call dispose again
        });
      });

      test('sweeps agent entity/link files on re-request', () {
        fakeAsync((async) {
          final tmp = Directory.systemTemp.createTempSync('backfill_sweep');
          addTearDown(() => tmp.deleteSync(recursive: true));

          // Pre-create zombie files for agent entities and links
          final agentEntityFile =
              File(
                  '${tmp.path}/agent_entities/entity-1.json',
                )
                ..createSync(recursive: true)
                ..writeAsStringSync('{"stale":"data"}');
          final agentLinkFile =
              File(
                  '${tmp.path}/agent_links/link-2.json',
                )
                ..createSync(recursive: true)
                ..writeAsStringSync('{"stale":"link"}');

          final service = buildService(
            documentsDirectory: tmp,
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 50,
          );

          final requestedEntries = [
            _createRequestedLogItemWithPayload(
              aliceHostId,
              10,
              entryId: 'entity-1',
              payloadType: SyncSequencePayloadType.agentEntity,
            ),
            _createRequestedLogItemWithPayload(
              aliceHostId,
              11,
              entryId: 'link-2',
              payloadType: SyncSequencePayloadType.agentLink,
            ),
            _createRequestedLogItemWithPayload(
              aliceHostId,
              12,
              entryId: 'journal-3',
              payloadType: SyncSequencePayloadType.journalEntity,
            ),
          ];

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            return offset == 0 ? requestedEntries : [];
          });

          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          service.processReRequest();
          async.flushMicrotasks();

          // Agent entity file should be deleted
          expect(agentEntityFile.existsSync(), isFalse);
          // Agent link file should be deleted
          expect(agentLinkFile.existsSync(), isFalse);

          service.dispose();
        });
      });

      test('sweeps journal entity files using jsonPath from sequence log', () {
        fakeAsync((async) {
          final tmp = Directory.systemTemp.createTempSync('backfill_sweep_jp');
          addTearDown(() => tmp.deleteSync(recursive: true));

          // Pre-create a zombie journal entity file
          final journalFile =
              File(
                  '${tmp.path}/text/2026-03-12/journal-3.text.json',
                )
                ..createSync(recursive: true)
                ..writeAsStringSync('{"stale":"journal"}');

          final service = buildService(
            documentsDirectory: tmp,
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 50,
          );

          final requestedEntries = [
            _createRequestedLogItemWithJsonPath(
              aliceHostId,
              12,
              entryId: 'journal-3',
              payloadType: SyncSequencePayloadType.journalEntity,
              jsonPath: '/text/2026-03-12/journal-3.text.json',
            ),
          ];

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            return offset == 0 ? requestedEntries : [];
          });

          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          service.processReRequest();
          async.flushMicrotasks();

          // Journal entity file should be deleted using jsonPath
          expect(journalFile.existsSync(), isFalse);

          service.dispose();
        });
      });

      test(
        'blocks path traversal when sweeping derived agent payload paths',
        () {
          fakeAsync((async) {
            final root = Directory.systemTemp.createTempSync(
              'backfill_sweep_safe',
            );
            addTearDown(() => root.deleteSync(recursive: true));
            final tmp = Directory(p.join(root.path, 'docs'))..createSync();

            final escapedPath = p.normalize(
              p.join(tmp.path, 'agent_entities/../../escape.json'),
            );
            expect(p.isWithin(tmp.path, escapedPath), isFalse);
            // The escaped file lands inside root but outside tmp (docs dir)
            final escapedFile = File(escapedPath)
              ..createSync(recursive: true)
              ..writeAsStringSync('keep-me');

            final service = buildService(
              documentsDirectory: tmp,
              requestInterval: const Duration(minutes: 5),
              maxBatchSize: 50,
            );

            final requestedEntries = [
              _createRequestedLogItemWithPayload(
                aliceHostId,
                10,
                entryId: '../../escape',
                payloadType: SyncSequencePayloadType.agentEntity,
              ),
            ];

            when(
              () => mockSequenceService.getRequestedEntries(
                limit: 50,
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((inv) async {
              final offset = inv.namedArguments[#offset] as int;
              return offset == 0 ? requestedEntries : [];
            });
            when(
              () => mockSequenceService.resetRequestCounts(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockSequenceService.markAsRequested(any()),
            ).thenAnswer((_) async {});

            service.processReRequest();
            async.flushMicrotasks();

            expect(escapedFile.existsSync(), isTrue);

            service.dispose();
          });
        },
      );

      test('paginates through all requested entries', () {
        fakeAsync((async) {
          final service = buildService(
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 2, // Small batch size to test pagination
          );

          final batch1 = [
            _createRequestedLogItem(aliceHostId, 1),
            _createRequestedLogItem(aliceHostId, 2),
          ];
          final batch2 = [
            _createRequestedLogItem(aliceHostId, 3),
          ];

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 2,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            if (offset == 0) return batch1;
            if (offset == 2) return batch2;
            return [];
          });

          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          int? result;
          service.processReRequest().then((r) => result = r);
          async.flushMicrotasks();

          // Should have processed 3 entries total (2 batches)
          expect(result, 3);

          // Should have sent 2 backfill requests
          verify(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).called(2);

          service.dispose();
        });
      });
    });

    group('bridge-walk suppression', () {
      final missingItems = [
        _createMissingLogItem(aliceHostId, 42),
        _createMissingLogItem(aliceHostId, 43),
      ];

      void stubMissingFetch() {
        when(
          () => mockSequenceService.getMissingEntriesWithLimits(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            maxAge: any(named: 'maxAge'),
            minAge: any(named: 'minAge'),
            requestedMinAge: any(named: 'requestedMinAge'),
            maxPerHost: any(named: 'maxPerHost'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer((_) async => missingItems);
        when(
          () => mockSequenceService.getMissingEntries(
            limit: any(named: 'limit'),
            maxRequestCount: any(named: 'maxRequestCount'),
            offset: any(named: 'offset'),
            minAge: any(named: 'minAge'),
          ),
        ).thenAnswer((_) async => missingItems);
        when(
          () => mockOutboxService.enqueueMessageOrThrow(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSequenceService.markAsRequested(any()),
        ).thenAnswer((_) async {});
      }

      test(
        'skips analysis+dispatch while the bridge is forward-walking '
        'the timeline — gaps in the sequence log may be closed by '
        'events still in the pipe, so asking peers now would race '
        'ahead of the inbound path and emit a bogus request',
        () {
          fakeAsync((async) {
            stubMissingFetch();
            final coordinator = MockQueuePipelineCoordinator();
            when(() => coordinator.isBridgeInFlight).thenReturn(true);

            final service = buildService(
              queueCoordinator: coordinator,
            );

            service.nudge();
            async.flushMicrotasks();

            verifyNever(() => mockOutboxService.enqueueMessageOrThrow(any()));
            verifyNever(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            );
          });
        },
      );

      test(
        'dispatches normally once the bridge walk has concluded',
        () {
          fakeAsync((async) {
            stubMissingFetch();
            final coordinator = MockQueuePipelineCoordinator();
            when(() => coordinator.isBridgeInFlight).thenReturn(false);

            final service = buildService(
              queueCoordinator: coordinator,
            );

            service.nudge();
            async.flushMicrotasks();

            verify(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).called(1);
          });
        },
      );

      test(
        'manual full backfill bypasses the bridge gate so a user '
        'action is never silently swallowed',
        () async {
          stubMissingFetch();
          final coordinator = MockQueuePipelineCoordinator();
          when(() => coordinator.isBridgeInFlight).thenReturn(true);

          final service = buildService(
            queueCoordinator: coordinator,
          );

          await service.processFullBackfill();

          verify(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).called(1);
        },
      );
    });

    group('nudgeAfterDrain', () {
      test(
        'coalesces a drain bypass behind an active automatic pass',
        () {
          fakeAsync((async) {
            final firstQuery = Completer<List<SyncSequenceLogItem>>();
            var queryCount = 0;
            when(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((_) {
              queryCount++;
              if (queryCount == 1) return firstQuery.future;
              return Future.syncValue(<SyncSequenceLogItem>[]);
            });

            final service = buildService(
              requestInterval: const Duration(minutes: 10),
              missingDebounce: const Duration(minutes: 7),
            );

            service.nudge();
            async.flushMicrotasks();
            service
              ..nudgeAfterDrain()
              ..nudgeAfterDrain();
            async.flushMicrotasks();

            expect(queryCount, 1);
            firstQuery.complete(<SyncSequenceLogItem>[]);
            async.flushMicrotasks();

            final captured = verify(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: captureAny(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).captured;
            expect(
              captured,
              equals([const Duration(minutes: 7), Duration.zero]),
              reason:
                  'the active normal pass must be followed by exactly one '
                  'coalesced drain-bypass pass',
            );
          });
        },
      );

      test(
        'collapses the missing-debounce minAge to zero so a row freshly '
        'flagged missing during catch-up is requested as soon as the '
        'inbound queue empties — the original 10-minute debounce only '
        'protects against in-flight reordering and is no longer '
        'load-bearing once the queue is genuinely drained',
        () {
          fakeAsync((async) {
            when(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((_) async => [_createMissingLogItem(aliceHostId, 99)]);
            when(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockSequenceService.markAsRequested(any()),
            ).thenAnswer((_) async {});

            final service = buildService(
              requestInterval: const Duration(minutes: 10),
            );

            service.nudgeAfterDrain();
            async.flushMicrotasks();

            final captured = verify(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: captureAny(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).captured;
            expect(captured.single, Duration.zero);
            verify(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).called(1);
          });
        },
      );

      test(
        'a periodic timer pass after a drain-bypass call still applies '
        'the debounce — the bypass is a one-shot flavor, not a sticky '
        'mode change',
        () {
          fakeAsync((async) {
            when(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((_) async => []);

            final service = buildService(
              requestInterval: const Duration(minutes: 10),
              missingDebounce: const Duration(minutes: 7),
            );

            service.nudgeAfterDrain();
            async.flushMicrotasks();
            service.nudge();
            async.flushMicrotasks();

            final captured = verify(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: captureAny(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).captured;
            expect(
              captured,
              equals([Duration.zero, const Duration(minutes: 7)]),
              reason:
                  'first call (drain bypass) clears minAge; second call '
                  '(periodic / nudge) restores the configured debounce',
            );
          });
        },
      );
    });

    group('_onQueueDepth via depth subscription in start()', () {
      test(
        'start() subscribes to queue depth changes when coordinator has a '
        'non-null queue, and _onQueueDepth skips nudge when no prior work',
        () {
          fakeAsync((async) {
            final mockQueue = MockInboundQueue();
            final coordinator = MockQueuePipelineCoordinator();
            final depthController =
                StreamController<QueueDepthSignal>.broadcast();
            addTearDown(depthController.close);

            when(() => coordinator.isBridgeInFlight).thenReturn(false);
            when(
              () => mockQueue.depthChanges,
            ).thenAnswer((_) => depthController.stream);

            when(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((_) async => []);

            final service = buildService(
              queueCoordinator: coordinator,
              queue: mockQueue,
              requestInterval: const Duration(minutes: 10),
            );

            service.start();
            async.flushMicrotasks();

            // Emit a zero-depth signal without any prior work — the guard
            // on line 143 (_queueHadWork == false) should prevent nudge.
            depthController.add(
              const QueueDepthSignal(
                total: 0,
              ),
            );
            async.flushMicrotasks();

            // nudgeAfterDrain would call _processBackfillRequests which calls
            // getMissingEntriesWithLimits; verify it was never called.
            verifyNever(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            );
          });
        },
      );

      test(
        '_onQueueDepth sets _queueHadWork on total > 0, then triggers '
        'nudgeAfterDrain (with debounce bypassed) when total drops to 0',
        () {
          fakeAsync((async) {
            final mockQueue = MockInboundQueue();
            final coordinator = MockQueuePipelineCoordinator();
            final depthController =
                StreamController<QueueDepthSignal>.broadcast();
            addTearDown(depthController.close);

            when(() => coordinator.isBridgeInFlight).thenReturn(false);
            when(
              () => mockQueue.depthChanges,
            ).thenAnswer((_) => depthController.stream);

            final missingEntry = _createMissingLogItem(aliceHostId, 7);
            final minAges = <Duration>[];

            when(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((inv) async {
              minAges.add(inv.namedArguments[#minAge] as Duration);
              return [missingEntry];
            });
            when(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockSequenceService.markAsRequested(any()),
            ).thenAnswer((_) async {});

            final service = buildService(
              queueCoordinator: coordinator,
              queue: mockQueue,
              requestInterval: const Duration(minutes: 10),
              missingDebounce: const Duration(minutes: 5),
            );

            service.start();
            async.flushMicrotasks();

            // Emit a positive-depth signal: _queueHadWork becomes true.
            depthController.add(
              const QueueDepthSignal(
                total: 3,
              ),
            );
            async.flushMicrotasks();

            // Verify no nudge yet — work latch set but queue not drained.
            expect(minAges, isEmpty);

            // Now drain to zero — _onQueueDepth should call nudgeAfterDrain
            // which bypasses the debounce (minAge == Duration.zero).
            depthController.add(
              const QueueDepthSignal(
                total: 0,
              ),
            );
            async.flushMicrotasks();

            expect(minAges, hasLength(1));
            expect(
              minAges.single,
              Duration.zero,
              reason: 'nudgeAfterDrain must bypass the missing debounce',
            );
            verify(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).called(1);
          });
        },
      );

      test(
        '_onQueueDepth silently returns when service is disposed before '
        'the depth signal arrives',
        () {
          fakeAsync((async) {
            final mockQueue = MockInboundQueue();
            final coordinator = MockQueuePipelineCoordinator();
            final depthController =
                StreamController<QueueDepthSignal>.broadcast();
            addTearDown(depthController.close);

            when(() => coordinator.isBridgeInFlight).thenReturn(false);
            when(
              () => mockQueue.depthChanges,
            ).thenAnswer((_) => depthController.stream);

            when(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((_) async => []);

            final service = buildService(
              queueCoordinator: coordinator,
              queue: mockQueue,
              requestInterval: const Duration(minutes: 10),
            );

            service.start();
            async.flushMicrotasks();

            // Prime _queueHadWork so the drain path would fire, then dispose.
            depthController.add(
              const QueueDepthSignal(
                total: 2,
              ),
            );
            async.flushMicrotasks();

            service.dispose();
            async.flushMicrotasks();

            // Emit the drain signal after disposal — the disposed guard
            // on line 138 must prevent any further processing.
            depthController.add(
              const QueueDepthSignal(
                total: 0,
              ),
            );
            async.flushMicrotasks();

            verifyNever(
              () => mockSequenceService.getMissingEntriesWithLimits(
                limit: any(named: 'limit'),
                maxRequestCount: any(named: 'maxRequestCount'),
                maxAge: any(named: 'maxAge'),
                minAge: any(named: 'minAge'),
                requestedMinAge: any(named: 'requestedMinAge'),
                maxPerHost: any(named: 'maxPerHost'),
                offset: any(named: 'offset'),
              ),
            );
          });
        },
      );
    });

    group('_sweepLocalFiles notification payload type', () {
      test(
        'sweeps notification files on re-request using derived path',
        () {
          fakeAsync((async) {
            final tmp = Directory.systemTemp.createTempSync(
              'backfill_sweep_notif',
            );
            addTearDown(() => tmp.deleteSync(recursive: true));

            // Pre-create the zombie notification file at the expected path.
            final notifFile = File('${tmp.path}/notifications/notif-42.json')
              ..createSync(recursive: true)
              ..writeAsStringSync('{"stale":"notif"}');

            final service = buildService(
              documentsDirectory: tmp,
              requestInterval: const Duration(minutes: 5),
              maxBatchSize: 50,
            );

            final requestedEntries = [
              _createRequestedLogItemWithPayload(
                aliceHostId,
                20,
                entryId: 'notif-42',
                payloadType: SyncSequencePayloadType.notification,
              ),
            ];

            when(
              () => mockSequenceService.getRequestedEntries(
                limit: 50,
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((inv) async {
              final offset = inv.namedArguments[#offset] as int;
              return offset == 0 ? requestedEntries : [];
            });
            when(
              () => mockSequenceService.resetRequestCounts(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockSequenceService.markAsRequested(any()),
            ).thenAnswer((_) async {});

            service.processReRequest();
            async.flushMicrotasks();

            expect(
              notifFile.existsSync(),
              isFalse,
              reason:
                  'notification zombie file must be deleted so the next '
                  'download can start fresh',
            );

            service.dispose();
          });
        },
      );

      test(
        'logs trace and continues when file.deleteSync() throws during sweep',
        () async {
          final tmp = Directory.systemTemp.createTempSync(
            'backfill_sweep_err',
          );
          addTearDown(() => tmp.deleteSync(recursive: true));

          // Create the zombie file so it genuinely exists on disk.
          // We use IOOverrides.runZoned below to intercept the specific file
          // path and make deleteSync() throw, exercising the catch branch on
          // lines 484-485 — no chmod or external process needed.
          final agentEntitiesDir = Directory('${tmp.path}/agent_entities')
            ..createSync();
          final entityFilePath = '${agentEntitiesDir.path}/entity-99.json';
          File(entityFilePath)
            ..createSync()
            ..writeAsStringSync('stale');

          // Use a base IOOverrides instance to call the real file factory
          // inside the zone without causing infinite recursion.
          final baseIO = _BaseIO();

          final traceMessages = <String>[];
          when(
            () => mockLogging.log(
              any<LogDomain>(),
              any<String>(),
              subDomain: any(named: 'subDomain'),
            ),
          ).thenAnswer((inv) {
            traceMessages.add(inv.positionalArguments[1] as String);
          });

          // Pass mockLogging as the domainLogger so _trace() calls reach it.
          final service = buildService(
            domainLogger: mockLogging,
            documentsDirectory: tmp,
            requestInterval: const Duration(minutes: 5),
            maxBatchSize: 50,
          );

          final requestedEntries = [
            _createRequestedLogItemWithPayload(
              aliceHostId,
              30,
              entryId: 'entity-99',
              payloadType: SyncSequencePayloadType.agentEntity,
            ),
          ];

          when(
            () => mockSequenceService.getRequestedEntries(
              limit: 50,
              offset: any(named: 'offset'),
            ),
          ).thenAnswer((inv) async {
            final offset = inv.namedArguments[#offset] as int;
            return offset == 0 ? requestedEntries : [];
          });
          when(
            () => mockSequenceService.resetRequestCounts(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockOutboxService.enqueueMessageOrThrow(any()),
          ).thenAnswer((_) async {});
          when(
            () => mockSequenceService.markAsRequested(any()),
          ).thenAnswer((_) async {});

          // Run processReRequest inside an IOOverrides zone so that the
          // specific entity file returns existsSync()==true but throws on
          // deleteSync() — this is the portable way to exercise the catch
          // branch without chmod or any external process.
          await IOOverrides.runZoned(
            service.processReRequest,
            createFile: (path) => path == entityFilePath
                ? _UndeletableFile(baseIO.createFile(path))
                : baseIO.createFile(path),
          );

          // The catch block on lines 484-485 must trace the failure and
          // then continue without crashing.
          expect(
            traceMessages.any(
              (m) =>
                  m.contains('sweepLocalFiles: failed to delete') &&
                  m.contains('entity-99'),
            ),
            isTrue,
            reason: 'catch block must log the failed delete',
          );
        },
      );

      test(
        'skips notificationStateUpdate entries with no derived path '
        '(no deletion, no crash)',
        () {
          fakeAsync((async) {
            final tmp = Directory.systemTemp.createTempSync(
              'backfill_sweep_notif_state',
            );
            addTearDown(() => tmp.deleteSync(recursive: true));

            // Pre-create a file at the path a *notification* would derive to,
            // so that if the sweep ever (incorrectly) derived a path for the
            // notificationStateUpdate type, this file would be deleted. It must
            // survive: notificationStateUpdate has no jsonPath fallback, so the
            // sweep falls through to `continue` and never touches disk.
            final survivor =
                File('${tmp.path}/notifications/notif-state-7.json')
                  ..createSync(recursive: true)
                  ..writeAsStringSync('{"stale":"notif-state"}');

            final service = buildService(
              documentsDirectory: tmp,
              requestInterval: const Duration(minutes: 5),
              maxBatchSize: 50,
            );

            final requestedEntries = [
              // entryId is set but payloadType is notificationStateUpdate with
              // no jsonPath, so _sweepLocalFiles has no path to resolve.
              _createRequestedLogItemWithPayload(
                aliceHostId,
                25,
                entryId: 'notif-state-7',
                payloadType: SyncSequencePayloadType.notificationStateUpdate,
              ),
            ];

            when(
              () => mockSequenceService.getRequestedEntries(
                limit: 50,
                offset: any(named: 'offset'),
              ),
            ).thenAnswer((inv) async {
              final offset = inv.namedArguments[#offset] as int;
              return offset == 0 ? requestedEntries : [];
            });
            when(
              () => mockSequenceService.resetRequestCounts(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockOutboxService.enqueueMessageOrThrow(any()),
            ).thenAnswer((_) async {});
            when(
              () => mockSequenceService.markAsRequested(any()),
            ).thenAnswer((_) async {});

            service.processReRequest();
            async.flushMicrotasks();

            expect(
              survivor.existsSync(),
              isTrue,
              reason:
                  'notificationStateUpdate has no derived path; the sweep must '
                  'leave unrelated files on disk untouched',
            );
            // The re-request must still complete normally despite the
            // un-sweepable payload type — i.e. it is silently skipped.
            verify(() => mockSequenceService.markAsRequested(any())).called(1);

            service.dispose();
          });
        },
      );
    });
  });
}

void _stubPassThroughSuppression(MockOnboardingSyncService onboarding) {
  when(
    () => onboarding.serializeInboundSuppression<bool>(any()),
  ).thenAnswer(
    (invocation) =>
        (invocation.positionalArguments.single as Future<bool> Function())
            .call(),
  );
}

SyncSequenceLogItem _createMissingLogItem(
  String hostId,
  int counter,
) {
  return SyncSequenceLogItem(
    hostId: hostId,
    counter: counter,
    payloadType: 0, // SyncSequencePayloadType.journalEntity.index
    originatingHostId: null,
    status: SyncSequenceStatus.missing.index,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    requestCount: 0,
  );
}

SyncSequenceLogItem _createRequestedLogItem(
  String hostId,
  int counter,
) {
  return SyncSequenceLogItem(
    hostId: hostId,
    counter: counter,
    payloadType: 0, // SyncSequencePayloadType.journalEntity.index
    originatingHostId: null,
    status: SyncSequenceStatus.requested.index,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    requestCount: 10, // Hit max retries
  );
}

SyncSequenceLogItem _createRequestedLogItemWithPayload(
  String hostId,
  int counter, {
  required String entryId,
  required SyncSequencePayloadType payloadType,
}) {
  return SyncSequenceLogItem(
    hostId: hostId,
    counter: counter,
    entryId: entryId,
    payloadType: payloadType.index,
    originatingHostId: null,
    status: SyncSequenceStatus.requested.index,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    requestCount: 10,
  );
}

SyncSequenceLogItem _createRequestedLogItemWithJsonPath(
  String hostId,
  int counter, {
  required String entryId,
  required SyncSequencePayloadType payloadType,
  required String jsonPath,
}) {
  return SyncSequenceLogItem(
    hostId: hostId,
    counter: counter,
    entryId: entryId,
    payloadType: payloadType.index,
    originatingHostId: null,
    status: SyncSequenceStatus.requested.index,
    jsonPath: jsonPath,
    createdAt: DateTime(2024),
    updatedAt: DateTime(2024),
    requestCount: 10,
  );
}
