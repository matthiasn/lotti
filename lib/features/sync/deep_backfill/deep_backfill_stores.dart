import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:lotti/classes/agents/agent_link.dart' as model;
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/notifications_db.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai_consumption/database/consumption_database.dart';
import 'package:lotti/features/sync/deep_backfill/ai_config_deep_backfill_store.dart';
import 'package:lotti/features/sync/deep_backfill/deep_backfill_store.dart';
import 'package:lotti/features/sync/deep_backfill/definition_deep_backfill_store.dart';
import 'package:lotti/features/sync/deep_backfill/embedding_vectors_deep_backfill_store.dart';
import 'package:lotti/features/sync/embedding_vectors/embedding_vectors_sync.dart';
import 'package:lotti/features/sync/media/entry_media.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/video_utils.dart';

/// Resends one record's current version, decoded from its `serialized`
/// column.
typedef DeepBackfillResend = Future<void> Function(String serialized);

/// A store over one table with a TEXT primary key `id`, a clock at a fixed
/// SQL expression, and the record's JSON in `serialized`. The records merge
/// rather than conflict, and carry no media, so only the payload is resent.
class TableDeepBackfillStore extends DeepBackfillStore {
  const new({
    required this.payloadType,
    required this.queries,
    required this.resend,
    this.deletedAgents,
    this.destroyedAgents,
    this.pruned,
  });

  @override
  final SyncSequencePayloadType payloadType;
  final DeepBackfillTableQueries queries;
  final DeepBackfillResend resend;

  /// The deleted-agent lookup of the agent stores; null elsewhere.
  final Future<Set<String>> Function(Iterable<String> agentIds)? deletedAgents;

  /// The retention-pruned lookup of the agent entity store; null elsewhere.
  final Future<Set<String>> Function(Iterable<String> ids)? pruned;

  @override
  Future<Set<String>> prunedAmong(Iterable<String> ids) =>
      pruned?.call(ids) ?? Future.syncValue(const {});

  /// The destroyed-identity resend of the agent entity store; null elsewhere.
  final Future<int> Function(Map<String, VectorClock?> advertised)?
  destroyedAgents;

  @override
  Future<Set<String>> deletedAgentsAmong(Iterable<String> agentIds) =>
      deletedAgents?.call(agentIds) ?? Future.syncValue(const {});

  @override
  Future<int> resendDestroyedAgents(Map<String, VectorClock?> advertised) =>
      destroyedAgents?.call(advertised) ?? Future.syncValue(0);

  @override
  Future<int> count() => queries.count();

  @override
  Stream<void> get changes => queries.changes;

  @override
  Future<List<DeepBackfillRow>> page({
    required String? after,
    required int limit,
  }) => queries.page(after: after, limit: limit);

  @override
  Future<Map<String, VectorClock?>> range({
    required String? start,
    required String? end,
  }) => queries.range(start: start, end: end);

  @override
  Future<int> enqueueCurrent(
    Set<String> ids, {
    required Set<String> withMedia,
  }) async {
    if (ids.isEmpty) return 0;
    final rows = await queries.serializedByIds(ids);
    for (final serialized in rows.values) {
      await resend(serialized);
    }
    return rows.length;
  }
}

/// Journal entries. A deletion is a row with `deleted` set under the
/// deletion's clock; an open conflict is a row of `conflicts`, one per entry
/// and version (ADR 0092), and travels like the row.
class JournalDeepBackfillStore extends DeepBackfillStore {
  new({
    required JournalDb journalDb,
    required OutboxService outboxService,
    required Directory documentsDirectory,
  }) : _db = journalDb,
       _outbox = outboxService,
       _docs = documentsDirectory,
       _queries = DeepBackfillTableQueries(
         db: journalDb,
         table: 'journal',
         clockSql: _clockSql,
       );

  static const String _clockSql =
      r"json_extract(serialized, '$.meta.vectorClock')";

  final JournalDb _db;
  final OutboxService _outbox;
  final Directory _docs;
  final DeepBackfillTableQueries _queries;

  @override
  SyncSequencePayloadType get payloadType =>
      SyncSequencePayloadType.journalEntity;

  @override
  Future<int> count() => _queries.count();

  @override
  Stream<void> get changes => _queries.changes;

  @override
  Future<List<DeepBackfillRow>> page({
    required String? after,
    required int limit,
  }) => _queries.page(after: after, limit: limit);

