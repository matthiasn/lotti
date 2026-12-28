import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/database/slow_query_logging.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/matrix/consts.dart';
import 'package:lotti/features/sync/matrix/sync_event_trust.dart';
import 'package:lotti/features/sync/queue/bridge_coordinator.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/matrix.dart';
import 'package:mocktail/mocktail.dart';

import '../../../database/slow_query_logging_test_utils.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import 'test_utils.dart';

part 'inbound_event_queue_model_conformance.dart';

/// Local alias for the shared [buildSyncEvent] factory so the many
/// existing call sites keep their concise name.
Event _buildSyncEvent({
  required String eventId,
  required String roomId,
  required int originTsMs,
  String type = EventTypes.Message,
  Map<String, dynamic>? content,
}) => buildSyncEvent(
  eventId: eventId,
  roomId: roomId,
  originTsMs: originTsMs,
  type: type,
  content: content,
);

Event _buildGeneratedBatchEvent(
  _GeneratedBatchEventRow row, {
  required String roomId,
}) {
  switch (row.kind) {
    case _GeneratedBatchEventKind.encrypted:
      return _buildSyncEvent(
        eventId: row.eventId,
        roomId: roomId,
        originTsMs: row.originTsMs,
        type: EventTypes.Encrypted,
        content: <String, dynamic>{
          'algorithm': 'm.megolm.v1.aes-sha2',
          'msgtype': syncMessageType,
        },
      );
    case _GeneratedBatchEventKind.nonPayload:
      return _buildSyncEvent(
        eventId: row.eventId,
        roomId: roomId,
        originTsMs: row.originTsMs,
        type: EventTypes.RoomName,
        content: <String, dynamic>{'name': 'generated room'},
      );
    case _GeneratedBatchEventKind.syncPayload:
      final content = <String, dynamic>{'msgtype': syncMessageType};
      switch (row.pathShape) {
        case _GeneratedJsonPathShape.none:
          break;
        case _GeneratedJsonPathShape.jsonPath:
          content['jsonPath'] = row.rawPath;
        case _GeneratedJsonPathShape.jsonPathSnake:
          content['json_path'] = row.rawPath;
      }
      return _buildSyncEvent(
        eventId: row.eventId,
        roomId: roomId,
        originTsMs: row.originTsMs,
        content: content,
      );
  }
}

enum _GeneratedTerminalAction { commit, skip }

class _GeneratedInboundQueueRow {
  const new({
    required this.timestampBucket,
    required this.processingBucket,
    required this.terminalAction,
  });

  final int timestampBucket;
  final int processingBucket;
  final _GeneratedTerminalAction terminalAction;

  int get originTsMs => 1000 + timestampBucket;

  @override
  String toString() {
    return '_GeneratedInboundQueueRow('
        'timestampBucket: $timestampBucket, '
        'processingBucket: $processingBucket, '
        'terminalAction: $terminalAction'
        ')';
  }
}

class _GeneratedInboundQueueMarkerScenario {
  const new({required this.rows});

  final List<_GeneratedInboundQueueRow> rows;

  String eventIdFor(int index) => '\$generated-marker-$index';

  Map<String, _GeneratedTerminalAction> get actionByEventId => {
    for (var index = 0; index < rows.length; index++)
      eventIdFor(index): rows[index].terminalAction,
  };

  List<int> processingOrder() {
    final indexed =
        <({int index, _GeneratedInboundQueueRow row})>[
          for (var index = 0; index < rows.length; index++)
            (index: index, row: rows[index]),
        ]..sort((a, b) {
          final bucketCompare = a.row.processingBucket.compareTo(
            b.row.processingBucket,
          );
          if (bucketCompare != 0) return bucketCompare;
          return a.index.compareTo(b.index);
        });

    return [for (final item in indexed) item.index];
  }

  @override
  String toString() {
    return '_GeneratedInboundQueueMarkerScenario(rows: $rows)';
  }
}

class _GeneratedResurrectionRow {
  const new({
    required this.pathSlot,
    required this.timestampBucket,
    required this.withLeadingSlash,
  });

  final int pathSlot;
  final int timestampBucket;
  final bool withLeadingSlash;

  int get originTsMs => 2000 + timestampBucket;

  String get canonicalPath => '/generated/path-$pathSlot.json';

  String get rawPath =>
      withLeadingSlash ? canonicalPath : canonicalPath.substring(1);

  @override
  String toString() {
    return '_GeneratedResurrectionRow('
        'pathSlot: $pathSlot, '
        'timestampBucket: $timestampBucket, '
        'withLeadingSlash: $withLeadingSlash'
        ')';
  }
}

class _GeneratedResurrectionScenario {
  const new({
    required this.targetSlot,
    required this.rows,
  });

  final int targetSlot;
  final List<_GeneratedResurrectionRow> rows;

  String get targetPath => '/generated/path-$targetSlot.json';

  String eventIdFor(int index) => '\$generated-resurrect-$index';

  List<String> expectedResurrectedEventIds() {
    final indexed =
        <({int index, _GeneratedResurrectionRow row})>[
          for (var index = 0; index < rows.length; index++)
            (index: index, row: rows[index]),
        ]..sort((a, b) {
          final tsCompare = a.row.originTsMs.compareTo(b.row.originTsMs);
          if (tsCompare != 0) return tsCompare;
          return a.index.compareTo(b.index);
        });

    return [
      for (final item in indexed)
        if (item.row.canonicalPath == targetPath) eventIdFor(item.index),
    ];
  }

  @override
  String toString() {
    return '_GeneratedResurrectionScenario('
        'targetSlot: $targetSlot, '
        'rows: $rows'
        ')';
  }
}

/// Generated scenario for the `resurrectByPaths` chunking invariant.
///
/// A handful of abandoned rows are seeded against distinct paths; the
/// request set selects a subset of them and pads the IN-list with many
/// synthetic non-matching paths so the call crosses the
/// `_resurrectByPathsChunkSize` (900) boundary one or more times. The
/// invariant: chunking is transparent — `resurrectByPaths` resurrects
/// exactly the seeded rows whose path is requested, identical to the
/// union of individual single-path `resurrectByPaths` calls, no matter how many
/// chunks the padding forces.
class _GeneratedChunkingScenario {
  const new({
    required this.seededSlots,
    required this.requestedMask,
    required this.paddingCount,
  });

  /// Distinct path slots that get a real abandoned row in the DB.
  final List<int> seededSlots;

  /// Per-seeded-slot flag: include that slot's path in the request set.
  final List<bool> requestedMask;

  /// Synthetic non-matching paths padded into the request IN-list. Up to
  /// 2 000 so the chunk boundary (900) is crossed up to ~3 times.
  final int paddingCount;

  String eventIdFor(int index) => '\$generated-chunk-$index';

  String seededPath(int index) => '/generated/chunk-${seededSlots[index]}.json';

  /// Slots requested AND seeded — the rows that must flip to enqueued.
  Set<int> get requestedSeededIndices => {
    for (var index = 0; index < seededSlots.length; index++)
      if (requestedMask[index]) index,
  };

  /// Full request set: the requested seeded paths plus synthetic padding.
  /// Deduplicated to mirror the production `paths.toSet()` step.
  List<String> requestPaths() {
    return <String>{
      for (final index in requestedSeededIndices) seededPath(index),
      for (var i = 0; i < paddingCount; i++) '/generated/chunk-pad-$i.json',
    }.toList(growable: false);
  }

  @override
  String toString() {
    return '_GeneratedChunkingScenario('
        'seededSlots: $seededSlots, '
        'requestedMask: $requestedMask, '
        'paddingCount: $paddingCount'
        ')';
  }
}

enum _GeneratedBatchEventKind {
  syncPayload,
  nonPayload,
  encrypted,
}

enum _GeneratedJsonPathShape {
  none,
  jsonPath,
  jsonPathSnake,
}

class _GeneratedBatchEventRow {
  const new({
    required this.eventSlot,
    required this.timestampBucket,
    required this.kind,
    required this.pathShape,
    required this.pathSlot,
    required this.withLeadingSlash,
  });

  final int eventSlot;
  final int timestampBucket;
  final _GeneratedBatchEventKind kind;
  final _GeneratedJsonPathShape pathShape;
  final int pathSlot;
  final bool withLeadingSlash;

  String get eventId =>
      r'$generated-batch-'
      '$eventSlot';

  int get originTsMs => 3000 + timestampBucket;

  String get canonicalPath => '/generated/batch-$pathSlot.json';

  String get rawPath =>
      withLeadingSlash ? canonicalPath : canonicalPath.substring(1);

  String? get expectedStoredPath =>
      pathShape == _GeneratedJsonPathShape.none ? null : canonicalPath;

  @override
  String toString() {
    return '_GeneratedBatchEventRow('
        'eventSlot: $eventSlot, '
        'timestampBucket: $timestampBucket, '
        'kind: $kind, '
        'pathShape: $pathShape, '
        'pathSlot: $pathSlot, '
        'withLeadingSlash: $withLeadingSlash'
        ')';
  }
}

class _GeneratedBatchAccountingScenario {
  const new({required this.rows});

  final List<_GeneratedBatchEventRow> rows;

  _ExpectedBatchAccounting expected() {
    final accepted = <String, _ExpectedAcceptedBatchRow>{};
    var duplicates = 0;
    var filtered = 0;
    var deferred = 0;

    for (final row in rows) {
      switch (row.kind) {
        case _GeneratedBatchEventKind.encrypted:
          deferred++;
        case _GeneratedBatchEventKind.nonPayload:
          filtered++;
        case _GeneratedBatchEventKind.syncPayload:
          if (accepted.containsKey(row.eventId)) {
            duplicates++;
            continue;
          }
          accepted[row.eventId] = _ExpectedAcceptedBatchRow(
            originTsMs: row.originTsMs,
            jsonPath: row.expectedStoredPath,
          );
      }
    }

    return _ExpectedBatchAccounting(
      acceptedByEventId: accepted,
      duplicates: duplicates,
      filtered: filtered,
      deferred: deferred,
    );
  }

  @override
  String toString() => '_GeneratedBatchAccountingScenario(rows: $rows)';
}

class _ExpectedAcceptedBatchRow {
  const new({
    required this.originTsMs,
    required this.jsonPath,
  });

  final int originTsMs;
  final String? jsonPath;
}

class _ExpectedBatchAccounting {
  const new({
    required this.acceptedByEventId,
    required this.duplicates,
    required this.filtered,
    required this.deferred,
  });

  final Map<String, _ExpectedAcceptedBatchRow> acceptedByEventId;
  final int duplicates;
  final int filtered;
  final int deferred;
}

class _ExpectedQueueMarker {
  int lastAppliedTs = 0;
  String? lastAppliedEventId;
  int lastAppliedCommitSeq = 0;

