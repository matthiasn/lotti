import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/workflow/agent_wake_memory.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

final _provider = AiConfig.inferenceProvider(
  id: 'provider-1',
  baseUrl: 'https://example.com',
  apiKey: 'key',
  name: 'Test',
  createdAt: DateTime(2024),
  inferenceProviderType: InferenceProviderType.genericOpenAi,
) as AiConfigInferenceProvider;

/// A capture service that always fails, for the absorb-and-degrade path.
class _ThrowingCaptureService implements AgentInputCaptureService {
  @override
  Future<CaptureDelta> captureWakeInputs({
    required String agentId,
    required List<RenderedSource> sources,
    required DateTime at,
    String? threadId,
    String? runKey,
    List<AgentMessageEntity>? systemMessages,
    List<AgentLink>? links,
  }) async {
    throw StateError('capture blew up');
  }
}

void main() {
  setUpAll(registerAllFallbackValues);
  late MockAgentSyncService syncService;
  late MockAgentRepository agentRepository;

  setUp(() {
    syncService = MockAgentSyncService();
    agentRepository = MockAgentRepository();
  });

  Future<WakeMemoryView> assemble(
    AgentWakeMemory memory, {
    required bool captureSucceeded,
  }) => memory.compactAndAssemble(
    agentId: 'agent-1',
    captureSucceeded: captureSucceeded,
    model: 'model-1',
    provider: _provider,
    at: DateTime(2024, 3, 15),
    threadId: 'thread-1',
    runKey: 'run-1',
  );

  test(
    'a verified small model scales both tail limits down together',
    () async {
      when(() => syncService.repository).thenReturn(agentRepository);
      when(() => agentRepository.getMessagesByKind(any(), any()))
          .thenAnswer((_) async => []);
      when(() => agentRepository.getLinksFrom(any()))
          .thenAnswer((_) async => []);
      when(() => agentRepository.getEntitiesByIds(any()))
          .thenAnswer((_) async => {});
      final logger = MockDomainLogger();
      final memory = AgentWakeMemory(
        domainLogger: logger,
        syncService: syncService,
        logSummarizer: MockAgentLogLlmSummarizer(),
      );
      await memory.compactAndAssemble(
        agentId: 'agent-1',
        captureSucceeded: true,
        model: 'ministral-3b-2512',
        provider: _provider.copyWith(
          inferenceProviderType: InferenceProviderType.mistral,
          baseUrl: 'https://api.mistral.ai/v1',
        ),
        at: DateTime.utc(2026),
        threadId: 'thread',
        runKey: 'run',
        budget: 80000,
        retainTokens: 32000,
      );
      verify(
        () => logger.log(
          LogDomain.agentWorkflow,
          any(that: contains('budgetTokens=50790 retainTokens=20316')),
          subDomain: 'compaction',
        ),
      ).called(1);
    },
  );

  test(
    'unfolded wake resolves each memory source once and refreshes next wake',
    () async {
      when(() => syncService.repository).thenReturn(agentRepository);
      when(
        () => agentRepository.getMessagesByKind(any(), any()),
      ).thenAnswer((_) async => []);
      when(
        () => agentRepository.getLinksFrom(any()),
      ).thenAnswer((_) async => []);
      when(
        () => agentRepository.getEntitiesByIds(any()),
      ).thenAnswer((_) async => {});
      final summarizer = MockAgentLogLlmSummarizer();
      final memory = AgentWakeMemory(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        logSummarizer: summarizer,
      );
      final at = DateTime.utc(2024, 3, 15);
      var reads = 0;
      Future<WakeMemoryView> wake() => memory.compactAndAssemble(
        agentId: 'agent-1',
        captureSucceeded: true,
        model: 'model-1',
        provider: _provider,
        at: at,
        threadId: 'thread-1',
        runKey: 'run-1',
        inlineEvents: [
          InputEvent.inlineDeferred(
            position: EventPosition(at: at, sourceAt: at, key: 'capture|entry'),
            contentEntryId: 'entry',
            sourceCreatedAt: at,
          ),
        ],
        resolveInlineContent: (_) async => {'text': 'snapshot ${++reads}'},
      );
      final first = await wake();
      expect(first.useCompactedLog, isTrue);
      expect(first.compactedLog, contains('snapshot 1'));
      expect(reads, 1);
      final second = await wake();
      expect(second.compactedLog, contains('snapshot 2'));
      expect(reads, 2);
      verify(
        () => agentRepository.getMessagesByKind(
          'agent-1',
          AgentMessageKind.system,
        ),
      ).called(2);
      verifyZeroInteractions(summarizer);
    },
  );

  group('compactAndAssemble read-flip gates', () {
    test(
      'skips compactor reads when this wake did not refresh capture',
      () async {
        final memory = AgentWakeMemory(
          domainLogger: MockDomainLogger(),
          syncService: syncService,
        );

        final view = await assemble(memory, captureSucceeded: false);

        expect(view.compactedLog, isNull);
        expect(view.useCompactedLog, isFalse);
        verifyNever(() => syncService.repository);
      },
    );

    test('empty assembled log falls back to inline context', () async {
      when(() => syncService.repository).thenReturn(agentRepository);
      when(
        () => agentRepository.getMessagesByKind(
          'agent-1',
          AgentMessageKind.system,
        ),
      ).thenAnswer((_) async => []);
      when(
        () => agentRepository.getMessagesByKind(
          'agent-1',
          AgentMessageKind.observation,
        ),
      ).thenAnswer((_) async => []);
      when(() => agentRepository.getLinksFrom('agent-1')).thenAnswer(
        (_) async => [],
      );
      final memory = AgentWakeMemory(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
      );

      final view = await assemble(memory, captureSucceeded: true);

      expect(view.compactedLog, isEmpty);
      expect(view.useCompactedLog, isFalse);
    });
  });

  group('capture', () {
    test('returns false when no capture service is wired', () async {
      final memory = AgentWakeMemory(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
      );

      final succeeded = await memory.capture(
        agentId: 'agent-1',
        sources: const [],
        at: DateTime(2024, 3, 15),
        threadId: 'thread-1',
        runKey: 'run-1',
      );

      expect(succeeded, isFalse);
    });

    test('absorbs capture failures and returns false', () async {
      final memory = AgentWakeMemory(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        inputCaptureService: _ThrowingCaptureService(),
      );

      final succeeded = await memory.capture(
        agentId: 'agent-1',
        sources: const [],
        at: DateTime(2024, 3, 15),
        threadId: 'thread-1',
        runKey: 'run-1',
      );

      expect(succeeded, isFalse);
    });
  });
}
