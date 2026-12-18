import 'dart:async';
import 'dart:math' as math;

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_directive_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/repository/inference_repository_interface.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_reconcile_models.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

/// Model-facing mode of one day-agent wake.
enum DayAgentWakeKind { capture, draft, refine, chat, digest, general }

/// Maximum provider-stream lifetime for each wake kind.
///
/// This deadline includes streamed reasoning. A model that keeps emitting
/// thought chunks without producing the terminal artifact cannot extend the
/// user's wait to the wake orchestrator's ten-minute run cap
/// (`WakeOrchestrator.wakeRunMaxDuration`).
///
/// Only the draft deadline is the user's to set (Daily OS settings), from
/// [draftChoices]: a local model on modest hardware may need minutes where a
/// hosted one needs seconds. Every choice stays well inside that run cap, so
/// the model's deadline, not the orchestrator's abort, ends a slow draft.
class DayAgentInferenceTimeoutPolicy {
  const new({
    this.capture = const Duration(seconds: 20),
    this.draft = defaultDraft,
    this.refine = const Duration(seconds: 30),
    this.chat = const Duration(seconds: 90),
    this.digest = const Duration(seconds: 60),
    this.general = const Duration(seconds: 60),
  });

  /// The draft deadline when the user has not chosen one.
  static const defaultDraft = Duration(seconds: 30);

  /// The draft deadlines the user may choose, shortest first; the first is
  /// [defaultDraft].
  static const draftChoices = <Duration>[
    defaultDraft,
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  /// The draft deadline stored as [seconds] (the persisted form of the
  /// user's choice): the matching entry of [draftChoices], or [defaultDraft]
  /// when nothing is stored or the stored value is not (or no longer) offered.
  static Duration draftFromStoredSeconds(String? seconds) {
    final parsed = int.tryParse(seconds ?? '');
    return draftChoices.firstWhere(
      (choice) => choice.inSeconds == parsed,
      orElse: () => defaultDraft,
    );
  }

  final Duration capture;
  final Duration draft;
  final Duration refine;

  /// A chat turn may answer, draft the whole day or propose a change.
  final Duration chat;
  final Duration digest;
  final Duration general;

  Duration forKind(DayAgentWakeKind kind) => switch (kind) {
    DayAgentWakeKind.capture => capture,
    DayAgentWakeKind.draft => draft,
    DayAgentWakeKind.refine => refine,
    DayAgentWakeKind.chat => chat,
    DayAgentWakeKind.digest => digest,
    DayAgentWakeKind.general => general,
  };
}

/// The fixed [DayAgentInferenceTimeoutPolicy], for a workflow whose deadlines
/// are not user-set.
Future<DayAgentInferenceTimeoutPolicy>
defaultDayAgentInferenceTimeouts() async =>
    const DayAgentInferenceTimeoutPolicy();

/// Per-provider-turn output ceilings selected from measured Daily OS wakes.
///
/// Drafts receive more headroom because they serialize a complete block list;
/// digests receive additional headroom after repeated output-limit failures.
/// Capture, refine, and general turns produce smaller bounded artifacts. The
/// policy is injected into the day-agent workflow, so tests and future provider
/// profiles can tune it without bypassing the truncation safety boundary.
class DayAgentOutputTokenBudgetPolicy {
  const new({
    this.capture = 4096,
    this.draft = 8192,
    this.refine = 4096,
    this.chat = 8192,
    this.digest = 16384,
    this.general = 4096,
    this.reasoningChatOrDraft = 32768,
  });

  final int capture;
  final int draft;
  final int refine;

  /// A chat turn may serialize a whole day's blocks, like a draft.
  final int chat;
  final int digest;
  final int general;

  /// A reasoning model's chat and draft turns. Its reasoning counts against
  /// the ceiling: Mistral 5 Nano reasoned 7–8k tokens on a first chat turn at
  /// `low` and wrote up to 14.7k (2026-12-18 Gym). The wake's deadline, not
  /// this ceiling, bounds how long such a turn may take.
  final int reasoningChatOrDraft;