  void process(
    InboundQueueEntry entry,
    Iterable<InboundQueueEntry> activeAfter,
  ) {
    int? oldestActiveTs;
    for (final active in activeAfter) {
      if (oldestActiveTs == null || active.originTs < oldestActiveTs) {
        oldestActiveTs = active.originTs;
      }
    }

    final candidateTs = oldestActiveTs == null
        ? entry.originTs
        : entry.originTs < oldestActiveTs
        ? entry.originTs
        : oldestActiveTs - 1;

    final hasMarker = lastAppliedTs != 0 || lastAppliedEventId != null;
    final shouldAdvance = !hasMarker || candidateTs > lastAppliedTs;

    if (!shouldAdvance) return;

    if (candidateTs == entry.originTs && entry.eventId.startsWith(r'$')) {
      lastAppliedEventId = entry.eventId;
    }
    lastAppliedTs = candidateTs;
    lastAppliedCommitSeq++;
  }
}

extension _AnyInboundQueueScenario on glados.Any {
  glados.Generator<_GeneratedTerminalAction> get terminalAction =>
      glados.AnyUtils(this).choose(_GeneratedTerminalAction.values);

  glados.Generator<_GeneratedInboundQueueRow> get inboundQueueRow =>
      glados.CombinableAny(this).combine3(
        glados.IntAnys(this).intInRange(0, 5),
        glados.IntAnys(this).intInRange(0, 7),
        terminalAction,
        (
          int timestampBucket,
          int processingBucket,
          _GeneratedTerminalAction terminalAction,
        ) => _GeneratedInboundQueueRow(
          timestampBucket: timestampBucket,
          processingBucket: processingBucket,
          terminalAction: terminalAction,
        ),
      );

  glados.Generator<_GeneratedInboundQueueMarkerScenario>
  get inboundQueueMarkerScenario =>
      glados.ListAnys(
            this,
          )
          .listWithLengthInRange(1, 8, inboundQueueRow)
          .map(
            (rows) => _GeneratedInboundQueueMarkerScenario(rows: rows),
          );

  glados.Generator<_GeneratedResurrectionRow> get resurrectionRow =>
      glados.CombinableAny(this).combine3(
        glados.IntAnys(this).intInRange(0, 3),
        glados.IntAnys(this).intInRange(0, 8),
        glados.BoolAny(this).bool,
        (
          int pathSlot,
          int timestampBucket,
          bool withLeadingSlash,
        ) => _GeneratedResurrectionRow(
          pathSlot: pathSlot,
          timestampBucket: timestampBucket,
          withLeadingSlash: withLeadingSlash,
        ),
      );

  glados.Generator<_GeneratedResurrectionScenario> get resurrectionScenario =>
      glados.CombinableAny(this).combine2(
        glados.IntAnys(this).intInRange(0, 3),
        glados.ListAnys(this).listWithLengthInRange(1, 10, resurrectionRow),
        (int targetSlot, List<_GeneratedResurrectionRow> rows) =>
            _GeneratedResurrectionScenario(
              targetSlot: targetSlot,
              rows: rows,
            ),
      );

  glados.Generator<_GeneratedChunkingScenario> get chunkingScenario =>
      glados.CombinableAny(this).combine3(
        // Up to 6 candidate slots; deduped to distinct seeded rows so the
        // resurrected count maps 1:1 to requested-and-seeded slots.
        glados.ListAnys(
          this,
        ).listWithLengthInRange(1, 6, glados.IntAnys(this).intInRange(0, 6)),
        glados.ListAnys(
          this,
        ).listWithLengthInRange(1, 6, glados.BoolAny(this).bool),
        // Padding spans the 900-cap so the IN-list crosses 0..~3 chunks.
        glados.IntAnys(this).intInRange(0, 2000),
        (
          List<int> rawSlots,
          List<bool> rawMask,
          int paddingCount,
        ) {
          final distinctSlots = rawSlots.toSet().toList(growable: false);
          // Pad the mask to cover every distinct slot; trim if longer.
          final mask = <bool>[
            for (var index = 0; index < distinctSlots.length; index++)
              index < rawMask.length && rawMask[index],
          ];
          return _GeneratedChunkingScenario(
            seededSlots: distinctSlots,
            requestedMask: mask,
            paddingCount: paddingCount,
          );
        },
      );

  glados.Generator<_GeneratedBatchEventKind> get batchEventKind =>
      glados.AnyUtils(this).choose(_GeneratedBatchEventKind.values);

  glados.Generator<_GeneratedJsonPathShape> get jsonPathShape =>
      glados.AnyUtils(this).choose(_GeneratedJsonPathShape.values);

  glados.Generator<_GeneratedBatchEventRow> get batchEventRow =>
      glados.CombinableAny(this).combine6(
        glados.IntAnys(this).intInRange(0, 5),
        glados.IntAnys(this).intInRange(0, 9),
        batchEventKind,
        jsonPathShape,
        glados.IntAnys(this).intInRange(0, 4),
        glados.BoolAny(this).bool,
        (
          int eventSlot,
          int timestampBucket,
          _GeneratedBatchEventKind kind,
          _GeneratedJsonPathShape pathShape,
          int pathSlot,
          bool withLeadingSlash,
        ) => _GeneratedBatchEventRow(
          eventSlot: eventSlot,
          timestampBucket: timestampBucket,
          kind: kind,
          pathShape: pathShape,
          pathSlot: pathSlot,
          withLeadingSlash: withLeadingSlash,
        ),
      );

  glados.Generator<_GeneratedBatchAccountingScenario>
  get batchAccountingScenario =>
      glados.ListAnys(
            this,
          )
          .listWithLengthInRange(
            1,
            14,
            batchEventRow,
          )
          .map((rows) => _GeneratedBatchAccountingScenario(rows: rows));
}

/// Generated commit/skip interleaving for the waitForDrainAtMostTo
/// ordering invariant: the waiter completes exactly when the active total
/// reaches the threshold and never before.
class _DrainWaiterScenario {
  new({
    required int rawCount,
    required int rawThreshold,
    required this.seed,
  }) : eventCount = rawCount % 5 + 1 {
    threshold = rawThreshold % (eventCount + 1);
  }

  final int eventCount;
  late final int threshold;
  final int seed;

  String eventIdAt(int i) =>
      r'$drain-'
      '$seed-$i';

  /// true -> commitApplied, false -> markSkipped.
  bool commitAt(int i) => (seed + i).isEven;

  @override
  String toString() =>
      '_DrainWaiterScenario(count: $eventCount, threshold: $threshold, '
      'ops: ${List.generate(eventCount, (i) => commitAt(i) ? 'c' : 's')})';
}

/// Generated transaction nesting for the depth-emission coalescing
/// invariant: in-transaction emissions are suppressed; one post-commit
/// emission fires iff any mutation happened anywhere in the nest.
class _DepthCoalescingScenario {
  new({required int rawDepth, required this.seed}) : depth = rawDepth % 4 + 1;

  final int depth;
  final int seed;

  bool mutatesAt(int level) => (seed >> level).isEven;

  bool get anyMutation =>
      List.generate(depth, mutatesAt).any((mutates) => mutates);

  String eventIdAt(int level) =>
      r'$depth-'
      '$seed-$level';

  @override
  String toString() =>
      '_DepthCoalescingScenario(depth: $depth, '
      'mutations: ${List.generate(depth, mutatesAt)})';
}

extension _AnyDrainAndDepthScenarios on glados.Any {
  glados.Generator<_DrainWaiterScenario> get drainWaiterScenario =>
      glados.CombinableAny(this).combine3(
        glados.IntAnys(this).intInRange(0, 100),
        glados.IntAnys(this).intInRange(0, 100),
        glados.IntAnys(this).intInRange(0, 1000),
        (int rawCount, int rawThreshold, int seed) => _DrainWaiterScenario(
          rawCount: rawCount,
          rawThreshold: rawThreshold,
          seed: seed,
        ),
      );

  glados.Generator<_DepthCoalescingScenario> get depthCoalescingScenario =>
      glados.CombinableAny(this).combine2(
        glados.IntAnys(this).intInRange(0, 100),
        glados.IntAnys(this).intInRange(0, 1000),
        (int rawDepth, int seed) => _DepthCoalescingScenario(
          rawDepth: rawDepth,
          seed: seed,
        ),
      );
}

Future<void> _withFreshInboundQueue(
  Future<void> Function(SyncDatabase db, InboundQueue queue) body,
) async {
  final db = SyncDatabase(inMemoryDatabase: true);
  final queue = InboundQueue(
    trust: AdmittingSyncEventTrust(),
    db: db,
    logging: MockDomainLogger(),
    leaseDuration: const Duration(seconds: 1),
  );

  try {
    await body(db, queue);
  } finally {
    await queue.dispose();
    await db.close();
  }
}

