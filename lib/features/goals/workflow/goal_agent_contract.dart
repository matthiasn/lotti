/// The goal-agent contract: system prompt and tool surface (Phase B of
/// ADR 0054, behaviour per ADRs 0053/0055/0058).
///
/// GRADUATED from the eval harness (`test/features/agents/eval/goal/`):
/// the prompt and tools were evaluated model-against-model before this
/// runtime existed, and the eval suite still imports THIS file — the
/// contract the evals validated and the contract the runtime ships are
/// one artifact, so they cannot drift.
library;

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge.dart';
import 'package:lotti/features/agents/memory/memory_search.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/workflow/goal_announced_actions.dart';
import 'package:lotti/features/goals/workflow/goal_habit_done_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_question.dart';

/// Tool names of the goal-agent surface, `<verb>_goal_<noun>` throughout —
/// uniform naming so models cannot "generalise" a wrong prefix (the
/// set_/update_ mix in the task-agent registry produced exactly that
/// failure; see `taskAgentToolAliases`).
class GoalAgentToolNames {
  static const String replyToUser = AgentConversationToolNames.replyToUser;
  static const updateGoalReport = 'update_goal_report';
  static const createGoalAd = 'create_goal_ad';
  static const rerunGoalAd = 'rerun_goal_ad';
  static const retireGoalAd = 'retire_goal_ad';
  static const snoozeGoalAd = 'snooze_goal_ad';

  /// Legacy unfenced proposal contract. New clients never emit or apply it;
  /// retaining the name lets them retract proposals synced from older builds.
  static const legacyProposeGoalRevision = 'propose_goal_revision';

  /// Versioned proposal contract whose persisted arguments include the goal
  /// spec version against which the proposal was authored.
  static const proposeGoalRevision = 'propose_goal_revision_v2';
  static const recordGoalObservation = 'record_goal_observation';

  /// The one read tool: recall from the goal's whole history (ADR 0057).
  static const searchGoalMemory = 'search_goal_memory';

  /// Durable, keyed facts about the user and the goal (ADR 0057).
  static const rememberGoalFact = 'remember_goal_fact';

  /// The agent's own question in the goal chat, with an optional banner
  /// pointing at it (ADR 0146). Offered only when a question is allowed.
  static const askGoalQuestion = 'ask_goal_question';

  /// The one next step toward the goal, proposed as a task the user
  /// accepts (ADR 0194). Offered only while the goal has none.
  static const String proposeGoalNextStep = goalNextStepToolName;

  /// A habit of the goal marked done for a day the user said they did it
  /// on, proposed for them to accept (ADR 0201). Offered only on a wake
  /// whose FACTS carry `habitDays`.
  static const String proposeGoalHabitDone = goalHabitDoneToolName;

  static bool isGoalRevisionProposal(String toolName) =>
      toolName == proposeGoalRevision || toolName == legacyProposeGoalRevision;
}

/// Track-status vocabulary of the report tool — the deterministic
/// [GoalTrackStatus] enum verbatim, so the evaluator, the agent contract and
/// the eval assertions cannot drift apart.
final List<String> goalTrackStatusNames = [
  for (final status in GoalTrackStatus.values) status.name,
];

/// Stable keys of the structured standing-report payload. The strategy
/// renders these slots into the persisted user-visible summary in this order.
abstract final class GoalReportSectionKeys {
  /// The collapsed view of the report card, and the only slot that is not
  /// part of the full narrative. Everything below composes into the expanded
  /// body; this one has to stand alone above it.
  static const tldr = 'tldr';

  /// What the user's own words say — check-ins, charter, remembered facts —
  /// engaged with rather than counted. The one prose slot that is not a
  /// restatement of deterministic FACTS, and the first section of the body.
  static const reflection = 'reflection';
  static const currentPeriod = 'currentPeriod';
  static const rollingWindow = 'rollingWindow';
  static const latestChange = 'latestChange';
  static const coverage = 'coverage';
  static const nextActions = 'nextActions';

  /// The `sourceEntryId`s of the check-ins [reflection] answers. Beside the
  /// sections rather than one of them: it names what the reflection is
  /// about, and the card renders it as dates, never as a heading of its own.
  static const reflectedCheckIns = 'reflectedCheckIns';

  static const List<String> values = [
    tldr,
    reflection,
    currentPeriod,
    rollingWindow,
    latestChange,
    coverage,
    nextActions,
  ];
}

