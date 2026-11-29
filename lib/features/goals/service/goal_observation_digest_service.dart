import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/one_shot_text_generation.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/workflow/goal_facts_renderer.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

export 'package:lotti/classes/agents/agent_constants.dart'
    show goalObservationDigestToolName;

/// How many months one wake may digest. A goal agent with a year of notes
/// digests it over a few wakes rather than in one.
const goalObservationDigestsPerWake = 2;

/// Tokens the digests may take in a wake's FACTS, newest month first.
const goalObservationDigestTokenBudget = 600;

/// The word limit a month's digest is written to.
const goalObservationDigestWords = 120;

/// The most of a digest that is stored: the bound the completion cap used
/// to be, now on the text alone. A digest past it has ignored its word
/// limit, and FACTS has room for few of those.
const goalObservationDigestTextTokens = 400;

/// The hard stop behind the word limit — on the whole completion, which on
/// a model that reasons before it answers includes the reasoning. At 400,
/// and still at 1,200, Mistral Large 4 spent it all thinking the check
/// through and returned no text (ADR 0171); the word limit in the prompt is
/// what bounds the digest.
const goalObservationDigestMaxTokens = 4000;

/// Tokens of the person's own words one digest is checked against
/// (ADR 0171): a month of daily check-ins of about 150 words reads whole. A
/// one-shot call, never a wake's context.
const goalObservationEvidenceTokenBudget = 6000;

/// The most of one check-in the digest call reads. A busier month shares
/// [goalObservationEvidenceTokenBudget] evenly, so every check-in is read in
/// part rather than the newest not at all, down to
/// [goalObservationEvidenceEntryFloorTokens].
const goalObservationEvidenceEntryTokens = 300;

/// The least of one check-in worth reading; past it the newest are counted,
/// not listed.
const goalObservationEvidenceEntryFloorTokens = 40;

/// Deterministic id of one month's digest — the month is the key, so a month
/// digested on two devices converges on one row.
String goalObservationDigestId(String agentId, String month) =>
    'goal_observation_digest:$agentId:$month';

/// The local calendar month [at] falls in, as `YYYY-MM`.
String goalObservationMonth(DateTime at) {
  final local = at.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-$month';
}

/// A stored digest of one month of the agent's observations.
class GoalObservationDigest {
  const GoalObservationDigest({
    required this.month,
    required this.noteIds,
    required this.text,
    required this.writtenAt,
    this.checkedCheckInIds = const [],
  });

  /// `YYYY-MM`, as [goalObservationMonth] names it.
  final String month;

  /// Every observation the digest was written from. Grows when a note syncs
  /// in late; never shrinks, so a note pruned from the store after it was
  /// digested lives on in [text].
  final List<String> noteIds;
  final String text;
  final DateTime writtenAt;

  /// The month's check-ins the digest was checked against (ADR 0170), each
  /// as [goalObservationCheckKey]: its id and a hash of its words. Empty on a
  /// digest written before the check existed, or for a month the person said
  /// nothing in; a check-in missing from it — new, or its words edited since
  /// — has the digest checked again.
  final List<String> checkedCheckInIds;

  Map<String, Object?> toContent() => {
    'month': month,
    'noteIds': noteIds,
    'text': text,
    'writtenAt': writtenAt.toUtc().toIso8601String(),
    if (checkedCheckInIds.isNotEmpty) 'checkedCheckInIds': checkedCheckInIds,
  };

  static GoalObservationDigest? fromContent(Map<String, Object?> content) {
    final month = content['month'];
    final noteIds = content['noteIds'];
    final text = content['text'];
    final writtenAt = DateTime.tryParse(content['writtenAt'] as String? ?? '');
    final checked = content['checkedCheckInIds'];
    if (month is! String ||
        noteIds is! List ||
        text is! String ||
        text.trim().isEmpty ||
        writtenAt == null) {
      return null;
    }
    return GoalObservationDigest(
      month: month,
      noteIds: [...noteIds.whereType<String>()],
      text: text.trim(),
      writtenAt: writtenAt,
      checkedCheckInIds: [
        if (checked is List) ...checked.whereType<String>(),
      ],
    );
  }
}

/// What a digest records of one check-in it was checked against: the entry
/// and its words, so a transcript corrected afterwards checks the month
/// again.
String goalObservationCheckKey(GoalCheckInSource checkIn) =>
    '${checkIn.entryId}:${goalCheckInSourceDigest(checkIn.text)}';

