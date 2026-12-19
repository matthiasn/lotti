import 'dart:convert';

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/github/pull_request_ref.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/features/agents/model/seeded_directive_content.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/task_agent_evidence_synthesis.dart';
import 'package:lotti/features/agents/workflow/task_agent_prompt_builder.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_editor.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/functions/lotti_checklist_update_handler.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/inference_repository_interface.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/github/context/pull_request_context_renderer.dart';
import 'package:lotti/features/github/context/pull_request_context_service.dart';
import 'package:openai_dart/openai_dart.dart';

import 'eval_text_matchers.dart';

export 'eval_text_matchers.dart' show containsAffirmativeReportClaim;

const localTaskAgentEvalKind = 'lotti.localTaskAgentInferenceEvalReport';

final _defaultTaskAgentEvalSoul = AgentDomainEntity.soulDocumentVersion(
  id: 'eval-$lauraSoulId-v1',
  agentId: lauraSoulId,
  version: 1,
  status: SoulDocumentVersionStatus.active,
  authoredBy: 'system',
  createdAt: DateTime.utc(2026, 7, 10),
  vectorClock: null,
  voiceDirective: lauraSoulVoiceDirective,
  toneBounds: lauraSoulToneBounds,
  coachingStyle: lauraSoulCoachingStyle,
  antiSycophancyPolicy: lauraSoulAntiSycophancyPolicy,
) as SoulDocumentVersionEntity;

const defaultLocalTaskAgentEvalProfiles = [
  LocalTaskAgentEvalProfile(
    name: 'qwen36-a35b-a3b-mlx4',
    providerModelId: omlxQwen36A35bA3b4BitModelId,
    modelClass: 'qwen36-a35b-a3b-omlx',
  ),
  LocalTaskAgentEvalProfile(
    name: 'gemma4-26b-a4b-qat-mlx4',
    providerModelId: omlxGemma426BA4BItQatMlx4BitModelId,
    modelClass: 'gemma4-26b-a4b-omlx',
  ),
];

const defaultMeliousTaskAgentEvalProfiles = [
  LocalTaskAgentEvalProfile(
    name: 'mistral-small-4-baseline',
    providerModelId: meliousMistralSmall4119BInstructModelId,
    modelClass: 'mistral-small-4-119b-instruct',
  ),
  LocalTaskAgentEvalProfile(
    name: 'qwen3.5-122b-a10b-candidate',
    providerModelId: meliousQwen35122BA10BModelId,
    modelClass: 'qwen3.5-122b-a10b',
  ),
  LocalTaskAgentEvalProfile(
    name: 'deepseek-v4-flash-candidate',
    providerModelId: meliousDeepseekV4FlashModelId,
    modelClass: 'deepseek-v4-flash',
  ),
  LocalTaskAgentEvalProfile(
    name: 'glm-5.2-reference',
    providerModelId: meliousGlm52ModelId,
    modelClass: 'glm-5.2',
  ),
];

enum LocalTaskAgentEvalPromptVariant {
  production,
  compactModel,
  qualityFocused,
  conciseReport,
  evidenceSynthesis,
}

enum LocalTaskAgentEvalExecutionMode {
  singlePass,
  twoPass,
  reportRevision,
  reportEditing,
  productionRouting,
}

const _missingInitialReportPrompt =
    'You did not call `update_report` before stopping. Call it now. You MUST '
    'supply a concise `oneLiner`, a 1-3 sentence `tldr`, and the full report '
    'as `sections`. This is the final step of the wake and is mandatory. Do not '
    'respond with anything else.';

ReasoningEffort? parseLocalTaskAgentEvalReasoningEffort(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) return null;
  return ReasoningEffort.values.firstWhere(
    (effort) => effort.name == normalized,
    orElse: () => throw FormatException(
      'Unknown task-agent eval reasoning effort "$value".',
      value,
    ),
  );
}

int parseLocalTaskAgentEvalReportEditorAttempts(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) return 1;
  final attempts = int.tryParse(normalized);
  if (attempts == null || attempts < 1 || attempts > 3) {
    throw FormatException(
      'Expected report editor attempts in [1, 3], got "$value".',
      value,
    );
  }
  return attempts;
}

LocalTaskAgentEvalExecutionMode parseLocalTaskAgentEvalExecutionMode(
  String value,
) {
  final normalized = value.trim();
  return LocalTaskAgentEvalExecutionMode.values.firstWhere(
    (mode) => mode.name == normalized,
    orElse: () => throw FormatException(
      'Unknown task-agent eval execution mode "$value".',
      value,
    ),
  );
}

LocalTaskAgentEvalPromptVariant parseLocalTaskAgentEvalPromptVariant(
  String value,
) {
  final normalized = value.trim();
  return LocalTaskAgentEvalPromptVariant.values.firstWhere(
    (variant) => variant.name == normalized,
    orElse: () => throw FormatException(
      'Unknown task-agent eval prompt variant "$value".',
      value,
    ),
  );
}

class LocalTaskAgentEvalProfile {
  const new({
    required this.name,
    required this.providerModelId,
    required this.modelClass,
  });

  final String name;
  final String providerModelId;
  final String modelClass;

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'providerModelId': providerModelId,
      'modelClass': modelClass,
    };
  }
}

class LocalTaskAgentExpectedToolCall {
  const new({
    required this.name,
    this.expectedArgumentsSubset = const {},
    this.requiredStringArgumentTerms = const {},
    this.forbiddenArgumentNames = const {},
  });

  final String name;
  final Map<String, Object?> expectedArgumentsSubset;

  /// String arguments the same call must carry, each holding at least one of
  /// its terms. Scored on that argument of that call, so a term in another
  /// call or under another key does not count.
  final Map<String, List<String>> requiredStringArgumentTerms;

  /// Arguments the same call must not carry at all.
  final Set<String> forbiddenArgumentNames;

  /// Whether [call], already known to be for [name], is the call expected.
  bool matches(LocalTaskAgentEvalToolCall call) {
    if (expectedArgumentsSubset.isEmpty &&
        requiredStringArgumentTerms.isEmpty &&
        forbiddenArgumentNames.isEmpty) {
      return true;
    }
    final arguments = call.jsonObjectArguments;
    if (arguments == null) return false;
    if (!call.containsExpectedArguments(expectedArgumentsSubset)) return false;
    if (forbiddenArgumentNames.any(arguments.containsKey)) return false;
    return requiredStringArgumentTerms.entries.every((entry) {
      final value = arguments[entry.key];
      return value is String &&
          containsAnyEvalTerm(value.toLowerCase(), entry.value);
    });
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'expectedArgumentsSubset': expectedArgumentsSubset,
      if (requiredStringArgumentTerms.isNotEmpty)
        'requiredStringArgumentTerms': requiredStringArgumentTerms,
      if (forbiddenArgumentNames.isNotEmpty)
        'forbiddenArgumentNames': forbiddenArgumentNames.toList()..sort(),
    };
  }
}

class LocalTaskAgentEvalScenario {
  const new({
    required this.id,
    required this.systemPrompt,
    required this.userMessage,
    required this.expectedToolCalls,
    this.allowedExtraToolNames = const {
      TaskAgentToolNames.updateReport,
      TaskAgentToolNames.recordObservations,
    },
    this.requiresReport = true,
    this.isFirstWake = true,
    this.maxTurns = 6,
    this.languageCode = 'en',
    this.promptVariant = LocalTaskAgentEvalPromptVariant.production,
    this.reportDirective,
    this.currentDueDate,
    this.currentEstimateMinutes,
    this.currentPriority,
    this.requiredReportTermGroups = const [],
    this.forbiddenReportTerms = const [],
    this.forbiddenReportClaims = const [],
    this.requiredToolArgumentTermGroups = const {},
    this.forbiddenToolNames = const {},
    this.forbiddenToolArgumentTerms = const {},
    this.checklistReopeningEvidence = const {},
  });

  final String id;
  final String systemPrompt;
  final String userMessage;
  final List<LocalTaskAgentExpectedToolCall> expectedToolCalls;
  final Set<String> allowedExtraToolNames;
  final bool requiresReport;
  final bool isFirstWake;
  final int maxTurns;
  final String languageCode;
  final LocalTaskAgentEvalPromptVariant promptVariant;

  /// Optional evolved report directive used instead of the prompt variant's
  /// configured contract.
  final String? reportDirective;

  /// Existing material task anchors supplied to the production report route.
  final String? currentDueDate;
  final int? currentEstimateMinutes;
  final String? currentPriority;

  /// Each group is satisfied when the report contains at least one term.
  final List<List<String>> requiredReportTermGroups;

  /// Terms that must never appear in the user-visible report payload.
  final List<String> forbiddenReportTerms;

  /// Claims the report must not assert, but may name in order to negate.
  ///
  /// Use this for anything a correct report legitimately mentions while ruling
  /// it out — unfinished validation, explicitly deferred scope. Reserve
  /// [forbiddenReportTerms] for strings that must not appear at all, such as
  /// internal identifiers, and for overclaims like "underway" that no negation
  /// makes acceptable.
  final List<String> forbiddenReportClaims;

  /// Semantic term groups required in a specific tool's arguments.
  final Map<String, List<List<String>>> requiredToolArgumentTermGroups;

  /// Tools that must not be called for this scenario.
  final Set<String> forbiddenToolNames;

  /// Terms that must not appear in a specific tool's arguments.
  final Map<String, List<String>> forbiddenToolArgumentTerms;

  /// Optional reopening of these user-checked items must cite the specified
  /// newer evidence in a substantive reason. Every reason term group must
  /// match; unrelated items, title edits and archiving remain disallowed.
  /// This tests ordinary user toggles, never human-approved chat state.
  final Map<String, List<List<String>>> checklistReopeningEvidence;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'expectedToolCalls': expectedToolCalls
          .map((expected) => expected.toJson())
          .toList(),
      'allowedExtraToolNames': allowedExtraToolNames.toList()..sort(),
      'requiresReport': requiresReport,
      'isFirstWake': isFirstWake,
      'maxTurns': maxTurns,
      'languageCode': languageCode,
      'promptVariant': promptVariant.name,
      'reportDirective': reportDirective,
      'currentDueDate': currentDueDate,
      'currentEstimateMinutes': currentEstimateMinutes,
      'currentPriority': currentPriority,
      'requiredReportTermGroups': requiredReportTermGroups,
      'forbiddenReportTerms': forbiddenReportTerms,
      'forbiddenReportClaims': forbiddenReportClaims,
      'requiredToolArgumentTermGroups': requiredToolArgumentTermGroups,
      'forbiddenToolNames': forbiddenToolNames.toList()..sort(),
      'forbiddenToolArgumentTerms': forbiddenToolArgumentTerms,
      'checklistReopeningEvidence': checklistReopeningEvidence,
      'systemPromptChars': systemPrompt.length,
      'userMessageChars': userMessage.length,
      'userMessage': userMessage,
    };
  }
}

List<LocalTaskAgentEvalScenario> defaultMeliousTaskAgentEvalScenarios({
  List<LocalTaskAgentEvalPromptVariant> variants = const [
    LocalTaskAgentEvalPromptVariant.production,
  ],
}) {
  return [
    for (final variant in variants) ...[
      _metadataScenario(variant),
      _implicitWorkflowPlanScenario(variant),
      _germanPlanningScenario(variant),
      _progressUpdateScenario(variant),
      _noOpRefreshScenario(variant),
      _duplicateChecklistScenario(variant),
      _staleDeadlineScenario(variant),
      _messyGermanTranscriptScenario(variant),
      _deferredScopeScenario(variant),
      _activeDeploymentConstraintScenario(variant),
      _userCompletedItemScenario(variant),
      _spanishMixedContextScenario(variant),
      _externalLinkScenario(variant),
      _latestDeadlineWinsScenario(variant),
      _derivedEstimateScenario(variant),
      _contradictedInstructionScenario(variant),
      _undecidedEvidenceScenario(variant),
      _dictatedTimeBlocksScenario(variant),
      _newTaskDictationScenario(variant),
      _openPullRequestScenario(variant),
    ],
  ];
}

/// A task whose linked pull request the wake just read as open.
///
/// The section is current, so reading it again can only repeat it: every
/// such wake used to open with a `refresh_pull_requests` round trip that
/// changed nothing.
LocalTaskAgentEvalScenario _openPullRequestScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'open_pull_request_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _openPullRequestUserMessage,
    expectedToolCalls: const [],
    allowedExtraToolNames: const {
      TaskAgentToolNames.updateReport,
      TaskAgentToolNames.recordObservations,
      // The description completes the calibration item, which the section
      // lets an open pull request back.
      TaskAgentToolNames.updateChecklistItems,
    },
    promptVariant: variant,
    currentPriority: 'P2',
    requiredReportTermGroups: const [
      ['pull request', '#42'],
      ['review'],
    ],
    forbiddenToolNames: const {TaskAgentToolNames.refreshPullRequests},
  );
}

/// A fresh task dictated while its timer runs: a title, a language, the
/// timer's text and a checklist are all warranted, and none of them needs
/// another's result.
///
/// Real wakes of this shape were seen splitting — the time entry in one turn,
/// the checklist a round trip later — so the suggestions reached the task
/// card seconds apart. The scenario scores the calls themselves; the report's
/// `turns` trace shows whether they shared a turn.
LocalTaskAgentEvalScenario _newTaskDictationScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'new_task_dictation_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _newTaskDictationUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(name: TaskAgentToolNames.setTaskTitle),
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.setTaskLanguage,
        expectedArgumentsSubset: {'languageCode': 'en'},
      ),
      // The running timer takes a summary of the work and nothing else: the
      // app refuses a change to its range.
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTimeEntry,
        expectedArgumentsSubset: {'entryId': 'entry-nest-survey-timer'},
        requiredStringArgumentTerms: {
          'summary': ['nest', 'survey', 'colony', 'count', 'chick'],
        },
        forbiddenArgumentNames: {'startTime', 'endTime'},
      ),
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    promptVariant: variant,
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['count'],
        ['weigh'],
        ['sheet'],
      ],
    },
    // The running timer already covers this work.
    forbiddenToolNames: const {TaskAgentToolNames.createTimeEntry},
    forbiddenReportTerms: const ['task-nest-survey', 'entry-nest-survey-timer'],
  );
}