  int forKind(DayAgentWakeKind kind, {bool reasoning = false}) =>
      switch (kind) {
        DayAgentWakeKind.capture => capture,
        DayAgentWakeKind.draft when reasoning => reasoningChatOrDraft,
        DayAgentWakeKind.draft => draft,
        DayAgentWakeKind.refine => refine,
        DayAgentWakeKind.chat when reasoning => reasoningChatOrDraft,
        DayAgentWakeKind.chat => chat,
        DayAgentWakeKind.digest => digest,
        DayAgentWakeKind.general => general,
      };

  /// The ceiling a [kind] turn on [model] gets: this policy's, lowered (never
  /// raised) by the model row's own `maxCompletionTokens`.
  int ceilingFor(DayAgentWakeKind kind, AiConfigModel? model) {
    final budget = forKind(kind, reasoning: model?.isReasoningModel ?? false);
    return math.min(budget, model?.maxCompletionTokens ?? budget);
  }
}

/// A provider exhausted the output ceiling before completing its response.
class DayAgentOutputLimitExceededException implements Exception {
  const new({
    required this.wakeKind,
    required this.maxCompletionTokens,
  });

  final DayAgentWakeKind wakeKind;
  final int maxCompletionTokens;

  @override
  String toString() =>
      'DayAgentOutputLimitExceededException: ${wakeKind.name} inference '
      'reached its $maxCompletionTokens-token output ceiling';
}

/// Applies a hard output ceiling and classifies truncated provider responses.
///
/// The ceiling is forwarded to the provider for every turn. A provider may
/// signal exhaustion explicitly with `finish_reason: length`; Gemini-style
/// adapters can omit that signal, so reported completion usage at the ceiling
/// is treated equivalently. The error is emitted only after the provider stream
/// ends, before the conversation repository can execute a collected tool call.
/// Reported usage above 4,096 tokens is logged once per provider turn, including
/// when the stream fails after reporting usage, without recording its content.
class DayAgentOutputBudgetInferenceRepository
    implements InferenceRepositoryInterface {
  new({
    required this.delegate,
    required this.wakeKind,
    required this.maxCompletionTokens,
    this.domainLogger,
  }) {
    if (maxCompletionTokens <= 0) {
      throw ArgumentError.value(
        maxCompletionTokens,
        'maxCompletionTokens',
        'must be positive',
      );
    }
  }

  final InferenceRepositoryInterface delegate;
  final DayAgentWakeKind wakeKind;
  final int maxCompletionTokens;
  final DomainLogger? domainLogger;

  static const _outputLoggingThreshold = 4096;

  int _effectiveLimit(int? requested) =>
      requested == null || requested > maxCompletionTokens
      ? maxCompletionTokens
      : requested;

  Stream<ChatStreamEvent> _bound(
    Stream<ChatStreamEvent> source,
    int effectiveLimit,
    InferenceProviderType providerType,
  ) async* {
    var reachedLimit = false;
    var peakCompletionTokens = 0;
    var peakReasoningTokens = 0;
    var peakEffectiveTokens = 0;
    try {
      await for (final response in source) {
        final choices = response.choices;
        if (choices != null &&
            choices.any(
              (choice) => choice.finishReason == FinishReason.length,
            )) {
          reachedLimit = true;
        }
        final usage = response.usage;
        final completionTokens = usage?.completionTokens;
        final reasoningTokens =
            usage?.completionTokensDetails?.reasoningTokens ?? 0;
        final effectiveCompletionTokens = completionTokens == null
            ? null
            : completionTokens +
                  (providerType == InferenceProviderType.gemini
                      ? reasoningTokens
                      : 0);
        if (effectiveCompletionTokens != null &&
            effectiveCompletionTokens >= effectiveLimit) {
          reachedLimit = true;
        }
        if (effectiveCompletionTokens != null &&
            effectiveCompletionTokens > peakEffectiveTokens) {
          peakCompletionTokens = completionTokens!;
          peakReasoningTokens = reasoningTokens;
          peakEffectiveTokens = effectiveCompletionTokens;
        }
        yield response;
      }
    } finally {
      if (peakEffectiveTokens > _outputLoggingThreshold) {
        domainLogger?.log(
          LogDomain.agentWorkflow,
          'high output usage: wakeKind=${wakeKind.name} '
          'completionTokens=$peakCompletionTokens '
          'reasoningTokens=$peakReasoningTokens '
          'effectiveCompletionTokens=$peakEffectiveTokens '
          'threshold=$_outputLoggingThreshold '
          'maxCompletionTokens=$effectiveLimit',
          subDomain: 'outputBudget',
        );
      }
    }
    if (reachedLimit) {
      throw DayAgentOutputLimitExceededException(
        wakeKind: wakeKind,
        maxCompletionTokens: effectiveLimit,
      );
    }
  }

  @override
  Stream<ChatStreamEvent> generateTextWithMessages({
    required List<ChatMessage> messages,
    required String model,
    required double temperature,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    Map<String, String>? thoughtSignatures,
    ThoughtSignatureCollector? signatureCollector,
    int? turnIndex,
    InferenceImpactCollector? impactCollector,
  }) {
    final effectiveLimit = _effectiveLimit(maxCompletionTokens);
    return _bound(
      delegate.generateTextWithMessages(
        messages: messages,
        model: model,
        temperature: temperature,
        provider: provider,
        maxCompletionTokens: effectiveLimit,
        tools: tools,
        toolChoice: toolChoice,
        thoughtSignatures: thoughtSignatures,
        signatureCollector: signatureCollector,
        turnIndex: turnIndex,
        impactCollector: impactCollector,
      ),
      effectiveLimit,
      provider.inferenceProviderType,
    );
  }

  @override
  Stream<ChatStreamEvent> generateText({
    required String prompt,
    required String model,
    required double temperature,
    required String? systemMessage,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
  }) {
    final effectiveLimit = _effectiveLimit(maxCompletionTokens);
    return _bound(
      delegate.generateText(
        prompt: prompt,
        model: model,
        temperature: temperature,
        systemMessage: systemMessage,
        provider: provider,
        maxCompletionTokens: effectiveLimit,
        tools: tools,
        toolChoice: toolChoice,
      ),
      effectiveLimit,
      provider.inferenceProviderType,
    );
  }
}

/// Classified provider deadline failure for one day-agent wake.
class DayAgentInferenceTimedOutException extends TimeoutException {
  new({
    required this.wakeKind,
    required Duration timeout,
  }) : super(
         '${wakeKind.name} inference exceeded its '
         '${timeout.inSeconds}s deadline',
         timeout,
       );