void main() {
  late SyncDatabase db;
  late MockDomainLogger logging;
  late InboundQueue queue;
  const roomA = '!roomA:example.org';
  const roomB = '!roomB:example.org';

  setUpAll(registerAllFallbackValues);

  _registerModelConformance();

  setUp(() {
    db = SyncDatabase(inMemoryDatabase: true);
    logging = MockDomainLogger();
    queue = InboundQueue(
      trust: AdmittingSyncEventTrust(),
      db: db,
      logging: logging,
      leaseDuration: const Duration(seconds: 1),
    );
  });

  tearDown(() async {
    await queue.dispose();
    await db.close();
  });

  group('enqueue', () {
    test('single live event inserted and counted', () async {
      final event = _buildSyncEvent(
        eventId: r'$e1',
        roomId: roomA,
        originTsMs: 1000,
      );
      final result = await queue.enqueueLive(event);
      expect(result.accepted, 1);
      expect(result.duplicatesDropped, 0);
      expect(result.filteredOutByType, 0);
      final stats = await queue.stats();
      expect(stats.total, 1);
      expect(stats.byProducer[InboundEventProducer.live], 1);
    });

    test('duplicate eventId silently dropped on insert', () async {
      final event = _buildSyncEvent(
        eventId: r'$dup',
        roomId: roomA,
        originTsMs: 2000,
      );
      await queue.enqueueLive(event);
      final result = await queue.enqueueLive(event);
      expect(result.accepted, 0);
      expect(result.duplicatesDropped, 1);
      final stats = await queue.stats();
      expect(stats.total, 1);
    });

    test(
      'non-payload events filtered out (F4)',
      () async {
        final event = _buildSyncEvent(
          eventId: r'$state',
          roomId: roomA,
          originTsMs: 3000,
          type: EventTypes.RoomName,
          content: <String, dynamic>{'name': 'Renamed'},
        );
        final result = await queue.enqueueLive(event);
        expect(result.accepted, 0);
        expect(result.filteredOutByType, 1);
        final stats = await queue.stats();
        expect(stats.total, 0);
      },
    );

    test(
      'encrypted events deferred — not enqueued (F3)',
      () async {
        final event = _buildSyncEvent(
          eventId: r'$enc',
          roomId: roomA,
          originTsMs: 4000,
          type: EventTypes.Encrypted,
          content: <String, dynamic>{
            'msgtype': syncMessageType,
            'algorithm': 'm.megolm.v1.aes-sha2',
          },
        );
        final result = await queue.enqueueLive(event);
        expect(result.accepted, 0);
        expect(result.deferredPendingDecryption, 1);
        final stats = await queue.stats();
        expect(stats.total, 0);
      },
    );

    group('untrusted senders (F8)', () {
      late MockSyncEventTrust trust;
      late InboundQueue guarded;

      setUp(() {
        trust = MockSyncEventTrust();
        guarded = InboundQueue(trust: trust, db: db, logging: logging);
      });

      tearDown(() => guarded.dispose());

      test(
        'a payload the trust policy rejects never enters the queue',
        () async {
          final forged = _buildSyncEvent(
            eventId: r'$forged',
            roomId: roomA,
            originTsMs: 5000,
          );
          final genuine = _buildSyncEvent(
            eventId: r'$genuine',
            roomId: roomA,
            originTsMs: 5001,
          );
          when(
            () => trust.evaluate(forged),
          ).thenAnswer((_) async => SyncEventTrustVerdict.senderMismatch);
          when(
            () => trust.evaluate(genuine),
          ).thenAnswer((_) async => SyncEventTrustVerdict.trusted);

          final result = await guarded.enqueueBatch(
            [forged, genuine],
            producer: InboundEventProducer.bootstrap,
          );

          expect(result.accepted, 1);
          expect(result.rejectedUntrusted, 1);
          final ready = await guarded.peekBatchReady(maxBatch: 10);
          expect(ready.map((entry) => entry.eventId), [r'$genuine']);
          // A forgery is not held for later.
          expect(
            await guarded.resurrectByReason(untrustedReason),
            0,
          );
          expect(await db.select(db.inboundEventQueue).get(), hasLength(1));
        },
      );

      test(
        'every held row is re-checked, past the first page, so rows that '
        'stay untrusted never starve later ones',
        () async {
          final events = [
            for (var i = 0; i < 502; i++)
              _buildSyncEvent(
                eventId: '\$held-$i',
                roomId: roomA,
                originTsMs: 8000 + i,
              ),
          ];
          for (final event in events) {
            final json = event.toJson();
            when(event.toJson).thenReturn({...json, 'sender': '@user:server'});
          }
          when(
            () => trust.evaluate(any()),
          ).thenAnswer((_) async => SyncEventTrustVerdict.untrustedDevice);
          await guarded.enqueueBatch(
            events,
            producer: InboundEventProducer.bootstrap,
          );

          // The oldest and the newest become trusted: one on each page, each
          // page re-armed on its own.
          when(() => trust.evaluate(any())).thenAnswer((invocation) async {
            final event = invocation.positionalArguments.single as Event;
            return {r'$held-0', r'$held-501'}.contains(event.eventId)
                ? SyncEventTrustVerdict.trusted
                : SyncEventTrustVerdict.untrustedDevice;
          });
          final room = MockRoom();
          when(() => room.id).thenReturn(const RoomId(roomA));

          expect(await guarded.readmitUntrusted(room), 2);
          final ready = await guarded.peekBatchReady(maxBatch: 10);
          expect(
            ready.map((entry) => entry.eventId),
            unorderedEquals([r'$held-0', r'$held-501']),
          );
        },
      );

      test(
        'one from a device not trusted yet is held, untouched by "Retry '
        'all", and re-armed once a fresh check trusts its device',
        () async {
          final pending = _buildSyncEvent(
            eventId: r'$pending',
            roomId: roomA,
            originTsMs: 7000,
          );
          final stranger = _buildSyncEvent(
            eventId: r'$stranger',
            roomId: roomA,
            originTsMs: 7001,
          );
          // A real event names its sender, which decoding it again needs.
          for (final event in [pending, stranger]) {
            final json = event.toJson();
            when(event.toJson).thenReturn({...json, 'sender': '@user:server'});
          }
          when(
            () => trust.evaluate(any()),
          ).thenAnswer((invocation) async {
            final event = invocation.positionalArguments.single as Event;
            return event.eventId == r'$pending'
                ? SyncEventTrustVerdict.untrustedDevice
                : SyncEventTrustVerdict.unknownDevice;
          });

          final result = await guarded.enqueueBatch(
            [pending, stranger],
            producer: InboundEventProducer.live,
          );

          expect(result.accepted, 0);
          expect(result.rejectedUntrusted, 2);
          expect(await guarded.peekBatchReady(maxBatch: 10), isEmpty);
          expect(await guarded.resurrectAll(), 0);
          expect(await guarded.peekBatchReady(maxBatch: 10), isEmpty);

          // The pending device is verified; the stranger still is not.
          when(
            () => trust.evaluate(any()),
          ).thenAnswer((invocation) async {
            final event = invocation.positionalArguments.single as Event;
            return event.eventId == r'$pending'
                ? SyncEventTrustVerdict.trusted
                : SyncEventTrustVerdict.unknownDevice;
          });
          final room = MockRoom();
          when(() => room.id).thenReturn(const RoomId(roomA));

          // Without a current room nothing is re-checked; another room's
          // rows stay held, since the worker applies against the current
          // room only.
          expect(await guarded.readmitUntrusted(null), 0);
          final otherRoom = MockRoom();
          when(() => otherRoom.id).thenReturn(const RoomId('!other:server'));
          expect(await guarded.readmitUntrusted(otherRoom), 0);
          expect(await guarded.readmitUntrusted(room), 1);
          final ready = await guarded.peekBatchReady(maxBatch: 10);
          expect(ready.map((entry) => entry.eventId), [r'$pending']);
          expect(await guarded.readmitUntrusted(room), 0);
        },
      );

      test(
        'a room change during the checks re-arms nothing of the room it '
        'left',
        () async {
          final held = _buildSyncEvent(
            eventId: r'$held',
            roomId: roomA,
            originTsMs: 9000,
          );
          final json = held.toJson();
          when(held.toJson).thenReturn({...json, 'sender': '@user:server'});
          when(
            () => trust.evaluate(any()),
          ).thenAnswer((_) async => SyncEventTrustVerdict.untrustedDevice);
          await guarded.enqueueBatch(
            [held],
            producer: InboundEventProducer.live,
          );

          // The device turns trusted, but the room changes while the check
          // runs; the prune for the new room finds nothing to abandon yet.
          when(() => trust.evaluate(any())).thenAnswer((_) async {
            await guarded.pruneStrandedEntries('!new-room:server');
            return SyncEventTrustVerdict.trusted;
          });
          final room = MockRoom();
          when(() => room.id).thenReturn(const RoomId(roomA));

          expect(await guarded.readmitUntrusted(room), 0);
          expect(await guarded.peekBatchReady(maxBatch: 10), isEmpty);
        },
      );

      test(
        'ciphertext and non-payload events never reach the policy',
        () async {
          final result = await guarded.enqueueBatch([
            _buildSyncEvent(
              eventId: r'$enc',
              roomId: roomA,
              originTsMs: 6000,
              type: EventTypes.Encrypted,
              content: <String, dynamic>{'algorithm': 'm.megolm.v1.aes-sha2'},
            ),
            _buildSyncEvent(
              eventId: r'$state',
              roomId: roomA,
              originTsMs: 6001,
              type: EventTypes.RoomName,
              content: <String, dynamic>{'name': 'Renamed'},
            ),
          ], producer: InboundEventProducer.live);

          expect(result.deferredPendingDecryption, 1);
          expect(result.filteredOutByType, 1);
          expect(result.rejectedUntrusted, 0);
          verifyNever(
            () => trust.admits(any(), subDomain: any(named: 'subDomain')),
          );
        },
      );
    });

    test(
      'a failed floor write blocks later plaintext until the retained floor '
      'is durable',
      () async {
        await db.customStatement('''
          CREATE TRIGGER fail_resume_floor
          BEFORE INSERT ON queue_markers
          BEGIN
            SELECT RAISE(ABORT, 'floor write failed');
          END
        ''');

        await expectLater(
          queue.lowerResumeFloor(roomId: roomA, originTs: 1000),
          throwsA(anything),
        );
        await expectLater(
          queue.enqueueLive(
            _buildSyncEvent(
              eventId: r'$later',
              roomId: roomA,
              originTsMs: 2000,
            ),
          ),
          throwsA(anything),
        );
        expect((await queue.stats()).total, 0);

        await db.customStatement('DROP TRIGGER fail_resume_floor');
        final result = await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$later',
            roomId: roomA,
            originTsMs: 2000,
          ),
        );
        final marker = await (db.select(
          db.queueMarkers,
        )..where((table) => table.roomId.equals(roomA))).getSingle();

        expect(result.accepted, 1);
        expect(marker.resumeFloorTs, 1000);
      },
    );

    test('batch insert attributes producer correctly', () async {
      final events = [
        _buildSyncEvent(eventId: r'$a', roomId: roomA, originTsMs: 100),
        _buildSyncEvent(eventId: r'$b', roomId: roomA, originTsMs: 200),
        _buildSyncEvent(eventId: r'$c', roomId: roomA, originTsMs: 300),
      ];
      final result = await queue.enqueueBatch(
        events,
        producer: InboundEventProducer.bridge,
      );
      expect(result.accepted, 3);
      final stats = await queue.stats();
      expect(stats.byProducer[InboundEventProducer.bridge], 3);
    });
  });

  group('peekBatchReady', () {
    test(
      'a bundle, a snapshot end or a message that names only a path is a '
      'batch of its own, and the batch before it ends there, so nothing '
      'overtakes, one bundle is in memory and no two share a file',
      () async {
        Future<void> enqueue(
          String id,
          int ts, [
          String? runtimeType,
          Map<String, dynamic> fields = const {},
        ]) {
          final event = _buildSyncEvent(
            eventId: id,
            roomId: roomA,
            originTsMs: ts,
            content: {
              'msgtype': syncMessageType,
              'body': base64.encode(
                utf8.encode(
                  jsonEncode({'runtimeType': ?runtimeType, ...fields}),
                ),
              ),
            },
          );
          final json = {...event.toJson(), 'sender': '@sender:example.org'};
          when(event.toJson).thenReturn(json);
          return queue.enqueueLive(event);
        }

        await enqueue(r'$1', 1, 'entryLink');
        await enqueue(r'$2', 2, 'journalEntity');
        await enqueue(r'$bundle1', 3, 'outboxBundle');
        await enqueue(r'$bundle2', 4, 'outboxBundle');
        await enqueue(r'$3', 5);
        await enqueue(r'$end', 6, 'onboardingSnapshotEnd');
        await enqueue(r'$4', 7, 'entryLink');
        const path = {'jsonPath': '/journal/one.json'};
        await enqueue(r'$exact1', 8, 'journalEntity', {
          ...path,
          'attachmentEventId': r'$file1',
        });
        await enqueue(r'$exact2', 9, 'journalEntity', {
          ...path,
          'attachmentEventId': r'$file2',
        });
        await enqueue(r'$pathOnly1', 10, 'journalEntity', path);
        await enqueue(r'$pathOnly2', 11, 'journalEntity', path);

        final batches = <List<String>>[];
        while (true) {
          final batch = await queue.peekBatchReady(maxBatch: 10);
          if (batch.isEmpty) break;
          batches.add([for (final entry in batch) entry.eventId]);
          // Only what was handed out is leased.
          expect(
            (await db.select(db.inboundEventQueue).get()).where(
              (row) => row.status == 'leased',
            ),
            hasLength(batch.length),
          );
          for (final entry in batch) {
            await queue.commitApplied(entry);
          }
        }

        expect(batches, [
          [r'$1', r'$2'],
          [r'$bundle1'],
          [r'$bundle2'],
          [r'$3'],
          [r'$end'],
          [r'$4', r'$exact1', r'$exact2'],
          [r'$pathOnly1'],
          [r'$pathOnly2'],
        ]);
      },
    );

    test('returns entries in origin_ts ascending order', () async {
      await queue.enqueueBatch(
        [
          _buildSyncEvent(eventId: r'$late', roomId: roomA, originTsMs: 3000),
          _buildSyncEvent(eventId: r'$early', roomId: roomA, originTsMs: 1000),
          _buildSyncEvent(eventId: r'$mid', roomId: roomA, originTsMs: 2000),
        ],
        producer: InboundEventProducer.live,
      );
      final batch = await queue.peekBatchReady();
      expect(batch.map((e) => e.eventId).toList(), [
        r'$early',
        r'$mid',
        r'$late',
      ]);
    });

    test(
      'stamps lease — peek twice returns empty until lease expires',
      () async {
        final frozen = DateTime.fromMillisecondsSinceEpoch(50_000);
        await withClock(Clock.fixed(frozen), () async {
          await queue.enqueueLive(
            _buildSyncEvent(eventId: r'$e', roomId: roomA, originTsMs: 1),
          );
          final first = await queue.peekBatchReady();
          expect(first, hasLength(1));
          final second = await queue.peekBatchReady();
          expect(second, isEmpty);
        });
        // Fast-forward past the 1s lease duration.
        await withClock(
          Clock.fixed(frozen.add(const Duration(seconds: 2))),
          () async {
            final third = await queue.peekBatchReady();
            expect(third, hasLength(1));
          },
        );
      },
    );
  });

  group('hasOlderActiveEntry', () {
    test(
      'uses room, timestamp, and queue-id ordering across retries',
      () async {
        await queue.enqueueBatch(
          [
            _buildSyncEvent(
              eventId: r'$older',
              roomId: roomA,
              originTsMs: 10,
            ),
            _buildSyncEvent(
              eventId: r'$same-time-first',
              roomId: roomA,
              originTsMs: 20,
            ),
            _buildSyncEvent(
              eventId: r'$barrier',
              roomId: roomA,
              originTsMs: 20,
            ),
            _buildSyncEvent(
              eventId: r'$other-room',
              roomId: roomB,
              originTsMs: 1,
            ),
          ],
          producer: InboundEventProducer.live,
        );
        final batch = await queue.peekBatchReady();
        final older = batch.firstWhere((entry) => entry.eventId == r'$older');
        final first = batch.firstWhere(
          (entry) => entry.eventId == r'$same-time-first',
        );
        final barrier = batch.firstWhere(
          (entry) => entry.eventId == r'$barrier',
        );
        final otherRoom = batch.firstWhere(
          (entry) => entry.eventId == r'$other-room',
        );

        expect(await queue.hasOlderActiveEntry(older), isFalse);
        expect(await queue.hasOlderActiveEntry(first), isTrue);
        expect(await queue.hasOlderActiveEntry(barrier), isTrue);
        expect(await queue.hasOlderActiveEntry(otherRoom), isFalse);

        await queue.scheduleRetry(
          older,
          const Duration(hours: 1),
          reason: RetryReason.pendingAttachment,
        );
        expect(await queue.hasOlderActiveEntry(barrier), isTrue);

        await queue.markSkipped(older, reason: 'test');
        await queue.markSkipped(first, reason: 'test');
        expect(await queue.hasOlderActiveEntry(barrier), isFalse);
      },
    );
  });

  group('waitForDrainAtMostTo', () {
    test(
      'completes immediately when current depth already satisfies the '
      'threshold (no wait, no subscription leak)',
      () async {
        // Empty queue; depth is 0 <= 1.
        await queue.waitForDrainAtMostTo(1);
      },
    );

    test(
      'completes without a timeout once a depth signal drops total to the '
      'threshold — exercises the non-timeout completer.future await path',
      () async {
        await queue.enqueueBatch(
          [
            _buildSyncEvent(eventId: r'$a', roomId: roomA, originTsMs: 1),
            _buildSyncEvent(eventId: r'$b', roomId: roomA, originTsMs: 2),
          ],
          producer: InboundEventProducer.live,
        );
        // Start the waiter (target depth 0) without a timeout, then
        // drain the queue so a depthChanges signal unblocks it.
        final drainFuture = queue.waitForDrainAtMostTo(0);
        final batch = await queue.peekBatchReady();
        for (final entry in batch) {
          await queue.commitApplied(entry);
        }
        await drainFuture;
      },
    );

    test(
      'times out when the queue never drains below the threshold',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$stuck',
            roomId: roomA,
            originTsMs: 1,
          ),
        );
        await expectLater(
          queue.waitForDrainAtMostTo(
            0,
            timeout: const Duration(milliseconds: 50),
          ),
          throwsA(isA<TimeoutException>()),
        );
      },
    );

    glados.Glados(
      glados.any.drainWaiterScenario,
      glados.ExploreConfig(numRuns: 60),
    ).test(
      'generated commit/skip interleavings complete the waiter exactly '
      'when the active total reaches the threshold — never before',
      (scenario) async {
        await _withFreshInboundQueue((db, freshQueue) async {
          await freshQueue.enqueueBatch(
            [
              for (var i = 0; i < scenario.eventCount; i++)
                _buildSyncEvent(
                  eventId: scenario.eventIdAt(i),
                  roomId: roomA,
                  originTsMs: i + 1,
                ),
            ],
            producer: InboundEventProducer.live,
          );

          var completed = false;
          final waiter = freshQueue
              .waitForDrainAtMostTo(scenario.threshold)
              .then((_) => completed = true);
          await pumpEventQueue();
          expect(
            completed,
            scenario.eventCount <= scenario.threshold,
            reason: 'pre-op: $scenario',
          );

          final batch = await freshQueue.peekBatchReady(
            maxBatch: scenario.eventCount,
          );
          expect(batch, hasLength(scenario.eventCount));
          for (var i = 0; i < batch.length; i++) {
            if (scenario.commitAt(i)) {
              await freshQueue.commitApplied(batch[i]);
            } else {
              await freshQueue.markSkipped(batch[i], reason: 'generatedSkip');
            }
            await pumpEventQueue();
            final remaining = scenario.eventCount - (i + 1);
            expect(
              completed,
              remaining <= scenario.threshold,
              reason: 'after op $i: $scenario',
            );
          }
          await waiter;
        });
      },
      tags: 'glados',
    );
  });

  group('depth emission coalescing (generated)', () {
    glados.Glados(
      glados.any.depthCoalescingScenario,
      glados.ExploreConfig(numRuns: 60),
    ).test(
      'nested transactions suppress in-flight emissions and fire '
      'post-commit iff any mutation occurred',
      (scenario) async {
        await _withFreshInboundQueue((db, freshQueue) async {
          final emissions = <QueueDepthSignal>[];
          final sub = freshQueue.depthChanges.listen(emissions.add);

          Future<void> nest(int level) async {
            await freshQueue.runInTransaction(() async {
              if (scenario.mutatesAt(level)) {
                await freshQueue.enqueueLive(
                  _buildSyncEvent(
                    eventId: scenario.eventIdAt(level),
                    roomId: roomA,
                    originTsMs: level + 1,
                  ),
                );
              }
              if (level + 1 < scenario.depth) {
                await nest(level + 1);
              }
              // Still inside the (possibly outer) transaction: depth
              // emissions must be held back.
              expect(emissions, isEmpty, reason: 'inside txn: $scenario');
            });
          }

          await nest(0);
          await pumpEventQueue();

          if (scenario.anyMutation) {
            // Exactly one coalesced post-commit emission — duplicates would
            // indicate the depth gate leaked intermediate notifications.
            expect(emissions, hasLength(1), reason: '$scenario');
          } else {
            expect(emissions, isEmpty, reason: '$scenario');
          }
          await sub.cancel();
        });
      },
      tags: 'glados',
    );
  });

  group('earliestReadyAt', () {
    test(
      'returns null on an empty queue and the next max(nextDueAt, '
      'leaseUntil) when rows exist',
      () async {
        expect(await queue.earliestReadyAt(), isNull);
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$now', roomId: roomA, originTsMs: 1),
        );
        // Fresh enqueue: nextDueAt=0, leaseUntil=0 → readyAt=0.
        expect(await queue.earliestReadyAt(), 0);
        // Peek stamps a lease; earliestReadyAt should now reflect it.
        final batch = await queue.peekBatchReady();
        expect(batch, hasLength(1));
        final ready = await queue.earliestReadyAt();
        expect(ready, isNotNull);
        expect(ready, greaterThan(0));
      },
    );

    test(
      'retrying row with nextDueAt > leaseUntil surfaces the backoff '
      'deadline, not the released lease',
      () async {
        final frozen = DateTime.fromMillisecondsSinceEpoch(100000);
        await withClock(Clock.fixed(frozen), () async {
          await queue.enqueueLive(
            _buildSyncEvent(eventId: r'$retry', roomId: roomA, originTsMs: 1),
          );
          final entry = (await queue.peekBatchReady()).single;
          await queue.scheduleRetry(
            entry,
            const Duration(seconds: 30),
            reason: RetryReason.retriable,
          );

          // scheduleRetry releases the lease (leaseUntil=0) and pushes
          // nextDueAt into the future - MAX(nextDueAt, leaseUntil) must
          // surface the backoff deadline, not zero and not the lease.
          expect(
            await queue.earliestReadyAt(),
            frozen.millisecondsSinceEpoch + 30000,
          );
        });
      },
    );
  });

  group('stats() five-bucket pivot', () {
    test(
      'one row in each status bucket is counted individually in the same '
      'snapshot',
      () async {
        final frozen = DateTime.fromMillisecondsSinceEpoch(100000);
        await withClock(Clock.fixed(frozen), () async {
          Future<InboundQueueEntry> enqueueAndLease(String eventId) async {
            await queue.enqueueLive(
              _buildSyncEvent(eventId: eventId, roomId: roomA, originTsMs: 1),
            );
            return (await queue.peekBatchReady()).single;
          }

          // applied
          await queue.commitApplied(await enqueueAndLease(r'$applied'));
          // retrying (future backoff -> not ready)
          await queue.scheduleRetry(
            await enqueueAndLease(r'$retrying'),
            const Duration(seconds: 30),
            reason: RetryReason.retriable,
          );
          // abandoned
          await queue.markSkipped(
            await enqueueAndLease(r'$abandoned'),
            reason: 'poison',
          );
          // leased (lease until frozen+1s, clock is frozen -> stays leased)
          await enqueueAndLease(r'$leased');
          // enqueued (never peeked)
          await queue.enqueueLive(
            _buildSyncEvent(
              eventId: r'$enqueued',
              roomId: roomA,
              originTsMs: 1,
            ),
          );

          final stats = await queue.stats();

          // Active depth: enqueued + leased + retrying.
          expect(stats.total, 3);
          expect(stats.byProducer[InboundEventProducer.live], 3);
          // Ledger buckets, each exactly one.
          expect(stats.applied, 1);
          expect(stats.abandoned, 1);
          expect(stats.retrying, 1);
          // Only the never-peeked row is ready right now: the leased row
          // holds a live lease and the retrying row's backoff is in the
          // future.
          // All rows were enqueued under the frozen clock.
          expect(stats.oldestEnqueuedAt, frozen.millisecondsSinceEpoch);
        });
      },
    );

    test(
      'depthSnapshot skips the applied ledger and ready-now probe for '
      'depth-only surfaces',
      () async {
        await withClock(
          Clock.fixed(DateTime.fromMillisecondsSinceEpoch(250000)),
          () async {
            Future<InboundQueueEntry> enqueueAndLease(String eventId) async {
              await queue.enqueueLive(
                _buildSyncEvent(
                  eventId: eventId,
                  roomId: roomA,
                  originTsMs: 1,
                ),
              );
              return (await queue.peekBatchReady()).single;
            }

            await queue.commitApplied(await enqueueAndLease(r'$applied'));
            await queue.markSkipped(
              await enqueueAndLease(r'$abandoned'),
              reason: 'poison',
            );
            await queue.enqueueLive(
              _buildSyncEvent(
                eventId: r'$enqueued',
                roomId: roomA,
                originTsMs: 1,
              ),
            );

            final snapshot = await queue.depthSnapshot();

            expect(snapshot.total, 1);
            expect(snapshot.byProducer[InboundEventProducer.live], 1);
            expect(snapshot.abandoned, 1);
            expect(snapshot.applied, 0);
          },
        );
      },
    );

    test(
      'applied count uses the status index instead of the grouped ledger '
      'pivot',
      () async {
        await db.customStatement('ANALYZE');

        final rows = await db
            .customSelect(
              'EXPLAIN QUERY PLAN '
              'SELECT COUNT(queue_id) AS cnt '
              'FROM inbound_event_queue '
              'INDEXED BY idx_inbound_event_queue_status_enqueued '
              "WHERE status = 'applied'",
            )
            .get();
        final plan = rows.map((row) => row.data.toString()).join('\n');

        expect(plan, contains('idx_inbound_event_queue_status_enqueued'));
        expect(plan, isNot(contains('GROUP BY')));
        expect(
          plan,
          isNot(matches(RegExp('SCAN inbound_event_queue(?! USING)'))),
        );
      },
    );

    test(
      'depthChanges emits from a lightweight active-plus-abandoned snapshot',
      () async {
        final loggedEntries = <SlowQueryLogEntry>[];
        SlowQueryLoggingGate.isEnabled = true;
        addTearDown(resetSlowQueryLoggingGate);

        final loggedDb = SyncDatabase.connect(
          DatabaseConnection(
            NativeDatabase.memory().interceptWith(
              SlowQueryInterceptor(
                databaseName: syncDbFileName,
                threshold: Duration.zero,
                superSlowThreshold: const Duration(days: 1),
                reporter: loggedEntries.add,
              ),
            ),
          ),
        );
        final loggedQueue = InboundQueue(
          trust: AdmittingSyncEventTrust(),
          db: loggedDb,
          logging: MockDomainLogger(),
          leaseDuration: const Duration(seconds: 1),
        );
        addTearDown(loggedQueue.dispose);
        addTearDown(loggedDb.close);

        final emissions = <QueueDepthSignal>[];
        final sub = loggedQueue.depthChanges.listen(emissions.add);
        addTearDown(sub.cancel);

        await loggedQueue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$depth-sql',
            roomId: roomA,
            originTsMs: 1000,
          ),
        );
        await pumpEventQueue(times: 10);

        expect(emissions, isNotEmpty);
        final queueSelects = loggedEntries
            .map((entry) => entry.formattedStatement)
            .map((statement) => statement.replaceAll('"', ''))
            .where(
              (statement) =>
                  statement.contains('FROM inbound_event_queue') &&
                  statement.contains('COUNT(*) AS cnt'),
            )
            .toList();

        expect(
          queueSelects,
          anyElement(
            allOf(
              contains(
                "status IN ('enqueued', 'leased', 'retrying', 'abandoned')",
              ),
              isNot(contains("'applied'")),
              isNot(contains('next_due_at <=')),
            ),
          ),
          reason:
              'depth signals do not expose applied or ready-now counts, so '
              'they should not rescan the applied ledger or run the ready '
              'probe on every queue mutation',
        );
      },
    );
  });

  group('marker-clamp planner alignment', () {
    test(
      'oldest-active-origin probe uses the active-room partial index '
      'rather than falling back to a rowid scan — the 2026-05-12 '
      'desktop super-slow log captured the parameterised form as '
      'SEARCH inbound_event_queue (no index name) at up to 862 ms per '
      'call before the literal-IN rewrite',
      () async {
        // Seed enough rows to make the planner cost a SCAN higher than
        // the partial-index walk. Without rows the planner sometimes
        // picks any usable path; with a few hundred actionable rows the
        // chosen plan is the steady-state plan.
        await queue.enqueueBatch(
          [
            for (var i = 0; i < 200; i++)
              _buildSyncEvent(
                eventId: '\$bulk-$i',
                roomId: roomA,
                originTsMs: 1000 + i,
              ),
          ],
          producer: InboundEventProducer.live,
        );

        final rows = await db
            .customSelect(
              'EXPLAIN QUERY PLAN '
              'SELECT MIN(origin_ts) FROM inbound_event_queue '
              'WHERE room_id = ? '
              "AND status IN ('enqueued','leased','retrying') "
              'AND NOT (queue_id = ?)',
              variables: [Variable.withString(roomA), Variable.withInt(-1)],
            )
            .get();
        final plan = rows.map((r) => r.data.toString()).join('\n');

        expect(
          plan,
          contains('idx_inbound_event_queue_active_room_ts'),
          reason:
              'literal status IN must let the planner match the partial '
              'index (idx_inbound_event_queue_active_room_ts, declared '
              "WHERE status IN ('enqueued','leased','retrying')) — "
              'otherwise this query degenerates to a rowid scan on '
              'every commit/abandon',
        );
      },
    );
  });

  group('equal milliseconds at the catch-up boundary', () {
    Future<BridgeMarker> readBridgeMarker() async {
      final row = await (db.select(
        db.queueMarkers,
      )..where((t) => t.roomId.equals(roomA))).getSingle();
      return BridgeMarker(
        lastAppliedTs: row.lastAppliedTs,
        lastAppliedEventId: row.lastAppliedEventId,
        resumeFloorTs: await queue.resumeFloorTs(roomA),
      );
    }

    Future<void> applyLive(String eventId, int originTs) async {
      await queue.enqueueLive(
        _buildSyncEvent(eventId: eventId, roomId: roomA, originTsMs: originTs),
      );
      await queue.commitApplied((await queue.peekBatchReady()).single);
    }

    Future<void> claim() => queue.claimAboveMarker(
      roomId: roomA,
      readAppliedTs: () async =>
          (await (db.select(
                db.queueMarkers,
              )..where((t) => t.roomId.equals(roomA))).getSingleOrNull())
              ?.lastAppliedTs,
    );

    test(
      "a later commit in the anchor's millisecond keeps the forward walk "
      'starting before the event a limited sync dropped',
      () async {
        // Timeline: $aaa, $mid, $zzz, all at 1000. A limited sync drops
        // $mid; the bridge claims above the marker, then $zzz applies.
        await applyLive(r'$aaa', 1000);
        await claim();
        await applyLive(r'$zzz', 1000);

        final marker = await readBridgeMarker();
        expect(
          marker.anchorIsSafe,
          isTrue,
          reason: 'the claim at 1001 still allows the forward walk',
        );
        expect(
          marker.lastAppliedEventId,
          r'$aaa',
          reason:
              r'a forward walk from $zzz would never fetch $mid, which '
              'comes before it in the timeline',
        );
        expect(marker.lastAppliedTs, 1000);
      },
    );

    test(
      "a claim covers the claimed millisecond's missing events after a "
      'newer event applies',
      () async {
        // Timeline: $a at 1000, $b and $c at 1000 dropped by a limited
        // sync, $d at 2000 delivered after the claim.
        await applyLive(r'$a', 1000);
        await claim();
        await applyLive(r'$d', 2000);

        final marker = await readBridgeMarker();
        expect(marker.anchorIsSafe, isFalse);
        expect(
          marker.backwardWalkBound,
          lessThanOrEqualTo(1000),
          reason:
              'the backward walk must cover every event at 1000; a page '
              r'crossing a bound of 1001 can stop after $c and never '
              r'reach $b',
        );
      },
    );

    test(
      "a forward walk's checkpoint leaves its cursor's millisecond to the "
      'next walk when a later event of it applies first',
      () async {
        // Timeline: $a at 1000; $b, $c and $d at 2000. A limited sync drops
        // $b and $c, and $d, live after it, applies before the forward walk
        // from $a queues $b. The walk fails after that first page.
        await applyLive(r'$a', 1000);
        await claim();
        await applyLive(r'$d', 2000);
        await queue.appendBootstrapPage([
          _buildSyncEvent(eventId: r'$b', roomId: roomA, originTsMs: 2000),
        ]);
        await queue.checkpointResumeWalk(
          roomId: roomA,
          coveredThroughTs: 2000,
          unresolvedFloorTs: null,
        );

        final marker = await readBridgeMarker();
        expect(marker.lastAppliedEventId, r'$d');
        expect(
          marker.anchorIsSafe,
          isFalse,
          reason: r'a forward walk from $d would never fetch $c',
        );
        expect(marker.backwardWalkBound, lessThanOrEqualTo(2000));
      },
    );
  });

  group('generated queue ledger properties', () {
    glados.Glados(
      glados.any.inboundQueueMarkerScenario,
    ).test(
      'marker clamping matches the model for generated commit/skip order',
      (scenario) async {
        await _withFreshInboundQueue((db, queue) async {
          await queue.enqueueBatch(
            [
              for (var index = 0; index < scenario.rows.length; index++)
                _buildSyncEvent(
                  eventId: scenario.eventIdFor(index),
                  roomId: roomA,
                  originTsMs: scenario.rows[index].originTsMs,
                ),
            ],
            producer: InboundEventProducer.live,
          );

          final batch = await queue.peekBatchReady(
            maxBatch: scenario.rows.length,
          );
          expect(batch, hasLength(scenario.rows.length));

          final actionByEventId = scenario.actionByEventId;
          final activeByEventId = {
            for (final entry in batch) entry.eventId: entry,
          };
          final expectedMarker = _ExpectedQueueMarker();
          var expectedApplied = 0;
          var expectedAbandoned = 0;

          final processOrder = scenario.processingOrder();

          for (final index in processOrder) {
            final entry = batch[index];
            final action = actionByEventId[entry.eventId]!;

            activeByEventId.remove(entry.eventId);
            expectedMarker.process(entry, activeByEventId.values);

            switch (action) {
              case _GeneratedTerminalAction.commit:
                await queue.commitApplied(entry);
                expectedApplied++;
              case _GeneratedTerminalAction.skip:
                await queue.markSkipped(entry, reason: 'generatedSkip');
                expectedAbandoned++;
            }
          }

          final marker = await (db.select(
            db.queueMarkers,
          )..where((t) => t.roomId.equals(roomA))).getSingle();
          expect(marker.lastAppliedTs, expectedMarker.lastAppliedTs);
          expect(
            marker.lastAppliedEventId,
            expectedMarker.lastAppliedEventId,
          );
          expect(
            marker.lastAppliedCommitSeq,
            expectedMarker.lastAppliedCommitSeq,
          );

          final stats = await queue.stats();
          expect(stats.total, 0);
          expect(stats.applied, expectedApplied);
          expect(stats.abandoned, expectedAbandoned);
        });
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.resurrectionScenario,
    ).test(
      'resurrectByPaths only reopens generated abandoned rows for that path',
      (scenario) async {
        await _withFreshInboundQueue((_, queue) async {
          await queue.enqueueBatch(
            [
              for (var index = 0; index < scenario.rows.length; index++)
                _buildSyncEvent(
                  eventId: scenario.eventIdFor(index),
                  roomId: roomA,
                  originTsMs: scenario.rows[index].originTsMs,
                  content: <String, dynamic>{
                    'msgtype': syncMessageType,
                    'jsonPath': scenario.rows[index].rawPath,
                  },
                ),
            ],
            producer: InboundEventProducer.live,
          );

          final batch = await queue.peekBatchReady(
            maxBatch: scenario.rows.length,
          );
          for (final entry in batch) {
            await queue.markSkipped(entry, reason: 'pendingAttachmentTimeout');
          }

          final expectedEventIds = scenario.expectedResurrectedEventIds();
          final resurrected = await queue.resurrectByPaths([
            scenario.targetPath,
          ]);

          expect(resurrected, expectedEventIds.length);

          final stats = await queue.stats();
          expect(stats.total, expectedEventIds.length);
          expect(
            stats.abandoned,
            scenario.rows.length - expectedEventIds.length,
          );

          final ready = await queue.peekBatchReady(
            maxBatch: scenario.rows.length,
          );
          expect(
            ready.map((entry) => entry.eventId).toList(),
            expectedEventIds,
          );
        });
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.chunkingScenario,
      // Each run seeds real SQLite rows and may pad the IN-list to 2 000
      // synthetic paths across multiple 900-entry chunks, so keep the
      // run count moderate to bound the per-run DB + chunk cost.
      glados.ExploreConfig(numRuns: 90),
    ).test(
      'resurrectByPaths chunking is transparent: resurrects exactly the '
      'requested-and-seeded rows regardless of how many 900-entry chunks '
      'the padded IN-list spans',
      (scenario) async {
        await _withFreshInboundQueue((freshDb, freshQueue) async {
          // Seed one abandoned row per distinct slot.
          final queueIdBySlotIndex = <int, int>{};
          for (var index = 0; index < scenario.seededSlots.length; index++) {
            await freshQueue.enqueueLive(
              _buildSyncEvent(
                eventId: scenario.eventIdFor(index),
                roomId: roomA,
                originTsMs: 4000 + index,
                content: <String, dynamic>{
                  'msgtype': syncMessageType,
                  'jsonPath': scenario.seededPath(index),
                },
              ),
            );
          }
          final indexByEventId = <String, int>{
            for (var index = 0; index < scenario.seededSlots.length; index++)
              scenario.eventIdFor(index): index,
          };
          final batch = await freshQueue.peekBatchReady(
            maxBatch: scenario.seededSlots.length,
          );
          for (final entry in batch) {
            queueIdBySlotIndex[indexByEventId[entry.eventId]!] = entry.queueId;
            await freshQueue.markSkipped(
              entry,
              reason: 'pendingAttachmentTimeout',
            );
          }

          final expectedIndices = scenario.requestedSeededIndices;
          final resurrected = await freshQueue.resurrectByPaths(
            scenario.requestPaths(),
          );

          // Count invariant: exactly the requested-and-seeded rows flip,
          // identical to the union of single-path resurrectByPaths calls, no
          // matter how many chunks the padding forced.
          expect(resurrected, expectedIndices.length);

          final stats = await freshQueue.stats();
          expect(stats.total, expectedIndices.length);
          expect(
            stats.abandoned,
            scenario.seededSlots.length - expectedIndices.length,
          );

          // Per-row invariant: requested rows are enqueued, the rest stay
          // abandoned — chunking never resurrects a non-requested path.
          for (var index = 0; index < scenario.seededSlots.length; index++) {
            final queueId = queueIdBySlotIndex[index]!;
            final row = await (freshDb.select(
              freshDb.inboundEventQueue,
            )..where((t) => t.queueId.equals(queueId))).getSingle();
            expect(
              row.status,
              expectedIndices.contains(index) ? 'enqueued' : 'abandoned',
            );
          }
        });
      },
      tags: 'glados',
    );

    glados.Glados(
      glados.any.batchAccountingScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'enqueueBatch generated accounting partitions every input event',
      (scenario) async {
        await _withFreshInboundQueue((db, queue) async {
          final result = await queue.enqueueBatch(
            [
              for (final row in scenario.rows)
                _buildGeneratedBatchEvent(row, roomId: roomA),
            ],
            producer: InboundEventProducer.live,
          );
          final expected = scenario.expected();

          expect(
            result.accepted +
                result.duplicatesDropped +
                result.filteredOutByType +
                result.deferredPendingDecryption,
            scenario.rows.length,
          );
          expect(result.accepted, expected.acceptedByEventId.length);
          expect(result.duplicatesDropped, expected.duplicates);
          expect(result.filteredOutByType, expected.filtered);
          expect(result.deferredPendingDecryption, expected.deferred);

          final stored = await db.select(db.inboundEventQueue).get();
          expect(stored, hasLength(expected.acceptedByEventId.length));
          for (final row in stored) {
            final expectedRow = expected.acceptedByEventId[row.eventId]!;
            expect(row.originTs, expectedRow.originTsMs);
            expect(row.jsonPath, expectedRow.jsonPath);
          }
        });
      },
      tags: 'glados',
    );
  });

  group('InboundQueueEntry.toEvent', () {
    test(
      'materialises the stored rawJson into an Event against the given '
      'room so the worker-side apply path has the SDK object it needs',
      () async {
        final room = MockRoom();
        when(() => room.id).thenReturn(const RoomId(roomA));
        final original = MockEvent();
        final content = <String, dynamic>{'msgtype': syncMessageType};
        when(() => original.eventId).thenReturn(const EventId(r'$mat'));
        when(() => original.roomId).thenReturn(const RoomId(roomA));
        when(() => original.type).thenReturn(EventTypes.Message);
        when(() => original.content).thenReturn(content);
        when(() => original.text).thenReturn('stub');
        when(
          () => original.originServerTs,
        ).thenReturn(DateTime.fromMillisecondsSinceEpoch(4242));
        when(original.toJson).thenReturn(<String, dynamic>{
          'event_id': r'$mat',
          'room_id': roomA,
          'origin_server_ts': 4242,
          'type': EventTypes.Message,
          // Event.fromJson requires a non-null sender field.
          'sender': '@alice:example.org',
          'content': content,
        });
        await queue.enqueueLive(original);
        final batch = await queue.peekBatchReady();
        final rehydrated = batch.single.toEnvelope();
        expect(rehydrated.eventId, r'$mat');
        expect(rehydrated.roomId, roomA);
        expect(
          rehydrated.originServerTs.millisecondsSinceEpoch,
          4242,
        );
        expect(rehydrated.senderId, '@alice:example.org');
      },
    );
  });

  group('commitApplied (F2 + F5)', () {
    test('deletes row and advances marker on newer timestamp', () async {
      await queue.enqueueLive(
        _buildSyncEvent(eventId: r'$a', roomId: roomA, originTsMs: 1000),
      );
      final batch = await queue.peekBatchReady();
      await queue.commitApplied(batch.single);
      final stats = await queue.stats();
      expect(stats.total, 0);
      final marker = await (db.select(
        db.queueMarkers,
      )..where((t) => t.roomId.equals(roomA))).getSingle();
      expect(marker.lastAppliedEventId, r'$a');
      expect(marker.lastAppliedTs, 1000);
      expect(marker.lastAppliedCommitSeq, 1);
    });

    test(
      'does not regress marker on out-of-order apply (F2)',
      () async {
        // Apply a newer event first, then an older one (live + bridge race).
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$newer', roomId: roomA, originTsMs: 5000),
        );
        final firstBatch = await queue.peekBatchReady();
        await queue.commitApplied(firstBatch.single);

        await queue.enqueueBatch(
          [
            _buildSyncEvent(
              eventId: r'$older',
              roomId: roomA,
              originTsMs: 1000,
            ),
          ],
          producer: InboundEventProducer.bridge,
        );
        final secondBatch = await queue.peekBatchReady();
        await queue.commitApplied(secondBatch.single);

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingle();
        expect(marker.lastAppliedEventId, r'$newer');
        expect(marker.lastAppliedTs, 5000);
        // _advanceMarkerIfNewer leaves lastAppliedCommitSeq untouched
        // when the monotonic guard rejects the candidate, so the
        // counter reflects only the first (newer) commit.
        expect(marker.lastAppliedCommitSeq, 1);
      },
    );

    test(
      'non-durable (placeholder) eventId does not overwrite last_applied_event_id',
      () async {
        // First commit a server-assigned event.
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$real', roomId: roomA, originTsMs: 1000),
        );
        final first = await queue.peekBatchReady();
        await queue.commitApplied(first.single);

        // Then a placeholder-id event with a newer timestamp.
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: 'lotti-placeholder-42',
            roomId: roomA,
            originTsMs: 2000,
          ),
        );
        final second = await queue.peekBatchReady();
        await queue.commitApplied(second.single);

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingle();
        // Timestamp advances...
        expect(marker.lastAppliedTs, 2000);
        // ...but last_applied_event_id keeps the durable server id.
        expect(marker.lastAppliedEventId, r'$real');
      },
    );
  });

  group('markSkipped', () {
    test(
      'advances the per-room marker past the skipped event so a poison '
      'event cannot be refetched indefinitely',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$poison', roomId: roomA, originTsMs: 7000),
        );
        final batch = await queue.peekBatchReady();
        final entry = batch.single;

        await queue.markSkipped(entry, reason: 'permanentSkip');

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingle();
        expect(marker.lastAppliedEventId, r'$poison');
        expect(marker.lastAppliedTs, 7000);
        // Row is gone too.
        final stats = await queue.stats();
        expect(stats.total, 0);
      },
    );

    test(
      'does not regress the marker when the skipped event is older than '
      'the stored marker',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$newer', roomId: roomA, originTsMs: 5000),
        );
        final firstBatch = await queue.peekBatchReady();
        await queue.commitApplied(firstBatch.single);

        await queue.enqueueBatch(
          [
            _buildSyncEvent(
              eventId: r'$old',
              roomId: roomA,
              originTsMs: 1000,
            ),
          ],
          producer: InboundEventProducer.bridge,
        );
        final secondBatch = await queue.peekBatchReady();
        await queue.markSkipped(secondBatch.single, reason: 'permanentSkip');

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingle();
        // Marker must still point at the newer event.
        expect(marker.lastAppliedEventId, r'$newer');
        expect(marker.lastAppliedTs, 5000);
      },
    );
  });

  group('scheduleRetry', () {
    test(
      'bumps attempts, pushes nextDueAt, releases lease',
      () async {
        final frozen = DateTime.fromMillisecondsSinceEpoch(100_000);
        await withClock(Clock.fixed(frozen), () async {
          await queue.enqueueLive(
            _buildSyncEvent(eventId: r'$r1', roomId: roomA, originTsMs: 1),
          );
          final batch = await queue.peekBatchReady();
          final entry = batch.single;
          await queue.scheduleRetry(
            entry,
            const Duration(seconds: 3),
            reason: RetryReason.retriable,
          );
          final row = await (db.select(
            db.inboundEventQueue,
          )..where((t) => t.queueId.equals(entry.queueId))).getSingle();
          expect(row.attempts, 1);
          expect(
            row.nextDueAt,
            frozen.millisecondsSinceEpoch + 3000,
          );
          expect(row.leaseUntil, 0);
        });
      },
    );

    test(
      'counts descriptor retries separately from every other reason',
      () async {
        await withClock(Clock.fixed(DateTime(2024)), () async {
          await queue.enqueueLive(
            _buildSyncEvent(eventId: r'$d1', roomId: roomA, originTsMs: 1),
          );
          Future<InboundEventQueueItem> retry(RetryReason reason) async {
            final entry = InboundQueueEntry.fromRow(
              await db.select(db.inboundEventQueue).getSingle(),
            );
            await queue.scheduleRetry(entry, Duration.zero, reason: reason);
            return db.select(db.inboundEventQueue).getSingle();
          }

          var row = await retry(RetryReason.pendingDescriptor);
          expect((row.attempts, row.descriptorAttempts), (1, 1));
          row = await retry(RetryReason.retriable);
          expect((row.attempts, row.descriptorAttempts), (2, 1));
          row = await retry(RetryReason.pendingBarrier);
          expect((row.attempts, row.descriptorAttempts), (3, 1));
          row = await retry(RetryReason.pendingDescriptor);
          expect((row.attempts, row.descriptorAttempts), (4, 2));
        });
      },
    );
  });

  group('pruneStrandedEntries (F6)', () {
    test('deletes rows whose roomId does not match the current room', () async {
      await queue.enqueueLive(
        _buildSyncEvent(eventId: r'$a', roomId: roomA, originTsMs: 1),
      );
      await queue.enqueueLive(
        _buildSyncEvent(eventId: r'$b', roomId: roomB, originTsMs: 2),
      );
      final removed = await queue.pruneStrandedEntries(roomA);
      expect(removed, 1);
      final stats = await queue.stats();
      expect(stats.total, 1);
    });

    test(
      'planner uses the active status/room partial index for stranded-room '
      'maintenance',
      () async {
        await queue.enqueueBatch(
          [
            for (var i = 0; i < 200; i++)
              _buildSyncEvent(
                eventId: '\$stranded-plan-$i',
                roomId: i.isEven ? roomA : roomB,
                originTsMs: 1000 + i,
              ),
          ],
          producer: InboundEventProducer.live,
        );
        await db.customStatement('ANALYZE');

        final planRows = await db
            .customSelect(
              'EXPLAIN QUERY PLAN '
              'UPDATE inbound_event_queue '
              "SET status = 'abandoned', "
              '    abandoned_at = 0, '
              "    last_error_reason = 'strandedRoom', "
              '    lease_until = 0 '
              'WHERE room_id != ? '
              "  AND status IN ('enqueued', 'leased', 'retrying')",
              variables: [Variable.withString(roomA)],
            )
            .get();
        final plan = planRows.map((row) => row.data.toString()).join('\n');

        expect(
          plan,
          contains('idx_inbound_event_queue_active_status_room'),
          reason:
              'the stranded-room UPDATE should scan only active queue rows '
              'instead of walking the full applied/abandoned ledger',
        );
      },
    );
  });

  group('depthChanges', () {
    test(
      'emits after enqueue, commit, and prune — all three paths hit the '
      'depth stream so the worker wakes on any queue-level change',
      () async {
        final depths = <int>[];
        final sub = queue.depthChanges.listen((s) => depths.add(s.total));

        // Enqueue: depth should rise to >= 1.
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$depth',
            roomId: roomA,
            originTsMs: 1,
          ),
        );
        // Commit: depth drops back to 0.
        final batch = await queue.peekBatchReady();
        await queue.commitApplied(batch.single);

        // Re-populate with a cross-room entry so prune has something
        // to delete and the prune-triggered emission is observable.
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$stranded',
            roomId: roomB,
            originTsMs: 2,
          ),
        );
        final pruned = await queue.pruneStrandedEntries(roomA);
        expect(pruned, 1);

        // Pump microtasks so the fire-and-forget `_emitDepth` futures
        // complete before we inspect the depth history.
        await pumpEventQueue();
        await sub.cancel();
        expect(depths, isNotEmpty);
        expect(depths.last, 0);
        // We expect at least three emissions: enqueue, commit, prune.
        expect(depths.length, greaterThanOrEqualTo(3));
      },
    );

    test(
      'scheduleRetry emits a depth signal so subscribers waiting on '
      'leased→retrying transitions wake up without polling',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$retry', roomId: roomA, originTsMs: 1),
        );
        final batch = await queue.peekBatchReady();
        // Drain the enqueue emission so the assertion below isolates the
        // signal triggered by scheduleRetry alone.
        await pumpEventQueue();

        var signalCount = 0;
        final sub = queue.depthChanges.listen((_) => signalCount++);

        await queue.scheduleRetry(
          batch.single,
          const Duration(seconds: 30),
          reason: RetryReason.pendingAttachment,
        );
        await pumpEventQueue();
        await sub.cancel();

        // The depth signal itself does not carry the retrying count, so
        // assert that a signal fired and that stats() now reflects the
        // transition — together that is the contract the worker pipeline
        // relies on (signal-then-poll).
        expect(signalCount, greaterThanOrEqualTo(1));
        final stats = await queue.stats();
        expect(stats.retrying, 1);
      },
    );
  });

  group('ledger lifecycle (v13)', () {
    // Helper that reads the raw `status` column for a queue row so tests
    // assert against the persisted state rather than inferring through
    // peek filters.
    Future<String?> statusOf(int queueId) async {
      final row = await (db.select(
        db.inboundEventQueue,
      )..where((t) => t.queueId.equals(queueId))).getSingleOrNull();
      return row?.status;
    }

    test(
      'commitApplied flips the row to status=applied, keeps it in the '
      'table for the ledger, and advances the marker',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$a', roomId: roomA, originTsMs: 100),
        );
        final batch = await queue.peekBatchReady();
        expect(batch, hasLength(1));
        expect(await statusOf(batch.first.queueId), 'leased');

        await queue.commitApplied(batch.first);
        expect(await statusOf(batch.first.queueId), 'applied');

        // Row is retained in the ledger so diagnostics + replay paths
        // can read it later.
        final rows = await db.select(db.inboundEventQueue).get();
        expect(rows, hasLength(1));

        final stats = await queue.stats();
        expect(stats.total, 0); // no active rows
        expect(stats.applied, 1);
        expect(stats.abandoned, 0);

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingleOrNull();
        expect(marker?.lastAppliedTs, 100);
      },
    );

    test(
      'markSkipped flips the row to status=abandoned and preserves it '
      '— the marker advances normally because the clamp ignores the '
      'abandoned row (forward progress is not held hostage by a '
      'single failing event)',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$poison', roomId: roomA, originTsMs: 50),
        );
        final batch = await queue.peekBatchReady();
        await queue.markSkipped(batch.first, reason: 'maxAttempts(retriable)');

        expect(await statusOf(batch.first.queueId), 'abandoned');

        // A subsequent successful commit for a NEWER row advances the
        // marker past the abandoned timestamp — the canonical "don't
        // stall on poison" invariant.
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$b', roomId: roomA, originTsMs: 200),
        );
        final next = await queue.peekBatchReady();
        await queue.commitApplied(next.first);

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingleOrNull();
        expect(marker?.lastAppliedTs, 200);

        final stats = await queue.stats();
        expect(stats.abandoned, 1);
        expect(stats.applied, 1);
      },
    );

    test(
      'the marker clamp pins forward progress behind an older row that '
      'is still in-flight (enqueued/leased/retrying) — the exact '
      'invariant that makes backfill self-healing for rows we have '
      'not yet given up on',
      () async {
        // Older row first; will remain enqueued.
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$old', roomId: roomA, originTsMs: 10),
        );
        // Newer row applies successfully.
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$new', roomId: roomA, originTsMs: 100),
        );
        // Peek + commit only the newer one (filter by eventId).
        final batch = await queue.peekBatchReady();
        final newer = batch.firstWhere((e) => e.eventId == r'$new');
        await queue.commitApplied(newer);

        final marker = await (db.select(
          db.queueMarkers,
        )..where((t) => t.roomId.equals(roomA))).getSingleOrNull();
        // Clamped to oldestActive (10) − 1 = 9 rather than 100.
        expect(marker?.lastAppliedTs, 9);
      },
    );

    test(
      'resurrectByPaths flips abandoned rows whose json_path matches '
      'back to enqueued and re-zeroes attempts so the worker picks '
      'them up immediately on the next drain cycle',
      () async {
        const path = '/audio/2026-04-21/foo.m4a.json';
        final event = _buildSyncEvent(
          eventId: r'$waitsForAudio',
          roomId: roomA,
          originTsMs: 500,
          content: <String, dynamic>{
            'msgtype': syncMessageType,
            'jsonPath': path,
          },
        );
        await queue.enqueueLive(event);
        final batch = await queue.peekBatchReady();
        await queue.scheduleRetry(
          batch.first,
          Duration.zero,
          reason: RetryReason.pendingDescriptor,
        );
        await queue.markSkipped(
          InboundQueueEntry.fromRow(
            await (db.select(
              db.inboundEventQueue,
            )..where((t) => t.queueId.equals(batch.first.queueId))).getSingle(),
          ),
          reason: 'maxAttempts(pendingAttachment)',
        );
        expect(await statusOf(batch.first.queueId), 'abandoned');

        final resurrected = await queue.resurrectByPaths([path]);
        expect(resurrected, 1);
        expect(await statusOf(batch.first.queueId), 'enqueued');

        final row = await (db.select(
          db.inboundEventQueue,
        )..where((t) => t.queueId.equals(batch.first.queueId))).getSingle();
        expect(row.attempts, 0);
        expect(row.descriptorAttempts, 0);
        expect(row.nextDueAt, 0);
        expect(row.lastErrorReason, isNull);
        expect(row.abandonedAt, isNull);
        expect(row.resurrectionCount, 1);
      },
    );

    test(
      'resurrection resets enqueued_at so pendingAttachment retries '
      'on the resurrected row get a fresh wall-clock deadline window',
      () async {
        const path = '/audio/2026-04-21/late.m4a.json';
        final original = DateTime(2026, 4, 21, 12);
        final resurrectAt = original.add(const Duration(hours: 2));

        // Enqueue at t=0 and abandon — anchors enqueuedAt to `original`.
        final batch = await withClock(Clock(() => original), () async {
          await queue.enqueueLive(
            _buildSyncEvent(
              eventId: r'$lateAudio',
              roomId: roomA,
              originTsMs: 700,
              content: <String, dynamic>{
                'msgtype': syncMessageType,
                'jsonPath': path,
              },
            ),
          );
          final pending = await queue.peekBatchReady();
          await queue.markSkipped(
            pending.first,
            reason: 'pendingAttachmentTimeout',
          );
          return pending;
        });

        final originalRow = await (db.select(
          db.inboundEventQueue,
        )..where((t) => t.queueId.equals(batch.first.queueId))).getSingle();
        expect(originalRow.enqueuedAt, original.millisecondsSinceEpoch);

        // Resurrect 2 hours later — the elapsed grace window measured
        // from the original enqueueAt would already exceed the worker's
        // 10-minute deadline, so the row must adopt the resurrection
        // timestamp instead.
        await withClock(Clock(() => resurrectAt), () async {
          final resurrected = await queue.resurrectByPaths([path]);
          expect(resurrected, 1);
        });

        final resurrectedRow = await (db.select(
          db.inboundEventQueue,
        )..where((t) => t.queueId.equals(batch.first.queueId))).getSingle();
        expect(resurrectedRow.enqueuedAt, resurrectAt.millisecondsSinceEpoch);
        expect(resurrectedRow.resurrectionCount, 1);
      },
    );

    test(
      'resurrectByPaths respects the hard cap so a poison row that '
      'keeps failing to apply cannot thrash the worker forever',
      () async {
        const path = '/audio/2026-04-21/poison.m4a.json';
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$poisonAudio',
            roomId: roomA,
            originTsMs: 600,
            content: <String, dynamic>{
              'msgtype': syncMessageType,
              'jsonPath': path,
            },
          ),
        );
        final batch = await queue.peekBatchReady();
        await queue.markSkipped(batch.first, reason: 'maxAttempts');

        // Simulate the row hitting the cap already.
        await (db.update(
          db.inboundEventQueue,
        )..where((t) => t.queueId.equals(batch.first.queueId))).write(
          const InboundEventQueueCompanion(resurrectionCount: Value(50)),
        );

        final resurrected = await queue.resurrectByPaths([path]);
        expect(resurrected, 0);
        expect(await statusOf(batch.first.queueId), 'abandoned');
      },
    );

    test(
      'resurrectByPaths flips every abandoned row whose json_path '
      'is in the supplied set back to enqueued in a single SELECT + '
      'UPDATE round-trip — folds a burst of pathRecorded events into '
      'one DB call instead of N independent transactions',
      () async {
        const pathA = '/audio/2026-04-21/foo.m4a.json';
        const pathB = '/images/2026-04-21/bar.jpg.json';
        const pathC = '/audio/2026-04-21/baz.m4a.json';

        Future<int> abandonWithPath(String eventId, String path, int ts) async {
          await queue.enqueueLive(
            _buildSyncEvent(
              eventId: eventId,
              roomId: roomA,
              originTsMs: ts,
              content: <String, dynamic>{
                'msgtype': syncMessageType,
                'jsonPath': path,
              },
            ),
          );
          final batch = await queue.peekBatchReady();
          final target = batch.firstWhere((b) => b.eventId == eventId);
          await queue.markSkipped(
            target,
            reason: 'maxAttempts(pendingAttachment)',
          );
          return target.queueId;
        }

        final idA = await abandonWithPath(r'$a', pathA, 100);
        final idB = await abandonWithPath(r'$b', pathB, 200);
        final idC = await abandonWithPath(r'$c', pathC, 300);

        // Bulk call flips both pathA and pathB rows but leaves pathC
        // untouched, mirroring how a debounced burst from
        // `pathRecorded` should fan into one DB call rather than
        // three independent SELECT + UPDATE pairs.
        final resurrected = await queue.resurrectByPaths({pathA, pathB});
        expect(resurrected, 2);
        expect(await statusOf(idA), 'enqueued');
        expect(await statusOf(idB), 'enqueued');
        expect(await statusOf(idC), 'abandoned');
      },
    );

    test(
      'resurrectByPaths returns 0 on an empty set without touching the '
      'database — the debouncer drains a no-op tick when no path '
      'has been seen since the last flush',
      () async {
        final count = await queue.resurrectByPaths(const <String>{});
        expect(count, 0);
      },
    );

    test(
      'resurrectByPaths deduplicates the input set so a caller passing '
      'the same path twice never inflates the IN-list',
      () async {
        const path = '/audio/2026-04-21/dup.m4a.json';
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$dup',
            roomId: roomA,
            originTsMs: 500,
            content: <String, dynamic>{
              'msgtype': syncMessageType,
              'jsonPath': path,
            },
          ),
        );
        final batch = await queue.peekBatchReady();
        await queue.markSkipped(batch.first, reason: 'pendingAttachment');

        final resurrected = await queue.resurrectByPaths([path, path, path]);
        expect(resurrected, 1);
        expect(await statusOf(batch.first.queueId), 'enqueued');
      },
    );

    test(
      'resurrectByPaths chunks the IN-list past 900 entries so a very '
      'large catch-up batch (initial sync downloading thousands of '
      'attachments) cannot trip SQLite SQLITE_MAX_VARIABLE_NUMBER '
      '(default 999)',
      () async {
        const realPath = '/audio/2026-04-21/real.m4a.json';
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$real',
            roomId: roomA,
            originTsMs: 500,
            content: <String, dynamic>{
              'msgtype': syncMessageType,
              'jsonPath': realPath,
            },
          ),
        );
        final batch = await queue.peekBatchReady();
        await queue.markSkipped(batch.first, reason: 'pendingAttachment');

        // 1 800 synthetic paths = two full chunks at the 900-cap, plus
        // one real path embedded so we can confirm the row actually
        // flips. The crucial guard is that the call completes — a
        // pre-chunking version would raise SqliteException.
        final manyPaths = <String>[
          for (var i = 0; i < 1800; i++) '/synthetic/$i.json',
          realPath,
        ];

        final resurrected = await queue.resurrectByPaths(manyPaths);
        expect(resurrected, 1);
        expect(await statusOf(batch.first.queueId), 'enqueued');
      },
    );

    test(
      'resurrectAll flips every abandoned row under the hard cap back '
      'to enqueued — the "Retry all" Sync-Settings action',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$a', roomId: roomA, originTsMs: 10),
        );
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$b', roomId: roomA, originTsMs: 20),
        );
        final batch = await queue.peekBatchReady();
        for (final entry in batch) {
          await queue.markSkipped(entry, reason: 'user');
        }
        final resurrected = await queue.resurrectAll();
        expect(resurrected, 2);
        for (final entry in batch) {
          expect(await statusOf(entry.queueId), 'enqueued');
        }
      },
    );

    test(
      'resurrectByReason targets only abandoned rows whose last '
      'retry reason matches — the coordinator calls this on every '
      'journal update to un-park missingBase rows',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$needsBase',
            roomId: roomA,
            originTsMs: 10,
          ),
        );
        await queue.enqueueLive(
          _buildSyncEvent(
            eventId: r'$needsAudio',
            roomId: roomA,
            originTsMs: 20,
          ),
        );
        final batch = await queue.peekBatchReady();
        final needsBase = batch.firstWhere((e) => e.eventId == r'$needsBase');
        final needsAudio = batch.firstWhere((e) => e.eventId == r'$needsAudio');
        await queue.markSkipped(needsBase, reason: 'missingBase');
        await queue.markSkipped(
          needsAudio,
          reason: 'maxAttempts(pendingAttachment)',
        );

        final resurrected = await queue.resurrectByReason('missingBase');
        expect(resurrected, 1);
        expect(await statusOf(needsBase.queueId), 'enqueued');
        expect(await statusOf(needsAudio.queueId), 'abandoned');
      },
    );

    test(
      'pruneStrandedEntries abandons stray rooms instead of deleting, '
      'so the ledger retains them for diagnostics while the worker no '
      'longer sees them as drainable',
      () async {
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$keep', roomId: roomA, originTsMs: 1),
        );
        await queue.enqueueLive(
          _buildSyncEvent(eventId: r'$strand', roomId: roomB, originTsMs: 2),
        );
        final moved = await queue.pruneStrandedEntries(roomA);
        expect(moved, 1);

        final strandedRow = await (db.select(
          db.inboundEventQueue,
        )..where((t) => t.eventId.equals(r'$strand'))).getSingle();
        expect(strandedRow.status, 'abandoned');
        expect(strandedRow.lastErrorReason, 'strandedRoom');

        final stats = await queue.stats();
        expect(stats.total, 1);
        expect(stats.abandoned, 1);
      },
    );
  });
}
