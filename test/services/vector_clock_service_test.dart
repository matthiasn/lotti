import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados2;
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/vector_clock_keys.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fallbacks.dart';
import '../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsDb settingsDb;
  late VectorClockService service;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    await getIt.reset();
    settingsDb = SettingsDb(inMemoryDatabase: true);
    getIt.registerSingleton<SettingsDb>(settingsDb);
    service = buildVectorClockService();
    await service.initialized;
  });

  tearDown(() async {
    await getIt.reset();
    await settingsDb.close();
  });

  group('VectorClockService', () {
    test('init sets host and counter', () async {
      final host = await service.getHost();
      expect(host, isNotNull);
      expect(host, isNotEmpty);

      final counter = await service.getNextAvailableCounter();
      expect(counter, firstVectorClockCounter);
    });

    test(
      'without a sync database or logger it still reserves, and has no '
      'ledger to migrate',
      () async {
        final bare = VectorClockService(settingsDb: settingsDb);
        await bare.initialized;
        final before = await bare.getNextAvailableCounter();

        await bare.getNextVectorClock();

        expect(await bare.getNextAvailableCounter(), before + 1);
        expect(await bare.migrateUnrecordedReservations(), 0);
      },
    );

    test('setNewHost creates new host UUID', () async {
      final originalHost = await service.getHost();
      final newHost = await service.setNewHost();

      expect(newHost, isNotNull);
      expect(newHost, isNotEmpty);
      expect(newHost, isNot(originalHost));

      // A new host starts at its first counter.
      final counter = await service.getNextAvailableCounter();
      expect(counter, firstVectorClockCounter);
    });

    test('increment increases counter', () async {
      final initialCounter = await service.getNextAvailableCounter();
      await service.increment();
      final afterIncrement = await service.getNextAvailableCounter();

      expect(afterIncrement, initialCounter + 1);
    });

    test('setNextAvailableCounter persists counter', () async {
      await service.setNextAvailableCounter(42);
      final counter = await service.getNextAvailableCounter();
      expect(counter, 42);
    });

    test(
      'an existing host keeps its SHA-1 identity across counter changes',
      () async {
        await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
        final restored = VectorClockService(settingsDb: settingsDb);
        await restored.initialized;

        const expected = '2760b4b57d489e92f8a78b468f1868d8837cbadd';
        expect(await restored.getHostHash(), expected);
        await restored.increment();
        expect(await restored.getHostHash(), expected);
      },
    );

    test('a new host replaces the identity in memory and on restart', () async {
      final original = await service.getHostHash();
      final host = await service.setNewHost();
      final expected = sha1.convert(utf8.encode(host)).toString();
      expect(expected, isNot(original));
      expect(await service.getHostHash(), expected);
      final restarted = VectorClockService(settingsDb: settingsDb);
      await restarted.initialized;
      expect(await restarted.getHost(), host);
      expect(await restarted.getHostHash(), expected);
    });

    test(
      'the first clock reserves the first counter for this host alone',
      () async {
        final host = (await service.getHost())!;
        final clock = await service.getNextVectorClock();
        expect(clock.vclock, {host: firstVectorClockCounter});
      },
    );

    test('getNextVectorClock increments counter', () async {
      final initialCounter = await service.getNextAvailableCounter();
      await service.getNextVectorClock();
      final afterClock = await service.getNextAvailableCounter();

      expect(afterClock, initialCounter + 1);
    });

    test('getNextVectorClock merges with previous clock', () async {
      final host = await service.getHost();
      const previousClock = VectorClock({'other-host': 5, 'another-host': 10});

      final mergedClock = await service.getNextVectorClock(
        previous: previousClock,
      );

      expect(mergedClock.vclock, containsPair('other-host', 5));
      expect(mergedClock.vclock, containsPair('another-host', 10));
      expect(mergedClock.vclock, containsPair(host, anything));
    });

    // ── Property: merge invariants over generated (counter, previous) pairs.
    // The merged clock must contain every foreign key unchanged, and the
    // local host entry must dominate both the local counter and any stale
    // local entry embedded in the previous clock.
    glados2.Glados2(
      glados2.IntAnys(glados2.any).intInRange(0, 200),
      glados2.IntAnys(glados2.any).intInRange(0, 300),
      glados2.ExploreConfig(numRuns: 60),
    ).test('getNextVectorClock merge invariants', (
      localCounter,
      previousLocal,
    ) async {
      await getIt.reset();
      final db = SettingsDb(inMemoryDatabase: true);
      getIt.registerSingleton<SettingsDb>(db);
      final svc = buildVectorClockService();
      await svc.initialized;
      await svc.setNextAvailableCounter(localCounter);
      final host = await svc.getHost();

      final previous = VectorClock({
        'host-a': localCounter % 7,
        'host-b': previousLocal % 11,
        host!: previousLocal,
      });

      final merged = await svc.getNextVectorClock(previous: previous);

      // Every foreign entry carries over unchanged.
      expect(merged.vclock['host-a'], localCounter % 7);
      expect(merged.vclock['host-b'], previousLocal % 11);
      // The local entry dominates both inputs: it is >= the local counter
      // and strictly greater than the previous clock's local entry.
      final local = merged.vclock[host]!;
      expect(local, greaterThanOrEqualTo(localCounter));
      expect(local, greaterThan(previousLocal));
      // No keys beyond previous + local host.
      expect(merged.vclock.keys.toSet(), {'host-a', 'host-b', host});
      await db.close();
    }, tags: 'glados');

    test('lastReservedCounter is the highest counter handed out', () async {
      expect(await service.lastReservedCounter(), firstVectorClockCounter - 1);

      final host = await service.getHost();
      final first = await service.getNextVectorClock();
      final second = await service.getNextVectorClock();

      expect(await service.lastReservedCounter(), second.vclock[host]);
      expect(second.vclock[host], first.vclock[host]! + 1);
    });

    test('getNextVectorClock uses counter value in clock', () async {
      await service.setNextAvailableCounter(100);
      final host = await service.getHost();

      final clock = await service.getNextVectorClock();

      expect(clock.vclock[host], 100);
    });

    test(
      'multiple getNextVectorClock calls increment counter sequentially',
      () async {
        final host = await service.getHost();
        await service.setNextAvailableCounter(0);

        final clock1 = await service.getNextVectorClock();
        final clock2 = await service.getNextVectorClock();
        final clock3 = await service.getNextVectorClock();

        expect(clock1.vclock[host], 0);
        expect(clock2.vclock[host], 1);
        expect(clock3.vclock[host], 2);
      },
    );

    test('counter persists across service instances', () async {
      await service.setNextAvailableCounter(50);

      // Create new service instance
      final newService = buildVectorClockService();
      await newService.initialized;

      final counter = await newService.getNextAvailableCounter();
      expect(counter, 50);
    });

    test(
      'a stored host without a stored counter keeps the host and starts '
      'the counter at the first counter, persisting it',
      () async {
        await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
        await settingsDb.removeSettingsItem(nextAvailableCounterKey);

        final newService = buildVectorClockService();
        await newService.initialized;

        expect(await newService.getHost(), 'penguin-host');
        expect(await newService.getNextAvailableCounter(), 1);
        expect(await settingsDb.itemByKey(nextAvailableCounterKey), '1');
      },
    );

    group('counter numbering (ADR 0080)', () {
      test(
        "a new host's first write extends a peer's clock by counter 1, "
        'which dominates the version it extends',
        () async {
          const previous = VectorClock({'device-a': 1});
          final reservation = await service.reserveNextVectorClock(
            previous: previous,
          );
          await reservation.commit();
          final host = (await service.getHost())!;

          expect(reservation.vc.vclock, {'device-a': 1, host: 1});
          expect(
            VectorClock.compare(previous, reservation.vc),
            VclockStatus.b_gt_a,
          );
        },
      );

      test(
        'settings restored from an older backup continue above the highest '
        'counter the sequence log records, so no counter is used twice',
        () async {
          final syncDb = SyncDatabase(inMemoryDatabase: true);
          addTearDown(syncDb.close);
          await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
          await settingsDb.saveSettingsItem(nextAvailableCounterKey, '3');
          await syncDb.recordSequenceEntry(
            SyncSequenceLogCompanion.insert(
              hostId: 'penguin-host',
              counter: 9,
              status: Value(SyncSequenceStatus.received.index),
              createdAt: DateTime(2026, 10, 11),
              updatedAt: DateTime(2026, 10, 11),
            ),
          );
          expect(
            await syncDb.highestRecordedCounterForHost('penguin-host'),
            9,
          );
          expect(await syncDb.highestRecordedCounterForHost('other'), isNull);

          final domainLogger = MockDomainLogger();
          when(
            () => domainLogger.log(
              any<LogDomain>(),
              any<String>(),
              subDomain: any<String?>(named: 'subDomain'),
            ),
          ).thenAnswer((_) {});
          final restarted = VectorClockService(
            settingsDb: settingsDb,
            syncDatabase: () => syncDb,
            domainLogger: () => domainLogger,
          );
          await restarted.initialized;
          final vc = await restarted.getNextVectorClock();

          expect(vc.vclock, {'penguin-host': 10});
          verify(
            () => domainLogger.log(
              LogDomain.sync,
              any<String>(that: contains('continuing at 10')),
              subDomain: 'vectorClock.catchUp',
            ),
          ).called(1);
          expect(await settingsDb.itemByKey(nextAvailableCounterKey), '11');

          // A counter already above what the log records stands.
          await settingsDb.saveSettingsItem(nextAvailableCounterKey, '20');
          final ahead = VectorClockService(
            settingsDb: settingsDb,
            syncDatabase: () => syncDb,
          );
          await ahead.initialized;
          expect(await ahead.getNextAvailableCounter(), 20);
        },
      );

      test(
        'a reservation waits for the restore re-population and continues '
        'above the counters it re-records',
        () async {
          final syncDb = SyncDatabase(inMemoryDatabase: true);
          addTearDown(syncDb.close);
          await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
          await settingsDb.saveSettingsItem(nextAvailableCounterKey, '3');
          final restarted = VectorClockService(
            settingsDb: settingsDb,
            syncDatabase: () => syncDb,
          );
          final population = Completer<void>();
          final held = restarted.holdReservationsWhile(
            () => population.future,
          );

          VectorClock? reserved;
          final reservation = restarted.getNextVectorClock().then(
            (vc) => reserved = vc,
          );
          await pumpEventQueue();
          expect(reserved, isNull);

          // The population re-records a counter a stored payload carries.
          await syncDb.recordSequenceEntry(
            SyncSequenceLogCompanion.insert(
              hostId: 'penguin-host',
              counter: 9,
              status: Value(SyncSequenceStatus.received.index),
              createdAt: DateTime(2026, 10, 11),
              updatedAt: DateTime(2026, 10, 11),
            ),
          );
          population.complete();
          await held;
          await reservation;

          expect(reserved!.vclock, {'penguin-host': 10});
        },
      );

      test('a failed population still lifts the hold', () async {
        final restarted = buildVectorClockService();
        final held = restarted.holdReservationsWhile(
          () async => throw StateError('population failed'),
        );

        await expectLater(held, throwsStateError);
        final vc = await restarted.getNextVectorClock();
        expect(vc.vclock, hasLength(1));
      });

      test('an unreadable sequence log is logged and the stored counter '
          'stands', () async {
        final syncDb = MockSyncDatabase();
        final domainLogger = MockDomainLogger();
        _stubDomainLoggerError(domainLogger);
        when(
          () => syncDb.highestRecordedCounterForHost(any()),
        ).thenThrow(StateError('sync database closed'));
        await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
        await settingsDb.saveSettingsItem(nextAvailableCounterKey, '7');

        final restarted = VectorClockService(
          settingsDb: settingsDb,
          syncDatabase: () => syncDb,
          domainLogger: () => domainLogger,
        );
        await restarted.initialized;

        expect(await restarted.getNextAvailableCounter(), 7);
        verify(
          () => domainLogger.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'vectorClock.catchUp',
          ),
        ).called(1);
      });

      test(
        'a host that never handed out a counter skips 0 on its next start',
        () async {
          // A build before ADR 0080 persisted watermark 0 for a new host.
          await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
          await settingsDb.saveSettingsItem(nextAvailableCounterKey, '0');

          final restarted = buildVectorClockService();
          await restarted.initialized;
          final vc = await restarted.getNextVectorClock();

          expect(vc.vclock, {'penguin-host': 1});
          expect(await settingsDb.itemByKey(nextAvailableCounterKey), '2');
        },
      );

      test(
        'a host an older build started at 0 continues from its watermark',
        () async {
          // Counter 0 was handed out, so the persisted watermark is 1.
          await settingsDb.saveSettingsItem(hostKey, 'penguin-host');
          await settingsDb.saveSettingsItem(nextAvailableCounterKey, '1');

          final restarted = buildVectorClockService();
          await restarted.initialized;
          final vc = await restarted.getNextVectorClock(
            previous: const VectorClock({'penguin-host': 0}),
          );

          expect(vc.vclock, {'penguin-host': 1});
        },
      );
    });

    test('host persists across service instances', () async {
      final originalHost = await service.getHost();

      // Create new service instance
      final newService = buildVectorClockService();
      await newService.initialized;

      final loadedHost = await newService.getHost();
      expect(loadedHost, originalHost);
    });

    test(
      'catches up when previous clock has higher counter for our host',
      () async {
        final host = await service.getHost();
        await service.setNextAvailableCounter(10);

        // Simulate a previous clock (e.g., from synced data) with higher counter
        final previousClock = VectorClock({host!: 100, 'other-host': 5});

        final newClock = await service.getNextVectorClock(
          previous: previousClock,
        );

        // Should use previousHostCounter + 1, not our local counter
        expect(newClock.vclock[host], 101);
        // Local counter should be updated to stay ahead
        expect(await service.getNextAvailableCounter(), 102);
      },
    );

    test(
      'does not catch up when previous clock has lower counter for our host',
      () async {
        final host = await service.getHost();
        await service.setNextAvailableCounter(100);

        // Previous clock has a lower counter for our host
        final previousClock = VectorClock({host!: 50, 'other-host': 5});

        final newClock = await service.getNextVectorClock(
          previous: previousClock,
        );

        // Should use our local counter, not the previous one
        expect(newClock.vclock[host], 100);
        // Local counter incremented normally
        expect(await service.getNextAvailableCounter(), 101);
      },
    );
  });

  group('VectorClockService reservations', () {
    test(
      'reserveNextVectorClock records a durable reserved sequence row '
      'when the sync database is available',
      () async {
        final syncDb = SyncDatabase(inMemoryDatabase: true);
        getIt.registerSingleton<SyncDatabase>(syncDb);
        addTearDown(syncDb.close);

        await service.setNextAvailableCounter(900);
        final host = await service.getHost();

        final reservation = await service.reserveNextVectorClock();

        final reserved = await syncDb.getEntryByHostAndCounter(host!, 900);
        expect(reserved, isNotNull);
        expect(reserved!.entryId, isNull);
        expect(reserved.status, SyncSequenceStatus.reserved.index);
        expect(await syncDb.reservedSequenceCountersForHost(hostId: host), [
          900,
        ]);

        await syncDb.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: Value(host),
            counter: const Value(900),
            entryId: const Value('entry-900'),
            payloadType: Value(SyncSequencePayloadType.journalEntity.index),
            status: Value(SyncSequenceStatus.received.index),
            createdAt: Value(DateTime(2026, 5, 24, 11, 4)),
            updatedAt: Value(DateTime(2026, 5, 24, 11, 4)),
          ),
        );

        final bound = await syncDb.getEntryByHostAndCounter(host, 900);
        expect(bound!.entryId, 'entry-900');
        expect(bound.status, SyncSequenceStatus.received.index);
        expect(
          await syncDb.reservedSequenceCountersForHost(hostId: host),
          isEmpty,
        );

        await reservation.commit();
      },
    );

    test(
      'reserveNextVectorClock persists the advance eagerly — a crash '
      'between reserve and any subsequent entity write can only burn the '
      'counter, never re-hand it (collision-safe across DB files)',
      () async {
        await service.setNextAvailableCounter(10);

        final reservation = await service.reserveNextVectorClock();
        final host = await service.getHost();
        expect(reservation.vc.vclock[host], 10);

        // Counter already persisted BEFORE the caller can run any write.
        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 11);

        // commit is a no-op under persist-on-reserve semantics.
        await reservation.commit();
      },
    );

    test(
      'release logs the burn and notifies the burn handler — the counter '
      'is already on disk (cannot rewind) so proactive broadcast is the '
      'only way for peers to skip gap detection',
      () async {
        await service.setNextAvailableCounter(20);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        final reservation = await service.reserveNextVectorClock();
        await reservation.release();

        expect(burnt, [20]);

        // In-memory watermark did NOT rewind.
        expect(await service.getNextAvailableCounter(), 21);

        // Persisted watermark held at 21 through the release.
        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 21);

        service.setBurnHandler(null);
      },
    );

    test(
      'release marks the reserved row burnPending before invoking the '
      'handler so a failed broadcast remains retryable',
      () async {
        final syncDb = SyncDatabase(inMemoryDatabase: true);
        getIt.registerSingleton<SyncDatabase>(syncDb);
        addTearDown(syncDb.close);

        await service.setNextAvailableCounter(30);
        final host = await service.getHost();
        service.setBurnHandler((_, _) async {
          throw StateError('broadcast failed');
        });

        final reservation = await service.reserveNextVectorClock();
        await reservation.release();

        final row = await syncDb.getEntryByHostAndCounter(host!, 30);
        expect(row, isNotNull);
        expect(row!.entryId, isNull);
        expect(row.status, SyncSequenceStatus.burnPending.index);
        expect(
          await syncDb.reservedSequenceCountersForHost(hostId: host),
          isEmpty,
        );
        expect(await syncDb.burnPendingSequenceCountersForHost(hostId: host), [
          30,
        ]);

        service.setBurnHandler(null);
      },
    );

    test('release awaits the burn handler before completing', () async {
      await service.setNextAvailableCounter(35);
      final handlerStarted = Completer<void>();
      final handlerMayFinish = Completer<void>();
      final events = <String>[];
      var releaseCompleted = false;
      service.setBurnHandler((_, counter) async {
        events.add('start:$counter');
        handlerStarted.complete();
        await handlerMayFinish.future;
        events.add('finish:$counter');
      });

      final reservation = await service.reserveNextVectorClock();
      final releaseFuture = reservation.release().whenComplete(() {
        releaseCompleted = true;
      });

      await handlerStarted.future;
      await Future<void>.value();

      expect(releaseCompleted, isFalse);
      expect(events, ['start:35']);

      handlerMayFinish.complete();
      await releaseFuture;

      expect(releaseCompleted, isTrue);
      expect(events, ['start:35', 'finish:35']);

      service.setBurnHandler(null);
    });

    test(
      'reservation ledger write failures are logged without losing the '
      'persisted counter',
      () async {
        final syncDb = MockSyncDatabase();
        final domainLogger = MockDomainLogger();
        getIt
          ..registerSingleton<SyncDatabase>(syncDb)
          ..registerSingleton<DomainLogger>(domainLogger);
        _stubDomainLoggerError(domainLogger);
        when(
          () => syncDb.recordReservedSequenceCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenThrow(StateError('ledger failed'));

        await service.setNextAvailableCounter(60);
        final reservation = await service.reserveNextVectorClock();

        expect(await service.getNextAvailableCounter(), 61);
        verify(
          () => domainLogger.error(
            LogDomain.sync,
            any<Object>(),
            message: any<String>(
              named: 'message',
              that: contains('VC reservation ledger write failed'),
            ),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'vc.reserve.ledger',
          ),
        ).called(1);

        await reservation.commit();
      },
    );

    test(
      'burn-pending ledger write failures are logged while the burn handler '
      'still gets the counter',
      () async {
        final syncDb = MockSyncDatabase();
        final domainLogger = MockDomainLogger();
        getIt
          ..registerSingleton<SyncDatabase>(syncDb)
          ..registerSingleton<DomainLogger>(domainLogger);
        _stubDomainLoggerError(domainLogger);
        when(
          () => syncDb.recordReservedSequenceCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenAnswer((_) async => 1);
        when(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenThrow(StateError('burn ledger failed'));

        await service.setNextAvailableCounter(70);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        final reservation = await service.reserveNextVectorClock();
        await reservation.release();

        expect(burnt, [70]);
        verify(
          () => domainLogger.error(
            LogDomain.sync,
            any<Object>(),
            message: any<String>(
              named: 'message',
              that: contains('VC burn-pending ledger write failed'),
            ),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'vc.burn.ledger',
          ),
        ).called(1);

        service.setBurnHandler(null);
      },
    );

    test('commit is idempotent and safe to call before release', () async {
      await service.setNextAvailableCounter(40);
      final reservation = await service.reserveNextVectorClock();
      await reservation.commit();
      await reservation.commit(); // no-op
    });

    test(
      'release after commit is a no-op — a late release path does not '
      'double-broadcast a burn for a counter that actually carried a write',
      () async {
        await service.setNextAvailableCounter(50);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        final reservation = await service.reserveNextVectorClock();
        await reservation.commit();
        await reservation.release(); // no-op — already finalized by commit

        expect(burnt, isEmpty);
        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 51);

        service.setBurnHandler(null);
      },
    );

    test(
      'concurrent reservations serialize — no two concurrent callers ever '
      'observe the same counter between reserve and persist',
      () async {
        await service.setNextAvailableCounter(1000);

        final futures = List.generate(
          10,
          (_) => service.reserveNextVectorClock(),
        );
        final reservations = await Future.wait(futures);
        final host = await service.getHost();

        final counters = reservations.map((r) => r.vc.vclock[host]!).toList()
          ..sort();
        expect(counters, List.generate(10, (i) => 1000 + i));
        expect(counters.toSet().length, 10); // no duplicates

        for (final r in reservations) {
          await r.commit();
        }
      },
    );
  });

  group('VectorClockService reservation intent', () {
    late SyncDatabase syncDb;
    late String host;
    const payload = (id: 'entry-1', type: SyncSequencePayloadType.agentEntity);

    setUp(() async {
      syncDb = SyncDatabase(inMemoryDatabase: true);
      getIt.registerSingleton<SyncDatabase>(syncDb);
      addTearDown(syncDb.close);
      await service.setNextAvailableCounter(50);
      host = (await service.getHost())!;
    });

    test(
      'a named reservation records its payload on the reserved row and stays '
      'pending until the counter is settled',
      () async {
        await service.getNextVectorClock(payload: payload);

        final row = await syncDb.getEntryByHostAndCounter(host, 50);
        expect(row!.status, SyncSequenceStatus.reserved.index);
        expect(row.entryId, 'entry-1');
        expect(row.payloadType, SyncSequencePayloadType.agentEntity.index);
        expect(service.isPending(hostId: host, counter: 50), isTrue);
        expect(service.pendingPayload(hostId: host, counter: 50), payload);

        service.settle(hostId: host, counter: 50);

        expect(service.isPending(hostId: host, counter: 50), isFalse);
        expect(service.pendingPayload(hostId: host, counter: 50), isNull);
      },
    );

    test(
      'an unnamed reservation is pending too, without a payload, and its '
      'row names none',
      () async {
        await service.getNextVectorClock();

        expect(service.isPending(hostId: host, counter: 50), isTrue);
        expect(service.pendingPayload(hostId: host, counter: 50), isNull);
        expect(
          (await syncDb.getEntryByHostAndCounter(host, 50))!.entryId,
          null,
        );
      },
    );

    test(
      'release records the payload on the burnPending row before the '
      'counter stops being pending — the handler sees a row it can settle',
      () async {
        SyncSequenceLogItem? rowSeenByHandler;
        bool? pendingSeenByHandler;
        service.setBurnHandler((hostId, counter) async {
          rowSeenByHandler = await syncDb.getEntryByHostAndCounter(
            hostId,
            counter,
          );
          pendingSeenByHandler = service.isPending(
            hostId: hostId,
            counter: counter,
          );
        });
        addTearDown(() => service.setBurnHandler(null));

        final reservation = await service.reserveNextVectorClock(
          payload: payload,
        );
        await reservation.release();

        expect(rowSeenByHandler!.status, SyncSequenceStatus.burnPending.index);
        expect(rowSeenByHandler!.entryId, 'entry-1');
        expect(pendingSeenByHandler, isFalse);
      },
    );

    test(
      'release of a reservation whose row insert failed still records the '
      'payload from memory on the burnPending row',
      () async {
        final reservation = await service.reserveNextVectorClock(
          payload: payload,
        );
        // The swallowed reserved-row failure: no row exists at release time.
        await syncDb.customStatement(
          'DELETE FROM sync_sequence_log WHERE counter = 50',
        );

        await reservation.release();

        final row = await syncDb.getEntryByHostAndCounter(host, 50);
        expect(row!.status, SyncSequenceStatus.burnPending.index);
        expect(row.entryId, 'entry-1');
        expect(row.payloadType, SyncSequencePayloadType.agentEntity.index);
      },
    );

    test(
      'burnUnboundVectorClock releases with the payload the pending '
      'reservation named',
      () async {
        final vc = await service.getNextVectorClock(payload: payload);

        await service.burnUnboundVectorClock(vc, reason: 'write rejected');

        final row = await syncDb.getEntryByHostAndCounter(host, 50);
        expect(row!.status, SyncSequenceStatus.burnPending.index);
        expect(row.entryId, 'entry-1');
        expect(service.isPending(hostId: host, counter: 50), isFalse);
      },
    );
  });

  group('VectorClockService settings-database fallback', () {
    const payload = (id: 'entry-1', type: SyncSequencePayloadType.entryLink);
    late MockSyncDatabase failingSyncDb;
    late String host;

    setUp(() async {
      failingSyncDb = MockSyncDatabase();
      getIt
        ..registerSingleton<SyncDatabase>(failingSyncDb)
        ..registerSingleton<DomainLogger>(MockDomainLogger());
      _stubDomainLoggerError(getIt<DomainLogger>() as MockDomainLogger);
      when(
        () => failingSyncDb.recordReservedSequenceCounter(
          hostId: any(named: 'hostId'),
          counter: any(named: 'counter'),
          entryId: any(named: 'entryId'),
          payloadType: any(named: 'payloadType'),
        ),
      ).thenThrow(StateError('sync database locked'));
      await service.setNextAvailableCounter(70);
      host = (await service.getHost())!;
    });

    Future<void> swapInSyncDb(SyncDatabase db) async {
      await getIt.unregister<SyncDatabase>();
      getIt.registerSingleton<SyncDatabase>(db);
    }

    test(
      'a reservation the sequence log refuses is recorded, with its payload, '
      'in the settings database and still handed out',
      () async {
        final vc = await service.getNextVectorClock(payload: payload);

        expect(vc.vclock[host], 70);
        expect(service.isPending(hostId: host, counter: 70), isTrue);
        expect(
          await service.unrecordedReservation(hostId: host, counter: 70),
          (payload: payload),
        );
        // It survives a restart: a fresh service reads the same record.
        final restarted = buildVectorClockService();
        await restarted.initialized;
        expect(
          await restarted.unrecordedReservation(hostId: host, counter: 70),
          (payload: payload),
        );
        expect(
          await service.unrecordedReservation(hostId: host, counter: 71),
          isNull,
        );
      },
    );

    test(
      'when the settings database refuses the fallback too, reserving throws '
      'and leaves nothing pending — no write may use the counter',
      () async {
        // A service on a settings database that holds this host at counter
        // 70 but refuses the fallback record.
        final settings = MockSettingsDb();
        when(() => settings.itemsByKeys(any())).thenAnswer(
          (_) async => {hostKey: host, nextAvailableCounterKey: '70'},
        );
        when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
        when(
          () => settings.saveSettingsItem(nextAvailableCounterKey, any()),
        ).thenAnswer((_) async => 1);
        when(
          () => settings.saveSettingsItem(unrecordedReservationsKey, any()),
        ).thenThrow(StateError('settings database locked'));
        final logger = getIt<DomainLogger>();
        final refusing = VectorClockService(
          settingsDb: settings,
          syncDatabase: () => failingSyncDb,
          domainLogger: () => logger,
        );
        await refusing.initialized;

        await expectLater(
          refusing.getNextVectorClock(payload: payload),
          throwsStateError,
        );

        expect(refusing.isPending(hostId: host, counter: 70), isFalse);
        // The counter itself stays burnt: it is never handed out again.
        expect(await refusing.getNextAvailableCounter(), 71);
      },
    );

    test(
      'startup moves settings-database reservations into the sequence log '
      'and forgets them',
      () async {
        await service.getNextVectorClock(payload: payload);
        await service.getNextVectorClock();
        final syncDb = SyncDatabase(inMemoryDatabase: true);
        addTearDown(syncDb.close);
        await swapInSyncDb(syncDb);

        expect(await service.migrateUnrecordedReservations(), 2);

        final named = await syncDb.getEntryByHostAndCounter(host, 70);
        expect(named!.status, SyncSequenceStatus.reserved.index);
        expect(named.entryId, 'entry-1');
        expect(named.payloadType, SyncSequencePayloadType.entryLink.index);
        final unnamed = await syncDb.getEntryByHostAndCounter(host, 71);
        expect(unnamed!.status, SyncSequenceStatus.reserved.index);
        expect(unnamed.entryId, isNull);
        expect(
          await service.unrecordedReservation(hostId: host, counter: 70),
          isNull,
        );
        expect(await settingsDb.itemByKey(unrecordedReservationsKey), isNull);
        // Nothing left to move.
        expect(await service.migrateUnrecordedReservations(), 0);
      },
    );

    test(
      'an unreadable record is skipped and logged instead of blocking the '
      'readable ones',
      () async {
        await settingsDb.saveSettingsItem(
          unrecordedReservationsKey,
          jsonEncode([
            {
              'hostId': host,
              'counter': 60,
              'payloadId': 'entry-0',
              'payloadType': 'fromTheFuture',
            },
            {'hostId': host, 'counter': 'not a number'},
            {
              'hostId': host,
              'counter': 61,
              'payloadId': 'entry-1',
              'payloadType': 'entryLink',
            },
          ]),
        );

        expect(
          await service.unrecordedReservation(hostId: host, counter: 61),
          (payload: payload),
        );
        expect(
          await service.unrecordedReservation(hostId: host, counter: 60),
          isNull,
        );
        // Two lookups, each skipping the same two unreadable records.
        verify(
          () => (getIt<DomainLogger>() as MockDomainLogger).error(
            LogDomain.sync,
            any<Object>(),
            message: 'unreadable unrecorded-reservation record skipped',
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'vc.reserve.fallback',
          ),
        ).called(4);

        // Corrupt JSON as a whole reads as no records rather than throwing.
        await settingsDb.saveSettingsItem(unrecordedReservationsKey, '{oops');
        expect(
          await service.unrecordedReservation(hostId: host, counter: 61),
          isNull,
        );
      },
    );

    test(
      'a row written since the fallback wins over it, and records the '
      'sequence log still refuses are kept for the next startup',
      () async {
        await service.getNextVectorClock(payload: payload);

        // Still locked at startup: the record is kept.
        expect(await service.migrateUnrecordedReservations(), 0);
        expect(
          await service.unrecordedReservation(hostId: host, counter: 70),
          (payload: payload),
        );

        final syncDb = SyncDatabase(inMemoryDatabase: true);
        addTearDown(syncDb.close);
        await syncDb.recordSequenceEntry(
          SyncSequenceLogCompanion(
            hostId: Value(host),
            counter: const Value(70),
            entryId: const Value('entry-1'),
            status: Value(SyncSequenceStatus.received.index),
            createdAt: Value(DateTime(2026, 9, 23)),
            updatedAt: Value(DateTime(2026, 9, 23)),
          ),
        );
        await swapInSyncDb(syncDb);

        expect(await service.migrateUnrecordedReservations(), 1);
        final row = await syncDb.getEntryByHostAndCounter(host, 70);
        expect(row!.status, SyncSequenceStatus.received.index);
      },
    );
  });

  group('VectorClockService withVcScope', () {
    test('commits every nested reservation on success', () async {
      await service.setNextAvailableCounter(100);
      final host = await service.getHost();

      final result = await service.withVcScope<List<int>>(() async {
        final a = await service.getNextVectorClock();
        final b = await service.getNextVectorClock();
        return [a.vclock[host]!, b.vclock[host]!];
      });

      expect(result, [100, 101]);
      final reloaded = buildVectorClockService();
      await reloaded.initialized;
      expect(await reloaded.getNextAvailableCounter(), 102);
    });

    test(
      'throw inside scope broadcasts a burn for every reserved counter '
      '— peers can mark them unresolvable on arrival instead of hitting '
      'the reactive backfill-request round-trip',
      () async {
        await service.setNextAvailableCounter(200);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        await expectLater(
          service.withVcScope<void>(() async {
            await service.getNextVectorClock();
            await service.getNextVectorClock();
            throw StateError('write rejected');
          }),
          throwsA(isA<StateError>()),
        );

        // Both counters burnt — broadcast in reverse (latest first) so
        // the handler's ordering matches the release order.
        expect(burnt, [201, 200]);

        // Persisted watermark stays at 202 (counters already on disk).
        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 202);

        service.setBurnHandler(null);
      },
    );

    test(
      'commitWhen=false broadcasts a burn for every reserved counter — '
      'this is the applied=false path from persistence_logic.updateDbEntity '
      'when a VC comparison rejects an update as stale',
      () async {
        await service.setNextAvailableCounter(300);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        final applied = await service.withVcScope<bool>(
          () async {
            await service.getNextVectorClock();
            await service.getNextVectorClock();
            return false;
          },
          commitWhen: (applied) => applied,
        );

        expect(applied, isFalse);
        expect(burnt, [301, 300]);

        // Persisted watermark stays at 302 — nothing we can rewind.
        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 302);

        service.setBurnHandler(null);
      },
    );

    test('nested scopes delegate to the outermost scope', () async {
      await service.setNextAvailableCounter(400);
      final host = await service.getHost();

      // Outer scope commits on success; inner scope's own commitWhen=false
      // does not fire because the outermost scope owns finalization.
      final result = await service.withVcScope<int>(() async {
        final outer = await service.getNextVectorClock();
        final innerCounter = await service.withVcScope<int>(
          () async {
            final inner = await service.getNextVectorClock();
            return inner.vclock[host]!;
          },
          commitWhen: (_) => false,
        );
        return outer.vclock[host]! + innerCounter;
      });

      expect(result, 400 + 401);
      final reloaded = buildVectorClockService();
      await reloaded.initialized;
      expect(await reloaded.getNextAvailableCounter(), 402);
    });

    test(
      'getNextVectorClock outside a scope auto-commits — legacy callers '
      'that do not opt into a scope still get the eager persist semantics',
      () async {
        await service.setNextAvailableCounter(500);
        await service.getNextVectorClock();

        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 501);
      },
    );

    test(
      'burnUnboundVectorClock turns an outside-scope reservation into a burn',
      () async {
        final syncDb = MockSyncDatabase();
        final domainLogger = MockDomainLogger();
        _stubDomainLoggerError(domainLogger);
        getIt
          ..registerSingleton<SyncDatabase>(syncDb)
          ..registerSingleton<DomainLogger>(domainLogger);
        when(
          () => syncDb.recordReservedSequenceCounter(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenAnswer((_) async => 1);
        when(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenAnswer((_) async {});

        await service.setNextAvailableCounter(900);
        final host = (await service.getHost())!;
        final burnt = <({String hostId, int counter})>[];
        service.setBurnHandler((hostId, counter) async {
          burnt.add((hostId: hostId, counter: counter));
        });

        final vc = await service.getNextVectorClock();
        await service.burnUnboundVectorClock(vc, reason: 'write rejected');

        verify(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: host,
            counter: 900,
          ),
        ).called(1);
        expect(burnt, [(hostId: host, counter: 900)]);
        verify(
          () => domainLogger.error(
            LogDomain.sync,
            any<Object>(that: contains('unbound vector clock')),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'vc.burn.unbound',
          ),
        ).called(1);

        service.setBurnHandler(null);
      },
    );

    test(
      'burnUnboundVectorClock is a no-op for null and empty clocks',
      () async {
        await service.setNextAvailableCounter(950);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        await service.burnUnboundVectorClock(null, reason: 'null clock');
        await service.burnUnboundVectorClock(
          const VectorClock({}),
          reason: 'empty clock',
        );

        expect(burnt, isEmpty);
        service.setBurnHandler(null);
      },
    );

    test(
      'burnUnboundVectorClock picks the reservation host from the LAST clock '
      'entry, not the first — service-generated clocks spread previous peer '
      'entries before the local host, and burning the first entry would '
      'target a peer counter that this host never reserved',
      () async {
        final syncDb = MockSyncDatabase();
        getIt.registerSingleton<SyncDatabase>(syncDb);
        when(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenAnswer((_) async {});

        final burnt = <({String hostId, int counter})>[];
        service.setBurnHandler((hostId, counter) async {
          burnt.add((hostId: hostId, counter: counter));
        });

        // Mimics reserveNextVectorClock's output: previous peers spread first,
        // local host last.
        const localHost = 'local-host';
        const localCounter = 42;
        await service.burnUnboundVectorClock(
          const VectorClock({
            'peer-a': 7,
            'peer-b': 11,
            localHost: localCounter,
          }),
          reason: 'write rejected with multi-host clock',
        );

        verify(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: localHost,
            counter: localCounter,
          ),
        ).called(1);
        expect(burnt, [(hostId: localHost, counter: localCounter)]);

        service.setBurnHandler(null);
      },
    );

    test(
      'burnUnboundVectorClock uses the host captured in the vector clock so a '
      'setNewHost between reservation and the rejected write does not strand '
      'the original counter as plain reserved',
      () async {
        final syncDb = MockSyncDatabase();
        getIt.registerSingleton<SyncDatabase>(syncDb);
        when(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: any(named: 'hostId'),
            counter: any(named: 'counter'),
          ),
        ).thenAnswer((_) async {});

        const originalHost = 'original-host';
        const reservedCounter = 920;
        final burnt = <({String hostId, int counter})>[];
        service.setBurnHandler((hostId, counter) async {
          burnt.add((hostId: hostId, counter: counter));
        });

        // Simulate the service's host having moved on (e.g. via setNewHost)
        // between reservation and the burn call. Despite that, the burn must
        // be attributed to the host captured in the vector clock itself.
        await service.setNewHost();

        await service.burnUnboundVectorClock(
          const VectorClock({originalHost: reservedCounter}),
          reason: 'write rejected after host swap',
        );

        verify(
          () => syncDb.markReservedSequenceCounterBurnPending(
            hostId: originalHost,
            counter: reservedCounter,
          ),
        ).called(1);
        expect(burnt, [(hostId: originalHost, counter: reservedCounter)]);

        service.setBurnHandler(null);
      },
    );

    test(
      'commit-on-write invariant: a scoped action that swallows a '
      'post-DB-write exception still commits — the counter is already '
      'on disk and the write carried it, so no burn broadcast',
      () async {
        await service.setNextAvailableCounter(600);
        final burnt = <int>[];
        service.setBurnHandler((_, counter) async {
          burnt.add(counter);
        });

        final applied = await service.withVcScope<bool>(
          () async {
            await service.getNextVectorClock(); // reserve 600
            const dbWriteSucceeded = true;
            try {
              throw StateError('transient outbox failure');
            } catch (_) {
              // Swallow — simulates the pattern in persistence_logic where
              // the DB write already committed the counter to disk.
            }
            return dbWriteSucceeded;
          },
          commitWhen: (applied) => applied,
        );

        expect(applied, isTrue);
        expect(burnt, isEmpty);

        final reloaded = buildVectorClockService();
        await reloaded.initialized;
        expect(await reloaded.getNextAvailableCounter(), 601);

        service.setBurnHandler(null);
      },
    );

    test(
      'burn handler receives the host captured at reserve time, not the '
      "service's current host at release time — setNewHost between "
      'reserve and release must not re-attribute the burn to the new host',
      () async {
        await service.setNextAvailableCounter(800);
        final burnt = <({String hostId, int counter})>[];
        service.setBurnHandler((hostId, counter) async {
          burnt.add((hostId: hostId, counter: counter));
        });

        final originalHost = await service.getHost();
        final reservation = await service.reserveNextVectorClock();

        // Swap to a brand-new host identity BEFORE releasing — simulates
        // a user re-linking to a different Matrix account.
        final newHost = await service.setNewHost();
        expect(newHost, isNot(originalHost));

        await reservation.release();

        expect(burnt, hasLength(1));
        expect(burnt.single.hostId, originalHost);
        expect(burnt.single.counter, 800);

        service.setBurnHandler(null);
      },
    );

    test(
      'burn handler exception does not propagate into the scope finalizer '
      '— the counter is already burnt; a handler throw must not cascade',
      () async {
        final domainLogger = MockDomainLogger();
        getIt.registerSingleton<DomainLogger>(domainLogger);
        _stubDomainLoggerError(domainLogger);
        await service.setNextAvailableCounter(700);
        service.setBurnHandler((_, _) async {
          throw StateError('handler boom');
        });

        // Should not rethrow the handler's StateError.
        final applied = await service.withVcScope<bool>(
          () async {
            await service.getNextVectorClock();
            return false;
          },
          commitWhen: (applied) => applied,
        );
        expect(applied, isFalse);
        verify(
          () => domainLogger.error(
            LogDomain.sync,
            any<Object>(),
            message: any<String>(
              named: 'message',
              that: contains('VC burn broadcast handler threw'),
            ),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'vc.burn.handler',
          ),
        ).called(1);

        service.setBurnHandler(null);
      },
    );
  });
}

void _stubDomainLoggerError(MockDomainLogger domainLogger) {
  when(
    () => domainLogger.error(
      any<LogDomain>(),
      any<Object>(),
      message: any<String>(named: 'message'),
      stackTrace: any<StackTrace>(named: 'stackTrace'),
      subDomain: any<String>(named: 'subDomain'),
    ),
  ).thenReturn(null);
}