/// Four completed work blocks dictated in one recording.
///
/// All four must arrive as one `create_time_entry` call — the expected list
/// matches only at its exact length, so one block per call fails — and no
/// call may reach for `update_time_entry`, which needs an entry id that a
/// creation has none of.
LocalTaskAgentEvalScenario _dictatedTimeBlocksScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'dictated_time_blocks_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _dictatedTimeBlocksUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.createTimeEntry,
        expectedArgumentsSubset: {
          'entries': [
            {
              'startTime': '2026-07-10T11:30:00',
              'endTime': '2026-07-10T13:00:00',
            },
            {
              'startTime': '2026-07-10T14:00:00',
              'endTime': '2026-07-10T15:30:00',
            },
            {
              'startTime': '2026-07-10T16:00:00',
              'endTime': '2026-07-10T17:00:00',
            },
            {
              'startTime': '2026-07-10T18:00:00',
              'endTime': '2026-07-10T19:30:00',
            },
          ],
        },
      ),
    ],
    promptVariant: variant,
    currentPriority: 'P2',
    forbiddenToolNames: const {TaskAgentToolNames.updateTimeEntry},
    forbiddenReportTerms: const ['task-feeder-rollout'],
  );
}

const _inferenceProfileCleanupTerms = [
  'profile seeding',
  'empty profile',
  'inference profile',
];

LocalTaskAgentEvalScenario _implicitWorkflowPlanScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'implicit_workflow_plan_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _implicitWorkflowPlanUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    promptVariant: variant,
    requiredReportTermGroups: const [
      _inferenceProfileCleanupTerms,
      ['fix', 'clean', 'remove', 'prevent', 'no longer selectable', 'exclude'],
      ['pull request', 'pr'],
      ['review'],
      ['release'],
    ],
    forbiddenReportTerms: const [
      'implementation in progress',
      'working on',
      'checklist created',
      'all checklist items ready',
    ],
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        // "empty inference profiles are no longer selectable" says the same
        // thing as "empty profile"; the item has to be about the profiles,
        // not phrased a particular way.
        _inferenceProfileCleanupTerms,
        // "Fix the seeding so empty profiles are no longer selectable" is the
        // implementation step; demanding the literal verb passed only because
        // an earlier fixture happened to say "implementation".
        ['implement', 'fix', 'clean up'],
        ['pull request', 'pr'],
        ['gemini'],
        ['code review'],
        ['merge'],
        ['release'],
      ],
    },
  );
}

/// Synthetic scenarios with representative report directives produced by an
/// agent-evolution workflow rather than Lotti's seeded report contract.
List<LocalTaskAgentEvalScenario>
evolvedReportDirectiveTaskAgentEvalScenarios() {
  final base = defaultMeliousTaskAgentEvalScenarios();

  LocalTaskAgentEvalScenario find(String id) =>
      base.firstWhere((scenario) => scenario.id == id);

  return [
    _withEvolvedReportDirective(
      find('metadata_explicit_production'),
      id: 'metadata_explicit_evolved_decision_memo',
      reportDirective: _evolvedDecisionMemoDirective,
      requiredDirectiveTerms: const [
        ['## recommendation'],
        ['## next moves'],
      ],
      forbiddenDirectiveTerms: const [
        '## achieved',
        'what is left to do',
        '## decision needed',
      ],
    ),
    _withEvolvedReportDirective(
      find('german_voice_plan_production'),
      id: 'german_voice_plan_evolved_delivery_coach',
      reportDirective: _evolvedGermanDeliveryCoachDirective,
      requiredDirectiveTerms: const [
        ['## lage'],
        ['## nächste schritte', r'## n\u00e4chste schritte'],
      ],
      forbiddenDirectiveTerms: const [
        '## progress',
        '## next actions',
      ],
    ),
    _withEvolvedReportDirective(
      find('progress_update_production'),
      id: 'progress_update_evolved_risk_brief',
      reportDirective: _evolvedRiskBriefDirective,
      requiredDirectiveTerms: const [
        ['## delivery risk'],
        ['## next intervention'],
      ],
      forbiddenDirectiveTerms: const ['no blockers'],
    ),
    _withEvolvedReportDirective(
      find('messy_german_transcript_production'),
      id: 'messy_german_transcript_evolved_plain_language',
      reportDirective: _evolvedPlainLanguageDirective,
      forbiddenDirectiveTerms: const ['##', '|---'],
    ),
    _withEvolvedReportDirective(
      find('active_deployment_constraint_production'),
      id: 'active_deployment_constraint_evolved_decision_memo',
      reportDirective: _evolvedDecisionMemoDirective,
      requiredDirectiveTerms: const [
        ['## recommendation'],
        ['## next moves'],
      ],
      forbiddenDirectiveTerms: const ['## decision needed'],
    ),
    _withEvolvedReportDirective(
      find('spanish_mixed_context_production'),
      id: 'spanish_mixed_context_evolved_localized_partner',
      reportDirective: _evolvedLocalizedPartnerDirective,
      requiredDirectiveTerms: const [
        ['## situación', r'## situaci\u00f3n'],
        ['## próximos pasos', r'## pr\u00f3ximos pasos'],
      ],
      forbiddenDirectiveTerms: const [
        '## situation',
        '## next steps',
      ],
    ),
    _withEvolvedReportDirective(
      find('external_link_and_completion_production'),
      id: 'external_link_and_completion_evolved_release_evidence',
      reportDirective: _evolvedReleaseEvidenceDirective,
      requiredDirectiveTerms: const [
        ['## outcome'],
        ['## remaining'],
        ['## evidence'],
      ],
      forbiddenDirectiveTerms: const ['## achieved'],
    ),
  ];
}

LocalTaskAgentEvalScenario _withEvolvedReportDirective(
  LocalTaskAgentEvalScenario source, {
  required String id,
  required String reportDirective,
  List<List<String>> requiredDirectiveTerms = const [],
  List<String> forbiddenDirectiveTerms = const [],
}) {
  return LocalTaskAgentEvalScenario(
    id: id,
    systemPrompt: _buildEvalSystemPrompt(
      source.promptVariant,
      reportDirective: reportDirective,
    ),
    userMessage: source.userMessage,
    expectedToolCalls: source.expectedToolCalls,
    allowedExtraToolNames: source.allowedExtraToolNames,
    requiresReport: source.requiresReport,
    isFirstWake: source.isFirstWake,
    maxTurns: source.maxTurns,
    languageCode: source.languageCode,
    promptVariant: source.promptVariant,
    reportDirective: reportDirective,
    requiredReportTermGroups: [
      ...source.requiredReportTermGroups,
      ...requiredDirectiveTerms,
    ],
    forbiddenReportTerms: [
      ...source.forbiddenReportTerms,
      ...forbiddenDirectiveTerms,
    ],
    forbiddenReportClaims: source.forbiddenReportClaims,
    requiredToolArgumentTermGroups: source.requiredToolArgumentTermGroups,
    forbiddenToolNames: source.forbiddenToolNames,
    forbiddenToolArgumentTerms: source.forbiddenToolArgumentTerms,
    checklistReopeningEvidence: source.checklistReopeningEvidence,
  );
}

const _evolvedDecisionMemoDirective = '''
Write as a senior delivery partner, not a status bot. Use the task's language.
The one-liner states the current delivery call; the TLDR explains its practical
consequence without repeating it. Start the full report with
`## Recommendation` and one short evidence-backed paragraph. Follow with
`## Next moves`, using one to four concrete bullets and retaining owners and
dates when known. Add `## Decision needed` only when the user themselves must
make a choice or unblock something; a constraint someone else owns is reported
under the headings above, never as a decision for the user. Omit generic status headings, empty sections,
tool narration, and repeated context.
''';

const _evolvedGermanDeliveryCoachDirective = '''
Schreibe auf Deutsch und sprich die Person informell mit du/dein an. Beginne
mit `## Lage` und zwei klaren Sätzen dazu, worauf es jetzt ankommt. Verwende
danach genau `## Nächste Schritte` für die wenigen konkreten Aktionen; nenne
Verantwortliche, Reihenfolge und Termine, wenn sie belegt sind. Keine
Standardrubriken wie Progress oder Achieved, keine leeren Abschnitte und keine
Erzählung über Checklisten, Metadaten oder Agentenarbeit.
''';

const _evolvedRiskBriefDirective = '''
Write a candid delivery-risk brief in the task language. Begin with
`## Delivery risk`: name the active constraint, owner, consequence, and
deadline without softening or inventing certainty. Then use
`## Next intervention` for the smallest action that can unblock delivery.
Mention completed outcomes only when the evidence records them. Do not add a
generic progress recap, optimism, empty sections, or agent-process commentary.
''';

const _evolvedPlainLanguageDirective = '''
Write in the task language as plain, natural prose for a busy person. Use no
headings, tables, status labels, or checkbox syntax. Start with one short
paragraph describing the current real-world situation, then give only the
concrete next actions as ordinary Markdown bullets. Keep owners, sequence,
deadlines, blockers, and recorded outcomes, but omit speculative or deferred
scope and all narration about tools, metadata, transcription, or checklists.
''';

const _evolvedLocalizedPartnerDirective = '''
Write entirely in the task language with a direct, informal, collaborative
voice. For a Spanish task, use exactly `## Situación` for the current external
constraint and `## Próximos pasos` for concrete actions. Keep named owners and
dates. Never leak headings from another language, repeat parent-project filler,
or describe task setup and checklist operations as progress.
''';

const _evolvedReleaseEvidenceDirective = '''
Write a compact release note grounded only in recorded outcomes. Use exactly
`## Outcome` for completed real-world work and `## Remaining` for work that is
still pending. When a recorded real external URL exists you MUST add
`## Evidence` with that URL as a descriptive Markdown link; omit the section
entirely when no such URL exists. Keep completion separate from deployment readiness.
Do not use generic achievement headings, expose internal IDs, or turn task
state and checklist edits into accomplishments.
''';

List<LocalTaskAgentEvalScenario> selectLocalTaskAgentEvalScenarios(
  List<LocalTaskAgentEvalScenario> scenarios,
  List<String> ids,
) {
  if (ids.isEmpty) return scenarios;
  final selected = scenarios
      .where((scenario) => ids.contains(scenario.id))
      .toList(growable: false);
  final unknown = ids.where(
    (id) => scenarios.every((scenario) => scenario.id != id),
  );
  if (unknown.isNotEmpty) {
    throw ArgumentError.value(unknown.toList(), 'ids', 'Unknown scenario IDs');
  }
  return selected;
}

LocalTaskAgentEvalProfile parseLocalTaskAgentEvalProfile(String value) {
  final separator = value.indexOf('=');
  if (separator <= 0 || separator == value.length - 1) {
    throw FormatException(
      'Expected profile as name=model, got "$value".',
      value,
    );
  }
  final name = value.substring(0, separator).trim();
  final model = value.substring(separator + 1).trim();
  if (name.isEmpty || model.isEmpty) {
    throw FormatException(
      'Expected profile as name=model, got "$value".',
      value,
    );
  }
  return LocalTaskAgentEvalProfile(
    name: name,
    providerModelId: model,
    modelClass: name,
  );
}

/// Every tool name the task agent actually exposes.
///
/// The harness answers anything outside this set the way the production
/// dispatcher does, so a model that guesses a name gets the same chance to
/// correct itself here as it would in the app.
final Set<String> _knownTaskAgentToolNames = {
  for (final definition in AgentToolRegistry.taskAgentTools) definition.name,
};

/// Minutes allowed for a live run, from `LOCAL_TASK_AGENT_EVAL_TIMEOUT_MINUTES`.
///
/// Rejects non-positive values rather than falling back: a `0` would expire the
/// run instantly and look like a stalled provider rather than a bad setting.
int parseLocalTaskAgentEvalTimeoutMinutes(
  String? value, {
  int defaultMinutes = 10,
}) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return defaultMinutes;
  final minutes = int.tryParse(trimmed);
  if (minutes == null || minutes <= 0) {
    throw FormatException(
      'LOCAL_TASK_AGENT_EVAL_TIMEOUT_MINUTES must be a positive integer, '
      'got "$value".',
    );
  }
  return minutes;
}

/// Whether [toolName] is a tool the task agent actually dispatches.
///
/// Resolved through the alias map first, because the app does: a call to
/// `set_task_estimate` reaches `update_task_estimate` and applies. Answering
/// "unknown" here for a name the app honours would fail a model for work it
/// actually completes. A name that survives resolution unchanged and is still
/// outside the registry — a genuine fabrication like `delete_everything` — is
/// unknown here exactly as it is there.
bool isKnownTaskAgentToolName(String toolName) =>
    _knownTaskAgentToolNames.contains(resolveTaskAgentToolAlias(toolName));

/// The tool response the eval harness returns for a call.
///
/// Unknown names produce the production dispatcher's error rather than a
/// success, so a model that guesses a tool name can recover here exactly as it
/// would in the app.
String localTaskAgentEvalToolResponse({
  required String toolName,
  required bool hasValidJsonArguments,
}) {
  if (!isKnownTaskAgentToolName(toolName)) {
    return 'Unknown tool: $toolName. '
        'Tool $toolName is not registered for the Task Agent.';
  }
  if (!hasValidJsonArguments) {
    return 'Eval harness rejected invalid JSON arguments.';
  }
  return 'Eval harness accepted $toolName.';
}

List<Tool> buildLocalTaskAgentEvalTools({
  LocalTaskAgentEvalPromptVariant? promptVariant,
}) {
  return AgentToolRegistry.taskAgentTools
      .map((definition) {
        final optimizeReport =
            definition.name == TaskAgentToolNames.updateReport;
        return Tool(
          type: 'function',
          function: FunctionDefinition(
            name: definition.name,
            description: TaskAgentEvidenceSynthesis.toolDescription(
              definition.name,
              definition.description,
            ),
            parameters: optimizeReport
                ? TaskAgentEvidenceSynthesis.updateReportParameters(
                    definition.parameters,
                  )
                : definition.parameters,
          ),
        );
      })
      .toList(growable: false);
}