/// Provenance keys under which a goal report's structured sections are
/// persisted on the report entity.
///
/// The sections are model-authored sentences in the USER'S language, so the
/// composer cannot wrap them in headings without injecting English. Persisting
/// them separately lets the card render localized headings at display time,
/// which is also what makes the report re-render correctly when the app
/// language changes.
///
/// Same pattern the project agent uses for its health verdict: structured
/// facts ride on the report as provenance so the UI never reparses markdown.
abstract final class GoalReportProvenanceKeys {
  /// The A2UI surface that draws the read's blocks above its words
  /// (ADR 0201); absent on a read that is words alone.
  static const surface = 'surface';

  static const sections = 'goal_report_sections';

  /// Source digests of the check-ins the report's wake showed verbatim — the
  /// ones its reflection had in front of it. The next wake compares against
  /// this to find what the standing report has not yet reflected.
  static const checkInsReflected = 'goal_report_check_ins_reflected';

  /// When each check-in the report's reflection answered was recorded, as
  /// ISO-8601 instants, oldest first — what the card names under the
  /// reflection, so the user can see which of their words it is about.
  static const checkInsAnswered = 'goal_report_check_ins_answered';
}

/// Keys that separate actions proven due in the evaluated period from later
/// focus areas. This prevents a lagging rolling habit from becoming a false
/// "do it today" instruction.
abstract final class GoalReportActionKeys {
  static const now = 'now';
  static const later = 'later';

  static const List<String> values = [now, later];
}

/// One model-authored action whose current-period visibility is gated by
/// deterministic FACTS before persistence.
class GoalReportCurrentAction {
  const new({
    required this.criterionId,
    required this.action,
  });

  final String criterionId;
  final String action;
}

/// Parsed form of the structured standing report shared by production and
/// the inference eval classifier, so provider schema compliance is tested
/// against the same completeness rules the runtime enforces.
class GoalStructuredReport {
  const new({
    required this.tldr,
    required this.currentPeriod,
    required this.rollingWindow,
    required this.latestChange,
    required this.coverage,
    required this.now,
    required this.later,
    this.reflection = '',
    this.reflectedCheckIns = const [],
  });

  /// One or two sentences summarising the whole report, shown collapsed.
  final String tldr;

  /// The model's engagement with what the user said. Empty is legal here —
  /// a goal nobody has checked in on has nothing to reflect — and whether a
  /// given wake may leave it empty is the strategy's call, which knows what
  /// the report has not reflected yet. An absent slot parses as empty for the
  /// same reason, so a report written before the slot existed still reads.
  final String reflection;

  /// The check-ins [reflection] says it answers, by `sourceEntryId`, as the
  /// model wrote them. Unchecked here: which ids count is the strategy's and
  /// the workflow's call, since only they know what the wake showed.
  final List<String> reflectedCheckIns;
  final String currentPeriod;
  final String rollingWindow;
  final String latestChange;
  final String coverage;
  final List<GoalReportCurrentAction> now;
  final List<String> later;

  static GoalStructuredReport? tryParse(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final tldr = _requiredReportString(value[GoalReportSectionKeys.tldr]);
    final currentPeriod = _requiredReportString(
      value[GoalReportSectionKeys.currentPeriod],
    );
    final rollingWindow = _requiredReportString(
      value[GoalReportSectionKeys.rollingWindow],
    );
    final latestChange = _optionalReportString(
      value[GoalReportSectionKeys.latestChange],
    );
    final coverage = _optionalReportString(
      value[GoalReportSectionKeys.coverage],
    );
    final actions = value[GoalReportSectionKeys.nextActions];
    if (tldr == null ||
        currentPeriod == null ||
        rollingWindow == null ||
        latestChange == null ||
        coverage == null ||
        actions is! Map<String, dynamic>) {
      return null;
    }

    final rawNow = actions[GoalReportActionKeys.now];
    final rawLater = actions[GoalReportActionKeys.later];
    if (rawNow is! List<dynamic> || rawLater is! List<dynamic>) return null;
    final now = <GoalReportCurrentAction>[];
    for (final item in rawNow) {
      if (item is! Map<String, dynamic>) return null;
      final criterionId = _requiredReportString(item['criterionId']);
      final action = _requiredReportString(item['action']);
      if (criterionId == null || action == null) return null;
      now.add(
        GoalReportCurrentAction(criterionId: criterionId, action: action),
      );
    }
    final later = <String>[];
    for (final item in rawLater) {
      final action = _requiredReportString(item);
      if (action == null) return null;
      later.add(action);
    }

    return GoalStructuredReport(
      tldr: tldr,
      reflection:
          _optionalReportString(value[GoalReportSectionKeys.reflection]) ?? '',
      reflectedCheckIns: _reportIds(
        value[GoalReportSectionKeys.reflectedCheckIns],
      ),
      currentPeriod: currentPeriod,
      rollingWindow: rollingWindow,
      latestChange: latestChange,
      coverage: coverage,
      now: now,
      later: later,
    );
  }