  final DayAgentWakeKind wakeKind;
}

/// Applies a mode-specific total deadline to day-agent inference streams.
///
/// The timer starts when the first provider stream is subscribed and does not
/// reset for a later provider turn or streamed thought/content chunk. Crossing
/// it cancels every active upstream subscription before reporting the
/// classified timeout, so a late tool batch cannot mutate after the outbox
/// starts a retry.
class DayAgentTimeoutInferenceRepository
    implements InferenceRepositoryInterface {
  new({
    required this.delegate,
    required this.wakeKind,
    required this.timeout,
  }) {
    if (timeout <= Duration.zero) {
      throw ArgumentError.value(
        timeout,
        'timeout',
        'must be positive',
      );
    }
  }

  final InferenceRepositoryInterface delegate;
  final DayAgentWakeKind wakeKind;
  final Duration timeout;
  Timer? _wakeDeadline;
  final _active =
      <StreamController<ChatStreamEvent>, Future<void> Function()>{};
  var _expired = false;
  var _disposed = false;

  DayAgentInferenceTimedOutException _timeoutError() =>
      DayAgentInferenceTimedOutException(
        wakeKind: wakeKind,
        timeout: timeout,
      );

  void _startDeadlineIfNeeded() {
    if (_wakeDeadline == null && !_expired && !_disposed) {
      _wakeDeadline = Timer(timeout, _expire);
    }
  }

  Future<void> _cancelSafely(Future<void> Function() cancel) async {
    try {
      await cancel();
    } catch (_) {
      // The timeout is already the classified failure for this wake. Some
      // async provider streams surface their in-flight HTTP error from
      // StreamSubscription.cancel(); letting that detached cleanup future
      // escape would fail the process after the durable retry succeeds.
    }
  }

  void _expire() {
    if (_disposed) return;
    _wakeDeadline?.cancel();
    _wakeDeadline = null;
    _expired = true;
    for (final entry in _active.entries.toList()) {
      _active.remove(entry.key);
      unawaited(_cancelSafely(entry.value));
      entry.key.addError(_timeoutError());
      unawaited(entry.key.close());
    }
  }

  Stream<ChatStreamEvent> _bound(
    Stream<ChatStreamEvent> source,
  ) {
    late final StreamController<ChatStreamEvent> controller;
    StreamSubscription<ChatStreamEvent>? subscription;

    controller = StreamController<ChatStreamEvent>(
      sync: true,
      onListen: () {
        if (_disposed) {
          unawaited(controller.close());
          return;
        }
        _startDeadlineIfNeeded();
        if (_expired) {
          controller.addError(_timeoutError());
          unawaited(controller.close());
          return;
        }
        _active[controller] = () async {
          await subscription?.cancel();
        };
        subscription = source.listen(
          controller.add,
          onError: controller.addError,
          onDone: () {
            if (_active.remove(controller) != null) {
              unawaited(controller.close());
            }
          },
        );
      },
      onCancel: () async {
        final cancel = _active.remove(controller);
        if (cancel != null) {
          await _cancelSafely(cancel);
        }
      },
    );
    return controller.stream;
  }

  /// Cancels the wake deadline and any provider stream still in flight.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _wakeDeadline?.cancel();
    _wakeDeadline = null;
    final active = _active.entries.toList(growable: false);
    _active.clear();
    for (final entry in active) {
      await _cancelSafely(entry.value);
      await entry.key.close();
    }
  }

