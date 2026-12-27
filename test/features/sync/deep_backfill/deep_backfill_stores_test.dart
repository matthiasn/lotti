import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart' as model;
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/notifications_db.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai_consumption/database/consumption_database.dart';
import 'package:lotti/features/ai_consumption/repository/consumption_repository.dart';
import 'package:lotti/features/sync/deep_backfill/deep_backfill_stores.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../ai_consumption/test_utils.dart';

final _date = DateTime(2024, 3, 15);

void main() {
  late MockOutboxService outbox;

  List<SyncMessage> enqueued() => [
    ...verify(
      () => outbox.enqueueMessage(captureAny()),
    ).captured.cast<SyncMessage>(),
  ];

  setUpAll(registerAllFallbackValues);

  setUp(() {
    outbox = MockOutboxService();
    when(() => outbox.enqueueMessage(any())).thenAnswer((_) async {});
    when(
      () => outbox.enqueueNotification(
        any(),
        originatingHostId: any(named: 'originatingHostId'),
        rethrowFailure: any(named: 'rethrowFailure'),
      ),
    ).thenAnswer((_) async {});
  });

  group('JournalDeepBackfillStore', () {
    late JournalDb db;
    late Directory documents;
    late JournalDeepBackfillStore store;

    JournalEntity entry(String id, VectorClock clock, {bool deleted = false}) =>
        testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(
            id: id,
            vectorClock: clock,
            deletedAt: deleted ? _date : null,
          ),
        );

    Future<void> addConflict(JournalEntity version, {bool resolved = false}) =>
        db.addConflict(
          Conflict(
            id: version.meta.id,
            versionKey: version.meta.vectorClock!.canonicalKey,
            createdAt: _date,
            updatedAt: _date,
            serialized: jsonEncode(version.toJson()),
            schemaVersion: 0,
            status:
                (resolved ? ConflictStatus.resolved : ConflictStatus.unresolved)
                    .index,
          ),
        );

    setUp(() async {
      db = JournalDb(inMemoryDatabase: true);
      documents = Directory.systemTemp.createTempSync('deep_backfill_stores');
      store = JournalDeepBackfillStore(
        journalDb: db,
        outboxService: outbox,
        documentsDirectory: documents,
      );
      await db.upsertJournalDbEntity(
        toDbEntity(entry('a', const VectorClock({'h': 1}))),
      );
      await db.upsertJournalDbEntity(
        toDbEntity(entry('b', const VectorClock({'h': 2}), deleted: true)),
      );
    });

    tearDown(() async {
      await db.close();
      documents.deleteSync(recursive: true);
    });

    test('advertises rows by their meta clock, deletions included', () async {
      expect(store.payloadType, SyncSequencePayloadType.journalEntity);
      expect(await store.count(), 2);
      expect(await store.page(after: null, limit: 10), [
        (id: 'a', clock: const VectorClock({'h': 1}), agentIds: null),
        (id: 'b', clock: const VectorClock({'h': 2}), agentIds: null),
      ]);
      expect(await store.range(start: 'b', end: null), {
        'b': const VectorClock({'h': 2}),
      });
    });

    test('reads the file size of each live image and audio entry in the '
        'range, 0 for a missing file, and makes no claim for a deletion, an '
        'entry without media or a file the server would not take', () async {
      final date = DateTime.utc(2024);
      Metadata meta(String id, {bool deleted = false}) => Metadata(
        id: id,
        createdAt: date,
        updatedAt: date,
        dateFrom: date,
        dateTo: date,
        vectorClock: const VectorClock({'h': 1}),
        deletedAt: deleted ? date : null,
      );
      JournalEntity image(String id, {bool deleted = false}) => JournalImage(
        meta: meta(id, deleted: deleted),
        data: ImageData(
          capturedAt: date,
          imageId: 'img-$id',
          imageFile: '$id.jpg',
          imageDirectory: '/images/2024-01-01/',
        ),
      );
      JournalEntity video(String id) => JournalVideo(
        meta: meta(id),
        data: VideoData(
          capturedAt: date,
          videoFile: '$id.mp4',
          videoDirectory: '/videos/2024-01-01/',
        ),
      );
      JournalEntity audio(String id) => JournalAudio(
        meta: meta(id),
        data: AudioData(
          dateFrom: date,
          dateTo: date,
          audioFile: '$id.aac',
          audioDirectory: '/audio/2024-01-01/',
          duration: const Duration(seconds: 2),
        ),
      );
      void writeFile(String relativePath, int bytes) =>
          File('${documents.path}$relativePath')
            ..createSync(recursive: true)
            ..writeAsBytesSync(List<int>.filled(bytes, 1));

      for (final entity in [
        image('m1'),
        image('m2'),
        image('m3', deleted: true),
        audio('m4'),
        video('m5'),
        video('m6'),
        image('z9'),
      ]) {
        await db.upsertJournalDbEntity(toDbEntity(entity));
      }
      writeFile('/images/2024-01-01/m1.jpg', 5);
      writeFile('/images/2024-01-01/m3.jpg', 7);
      writeFile('/audio/2024-01-01/m4.aac', 9);
      writeFile('/videos/2024-01-01/m5.mp4', 11);
      writeFile('/videos/2024-01-01/m6.mp4', 13);
      writeFile(staysHereMarkerPath('/videos/2024-01-01/m6.mp4'), 1);
      writeFile('/images/2024-01-01/z9.jpg', 3);

      // 'a' and 'b' (setUp) are text entries: no media. 'z9' lies past the
      // range's end.
      expect(await store.mediaSizes(start: null, end: 'n'), {
        'm1': 5,
        'm2': 0,
        'm4': 9,
        'm5': 11,
      });
    });

    test('reads only open conflicts, in the range', () async {
      await addConflict(entry('a', const VectorClock({'o': 1})));
      await addConflict(
        entry('a', const VectorClock({'o': 2})),
        resolved: true,
      );
      await addConflict(entry('b', const VectorClock({'o': 3})));

      expect(await store.openConflicts(start: null, end: 'b'), {
        'a': [
          const VectorClock({'o': 1}),
        ],
      });
    });

    test('resends each row and every open conflict version of it, with '
        'media only where asked, and skips unknown ids', () async {
      await addConflict(entry('a', const VectorClock({'o': 1})));

      final sent = await store.enqueueCurrent(
        {'a', 'b', 'unknown'},
        withMedia: {'b'},
      );

      expect(sent, 2);
      final messages = enqueued().cast<SyncJournalEntity>();
      expect(
        messages.map((m) => (m.id, m.vectorClock, m.includeAttachments)),
        unorderedEquals([
          ('a', const VectorClock({'h': 1}), false),
          ('a', const VectorClock({'o': 1}), false),
          ('b', const VectorClock({'h': 2}), true),
        ]),
      );
      expect(
        messages.every((m) => m.status == SyncEntryStatus.update),
        isTrue,
      );
    });

    test(
      'knows of no deleted agents: journal entries belong to none',
      () async {
        expect(await store.deletedAgentsAmong(['agent-1']), isEmpty);
      },
    );

    test('resends nothing for no ids', () async {
      expect(await store.enqueueCurrent({}, withMedia: {}), 0);
      verifyNever(() => outbox.enqueueMessage(any()));
    });
  });

  group('entryLinkDeepBackfillStore', () {
    late JournalDb db;

    setUp(() async {
      db = JournalDb(inMemoryDatabase: true);
      await db.upsertEntryLink(
        EntryLink.basic(
          id: 'link-1',
          fromId: 'from',
          toId: 'to',
          createdAt: _date,
          updatedAt: _date,
          vectorClock: const VectorClock({'h': 4}),
          deletedAt: _date,
        ),
      );
    });

    tearDown(() => db.close());

    test('advertises links, removals included, and resends them as entry '
        'links', () async {
      final store = entryLinkDeepBackfillStore(
        journalDb: db,
        outboxService: outbox,
      );

      expect(store.payloadType, SyncSequencePayloadType.entryLink);
      expect(await store.range(start: null, end: null), {
        'link-1': const VectorClock({'h': 4}),
      });
      // Links carry no files: a round never compares media for them.
      expect(await store.mediaSizes(start: null, end: null), isEmpty);
      expect(await store.enqueueCurrent({'link-1'}, withMedia: {}), 1);
      final message = enqueued().single as SyncEntryLink;
      expect(message.entryLink.id, 'link-1');
      expect(message.entryLink.deletedAt, _date);
      expect(message.status, SyncEntryStatus.update);
    });

    test(
      'a version that lost its triple is advertised by its own clock and '
      'resent, so a peer is not asked for it every round (ADR 0128)',
      () async {
        final store = entryLinkDeepBackfillStore(
          journalDb: db,
          outboxService: outbox,
        );
        await db.upsertEntryLink(
          EntryLink.basic(
            id: 'loser',
            fromId: 'a',
            toId: 'b',
            createdAt: _date,
            updatedAt: _date,
            vectorClock: const VectorClock({'h': 1}),
          ),
        );
        await db.upsertEntryLink(
          EntryLink.basic(
            id: 'winner',
            fromId: 'a',
            toId: 'b',
            createdAt: _date,
            updatedAt: _date.add(const Duration(minutes: 1)),
            vectorClock: const VectorClock({'h': 2}),
          ),
        );

        expect(await store.range(start: null, end: null), {
          'link-1': const VectorClock({'h': 4}),
          'loser': const VectorClock({'h': 1}),
          'winner': const VectorClock({'h': 2}),
        });
        expect(await store.count(), 3);
        expect(await store.enqueueCurrent({'loser'}, withMedia: {}), 1);
        final message = enqueued().single as SyncEntryLink;
        expect(message.entryLink.id, 'loser');
        expect(message.entryLink.vectorClock, const VectorClock({'h': 1}));
      },
    );

    test('each store reports writes to its own table only, though both '
        'share the journal database', () async {
      final links = entryLinkDeepBackfillStore(
        journalDb: db,
        outboxService: outbox,
      );
      final entries = JournalDeepBackfillStore(
        journalDb: db,
        outboxService: outbox,
        documentsDirectory: Directory.systemTemp,
      );
      var linkChanges = 0;
      var entryChanges = 0;
      final subscriptions = [
        links.changes.listen((_) => linkChanges++),
        entries.changes.listen((_) => entryChanges++),
      ];
      addTearDown(() async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      });

      await db.upsertEntryLink(
        EntryLink.basic(
          id: 'link-2',
          fromId: 'from',
          toId: 'to',
          createdAt: _date,
          updatedAt: _date,
          vectorClock: const VectorClock({'h': 5}),
        ),
      );
      await pumpEventQueue();
      expect((linkChanges, entryChanges), (1, 0));

      await db.upsertJournalDbEntity(toDbEntity(testTextEntry));
      await pumpEventQueue();
      expect((linkChanges, entryChanges), (1, 1));
    });
  });

  group('agent stores', () {
    late AgentDatabase db;
    late AgentRepository repository;

    setUp(() async {
      db = AgentDatabase(inMemoryDatabase: true, background: false);
      repository = AgentRepository(db);
      await repository.upsertEntity(
        AgentDomainEntity.agent(
          id: 'agent-1',
          agentId: 'agent-1',
          kind: 'task_agent',
          displayName: 'Test',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: _date,
          updatedAt: _date,
          vectorClock: const VectorClock({'h': 5}),
        ),
      );
      await repository.upsertLink(
        model.AgentLink.basic(
          id: 'alink-1',
          fromId: 'agent-1',
          toId: 'state-1',
          createdAt: _date,
          updatedAt: _date,
          vectorClock: const VectorClock({'h': 6}),
        ),
      );
    });

    tearDown(() => db.close());

    test('agent entities travel as agent entity messages', () async {
      final store = agentEntityDeepBackfillStore(
        agentDatabase: db,
        outboxService: outbox,
      );

      expect(store.payloadType, SyncSequencePayloadType.agentEntity);
      final row = (await store.page(after: null, limit: 5)).single;
      expect(row.id, 'agent-1');
      expect(row.clock, const VectorClock({'h': 5}));
      expect(row.agentIds, ['agent-1']);
      expect(await store.enqueueCurrent({'agent-1'}, withMedia: {}), 1);
      final message = enqueued().single as SyncAgentEntity;
      expect(message.agentEntity?.id, 'agent-1');
    });

    test('agent links travel as agent link messages', () async {
      final store = agentLinkDeepBackfillStore(
        agentDatabase: db,
        outboxService: outbox,
      );

      expect(store.payloadType, SyncSequencePayloadType.agentLink);
      expect(await store.count(), 1);
      expect(
        (await store.page(after: null, limit: 5)).single.agentIds,
        ['agent-1', 'state-1'],
      );
      expect(await store.enqueueCurrent({'alink-1'}, withMedia: {}), 1);
      final message = enqueued().single as SyncAgentLink;
      expect(message.agentLink?.id, 'alink-1');
      expect(message.agentLink?.vectorClock, const VectorClock({'h': 6}));
    });
  });

  group('deleted agents', () {
    late AgentDatabase db;

    setUp(() => db = AgentDatabase(inMemoryDatabase: true, background: false));
    tearDown(() => db.close());

    test('both agent stores name the agents this device deleted, and only '
        'those', () async {
      await db.recordDeletedAgent('gone', _date, null);
      final stores = [
        agentEntityDeepBackfillStore(agentDatabase: db, outboxService: outbox),
        agentLinkDeepBackfillStore(agentDatabase: db, outboxService: outbox),
      ];

      for (final store in stores) {
        expect(await store.deletedAgentsAmong(['gone', 'live']), {'gone'});
        expect(await store.deletedAgentsAmong(const []), isEmpty);
      }
    });

    test(
      "the agent entity store sends a deleted agent's kept destroyed "
      'identity to an advertiser whose copy is older, and to no other',
      () async {
        final identity = AgentDomainEntity.agent(
          id: 'gone',
          agentId: 'gone',
          kind: 'task_agent',
          displayName: 'Gone',
          lifecycle: AgentLifecycle.destroyed,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: _date,
          updatedAt: _date,
          vectorClock: const VectorClock({'h': 5}),
        );
        await db.recordDeletedAgent('gone', _date, jsonEncode(identity));
        await db.recordDeletedAgent('bare', _date, null);
        final store = agentEntityDeepBackfillStore(
          agentDatabase: db,
          outboxService: outbox,
        );

        expect(
          await store.resendDestroyedAgents({
            'gone': const VectorClock({'h': 3}),
            'bare': const VectorClock({'h': 1}),
            'live': const VectorClock({'h': 1}),
          }),
          1,
        );
        final sent = enqueued().single as SyncAgentEntity;
        expect(sent.agentEntity, identity);

        // An advertiser that holds the destroy, or a newer version, is sent
        // nothing; a clockless copy is older than any destroy, so it is.
        expect(
          await store.resendDestroyedAgents({
            'gone': const VectorClock({'h': 5}),
          }),
          0,
        );
        expect(
          await store.resendDestroyedAgents({
            'gone': const VectorClock({'h': 6}),
          }),
          0,
        );
        expect(await store.resendDestroyedAgents({'gone': null}), 1);
        expect(
          await agentLinkDeepBackfillStore(
            agentDatabase: db,
            outboxService: outbox,
          ).resendDestroyedAgents({
            'gone': const VectorClock({'h': 3}),
          }),
          0,
        );
      },
    );

    test('only the agent entity store knows what retention pruned', () async {
      await db.recordPrunedAgentEntity('pruned', _date);

      expect(
        await agentEntityDeepBackfillStore(
          agentDatabase: db,
          outboxService: outbox,
        ).prunedAmong(['pruned', 'live']),
        {'pruned'},
      );
      expect(
        await agentEntityDeepBackfillStore(
          agentDatabase: db,
          outboxService: outbox,
        ).prunedAmong(const []),
        isEmpty,
      );
      expect(
        await agentLinkDeepBackfillStore(
          agentDatabase: db,
          outboxService: outbox,
        ).prunedAmong(['pruned']),
        isEmpty,
      );
    });

    test('a store with no agents knows of no deleted ones', () async {
      final journalDb = JournalDb(inMemoryDatabase: true);
      addTearDown(journalDb.close);
      final store = entryLinkDeepBackfillStore(
        journalDb: journalDb,
        outboxService: outbox,
      );

      expect(await store.deletedAgentsAmong(['gone']), isEmpty);

      // A store over records that belong to no agent prunes and destroys
      // nothing either.
      final entries = JournalDeepBackfillStore(
        journalDb: journalDb,
        outboxService: outbox,
        documentsDirectory: Directory.systemTemp,
      );
      expect(await entries.prunedAmong(['pruned']), isEmpty);
      expect(
        await entries.resendDestroyedAgents({
          'gone': const VectorClock({'h': 1}),
        }),
        0,
      );
    });
  });

  group('notificationDeepBackfillStore', () {
    late NotificationsDb db;

    setUp(() async {
      db = NotificationsDb(inMemoryDatabase: true, background: false);
      await db.upsertNotification(
        NotificationEntity.taskSuggestion(
          meta: NotificationMeta(
            id: 'n-1',
            createdAt: _date,
            updatedAt: _date,
            scheduledFor: _date,
            deletedAt: _date,
            vectorClock: const VectorClock({'h': 7}),
            originatingHostId: 'h',
          ),
          linkedTaskId: 'task-1',
          suggestionCount: 1,
          title: 'Task reminder',
          body: 'Review this task',
        ),
      );
    });

    tearDown(() => db.close());

    test('reads the clock column and resends the whole notification', () async {
      final store = notificationDeepBackfillStore(
        notificationsDb: db,
        outboxService: outbox,
      );

      expect(store.payloadType, SyncSequencePayloadType.notification);
      expect(await store.range(start: null, end: null), {
        'n-1': const VectorClock({'h': 7}),
      });
      expect(await store.enqueueCurrent({'n-1'}, withMedia: {}), 1);
      final sent =
          verify(
                () => outbox.enqueueNotification(captureAny()),
              ).captured.single
              as NotificationEntity;
      expect(sent.meta.id, 'n-1');
      expect(sent.meta.deletedAt, _date);
    });
  });

  group('consumptionDeepBackfillStore', () {
    late ConsumptionDatabase db;

    setUp(() async {
      db = ConsumptionDatabase(inMemoryDatabase: true);
      await ConsumptionRepository(db).upsertEvent(
        makeConsumptionEvent(
          id: 'c-1',
          vectorClock: const VectorClock({'h': 8}),
        ),
      );
    });

    tearDown(() => db.close());

    test('consumption events travel as consumption event messages', () async {
      final store = consumptionDeepBackfillStore(
        consumptionDatabase: db,
        outboxService: outbox,
      );

      expect(store.payloadType, SyncSequencePayloadType.consumptionEvent);
      expect(await store.page(after: null, limit: 5), [
        (id: 'c-1', clock: const VectorClock({'h': 8}), agentIds: null),
      ]);
      expect(await store.enqueueCurrent({'c-1', 'none'}, withMedia: {}), 1);
      final message = enqueued().single as SyncConsumptionEvent;
      expect(message.event.id, 'c-1');
    });
  });

  test('allDeepBackfillStores covers every synced type, agent records '
      'included, once each', () async {
    final journalDb = JournalDb(inMemoryDatabase: true);
    final agentDb = AgentDatabase(inMemoryDatabase: true, background: false);
    final notificationsDb = NotificationsDb(
      inMemoryDatabase: true,
      background: false,
    );
    final consumptionDb = ConsumptionDatabase(inMemoryDatabase: true);
    final aiConfigDb = AiConfigDb(inMemoryDatabase: true);
    addTearDown(() async {
      await journalDb.close();
      await agentDb.close();
      await notificationsDb.close();
      await consumptionDb.close();
      await aiConfigDb.close();
    });

    final stores = allDeepBackfillStores(
      journalDb: journalDb,
      agentDatabase: agentDb,
      notificationsDb: notificationsDb,
      consumptionDatabase: consumptionDb,
      aiConfigRepository: AiConfigRepository(aiConfigDb),
      embeddingVectors: MockEmbeddingVectorsSync(),
      outboxService: outbox,
      documentsDirectory: Directory.systemTemp,
    );

    // A type missing here is missing from every round and from the page's
    // record counts — what left agent records out on a device whose agent
    // runtime never started.
    expect(stores.map((s) => s.payloadType), [
      SyncSequencePayloadType.journalEntity,
      SyncSequencePayloadType.entryLink,
      SyncSequencePayloadType.agentEntity,
      SyncSequencePayloadType.agentLink,
      SyncSequencePayloadType.notification,
      SyncSequencePayloadType.consumptionEvent,
      SyncSequencePayloadType.entityDefinition,
      SyncSequencePayloadType.aiConfig,
      SyncSequencePayloadType.embeddingVectors,
    ]);
    for (final store in stores.where(
      (s) => s.payloadType != SyncSequencePayloadType.embeddingVectors,
    )) {
      expect(await store.count(), 0, reason: '${store.payloadType} reads');
      expect(
        await store.participates(),
        isTrue,
        reason: '${store.payloadType}',
      );
    }
  });
}