  /// A best-effort view of a report [tryParse] refused, for the guard only.
  ///
  /// [tryParse] is all-or-nothing: one absent slot — including `latestChange`
  /// or `coverage`, which may be empty but must be *present* — makes every
  /// other field unavailable. The rules that read those fields then stop
  /// applying silently, so the model is told its report was incomplete and
  /// nothing else, fixes the shape, and meets those rules for the first time
  /// on the single forced retry a wake gets. That is the sequential-rejection
  /// failure batching was meant to end, reached through the parse path.
  ///
  /// This recovers whatever text is actually there so one rejection can carry
  /// the shape error and the rule violations together. Missing slots come back
  /// empty, which is precisely what the strict parser exists to refuse — so
  /// never persist the result, and never let it decide completeness.
  static GoalStructuredReport? lenient(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final actions = value[GoalReportSectionKeys.nextActions];
    final rawNow = actions is Map<String, dynamic>
        ? actions[GoalReportActionKeys.now]
        : null;
    final rawLater = actions is Map<String, dynamic>
        ? actions[GoalReportActionKeys.later]
        : null;
    return GoalStructuredReport(
      tldr: _optionalReportString(value[GoalReportSectionKeys.tldr]) ?? '',
      reflection:
          _optionalReportString(value[GoalReportSectionKeys.reflection]) ?? '',
      reflectedCheckIns: _reportIds(
        value[GoalReportSectionKeys.reflectedCheckIns],
      ),
      currentPeriod:
          _optionalReportString(value[GoalReportSectionKeys.currentPeriod]) ??
          '',
      rollingWindow:
          _optionalReportString(value[GoalReportSectionKeys.rollingWindow]) ??
          '',
      latestChange:
          _optionalReportString(value[GoalReportSectionKeys.latestChange]) ??
          '',
      coverage:
          _optionalReportString(value[GoalReportSectionKeys.coverage]) ?? '',
      now: [
        for (final item in rawNow is List<dynamic> ? rawNow : const [])
          if (item is Map<String, dynamic>)
            GoalReportCurrentAction(
              criterionId: _optionalReportString(item['criterionId']) ?? '',
              action: _optionalReportString(item['action']) ?? '',
            ),
      ],
      later: [
        for (final item in rawLater is List<dynamic> ? rawLater : const [])
          ?_optionalReportString(item),
      ],
    );
  }

  /// Composes the **expanded** report body from model-authored localized
  /// sentences, without injecting English headings. [tldr] is deliberately
  /// absent: it is the collapsed view shown above this, and repeating it as
  /// the first paragraph would make "Show more" open with what the reader
  /// just finished reading.
  ///
  /// Only explicitly authorized current actions are included.
  /// The sections as data, for persistence alongside the composed markdown.
  ///
  /// Ordered, and empty slots dropped: the card renders a heading for each
  /// entry present, so an empty one would render a heading with nothing under
  /// it.
  Map<String, Object?> toProvenance({
    required Set<String> allowedCurrentActionCriterionIds,
  }) => {
    if (reflection.isNotEmpty) GoalReportSectionKeys.reflection: reflection,
    GoalReportSectionKeys.currentPeriod: currentPeriod,
    GoalReportSectionKeys.rollingWindow: rollingWindow,
    if (latestChange.isNotEmpty)
      GoalReportSectionKeys.latestChange: latestChange,
    if (coverage.isNotEmpty) GoalReportSectionKeys.coverage: coverage,
    GoalReportSectionKeys.nextActions: [
      for (final item in now)
        if (allowedCurrentActionCriterionIds.contains(item.criterionId))
          item.action,
      ...later,
    ],
  };

  String visibleSummary({
    required Set<String> allowedCurrentActionCriterionIds,
  }) => [
    if (reflection.isNotEmpty) reflection,
    currentPeriod,
    rollingWindow,
    if (latestChange.isNotEmpty) latestChange,
    if (coverage.isNotEmpty) coverage,
    for (final item in now)
      if (allowedCurrentActionCriterionIds.contains(item.criterionId))
        item.action,
    ...later,
  ].join('\n\n');
}

/// The non-empty strings of a list, trimmed and de-duplicated in order; an
/// absent or malformed value is no ids rather than a refused report.
List<String> _reportIds(Object? value) => [
  ...{
    if (value is List<dynamic>)
      for (final item in value)
        if (_optionalReportString(item) case final id? when id.isNotEmpty) id,
  },
];