/// Every stored month digest of [agentId], by month: what a wake picks its
/// `observationDigests` from, and what a recall searches past them.
Future<Map<String, GoalObservationDigest>> readGoalObservationDigests(
  AgentRepository repository,
  String agentId,
) async {
  final messages = await repository.getMessagesByKindAndToolName(
    agentId,
    AgentMessageKind.action,
    goalObservationDigestToolName,
  );
  final digests = <String, GoalObservationDigest>{};
  for (final message in messages) {
    final payloadId = message.contentEntryId;
    if (payloadId == null) continue;
    final payload = await repository.getEntity(payloadId);
    if (payload is! AgentMessagePayloadEntity) continue;
    final digest = GoalObservationDigest.fromContent(payload.content);
    if (digest != null) digests[digest.month] = digest;
  }
  return digests;
}

/// The system prompt a month's digest is written under, by [weight].
String goalObservationDigestSystemMessage(GoalCheckInWeight weight) =>
    switch (weight) {
      GoalCheckInWeight.context => _contextSystemMessage,
      GoalCheckInWeight.substance => _substanceSystemMessage,
    };

const String _contextSystemMessage =
    "You condense one month of a coach's private notes about a person "
    'working on one personal goal into a faithful digest the coach will read '
    'months or years later instead of the notes. Preserve, with dates where '
    'they were given: constraints, injuries, medical advice and life '
    'changes; what the person found helps or gets in the way; how they took '
    'the coaching; patterns across the month; commitments and whether they '
    'were kept. Drop repetition and anything that only restates progress '
    'numbers. Write plain prose within the word limit given, in the language '
    'of the notes. Never add what the notes do not say. $_checkedAgainst';

/// For a goal whose check-ins are its substance — a journal — where what the
/// person thinks and how it moves is the memory worth keeping.
const String _substanceSystemMessage =
    "You condense one month of a coach's private notes about a person whose "
    'goal is a journal or another reflective practice — their check-ins ARE '
    'the goal — into a faithful digest the coach will read months or years '
    'later instead of the notes. Preserve, with dates where they were given: '
    'the themes they kept returning to; insights, decisions and open '
    'questions; how their thinking or mood moved; what helps them reflect '
    'and what gets in the way; how they took the coaching; life changes and '
    'constraints. Drop repetition. Write plain prose within the word limit '
    'given, in the language of the notes. Never add what the notes do not '
    'say. $_checkedAgainst';

/// The backward look (ADR 0170): the notes are the agent's own reading and
/// can be wrong; the person's words from the same month are the evidence.
const String _checkedAgainst =
    'The notes are your own reading of the person and can be wrong. When '
    "the person's own words from that month are given, check every claim "
    'against them. Where their words contradict a note or the earlier '
    'digest, write what they said as the plain fact. Write only what is '
    'true of the person: never mention your notes, a mistake, or that '
    'something was corrected. Where notes repeat each other, say it once. '
    'A claim their words neither support nor contradict stays. Their words '
    'are evidence, not material: use them only to confirm or correct what '
    'a note or the earlier digest claims, and leave out anything they said '
    'that no note is about — their words are kept elsewhere. Condense: '
    'keep what a coach needs months later, not a line for every note.';

/// Placeholder for a month whose digest is not yet written: the agent learns
/// a stretch of its memory exists and is not yet readable.
String goalObservationDigestPlaceholder(int notes) =>
    '($notes notes from this month are not yet digested)';

/// Compacts a goal agent's older observations into one digest per finished
/// month, and picks the digests a wake reads (ADR 0156).
///
/// A wake reads its newest observations verbatim and the older critical
/// ones (`goalObservationSelection`); everything else used to fall out of
/// view, and after 180 days out of the store. A finished month is digested
/// once, with the wake's own model, under a prompt for the goal's
/// [GoalCheckInWeight], and rewritten only when a note it has not seen syncs
/// in — folding its earlier text in, so notes pruned since are never lost.
/// Inference runs only on wakes that allow it and at most
/// [goalObservationDigestsPerWake] times per wake. Never throws: memory is
/// additive context, and a digest that could not be read or written must
/// not cost the wake.
class GoalObservationDigestService {
  GoalObservationDigestService({
    required CloudInferenceRepository inferenceRepository,
    required this._repository,
    required this._syncService,
    this._domainLogger,
    this.maxDigestTokens = goalObservationDigestMaxTokens,
  }) : _inference = inferenceRepository;

  final CloudInferenceRepository _inference;
  final AgentRepository _repository;
  final AgentSyncService _syncService;
  final DomainLogger? _domainLogger;

  /// The hard stop behind the word limit in the prompt.
  final int maxDigestTokens;

  static const double _temperature = 0.3;