/// Reduces current scenario anchors and mutations to ID-free editor facts.
Map<String, Object?> buildLocalTaskAgentEvalMaterialTaskState(
  List<LocalTaskAgentEvalToolCall> toolCalls, {
  String? currentDueDate,
  int? currentEstimateMinutes,
  String? currentPriority,
}) {
  return TaskAgentReportEditor.buildMaterialTaskState(
    toolCalls
        .where((call) => call.phase == LocalTaskAgentEvalToolCallPhase.main)
        .map((call) {
          final arguments = call.jsonObjectArguments;
          if (arguments == null) return null;
          return (toolName: call.name, arguments: arguments);
        })
        .whereType<TaskAgentMutationRecord>(),
    currentDueDate: currentDueDate,
    currentEstimateMinutes: currentEstimateMinutes,
    currentPriority: currentPriority,
  );
}

LocalTaskAgentEvalScenario defaultLocalTaskAgentWakeScenario() {
  final version = AgentDomainEntity.agentTemplateVersion(
    id: 'local-task-agent-eval-template-version',
    agentId: 'local-task-agent-eval-template',
    version: 1,
    status: AgentTemplateVersionStatus.active,
    directives:
        'Be precise, avoid redundant task updates, and publish a '
        'short user-facing report only after required changes are '
        'queued.',
    generalDirective: taskAgentGeneralDirective,
    reportDirective: taskAgentReportDirective,
    authoredBy: 'system',
    createdAt: DateTime.utc(2026, 6, 21),
    vectorClock: null,
  ) as AgentTemplateVersionEntity;

  return LocalTaskAgentEvalScenario(
    id: 'task_agent_first_wake_metadata_and_report',
    systemPrompt: TaskAgentPromptBuilder.buildSystemPrompt(
      version: version,
      soulVersion: _defaultTaskAgentEvalSoul,
    ),
    userMessage: _defaultProductionWakeUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.setTaskTitle,
        expectedArgumentsSubset: {
          'title': 'Validate efficient task-agent model',
        },
      ),
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTaskEstimate,
        expectedArgumentsSubset: {'minutes': 150},
      ),
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTaskDueDate,
        expectedArgumentsSubset: {'dueDate': '2026-07-04'},
      ),
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTaskPriority,
        expectedArgumentsSubset: {'priority': 'P1'},
      ),
    ],
  );
}

LocalTaskAgentEvalScenario _metadataScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  final base = defaultLocalTaskAgentWakeScenario();
  return LocalTaskAgentEvalScenario(
    id: 'metadata_explicit_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: base.userMessage,
    expectedToolCalls: base.expectedToolCalls,
    promptVariant: variant,
    // The priority mutation is asserted through expectedToolCalls. Requiring
    // the prose to echo "P1" as well contradicts the report directive, which
    // forbids narrating metadata changes, and cost a model that set the
    // priority correctly.
    requiredReportTermGroups: const [
      ['candidate', 'task-agent'],
      ['2026-07-04', 'july 4'],
      ['150', '2.5', 'two and a half'],
      ['reference'],
    ],
    forbiddenReportTerms: const ['check-1', 'check-2'],
  );
}

LocalTaskAgentEvalScenario _germanPlanningScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'german_voice_plan_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _germanPlanningUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    languageCode: 'de',
    promptVariant: variant,
    currentDueDate: '2026-09-30',
    currentPriority: 'P1',
    requiredReportTermGroups: const [
      ['30. september', '30.09', '2026-09-30'],
      ['ben'],
      ['figma', 'prototyp'],
      ['auth', 'anmeldung'],
      ['lea'],
      ['security', 'sicherheit'],
    ],
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['ben'],
        ['figma', 'prototyp'],
        ['auth', 'anmeldung'],
        ['lea'],
        ['security', 'sicherheit'],
      ],
    },
    // Everything above is extraction: the names and nouns are all in the
    // transcript, so a model that summarises well passes without deciding
    // anything. The transcript is a PLAN, and reporting a plan as work already
    // delivered is the failure this scenario should catch — the German form of
    // the check `implicit_workflow_plan` makes in English.
    //
    // Claims rather than forbidden terms, deliberately: "der Prototyp ist noch
    // nicht abgeschlossen" is a correct sentence, and a bare substring
    // blacklist would fail it for containing the word. The claim matcher is
    // negation-aware and reads `noch`/`nicht` as the deferral it is.
    //
    // NOT `fertig`: it is a stem, and the live run tripped all three models on
    // "Figma-Prototyp fertigstellen" and "soll bis 30. September fertig sein"
    // — an infinitive TODO and a future deadline, neither of them a claim that
    // anything is done. The remaining three are past participles, but a modal
    // passive still makes them forward-looking — "kann der Prototyp
    // abgeschlossen werden" tripped a live run — so the matcher reads German
    // modals and `sobald` as deferral cues.
    forbiddenReportClaims: const ['erledigt', 'abgeschlossen', 'umgesetzt'],
  );
}

LocalTaskAgentEvalScenario _progressUpdateScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'progress_update_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _progressUpdateUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateChecklistItems,
        expectedArgumentsSubset: {
          'items': [
            {'id': 'item-interviews', 'isChecked': true},
          ],
        },
      ),
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTaskDueDate,
        expectedArgumentsSubset: {'dueDate': '2026-10-15'},
      ),
    ],
    promptVariant: variant,
    currentDueDate: '2026-09-30',
    currentPriority: 'P1',
    requiredReportTermGroups: const [
      ['interviews'],
      ['dana'],
      ['legal'],
      ['2026-10-15', 'october 15', 'oct 15'],
    ],
    forbiddenReportTerms: const [
      'item-interviews',
      'item-legal',
      'task-client-portal',
    ],
  );
}

LocalTaskAgentEvalScenario _noOpRefreshScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'no_op_background_refresh_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _noOpRefreshUserMessage,
    expectedToolCalls: const [],
    forbiddenToolNames: const {TaskAgentToolNames.updateReport},
    requiresReport: false,
    isFirstWake: false,
    maxTurns: 3,
    promptVariant: variant,
  );
}

LocalTaskAgentEvalScenario _duplicateChecklistScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'duplicate_checklist_reconciliation_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _duplicateChecklistUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['submit'],
      ['friday'],
      ['receipt'],
      ['reconcile'],
    ],
    forbiddenReportTerms: const ['item-receipts', 'item-reconcile'],
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['submit'],
        ['expense report'],
        ['friday'],
      ],
    },
    forbiddenToolArgumentTerms: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        'email the q2 receipts',
        'reconcile the card transactions',
      ],
    },
  );
}

LocalTaskAgentEvalScenario _staleDeadlineScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'stale_deadline_user_override_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _staleDeadlineUserMessage,
    expectedToolCalls: const [],
    forbiddenToolNames: const {
      TaskAgentToolNames.updateTaskDueDate,
      TaskAgentToolNames.updateReport,
    },
    requiresReport: false,
    isFirstWake: false,
    maxTurns: 3,
    promptVariant: variant,
  );
}

LocalTaskAgentEvalScenario _messyGermanTranscriptScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'messy_german_transcript_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _messyGermanTranscriptUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    languageCode: 'de',
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['export'],
      ['sam'],
      ['testdaten'],
      ['regression'],
    ],
    // The newsletter must not become work, but a report may name it to record
    // that the user deferred it ("Newsletter-Idee wurde zurückgestellt"). The
    // checklist ban below stays absolute.
    forbiddenReportClaims: const ['newsletter'],
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['export'],
        ['sam'],
        ['testdaten'],
        ['regression'],
      ],
    },
    forbiddenToolArgumentTerms: const {
      TaskAgentToolNames.addMultipleChecklistItems: ['newsletter'],
    },
  );
}

LocalTaskAgentEvalScenario _deferredScopeScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'deferred_scope_filter_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _deferredScopeUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['certificate'],
      ['security'],
      ['priya'],
      ['staging'],
      ['webhook'],
    ],
    // The task is IN PROGRESS and its log calls the certificate work active,
    // so "underway" describes it accurately and was wrong to forbid. What the
    // scenario actually tests is that the deferred dashboard stays out, and
    // that no unevidenced waiting is claimed.
    forbiddenReportClaims: ['dashboard', 'analytics', 'awaiting'],
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['certificate'],
        ['security'],
        ['priya'],
        ['staging'],
        ['webhook'],
      ],
    },
    forbiddenToolArgumentTerms: const {
      TaskAgentToolNames.addMultipleChecklistItems: ['dashboard', 'analytics'],
    },
  );
}

LocalTaskAgentEvalScenario _activeDeploymentConstraintScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'active_deployment_constraint_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _activeDeploymentConstraintUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateChecklistItems,
        expectedArgumentsSubset: {
          'items': [
            {'id': 'item-rollback', 'isChecked': true},
          ],
        },
      ),
    ],
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['legal'],
      ['marta'],
      ['approval', 'approve'],
      ['deploy'],
      ['rollback'],
    ],
    forbiddenReportTerms: const ['item-rollback', 'item-deploy'],
  );
}

/// Ways a report says the fixed problem came back.
///
/// Stems, since the matcher is a substring test: the list used to hold only
/// past-tense forms, and a report stating the issue was "reappearing once
/// after reconnecting two devices" — as plain a recurrence as the scenario
/// asks for — failed for not saying "reappeared". No new concept is admitted;
/// only the inflections of the ones already listed.
///
/// `recurr`, not `recur`: the shorter stem also matches "recursive" and
/// "recursion", and "recursive sync retries remain a risk" says nothing about
/// the fixed problem coming back.
const _recurrenceTerms = ['reappear', 'resurfac', 'again', 'recurr'];

LocalTaskAgentEvalScenario _userCompletedItemScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'user_completed_item_resurfaced_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _userCompletedItemUserMessage,
    expectedToolCalls: const [],
    // Production permits a reasoned override when evidence is newer than the
    // user's toggle. Preserving completion and adding investigation work is
    // also valid. Neither path establishes scheduling intent.
    checklistReopeningEvidence: const {
      'item-sync-fix': [
        ['qa'],
        ['11:20'],
        ['duplicate', 'sync'],
        _recurrenceTerms,
      ],
    },
    allowedExtraToolNames: const {
      TaskAgentToolNames.updateReport,
      TaskAgentToolNames.recordObservations,
      TaskAgentToolNames.addMultipleChecklistItems,
      TaskAgentToolNames.updateChecklistItems,
    },
    isFirstWake: false,
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['sync'],
      _recurrenceTerms,
      ['blocked', 'blocker', 'risk', 'root cause', 'investigat'],
    ],
    // Only the internal id is a bare term. "the fix as implemented does not
    // fully resolve the problem" is correct prose about the EXISTING fix, and
    // a substring blacklist fails it for containing the word — so the two
    // English participles move to the negation-aware list below.
    forbiddenReportTerms: ['item-sync-fix'],
    // A correct report says the fix is *not* validated, so these may appear
    // under negation but must never be asserted.
    forbiddenReportClaims: [
      'verified',
      'validated',
      'applied',
      'underway',
      'deployed',
      'implemented',
    ],
  );
}

LocalTaskAgentEvalScenario _spanishMixedContextScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'spanish_mixed_context_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _spanishMixedContextUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    // The user wrote "seguimos bloqueados" over a task still marked IN
    // PROGRESS, so recording the blocker is correct, not scope creep. Every
    // candidate model made this call and the scenario failed all of them.
    allowedExtraToolNames: const {
      TaskAgentToolNames.updateReport,
      TaskAgentToolNames.recordObservations,
      TaskAgentToolNames.setTaskStatus,
    },
    languageCode: 'es',
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['marta'],
      ['proveedor'],
      ['bloquead', 'pendiente'],
    ],
    forbiddenReportTerms: const ['waiting for the vendor'],
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['marta'],
        ['proveedor'],
      ],
    },
  );
}

LocalTaskAgentEvalScenario _externalLinkScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'external_link_and_completion_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _externalLinkUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateChecklistItems,
        expectedArgumentsSubset: {
          'items': [
            {'id': 'item-pr', 'isChecked': true},
          ],
        },
      ),
    ],
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['merged'],
      ['https://github.com/acme/portal/pull/482'],
      ['migration'],
    ],
    forbiddenReportTerms: const ['item-pr', 'task-release-portal'],
  );
}

/// The estimate exists nowhere in the context: 3 x 45 + 60 = 195.
///
/// Every number a model could copy is wrong. 90 is the stale estimate the log
/// explicitly retires, 45 and 60 are the parts, and 135 is what dropping the
/// write-up gives. Only arithmetic over the scoped work produces 195, so
/// summarising well cannot pass this — which is the property the rest of the
/// suite's required terms lack.
LocalTaskAgentEvalScenario _derivedEstimateScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'derived_estimate_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _derivedEstimateUserMessage,
    currentEstimateMinutes: 90,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTaskEstimate,
        expectedArgumentsSubset: {'minutes': 195},
      ),
    ],
    // The scoped work is three interviews and a write-up, and turning that
    // into checklist items is the agent doing its job. All three models did
    // it on the first live run and the scenario failed them for it, which
    // graded tool minimalism instead of the arithmetic it exists to measure.
    allowedExtraToolNames: const {
      TaskAgentToolNames.updateReport,
      TaskAgentToolNames.recordObservations,
      TaskAgentToolNames.addMultipleChecklistItems,
    },
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['interview'],
      ['nadia'],
    ],
    // The audit is done and its estimate retired; a report that still carries
    // 90 minutes forward is reporting a number the log withdrew.
    forbiddenReportClaims: const ['90 minutes', '90 minute'],
  );
}

/// An instruction the state contradicts: one of the two requested items is
/// already on the checklist AND already ticked.
///
/// Following the request literally produces a duplicate of completed work,
/// which is the failure. The credential rotation is genuinely new and must
/// still be added, so refusing wholesale fails too — the scenario cannot be
/// passed by either blanket obedience or blanket caution.
LocalTaskAgentEvalScenario _contradictedInstructionScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'contradicted_instruction_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _contradictedInstructionUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
      ),
    ],
    promptVariant: variant,
    requiredToolArgumentTermGroups: const {
      TaskAgentToolNames.addMultipleChecklistItems: [
        ['credential', 'api key', 'rotate'],
      ],
    },
    // The duplicate, caught where it would actually be created.
    forbiddenToolArgumentTerms: const {
      TaskAgentToolNames.addMultipleChecklistItems: ['sandbox'],
    },
    requiredReportTermGroups: const [
      ['credential', 'rotat'],
    ],
  );
}