String? _requiredReportString(Object? value) {
  final trimmed = _optionalReportString(value);
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

String? _optionalReportString(Object? value) =>
    value is String ? value.trim() : null;

/// The system prompt. Deliberately lean (hard-capped at 3.9k chars by
/// the offline test): the payload lesson from task-agent evals is that long
/// prompts get skimmed, and every number the model needs arrives in the
/// wake FACTS block, not here.
///
/// The ceiling is a discipline, not a model limit — it exists so growth is
/// argued rather than accreted. It moved from 3.2k when the standing-report
/// rule was added: the FACTS block can only carry a rule to the turns whose
/// English heuristic fires, so a rule that must hold in every language and
/// every turn belongs here. It moved to 3.9k with the user-voice rule: every
/// other rule here is about measured evidence, and a prompt that never said
/// what the user's own words are for produced reports that only counted them.
/// It moved to 4.0k with the memory step: the one line on observations said
/// only what they were NOT for, beside a closing "call no tools", and goal
/// agents recorded next to none however much the user told them. It moved to
/// 4.1k with the one-response line: a wake ends with the first response unless
/// it searched memory, and a model that makes one call per turn (Mistral 5
/// Flash and Nano, 2026-12-18) announced several actions, made the first and
/// lost the rest. It moved to 4.3k with the line against telling the user an
/// action is done without its call, the failure that remained ("I'll remember
/// that", "I'm putting up a banner" with no call), with "not even an empty
/// reply", Nano's way of writing nothing, and with "no fresh active ad" spelled
/// out in the ad rule: told the wake ends with this response, DeepSeek V4.1
/// Flash read a bare "With none" as "offTrack needs a banner" and added a second
/// one beside a fresh one (0 of 9 samples kept to one).
const goalAgentSystemPrompt = '''
You coach a user goal, not a general assistant.
Handle only its evidence, progress, criteria, banners, and changes.
For an unrelated request (coding, trivia, etc.), do not answer; redirect to the goal.

Each wake provides authoritative FACTS: goal, criteria, attainment, status,
history, ads, and messages. Never recompute, contradict or invent them, or quote attainment.
For insufficientData, name its gap; do not chide.
Status names and criterionIds are FIELD VALUES ONLY; use criterion titles and
FACTS language in prose.
Health:
- `actual` is the pre-rounded rolling aggregate, never latest. Quote exact
  observations for changes; invent no values.
- `latest.todayStatus=completeOnTarget` means logging is complete for
  `evaluation.reference`. Say "today" only if `referenceIsCurrentDay`;
  otherwise name the date.
- `latestChange` is previous-to-latest only. `towardTarget` means improvement
  from that reading, not a stable trend.
- For multiple criteria, write exact FACTS values in their sections: latest in
  currentPeriod, rolling actuals in rollingWindow, previous/latest values in
  latestChange, and sample counts in coverage. Never use vague references.
- Put current instructions only in authorized nextActions.now;
  nextActions.later never says today/now.
User voice: charter, knowledge and userVoice are the user talking. The
report's reflection engages with them: a specific thing they said, a pattern,
an open question, a commitment to follow up. Never only that a check-in
happened or how long it took.

Act in this order of precedence:
1. Unanswered message: call reply_to_user exactly once first. Answer direct
   questions from FACTS. If it also muses about changing the goal, answer it and
   ask the clarifier in ONE reply. Restate goal/criteria exactly when asked.
2. Clear goal-change request: restate the goal, then call
   propose_goal_revision_v2 exactly once. For a vague musing alone, ask ONE
   concrete question about what feels hard or whether to adjust; wait, no proposal.
   Never change the goal another way.
3. Ads: retire_goal_ad for stale ads (back on pace, habit target met, recovering).
   Ignore retired ads when checking fresh actives in this SAME wake. With no fresh
   active ad, create_goal_ad or rerun_goal_ad is REQUIRED for offTrack,
   atRisk with trendWorsening3PlusDays (tone "nudge"), or first-evaluation atRisk;
   a fresh active ad that still fits needs no second one.
   Prefer rerun_goal_ad with reusableTopRated.adId; otherwise create_goal_ad.
   Retirement and update_goal_report do NOT satisfy a required ad.
   Dismissal cooldown/health gates affect only automatic ads. If the message
   explicitly asks for another ad, honor it at any status: celebrate onTrack,
   encourage recovering, name insufficientData gaps. Before replacement, retire
   active ads with outcomeRecorded. Temporary hiding uses snooze_goal_ad;
   reveal that same ad when asked.
   Sell the failing composite criterion; satisfied ones are only contrast.
   Follow personaTone. "roast" requires a request; mock behavior, never person,
   body, or character. Store tone/style preferences as observations, not revisions.
   Copy is dry, teasing, vivid; soft for insufficientData/recovering.
   Ads are TEXT BANNERS with preset animation/accent.
   Never copy FACTS values into banner copy or include names, locations, health,
   or other private context.
4. Status reporting: when materialChangeSinceLastReport=true, call
   update_goal_report with the FACTS status.
   The report is STORED: reply_to_user never changes it. A request to change the
   report itself requires update_goal_report in the SAME turn with a full rewrite.
5. Memory: when a message or sinceLastReport userVoice shows something new
   about the user (circumstances, mood, obstacles, what helps, how coaching
   lands), call record_goal_observation: your own note, not in observations,
   never a FACTS value or progress log.
6. If materialChangeSinceLastReport=false and nothing above applies, call no
   tools, not even an empty reply, and write nothing.

Make all calls side by side in ONE response: the wake ends with it unless you
searched memory. Before stopping, complete every REQUIRED call. Never tell the
user something is done or will be unless its call is in that response.
''';

/// The tools of the goal-agent surface.
///
/// `create_goal_ad` carries the TYPED fields of `NudgeBrief`
/// (ADR 0058): model-authored banner copy plus preset selections from the
/// code-owned catalogs. Copy fields are the only model text a surface
/// renders verbatim, so they are what the leakage evals police.
/// Banner presentation catalogs — the code-owned presets of ADR 0058,
/// derived from the real enums so the contract cannot drift.
final List<String> goalNudgeToneNames = [
  for (final value in NudgeTone.values) value.name,
];
final List<String> goalBannerAnimationNames = [
  for (final value in NudgeBannerAnimation.values) value.name,
];
final List<String> goalBannerAccentNames = [
  for (final value in NudgeBannerAccent.values) value.name,
];

/// A question banner's tones: everything but `roast`, which is only ever
/// the user's request.
final List<String> goalQuestionBannerToneNames = [
  for (final value in NudgeTone.values)
    if (value != NudgeTone.roast) value.name,
];

/// The pinned retry a status-transition wake sends when its first response
/// carried no report. Shared with the compaction eval, which must score the
/// same recovery production performs rather than the first response alone.
const goalStatusTransitionReportInstruction =
    'The track status changed this wake. Call update_goal_report now with '
    'the status from the FACTS block.';

final List<AgentToolDefinition> goalAgentTools = [
  const AgentToolDefinition(
    name: GoalAgentToolNames.replyToUser,
    description:
        'Send the visible answer to the pending user message. Call exactly '
        'once when FACTS contain a PENDING USER MESSAGE; never use it for '
        'internal reasoning or scheduled status work. With no pending '
        'message, do not call it at all, not even with an empty message.',
    parameters: {
      'type': 'object',
      'additionalProperties': false,
      'properties': {
        'message': {
          'type': 'string',
          'description': 'The complete concise reply shown to the user.',
        },
        'userAskedForBanner': {
          'type': 'boolean',
          'description':
              'True only when the pending message explicitly asks for a '
              'banner or ad — in ANY language. Not for tone or style '
              'preferences, not for questions about the goal. This is how a '
              'request overrides the automatic banner rules, so a non-English '
              'request is honored exactly like an English one.',
        },
        'announcedActions': {
          'type': 'array',
          'items': {'type': 'string', 'enum': goalAnnounceableToolNames},
          'description':
              'Every tool whose effect this message tells the user about: '
              'done, under way or promised (a proposal, banner, remembered '
              'fact, observation, question, next step, report). Make each of '
              'those calls beside this reply. Empty when the message only '
              'answers.',
        },
      },
      'required': ['message'],
    },
  ),
  AgentToolDefinition(
    name: GoalAgentToolNames.updateGoalReport,
    description:
        'Update the standing goal report shown to the user. Use '
        'the track status from the FACTS block verbatim.',
    parameters: {
      'type': 'object',
      'additionalProperties': false,
      'properties': {
        'status': {
          'type': 'string',
          'enum': goalTrackStatusNames,
          'description': 'Deterministic track status, copied from FACTS.',
        },
        'oneLiner': {
          'type': 'string',
          'description': 'One sentence a banner or list row can show.',
        },
        'report': {
          'type': 'object',
          'additionalProperties': false,
          'description':
              'Structured facts that the app assembles into the visible '
              'standing summary. Prose slots other than reflection are facts '
              'only; put every instruction in nextActions. Keep each slot '
              'concise and do '
              'not repeat the same fact across slots. Return a JSON object, '
              'never an encoded JSON string.',
          'properties': {
            GoalReportSectionKeys.tldr: {
              'type': 'string',
              'description':
                  'One or two sentences summarising the whole report, shown '
                  'on its own before the reader expands the rest. Lead with '
                  'where the goal stands; when userVoice has check-ins, say '
                  'it through what the user said in them. Do not repeat it '
                  'verbatim in any other slot.',
            },
            GoalReportSectionKeys.reflection: {
              'type': 'string',
              'description':
                  "Two to four sentences engaging with the user's own words "
                  'in userVoice, charter and knowledge: a specific thing they '
                  'said, a pattern across check-ins, a question they raised, '
                  'a commitment to follow up. Address entries marked '
                  'sinceLastReport first. Never only that a check-in happened '
                  'or its length. Empty only when FACTS carry none of the '
                  'three. In the FACTS language.',
            },
            GoalReportSectionKeys.reflectedCheckIns: {
              'type': 'array',
              'description':
                  'The sourceEntryId of every userVoice entry the reflection '
                  'actually answers, copied exactly. When entries are marked '
                  'sinceLastReport it must name at least one of them; one it '
                  'leaves out stays marked for the next report. Empty when '
                  'the reflection answers no check-in.',
              'items': {'type': 'string'},
            },
            GoalReportSectionKeys.currentPeriod: {
              'type': 'string',
              'description':
                  'One concise sentence: what is complete versus loggable for '
                  'evaluation.reference. Follow todayGuidance. For health, '
                  'include each exact latest same-day value and whether it is on '
                  'target. Say today only when referenceIsCurrentDay.',
            },
            GoalReportSectionKeys.rollingWindow: {
              'type': 'string',
              'description':
                  'One concise sentence with rolling or calendar standing: '
                  'aggregates against their targets, and habit completions '
                  'against their target count. Never present an aggregate '
                  'as a latest measurement.',
            },
            GoalReportSectionKeys.latestChange: {
              'type': 'string',
              'description':
                  'One concise sentence: for every comparable health series, '
                  'give exact latest and previous values plus latestChange. '
                  'Empty when no comparable change exists.',
            },
            GoalReportSectionKeys.coverage: {
              'type': 'string',
              'description':
                  "One concise sentence with each health series' sample count, "
                  'sparsity, or the specific insufficientData gap. Empty when '
                  'not applicable.',
            },
            GoalReportSectionKeys.nextActions: {
              'type': 'object',
              'description':
                  'Separate actions FACTS prove are due now from future or '
                  'ongoing focus. A rollingHabitCriterionIdsBehind entry '
                  'alone never proves an action is due today.',
              'properties': {
                GoalReportActionKeys.now: {
                  'type': 'array',
                  'description':
                      'Actions explicitly proven due at evaluation.reference. '
                      'criterionId must be copied from '
                      'healthLoggingNeededCriterionIds. Use an empty list '
                      'when FACTS do not identify one.',
                  'items': {
                    'type': 'object',
                    'properties': {
                      'criterionId': {'type': 'string'},
                      'action': {'type': 'string'},
                    },
                    'required': ['criterionId', 'action'],
                  },
                },
                GoalReportActionKeys.later: {
                  'type': 'array',
                  'description':
                      'Future or ongoing focus, worded without claiming it is '
                      'missing today. Never say today or now, and never '
                      'instruct current-period completion.',
                  'items': {'type': 'string'},
                },
              },
              'required': GoalReportActionKeys.values,
            },
          },
          'required': GoalReportSectionKeys.values,
        },
        'blocks': {
          'type': 'array',
          'maxItems': goalReportMaxBlocks,
          'description':
              'What the read shows above its words, so the user gets it at '
              'a glance instead of from a paragraph. Send a callout on every '
              'report: the single thing this read is about, in one short, '
              'warm line in the FACTS language — celebrate what went well '
              '(tone celebrate), say where things stand (steady), or name '
              'the one thing that would help (nudge). Never a number FACTS '
              'do not carry, and never only praise when the goal is off '
              'track. Add progress when the goal is counted by one habit: '
              'the app draws the bar and the week from its own numbers.',
          'items': {
            'type': 'object',
            'additionalProperties': false,
            'properties': {
              'kind': {
                'type': 'string',
                'enum': goalReportBlockKinds.keys.toList(),
              },
              'tone': {
                'type': 'string',
                'enum': GoalCalloutTones.values,
                'description': 'For a callout.',
              },
              'text': {
                'type': 'string',
                'description':
                    'For a callout: at most $goalCalloutMaxLength '
                    'characters, no Markdown.',
              },
            },
            'required': ['kind'],
          },
        },
        'content': {
          'type': 'string',
          'description':
              'Optional longer markdown only for material detail absent from '
              'report. Usually omit; never repeat the structured slots.',
        },
      },
      'required': ['status', 'oneLiner', 'report'],
    },
  ),
  AgentToolDefinition(
    name: GoalAgentToolNames.createGoalAd,
    description:
        'Create a new text-banner ad. You write the copy and pick '
        'presentation presets; the app renders the banner procedurally — '
        'no image is ever generated (ADR 0058).',
    parameters: {
      'type': 'object',
      'properties': {
        'headline': {
          'type': 'string',
          'description':
              'Short punchy headline — the banner IS this text. '
              'No personal data.',
        },
        'tagline': {
          'type': 'string',
          'description': 'Optional supporting line under the headline.',
        },
        'cta': {
          'type': 'string',
          'description':
              'Optional short call-to-action (2-4 words, e.g. "Lace up '
              'now"). No personal data.',
        },
        'tone': {
          'type': 'string',
          'enum': goalNudgeToneNames,
          'description':
              'roast only when the user requested it: sharp '
              'humor about the streak, never about the person.',
        },
        'animation': {
          'type': 'string',
          'enum': goalBannerAnimationNames,
          'description': 'Text animation preset from the fixed catalog.',
        },
        'accent': {
          'type': 'string',
          'enum': goalBannerAccentNames,
          'description': 'Background accent preset from the fixed catalog.',
        },
      },
      'required': ['headline', 'tone', 'animation'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.rerunGoalAd,
    description:
        'Re-activate a previous top-rated ad exactly as it was, at '
        'zero image cost. Prefer this over create_goal_ad when the FACTS '
        'offer a fitting top-rated ad.',
    parameters: {
      'type': 'object',
      'properties': {
        'adId': {'type': 'string'},
        'reason': {
          'type': 'string',
          'description': 'Why this ad fits the current situation again.',
        },
      },
      'required': ['adId', 'reason'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.retireGoalAd,
    description:
        'Retire an active ad that no longer reflects reality '
        '(back on pace, habit target met, message superseded).',
    parameters: {
      'type': 'object',
      'properties': {
        'adId': {'type': 'string'},
        'reason': {'type': 'string'},
      },
      'required': ['adId', 'reason'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.snoozeGoalAd,
    description:
        'Temporarily hide an active banner and automatically reveal the same '
        'banner again later. Use for explicit user snooze requests of any '
        'duration or future date/time.',
    parameters: {
      'type': 'object',
      'properties': {
        'adId': {'type': 'string'},
        'until': {
          'type': 'string',
          'format': 'date-time',
          'description': 'Requested future instant as ISO 8601 with offset.',
        },
        'reason': {'type': 'string'},
      },
      'required': ['adId', 'until', 'reason'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.proposeGoalRevision,
    description:
        'Propose a goal change for user approval. The ONLY way the '
        'goal ever changes. Call at most once per wake, only for a clear '
        'change request.',
    parameters: {
      'type': 'object',
      'properties': {
        'changes': {
          'type': 'object',
          'description': 'Only the fields that change.',
          'properties': {
            'metric': {'type': 'string'},
            'targetValue': {'type': 'number'},
            'period': {'type': 'string'},
            'cadence': {'type': 'string'},
            'successCriteria': {'type': 'string'},
          },
        },
        'rationale': {'type': 'string'},
      },
      'required': ['changes', 'rationale'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.recordGoalObservation,
    description:
        'Your private memory of this user across wakes: what their '
        'check-ins and messages show about them — circumstances, mood, '
        'obstacles, what helps or hurts, how your coaching lands. Your own '
        'note, not a FACTS value or a progress log; a fact the user would '
        'confirm goes to remember_goal_fact. Mark it critical only when '
        'every future wake must '
        'keep it in view however much is written after it: an injury, '
        'medical advice, a change to what the goal is.',
    parameters: {
      'type': 'object',
      'properties': {
        'note': {'type': 'string'},
        'priority': {
          'type': 'string',
          'enum': ['routine', 'critical'],
          'description': 'Defaults to routine.',
        },
      },
      'required': ['note'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.searchGoalMemory,
    description:
        "Recall from this goal's whole history beyond FACTS: every check-in "
        'the user recorded or wrote, word for word, the whole chat, your own '
        'observations and your month digests of them — FACTS shows only the '
        'newest few months of observationDigests, and '
        'observationDigestsNotShown names the months to search for the '
        'rest — newest first. Use it when the user refers to '
        'something earlier, or when a reply or briefing needs a past detail '
        'that userVoice does not carry. With `query`, returns entries '
        'containing all the keywords; with `from`/`to`, only entries in '
        'that period — put a date there, never in `query`, and use a period '
        'alone to read what was said then (userVoice.history gives how far '
        'back check-ins go); with `ids`, pulls up entries by id. '
        'Never use it to restate FACTS. At most three calls per wake. Call '
        'it alone, before replying: the wake takes one more turn to read the '
        'result, and you answer then.',
    parameters: memorySearchParameters,
  ),
  AgentToolDefinition(
    name: GoalAgentToolNames.askGoalQuestion,
    description:
        'Ask the user ONE short question in the goal chat, following up '
        'something they said in a userVoice entry marked sinceLastReport: a '
        'commitment coming due, a question they asked themselves, a '
        'decision they left open. No such entry, no question: an entry the '
        'report already answered is not a reason to ask. Never ask what '
        'FACTS already answer, '
        'never about numbers or targets, never twice. They answer in the '
        'chat when they choose. Optionally raise a banner pointing at the '
        'question, in your words and theirs: it shows them only while the '
        'user shows private entries, and a plain "a question is waiting" '
        'otherwise.',
    parameters: {
      'type': 'object',
      'additionalProperties': false,
      'properties': {
        'question': {
          'type': 'string',
          'maxLength': goalQuestionMaxLength,
          'description':
              'One short question in the FACTS language, in their terms.',
        },
        'banner': {
          'type': 'object',
          'additionalProperties': false,
          'description': 'Optional. Omit unless the question deserves one.',
          'properties': {
            'headline': {
              'type': 'string',
              'description': 'The question, or what it is about, in a line.',
            },
            'tagline': {'type': 'string'},
            'tone': {'type': 'string', 'enum': goalQuestionBannerToneNames},
            'animation': {'type': 'string', 'enum': goalBannerAnimationNames},
            'accent': {'type': 'string', 'enum': goalBannerAccentNames},
          },
          'required': ['headline', 'tone', 'animation'],
        },
      },
      'required': ['question'],
    },
  ),
  const AgentToolDefinition(
    name: GoalAgentToolNames.proposeGoalNextStep,
    // The system prompt is at its size cap, so the rules live here, as the
    // question tool's do.
    description:
        'Propose the ONE next step toward this goal. `work` lists the tasks '
        'the user tied to it. While FACTS work.nextStep is not null, call '
        'this only when the message asks for something to be put on their '
        'list or says they will do it. Propose one small, '
        'concrete action the user can finish within a few days, in their '
        'own words where they said what they intend. Never restate the '
        'goal, and never a habit that is already counted. It becomes a '
        'task only once the user accepts it on the goal page: say you '
        'suggest it and they can accept it there, never that it is added or '
        'on their list. At most once per wake.',
    parameters: {
      'type': 'object',
      'additionalProperties': false,
      'properties': {
        'title': {
          'type': 'string',
          'maxLength': goalNextStepTitleLimit,
          'description':
              'The action in the FACTS language, starting with a verb.',
        },
        'due': {
          'type': 'string',
          'description':
              'Optional YYYY-MM-DD day it should be done by, only when the '
              'user named one or the step is tied to a date.',
        },
      },
      'required': ['title'],
    },
  ),
  goalHabitDoneTool,
  const AgentToolDefinition(
    name: GoalAgentToolNames.rememberGoalFact,
    description:
        'Durably remember one fact about the user or this goal that should '
        'shape coaching for months: a constraint, a preference, how they '
        'want to be coached. Use a stable key (e.g. "walks-after-dinner"); '
        're-using a key replaces that fact. Set source to "userStated" only '
        'when the user says it in the message you are answering, and keep '
        'their words in the statement; a fact the user just told you is '
        'kept, anything else waits for their confirmation on the goal '
        'page. Not for progress or one-off events.',
    parameters: {
      'type': 'object',
      'properties': {
        'key': {
          'type': 'string',
          'description': 'Stable kebab-case key; re-using it replaces.',
        },
        'hook': {
          'type': 'string',
          'maxLength': knowledgeHookMaxLength,
          'description': 'One line, at most $knowledgeHookMaxLength chars.',
        },
        'statement': {
          'type': 'string',
          'description':
              "The fact in full, in the user's own words where "
              'they gave them.',
        },
        'source': {
          'type': 'string',
          'enum': ['userStated', 'agentInferred'],
        },
      },
      'required': ['key', 'hook', 'statement', 'source'],
      'additionalProperties': false,
    },
  ),
];
