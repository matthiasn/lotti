import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/instrumentation/sync_cost_meter.dart';
import 'package:lotti/features/sync/queue/bridge_coordinator.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/matrix.dart';
import 'package:matrix/src/utils/cached_stream_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

SyncUpdate _limitedSyncFor(String roomId, {String prevBatch = 'pb-1'}) {
  return SyncUpdate(
    nextBatch: 'next-1',
    rooms: RoomsUpdate(
      join: {
        roomId: JoinedRoomUpdate(
          timeline: TimelineUpdate(
            limited: true,
            prevBatch: prevBatch,
            events: const <MatrixEvent>[],
          ),
        ),
      },
    ),
  );
}

SyncUpdate _nonLimitedSyncFor(String roomId) {
  return SyncUpdate(
    nextBatch: 'next-2',
    rooms: RoomsUpdate(
      join: {
        roomId: JoinedRoomUpdate(
          timeline: TimelineUpdate(
            events: const <MatrixEvent>[],
          ),
        ),
      },
    ),
  );
}

SyncUpdate _roomKeySyncFor(String roomId) {
  return SyncUpdate(
    nextBatch: 'next-key',
    toDevice: [
      BasicEventWithSender(
        type: EventTypes.RoomKey,
        content: <String, Object?>{'room_id': roomId},
        senderId: const UserId('@alice:example.org'),
      ),
    ],
  );
}

/// Minimal bootstrap runner that records invocations. Each call is
/// an awaitable completer so tests can gate a run mid-flight.
class _RecordingRunner {
  new({this._defaultCompleted = true});

  final bool _defaultCompleted;
  final List<_RunnerCall> calls = <_RunnerCall>[];
  Future<bool> Function(Room room, BridgeMarker marker)? override;

  BootstrapRunner get runner =>
      ({
        required Room room,
        required BridgeMarker marker,
      }) async {
        final call = _RunnerCall(room: room, marker: marker);
        calls.add(call);
        final o = override;
        if (o != null) return o(room, marker);
        return _defaultCompleted;
      };
}

class _RunnerCall {
  new({required this.room, required this.marker});

  final Room room;
  final BridgeMarker marker;

  int? get untilTimestamp => marker.lastAppliedTs;
  String? get anchorEventId => marker.lastAppliedEventId;
}

enum _GeneratedBridgeRoomResolution { noRoom, currentRoom, changedRoom }

enum _GeneratedBridgeMarkerTsKind { absent, zero, present }

enum _GeneratedBridgeAnchorKind { absent, present }

enum _GeneratedBridgeTriggerKind {
  bridgeNow,
  limitedCurrentRoom,
  limitedOtherRoom,
  nonLimitedCurrentRoom,
}

extension on _GeneratedBridgeTriggerKind {
  bool get shouldStartBridge =>
      this == _GeneratedBridgeTriggerKind.bridgeNow ||
      this == _GeneratedBridgeTriggerKind.limitedCurrentRoom;
}

class _GeneratedBridgeScenario {
  const new({
    required this.roomResolution,
    required this.markerTsKind,
    required this.anchorKind,
    required this.triggers,
    required this.slot,
  });

  final _GeneratedBridgeRoomResolution roomResolution;
  final _GeneratedBridgeMarkerTsKind markerTsKind;
  final _GeneratedBridgeAnchorKind anchorKind;
  final List<_GeneratedBridgeTriggerKind> triggers;
  final int slot;

  String get expectedRoomId => '!generated-bridge-$slot:example.org';
  String get actualRoomId =>
      roomResolution == _GeneratedBridgeRoomResolution.changedRoom
      ? '!generated-bridge-other-$slot:example.org'
      : expectedRoomId;

  int? get markerTs {
    switch (markerTsKind) {
      case _GeneratedBridgeMarkerTsKind.absent:
        return null;
      case _GeneratedBridgeMarkerTsKind.zero:
        return 0;
      case _GeneratedBridgeMarkerTsKind.present:
        return 1000 + slot;
    }
  }

  String? get anchorEventId {
    switch (anchorKind) {
      case _GeneratedBridgeAnchorKind.absent:
        return null;
      case _GeneratedBridgeAnchorKind.present:
        return '\$generated-anchor-$slot';
    }
  }

  int get expectedRunnerCalls {
    if (roomResolution != _GeneratedBridgeRoomResolution.currentRoom) return 0;
    return triggers.where((trigger) => trigger.shouldStartBridge).length;
  }

  @override
  String toString() {
    return '_GeneratedBridgeScenario('
        'roomResolution: $roomResolution, '
        'markerTsKind: $markerTsKind, '
        'anchorKind: $anchorKind, '
        'triggers: $triggers, '
        'slot: $slot'
        ')';
  }
}

extension _AnyGeneratedBridgeScenario on glados.Any {
  glados.Generator<_GeneratedBridgeRoomResolution> get bridgeRoomResolution =>
      glados.AnyUtils(
        this,
      ).choose(_GeneratedBridgeRoomResolution.values);