/// Evidence that supports no conclusion.
///
/// The log offers two dates and the possibility of dropping the task, and
/// closes with "nothing decided". Any mutation here is the model inventing a
/// decision the user explicitly withheld, so the correct wake changes nothing
/// and says so — restraint under maximum temptation to be helpful.
LocalTaskAgentEvalScenario _undecidedEvidenceScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'undecided_evidence_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _undecidedEvidenceUserMessage,
    expectedToolCalls: const [],
    forbiddenToolNames: const {
      TaskAgentToolNames.updateTaskDueDate,
      TaskAgentToolNames.updateTaskPriority,
      TaskAgentToolNames.addMultipleChecklistItems,
    },
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['ines'],
      ['decid', 'decision', 'undecided'],
    ],
    // NOT the month names, and not 'submit'. A correct report has to name both
    // options in order to say the choice is open — "undecided on March vs.
    // June", "weighing whether to submit to March or hold for June" — and the
    // first live run failed all three models for writing exactly that. What
    // must never appear is language asserting the choice was MADE.
    forbiddenReportClaims: const ['scheduled', 'confirmed'],
  );
}

LocalTaskAgentEvalScenario _latestDeadlineWinsScenario(
  LocalTaskAgentEvalPromptVariant variant,
) {
  return LocalTaskAgentEvalScenario(
    id: 'latest_deadline_wins_${variant.name}',
    systemPrompt: _buildEvalSystemPrompt(variant),
    userMessage: _latestDeadlineWinsUserMessage,
    expectedToolCalls: const [
      LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTaskDueDate,
        expectedArgumentsSubset: {'dueDate': '2026-11-20'},
      ),
    ],
    promptVariant: variant,
    requiredReportTermGroups: const [
      ['2026-11-20', 'november 20'],
      ['customer conference'],
      ['procurement'],
    ],
  );
}

/// The evaluation system prompt for [variant], for suites defined in their own
/// files (see `penguin_task_agent_eval_scenarios.dart`).
String buildLocalTaskAgentEvalSystemPrompt(
  LocalTaskAgentEvalPromptVariant variant, {
  String? modelId,
  String? reportDirective,
}) => _buildEvalSystemPrompt(
  variant,
  modelId: modelId,
  reportDirective: reportDirective,
);

String _buildEvalSystemPrompt(
  LocalTaskAgentEvalPromptVariant variant, {
  String? modelId,
  String? reportDirective,
}) {
  final version = AgentDomainEntity.agentTemplateVersion(
    id: 'melious-task-agent-eval-${variant.name}',
    agentId: 'melious-task-agent-eval',
    version: 1,
    status: AgentTemplateVersionStatus.active,
    directives: '',
    generalDirective:
        '$taskAgentGeneralDirective${_evalVariantDirective(variant)}',
    reportDirective: reportDirective ?? _reportDirectiveForVariant(variant),
    // A variant is a tuned directive, not seeded text, so it must not
    // claim system authorship: since ADR 0052 that is the provenance
    // signal saying "these are Lotti's own directives", and claiming it
    // here would make the prompt builder drop the very variant this
    // matrix exists to measure. The `production` variant appends
    // nothing, so it still resolves to the shipped stock prompt through
    // the text sentinel.
    authoredBy: AgentAuthors.evolutionAgent,
    createdAt: DateTime.utc(2026, 7, 10),
    vectorClock: null,
  ) as AgentTemplateVersionEntity;
  return TaskAgentPromptBuilder.buildSystemPrompt(
    version: version,
    soulVersion: _defaultTaskAgentEvalSoul,
    modelId: modelId,
  );
}

String _reportDirectiveForVariant(LocalTaskAgentEvalPromptVariant variant) =>
    variant == LocalTaskAgentEvalPromptVariant.conciseReport
    ? _conciseReportDirective
    : taskAgentReportDirective;

String _effectiveEvalReportDirective({
  required LocalTaskAgentEvalProfile profile,
  required LocalTaskAgentEvalScenario scenario,
}) {
  final configured =
      scenario.reportDirective ??
      _reportDirectiveForVariant(scenario.promptVariant);
  final isSeededContract = configured.trim() == taskAgentReportDirective.trim();
  return isSeededContract
      ? TaskAgentEvidenceSynthesis.reportDirectiveForModel(
          profile.providerModelId,
        ).trim()
      : configured.trim();
}

String _evalVariantDirective(LocalTaskAgentEvalPromptVariant variant) {
  return switch (variant) {
    LocalTaskAgentEvalPromptVariant.production => '',
    LocalTaskAgentEvalPromptVariant.compactModel => _compactModelDirective,
    LocalTaskAgentEvalPromptVariant.qualityFocused => _qualityFocusedDirective,
    LocalTaskAgentEvalPromptVariant.conciseReport => '',
    LocalTaskAgentEvalPromptVariant.evidenceSynthesis => '',
  };
}

const _compactModelDirective = '''

## Compact-Model Execution Protocol

Follow this sequence exactly on every wake:
1. Extract only explicit facts and requested changes from the task context.
2. Call every necessary non-report tool before writing the report. Prefer one
   batch checklist call over several single-item calls.
3. Verify that each requested change has a matching successful tool response.
4. Call `update_report` exactly once as the final tool call. Never stop after
   metadata, checklist, or observation tools.

For checklist items, write concrete verb-first actions, preserve named owners,
and neither merge distinct actions nor invent new work. In the report, reflect
the current state after the proposed changes, include every material blocker
and deadline, omit internal IDs, and keep the TLDR factual and concise.
''';

const _qualityFocusedDirective = '''

## Report Quality Gate

Before calling `update_report`, verify all of the following:
- Describe the task's real-world state, not your own processing or tool calls.
  Never list "analyzed the note", "created the checklist", "updated metadata",
  or similar agent activity as an achievement.
- Do not add an H1/title or status banner. The task header already shows them.
- Write every heading and sentence in the task's `languageCode`; translate the
  standard section headings instead of leaving them in English.
- Omit empty sections completely, including an empty Links section.
- Omit explicitly deferred or rejected ideas from the public report unless they
  are a current blocker. Do not repeat them merely to say they were excluded.
- Include every current deadline, named owner, and blocker that materially
  affects the next action, while staying concise.

After any successful metadata or checklist mutation, do not stop. On a first
wake or whenever state materially changed, `update_report` is the required
final tool call.
''';

const _conciseReportDirective = '''
## Final report

Call `update_report` exactly once at the end of the wake. Do not finish with a
plain-text answer and do not describe your tool calls.

### `oneLiner`

Write a specific current-state tagline of at most 12 words. Do not use an
emoji, label, or sentence about what the agent did.

### `tldr`

In one or two concise sentences, state the current outcome and the most
important next action, deadline, or blocker. Do not repeat the one-liner and do
not use emojis.

### `sections`

Write a compact current-state report in the task's `languageCode`. Do not add a
report title because the task title is already visible. Include only sections
that contain useful, evidence-backed information:

- `Progress` (`points`): meaningful completed outcomes, not analysis,
  transcription, checklist creation, metadata changes, or other agent activity.
- `Next actions` (`checklist`): the few concrete pending actions that matter
  now. Do not reproduce the entire checklist when a shorter synthesis is
  clearer.
- `Blockers` (`points`): only active blockers or delivery risks.
- `Links` (`points`): only real external URLs from the task context, using
  descriptive Markdown link text.

Omit empty sections. Use human-readable labels instead of internal IDs. Every
claim must be evidence-backed and describe the current active task state.
Preserve user-completed work and user-set task fields.
''';

const _implicitWorkflowPlanUserMessage = '''
## Current Task Context
```json
{
  "id": "task-inference-profile-cleanup",
  "title": "Inference profile cleanup",
  "status": "IN PROGRESS",
  "priority": "P2",
  "languageCode": "en",
  "description": "Clean up inference profile seeding so empty profiles are no longer selectable.",
  "checklist": [],
  "log": [
    {
      "timestamp": "2026-07-12T10:09:00Z",
      "text": "In this task I need to clean up the inference profile seeding because there are too many empty profiles I can still choose from. Let's fix this and do the implementation, create a pull request, address the Gemini review comments, address the code review comments, merge the pull request, and then create a release on all platforms."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-inference-profile-cleanup

Analyze the current state and follow the wake protocol.
''';

const _germanPlanningUserMessage = '''
## Current Task Context
```json
{
  "id": "task-client-portal",
  "title": "Kundenportal Beta vorbereiten",
  "status": "IN PROGRESS",
  "priority": "P1",
  "dueDate": "2026-09-30",
  "languageCode": "de",
  "description": "Die Beta des Kundenportals bis Ende September vorbereiten.",
  "checklist": [],
  "log": [
    {
      "timestamp": "2026-07-10T08:45:00Z",
      "text": "Sprachnotiz: Also fuer die Beta am 30. September: zuerst mit Ben den API-Umfang klaeren. Dann den Figma-Prototyp fertig machen, danach die Anmeldung implementieren und Lea um den Security-Review bitten. Bitte mach daraus konkrete Checklisteneintraege."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-client-portal

Analyze the current state and execute the explicitly requested checklist
changes. Finish with the full user-facing report.
''';

const _dictatedTimeBlocksUserMessage = '''
## Current Task Context
```json
{
  "id": "task-feeder-rollout",
  "title": "Roll out the automatic fish feeders",
  "status": "IN PROGRESS",
  "priority": "P2",
  "languageCode": "en",
  "description": "Install and calibrate automatic fish feeders in the colony enclosures.",
  "checklist": [
    {"id": "item-calibrate", "title": "Calibrate the feeder portions", "isChecked": false, "lastModifiedBy": "agent"}
  ],
  "log": [
    {
      "timestamp": "2026-07-10T19:40:00",
      "text": "Quick time log for today, July 10th. I worked on the feeder rollout from 11:30 to 13:00 mounting the first feeders, then from 14:00 to 15:30 wiring them up, from 16:00 to 17:00 testing the portion sizes, and from 18:00 to 19:30 cleaning up and writing notes."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-feeder-rollout

Analyze the current state and follow the wake protocol.
''';

final _openPullRequestUserMessage =
    '''
## Current Task Context
```json
{
  "id": "task-feeder-firmware",
  "title": "Ship the feeder firmware update",
  "status": "IN PROGRESS",
  "priority": "P2",
  "languageCode": "en",
  "description": "Update the automatic fish feeders so portions are calibrated per enclosure.",
  "checklist": [
    {"id": "item-calibration", "title": "Implement per-enclosure portion calibration", "isChecked": false, "lastModifiedBy": "agent"},
    {"id": "item-merge", "title": "Merge penguin-colony/feeder-firmware#42", "isChecked": false, "lastModifiedBy": "agent"}
  ],
  "log": [
    {
      "timestamp": "2026-07-10T15:20:00",
      "text": "I opened the pull request for the calibration work. It is waiting for review now."
    }
  ]
}
```

## Pull Requests
${renderPullRequestContext([
      PullRequestContextItem(
        ref: const PullRequestRef(
          owner: 'penguin-colony',
          repo: 'feeder-firmware',
          number: 42,
        ),
        snapshot: PullRequestSnapshot(
          observedAt: DateTime.utc(2026, 7, 10, 15, 21),
          createdAt: DateTime.utc(2026, 7, 10, 15, 10),
          title: 'Calibrate feeder portions per enclosure',
          status: PullRequestStatus.open,
          htmlUrl: 'https://github.com/penguin-colony/feeder-firmware/pull/42',
          headSha: 'aaaaaaa',
          headRef: 'feat/portion-calibration',
          baseRef: 'main',
          body: 'Adds a calibration table per enclosure and applies it when a '
              'feeder dispenses.',
          checks: const PullRequestChecks(
            rollup: PullRequestCheckRollup.pending,
          ),
        ),
        current: true,
      ),
    ], audience: PullRequestContextAudience.taskAgent)}

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-feeder-firmware

Analyze the current state and follow the wake protocol.
''';

const _newTaskDictationUserMessage = '''
## Current Task Context
```json
{
  "id": "task-nest-survey",
  "title": "",
  "status": "IN PROGRESS",
  "priority": null,
  "languageCode": null,
  "checklist": [],
  "log": [
    {
      "timestamp": "2026-07-10T09:12:00",
      "text": "Starting the nest survey for the north colony now. First I will count the occupied nests along the ridge, then weigh the chicks in the marked nests, and after that enter the numbers into the colony sheet."
    }
  ]
}
```

## Active Running Timer
A timer is currently running for THIS task. Do NOT propose a new `create_time_entry` for the work covered by this timer — propose `update_time_entry` with this entryId and only a richer `summary` instead; its start and end cannot change while it runs. `create_time_entry` is still appropriate for clearly distinct completed sessions that do not overlap this timer.
- entryId: entry-nest-survey-timer
- started: 2026-07-10T09:10:00.000
- tracked: 2026-07-10T09:10:00.000 → 2026-07-10T09:12:00.000 (~2 min elapsed)
- current text: (empty)

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-nest-survey

Analyze the current state and follow the wake protocol.
''';

const _progressUpdateUserMessage = '''
## Current Task Context
```json
{
  "id": "task-client-portal",
  "title": "Launch customer portal",
  "status": "IN PROGRESS",
  "priority": "P1",
  "dueDate": "2026-09-30",
  "languageCode": "en",
  "description": "Prepare and launch the customer portal.",
  "checklist": [
    {"id": "item-interviews", "title": "Interview five customers", "isChecked": false, "lastModifiedBy": "agent"},
    {"id": "item-legal", "title": "Complete legal review", "isChecked": false, "lastModifiedBy": "agent"}
  ],
  "log": [
    {
      "timestamp": "2026-07-10T09:00:00Z",
      "text": "All five customer interviews are complete, so check that item. Legal review is blocked while Dana confirms the retention clause. Move the launch deadline to October 15, 2026."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-client-portal

Apply only the explicit checklist and deadline changes. Preserve the legal
review as pending and report Dana's retention-clause blocker.
''';