  @override
  Future<Map<String, VectorClock?>> range({
    required String? start,
    required String? end,
  }) => _queries.range(start: start, end: end);

  @override
  Future<Map<String, List<VectorClock>>> openConflicts({
    required String? start,
    required String? end,
  }) {
    final (where, variables) = DeepBackfillTableQueries.rangeClause(
      start: start,
      end: end,
    );
    return _conflictClocks(
      '${where.isEmpty ? 'WHERE' : '$where AND'} status = ?',
      [...variables, Variable.withInt(ConflictStatus.unresolved.index)],
    );
  }

  /// Reads the file size of every live image, audio and video entry in the
  /// range, resolved as the payload sender resolves it: the size advertised is the
  /// size of the file an answer would carry.
  @override
  Future<Map<String, int>> mediaSizes({
    required String? start,
    required String? end,
  }) async {
    final (where, variables) = DeepBackfillTableQueries.rangeClause(
      start: start,
      end: end,
    );
    final rows = await _db
        .customSelect(
          'SELECT id, serialized FROM journal '
          '${where.isEmpty ? 'WHERE' : '$where AND'} deleted = 0 '
          'AND type IN (?, ?, ?)',
          variables: [
            ...variables,
            Variable.withString('JournalImage'),
            Variable.withString('JournalAudio'),
            Variable.withString('JournalVideo'),
          ],
        )
        .get();
    final sizes = <String, int>{};
    for (final row in rows) {
      final media = entryMedia(
        fromSerialized(row.read<String>('serialized')),
        documentsDirectory: _docs,
      );
      // A file the server would not take is not offered: every other device
      // would ask for it on every run, and never get it.
      if (media == null ||
          File(staysHereMarkerPath(media.file.path)).existsSync()) {
        continue;
      }
      sizes[row.read<String>('id')] = await mediaFileLength(media.file);
    }
    return sizes;
  }

  /// The open conflict clocks of [ids], in chunks.
  Future<Map<String, List<VectorClock>>> _openConflictsOf(
    List<String> ids,
  ) async {
    final result = <String, List<VectorClock>>{};
    for (var i = 0; i < ids.length; i += DeepBackfillTableQueries.inListChunk) {
      final chunk = ids.sublist(
        i,
        i + DeepBackfillTableQueries.inListChunk > ids.length
            ? ids.length
            : i + DeepBackfillTableQueries.inListChunk,
      );
      result.addAll(
        await _conflictClocks(
          'WHERE id IN (${List.filled(chunk.length, '?').join(', ')}) '
          'AND status = ?',
          [
            for (final id in chunk) Variable.withString(id),
            Variable.withInt(ConflictStatus.unresolved.index),
          ],
        ),
      );
    }
    return result;
  }

  Future<Map<String, List<VectorClock>>> _conflictClocks(
    String where,
    List<Variable<Object>> variables,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT id, $_clockSql AS vc FROM conflicts $where',
          variables: variables,
        )
        .get();
    final result = <String, List<VectorClock>>{};
    for (final row in rows) {
      final clock = DeepBackfillTableQueries.parseClock(
        row.readNullable<String>('vc'),
      );
      if (clock == null) continue;
      (result[row.read<String>('id')] ??= []).add(clock);
    }
    return result;
  }

  /// Resends each entry's row, loaded through the journal's own decoding
  /// (which patches denormalized columns into legacy JSON), and every open
  /// conflict version of it: a peer may ask for either, and a request names
  /// the record, not the version.
  @override
  Future<int> enqueueCurrent(
    Set<String> ids, {
    required Set<String> withMedia,
  }) async {
    if (ids.isEmpty) return 0;
    final entities = await _db.journalEntityMapForIdsIncludingDeleted(ids);
    final conflicts = await _openConflictsOf(entities.keys.toList());
    for (final entity in entities.values) {
      final id = entity.meta.id;
      await _enqueue(entity, entity.meta.vectorClock, withMedia.contains(id));
      for (final clock in conflicts[id] ?? const <VectorClock>[]) {
        await _enqueue(entity, clock, withMedia.contains(id));
      }
    }
    return entities.length;
  }

  /// The payload is read at send time: the row, or the open conflict of
  /// exactly [vectorClock] when the row does not cover it.
  Future<void> _enqueue(
    JournalEntity entity,
    VectorClock? vectorClock,
    bool withMedia,
  ) => _outbox.enqueueMessage(
    SyncMessage.journalEntity(
      id: entity.meta.id,
      jsonPath: relativeEntityPath(entity),
      vectorClock: vectorClock,
      status: SyncEntryStatus.update,
      includeAttachments: withMedia,
    ),
  );
}