  @override
  Stream<ChatStreamEvent> generateTextWithMessages({
    required List<ChatMessage> messages,
    required String model,
    required double temperature,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    Map<String, String>? thoughtSignatures,
    ThoughtSignatureCollector? signatureCollector,
    int? turnIndex,
    InferenceImpactCollector? impactCollector,
  }) => _bound(
    delegate.generateTextWithMessages(
      messages: messages,
      model: model,
      temperature: temperature,
      provider: provider,
      maxCompletionTokens: maxCompletionTokens,
      tools: tools,
      toolChoice: toolChoice,
      thoughtSignatures: thoughtSignatures,
      signatureCollector: signatureCollector,
      turnIndex: turnIndex,
      impactCollector: impactCollector,
    ),
  );

  @override
  Stream<ChatStreamEvent> generateText({
    required String prompt,
    required String model,
    required double temperature,
    required String? systemMessage,
    required AiConfigInferenceProvider provider,
    int? maxCompletionTokens,
    List<Tool>? tools,
    ToolChoice? toolChoice,
  }) => _bound(
    delegate.generateText(
      prompt: prompt,
      model: model,
      temperature: temperature,
      systemMessage: systemMessage,
      provider: provider,
      maxCompletionTokens: maxCompletionTokens,
      tools: tools,
      toolChoice: toolChoice,
    ),
  );
}

/// Raised when a day-agent tool call fails (bad arguments, unknown tool, or a
/// failed side effect). Carries a human-readable [message] surfaced back to the
/// model as the tool result so it can recover.
class DayAgentToolException implements Exception {
  const new(this.message);

  final String message;
}

/// Raised when a drafting wake completes without ever persisting a
/// `draft_day_plan` tool call, even after the forced single retry. Signals a
/// degenerate model run rather than a recoverable per-tool error.
class MissingDraftDayPlanException implements Exception {
  const new();

  @override
  String toString() {
    return 'Drafting wake did not persist draft_day_plan after forced retry.';
  }
}

/// Raised when a chat wake ends without calling `reply_to_user`: the user
/// would see no answer, so the wake fails and the chat offers Retry.
class MissingChatReplyException implements Exception {
  const new();

  @override
  String toString() => 'Chat wake ended without reply_to_user.';
}

/// Raised when a capture wake completes without ever persisting a
/// `parse_capture_to_items` tool call, even after the forced single retry.
class MissingCaptureParseException implements Exception {
  const new();

  @override
  String toString() {
    return 'Capture wake did not persist parse_capture_to_items after forced '
        'retry.';
  }
}