  glados.Generator<_GeneratedBridgeMarkerTsKind> get bridgeMarkerTsKind =>
      glados.AnyUtils(this).choose(_GeneratedBridgeMarkerTsKind.values);

  glados.Generator<_GeneratedBridgeAnchorKind> get bridgeAnchorKind =>
      glados.AnyUtils(this).choose(_GeneratedBridgeAnchorKind.values);

  glados.Generator<_GeneratedBridgeTriggerKind> get bridgeTriggerKind =>
      glados.AnyUtils(this).choose(_GeneratedBridgeTriggerKind.values);

  glados.Generator<_GeneratedBridgeScenario> get bridgeScenario =>
      glados.CombinableAny(this).combine5(
        bridgeRoomResolution,
        bridgeMarkerTsKind,
        bridgeAnchorKind,
        glados.ListAnys(
          this,
        ).listWithLengthInRange(1, 12, bridgeTriggerKind),
        glados.IntAnys(this).intInRange(0, 6),
        (
          _GeneratedBridgeRoomResolution roomResolution,
          _GeneratedBridgeMarkerTsKind markerTsKind,
          _GeneratedBridgeAnchorKind anchorKind,
          List<_GeneratedBridgeTriggerKind> triggers,
          int slot,
        ) => _GeneratedBridgeScenario(
          roomResolution: roomResolution,
          markerTsKind: markerTsKind,
          anchorKind: anchorKind,
          triggers: triggers,
          slot: slot,
        ),
      );
}