/// Entry links: a removal is a row whose `deletedAt` is set (ADR 0078). A
/// version that lost its triple to another id (ADR 0128) is listed too, by
/// its own clock: without it this device lacked the id and asked a peer for
/// it every round, only to refuse the answer.
TableDeepBackfillStore entryLinkDeepBackfillStore({
  required JournalDb journalDb,
  required OutboxService outboxService,
}) => TableDeepBackfillStore(
  payloadType: SyncSequencePayloadType.entryLink,
  queries: DeepBackfillTableQueries(
    db: journalDb,
    table: 'linked_entries',
    source:
        '(SELECT id, serialized FROM linked_entries UNION ALL '
        'SELECT id, serialized FROM entry_link_losses '
        'WHERE id NOT IN (SELECT id FROM linked_entries))',
    clockSql: r"json_extract(serialized, '$.vectorClock')",
  ),
  resend: (serialized) => outboxService.enqueueMessage(
    SyncMessage.entryLink(
      entryLink: EntryLink.fromJson(
        jsonDecode(serialized) as Map<String, dynamic>,
      ),
      status: SyncEntryStatus.update,
    ),
  ),
);

/// Those of [agentIds] the agent database records a hard deletion of (ADR
/// 0108): a record of theirs would be refused on receipt, so it is not asked
/// for.
Future<Set<String>> _deletedAgentsIn(
  AgentDatabase agentDatabase,
  Iterable<String> agentIds,
) async {
  final ids = agentIds.toSet();
  if (ids.isEmpty) return const {};
  return (await agentDatabase.deletedAgentIdsAmong(ids.toList()).get()).toSet();
}

/// Agent entities: a removal keeps its row with `deleted_at` (ADR 0081). The
/// inventory names each row's agent, so a peer that deleted the agent does
/// not request what it would refuse.
TableDeepBackfillStore agentEntityDeepBackfillStore({
  required AgentDatabase agentDatabase,
  required OutboxService outboxService,
}) => TableDeepBackfillStore(
  payloadType: SyncSequencePayloadType.agentEntity,
  queries: DeepBackfillTableQueries(
    db: agentDatabase,
    table: 'agent_entities',
    clockSql: r"json_extract(serialized, '$.vectorClock')",
    agentIdsSql: 'json_array(agent_id)',
  ),
  resend: (serialized) => outboxService.enqueueMessage(
    SyncMessage.agentEntity(
      status: SyncEntryStatus.update,
      agentEntity: AgentDbConversions.fromSerialized(serialized),
    ),
  ),
  deletedAgents: (ids) => _deletedAgentsIn(agentDatabase, ids),
  destroyedAgents: (advertised) => _resendDestroyedAgents(
    agentDatabase,
    outboxService,
    advertised,
  ),
  pruned: (ids) async {
    final list = ids.toSet().toList();
    if (list.isEmpty) return const {};
    return (await agentDatabase.prunedAgentEntityIdsAmong(list).get()).toSet();
  },
);

/// Sends the destroyed identity this device kept for each agent of
/// [advertised] it deleted, unless the advertiser already holds that
/// version or a newer one.
Future<int> _resendDestroyedAgents(
  AgentDatabase agentDatabase,
  OutboxService outboxService,
  Map<String, VectorClock?> advertised,
) async {
  var sent = 0;
  for (final agentId in await _deletedAgentsIn(
    agentDatabase,
    advertised.keys,
  )) {
    final serialized = await agentDatabase
        .deletedAgentIdentity(agentId)
        .getSingleOrNull();
    if (serialized == null) continue;
    final identity = AgentDbConversions.fromSerialized(serialized);
    final theirs = advertised[agentId];
    final ours = identity.vectorClock;
    if (theirs != null && ours != null) {
      final order = VectorClock.compare(theirs, ours);
      if (order == VclockStatus.a_gt_b || order == VclockStatus.equal) {
        continue;
      }
    }
    await outboxService.enqueueMessage(
      SyncMessage.agentEntity(
        status: SyncEntryStatus.update,
        agentEntity: identity,
      ),
    );
    sent++;
  }
  return sent;
}

