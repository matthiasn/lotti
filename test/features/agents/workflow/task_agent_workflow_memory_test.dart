import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/features/agents/projection/content_digest.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/task_agent_workflow.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart' show ChatMessage, Tool;

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../ai/benchmark/offline_request.dart';
import '../../ai/benchmark/request_prefix.dart';
import 'task_agent_workflow_test_helpers.dart';

void main() {
  late MockAgentRepository mockAgentRepository;
  late MockAgentSyncService mockSyncService;
  late MockConversationRepository mockConversationRepository;
  late MockAiInputRepository mockAiInputRepository;
  late MockAiConfigRepository mockAiConfigRepository;
  late MockJournalDb mockJournalDb;
  late MockCloudInferenceRepository mockCloudInferenceRepository;
  late MockConversationManager mockConversationManager;
  late MockJournalRepository mockJournalRepository;
  late MockChecklistRepository mockChecklistRepository;
  late MockLabelsRepository mockLabelsRepository;
  late MockAgentTemplateService mockTemplateService;
  late TaskAgentWorkflow workflow;

  const agentId = taskAgentTestAgentId;
  const taskId = taskAgentTestTaskId;
  const runKey = taskAgentTestRunKey;
  const threadId = taskAgentTestThreadId;
  final testAgentIdentity = taskAgentTestAgentIdentity;
  final testAgentState = taskAgentTestAgentState;
  final geminiProvider = taskAgentTestGeminiProvider;
  final geminiModel = taskAgentTestGeminiModel;

  // The mock has no assistant history. Capture actual opening requests
  // and verify the restricted tool set separately on forced retries.
  List<({String text, OfflineRequest request})> recordOpenings() {
    final openings = <({String text, OfflineRequest request})>[];
    final retryTools = <List<String>>[];
    addTearDown(() {
      expect(retryTools, hasLength(openings.length));
      expect(
        retryTools,
        everyElement(equals([TaskAgentToolNames.updateReport])),
      );
    });
    String? system;
    var opening = false;
    mockConversationRepository =
        MockConversationRepository(
            mockConversationManager,
            onSystemMessage: (value) {
              system = value;
              opening = true;
            },
          )
          ..maxDelegateCalls = 6
          ..sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                if (opening) {
                  opening = false;
                  openings.add((
                    text: message,
                    request: OfflineRequest(
                      messages: [
                        if (system != null) ChatMessage.system(system!),
                        ChatMessage.user(message),
                      ],
                      tools: tools,
                      choice: toolChoice,
                      temperature: temperature,
                    ),
                  ));
                } else {
                  retryTools.add([
                    for (final tool in tools ?? const <Tool>[])
                      tool.function.name,
                  ]);
                }
                return null;
              };
    return openings;
  }

  void compareOpenings(
    OfflineRequest first,
    OfflineRequest second,
    PrefixScenario scenario,
  ) {
    expect(mockConversationRepository.sendMessageDelegateCallCount, 4);
    final pair = second.gemini().compare(first.gemini(), RequestPhase.opening);
    reportPrefix(scenario, pair);
    expect(pair.firstChanged, RequestSection.messages);
    for (final section in [RequestSection.system, RequestSection.tools]) {
      final part = pair.sections[section]!;
      expect(part.bytes, greaterThan(0));
      expect(part.sharedBytes, part.bytes);
    }
  }

  setUpAll(setUpTaskAgentWorkflowTestGetIt);
  tearDownAll(tearDownTaskAgentWorkflowTestGetIt);

  setUp(() {
    final bench = createTaskAgentWorkflowTestBench();
    mockAgentRepository = bench.mockAgentRepository;
    mockSyncService = bench.mockSyncService;
    mockConversationRepository = bench.mockConversationRepository;
    mockAiInputRepository = bench.mockAiInputRepository;
    mockAiConfigRepository = bench.mockAiConfigRepository;
    mockJournalDb = bench.mockJournalDb;
    mockCloudInferenceRepository = bench.mockCloudInferenceRepository;
    mockConversationManager = bench.mockConversationManager;
    mockJournalRepository = bench.mockJournalRepository;
    mockChecklistRepository = bench.mockChecklistRepository;
    mockLabelsRepository = bench.mockLabelsRepository;
    mockTemplateService = bench.mockTemplateService;
    workflow = bench.workflow;
  });

  group('TaskAgentWorkflow', () {
    group('input capture (ADR 0020)', () {
      test(
        'captures the rendered task sources when a capture service is wired',
        () async {
          final capture = RecordingCaptureService();
          final linkedEntry = makeLinkedTimeEntry(
            id: 'linked-1',
            dateFrom: DateTime(2024, 6),
            dateTo: DateTime(2024, 6),
            text: 'a captured note',
          );
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => [linkedEntry]);

          final workflow = createTestWorkflow(
            agentRepository: mockAgentRepository,
            conversationRepository: mockConversationRepository,
            aiInputRepository: mockAiInputRepository,
            aiConfigRepository: mockAiConfigRepository,
            journalDb: mockJournalDb,
            cloudInferenceRepository: mockCloudInferenceRepository,
            journalRepository: mockJournalRepository,
            checklistRepository: mockChecklistRepository,
            labelsRepository: mockLabelsRepository,
            syncService: mockSyncService,
            templateService: mockTemplateService,
            inputCaptureService: capture,
          );
          stubFullExecutePath(
            mockAgentRepository: mockAgentRepository,
            mockAiInputRepository: mockAiInputRepository,
            mockAiConfigRepository: mockAiConfigRepository,
            mockConversationManager: mockConversationManager,
            testAgentState: testAgentState,
            geminiModel: geminiModel,
            geminiProvider: geminiProvider,
            agentId: agentId,
            taskId: taskId,
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(capture.callCount, 1);
          expect(capture.agentId, agentId);
          expect(capture.threadId, threadId);
          expect(capture.runKey, runKey);
          // The workflow rendered the linked journal entry into a source.
          expect(capture.sources.map((s) => s.contentEntryId), ['linked-1']);
          expect(capture.sources.single.content['text'], 'a captured note');
        },
      );

      test(
        'what was said in the chat is captured as part of the log',
        () async {
          final capture = RecordingCaptureService();
          final linkedEntry = makeLinkedTimeEntry(
            id: 'linked-1',
            dateFrom: DateTime(2024, 6),
            dateTo: DateTime(2024, 6),
            text: 'a captured note',
          );
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => [linkedEntry]);

          final workflow = createTestWorkflow(
            agentRepository: mockAgentRepository,
            conversationRepository: mockConversationRepository,
            aiInputRepository: mockAiInputRepository,
            aiConfigRepository: mockAiConfigRepository,
            journalDb: mockJournalDb,
            cloudInferenceRepository: mockCloudInferenceRepository,
            journalRepository: mockJournalRepository,
            checklistRepository: mockChecklistRepository,
            labelsRepository: mockLabelsRepository,
            syncService: mockSyncService,
            templateService: mockTemplateService,
            inputCaptureService: capture,
            readTaskChat: (id) async => [
              TaskChatLine(
                id: 'said',
                at: DateTime(2024, 6, 2),
                text: 'Mention the delay on $id.',
                byUser: true,
              ),
              TaskChatLine(
                id: 'answered',
                at: DateTime(2024, 6, 2, 0, 1),
                text: 'Which tone?',
                byUser: false,
              ),
            ],
          );
          stubFullExecutePath(
            mockAgentRepository: mockAgentRepository,
            mockAiInputRepository: mockAiInputRepository,
            mockAiConfigRepository: mockAiConfigRepository,
            mockConversationManager: mockConversationManager,
            testAgentState: testAgentState,
            geminiModel: geminiModel,
            geminiProvider: geminiProvider,
            agentId: agentId,
            taskId: taskId,
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(
            [
              for (final source in capture.sources)
                (source.contentEntryId, source.content['entryType']),
            ],
            [
              ('linked-1', 'text'),
              ('said', 'chat_user'),
              ('answered', 'chat_agent'),
            ],
          );
          expect(
            capture.sources[1].content['text'],
            'Mention the delay on $taskId.',
          );
          expect(capture.sources[1].sourceCreatedAt, DateTime(2024, 6, 2));
        },
      );

      test(
        'a chat that cannot be read captures nothing, rather than withdrawing '
        'what the log holds',
        () async {
          final capture = RecordingCaptureService();
          final linkedEntry = makeLinkedTimeEntry(
            id: 'linked-1',
            dateFrom: DateTime(2024, 6),
            dateTo: DateTime(2024, 6),
            text: 'a captured note',
          );
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => [linkedEntry]);

          final workflow = createTestWorkflow(
            agentRepository: mockAgentRepository,
            conversationRepository: mockConversationRepository,
            aiInputRepository: mockAiInputRepository,
            aiConfigRepository: mockAiConfigRepository,
            journalDb: mockJournalDb,
            cloudInferenceRepository: mockCloudInferenceRepository,
            journalRepository: mockJournalRepository,
            checklistRepository: mockChecklistRepository,
            labelsRepository: mockLabelsRepository,
            syncService: mockSyncService,
            templateService: mockTemplateService,
            inputCaptureService: capture,
            readTaskChat: (_) async => throw StateError('unreadable'),
          );
          stubFullExecutePath(
            mockAgentRepository: mockAgentRepository,
            mockAiInputRepository: mockAiInputRepository,
            mockAiConfigRepository: mockAiConfigRepository,
            mockConversationManager: mockConversationManager,
            testAgentState: testAgentState,
            geminiModel: geminiModel,
            geminiProvider: geminiProvider,
            agentId: agentId,
            taskId: taskId,
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(capture.callCount, 0);
        },
      );

      test(
        'an image-analysis lookup failure degrades the capture, not the wake',
        () async {
          // Image AI analyses hang off the image, not the task, so they need a
          // second bulk lookup. That lookup is an enrichment: losing it must
          // capture *without* analyses rather than skip the capture or fail the
          // wake, because the task sources themselves are already in hand.
          final capture = RecordingCaptureService();
          final linkedEntry = makeLinkedTimeEntry(
            id: 'linked-1',
            dateFrom: DateTime(2024, 6),
            dateTo: DateTime(2024, 6),
            text: 'a captured note',
          );
          // A linked *image* is required: the enrichment lookup short-circuits
          // when the task has none, so without one the failing call is never
          // reached and this test would pass vacuously.
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => [linkedEntry, testImageEntry]);
          when(
            () => mockJournalDb.getBulkLinkedEntities(any()),
          ).thenAnswer((_) async => throw StateError('bulk lookup failed'));

          final logger = MockDomainLogger();
          when(
            () => logger.error(
              any<LogDomain>(),
              any<Object>(),
              message: any<String?>(named: 'message'),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
            ),
          ).thenAnswer((_) {});

          final workflow = createTestWorkflow(
            agentRepository: mockAgentRepository,
            conversationRepository: mockConversationRepository,
            aiInputRepository: mockAiInputRepository,
            aiConfigRepository: mockAiConfigRepository,
            journalDb: mockJournalDb,
            cloudInferenceRepository: mockCloudInferenceRepository,
            journalRepository: mockJournalRepository,
            checklistRepository: mockChecklistRepository,
            labelsRepository: mockLabelsRepository,
            syncService: mockSyncService,
            templateService: mockTemplateService,
            inputCaptureService: capture,
            domainLogger: logger,
          );
          stubFullExecutePath(
            mockAgentRepository: mockAgentRepository,
            mockAiInputRepository: mockAiInputRepository,
            mockAiConfigRepository: mockAiConfigRepository,
            mockConversationManager: mockConversationManager,
            testAgentState: testAgentState,
            geminiModel: geminiModel,
            geminiProvider: geminiProvider,
            agentId: agentId,
            taskId: taskId,
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {},
            threadId: threadId,
          );

          // Wake succeeded, and the capture still carries both task sources —
          // the note and the image itself. Only the image's *analyses* were
          // lost, which is the degradation this path is designed for.
          expect(result.success, isTrue);
          expect(capture.callCount, 1);
          expect(
            capture.sources.map((s) => s.contentEntryId),
            containsAll(['linked-1', testImageEntry.meta.id]),
          );
          // And the lost enrichment was reported rather than swallowed.
          verify(
            () => logger.error(
              LogDomain.agentWorkflow,
              any<Object>(),
              message: 'failed to fetch image AI responses for capture',
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
            ),
          ).called(1);
        },
      );

      test(
        'a capture failure is non-fatal — the wake still succeeds',
        () async {
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => const []);
          final workflow = createTestWorkflow(
            agentRepository: mockAgentRepository,
            conversationRepository: mockConversationRepository,
            aiInputRepository: mockAiInputRepository,
            aiConfigRepository: mockAiConfigRepository,
            journalDb: mockJournalDb,
            cloudInferenceRepository: mockCloudInferenceRepository,
            journalRepository: mockJournalRepository,
            checklistRepository: mockChecklistRepository,
            labelsRepository: mockLabelsRepository,
            syncService: mockSyncService,
            templateService: mockTemplateService,
            inputCaptureService: ThrowingCaptureService(),
          );
          stubFullExecutePath(
            mockAgentRepository: mockAgentRepository,
            mockAiInputRepository: mockAiInputRepository,
            mockAiConfigRepository: mockAiConfigRepository,
            mockConversationManager: mockConversationManager,
            testAgentState: testAgentState,
            geminiModel: geminiModel,
            geminiProvider: geminiProvider,
            agentId: agentId,
            taskId: taskId,
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {},
            threadId: threadId,
          );

          expect(result.success, isTrue);
        },
      );

      test(
        'a source rendering failure is non-fatal before capture starts',
        () async {
          final capture = RecordingCaptureService();
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenThrow(Exception('linked entities unavailable'));
          final workflow = createTestWorkflow(
            agentRepository: mockAgentRepository,
            conversationRepository: mockConversationRepository,
            aiInputRepository: mockAiInputRepository,
            aiConfigRepository: mockAiConfigRepository,
            journalDb: mockJournalDb,
            cloudInferenceRepository: mockCloudInferenceRepository,
            journalRepository: mockJournalRepository,
            checklistRepository: mockChecklistRepository,
            labelsRepository: mockLabelsRepository,
            syncService: mockSyncService,
            templateService: mockTemplateService,
            inputCaptureService: capture,
          );
          stubFullExecutePath(
            mockAgentRepository: mockAgentRepository,
            mockAiInputRepository: mockAiInputRepository,
            mockAiConfigRepository: mockAiConfigRepository,
            mockConversationManager: mockConversationManager,
            testAgentState: testAgentState,
            geminiModel: geminiModel,
            geminiProvider: geminiProvider,
            agentId: agentId,
            taskId: taskId,
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(capture.callCount, 0);
        },
      );
    });

    group('compaction read-flip (ADR 0017/0020)', () {
      Future<void> checkCapturedWake({required bool retryState}) async {
        // The captured frontier holds one source; with no summary yet it is
        // the verbatim tail.
        const tailContent = {
          'entryType': 'text',
          'text': 'captured tail content',
        };
        final tailDigest = ContentDigest.of(tailContent);

        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        when(() => mockAgentRepository.getLinksFrom(agentId)).thenAnswer(
          (_) async => [
            AgentLink.messagePayload(
              id: 'pl-1',
              fromId: agentId,
              toId: tailDigest,
              createdAt: DateTime(2024, 6, 2),
              updatedAt: DateTime(2024, 6, 2),
              vectorClock: null,
              contentEntryId: 'e1',
              sourceCreatedAt: DateTime(2024, 6),
            ),
          ],
        );
        when(() => mockAgentRepository.getEntity(tailDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: tailDigest,
            agentId: agentId,
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: tailContent,
          ),
        );
        var stateReads = 0;
        when(
          () => mockAiInputRepository.buildTaskStateMarkdown(taskId),
        ).thenAnswer((_) async {
          stateReads++;
          if (retryState && stateReads == 1) return null;
          return (
            fingerprint: '- Title: Stable fingerprint',
            prompt: () => '- Title: Slim header',
          );
        });
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          // A succeeding capture service so the read-flip trusts the frontier.
          inputCaptureService: RecordingCaptureService(),
          logSummarizer: stubLogSummarizer(),
        );

        final sentMessages = <String>[];
        final offeredTools = <String>[];
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              sentMessages.add(message);
              offeredTools.addAll([
                ...?tools?.map((tool) => tool.function.name),
              ]);
              return null;
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        expect(stateReads, retryState ? 2 : 1);
        verifyNever(
          () => mockAiInputRepository.buildTaskDetailsJson(id: taskId),
        );

        // The SENT prompt carries the slim header + the assembled task log
        // (the captured tail) — proving the read-flip.
        final userText = sentMessages.first;
        expect(userText, contains('Slim header'));
        expect(userText, isNot(contains('Stable fingerprint')));
        expect(userText, contains('## Task Log'));
        expect(userText, contains('captured tail content'));
        // Nothing is folded yet, so the whole log is in the prompt and there
        // is nothing for a recall to add: the tool is not offered.
        expect(offeredTools, isNotEmpty);
        expect(offeredTools, isNot(contains(TaskAgentToolNames.searchMemory)));
        // Prefix-cache layout: the append-only task log must precede the
        // task-state JSON, whose timeSpent ticks on every working wake — a
        // single mutated byte upstream voids the cache for the whole log.
        expect(
          userText.indexOf('## Task Log'),
          lessThan(userText.indexOf('## Current Task Context')),
        );

        // The PERSISTED prompt is a v2 record: only the non-derivable
        // halves are stored — the log block itself is reconstructed from
        // the synced event log via the marker (ADR 0020).
        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final record = capturedPayloadEntities(
          captured,
        ).map((p) => p.content).firstWhere((c) => c['promptFormat'] == 'v2');
        expect(record['head'], endsWith('## Task Log\n'));
        expect(record['tail']! as String, contains('## Current Task Context'));
        expect(record['head'], isNot(contains('captured tail content')));
        expect(record['tail'], isNot(contains('captured tail content')));
        final marker = record['log']! as Map<String, Object?>;
        expect(marker['until'], isNotNull);
      }

      test(
        'assembles the task log from the captured frontier and drops the '
        'inline journal log',
        () => checkCapturedWake(retryState: false),
      );

      test(
        'retries missing fingerprint state and keeps the captured log',
        () => checkCapturedWake(retryState: true),
      );

      test('falls back to the inline log when nothing is captured yet', () async {
        // Compaction on, but the captured frontier is empty (capture unwired or
        // failed) — the wake must keep the full journal log, not a blank header.
        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getLinksFrom(agentId),
        ).thenAnswer((_) async => []);
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          logSummarizer: stubLogSummarizer(),
        );

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        // Full inline log requested; the markdown task-state variant is NOT
        // used when there's nothing to replace the inline log with.
        verify(
          () => mockAiInputRepository.buildTaskDetailsJson(id: taskId),
        ).called(1);
        verify(() => mockAiInputRepository.buildTaskStateMarkdown(taskId))
            .called(1);
        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final userText = capturedPayloadEntities(captured)
            .map((p) => p.content['text'] as String? ?? '')
            .firstWhere((t) => t.contains('Current Task Context'));
        expect(userText, isNot(contains('## Task Log')));
      });

      test('a capture failure falls back to the inline log even if a stale '
          'frontier exists', () async {
        // A non-empty captured frontier exists from a prior wake, but THIS
        // wake's capture throws — so the frontier may be stale and must not be
        // used; the wake keeps the full inline log.
        const tailContent = {
          'entryType': 'text',
          'text': 'stale captured content',
        };
        final tailDigest = ContentDigest.of(tailContent);
        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        when(() => mockAgentRepository.getLinksFrom(agentId)).thenAnswer(
          (_) async => [
            AgentLink.messagePayload(
              id: 'pl-1',
              fromId: agentId,
              toId: tailDigest,
              createdAt: DateTime(2024, 6, 2),
              updatedAt: DateTime(2024, 6, 2),
              vectorClock: null,
              contentEntryId: 'e1',
              sourceCreatedAt: DateTime(2024, 6),
            ),
          ],
        );
        when(() => mockAgentRepository.getEntity(tailDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: tailDigest,
            agentId: 'shared-input-content',
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: tailContent,
          ),
        );
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        when(
          () => mockAiInputRepository.buildTaskStateMarkdown(taskId),
        ).thenAnswer(
          (_) async =>
              (fingerprint: '- Title: Stable', prompt: () => '- Title: Stable'),
        );
        final openings = recordOpenings();
        TaskAgentWorkflow build({required bool fail}) => createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          inputCaptureService: fail
              ? ThrowingCaptureService()
              : RecordingCaptureService(),
          logSummarizer: stubLogSummarizer(),
        );

        final result = await build(fail: true).execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        verify(
          () => mockAiInputRepository.buildTaskDetailsJson(id: taskId),
        ).called(1);
        verify(() => mockAiInputRepository.buildTaskStateMarkdown(taskId))
            .called(1);
        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final userText = capturedPayloadEntities(captured)
            .map((p) => p.content['text'] as String? ?? '')
            .firstWhere((t) => t.contains('Current Task Context'));
        expect(userText, isNot(contains('stale captured content')));
        expect(userText, isNot(contains('## Task Log')));
        expect(openings.single.text, isNot(contains('stale captured content')));

        // The same frontier becomes eligible again on a successful capture.
        final recovered = await build(fail: false).execute(
          agentIdentity: testAgentIdentity,
          runKey: 'recovered',
          triggerTokens: {},
          threadId: threadId,
        );
        expect(recovered.success, isTrue);
        expect(openings.last.text, contains('## Task Log'));
        final pair = openings.last.request.gemini().compare(
          openings.first.request.gemini(),
          RequestPhase.opening,
        );
        reportPrefix(PrefixScenario.incompleteCapture, pair);
        expect(pair.firstChanged, RequestSection.messages);
      });

      test('a failing summarizer is non-fatal: the wake still read-flips to the '
          'uncovered tail', () async {
        // budget 0 + two captured sources ⇒ compaction tries to fold the oldest
        // and calls the summarizer, which throws. Emission must be swallowed and
        // the wake must still assemble the captured (un-summarized) tail.
        const olderContent = {'entryType': 'text', 'text': 'older entry'};
        const newerContent = {'entryType': 'text', 'text': 'newer entry'};
        final olderDigest = ContentDigest.of(olderContent);
        final newerDigest = ContentDigest.of(newerContent);

        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        when(() => mockAgentRepository.getLinksFrom(agentId)).thenAnswer(
          (_) async => [
            AgentLink.messagePayload(
              id: 'pl-1',
              fromId: agentId,
              toId: olderDigest,
              createdAt: DateTime(2024, 6, 2),
              updatedAt: DateTime(2024, 6, 2),
              vectorClock: null,
              contentEntryId: 'e1',
              sourceCreatedAt: DateTime(2024, 6),
            ),
            AgentLink.messagePayload(
              id: 'pl-2',
              fromId: agentId,
              toId: newerDigest,
              createdAt: DateTime(2024, 6, 2),
              updatedAt: DateTime(2024, 6, 2),
              vectorClock: null,
              contentEntryId: 'e2',
              sourceCreatedAt: DateTime(2024, 6, 2),
            ),
          ],
        );
        when(() => mockAgentRepository.getEntity(olderDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: olderDigest,
            agentId: 'shared-input-content',
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: olderContent,
          ),
        );
        when(() => mockAgentRepository.getEntity(newerDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: newerDigest,
            agentId: 'shared-input-content',
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: newerContent,
          ),
        );
        when(
          () => mockAiInputRepository.buildTaskStateMarkdown(taskId),
        ).thenAnswer(
          (_) async => (
            fingerprint: '- Title: Slim header',
            prompt: () => '- Title: Slim header',
          ),
        );
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        final boomSummarizer = stubLogSummarizer(
          error: StateError('summarizer boom'),
        );
        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          inputCaptureService: RecordingCaptureService(),
          compactionTailBudgetTokens: 0,
          logSummarizer: boomSummarizer,
        );

        final sentMessages = <String>[];
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              sentMessages.add(message);
              return null;
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );

        // The wake completes despite the summarizer throwing, and no summary was
        // persisted — so the assembled tail still carries both sources verbatim.
        expect(result.success, isTrue);
        // The summarizer was invoked with the wake's resolved provider — the
        // agent distills its own memory with the model it thinks with.
        verify(
          () => boomSummarizer.summarize(
            sources: any(named: 'sources'),
            priorSummary: any(named: 'priorSummary'),
            model: any(named: 'model'),
            provider: geminiProvider,
          ),
        ).called(1);
        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        expect(
          captured.whereType<AgentMessageEntity>().where(
            (m) => m.kind == AgentMessageKind.summary,
          ),
          isEmpty,
        );
        expect(sentMessages.first, contains('older entry'));
        expect(sentMessages.first, contains('newer entry'));
        expect(
          sentMessages.first,
          isNot(contains('Summary of earlier activity')),
        );
      });

      test('resolved verdicts render as decision events in the task log; '
          'open proposal details render only in the guard', () async {
        const tailContent = {'entryType': 'text', 'text': 'captured note'};
        final tailDigest = ContentDigest.of(tailContent);
        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        when(() => mockAgentRepository.getLinksFrom(agentId)).thenAnswer(
          (_) async => [
            AgentLink.messagePayload(
              id: 'pl-1',
              fromId: agentId,
              toId: tailDigest,
              createdAt: DateTime(2024, 6, 2),
              updatedAt: DateTime(2024, 6, 2),
              vectorClock: null,
              contentEntryId: 'e1',
              sourceCreatedAt: DateTime(2024, 6),
            ),
          ],
        );
        when(() => mockAgentRepository.getEntity(tailDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: tailDigest,
            agentId: agentId,
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: tailContent,
          ),
        );
        when(
          () => mockAiInputRepository.buildTaskStateMarkdown(taskId),
        ).thenAnswer(
          (_) async => (
            fingerprint: '- Title: Slim header',
            prompt: () => '- Title: Slim header',
          ),
        );
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );
        // One open proposal (state — must stay in the guard) and one
        // resolved verdict (event — must move into the task log).
        when(
          () => mockAgentRepository.getProposalLedger(
            any(),
            taskId: any(named: 'taskId'),
            changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
            resolvedLimit: any(named: 'resolvedLimit'),
          ),
        ).thenAnswer(
          (_) async => ProposalLedger(
            open: [
              LedgerEntry(
                changeSetId: 'cs-2',
                itemIndex: 0,
                toolName: 'update_task_estimate',
                args: const {},
                humanSummary: 'Estimate 2h',
                fingerprint: 'update_task_estimate:7',
                status: ChangeItemStatus.pending,
                createdAt: DateTime(2024, 6, 3),
              ),
            ],
            resolved: [
              LedgerEntry(
                changeSetId: 'cs-1',
                itemIndex: 0,
                toolName: 'set_task_title',
                args: const {},
                humanSummary: 'Set title to "X"',
                fingerprint: 'set_task_title:42',
                status: ChangeItemStatus.confirmed,
                createdAt: DateTime(2024, 6),
                resolvedAt: DateTime(2024, 6, 1, 12),
                resolvedBy: DecisionActor.user,
                verdict: ChangeDecisionVerdict.confirmed,
              ),
            ],
          ),
        );

        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          inputCaptureService: RecordingCaptureService(),
          logSummarizer: stubLogSummarizer(),
        );

        final sentMessages = <String>[];
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              sentMessages.add(message);
              return null;
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );
        expect(result.success, isTrue);

        final userText = sentMessages.first;

        // The verdict is an event in the task log…
        expect(userText, contains('## Task Log'));
        expect(
          userText,
          contains(
            '(id: cs-1:0, decision) [fp=set_task_title:42] '
            '✓ `set_task_title`: '
            'Set title to "X" — confirmed by user',
          ),
        );
        // …interleaved chronologically: verdict (June 1) before note (June 2).
        expect(
          userText.indexOf('(id: cs-1:0, decision)'),
          lessThan(userText.indexOf('captured note')),
        );
        // The guard carries the open (actionable) state once; compacted
        // prompts do not duplicate it through a separate Proposal Ledger.
        expect(userText, isNot(contains('## Proposal Ledger')));
        expect(userText, contains('## Open Proposal Guard'));
        expect(userText, contains('[fp=update_task_estimate:7]'));
        expect(countOccurrences(userText, '[fp=update_task_estimate:7]'), 1);
        expect(userText, isNot(contains('### Resolved')));
      });

      test('a throwing assembleContext degrades to the legacy inline log '
          'instead of killing the wake', () async {
        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        // The compactor's projection read throws (both maybeCompact and
        // assembleContext hit this; each is independently caught).
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer(
          (_) => Future<List<AgentMessageEntity>>.error(
            Exception('projection read failed'),
          ),
        );
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          inputCaptureService: RecordingCaptureService(),
          logSummarizer: stubLogSummarizer(),
        );

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        verify(
          () => mockAiInputRepository.buildTaskDetailsJson(id: taskId),
        ).called(1);
        verify(() => mockAiInputRepository.buildTaskStateMarkdown(taskId))
            .called(1);
      });

      test('a saturated resolved-decision window logs loudly and the wake '
          'still renders the full legacy ledger', () async {
        final saturated = ProposalLedger(
          open: const [],
          resolved: List.generate(
            TaskAgentWorkflow.resolvedDecisionWindow,
            (i) => LedgerEntry(
              changeSetId: 'cs-$i',
              itemIndex: 0,
              toolName: 'set_task_title',
              args: const {},
              humanSummary: 'Proposal $i',
              fingerprint: 'set_task_title:$i',
              status: ChangeItemStatus.confirmed,
              createdAt: DateTime(2024, 6),
              resolvedAt: DateTime(2024, 6, 1, 12),
              resolvedBy: DecisionActor.user,
              verdict: ChangeDecisionVerdict.confirmed,
            ),
          ),
        );
        when(
          () => mockAgentRepository.getProposalLedger(
            any(),
            taskId: any(named: 'taskId'),
            changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
            resolvedLimit: any(named: 'resolvedLimit'),
          ),
        ).thenAnswer((_) async => saturated);
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        // Legacy mode renders the full resolved listing — proving the
        // saturated ledger flowed through unharmed.
        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final userText = capturedPayloadEntities(captured)
            .map((p) => p.content['text'] as String? ?? '')
            .firstWhere((t) => t.contains('Current Task Context'));
        expect(
          userText,
          contains(
            '### Resolved (${TaskAgentWorkflow.resolvedDecisionWindow}, '
            'most recent)',
          ),
        );
      });

      test('the full prompt is append-only across wakes: identical bytes '
          'before the task log, appends inside it', () async {
        // The provider prefix-cache invariant at the PROMPT level: when a new
        // event lands between two wakes, everything upstream of the task log
        // is byte-identical and the log block itself only grows at the end.
        // The volatile tail (task state, timer, ledger…) follows the log.
        const firstContent = {'entryType': 'text', 'text': 'first note'};
        const secondContent = {'entryType': 'text', 'text': 'second note'};
        final firstDigest = ContentDigest.of(firstContent);
        final secondDigest = ContentDigest.of(secondContent);

        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        final links = <AgentLink>[
          AgentLink.messagePayload(
            id: 'pl-1',
            fromId: agentId,
            toId: firstDigest,
            createdAt: DateTime(2024, 6, 2),
            updatedAt: DateTime(2024, 6, 2),
            vectorClock: null,
            contentEntryId: 'e1',
            sourceCreatedAt: DateTime(2024, 6),
          ),
        ];
        when(
          () => mockAgentRepository.getLinksFrom(agentId),
        ).thenAnswer((_) async => List.of(links));
        when(() => mockAgentRepository.getEntity(firstDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: firstDigest,
            agentId: agentId,
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: firstContent,
          ),
        );
        when(() => mockAgentRepository.getEntity(secondDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: secondDigest,
            agentId: agentId,
            createdAt: DateTime(2024, 6, 3),
            vectorClock: null,
            content: secondContent,
          ),
        );
        when(
          () => mockAiInputRepository.buildTaskStateMarkdown(taskId),
        ).thenAnswer(
          (_) async => (
            fingerprint: '- Title: Slim header',
            prompt: () => '- Title: Slim header',
          ),
        );
        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        final openings = recordOpenings();
        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          inputCaptureService: RecordingCaptureService(),
          logSummarizer: stubLogSummarizer(),
        );

        final firstResult = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );
        expect(firstResult.success, isTrue);
        // Filter out forced-report retry messages — only wake prompts.
        final firstPrompt = openings.single.text;

        // A new event lands between the wakes.
        links.add(
          AgentLink.messagePayload(
            id: 'pl-2',
            fromId: agentId,
            toId: secondDigest,
            createdAt: DateTime(2024, 6, 3),
            updatedAt: DateTime(2024, 6, 3),
            vectorClock: null,
            contentEntryId: 'e2',
            sourceCreatedAt: DateTime(2024, 6, 3),
          ),
        );

        final secondResult = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: 'run-key-2',
          triggerTokens: {},
          threadId: threadId,
        );
        expect(secondResult.success, isTrue);
        expect(openings, hasLength(2));
        final secondPrompt = openings.last.text;
        compareOpenings(
          openings.first.request,
          openings.last.request,
          PrefixScenario.taskAppend,
        );

        // Everything before the task log is byte-identical across the wakes…
        String head(String s) => s.substring(0, s.indexOf('## Task Log'));
        expect(head(secondPrompt), head(firstPrompt));
        // …and the log block itself only appends (modulo the trailing section
        // separator).
        String logBlock(String s) => s
            .substring(
              s.indexOf('## Task Log'),
              s.indexOf('## Current Task Context'),
            )
            .trimRight();
        expect(logBlock(secondPrompt), startsWith(logBlock(firstPrompt)));
        expect(logBlock(secondPrompt), contains('second note'));

        // Database row order cannot alter the chronological projection.
        links.insert(0, links.removeLast());
        final repeated = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: 'reordered',
          triggerTokens: {},
          threadId: threadId,
        );
        expect(repeated.success, isTrue);
        expect(openings, hasLength(3));
        final shuffled = openings.last.request.gemini().compare(
          openings[1].request.gemini(),
          RequestPhase.opening,
        );
        reportPrefix(PrefixScenario.shuffled, shuffled);
        expect(shuffled.sharedBytes, shuffled.bytes);
        expect(shuffled.previousBytes, shuffled.bytes);
      });

      test('a neighbor report change leaves the stable prefix byte-identical '
          '(parent/linked summaries live in the volatile tail)', () async {
        // asm-2 / ADR 0027: the parent-project and linked-task blocks embed
        // OTHER agents' reports, which change out-of-band with this task's
        // wakes. They must sit AFTER the task log so a neighbor's republish
        // cannot void this task's warm prefix cache. Here the log is held
        // constant and only the parent-project report changes between wakes.
        const noteContent = {'entryType': 'text', 'text': 'stable note'};
        final noteDigest = ContentDigest.of(noteContent);

        when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.system,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.summary,
          ),
        ).thenAnswer((_) async => []);
        when(() => mockAgentRepository.getLinksFrom(agentId)).thenAnswer(
          (_) async => <AgentLink>[
            AgentLink.messagePayload(
              id: 'pl-1',
              fromId: agentId,
              toId: noteDigest,
              createdAt: DateTime(2024, 6, 2),
              updatedAt: DateTime(2024, 6, 2),
              vectorClock: null,
              contentEntryId: 'e1',
              sourceCreatedAt: DateTime(2024, 6),
            ),
          ],
        );
        when(() => mockAgentRepository.getEntity(noteDigest)).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: noteDigest,
            agentId: agentId,
            createdAt: DateTime(2024, 6, 2),
            vectorClock: null,
            content: noteContent,
          ),
        );
        when(
          () => mockAiInputRepository.buildTaskStateMarkdown(taskId),
        ).thenAnswer(
          (_) async => (
            fingerprint: '- Title: Slim header',
            prompt: () => '- Title: Slim header',
          ),
        );

        stubFullExecutePath(
          mockAgentRepository: mockAgentRepository,
          mockAiInputRepository: mockAiInputRepository,
          mockAiConfigRepository: mockAiConfigRepository,
          mockConversationManager: mockConversationManager,
          testAgentState: testAgentState,
          geminiModel: geminiModel,
          geminiProvider: geminiProvider,
          agentId: agentId,
          taskId: taskId,
        );

        // The parent-project agent republishes between the two wakes — its
        // tldr and createdAt change, simulating out-of-band neighbor activity.
        var projectWake = 0;
        when(
          () => mockAiInputRepository.buildCategoryKnowledge(taskId),
        ).thenAnswer((_) async => null);
        when(
          () => mockAiInputRepository.buildProjectContextJsonForTask(taskId),
        ).thenAnswer((_) async {
          projectWake++;
          return jsonEncode({
            'projectId': 'proj-1',
            'latestProjectAgentReport': {
              'tldr': 'Project tldr v$projectWake',
              'createdAt': '2024-06-0${projectWake}T00:00:00.000',
            },
          });
        });

        final openings = recordOpenings();
        final workflow = createTestWorkflow(
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiInputRepository: mockAiInputRepository,
          aiConfigRepository: mockAiConfigRepository,
          journalDb: mockJournalDb,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          checklistRepository: mockChecklistRepository,
          labelsRepository: mockLabelsRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          inputCaptureService: RecordingCaptureService(),
          logSummarizer: stubLogSummarizer(),
        );

        final firstResult = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {},
          threadId: threadId,
        );
        expect(firstResult.success, isTrue);
        final firstPrompt = openings.single.text;

        final secondResult = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: 'run-key-2',
          triggerTokens: {},
          threadId: threadId,
        );
        expect(secondResult.success, isTrue);
        expect(openings, hasLength(2));
        final secondPrompt = openings.last.text;
        compareOpenings(
          openings.first.request,
          openings.last.request,
          PrefixScenario.taskNeighbor,
        );

        // The neighbor report changed, yet everything up to the task log is
        // byte-identical — the warm prefix cache survives.
        String head(String s) => s.substring(0, s.indexOf('## Task Log'));
        expect(head(secondPrompt), head(firstPrompt));

        // The parent-project block lives in the volatile tail (after the log)
        // and reflects the changed neighbor report.
        expect(
          secondPrompt.indexOf('## Parent Project Context'),
          greaterThan(secondPrompt.indexOf('## Task Log')),
        );
        expect(firstPrompt, contains('Project tldr v1'));
        expect(secondPrompt, contains('Project tldr v2'));
      });
    });
  });
}
