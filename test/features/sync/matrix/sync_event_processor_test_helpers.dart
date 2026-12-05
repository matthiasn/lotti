// Shared setup for the SyncEventProcessor test files. The orchestrator's
// behaviour spans journal, agent, and outbox-bundle handlers (split across
// part files in `lib/`), so the test surface is split the same way to keep
// each file navigable. All four test files run in their own isolate per
// `package:test`'s default scheduler, so the top-level `late` mocks here are
// not shared across files — only across tests within a single file, where
// `setUp(setUpProcessorMocks)` produces a fresh set before each test.

import 'dart:convert';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/saved_task_filter.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/sync_sequence_payload_type.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_update_result.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:matrix/matrix.dart' show EventId;
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

/// Shared mutable test state populated by [setUpProcessorMocks] before every
/// test. Within a single test file these are sequential, so the late globals
/// stay deterministic.
late MockEvent event;
late MockJournalDb journalDb;
late MockUpdateNotifications updateNotifications;
late MockDomainLogger loggingService;
late MockAiConfigRepository aiConfigRepository;
late MockSavedTaskFiltersRepository savedTaskFiltersRepository;
late MockJournalEntityLoader journalEntityLoader;
late MockSettingsDb settingsDb;
late SyncEventProcessor processor;

void registerSyncProcessorFallbacks() {
  registerAllFallbackValues();
  registerFallbackValue(
    EntryLink.basic(
      id: 'link-id',
      fromId: 'from',
      toId: 'to',
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
      vectorClock: null,
    ),
  );
  registerFallbackValue(measurableWater);
  registerFallbackValue(Uri.parse('mxc://placeholder'));
  registerFallbackValue(Exception('test'));
  registerFallbackValue(
    const SyncBackfillRequest(entries: [], requesterId: ''),
  );
  registerFallbackValue(
    const SyncMediaRequest(entryIds: [], requesterId: ''),
  );
  registerFallbackValue(
    const SyncDeepBackfillInventory(
      roundId: '',
      hostId: '',
      payloadType: SyncSequencePayloadType.journalEntity,
      batch: 0,
    ),
  );
  registerFallbackValue(
    const SyncDeepBackfillRequest(
      requesterId: '',
      targetHostId: '',
      payloadType: SyncSequencePayloadType.journalEntity,
    ),
  );
  registerFallbackValue(
    const SyncBackfillResponse(hostId: '', counter: 0, deleted: false),
  );
  registerFallbackValue(const VectorClock({'fallback': 1}));
  registerFallbackValue(SyncSequencePayloadType.journalEntity);
}

void setUpProcessorMocks() {
  event = MockEvent();
  journalDb = MockJournalDb();
  updateNotifications = MockUpdateNotifications();
  loggingService = MockDomainLogger();
  aiConfigRepository = MockAiConfigRepository();
  savedTaskFiltersRepository = MockSavedTaskFiltersRepository();
  journalEntityLoader = MockJournalEntityLoader();
  settingsDb = MockSettingsDb();
  when(() => settingsDb.removeSettingsItem(any())).thenAnswer((_) async {});
  when(
    () => settingsDb.saveSettingsItem(any(), any()),
  ).thenAnswer((_) async => 1);

  when(
    () => journalDb.updateJournalEntity(any<JournalEntity>()),
  ).thenAnswer((_) async => JournalUpdateResult.applied());
  when(
    () => journalDb.entryLinkById(any<String>()),
  ).thenAnswer((_) async => null);
  when(
    () => journalDb.upsertEntryLink(any<EntryLink>()),
  ).thenAnswer((_) async => 1);
  when(
    () => journalDb.upsertEntityDefinition(any<EntityDefinition>()),
  ).thenAnswer((_) async => 1);
  when(
    () => journalDb.getConfigFlagByName(any()),
  ).thenAnswer((_) async => null);
  when(
    () => journalDb.applyConfigFlagVersion(
      any(),
      updatedAt: any(named: 'updatedAt'),
    ),
  ).thenAnswer((invocation) async {
    final flag = invocation.positionalArguments.single as ConfigFlag;
    final previous = await journalDb.getConfigFlagByName(flag.name);
    return (
      flag: flag,
      updatedAt: invocation.namedArguments[#updatedAt] as int,
      applied: true,
      statusChanged: previous?.status != flag.status,
    );
  });
  when(
    () => updateNotifications.notify(
      any<Set<String>>(),
      fromSync: any<bool>(named: 'fromSync'),
    ),
  ).thenAnswer((_) {});
  when(
    () => aiConfigRepository.saveConfig(
      any<AiConfig>(),
      fromSync: any<bool>(named: 'fromSync'),
      versionStamp: any<int?>(named: 'versionStamp'),
      fallbackStamp: any<int?>(named: 'fallbackStamp'),
      vectorClock: any<VectorClock?>(named: 'vectorClock'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => aiConfigRepository.deleteConfig(
      any<String>(),
      fromSync: any<bool>(named: 'fromSync'),
      versionStamp: any<int?>(named: 'versionStamp'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => aiConfigRepository.hardDeleteConfig(
      any<String>(),
      fromSync: any<bool>(named: 'fromSync'),
      versionStamp: any<int?>(named: 'versionStamp'),
      vectorClock: any<VectorClock?>(named: 'vectorClock'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => savedTaskFiltersRepository.upsert(
      any<SavedTaskFilter>(),
      fromSync: any<bool>(named: 'fromSync'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => savedTaskFiltersRepository.delete(
      any<String>(),
      fromSync: any<bool>(named: 'fromSync'),
      deletedAt: any<DateTime?>(named: 'deletedAt'),
    ),
  ).thenAnswer((_) async {});

  when(() => event.eventId).thenReturn(const EventId('event-id'));
  when(() => event.originServerTs).thenReturn(DateTime(2024));

  when(
    () => settingsDb.itemByKey(any<String>()),
  ).thenAnswer((_) async => null);
  when(
    () => settingsDb.saveSettingsItem(any<String>(), any<String>()),
  ).thenAnswer((_) async => 1);

  processor = SyncEventProcessor(
    loggingService: loggingService,
    updateNotifications: updateNotifications,
    aiConfigRepository: aiConfigRepository,
    savedTaskFiltersRepository: savedTaskFiltersRepository,
    settingsDb: settingsDb,
    journalEntityLoader: journalEntityLoader,
  );
}

String encodeMessage(SyncMessage message) =>
    base64.encode(utf8.encode(json.encode(message.toJson())));

String stripLeadingSlashes(String s) => s.replaceFirst(RegExp(r'^[\\/]+'), '');