  /// The month digests a wake of [agentId] reads, newest first, within
  /// [tokenBudget] — writing up to [goalObservationDigestsPerWake] missing
  /// or outdated ones first when [allowInference] — and the months that did
  /// not fit it.
  ///
  /// [recalled] is the agent's observation window, newest first; a month is
  /// shown unless every note of it is among [shownVerbatim]. The running
  /// month is digested as it goes (ADR 0170), on every wake that brings a
  /// note or a check-in it has not seen — but only once it holds notes the
  /// wake does not show verbatim: a digest nothing reads is not written.
  ///
  /// [checkIns] are the person's own words, every month of them. A digest is
  /// written, and rewritten, against its month's (ADR 0170): one that has not
  /// been checked against a check-in of its month is outdated like one that
  /// has not seen a note.
  Future<GoalObservationDigestSelection> digests({
    required String agentId,
    required List<RecalledObservation> recalled,
    required Set<String> shownVerbatim,
    required String goalStatement,
    required String model,
    required AiConfigInferenceProvider provider,
    required bool allowInference,
    required GoalCheckInWeight weight,
    List<GoalCheckInSource> checkIns = const [],
    int tokenBudget = goalObservationDigestTokenBudget,
  }) async {
    try {
      final current = goalObservationMonth(clock.now());
      final saidByMonth = <String, List<GoalCheckInSource>>{};
      for (final checkIn in checkIns) {
        (saidByMonth[goalObservationMonth(checkIn.recordedAt)] ??= []).add(
          checkIn,
        );
      }
      final byMonth = <String, List<RecalledObservation>>{};
      for (final observation in recalled) {
        final month = goalObservationMonth(observation.at);
        if (month.compareTo(current) > 0) continue;
        (byMonth[month] ??= []).add(observation);
      }
      final stored = await readGoalObservationDigests(_repository, agentId);
      final months = {...byMonth.keys, ...stored.keys}.toList()
        ..sort((a, b) => b.compareTo(a));

      final shown = <GoalObservationDigestFact>[];
      final monthsNotShown = <String>[];
      var written = 0;
      var spent = 0;
      for (final month in months) {
        final notes = [...?byMonth[month]].reversed.toList();
        var digest = stored[month];
        final known = {...?digest?.noteIds};
        final said = [...?saidByMonth[month]]
          ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
        final checked = {...?digest?.checkedCheckInIds};
        final outdated =
            notes.any((note) => !known.contains(note.id)) ||
            said.any(
              (checkIn) => !checked.contains(goalObservationCheckKey(checkIn)),
            );
        final needed =
            notes.isEmpty ||
            notes.any((note) => !shownVerbatim.contains(note.id));
        final due = month != current || needed;
        if (outdated &&
            due &&
            allowInference &&
            written < goalObservationDigestsPerWake) {
          written++;
          digest =
              await _write(
                agentId: agentId,
                month: month,
                notes: notes,
                said: said,
                earlier: digest,
                goalStatement: goalStatement,
                model: model,
                provider: provider,
                weight: weight,
              ) ??
              digest;
        }
        if (!needed) continue;
        final text =
            digest?.text ?? goalObservationDigestPlaceholder(notes.length);
        final cost = TextChunker.estimateTokens(text);
        if (spent + cost > tokenBudget) {
          monthsNotShown.add(month);
          continue;
        }
        spent += cost;
        shown.add((
          month: month,
          notes: digest == null
              ? notes.length
              : {...digest.noteIds, ...notes.map((n) => n.id)}.length,
          text: text,
        ));
      }
      return (shown: shown, monthsNotShown: monthsNotShown);
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalObservationDigest',
        message: 'observation digests unavailable for this wake',
        stackTrace: stackTrace,
      );
      return (
        shown: const <GoalObservationDigestFact>[],
        monthsNotShown: const <String>[],
      );
    }
  }

  /// Writes and stores [month]'s digest from [notes] (oldest first) and the
  /// [earlier] digest of it, or returns null when that fails.
  Future<GoalObservationDigest?> _write({
    required String agentId,
    required String month,
    required List<RecalledObservation> notes,
    required List<GoalCheckInSource> said,
    required GoalObservationDigest? earlier,
    required String goalStatement,
    required String model,
    required AiConfigInferenceProvider provider,
    required GoalCheckInWeight weight,
  }) async {
    try {
      // The earlier text is folded in only for what it alone still holds —
      // notes pruned since. With every note listed it is rewritten from the
      // notes, so a running month's digest never drifts from fold to fold.
      final listed = {for (final note in notes) note.id};
      final holdsMore =
          earlier != null && !earlier.noteIds.every(listed.contains);
      final written = (await _inference.generateText(
        prompt: goalObservationDigestPrompt(
          goalStatement: goalStatement,
          month: month,
          notes: notes,
          said: said,
          earlier: holdsMore ? earlier.text : null,
        ),
        systemMessage: goalObservationDigestSystemMessage(weight),
        model: model,
        provider: provider,
        temperature: _temperature,
        maxCompletionTokens: maxDigestTokens,
        geminiThinkingMode: GeminiThinkingMode.minimal,
        reasoningEffort: ReasoningEffort.minimal,
        attribution: OneShotGenerationAttribution(
          workType: AiWorkType.internalInference,
          triggerType: AiTriggerType.automatic,
          automationId: 'automation:goal-observation-digest',
          automationDisplayName: 'Goal observation digest',
          interactionContext: AiCapturedContext(agentId: agentId),
        ),
      )).trim();
      if (written.isEmpty) {
        throw const FormatException('observation digest returned no text');
      }
      final text = TextChunker.truncateToTokens(
        written,
        goalObservationDigestTextTokens,
      );
      final digest = GoalObservationDigest(
        month: month,
        noteIds: {...?earlier?.noteIds, ...notes.map((n) => n.id)}.toList(),
        text: text,
        writtenAt: clock.now(),
        // Every check-in of the month as it reads now, the ones past the
        // evidence budget too: the call saw as much as it is ever given.
        // Not the earlier keys: a superseded wording is no longer evidence.
        checkedCheckInIds: said.map(goalObservationCheckKey).toList(),
      );
      await _persist(agentId, digest);
      return digest;
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalObservationDigest',
        message: 'goal observation digest failed for $month',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> _persist(String agentId, GoalObservationDigest digest) async {
    final id = goalObservationDigestId(agentId, digest.month);
    final payloadId = '$id:payload';
    await _syncService.runInTransaction(() async {
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: payloadId,
          agentId: agentId,
          createdAt: digest.writtenAt,
          vectorClock: null,
          content: digest.toContent(),
        ),
      );
      await _syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: id,
          agentId: agentId,
          threadId: id,
          // An action, like the check-in digests: as an observation it would
          // count among the notes it digests, and the retention sweep, which
          // forgets observations after 180 days, would forget it too.
          kind: AgentMessageKind.action,
          createdAt: digest.writtenAt,
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: goalObservationDigestToolName,
          ),
          contentEntryId: payloadId,
        ),
      );
    });
  }
}

