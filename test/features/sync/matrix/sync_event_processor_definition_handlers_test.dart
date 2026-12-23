import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/maintenance_keys.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import 'sync_event_processor_test_helpers.dart';

void main() {
  setUpAll(() {
    registerSyncProcessorFallbacks();
    registerFallbackValue(testLabelDefinition1);
  });
  setUp(setUpProcessorMocks);

  const incomingClock = VectorClock({'remote': 4});
  final label = testLabelDefinition1.copyWith(vectorClock: incomingClock);

  late MockSyncSequenceLogService sequenceLog;
  late MockDefinitionClockStamper stamper;

  void receive(
    EntityDefinition definition, {
    String? originatingHostId = 'remote-host',
  }) {
    when(() => event.text).thenReturn(
      encodeMessage(
        SyncMessage.entityDefinition(
          entityDefinition: definition,
          status: SyncEntryStatus.update,
          originatingHostId: originatingHostId,
        ),
      ),
    );
  }

  void journalAnswers(int linesAffected, {VectorClock? storedClock}) {
    when(
      () => journalDb.upsertEntityDefinition(any()),
    ).thenAnswer((_) async => linesAffected);
    when(() => journalDb.definitionStamp(any())).thenAnswer(
      (_) async => (updatedAt: DateTime(2024), vectorClock: storedClock),
    );
  }

  setUp(() {
    sequenceLog = MockSyncSequenceLogService();
    when(
      () => sequenceLog.recordReceivedEntry(
        entryId: any(named: 'entryId'),
        vectorClock: any(named: 'vectorClock'),
        originatingHostId: any(named: 'originatingHostId'),
        coveredVectorClocks: any(named: 'coveredVectorClocks'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenAnswer((_) async => const <({String hostId, int counter})>[]);
    stamper = MockDefinitionClockStamper();
    when(
      () => stamper.stamp(any(), over: any(named: 'over')),
    ).thenAnswer((_) async => null);
    processor = SyncEventProcessor(
      loggingService: loggingService,
      updateNotifications: updateNotifications,
      aiConfigRepository: aiConfigRepository,
      savedTaskFiltersRepository: savedTaskFiltersRepository,
      settingsDb: settingsDb,
      journalEntityLoader: journalEntityLoader,
      sequenceLogService: sequenceLog,
    )..definitionClockStamper = stamper;
  });

  void verifyRecorded() => verify(
    () => sequenceLog.recordReceivedEntry(
      entryId: label.id,
      vectorClock: incomingClock,
      originatingHostId: 'remote-host',
      payloadType: SyncSequencePayloadType.entityDefinition,
    ),
  ).called(1);

  void verifyNothingRecorded() => verifyNever(
    () => sequenceLog.recordReceivedEntry(
      entryId: any(named: 'entryId'),
      vectorClock: any(named: 'vectorClock'),
      originatingHostId: any(named: 'originatingHostId'),
      coveredVectorClocks: any(named: 'coveredVectorClocks'),
      payloadType: any(named: 'payloadType'),
    ),
  );

  group('held embedding vectors (ADR 0150)', () {
    late MockSyncedEmbeddingSink sink;

    setUp(() {
      sink = MockSyncedEmbeddingSink();
      final vectors = MockEmbeddingVectorsSync();
      when(() => vectors.sink).thenReturn(sink);
      processor.embeddingVectors = vectors;
    });

    test(
      'an applied definition releases the task vectors waiting on it',
      () async {
        when(
          () => sink.onEntityDefinitionApplied(any()),
        ).thenAnswer((_) async {});
        journalAnswers(1);
        receive(label);

        await processor.process(envelope: event, journalDb: journalDb);

        verify(() => sink.onEntityDefinitionApplied(label.id)).called(1);
        verifyRecorded();
      },
    );

    test(
      'a failed re-check is logged and the definition still recorded',
      () async {
        when(
          () => sink.onEntityDefinitionApplied(any()),
        ).thenThrow(StateError('store closed'));
        journalAnswers(1);
        receive(label);

        await processor.process(envelope: event, journalDb: journalDb);

        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'processor.embeddingVectors.recheck',
          ),
        ).called(1);
        verifyRecorded();
      },
    );
  });

  group('the startup clock repair', () {
    setUp(() {
      when(
        () => settingsDb.saveSettingsItem(clocklessRepairSettingsKey, any()),
      ).thenAnswer((_) async => 1);
    });

    test('a stored clockless definition from an older peer asks the next '
        'start to stamp it', () async {
      journalAnswers(1);
      receive(testLabelDefinition1.copyWith(vectorClock: null));

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => settingsDb.saveSettingsItem(
          clocklessRepairSettingsKey,
          any(that: startsWith('pending:')),
        ),
      ).called(1);
    });

    test(
      'a clocked definition, or a clockless one not stored, asks nothing',
      () async {
        journalAnswers(1);
        receive(label);
        await processor.process(envelope: event, journalDb: journalDb);

        journalAnswers(0);
        receive(testLabelDefinition1.copyWith(vectorClock: null));
        await processor.process(envelope: event, journalDb: journalDb);

        verifyNever(
          () => settingsDb.saveSettingsItem(clocklessRepairSettingsKey, any()),
        );
      },
    );

    test('a failure to clear the flag is logged, and the definition is still '
        'applied', () async {
      journalAnswers(1);
      when(
        () => settingsDb.saveSettingsItem(clocklessRepairSettingsKey, any()),
      ).thenThrow(StateError('settings closed'));
      receive(testLabelDefinition1.copyWith(vectorClock: null));

      await processor.process(envelope: event, journalDb: journalDb);

      verify(
        () => loggingService.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'processor.apply.clocklessRepair',
        ),
      ).called(1);
    });
  });

  test(
    'a written definition is announced and its counters recorded',
    () async {
      journalAnswers(1);
      receive(label);

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => journalDb.upsertEntityDefinition(label)).called(1);
      verify(
        () => updateNotifications.notify(
          {label.id, labelsNotification},
          fromSync: true,
        ),
      ).called(1);
      verifyRecorded();
      verifyNever(() => stamper.stamp(any(), over: any(named: 'over')));
    },
  );

  // Its counters are received all the same: the kept version supersedes or
  // joins them, so they are no gap to ask for.
  test('a kept copy is not announced, but its counters are recorded', () async {
    journalAnswers(0, storedClock: const VectorClock({'remote': 5}));
    receive(label);

    await processor.process(envelope: event, journalDb: journalDb);

    verifyNever(
      () => updateNotifications.notify(any(), fromSync: any(named: 'fromSync')),
    );
    verify(
      () => loggingService.log(
        LogDomain.sync,
        'Kept stored definition ${label.id}',
        subDomain: 'processor.apply.entityDefinition.skipped',
      ),
    ).called(1);
    verifyRecorded();
    verifyNever(() => stamper.stamp(any(), over: any(named: 'over')));
  });

  // DefinitionClocks.tla, StampsBeaten.
  test(
    'a clockless row that kept its place against a clocked copy is stamped '
    'on top of that copy',
    () async {
      journalAnswers(0);
      receive(label);

      await processor.process(envelope: event, journalDb: journalDb);

      verify(() => stamper.stamp(label.id, over: incomingClock)).called(1);
      verifyRecorded();
    },
  );

  test('a clockless copy kept out of a row stamps nothing', () async {
    journalAnswers(0);
    receive(label.copyWith(vectorClock: null));

    await processor.process(envelope: event, journalDb: journalDb);

    verifyNever(() => stamper.stamp(any(), over: any(named: 'over')));
    verifyNothingRecorded();
  });

  test('a failed stamp is logged, and the copy still recorded', () async {
    journalAnswers(0);
    when(
      () => stamper.stamp(any(), over: any(named: 'over')),
    ).thenThrow(StateError('outbox closed'));
    receive(label);

    await processor.process(envelope: event, journalDb: journalDb);

    verify(
      () => loggingService.error(
        LogDomain.sync,
        any<Object>(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'processor.apply.entityDefinition.stamp',
      ),
    ).called(1);
    verifyRecorded();
  });

  test(
    'without a stamper a kept clockless row waits for the migration',
    () async {
      processor.definitionClockStamper = null;
      journalAnswers(0);
      receive(label);

      await processor.process(envelope: event, journalDb: journalDb);

      verifyNever(() => stamper.stamp(any(), over: any(named: 'over')));
      verifyRecorded();
    },
  );

  test(
    "this device's own definition echoing back is skipped, not rewritten, "
    'announced or recorded again',
    () async {
      final vectorClockService = MockVectorClockService();
      when(vectorClockService.getHost).thenAnswer((_) async => 'host-self');
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        sequenceLogService: sequenceLog,
        vectorClockService: vectorClockService,
      );
      journalAnswers(1);
      receive(label, originatingHostId: 'host-self');

      await processor.process(envelope: event, journalDb: journalDb);

      verifyNever(() => journalDb.upsertEntityDefinition(any()));
      verifyNever(
        () => updateNotifications.notify(
          any(),
          fromSync: any(named: 'fromSync'),
        ),
      );
      verifyNothingRecorded();
    },
  );

  test('a copy that names no sending host is not recorded', () async {
    journalAnswers(1);
    receive(label, originatingHostId: null);

    await processor.process(envelope: event, journalDb: journalDb);

    verifyNothingRecorded();
  });

  test('a sequence-log failure is logged and fails the apply', () async {
    journalAnswers(1);
    when(
      () => sequenceLog.recordReceivedEntry(
        entryId: any(named: 'entryId'),
        vectorClock: any(named: 'vectorClock'),
        originatingHostId: any(named: 'originatingHostId'),
        coveredVectorClocks: any(named: 'coveredVectorClocks'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenThrow(StateError('sync db locked'));
    receive(label);

    await expectLater(
      processor.process(envelope: event, journalDb: journalDb),
      throwsStateError,
    );

    verify(
      () => loggingService.error(
        LogDomain.sync,
        any<Object>(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'processor.recordReceivedEntityDefinition',
      ),
    ).called(1);
  });

  test('gaps the copy reveals are recorded like any other', () async {
    journalAnswers(1);
    when(
      () => sequenceLog.recordReceivedEntry(
        entryId: any(named: 'entryId'),
        vectorClock: any(named: 'vectorClock'),
        originatingHostId: any(named: 'originatingHostId'),
        coveredVectorClocks: any(named: 'coveredVectorClocks'),
        payloadType: any(named: 'payloadType'),
      ),
    ).thenAnswer((_) async => [(hostId: 'remote', counter: 3)]);
    receive(label);

    await processor.process(envelope: event, journalDb: journalDb);

    verifyRecorded();
  });

  group('a habit marked as a medicine on a peer', () {
    late MockNotificationPreferenceEffects effects;
    final medicine = habitFlossing.copyWith(isMedicine: true);

    void stored(HabitDefinition? habit) => when(
      () => journalDb.getHabitByIdForIntegrity(medicine.id),
    ).thenAnswer((_) async => habit);

    Future<void> process(
      HabitDefinition incoming, {
      int linesAffected = 1,
      void Function(Future<void> Function())? afterCommit,
    }) async {
      journalAnswers(linesAffected);
      receive(incoming);
      final prepared = await processor.prepare(envelope: event);
      await processor.apply(
        prepared: prepared!,
        journalDb: journalDb,
        afterCommit: afterCommit,
      );
    }

    setUp(() {
      effects = MockNotificationPreferenceEffects();
      when(
        () => effects.rearmMedicineReminder(any()),
      ).thenAnswer((_) async {});
      processor = SyncEventProcessor(
        loggingService: loggingService,
        updateNotifications: updateNotifications,
        aiConfigRepository: aiConfigRepository,
        savedTaskFiltersRepository: savedTaskFiltersRepository,
        settingsDb: settingsDb,
        journalEntityLoader: journalEntityLoader,
        sequenceLogService: sequenceLog,
        notificationPreferenceEffects: (_) => effects,
      )..definitionClockStamper = stamper;
    });

    test("replaces this device's alarm, which still names it", () async {
      stored(habitFlossing);
      await process(medicine);

      final rearmed =
          verify(
                () => effects.rearmMedicineReminder(captureAny()),
              ).captured.single
              as HabitDefinition;
      expect(rearmed.id, medicine.id);
      expect(rearmed.isMedicine, isTrue);
    });

    test('waits for the commit when there is one', () async {
      stored(habitFlossing);
      final deferred = <Future<void> Function()>[];
      await process(medicine, afterCommit: deferred.add);

      verifyNever(() => effects.rearmMedicineReminder(any()));
      await deferred.single();
      verify(() => effects.rearmMedicineReminder(any())).called(1);
    });

    test('leaves the alarm alone when nothing about that changed', () async {
      stored(medicine);
      await process(medicine);
      stored(null);
      await process(medicine);
      stored(habitFlossing);
      await process(habitFlossing);
      // The journal kept its own, newer copy.
      await process(medicine, linesAffected: 0);

      verifyNever(() => effects.rearmMedicineReminder(any()));
    });
  });
}
