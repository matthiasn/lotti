import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/features/sync/media/media_repair_service.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockOutboxService outboxService;
  late MockVectorClockService vectorClockService;
  late MockDomainLogger loggingService;
  late List<SyncMediaRequest> requests;

  const debounce = Duration(seconds: 20);

  MediaRepairService buildService({
    int? maxBatchSize,
    int? maxAttemptsPerEntry,
    int? maxTrackedEntries,
    Future<String?> Function(String entryId, String ownHost)? likelyHolder,
  }) => MediaRepairService(
    outboxService: outboxService,
    vectorClockService: vectorClockService,
    loggingService: loggingService,
    debounce: debounce,
    maxBatchSize: maxBatchSize,
    maxAttemptsPerEntry: maxAttemptsPerEntry,
    maxTrackedEntries: maxTrackedEntries,
    likelyHolder: likelyHolder,
  );

  setUp(() {
    outboxService = MockOutboxService();
    vectorClockService = MockVectorClockService();
    loggingService = MockDomainLogger();
    requests = [];

    when(() => vectorClockService.getHost()).thenAnswer((_) async => 'host-a');
    when(() => outboxService.enqueueMessage(any())).thenAnswer((
      invocation,
    ) async {
      final message = invocation.positionalArguments.first as SyncMessage;
      if (message is SyncMediaRequest) requests.add(message);
    });
    when(
      () => loggingService.log(
        any<LogDomain>(),
        any<String>(),
        subDomain: any<String>(named: 'subDomain'),
      ),
    ).thenAnswer((_) {});
    when(
      () => loggingService.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any<String>(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
  });

  test('caps tracked pending ids and attempt counters, evicting the oldest '
      'first so an evicted entry can be requested again', () {
    fakeAsync((async) {
      final service = buildService(
        maxTrackedEntries: 2,
        maxAttemptsPerEntry: 1,
      );
      addTearDown(service.dispose);

      service
        ..reportMissing(entryId: 'e0', relativePath: '/images/0')
        ..reportMissing(entryId: 'e1', relativePath: '/images/1');
      async.elapse(debounce);
      expect(requests.single.entryIds, ['e0', 'e1']);
      expect(service.debugAttemptedEntryCount, 2);

      // A third pending id pushes the oldest pending one out.
      service
        ..reportMissing(entryId: 'e2', relativePath: '/images/2')
        ..reportMissing(entryId: 'e3', relativePath: '/images/3')
        ..reportMissing(entryId: 'e4', relativePath: '/images/4');
      expect(service.debugPending, {'e3', 'e4'});

      async.elapse(debounce);
      expect(requests.last.entryIds, ['e3', 'e4']);
      // The flush itself trims the attempt counters back to the cap,
      // dropping the oldest (e0/e1) rather than waiting for a later miss.
      expect(service.debugAttemptedEntryCount, 2);

      // e3 used its single attempt and its counter is still tracked, so a
      // new miss is given up on.
      service.reportMissing(entryId: 'e3', relativePath: '/images/3');
      expect(service.debugPending, isEmpty);

      // e0's counter was evicted, so it is requestable again rather than
      // permanently given up on.
      service.reportMissing(entryId: 'e0', relativePath: '/images/0');
      expect(service.debugPending, {'e0'});
    });
  });

  test('coalesces a burst of misses into one request', () {
    fakeAsync((async) {
      final service = buildService();
      addTearDown(service.dispose);

      // A catch-up applying many media entries reports each miss separately.
      for (var i = 0; i < 5; i++) {
        service.reportMissing(entryId: 'entry-$i', relativePath: '/images/$i');
      }
      // Same entry reported twice — e.g. the entry is loaded again before the
      // window closes.
      service.reportMissing(entryId: 'entry-0', relativePath: '/images/0');

      // Nothing goes out while the window is open.
      expect(requests, isEmpty);

      async.elapse(debounce);

      expect(requests, hasLength(1));
      expect(
        requests.single.entryIds,
        ['entry-0', 'entry-1', 'entry-2', 'entry-3', 'entry-4'],
        reason: 'one request per burst, each entry named once',
      );
      expect(requests.single.requesterId, 'host-a');
    });
  });

  test('flushes pending misses without waiting for the debounce', () {
    fakeAsync((async) {
      final service = buildService();
      addTearDown(service.dispose);
      service
        ..reportMissing(entryId: 'image-1', relativePath: '/images/1')
        ..reportMissing(entryId: 'audio-1', relativePath: '/audio/1');
      expect(requests, isEmpty);
      unawaited(service.flushPendingForTesting());
      async.flushMicrotasks();
      expect(requests, hasLength(1));
      expect(requests.single.entryIds, ['image-1', 'audio-1']);
      expect(service.debugPending, isEmpty);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('splits a backlog across successive requests at the batch cap', () {
    fakeAsync((async) {
      final service = buildService(maxBatchSize: 2);
      addTearDown(service.dispose);

      for (var i = 0; i < 5; i++) {
        service.reportMissing(entryId: 'entry-$i', relativePath: '/images/$i');
      }

      async.elapse(debounce);
      expect(requests.single.entryIds, ['entry-0', 'entry-1']);

      // The surplus is not dropped: a fresh window is armed for it.
      async.elapse(debounce);
      expect(requests[1].entryIds, ['entry-2', 'entry-3']);

      async.elapse(debounce);
      expect(requests[2].entryIds, ['entry-4']);

      // Drained — no further traffic.
      async.elapse(debounce * 3);
      expect(requests, hasLength(3));
    });
  });

  group('addressing a request to the likely holder', () {
    test('a first attempt names the holder; a retry asks everyone', () {
      fakeAsync((async) {
        final asked = <(String, String)>[];
        final service = buildService(
          likelyHolder: (entryId, ownHost) async {
            asked.add((entryId, ownHost));
            return entryId == 'known' ? 'host-c' : null;
          },
        );
        addTearDown(service.dispose);

        service
          ..reportMissing(entryId: 'known', relativePath: '/images/k')
          ..reportMissing(entryId: 'unknown', relativePath: '/images/u');
        async.elapse(debounce);

        expect(requests.single.entryIds, ['known', 'unknown']);
        // Only the entry with a known holder is addressed; the other is
        // left to every holder.
        expect(requests.single.holders, {'known': 'host-c'});
        expect(asked, [('known', 'host-a'), ('unknown', 'host-a')]);

        // Nobody answered: the next attempt is a broadcast, in case the
        // guessed device is away or lacks the blob after all.
        service.reportMissing(entryId: 'known', relativePath: '/images/k');
        async.elapse(debounce);

        expect(requests, hasLength(2));
        expect(requests.last.entryIds, ['known']);
        expect(requests.last.holders, isNull);
        expect(asked, hasLength(2), reason: 'a retry looks nobody up');
      });
    });

    test('without a lookup every request is a broadcast', () {
      fakeAsync((async) {
        final service = buildService();
        addTearDown(service.dispose);

        service.reportMissing(entryId: 'entry-1', relativePath: '/images/1');
        async.elapse(debounce);

        expect(requests.single.holders, isNull);
      });
    });

    test('a failed lookup is logged and the entry is broadcast', () {
      fakeAsync((async) {
        final service = buildService(
          likelyHolder: (_, _) async => throw StateError('db closed'),
        );
        addTearDown(service.dispose);

        service.reportMissing(entryId: 'entry-1', relativePath: '/images/1');
        async.elapse(debounce);

        expect(requests.single.entryIds, ['entry-1']);
        expect(requests.single.holders, isNull);
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'mediaRepair.holder',
          ),
        ).called(1);
      });
    });

    test('dispose during the lookup sends nothing', () {
      fakeAsync((async) {
        final lookup = Completer<String?>();
        final service = buildService(likelyHolder: (_, _) => lookup.future)
          ..reportMissing(entryId: 'entry-1', relativePath: '/images/1');
        async.elapse(debounce);
        service.dispose();
        lookup.complete('host-c');
        async.flushMicrotasks();

        expect(requests, isEmpty);
        expect(service.debugAttemptedEntryCount, 0);
      });
    });
  });

  test('gives up on an entry after the attempt cap', () {
    fakeAsync((async) {
      final service = buildService(maxAttemptsPerEntry: 2);
      addTearDown(service.dispose);

      // Nobody answers, so the loader keeps reporting the same miss.
      for (var round = 0; round < 5; round++) {
        service.reportMissing(entryId: 'orphan', relativePath: '/images/x');
        async.elapse(debounce);
      }

      expect(
        requests,
        hasLength(2),
        reason: 'a blob no peer holds must not be requested forever',
      );
    });
  });

  /// A settings store backed by [stored], so a second service instance
  /// reads what the first one saved.
  MockSettingsDb settingsBackedBy(Map<String, String> stored) {
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer(
      (invocation) async => stored[invocation.positionalArguments.single],
    );
    when(() => settings.saveSettingsItem(any(), any())).thenAnswer((
      invocation,
    ) async {
      stored[invocation.positionalArguments[0] as String] =
          invocation.positionalArguments[1] as String;
      return 1;
    });
    return settings;
  }

  test('the attempt cap holds across a restart, so an unanswerable entry '
      'is not requested again on every launch', () {
    fakeAsync((async) {
      final settings = settingsBackedBy(<String, String>{});
      MediaRepairService launch() => MediaRepairService(
        outboxService: outboxService,
        vectorClockService: vectorClockService,
        loggingService: loggingService,
        settingsDb: settings,
        debounce: debounce,
        maxAttemptsPerEntry: 2,
      );

      final first = launch();
      for (var round = 0; round < 2; round++) {
        first.reportMissing(entryId: 'orphan', relativePath: '/images/x');
        async.elapse(debounce);
      }
      first.dispose();
      expect(requests, hasLength(2));

      final second = launch();
      addTearDown(second.dispose);
      async.flushMicrotasks();
      second.reportMissing(entryId: 'orphan', relativePath: '/images/x');
      async.elapse(debounce);

      expect(requests, hasLength(2));
    });
  });

  test('a failed enqueue stores no attempt, so the next launch still asks', () {
    fakeAsync((async) {
      final stored = <String, String>{};
      final settings = settingsBackedBy(stored);
      when(
        () => outboxService.enqueueMessage(any()),
      ).thenThrow(Exception('outbox unavailable'));
      final first = MediaRepairService(
        outboxService: outboxService,
        vectorClockService: vectorClockService,
        loggingService: loggingService,
        settingsDb: settings,
        debounce: debounce,
        maxAttemptsPerEntry: 1,
      )..reportMissing(entryId: 'orphan', relativePath: '/images/x');
      async.elapse(debounce);
      first.dispose();
      expect(stored, isEmpty);

      when(() => outboxService.enqueueMessage(any())).thenAnswer((
        invocation,
      ) async {
        final message = invocation.positionalArguments.first as SyncMessage;
        if (message is SyncMediaRequest) requests.add(message);
      });
      final second = MediaRepairService(
        outboxService: outboxService,
        vectorClockService: vectorClockService,
        loggingService: loggingService,
        settingsDb: settings,
        debounce: debounce,
        maxAttemptsPerEntry: 1,
      );
      addTearDown(second.dispose);
      async.flushMicrotasks();
      second.reportMissing(entryId: 'orphan', relativePath: '/images/x');
      async.elapse(debounce);

      expect(requests.single.entryIds, ['orphan']);
    });
  });

  test('a request sent while the service is disposed still counts', () {
    fakeAsync((async) {
      final stored = <String, String>{};
      final enqueue = Completer<void>();
      when(
        () => outboxService.enqueueMessage(any()),
      ).thenAnswer((_) => enqueue.future);
      final service = MediaRepairService(
        outboxService: outboxService,
        vectorClockService: vectorClockService,
        loggingService: loggingService,
        settingsDb: settingsBackedBy(stored),
        debounce: debounce,
      )..reportMissing(entryId: 'orphan', relativePath: '/images/x');
      async.elapse(debounce);
      service.dispose();
      enqueue.complete();
      async.flushMicrotasks();

      expect(
        stored[MediaRepairService.attemptsSettingsKey],
        '{"orphan":1}',
      );
    });
  });

  test('an older flush finishing last cannot store its counts over a newer '
      "flush's", () {
    fakeAsync((async) {
      final stored = <String, String>{};
      final firstEnqueue = Completer<void>();
      var enqueues = 0;
      when(() => outboxService.enqueueMessage(any())).thenAnswer((_) {
        enqueues++;
        return enqueues == 1 ? firstEnqueue.future : Future<void>.value();
      });
      final service = MediaRepairService(
        outboxService: outboxService,
        vectorClockService: vectorClockService,
        loggingService: loggingService,
        settingsDb: settingsBackedBy(stored),
        debounce: debounce,
      );
      addTearDown(service.dispose);

      service.reportMissing(entryId: 'first', relativePath: '/images/1');
      async.elapse(debounce);
      service.reportMissing(entryId: 'second', relativePath: '/images/2');
      unawaited(service.flushPendingForTesting());
      async.flushMicrotasks();
      firstEnqueue.complete();
      async.flushMicrotasks();

      expect(enqueues, 2);
      expect(
        jsonDecode(stored[MediaRepairService.attemptsSettingsKey]!),
        {'first': 1, 'second': 1},
      );
    });
  });

  test('stored counts that cannot be read are logged and not applied', () {
    fakeAsync((async) {
      final settings = MockSettingsDb();
      when(
        () => settings.itemByKey(any()),
      ).thenAnswer((_) async => 'not json');
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenThrow(StateError('settings closed'));
      final service = MediaRepairService(
        outboxService: outboxService,
        vectorClockService: vectorClockService,
        loggingService: loggingService,
        settingsDb: settings,
        debounce: debounce,
      );
      addTearDown(service.dispose);

      service.reportMissing(entryId: 'photo', relativePath: '/images/p');
      async.elapse(debounce);

      expect(requests, hasLength(1));
      for (final sub in ['mediaRepair.load', 'mediaRepair.save']) {
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: sub,
          ),
        ).called(1);
      }
    });
  });

  test('a host lookup error is logged and a later miss can retry', () {
    fakeAsync((async) {
      final failure = StateError('host unavailable');
      when(vectorClockService.getHost).thenThrow(failure);
      final service = buildService();
      addTearDown(service.dispose);
      service.reportMissing(entryId: 'image', relativePath: '/images/1');
      async.elapse(debounce);
      verify(
        () => loggingService.error(
          LogDomain.sync,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'mediaRepair.flush',
        ),
      ).called(1);
      expect(service.debugAttemptedEntryCount, 0);
      when(vectorClockService.getHost).thenAnswer((_) async => 'host');
      service.reportMissing(entryId: 'image', relativePath: '/images/1');
      async.elapse(debounce);
      expect(requests.single.entryIds, ['image']);
    });
  });

  test('keeps ids pending when the host id is not resolvable yet', () {
    fakeAsync((async) {
      when(() => vectorClockService.getHost()).thenAnswer((_) async => null);
      final service = buildService();
      addTearDown(service.dispose);

      service.reportMissing(entryId: 'entry-1', relativePath: '/images/1');
      async.elapse(debounce);

      expect(requests, isEmpty);
      expect(
        service.debugPending,
        {'entry-1'},
        reason:
            'an unattributable request is worse than a delayed one; the '
            'entry must survive to be asked for once the host exists',
      );
    });
  });

  test("a failed enqueue does not consume the entry's attempt budget", () {
    fakeAsync((async) {
      when(
        () => outboxService.enqueueMessage(any()),
      ).thenThrow(Exception('outbox unavailable'));

      final service = buildService(maxAttemptsPerEntry: 1);
      addTearDown(service.dispose);

      service.reportMissing(entryId: 'entry-1', relativePath: '/images/1');
      async.elapse(debounce);

      expect(
        service.debugPending,
        {'entry-1'},
        reason:
            'a transient outbox failure is not evidence that no peer has '
            'the blob, so it must not burn the single allowed attempt',
      );

      // With the outbox healthy again the entry is still requestable.
      when(() => outboxService.enqueueMessage(any())).thenAnswer((
        invocation,
      ) async {
        final message = invocation.positionalArguments.first as SyncMessage;
        if (message is SyncMediaRequest) requests.add(message);
      });
      async.elapse(debounce);

      expect(requests.single.entryIds, ['entry-1']);
    });
  });

  test('dispose cancels a pending window so no request escapes', () {
    fakeAsync((async) {
      buildService()
        ..reportMissing(entryId: 'entry-1', relativePath: '/images/1')
        ..dispose();

      async.elapse(debounce * 2);
      expect(requests, isEmpty);
    });
  });

  test('dispose during host lookup prevents sending and restoring state', () {
    fakeAsync((async) {
      final host = Completer<String?>();
      when(() => vectorClockService.getHost()).thenAnswer((_) => host.future);
      final service = buildService()
        ..reportMissing(entryId: 'entry-1', relativePath: '/images/1');
      async.elapse(debounce);
      service.dispose();
      host.complete('host-a');
      async.flushMicrotasks();
      expect(requests, isEmpty);
      expect(service.debugPending, isEmpty);
      expect(service.debugAttemptedEntryCount, 0);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('enqueue failure after dispose cannot restore retries or timers', () {
    fakeAsync((async) {
      final enqueue = Completer<void>();
      when(
        () => outboxService.enqueueMessage(any()),
      ).thenAnswer((_) => enqueue.future);
      final service = buildService()
        ..reportMissing(entryId: 'entry-1', relativePath: '/images/1');
      async.elapse(debounce);
      expect(service.debugAttemptedEntryCount, 1);
      service.dispose();
      enqueue.completeError(StateError('synthetic outbox shutdown'));
      async.flushMicrotasks();
      expect(service.debugPending, isEmpty);
      expect(service.debugAttemptedEntryCount, 0);
      expect(async.pendingTimers, isEmpty);
      verify(() => outboxService.enqueueMessage(any())).called(1);
    });
  });

  test('a miss reported after dispose does not re-arm the timer', () {
    fakeAsync((async) {
      buildService()
        ..dispose()
        ..reportMissing(entryId: 'entry-1', relativePath: '/images/1');

      async.elapse(debounce * 2);
      expect(requests, isEmpty);
    });
  });
}