/// Inputs for a capture wake: the raw [CaptureEntity] (transcript + audio ref)
/// and the task corpus the model can match against. [toJson] renders the
/// JSON block injected into the prompt.
class CaptureContext {
  const new({
    required this.capture,
    required this.taskCorpus,
  });

  final CaptureEntity capture;
  final List<Map<String, Object?>> taskCorpus;

  Map<String, Object?> toJson() => {
    'captureId': capture.id,
    'transcript': capture.transcript,
    'capturedAt': capture.capturedAt.toIso8601String(),
    'audioRef': capture.audioRef,
    'taskCorpus': taskCorpus,
  };
}

/// Inputs for a drafting wake: any existing [baselinePlan] to revise plus the
/// tasks and parsed capture items the user already decided to include
/// (`decidedTasks` / `decidedCaptureItems`). [toJson] serializes the whole
/// baseline plan (blocks + energy bands) and decisions into the prompt block.
class DraftingContext {
  const new({
    this.baselinePlan,
    this.decidedTasks = const [],
    this.decidedCaptureItems = const [],
    this.baselineTaskStates = const {},
  });

  final DayPlanEntity? baselinePlan;
  final List<DecidedTaskRef> decidedTasks;
  final List<ParsedItemEntity> decidedCaptureItems;

  /// Blocked-work state (ADR 0043) for tasks the baseline plan schedules,
  /// keyed by task id, present only for tasks that are actually blocked.
  /// Annotates the blocks below rather than `decidedTasks`, which the prompt
  /// defines as tasks the *user* approved for placement.
  final Map<String, PlannedTaskState> baselineTaskStates;

  Map<String, Object?> toJson() {
    final plan = baselinePlan;
    return <String, Object?>{
      'requested': true,
      'baselinePlan': plan == null
          ? null
          : <String, Object?>{
              'planId': plan.id,
              'dayId': plan.dayId,
              'planDate': plan.planDate.toIso8601String(),
              'capacityMinutes': plan.capacityMinutes,
              'scheduledMinutes': plan.scheduledMinutes,
              'blocks': [
                for (final block in plan.data.plannedBlocks)
                  <String, Object?>{
                    'id': block.id,
                    'title': block.title,
                    'taskId': block.taskId,
                    'categoryId': block.categoryId,
                    'start': block.startTime.toIso8601String(),
                    'end': block.endTime.toIso8601String(),
                    'type': block.type.name,
                    'state': block.state.name,
                    'reason': block.reason,
                    'note': block.note,
                    // Only when the task became blocked since this block was
                    // drafted — by status or by link, since ADR 0043's rule is
                    // a union. Absent otherwise, so an unblocked plan
                    // serializes exactly as before.
                    if (baselineTaskStates[block.taskId] case final state?)
                      ...state.toJson(),
                  },
              ],
              'energyBands': [
                for (final band in plan.energyBands) band.toJson(),
              ],
            },
      'decidedTasks': [for (final task in decidedTasks) task.toJson()],
      'decidedCaptureItems': [
        for (final item in decidedCaptureItems)
          <String, Object?>{
            'id': item.id,
            'kind': item.kind.name,
            'title': item.title,
            'categoryId': item.categoryId,
            'confidence': item.confidence.name,
            'confidenceScore': item.confidenceScore,
            'lowConfidence': item.lowConfidence,
            'spokenPhrase': item.spokenPhrase,
            'matchedTaskId': item.matchedTaskId,
            'estimateMinutes': item.estimateMinutes,
            'timeAnchor': item.timeAnchor,
            'proposedUpdate': item.proposedUpdate,
          },
      ],
    };
  }
}

/// Inputs for a refine wake: the existing [baselinePlan] the spoken request
/// reshapes. [toJson] serializes that plan (blocks + energy bands) as the
/// reference the model proposes a diff against.
class RefineContext {
  const new({this.baselinePlan});

  final DayPlanEntity? baselinePlan;

