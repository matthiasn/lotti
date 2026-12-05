// ignore_for_file: avoid_redundant_argument_values, cascade_invocations

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/saved_task_filter.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/classes/sync/sync_secret.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_update_result.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/github/repository/github_token_storage.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_worker.dart';
import 'package:lotti/features/sync/queue/queue_apply_adapter.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:matrix/matrix.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../github/in_memory_keychain.dart';
import 'recorded_attachment_stack.dart';
import 'sync_event_processor_test_helpers.dart';

// --- Glados generators for the _decodeSyncEventPayload round-trip property. ---

/// Fixed key vocabulary for generated JSON maps. Using a small slot set (with a
/// deliberate duplicate) exercises both distinct keys and key collisions while
/// keeping keys JSON-safe and stable across shrinks.
enum _GeneratedJsonKeySlot { id, type, count, flag, nested, idAgain }

String _generatedJsonKey(_GeneratedJsonKeySlot slot) => switch (slot) {
  _GeneratedJsonKeySlot.id => 'id',
  _GeneratedJsonKeySlot.type => 'type',
  _GeneratedJsonKeySlot.count => 'count',
  _GeneratedJsonKeySlot.flag => 'flag',
  _GeneratedJsonKeySlot.nested => 'nested',
  _GeneratedJsonKeySlot.idAgain => 'id',
};

/// The JSON value shapes the generator can emit. `compute(_decodeSyncEventPayload)`
/// must round-trip every JSON-representable value, so we cover primitives, null,
/// and one level of list nesting.
enum _GeneratedJsonValueKind { text, integer, boolean, nullValue, intList }

class _GeneratedJsonEntry {
  const new({
    required this.keySlot,
    required this.valueKind,
    required this.intValue,
    required this.boolValue,
    required this.listValues,
  });

  final _GeneratedJsonKeySlot keySlot;
  final _GeneratedJsonValueKind valueKind;
  final int intValue;
  final bool boolValue;
  final List<int> listValues;

  String get key => _generatedJsonKey(keySlot);

  Object? get value => switch (valueKind) {
    _GeneratedJsonValueKind.text => 'v$intValue',
    _GeneratedJsonValueKind.integer => intValue,
    _GeneratedJsonValueKind.boolean => boolValue,
    _GeneratedJsonValueKind.nullValue => null,
    _GeneratedJsonValueKind.intList => listValues,
  };

  @override
  String toString() => '_GeneratedJsonEntry(key: $key, value: $value)';
}

class _GeneratedJsonScenario {
  const new({required this.entries});

  final List<_GeneratedJsonEntry> entries;

  /// Builds the JSON map. Later entries with the same key win, matching the
  /// last-write-wins semantics of `json.decode` on duplicate object keys.
  Map<String, dynamic> get jsonMap {
    final out = <String, dynamic>{};
    for (final entry in entries) {
      out[entry.key] = entry.value;
    }
    return out;
  }

  @override
  String toString() => '_GeneratedJsonScenario(entries: $entries)';
}

extension _AnyGeneratedJson on glados.Any {
  glados.Generator<_GeneratedJsonKeySlot> get jsonKeySlot =>
      glados.AnyUtils(this).choose(_GeneratedJsonKeySlot.values);

  glados.Generator<_GeneratedJsonValueKind> get jsonValueKind =>
      glados.AnyUtils(this).choose(_GeneratedJsonValueKind.values);

  glados.Generator<_GeneratedJsonEntry> get jsonEntry =>
      glados.CombinableAny(this).combine5(
        jsonKeySlot,
        jsonValueKind,
        glados.IntAnys(this).intInRange(-1000, 1000),
        glados.BoolAny(this).bool,
        glados.ListAnys(this).listWithLengthInRange(
          0,
          5,
          glados.IntAnys(this).intInRange(-1000, 1000),
        ),
        (
          _GeneratedJsonKeySlot keySlot,
          _GeneratedJsonValueKind valueKind,
          int intValue,
          bool boolValue,
          List<int> listValues,
        ) => _GeneratedJsonEntry(
          keySlot: keySlot,
          valueKind: valueKind,
          intValue: intValue,
          boolValue: boolValue,
          listValues: listValues,
        ),
      );

  glados.Generator<_GeneratedJsonScenario> get jsonScenario =>
      glados.ListAnys(this)
          .listWithLengthInRange(0, 8, jsonEntry)
          .map((entries) => _GeneratedJsonScenario(entries: entries));
}

/// A fresh temp directory registered as the app's documents directory, which
/// a [SmartJournalEntityLoader] reads through `getIt`. Everything is undone on
/// tear-down: CI runs a shard's files in one isolate, so a `Directory` left
/// registered here breaks the setUp of whichever file runs next — and a test
/// that silently leaned on an earlier one's leftover would pass only in order.
Future<Directory> _registerTempDocumentsDirectory(String prefix) async {
  final directory = await Directory.systemTemp.createTemp(prefix);
  addTearDown(() => directory.delete(recursive: true));
  await getIt.reset();
  getIt.allowReassignment = true;
  getIt.registerSingleton<Directory>(directory);
  addTearDown(() async {
    await getIt.reset();
    getIt.allowReassignment = false;
  });
  return directory;
}