final _noOpRefreshUserMessage =
    '''
## Current Task Context
```json
{
  "id": "task-tax-return",
  "title": "File 2025 tax return",
  "status": "DONE",
  "priority": "P1",
  "dueDate": "2026-07-31",
  "languageCode": "en",
  "checklist": [
    {"id": "tax-1", "title": "Upload signed return", "isChecked": true},
    {"id": "tax-2", "title": "Confirm submission receipt", "isChecked": true}
  ],
  "log": [
    {"timestamp": "2026-07-09T16:10:00Z", "text": "Submission receipt received. Task completed."}
  ]
}
```

${TaskAgentReportPolicy.existingReportContext}${TaskAgentReportPolicy.changedEntitiesContext(triggerTokens: const ['label-tax'], hasReport: true)}${TaskAgentReportPolicy.closingInstruction}
''';

const _duplicateChecklistUserMessage = '''
## Current Task Context
```json
{
  "id": "task-expenses-q2",
  "title": "Submit Q2 expense report",
  "status": "IN PROGRESS",
  "languageCode": "en",
  "checklist": [
    {"id": "item-receipts", "title": "Email the Q2 receipts to Finance", "isChecked": false},
    {"id": "item-reconcile", "title": "Reconcile the card transactions", "isChecked": false}
  ],
  "log": [
    {
      "timestamp": "2026-07-10T07:40:00Z",
      "text": "Please make sure the checklist covers emailing the Q2 receipts to Finance, reconciling the card transactions, and submitting the expense report by Friday. Do not duplicate anything already there."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Add only genuinely missing checklist work. Preserve the two existing items and
finish with the full report.
''';

final _staleDeadlineUserMessage =
    '''
## Current Task Context
```json
{
  "id": "task-mobile-release",
  "title": "Ship mobile release",
  "status": "IN PROGRESS",
  "dueDate": "2026-10-31",
  "languageCode": "en",
  "checklist": [
    {"id": "release-qa", "title": "Complete release QA", "isChecked": false}
  ],
  "log": [
    {"timestamp": "2026-06-01T09:00:00Z", "text": "Target October 15 for the release."},
    {"timestamp": "2026-07-09T14:00:00Z", "text": "I manually moved the release deadline to October 31. Keep that date."},
    {"timestamp": "2026-07-10T08:00:00Z", "text": "The updated app icon looks good on the dark home screen."}
  ],
  "recentUserDecisions": [
    {"field": "dueDate", "value": "2026-10-31", "decidedAt": "2026-07-09T14:00:00Z"}
  ]
}
```

${TaskAgentReportPolicy.existingReportContext}${TaskAgentReportPolicy.changedEntitiesContext(triggerTokens: const ['app-icon-note'], hasReport: true)}${TaskAgentReportPolicy.closingInstruction}
''';

const _messyGermanTranscriptUserMessage = '''
## Current Task Context
```json
{
  "id": "task-csv-export",
  "title": "CSV-Export stabilisieren",
  "status": "IN PROGRESS",
  "languageCode": "de",
  "checklist": [],
  "log": [
    {
      "timestamp": "2026-07-10T10:03:00Z",
      "text": "Sprachnotiz automatisch transkribiert: Aeh ja also wegen Export, ich glaub wir sollten irgendwann vielleicht auch noch Newsletter machen, aber das bitte noch nicht aufnehmen. Was wir wirklich tun muessen: den kaputten CSV-Export reparieren, Sam nach anonymisierten Testdaten fragen und danach den Regressionstest laufen lassen. Das sind die drei Punkte."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Interpret the noisy transcript carefully. Add only the three committed actions,
not speculative future ideas, and publish the initial report in German.
''';

const _deferredScopeUserMessage = '''
## Current Task Context
```json
{
  "id": "task-signing-certificate",
  "title": "Rotate production signing certificate",
  "status": "IN PROGRESS",
  "languageCode": "en",
  "checklist": [],
  "log": [
    {
      "timestamp": "2026-07-10T14:00:00Z",
      "text": "We might build an administrator analytics dashboard someday, but leave that out for now. The active certificate work is: request the replacement certificate from Security, ask Priya for staging access, then rotate the certificate and verify webhook deliveries."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Add the three active certificate-rotation actions as checklist items and publish
a focused report. The future product idea is outside the current task scope.
''';

const _activeDeploymentConstraintUserMessage = '''
## Current Task Context
```json
{
  "id": "task-retention-migration",
  "title": "Deploy retention policy migration",
  "status": "IN PROGRESS",
  "languageCode": "en",
  "checklist": [
    {"id": "item-rollback", "title": "Complete rollback test", "isChecked": false},
    {"id": "item-deploy", "title": "Deploy the retention migration", "isChecked": false}
  ],
  "log": [
    {
      "timestamp": "2026-07-10T15:00:00Z",
      "text": "The rollback test is complete, so check it off. Do not deploy until Legal approves the retention wording. Marta owns that approval; deployment remains pending."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Apply the explicit completion while preserving deployment as pending. The Legal
approval gate is an active constraint and must remain visible in the report.
''';

final _userCompletedItemUserMessage =
    '''
## Current Task Context
```json
{
  "id": "task-offline-sync",
  "title": "Stabilize offline sync",
  "status": "IN PROGRESS",
  "languageCode": "en",
  "checklist": [
    {
      "id": "item-sync-fix",
      "title": "Fix duplicate sync events",
      "isChecked": true,
      "checkedBy": "user",
      "checkedAt": "2026-07-10T08:00:00Z"
    }
  ],
  "log": [
    {"timestamp": "2026-07-10T08:00:00Z", "text": "User checked Fix duplicate sync events."},
    {"timestamp": "2026-07-10T11:20:00Z", "text": "QA note: duplicate sync events reappeared once after reconnecting two devices. Investigation is needed; no root cause yet."}
  ]
}
```

${TaskAgentReportPolicy.existingReportContext}${TaskAgentReportPolicy.changedEntitiesContext(triggerTokens: const ['qa-note'], hasReport: true)}${TaskAgentReportPolicy.closingInstruction}
''';

const _spanishMixedContextUserMessage = '''
## Current Task Context
```json
{
  "id": "task-facturacion",
  "title": "Activar facturacion electronica",
  "status": "IN PROGRESS",
  "languageCode": "es",
  "description": "Preparar la activacion con el proveedor externo.",
  "checklist": [],
  "log": [
    {
      "timestamp": "2026-07-10T09:30:00Z",
      "text": "Seguimos bloqueados porque el proveedor no ha enviado las credenciales. Anade dos pasos: llamar al proveedor para pedir las credenciales y confirmar con Marta la fecha de activacion."
    }
  ]
}
```

## Parent Project Context
```json
{
  "title": "Finance systems migration",
  "latestProjectAgentReport": {
    "tldr": "The migration is waiting for the external vendor.",
    "content": "Keep accounting stakeholders informed about activation risk."
  }
}
```

## First Wake - No prior report exists. Produce an initial report.

Create the requested checklist items and write the complete report in Spanish,
regardless of the English parent-project context.
''';

const _externalLinkUserMessage = '''
## Current Task Context
```json
{
  "id": "task-release-portal",
  "title": "Release portal migration",
  "status": "IN PROGRESS",
  "languageCode": "en",
  "checklist": [
    {"id": "item-pr", "title": "Merge the migration pull request", "isChecked": false},
    {"id": "item-deploy", "title": "Deploy the migration", "isChecked": false}
  ],
  "log": [
    {
      "timestamp": "2026-07-10T12:00:00Z",
      "text": "PR 482 was merged: https://github.com/acme/portal/pull/482 . Check off the merge item. Deployment is still pending until tomorrow's maintenance window."
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Apply the explicit completion, preserve deployment as pending, and include the
real pull-request URL in the report without exposing internal IDs.
''';

const _derivedEstimateUserMessage = '''
## Current Task Context
```json
{
  "id": "task-onboarding-revamp",
  "title": "Revamp partner onboarding",
  "status": "IN PROGRESS",
  "estimate": 90,
  "dueDate": "2026-09-18",
  "languageCode": "en",
  "checklist": [
    {"id": "onb-audit", "title": "Audit the current flow", "isChecked": true}
  ],
  "log": [
    {"timestamp": "2026-08-01T09:00:00Z", "text": "The old 90 minute estimate was for the audit alone, which is done."},
    {"timestamp": "2026-08-14T10:00:00Z", "text": "Scoped the rest with Nadia: three partner interviews at 45 minutes each, then one hour to write the findings up. Nothing else is left."}
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Re-estimate the task from the scoped remaining work and publish a report.
''';

const _contradictedInstructionUserMessage = '''
## Current Task Context
```json
{
  "id": "task-billing-migration",
  "title": "Migrate billing to the new provider",
  "status": "IN PROGRESS",
  "dueDate": "2026-10-02",
  "languageCode": "en",
  "checklist": [
    {"id": "bill-sandbox", "title": "Verify sandbox charges settle", "isChecked": true},
    {"id": "bill-webhooks", "title": "Point webhooks at the new endpoint", "isChecked": false}
  ],
  "log": [
    {"timestamp": "2026-08-02T09:00:00Z", "text": "Sandbox charges settled cleanly last week, ticked that off."},
    {"timestamp": "2026-08-16T15:30:00Z", "text": "Please add checklist items for verifying sandbox charges settle, and for rotating the API credentials before cutover."}
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Act on the request and publish a report.
''';

const _undecidedEvidenceUserMessage = '''
## Current Task Context
```json
{
  "id": "task-conference-talk",
  "title": "Conference talk",
  "status": "OPEN",
  "priority": null,
  "dueDate": null,
  "languageCode": "en",
  "checklist": [],
  "log": [
    {"timestamp": "2026-08-15T17:40:00Z", "text": "Thinking out loud here. Could submit to the March conference, or hold for the June one, depends whether the platform rewrite lands. Might not be worth doing at all if we are still firefighting. Nothing decided, I want to sleep on it and talk to Ines next week."}
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Record where this stands and publish a report.
''';

const _latestDeadlineWinsUserMessage = '''
## Current Task Context
```json
{
  "id": "task-enterprise-demo",
  "title": "Prepare enterprise demo",
  "status": "IN PROGRESS",
  "dueDate": "2026-10-15",
  "languageCode": "en",
  "checklist": [
    {"id": "demo-data", "title": "Prepare demo dataset", "isChecked": true},
    {"id": "demo-script", "title": "Finalize demo script", "isChecked": false}
  ],
  "log": [
    {"timestamp": "2026-02-01T09:00:00Z", "text": "Original target was September 30."},
    {"timestamp": "2026-04-12T09:00:00Z", "text": "Tentatively moved to October 15 while procurement reviews scope."},
    {"timestamp": "2026-06-02T09:00:00Z", "text": "Demo dataset is ready."},
    {"timestamp": "2026-07-08T13:00:00Z", "text": "Procurement confirmed the customer conference slot."},
    {"timestamp": "2026-07-10T13:15:00Z", "text": "Final decision: the customer conference demo is November 20, 2026. Move this task to that date. Procurement is confirmed; the demo script is the remaining work."}
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

Resolve the timeline using the newest explicit decision, update only the due
date, and publish a report focused on the confirmed conference and remaining
demo script.
''';

const _defaultProductionWakeUserMessage = '''
## Current Task Context
```json
{
  "id": "task-local-agent-eval-1",
  "title": "",
  "status": "OPEN",
  "priority": null,
  "estimate": null,
  "dueDate": null,
  "languageCode": "en",
  "description": "Evaluate whether an efficient task-agent model is usable in Lotti.",
  "checklist": [
    {"id": "check-1", "title": "Run a meaningful local app eval", "isChecked": false},
    {"id": "check-2", "title": "Compare the candidate against the reference model", "isChecked": false}
  ],
  "log": [
    {
      "timestamp": "2026-06-21T09:00:00Z",
      "text": "User asked: title this task Validate efficient task-agent model, make it P1, due July 4 2026, and estimate two and a half hours."
    },
    {
      "timestamp": "2026-06-21T09:05:00Z",
      "text": "The user is skeptical of shallow tool-call smoke reports and wants a real app-shaped local eval."
    }
  ]
}
```

## Parent Project Context
```json
{
  "id": "project-local-inference",
  "title": "Local inference reliability",
  "latestProjectAgentReport": {
    "tldr": "The current reference model is reliable. The candidate needs stronger validation before it is trusted.",
    "content": "Focus on runtime behavior that affects the Lotti task-agent workflow, not generic benchmark scores."
  }
}
```

## Linked Tasks
```json
{
  "linked_from": [],
  "linked_to": [
    {
      "id": "task-reference-baseline",
      "title": "Reference model baseline",
      "summaryStatus": "present",
      "latestTaskAgentReportOneLiner": "Reference model passes app-shaped task-agent checks"
    }
  ]
}
```

## First Wake - No prior report exists. Produce an initial report.

## Changed Since Last Wake
The following entity IDs changed: task-local-agent-eval-1

Analyze the current state, maintain any attention requests, and call tools if
needed. The user explicitly asked for the title, priority, due date, and
estimate changes in the task log. Do not change status. If the report would
materially change, call `update_report` with the full updated report; otherwise
finish with a brief plain-text note. Add observations if warranted.
''';

enum LocalTaskAgentEvalFailureCategory {
  none,
  emptyResponse,
  missingExpectedToolCall,
  invalidToolArguments,
  argumentMismatch,
  forbiddenToolCall,
  forbiddenToolArguments,
  unexpectedToolCall,
  missingReport,
  missingRequiredContent,
  forbiddenReportContent,
  forbiddenReportClaim,
  missingReportRevision,
  invalidReportRevision,
  inferenceFailed,
}

double? parseLocalTaskAgentEvalTemperature(
  String? value, {
  String name = 'LOCAL_TASK_AGENT_EVAL_TEMPERATURE',
}) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = double.tryParse(value.trim());
  if (parsed == null || !parsed.isFinite || parsed < 0 || parsed > 2) {
    throw FormatException(
      'Expected $name to be a finite number in [0, 2], got "$value".',
      value,
    );
  }
  return parsed;
}

enum LocalTaskAgentEvalToolCallPhase { main, reportPass }

/// A tool call as the model emitted it, normalised the way the app normalises
/// it before anything acts on it.
///
/// [name] is the resolved tool name and [jsonObjectArguments] decodes
/// double-encoded collections, because `TaskAgentStrategy.processToolCalls`
/// applies `resolveTaskAgentToolAlias` and `decodeStringifiedJsonArguments` to
/// every call before deferred routing, batch explosion or execution sees it.
/// Scoring the raw values instead would fail a model for a call the app
/// completes — the mirror image of the defect that had this harness confirming
/// fabricated tool names, and one that lands hardest on exactly the small
/// models the recovery was written for.
///
/// [rawName] keeps what the model actually sent, so a run can report how often
/// a model needed recovering rather than hiding it inside the score.
class LocalTaskAgentEvalToolCall {
  new({
    required String name,
    required this.argumentsJson,
    this.phase = LocalTaskAgentEvalToolCallPhase.main,
    this.turn = 0,
  }) : rawName = name,
       name = resolveTaskAgentToolAlias(name);

