import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/spoken_passage.dart';
import 'package:openai_dart/openai_dart.dart';

/// Tool name marking a stored check-in summary in the agent log.
const goalCheckInSummaryToolName = 'goal_compact_check_in';
const goalCheckInCompactionFailureToolName = 'goal_compact_check_in_failure';
const goalCheckInCompactionMaxAttempts = 3;
const goalCheckInCompactionRetryBaseDelay = Duration(hours: 6);

/// Fingerprint of the words a summary was distilled from, and of how.
///
/// Cheap and stable: it only has to change when the text does, so a
/// re-transcription or an edit is recognised as new words rather than as the
/// same check-in already handled. The [weight] is part of it because it
/// decides what the summary keeps: a goal that becomes measured by its
/// check-ins re-reads them for substance once. [GoalCheckInWeight.context]
/// hashes the bare text, so the summaries of every other goal keep the
/// fingerprint they were stored with.
String goalCheckInSourceDigest(
  String text, {
  GoalCheckInWeight weight = GoalCheckInWeight.context,
}) => sha256
    .convert(
      utf8.encode(switch (weight) {
        GoalCheckInWeight.context => text.trim(),
        GoalCheckInWeight.substance => '${weight.name}\n${text.trim()}',
      }),
    )
    .toString();

/// Deterministic id for the summary of one check-in.
///
/// Keyed by `(agentId, entryId)` so compacting the same recording twice — a
/// retry, or two devices reacting to the same synced entry — converges on one
/// row instead of appending a second summary of the same words.
String goalCheckInSummaryId(String agentId, String entryId) =>
    'goal_checkin_summary:$agentId:$entryId';

String goalCheckInCompactionFailureId(String agentId, String entryId) =>
    'goal_checkin_failure:$agentId:$entryId';

class GoalCheckInCompactionFailure {
  const new({
    required this.sourceEntryId,
    required this.sourceDigest,
    required this.attempts,
    required this.retryAfter,
  });

  final String sourceEntryId;
  final String sourceDigest;
  final int attempts;
  final DateTime retryAfter;

  bool blocks(String digest, DateTime now) =>
      sourceDigest == digest &&
      (attempts >= goalCheckInCompactionMaxAttempts ||
          now.isBefore(retryAfter));

  Map<String, Object> toContent() => {
    'sourceEntryId': sourceEntryId,
    'sourceDigest': sourceDigest,
    'attempts': attempts,
    'retryAfter': retryAfter.toUtc().toIso8601String(),
  };

  static GoalCheckInCompactionFailure? fromContent(
    Map<String, Object?> content,
  ) {
    final sourceEntryId = content['sourceEntryId'];
    final sourceDigest = content['sourceDigest'];
    final attempts = content['attempts'];
    final retryAfterValue = content['retryAfter'];
    final retryAfter = retryAfterValue is String
        ? DateTime.tryParse(retryAfterValue)
        : null;
    if (sourceEntryId is! String ||
        sourceDigest is! String ||
        attempts is! int ||
        attempts < 1 ||
        retryAfter == null) {
      return null;
    }
    return GoalCheckInCompactionFailure(
      sourceEntryId: sourceEntryId,
      sourceDigest: sourceDigest,
      attempts: attempts,
      retryAfter: retryAfter,
    );
  }
}

/// Distills one check-in into the bounded, structured form the agent reads.
///
/// Raw transcripts never enter agent context. A daily check-in is ~150 words;
/// dumping them into every wake would cost roughly 100k tokens a year against
/// a goal wake budgeted at 8k input tokens (ADR 0057). The user's own words
/// stay in the journal, in full, and remain the thing they can play back.
///
/// The distillation is faithful, not interpretive: it records what was said
/// and what was promised. Forming an opinion about it is the coach's job at
/// wake time, with the deterministic FACTS in front of it.
class GoalCheckInCompactor {
  new({
    required CloudInferenceRepository inferenceRepository,
    required this._repository,
    required this._syncService,
    this.maxSummaryTokens = 600,
    this._keepBestMoment,
    this._domainLogger,
  }) : _inference = inferenceRepository,
       assert(maxSummaryTokens > 0, 'maxSummaryTokens must be positive');