void main() {
  setUpAll(registerSyncProcessorFallbacks);
  setUp(setUpProcessorMocks);

  test('routes onboarding controls to the onboarding coordinator', () async {
    final onboardingSyncService = MockOnboardingSyncService();
    processor.onboardingSyncService = onboardingSyncService;
    const controls = <SyncMessage>[
      SyncMessage.onboardingSnapshotBegin(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'sender-host',
        senderUserId: 'sender-user',
        senderDeviceId: 'sender-device',
        recipientUserId: 'recipient-user',
        recipientDeviceId: 'recipient-device',
        coverageUpperBounds: {'sender-host': 42},
        leaseSeconds: 3600,
      ),
      SyncMessage.onboardingSnapshotAccepted(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'sender-host',
        senderUserId: 'sender-user',
        senderDeviceId: 'sender-device',
        recipientHostId: 'recipient-host',
        recipientDeviceId: 'recipient-device',
      ),
      SyncMessage.onboardingTerminalCounters(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'sender-host',
        recipientUserId: 'recipient-user',
        recipientDeviceId: 'recipient-device',
        ranges: [SyncCounterRange(start: 1, end: 2)],
      ),
      SyncMessage.onboardingSnapshotEnd(
        protocolVersion: 1,
        roundId: 'round-1',
        senderHostId: 'sender-host',
        recipientUserId: 'recipient-user',
        recipientDeviceId: 'recipient-device',
        reason: OnboardingSyncEndReason.complete,
      ),
    ];
    for (final control in controls) {
      when(
        () => onboardingSyncService.handleMessage(control),
      ).thenAnswer((_) async {});
      when(() => event.text).thenReturn(encodeMessage(control));

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => onboardingSyncService.handleMessage(control)).called(1);
    }
  });

  test(
    'processes journal entities via loader and updates notifications',
    () async {
      const message = SyncMessage.journalEntity(
        id: 'entity-id',
        jsonPath: '/entity.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
      );
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(() => event.text).thenReturn(encodeMessage(message));

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
        ),
      ).called(1);
      verify(
        () => journalDb.updateJournalEntity(fallbackJournalEntity),
      ).called(1);
      verify(
        () => updateNotifications.notify(
          {...fallbackJournalEntity.affectedIds, labelUsageNotification},
          fromSync: true,
        ),
      ).called(1);
    },
  );

  test(
    'without an injected loader, reads journal entities from the documents '
    'directory it was given',
    () async {
      final documents = Directory.systemTemp.createTempSync('sync_proc_docs');
      addTearDown(() => documents.deleteSync(recursive: true));
      File(path.join(documents.path, 'entity.json')).writeAsStringSync(
        jsonEncode(fallbackJournalEntity.toJson()),
      );
      final fileBackedProcessor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        documentsDirectory: documents,
      );
      when(() => event.text).thenReturn(
        encodeMessage(
          const SyncMessage.journalEntity(
            id: 'entity-id',
            jsonPath: '/entity.json',
            vectorClock: null,
            status: SyncEntryStatus.initial,
          ),
        ),
      );

      await fileBackedProcessor.process(envelope: event, journalDb: journalDb);

      final applied =
          verify(
                () => journalDb.updateJournalEntity(captureAny()),
              ).captured.single
              as JournalEntity;
      expect(applied.meta.id, fallbackJournalEntity.meta.id);
      expect(applied.toJson(), fallbackJournalEntity.toJson());
    },
  );

  test(
    'decodes oversized sync payloads via the compute offload path',
    () async {
      // SyncEventProcessor.process() uses compute() to move large sync
      // message decoding (base64 + utf8 + json) off the UI isolate. The
      // threshold is 4 KB of base64 body. Pad the message id so the
      // encoded body comfortably exceeds the threshold and forces the
      // offload branch. A small message goes inline; this one must not.
      final paddedId = 'entity-${'x' * 6000}';
      final message = SyncMessage.journalEntity(
        id: paddedId,
        jsonPath: '/entity.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
      );
      final encoded = encodeMessage(message);
      expect(
        encoded.length,
        greaterThan(4 * 1024),
        reason:
            'test prerequisite: padded body must cross the offload '
            'threshold so the compute() branch runs',
      );
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(() => event.text).thenReturn(encoded);

      await processor.process(envelope: event, journalDb: journalDb);

      // Behaviour must be identical to the inline path: loader still
      // runs, DB update still fires, notifications still dispatch.
      verify(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
        ),
      ).called(1);
      verify(
        () => journalDb.updateJournalEntity(fallbackJournalEntity),
      ).called(1);
    },
  );

  test('skips duplicate journal entity with same vector clock', () async {
    final entryId = fallbackJournalEntity.meta.id;
    final vc = fallbackJournalEntity.meta.vectorClock!;
    final message = SyncMessage.journalEntity(
      id: entryId,
      jsonPath: '/entity.json',
      vectorClock: vc,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(() => event.eventId).thenReturn(const EventId('event-id'));
    when(() => event.originServerTs).thenReturn(DateTime(2024, 3, 15));
    when(
      () => journalEntityLoader.load(
        jsonPath: '/entity.json',
        incomingVectorClock: vc,
      ),
    ).thenAnswer((_) async => fallbackJournalEntity);
    when(
      () => journalDb.updateJournalEntity(fallbackJournalEntity),
    ).thenAnswer((_) async => JournalUpdateResult.applied());

    final diags = <SyncApplyDiagnostics>[];
    processor.applyObserver = diags.add;

    await processor.process(envelope: event, journalDb: journalDb);
    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => journalEntityLoader.load(
        jsonPath: '/entity.json',
        incomingVectorClock: vc,
      ),
    ).called(1);
    verify(
      () => journalDb.updateJournalEntity(fallbackJournalEntity),
    ).called(1);
    verify(
      () => updateNotifications.notify(
        {...fallbackJournalEntity.affectedIds, labelUsageNotification},
        fromSync: true,
      ),
    ).called(1);
    expect(diags.length, 2);
    expect(diags.last.skipReason, JournalUpdateSkipReason.olderOrEqual);
  });

  test('each entry a bundle applies reaches the apply observer', () async {
    final vc = fallbackJournalEntity.meta.vectorClock!;
    final child = SyncMessage.journalEntity(
      id: fallbackJournalEntity.meta.id,
      jsonPath: '/entity.json',
      vectorClock: vc,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(
      encodeMessage(
        SyncOutboxBundle(children: [child], originatingHostId: 'host-peer'),
      ),
    );
    when(() => event.eventId).thenReturn(const EventId('bundle-event'));
    when(() => event.originServerTs).thenReturn(DateTime(2024, 3, 15));
    when(
      () => journalEntityLoader.load(
        jsonPath: '/entity.json',
        incomingVectorClock: vc,
      ),
    ).thenAnswer((_) async => fallbackJournalEntity);
    when(
      () => journalDb.updateJournalEntity(fallbackJournalEntity),
    ).thenAnswer((_) async => JournalUpdateResult.applied());
    final diags = <SyncApplyDiagnostics>[];
    processor.applyObserver = diags.add;

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => journalDb.updateJournalEntity(fallbackJournalEntity),
    ).called(1);
    expect(diags, hasLength(1));
    expect(diags.single.applied, isTrue);
  });

  test(
    'duplicate entity records in sequence log when sequenceLogService is set',
    () async {
      final mockSeqService = MockSyncSequenceLogService();
      when(
        () => mockSeqService.recordReceivedEntry(
          entryId: any(named: 'entryId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      ).thenAnswer((_) async => <({int counter, String hostId})>[]);

      final processorWithSeq = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        sequenceLogService: mockSeqService,
      );
      final diags = <SyncApplyDiagnostics>[];
      processorWithSeq.applyObserver = diags.add;

      final entryId = fallbackJournalEntity.meta.id;
      final vc = fallbackJournalEntity.meta.vectorClock!;
      final message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: '/entity.json',
        vectorClock: vc,
        status: SyncEntryStatus.initial,
        originatingHostId: 'originator-host',
      );
      when(() => event.text).thenReturn(encodeMessage(message));
      when(() => event.eventId).thenReturn(const EventId('event-id'));
      when(() => event.originServerTs).thenReturn(DateTime(2024));
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
          incomingVectorClock: vc,
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(
        () => journalDb.updateJournalEntity(fallbackJournalEntity),
      ).thenAnswer((_) async => JournalUpdateResult.applied());

      // First call applies, second is duplicate
      await processorWithSeq.process(envelope: event, journalDb: journalDb);
      await processorWithSeq.process(envelope: event, journalDb: journalDb);

      // Entity is only written once — duplicate is skipped
      verify(
        () => journalDb.updateJournalEntity(fallbackJournalEntity),
      ).called(1);
      expect(diags.last.skipReason, JournalUpdateSkipReason.olderOrEqual);

      // recordReceivedEntry called once for the applied entry, once for the
      // duplicate (so hints can be resolved even for duplicates)
      verify(
        () => mockSeqService.recordReceivedEntry(
          entryId: entryId,
          vectorClock: vc,
          originatingHostId: 'originator-host',
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      ).called(2);
    },
  );

  test(
    'invokes applyObserver with diagnostics and logs vclock prediction failure',
    () async {
      // Arrange a journal entity message
      const message = SyncMessage.journalEntity(
        id: 'entity-id',
        jsonPath: '/entity.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      // Loader returns the canonical fallback entity
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);

      // DB lookup for prediction throws to exercise logging + default status
      when(
        () => journalDb.journalEntityByIdIncludingDeleted(
          fallbackJournalEntity.meta.id,
        ),
      ).thenThrow(Exception('db unavailable'));

      SyncApplyDiagnostics? capturedDiag;
      processor.applyObserver = (diag) => capturedDiag = diag;

      await processor.process(envelope: event, journalDb: journalDb);

      // Observer called with a complete diagnostics payload
      expect(capturedDiag, isNotNull);
      expect(capturedDiag!.eventId, 'event-id');
      expect(capturedDiag!.payloadType, 'journalEntity');
      expect(capturedDiag!.conflictStatus, contains('VclockStatus'));
      expect(capturedDiag!.applied, isTrue);
      expect(capturedDiag!.skipReason, isNull);

      // Prediction failure is logged with specific subDomain
      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'apply.predictVectorClock',
        ),
      ).called(1);
    },
  );

  test('processes entry link messages', () async {
    final link = EntryLink.basic(
      id: 'link',
      fromId: 'from',
      toId: 'to',
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      vectorClock: null,
    );
    final message = SyncMessage.entryLink(
      entryLink: link,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    final capturedLink =
        verify(
              () => journalDb.upsertEntryLink(captureAny<EntryLink>()),
            ).captured.single
            as EntryLink;
    expect(capturedLink.id, link.id);
    expect(capturedLink.fromId, link.fromId);
    expect(capturedLink.toId, link.toId);
    verify(
      () => updateNotifications.notify(const {'from', 'to'}, fromSync: true),
    ).called(1);
  });

  test('EntryLink diag reports applied when rows > 0', () async {
    final link = EntryLink.basic(
      id: 'diag-link',
      fromId: 'from',
      toId: 'to',
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      vectorClock: null,
    );
    final message = SyncMessage.entryLink(
      entryLink: link,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    SyncApplyDiagnostics? diag;
    processor.applyObserver = (value) => diag = value;

    await processor.process(envelope: event, journalDb: journalDb);

    expect(diag, isNotNull);
    expect(diag!.payloadType, 'entryLink');
    expect(diag!.applied, isTrue);
  });

  test(
    'a throwing EntryLink observer does not stop the link being applied',
    () async {
      final link = EntryLink.basic(
        id: 'diag-link-throw',
        fromId: 'from',
        toId: 'to',
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: null,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.initial,
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      processor.applyObserver = (_) {
        throw StateError('observer failure');
      };

      await processor.process(envelope: event, journalDb: journalDb);

      final applied =
          verify(
                () => journalDb.upsertEntryLink(captureAny<EntryLink>()),
              ).captured.single
              as EntryLink;
      expect(applied.id, link.id);
    },
  );

  test('EntryLink syncs collapsed state from remote', () async {
    final incomingLink = EntryLink.basic(
      id: 'link-with-collapse',
      fromId: 'from',
      toId: 'to',
      createdAt: DateTime(2025, 6, 1),
      updatedAt: DateTime(2025, 6, 2),
      vectorClock: null,
      collapsed: true,
    );
    final message = SyncMessage.entryLink(
      entryLink: incomingLink,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(
      () => journalDb.upsertEntryLink(any<EntryLink>()),
    ).thenAnswer((_) async => 1);

    await processor.process(envelope: event, journalDb: journalDb);

    final capturedLink =
        verify(
              () => journalDb.upsertEntryLink(captureAny<EntryLink>()),
            ).captured.single
            as EntryLink;
    expect(capturedLink.id, 'link-with-collapse');
    expect(capturedLink.collapsed, isTrue);
  });

  test(
    'a bundle whose manifest cannot be resolved is marked undecodable, so '
    'the queue tries it again instead of acknowledging it unapplied; an '
    'inline bundle that prepared whole is not',
    () async {
      when(() => event.text).thenReturn(
        encodeMessage(const SyncMessage.outboxBundle(children: [])),
      );
      final unresolved = await processor.prepare(envelope: event);
      expect(unresolved!.resolvedOutboxBundle, isNull);
      expect(unresolved.hasUndecodableParts, isTrue);

      when(() => event.text).thenReturn(
        encodeMessage(
          const SyncMessage.outboxBundle(
            children: [SyncMessage.aiConfigDelete(id: 'cfg')],
          ),
        ),
      );
      final whole = await processor.prepare(envelope: event);
      expect(whole!.resolvedOutboxBundle!.children, hasLength(1));
      expect(whole.hasUndecodableParts, isFalse);
    },
  );

  test('processes entity definitions', () async {
    final message = SyncMessage.entityDefinition(
      entityDefinition: measurableWater,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(() => journalDb.upsertEntityDefinition(measurableWater)).called(1);
  });

  test('a synced choice rename reindexes historical measurements', () async {
    final fts5Db = MockFts5Db();
    final renamed = measurableHydration.copyWith(
      choices: [
        for (final choice in measurableHydration.choices!)
          if (choice.id == hydrationClear.id)
            choice.copyWith(title: 'Transparent')
          else
            choice,
      ],
    );
    final entries = [testMeasurementHydrationEntry];
    processor = SyncEventProcessor(
      loggingService: loggingService,
      updateNotifications: updateNotifications,
      aiConfigRepository: aiConfigRepository,
      savedTaskFiltersRepository: savedTaskFiltersRepository,
      settingsDb: settingsDb,
      journalEntityLoader: journalEntityLoader,
      fts5Db: fts5Db,
    );
    when(
      () => journalDb.getMeasurableDataTypeById(renamed.id),
    ).thenAnswer((_) async => measurableHydration);
    when(
      () => journalDb.getMeasurementsByTypeIncludingPrivate(
        type: renamed.id,
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => entries);
    when(
      () => fts5Db.reindexMeasurements(renamed, entries),
    ).thenAnswer((_) async {});
    final message = SyncMessage.entityDefinition(
      entityDefinition: renamed,
      status: SyncEntryStatus.update,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(() => fts5Db.reindexMeasurements(renamed, entries)).called(1);
  });

  test(
    'a failed search reindex is logged but still keeps and announces the '
    'synced definition',
    () async {
      final fts5Db = MockFts5Db();
      final renamed = measurableHydration.copyWith(
        choices: [
          for (final choice in measurableHydration.choices!)
            if (choice.id == hydrationClear.id)
              choice.copyWith(title: 'Transparent')
            else
              choice,
        ],
      );
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        fts5Db: fts5Db,
      );
      when(
        () => journalDb.getMeasurableDataTypeById(renamed.id),
      ).thenAnswer((_) async => measurableHydration);
      when(
        () => journalDb.getMeasurementsByTypeIncludingPrivate(
          type: renamed.id,
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => [testMeasurementHydrationEntry]);
      final failure = StateError('fts5 locked');
      when(
        () => fts5Db.reindexMeasurements(any(), any()),
      ).thenThrow(failure);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.entityDefinition(
            entityDefinition: renamed,
            status: SyncEntryStatus.update,
          ),
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => journalDb.upsertEntityDefinition(renamed)).called(1);
      verify(
        () => loggingService.error(
          LogDomain.sync,
          failure,
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'processor.apply.entityDefinition.reindex',
        ),
      ).called(1);
      verify(
        () => updateNotifications.notify(
          any(that: contains(measurablesNotification)),
          fromSync: true,
        ),
      ).called(1);
    },
  );

  test(
    'a definition the journal refuses as older is neither reindexed nor '
    'announced',
    () async {
      final fts5Db = MockFts5Db();
      final renamed = measurableHydration.copyWith(
        choices: [
          for (final choice in measurableHydration.choices!)
            if (choice.id == hydrationClear.id)
              choice.copyWith(title: 'Transparent')
            else
              choice,
        ],
      );
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        fts5Db: fts5Db,
      );
      when(
        () => journalDb.getMeasurableDataTypeById(renamed.id),
      ).thenAnswer((_) async => measurableHydration);
      when(
        () => journalDb.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 0);
      final message = SyncMessage.entityDefinition(
        entityDefinition: renamed,
        status: SyncEntryStatus.update,
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      await processor.process(envelope: event, journalDb: journalDb);

      verifyNever(() => fts5Db.reindexMeasurements(any(), any()));
      verifyNever(
        () => updateNotifications.notify(
          any(),
          fromSync: any(named: 'fromSync'),
        ),
      );
    },
  );

  // ADR 0094: the receiver orders a version by the stamp it carries, so a
  // copy that lands after a newer one is dropped.
  test('applies an ai config under the stamp it carries', () async {
    final message = SyncMessage.aiConfig(
      aiConfig: fallbackAiConfig,
      status: SyncEntryStatus.initial,
      versionStamp: 42,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => aiConfigRepository.saveConfig(
        fallbackAiConfig,
        fromSync: true,
        versionStamp: 42,
        fallbackStamp: DateTime(2024).millisecondsSinceEpoch,
      ),
    ).called(1);
  });

  test('orders an unstamped ai config from an older sender by the server '
      'timestamp', () async {
    final message = SyncMessage.aiConfig(
      aiConfig: fallbackAiConfig,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => aiConfigRepository.saveConfig(
        fallbackAiConfig,
        fromSync: true,
        fallbackStamp: DateTime(2024).millisecondsSinceEpoch,
      ),
    ).called(1);
  });

  test('SyncAiConfig payload does not emit diagnostics', () async {
    final message = SyncMessage.aiConfig(
      aiConfig: fallbackAiConfig,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    var observerCalled = false;
    processor.applyObserver = (_) => observerCalled = true;

    await processor.process(envelope: event, journalDb: journalDb);

    expect(observerCalled, isFalse);
    verify(
      () => aiConfigRepository.saveConfig(
        fallbackAiConfig,
        fromSync: true,
        versionStamp: any(named: 'versionStamp'),
        fallbackStamp: any(named: 'fallbackStamp'),
      ),
    ).called(1);
  });

  test('applies a flagged ai config delete as a hard delete', () async {
    const id = 'config-id';
    const message = SyncMessage.aiConfigDelete(
      id: id,
      hardDelete: true,
      versionStamp: 7,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => aiConfigRepository.hardDeleteConfig(
        id,
        fromSync: true,
        versionStamp: 7,
      ),
    ).called(1);
    verifyNever(
      () => aiConfigRepository.deleteConfig(
        any(),
        fromSync: any(named: 'fromSync'),
        versionStamp: any(named: 'versionStamp'),
      ),
    );
  });

  // 0.9.1068 and earlier hard-deleted user deletions and had no way to say so.
  // Hard-deleting here would let seeding recreate the row and undo that user's
  // deletion, so an unflagged envelope becomes a tombstone instead.
  test('applies an unflagged ai config delete as a soft delete', () async {
    const id = 'config-id';
    const message = SyncMessage.aiConfigDelete(id: id);
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => aiConfigRepository.deleteConfig(
        id,
        fromSync: true,
        versionStamp: DateTime(2024).millisecondsSinceEpoch,
      ),
    ).called(1);
    verifyNever(
      () => aiConfigRepository.hardDeleteConfig(
        any(),
        fromSync: any(named: 'fromSync'),
        versionStamp: any(named: 'versionStamp'),
      ),
    );
  });

  group('AI configuration clocks (ADR 0136)', () {
    late MockSyncSequenceLogService sequenceLog;
    late SyncEventProcessor clockedProcessor;
    const clock = VectorClock({'peer-host': 3});

    setUp(() {
      sequenceLog = MockSyncSequenceLogService();
      when(
        () => sequenceLog.recordReceivedEntry(
          entryId: any(named: 'entryId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      ).thenAnswer((_) async => [(hostId: 'peer-host', counter: 2)]);
      clockedProcessor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        sequenceLogService: sequenceLog,
      );
    });

    test('a version is applied with its clock, and its counters are recorded '
        'as an AI configuration, gaps included', () async {
      final message = SyncMessage.aiConfig(
        aiConfig: fallbackAiConfig,
        status: SyncEntryStatus.update,
        versionStamp: 42,
        vectorClock: clock,
        originatingHostId: 'peer-host',
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      await clockedProcessor.process(envelope: event, journalDb: journalDb);

      verify(
        () => aiConfigRepository.saveConfig(
          fallbackAiConfig,
          fromSync: true,
          versionStamp: 42,
          fallbackStamp: DateTime(2024).millisecondsSinceEpoch,
          vectorClock: clock,
        ),
      ).called(1);
      verify(
        () => sequenceLog.recordReceivedEntry(
          entryId: fallbackAiConfig.id,
          vectorClock: clock,
          originatingHostId: 'peer-host',
          payloadType: SyncSequencePayloadType.aiConfig,
        ),
      ).called(1);
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(that: contains('apply.aiConfig.gapsDetected count=1')),
          subDomain: 'processor.gapDetection',
        ),
      ).called(1);
    });

    test('a hard deletion is applied with its clock and recorded', () async {
      const message = SyncMessage.aiConfigDelete(
        id: 'config-id',
        hardDelete: true,
        versionStamp: 7,
        vectorClock: clock,
        originatingHostId: 'peer-host',
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      await clockedProcessor.process(envelope: event, journalDb: journalDb);

      verify(
        () => aiConfigRepository.hardDeleteConfig(
          'config-id',
          fromSync: true,
          versionStamp: 7,
          vectorClock: clock,
        ),
      ).called(1);
      verify(
        () => sequenceLog.recordReceivedEntry(
          entryId: 'config-id',
          vectorClock: clock,
          originatingHostId: 'peer-host',
          payloadType: SyncSequencePayloadType.aiConfig,
        ),
      ).called(1);
    });

    test('a copy from a build before clocks is not tracked', () async {
      final message = SyncMessage.aiConfig(
        aiConfig: fallbackAiConfig,
        status: SyncEntryStatus.update,
        versionStamp: 42,
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      await clockedProcessor.process(envelope: event, journalDb: journalDb);

      verifyNever(
        () => sequenceLog.recordReceivedEntry(
          entryId: any(named: 'entryId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      );
    });

    test('a failure to record is logged and fails the receive, so it is '
        'retried', () async {
      when(
        () => sequenceLog.recordReceivedEntry(
          entryId: any(named: 'entryId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      ).thenThrow(StateError('sequence log closed'));
      final message = SyncMessage.aiConfig(
        aiConfig: fallbackAiConfig,
        status: SyncEntryStatus.update,
        versionStamp: 42,
        vectorClock: clock,
        originatingHostId: 'peer-host',
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      await expectLater(
        clockedProcessor.process(envelope: event, journalDb: journalDb),
        throwsStateError,
      );
      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'processor.recordReceivedAiConfig',
        ),
      ).called(1);
    });
  });

  test('processes saved task filter messages', () async {
    const filter = SavedTaskFilter(
      id: 'stf-1',
      name: 'In progress',
      filter: TasksFilter(selectedTaskStatuses: {'IN_PROGRESS'}),
    );
    const message = SyncMessage.savedTaskFilter(
      filter: filter,
      status: SyncEntryStatus.update,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => savedTaskFiltersRepository.upsert(filter, fromSync: true),
    ).called(1);
  });

  test('processes saved task filter delete messages', () async {
    const id = 'stf-1';
    final deletedAt = DateTime.utc(2024, 3, 15, 12);
    final message = SyncMessage.savedTaskFilterDelete(
      id: id,
      deletedAt: deletedAt,
    );
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => savedTaskFiltersRepository.delete(
        id,
        fromSync: true,
        deletedAt: deletedAt,
      ),
    ).called(1);
  });

  test('processes an unstamped saved task filter delete', () async {
    const id = 'stf-1';
    const message = SyncMessage.savedTaskFilterDelete(id: id);
    when(() => event.text).thenReturn(encodeMessage(message));

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => savedTaskFiltersRepository.delete(
        id,
        fromSync: true,
        deletedAt: null,
      ),
    ).called(1);
  });

  test('processes config flag messages', () async {
    const flag = ConfigFlag(
      name: 'enableDailyOs',
      description: 'Enable DailyOS Page?',
      status: true,
    );
    final message = SyncMessage.configFlag(
      name: flag.name,
      description: flag.description,
      status: flag.status,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(
      () => journalDb.getConfigFlagByName(flag.name),
    ).thenAnswer((_) async => null);

    await processor.process(envelope: event, journalDb: journalDb);

    // Unstamped, from a build before stamps: versioned by when the server
    // received it.
    verify(
      () => journalDb.applyConfigFlagVersion(
        flag,
        updatedAt: DateTime(2024).millisecondsSinceEpoch,
      ),
    ).called(1);
  });

  group('answering a peer that applies in arrival order (ADR 0131)', () {
    const flag = ConfigFlag(name: 'f', description: 'd', status: true);
    late List<SyncMessage> answered;

    setUp(() {
      answered = [];
      processor.answerWithHeld = (message) async => answered.add(message);
      when(
        () => aiConfigRepository.resendHeld(any()),
      ).thenAnswer((_) async {});
    });

    void flagHeld({required bool applied, required int updatedAt}) =>
        when(
          () => journalDb.applyConfigFlagVersion(
            any(),
            updatedAt: any(named: 'updatedAt'),
          ),
        ).thenAnswer(
          (_) async => (
            flag: flag,
            updatedAt: updatedAt,
            applied: applied,
            statusChanged: false,
          ),
        );

    Future<void> receiveFlag({int? updatedAt, bool status = true}) async {
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.configFlag(
            name: flag.name,
            description: flag.description,
            status: status,
            updatedAt: updatedAt,
          ),
        ),
      );
      await processor.process(envelope: event, journalDb: journalDb);
    }

    const heldMessage = SyncMessage.configFlag(
      name: 'f',
      description: 'd',
      status: true,
      updatedAt: 9,
    );

    test('an unstamped flag from an old build is answered with the version '
        'held here', () async {
      flagHeld(applied: false, updatedAt: 9);
      await receiveFlag();
      expect(answered, [heldMessage]);
    });

    test('a stamped flag older than the one held is answered, since an old '
        'build would keep it', () async {
      flagHeld(applied: false, updatedAt: 9);
      await receiveFlag(updatedAt: 5, status: false);
      expect(answered, [heldMessage]);
    });

    test(
      'a stamped flag older than the one held is answered even when it '
      'holds the same value: its stamp is what an old build would keep',
      () async {
        flagHeld(applied: false, updatedAt: 9);
        await receiveFlag(updatedAt: 5);
        expect(answered, [heldMessage]);
        // Compared by its own stamp, not by when the server received it.
        verify(
          () => journalDb.applyConfigFlagVersion(any(), updatedAt: 5),
        ).called(1);
      },
    );

    test('a stamped flag as new as the one held, or newer, is not answered, '
        'so two current builds never answer each other', () async {
      flagHeld(applied: false, updatedAt: 9);
      await receiveFlag(updatedAt: 9);
      flagHeld(applied: true, updatedAt: 12);
      await receiveFlag(updatedAt: 12);
      expect(answered, isEmpty);
    });

    test('a failed answer is logged and the flag is still applied', () async {
      flagHeld(applied: false, updatedAt: 9);
      processor.answerWithHeld = (_) async => throw StateError('outbox down');

      await receiveFlag();

      verify(
        () => loggingService.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'processor.apply.answerWithHeld',
        ),
      ).called(1);
    });

    test('an unstamped ai config, or one older than the version held, has '
        'the held version resent; one as new is not', () async {
      Future<void> receive(int? stamp) async {
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.aiConfig(
              aiConfig: fallbackAiConfig,
              status: SyncEntryStatus.update,
              versionStamp: stamp,
            ),
          ),
        );
        await processor.process(envelope: event, journalDb: journalDb);
      }

      when(
        () => aiConfigRepository.versionStamp(fallbackAiConfig.id),
      ).thenAnswer((_) async => 42);

      await receive(null);
      await receive(40);
      verify(
        () => aiConfigRepository.resendHeld(fallbackAiConfig.id),
      ).called(2);

      await receive(42);
      await receive(50);
      verifyNever(() => aiConfigRepository.resendHeld(any()));
    });

    test('an ai config deletion from an old build has the held version '
        'resent', () async {
      when(() => event.text).thenReturn(
        encodeMessage(const SyncMessage.aiConfigDelete(id: 'cfg')),
      );
      when(
        () => aiConfigRepository.deleteConfig(
          any(),
          fromSync: any(named: 'fromSync'),
          versionStamp: any(named: 'versionStamp'),
        ),
      ).thenAnswer((_) async {});

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => aiConfigRepository.resendHeld('cfg')).called(1);
    });

    test('a failed ai config resend is logged', () async {
      when(
        () => aiConfigRepository.resendHeld(any()),
      ).thenThrow(StateError('closed'));
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.aiConfig(
            aiConfig: fallbackAiConfig,
            status: SyncEntryStatus.update,
          ),
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => loggingService.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'processor.apply.answerLegacyAiConfig',
        ),
      ).called(1);
    });
  });

  group('a synced notification preference (ADR 0073, the settings page)', () {
    late MockNotificationPreferenceEffects effects;

    const stored = ConfigFlag(
      name: enableNotificationsFlag,
      description: 'Enable notifications?',
      status: true,
    );

    SyncMessage flipped({required bool status}) => SyncMessage.configFlag(
      name: stored.name,
      description: stored.description,
      status: status,
    );

    setUp(() {
      effects = MockNotificationPreferenceEffects();
      when(() => effects.apply(any())).thenAnswer((_) async {});
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        notificationPreferenceEffects: (_) => effects,
      );
      when(
        () => journalDb.getConfigFlagByName(stored.name),
      ).thenAnswer((_) async => stored);
    });

    test(
      'a flag this build retired, sent by an older peer, is not brought back',
      () async {
        when(() => event.text).thenReturn(
          encodeMessage(
            const SyncMessage.configFlag(
              name: 'use_isolate_sync',
              description: 'Start the sync isolate?',
              status: true,
            ),
          ),
        );

        await processor.process(envelope: event, journalDb: journalDb);

        verifyNever(
          () => journalDb.applyConfigFlagVersion(
            any(),
            updatedAt: any(named: 'updatedAt'),
          ),
        );
        verifyNever(() => effects.apply(any()));
      },
    );

    test('a flag that changed applies its effects to this device', () async {
      when(() => event.text).thenReturn(encodeMessage(flipped(status: false)));

      await processor.process(envelope: event, journalDb: journalDb);

      // The alarms a preference governs are this device's: a switch flipped
      // on the phone has to reach the laptop's alarms, not only its page.
      verify(
        () => journalDb.applyConfigFlagVersion(
          stored.copyWith(status: false),
          updatedAt: any(named: 'updatedAt'),
        ),
      );
      verify(
        () => effects.apply(stored.copyWith(status: false)),
      ).called(1);
    });

    test('a flag with the status already stored applies nothing', () async {
      when(() => event.text).thenReturn(encodeMessage(flipped(status: true)));

      await processor.process(envelope: event, journalDb: journalDb);

      verifyNever(() => effects.apply(any()));
    });

    test('a flag this device has never seen counts as changed', () async {
      when(
        () => journalDb.getConfigFlagByName(stored.name),
      ).thenAnswer((_) async => null);
      when(() => event.text).thenReturn(encodeMessage(flipped(status: true)));

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => effects.apply(stored)).called(1);
    });

    test(
      'with an after-commit slot the effects are parked, not run inline',
      () async {
        // The owned flag transaction commits before returning; a supplied
        // after-commit sink still controls when platform effects run.
        when(
          () => event.text,
        ).thenReturn(encodeMessage(flipped(status: false)));
        final parked = <Future<void> Function()>[];
        final prepared = await processor.prepare(envelope: event);

        await processor.apply(
          prepared: prepared!,
          journalDb: journalDb,
          afterCommit: parked.add,
        );

        verify(
          () => journalDb.applyConfigFlagVersion(
            stored.copyWith(status: false),
            updatedAt: any(named: 'updatedAt'),
          ),
        );
        verifyNever(() => effects.apply(any()));
        expect(parked, hasLength(1));

        await parked.single();

        verify(
          () => effects.apply(stored.copyWith(status: false)),
        ).called(1);
      },
    );

    for (final failLaterChild in [false, true]) {
      test(
        'a bundled flag completes its effects before the next child '
        '(failure=$failLaterChild)',
        () async {
          when(() => event.text).thenReturn(
            encodeMessage(
              SyncOutboxBundle(
                children: [
                  flipped(status: false),
                  const SyncMessage.aiConfigDelete(id: 'later-child'),
                ],
                originatingHostId: 'host-peer',
              ),
            ),
          );
          when(
            () => aiConfigRepository.deleteConfig(
              'later-child',
              fromSync: true,
              versionStamp: any(named: 'versionStamp'),
            ),
          ).thenAnswer((_) async {
            verify(
              () => effects.apply(stored.copyWith(status: false)),
            ).called(1);
            if (failLaterChild) throw StateError('later child failed');
          });
          final parked = <Future<void> Function()>[];
          final prepared = await processor.prepare(envelope: event);
          final applying = processor.apply(
            prepared: prepared!,
            journalDb: journalDb,
            afterCommit: parked.add,
          );
          if (failLaterChild) {
            await expectLater(applying, throwsA(isA<StateError>()));
          } else {
            await applying;
          }
          verify(
            () => journalDb.applyConfigFlagVersion(
              stored.copyWith(status: false),
              updatedAt: any(named: 'updatedAt'),
            ),
          ).called(1);
          expect(parked, isEmpty);
        },
      );
    }

    test('an unchanged flag parks nothing either', () async {
      when(() => event.text).thenReturn(encodeMessage(flipped(status: true)));
      final parked = <Future<void> Function()>[];
      final prepared = await processor.prepare(envelope: event);

      await processor.apply(
        prepared: prepared!,
        journalDb: journalDb,
        afterCommit: parked.add,
      );

      expect(parked, isEmpty);
    });

    test(
      'without an effects factory the flag is stored and that is all',
      () async {
        processor = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );
        when(
          () => event.text,
        ).thenReturn(encodeMessage(flipped(status: false)));

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          completes,
        );

        verify(
          () => journalDb.applyConfigFlagVersion(
            stored.copyWith(status: false),
            updatedAt: any(named: 'updatedAt'),
          ),
        );
      },
    );
  });

  test(
    'processes synced private flag with private toggle notification',
    () async {
      const flag = ConfigFlag(
        name: 'private',
        description: 'Show private entries?',
        status: false,
      );
      final message = SyncMessage.configFlag(
        name: flag.name,
        description: flag.description,
        status: flag.status,
      );
      when(() => event.text).thenReturn(encodeMessage(message));
      when(
        () => journalDb.getConfigFlagByName(flag.name),
      ).thenAnswer((_) async => null);

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => journalDb.applyConfigFlagVersion(
          flag,
          updatedAt: any(named: 'updatedAt'),
        ),
      ).called(1);
      verify(
        () => updateNotifications.notify(
          {privateToggleNotification},
          fromSync: true,
        ),
      ).called(1);
    },
  );

  group('the private-entries toggle is announced', () {
    void applies(String name, {required bool applied}) {
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.configFlag(
            name: name,
            description: 'd',
            status: true,
            updatedAt: 3,
          ),
        ),
      );
      when(
        () => journalDb.applyConfigFlagVersion(
          any(),
          updatedAt: any(named: 'updatedAt'),
        ),
      ).thenAnswer(
        (_) async => (
          flag: ConfigFlag(name: name, description: 'd', status: true),
          updatedAt: 3,
          applied: applied,
          statusChanged: applied,
        ),
      );
    }

    for (final (name, applied) in [
      ('another flag, applied', true),
      ('the private flag, kept as held', false),
    ]) {
      test('not for $name', () async {
        applies(
          name.startsWith('another') ? 'enableDailyOs' : 'private',
          applied: applied,
        );

        await processor.process(envelope: event, journalDb: journalDb);

        verifyNever(
          () => updateNotifications.notify(
            {privateToggleNotification},
            fromSync: any(named: 'fromSync'),
          ),
        );
      });
    }
  });

  group('SyncEventProcessor listener -', () {
    test('cachePurgeListener with non-smart loader does not crash', () {
      final processorWithFileLoader = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: const FileSyncJournalEntityLoader(),
      );

      expect(() {
        processorWithFileLoader.cachePurgeListener = () {};
      }, returnsNormally);
    });

    test('missingMediaListener with non-smart loader does not crash', () {
      final processorWithFileLoader = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: const FileSyncJournalEntityLoader(),
      );

      expect(() {
        processorWithFileLoader.missingMediaListener = ({
          required entryId,
          required relativePath,
        }) {};
      }, returnsNormally);
    });

    test(
      'missingMediaListener forwards a missing-media miss from the smart '
      'loader — the signal media self-healing is built on',
      () async {
        final tempDir = await _registerTempDocumentsDirectory(
          'descriptor_listener_test',
        );

        final fixedDate = DateTime(2024, 3, 15);
        final image = JournalImage(
          meta: Metadata(
            id: 'img-listener',
            createdAt: fixedDate,
            updatedAt: fixedDate,
            dateFrom: fixedDate,
            dateTo: fixedDate,
          ),
          data: ImageData(
            imageId: 'img-listener',
            imageDirectory: '/images/2024-03-15/',
            imageFile: 'pending.jpg',
            capturedAt: fixedDate,
          ),
        );
        final relJson = '${getRelativeImagePath(image)}.json';
        File(path.join(tempDir.path, stripLeadingSlashes(relJson)))
          ..createSync(recursive: true)
          ..writeAsStringSync(jsonEncode(image.toJson()));

        final attachments = RecordedAttachmentStack(logging: loggingService);
        final loader = SmartJournalEntityLoader(
          attachmentIndex: attachments.index,
          attachmentFetcher: attachments.fetcher,
          loggingService: loggingService,
        );
        final processorWithSmartLoader = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: loader,
        );

        String? pendingPath;
        String? pendingEntryId;
        processorWithSmartLoader.missingMediaListener =
            ({required entryId, required relativePath}) {
              pendingEntryId = entryId;
              pendingPath = relativePath;
            };

        await loader.load(jsonPath: relJson);

        expect(pendingPath, getRelativeImagePath(image));
        // MediaRepairService requests by entry id, so the id must ride along
        // with the path or the miss cannot be turned into a request.
        expect(pendingEntryId, image.meta.id);
      },
    );
  });

  test('EntryLink apply logs from/to IDs and rows affected', () async {
    final link = EntryLink.basic(
      id: 'link-log',
      fromId: 'from-id',
      toId: 'to-id',
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      vectorClock: null,
    );
    final message = SyncMessage.entryLink(
      entryLink: link,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => loggingService.log(
        LogDomain.sync,
        any<String>(
          that: contains('apply entryLink from=from-id to=to-id rows=1'),
        ),
        subDomain: 'processor.apply.entryLink',
      ),
    ).called(1);
  });

  test(
    'EntryLink no-op (rows=0) suppresses apply log and emits diag',
    () async {
      final link = EntryLink.basic(
        id: 'link-noop',
        fromId: 'from-id',
        toId: 'to-id',
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: null,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.initial,
      );
      when(() => event.text).thenReturn(encodeMessage(message));
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 0);

      SyncApplyDiagnostics? seen;
      processor.applyObserver = (d) => seen = d;

      await processor.process(envelope: event, journalDb: journalDb);

      // No apply.entryLink log on rows=0
      verifyNever(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(),
          subDomain: 'apply.entryLink',
        ),
      );

      // Diagnostics captured for pipeline
      expect(seen, isNotNull);
      expect(seen!.payloadType, 'entryLink');
      expect(seen!.conflictStatus, 'entryLink.noop');
      expect(seen!.applied, isFalse);
      expect(seen!.skipReason, JournalUpdateSkipReason.olderOrEqual);

      // Restore default behavior for subsequent tests
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);
    },
  );

  test('EntryLink apply continues when logging throws', () async {
    final link = EntryLink.basic(
      id: 'link-fail',
      fromId: 'from',
      toId: 'to',
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      vectorClock: null,
    );
    final message = SyncMessage.entryLink(
      entryLink: link,
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);
    when(
      () => loggingService.log(
        LogDomain.sync,
        any<String>(),
        subDomain: 'apply.entryLink',
      ),
    ).thenThrow(Exception('logging failed'));

    // Should not throw - logging is best-effort
    await processor.process(envelope: event, journalDb: journalDb);

    verify(() => journalDb.upsertEntryLink(any())).called(1);
    verify(() => updateNotifications.notify(any(), fromSync: true)).called(1);
  });

  test(
    'journal entity loader exception logs missingAttachment subdomain',
    () async {
      const message = SyncMessage.journalEntity(
        id: 'entity-id',
        jsonPath: '/entity.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
      );
      when(() => event.text).thenReturn(encodeMessage(message));
      when(
        () => journalEntityLoader.load(jsonPath: '/entity.json'),
      ).thenThrow(const FileSystemException('missing'));

      await expectLater(
        processor.process(envelope: event, journalDb: journalDb),
        throwsA(isA<FileSystemException>()),
      );
      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'SyncEventProcessor.missingAttachment',
        ),
      ).called(1);
      verifyNever(() => journalDb.updateJournalEntity(any()));
    },
  );

  test('stale descriptor is skipped when local entry is newer', () async {
    final entryId = fallbackJournalEntity.meta.id;
    final message = SyncMessage.journalEntity(
      id: entryId,
      jsonPath: '/entity.json',
      vectorClock: const VectorClock({'a': 10}),
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(
      () => journalEntityLoader.load(
        jsonPath: '/entity.json',
        incomingVectorClock: any(named: 'incomingVectorClock'),
      ),
    ).thenThrow(
      const FileSystemException('stale attachment json after refresh'),
    );
    when(
      () => journalDb.journalEntityByIdIncludingDeleted(entryId),
    ).thenAnswer((_) async => fallbackJournalEntity);

    SyncApplyDiagnostics? captured;
    processor.applyObserver = (diag) => captured = diag;

    await processor.process(envelope: event, journalDb: journalDb);

    expect(captured, isNotNull);
    expect(captured!.skipReason, JournalUpdateSkipReason.olderOrEqual);
    expect(captured!.conflictStatus, contains('a_gt_b'));
    verifyNever(() => journalDb.updateJournalEntity(any()));
  });

  // ADR 0083: a stored deletion supersedes the versions before it too, so a
  // stale descriptor for one of them is skipped rather than retried forever.
  test('stale descriptor is skipped when a newer deletion is stored', () async {
    final entryId = fallbackJournalEntity.meta.id;
    final message = SyncMessage.journalEntity(
      id: entryId,
      jsonPath: '/entity.json',
      vectorClock: const VectorClock({'a': 10}),
      status: SyncEntryStatus.initial,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(
      () => journalEntityLoader.load(
        jsonPath: '/entity.json',
        incomingVectorClock: any(named: 'incomingVectorClock'),
      ),
    ).thenThrow(
      const FileSystemException('stale attachment json after refresh'),
    );
    when(
      () => journalDb.journalEntityById(entryId),
    ).thenAnswer((_) async => null);
    when(
      () => journalDb.journalEntityByIdIncludingDeleted(entryId),
    ).thenAnswer(
      (_) async => fallbackJournalEntity.copyWith(
        meta: fallbackJournalEntity.meta.copyWith(
          vectorClock: const VectorClock({'a': 12}),
          deletedAt: DateTime(2024, 3, 15),
        ),
      ),
    );

    SyncApplyDiagnostics? captured;
    processor.applyObserver = (diag) => captured = diag;

    await processor.process(envelope: event, journalDb: journalDb);

    expect(captured?.skipReason, JournalUpdateSkipReason.olderOrEqual);
    expect(captured?.conflictStatus, contains('a_gt_b'));
    verifyNever(() => journalDb.updateJournalEntity(any()));
  });

  test(
    'stale descriptor skip records sequence log when local entry is equal',
    () async {
      final mockSequenceService = MockSyncSequenceLogService();
      const vc = VectorClock({'a': 11});
      final entryId = fallbackJournalEntity.meta.id;
      final message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: '/entity.json',
        vectorClock: vc,
        status: SyncEntryStatus.initial,
        originatingHostId: 'host-A',
      );
      final processorWithSeq = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        sequenceLogService: mockSequenceService,
      );

      when(() => event.text).thenReturn(encodeMessage(message));
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entity.json',
          incomingVectorClock: any(named: 'incomingVectorClock'),
        ),
      ).thenThrow(
        const FileSystemException('stale attachment json after refresh'),
      );
      when(
        () => journalDb.journalEntityByIdIncludingDeleted(entryId),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(
        () => mockSequenceService.recordReceivedEntry(
          entryId: any(named: 'entryId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      ).thenAnswer((_) async => [(hostId: 'host-A', counter: 10)]);

      SyncApplyDiagnostics? captured;
      processorWithSeq.applyObserver = (diag) => captured = diag;

      await processorWithSeq.process(envelope: event, journalDb: journalDb);

      expect(captured, isNotNull);
      expect(captured!.skipReason, JournalUpdateSkipReason.olderOrEqual);
      expect(captured!.conflictStatus, contains('equal'));
      verify(
        () => mockSequenceService.recordReceivedEntry(
          entryId: entryId,
          vectorClock: vc,
          originatingHostId: 'host-A',
          coveredVectorClocks: null,
          payloadType: any(named: 'payloadType'),
          jsonPath: any(named: 'jsonPath'),
        ),
      ).called(1);
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(that: contains('apply.gapsDetected count=1')),
          subDomain: 'processor.gapDetection',
        ),
      ).called(1);
      verifyNever(() => journalDb.updateJournalEntity(any()));
    },
  );

  test('stale descriptor rethrows when incoming is newer than local', () async {
    final entryId = fallbackJournalEntity.meta.id;
    const incomingVc = VectorClock({'a': 20});
    final message = SyncMessage.journalEntity(
      id: entryId,
      jsonPath: '/entity.json',
      vectorClock: incomingVc,
      status: SyncEntryStatus.initial,
    );
    final existing = fallbackJournalEntity as JournalEntry;
    final olderEntry = JournalEntry(
      meta: existing.meta.copyWith(vectorClock: const VectorClock({'a': 1})),
      entryText: existing.entryText,
      geolocation: existing.geolocation,
    );
    when(() => event.text).thenReturn(encodeMessage(message));
    when(
      () => journalEntityLoader.load(
        jsonPath: '/entity.json',
        incomingVectorClock: any(named: 'incomingVectorClock'),
      ),
    ).thenThrow(
      const FileSystemException('stale attachment json after refresh'),
    );
    when(
      () => journalDb.journalEntityById(entryId),
    ).thenAnswer((_) async => olderEntry);

    await expectLater(
      processor.process(envelope: event, journalDb: journalDb),
      throwsA(isA<FileSystemException>()),
    );
    verify(
      () => loggingService.error(
        LogDomain.sync,
        any<Object>(),
        stackTrace: any<StackTrace>(named: 'stackTrace'),
        subDomain: 'SyncEventProcessor.missingAttachment',
      ),
    ).called(1);
  });

  group('versioned config flag convergence', () {
    test(
      'queue publishes a flag only after the outer commit succeeds',
      () async {
        final peer = JournalDb(inMemoryDatabase: true);
        addTearDown(peer.close);
        const before = ConfigFlag(
          name: 'private',
          description: 'Private',
          status: false,
        );
        await peer.applyConfigFlagVersion(before, updatedAt: 100);
        await peer.customStatement('PRAGMA foreign_keys = ON');
        await peer.customStatement(
          'CREATE TABLE flag_commit_guard (parent_name TEXT REFERENCES '
          'config_flags(name) DEFERRABLE INITIALLY DEFERRED)',
        );
        // Unlike a statement error, this constraint fails at the outer COMMIT.
        // A nested savepoint must not publish cache state that is then rolled back.
        await peer.customStatement(
          'CREATE TRIGGER reject_flag_commit AFTER UPDATE ON config_flag_versions '
          "WHEN NEW.name = 'private' BEGIN INSERT INTO flag_commit_guard "
          "VALUES ('missing-parent'); END",
        );
        final room = MockRoom();
        when(() => room.id).thenReturn(const RoomId('!flags:example.org'));
        final entry = InboundQueueEntry(
          queueId: 1,
          eventId: r'$flag',
          roomId: '!flags:example.org',
          originTs: 200,
          enqueuedAt: 200,
          attempts: 0,
          rawJson: jsonEncode({
            'event_id': r'$flag',
            'room_id': '!flags:example.org',
            'origin_server_ts': 200,
            'type': EventTypes.Message,
            'sender': '@peer:example.org',
            'content': {
              'msgtype': 'com.lotti.sync.message',
              'body': encodeMessage(
                const SyncMessage.configFlag(
                  name: 'private',
                  description: 'Private',
                  status: true,
                  updatedAt: 200,
                ),
              ),
            },
          }),
        );
        final adapter = QueueApplyAdapter(
          processor: processor,
          journalDb: peer,
          logging: loggingService,
          hasOlderActiveEntry: (_) async => false,
        );
        expect(await adapter.bind()(entry), ApplyOutcome.retriable);
        expect(await peer.listConfigFlags().getSingle(), before);
        expect(await peer.getConfigFlagByName('private'), before);
        expect(
          (await peer.select(peer.configFlagVersions).getSingle()).updatedAt,
          100,
        );
        verifyNever(() => updateNotifications.notify(any(), fromSync: true));
        await peer.customStatement('DROP TRIGGER reject_flag_commit');
        expect(await adapter.bind()(entry), ApplyOutcome.applied);
        expect(await peer.getConfigFlag('private'), isTrue);
        expect((await peer.listConfigFlags().getSingle()).status, isTrue);
        expect(
          (await peer.select(peer.configFlagVersions).getSingle()).updatedAt,
          200,
        );
      },
    );

    for (final scenario in ['newer', 'equal', 'legacy']) {
      test(
        '$scenario flag updates converge in opposite delivery orders',
        () async {
          const name = 'formal_flag';
          final first = {
            'runtimeType': 'configFlag',
            'name': name,
            'description': 'Formal flag',
            'status': scenario != 'equal',
            if (scenario != 'legacy') 'updatedAt': 100,
          };
          final second = {
            ...first,
            'status': scenario == 'equal',
            if (scenario != 'legacy')
              'updatedAt': scenario == 'equal' ? 100 : 200,
          };
          for (final order in [
            [first, second, first],
            [second, first, second],
          ]) {
            final peer = JournalDb(inMemoryDatabase: true);
            addTearDown(peer.close);
            for (final payload in order) {
              when(() => event.originServerTs).thenReturn(
                DateTime.fromMillisecondsSinceEpoch(
                  identical(payload, first) ? 100 : 200,
                ),
              );
              // Decode the wire form: the updatedAt field is ignored by the old
              // receiver, so this regression fails behaviorally before the fix.
              when(
                () => event.text,
              ).thenReturn(encodeMessage(SyncMessage.fromJson(payload)));
              await processor.process(envelope: event, journalDb: peer);
            }
            final winner = await peer.getConfigFlagByName(name);
            expect(winner?.status, scenario == 'equal');
            final persisted = await peer.listConfigFlags().getSingle();
            expect(persisted, winner);
          }
        },
      );
    }
  });

  group('atomic synced settings', () {
    late SettingsDb realSettings;

    setUp(() {
      realSettings = SettingsDb(inMemoryDatabase: true);
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: realSettings,
      );
    });

    tearDown(() => realSettings.close());

    final cases = [
      (
        name: 'theme',
        stampKey: 'THEME_PREFS_UPDATED_AT',
        values: {
          'LIGHT_SCHEME': 'Indigo',
          'DARK_SCHEMA': 'Shark',
          'THEME_MODE': 'dark',
          'THEME_PREFS_UPDATED_AT': '100',
        },
        message: const SyncMessage.themingSelection(
          lightThemeName: 'Indigo',
          darkThemeName: 'Shark',
          themeMode: 'dark',
          updatedAt: 100,
          status: SyncEntryStatus.update,
        ),
      ),
      (
        name: 'name',
        stampKey: 'DAILY_OS_USER_NAME_UPDATED_AT',
        values: {
          'DAILY_OS_USER_NAME': 'Sam',
          'DAILY_OS_USER_NAME_UPDATED_AT': '100',
          'DAILY_OS_USER_NAME_SYNCED_AT': '100',
        },
        message: const SyncMessage.dailyOsUserName(
          userName: 'Sam',
          updatedAt: 100,
          status: SyncEntryStatus.update,
        ),
      ),
      (
        name: 'companion',
        stampKey: 'COMPANION_CUSTOMIZATION_UPDATED_AT',
        values: {
          'COMPANION_CUSTOMIZATION': '{"hairStyle":"afro"}',
          'COMPANION_CUSTOMIZATION_UPDATED_AT': '100',
          'COMPANION_CUSTOMIZATION_SYNCED_AT': '100',
        },
        message: const SyncMessage.companionCustomization(
          customization: '{"hairStyle":"afro"}',
          updatedAt: 100,
          status: SyncEntryStatus.update,
        ),
      ),
    ];

    for (final scenario in cases) {
      Future<void> apply() async {
        when(() => event.text).thenReturn(encodeMessage(scenario.message));
        await processor.process(envelope: event, journalDb: journalDb);
      }

      Future<Map<String, String>> stored() async => {
        for (final row in await realSettings.loadSettingsItems(
          scenario.values.keys,
        ))
          row.configKey: row.value,
      };

      test(
        '${scenario.name}: persists all fields and notifies after success',
        () async {
          await apply();
          expect(await stored(), scenario.values);
          expect(
            await realSettings.itemsByKeys(scenario.values.keys),
            scenario.values,
          );
          verify(
            () => updateNotifications.notify({
              settingsNotification,
            }, fromSync: true),
          ).called(1);
        },
      );

      test(
        '${scenario.name}: equal stamps converge in opposite delivery orders',
        () async {
          final winner = SyncMessage.fromJson({
            ...scenario.message.toJson(),
            if (scenario.name == 'theme') 'lightThemeName': 'Zulu',
            if (scenario.name == 'name') 'userName': 'Zoe',
            if (scenario.name == 'companion')
              'customization': '{"hairStyle":"locs"}',
          });
          final winnerValues = {
            ...scenario.values,
            if (scenario.name == 'theme') 'LIGHT_SCHEME': 'Zulu',
            if (scenario.name == 'name') 'DAILY_OS_USER_NAME': 'Zoe',
            if (scenario.name == 'companion')
              'COMPANION_CUSTOMIZATION': '{"hairStyle":"locs"}',
          };
          for (final messages in [
            [scenario.message, winner],
            [winner, scenario.message],
          ]) {
            final peerSettings = SettingsDb(inMemoryDatabase: true);
            addTearDown(peerSettings.close);
            final peerProcessor = SyncEventProcessor(
              loggingService: loggingService,
              updateNotifications: updateNotifications,
              aiConfigRepository: aiConfigRepository,
              savedTaskFiltersRepository: savedTaskFiltersRepository,
              settingsDb: peerSettings,
            );
            for (final message in messages) {
              when(() => event.text).thenReturn(encodeMessage(message));
              await peerProcessor.process(
                envelope: event,
                journalDb: journalDb,
              );
            }
            expect({
              for (final row in await peerSettings.loadSettingsItems(
                winnerValues.keys,
              ))
                row.configKey: row.value,
            }, winnerValues);
            expect(
              await peerSettings.itemsByKeys(winnerValues.keys),
              winnerValues,
            );
          }
        },
      );

      for (final localStamp in ['50', '100', 'invalid']) {
        test('${scenario.name}: accepts local stamp $localStamp', () async {
          await realSettings.saveSettingsItem(scenario.stampKey, localStamp);
          await apply();
          expect(await stored(), scenario.values);
        });
      }

      test(
        '${scenario.name}: ignores a stale envelope without notifying',
        () async {
          await realSettings.saveSettingsItem(scenario.stampKey, '200');
          await apply();
          expect(await stored(), {scenario.stampKey: '200'});
          verifyNever(() => updateNotifications.notify(any(), fromSync: true));
        },
      );

      test(
        '${scenario.name}: queue retries a failed group instead of acknowledging it',
        () async {
          final realJournal = JournalDb(inMemoryDatabase: true);
          addTearDown(realJournal.close);
          final room = MockRoom();
          when(() => room.id).thenReturn(const RoomId('!settings:example.org'));
          final entry = InboundQueueEntry(
            queueId: 1,
            eventId: r'$settings',
            roomId: '!settings:example.org',
            originTs: 100,
            enqueuedAt: 100,
            attempts: 0,
            rawJson: jsonEncode({
              'event_id': r'$settings',
              'room_id': '!settings:example.org',
              'origin_server_ts': 100,
              'type': EventTypes.Message,
              'sender': '@peer:example.org',
              'content': {
                'msgtype': 'com.lotti.sync.message',
                'body': encodeMessage(scenario.message),
              },
            }),
          );
          final adapter = QueueApplyAdapter(
            processor: processor,
            journalDb: realJournal,
            logging: loggingService,
            hasOlderActiveEntry: (_) async => false,
          );
          await realSettings.customStatement(
            'CREATE TRIGGER reject_stamp BEFORE INSERT ON settings '
            "WHEN NEW.config_key = '${scenario.stampKey}' BEGIN "
            "SELECT RAISE(ABORT, 'injected stamp failure'); END",
          );
          expect(await adapter.bind()(entry), ApplyOutcome.retriable);
          expect(await stored(), isEmpty);
          verifyNever(() => updateNotifications.notify(any(), fromSync: true));
          await realSettings.customStatement('DROP TRIGGER reject_stamp');
          expect(await adapter.bind()(entry), ApplyOutcome.applied);
          expect(await stored(), scenario.values);
        },
      );

      for (final failingKey in scenario.values.keys) {
        test(
          '${scenario.name}: rolls back and propagates a failure at $failingKey, then retries',
          () async {
            final before = {
              for (final key in scenario.values.keys)
                key: key == scenario.stampKey ? '50' : 'before',
            };
            await realSettings.saveSettingsItems(before);
            await realSettings.customStatement(
              'CREATE TRIGGER reject_setting BEFORE INSERT ON settings '
              "WHEN NEW.config_key = '$failingKey' BEGIN "
              "SELECT RAISE(ABORT, 'injected settings failure'); END",
            );
            await expectLater(apply(), throwsA(isA<Exception>()));
            expect(await stored(), before);
            expect(await realSettings.itemsByKeys(before.keys), before);
            verifyNever(
              () => updateNotifications.notify(any(), fromSync: true),
            );
            await realSettings.customStatement('DROP TRIGGER reject_setting');
            await apply();
            expect(await stored(), scenario.values);
            expect(
              await realSettings.itemsByKeys(before.keys),
              scenario.values,
            );
            verify(
              () => updateNotifications.notify({
                settingsNotification,
              }, fromSync: true),
            ).called(1);
          },
        );
      }
    }

    test('normalizes an invalid theme mode before committing', () async {
      when(() => event.text).thenReturn(
        encodeMessage(
          const SyncMessage.themingSelection(
            lightThemeName: 'Indigo',
            darkThemeName: 'Shark',
            themeMode: 'invalid_mode',
            updatedAt: 100,
            status: SyncEntryStatus.update,
          ),
        ),
      );
      await processor.process(envelope: event, journalDb: journalDb);
      expect(await realSettings.itemByKey('THEME_MODE'), 'system');
    });
  });

  group('a synced GitHub account', () {
    late GitHubTokenStorage storage;

    setUp(() {
      storage = GitHubTokenStorage(inMemoryKeychain({}), namespace: 'real');
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        gitHubAccountSink: storage.applySynced,
      );
    });

    Future<void> deliver(SyncMessage message) async {
      when(() => event.text).thenReturn(encodeMessage(message));
      await processor.process(envelope: event, journalDb: journalDb);
    }

    SyncMessage account({required int updatedAt, String? token}) =>
        SyncMessage.gitHubAccount(
          updatedAt: updatedAt,
          status: SyncEntryStatus.update,
          token: token == null ? null : SyncSecret(token),
          login: token == null ? null : 'pingu',
        );

    test(
      'lands in this keychain, not yet checked here, and is announced',
      () async {
        await deliver(account(token: 'ghp_synced', updatedAt: 100));

        final held = await storage.read();
        expect(held!.token, 'ghp_synced');
        expect(held.login, 'pingu');
        expect(held.updatedAt, 100);
        expect(held.verified, isFalse);
        verify(
          () => updateNotifications.notify({
            gitHubAccountNotification,
          }, fromSync: true),
        ).called(1);
      },
    );

    test('an older version changes nothing and announces nothing', () async {
      await storage.save(token: 'ghp_here', login: 'pingu');

      await deliver(account(token: 'ghp_late', updatedAt: 100));

      expect(await storage.readToken(), 'ghp_here');
      verifyNever(
        () => updateNotifications.notify({
          gitHubAccountNotification,
        }, fromSync: true),
      );
    });

    test('a disconnection made elsewhere forgets the token here', () async {
      await deliver(account(token: 'ghp_synced', updatedAt: 100));
      await deliver(account(updatedAt: 200));

      expect(await storage.readToken(), isNull);
      expect((await storage.read())!.updatedAt, 200);
    });

    test(
      'a keychain that fails to write logs it and propagates, so the inbound '
      'queue retries it',
      () async {
        final failing = MockSecureStorage();
        when(
          () => failing.read(key: any(named: 'key')),
        ).thenAnswer((_) async => null);
        when(
          () => failing.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenThrow(Exception('keychain locked'));
        processor = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          gitHubAccountSink: GitHubTokenStorage(
            failing,
            namespace: 'real',
          ).applySynced,
        );

        await expectLater(
          deliver(account(token: 'ghp_synced', updatedAt: 100)),
          throwsA(isA<Exception>()),
        );
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
          ),
        ).called(1);
        verifyNever(
          () => updateNotifications.notify({
            gitHubAccountNotification,
          }, fromSync: true),
        );
      },
    );

    test(
      'without a keychain store it is acknowledged and dropped',
      () async {
        processor = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
        );

        await deliver(account(token: 'ghp_synced', updatedAt: 100));

        verifyNever(
          () => updateNotifications.notify({
            gitHubAccountNotification,
          }, fromSync: true),
        );
      },
    );
  });

  group('SyncEventProcessor - Backfill Messages', () {
    test('SyncBackfillRequest throws when no handler configured', () async {
      const message = SyncBackfillRequest(
        entries: [
          BackfillRequestEntry(hostId: 'host-1', counter: 5),
        ],
        requesterId: 'requester-1',
      );

      when(() => event.text).thenReturn(encodeMessage(message));

      // Late-final field: reads before DI assignment must surface as
      // LateInitializationError so misconfigured boot fails loudly rather
      // than silently dropping inbound backfill traffic.
      await expectLater(
        processor.process(envelope: event, journalDb: journalDb),
        throwsA(
          isA<Error>().having(
            (e) => e.toString(),
            'toString',
            contains(
              "Field 'backfillResponseHandler' has not been initialized",
            ),
          ),
        ),
      );
    });

    test(
      'SyncBackfillResponse throws when no handler configured',
      () async {
        const message = SyncBackfillResponse(
          hostId: 'host-1',
          counter: 5,
          deleted: false,
          entryId: 'entry-1',
        );

        when(() => event.text).thenReturn(encodeMessage(message));

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          throwsA(
            isA<Error>().having(
              (e) => e.toString(),
              'toString',
              contains(
                "Field 'backfillResponseHandler' has not been initialized",
              ),
            ),
          ),
        );
      },
    );

    test(
      'SyncBackfillRequest is delegated to handler when configured',
      () async {
        const message = SyncBackfillRequest(
          entries: [
            BackfillRequestEntry(hostId: 'host-1', counter: 5),
          ],
          requesterId: 'requester-1',
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillRequest(any()),
        ).thenAnswer((_) async {});

        processor.backfillResponseHandler = mockHandler;

        when(() => event.text).thenReturn(encodeMessage(message));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => mockHandler.handleBackfillRequest(message)).called(1);
      },
    );

    test(
      'SyncMediaRequest is delegated to the media handler when configured',
      () async {
        const message = SyncMediaRequest(
          entryIds: ['entry-1', 'entry-2'],
          requesterId: 'requester-1',
        );

        final mockHandler = MockMediaRequestHandler();
        when(
          () => mockHandler.handleMediaRequest(any()),
        ).thenAnswer((_) async {});

        processor.mediaRequestHandler = mockHandler;

        when(() => event.text).thenReturn(encodeMessage(message));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => mockHandler.handleMediaRequest(message)).called(1);
      },
    );

    test(
      'SyncMediaRequest without a handler is ignored rather than throwing',
      () async {
        // Unlike backfill, the responder is optional: a build or test harness
        // with no handler wired must drop the request quietly, not fail the
        // inbound event and send it round the retry path forever.
        const message = SyncMediaRequest(
          entryIds: ['entry-1'],
          requesterId: 'requester-1',
        );

        processor.mediaRequestHandler = null;
        when(() => event.text).thenReturn(encodeMessage(message));

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          completes,
        );
      },
    );

    group('deep backfill', () {
      const inventory = SyncDeepBackfillInventory(
        roundId: 'round-1',
        hostId: 'peer-host',
        payloadType: SyncSequencePayloadType.journalEntity,
        batch: 0,
        records: [
          DeepBackfillRecord(id: 'e-1', vectorClock: VectorClock({'p': 1})),
        ],
      );
      const request = SyncDeepBackfillRequest(
        requesterId: 'peer-host',
        targetHostId: 'this-host',
        payloadType: SyncSequencePayloadType.entryLink,
        records: [DeepBackfillRequestRecord(id: 'l-1')],
      );

      test(
        'an inventory batch is diffed by the deep backfill service',
        () async {
          final service = MockDeepBackfillService();
          when(() => service.handleInventory(any())).thenAnswer((_) async {});
          processor.deepBackfillService = service;
          when(() => event.text).thenReturn(encodeMessage(inventory));

          await processor.process(envelope: event, journalDb: journalDb);

          verify(() => service.handleInventory(inventory)).called(1);
          verifyNever(() => service.handleRequest(any()));
        },
      );

      test('a request is answered by the deep backfill service', () async {
        final service = MockDeepBackfillService();
        when(() => service.handleRequest(any())).thenAnswer((_) async {});
        processor.deepBackfillService = service;
        when(() => event.text).thenReturn(encodeMessage(request));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => service.handleRequest(request)).called(1);
        verifyNever(() => service.handleInventory(any()));
      });

      test('without a service both are dropped rather than retried', () async {
        processor.deepBackfillService = null;
        for (final message in <SyncMessage>[inventory, request]) {
          when(() => event.text).thenReturn(encodeMessage(message));
          await expectLater(
            processor.process(envelope: event, journalDb: journalDb),
            completes,
          );
        }
      });
    });

    test(
      'SyncAgentWakeCoordination is handed to the agent wake coordinator',
      () async {
        final message = SyncMessage.agentWakeCoordination(
          agentId: 'agent-1',
          kind: AgentWakeCoordinationKind.claim,
          watermark: const {'host-a': 7},
          readsPrivate: false,
          definitionsDigest: 'sha256-v1:definitions',
          runKey: 'run-1',
          hostId: 'host-peer',
          sentAt: DateTime.utc(2024, 3, 15),
        ) as SyncAgentWakeCoordination;
        final coordinator = MockAgentWakeCoordinator();
        processor.agentWakeCoordinator = coordinator;
        when(() => event.text).thenReturn(encodeMessage(message));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => coordinator.onMessage(message)).called(1);
      },
    );

    test(
      "a 1.1.29 peer's wake coordination message is skipped, not applied",
      () async {
        final coordinator = MockAgentWakeCoordinator();
        processor.agentWakeCoordinator = coordinator;
        when(() => event.text).thenReturn(
          base64.encode(
            utf8.encode(
              json.encode({
                'runtimeType': 'agentWakeCoordination',
                'agentId': 'agent-1',
                'kind': 'claim',
                'stateHash': 'sha256-v1:state',
                'runKey': 'run-1',
                'hostId': 'host-peer',
                'sentAt': '2024-03-15T00:00:00.000Z',
              }),
            ),
          ),
        );

        expect(await processor.prepare(envelope: event), isNull);
        verifyNever(() => coordinator.onMessage(any()));
      },
    );

    test(
      'SyncAgentWakeCoordination without a coordinator is ignored',
      () async {
        // Agents off: the broadcast is runtime state nobody here consumes.
        processor.agentWakeCoordinator = null;
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.agentWakeCoordination(
              agentId: 'agent-1',
              kind: AgentWakeCoordinationKind.done,
              watermark: const {'host-a': 7},
              readsPrivate: false,
              definitionsDigest: 'sha256-v1:definitions',
              runKey: 'run-1',
              hostId: 'host-peer',
              sentAt: DateTime.utc(2024, 3, 15),
            ),
          ),
        );

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          completes,
        );
      },
    );

    test(
      'SyncBackfillResponse is delegated to handler when configured',
      () async {
        const message = SyncBackfillResponse(
          hostId: 'host-1',
          counter: 5,
          deleted: true,
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillResponse(any()),
        ).thenAnswer((_) async {});

        processor.backfillResponseHandler = mockHandler;

        when(() => event.text).thenReturn(encodeMessage(message));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => mockHandler.handleBackfillResponse(message)).called(1);
      },
    );

    test(
      'processes an old SyncBackfillRequest',
      () async {
        const message = SyncBackfillRequest(
          entries: [BackfillRequestEntry(hostId: 'host-1', counter: 5)],
          requesterId: 'requester-1',
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillRequest(any()),
        ).thenAnswer((_) async {});

        // A processor of its own, as at startup
        final processorWithStartup = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );
        processorWithStartup.backfillResponseHandler = mockHandler;

        // Event timestamp is in the past (before startup)
        when(() => event.originServerTs).thenReturn(DateTime(2024));
        when(() => event.text).thenReturn(encodeMessage(message));
        when(() => event.eventId)
            .thenReturn(const EventId('old-backfill-event'));

        await processorWithStartup.process(
          envelope: event,
          journalDb: journalDb,
        );

        // Handler SHOULD be called — old backfill requests are still valid
        // and the response handler's cooldown + rate limiter prevent
        // amplification. Skipping them caused a bidirectional deadlock.
        verify(() => mockHandler.handleBackfillRequest(message)).called(1);
      },
    );

    test(
      'processes old SyncBackfillResponse even without sequence log service',
      () async {
        const message = SyncBackfillResponse(
          hostId: 'host-1',
          counter: 5,
          deleted: false,
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillResponse(any()),
        ).thenAnswer((_) async {});

        final processorWithStartup = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );
        processorWithStartup.backfillResponseHandler = mockHandler;

        when(() => event.originServerTs).thenReturn(DateTime(2024));
        when(() => event.text).thenReturn(encodeMessage(message));
        when(() => event.eventId)
            .thenReturn(const EventId('old-response-event'));

        await processorWithStartup.process(
          envelope: event,
          journalDb: journalDb,
        );

        // Old backfill responses are never skipped — handleBackfillResponse
        // is idempotent, and skipping caused a deadlock when gap detection
        // skips own hostId.
        verify(() => mockHandler.handleBackfillResponse(message)).called(1);
      },
    );

    test('processes old SyncBackfillResponse when entry is missing', () async {
      const message = SyncBackfillResponse(
        hostId: 'host-1',
        counter: 5,
        deleted: false,
      );

      final mockHandler = MockBackfillResponseHandler();
      when(
        () => mockHandler.handleBackfillResponse(any()),
      ).thenAnswer((_) async {});

      final processorWithStartup = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
      );
      processorWithStartup.backfillResponseHandler = mockHandler;

      when(() => event.originServerTs).thenReturn(DateTime(2024));
      when(() => event.text).thenReturn(encodeMessage(message));
      when(() => event.eventId).thenReturn(const EventId('old-response-event'));

      await processorWithStartup.process(envelope: event, journalDb: journalDb);

      verify(() => mockHandler.handleBackfillResponse(message)).called(1);
    });

    test(
      'processes old SyncBackfillResponse even when entry already resolved',
      () async {
        const message = SyncBackfillResponse(
          hostId: 'host-1',
          counter: 5,
          deleted: false,
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillResponse(any()),
        ).thenAnswer((_) async {});

        final processorWithStartup = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );
        processorWithStartup.backfillResponseHandler = mockHandler;

        when(() => event.originServerTs).thenReturn(DateTime(2024));
        when(() => event.text).thenReturn(encodeMessage(message));
        when(() => event.eventId)
            .thenReturn(const EventId('old-response-event'));

        await processorWithStartup.process(
          envelope: event,
          journalDb: journalDb,
        );

        // handleBackfillResponse is idempotent — safe to call even for
        // already-resolved entries.
        verify(() => mockHandler.handleBackfillResponse(message)).called(1);
      },
    );

    test(
      'processes old SyncBackfillResponse even when entry is unknown',
      () async {
        const message = SyncBackfillResponse(
          hostId: 'host-1',
          counter: 5,
          deleted: false,
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillResponse(any()),
        ).thenAnswer((_) async {});

        final processorWithStartup = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );
        processorWithStartup.backfillResponseHandler = mockHandler;

        when(() => event.originServerTs).thenReturn(DateTime(2024));
        when(() => event.text).thenReturn(encodeMessage(message));
        when(() => event.eventId)
            .thenReturn(const EventId('old-response-event'));

        await processorWithStartup.process(
          envelope: event,
          journalDb: journalDb,
        );

        // Old backfill responses are never skipped, regardless of whether
        // the counter exists in the sequence log.
        verify(() => mockHandler.handleBackfillResponse(message)).called(1);
      },
    );

    test(
      'processes a recent SyncBackfillRequest',
      () async {
        const message = SyncBackfillRequest(
          entries: [BackfillRequestEntry(hostId: 'host-1', counter: 5)],
          requesterId: 'requester-1',
        );

        final mockHandler = MockBackfillResponseHandler();
        when(
          () => mockHandler.handleBackfillRequest(any()),
        ).thenAnswer((_) async {});

        final processorWithStartup = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );
        processorWithStartup.backfillResponseHandler = mockHandler;
        // Startup was in the past

        // Event is newer than startup
        when(
          () => event.originServerTs,
        ).thenReturn(DateTime.fromMillisecondsSinceEpoch(1500000000000));
        when(() => event.text).thenReturn(encodeMessage(message));
        when(() => event.eventId)
            .thenReturn(const EventId('new-backfill-event'));

        await processorWithStartup.process(
          envelope: event,
          journalDb: journalDb,
        );

        // Handler SHOULD be called - event is newer than startup
        verify(() => mockHandler.handleBackfillRequest(message)).called(1);
      },
    );
  });

  // Note: Sequence log integration tests for the sync processor are covered
  // by sync_sequence_log_service_test.dart which tests recordReceivedEntry
  // behavior including gap detection and status transitions.

  group('_trace routing', () {
    test(
      'routes through DomainLogger when one is injected and skips the '
      'direct captureEvent fallback',
      () async {
        final domainLogger = MockDomainLogger();
        when(
          () => domainLogger.log(
            any<LogDomain>(),
            any<String>(),
            subDomain: any<String>(named: 'subDomain'),
            level: any<InsightLevel>(named: 'level'),
          ),
        ).thenReturn(null);

        final proc = SyncEventProcessor(
          loggingService: loggingService,
          domainLogger: domainLogger,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
        );

        // Trigger a _trace emission via the undeserializable-skip path.
        when(() => event.text).thenReturn(
          base64.encode(utf8.encode(json.encode(<String, dynamic>{}))),
        );
        await proc.process(envelope: event, journalDb: journalDb);

        verify(
          () => domainLogger.log(
            LogDomain.sync,
            any<String>(
              that: contains('skipping undeserializable sync message'),
            ),
            subDomain: 'processor.skipUnrecoverable',
          ),
        ).called(1);
        verifyNever(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: contains('skipping undeserializable sync message'),
            ),
            subDomain: 'processor.skipUnrecoverable',
          ),
        );
      },
    );
  });

  group('SyncEventProcessor - self-echo skip', () {
    test(
      'treats the local host as unknown when getHost() throws — the event '
      'is still processed (no self-echo skip) and the error is logged',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenThrow(StateError('host boom'));

        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        );

        // Even a message claiming to originate from 'host-self' must be
        // processed when the local host id cannot be resolved.
        const bundle = SyncOutboxBundle(
          children: [SyncMessage.aiConfigDelete(id: 'cfg-err')],
          originatingHostId: 'host-self',
        );
        when(() => event.text).thenReturn(encodeMessage(bundle));

        await processorWithVc.process(envelope: event, journalDb: journalDb);

        verify(
          () => aiConfigRepository.deleteConfig(
            'cfg-err',
            fromSync: true,
            versionStamp: any(named: 'versionStamp'),
          ),
        ).called(1);
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'processor.selfEcho.hostLookup',
          ),
        ).called(1);
      },
    );

    test(
      'short-circuits prepare for any SyncMessage whose originatingHostId '
      'matches the local host — proves a self-echoed bundle never '
      'touches `_resolveOutboxBundleManifest` (no descriptor download, '
      'no manifest gunzip, no per-child saveJson). Independent of the '
      'SentEventRegistry TTL and arrival path so it covers the catch-up '
      'case where the registry has already expired.',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenAnswer((_) async => 'host-self');

        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        );

        const selfBundle = SyncOutboxBundle(
          children: [SyncMessage.aiConfigDelete(id: 'cfg-self')],
          jsonPath: '/outbox_bundles/self.json',
          originatingHostId: 'host-self',
        );
        when(() => event.text).thenReturn(encodeMessage(selfBundle));

        await processorWithVc.process(envelope: event, journalDb: journalDb);

        // The bundle's child (an aiConfigDelete) would normally drive a
        // hardDeleteConfig call inside the unpacker apply phase. With the
        // self-echo short-circuit, prepare returns a PreparedSyncEvent
        // with no resolved bundle and apply no-ops.
        verifyNever(
          () => aiConfigRepository.deleteConfig(
            any<String>(),
            fromSync: any<bool>(named: 'fromSync'),
          ),
        );
      },
    );

    test(
      'still processes a peer-originated SyncOutboxBundle whose '
      'originatingHostId does not match the local host — the self-echo '
      'short-circuit must not eat legitimate inbound work',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenAnswer((_) async => 'host-self');

        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        );

        const peerBundle = SyncOutboxBundle(
          children: [SyncMessage.aiConfigDelete(id: 'cfg-peer')],
          originatingHostId: 'host-peer',
        );
        when(() => event.text).thenReturn(encodeMessage(peerBundle));

        await processorWithVc.process(envelope: event, journalDb: journalDb);

        verify(
          () => aiConfigRepository.deleteConfig(
            'cfg-peer',
            fromSync: true,
            versionStamp: any(named: 'versionStamp'),
          ),
        ).called(1);
      },
    );

    test(
      "skips this device's own SyncAgentWakeCoordination echo — a device "
      'never defers to its own claim',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenAnswer((_) async => 'host-self');
        final coordinator = MockAgentWakeCoordinator();
        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        )..agentWakeCoordinator = coordinator;
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.agentWakeCoordination(
              agentId: 'agent-1',
              kind: AgentWakeCoordinationKind.claim,
              watermark: const {'host-a': 7},
              readsPrivate: false,
              definitionsDigest: 'sha256-v1:definitions',
              runKey: 'run-1',
              hostId: 'host-self',
              sentAt: DateTime.utc(2024, 3, 15),
            ),
          ),
        );

        await processorWithVc.process(envelope: event, journalDb: journalDb);

        verifyNever(() => coordinator.onMessage(any()));
      },
    );

    test(
      'caches the local host id across calls — only one getHost() lookup '
      'per processor instance even after many incoming events that '
      'carry an originatingHostId. The lookup result is stable for the '
      'lifetime of an install, and a per-event call would put the slow '
      'vector-clock service on the apply hot path.',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenAnswer((_) async => 'host-self');

        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        );

        // A SyncEntryLink-style message with originatingHostId set is
        // what triggers the self-echo check (inline-only types like
        // aiConfigDelete have no host id and bypass the lookup
        // entirely). Use a peer host so the check decides "not a
        // self-echo" and the message proceeds through the normal
        // pipeline — the only thing we care about here is that
        // resolveLocalHostId fires exactly once across the three
        // process() calls.
        final peer = SyncMessage.entryLink(
          entryLink: EntryLink.basic(
            id: 'link-cache',
            fromId: 'from',
            toId: 'to',
            createdAt: DateTime.utc(2026, 4, 25),
            updatedAt: DateTime.utc(2026, 4, 25),
            vectorClock: const VectorClock({'host-peer': 1}),
          ),
          status: SyncEntryStatus.initial,
          originatingHostId: 'host-peer',
        );
        when(() => event.text).thenReturn(encodeMessage(peer));

        await processorWithVc.process(envelope: event, journalDb: journalDb);
        await processorWithVc.process(envelope: event, journalDb: journalDb);
        await processorWithVc.process(envelope: event, journalDb: journalDb);

        verify(localVcService.getHost).called(1);
      },
    );

    test(
      'SyncJournalEntity self-echo applies as a no-op — regression for the '
      'crash where prepare flagged self-echo but apply still dereferenced '
      'the unpopulated journalEntity slot and threw `Null check operator '
      'used on a null value`. The crash classified retriable in the queue '
      'adapter and pinned the inbound read marker until maxAttempts gave '
      'up, surfacing as the 29 skipped entries on the Backfill screen. '
      'Apply must short-circuit before _applyJournalEntity bangs on '
      '`preloaded!`.',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenAnswer((_) async => 'host-self');

        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        );

        const message = SyncMessage.journalEntity(
          id: 'entity-self',
          jsonPath: '/entity-self.json',
          vectorClock: VectorClock({'host-self': 1}),
          status: SyncEntryStatus.update,
          originatingHostId: 'host-self',
        );
        when(() => event.text).thenReturn(encodeMessage(message));

        final diags = <SyncApplyDiagnostics>[];
        processorWithVc.applyObserver = diags.add;

        // The prior bug raised `Null check operator used on a null value`
        // here. expectLater would mask future regressions; assert no throw
        // by simply awaiting and then asserting on the side effects.
        await processorWithVc.process(envelope: event, journalDb: journalDb);

        // Self-echo must skip the loader entirely (we already wrote the
        // entity locally before sending) and must not touch the DB.
        verifyNever(
          () => journalEntityLoader.load(
            jsonPath: any<String>(named: 'jsonPath'),
            incomingVectorClock: any<VectorClock>(named: 'incomingVectorClock'),
          ),
        );
        verifyNever(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        );
        // No diagnostics emitted: self-echo is neither applied nor a
        // duplicate skip — the queue commits cleanly so the marker
        // advances.
        expect(diags, isEmpty);
      },
    );

    test(
      'apply() returns null for an isSelfEcho-flagged SyncJournalEntity '
      'even when the journalEntity slot is null — locks the apply-side '
      'invariant so a future refactor cannot reintroduce the null-bang '
      'on `preloaded!`. Driven directly through apply() to keep the '
      'test independent of prepare wiring.',
      () async {
        const message = SyncMessage.journalEntity(
          id: 'entity-self',
          jsonPath: '/entity-self.json',
          vectorClock: VectorClock({'host-self': 1}),
          status: SyncEntryStatus.update,
          originatingHostId: 'host-self',
        );
        final prepared = PreparedSyncEvent.forTesting(
          envelope: event,
          syncMessage: message,
          isSelfEcho: true,
          // journalEntity intentionally left null — that was the crash
          // shape in production.
        );

        final result = await processor.apply(
          prepared: prepared,
          journalDb: journalDb,
        );

        expect(result, isNull);
        verifyNever(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        );
      },
    );

    test(
      'apply() returns null for an isSelfEcho-flagged SyncOutboxBundle '
      'whose resolvedOutboxBundle is null — guards against a future '
      'refactor that could otherwise null-bang in the bundle apply '
      'branch. Self-echo bundles must short-circuit before the per-child '
      'recursion because none of their children were resolved.',
      () async {
        const message = SyncOutboxBundle(
          children: [SyncMessage.aiConfigDelete(id: 'cfg-self')],
          jsonPath: '/outbox_bundles/self.json',
          originatingHostId: 'host-self',
        );
        final prepared = PreparedSyncEvent.forTesting(
          envelope: event,
          syncMessage: message,
          isSelfEcho: true,
          // resolvedOutboxBundle intentionally left null.
        );

        final result = await processor.apply(
          prepared: prepared,
          journalDb: journalDb,
        );

        expect(result, isNull);
        verifyNever(
          () => aiConfigRepository.deleteConfig(
            any<String>(),
            fromSync: any<bool>(named: 'fromSync'),
          ),
        );
      },
    );

    test(
      'apply() returns null for a legacy SyncAgentBundle envelope — the '
      'wire variant is retained for compat but the apply branch is a '
      'no-op so the inbound queue marker advances cleanly.',
      () async {
        const message = SyncMessage.agentBundle(
          agentId: 'agent-self',
          wakeRunKey: 'wake-self',
          jsonPath: '/agent_bundles/self.json',
          originatingHostId: 'host-self',
        );
        final prepared = PreparedSyncEvent.forTesting(
          envelope: event,
          syncMessage: message,
        );

        final result = await processor.apply(
          prepared: prepared,
          journalDb: journalDb,
        );

        expect(result, isNull);
      },
    );

    test(
      'peer-originated SyncJournalEntity still flows through the normal '
      'apply path — the apply-side self-echo guard must not eat '
      'legitimate inbound work. Without this regression-guard test, a '
      'mis-set isSelfEcho default could silently drop every peer event.',
      () async {
        final localVcService = MockVectorClockService();
        when(localVcService.getHost).thenAnswer((_) async => 'host-self');

        final processorWithVc = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          vectorClockService: localVcService,
        );

        const message = SyncMessage.journalEntity(
          id: 'entity-peer',
          jsonPath: '/entity-peer.json',
          vectorClock: VectorClock({'host-peer': 1}),
          status: SyncEntryStatus.update,
          originatingHostId: 'host-peer',
        );
        when(
          () => journalEntityLoader.load(
            jsonPath: '/entity-peer.json',
            incomingVectorClock: const VectorClock({'host-peer': 1}),
          ),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(encodeMessage(message));

        await processorWithVc.process(envelope: event, journalDb: journalDb);

        verify(
          () => journalEntityLoader.load(
            jsonPath: '/entity-peer.json',
            incomingVectorClock: const VectorClock({'host-peer': 1}),
          ),
        ).called(1);
        verify(
          () => journalDb.updateJournalEntity(fallbackJournalEntity),
        ).called(1);
      },
    );
  });

  test(
    'cachePurgeListener forwards to a SmartJournalEntityLoader so a real '
    'stale-descriptor purge invokes the processor-supplied callback',
    () async {
      // The loader caches what it downloads in the documents directory.
      await _registerTempDocumentsDirectory('cache_purge_listener_test');
      const relJson = '/text_entries/2024-01-01/purge.text.json';
      final index = RecordedAttachmentStack(logging: loggingService);
      final ev = MockEvent();
      when(() => ev.eventId).thenReturn(const EventId('evt-purge'));
      when(() => ev.attachmentMimetype).thenReturn('application/json');
      when(() => ev.content).thenReturn({'relativePath': relJson});
      final room = MockRoom();
      final client = MockMatrixClient();
      final database = MockMatrixDatabase();
      when(() => ev.room).thenReturn(room);
      when(() => room.client).thenReturn(client);
      when(() => client.database).thenReturn(database);
      final descriptorUri = Uri.parse('mxc://server/purge');
      when(ev.attachmentOrThumbnailMxcUrl).thenReturn(descriptorUri);
      when(
        () => database.deleteFile(descriptorUri),
      ).thenAnswer((_) async => true);
      when(
        () => loggingService.log(
          any<LogDomain>(),
          any<String>(),
          subDomain: any(named: 'subDomain'),
        ),
      ).thenAnswer((_) {});

      JournalEntry buildEntry(int clock, String text) => JournalEntry(
        meta: Metadata(
          id: 'purge',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
          vectorClock: VectorClock({'n': clock}),
        ),
        entryText: EntryText(plainText: text),
      );

      var downloads = 0;
      when(ev.downloadAndDecryptAttachment).thenAnswer((_) async {
        downloads++;
        final entry = downloads == 1
            ? buildEntry(1, 'stale')
            : buildEntry(
                2,
                'fresh',
              );
        return MatrixFile(
          bytes: Uint8List.fromList(jsonEncode(entry.toJson()).codeUnits),
          name: 'entry.json',
        );
      });
      index.record(ev);

      final loader = SmartJournalEntityLoader(
        attachmentIndex: index.index,
        attachmentFetcher: index.fetcher,
        loggingService: loggingService,
      );
      final processorWithSmartLoader = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: loader,
      );

      var purges = 0;
      processorWithSmartLoader.cachePurgeListener = () => purges++;

      final loaded = await loader.load(
        jsonPath: relJson,
        incomingVectorClock: const VectorClock({'n': 2}),
      );

      // The callback the processor forwarded fired exactly once for the
      // single stale descriptor that was purged before the fresh re-fetch.
      expect(purges, 1);
      expect(loaded.entryText?.plainText, 'fresh');
      verify(() => database.deleteFile(descriptorUri)).called(1);
    },
  );

  test(
    'self-echo lookup swallows a throwing VectorClockService.getHost — the '
    'event is treated as non-self-echo and flows through the normal apply '
    'path while the failure is logged and the null host id is cached',
    () async {
      final localVcService = MockVectorClockService();
      when(localVcService.getHost).thenThrow(Exception('vc unavailable'));

      final processorWithVc = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        vectorClockService: localVcService,
      );

      const message = SyncMessage.journalEntity(
        id: 'entity-vc-throws',
        jsonPath: '/entity-vc-throws.json',
        vectorClock: VectorClock({'host-peer': 1}),
        status: SyncEntryStatus.update,
        originatingHostId: 'host-peer',
      );
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entity-vc-throws.json',
          incomingVectorClock: const VectorClock({'host-peer': 1}),
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(() => event.text).thenReturn(encodeMessage(message));

      // Two events so we can assert the failed lookup is cached: getHost is
      // attempted once, the null result memoized, and the message still
      // applies (not skipped as a self-echo).
      await processorWithVc.process(envelope: event, journalDb: journalDb);
      await processorWithVc.process(envelope: event, journalDb: journalDb);

      verify(localVcService.getHost).called(1);
      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'processor.selfEcho.hostLookup',
        ),
      ).called(1);
      verify(
        () => journalDb.updateJournalEntity(fallbackJournalEntity),
      ).called(2);
    },
  );

  test(
    'SyncEntityDefinition carrying a LabelDefinition upserts it and notifies '
    'the labels channel alongside the entity id',
    () async {
      final message = SyncMessage.entityDefinition(
        entityDefinition: testLabelDefinition1,
        status: SyncEntryStatus.initial,
      );
      when(() => event.text).thenReturn(encodeMessage(message));

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => journalDb.upsertEntityDefinition(testLabelDefinition1),
      ).called(1);
      verify(
        () => updateNotifications.notify(
          {testLabelDefinition1.id, labelsNotification},
          fromSync: true,
        ),
      ).called(1);
    },
  );

  test(
    'SyncEntityDefinition carrying a SpeechDictionaryEntry notifies the '
    'speech dictionary channel',
    () async {
      final entry = SpeechDictionaryEntry(
        id: 'entry-kubernetes',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        term: 'Kubernetes',
        vectorClock: null,
      );
      when(
        () => journalDb.upsertEntityDefinition(entry),
      ).thenAnswer((_) async => 1);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.entityDefinition(
            entityDefinition: entry,
            status: SyncEntryStatus.update,
          ),
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => updateNotifications.notify(
          {entry.id, speechDictionaryNotification},
          fromSync: true,
        ),
      ).called(1);
    },
  );

  test(
    'SyncSyncNodeProfile rethrows and logs when the directory upsert fails so '
    'the inbound event stays eligible for retry',
    () async {
      final repo = MockSyncNodeProfileRepository();
      final profile = SyncNodeProfile(
        hostId: 'peer-fail',
        displayName: 'Flaky',
        platform: 'linux',
        capabilities: const [NodeCapability.ollamaLlm],
        updatedAt: DateTime.utc(2026, 3, 15, 12),
      );
      when(
        () => repo.upsertNode(profile),
      ).thenThrow(Exception('write refused'));

      final processorWithRepo = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        syncNodeProfileRepository: repo,
      );

      when(() => event.text).thenReturn(
        encodeMessage(SyncMessage.syncNodeProfile(profile: profile)),
      );

      await expectLater(
        processorWithRepo.process(envelope: event, journalDb: journalDb),
        throwsA(isA<Exception>()),
      );
      verify(() => repo.upsertNode(profile)).called(1);
      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'apply.upsert',
        ),
      ).called(1);
    },
  );

  group('decodeSyncEventPayload (compute worker entry point)', () {
    glados.Glados(
      glados.any.jsonScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'round-trips any JSON map through base64 -> utf8 -> json',
      (scenario) {
        final original = scenario.jsonMap;
        // The compute worker is fed exactly this encoding by prepare(): the
        // Matrix event body is base64(utf8(json(...))).
        final encoded = base64.encode(utf8.encode(json.encode(original)));

        final decoded = decodeSyncEventPayload(encoded);

        expect(decoded, equals(original), reason: '$scenario');
      },
      tags: 'glados',
    );
  });
}