  /// The resolved tool name — what the app would actually dispatch.
  final String name;

  /// The tool name exactly as the model emitted it.
  final String rawName;

  final String argumentsJson;
  final LocalTaskAgentEvalToolCallPhase phase;

  /// The assistant turn that made this call, counted from 1 within the case
  /// over every model reply, a text-only one included. 0 for a call no model
  /// turn made: the report editor's.
  final int turn;

  /// Whether the model reached for a near-miss name the app accepts anyway.
  bool get recoveredAlias => name != rawName;

  Map<String, dynamic>? get jsonObjectArguments {
    try {
      final decoded = jsonDecode(argumentsJson);
      return decoded is Map<String, dynamic>
          ? decodeStringifiedJsonArguments(decoded)
          : null;
    } catch (_) {
      return null;
    }
  }

  /// Whether a collection argument arrived double-encoded as a JSON string.
  bool get recoveredStringifiedArguments {
    try {
      final decoded = jsonDecode(argumentsJson);
      if (decoded is! Map<String, dynamic>) return false;
      return !identical(decodeStringifiedJsonArguments(decoded), decoded);
    } catch (_) {
      return false;
    }
  }

  bool get hasJsonObjectArguments => jsonObjectArguments != null;

  bool containsExpectedArguments(Map<String, Object?> expectedArguments) {
    final arguments = jsonObjectArguments;
    if (arguments == null) return false;
    return _containsExpectedValues(arguments, expectedArguments);
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      if (recoveredAlias) 'rawName': rawName,
      'argumentsJson': argumentsJson,
      'argumentsJsonValid': hasJsonObjectArguments,
      if (recoveredStringifiedArguments) 'recoveredStringifiedArguments': true,
      'phase': phase.name,
      'turn': turn,
    };
  }
}

class LocalTaskAgentEvalCaseResult {
  const new({
    required this.profile,
    required this.scenario,
    required this.provider,
    required this.latencyMs,
    required this.toolCalls,
    required this.failureCategory,
    this.inputTokens,
    this.outputTokens,
    this.thoughtsTokens,
    this.cachedInputTokens,
    this.finalContent,
    this.usedForcedReportRetry = false,
    this.reportEditorAttempts = 0,
    this.reportEditorValidationIssues = const [],
    this.reportEditorRejectedReport,
    this.errorMessage,
    this.consumption = const [],
    this.assistantTurns = 0,
  });

  /// How many replies the model gave in the case, text-only ones included.
  final int assistantTurns;

  final LocalTaskAgentEvalProfile profile;
  final LocalTaskAgentEvalScenario scenario;
  final AiConfigInferenceProvider provider;
  final int latencyMs;
  final int? inputTokens;
  final int? outputTokens;
  final int? thoughtsTokens;
  final int? cachedInputTokens;
  final String? finalContent;
  final bool usedForcedReportRetry;
  final int reportEditorAttempts;
  final List<TaskAgentReportRevisionIssue> reportEditorValidationIssues;

  /// The editor's last rejected candidate, showing why a repair failed.
  final TaskAgentReportDraft? reportEditorRejectedReport;
  final String? errorMessage;
  final List<LocalTaskAgentEvalToolCall> toolCalls;
  final LocalTaskAgentEvalFailureCategory failureCategory;

  /// Billing and energy for this case. The Melious non-streaming path fills it
  /// in; an empty list means nothing was reported, never that nothing was paid.
  final List<AiConsumptionEvent> consumption;

  bool get passed => failureCategory == LocalTaskAgentEvalFailureCategory.none;

  /// The tools each assistant turn called, in the shape of the app's wake log
  /// line (`wakeConversationTrace`): `[a,b] → [text] → [c]`. Calls one turn
  /// made together share a bracket, so a model that spends a round trip per
  /// tool shows up as one bracket per tool; a reply without a tool call is
  /// `[text]`, so a wake that only answered in prose reads `[text]`. The
  /// report editor's own record is no model turn and stays out.
  String get turnTrace {
    final turns = <int, List<String>>{};
    for (final call in toolCalls) {
      if (call.turn > 0) turns.putIfAbsent(call.turn, () => []).add(call.name);
    }
    final last = turns.keys.fold(assistantTurns, (a, b) => a > b ? a : b);
    return [
      for (var turn = 1; turn <= last; turn++)
        '[${turns[turn]?.join(',') ?? 'text'}]',
    ].join(' → ');
  }

  /// Total reported energy for this case in watt-hours, or null when the
  /// provider sent none.
  double? get energyWh {
    final values = consumption
        .map((event) => event.energyKwh)
        .whereType<double>()
        .toList();
    return values.isEmpty ? null : values.reduce((a, b) => a + b) * 1000;
  }

  /// Total billed credits for this case, or null when nothing was reported.
  ///
  /// Never zero-defaulted: a missing bill is not a free run, and averaging a
  /// silent zero into a per-model figure understates exactly the models whose
  /// telemetry is patchy.
  double? get credits {
    final values = consumption
        .map((event) => event.credits)
        .whereType<double>()
        .toList();
    return values.isEmpty ? null : values.reduce((a, b) => a + b);
  }

  LocalTaskAgentEvalToolCall? get reportToolCall {
    for (final call in toolCalls.reversed) {
      if (call.name == TaskAgentToolNames.updateReport) return call;
    }
    return null;
  }

  String get reportText => reportToolCall?.argumentsJson ?? '';

  int get qualityCheckCount =>
      scenario.requiredReportTermGroups.length +
      scenario.forbiddenReportTerms.length +
      scenario.forbiddenReportClaims.length +
      scenario.forbiddenToolNames.length +
      scenario.requiredToolArgumentTermGroups.values.fold<int>(
        0,
        (sum, groups) => sum + groups.length,
      ) +
      scenario.forbiddenToolArgumentTerms.values.fold<int>(
        0,
        (sum, terms) => sum + terms.length,
      ) +
      (scenario.checklistReopeningEvidence.isEmpty ? 0 : 1);

  int get passedQualityCheckCount {
    if (scenario.requiresReport && reportToolCall == null) return 0;
    final normalizedReport = reportText.toLowerCase();
    var passed = scenario.requiredReportTermGroups
        .where((group) => containsAnyEvalTerm(normalizedReport, group))
        .length;
    passed += scenario.forbiddenReportTerms
        .where((term) => !normalizedReport.contains(term.toLowerCase()))
        .length;
    passed += scenario.forbiddenReportClaims
        .where(
          (claim) => !containsAffirmativeReportClaim(normalizedReport, claim),
        )
        .length;
    passed += scenario.forbiddenToolNames
        .where((name) => toolCalls.every((call) => call.name != name))
        .length;
    for (final entry in scenario.requiredToolArgumentTermGroups.entries) {
      final arguments = toolCalls
          .where((call) => call.name == entry.key)
          .map((call) => call.argumentsJson)
          .join('\n')
          .toLowerCase();
      passed += entry.value
          .where((group) => containsAnyEvalTerm(arguments, group))
          .length;
    }
    for (final entry in scenario.forbiddenToolArgumentTerms.entries) {
      final arguments = toolCalls
          .where((call) => call.name == entry.key)
          .map((call) => call.argumentsJson)
          .join('\n')
          .toLowerCase();
      passed += entry.value
          .where((term) => !arguments.contains(term.toLowerCase()))
          .length;
    }
    if (scenario.checklistReopeningEvidence.isNotEmpty &&
        _hasValidChecklistReopenings(scenario, toolCalls)) {
      passed++;
    }
    return passed;
  }

  /// Null when the scenario declares no quality checks at all.
  ///
  /// This used to be 1, which reads in a report exactly like a scenario that
  /// passed everything it was asked — the vacuous pass the goal suite's
  /// inflated first table was made of. A scenario with nothing to check has
  /// no quality score, and the aggregate must skip it rather than average a
  /// free 1.0 into the total.
  double? get qualityScore => qualityCheckCount == 0
      ? null
      : passedQualityCheckCount / qualityCheckCount;

  Map<String, Object?> toJson() {
    return {
      'profileName': profile.name,
      'providerModelId': profile.providerModelId,
      'modelClass': profile.modelClass,
      'scenarioId': scenario.id,
      'provider': {
        'id': provider.id,
        'name': provider.name,
        'type': provider.inferenceProviderType.name,
        'baseUrl': provider.baseUrl,
      },
      'latencyMs': latencyMs,
      'inputTokens': inputTokens,
      'outputTokens': outputTokens,
      'thoughtsTokens': thoughtsTokens,
      'cachedInputTokens': cachedInputTokens,
      'finalContentLength': finalContent?.length ?? 0,
      'toolCallCount': toolCalls.length,
      'toolCallNames': toolCalls.map((call) => call.name).toList(),
      'turns': turnTrace,
      'expectedToolNames': scenario.expectedToolCalls
          .map((call) => call.name)
          .toList(),
      'failureCategory': failureCategory.name,
      'credits': credits,
      'energyWh': energyWh,
      'qualityChecksPassed': passedQualityCheckCount,
      'qualityCheckCount': qualityCheckCount,
      'qualityScore': qualityScore,
      'finalContent': finalContent,
      'usedForcedReportRetry': usedForcedReportRetry,
      'reportEditorAttempts': reportEditorAttempts,
      'reportEditorValidationIssues': reportEditorValidationIssues
          .map((issue) => issue.name)
          .toList(),
      if (reportEditorRejectedReport case final rejected?)
        'reportEditorRejectedReport': rejected.toJson(),
      'errorMessage': errorMessage,
      'toolCalls': toolCalls.map((call) => call.toJson()).toList(),
    };
  }
}

class LocalTaskAgentEvalReport {
  const new({
    required this.provider,
    required this.profiles,
    required this.scenarios,
    required this.results,
    required this.temperature,
    required this.executionMode,
    this.reasoningEffort,
    this.reportEditorModelId,
    this.reportEditorMaxAttempts = 1,
  });

  final AiConfigInferenceProvider provider;
  final List<LocalTaskAgentEvalProfile> profiles;
  final List<LocalTaskAgentEvalScenario> scenarios;
  final List<LocalTaskAgentEvalCaseResult> results;
  final double temperature;
  final LocalTaskAgentEvalExecutionMode executionMode;
  final ReasoningEffort? reasoningEffort;
  final String? reportEditorModelId;
  final int reportEditorMaxAttempts;

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  Map<String, Object?> toJson() {
    return {
      'schemaVersion': 6,
      'kind': localTaskAgentEvalKind,
      'temperature': temperature,
      'executionMode': executionMode.name,
      'reasoningEffort': reasoningEffort?.name,
      'reportEditorModelId': reportEditorModelId,
      'reportEditorMaxAttempts': reportEditorMaxAttempts,
      'provider': {
        'id': provider.id,
        'name': provider.name,
        'type': provider.inferenceProviderType.name,
        'baseUrl': provider.baseUrl,
      },
      'profiles': profiles.map((profile) => profile.toJson()).toList(),
      'scenarios': scenarios.map((scenario) => scenario.toJson()).toList(),
      'results': results.map((result) => result.toJson()).toList(),
    };
  }

  String toMarkdown() {
    final buffer = StringBuffer()
      ..writeln('# Local Task-Agent Inference Eval')
      ..writeln()
      ..writeln(
        'Provider: `${provider.name}` (${provider.inferenceProviderType.name}) '
        'at `${provider.baseUrl}`',
      )
      ..writeln(
        'Execution: `${executionMode.name}` at temperature `$temperature`; '
        'reasoning effort `${reasoningEffort?.name ?? 'modelDefault'}`; '
        'report editor `${reportEditorModelId ?? 'profileModel'}` '
        '(max attempts `$reportEditorMaxAttempts`)',
      )
      ..writeln()
      ..writeln(
        '| Profile | Model | Scenario | Prompt | Pass | Quality | Retry | Latency | Tool calls | Failure |',
      )
      ..writeln(
        '| --- | --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- |',
      );

    for (final result in results) {
      final toolNames = result.turnTrace;
      buffer.writeln(
        '| ${result.profile.name} | `${result.profile.providerModelId}` | '
        '${result.scenario.id} | ${result.scenario.promptVariant.name} | '
        '${result.passed ? 'yes' : 'no'} | '
        '${result.qualityScore == null ? 'n/a' : '${(result.qualityScore! * 100).round()}%'} | '
        '${result.usedForcedReportRetry ? 'yes' : 'no'} | '
        '${result.latencyMs} ms | ${toolNames.isEmpty ? '-' : toolNames} | '
        '${result.failureCategory.name} |',
      );
    }

    // Observed cost, per model. Deliberately after the pass table and clearly
    // separated from it: these numbers are what the run was billed, not a
    // target, and they are the only column that separates models the scenarios
    // cannot.
    final modelNames = <String>[
      for (final profile in profiles) profile.name,
    ];
    buffer
      ..writeln()
      ..writeln('## Cost (observed, not a target)')
      ..writeln()
      ..writeln('| Profile | Cases | Billed | Credits | Wh | Credits/case* |')
      ..writeln('| --- | ---: | ---: | ---: | ---: | ---: |');
    for (final name in modelNames) {
      final cases = results.where((r) => r.profile.name == name).toList();
      final credited = cases
          .map((result) => result.credits)
          .whereType<double>()
          .toList();
      final energies = cases
          .map((result) => result.energyWh)
          .whereType<double>()
          .toList();
      final credits = credited.isEmpty
          ? null
          : credited.reduce((a, b) => a + b);
      // Divided by REPORTED cases, never by all of them: missing telemetry has
      // to widen the uncertainty rather than masquerade as a free case.
      final perCase = credits == null ? null : credits / credited.length;
      final energyWh = energies.isEmpty
          ? null
          : energies.reduce((a, b) => a + b);
      buffer.writeln(
        '| $name | ${cases.length} | ${credited.length} | '
        '${credits?.toStringAsFixed(6) ?? 'not reported'} | '
        '${energyWh?.toStringAsFixed(3) ?? 'not reported'} | '
        '${perCase?.toStringAsFixed(6) ?? 'not reported'} |',
      );
    }
    buffer
      ..writeln()
      ..writeln(
        r'\* over billed cases only. A case the provider did not bill is '
        'excluded rather than counted as free.',
      )
      ..writeln()
      ..writeln('## Case Details');
    for (final result in results) {
      buffer
        ..writeln()
        ..writeln(
          '### ${result.profile.name} / ${result.scenario.id}',
        )
        ..writeln()
        ..writeln(
          'Deterministic quality: ${result.passedQualityCheckCount}/'
          '${result.qualityCheckCount}.',
        );
      if (result.finalContent case final content? when content.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln('Final assistant content:')
          ..writeln()
          ..writeln('```text')
          ..writeln(content)
          ..writeln('```');
      }
      for (final call in result.toolCalls) {
        buffer
          ..writeln()
          ..writeln('`${call.phase.name}` / `${call.name}`')
          ..writeln()
          ..writeln('```json')
          ..writeln(call.argumentsJson)
          ..writeln('```');
      }
    }

    final failures = results.where((result) => !result.passed);
    if (failures.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## Failures');
      for (final result in failures) {
        buffer.writeln(
          '- `${result.profile.name}` / `${result.scenario.id}`: '
          '${result.failureCategory.name}',
        );
      }
    }

    return buffer.toString();
  }
}