  Map<String, Object?> toJson() {
    final plan = baselinePlan;
    return <String, Object?>{
      'requested': true,
      'baselinePlan': plan == null
          ? null
          : <String, Object?>{
              'planId': plan.id,
              'dayId': plan.dayId,
              'planDate': plan.planDate.toIso8601String(),
              'capacityMinutes': plan.capacityMinutes,
              'scheduledMinutes': plan.scheduledMinutes,
              'blocks': [
                for (final block in plan.data.plannedBlocks)
                  <String, Object?>{
                    'id': block.id,
                    'title': block.title,
                    'taskId': block.taskId,
                    'categoryId': block.categoryId,
                    'start': block.startTime.toIso8601String(),
                    'end': block.endTime.toIso8601String(),
                    'type': block.type.name,
                    'state': block.state.name,
                    'reason': block.reason,
                    'note': block.note,
                  },
              ],
              'energyBands': [
                for (final band in plan.energyBands) band.toJson(),
              ],
            },
    };
  }
}

/// Rendered durable-knowledge prompt blocks (ADR 0022): the always-on hook
/// index and the scope-filtered full statements for the current wake.
class KnowledgeContext {
  const new({required this.hookIndex, required this.statements});

  const new empty() : hookIndex = '', statements = '';

  final String hookIndex;
  final String statements;
}

// ── Pure helpers (de-statified from DayAgentWorkflow) ──────────────────────

const workflowUuid = Uuid();

const _maxRecentObservationCount = 20;

/// Appends the Soul document's personality sections (voice directive, and any
/// non-empty tone bounds, coaching style, and anti-sycophancy policy) to the
/// prompt [buf] as Markdown headings.
void appendSoulPersonality(
  StringBuffer buf,
  SoulDocumentVersionEntity soul,
) {
  buf
    ..writeln()
    ..writeln()
    ..writeln('## Personality')
    ..writeln()
    ..write(soul.voiceDirective);
  if (soul.toneBounds.trim().isNotEmpty) {
    buf
      ..writeln()
      ..writeln()
      ..writeln('## Tone Bounds')
      ..writeln()
      ..write(soul.toneBounds.trim());
  }
  if (soul.coachingStyle.trim().isNotEmpty) {
    buf
      ..writeln()
      ..writeln()
      ..writeln('## Coaching Style')
      ..writeln()
      ..write(soul.coachingStyle.trim());
  }
  if (soul.antiSycophancyPolicy.trim().isNotEmpty) {
    buf
      ..writeln()
      ..writeln()
      ..writeln('## Anti-Sycophancy Policy')
      ..writeln()
      ..write(soul.antiSycophancyPolicy.trim());
  }
}

/// The most recent observations to replay into a wake, sorted oldest-first by
/// `createdAt` (id-tiebroken for stability) and capped to the last 20 so the
/// prompt stays bounded.
List<RecalledObservation> recentObservations(
  List<RecalledObservation> observations,
) {
  final sorted = observations.toList()
    ..sort((a, b) {
      final byCreatedAt = a.at.compareTo(b.at);
      if (byCreatedAt != 0) return byCreatedAt;
      return a.id.compareTo(b.id);
    });
  if (sorted.length <= _maxRecentObservationCount) {
    return sorted;
  }
  return sorted.sublist(sorted.length - _maxRecentObservationCount);
}

/// The agent's scheduled wake time if it is still in the future relative to
/// [now]; `null` when there is none or it has already elapsed (so a past
/// self-scheduled wake isn't re-surfaced as pending).
DateTime? remainingScheduledWakeAt(
  AgentStateEntity state,
  DateTime now,
) {
  final scheduledWakeAt = state.scheduledWakeAt;
  if (scheduledWakeAt == null || scheduledWakeAt.isAfter(now)) {
    return scheduledWakeAt;
  }
  return null;
}

/// Parses the calendar date out of a `dayplan-<iso-date>` day id, or `null`
/// when [dayId] is not in that form.
DateTime? dateFromDayId(String dayId) {
  const prefix = 'dayplan-';
  if (!dayId.startsWith(prefix)) return null;
  return DateTime.tryParse(dayId.substring(prefix.length));
}

