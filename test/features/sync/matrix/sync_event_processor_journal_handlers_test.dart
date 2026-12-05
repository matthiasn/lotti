// ignore_for_file: avoid_redundant_argument_values

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_update_result.dart';
import 'package:lotti/features/sync/maintenance_keys.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../ai_consumption/test_utils.dart';
import 'sync_event_processor_test_helpers.dart';

void main() {
  setUpAll(registerSyncProcessorFallbacks);
  setUp(setUpProcessorMocks);

  test('journal receipt retries survive duplicate detection', () async {
    final durableJournal = JournalDb(inMemoryDatabase: true);
    addTearDown(durableJournal.close);
    final sequence = MockSyncSequenceLogService();
    var refuseReceipt = true;
    var receiptAttempts = 0;
    when(
      () => sequence.recordReceivedEntry(
        entryId: any(named: 'entryId'),
        vectorClock: any(named: 'vectorClock'),
        originatingHostId: any(named: 'originatingHostId'),
        coveredVectorClocks: any(named: 'coveredVectorClocks'),
        jsonPath: any(named: 'jsonPath'),
      ),
    ).thenAnswer((_) async {
      receiptAttempts++;
      if (refuseReceipt) throw StateError('receipt unavailable');
      return [];
    });
    final receiver = SyncEventProcessor(
      loggingService: loggingService,
      updateNotifications: updateNotifications,
      aiConfigRepository: aiConfigRepository,
      savedTaskFiltersRepository: savedTaskFiltersRepository,
      settingsDb: settingsDb,
      journalEntityLoader: journalEntityLoader,
      sequenceLogService: sequence,
    );
    final entity = fallbackJournalEntity;
    when(
      () => journalEntityLoader.load(
        jsonPath: '/receipt-retry.json',
        incomingVectorClock: entity.meta.vectorClock,
      ),
    ).thenAnswer((_) async => entity);
    when(() => event.text).thenReturn(
      encodeMessage(
        SyncMessage.journalEntity(
          id: entity.id,
          jsonPath: '/receipt-retry.json',
          vectorClock: entity.meta.vectorClock,
          status: SyncEntryStatus.update,
          originatingHostId: 'a',
        ),
      ),
    );

    for (var attempt = 0; attempt < 2; attempt++) {
      await expectLater(
        receiver.process(envelope: event, journalDb: durableJournal),
        throwsA(isA<StateError>()),
      );
      expect(
        await durableJournal.journalEntityByIdIncludingDeleted(entity.id),
        entity,
      );
    }
    refuseReceipt = false;
    await receiver.process(envelope: event, journalDb: durableJournal);
    expect(receiptAttempts, 3);
    verify(
      () => journalEntityLoader.load(
        jsonPath: '/receipt-retry.json',
        incomingVectorClock: entity.meta.vectorClock,
      ),
    ).called(1);
  });

  group('SyncEventProcessor - attribution projection', () {
    test(
      'projects the AI attribution an applied journal entry carries into the '
      'consumption read model',
      () async {
        final attribution = makeAiWorkAttribution(
          attributionId: 'attribution-waddle-image',
        );
        final image = testImageEntry.copyWith(
          data: testImageEntry.data.copyWith(aiAttribution: attribution),
        );
        final repo = MockConsumptionRepository();
        when(() => repo.upsertAttribution(any())).thenAnswer((_) async {});
        processor.consumptionRepository = repo;
        when(
          () => journalEntityLoader.load(jsonPath: '/image.json'),
        ).thenAnswer((_) async => image);
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.journalEntity(
              id: image.meta.id,
              jsonPath: '/image.json',
              vectorClock: null,
              status: SyncEntryStatus.initial,
            ),
          ),
        );

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => repo.upsertAttribution(attribution)).called(1);
      },
    );
  });

  group('SyncEventProcessor - what an applied entry leaves to do', () {
    void receiveImage() {
      when(
        () => journalEntityLoader.load(jsonPath: '/image.json'),
      ).thenAnswer((_) async => testImageEntry);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.journalEntity(
            id: testImageEntry.meta.id,
            jsonPath: '/image.json',
            vectorClock: null,
            status: SyncEntryStatus.initial,
          ),
        ),
      );
    }

    test(
      'hands an applied entry to onJournalEntityApplied — the items of a '
      'deleted checklist (ADR 0105)',
      () async {
        final applied = <JournalEntity>[];
        processor.onJournalEntityApplied = (entity) async =>
            applied.add(entity);
        receiveImage();

        await processor.process(envelope: event, journalDb: journalDb);

        expect(applied, [testImageEntry]);
      },
    );

    test(
      'releases the vectors held for an applied entry, and not for a refused '
      'one (ADR 0150)',
      () async {
        final sink = MockSyncedEmbeddingSink();
        when(() => sink.onJournalEntityApplied(any())).thenAnswer((_) async {});
        final vectors = MockEmbeddingVectorsSync();
        when(() => vectors.sink).thenReturn(sink);
        processor.embeddingVectors = vectors;
        receiveImage();

        await processor.process(envelope: event, journalDb: journalDb);
        verify(() => sink.onJournalEntityApplied(testImageEntry.id)).called(1);

        when(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        ).thenAnswer(
          (_) async => JournalUpdateResult.skipped(
            reason: JournalUpdateSkipReason.olderOrEqual,
          ),
        );
        await processor.process(envelope: event, journalDb: journalDb);
        verifyNever(() => sink.onJournalEntityApplied(any()));
      },
    );

    test('not an entry the write decision refused', () async {
      final applied = <JournalEntity>[];
      processor.onJournalEntityApplied = (entity) async => applied.add(entity);
      receiveImage();
      when(
        () => journalDb.updateJournalEntity(any<JournalEntity>()),
      ).thenAnswer(
        (_) async => JournalUpdateResult.skipped(
          reason: JournalUpdateSkipReason.olderOrEqual,
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      expect(applied, isEmpty);
    });
  });

  group('SyncEventProcessor - Embedded Entry Links', () {
    test(
      'passes an exact attachment event id into journal payload resolution',
      () async {
        const message = SyncMessage.journalEntity(
          id: 'entry-id',
          jsonPath: '/entry.json',
          vectorClock: null,
          status: SyncEntryStatus.initial,
          attachmentEventId: 'journal-file-event',
        );
        when(
          () => journalEntityLoader.load(
            jsonPath: '/entry.json',
            incomingVectorClock: null,
            attachmentEventId: 'journal-file-event',
          ),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(encodeMessage(message));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(
          () => journalEntityLoader.load(
            jsonPath: '/entry.json',
            incomingVectorClock: null,
            attachmentEventId: 'journal-file-event',
          ),
        ).called(1);
      },
    );

    test(
      'exact journal delivery supplies decoded and canonical payload clocks '
      'to sequence mapping validation and historical repair',
      () async {
        const vectorClock = VectorClock({'remote-host': 3});
        final payload = JournalEntry(
          meta: Metadata(
            id: 'exact-sequence-entry',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            vectorClock: vectorClock,
          ),
          entryText: const EntryText(plainText: 'exact sequence payload'),
        );
        const message = SyncMessage.journalEntity(
          id: 'exact-sequence-entry',
          jsonPath: '/exact-sequence-entry.json',
          vectorClock: vectorClock,
          status: SyncEntryStatus.update,
          attachmentEventId: 'exact-sequence-file-event',
          originatingHostId: 'remote-host',
        );
        final sequenceLog = MockSyncSequenceLogService();
        when(
          () => journalEntityLoader.load(
            jsonPath: '/exact-sequence-entry.json',
            incomingVectorClock: vectorClock,
            attachmentEventId: 'exact-sequence-file-event',
          ),
        ).thenAnswer((_) async => payload);
        when(
          () => sequenceLog.recordReceivedEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: any(named: 'jsonPath'),
            payloadVectorClock: any(named: 'payloadVectorClock'),
            canonicalPayloadVectorClock: any(
              named: 'canonicalPayloadVectorClock',
            ),
          ),
        ).thenAnswer((_) async => []);
        final exactProcessor = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          sequenceLogService: sequenceLog,
        );
        when(() => event.text).thenReturn(encodeMessage(message));

        await exactProcessor.process(envelope: event, journalDb: journalDb);

        verify(
          () => sequenceLog.recordReceivedEntry(
            entryId: 'exact-sequence-entry',
            vectorClock: vectorClock,
            originatingHostId: 'remote-host',
            coveredVectorClocks: null,
            payloadType: SyncSequencePayloadType.journalEntity,
            jsonPath: '/exact-sequence-entry.json',
            payloadVectorClock: vectorClock,
            canonicalPayloadVectorClock: vectorClock,
          ),
        ).called(1);
      },
    );

    test(
      'exact journal with a payload missing its VC skips sequence mapping '
      'after reading the canonical row',
      () async {
        final payload = JournalEntry(
          meta: Metadata(
            id: 'exact-missing-vc',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            vectorClock: null,
          ),
          entryText: const EntryText(plainText: 'missing payload clock'),
        );
        const message = SyncMessage.journalEntity(
          id: 'exact-missing-vc',
          jsonPath: '/exact-missing-vc.json',
          vectorClock: VectorClock({'remote-host': 3}),
          status: SyncEntryStatus.update,
          attachmentEventId: 'exact-missing-vc-event',
          originatingHostId: 'remote-host',
        );
        final sequenceLog = MockSyncSequenceLogService();
        when(
          () => journalEntityLoader.load(
            jsonPath: '/exact-missing-vc.json',
            incomingVectorClock: const VectorClock({'remote-host': 3}),
            attachmentEventId: 'exact-missing-vc-event',
          ),
        ).thenAnswer((_) async => payload);
        when(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        ).thenAnswer(
          (_) async => JournalUpdateResult.skipped(
            reason: JournalUpdateSkipReason.olderOrEqual,
          ),
        );
        when(
          () => journalDb.journalEntityByIdIncludingDeleted('exact-missing-vc'),
        ).thenAnswer((_) async => payload);
        final exactProcessor = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          sequenceLogService: sequenceLog,
        );
        when(() => event.text).thenReturn(encodeMessage(message));

        await exactProcessor.process(envelope: event, journalDb: journalDb);

        verifyNever(
          () => sequenceLog.recordReceivedEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: any(named: 'jsonPath'),
            payloadVectorClock: any(named: 'payloadVectorClock'),
            canonicalPayloadVectorClock: any(
              named: 'canonicalPayloadVectorClock',
            ),
          ),
        );
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(that: contains('reason=payloadMissingVectorClock')),
            subDomain: 'processor.sequenceMapping',
          ),
        ).called(1);
      },
    );

    test(
      'processes embedded links after successful journal entity update',
      () async {
        final link1 = EntryLink.basic(
          id: 'link-1',
          fromId: 'entry-id',
          toId: 'category-1',
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          vectorClock: null,
        );
        final link2 = EntryLink.basic(
          id: 'link-2',
          fromId: 'entry-id',
          toId: 'category-2',
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          vectorClock: null,
        );

        final message = SyncMessage.journalEntity(
          id: 'entry-id',
          jsonPath: '/entry.json',
          vectorClock: null,
          status: SyncEntryStatus.initial,
          entryLinks: [link1, link2],
        );

        when(
          () => journalEntityLoader.load(jsonPath: '/entry.json'),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(encodeMessage(message));
        when(() => journalDb.upsertEntryLink(link1)).thenAnswer((_) async => 1);
        when(() => journalDb.upsertEntryLink(link2)).thenAnswer((_) async => 1);

        await processor.process(envelope: event, journalDb: journalDb);

        // Verify both links were upserted
        verify(() => journalDb.upsertEntryLink(link1)).called(1);
        verify(() => journalDb.upsertEntryLink(link2)).called(1);

        // Verify logging for each embedded link
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: contains(
                'apply entryLink.embedded from=${link1.fromId} to=${link1.toId}',
              ),
            ),
            subDomain: 'processor.apply.entryLink.embedded',
          ),
        ).called(1);

        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: contains(
                'apply entryLink.embedded from=${link2.fromId} to=${link2.toId}',
              ),
            ),
            subDomain: 'processor.apply.entryLink.embedded',
          ),
        ).called(1);

        // Verify summary log includes embedded links count
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(that: contains('embeddedLinks=2/2')),
            subDomain: 'processor.apply',
          ),
        ).called(1);

        // Verify notifications sent for all affected IDs from both links
        verify(
          () => updateNotifications.notify(
            {link1.fromId, link1.toId, link2.toId, linkNotification},
            fromSync: true,
          ),
        ).called(1);
      },
    );

    test('a clockless link, direct or embedded, asks the next start to '
        'stamp it; a clocked one does not', () async {
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);
      final clocked = EntryLink.basic(
        id: 'clocked',
        fromId: 'a',
        toId: 'b',
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
        vectorClock: const VectorClock({'host': 1}),
      );
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.entryLink(
            entryLink: clocked,
            status: SyncEntryStatus.initial,
          ),
        ),
      );
      await processor.process(envelope: event, journalDb: journalDb);
      verifyNever(
        () => settingsDb.saveSettingsItem(clocklessRepairSettingsKey, any()),
      );

      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.entryLink(
            entryLink: clocked.copyWith(id: 'legacy', vectorClock: null),
            status: SyncEntryStatus.initial,
          ),
        ),
      );
      await processor.process(envelope: event, journalDb: journalDb);
      verify(
        () => settingsDb.saveSettingsItem(
          clocklessRepairSettingsKey,
          any(that: startsWith('pending:')),
        ),
      ).called(1);
    });

    test('a clockless link embedded in an entry asks the next start to stamp '
        'it', () async {
      final legacy = EntryLink.basic(
        id: 'legacy-embedded',
        fromId: 'entry-id',
        toId: 'other',
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
        vectorClock: null,
      );
      when(() => journalDb.upsertEntryLink(legacy)).thenAnswer((_) async => 1);
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entry.json',
          incomingVectorClock: any(named: 'incomingVectorClock'),
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(
        () => journalDb.journalEntityByIdIncludingDeleted(any()),
      ).thenAnswer((_) async => null);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.journalEntity(
            id: 'entry-id',
            jsonPath: '/entry.json',
            vectorClock: const VectorClock({'host': 1}),
            status: SyncEntryStatus.update,
            entryLinks: [legacy],
          ),
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => settingsDb.saveSettingsItem(
          clocklessRepairSettingsKey,
          any(that: startsWith('pending:')),
        ),
      ).called(1);
    });

    test('a clocked link embedded in an entry asks for no repair', () async {
      final clocked = EntryLink.basic(
        id: 'clocked-embedded',
        fromId: 'entry-id',
        toId: 'other',
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
        vectorClock: const VectorClock({'host': 2}),
      );
      when(() => journalDb.upsertEntryLink(clocked)).thenAnswer((_) async => 1);
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entry.json',
          incomingVectorClock: any(named: 'incomingVectorClock'),
        ),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(
        () => journalDb.journalEntityByIdIncludingDeleted(any()),
      ).thenAnswer((_) async => null);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.journalEntity(
            id: 'entry-id',
            jsonPath: '/entry.json',
            vectorClock: const VectorClock({'host': 2}),
            status: SyncEntryStatus.update,
            entryLinks: [clocked],
          ),
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => journalDb.upsertEntryLink(clocked)).called(1);
      verifyNever(
        () => settingsDb.saveSettingsItem(clocklessRepairSettingsKey, any()),
      );
    });

    test('a clockless link the journal kept as it was asks for no repair: '
        'only a stored clockless row needs stamping', () async {
      final legacy = EntryLink.basic(
        id: 'legacy-kept',
        fromId: 'a',
        toId: 'b',
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
        vectorClock: null,
      );
      when(() => journalDb.upsertEntryLink(legacy)).thenAnswer((_) async => 0);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.entryLink(
            entryLink: legacy,
            status: SyncEntryStatus.initial,
          ),
        ),
      );

      await processor.process(envelope: event, journalDb: journalDb);

      verifyNever(
        () => settingsDb.saveSettingsItem(clocklessRepairSettingsKey, any()),
      );
    });

    group('a late copy of an entry an old build purged (ADR 0131)', () {
      late MockPurgedEntryGuard guard;
      final link = EntryLink.basic(
        id: 'link-p',
        fromId: 'entry-id',
        toId: 'other',
        createdAt: DateTime(2025),
        updatedAt: DateTime(2025),
        vectorClock: const VectorClock({'host': 1}),
      );
      final message = SyncMessage.journalEntity(
        id: 'entry-id',
        jsonPath: '/entry.json',
        vectorClock: const VectorClock({'old': 1}),
        status: SyncEntryStatus.update,
        entryLinks: [link],
      );

      setUp(() {
        guard = MockPurgedEntryGuard();
        processor.purgedEntryGuard = guard;
        when(
          () => journalEntityLoader.load(
            jsonPath: '/entry.json',
            incomingVectorClock: const VectorClock({'old': 1}),
          ),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(encodeMessage(message));
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(any()),
        ).thenAnswer((_) async => null);
        when(() => journalDb.upsertEntryLink(link)).thenAnswer((_) async => 1);
      });

      test('is not stored, while its embedded links still apply', () async {
        when(
          () => guard.isStaleCopyOfPurged(
            entryId: any(named: 'entryId'),
            incoming: any(named: 'incoming'),
          ),
        ).thenAnswer((_) async => true);

        await processor.process(envelope: event, journalDb: journalDb);

        verifyNever(() => journalDb.updateJournalEntity(any<JournalEntity>()));
        verify(() => journalDb.upsertEntryLink(link)).called(1);
      });

      test('a copy the guard does not recognise is stored as before', () async {
        when(
          () => guard.isStaleCopyOfPurged(
            entryId: any(named: 'entryId'),
            incoming: any(named: 'incoming'),
          ),
        ).thenAnswer((_) async => false);

        await processor.process(envelope: event, journalDb: journalDb);

        verify(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        ).called(1);
      });

      test('an entry still held here is stored as before, without asking the '
          'guard — even one that would call it a purged copy', () async {
        when(
          () => guard.isStaleCopyOfPurged(
            entryId: any(named: 'entryId'),
            incoming: any(named: 'incoming'),
          ),
        ).thenAnswer((_) async => true);
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(any()),
        ).thenAnswer((_) async => fallbackJournalEntity);

        await processor.process(envelope: event, journalDb: journalDb);

        verify(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        ).called(1);
        verifyNever(
          () => guard.isStaleCopyOfPurged(
            entryId: any(named: 'entryId'),
            incoming: any(named: 'incoming'),
          ),
        );
        verifyNever(
          () => loggingService.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'apply.purgedEntry',
          ),
        );
      });

      test('a guard that fails lets the copy through and logs', () async {
        when(
          () => guard.isStaleCopyOfPurged(
            entryId: any(named: 'entryId'),
            incoming: any(named: 'incoming'),
          ),
        ).thenThrow(StateError('closed'));

        await processor.process(envelope: event, journalDb: journalDb);

        verify(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        ).called(1);
        verify(
          () => loggingService.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'apply.purgedEntry',
          ),
        ).called(1);
      });
    });

    test(
      'processes embedded links even when entity update is skipped',
      () async {
        final link = EntryLink.basic(
          id: 'link-1',
          fromId: 'entry-id',
          toId: 'category-1',
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          vectorClock: null,
        );

        final message = SyncMessage.journalEntity(
          id: 'entry-id',
          jsonPath: '/entry.json',
          vectorClock: const VectorClock({'old': 1}),
          status: SyncEntryStatus.initial,
          entryLinks: [link],
        );

        // Create an entry with newer vector clock so update is skipped
        final newerEntry = JournalEntry(
          meta: Metadata(
            id: 'entry-id',
            createdAt: DateTime(2025, 1, 1),
            updatedAt: DateTime(2025, 1, 1),
            dateFrom: DateTime(2025, 1, 1),
            dateTo: DateTime(2025, 1, 1),
            vectorClock: const VectorClock({'new': 2}),
          ),
          entryText: const EntryText(plainText: 'newer'),
        );

        when(
          () => journalEntityLoader.load(
            jsonPath: '/entry.json',
            incomingVectorClock: const VectorClock({'old': 1}),
          ),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(encodeMessage(message));
        when(
          () => journalDb.journalEntityById('entry-id'),
        ).thenAnswer((_) async => newerEntry);
        when(
          () => journalDb.updateJournalEntity(any<JournalEntity>()),
        ).thenAnswer(
          (_) async => JournalUpdateResult.skipped(
            reason: JournalUpdateSkipReason.olderOrEqual,
          ),
        );
        when(() => journalDb.upsertEntryLink(link)).thenAnswer((_) async => 1);

        await processor.process(envelope: event, journalDb: journalDb);

        // Verify link WAS upserted even though entity update was skipped.
        // EntryLinks have their own vector clock for conflict resolution,
        // so they should be processed regardless of journal entity status.
        // This prevents gray calendar entries that rely on links for color lookup.
        verify(() => journalDb.upsertEntryLink(link)).called(1);

        // Verify logging for embedded link processing
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: contains(
                'apply entryLink.embedded from=${link.fromId} to=${link.toId}',
              ),
            ),
            subDomain: 'processor.apply.entryLink.embedded',
          ),
        ).called(1);

        // Verify summary shows 1 embedded link processed
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(that: contains('embeddedLinks=1/1')),
            subDomain: 'processor.apply',
          ),
        ).called(1);

        // Verify notification sent for affected IDs from link
        verify(
          () => updateNotifications.notify(
            {link.fromId, link.toId, linkNotification},
            fromSync: true,
          ),
        ).called(1);
      },
    );

    test(
      'embedded link failure inside the journal-entity apply path aborts '
      'the transaction so the entity row never lands without its links — '
      'redelivery routes the same event to the duplicate path which does '
      'NOT retry link upserts, so a swallowed failure here would leave '
      'permanently missing edges',
      () async {
        final link1 = EntryLink.basic(
          id: 'link-1',
          fromId: 'entry-id',
          toId: 'category-1',
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          vectorClock: null,
        );
        final link2 = EntryLink.basic(
          id: 'link-2',
          fromId: 'entry-id',
          toId: 'category-2',
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          vectorClock: null,
        );

        final message = SyncMessage.journalEntity(
          id: 'entry-id',
          jsonPath: '/entry.json',
          vectorClock: null,
          status: SyncEntryStatus.initial,
          entryLinks: [link1, link2],
        );

        when(
          () => journalEntityLoader.load(jsonPath: '/entry.json'),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(encodeMessage(message));

        // First link fails, second would succeed — but the loop must
        // bail on the first failure and let the transaction roll back.
        when(
          () => journalDb.upsertEntryLink(link1),
        ).thenThrow(Exception('Database error'));
        when(() => journalDb.upsertEntryLink(link2)).thenAnswer((_) async => 1);

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          throwsA(isA<Exception>()),
        );

        // The first link was attempted (and threw); the second was
        // NOT — the loop exits on rethrow.
        verify(() => journalDb.upsertEntryLink(link1)).called(1);
        verifyNever(() => journalDb.upsertEntryLink(link2));

        // The link-level capture still ran before the rethrow so the
        // failure shows up in domain logs.
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Exception>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'apply.entryLink.embedded',
          ),
        ).called(1);
      },
    );

    test('processes empty embedded links list', () async {
      const message = SyncMessage.journalEntity(
        id: 'entry-id',
        jsonPath: '/entry.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
        entryLinks: [],
      );

      when(
        () => journalEntityLoader.load(jsonPath: '/entry.json'),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(() => event.text).thenReturn(encodeMessage(message));

      await processor.process(envelope: event, journalDb: journalDb);

      // Verify no links were upserted
      verifyNever(() => journalDb.upsertEntryLink(any()));

      // Verify summary shows 0/0 embedded links
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(that: contains('embeddedLinks=0/0')),
          subDomain: 'processor.apply',
        ),
      ).called(1);
    });

    test('skips link processing when linkRows is 0 (no-op upsert)', () async {
      final link = EntryLink.basic(
        id: 'link-1',
        fromId: 'entry-id',
        toId: 'category-1',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
        vectorClock: null,
      );

      final message = SyncMessage.journalEntity(
        id: 'entry-id',
        jsonPath: '/entry.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
        entryLinks: [link],
      );

      when(
        () => journalEntityLoader.load(jsonPath: '/entry.json'),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(() => event.text).thenReturn(encodeMessage(message));
      when(() => journalDb.upsertEntryLink(link)).thenAnswer((_) async => 0);

      await processor.process(envelope: event, journalDb: journalDb);

      // Verify link upsert was attempted
      verify(() => journalDb.upsertEntryLink(link)).called(1);

      // Verify no log for link application (rows was 0)
      verifyNever(
        () => loggingService.log(
          any<LogDomain>(),
          any<String>(that: contains('apply entryLink.embedded')),
          subDomain: 'processor.apply.entryLink.embedded',
        ),
      );

      // Verify summary shows 0 processed (since linkRows was 0)
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(that: contains('embeddedLinks=0/1')),
          subDomain: 'processor.apply',
        ),
      ).called(1);

      // Verify notifications were still sent for affected IDs
      verify(
        () => updateNotifications.notify(
          {link.fromId, link.toId, linkNotification},
          fromSync: true,
        ),
      ).called(1);
    });

    test('syncs collapsed state from remote embedded link', () async {
      final incomingLink = EntryLink.basic(
        id: 'link-collapsed',
        fromId: 'entry-id',
        toId: 'category-1',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 2),
        vectorClock: null,
        collapsed: true,
      );

      final message = SyncMessage.journalEntity(
        id: 'entry-id',
        jsonPath: '/entry.json',
        vectorClock: null,
        status: SyncEntryStatus.initial,
        entryLinks: [incomingLink],
      );

      when(
        () => journalEntityLoader.load(jsonPath: '/entry.json'),
      ).thenAnswer((_) async => fallbackJournalEntity);
      when(() => event.text).thenReturn(encodeMessage(message));
      when(
        () => journalDb.upsertEntryLink(any<EntryLink>()),
      ).thenAnswer((_) async => 1);

      await processor.process(envelope: event, journalDb: journalDb);

      // Verify the upserted link has collapsed=true from the incoming link
      final capturedLink =
          verify(
                () => journalDb.upsertEntryLink(captureAny<EntryLink>()),
              ).captured.single
              as EntryLink;
      expect(capturedLink.id, 'link-collapsed');
      expect(capturedLink.collapsed, isTrue);
      expect(capturedLink.updatedAt, DateTime(2025, 1, 2));
    });
  });

  group('SyncEventProcessor - typed EntryLink round-trip (ADR 0042)', () {
    late JournalDb realJournalDb;

    setUp(() {
      realJournalDb = JournalDb(inMemoryDatabase: true);
    });

    tearDown(() async {
      await realJournalDb.close();
    });

    test(
      'a typed blocks link serializes, is received over sync, upserts, and '
      'reads back with its type preserved',
      () async {
        final link = EntryLink.blocks(
          id: 'sync-blocks-link',
          fromId: 'blocker-task',
          toId: 'blocked-task',
          createdAt: DateTime(2024, 6, 1),
          updatedAt: DateTime(2024, 6, 1),
          vectorClock: const VectorClock({'host-sync': 1}),
        );
        final message = SyncMessage.entryLink(
          entryLink: link,
          status: SyncEntryStatus.initial,
        );

        when(() => event.text).thenReturn(encodeMessage(message));

        await processor.process(envelope: event, journalDb: realJournalDb);

        final stored = await realJournalDb.entryLinkById('sync-blocks-link');
        expect(stored, isA<BlocksLink>());
        expect(stored!.fromId, 'blocker-task');
        expect(stored.toId, 'blocked-task');

        final typed = await realJournalDb.typedLinksForTaskIds(
          {'blocked-task'},
          types: {'BlocksLink'},
        );
        expect(typed.map((l) => l.id), ['sync-blocks-link']);
      },
    );

    test(
      'a future/unknown link type received over sync degrades to a plain '
      'BasicLink and upserts without crashing',
      () async {
        final baseMessage = SyncMessage.entryLink(
          entryLink: EntryLink.basic(
            id: 'sync-future-link',
            fromId: 'future-a',
            toId: 'future-b',
            createdAt: DateTime(2024, 6, 2),
            updatedAt: DateTime(2024, 6, 2),
            vectorClock: null,
          ),
          status: SyncEntryStatus.initial,
        );

        // Simulate the wire payload from a build that already knows a
        // relationship type this build doesn't (e.g. a deferred ADR 0042 §3
        // verb like 'causes'): round-trip through real JSON once (so nested
        // `EntryLink.toJson()` materializes into a plain map, matching what
        // actually crosses the wire), then mutate the nested runtimeType to
        // an unknown string.
        final rawJson = jsonDecode(
          jsonEncode(baseMessage.toJson()),
        ) as Map<String, dynamic>;
        (rawJson['entryLink']! as Map<String, dynamic>)['runtimeType'] =
            'causes';

        when(
          () => event.text,
        ).thenReturn(base64.encode(utf8.encode(json.encode(rawJson))));

        await processor.process(envelope: event, journalDb: realJournalDb);

        final stored = await realJournalDb.entryLinkById('sync-future-link');
        expect(stored, isA<BasicLink>());
        expect(stored!.fromId, 'future-a');
        expect(stored.toId, 'future-b');
      },
    );
  });

  group('SyncEventProcessor - superseded link versions', () {
    late JournalDb realJournalDb;

    // Removed on device B after it had device A's version {device-a: 5}. A's
    // clock ran ahead, so B's tombstone keeps A's stamp (linkEditTimestamp).
    final removed = EntryLink.basic(
      id: 'removed-link',
      fromId: 'entry-id',
      toId: 'other-entry',
      createdAt: DateTime(2024, 6, 1),
      updatedAt: DateTime(2100),
      vectorClock: const VectorClock({'device-a': 5, 'device-b': 1}),
      hidden: true,
      deletedAt: DateTime(2024, 6, 2),
    );
    // Device A's version, stamped by a wall clock running ahead.
    final liveSnapshot = EntryLink.basic(
      id: 'removed-link',
      fromId: 'entry-id',
      toId: 'other-entry',
      createdAt: DateTime(2024, 6, 1),
      updatedAt: DateTime(2100),
      vectorClock: const VectorClock({'device-a': 5}),
    );

    late Directory documentsDirectory;

    setUp(() async {
      // Applying the journal entity writes its JSON sidecar.
      documentsDirectory = Directory.systemTemp.createTempSync('lotti_test_');
      getIt.registerSingleton<Directory>(documentsDirectory);
      realJournalDb = JournalDb(inMemoryDatabase: true);
      expect(await realJournalDb.upsertEntryLink(removed), isNot(0));
    });

    tearDown(() async {
      await realJournalDb.close();
      await getIt.unregister<Directory>();
      documentsDirectory.deleteSync(recursive: true);
    });

    test(
      'an entryLink message carrying the version the removal superseded '
      'leaves the link removed',
      () async {
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.entryLink(
              entryLink: liveSnapshot,
              status: SyncEntryStatus.update,
            ),
          ),
        );

        await processor.process(envelope: event, journalDb: realJournalDb);

        expect(await realJournalDb.entryLinkById('removed-link'), removed);
      },
    );

    test(
      'a journal entity embedding a snapshot taken before the removal '
      'leaves the link removed',
      () async {
        when(
          () => journalEntityLoader.load(jsonPath: '/entry.json'),
        ).thenAnswer((_) async => fallbackJournalEntity);
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.journalEntity(
              id: fallbackJournalEntity.meta.id,
              jsonPath: '/entry.json',
              vectorClock: null,
              status: SyncEntryStatus.update,
              entryLinks: [liveSnapshot],
            ),
          ),
        );

        await processor.process(envelope: event, journalDb: realJournalDb);

        // The entity itself was applied — only the stale link was refused.
        expect(
          await realJournalDb.journalEntityById(fallbackJournalEntity.meta.id),
          isNotNull,
        );
        expect(await realJournalDb.entryLinkById('removed-link'), removed);
      },
    );
  });

  group("SyncEventProcessor - a new host's first edit (ADR 0080)", () {
    late JournalDb realJournalDb;
    late Directory documentsDirectory;

    JournalEntry version(String text, Map<String, int> clock) =>
        testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(vectorClock: VectorClock(clock)),
          entryText: EntryText(plainText: text),
        );

    Future<void> receive(JournalEntry incoming) async {
      when(
        () => journalEntityLoader.load(
          jsonPath: '/entry.json',
          incomingVectorClock: any(named: 'incomingVectorClock'),
          attachmentEventId: any(named: 'attachmentEventId'),
        ),
      ).thenAnswer((_) async => incoming);
      when(() => event.text).thenReturn(
        encodeMessage(
          SyncMessage.journalEntity(
            id: incoming.meta.id,
            jsonPath: '/entry.json',
            vectorClock: incoming.meta.vectorClock,
            status: SyncEntryStatus.update,
          ),
        ),
      );
      await processor.process(envelope: event, journalDb: realJournalDb);
    }

    Future<JournalEntry> stored() async =>
        (await realJournalDb.journalEntityById(testTextEntry.meta.id))!
            as JournalEntry;

    setUp(() async {
      documentsDirectory = Directory.systemTemp.createTempSync('lotti_test_');
      getIt.registerSingleton<Directory>(documentsDirectory);
      realJournalDb = JournalDb(inMemoryDatabase: true);
    });

    tearDown(() async {
      await realJournalDb.close();
      await getIt.unregister<Directory>();
      documentsDirectory.deleteSync(recursive: true);
    });

    test(
      'an edit from a host whose first counter is 0 replaces the version it '
      'extends',
      () async {
        // Device B was set up by a build that started counters at 0; its
        // first edit extends A's version by `device-b: 0`.
        await realJournalDb.updateJournalEntity(
          version('written on A', {'device-a': 1}),
        );

        final edit = version('edited on B', {'device-a': 1, 'device-b': 0});
        await receive(edit);

        final row = await stored();
        expect(row.entryText?.plainText, 'edited on B');
        expect(row.meta.vectorClock, edit.meta.vectorClock);
      },
    );

    test(
      "a concurrent edit that lacks only the new host's counter 0 is a "
      'conflict, not an older version',
      () async {
        // A edited again before B's first edit arrived.
        final onA = version('edited again on A', {'device-a': 2});
        await realJournalDb.updateJournalEntity(onA);

        await receive(
          version('edited on B', {'device-a': 1, 'device-b': 0}),
        );

        expect((await stored()).entryText?.plainText, 'edited again on A');
        final conflict = (await realJournalDb.conflictsForEntry(
          onA.meta.id,
        )).firstOrNull;
        expect(conflict, isNotNull);
        expect(conflict!.serialized, contains('edited on B'));
      },
    );
  });

  group('EntryLink sequence log recording -', () {
    late MockSyncSequenceLogService mockSequenceService;

    setUp(() {
      mockSequenceService = MockSyncSequenceLogService();
    });

    test(
      'records entry link in sequence log when vectorClock and originatingHostId present',
      () async {
        const vc = VectorClock({'host-A': 5});
        final link = EntryLink.basic(
          id: 'seq-link-1',
          fromId: 'from-1',
          toId: 'to-1',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: vc,
        );
        final message = SyncMessage.entryLink(
          entryLink: link,
          status: SyncEntryStatus.update,
          originatingHostId: 'host-A',
        );

        when(
          () => mockSequenceService.recordReceivedEntryLink(
            linkId: any(named: 'linkId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
          ),
        ).thenAnswer((_) async => []);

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
        when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

        await processorWithSeq.process(envelope: event, journalDb: journalDb);

        verify(
          () => mockSequenceService.recordReceivedEntryLink(
            linkId: 'seq-link-1',
            vectorClock: vc,
            originatingHostId: 'host-A',
          ),
        ).called(1);
      },
    );

    test(
      'logs gap detection when recordReceivedEntryLink returns gaps',
      () async {
        const vc = VectorClock({'host-B': 10});
        final link = EntryLink.basic(
          id: 'seq-link-gaps',
          fromId: 'from-gap',
          toId: 'to-gap',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: vc,
        );
        final message = SyncMessage.entryLink(
          entryLink: link,
          status: SyncEntryStatus.update,
          originatingHostId: 'host-B',
        );

        when(
          () => mockSequenceService.recordReceivedEntryLink(
            linkId: any(named: 'linkId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
          ),
        ).thenAnswer(
          (_) async => [
            (hostId: 'host-B', counter: 8),
            (hostId: 'host-B', counter: 9),
          ],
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
        when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

        await processorWithSeq.process(envelope: event, journalDb: journalDb);

        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(that: contains('apply.entryLink.gapsDetected count=2')),
            subDomain: 'processor.gapDetection',
          ),
        ).called(1);
      },
    );

    test('rethrows entry-link receipt failures for retry', () async {
      const vc = VectorClock({'host-C': 3});
      final link = EntryLink.basic(
        id: 'seq-link-error',
        fromId: 'from-err',
        toId: 'to-err',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: vc,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.update,
        originatingHostId: 'host-C',
      );

      when(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
        ),
      ).thenThrow(Exception('sequence log error'));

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
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

      // Propagate the failure so the queue retries the receipt.
      await expectLater(
        processorWithSeq.process(envelope: event, journalDb: journalDb),
        throwsA(isA<Exception>()),
      );

      // Verify exception was logged
      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'recordReceived',
        ),
      ).called(1);
    });

    test('skips sequence log when vectorClock is null', () async {
      final link = EntryLink.basic(
        id: 'seq-link-no-vc',
        fromId: 'from-novc',
        toId: 'to-novc',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: null,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.update,
        originatingHostId: 'host-D',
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
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

      await processorWithSeq.process(envelope: event, journalDb: journalDb);

      // Sequence log should NOT be called
      verifyNever(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
        ),
      );
    });

    test('skips sequence log when originatingHostId is null', () async {
      const vc = VectorClock({'host-E': 1});
      final link = EntryLink.basic(
        id: 'seq-link-no-origin',
        fromId: 'from-noorig',
        toId: 'to-noorig',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: vc,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.update,
        // No originatingHostId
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
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

      await processorWithSeq.process(envelope: event, journalDb: journalDb);

      // Sequence log should NOT be called
      verifyNever(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
        ),
      );
    });

    test('records when rows=0 but link exists locally', () async {
      const vc = VectorClock({'host-F': 7});
      final link = EntryLink.basic(
        id: 'seq-link-exists',
        fromId: 'from-exists',
        toId: 'to-exists',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: vc,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.update,
        originatingHostId: 'host-F',
      );

      when(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
        ),
      ).thenAnswer((_) async => []);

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
      // rows=0 (no-op upsert)
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 0);
      // But link exists locally
      when(
        () => journalDb.entryLinkById('seq-link-exists'),
      ).thenAnswer((_) async => link);

      await processorWithSeq.process(envelope: event, journalDb: journalDb);

      // Sequence log SHOULD be called because link exists
      verify(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: 'seq-link-exists',
          vectorClock: vc,
          originatingHostId: 'host-F',
        ),
      ).called(1);
    });

    test(
      'records a refused version whose link is held here under another id',
      () async {
        const vc = VectorClock({'host-H': 3});
        final link = EntryLink.basic(
          id: 'seq-link-other-id',
          fromId: 'from-held',
          toId: 'to-held',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: vc,
        );
        final message = SyncMessage.entryLink(
          entryLink: link,
          status: SyncEntryStatus.update,
          originatingHostId: 'host-H',
        );

        when(
          () => mockSequenceService.recordReceivedEntryLink(
            linkId: any(named: 'linkId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
          ),
        ).thenAnswer((_) async => []);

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
        // Refused: a greater version of the same link has another id.
        when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 0);
        when(
          () => journalDb.entryLinkById('seq-link-other-id'),
        ).thenAnswer((_) async => null);
        when(
          () => journalDb.linksBetween(
            'from-held',
            'to-held',
            type: 'BasicLink',
          ),
        ).thenAnswer((_) async => [link.copyWith(id: 'derived-id')]);

        await processorWithSeq.process(envelope: event, journalDb: journalDb);

        // Received and decided, so backfill stops asking for its counter.
        verify(
          () => mockSequenceService.recordReceivedEntryLink(
            linkId: 'seq-link-other-id',
            vectorClock: vc,
            originatingHostId: 'host-H',
          ),
        ).called(1);
      },
    );

    test(
      'skips recording when rows=0 and link does not exist locally',
      () async {
        const vc = VectorClock({'host-G': 2});
        final link = EntryLink.basic(
          id: 'seq-link-missing',
          fromId: 'from-missing',
          toId: 'to-missing',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: vc,
        );
        final message = SyncMessage.entryLink(
          entryLink: link,
          status: SyncEntryStatus.update,
          originatingHostId: 'host-G',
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
        // rows=0 (no-op upsert)
        when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 0);
        // Link does NOT exist locally
        when(
          () => journalDb.entryLinkById('seq-link-missing'),
        ).thenAnswer((_) async => null);

        await processorWithSeq.process(envelope: event, journalDb: journalDb);

        // Sequence log should NOT be called
        verifyNever(
          () => mockSequenceService.recordReceivedEntryLink(
            linkId: any(named: 'linkId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
          ),
        );
      },
    );

    test('passes coveredVectorClocks to recordReceivedEntryLink', () async {
      const vc = VectorClock({'host-A': 5});
      const coveredClock1 = VectorClock({'host-A': 3});
      const coveredClock2 = VectorClock({'host-A': 4});
      final link = EntryLink.basic(
        id: 'seq-link-covered',
        fromId: 'from-covered',
        toId: 'to-covered',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        vectorClock: vc,
      );
      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.update,
        originatingHostId: 'host-A',
        coveredVectorClocks: [coveredClock1, coveredClock2],
      );

      when(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
          originatingHostId: any(named: 'originatingHostId'),
          coveredVectorClocks: any(named: 'coveredVectorClocks'),
        ),
      ).thenAnswer((_) async => []);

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
      when(() => journalDb.upsertEntryLink(any())).thenAnswer((_) async => 1);

      await processorWithSeq.process(envelope: event, journalDb: journalDb);

      verify(
        () => mockSequenceService.recordReceivedEntryLink(
          linkId: 'seq-link-covered',
          vectorClock: vc,
          originatingHostId: 'host-A',
          coveredVectorClocks: [coveredClock1, coveredClock2],
        ),
      ).called(1);
    });
  });

  group('_maybeSkipSupersededStaleDescriptor error paths -', () {
    // The stored row is testTextEntry, clocked {'a': 11}. Only a version it
    // dominates or equals may be skipped; any other incoming version waits
    // for its attachment, or it would be lost (marked processed, never
    // applied).
    for (final (name, incoming, stored) in <(String, VectorClock?, bool)>[
      ('a newer version', const VectorClock({'a': 12}), true),
      ('a concurrent version', const VectorClock({'b': 1}), true),
      (
        'a version of an entry not stored here',
        const VectorClock({'a': 1}),
        false,
      ),
      ('an unclocked version', null, true),
    ]) {
      test('$name whose attachment is not readable yet is retried, not '
          'skipped', () async {
        final entryId = fallbackJournalEntity.meta.id;
        when(() => event.text).thenReturn(
          encodeMessage(
            SyncMessage.journalEntity(
              id: entryId,
              jsonPath: '/entity.json',
              vectorClock: incoming,
              status: SyncEntryStatus.update,
            ),
          ),
        );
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
        ).thenAnswer((_) async => stored ? fallbackJournalEntity : null);

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          throwsA(isA<FileSystemException>()),
        );
        verifyNever(() => journalDb.updateJournalEntity(any()));
      });
    }

    test(
      'logs an incomparable clock and rethrows the stale-descriptor error '
      'instead of skipping',
      () async {
        // A negative counter makes the incoming clock invalid, so the
        // superseded check cannot decide and must not swallow the failure.
        final entryId = fallbackJournalEntity.meta.id;
        final message = SyncMessage.journalEntity(
          id: entryId,
          jsonPath: '/entity.json',
          vectorClock: const VectorClock({'a': -1}),
          status: SyncEntryStatus.initial,
        );
        when(() => event.text).thenReturn(encodeMessage(message));
        when(
          () => journalEntityLoader.load(
            jsonPath: '/entity.json',
            incomingVectorClock: any(named: 'incomingVectorClock'),
          ),
        ).thenAnswer(
          (_) async => throw const FileSystemException(
            'stale attachment json after refresh',
          ),
        );
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => fallbackJournalEntity);

        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          throwsA(isA<FileSystemException>()),
        );
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(that: isA<VclockException>()),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'apply.staleDescriptor.compare',
          ),
        ).called(1);
      },
    );

    test(
      'logs and returns null when the stored-row lookup throws during '
      'stale-skip lookup',
      () async {
        // Arrange: stale descriptor error + lookup throws → must log and
        // return null (no skip, no rethrow).
        final entryId = fallbackJournalEntity.meta.id;
        final message = SyncMessage.journalEntity(
          id: entryId,
          jsonPath: '/entity.json',
          vectorClock: const VectorClock({'a': 5}),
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
        // The tombstone-aware lookup throws.
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenThrow(Exception('db lookup error'));

        // Act: because the lookup threw and returned null, the stale path
        // falls through to "not superseded → rethrow the FileSystemException".
        await expectLater(
          processor.process(envelope: event, journalDb: journalDb),
          throwsA(isA<FileSystemException>()),
        );

        // The lookup error must be logged under staleDescriptor.lookup.
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'apply.staleDescriptor.lookup',
          ),
        ).called(1);
      },
    );

    test(
      'rethrows receipt failures when skipping a superseded descriptor',
      () async {
        // This path is inside _maybeSkipSupersededStaleDescriptor, after the
        // entity is confirmed superseded, when the sequence log call throws.
        final mockSequenceService = MockSyncSequenceLogService();
        final entryId = fallbackJournalEntity.meta.id;
        const vc = VectorClock({'a': 11}); // equal to testTextEntry's vc
        final message = SyncMessage.journalEntity(
          id: entryId,
          jsonPath: '/entity.json',
          vectorClock: vc,
          status: SyncEntryStatus.initial,
          originatingHostId: 'host-X',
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
        // Local entity has equal vector clock → skip applies.
        when(
          () => journalDb.journalEntityByIdIncludingDeleted(entryId),
        ).thenAnswer((_) async => fallbackJournalEntity);
        // recordReceivedEntry throws → must be caught and logged.
        when(
          () => mockSequenceService.recordReceivedEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: any(named: 'jsonPath'),
          ),
        ).thenThrow(Exception('seq log failure'));

        // The domain row is already present, but its receipt still needs retry.
        await expectLater(
          processorWithSeq.process(envelope: event, journalDb: journalDb),
          throwsA(isA<Exception>()),
        );

        // Verify the sequence-log error was logged under 'recordReceived'.
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'recordReceived',
          ),
        ).called(1);
        // Entity was NOT written.
        verifyNever(() => journalDb.updateJournalEntity(any()));
      },
    );
  });

  group('_persistJournalEntity - applyObserver and sequence log paths -', () {
    test(
      'computes predictedStatus from existing+incoming VCs when applyObserver '
      'is set and both VCs are present',
      () async {
        // Lines 326-327, 329: applyObserver path in _persistJournalEntity.
        // The existing entity has vc {a:5} and the incoming entity has vc
        // {a:11} → incoming is newer → predictedStatus = b_gt_a.
        const incomingVc = VectorClock({'a': 11});
        final incomingEntity = JournalEntry(
          meta: Metadata(
            id: 'pred-entry-id',
            createdAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: incomingVc,
          ),
          entryText: const EntryText(plainText: 'incoming text'),
        );
        final existingEntity = JournalEntry(
          meta: Metadata(
            id: 'pred-entry-id',
            createdAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: const VectorClock({'a': 5}),
          ),
          entryText: const EntryText(plainText: 'existing text'),
        );

        const message = SyncMessage.journalEntity(
          id: 'pred-entry-id',
          jsonPath: '/pred-entry.json',
          vectorClock: incomingVc,
          status: SyncEntryStatus.initial,
        );
        when(() => event.text).thenReturn(encodeMessage(message));
        when(
          () => journalEntityLoader.load(
            jsonPath: '/pred-entry.json',
            incomingVectorClock: incomingVc,
          ),
        ).thenAnswer((_) async => incomingEntity);
        when(
          () => journalDb.journalEntityById('pred-entry-id'),
        ).thenAnswer((_) async => existingEntity);

        SyncApplyDiagnostics? captured;
        processor.applyObserver = (diag) => captured = diag;

        await processor.process(envelope: event, journalDb: journalDb);

        expect(captured, isNotNull);
        // b_gt_a means incoming was newer than existing.
        expect(captured!.conflictStatus, contains('b_gt_a'));
        expect(captured!.applied, isTrue);
        verify(() => journalDb.updateJournalEntity(incomingEntity)).called(1);
      },
    );

    test(
      'markProcessed uses syncMessage.vectorClock when journalEntity.meta '
      'vectorClock is null (line 405: vcB ?? syncMessage.vectorClock)',
      () async {
        // vcB is null → _dedupCache.markProcessed uses syncMessage.vectorClock.
        // Verifiable effect: same event processed twice should be deduped the
        // second time (i.e. the sequence log is NOT called a second time).
        const syncVc = VectorClock({'host-Z': 1});
        final entityWithNoVc = JournalEntry(
          meta: Metadata(
            id: 'no-vc-entry',
            createdAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            // Deliberately null vectorClock so vcB is null.
          ),
          entryText: const EntryText(plainText: 'no vc'),
        );

        const message = SyncMessage.journalEntity(
          id: 'no-vc-entry',
          jsonPath: '/no-vc.json',
          vectorClock: syncVc,
          status: SyncEntryStatus.initial,
        );
        when(() => event.text).thenReturn(encodeMessage(message));
        when(
          () => journalEntityLoader.load(
            jsonPath: '/no-vc.json',
            incomingVectorClock: syncVc,
          ),
        ).thenAnswer((_) async => entityWithNoVc);
        when(
          () => journalDb.journalEntityById('no-vc-entry'),
        ).thenAnswer((_) async => null);

        // First call: entity is applied.
        await processor.process(envelope: event, journalDb: journalDb);
        verify(() => journalDb.updateJournalEntity(entityWithNoVc)).called(1);

        // Second call: deduplicated — markProcessed used syncVc, so the same
        // (id, syncVc) pair is now in the dedup cache.
        await processor.process(envelope: event, journalDb: journalDb);
        // updateJournalEntity must NOT be called a second time.
        verifyNever(() => journalDb.updateJournalEntity(entityWithNoVc));
      },
    );

    test(
      'sequence log entryExistsInJournal fallback: checks the stored row '
      'when updateResult.applied is false (line 423)',
      () async {
        // When the update is skipped but the entity exists locally, the
        // sequence log must still be called.
        final mockSequenceService = MockSyncSequenceLogService();
        const vc = VectorClock({'host-P': 3});
        final incomingEntity = JournalEntry(
          meta: Metadata(
            id: 'skipped-entry',
            createdAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: vc,
          ),
          entryText: const EntryText(plainText: 'skipped'),
        );
        final existingEntity = JournalEntry(
          meta: Metadata(
            id: 'skipped-entry',
            createdAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: const VectorClock({'host-P': 5}),
          ),
          entryText: const EntryText(plainText: 'newer local'),
        );

        const message = SyncMessage.journalEntity(
          id: 'skipped-entry',
          jsonPath: '/skipped.json',
          vectorClock: vc,
          status: SyncEntryStatus.initial,
          originatingHostId: 'host-P',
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
            jsonPath: '/skipped.json',
            incomingVectorClock: vc,
          ),
        ).thenAnswer((_) async => incomingEntity);
        // updateJournalEntity returns skipped (not applied).
        when(
          () => journalDb.updateJournalEntity(incomingEntity),
        ).thenAnswer(
          (_) async => JournalUpdateResult.skipped(
            reason: JournalUpdateSkipReason.olderOrEqual,
          ),
        );
        // the stored-row read returns the existing entity (entity exists locally).
        when(
          () => journalDb.journalEntityByIdIncludingDeleted('skipped-entry'),
        ).thenAnswer((_) async => existingEntity);
        when(
          () => mockSequenceService.recordReceivedEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: any(named: 'jsonPath'),
          ),
        ).thenAnswer((_) async => []);

        await processorWithSeq.process(envelope: event, journalDb: journalDb);

        // The fallback stored-row check ran and found the entity, so
        // recordReceivedEntry must have been called.
        verify(
          () => mockSequenceService.recordReceivedEntry(
            entryId: 'skipped-entry',
            vectorClock: vc,
            originatingHostId: 'host-P',
            coveredVectorClocks: null,
            payloadType: any(named: 'payloadType'),
            jsonPath: '/skipped.json',
          ),
        ).called(1);
      },
    );

    // ADR 0083: a stored deletion is a version like any other.
    group('a refused version over a stored row', () {
      const vc = VectorClock({'host-P': 3});
      final incoming = JournalEntry(
        meta: Metadata(
          id: 'refused-entry',
          createdAt: DateTime(2024, 3, 15),
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: vc,
        ),
        entryText: const EntryText(plainText: 'late copy'),
      );
      final deletion = incoming.copyWith(
        meta: incoming.meta.copyWith(
          vectorClock: const VectorClock({'host-P': 5}),
          deletedAt: DateTime(2024, 3, 16),
        ),
      );

      Future<MockSyncSequenceLogService> receive({
        required bool applied,
        String? attachmentEventId,
      }) async {
        final sequenceLog = MockSyncSequenceLogService();
        final message = SyncMessage.journalEntity(
          id: 'refused-entry',
          jsonPath: '/refused.json',
          vectorClock: vc,
          status: SyncEntryStatus.update,
          originatingHostId: 'host-P',
          attachmentEventId: attachmentEventId,
        );
        when(() => event.text).thenReturn(encodeMessage(message));
        when(
          () => journalEntityLoader.load(
            jsonPath: '/refused.json',
            incomingVectorClock: vc,
            attachmentEventId: attachmentEventId,
          ),
        ).thenAnswer((_) async => incoming);
        when(
          () => journalEntityLoader.load(
            jsonPath: '/refused.json',
            incomingVectorClock: vc,
          ),
        ).thenAnswer((_) async => incoming);
        when(() => journalDb.updateJournalEntity(incoming)).thenAnswer(
          (_) async => applied
              ? JournalUpdateResult.applied()
              : JournalUpdateResult.skipped(
                  reason: JournalUpdateSkipReason.olderOrEqual,
                ),
        );
        // The live read hides the deletion; the stored row is the tombstone.
        when(
          () => journalDb.journalEntityById('refused-entry'),
        ).thenAnswer((_) async => null);
        when(
          () => journalDb.journalEntityByIdIncludingDeleted('refused-entry'),
        ).thenAnswer((_) async => deletion);
        when(
          () => sequenceLog.recordReceivedEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: any(named: 'jsonPath'),
            payloadVectorClock: any(named: 'payloadVectorClock'),
            canonicalPayloadVectorClock: any(
              named: 'canonicalPayloadVectorClock',
            ),
          ),
        ).thenAnswer((_) async => []);
        final processor = SyncEventProcessor(
          loggingService: loggingService,
          updateNotifications: updateNotifications,
          aiConfigRepository: aiConfigRepository,
          savedTaskFiltersRepository: savedTaskFiltersRepository,
          settingsDb: settingsDb,
          journalEntityLoader: journalEntityLoader,
          sequenceLogService: sequenceLog,
        );
        await processor.process(envelope: event, journalDb: journalDb);
        return sequenceLog;
      }

      test('is recorded as received when the stored row is deleted', () async {
        final sequenceLog = await receive(applied: false);

        verify(
          () => sequenceLog.recordReceivedEntry(
            entryId: 'refused-entry',
            vectorClock: vc,
            originatingHostId: 'host-P',
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: '/refused.json',
            payloadVectorClock: any(named: 'payloadVectorClock'),
            canonicalPayloadVectorClock: any(
              named: 'canonicalPayloadVectorClock',
            ),
          ),
        ).called(1);
      });

      test('names the stored deletion as the canonical version', () async {
        final sequenceLog = await receive(
          applied: false,
          attachmentEventId: r'$attachment',
        );

        verify(
          () => sequenceLog.recordReceivedEntry(
            entryId: 'refused-entry',
            vectorClock: vc,
            originatingHostId: 'host-P',
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: '/refused.json',
            payloadVectorClock: vc,
            canonicalPayloadVectorClock: const VectorClock({'host-P': 5}),
          ),
        ).called(1);
      });
    });

    test(
      'logs gap detection trace when recordReceivedEntry returns gaps in '
      '_persistJournalEntity (lines 433-436)',
      () async {
        // recordReceivedEntry returns non-empty gaps → gap trace must be logged.
        final mockSequenceService = MockSyncSequenceLogService();
        const vc = VectorClock({'host-Q': 7});
        final incomingEntity = JournalEntry(
          meta: Metadata(
            id: 'gap-entry',
            createdAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            vectorClock: vc,
          ),
          entryText: const EntryText(plainText: 'gap test'),
        );

        const message = SyncMessage.journalEntity(
          id: 'gap-entry',
          jsonPath: '/gap.json',
          vectorClock: vc,
          status: SyncEntryStatus.initial,
          originatingHostId: 'host-Q',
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
            jsonPath: '/gap.json',
            incomingVectorClock: vc,
          ),
        ).thenAnswer((_) async => incomingEntity);
        when(
          () => journalDb.journalEntityById('gap-entry'),
        ).thenAnswer((_) async => null);
        // recordReceivedEntry returns 3 gap entries.
        when(
          () => mockSequenceService.recordReceivedEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            originatingHostId: any(named: 'originatingHostId'),
            coveredVectorClocks: any(named: 'coveredVectorClocks'),
            payloadType: any(named: 'payloadType'),
            jsonPath: any(named: 'jsonPath'),
          ),
        ).thenAnswer(
          (_) async => [
            (hostId: 'host-Q', counter: 4),
            (hostId: 'host-Q', counter: 5),
            (hostId: 'host-Q', counter: 6),
          ],
        );

        await processorWithSeq.process(envelope: event, journalDb: journalDb);

        // Verify the gap-detection trace was emitted with both the count and
        // the entity id in a single log call.
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: allOf(
                contains('apply.gapsDetected count=3'),
                contains('for entity=gap-entry'),
              ),
            ),
            subDomain: 'processor.gapDetection',
          ),
        ).called(1);
      },
    );
  });
}