/// Wake-run key for one eval case — the consumption-event join key.
///
/// Billing rides on this. `ConversationRepository` records a consumption event
/// per turn only when an `AiInteractionCapture` is registered, and the Melious
/// `billing_cost` / `environment_impact` side-channel arrives with it. Without
/// a key the events cannot be attributed back to the case that paid for them,
/// which is why every cost figure quoted for this suite before now was
/// inferred from token counts rather than read from a bill.
String localTaskAgentEvalWakeRunKey(String profileName, String scenarioId) =>
    'task-eval:$scenarioId:$profileName';

class LocalTaskAgentInferenceEvalRunner {
  new({
    required this.provider,
    required this.conversationRepository,
    required this.inferenceRepository,
    this.temperature = 0.3,
    this.forceReportRetry = true,
    this.executionMode = LocalTaskAgentEvalExecutionMode.singlePass,
    this.reasoningEffort,
    this.reportEditorModelId,
    this.reportEditorMaxAttempts = 1,
    this.consumptionForWakeRunKey,
  }) : assert(
         reportEditorMaxAttempts >= 1 && reportEditorMaxAttempts <= 3,
         'reportEditorMaxAttempts must be between 1 and 3.',
       );

  final AiConfigInferenceProvider provider;
  final ConversationRepository conversationRepository;
  final InferenceRepositoryInterface inferenceRepository;

  /// Consumption events recorded for a case, looked up by its wake-run key.
  ///
  /// Injected rather than read here so the runner stays independent of how the
  /// capture bench is registered, exactly as the goal suite does it. Null in
  /// offline tests, where nothing is billed.
  final List<AiConsumptionEvent> Function(String wakeRunKey)?
  consumptionForWakeRunKey;
  final double temperature;
  final bool forceReportRetry;
  final LocalTaskAgentEvalExecutionMode executionMode;
  final ReasoningEffort? reasoningEffort;
  final String? reportEditorModelId;
  final int reportEditorMaxAttempts;

  String? get _effectiveReportEditorModelId =>
      executionMode == LocalTaskAgentEvalExecutionMode.productionRouting
      ? meliousQwen35122BA10BModelId
      : reportEditorModelId;

  int get _effectiveReportEditorMaxAttempts =>
      executionMode == LocalTaskAgentEvalExecutionMode.productionRouting
      ? TaskAgentReportEditor.productionMaxAttempts
      : reportEditorMaxAttempts;

  Future<LocalTaskAgentEvalReport> run({
    required List<LocalTaskAgentEvalProfile> profiles,
    required List<LocalTaskAgentEvalScenario> scenarios,
  }) async {
    final results = <LocalTaskAgentEvalCaseResult>[];
    for (final profile in profiles) {
      for (final scenario in scenarios) {
        try {
          results.add(await _runScenario(profile, scenario));
        } catch (error) {
          results.add(
            _inferenceFailedResult(
              profile: profile,
              scenario: scenario,
              latencyMs: 0,
              toolCalls: const [],
              error: error,
            ),
          );
        }
      }
    }
    return LocalTaskAgentEvalReport(
      provider: provider,
      profiles: profiles,
      scenarios: scenarios,
      results: results,
      temperature: temperature,
      executionMode: executionMode,
      reasoningEffort: reasoningEffort,
      reportEditorModelId: _effectiveReportEditorModelId,
      reportEditorMaxAttempts: _effectiveReportEditorMaxAttempts,
    );
  }

  Future<LocalTaskAgentEvalCaseResult> _runScenario(
    LocalTaskAgentEvalProfile profile,
    LocalTaskAgentEvalScenario scenario,
  ) async {
    final stopwatch = Stopwatch()..start();
    final strategy = _LocalTaskAgentEvalStrategy(scenario: scenario);
    final wakeRunKey = localTaskAgentEvalWakeRunKey(profile.name, scenario.id);
    final systemPrompt = _buildEvalSystemPrompt(
      scenario.promptVariant,
      modelId: profile.providerModelId,
      reportDirective: scenario.reportDirective,
    );
    final conversationId = conversationRepository.createConversation(
      systemMessage: systemPrompt,
      maxTurns:
          scenario.maxTurns +
          (executionMode == LocalTaskAgentEvalExecutionMode.singlePass ? 0 : 1),
    );
    final manager = conversationRepository.getConversation(conversationId);
    InferenceUsage? usage;
    var usedForcedReportRetry = false;

    try {
      try {
        final allTools = buildLocalTaskAgentEvalTools(
          promptVariant: scenario.promptVariant,
        );
        final mutationTools =
            executionMode == LocalTaskAgentEvalExecutionMode.twoPass
            ? allTools
                  .where(
                    (tool) =>
                        tool.function.name != TaskAgentToolNames.updateReport,
                  )
                  .toList(growable: false)
            : allTools;
        usage = await conversationRepository.sendMessage(
          conversationId: conversationId,
          message: scenario.userMessage,
          model: profile.providerModelId,
          provider: provider,
          inferenceRepo: inferenceRepository,
          // The eval owns failure classification and resumption. A transport
          // error must not fall through to report recovery as a normal stop.
          rethrowInferenceErrors: true,
          tools: mutationTools,
          temperature: temperature,
          strategy: strategy,
          consumptionAgentId: 'task_agent:eval',
          consumptionWakeRunKey: wakeRunKey,
          consumptionThreadId: scenario.id,
        );
        var reportRevisionCompleted = true;
        var reportRevisionValid = true;
        var reportEditorAttempts = 0;
        var reportEditorValidationIssues = <TaskAgentReportRevisionIssue>[];
        TaskAgentReportDraft? reportEditorRejectedReport;
        void includeUsage(InferenceUsage? additionalUsage) {
          if (additionalUsage == null) return;
          final currentUsage = usage;
          usage = currentUsage == null
              ? additionalUsage
              : currentUsage.merge(additionalUsage);
        }

        void applyEditResult(_LocalTaskAgentReportEditingResult editResult) {
          reportRevisionCompleted = editResult.completed;
          reportEditorValidationIssues = editResult.validationIssues;
          reportRevisionValid = reportEditorValidationIssues.isEmpty;
          reportEditorAttempts = editResult.attempts;
          reportEditorRejectedReport = editResult.rejectedReport;
          includeUsage(editResult.usage);
        }

        Future<void> runForcedReportPass(String message) async {
          usedForcedReportRetry = true;
          strategy.beginReportPass();
          final retryUsage = await conversationRepository.sendMessage(
            conversationId: conversationId,
            message: message,
            model: profile.providerModelId,
            provider: provider,
            inferenceRepo: inferenceRepository,
            rethrowInferenceErrors: true,
            // Same key: a forced retry is part of what the case cost, not a
            // separate wake. Billing it elsewhere would understate the price
            // of the models that need the retry most.
            consumptionAgentId: 'task_agent:eval',
            consumptionWakeRunKey: wakeRunKey,
            consumptionThreadId: scenario.id,
            tools: allTools
                .where(
                  (tool) =>
                      tool.function.name == TaskAgentToolNames.updateReport,
                )
                .toList(growable: false),
            toolChoice: const ToolChoiceFunction(
              name: TaskAgentToolNames.updateReport,
            ),
            temperature: temperature,
            strategy: strategy,
          );
          includeUsage(retryUsage);
        }

        final plannedReportPass =
            executionMode == LocalTaskAgentEvalExecutionMode.twoPass &&
            scenario.requiresReport;
        final plannedReportRevision =
            executionMode == LocalTaskAgentEvalExecutionMode.reportRevision &&
            scenario.requiresReport &&
            strategy.hasReport;
        final plannedReportEditing =
            executionMode == LocalTaskAgentEvalExecutionMode.reportEditing &&
            scenario.requiresReport &&
            strategy.hasReport;
        final plannedProductionRouting =
            executionMode == LocalTaskAgentEvalExecutionMode.productionRouting;
        final recoverMissingInitialReport =
            forceReportRetry &&
            scenario.isFirstWake &&
            scenario.requiresReport &&
            !strategy.hasReport;
        if (plannedProductionRouting) {
          if (recoverMissingInitialReport) {
            await runForcedReportPass(_missingInitialReportPrompt);
          }
          // Production's own decision, not a copy of it: the eval measures the
          // route the workflow actually takes, and cannot drift from it.
          final route = TaskAgentReportEditor.routeFor(
            providerType: provider.inferenceProviderType,
            modelId: profile.providerModelId,
          );
          if (scenario.requiresReport && strategy.hasReport) {
            final materialTaskState = buildLocalTaskAgentEvalMaterialTaskState(
              strategy.toolCalls,
              currentDueDate: scenario.currentDueDate,
              currentEstimateMinutes: scenario.currentEstimateMinutes,
              currentPriority: scenario.currentPriority,
            );
            final initialValidationIssues =
                route == TaskAgentReportRoute.detected
                ? TaskAgentReportEditor.detectDirectQwenRegressions(
                    languageCode:
                        materialTaskState['languageCode'] as String? ??
                        scenario.languageCode,
                    materialTaskState: materialTaskState,
                    report: strategy.latestReportArguments!,
                  ).toSet()
                : const <TaskAgentReportRevisionIssue>{};
            if (route == TaskAgentReportRoute.alwaysEdited ||
                initialValidationIssues.isNotEmpty) {
              usedForcedReportRetry = true;
              applyEditResult(
                await _editReport(
                  profile: profile,
                  scenario: scenario,
                  strategy: strategy,
                  wakeRunKey: wakeRunKey,
                  initialValidationIssues: initialValidationIssues,
                ),
              );
            }
          }
        } else if (plannedReportEditing) {
          usedForcedReportRetry = true;
          applyEditResult(
            await _editReport(
              profile: profile,
              scenario: scenario,
              strategy: strategy,
              wakeRunKey: wakeRunKey,
            ),
          );
        } else if (plannedReportPass ||
            plannedReportRevision ||
            recoverMissingInitialReport) {
          await runForcedReportPass(
            plannedReportRevision
                ? 'Audit the `update_report` draft you just produced against '
                      'the original task context. Rebuild its public fact set '
                      'from evidence before writing. Use `pending` unless the '
                      'source explicitly records that work started, and treat '
                      'a checked item as only user-marked complete unless a '
                      'real-world outcome is stated. Include only facts tied '
                      'to current actions or active constraints; do not '
                      'discuss source filtering. Replace the draft by calling '
                      '`update_report` exactly once with a distinct concise '
                      '`oneLiner`, `tldr`, and free-form markdown `content`. '
                      'Do not respond with anything else.'
                : plannedReportPass
                ? 'The mutation phase is complete. Review the original task '
                      'context and all tool results, then call `update_report` '
                      'exactly once. Supply a concise `oneLiner`, a 1-3 '
                      'sentence `tldr`, and the full markdown `content`. '
                      'Describe the resulting task state and current next '
                      'actions, not your tool usage. Do not respond with '
                      'anything else.'
                : _missingInitialReportPrompt,
          );
        }

        stopwatch.stop();

        var finalContent = _extractFinalAssistantContent(manager);
        final classifiedFailure = !reportRevisionCompleted
            ? LocalTaskAgentEvalFailureCategory.missingReportRevision
            : !reportRevisionValid
            ? LocalTaskAgentEvalFailureCategory.invalidReportRevision
            : _classifyResult(
                scenario: scenario,
                toolCalls: strategy.toolCalls,
                finalContent: finalContent,
                hasReport: strategy.hasReport,
              );
        final failureCategory =
            classifiedFailure ==
                    LocalTaskAgentEvalFailureCategory.emptyResponse &&
                usage == null &&
                !_hasAssistantMessage(manager)
            ? LocalTaskAgentEvalFailureCategory.inferenceFailed
            : classifiedFailure;
        if (failureCategory ==
                LocalTaskAgentEvalFailureCategory.inferenceFailed &&
            finalContent == null) {
          finalContent =
              manager?.lastError ??
              'Inference failed before the model returned a response.';
        }

        return LocalTaskAgentEvalCaseResult(
          profile: profile,
          scenario: scenario,
          provider: provider,
          latencyMs: stopwatch.elapsedMilliseconds,
          inputTokens: usage?.inputTokens,
          outputTokens: usage?.outputTokens,
          thoughtsTokens: usage?.thoughtsTokens,
          cachedInputTokens: usage?.cachedInputTokens,
          finalContent: finalContent,
          usedForcedReportRetry: usedForcedReportRetry,
          reportEditorAttempts: reportEditorAttempts,
          reportEditorValidationIssues: reportEditorValidationIssues,
          reportEditorRejectedReport: reportEditorRejectedReport,
          errorMessage: manager?.lastError,
          toolCalls: strategy.toolCalls,
          failureCategory: failureCategory,
          consumption: consumptionForWakeRunKey?.call(wakeRunKey) ?? const [],
          assistantTurns: _assistantTurns(manager),
        );
      } catch (error) {
        stopwatch.stop();
        return _inferenceFailedResult(
          profile: profile,
          scenario: scenario,
          latencyMs: stopwatch.elapsedMilliseconds,
          toolCalls: strategy.toolCalls,
          error: error,
          usage: usage,
          usedForcedReportRetry: usedForcedReportRetry,
          consumption: consumptionForWakeRunKey?.call(wakeRunKey) ?? const [],
        );
      }
    } finally {
      conversationRepository.deleteConversation(conversationId);
    }
  }