  final CloudInferenceRepository _inference;
  final AgentRepository _repository;
  final AgentSyncService _syncService;
  final DomainLogger? _domainLogger;

  /// Stores the passage of a check-in most worth hearing again; answers
  /// whether it did.
  final Future<bool> Function(String entryId, String quote)? _keepBestMoment;

  /// Roughly the handover's ~500-token cap, and room for the best moment,
  /// which the agent never reads. Generous enough to keep the
  /// commitment slot intact, tight enough that a decade of check-ins stays
  /// inside a cold-prefill wake budget.
  final int maxSummaryTokens;

  static const double _temperature = 0.3;

  /// English, as the rest of the instruction is: the model reads it, the
  /// user never does.
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const String _keys =
      'Return ONLY a JSON object with the keys "whatHappened", "committedTo", '
      '"blockers", "mood", "asks", "aboutDays" and "bestMoment". ';

  static const String _slots =
      'committedTo is what the person said they WILL do, in their own terms, '
      'or null if they committed to nothing. blockers is what they said is in '
      'the way, or null. mood is a short energy/mood signal, or null. asks is '
      'anything they asked of you, or null. aboutDays lists, as YYYY-MM-DD, '
      'each calendar day the person says the check-in is about when they '
      'name one that is not only the day it was recorded ("yesterday", "on '
      'Saturday", a date), worked out from the Recorded line and with the '
      'recording day itself listed when they speak of it too; [] when they '
      'name no day, or you cannot tell which day they mean. bestMoment is '
      '$bestMomentPrompt. ';

  static const String _contextSystemMessage =
      'You compact one spoken check-in about a personal goal into a short, '
      'faithful record. $_keys'
      'whatHappened is required, one or two sentences. $_slots'
      'Keep only what matters to THIS goal and drop the rest. Write in the '
      'language the person spoke. Never infer, never advise, never judge — '
      'record.';

  /// For a goal whose check-ins are its substance. "Keep only what matters
  /// to THIS goal" against a goal like "journal ten minutes a day" keeps
  /// that a journal entry happened and drops everything in it — which left
  /// the coach of a journal nothing to say but whether the user wrote.
  static const String _substanceSystemMessage =
      'You compact one check-in on a goal whose check-ins ARE its substance — '
      'a journal, a reflective practice — into a faithful record the '
      "person's coach reads instead of the original. $_keys"
      'whatHappened is required: up to five sentences carrying what they '
      'actually wrote or talked about — the themes, insights, decisions, '
      'feelings and open questions — in their own terms where you can. '
      '$_slots'
      'Drop only filler and repetition. Write in the language the person '
      'used. Never infer, never advise, never judge — record.';