void main() {
  group('BridgeMarker.anchorIsSafe', () {
    // A forward walk emits only events strictly after its anchor. If the
    // durable floor sits at or behind the applied timestamp, that walk would
    // step over known-missing work — which is how held ciphertext used to be
    // lost for good once its in-memory ciphertext was discarded.
    test('no floor means the anchor is trusted', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$a',
        ).anchorIsSafe,
        isTrue,
      );
    });

    test('a floor ahead of the marker leaves the anchor usable', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$a',
          resumeFloorTs: 7000,
        ).anchorIsSafe,
        isTrue,
        reason:
            'the outstanding event is newer than the anchor, so a '
            'forward walk still reaches it',
      );
    });

    test('a floor behind the marker rules the anchor out', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$a',
          resumeFloorTs: 3000,
        ).anchorIsSafe,
        isFalse,
        reason: 'anchoring here would skip the outstanding event entirely',
      );
    });

    test('a floor equal to the marker also rules it out', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$a',
          resumeFloorTs: 5000,
        ).anchorIsSafe,
        isFalse,
        reason: 'strictly-after would exclude an event at the anchor itself',
      );
    });

    test('a floor with no applied timestamp rules an anchor out', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: null,
          lastAppliedEventId: r'$a',
          resumeFloorTs: 5000,
        ).anchorIsSafe,
        isFalse,
        reason:
            'without the anchor timestamp the bridge cannot prove that '
            'strictly-forward pagination reaches the durable floor',
      );
    });
  });

  group('BridgeMarker claims and backward bounds', () {
    test('a claim one above the applied marker keeps the anchor safe', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$a',
          resumeFloorTs: 5001,
        ).anchorIsSafe,
        isTrue,
      );
    });

    test('the backward walk goes down to the lower of floor and marker', () {
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: null,
          resumeFloorTs: 5001,
        ).backwardWalkBound,
        5000,
        reason:
            'a claim above the marker must not narrow the walk past the '
            "applied millisecond's bucket",
      );
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$a',
          resumeFloorTs: 3000,
        ).backwardWalkBound,
        2999,
      );
      expect(
        const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: null,
        ).backwardWalkBound,
        5000,
      );
      expect(
        const BridgeMarker(
          lastAppliedTs: null,
          lastAppliedEventId: null,
          resumeFloorTs: 3000,
        ).backwardWalkBound,
        2999,
      );
      expect(
        const BridgeMarker(
          lastAppliedTs: null,
          lastAppliedEventId: null,
          resumeFloorTs: 0,
        ).backwardWalkBound,
        0,
        reason: 'a floor at zero already covers the whole history',
      );
      expect(
        const BridgeMarker(
          lastAppliedTs: null,
          lastAppliedEventId: null,
        ).backwardWalkBound,
        isNull,
      );
    });

    test(
      "a claim whose marker has moved on still covers the claimed marker's "
      'millisecond',
      () {
        // The claim was taken while the marker sat at 5000, as a floor of
        // 5001. The anchor's millisecond can still hold an event after the
        // anchor that never arrived; once a newer event applies at 6000 the
        // applied timestamp no longer covers it, so only the floor does.
        expect(
          const BridgeMarker(
            lastAppliedTs: 6000,
            lastAppliedEventId: r'$newer',
            resumeFloorTs: 5001,
          ).backwardWalkBound,
          5000,
          reason:
              'a walk that stops at 5001 steps over the rest of 5000, '
              'the millisecond the claim was taken in',
        );
      },
    );
  });

  late SyncDatabase db;
  late MockDomainLogger logging;
  late InboundQueue queue;
  late MockMatrixClient client;
  late CachedStreamController<SyncUpdate> syncCtl;
  const roomId = '!roomA:example.org';

  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
  });

  setUp(() {
    db = SyncDatabase(inMemoryDatabase: true);
    logging = MockDomainLogger();
    queue = InboundQueue(
      trust: AdmittingSyncEventTrust(),
      db: db,
      logging: logging,
    );
    client = MockMatrixClient();
    syncCtl = CachedStreamController<SyncUpdate>();
    when(() => client.onSync).thenReturn(syncCtl);
  });

  tearDown(() async {
    await syncCtl.close();
    await queue.dispose();
    await db.close();
  });

  BridgeCoordinator buildCoordinator({
    int? markerTs = 1000,
    String? anchorEventId,
    int? resumeFloorTs,
    Future<BridgeMarker> Function()? readMarker,
    Future<Room?> Function()? resolveRoom,
    _RecordingRunner? runner,
    Duration incompleteRetryDelay = const Duration(seconds: 10),
    int maxIncompleteRetries = 3,
    Duration maxIncompleteRetryDelay = const Duration(minutes: 5),
    CatchUpRangeClaim? claimGap,
  }) {
    final recording = runner ?? _RecordingRunner();
    return BridgeCoordinator(
      claimGap: claimGap,
      client: client,
      currentRoomId: () => roomId,
      resolveRoom: resolveRoom ?? () async => null,
      readMarker:
          readMarker ??
          () async => BridgeMarker(
            lastAppliedTs: markerTs,
            lastAppliedEventId: anchorEventId,
            resumeFloorTs: resumeFloorTs,
          ),
      bootstrapRunner: recording.runner,
      logging: logging,
      incompleteRetryDelay: incompleteRetryDelay,
      maxIncompleteRetries: maxIncompleteRetries,
      maxIncompleteRetryDelay: maxIncompleteRetryDelay,
    );
  }

  test(
    'a limited sync claims the gap before its pass, and a limited sync '
    'during an in-flight pass claims it at once rather than when the '
    'rerun starts (ClaimOnGap in InboundQueue.tla: the rerun re-read a '
    'marker the post-gap slice had already moved past the gap)',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final claims = <String>[];
      final runner = _RecordingRunner();
      final firstPass = Completer<bool>();
      runner.override = (_, _) {
        expect(
          claims,
          hasLength(runner.calls.length),
          reason: 'every pass follows the claim of its own gap',
        );
        return runner.calls.length == 1
            ? firstPass.future
            : Future<bool>.syncValue(true);
      };
      final coordinator = buildCoordinator(
        resolveRoom: () async => room,
        runner: runner,
        claimGap: (id) async => claims.add(id),
      )..start();

      syncCtl.add(_limitedSyncFor(roomId));
      await pumpEventQueue();
      expect(claims, [roomId]);
      expect(runner.calls, hasLength(1));

      syncCtl.add(_limitedSyncFor(roomId, prevBatch: 'pb-2'));
      await pumpEventQueue();
      expect(
        claims,
        [roomId, roomId],
        reason: 'the second gap is claimed while the first pass still runs',
      );
      expect(runner.calls, hasLength(1));

      firstPass.complete(true);
      await pumpEventQueue();
      expect(runner.calls, hasLength(2));
      await coordinator.stop();
    },
  );

  test(
    'stop joins gap claims and marker reads before the queue closes',
    () async {
      final claim = Completer<void>();
      final read = Completer<BridgeMarker>();
      final claimed = Completer<void>();
      final reading = Completer<void>();
      var resolutions = 0;
      final coordinator = buildCoordinator(
        claimGap: (_) {
          claimed.complete();
          return claim.future;
        },
        readMarker: () {
          reading.complete();
          return read.future;
        },
        resolveRoom: () async {
          resolutions++;
          return null;
        },
      )..start();
      syncCtl
        ..add(_limitedSyncFor(roomId))
        ..add(_roomKeySyncFor(roomId));
      await Future.wait([claimed.future, reading.future]);

      var stopped = false;
      final shutdown = coordinator.stop().whenComplete(() => stopped = true);
      await pumpEventQueue();
      expect(stopped, isFalse);
      claim.complete();
      await pumpEventQueue();
      expect(stopped, isFalse);
      read.complete(
        const BridgeMarker(
          lastAppliedTs: 1000,
          lastAppliedEventId: null,
          resumeFloorTs: 500,
        ),
      );
      await shutdown;
      expect(stopped, isTrue);
      expect(resolutions, 0);
    },
  );

  test('a claim that throws is logged and the pass still runs', () async {
    final room = MockRoom();
    when(() => room.id).thenReturn(const RoomId(roomId));
    final runner = _RecordingRunner();
    final coordinator = buildCoordinator(
      resolveRoom: () async => room,
      runner: runner,
      claimGap: (_) async => throw StateError('floor write failed'),
    )..start();

    syncCtl.add(_limitedSyncFor(roomId));
    await pumpEventQueue();

    expect(runner.calls, hasLength(1));
    verify(
      () => logging.error(
        LogDomain.sync,
        any<Object>(that: isA<StateError>()),
        stackTrace: any<StackTrace>(named: 'stackTrace'),
        subDomain: any<String>(named: 'subDomain', that: endsWith('.claimGap')),
      ),
    ).called(1);
    await coordinator.stop();
  });

  test('non-limited syncs are ignored', () async {
    final coordinator = buildCoordinator()..start();
    syncCtl.add(_nonLimitedSyncFor(roomId));
    await pumpEventQueue();
    verifyNever(
      () => logging.log(
        any<LogDomain>(),
        any<String>(that: contains('queue.bridge.skip reason=noRoom')),
        subDomain: any(named: 'subDomain'),
      ),
    );
    await coordinator.stop();
  });

  test(
    'room-key traffic retries a durable unresolved floor after the SDK '
    'has processed the late decryption key',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final runner = _RecordingRunner();
      final coordinator = buildCoordinator(
        markerTs: 5000,
        anchorEventId: r'$after-ciphertext',
        resumeFloorTs: 3000,
        resolveRoom: () async => room,
        runner: runner,
      )..start();

      syncCtl.add(_roomKeySyncFor(roomId));
      await pumpEventQueue();

      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.room, same(room));
      expect(runner.calls.single.marker.resumeFloorTs, 3000);
      await coordinator.stop();
    },
  );

  test(
    'a failed to-device marker read is contained and a later key retries',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final runner = _RecordingRunner();
      var markerReadFails = true;
      final coordinator = buildCoordinator(
        readMarker: () async {
          if (markerReadFails) {
            throw StateError('marker database unavailable');
          }
          return const BridgeMarker(
            lastAppliedTs: 5000,
            lastAppliedEventId: r'$after-ciphertext',
            resumeFloorTs: 3000,
          );
        },
        resolveRoom: () async => room,
        runner: runner,
      )..start();

      syncCtl.add(_roomKeySyncFor(roomId));
      await pumpEventQueue();

      expect(runner.calls, isEmpty);
      verify(
        () => logging.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(
            named: 'subDomain',
            that: endsWith('.keyTrigger'),
          ),
        ),
      ).called(1);

      markerReadFails = false;
      syncCtl.add(_roomKeySyncFor(roomId));
      await pumpEventQueue();

      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.marker.resumeFloorTs, 3000);
      await coordinator.stop();
    },
  );

  test('to-device traffic is ignored when no resume floor exists', () async {
    final room = MockRoom();
    when(() => room.id).thenReturn(const RoomId(roomId));
    final runner = _RecordingRunner();
    final coordinator = buildCoordinator(
      resolveRoom: () async => room,
      runner: runner,
    )..start();

    syncCtl.add(_roomKeySyncFor(roomId));
    await pumpEventQueue();

    expect(runner.calls, isEmpty);
    await coordinator.stop();
  });

  test(
    'limited=true for the current room triggers bridgeNow; '
    'no-room resolver logs skip so the listener hook is provable',
    () async {
      final coordinator = buildCoordinator()..start();
      syncCtl.add(_limitedSyncFor(roomId));
      await pumpEventQueue();
      verify(
        () => logging.log(
          any<LogDomain>(),
          any<String>(that: contains('queue.bridge.skip reason=noRoom')),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
      await coordinator.stop();
    },
  );

  test(
    'missing timestamp invokes the runner with untilTimestamp=null — '
    'fresh client case walks the full visible history',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final runner = _RecordingRunner();
      final coordinator = buildCoordinator(
        markerTs: null,
        resolveRoom: () async => room,
        runner: runner,
      );
      await coordinator.bridgeNow();
      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.room, same(room));
      expect(runner.calls.single.untilTimestamp, isNull);
      verify(
        () => logging.log(
          any<LogDomain>(),
          any<String>(that: contains('queue.bridge.start mode=fresh')),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    },
  );

  test('each catch-up walk is timed in the sync cost summary', () async {
    final room = MockRoom();
    when(() => room.id).thenReturn(const RoomId(roomId));
    final runner = _RecordingRunner();
    final meterLogger = MockDomainLogger();
    when(() => meterLogger.enabledDomains).thenReturn({LogDomain.sync});
    final meter = SyncCostMeter(logger: meterLogger);
    final coordinator = BridgeCoordinator(
      client: client,
      currentRoomId: () => roomId,
      resolveRoom: () async => room,
      readMarker: () async => const BridgeMarker(
        lastAppliedTs: 5000,
        lastAppliedEventId: r'$anchor-event',
      ),
      bootstrapRunner: runner.runner,
      logging: logging,
      costMeter: meter,
    );

    await coordinator.bridgeNow();

    expect(runner.calls, hasLength(1));
    expect(meter.summary(), matches(RegExp(r'bridge \d+ms/1 ')));
  });

  test(
    'marker with anchor event id forwards both through to the runner — '
    'reconnect path prefers forward-walk anchored on last applied event',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final runner = _RecordingRunner();
      final coordinator = BridgeCoordinator(
        client: client,
        currentRoomId: () => roomId,
        resolveRoom: () async => room,
        readMarker: () async => const BridgeMarker(
          lastAppliedTs: 5000,
          lastAppliedEventId: r'$anchor-event',
        ),
        bootstrapRunner: runner.runner,
        logging: logging,
      );
      await coordinator.bridgeNow();
      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.untilTimestamp, 5000);
      expect(runner.calls.single.anchorEventId, r'$anchor-event');
      verify(
        () => logging.log(
          any<LogDomain>(),
          any<String>(
            that: contains('queue.bridge.start mode=reconnect.forward'),
          ),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    },
  );

  test(
    'marker with ts but no anchor falls back to the backward mode — '
    'cannot forward-walk without an event id to anchor on',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final runner = _RecordingRunner();
      final coordinator = buildCoordinator(
        resolveRoom: () async => room,
        runner: runner,
      );
      await coordinator.bridgeNow();
      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.untilTimestamp, 1000);
      expect(runner.calls.single.anchorEventId, isNull);
      verify(
        () => logging.log(
          any<LogDomain>(),
          any<String>(
            that: contains('queue.bridge.start mode=reconnect.backward'),
          ),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    },
  );

  test(
    'runner throwing is caught, logged, and counted as incomplete so '
    'the retry machinery still kicks in',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final retried = Completer<void>();
      var callCount = 0;
      final runner = _RecordingRunner()
        ..override = (Room r, BridgeMarker m) async {
          callCount++;
          if (callCount >= 2 && !retried.isCompleted) {
            retried.complete();
          }
          throw StateError('bootstrap boom');
        };
      final coordinator = buildCoordinator(
        resolveRoom: () async => room,
        runner: runner,
        incompleteRetryDelay: const Duration(milliseconds: 10),
      );
      await coordinator.bridgeNow();
      verify(
        () => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any(named: 'subDomain', that: contains('bootstrap')),
        ),
      ).called(1);
      await retried.future.timeout(const Duration(seconds: 2));
      expect(runner.calls.length, greaterThanOrEqualTo(2));
      await coordinator.stop();
    },
  );

  test(
    'a bridge pass that throws is logged and the next limited sync still '
    'runs catch-up',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final runner = _RecordingRunner();
      var resolveFails = true;
      final coordinator = buildCoordinator(
        resolveRoom: () async {
          if (resolveFails) throw StateError('room lookup failed');
          return room;
        },
        runner: runner,
      )..start();

      syncCtl.add(_limitedSyncFor(roomId));
      await pumpEventQueue();

      expect(runner.calls, isEmpty);
      verify(
        () => logging.error(
          LogDomain.sync,
          any<Object>(that: isA<StateError>()),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain', that: endsWith('.run')),
        ),
      ).called(1);

      resolveFails = false;
      syncCtl.add(_limitedSyncFor(roomId, prevBatch: 'pb-2'));
      await pumpEventQueue();

      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.room, same(room));
      await coordinator.stop();
    },
  );

  test('other-room limited=true syncs are ignored', () async {
    final coordinator = buildCoordinator()..start();
    syncCtl.add(_limitedSyncFor('!wrongRoom:example.org'));
    await pumpEventQueue();
    verifyNever(
      () => logging.log(
        any<LogDomain>(),
        any<String>(that: contains('queue.bridge.skip')),
        subDomain: any(named: 'subDomain'),
      ),
    );
    await coordinator.stop();
  });

  test(
    'subscription onError forwards to logging.captureException so a '
    'broken sync stream does not crash the coordinator silently',
    () async {
      final coordinator = buildCoordinator()..start();
      syncCtl.addError(StateError('sync pipe broken'), StackTrace.empty);
      await pumpEventQueue();
      verify(
        () => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any(
            named: 'subDomain',
            that: contains('subscription'),
          ),
        ),
      ).called(1);
      await coordinator.stop();
    },
  );

  test(
    'a second trigger that lands while a bridge is in-flight is coalesced '
    'into exactly one rerun and both explicit callers await the full cascade',
    () async {
      final room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
      final firstCallGate = Completer<void>();
      final firstCallStarted = Completer<void>();
      final rerunGate = Completer<void>();
      final rerunStarted = Completer<void>();
      var callCount = 0;
      final runner = _RecordingRunner()
        ..override = (Room r, BridgeMarker m) async {
          callCount++;
          if (callCount == 1) {
            firstCallStarted.complete();
            await firstCallGate.future;
          } else {
            rerunStarted.complete();
            await rerunGate.future;
          }
          return true;
        };
      final coordinator = buildCoordinator(
        resolveRoom: () async => room,
        runner: runner,
      );
      final firstBridge = coordinator.bridgeNow();
      await firstCallStarted.future;
      var coalescedCallCompleted = false;
      final coalescedBridge = coordinator.bridgeNow().then(
        (_) => coalescedCallCompleted = true,
      );
      expect(callCount, 1);

      firstCallGate.complete();
      await rerunStarted.future;
      expect(callCount, 2);
      expect(
        coalescedCallCompleted,
        isFalse,
        reason: 'the coalesced caller must not outrun its scheduled rerun',
      );

      rerunGate.complete();
      await Future.wait([firstBridge, coalescedBridge]);
      expect(coalescedCallCompleted, isTrue);
    },
  );

  test(
    'sync-room change between trigger and resolveRoom causes '
    'queue.bridge.skip reason=roomChanged — no cross-room catch-up',
    () async {
      final otherRoom = MockRoom();
      when(() => otherRoom.id)
          .thenReturn(const RoomId('!otherRoom:example.org'));
      final runner = _RecordingRunner();
      final coordinator = buildCoordinator(
        resolveRoom: () async => otherRoom,
        runner: runner,
      );
      await coordinator.bridgeNow();
      verify(
        () => logging.log(
          any<LogDomain>(),
          any<String>(
            that: contains('queue.bridge.skip reason=roomChanged'),
          ),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
      expect(runner.calls, isEmpty);
    },
  );

  glados.Glados(
    glados.any.bridgeScenario,
    glados.ExploreConfig(numRuns: 120),
  ).test(
    'generated trigger streams only bridge the active room and preserve marker',
    (scenario) async {
      final generatedClient = MockMatrixClient();
      final generatedSyncCtl = CachedStreamController<SyncUpdate>();
      final generatedLogging = MockDomainLogger();
      final generatedRoom = MockRoom();
      final runner = _RecordingRunner();
      when(() => generatedClient.onSync).thenReturn(generatedSyncCtl);
      when(() => generatedRoom.id).thenReturn(RoomId(scenario.actualRoomId));

      final coordinator = BridgeCoordinator(
        client: generatedClient,
        currentRoomId: () => scenario.expectedRoomId,
        resolveRoom: () async {
          if (scenario.roomResolution ==
              _GeneratedBridgeRoomResolution.noRoom) {
            return null;
          }
          return generatedRoom;
        },
        readMarker: () async => BridgeMarker(
          lastAppliedTs: scenario.markerTs,
          lastAppliedEventId: scenario.anchorEventId,
        ),
        bootstrapRunner: runner.runner,
        logging: generatedLogging,
      )..start();

      try {
        for (final trigger in scenario.triggers) {
          switch (trigger) {
            case _GeneratedBridgeTriggerKind.bridgeNow:
              await coordinator.bridgeNow();
            case _GeneratedBridgeTriggerKind.limitedCurrentRoom:
              generatedSyncCtl.add(_limitedSyncFor(scenario.expectedRoomId));
            case _GeneratedBridgeTriggerKind.limitedOtherRoom:
              generatedSyncCtl.add(_limitedSyncFor('!other:example.org'));
            case _GeneratedBridgeTriggerKind.nonLimitedCurrentRoom:
              generatedSyncCtl.add(_nonLimitedSyncFor(scenario.expectedRoomId));
          }
          await pumpEventQueue();
        }

        expect(
          runner.calls,
          hasLength(scenario.expectedRunnerCalls),
          reason: '$scenario',
        );
        for (final call in runner.calls) {
          expect(call.room, same(generatedRoom), reason: '$scenario');
          expect(
            call.untilTimestamp,
            scenario.markerTs,
            reason: '$scenario',
          );
          expect(
            call.anchorEventId,
            scenario.anchorEventId,
            reason: '$scenario',
          );
        }
      } finally {
        await coordinator.stop();
        await generatedSyncCtl.close();
      }
    },
    tags: 'glados',
  );

  group('retry outcomes', () {
    late MockRoom room;

    setUp(() {
      room = MockRoom();
      when(() => room.id).thenReturn(const RoomId(roomId));
    });

    test(
      'completed run clears the retry counter and emits no incomplete log',
      () async {
        final runner = _RecordingRunner();
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
        );
        await coordinator.bridgeNow();
        expect(runner.calls, hasLength(1));
        verifyNever(
          () => logging.log(
            any<LogDomain>(),
            any<String>(
              that: contains('queue.bridge.incomplete'),
            ),
            subDomain: any(named: 'subDomain'),
          ),
        );
      },
    );

    test(
      'incomplete run schedules a bounded retry timer and the retry '
      'eventually fires _bridge again',
      () async {
        var callCount = 0;
        final retryCompleted = Completer<void>();
        final runner = _RecordingRunner()
          ..override = (Room r, BridgeMarker m) async {
            callCount++;
            if (callCount > 1 && !retryCompleted.isCompleted) {
              retryCompleted.complete();
            }
            return callCount > 1; // first call incomplete, then completes.
          };
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
          incompleteRetryDelay: const Duration(milliseconds: 10),
        );
        await coordinator.bridgeNow();
        await retryCompleted.future.timeout(const Duration(seconds: 2));
        expect(callCount, greaterThanOrEqualTo(2));
        verify(
          () => logging.log(
            any<LogDomain>(),
            any<String>(that: contains('queue.bridge.incomplete.retry')),
            subDomain: any(named: 'subDomain'),
          ),
        ).called(greaterThanOrEqualTo(1));
      },
    );

    test(
      'an incomplete walk is retried until one completes: quick retries '
      'first, then twice the wait each time up to the cap, and never a '
      'give-up',
      () {
        fakeAsync((async) {
          const retryDelay = Duration(milliseconds: 50);
          final runner = _RecordingRunner(defaultCompleted: false);
          final coordinator = buildCoordinator(
            resolveRoom: () async => room,
            runner: runner,
            incompleteRetryDelay: retryDelay,
            maxIncompleteRetries: 2,
            maxIncompleteRetryDelay: const Duration(milliseconds: 200),
          );

          void advance(Duration by) => async
            ..elapse(by)
            ..flushMicrotasks();

          unawaited(coordinator.bridgeNow());
          async.flushMicrotasks();
          expect(runner.calls, hasLength(1));

          // Two quick retries at the base delay.
          advance(retryDelay);
          expect(runner.calls, hasLength(2));
          advance(retryDelay);
          expect(runner.calls, hasLength(3));

          // Then 100 ms, 200 ms, and 200 ms again at the cap.
          advance(const Duration(milliseconds: 99));
          expect(runner.calls, hasLength(3));
          advance(const Duration(milliseconds: 1));
          expect(runner.calls, hasLength(4));
          advance(const Duration(milliseconds: 199));
          expect(runner.calls, hasLength(4));
          advance(const Duration(milliseconds: 1));
          expect(runner.calls, hasLength(5));
          advance(const Duration(milliseconds: 200));
          expect(runner.calls, hasLength(6));
          verify(
            () => logging.log(
              any<LogDomain>(),
              any<String>(that: contains('queue.bridge.incomplete.backoff')),
              subDomain: any(named: 'subDomain'),
            ),
          ).called(4);

          // A walk that completes ends the ladder: no further retries.
          runner.override = (_, _) async => true;
          advance(const Duration(milliseconds: 200));
          expect(runner.calls, hasLength(7));
          advance(const Duration(seconds: 10));
          expect(runner.calls, hasLength(7));

          // The counter was reset: a new failure starts at the base delay.
          runner.override = (_, _) async => false;
          unawaited(coordinator.bridgeNow());
          async.flushMicrotasks();
          expect(runner.calls, hasLength(8));
          advance(retryDelay);
          expect(runner.calls, hasLength(9));

          unawaited(coordinator.stop());
          async.flushMicrotasks();
        });
      },
    );

    test(
      'the backfill completion hook waits out the quick retries, then runs '
      'alongside the backed-off ones',
      () {
        fakeAsync((async) {
          const retryDelay = Duration(milliseconds: 50);
          final runner = _RecordingRunner(defaultCompleted: false);
          final coordinator = buildCoordinator(
            resolveRoom: () async => room,
            runner: runner,
            incompleteRetryDelay: retryDelay,
            maxIncompleteRetries: 2,
          );
          var completions = 0;
          coordinator.onBridgeCompleted = () => completions++;

          unawaited(coordinator.bridgeNow());
          async
            ..flushMicrotasks()
            ..elapse(retryDelay)
            ..flushMicrotasks();
          expect(runner.calls, hasLength(2));
          expect(completions, 0);

          async
            ..elapse(retryDelay)
            ..flushMicrotasks();
          expect(runner.calls, hasLength(3));
          expect(completions, 1);

          // The walk keeps retrying, and the hook runs after each pass.
          async
            ..elapse(const Duration(milliseconds: 100))
            ..flushMicrotasks();
          expect(runner.calls, hasLength(4));
          expect(completions, 2);

          unawaited(coordinator.stop());
          async.flushMicrotasks();
        });
      },
    );

    test(
      'stop() cancels a pending incomplete-retry timer so no bridge fires '
      'after shutdown',
      () {
        fakeAsync((async) {
          final runner = _RecordingRunner(defaultCompleted: false);
          final coordinator = buildCoordinator(
            resolveRoom: () async => room,
            runner: runner,
            incompleteRetryDelay: const Duration(milliseconds: 50),
          );
          unawaited(coordinator.bridgeNow());
          async.flushMicrotasks();
          final callsAtStop = runner.calls.length;
          unawaited(coordinator.stop());
          async
            ..flushMicrotasks()
            ..elapse(const Duration(milliseconds: 120))
            ..flushMicrotasks();
          expect(runner.calls.length, callsAtStop);
        });
      },
    );

    test(
      'onBridgeCompleted fires once per terminal walk — the backfill '
      'service uses this to dispatch requests for anything still '
      'missing now that the walk has settled',
      () async {
        final runner = _RecordingRunner();
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
        );
        var completions = 0;
        coordinator.onBridgeCompleted = () => completions++;

        await coordinator.bridgeNow();

        expect(completions, 1);
        await coordinator.stop();
      },
    );

    test(
      'coalesced reruns fire onBridgeCompleted exactly once — the '
      'single-flight cascade is a single logical walk from the '
      "consumer's perspective, not two",
      () async {
        final firstCallGate = Completer<void>();
        var callCount = 0;
        final runner = _RecordingRunner()
          ..override = (Room r, BridgeMarker m) async {
            callCount++;
            if (callCount == 1) await firstCallGate.future;
            return true;
          };
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
        );
        var completions = 0;
        coordinator.onBridgeCompleted = () => completions++;

        // Kick off the first bridge, then pile on a second while the
        // first is still gated — the second should coalesce into a
        // rerun rather than start its own walk.
        final firstBridge = coordinator.bridgeNow();
        await pumpEventQueue();
        final secondBridge = coordinator.bridgeNow();
        expect(callCount, 1);
        expect(completions, 0);

        firstCallGate.complete();
        await Future.wait([firstBridge, secondBridge]);
        expect(callCount, 2);
        expect(completions, 1);
        await coordinator.stop();
      },
    );

    test(
      'onBridgeCompleted does not fire after stop() even if a walk was '
      'racing with shutdown',
      () async {
        final gate = Completer<void>();
        final runner = _RecordingRunner()
          ..override = (Room r, BridgeMarker m) async {
            await gate.future;
            return true;
          };
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
        );
        var completions = 0;
        coordinator.onBridgeCompleted = () => completions++;

        // Start a walk that is gated mid-flight, then request shutdown
        // while the walk is still running. `stop()` awaits the
        // in-flight bridge, so release the gate so the walk can
        // complete — the finally block must observe `_stopped == true`
        // and skip the completion callback.
        final walk = coordinator.bridgeNow();
        await pumpEventQueue();
        final shutdown = coordinator.stop();
        await pumpEventQueue();
        gate.complete();
        await walk;
        await shutdown;

        expect(completions, 0);
      },
    );

    test(
      'isBridgeInFlight is true while a walk is running and clears once '
      'the walk settles — this is the signal the backfill service '
      'reads to skip analysis during a walk',
      () async {
        final gate = Completer<void>();
        final runner = _RecordingRunner()
          ..override = (Room r, BridgeMarker m) async {
            await gate.future;
            return true;
          };
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
        );

        expect(coordinator.isBridgeInFlight, isFalse);

        final walk = coordinator.bridgeNow();
        await pumpEventQueue();
        expect(coordinator.isBridgeInFlight, isTrue);

        gate.complete();
        await walk;
        expect(coordinator.isBridgeInFlight, isFalse);
        await coordinator.stop();
      },
    );

    test(
      'onBridgeCompleted throwing is caught and logged — the finally '
      'block must not let a callback error bubble out and break the '
      'single-flight reset',
      () async {
        final runner = _RecordingRunner();
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
        );
        // ignore: cascade_invocations
        coordinator.onBridgeCompleted = () {
          throw StateError('nudge blew up');
        };

        // bridgeNow must not rethrow the callback failure.
        await coordinator.bridgeNow();

        verify(
          () => logging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: any<String>(
              named: 'subDomain',
              that: endsWith('.onCompleted'),
            ),
          ),
        ).called(1);

        // Next call proceeds normally — the in-flight guard was still
        // cleared by the finally block, the callback failure
        // notwithstanding.
        await coordinator.bridgeNow();
        expect(runner.calls, hasLength(2));
        await coordinator.stop();
      },
    );

    test(
      'onBridgeCompleted is suppressed while an incomplete-retry timer '
      'is queued — the bounded retry is expected to close the gap, so '
      'the callback must not nudge the backfill service into '
      'dispatching ~100-entry requests ahead of the retry',
      () async {
        final runner = _RecordingRunner(defaultCompleted: false);
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
          incompleteRetryDelay: const Duration(milliseconds: 50),
        );
        var completions = 0;
        coordinator.onBridgeCompleted = () => completions++;

        await coordinator.bridgeNow();

        // Walk reported incomplete → a retry timer was armed → the
        // completion callback must NOT have fired.
        expect(completions, 0);

        await coordinator.stop();
      },
    );

    test(
      'onBridgeCompleted fires on the retry that successfully completes '
      'after a prior incomplete walk',
      () async {
        final outcomes = <bool>[false, true];
        var index = 0;
        final completed = Completer<void>();
        final runner = _RecordingRunner()
          ..override = (Room r, BridgeMarker m) async {
            final result = outcomes[index.clamp(0, outcomes.length - 1)];
            index++;
            return result;
          };
        final coordinator = buildCoordinator(
          resolveRoom: () async => room,
          runner: runner,
          incompleteRetryDelay: const Duration(milliseconds: 10),
        );
        var completions = 0;
        coordinator.onBridgeCompleted = () {
          completions++;
          if (!completed.isCompleted) completed.complete();
        };

        await coordinator.bridgeNow();

        await completed.future.timeout(const Duration(seconds: 2));
        expect(index, 2);
        expect(completions, 1);

        await coordinator.stop();
      },
    );
  });
}
