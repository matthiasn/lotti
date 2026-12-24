import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/workflow/agent_message_recording.dart';
import 'package:lotti/features/agents/workflow/agent_tool_arg_parsing.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_announced_actions.dart';
import 'package:lotti/features/goals/workflow/goal_habit_done_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_habit_tool.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';
import 'package:lotti/features/goals/workflow/goal_memory_search.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_question.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

part 'goal_agent_strategy_proposals.dart';

/// A banner brief accumulated from one `create_goal_ad` call.
typedef GoalAdRequest = ({NudgeBrief brief, String? reasonSummary});

/// A retire/rerun request accumulated during the conversation.
typedef GoalAdAction = ({String adId, String reason});

/// A request to hide one active banner until an exact future instant.
typedef GoalAdSnooze = ({
  String adId,
  DateTime until,
  int returnUtcOffsetMinutes,
  String reason,
});

/// A revision proposal accumulated from `propose_goal_revision_v2`.
typedef GoalRevisionProposal = ({
  Map<String, dynamic> changes,
  String rationale,
});

/// [ConversationStrategy] for the goal agent's Phase B wake.
///
/// Every tool of the contract is validated and ACCUMULATED here; nothing
/// is persisted mid-conversation. The workflow reads the accumulators
/// after the loop and writes all outputs in one transaction — so a wake
/// that dies halfway leaves no half-applied ad state behind.
///
/// A wake with zero tool calls is a legal outcome (policy row P2): the
/// continuation prompt never nags for a report, unlike the task/event
/// strategies.
class GoalAgentStrategy extends ConversationStrategy
    with ObservationRecordParsing, AgentMessageRecording {
  new({
    required this.syncService,
    required this.domainLogger,
    required this.agentId,
    required this.threadId,
    required this.runKey,
    required Set<String> knownAdIds,
    Set<String>? activeAdIds,
    this._allowedCurrentActionCriterionIds = const {},
    this.expectedStatus,
    this.expectedRollingAggregates = const [],
    this._memorySearcher,
    this.userMessage,
    this.unreflectedCheckInIds = const {},
    this._habitDays,
    this.habitAsk,
  }) : _knownAdIds = knownAdIds,
       _activeAdIds = activeAdIds ?? knownAdIds;

  @override
  final AgentSyncService syncService;

  /// Structured logger for argument-parsing and persistence failures.
  @override
  final DomainLogger domainLogger;
  @override
  final String agentId;
  @override
  final String threadId;
  @override
  final String runKey;

  /// Ad ids that exist in this wake's FACTS — the only ids retire/rerun
  /// may reference, so a hallucinated id fails in-conversation instead of
  /// corrupting the library.
  final Set<String> _knownAdIds;

  /// Ad ids that are currently rendered. Snoozing is only meaningful for
  /// this subset; reusable or retired library entries remain valid rerun
  /// targets but cannot be hidden from a surface where they are not shown.
  final Set<String> _activeAdIds;

  /// Criterion ids deterministic FACTS explicitly mark actionable at the
  /// evaluation reference. Explicit structured current-action items with any
  /// other id are dropped before the report becomes user-visible.
  final Set<String> _allowedCurrentActionCriterionIds;

  /// The deterministic track status of this wake's FACTS. The contract
  /// declares it authoritative, so a report claiming any other status is
  /// rejected in-conversation instead of publishing a contradiction.
  final GoalTrackStatus? expectedStatus;

  /// Deterministic aggregate values, pre-rounded exactly as FACTS render them,
  /// that the report's rolling standing must quote. Empty disables the check.
  final List<String> expectedRollingAggregates;

  /// The check-ins FACTS mark `sinceLastReport` — the ones the standing
  /// report has not reflected yet. While there are any, a report must have a
  /// reflection that names at least one of them in `reflectedCheckIns`: an
  /// empty reflection, or one that names none of them, is the failure this
  /// exists to refuse — the agent counted the user's words and answered
  /// nothing they said.
  final Set<String> unreflectedCheckInIds;

  GoalTrackStatus? _reportStatus;
  String? _reportOneLiner;
  String? _reportTldr;
  String? _reportContent;
  Map<String, Object?>? _reportSections;
  List<String> _reportReflectedCheckIns = const [];
  List<GoalSurfaceBlock> _reportBlocks = const [];
  String? _finalResponse;
  String? _replyToUser;

  /// Text said beside a reply taken back: it may repeat the claim.
  String? _withdrawnProse;
  var _bannerRequested = false;
  final _createdAds = <GoalAdRequest>[];
  final _rerunRequests = <GoalAdAction>[];
  final _retireRequests = <GoalAdAction>[];
  final _snoozeRequests = <GoalAdSnooze>[];
  final _revisionProposals = <GoalRevisionProposal>[];

  /// The next step this wake proposed (ADR 0194), if any.
  GoalNextStepProposal? nextStepProposal;

  /// The goal's habits over the days a check-off may be proposed for.
  final GoalHabitDays? _habitDays;

  /// The habits this wake may propose (ADR 0215).
  final GoalHabitAsk? habitAsk;

  /// The check-offs this wake proposed (ADR 0201), each once.
  final habitDoneProposals = <GoalHabitDoneProposal>[];
  final _observations = <ObservationRecord>[];
  final _unresolvedRejectedTools = <String>{};
  final _rejectedToolBatchByName = <String, int>{};
  var _toolCallBatch = 0;

  /// Recall from the goal's whole history; null where it is unavailable.
  final GoalMemorySearcher? _memorySearcher;
  var _memorySearches = 0;

  /// Whether the last batch recalled something the model has yet to read.
  var _recalledThisBatch = false;

  /// What the reply announced and what was called (ADR 0199).
  final announcements = GoalAnnouncedActions();

  /// The chat message this wake answers, or null: the only words a fact can
  /// be kept on (`goalFactIsUserConfirmed`).
  final String? userMessage;

  final _rememberedFacts = <({GoalFactRequest fact, bool confirmed})>[];

  /// The facts this wake asked to remember, each with whether it is kept at
  /// once — decided here, where the model was told, for the workflow to
  /// store exactly as answered.
  List<({GoalFactRequest fact, bool confirmed})> get rememberedFacts =>
      List.unmodifiable(_rememberedFacts);

  GoalQuestionRequest? _question;

  /// The question this wake asks the user, if any (ADR 0146).
  GoalQuestionRequest? get question => _question;

  GoalTrackStatus? get reportStatus => _reportStatus;
  String? get reportOneLiner => _reportOneLiner;
  String? get reportTldr => _reportTldr;
  String? get reportContent => _reportContent;

  /// The report's sections as data, for the card to render under localized
  /// headings. Null for a free-form report, which has none.
  Map<String, Object?>? get reportSections => _reportSections;

  /// The blocks the report shows above its words (ADR 0201); none for a
  /// read that is words alone.
  List<GoalSurfaceBlock> get reportBlocks => _reportBlocks;

  /// The check-ins the accepted report's reflection names, as written.
  List<String> get reportReflectedCheckIns => _reportReflectedCheckIns;
  String? get finalResponse => _finalResponse;
  String? get replyToUser => _replyToUser;

  /// Whether the reply declared that the pending message asked for a banner.
  ///
  /// The language-independent half of P5. The runtime's regex detector reads
  /// English only, and the typed `create_goal_ad` call cannot carry the intent
  /// on a wake whose tools were withheld, so the model states it as data and
  /// the deterministic tier decides what to do with it.
  bool get bannerRequested => _bannerRequested;
  bool get hasReport => _reportStatus != null;
  List<GoalAdRequest> get createdAds => List.unmodifiable(_createdAds);
  List<GoalAdAction> get rerunRequests => List.unmodifiable(_rerunRequests);
  List<GoalAdAction> get retireRequests => List.unmodifiable(_retireRequests);
  List<GoalAdSnooze> get snoozeRequests => List.unmodifiable(_snoozeRequests);
  List<GoalRevisionProposal> get revisionProposals =>
      List.unmodifiable(_revisionProposals);
  List<ObservationRecord> get observations => List.unmodifiable(_observations);
  Set<String> get unresolvedRejectedTools =>
      Set.unmodifiable(_unresolvedRejectedTools);

  /// Called by the workflow after the loop with the last assistant text.
  void recordFinalResponse(String? content) {
    if (content == null || content.isEmpty) return;
    if (content != _withdrawnProse) _finalResponse = content;
  }

  /// Drops a reply the deterministic workflow proved stale so a pinned
  /// corrective reply can replace it within the same wake.
  void discardVisibleReply() {
    _replyToUser = null;
    _finalResponse = null;
  }

  @override
  Future<ConversationAction> processToolCalls({
    required List<ToolCall> toolCalls,
    required ConversationManager manager,
  }) async {
    _toolCallBatch++;
    _recalledThisBatch = false;
    await recordAssistantMessage();

    for (final call in toolCalls) {
      final toolName = call.function.name;

      Map<String, dynamic> args;
      try {
        args = parseAgentToolArguments(call.function.arguments);
      } catch (e) {
        // Malformed arguments are a routine model hiccup, answered with a
        // rejection below — not an app fault for the error log.
        domainLogger.log(
          LogDomain.agentWorkflow,
          'Failed to parse tool call arguments for $toolName '
          '(rawBytes=${utf8.encode(call.function.arguments).length}, errorType=${e.runtimeType})',
          subDomain: 'GoalAgentStrategy',
          level: InsightLevel.warn,
        );
        await _reject(
          call: call,
          manager: manager,
          error:
              'Error: invalid arguments format — expected a JSON object. '
              'Detail: ${e.runtimeType}',
        );
        continue;
      }

      await recordActionMessage(toolName: toolName);

      switch (toolName) {
        case GoalAgentToolNames.replyToUser:
          await _handleReplyToUser(call, args, manager);
        case GoalAgentToolNames.updateGoalReport:
          await _handleUpdateReport(call, args, manager);
        case GoalAgentToolNames.createGoalAd:
          await _handleCreateAd(call, args, manager);
        case GoalAgentToolNames.rerunGoalAd:
          await _handleAdAction(call, args, manager, _rerunRequests, 'rerun');
        case GoalAgentToolNames.retireGoalAd:
          await _handleAdAction(call, args, manager, _retireRequests, 'retire');
        case GoalAgentToolNames.snoozeGoalAd:
          await _handleSnoozeAd(call, args, manager);
        case GoalAgentToolNames.proposeGoalRevision:
          await _handleProposeRevision(call, args, manager);
        case GoalAgentToolNames.recordGoalObservation:
          await _handleObservation(call, args, manager);
        case GoalAgentToolNames.searchGoalMemory:
          await _handleMemorySearch(call, args, manager);
        case GoalAgentToolNames.rememberGoalFact:
          await _handleRememberFact(call, args, manager);
        case GoalAgentToolNames.askGoalQuestion:
          await _handleQuestion(call, args, manager);
        case GoalAgentToolNames.proposeGoalNextStep:
          await _handleNextStep(call, args, manager);
        case GoalAgentToolNames.proposeGoalHabitDone:
          await _handleHabitDone(call, args, manager);
        case GoalAgentToolNames.proposeGoalHabit:
          await _handleHabit(call, args, manager);
        default:
          await _reject(
            call: call,
            manager: manager,
            error: 'Error: unknown tool "$toolName".',
          );
      }
    }

    return ConversationAction.continueConversation;
  }

  @override
  bool shouldContinue(ConversationManager manager) => manager.canContinue();

  /// Never nags: "nothing material changed → no tools" is the contract's
  /// cheapest and most important behaviour, and a continuation prompt
  /// demanding output would train churn back in. Two exceptions: a batch
  /// that recalled memory takes one more turn to read what it recalled, and
  /// a reply that announced a call the wake has not made gets one turn to
  /// make it (ADR 0199).
  @override
  String? getContinuationPrompt(ConversationManager manager) {
    final prompt = _recalledThisBatch
        ? announcements.withContinuationPrompt(goalMemoryContinuationPrompt)
        : announcements.continuationPrompt();
    _recalledThisBatch = false;
    if (announcements.correctingReply) {
      // Taken back now, so a wake that ends without a corrected reply is
      // asked for one like any other silent wake, and never sends the claim.
      announcements.correctingReply = false;
      _replyToUser = null;
      _withdrawnProse = manager.finalAssistantContent;
    }
    return prompt;
  }

  /// The report, with any section the model wrote beside it moved inside.
  ///
  /// Models split the report across two levels — `tldr` and `rollingWindow`
  /// inside `report`, the other sections as siblings of it — with every
  /// section present and correct. The strict parser refused the whole report
  /// and nothing persisted: on glm-5.3-flash that was 9 of 30 compaction
  /// wakes. A section already inside `report` wins, and only one absent there
  /// is taken from beside it, so this adds nothing the model did not write and
  /// a section missing from both places is still refused.
  ///
  /// Public so the inference eval parses a report the way production does.
  static Object? withSectionsLiftedIntoReport(Map<String, dynamic> args) {
    final report = args['report'];
    if (report is! Map<String, dynamic>) return report;
    final lifted = [
      for (final key in [
        ...GoalReportSectionKeys.values,
        GoalReportSectionKeys.reflectedCheckIns,
      ])
        if (!report.containsKey(key) && args.containsKey(key)) key,
    ];
    final withSections = lifted.isEmpty
        ? report
        : {...report, for (final key in lifted) key: args[key]};
    return _withActionsLiftedIntoNextActions(withSections);
  }

  /// `nextActions` with both of its lists in place.
  ///
  /// A list written beside `nextActions` inside the report is moved into it:
  /// glm-5.3 wrote `nextActions: {later: [...]}` with `now: []` as a sibling,
  /// and the parser, finding no `now` list where it looks, refused the report.
  /// A list already inside `nextActions` wins.
  ///
  /// A list absent from both places counts as empty. That was refused at
  /// first, on the reasoning that the slot must be *present*, and the next
  /// full run measured the cost: 4 of 30 compaction wakes on glm-5.3-flash
  /// wrote a correct report with only `later` and lost it. Absent and empty
  /// mean the same thing here — `now` is a filter, keeping only items whose
  /// criterion `allowedCurrentActionCriterionIds` authorizes, and no rule
  /// requires one — and the schema already tells the model to use an empty
  /// list. Only the action lists default; every prose section is still
  /// required.
  static Map<String, dynamic> _withActionsLiftedIntoNextActions(
    Map<String, dynamic> report,
  ) {
    final actions = report[GoalReportSectionKeys.nextActions];
    if (actions is! Map<String, dynamic>) return report;
    final completed = {
      ...actions,
      for (final key in GoalReportActionKeys.values)
        if (!actions.containsKey(key))
          key: report.containsKey(key) ? report[key] : const <Object?>[],
    };
    if (completed.length == actions.length) return report;
    return {...report, GoalReportSectionKeys.nextActions: completed};
  }

  Future<void> _handleUpdateReport(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final statusRaw = args['status'];
    final status = GoalTrackStatus.values
        .where((s) => s.name == statusRaw)
        .firstOrNull;
    // The mirror of the section lift: `oneLiner` belongs beside `report`, and
    // glm-5.3-flash wrote it inside with the status correct and every section
    // present. Taken from inside only when absent where it belongs.
    final reportMap = args['report'];
    final oneLiner = _trimmed(args['oneLiner']).isNotEmpty
        ? _trimmed(args['oneLiner'])
        : _trimmed(reportMap is Map ? reportMap['oneLiner'] : null);
    final content = _trimmed(args['content']);
    final hasStructuredReport = args.containsKey('report');
    final reportArg = withSectionsLiftedIntoReport(args);
    final structured = GoalStructuredReport.tryParse(reportArg);
    // What the RULES read, which is not what gets persisted. A report the
    // strict parser refused still has text in it, and the rules below are the
    // model's only warning about that text — skipping them because a slot was
    // missing spends the one forced retry on the shape and lets the aggregate
    // rule ambush the retry. Completeness is still judged strictly, from
    // `structured`, so nothing here can make an incomplete report acceptable.
    final checkable = structured ?? GoalStructuredReport.lenient(reportArg);
    final tldr = hasStructuredReport
        ? structured?.tldr ?? ''
        : _trimmed(args['tldr']);
    // Every rule the report broke, not just the first one.
    //
    // These checks used to return on the first failure, which cost one round
    // trip per rule to discover: the model would fix what it was told and
    // trip the next rule on the way out. A wake gets exactly one forced
    // report retry, so two sequentially-reported violations were enough to
    // end it with no standing report at all — the outcome eval found this
    // happening on 8 of one model's 9 failures, and the same rules were being
    // tripped (and recovered from) by every other model too. Reporting them
    // together costs nothing and lets one retry fix everything.
    final problems = <String>[];
    final (:blocks, error: blocksError) = parseGoalReportBlocks(
      args['blocks'],
      goalId: agentId,
    );
    if (blocksError != null) problems.add(blocksError);
    if (status == null || oneLiner.isEmpty || tldr.isEmpty) {
      problems.add(
        hasStructuredReport
            ? 'update_goal_report needs status (one of '
                  '${goalTrackStatusNames.join('|')}), a non-empty oneLiner '
                  'and a complete structured report.'
            : 'update_goal_report needs status (one of '
                  '${goalTrackStatusNames.join('|')}), a non-empty oneLiner '
                  'and a non-empty tldr.',
      );
    }
    // The prompt tells the model that status names are field values, never
    // prose. That instruction is the only thing standing between a weaker
    // model and "the overall status is insufficientData" reaching the user, so
    // it is enforced here too: reject and let the model retry in the FACTS
    // language. Deliberately not sanitized away — deleting the token would
    // leave a sentence with a hole in it, and mapping it to English words
    // would put English into ten other catalogs.
    final tokenInProse = _statusTokenIn([
      oneLiner,
      tldr,
      // A callout is prose the user reads first.
      for (final block in blocks) ?block.text,
      if (checkable != null) ...[
        checkable.tldr,
        checkable.reflection,
        checkable.currentPeriod,
        checkable.rollingWindow,
        checkable.latestChange,
        checkable.coverage,
        for (final item in checkable.now) item.action,
        ...checkable.later,
      ],
      content,
    ]);
    if (tokenInProse != null) {
      final (:token, :text) = tokenInProse;
      // Quote the sentence it sits in. A report has seven prose slots and the
      // bare token name did not say which one: a model told only that
      // "atRisk" was not prose resubmitted the identical report, so the one
      // forced retry fixed nothing and the goal kept no standing summary.
      problems.add(
        '"$token" is a status field value, not prose, and appears in: '
        '"${_sentenceAround(text, token)}". '
        'Rewrite that text in the FACTS language and call '
        'update_goal_report again.',
      );
    }
    // Only meaningful once a status parsed at all; otherwise the missing-field
    // problem above already says everything there is to say.
    if (status != null && expectedStatus != null && status != expectedStatus) {
      problems.add(
        'the FACTS trackStatus is "${expectedStatus!.name}" and '
        'it is authoritative — use it verbatim.',
      );
    }
    // The rolling standing slot exists to state the deterministic aggregate.
    // Models substitute the LATEST reading for it — reporting a 7-day mean
    // weight of 94 kg when FACTS say 95 — or recompute a spurious precision
    // ("127.85" where FACTS carry 127). Both put a wrong number in front of
    // the user, and every evaluated model does it, so it is enforced here
    // rather than asked for in prose. Same authority as trackStatus above.
    // `isNotEmpty` is free on the strict path — the slot is required there —
    // and on the lenient one it keeps an absent standing from being reported
    // twice, once as incomplete and once as missing its aggregate.
    if (checkable != null &&
        checkable.rollingWindow.isNotEmpty &&
        expectedRollingAggregates.isNotEmpty) {
      final missing = expectedRollingAggregates
          .where((value) => !_quotesNumber(checkable.rollingWindow, value))
          .toList();
      if (missing.isNotEmpty) {
        problems.add(
          'the rolling standing must quote the FACTS aggregates '
          'verbatim — ${missing.join(', ')} '
          '${missing.length == 1 ? 'is' : 'are'} missing. Use the '
          'aggregate, never the latest reading, and never recompute it.',
        );
      }
    }
    // Judged on `checkable` like the aggregate rule, so a report the strict
    // parser refused learns about its empty reflection in the same rejection.
    // Judged independently: a wake gets one forced retry, so a rejection
    // that withheld the second rule would spend it on the first.
    if (unreflectedCheckInIds.isNotEmpty && hasStructuredReport) {
      if (checkable == null || checkable.reflection.isEmpty) {
        problems.add(
          'userVoice carries check-ins marked sinceLastReport that the '
          'standing report has not reflected — the reflection slot must '
          'engage with what the user said in them, not only that they '
          'checked in.',
        );
      }
      if (!(checkable?.reflectedCheckIns ?? const <String>[]).any(
        unreflectedCheckInIds.contains,
      )) {
        problems.add(
          'reflectedCheckIns must name the sourceEntryId of at least one '
          'userVoice entry marked sinceLastReport that the reflection '
          'answers (${unreflectedCheckInIds.join(', ')}) — and the reflection '
          'must actually answer what the user said there.',
        );
      }
    }
    if (problems.isNotEmpty) {
      await _reject(
        call: call,
        manager: manager,
        // A single problem reads exactly as it always did; only the multiple
        // case gains an envelope, and it says "all of them" because a retry
        // that fixes one is what put us here.
        error: problems.length == 1
            ? 'Error: ${problems.single}'
            : 'Error: update_goal_report broke ${problems.length} rules — '
                  'fix all of them in one call. '
                  '${[for (final (i, p) in problems.indexed) '${i + 1}) $p'].join(' ')}',
      );
      return;
    }
    _reportStatus = status;
    _reportOneLiner = oneLiner;
    _reportTldr = tldr;
    // A structured report supplies both tiers: `tldr` is the collapsed view
    // above, and the composed sections are the body behind "Read more". Any
    // free-form `content` alongside it is ignored, so it cannot reintroduce
    // an action the deterministic current-action filter removed.
    //
    // Composing the sections into `tldr` instead — which is what this did —
    // left `content` null, and the card's expandable test (`content != tldr`)
    // then found nothing to expand. The whole report rendered collapsed, as
    // one unbroken wall of text with no affordance to shorten it.
    _reportContent = hasStructuredReport
        ? structured?.visibleSummary(
            allowedCurrentActionCriterionIds: _allowedCurrentActionCriterionIds,
          )
        : (content.isEmpty ? null : content);
    // Persisted beside the composed markdown, not instead of it: the flat
    // text stays the fallback for any surface that has only `content`, and
    // for reports written before sections existed.
    _reportSections = structured?.toProvenance(
      allowedCurrentActionCriterionIds: _allowedCurrentActionCriterionIds,
    );
    _reportReflectedCheckIns = structured?.reflectedCheckIns ?? const [];
    _reportBlocks = blocks;
    await _accept(call, manager, 'Goal report updated.');
  }

  /// Whether [text] quotes [value] as a COMPLETE number.
  ///
  /// Substring matching passed the exact fabrication this check exists to
  /// catch: "127.85" contains "127", so a recomputed precision the FACTS
  /// never carried scored as a faithful quote. A digit, or a decimal point
  /// carrying digits, on either side disqualifies a match — so 127 matches
  /// "127 mmHg" and "127," but not "127.85" or "1127".
  ///
  /// FACTS carry the aggregate as a bare Dart number (`8600`), while a report
  /// writes it the way a reader expects to see it (`8,600`, or `8.600` in
  /// German). Digit-exact matching therefore rejected every four-digit
  /// aggregate from every evaluated model while passing every three-digit
  /// one: the health goals passed and the step goals lost their reports
  /// entirely. That is a matcher failure, not a model one, so the text is
  /// tried BOTH as written and with digit group separators removed. Trying
  /// both — rather than only the normalized form — means normalization can
  /// never destroy a match the raw text already had ("weight 95 100" still
  /// quotes 95).
  ///
  /// Known limit: this proves the aggregate APPEARS, not that it is bound to
  /// the right series. A slot naming 95 as the target while stating 94 as the
  /// average still passes. Closing that needs the aggregates carried as typed
  /// per-series fields rather than recovered from prose.
  static bool _quotesNumber(String text, String value) {
    // A trailing `.` is sentence punctuation unless a digit follows: "the
    // average is 8600." quotes 8600, "8600.5" does not.
    final pattern = RegExp(
      r'(?<!\d)(?<!\d\.)' + RegExp.escape(value) + r'(?!\d)(?!\.\d)',
    );
    return pattern.hasMatch(text) ||
        pattern.hasMatch(text.replaceAll(_digitGroupSeparator, ''));
  }

  /// A digit group separator: a `,`, `.`, space or narrow/non-breaking space
  /// between a digit and exactly three more digits. Two digits after it make
  /// it a decimal point (`127.85`); four make it neither.
  static final _digitGroupSeparator = RegExp(
    '(?<=\\d)[,.\u00a0\u202f\u2009 ](?=\\d{3}(?!\\d))',
  );

  Future<void> _handleReplyToUser(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final message = _trimmed(args['message']);
    if (message.isEmpty) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: reply_to_user needs a non-empty message.',
      );
      return;
    }
    if (_replyToUser != null) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: reply_to_user may be called at most once per wake.',
      );
      return;
    }
    _replyToUser = message;
    // Kept from a reply taken back, unless the new one says otherwise.
    if (args['userAskedForBanner'] case final bool asked) {
      _bannerRequested = asked;
    }
    announcements.announced = args['announcedActions'];
    await _accept(call, manager, 'Reply delivered.');
  }

  Future<void> _handleCreateAd(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final (:brief, :error) = parseGoalNudgeBrief(
      args,
      toolName: GoalAgentToolNames.createGoalAd,
    );
    if (brief == null) {
      await _reject(call: call, manager: manager, error: error!);
      return;
    }
    _createdAds.add((brief: brief, reasonSummary: null));
    await _accept(call, manager, 'Banner ad queued for rendering.');
  }

  Future<void> _handleAdAction(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
    List<GoalAdAction> sink,
    String verb,
  ) async {
    final adId = _trimmed(args['adId']);
    final reason = _trimmed(args['reason']);
    if (adId.isEmpty || reason.isEmpty) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: $verb needs both adId and reason.',
      );
      return;
    }
    if (!_knownAdIds.contains(adId)) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: unknown adId "$adId" — use an adId from the FACTS '
            'block exactly as given.',
      );
      return;
    }
    if (verb == 'rerun' && _activeAdIds.contains(adId)) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: adId "$adId" is already active — rerun requires a '
            'retired reusable adId from the FACTS block.',
      );
      return;
    }
    if (verb == 'retire' && !_activeAdIds.contains(adId)) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: adId "$adId" is not active — retire an active adId '
            'from the FACTS block.',
      );
      return;
    }
    sink.add((adId: adId, reason: reason));
    await _accept(call, manager, 'Ad $verb recorded.');
  }

  Future<void> _handleSnoozeAd(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final adId = _trimmed(args['adId']);
    final reason = _trimmed(args['reason']);
    final untilText = _trimmed(args['until']);
    final hasExplicitOffset = RegExp(
      r'(?:[zZ]|[+-]\d{2}:?\d{2})$',
    ).hasMatch(untilText);
    final until = hasExplicitOffset
        ? DateTime.tryParse(untilText)?.toUtc()
        : null;
    final returnUtcOffsetMinutes = hasExplicitOffset
        ? _iso8601UtcOffsetMinutes(untilText)
        : null;
    if (adId.isEmpty || reason.isEmpty) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: snooze needs both adId and reason.',
      );
      return;
    }
    if (!_knownAdIds.contains(adId)) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: unknown adId "$adId" — use an active adId from the '
            'FACTS block exactly as given.',
      );
      return;
    }
    if (!_activeAdIds.contains(adId)) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: adId "$adId" is not active — snooze an active adId '
            'from the FACTS block exactly as given.',
      );
      return;
    }
    if (until == null || returnUtcOffsetMinutes == null) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: snooze until must be an ISO 8601 instant with an '
            'explicit UTC offset.',
      );
      return;
    }
    if (!until.isAfter(clock.now().toUtc())) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: snooze until must be in the future.',
      );
      return;
    }
    final request = (
      adId: adId,
      until: until,
      returnUtcOffsetMinutes: returnUtcOffsetMinutes,
      reason: reason,
    );
    final alreadyRequested = _snoozeRequests.any(
      (existing) =>
          existing.adId == request.adId &&
          existing.until == request.until &&
          existing.returnUtcOffsetMinutes == request.returnUtcOffsetMinutes,
    );
    if (!alreadyRequested) _snoozeRequests.add(request);
    await _accept(
      call,
      manager,
      'Ad snoozed until ${until.toIso8601String()}.',
    );
  }

  int? _iso8601UtcOffsetMinutes(String value) {
    if (value.endsWith('Z') || value.endsWith('z')) return 0;
    final match = RegExp(r'([+-])(\d{2}):?(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final hours = int.parse(match.group(2)!);
    final minutes = int.parse(match.group(3)!);
    if (hours > 14 || minutes > 59 || (hours == 14 && minutes != 0)) {
      return null;
    }
    final absolute = hours * 60 + minutes;
    return match.group(1) == '-' ? -absolute : absolute;
  }

  Future<void> _handleProposeRevision(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final changes = args['changes'];
    final rationale = _trimmed(args['rationale']);
    if (changes is! Map<String, dynamic> ||
        changes.isEmpty ||
        rationale.isEmpty) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: propose_goal_revision_v2 needs a non-empty changes '
            'object and a rationale.',
      );
      return;
    }
    if (_revisionProposals.isNotEmpty) {
      await _reject(
        call: call,
        manager: manager,
        error:
            'Error: only one revision proposal per wake — the first one '
            'is already queued for user approval.',
      );
      return;
    }
    _revisionProposals.add((changes: changes, rationale: rationale));
    await _accept(call, manager, 'Revision proposal queued for user approval.');
  }

  Future<void> _handleObservation(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final note = _trimmed(args['note']);
    if (note.isEmpty) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: "note" must be a non-empty string.',
      );
      return;
    }
    final priority = args['priority'];
    _observations.add(
      ObservationRecord(
        text: note,
        // Only critical is a goal agent's to choose: it decides whether a
        // note outlives the recent window (`goalObservationSelection`).
        priority: priority == ObservationPriority.critical.name
            ? ObservationPriority.critical
            : ObservationPriority.routine,
      ),
    );
    await _accept(call, manager, 'Observation recorded.');
  }

  /// Recall for `search_goal_memory`. Every outcome is an ANSWER, never a
  /// rejection — an unavailable, exhausted or failed recall included. A
  /// rejected call stays unresolved, and an unresolved interactive batch
  /// withholds its reply: a search that found nothing must not cost the
  /// user the answer they asked for.
  Future<void> _handleMemorySearch(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final searcher = _memorySearcher;
    if (searcher == null) {
      await _accept(call, manager, goalMemoryUnavailableAnswer);
      return;
    }
    if (_memorySearches >= goalMemorySearchesPerWake) {
      await _accept(call, manager, goalMemoryExhaustedAnswer);
      return;
    }
    _memorySearches++;
    final recall = await searcher(args);
    _recalledThisBatch = true;
    await _accept(call, manager, recall.text);
  }

  /// `remember_goal_fact`. Like a recall, every outcome is an answer, never a
  /// rejection — a malformed fact included — so a fact that could not be
  /// kept never withholds the user's reply. The answer says whether it was
  /// kept or waits for the user, so the model never claims more.
  Future<void> _handleRememberFact(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final parsed = parseGoalFactRequest(args);
    final request = parsed.request;
    if (request == null) {
      await _accept(call, manager, parsed.error!, kept: false);
      return;
    }
    final confirmed = goalFactIsUserConfirmed(
      request,
      userMessage: userMessage,
    );
    _rememberedFacts.add((fact: request, confirmed: confirmed));
    await _accept(
      call,
      manager,
      confirmed ? goalFactKeptAnswer : goalFactProposedAnswer,
    );
  }

  /// The first status token found standing as a word in any visible string.
  ///
  /// Word-bounded, and limited to the camelCase identifiers (`insufficientData`,
  /// `offTrack`) that no language writes by accident. `recovering` and
  /// `achieved` are ordinary English — "you're recovering nicely" is exactly
  /// the encouragement a recovering goal's report should carry — and banning
  /// them refused every such report, then lost it on the one forced retry.
  ({String token, String text})? _statusTokenIn(List<String> texts) {
    final unmistakable = goalTrackStatusNames.where(
      (token) => token != token.toLowerCase(),
    );
    for (final text in texts) {
      if (text.isEmpty) continue;
      for (final token in unmistakable) {
        if (RegExp('\\b$token\\b').hasMatch(text)) {
          return (token: token, text: text);
        }
      }
    }
    return null;
  }

  /// The sentence of [text] containing [token], so a rejection can point at
  /// the exact words to rewrite instead of naming a token somewhere in them.
  String _sentenceAround(String text, String token) {
    final match = RegExp('\\b$token\\b').firstMatch(text);
    if (match == null) return text;
    final before = text.substring(0, match.start);
    final start = before.lastIndexOf(RegExp(r'[.!?]\s')) + 1;
    final after = text.indexOf(RegExp(r'[.!?](\s|$)'), match.end);
    final end = after == -1 ? text.length : after + 1;
    return text.substring(start, end).trim();
  }

  String _trimmed(Object? value) => value is String ? value.trim() : '';

  Future<void> _accept(
    ToolCall call,
    ConversationManager manager,
    String response, {
    bool kept = true,
  }) async {
    if (_rejectedToolBatchByName[call.function.name] != _toolCallBatch) {
      _unresolvedRejectedTools.remove(call.function.name);
    }
    if (kept) announcements.made(call.function.name);
    manager.addToolResponse(toolCallId: call.id, response: response);
    await recordToolResultMessage(toolName: call.function.name);
  }

  Future<void> _reject({
    required ToolCall call,
    required ConversationManager manager,
    required String error,
  }) async {
    _unresolvedRejectedTools.add(call.function.name);
    _rejectedToolBatchByName[call.function.name] = _toolCallBatch;
    manager.addToolResponse(toolCallId: call.id, response: error);
    await recordToolResultMessage(
      toolName: call.function.name,
      errorMessage: error,
    );
  }
}
