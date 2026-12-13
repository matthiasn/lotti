// ignore_for_file: avoid_redundant_argument_values

import 'package:lotti/services/outbox_service.dart';

import 'outbox_service_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(configureOutboxServiceTestSuite);

  final harness = OutboxServiceTestHarness();

  late MockSyncDatabase syncDatabase;
  late MockDomainLogger loggingService;
  late MockOutboxRepository repository;
  late MockOutboxMessageSender messageSender;
  late MockOutboxProcessor processor;
  late MockJournalDb journalDb;
  late MockVectorClockService vectorClockService;
  late MockUserActivityService userActivityService;
  late Directory documentsDirectory;
  late TestableOutboxService service;

  OutboxService withSequenceLog(SyncSequenceLogService? sequenceLog) =>
      buildSequenceLogService(
        syncDatabase: syncDatabase,
        loggingService: loggingService,
        vectorClockService: vectorClockService,
        journalDb: journalDb,
        documentsDirectory: documentsDirectory,
        userActivityService: userActivityService,
        repository: repository,
        messageSender: messageSender,
        processor: processor,
        gate: createGate(),
        sequenceLogService: sequenceLog,
      );

  setUp(() async {
    await harness.setUp();
    syncDatabase = harness.syncDatabase;
    loggingService = harness.loggingService;
    repository = harness.repository;
    messageSender = harness.messageSender;
    processor = harness.processor;
    journalDb = harness.journalDb;
    vectorClockService = harness.vectorClockService;
    userActivityService = harness.userActivityService;
    documentsDirectory = harness.documentsDirectory;
    service = harness.service;
  });

  tearDown(() async {
    await harness.tearDown();
  });

  OutboxCompanion queuedRow() =>
      verify(
            () => syncDatabase.addOutboxItem(captureAny<OutboxCompanion>()),
          ).captured.single
          as OutboxCompanion;

  SyncMessage decodeRow(OutboxCompanion row) => SyncMessage.fromJson(
    json.decode(row.message.value) as Map<String, dynamic>,
  );

  group('Embedded Entry Links', () {
    test('embeds entry links when enqueueing journal entity', () async {
      const entryId = 'entry-123';
      final link1 = EntryLink.basic(
        id: 'link-1',
        fromId: entryId,
        toId: 'category-1',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
        vectorClock: null,
      );
      // A removed link travels with the entry as its tombstone, so a peer
      // applying this snapshot learns of the removal instead of keeping the
      // link it still holds.
      final link2 = EntryLink.basic(
        id: 'link-2',
        fromId: 'category-2',
        toId: entryId,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 2),
        vectorClock: null,
        hidden: true,
        deletedAt: DateTime(2025, 1, 2),
      );

      // Mock journalDb to return links for this entry (both directions)
      when(
        () => journalDb.linksForEntryIdsBidirectionalIncludingRemoved(const {
          entryId,
        }),
      ).thenAnswer((_) async => [link1, link2]);

      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'host1': 1}),
        ),
        entryText: const EntryText(plainText: 'Test entry'),
      );

      const jsonPath = '/test/path.json';
      harness.stageRow(journalEntity);

      const message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: VectorClock({'host1': 1}),
        status: SyncEntryStatus.initial,
      );

      await service.enqueueMessage(message);

      // Verify links were fetched
      verify(
        () => journalDb.linksForEntryIdsBidirectionalIncludingRemoved(const {
          entryId,
        }),
      ).called(1);

      // Verify logging shows embedded links count
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(
            that: contains(
              'enqueueMessage.attachedLinks id=$entryId count=2 embedded=2 from=1 to=1',
            ),
          ),
          subDomain: 'enqueueMessage.attachLinks',
        ),
      ).called(1);

      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(
            that: allOf([
              contains('type=SyncJournalEntity'),
              contains('embeddedLinks=2'),
            ]),
          ),
          subDomain: 'enqueueMessage',
        ),
      ).called(1);

      // Verify the message was encoded with embedded links
      final companion = queuedRow();
      final encodedMessage =
          json.decode(companion.message.value) as Map<String, dynamic>;
      expect(encodedMessage['entryLinks'], hasLength(2));
      final entryLinks = encodedMessage['entryLinks'] as List<dynamic>;
      final entryLinkIds = entryLinks
          .map((entry) => (entry as Map<String, dynamic>)['id'])
          .toList();
      expect(entryLinkIds, containsAll([link1.id, link2.id]));
      expect(
        entryLinks.map(
          (entry) => EntryLink.fromJson(entry as Map<String, dynamic>),
        ),
        containsAll([link1, link2]),
      );
    });

    test('continues without links when linksForEntryIds fails', () async {
      const entryId = 'entry-456';

      final failure = Exception('Database error');
      when(
        () => journalDb.linksForEntryIdsBidirectionalIncludingRemoved(const {
          entryId,
        }),
      ).thenAnswer((_) async => throw failure);

      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'host1': 1}),
        ),
        entryText: const EntryText(plainText: 'Test entry'),
      );

      const jsonPath = '/test/path2.json';
      harness.stageRow(journalEntity);

      const message = SyncJournalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: VectorClock({'host1': 1}),
        status: SyncEntryStatus.initial,
      );

      // Should not throw
      await service.enqueueMessage(message);

      // Verify exception was logged
      verify(
        () => loggingService.error(
          LogDomain.sync,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'enqueueMessage.fetchLinks',
        ),
      ).called(1);

      expect(
        decodeRow(queuedRow()),
        message.copyWith(
          originatingHostId: 'hostA',
          coveredVectorClocks: const [
            VectorClock({'host1': 1}),
          ],
        ),
      );
    });

    test('does not log attachedLinks when no links found', () async {
      const entryId = 'entry-789';

      // Mock journalDb to return empty list
      when(
        () => journalDb.linksForEntryIdsBidirectionalIncludingRemoved(const {
          entryId,
        }),
      ).thenAnswer((_) async => []);

      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'host1': 1}),
        ),
        entryText: const EntryText(plainText: 'Test entry'),
      );

      const jsonPath = '/test/path3.json';
      harness.stageRow(journalEntity);

      const message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: VectorClock({'host1': 1}),
        status: SyncEntryStatus.initial,
      );

      await service.enqueueMessage(message);

      // Verify links were fetched
      verify(
        () => journalDb.linksForEntryIdsBidirectionalIncludingRemoved(const {
          entryId,
        }),
      ).called(1);

      // Verify attachedLinks log was NOT called (no links to attach)
      verifyNever(
        () => loggingService.log(
          any<LogDomain>(),
          any<String>(that: contains('enqueueMessage.attachedLinks')),
          subDomain: any(named: 'subDomain'),
        ),
      );

      // Verify no-links log was emitted
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(that: contains('enqueueMessage.noLinks id=$entryId')),
          subDomain: 'enqueueMessage.attachLinks',
        ),
      ).called(1);

      // Verify embeddedLinks=0 in the log
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(
            that: allOf([
              contains('type=SyncJournalEntity'),
              contains('embeddedLinks=0'),
            ]),
          ),
          subDomain: 'enqueueMessage',
        ),
      ).called(1);
    });
  });

  group('EntryLink sequence log recording -', () {
    late MockSyncSequenceLogService sequenceLogService;
    late OutboxService serviceWithSequenceLog;

    setUp(() {
      sequenceLogService = MockSyncSequenceLogService();
    });

    tearDown(() async {
      await serviceWithSequenceLog.dispose();
    });

    test(
      'records entry link in sequence log when vectorClock present',
      () async {
        const vc = VectorClock({'host-A': 10});
        final link = SyncEntryLink(
          entryLink: EntryLink.basic(
            id: 'link-seq-1',
            fromId: 'A',
            toId: 'B',
            createdAt: DateTime(2024, 1, 1),
            updatedAt: DateTime(2024, 1, 1),
            vectorClock: vc,
          ),
          status: SyncEntryStatus.initial,
        );

        when(
          () => sequenceLogService.recordSentEntryLink(
            linkId: any(named: 'linkId'),
            vectorClock: any(named: 'vectorClock'),
          ),
        ).thenAnswer((_) async {});

        serviceWithSequenceLog = withSequenceLog(sequenceLogService);

        await serviceWithSequenceLog.enqueueMessage(link);

        verify(
          () => sequenceLogService.recordSentEntryLink(
            linkId: 'link-seq-1',
            vectorClock: vc,
          ),
        ).called(1);
      },
    );

    test('skips sequence log recording when vectorClock is null', () async {
      final link = SyncEntryLink(
        entryLink: EntryLink.basic(
          id: 'link-no-vc',
          fromId: 'X',
          toId: 'Y',
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 1),
          vectorClock: null,
        ),
        status: SyncEntryStatus.initial,
      );

      serviceWithSequenceLog = withSequenceLog(sequenceLogService);

      await serviceWithSequenceLog.enqueueMessage(link);

      expect(
        decodeRow(queuedRow()),
        link.copyWith(originatingHostId: 'hostA'),
      );
      verifyNever(
        () => sequenceLogService.recordSentEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
        ),
      );
    });

    test('handles recordSentEntryLink errors gracefully', () async {
      const vc = VectorClock({'host-B': 5});
      final link = SyncEntryLink(
        entryLink: EntryLink.basic(
          id: 'link-error',
          fromId: 'P',
          toId: 'Q',
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 1),
          vectorClock: vc,
        ),
        status: SyncEntryStatus.initial,
      );

      final failure = Exception('sequence log error');
      when(
        () => sequenceLogService.recordSentEntryLink(
          linkId: any(named: 'linkId'),
          vectorClock: any(named: 'vectorClock'),
        ),
      ).thenAnswer((_) async => throw failure);

      serviceWithSequenceLog = withSequenceLog(sequenceLogService);

      await serviceWithSequenceLog.enqueueMessage(link);

      expect(
        decodeRow(queuedRow()),
        link.copyWith(originatingHostId: 'hostA', coveredVectorClocks: [vc]),
      );
      verify(
        () => loggingService.error(
          LogDomain.sync,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'recordSent',
        ),
      ).called(1);
    });

    test('skips recording when sequenceLogService is null', () async {
      const vc = VectorClock({'host-C': 7});
      final link = SyncEntryLink(
        entryLink: EntryLink.basic(
          id: 'link-no-service',
          fromId: 'M',
          toId: 'N',
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 1),
          vectorClock: vc,
        ),
        status: SyncEntryStatus.initial,
      );

      // Service without sequenceLogService
      serviceWithSequenceLog = withSequenceLog(null);

      await serviceWithSequenceLog.enqueueMessage(link);
      expect(
        decodeRow(queuedRow()),
        link.copyWith(originatingHostId: 'hostA', coveredVectorClocks: [vc]),
      );
    });
  });

  group('Agent sequence log recording -', () {
    late MockSyncSequenceLogService sequenceLogService;
    late OutboxService serviceWithSequenceLog;

    setUp(() {
      sequenceLogService = MockSyncSequenceLogService();
    });

    tearDown(() async {
      await serviceWithSequenceLog.dispose();
    });

    test(
      'records agent entity in sequence log when vectorClock present',
      () async {
        const vc = VectorClock({'host-A': 10});
        final entity = AgentDomainEntity.agent(
          id: 'agent-seq-1',
          agentId: 'agent-seq-1',
          kind: 'task_agent',
          displayName: 'Test',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: vc,
        );

        final message = SyncMessage.agentEntity(
          agentEntity: entity,
          status: SyncEntryStatus.update,
        );

        when(
          () => sequenceLogService.recordSentEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async {});

        serviceWithSequenceLog = withSequenceLog(sequenceLogService);

        await serviceWithSequenceLog.enqueueMessage(message);

        verify(
          () => sequenceLogService.recordSentEntry(
            entryId: 'agent-seq-1',
            vectorClock: vc,
            payloadType: SyncSequencePayloadType.agentEntity,
          ),
        ).called(1);
      },
    );

    test(
      'records agent link in sequence log when vectorClock present',
      () async {
        const vc = VectorClock({'host-B': 5});
        final link = AgentLink.basic(
          id: 'link-seq-1',
          fromId: 'agent-1',
          toId: 'state-1',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: vc,
        );

        final message = SyncMessage.agentLink(
          agentLink: link,
          status: SyncEntryStatus.update,
        );

        when(
          () => sequenceLogService.recordSentEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async {});

        serviceWithSequenceLog = withSequenceLog(sequenceLogService);

        await serviceWithSequenceLog.enqueueMessage(message);

        verify(
          () => sequenceLogService.recordSentEntry(
            entryId: 'link-seq-1',
            vectorClock: vc,
            payloadType: SyncSequencePayloadType.agentLink,
          ),
        ).called(1);
      },
    );

    test('skips agent entity recording when vectorClock is null', () async {
      final entity = AgentDomainEntity.agent(
        id: 'agent-no-vc',
        agentId: 'agent-no-vc',
        kind: 'task_agent',
        displayName: 'No VC',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: null,
      );

      final message = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      serviceWithSequenceLog = withSequenceLog(sequenceLogService);

      await serviceWithSequenceLog.enqueueMessage(message);

      expect((decodeRow(queuedRow()) as SyncAgentEntity).agentEntity, entity);
      verifyNever(
        () => sequenceLogService.recordSentEntry(
          entryId: any(named: 'entryId'),
          vectorClock: any(named: 'vectorClock'),
          payloadType: any(named: 'payloadType'),
        ),
      );
    });

    test(
      'handles recordSentEntry errors gracefully for agent entity',
      () async {
        const vc = VectorClock({'host-C': 3});
        final entity = AgentDomainEntity.agent(
          id: 'agent-err',
          agentId: 'agent-err',
          kind: 'task_agent',
          displayName: 'Err',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: vc,
        );

        final message = SyncMessage.agentEntity(
          agentEntity: entity,
          status: SyncEntryStatus.update,
        );

        final failure = Exception('sequence log error');
        when(
          () => sequenceLogService.recordSentEntry(
            entryId: any(named: 'entryId'),
            vectorClock: any(named: 'vectorClock'),
            payloadType: any(named: 'payloadType'),
          ),
        ).thenAnswer((_) async => throw failure);

        serviceWithSequenceLog = withSequenceLog(sequenceLogService);

        await serviceWithSequenceLog.enqueueMessage(message);

        expect((decodeRow(queuedRow()) as SyncAgentEntity).agentEntity, entity);
        verify(
          () => loggingService.error(
            LogDomain.sync,
            failure,
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'recordSent',
          ),
        ).called(1);
      },
    );
  });

  group('Message preparation', () {
    test('prepareJournalEntity adds originatingHostId when null', () async {
      const entryId = 'entry-with-no-host';
      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'hostA': 1}),
        ),
        entryText: const EntryText(plainText: 'Test entry'),
      );

      final jsonPath = relativeEntityPath(journalEntity);
      harness.stageRow(journalEntity);

      final message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: const VectorClock({'hostA': 1}),
        status: SyncEntryStatus.initial,
        // originatingHostId is null
      );

      await service.enqueueMessage(message);

      // Verify the message was enqueued with originatingHostId set
      final companion = queuedRow();
      final decodedMessage = decodeRow(companion);

      expect(decodedMessage, isA<SyncJournalEntity>());
      final journalMsg = decodedMessage as SyncJournalEntity;
      // hostA is the mock value returned by vectorClockService.getHost()
      expect(journalMsg.originatingHostId, 'hostA');
    });

    test('prepareJournalEntity preserves existing originatingHostId', () async {
      const entryId = 'entry-with-existing-host';
      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'hostA': 1}),
        ),
        entryText: const EntryText(plainText: 'Test entry'),
      );

      final jsonPath = relativeEntityPath(journalEntity);
      harness.stageRow(journalEntity);

      final message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: const VectorClock({'hostA': 1}),
        status: SyncEntryStatus.initial,
        originatingHostId: 'originalHost', // Already set
      );

      await service.enqueueMessage(message);

      final companion = queuedRow();
      final decodedMessage = decodeRow(companion);

      final journalMsg = decodedMessage as SyncJournalEntity;
      // Should preserve the original value, not overwrite
      expect(journalMsg.originatingHostId, 'originalHost');
    });

    test('prepareJournalEntity merges coveredVectorClocks', () async {
      const entryId = 'entry-for-vc-merge';
      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'hostA': 3}),
        ),
        entryText: const EntryText(plainText: 'Test entry'),
      );

      final jsonPath = relativeEntityPath(journalEntity);
      harness.stageRow(journalEntity);

      final message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: const VectorClock({'hostA': 3}),
        status: SyncEntryStatus.update,
        coveredVectorClocks: const [
          VectorClock({'hostA': 1}),
          VectorClock({'hostA': 2}),
          // Repeated versions must be covered exactly once.
          VectorClock({'hostA': 2}),
        ],
      );

      await service.enqueueMessage(message);

      final companion = queuedRow();
      final decodedMessage = decodeRow(companion);

      final journalMsg = decodedMessage as SyncJournalEntity;
      expect(
        journalMsg.coveredVectorClocks,
        unorderedEquals(const [
          VectorClock({'hostA': 1}),
          VectorClock({'hostA': 2}),
          VectorClock({'hostA': 3}),
        ]),
      );
    });

    test('prepareEntryLink adds originatingHostId when null', () async {
      final link = EntryLink.basic(
        id: 'link-no-host',
        fromId: 'entry-A',
        toId: 'entry-B',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
        vectorClock: const VectorClock({'hostA': 1}),
      );

      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.initial,
        // originatingHostId is null
      );

      await service.enqueueMessage(message);

      final companion = queuedRow();
      final decodedMessage = decodeRow(companion);

      final linkMsg = decodedMessage as SyncEntryLink;
      expect(linkMsg.originatingHostId, 'hostA');
    });

    test('prepareEntryLink merges coveredVectorClocks', () async {
      final link = EntryLink.basic(
        id: 'link-for-vc-merge',
        fromId: 'entry-A',
        toId: 'entry-B',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
        vectorClock: const VectorClock({'hostA': 3}),
      );

      final message = SyncMessage.entryLink(
        entryLink: link,
        status: SyncEntryStatus.update,
        coveredVectorClocks: const [
          VectorClock({'hostA': 1}),
          VectorClock({'hostA': 2}),
          // Repeated versions must be covered exactly once.
          VectorClock({'hostA': 2}),
        ],
      );

      await service.enqueueMessage(message);

      final companion = queuedRow();
      final decodedMessage = decodeRow(companion);

      final linkMsg = decodedMessage as SyncEntryLink;
      expect(
        linkMsg.coveredVectorClocks,
        unorderedEquals(const [
          VectorClock({'hostA': 1}),
          VectorClock({'hostA': 2}),
          VectorClock({'hostA': 3}),
        ]),
      );
    });

    test(
      'prepareMessage passes through non-entity messages unchanged',
      () async {
        final message = SyncMessage.themingSelection(
          lightThemeName: 'Light',
          darkThemeName: 'Dark',
          themeMode: 'system',
          updatedAt: DateTime(2025, 1, 1).millisecondsSinceEpoch,
          status: SyncEntryStatus.update,
        );

        await service.enqueueMessage(message);

        final companion = queuedRow();
        final decodedMessage = decodeRow(companion);

        expect(decodedMessage, message);
      },
    );

    test(
      'SyncAgentEntity enqueues with correct subject and saves JSON',
      () async {
        final entity = AgentDomainEntity.agent(
          id: 'agent-xyz',
          agentId: 'agent-xyz',
          kind: 'task_agent',
          displayName: 'Café 🐧',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        final message = SyncMessage.agentEntity(
          agentEntity: entity,
          status: SyncEntryStatus.update,
        );

        await service.enqueueMessage(message);

        final companion = queuedRow();
        expect(companion.subject.value, 'agentEntity:agent-xyz');
        expect(companion.outboxEntryId.value, 'agent-xyz');

        // Verify JSON was saved to disk
        final expectedPath =
            '${documentsDirectory.path}/agent_entities/agent-xyz.json';
        final onDisk = json.decode(
          await File(expectedPath).readAsString(),
        ) as Map<String, dynamic>;
        expect(AgentDomainEntity.fromJson(onDisk), entity);

        // Verify the enriched message has jsonPath set
        final storedMessage = decodeRow(companion) as SyncAgentEntity;
        expect(storedMessage.jsonPath, '/agent_entities/agent-xyz.json');
        expect(storedMessage.agentEntity, entity);
        expect(
          companion.payloadSize.value,
          utf8.encode(companion.message.value).length,
        );

        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: allOf([
                contains('type=SyncAgentEntity'),
                contains('subject=agentEntity:agent-xyz'),
              ]),
            ),
            subDomain: 'enqueueMessage',
          ),
        ).called(1);
      },
    );

    test(
      'SyncAgentLink enqueues with correct subject and saves JSON',
      () async {
        final link = AgentLink.agentTask(
          id: 'link-abc',
          fromId: 'agent-1',
          toId: 'task-1',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        final message = SyncMessage.agentLink(
          agentLink: link,
          status: SyncEntryStatus.update,
        );

        await service.enqueueMessage(message);

        final companion = queuedRow();
        expect(companion.subject.value, 'agentLink:link-abc');
        expect(companion.outboxEntryId.value, 'link-abc');

        // Verify JSON was saved to disk
        final expectedPath =
            '${documentsDirectory.path}/agent_links/link-abc.json';
        final onDisk = json.decode(
          await File(expectedPath).readAsString(),
        ) as Map<String, dynamic>;
        expect(AgentLink.fromJson(onDisk), link);

        // Verify the enriched message has jsonPath set
        final storedMessage = decodeRow(companion) as SyncAgentLink;
        expect(storedMessage.jsonPath, '/agent_links/link-abc.json');
        expect(storedMessage.agentLink, link);
        expect(
          companion.payloadSize.value,
          utf8.encode(companion.message.value).length,
        );

        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: allOf([
                contains('type=SyncAgentLink'),
                contains('subject=agentLink:link-abc'),
              ]),
            ),
            subDomain: 'enqueueMessage',
          ),
        ).called(1);
      },
    );

    test('SyncAgentEntity skips enqueue when entity is null', () async {
      const message = SyncMessage.agentEntity(status: SyncEntryStatus.update);

      await service.enqueueMessage(message);

      verifyNever(() => syncDatabase.addOutboxItem(any<OutboxCompanion>()));
      verify(
        () => loggingService.log(
          LogDomain.sync,
          'enqueue.skip agentEntity is null',
          subDomain: 'enqueueMessage',
        ),
      ).called(1);
    });

    test('SyncAgentLink skips enqueue when link is null', () async {
      const message = SyncMessage.agentLink(status: SyncEntryStatus.update);

      await service.enqueueMessage(message);

      verifyNever(() => syncDatabase.addOutboxItem(any<OutboxCompanion>()));
      verify(
        () => loggingService.log(
          LogDomain.sync,
          'enqueue.skip agentLink is null',
          subDomain: 'enqueueMessage',
        ),
      ).called(1);
    });

    test('SyncAgentEntity enqueues fallback when saveJson fails', () async {
      final failure = Exception('disk full');
      final failingService = harness.buildService(
        activityGate: createGate(),
        ownsActivityGate: false,
        saveJsonHandler: (_, _) async => throw failure,
      );

      final entity = AgentDomainEntity.agent(
        id: 'fail-agent',
        agentId: 'fail-agent',
        kind: 'task_agent',
        displayName: 'Fail',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: DateTime(2024, 3, 15),
        updatedAt: DateTime(2024, 3, 15),
        vectorClock: null,
      );

      final message = SyncMessage.agentEntity(
        agentEntity: entity,
        status: SyncEntryStatus.update,
      );

      await failingService.enqueueMessage(message);

      // Fallback item still enqueued
      final companion = queuedRow();
      expect(companion.subject.value, 'agentEntity:fail-agent');
      expect(companion.outboxEntryId.value, 'fail-agent');

      // A retry can only reconstruct the file from the inline entity.
      final fallback = decodeRow(companion) as SyncAgentEntity;
      expect(fallback.agentEntity, entity);
      expect(fallback.jsonPath, isNull);
      expect(fallback.status, SyncEntryStatus.update);
      verify(
        () => loggingService.error(
          LogDomain.sync,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'enqueueMessage.saveAgentPayload',
        ),
      ).called(1);
    });

    test(
      'an agent entity whose id escapes the documents root is skipped and '
      'logged — the unencoded agent path builder makes a traversal id reach '
      'the !isWithin guard, unlike notification paths which are URL-encoded',
      () async {
        // `relativeAgentEntityPath` does NOT URL-encode the id, so an id
        // with `../` segments produces a path that normalizes outside the
        // docs root and trips the `!p.isWithin` guard.
        final entity = AgentDomainEntity.agent(
          id: '../../escape',
          agentId: '../../escape',
          kind: 'task_agent',
          displayName: 'Escape',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: const {},
          currentStateId: 'state-1',
          config: const AgentConfig(),
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          vectorClock: null,
        );

        await service.enqueueMessage(
          SyncMessage.agentEntity(
            agentEntity: entity,
            status: SyncEntryStatus.update,
          ),
        );

        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(
              that: contains('enqueue.skip invalid agent payload path'),
            ),
            subDomain: 'enqueueMessage',
          ),
        ).called(1);
        // Nothing was persisted: the row is never created for an
        // out-of-root payload path.
        verifyNever(() => syncDatabase.addOutboxItem(any<OutboxCompanion>()));
      },
    );
  });

  group('links capped at maxEmbeddedEntryLinks -', () {
    test('when more than maxEmbeddedEntryLinks links exist, '
        'only the last maxEmbeddedEntryLinks are embedded', () async {
      const entryId = 'entry-many-links';
      const excess = 5;
      final tooManyLinks = [
        for (var i = 0; i < SyncTuning.maxEmbeddedEntryLinks + excess; i++)
          EntryLink.basic(
            id: 'link-$i',
            fromId: entryId,
            toId: 'target-$i',
            createdAt: DateTime(2025, 1, 1),
            updatedAt: DateTime(2025, 1, 1),
            vectorClock: null,
          ),
      ];

      when(
        () => journalDb.linksForEntryIdsBidirectionalIncludingRemoved(const {
          entryId,
        }),
      ).thenAnswer((_) async => tooManyLinks);

      final journalEntity = JournalEntity.journalEntry(
        meta: Metadata(
          id: entryId,
          createdAt: DateTime(2025, 1, 1),
          updatedAt: DateTime(2025, 1, 1),
          dateFrom: DateTime(2025, 1, 1),
          dateTo: DateTime(2025, 1, 1),
          vectorClock: const VectorClock({'hostA': 1}),
        ),
        entryText: const EntryText(plainText: 'many links'),
      );

      const jsonPath = '/test/many-links.json';
      harness.stageRow(journalEntity);

      const message = SyncMessage.journalEntity(
        id: entryId,
        jsonPath: jsonPath,
        vectorClock: VectorClock({'hostA': 1}),
        status: SyncEntryStatus.initial,
      );

      await service.enqueueMessage(message);

      final companion = queuedRow();
      final journal = decodeRow(companion) as SyncJournalEntity;
      expect(journal.entryLinks, orderedEquals(tooManyLinks.skip(excess)));
      // Verify the log message shows the total count and capped count.
      verify(
        () => loggingService.log(
          LogDomain.sync,
          any<String>(
            that: contains(
              'count=${SyncTuning.maxEmbeddedEntryLinks + excess} '
              'embedded=${SyncTuning.maxEmbeddedEntryLinks}',
            ),
          ),
          subDomain: 'enqueueMessage.attachLinks',
        ),
      ).called(1);
    });
  });

  group('JournalAudio attachments', () {
    for (final (status, includeAttachments, resend, shouldAttach) in [
      (SyncEntryStatus.initial, false, false, true),
      (SyncEntryStatus.update, false, false, false),
      (SyncEntryStatus.update, true, false, true),
      (SyncEntryStatus.update, false, true, true),
    ]) {
      test(
        '$status with includeAttachments=$includeAttachments and resend=$resend '
        'records the correct path and byte count',
        () async {
          const entryId = 'audio-entry';
          const audioDir = '/audio/recordings/';
          const audioFile = 'recording.aac';
          const bytes = [0, 1, 2, 3];
          const version = VectorClock({'hostA': 2});
          final start = DateTime(2024, 3, 15, 10);
          final end = DateTime(2024, 3, 15, 11);
          final audio = JournalEntity.journalAudio(
            meta: Metadata(
              id: entryId,
              createdAt: start,
              updatedAt: end,
              dateFrom: start,
              dateTo: end,
              vectorClock: version,
            ),
            data: AudioData(
              dateFrom: start,
              dateTo: end,
              audioFile: audioFile,
              audioDirectory: audioDir,
              duration: end.difference(start),
            ),
          );
          harness.stageRow(audio);
          when(() => journalDb.getConfigFlag(resendAttachments))
              .thenAnswer((_) async => resend);

          // A missing file would mask accidental resends on ordinary updates.
          final file = File('${documentsDirectory.path}$audioDir$audioFile');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes);

          await service.enqueueMessage(
            SyncMessage.journalEntity(
              id: entryId,
              jsonPath: relativeEntityPath(audio),
              vectorClock: version,
              status: status,
              includeAttachments: includeAttachments,
            ),
          );

          final row = queuedRow();
          expect(
            row.filePath.value,
            shouldAttach ? endsWith('$audioDir$audioFile') : isNull,
          );
          expect(
            row.payloadSize.value,
            utf8.encode(row.message.value).length +
                (shouldAttach ? bytes.length : 0),
          );
        },
      );
    }
  });
}