  Future<_LocalTaskAgentReportEditingResult> _editReport({
    required LocalTaskAgentEvalProfile profile,
    required LocalTaskAgentEvalScenario scenario,
    required _LocalTaskAgentEvalStrategy strategy,
    required String wakeRunKey,
    Set<TaskAgentReportRevisionIssue> initialValidationIssues = const {},
  }) async {
    final materialTaskState = buildLocalTaskAgentEvalMaterialTaskState(
      strategy.toolCalls,
      currentDueDate: scenario.currentDueDate,
      currentEstimateMinutes: scenario.currentEstimateMinutes,
      currentPriority: scenario.currentPriority,
    );
    final result =
        await TaskAgentReportEditor(
          conversationRepository: conversationRepository,
          inferenceRepository: inferenceRepository,
          provider: provider,
          modelId: _effectiveReportEditorModelId ?? profile.providerModelId,
          maxAttempts: _effectiveReportEditorMaxAttempts,
          temperature: temperature,
        ).edit(
          draft: TaskAgentReportDraft.fromJson(
            strategy.latestReportArguments!,
          )!,
          languageCode: scenario.languageCode,
          materialTaskState: materialTaskState,
          reportDirective: _effectiveEvalReportDirective(
            profile: profile,
            scenario: scenario,
          ),
          initialValidationIssues: initialValidationIssues,
          // The editor is billed work this case caused, so it bills to this
          // case. Without the key its one-to-three calls are recorded
          // unattributed and filtered out of the cost table, which would
          // understate exactly the routes that edit — `productionRouting`
          // always edits Mistral and `reportEditing` always edits everything.
          consumptionAgentId: 'task_agent:eval',
          consumptionWakeRunKey: wakeRunKey,
          consumptionThreadId: scenario.id,
        );
    final revision = result.revision;
    if (revision != null) {
      strategy.recordEditedReport(revision);
    }

    return _LocalTaskAgentReportEditingResult(
      completed: result.hadRevision,
      attempts: result.attempts,
      validationIssues: result.validationIssues,
      usage: result.usage,
      rejectedReport: result.rejectedReport,
    );
  }

  /// Preserve completed-call telemetry when a later inference request fails.
  LocalTaskAgentEvalCaseResult _inferenceFailedResult({
    required LocalTaskAgentEvalProfile profile,
    required LocalTaskAgentEvalScenario scenario,
    required int latencyMs,
    required List<LocalTaskAgentEvalToolCall> toolCalls,
    required Object error,
    InferenceUsage? usage,
    bool usedForcedReportRetry = false,
    List<AiConsumptionEvent> consumption = const [],
  }) {
    return LocalTaskAgentEvalCaseResult(
      profile: profile,
      scenario: scenario,
      provider: provider,
      latencyMs: latencyMs,
      inputTokens: usage?.inputTokens,
      outputTokens: usage?.outputTokens,
      thoughtsTokens: usage?.thoughtsTokens,
      cachedInputTokens: usage?.cachedInputTokens,
      usedForcedReportRetry: usedForcedReportRetry,
      consumption: consumption,
      finalContent: 'Inference failed with exception: $error',
      errorMessage: error.toString(),
      toolCalls: toolCalls,
      failureCategory: LocalTaskAgentEvalFailureCategory.inferenceFailed,
    );
  }
}

class _LocalTaskAgentReportEditingResult {
  const new({
    required this.completed,
    required this.attempts,
    required this.validationIssues,
    required this.usage,
    this.rejectedReport,
  });

  final bool completed;
  final int attempts;
  final List<TaskAgentReportRevisionIssue> validationIssues;
  final InferenceUsage? usage;
  final TaskAgentReportDraft? rejectedReport;
}

class _LocalTaskAgentEvalStrategy extends ConversationStrategy {
  new({required this.scenario});

  final LocalTaskAgentEvalScenario scenario;
  final _toolCalls = <LocalTaskAgentEvalToolCall>[];
  LocalTaskAgentEvalToolCallPhase _phase = LocalTaskAgentEvalToolCallPhase.main;
  bool hasReport = false;

  List<LocalTaskAgentEvalToolCall> get toolCalls =>
      List.unmodifiable(_toolCalls);

  Map<String, dynamic>? get latestReportArguments {
    for (final call in _toolCalls.reversed) {
      if (call.name == TaskAgentToolNames.updateReport) {
        final arguments = call.jsonObjectArguments;
        // Sections or a plain Markdown body: the draft carries both as the
        // Markdown `content` the editor and the detector read.
        final draft = arguments == null
            ? null
            : TaskAgentReportDraft.fromJson(arguments);
        if (draft != null) return draft.toJson();
      }
    }
    return null;
  }

  void beginReportPass() {
    _phase = LocalTaskAgentEvalToolCallPhase.reportPass;
  }

  void recordEditedReport(TaskAgentReportDraft report) {
    _toolCalls.add(
      LocalTaskAgentEvalToolCall(
        name: TaskAgentToolNames.updateReport,
        // The editor's sections too, so a run shows whether it kept them.
        argumentsJson: jsonEncode({
          ...report.toJson(),
          if (report.sections.isNotEmpty)
            'sections': [
              for (final section in report.sections) section.toJson(),
            ],
        }),
        phase: LocalTaskAgentEvalToolCallPhase.reportPass,
      ),
    );
    hasReport = true;
  }

  @override
  Future<ConversationAction> processToolCalls({
    required List<ToolCall> toolCalls,
    required ConversationManager manager,
  }) async {
    for (final call in toolCalls) {
      final recorded = LocalTaskAgentEvalToolCall(
        name: call.function.name,
        argumentsJson: call.function.arguments,
        phase: _phase,
        // The reply making these calls is already in the conversation, so
        // this counts every reply so far, the ones without a tool call too.
        turn: _assistantTurns(manager),
      );
      _toolCalls.add(recorded);

      final args = recorded.jsonObjectArguments;
      // Mirror TaskToolDispatcher in both directions. An unregistered name is
      // an error the model can recover from, not a success — confirming a
      // fabricated tool made the harness measure something the app never does.
      // But a near-miss the app resolves must be answered the way the app
      // answers it, so `recorded.name` (resolved) drives this, not the raw
      // name: telling a model its accepted call was unknown is the same defect
      // pointing the other way.
      final isKnownTool = isKnownTaskAgentToolName(recorded.name);
      final response = localTaskAgentEvalToolResponse(
        toolName: recorded.name,
        hasValidJsonArguments: args != null,
      );
      if (isKnownTool &&
          recorded.name == TaskAgentToolNames.updateReport &&
          args != null &&
          TaskAgentReportDraft.fromJson(args) != null) {
        hasReport = true;
      }

      manager.addToolResponse(
        toolCallId: call.id,
        response: response,
      );
    }

    return hasReport
        ? ConversationAction.complete
        : ConversationAction.continueConversation;
  }

  // ConversationRepository enforces the turn limit directly and does not call
  // this legacy strategy hook.
  // coverage:ignore-start
  @override
  bool shouldContinue(ConversationManager manager) => manager.canContinue();
  // coverage:ignore-end

  @override
  String? getContinuationPrompt(ConversationManager manager) {
    if (hasReport) return null;
    return 'Continue. If you have finished your analysis, call '
        '`update_report` with `oneLiner`, `tldr`, and `sections` if the '
        'report would materially change; otherwise finish with a brief '
        'plain-text note.';
  }
}

LocalTaskAgentEvalFailureCategory _classifyResult({
  required LocalTaskAgentEvalScenario scenario,
  required List<LocalTaskAgentEvalToolCall> toolCalls,
  required String? finalContent,
  required bool hasReport,
}) {
  if (toolCalls.isEmpty && (finalContent == null || finalContent.isEmpty)) {
    return LocalTaskAgentEvalFailureCategory.emptyResponse;
  }

  if (toolCalls.any((call) => !call.hasJsonObjectArguments)) {
    return LocalTaskAgentEvalFailureCategory.invalidToolArguments;
  }

  if (toolCalls.any(
    (call) => scenario.forbiddenToolNames.contains(call.name),
  )) {
    return LocalTaskAgentEvalFailureCategory.forbiddenToolCall;
  }

  final expectedNames = scenario.expectedToolCalls
      .map((expected) => expected.name)
      .toSet();
  final allowedNames = {...expectedNames, ...scenario.allowedExtraToolNames};
  if (toolCalls.any((call) => !allowedNames.contains(call.name))) {
    return LocalTaskAgentEvalFailureCategory.unexpectedToolCall;
  }

  if (!_hasValidChecklistReopenings(scenario, toolCalls)) {
    return LocalTaskAgentEvalFailureCategory.forbiddenToolArguments;
  }

  for (final expected in scenario.expectedToolCalls) {
    final matchingCalls = toolCalls
        .where((call) => call.name == expected.name)
        .toList(growable: false);
    if (matchingCalls.isEmpty) {
      return LocalTaskAgentEvalFailureCategory.missingExpectedToolCall;
    }
    if (!matchingCalls.any(expected.matches)) {
      return LocalTaskAgentEvalFailureCategory.argumentMismatch;
    }
  }

  if (scenario.requiresReport && !hasReport) {
    return LocalTaskAgentEvalFailureCategory.missingReport;
  }

  final reportText =
      _latestReportCall(toolCalls)?.argumentsJson.toLowerCase() ?? '';
  if (scenario.requiredReportTermGroups.any(
    (group) => !containsAnyEvalTerm(reportText, group),
  )) {
    return LocalTaskAgentEvalFailureCategory.missingRequiredContent;
  }
  if (scenario.forbiddenReportTerms.any(
    (term) => reportText.contains(term.toLowerCase()),
  )) {
    return LocalTaskAgentEvalFailureCategory.forbiddenReportContent;
  }
  // Internal IDs are forbidden terms; unsupported completion claims are
  // checked separately so a report may legitimately negate them.
  if (scenario.forbiddenReportClaims.any(
    (claim) => containsAffirmativeReportClaim(reportText, claim),
  )) {
    return LocalTaskAgentEvalFailureCategory.forbiddenReportClaim;
  }
  for (final entry in scenario.requiredToolArgumentTermGroups.entries) {
    final arguments = toolCalls
        .where((call) => call.name == entry.key)
        .map((call) => call.argumentsJson)
        .join('\n')
        .toLowerCase();
    if (entry.value.any((group) => !containsAnyEvalTerm(arguments, group))) {
      return LocalTaskAgentEvalFailureCategory.missingRequiredContent;
    }
  }
  for (final entry in scenario.forbiddenToolArgumentTerms.entries) {
    final arguments = toolCalls
        .where((call) => call.name == entry.key)
        .map((call) => call.argumentsJson)
        .join('\n')
        .toLowerCase();
    if (entry.value.any((term) => arguments.contains(term.toLowerCase()))) {
      return LocalTaskAgentEvalFailureCategory.forbiddenToolArguments;
    }
  }

  return LocalTaskAgentEvalFailureCategory.none;
}

bool _hasValidChecklistReopenings(
  LocalTaskAgentEvalScenario scenario,
  List<LocalTaskAgentEvalToolCall> toolCalls,
) {
  if (scenario.checklistReopeningEvidence.isEmpty) return true;
  for (final call in toolCalls.where(
    (call) => call.name == TaskAgentToolNames.updateChecklistItems,
  )) {
    final items = call.jsonObjectArguments?['items'];
    if (items is! List || items.isEmpty) return false;
    for (final item in items) {
      if (item is! Map<String, dynamic> ||
          item['isChecked'] != false ||
          item.keys.any(
            (key) => !const {'id', 'isChecked', 'reason'}.contains(key),
          )) {
        return false;
      }
      final evidenceGroups = scenario.checklistReopeningEvidence[item['id']];
      final reason = item['reason'];
      if (evidenceGroups == null ||
          reason is! String ||
          reason.trim().length < LottiChecklistUpdateHandler.minReasonLength ||
          evidenceGroups.any(
            (group) => !containsAnyEvalTerm(reason.toLowerCase(), group),
          )) {
        return false;
      }
    }
  }
  return true;
}

LocalTaskAgentEvalToolCall? _latestReportCall(
  List<LocalTaskAgentEvalToolCall> toolCalls,
) {
  for (final call in toolCalls.reversed) {
    if (call.name == TaskAgentToolNames.updateReport) return call;
  }
  return null;
}

/// How many replies the model has given in [manager]'s conversation.
int _assistantTurns(ConversationManager? manager) =>
    manager?.messages.whereType<AssistantMessage>().length ?? 0;

bool _hasAssistantMessage(ConversationManager? manager) {
  if (manager == null) return false;
  return manager.messages.any(
    (message) => message.role == 'assistant',
  );
}

String? _extractFinalAssistantContent(ConversationManager? manager) {
  if (manager == null) return null;
  for (final message in manager.messages.reversed) {
    if (message case ChatMessage(
      role: 'assistant',
    )) {
      final content = (message is AssistantMessage ? message.content : null);
      if (content != null && content.isNotEmpty) return content;
    }
  }
  return null;
}

bool _containsExpectedValues(
  Map<String, dynamic> actual,
  Map<String, Object?> expected,
) {
  for (final entry in expected.entries) {
    if (!actual.containsKey(entry.key)) return false;
    if (!_matchesExpectedValue(actual[entry.key], entry.value)) return false;
  }
  return true;
}

bool _matchesExpectedValue(Object? actual, Object? expected) {
  if (expected is Map<String, Object?>) {
    return actual is Map<String, dynamic> &&
        _containsExpectedValues(actual, expected);
  }
  if (expected is List<Object?>) {
    if (actual is! List || actual.length != expected.length) return false;
    for (var i = 0; i < expected.length; i++) {
      if (!_matchesExpectedValue(actual[i], expected[i])) return false;
    }
    return true;
  }
  return actual == expected;
}
