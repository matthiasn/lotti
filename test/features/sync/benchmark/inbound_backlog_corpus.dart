import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart' hide AgentLink;
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/matrix/consts.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_descriptor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/utils/file_utils.dart';

import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';

/// How the sender's outbox shipped the backlog. Continuous work sends each
/// change as its own event; a burst, or a sender coming back online, packs
/// up to `SyncTuning.outboxBundleMaxSize` of them into one.
enum BacklogShape { singles, bundles }

const backlogRoomId = '!benchmark:example.org';

/// The device that produced the backlog, this device, and a third peer whose
/// counters only show up inside vector clocks.
const senderHost = 'host-desktop';
const receiverHost = 'host-phone';
const otherHost = 'host-tablet';

const _senderHistory = 15000;
const _receiverHistory = 5000;
const _otherHistory = 3000;
const _journalHistory = 4000;
const _agentHistory = 3000;
const _appliedLedger = 5000;
const _abandonedLedger = 400;

final _baseDate = DateTime(2024, 3, 15, 9);

/// A deterministic synthetic backlog: [messageCount] sync messages one
/// desktop produced while this device was away, generated from a fixed seed
/// and shaped the way the sender ships them — task and note edits, entry
/// links, and the entities and links agents write — over a receiver that
/// already holds a history.
class InboundBacklogCorpus {
  new({required this.shape, this.messageCount = 700, this._seed = 42}) {
    _generate();
  }

  final BacklogShape shape;
  final int messageCount;
  final int _seed;

  /// The inbound events, oldest first: (event id, base64 body).
  final events = <({String eventId, String body})>[];

  /// The attachments the events name, by attachment event id.
  final attachments = <String, Uint8List>{};
  final descriptors = <AttachmentDescriptor>[];

  late final Random _random = Random(_seed);
  int _counter = _senderHistory;
  int _attachment = 0;

  static String _id(String kind, int n) =>
      '$kind-0000-4000-8000-${n.toRadixString(16).padLeft(12, '0')}';

  static VectorClock _historyClock(int counter) =>
      VectorClock({senderHost: counter});

  /// The sender's next clock. It has seen most of the other two hosts'
  /// history, and one device's clocks only ever grow.
  VectorClock _nextClock() {
    final seen = (++_counter - _senderHistory) ~/ 30;
    return VectorClock({
      senderHost: _counter,
      receiverHost: _receiverHistory - 50 + min(seen, 50),
      otherHost: _otherHistory - 50 + min(seen, 50),
    });
  }

  String _text(int length) {
    const words = [
      'sync', 'review', 'the', 'planning', 'notes', 'for', 'penguin', //
      'colony', 'expedition', 'and', 'follow', 'up', 'with', 'weather',
      'station', 'data', 'before', 'next', 'iceberg', 'survey',
    ];
    final buffer = StringBuffer();
    while (buffer.length < length) {
      buffer
        ..write(words[_random.nextInt(words.length)])
        ..write(_random.nextInt(9) == 0 ? '. ' : ' ');
    }
    return buffer.toString();
  }

  void _generate() {
    final messages = <(SyncMessage, Map<String, dynamic>?)>[];
    while (messages.length < messageCount) {
      // One counter in the backlog is never delivered, as when the sender
      // lost it: the receiver keeps it as a gap to request.
      if (messages.length == messageCount * 3 ~/ 4) _counter++;
      messages.addAll(_change(messages.length));
    }
    messages.length = messageCount;
    switch (shape) {
      case BacklogShape.singles:
        for (final (message, payload) in messages) {
          _addEvent(_asSingle(message, payload));
        }
      case BacklogShape.bundles:
        const size = SyncTuning.outboxBundleMaxSize;
        for (var start = 0; start < messages.length; start += size) {
          final children = messages.sublist(
            start,
            min(start + size, messages.length),
          );
          final path = relativeOutboxBundlePath(_id('bundle00', start));
          final eventId = _attach(path, {
            'version': SyncTuning.outboxBundleManifestVersion,
            'entries': [
              for (final (envelope, payload) in children)
                {'envelope': envelope.toJson(), 'payload': ?payload},
            ],
          });
          _addEvent(
            SyncMessage.outboxBundle(
              children: const [],
              jsonPath: path,
              attachmentEventId: eventId,
              originatingHostId: senderHost,
            ),
          );
        }
    }
  }

  void _addEvent(SyncMessage message) => events.add((
    eventId: '\$event-${events.length.toString().padLeft(6, '0')}',
    body: base64.encode(utf8.encode(jsonEncode(message))),
  ));

  String _attach(String path, Object document) {
    final eventId = '\$attachment-${_attachment++}';
    attachments[eventId] = Uint8List.fromList(
      gzip.encode(utf8.encode(jsonEncode(document))),
    );
    descriptors.add(
      AttachmentDescriptor(
        eventId: eventId,
        roomId: backlogRoomId,
        relativePath: path,
        mimetype: 'application/json',
        encoding: attachmentEncodingGzip,
      ),
    );
    return eventId;
  }