  /// Compacts [transcript] for [agentId] and persists the result.
  ///
  /// Returns the stored summary, or null when nothing could be produced.
  /// Never throws: a check-in that failed to compact is still a check-in the
  /// user can play back, and the failure must not take the recording, the UI
  /// or the wake down with it.
  Future<GoalCheckInSummary?> compact({
    required String agentId,
    required String entryId,
    required DateTime recordedAt,
    required String transcript,
    required String goalStatement,
    required String model,
    required AiConfigInferenceProvider provider,
    GoalCheckInWeight weight = GoalCheckInWeight.context,
  }) async {
    final text = transcript.trim();
    if (text.isEmpty) return null;
    final sourceDigest = goalCheckInSourceDigest(text, weight: weight);
    try {
      final answer = await _distill(
        agentId: agentId,
        entryId: entryId,
        recordedAt: recordedAt,
        transcript: text,
        goalStatement: goalStatement,
        model: model,
        provider: provider,
        weight: weight,
      );
      if (answer == null) {
        throw const FormatException('check-in compaction returned no record');
      }
      final (summary: decoded, :bestMoment) = answer;

      final summary = GoalCheckInSummary(
        id: goalCheckInSummaryId(agentId, entryId),
        sourceEntryId: entryId,
        recordedAt: recordedAt,
        whatHappened: decoded.whatHappened,
        committedTo: decoded.committedTo,
        blockers: decoded.blockers,
        mood: decoded.mood,
        asks: decoded.asks,
        sourceDigest: sourceDigest,
        // The days the words name. One after the day they were said on was
        // worked out wrong ("Saturday" as next week), and then none of them
        // can be trusted: dropping that one alone would turn words about
        // two days into words about one, which is filed. No days, and the
        // coach asks. A day further back than a check-in is filed under
        // stays, for the same reason.
        aboutDays:
            decoded.aboutDays.any(
              (day) => day.isAfter(goalCheckInDayChoices(recordedAt).first),
            )
            ? const []
            : decoded.aboutDays,
      );
      await _persist(agentId: agentId, summary: summary);
      if (bestMoment != null) await _keepBestMoment?.call(entryId, bestMoment);
      return summary;
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalCheckInCompaction',
        message: 'goal check-in compaction failed for $entryId',
        stackTrace: stackTrace,
      );
      try {
        final failure = await _persistFailure(
          agentId: agentId,
          entryId: entryId,
          sourceDigest: sourceDigest,
        );
        if (failure.attempts == goalCheckInCompactionMaxAttempts) {
          _domainLogger?.error(
            LogDomain.agentWorkflow,
            error,
            subDomain: 'goalCheckInCompaction',
            message:
                'goal check-in compaction blocked after '
                '$goalCheckInCompactionMaxAttempts failures for $entryId',
            stackTrace: stackTrace,
          );
        }
      } catch (persistenceError, persistenceStackTrace) {
        _domainLogger?.error(
          LogDomain.agentWorkflow,
          persistenceError,
          subDomain: 'goalCheckInCompaction',
          message: 'failed to persist check-in compaction backoff for $entryId',
          stackTrace: persistenceStackTrace,
        );
      }
      return null;
    }
  }

  Future<GoalCheckInCompactionFailure> _persistFailure({
    required String agentId,
    required String entryId,
    required String sourceDigest,
  }) async {
    final id = goalCheckInCompactionFailureId(agentId, entryId);
    final existingMessage = await _repository.getEntity(id);
    GoalCheckInCompactionFailure? existing;
    final existingPayloadId = existingMessage is AgentMessageEntity
        ? existingMessage.contentEntryId
        : null;
    if (existingPayloadId != null) {
      final payload = await _repository.getEntity(existingPayloadId);
      if (payload is AgentMessagePayloadEntity) {
        existing = GoalCheckInCompactionFailure.fromContent(payload.content);
      }
    }
    final attempts = existing?.sourceDigest == sourceDigest
        ? existing!.attempts + 1
        : 1;
    final multiplier = 1 << (attempts - 1).clamp(0, 8);
    final failedAt = clock.now();
    final failure = GoalCheckInCompactionFailure(
      sourceEntryId: entryId,
      sourceDigest: sourceDigest,
      attempts: attempts,
      retryAfter: failedAt.add(
        goalCheckInCompactionRetryBaseDelay * multiplier,
      ),
    );
    final payloadId = '$id:payload';
    await _syncService.runInTransaction(() async {
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: payloadId,
          agentId: agentId,
          createdAt: failedAt,
          vectorClock: null,
          content: failure.toContent(),
        ),
      );
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: id,
          agentId: agentId,
          threadId: id,
          kind: AgentMessageKind.action,
          createdAt: failedAt,
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: goalCheckInCompactionFailureToolName,
          ),
          contentEntryId: payloadId,
        ),
      );
    });
    return failure;
  }

  Future<void> _persist({
    required String agentId,
    required GoalCheckInSummary summary,
  }) async {
    final payloadId = '${summary.id}:payload';
    await _syncService.runInTransaction(() async {
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: payloadId,
          agentId: agentId,
          createdAt: summary.recordedAt,
          vectorClock: null,
          content: summary.toContent(),
        ),
      );
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: summary.id,
          agentId: agentId,
          threadId: summary.id,
          // An ACTION, not an observation — the reflection precedent. The
          // observation lookback takes the newest N rows and only then drops
          // payloads without `text`, so filing summaries as observations let
          // a dozen check-ins push every real coaching observation out of
          // FACTS entirely.
          kind: AgentMessageKind.action,
          createdAt: summary.recordedAt,
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: goalCheckInSummaryToolName,
          ),
          contentEntryId: payloadId,
        ),
      );
    });
  }

  Future<({GoalCheckInSummary summary, String? bestMoment})?> _distill({
    required String agentId,
    required String entryId,
    required DateTime recordedAt,
    required String transcript,
    required String goalStatement,
    required String model,
    required AiConfigInferenceProvider provider,
    required GoalCheckInWeight weight,
  }) async {
    final recorded = recordedAt.toLocal();
    final prompt =
        'Goal: $goalStatement\n\n'
        // What "yesterday" is counted back from.
        'Recorded: ${goalDayKey(recorded)} '
        '(${_weekdays[recorded.weekday - 1]})\n\n'
        'Check-in, verbatim:\n$transcript';

    // Attributed like every other inference call, so compaction shows up in
    // the goal's lifetime cost pills rather than being invisible spend.
    final text = await _inference.generateText(
      prompt: prompt,
      systemMessage: switch (weight) {
        GoalCheckInWeight.context => _contextSystemMessage,
        GoalCheckInWeight.substance => _substanceSystemMessage,
      },
      model: model,
      provider: provider,
      temperature: _temperature,
      maxCompletionTokens: maxSummaryTokens,
      geminiThinkingMode: GeminiThinkingMode.minimal,
      reasoningEffort: ReasoningEffort.minimal,
      attribution: OneShotGenerationAttribution(
        workType: AiWorkType.internalInference,
        triggerType: AiTriggerType.automatic,
        automationId: 'automation:goal-check-in-compaction',
        automationDisplayName: 'Goal check-in compaction',
        // Without the agent id the row lands with a null agent and the
        // goal's lifetime cost pills — which total by agent — never show
        // what compaction actually spent.
        interactionContext: AiCapturedContext(
          agentId: agentId,
          entryId: entryId,
        ),
      ),
    );
    return _decode(text);
  }

  /// Parses the model's JSON, tolerating the fenced block some providers wrap
  /// it in. A response that cannot be read yields null rather than a summary
  /// built from guesses.
  ({GoalCheckInSummary summary, String? bestMoment})? _decode(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    try {
      final decoded =
          jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
      final happened = (decoded['whatHappened'] as String?)?.trim();
      if (happened == null || happened.isEmpty) return null;
      String? slot(String key) {
        final value = decoded[key];
        if (value is! String) return null;
        final trimmed = value.trim();
        return trimmed.isEmpty || trimmed.toLowerCase() == 'null'
            ? null
            : trimmed;
      }

      return (
        summary: GoalCheckInSummary(
          id: '',
          sourceEntryId: '',
          recordedAt: DateTime.fromMillisecondsSinceEpoch(0),
          whatHappened: happened,
          committedTo: slot('committedTo'),
          blockers: slot('blockers'),
          mood: slot('mood'),
          asks: slot('asks'),
          aboutDays: goalAboutDays(decoded['aboutDays']),
        ),
        bestMoment: slot('bestMoment'),
      );
    } on Object {
      return null;
    }
  }
}
