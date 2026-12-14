import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/projection/input_events.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/ai/conversation/context_budget.dart';
import 'package:lotti/services/domain_logging.dart';

/// The read-flip outcome of one wake's memory pipeline
/// (capture → fold → assemble), as consumed by a workflow's prompt assembly.
class WakeMemoryView {
  /// Wraps a pipeline result.
  const new({
    required this.compactedLog,
    required this.useCompactedLog,
    this.activeSummaryId,
    this.lastEventPosition,
  });

  /// The assembled `active summary + event tail` block, or null when
  /// assembly failed.
  final String? compactedLog;

  /// True when the prompt should use [compactedLog] instead of the legacy
  /// inline context: capture succeeded and a non-empty replacement exists.
  final bool useCompactedLog;

  /// Reconstruction marker (ADR 0020 v2 prompt records): the active
  /// checkpoint's summary-message id at assembly time, or null.
  final String? activeSummaryId;

  /// Reconstruction marker: position of the last rendered tail event, or
  /// null when the tail was empty.
  final EventPosition? lastEventPosition;
}

/// The shared per-wake memory pipeline (ADR 0016/0017/0020), one instance per
/// workflow: captures the wake's rendered sources into the append-only log,
/// folds the oldest events past the trigger watermark into an LLM-distilled
/// summary checkpoint using the wake's own model, and assembles the compacted
/// log block.
///
/// Every step is non-fatal and degrades to the inline context when it cannot
/// produce a trustworthy replacement: capture failures, summarizer failures
/// and assembly failures are logged and absorbed — memory is an optimization,
/// never a correctness requirement for a wake.
class AgentWakeMemory {
  /// Creates the pipeline.
  new({
    required this.syncService,
    required this.domainLogger,
    this.inputCaptureService,
    this.logSummarizer,
    this.logDomain = LogDomain.agentWorkflow,
  });

  /// Sync-aware writes + repository reads for the compactor.
  final AgentSyncService syncService;

  /// Capture service (ADR 0020); when null, capture is skipped and the
  /// read-flip never engages.
  final AgentInputCaptureService? inputCaptureService;

  /// The LLM edge for folds; when null, tails grow unbounded but reads still
  /// flip (no summarization).
  final AgentLogLlmSummarizer? logSummarizer;

  /// Structured logger for compaction progress and failures.
  final DomainLogger domainLogger;

  /// Domain for diagnostics (workflows share `agentWorkflow`).
  final LogDomain logDomain;

  void _log(String message) {
    domainLogger.log(logDomain, message, subDomain: 'compaction');
  }

  void _logError(String message, {Object? error}) {
    if (error == null) return;
    domainLogger.error(logDomain, error, message: message);
  }

  /// Step 1a — capture this wake's rendered [sources] into the log
  /// (per-source, content-addressed, BEFORE assembly so the input frontier
  /// reflects the latest content). Returns whether capture succeeded;
  /// failures are logged and absorbed.
  Future<bool> capture({
    required String agentId,
    required List<RenderedSource> sources,
    required DateTime at,
    required String threadId,
    required String runKey,
  }) async {
    final captureService = inputCaptureService;
    if (captureService == null) return false;
    try {
      await captureService.captureWakeInputs(
        agentId: agentId,
        sources: sources,
        at: at,
        threadId: threadId,
        runKey: runKey,
      );
      return true;
    } catch (e) {
      _logError('failed to capture wake inputs', error: e);
      return false;
    }
  }

  /// Step 1b — fold past the [budget] watermark (down to [retainTokens]) with
  /// the wake's resolved [model]/[provider], assemble the compacted log, and
  /// evaluate the read-flip gates. Verified windows can tighten both
  /// watermarks proportionally before a fold. Checkpoint coverage and
  /// source order remain the compactor's responsibility.
  ///
  /// [inlineEvents] join the substrate (e.g. resolved proposal verdicts via
  /// `decisionEventsFromLedger`); [captureSucceeded] is [capture]'s result.
  /// [resolveInlineContent] lazily resolves content for deferred inline events
  /// (e.g. day capture transcripts) — invoked only for the post-cutoff tail.
  Future<WakeMemoryView> compactAndAssemble({
    required String agentId,
    required bool captureSucceeded,
    required String model,
    required AiConfigInferenceProvider provider,
    required DateTime at,
    required String threadId,
    required String runKey,
    int? completionLimit,
    int budget = 50000,
    int retainTokens = 20000,
    List<InputEvent> inlineEvents = const [],
    Future<Map<String, Object?>?> Function(String contentEntryId)?
    resolveInlineContent,
  }) async {
    if (!captureSucceeded) {
      _log(
        'compaction read-flip: capture=false assembledChars=-1 '
        'useCompactedLog=false',
      );
      return const WakeMemoryView(
        compactedLog: null,
        useCompactedLog: false,
      );
    }

    final route = ContextBudget.resolve(
      model: model,
      provider: provider,
      completionLimit: completionLimit,
    );
    final limits =
        route?.historyLimits(budget, retainTokens) ??
        (trigger: budget, retain: retainTokens);
    final compactor = AgentLogCompactor(
      estimateTailTokens: route == null ? null : estimateStructuredTokens,
      syncService: syncService,
      inlineEvents: inlineEvents,
      resolveInlineContent: resolveInlineContent,
    );

    AssembledLog? assembled;
    var folded = false;
    final preparation = Stopwatch()..start();
    final summarizerService = logSummarizer;
    if (summarizerService != null) {
      try {
        final prepared = await compactor.compactAndAssemble(
          agentId: agentId,
          budget: limits.trigger,
          retainTokens: limits.retain,
          summarize: ({required sources, priorSummary}) =>
              summarizerService.summarize(
                sources: sources,
                priorSummary: priorSummary,
                model: model,
                provider: provider,
              ),
          at: at,
          threadId: threadId,
          runKey: runKey,
        );
        assembled = prepared.log;
        folded = prepared.newSummaryId != null;
      } catch (e) {
        _logError('failed to compact agent log', error: e);
      }
    }

    // Only flip the read when a real compacted replacement exists: capture/
    // compaction are optional and non-fatal, so if nothing was captured
    // (empty assembly) the wake falls back to the full inline context rather
    // than losing its log.
    try {
      assembled ??= await compactor.assembleContextDetailed(agentId);
    } catch (e) {
      // Non-fatal: a read-side bug degrades to the legacy inline context
      // (and logs loudly) instead of killing the wake.
      _logError('failed to assemble compacted task log', error: e);
    }
    final compactedLog = assembled?.text;
    final useCompactedLog =
        captureSucceeded &&
        compactedLog != null &&
        compactedLog.trim().isNotEmpty;
    // PII-safe read-flip diagnostics: which gate kept the inline context?
    _log(
      'compaction read-flip: capture=$captureSucceeded '
      'elapsedMs=${preparation.elapsedMilliseconds} folded=$folded '
      'budgetTokens=${limits.trigger} retainTokens=${limits.retain} '
      'assembledChars=${compactedLog?.length ?? -1} '
      'useCompactedLog=$useCompactedLog',
    );
    return WakeMemoryView(
      compactedLog: compactedLog,
      useCompactedLog: useCompactedLog,
      activeSummaryId: assembled?.activeSummaryId,
      lastEventPosition: assembled?.lastEventPosition,
    );
  }
}