  /// A message sent alone uploads its payload and names the upload.
  SyncMessage _asSingle(SyncMessage message, Map<String, dynamic>? payload) =>
      switch (message) {
        final SyncJournalEntity m => m.copyWith(
          attachmentEventId: _attach(m.jsonPath, payload!),
        ),
        final SyncAgentEntity m => m.copyWith(
          agentEntity: null,
          attachmentEventId: _attach(m.jsonPath!, m.agentEntity!.toJson()),
        ),
        final SyncAgentLink m => m.copyWith(
          agentLink: null,
          attachmentEventId: _attach(m.jsonPath!, m.agentLink!.toJson()),
        ),
        _ => message,
      };

  /// The messages one change on the sender ships.
  List<(SyncMessage, Map<String, dynamic>?)> _change(int i) {
    final at = _baseDate.add(Duration(seconds: i));
    final roll = _random.nextInt(100);
    if (roll < 28) return [_taskEdit(i, at)];
    if (roll < 48) return _note(i, at);
    if (roll < 90) return [(_agentEntity(i, at), null)];
    return [(_agentLink(i, at), null)];
  }

  /// One of 40 tasks this device holds, edited again; every fifth edit
  /// replaced a queued one and covers its counter.
  (SyncMessage, Map<String, dynamic>) _taskEdit(int i, DateTime at) {
    final superseded = i % 5 == 0 ? _nextClock() : null;
    return _journal(
      _task(_random.nextInt(40), _nextClock(), at, _text(400)),
      superseded: superseded,
      status: SyncEntryStatus.update,
    );
  }

  /// A new note linked to a task: the note embeds the link, which also
  /// travels as a message of its own.
  List<(SyncMessage, Map<String, dynamic>?)> _note(int i, DateTime at) {
    final id = _id('note0000', _journalHistory + i);
    final note = JournalEntry(
      meta: _meta(id, _nextClock(), at),
      entryText: EntryText(plainText: _text(600)),
    );
    final link = EntryLink.basic(
      id: _id('link0000', i),
      fromId: _id('task0000', _random.nextInt(40)),
      toId: id,
      createdAt: at,
      updatedAt: at,
      vectorClock: _nextClock(),
    );
    return [
      _journal(note, status: SyncEntryStatus.initial, links: [link]),
      (
        SyncMessage.entryLink(
          entryLink: link,
          status: SyncEntryStatus.initial,
          originatingHostId: senderHost,
          coveredVectorClocks: [link.vectorClock!],
        ),
        null,
      ),
    ];
  }

  (SyncMessage, Map<String, dynamic>) _journal(
    JournalEntity entity, {
    required SyncEntryStatus status,
    VectorClock? superseded,
    List<EntryLink>? links,
  }) => (
    SyncMessage.journalEntity(
      id: entity.meta.id,
      jsonPath: relativeEntityPath(entity),
      vectorClock: entity.meta.vectorClock,
      status: status,
      originatingHostId: senderHost,
      entryLinks: links,
      coveredVectorClocks: [?superseded, entity.meta.vectorClock!],
    ),
    // Through text, as the wire carries it.
    jsonDecode(jsonEncode(entity)) as Map<String, dynamic>,
  );

  SyncMessage _agentEntity(int i, DateTime at) {
    final agent = _random.nextInt(40);
    final agentId = _id('agent000', agent);
    final clock = _nextClock();
    final entity = switch (i % 4) {
      0 => makeTestState(
        id: _id('state000', agent),
        agentId: agentId,
        revision: i,
        updatedAt: at,
        vectorClock: clock,
      ),
      1 => makeTestReport(
        id: _id('report00', i),
        agentId: agentId,
        createdAt: at,
        vectorClock: clock,
        content: _text(2500),
        tldr: _text(200),
      ),
      2 => makeTestMessage(
        id: _id('message0', i),
        agentId: agentId,
        threadId: _id('thread00', agent),
        kind: AgentMessageKind.action,
        createdAt: at,
        vectorClock: clock,
        toolName: 'update_report',
        contentEntryId: _id('payload0', i),
      ),
      _ => makeTestMessagePayload(
        id: _id('payload0', i),
        agentId: agentId,
        createdAt: at,
        vectorClock: clock,
        content: {'text': _text(3500)},
      ),
    };
    return SyncMessage.agentEntity(
      status: SyncEntryStatus.initial,
      agentEntity: AgentDomainEntity.fromJson(
        jsonDecode(jsonEncode(entity)) as Map<String, dynamic>,
      ),
      jsonPath: relativeAgentEntityPath(entity.id),
      originatingHostId: senderHost,
      coveredVectorClocks: [clock],
    );
  }