/// How many calendar days a Daily OS day workspace stays plannable past its own
/// date. One: the day itself, plus the morning-after handover — after that the
/// day is finished and there is nothing for a background wake to do on a timer.
///
/// The single source of truth for the retirement cutoff (`retirePastDayAgents`),
/// the stale-record reaper (`expireStalePlannerWakeRecords`), the pre-inference
/// wake gate, and the `set_next_wake` currency guard. All four must agree, or a
/// wake the reaper leaves alive could fire an inference the gate then wastes.
const dayAgentHandoverDays = 1;

/// The oldest local calendar date a Daily OS planner wake may still act on:
/// today minus [dayAgentHandoverDays]. A `dayplan-…` workspace strictly before
/// this is finished; its background wakes must neither run an inference nor be
/// re-armed.
DateTime plannerWakeCurrencyCutoff(DateTime now) {
  final today = localDay(now);
  return DateTime(today.year, today.month, today.day - dayAgentHandoverDays);
}

/// Whether [dayId] is a `dayplan-…` workspace already older than the planner's
/// currency cutoff at [now] — a finished day whose scheduled planner wakes are
/// pure token waste.
///
/// A non-day id (the coordinator digest lane, a malformed key) is never stale
/// here: staleness is a claim about a resolved calendar day, and callers gate
/// those cases separately. Drafting/refine/digest/capture wakes are likewise
/// excluded at their call sites — this is the calendar test alone.
bool isStalePlannerDay(String dayId, DateTime now) {
  final date = dateFromDayId(dayId);
  if (date == null) return false;
  return date.isBefore(plannerWakeCurrencyCutoff(now));
}

/// Updates the per-day self-scheduled-wake counter map: sets [wakeCountKey] to
/// [nextCount] and garbage-collects only stale prior-date wake counters. Every
/// counter sharing today's date suffix is preserved so interleaved multi-day
/// planning never resets another day's wake cap.
Map<String, int> nextToolCounterByKey(
  Map<String, int> current,
  String wakeCountKey,
  int nextCount,
) {
  const prefix = 'day_agent_set_next_wake:';
  // Keys are `day_agent_set_next_wake:<dayId>:<date>`. Garbage-collect only
  // stale prior-date counters, keeping every day's counter for the current
  // date so interleaved multi-day planning does not reset another day's cap.
  final todaySuffix = wakeCountKey.substring(wakeCountKey.lastIndexOf(':'));
  return {
    for (final entry in current.entries)
      if (!entry.key.startsWith(prefix) || entry.key.endsWith(todaySuffix))
        entry.key: entry.value,
    wakeCountKey: nextCount,
  };
}

/// Builds the counter key `day_agent_set_next_wake:<dayId>:<today>` that scopes
/// the self-scheduled-wake cap to one planned day on one calendar date.
String scheduledWakeCountKey(DateTime now, String dayId) {
  return 'day_agent_set_next_wake:$dayId:'
      '${now.toIso8601String().substring(0, 10)}';
}

/// The next coordinator digest instant strictly after [now]: today at
/// [AgentSchedules.dayAgentDigestHour] local when that is still ahead,
/// otherwise the same hour tomorrow (ADR 0032 phase 3).
DateTime nextDigestTime(DateTime now) {
  final todayAt = DateTime(
    now.year,
    now.month,
    now.day,
    AgentSchedules.dayAgentDigestHour,
  );
  return todayAt.isAfter(now)
      ? todayAt
      : DateTime(
          now.year,
          now.month,
          now.day + 1,
          AgentSchedules.dayAgentDigestHour,
        );
}

/// The next coordinator digest instant strictly after [now] that also falls on
/// a calendar day strictly after [anchoredDay].
///
/// [nextDigestTime] alone is not enough once a stale digest re-anchors
/// ([reanchorDigestTriggerTokens]): a wake that was days overdue and fires at,
/// say, 03:00 anchors to today, and the plain next slot would be *today* at the
/// digest hour — a second digest for the day just digested. Bounding the next
/// slot by the anchored day keeps the invariant of at most one digest per day.
DateTime nextDigestTimeAfterDay(DateTime now, DateTime anchoredDay) {
  final anchorSlot = DateTime(
    anchoredDay.year,
    anchoredDay.month,
    anchoredDay.day,
    AgentSchedules.dayAgentDigestHour,
  );
  var next = nextDigestTime(now);
  while (!next.isAfter(anchorSlot)) {
    next = DateTime(
      next.year,
      next.month,
      next.day + 1,
      AgentSchedules.dayAgentDigestHour,
    );
  }
  return next;
}