/// Agent links: a removal keeps its row with `deleted_at` (ADR 0081). The
/// inventory names both ends, since either may be a deleted agent.
TableDeepBackfillStore agentLinkDeepBackfillStore({
  required AgentDatabase agentDatabase,
  required OutboxService outboxService,
}) => TableDeepBackfillStore(
  payloadType: SyncSequencePayloadType.agentLink,
  queries: DeepBackfillTableQueries(
    db: agentDatabase,
    table: 'agent_links',
    clockSql: r"json_extract(serialized, '$.vectorClock')",
    agentIdsSql: 'json_array(from_id, to_id)',
  ),
  deletedAgents: (ids) => _deletedAgentsIn(agentDatabase, ids),
  resend: (serialized) => outboxService.enqueueMessage(
    SyncMessage.agentLink(
      status: SyncEntryStatus.update,
      agentLink: model.AgentLink.fromJson(
        jsonDecode(serialized) as Map<String, dynamic>,
      ),
    ),
  ),
);

/// Notifications: the clock is a column of its own, and the whole record —
/// content and lifecycle — travels as one notification payload.
TableDeepBackfillStore notificationDeepBackfillStore({
  required NotificationsDb notificationsDb,
  required OutboxService outboxService,
}) => TableDeepBackfillStore(
  payloadType: SyncSequencePayloadType.notification,
  queries: DeepBackfillTableQueries(
    db: notificationsDb,
    table: 'notifications',
    clockSql: 'vector_clock',
  ),
  resend: (serialized) => outboxService.enqueueNotification(
    NotificationEntity.fromJson(
      jsonDecode(serialized) as Map<String, dynamic>,
    ),
  ),
);

/// AI consumption events: append-only, so there are no removals to carry.
TableDeepBackfillStore consumptionDeepBackfillStore({
  required ConsumptionDatabase consumptionDatabase,
  required OutboxService outboxService,
}) => TableDeepBackfillStore(
  payloadType: SyncSequencePayloadType.consumptionEvent,
  queries: DeepBackfillTableQueries(
    db: consumptionDatabase,
    table: 'consumption_events',
    clockSql: r"json_extract(serialized, '$.vectorClock')",
  ),
  resend: (serialized) => outboxService.enqueueMessage(
    SyncMessage.consumptionEvent(
      status: SyncEntryStatus.update,
      event: AiConsumptionEvent.fromJson(
        jsonDecode(serialized) as Map<String, dynamic>,
      ),
    ),
  ),
);

/// The store of every synced type, the scope of a deep backfill: journal
/// entries, entry links, agent entities and links, notifications, AI
/// consumption events, entity definitions, AI configurations and embedding
/// vectors. One list, so the round and the record counts cannot
/// leave a type out — each store reads its own database, and none depends on
/// another feature's runtime having started.
List<DeepBackfillStore> allDeepBackfillStores({
  required JournalDb journalDb,
  required AgentDatabase agentDatabase,
  required NotificationsDb notificationsDb,
  required ConsumptionDatabase consumptionDatabase,
  required AiConfigRepository aiConfigRepository,
  required EmbeddingVectorsSync embeddingVectors,
  required OutboxService outboxService,
  required Directory documentsDirectory,
}) => [
  JournalDeepBackfillStore(
    journalDb: journalDb,
    outboxService: outboxService,
    documentsDirectory: documentsDirectory,
  ),
  entryLinkDeepBackfillStore(
    journalDb: journalDb,
    outboxService: outboxService,
  ),
  agentEntityDeepBackfillStore(
    agentDatabase: agentDatabase,
    outboxService: outboxService,
  ),
  agentLinkDeepBackfillStore(
    agentDatabase: agentDatabase,
    outboxService: outboxService,
  ),
  notificationDeepBackfillStore(
    notificationsDb: notificationsDb,
    outboxService: outboxService,
  ),
  consumptionDeepBackfillStore(
    consumptionDatabase: consumptionDatabase,
    outboxService: outboxService,
  ),
  DefinitionDeepBackfillStore(
    journalDb: journalDb,
    outboxService: outboxService,
  ),
  AiConfigDeepBackfillStore(
    aiConfigRepository: aiConfigRepository,
    outboxService: outboxService,
  ),
  EmbeddingVectorsDeepBackfillStore(embeddingVectors),
];