  SyncMessage _agentLink(int i, DateTime at) {
    final link = AgentLink.messagePayload(
      id: _id('aglink00', i),
      fromId: _id('message0', i),
      toId: _id('payload0', i),
      createdAt: at,
      updatedAt: at,
      vectorClock: _nextClock(),
    );
    return SyncMessage.agentLink(
      status: SyncEntryStatus.initial,
      agentLink: link,
      jsonPath: relativeAgentLinkPath(link.id),
      originatingHostId: senderHost,
      coveredVectorClocks: [link.vectorClock!],
    );
  }

  static Metadata _meta(String id, VectorClock clock, DateTime updatedAt) =>
      Metadata(
        id: id,
        createdAt: _baseDate,
        updatedAt: updatedAt,
        dateFrom: _baseDate,
        dateTo: _baseDate,
        vectorClock: clock,
      );

  static Task _task(int n, VectorClock clock, DateTime at, String text) =>
      testTask.copyWith(
        meta: _meta(_id('task0000', n), clock, at),
        data: testTask.data.copyWith(title: 'Penguin task $n'),
        entryText: EntryText(plainText: text),
      );

  /// Writes the receiver's history and then the backlog as ready queue rows.
  Future<void> seed({
    required SyncDatabase syncDb,
    required JournalDb journalDb,
    required AgentDatabase agentDb,
  }) async {
    final history = Random(7);
    String note(int length) => String.fromCharCodes([
      for (var i = 0; i < length; i++) 97 + history.nextInt(26),
    ]);
    await journalDb.batch((batch) {
      batch.insertAll(journalDb.journal, [
        for (var n = 0; n < 40; n++)
          toDbEntity(_task(n, _historyClock(n + 1), _baseDate, note(400))),
        for (var n = 0; n < _journalHistory; n++)
          toDbEntity(
            JournalEntry(
              meta: _meta(_id('note0000', n), _historyClock(n + 41), _baseDate),
              entryText: EntryText(plainText: note(600)),
            ),
          ),
      ]);
    });
    await agentDb.batch((batch) {
      batch.insertAll(agentDb.agentEntities, [
        for (var n = 0; n < 40; n++) ...[
          AgentDbConversions.toEntityCompanion(
            makeTestIdentity(
              id: _id('agent000', n),
              agentId: _id('agent000', n),
              currentStateId: _id('state000', n),
              vectorClock: _historyClock(5000 + n),
            ),
          ),
          AgentDbConversions.toEntityCompanion(
            makeTestState(
              id: _id('state000', n),
              agentId: _id('agent000', n),
              vectorClock: _historyClock(5100 + n),
            ),
          ),
        ],
        for (var n = 0; n < _agentHistory; n++)
          AgentDbConversions.toEntityCompanion(
            makeTestMessagePayload(
              id: _id('oldpayld', n),
              agentId: _id('agent000', n % 40),
              vectorClock: _historyClock(6000 + n),
              content: {'text': note(1500)},
            ),
          ),
      ]);
    });
    for (final (host, counters) in [
      (senderHost, _senderHistory),
      (receiverHost, _receiverHistory),
      (otherHost, _otherHistory),
    ]) {
      await syncDb.customStatement(
        'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL '
        'SELECT i + 1 FROM n WHERE i < ?) '
        'INSERT INTO sync_sequence_log (host_id, counter, entry_id, '
        'payload_type, originating_host_id, status, created_at, updated_at) '
        "SELECT ?, i, 'seed-' || ? || '-' || i, 0, ?, 0, ?, ? FROM n",
        [
          counters,
          host,
          host,
          host,
          _baseDate.millisecondsSinceEpoch ~/ 1000,
          _baseDate.millisecondsSinceEpoch ~/ 1000,
        ],
      );
    }
    final originTs = _baseDate.millisecondsSinceEpoch;
    InboundEventQueueCompanion row(
      String eventId,
      int ts,
      String body,
      String status,
    ) => InboundEventQueueCompanion.insert(
      eventId: eventId,
      roomId: backlogRoomId,
      originTs: ts,
      producer: 'live',
      rawJson: jsonEncode({
        'type': 'm.room.message',
        'content': {'msgtype': syncMessageType, 'body': body},
        'event_id': eventId,
        'sender': '@penguin:example.org',
        'origin_server_ts': ts,
        'room_id': backlogRoomId,
      }),
      enqueuedAt: ts,
      status: Value(status),
      committedAt: Value(status == InboundQueueStatuses.applied ? ts : null),
      abandonedAt: Value(status == InboundQueueStatuses.abandoned ? ts : null),
      lastErrorReason: Value(
        status == InboundQueueStatuses.abandoned ? 'permanentSkip' : null,
      ),
    );
    await syncDb.batch((batch) {
      batch.insertAll(syncDb.inboundEventQueue, [
        for (var i = 0; i < _appliedLedger; i++)
          row('\$old-$i', originTs - 100000 + i, note(300), 'applied'),
        for (var i = 0; i < _abandonedLedger; i++)
          row('\$bad-$i', originTs - 200000 + i, note(300), 'abandoned'),
        for (final (i, event) in events.indexed)
          row(event.eventId, originTs + i, event.body, 'enqueued'),
      ]);
    });
  }
}