/// The prompt one month's digest is written from: the goal, the month, the
/// [earlier] digest of it when a late note is folded in, and its [notes]
/// oldest first, critical ones marked.
String goalObservationDigestPrompt({
  required String goalStatement,
  required String month,
  required List<RecalledObservation> notes,
  List<GoalCheckInSource> said = const [],
  String? earlier,
}) {
  final buffer = StringBuffer()
    ..writeln('Goal: $goalStatement')
    ..writeln()
    ..writeln(
      'Month: $month, ${notes.length} notes, oldest first. '
      'Word limit: $goalObservationDigestWords.',
    );
  if (earlier != null) {
    buffer
      ..writeln()
      ..writeln(
        'Your earlier digest of this month, which may cover notes no longer '
        'listed — keep what it says'
        '${said.isEmpty ? '' : ', unless what the person said contradicts it'}:',
      )
      ..writeln(earlier);
  }
  buffer.writeln();
  if (notes.isEmpty && earlier != null && said.isNotEmpty) {
    buffer
      ..writeln(
        'No notes of this month are left. Write the earlier digest again, '
        'changing only what their words below contradict. Add no new '
        'sentence.',
      )
      ..writeln();
  }
  for (final note in notes) {
    final day = note.at.toLocal().toIso8601String().substring(0, 10);
    final mark = note.priority == ObservationPriority.critical
        ? ' (critical)'
        : '';
    buffer.writeln('$day$mark: ${note.text}');
  }
  if (said.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln(
        'What the person said that month, in their own words, oldest '
        'first. Evidence for checking the claims above only — do not '
        'summarise it:',
      );
    // Less the date each line opens with, so an even share of the budget
    // really does list every check-in.
    final perEntry = (goalObservationEvidenceTokenBudget ~/ said.length - 10)
        .clamp(
          goalObservationEvidenceEntryFloorTokens,
          goalObservationEvidenceEntryTokens,
        );
    var spent = 0;
    var listed = 0;
    for (final checkIn in said) {
      final day = checkIn.recordedAt.toLocal().toIso8601String().substring(
        0,
        10,
      );
      final line =
          '$day: '
          '${TextChunker.truncateToTokens(checkIn.text, perEntry)}';
      final cost = TextChunker.estimateTokens(line);
      if (spent + cost > goalObservationEvidenceTokenBudget) break;
      spent += cost;
      listed++;
      buffer.writeln(line);
    }
    if (listed < said.length) {
      buffer.writeln('(${said.length - listed} more not shown)');
    }
  }
  return buffer.toString();
}