/// Re-anchors a coordinator digest wake to the day it actually runs on.
///
/// A digest `ScheduledWakeEntity` carries `digest:<dayId>` for the day it was
/// *scheduled* for. When the device is asleep, offline, or the app is not
/// running through the slot, the record stays pending and fires later — with a
/// day token that may already be in the past, making the digest reason about
/// and issue directives for a day that is over.
///
/// The rule: **a digest anchors to the calendar day on which it runs.** A stale
/// token is rewritten to today's day id; a current or future token is left
/// alone (an early fire is not evidence of staleness). Missed digest windows
/// collapse into this single run rather than replaying one digest per skipped
/// day. The catch-up reads status events from its watermark rather than from
/// its day token, so it still sees everything back to the last digest that
/// COMPLETED — with no completed digest at all the watermark falls back to
/// roughly 60 hours, and older escalations are not rendered before it advances
/// past them. That bound belongs to the watermark fallback, not to
/// re-anchoring.
///
/// Non-digest token sets are returned unchanged.
Set<String> reanchorDigestTriggerTokens(
  Set<String> triggerTokens,
  DateTime now,
) {
  final todayId = dayAgentIdForDate(now);
  final stale = <String>[];
  for (final token in triggerTokens) {
    if (!token.startsWith(dayAgentDigestPrefix)) continue;
    final dayId = token.substring(dayAgentDigestPrefix.length).trim();
    if (dayId.isEmpty || dayId == todayId) continue;
    final date = dateFromDayId(dayId);
    if (date == null || !date.isBefore(localDay(now))) continue;
    stale.add(token);
  }
  if (stale.isEmpty) return triggerTokens;
  return {
    for (final token in triggerTokens)
      if (!stale.contains(token)) token,
    dayAgentDigestToken(todayId),
  };
}

/// Severity-ranked selection of status events for one digest (ADR 0032):
/// attention-weighted aggregation instead of arrival-order truncation.
///
/// When more events exist than the digest renders, relevance decides what
/// survives — `attentionNeeded` outranks `dayClosed` outranks `onTrack`, a
/// broken directive outranks capacity pressure outranks divergence or
/// blockage, and newer beats older within a tier (id as the final total-order
/// tiebreak). The survivors are returned in chronological order so the
/// rendered narrative still reads oldest-first; the returned `truncated`
/// flag is true only when something was actually dropped.
({List<DayStatusEventEntity> selected, bool truncated})
selectDigestStatusEvents(
  List<DayStatusEventEntity> candidates, {
  required int limit,
}) {
  List<DayStatusEventEntity> chronological(List<DayStatusEventEntity> list) =>
      [...list]..sort((a, b) => a.raisedAt.compareTo(b.raisedAt));
  if (candidates.length <= limit) {
    return (selected: chronological(candidates), truncated: false);
  }

  int statusWeight(DayStatusEventEntity event) => switch (event.status) {
    DayStatusKind.attentionNeeded => 2,
    DayStatusKind.dayClosed => 1,
    DayStatusKind.onTrack => 0,
  };
  int reasonWeight(DayStatusEventEntity event) {
    var weight = 0;
    for (final reason in event.reasons) {
      final w = switch (reason) {
        DayStatusReason.directiveUnsatisfiable => 4,
        DayStatusReason.overCommitted => 3,
        DayStatusReason.processingBlocked => 2,
        DayStatusReason.userDivergence => 1,
      };
      if (w > weight) weight = w;
    }
    return weight;
  }

  final ranked = [...candidates]
    ..sort((a, b) {
      final byStatus = statusWeight(b).compareTo(statusWeight(a));
      if (byStatus != 0) return byStatus;
      final byReason = reasonWeight(b).compareTo(reasonWeight(a));
      if (byReason != 0) return byReason;
      final byRecency = b.raisedAt.compareTo(a.raisedAt);
      if (byRecency != 0) return byRecency;
      return a.id.compareTo(b.id);
    });
  return (
    selected: chronological(ranked.take(limit).toList()),
    truncated: true,
  );
}
