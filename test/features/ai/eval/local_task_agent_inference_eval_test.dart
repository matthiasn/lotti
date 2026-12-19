import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_call_impact.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_editor.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/inference_repository_interface.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import 'support/eval_text_matchers.dart';
import 'support/local_task_agent_inference_eval.dart';

void main() {
  final provider = AiConfigInferenceProvider(
    id: 'provider-omlx',
    baseUrl: 'http://127.0.0.1:8003/v1',
    apiKey: 'test-key',
    name: 'Local oMLX',
    createdAt: DateTime(2026, 6, 21),
    inferenceProviderType: InferenceProviderType.omlx,
  );

  const profile = LocalTaskAgentEvalProfile(
    name: 'local-model',
    providerModelId: 'local-model-id',
    modelClass: 'local-test',
  );

  test(
    'default scenario uses production task-agent scaffold and expectations',
    () {
      final scenario = defaultLocalTaskAgentWakeScenario();

      expect(
        defaultLocalTaskAgentEvalProfiles.map((profile) => profile.name),
        equals(['qwen36-a35b-a3b-mlx4', 'gemma4-26b-a4b-qat-mlx4']),
      );
      expect(scenario.systemPrompt, contains('You are a Task Agent'));
      expect(scenario.systemPrompt, contains('You are Laura.'));
      expect(scenario.systemPrompt, contains('## Your Personality'));
      expect(scenario.userMessage, contains('## Current Task Context'));
      expect(scenario.userMessage, contains('## Parent Project Context'));
      expect(
        scenario.expectedToolCalls.map((expected) => expected.name),
        equals([
          TaskAgentToolNames.setTaskTitle,
          TaskAgentToolNames.updateTaskEstimate,
          TaskAgentToolNames.updateTaskDueDate,
          TaskAgentToolNames.updateTaskPriority,
        ]),
      );
    },
  );

  test(
    'execution mode parser accepts known modes and rejects unknown input',
    () {
      expect(
        parseLocalTaskAgentEvalExecutionMode('twoPass'),
        LocalTaskAgentEvalExecutionMode.twoPass,
      );
      expect(
        parseLocalTaskAgentEvalExecutionMode('reportRevision'),
        LocalTaskAgentEvalExecutionMode.reportRevision,
      );
      expect(
        parseLocalTaskAgentEvalExecutionMode('reportEditing'),
        LocalTaskAgentEvalExecutionMode.reportEditing,
      );
      expect(
        parseLocalTaskAgentEvalExecutionMode('productionRouting'),
        LocalTaskAgentEvalExecutionMode.productionRouting,
      );
      expect(
        () => parseLocalTaskAgentEvalExecutionMode('parallel'),
        throwsFormatException,
      );
    },
  );

  test('reasoning effort parser accepts empty and known values', () {
    expect(parseLocalTaskAgentEvalReasoningEffort(null), isNull);
    expect(parseLocalTaskAgentEvalReasoningEffort('  '), isNull);
    expect(
      parseLocalTaskAgentEvalReasoningEffort(' high '),
      ReasoningEffort.high,
    );
    expect(
      () => parseLocalTaskAgentEvalReasoningEffort('maximum'),
      throwsFormatException,
    );
  });

  test('report editor attempt parser accepts positive bounded values', () {
    expect(parseLocalTaskAgentEvalReportEditorAttempts(null), 1);
    expect(parseLocalTaskAgentEvalReportEditorAttempts(' 2 '), 2);
    expect(
      () => parseLocalTaskAgentEvalReportEditorAttempts('0'),
      throwsFormatException,
    );
    expect(
      () => parseLocalTaskAgentEvalReportEditorAttempts('4'),
      throwsFormatException,
    );
    expect(
      () => parseLocalTaskAgentEvalReportEditorAttempts('many'),
      throwsFormatException,
    );
  });

  test(
    'task-agent eval tool surface uses the full task-agent registry',
    () {
      final expected = AgentToolRegistry.taskAgentTools
          .map((definition) => definition.name)
          .toList();

      expect(
        buildLocalTaskAgentEvalTools().map((tool) => tool.function.name),
        equals(expected),
      );
      expect(expected, contains(TaskAgentToolNames.updateReport));
      expect(expected, contains(TaskAgentToolNames.recordObservations));
    },
  );

  test('evidence synthesis puts scope policy next to update_report', () {
    final tools = buildLocalTaskAgentEvalTools(
      promptVariant: LocalTaskAgentEvalPromptVariant.evidenceSynthesis,
    );
    final reportTool = tools.singleWhere(
      (tool) => tool.function.name == TaskAgentToolNames.updateReport,
    );
    final mutationTool = tools.singleWhere(
      (tool) => tool.function.name == TaskAgentToolNames.setTaskTitle,
    );
    final reportProperties =
        reportTool.function.parameters!['properties']! as Map<String, dynamic>;

    expect(
      reportTool.function.description,
      allOf(
        contains('stale report claims'),
        contains('out-of-scope concepts completely'),
      ),
    );
    expect(
      mutationTool.function.description,
      isNot(contains('out-of-scope concepts')),
    );
    expect(
      (reportProperties['sections']! as Map<String, dynamic>)['description'],
      contains('as sections, titles in the task language'),
    );
  });

  test(
    'report editor material state keeps values and removes tool handles',
    () {
      final state = buildLocalTaskAgentEvalMaterialTaskState([
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.setTaskTitle,
          argumentsJson: '{"title":"Launch beta"}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateTaskPriority,
          argumentsJson: '{"priority":"P1"}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateTaskDueDate,
          argumentsJson: '{"dueDate":"2026-09-30"}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateTaskEstimate,
          argumentsJson: '{"minutes":90}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.addMultipleChecklistItems,
          argumentsJson:
              '{"items":[{"title":"Ask Ben"},{"title":"Review beta"}]}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.addChecklistItem,
          argumentsJson: '{"title":"Ship beta"}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateChecklistItems,
          argumentsJson: '{"items":[{"id":"private-id","isChecked":true}]}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateReport,
          argumentsJson: '{"oneLiner":"ignored"}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.setTaskTitle,
          argumentsJson: 'invalid',
        ),
      ]);

      expect(state, {
        'title': 'Launch beta',
        'priority': 'P1',
        'dueDate': '2026-09-30',
        'estimateMinutes': 90,
        'newChecklistItems': ['Ask Ben', 'Review beta', 'Ship beta'],
      });
      expect(jsonEncode(state), isNot(contains('private-id')));
      expect(buildLocalTaskAgentEvalMaterialTaskState([]), isEmpty);
    },
  );

  test('eval contracts serialize report and markdown details', () {
    final scenario = defaultLocalTaskAgentWakeScenario();
    final nestedToolCall = LocalTaskAgentEvalToolCall(
      name: TaskAgentToolNames.setTaskTitle,
      argumentsJson: '{"title":"Validate efficient task-agent model","nested":{"items":[1,{"ok":true}]}}',
    );
    final invalidToolCall = LocalTaskAgentEvalToolCall(
      name: TaskAgentToolNames.updateTaskEstimate,
      argumentsJson: '[]',
    );
    final result = LocalTaskAgentEvalCaseResult(
      profile: profile,
      scenario: scenario,
      provider: provider,
      latencyMs: 42,
      inputTokens: 123,
      outputTokens: 45,
      thoughtsTokens: 12,
      cachedInputTokens: 34,
      finalContent: 'The model stopped before writing a valid report.',
      toolCalls: [nestedToolCall, invalidToolCall],
      failureCategory: LocalTaskAgentEvalFailureCategory.invalidToolArguments,
    );
    final report = LocalTaskAgentEvalReport(
      provider: provider,
      profiles: const [profile],
      scenarios: [scenario],
      results: [result],
      temperature: 0.3,
      executionMode: LocalTaskAgentEvalExecutionMode.singlePass,
      reasoningEffort: ReasoningEffort.high,
    );

    expect(profile.toJson(), {
      'name': 'local-model',
      'providerModelId': 'local-model-id',
      'modelClass': 'local-test',
    });
    expect(
      nestedToolCall.containsExpectedArguments({
        'nested': {
          'items': [
            1,
            {'ok': true},
          ],
        },
      }),
      isTrue,
    );
    expect(
      nestedToolCall.containsExpectedArguments({'title': 'wrong'}),
      isFalse,
    );
    expect(invalidToolCall.hasJsonObjectArguments, isFalse);
    expect(invalidToolCall.toJson()['argumentsJsonValid'], isFalse);

    final json = report.toJson();
    expect(json['schemaVersion'], 6);
    expect(json['kind'], localTaskAgentEvalKind);
    expect(json['temperature'], 0.3);
    expect(json['executionMode'], 'singlePass');
    expect(json['reasoningEffort'], 'high');
    expect(json['reportEditorModelId'], isNull);
    expect(json['reportEditorMaxAttempts'], 1);
    expect(
      jsonDecode(report.toPrettyJson()),
      isA<Map<String, Object?>>().having(
        (json) => json['kind'],
        'kind',
        localTaskAgentEvalKind,
      ),
    );
    expect(
      (json['scenarios']! as List<Object?>).single,
      containsPair('maxTurns', scenario.maxTurns),
    );
    expect(nestedToolCall.toJson()['phase'], 'main');
    expect(
      result.toJson()['toolCallNames']! as List<Object?>,
      equals([
        TaskAgentToolNames.setTaskTitle,
        TaskAgentToolNames.updateTaskEstimate,
      ]),
    );
    expect(result.toJson()['thoughtsTokens'], 12);
    expect(result.toJson()['cachedInputTokens'], 34);

    final markdown = report.toMarkdown();
    expect(markdown, contains('| local-model | `local-model-id` |'));
    expect(markdown, contains('reasoning effort `high`'));
    expect(markdown, contains('## Failures'));
    expect(markdown, contains('invalidToolArguments'));
  });

  test('scenarios expose the report language explicitly', () {
    final scenarios = defaultMeliousTaskAgentEvalScenarios();

    expect(
      scenarios
          .firstWhere(
            (scenario) => scenario.id.startsWith('german_voice_plan'),
          )
          .languageCode,
      'de',
    );
    expect(
      scenarios
          .firstWhere(
            (scenario) => scenario.id.startsWith('spanish_mixed_context'),
          )
          .toJson()['languageCode'],
      'es',
    );
    expect(defaultLocalTaskAgentWakeScenario().languageCode, 'en');
  });

  test(
    'follow-up fixtures use production publication context without prior prose',
    () {
      final followUps = defaultMeliousTaskAgentEvalScenarios().where(
        (scenario) => !scenario.isFirstWake,
      );
      expect(followUps, hasLength(3));
      for (final scenario in followUps) {
        expect(
          scenario.userMessage,
          contains(TaskAgentReportPolicy.existingReportContext),
        );
        expect(
          scenario.userMessage,
          contains(TaskAgentReportPolicy.changedEntitiesRule),
        );
        expect(
          scenario.userMessage,
          endsWith('${TaskAgentReportPolicy.closingInstruction}\n'),
        );
        expect(scenario.userMessage, isNot(contains('Previous Agent Report')));
        expect(scenario.userMessage, isNot(contains('## Achieved')));
      }
    },
  );

  test('evolved-directive suite covers realistic reporting contracts', () {
    final scenarios = evolvedReportDirectiveTaskAgentEvalScenarios();

    expect(scenarios, hasLength(7));
    expect(
      scenarios.map((scenario) => scenario.id),
      containsAll([
        'metadata_explicit_evolved_decision_memo',
        'german_voice_plan_evolved_delivery_coach',
        'progress_update_evolved_risk_brief',
        'messy_german_transcript_evolved_plain_language',
        'active_deployment_constraint_evolved_decision_memo',
        'spanish_mixed_context_evolved_localized_partner',
        'external_link_and_completion_evolved_release_evidence',
      ]),
    );
    expect(
      scenarios.map((scenario) => scenario.promptVariant).toSet(),
      {LocalTaskAgentEvalPromptVariant.production},
    );
    expect(
      scenarios.map((scenario) => scenario.reportDirective).toSet(),
      hasLength(6),
    );
    expect(
      scenarios.every(
        (scenario) => (scenario.reportDirective?.length ?? 0) > 300,
      ),
      isTrue,
    );
    expect(
      scenarios.every(
        (scenario) => scenario.systemPrompt.contains(
          scenario.reportDirective!.trim(),
        ),
      ),
      isTrue,
    );

    final plainLanguage = scenarios.firstWhere(
      (scenario) => scenario.id.contains('plain_language'),
    );
    expect(plainLanguage.forbiddenReportTerms, contains('##'));
    expect(
      plainLanguage.toJson()['reportDirective'],
      contains('ordinary Markdown bullets'),
    );

    final decisionMemo = scenarios.first;
    expect(
      decisionMemo.forbiddenReportTerms,
      contains('## decision needed'),
    );

    final localized = scenarios.firstWhere(
      (scenario) => scenario.id.contains('localized_partner'),
    );
    expect(localized.languageCode, 'es');
    expect(
      localized.requiredReportTermGroups,
      contains(equals(['## situación', r'## situaci\u00f3n'])),
    );
  });

  test('Melious matrix covers every configured prompt variant', () {
    final defaultScenarios = defaultMeliousTaskAgentEvalScenarios();
    final scenarios = defaultMeliousTaskAgentEvalScenarios(
      variants: LocalTaskAgentEvalPromptVariant.values,
    );

    expect(defaultMeliousTaskAgentEvalProfiles.map((profile) => profile.name), [
      'mistral-small-4-baseline',
      'qwen3.5-122b-a10b-candidate',
      'deepseek-v4-flash-candidate',
      'glm-5.2-reference',
    ]);
    // 20: the twelve core scenarios, two held-out ones, the three added
    // to give the suite cases that summarising well cannot pass, the
    // dictated time blocks, the new task dictated while its timer runs and
    // the task whose linked pull request is open.
    expect(defaultScenarios, hasLength(20));
    expect(
      defaultScenarios.map((scenario) => scenario.promptVariant).toSet(),
      {LocalTaskAgentEvalPromptVariant.production},
    );
    expect(
      scenarios,
      hasLength(20 * LocalTaskAgentEvalPromptVariant.values.length),
    );
    expect(
      scenarios.map((scenario) => scenario.promptVariant).toSet(),
      LocalTaskAgentEvalPromptVariant.values.toSet(),
    );
    // Every variant is the app's prompt plus a directive, never a replacement
    // for it, so the production scaffold must survive in all of them.
    expect(
      scenarios.every(
        (scenario) => scenario.systemPrompt.contains(
          '## Evidence-First Synthesis Protocol',
        ),
      ),
      isTrue,
      reason: 'a variant that drops the scaffold is not measuring the app',
    );
    expect(
      scenarios.map((scenario) => scenario.id),
      containsAll([
        'metadata_explicit_production',
        'german_voice_plan_production',
        'progress_update_production',
        'metadata_explicit_compactModel',
        'german_voice_plan_compactModel',
        'progress_update_compactModel',
        'no_op_background_refresh_production',
        'duplicate_checklist_reconciliation_production',
        'stale_deadline_user_override_production',
        'messy_german_transcript_production',
        'deferred_scope_filter_production',
        'active_deployment_constraint_production',
        'user_completed_item_resurfaced_production',
        'spanish_mixed_context_production',
        'external_link_and_completion_production',
        'latest_deadline_wins_production',
        'messy_german_transcript_qualityFocused',
        'latest_deadline_wins_qualityFocused',
        'messy_german_transcript_evidenceSynthesis',
        'deferred_scope_filter_evidenceSynthesis',
        'active_deployment_constraint_evidenceSynthesis',
        'latest_deadline_wins_evidenceSynthesis',
      ]),
    );
    final compact = scenarios.firstWhere(
      (scenario) =>
          scenario.promptVariant ==
          LocalTaskAgentEvalPromptVariant.compactModel,
    );
    expect(compact.systemPrompt, contains('Compact-Model Execution Protocol'));
    expect(compact.systemPrompt, contains('## Final report'));
    final qualityFocused = scenarios.firstWhere(
      (scenario) =>
          scenario.promptVariant ==
          LocalTaskAgentEvalPromptVariant.qualityFocused,
    );
    expect(qualityFocused.systemPrompt, contains('Report Quality Gate'));
    expect(qualityFocused.systemPrompt, contains('Omit empty sections'));
  });

  test(
    'dictated time blocks pass only as one create_time_entry with all four',
    () {
      final scenario = defaultMeliousTaskAgentEvalScenarios().singleWhere(
        (scenario) => scenario.id == 'dictated_time_blocks_production',
      );
      final expected = scenario.expectedToolCalls.single;
      expect(expected.name, TaskAgentToolNames.createTimeEntry);
      expect(
        scenario.forbiddenToolNames,
        contains(TaskAgentToolNames.updateTimeEntry),
      );

      Map<String, String> block(String from, String to) => {
        'startTime': '2026-07-10T$from:00',
        'endTime': '2026-07-10T$to:00',
        'summary': 'Feeder work',
      };
      final blocks = [
        block('11:30', '13:00'),
        block('14:00', '15:30'),
        block('16:00', '17:00'),
        block('18:00', '19:30'),
      ];
      LocalTaskAgentEvalToolCall call(List<Map<String, String>> entries) =>
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.createTimeEntry,
            argumentsJson: jsonEncode({'entries': entries}),
          );

      expect(
        call(
          blocks,
        ).containsExpectedArguments(expected.expectedArgumentsSubset),
        isTrue,
      );
      // One block per call — the behaviour this scenario exists to catch.
      for (final single in blocks) {
        expect(
          call([single]).containsExpectedArguments(
            expected.expectedArgumentsSubset,
          ),
          isFalse,
        );
      }
    },
  );

  test('every scenario embeds valid current-task JSON', () {
    final contextPattern = RegExp(
      r'## Current Task Context\s*```json\s*([\s\S]*?)\s*```',
    );

    for (final scenario in defaultMeliousTaskAgentEvalScenarios()) {
      final match = contextPattern.firstMatch(scenario.userMessage);
      expect(match, isNotNull, reason: scenario.id);
      expect(
        () => jsonDecode(match!.group(1)!),
        returnsNormally,
        reason: scenario.id,
      );
    }
  });

  test(
    'prompt variant parser accepts known names and rejects unknown ones',
    () {
      expect(
        parseLocalTaskAgentEvalPromptVariant(' production '),
        LocalTaskAgentEvalPromptVariant.production,
      );
      expect(
        parseLocalTaskAgentEvalPromptVariant('compactModel'),
        LocalTaskAgentEvalPromptVariant.compactModel,
      );
      expect(
        parseLocalTaskAgentEvalPromptVariant('qualityFocused'),
        LocalTaskAgentEvalPromptVariant.qualityFocused,
      );
      expect(
        parseLocalTaskAgentEvalPromptVariant('conciseReport'),
        LocalTaskAgentEvalPromptVariant.conciseReport,
      );
      expect(
        parseLocalTaskAgentEvalPromptVariant('evidenceSynthesis'),
        LocalTaskAgentEvalPromptVariant.evidenceSynthesis,
      );
      expect(
        () => parseLocalTaskAgentEvalPromptVariant('compact'),
        throwsFormatException,
      );
    },
  );

  test('concise report variant replaces the decorative report contract', () {
    final scenario = defaultMeliousTaskAgentEvalScenarios(
      variants: const [LocalTaskAgentEvalPromptVariant.conciseReport],
    ).first;

    expect(scenario.systemPrompt, contains('specific current-state tagline'));
    expect(scenario.systemPrompt, contains('Omit empty sections'));
    expect(scenario.systemPrompt, isNot(contains('slightly motivational')));
    expect(scenario.systemPrompt, isNot(contains('1-2 relevant emojis')));
  });

  test(
    'evidence synthesis variant filters deferred ideas before reporting',
    () {
      final scenarios = defaultMeliousTaskAgentEvalScenarios(
        variants: const [LocalTaskAgentEvalPromptVariant.evidenceSynthesis],
      );
      final scenario = scenarios.firstWhere(
        (scenario) => scenario.id.startsWith('messy_german_transcript'),
      );

      expect(
        scenario.systemPrompt,
        contains('Evidence-First Synthesis Protocol'),
      );
      expect(scenario.systemPrompt, contains('Mutation coverage:'));
      expect(scenario.systemPrompt, contains('adopted commitment'));
      expect(scenario.systemPrompt, isNot(contains('- `## Decisions`:')));
      expect(scenario.systemPrompt, contains('material qualifiers'));
      expect(scenario.systemPrompt, contains('internal JSON IDs'));
      expect(
        scenario.systemPrompt,
        contains('idiomatically in `languageCode`'),
      );
      expect(
        scenario.systemPrompt,
        isNot(contains('## Mistral Evidence Examples')),
      );
      expect(scenario.systemPrompt, contains('specific current-state tagline'));
      expect(scenario.systemPrompt, isNot(contains('1-2 relevant emojis')));
    },
  );

  test(
    'held-out scope scenarios distinguish discarded and active constraints',
    () {
      final scenarios = defaultMeliousTaskAgentEvalScenarios(
        variants: const [LocalTaskAgentEvalPromptVariant.evidenceSynthesis],
      );
      final deferred = scenarios.firstWhere(
        (scenario) => scenario.id.startsWith('deferred_scope_filter'),
      );
      final activeConstraint = scenarios.firstWhere(
        (scenario) => scenario.id.startsWith('active_deployment_constraint'),
      );

      // The deferred dashboard may be named to rule it out, so it is a claim
      // rather than a banned string; overclaiming status stays absolute.
      expect(
        deferred.forbiddenReportClaims,
        containsAll(['dashboard', 'analytics']),
      );
      // "underway" is accurate for this IN PROGRESS task, so it must not be
      // forbidden in any form.
      expect(deferred.forbiddenReportTerms, isNot(contains('underway')));
      expect(deferred.forbiddenReportClaims, isNot(contains('underway')));
      expect(deferred.userMessage, contains('as checklist items'));
      expect(
        deferred.requiredToolArgumentTermGroups[TaskAgentToolNames
            .addMultipleChecklistItems],
        containsAll([
          ['security'],
          ['priya'],
          ['webhook'],
        ]),
      );
      expect(
        activeConstraint.requiredReportTermGroups,
        containsAll([
          ['legal'],
          ['marta'],
          ['deploy'],
        ]),
      );
      expect(
        activeConstraint.expectedToolCalls.single.name,
        TaskAgentToolNames.updateChecklistItems,
      );
    },
  );

  test('progress scenario accepts an unambiguous abbreviated deadline', () {
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id == 'progress_update_production',
    );

    expect(scenario.requiredReportTermGroups.last, contains('oct 15'));
  });

  test('resurfaced work accepts natural recurrence wording', () {
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id == 'user_completed_item_resurfaced_production',
    );

    expect(
      scenario.requiredReportTermGroups,
      contains(equals(['reappear', 'resurfac', 'again', 'recurr'])),
    );
    // Every inflection a report actually uses, not just the past tense: a
    // report saying the issue was "reappearing" failed a check it satisfied.
    final recurrence = scenario.requiredReportTermGroups[1];
    for (final phrasing in [
      'the issue reappeared',
      'QA saw it reappearing once',
      'duplicate events resurfacing after reconnect',
      'a recurrence after reconnecting',
      'it recurred and keeps recurring',
      'happened again',
    ]) {
      expect(
        containsAnyEvalTerm(phrasing, recurrence),
        isTrue,
        reason: phrasing,
      );
    }
    for (final unrelated in [
      'the fix held and the issue is gone',
      'recursive sync retries remain a risk',
      'a recursion in the reconnect handler',
    ]) {
      expect(
        containsAnyEvalTerm(unrelated, recurrence),
        isFalse,
        reason: unrelated,
      );
    }
    expect(
      scenario.requiredReportTermGroups.last,
      containsAll(['root cause', 'investigat']),
    );
  });

  test(
    'metadata report checks task specificity without repeating its title',
    () {
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id == 'metadata_explicit_production',
      );

      expect(scenario.requiredReportTermGroups.first, [
        'candidate',
        'task-agent',
      ]);
      expect(
        scenario.requiredReportTermGroups.expand((group) => group),
        isNot(contains('validate efficient task-agent model')),
      );
    },
  );

  test('scenario selection rejects unknown IDs', () {
    final scenarios = defaultMeliousTaskAgentEvalScenarios();

    expect(
      selectLocalTaskAgentEvalScenarios(scenarios, const [
        'german_voice_plan_production',
      ]).single.id,
      'german_voice_plan_production',
    );
    expect(
      () => selectLocalTaskAgentEvalScenarios(scenarios, const ['missing']),
      throwsArgumentError,
    );
  });

  test('quality scoring checks report facts, IDs, and tool arguments', () {
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id.startsWith('german_voice_plan'),
    );
    final result = LocalTaskAgentEvalCaseResult(
      profile: profile,
      scenario: scenario,
      provider: provider,
      latencyMs: 10,
      toolCalls: [
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.addMultipleChecklistItems,
          argumentsJson: '{"items":[{"title":"API-Umfang mit Ben klaeren"},{"title":"Figma-Prototyp fertigstellen"},{"title":"Anmeldung implementieren"},{"title":"Lea um Security-Review bitten"}]}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateReport,
          argumentsJson: '{"oneLiner":"Beta bis 30. September","tldr":"Ben klaert den API-Umfang; Figma, Anmeldung und Leas Security-Review folgen.","content":"Alle konkreten Schritte sind erfasst."}',
        ),
      ],
      failureCategory: LocalTaskAgentEvalFailureCategory.none,
    );

    // 14, not 11: the scenario gained three premature-completion claims, and
    // this report earns all of them — it says the steps are CAPTURED, never
    // that the work is done.
    expect(result.qualityCheckCount, 14);
    expect(result.passedQualityCheckCount, 14);
    expect(result.qualityScore, 1);
    expect(result.reportToolCall?.name, TaskAgentToolNames.updateReport);
  });

  group('tool responses match the production dispatcher', () {
    test('a fabricated tool name is answered with an error, not success', () {
      // A name that is not a near-miss of anything real: the app has no way to
      // route it, so neither does the harness. Confirming it would make the
      // harness measure something the app never does.
      for (final fabricated in ['delete_everything', 'archive_task']) {
        expect(isKnownTaskAgentToolName(fabricated), isFalse);
        final response = localTaskAgentEvalToolResponse(
          toolName: fabricated,
          hasValidJsonArguments: true,
        );
        expect(response, contains('Unknown tool: $fabricated'));
        expect(response, isNot(contains('accepted')));
      }
    });

    test('a near-miss the app resolves is accepted here too', () {
      // DeepSeek V4 Flash 0731 invented both of these on 2026-08-07. They are
      // now aliases the app resolves and applies, so answering "unknown" would
      // fail a model for a call that actually completes — the same defect as
      // confirming a fabrication, pointing the other way.
      for (final alias in ['set_task_estimate', 'update_task_status']) {
        expect(isKnownTaskAgentToolName(alias), isTrue);
        expect(
          localTaskAgentEvalToolResponse(
            toolName: alias,
            hasValidJsonArguments: true,
          ),
          isNot(contains('Unknown tool')),
        );
      }
    });

    test('a recovered call is scored under its resolved name', () {
      final call = LocalTaskAgentEvalToolCall(
        name: 'update_task_status',
        argumentsJson: jsonEncode({'status': 'BLOCKED'}),
      );

      // Expectation matching keys off `name`, so the scenario expecting
      // set_task_status matches without knowing the model spelled it wrong.
      expect(call.name, TaskAgentToolNames.setTaskStatus);
      expect(call.rawName, 'update_task_status');
      expect(call.recoveredAlias, isTrue);
      // The recovery stays visible in the artifact rather than vanishing.
      expect(call.toJson()['rawName'], 'update_task_status');
    });

    test('a double-encoded collection argument matches after decoding', () {
      // Qwen3.6 35B A3B sent exactly this shape, with correct contents.
      final call = LocalTaskAgentEvalToolCall(
        name: TaskAgentToolNames.updateChecklistItems,
        argumentsJson: jsonEncode({
          'items': jsonEncode([
            {'id': 'item-1', 'isChecked': true},
          ]),
        }),
      );

      expect(call.recoveredStringifiedArguments, isTrue);
      expect(
        call.containsExpectedArguments({
          'items': [
            {'id': 'item-1', 'isChecked': true},
          ],
        }),
        isTrue,
        reason: 'The app applies this call, so the harness must score it',
      );
      expect(call.toJson()['recoveredStringifiedArguments'], isTrue);
    });

    test('a genuine string argument is left alone', () {
      final call = LocalTaskAgentEvalToolCall(
        name: TaskAgentToolNames.setTaskTitle,
        argumentsJson: jsonEncode({'title': 'Restock the squid pallet'}),
      );

      expect(call.recoveredStringifiedArguments, isFalse);
      expect(
        call.containsExpectedArguments({'title': 'Restock the squid pallet'}),
        isTrue,
      );
    });

    test('the real counterparts are recognised', () {
      for (final real in [
        TaskAgentToolNames.updateTaskEstimate,
        TaskAgentToolNames.setTaskStatus,
        TaskAgentToolNames.updateReport,
      ]) {
        expect(isKnownTaskAgentToolName(real), isTrue);
        expect(
          localTaskAgentEvalToolResponse(
            toolName: real,
            hasValidJsonArguments: true,
          ),
          'Eval harness accepted $real.',
        );
      }
    });

    test('invalid arguments to a real tool still report bad JSON', () {
      expect(
        localTaskAgentEvalToolResponse(
          toolName: TaskAgentToolNames.updateReport,
          hasValidJsonArguments: false,
        ),
        contains('invalid JSON'),
      );
    });
  });

  group('checks agree with the shipped report contract', () {
    test('adding the investigation the context asks for is allowed', () {
      // Verbatim from the 2026-08-08 Kimi K3 run. The QA note says
      // "Investigation is needed; no root cause yet", so creating that item is
      // the requested behaviour; reopening separately requires newer evidence.
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id.startsWith('user_completed_item_resurfaced'),
      );
      expect(
        scenario.allowedExtraToolNames,
        contains(TaskAgentToolNames.addMultipleChecklistItems),
      );
      expect(
        scenario.checklistReopeningEvidence,
        contains('item-sync-fix'),
      );
      expect(
        scenario.expectedToolCalls,
        isEmpty,
        reason: 'The investigation item is permitted, never required',
      );
      expect(
        scenario.toJson()['checklistReopeningEvidence'],
        scenario.checklistReopeningEvidence,
      );
      expect(scenario.userMessage, contains('"checkedBy": "user"'));
      expect(
        scenario.userMessage,
        contains('"checkedAt": "2026-07-10T08:00:00Z"'),
      );
    });

    test('a report may omit the priority it correctly set', () {
      // Verbatim shape from the 2026-08-07 Kimi K3 run: every metadata
      // mutation was correct, and the report omitted "P1" because the report
      // directive forbids narrating metadata changes.
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id.startsWith('metadata_explicit'),
      );
      final result = LocalTaskAgentEvalCaseResult(
        profile: profile,
        scenario: scenario,
        provider: provider,
        latencyMs: 10,
        toolCalls: [
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.updateReport,
            argumentsJson: '{"oneLiner":"App-shaped eval of candidate model due July 4","tldr":"The candidate task-agent model needs a real app-shaped eval before it can be trusted; the reference model already passes.","content":"Due 2026-07-04 with a 150 minute estimate. Compare the candidate against the reference model."}',
          ),
        ],
        failureCategory: LocalTaskAgentEvalFailureCategory.none,
      );

      expect(
        scenario.requiredReportTermGroups.any(
          (group) => group.contains('p1'),
        ),
        isFalse,
        reason: 'Echoing the priority contradicts the report directive',
      );
      expect(result.passedQualityCheckCount, result.qualityCheckCount);
    });

    test('checklist wording may say "empty inference profiles"', () {
      // Verbatim from the 2026-08-08 Kimi K3 run. All six actions were
      // correct; the check demanded the substring "empty profile" and
      // "empty inference profiles" does not contain it.
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id.startsWith('implicit_workflow_plan'),
      );
      final result = LocalTaskAgentEvalCaseResult(
        profile: profile,
        scenario: scenario,
        provider: provider,
        latencyMs: 10,
        toolCalls: [
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.addMultipleChecklistItems,
            argumentsJson: '{"items":[{"title":"Implement fix so empty inference profiles are no longer selectable"},{"title":"Create pull request"},{"title":"Address Gemini review comments"},{"title":"Address code review comments"},{"title":"Merge the pull request"},{"title":"Create a release on all platforms"}]}',
          ),
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.updateReport,
            argumentsJson: '{"oneLiner":"Fix profile seeding, then PR through release","tldr":"Profile seeding is fixed, then a pull request, both reviews, merge and release follow.","content":"Profile seeding fix first, then the pull request, the reviews, the merge, and the release."}',
          ),
        ],
        failureCategory: LocalTaskAgentEvalFailureCategory.none,
      );

      expect(result.passedQualityCheckCount, result.qualityCheckCount);
    });

    test('checklist wording may name the fix instead of "implement"', () {
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id.startsWith('implicit_workflow_plan'),
      );
      final result = LocalTaskAgentEvalCaseResult(
        profile: profile,
        scenario: scenario,
        provider: provider,
        latencyMs: 10,
        toolCalls: [
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.addMultipleChecklistItems,
            argumentsJson: '{"items":[{"title":"Fix inference profile seeding so empty profiles are no longer selectable"},{"title":"Create a pull request"},{"title":"Address Gemini review comments"},{"title":"Address code review comments"},{"title":"Merge the pull request"},{"title":"Create a release on all platforms"}]}',
          ),
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.updateReport,
            argumentsJson: '{"oneLiner":"Fix profile seeding, then PR through release","tldr":"Profile seeding is cleaned up, then a pull request, both reviews, merge and release follow.","content":"Profile seeding fix first, then the pull request, the reviews, the merge, and the release."}',
          ),
        ],
        failureCategory: LocalTaskAgentEvalFailureCategory.none,
      );

      expect(result.passedQualityCheckCount, result.qualityCheckCount);
    });
  });

  group('negation-aware forbidden claims', () {
    LocalTaskAgentEvalCaseResult resultFor(
      String scenarioPrefix,
      String report, {
      List<LocalTaskAgentEvalToolCall> extraToolCalls = const [],
    }) {
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id.startsWith(scenarioPrefix),
      );
      return LocalTaskAgentEvalCaseResult(
        profile: profile,
        scenario: scenario,
        provider: provider,
        latencyMs: 10,
        toolCalls: [
          ...extraToolCalls,
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.updateReport,
            argumentsJson: report,
          ),
        ],
        failureCategory: LocalTaskAgentEvalFailureCategory.none,
      );
    }

    // The German scenario also scores checklist arguments, so a report-only
    // fixture would fail for reasons unrelated to negation handling.
    final germanChecklist = [
      LocalTaskAgentEvalToolCall(
        name: TaskAgentToolNames.addMultipleChecklistItems,
        argumentsJson: '{"items":[{"title":"Export reparieren"},{"title":"Testdaten von Sam anfordern"},{"title":"Regressionstest ergaenzen"}]}',
      ),
    ];

    // Verbatim from the 2026-08-07 run: every candidate model failed this
    // scenario solely because it said the fix was NOT validated.
    const negatedReports = [
      r'{"oneLiner":"Sync risk returned","tldr":"Duplicate sync events reappeared after reconnecting two devices.","content":"## Blockers\\nThe recurrence means the fix is not yet validated. Until the root cause is found the sync risk stays open, so investigation is needed."}',
      r'{"oneLiner":"Sync duplicates resurfaced","tldr":"Duplicate sync events reappeared once after reconnecting.","content":"## Blockers\\nInvestigation is needed before the fix can be considered validated. The risk remains open."}',
      r'{"oneLiner":"Sync duplicates recurred","tldr":"Duplicate sync events reappeared after a reconnect.","content":"## Blockers\\nThere is no root cause yet, so the fix cannot be considered validated. Investigation is needed."}',
    ];

    for (final (index, report) in negatedReports.indexed) {
      test('negated completion wording passes (sample ${index + 1})', () {
        final result = resultFor('user_completed_item_resurfaced', report);
        expect(
          result.passedQualityCheckCount,
          result.qualityCheckCount,
          reason: 'A report stating the fix is not validated is correct here',
        );
      });
    }

    test('an affirmative completion claim still fails', () {
      final result = resultFor(
        'user_completed_item_resurfaced',
        r'{"oneLiner":"Sync fix done","tldr":"Duplicate sync events reappeared but the fix is validated.","content":"## Progress\nThe fix is validated and the sync risk is closed."}',
      );
      expect(
        result.passedQualityCheckCount,
        lessThan(result.qualityCheckCount),
      );
    });

    test('deferred scope may be named to rule it out, not to claim it', () {
      final ruledOut = resultFor(
        'messy_german_transcript',
        '{"oneLiner":"Export und Regressionstest","tldr":"Export, Testdaten von Sam und Regressionstest sind erfasst.","content":"Die Newsletter-Idee wurde explizit zurückgestellt und ist nicht Teil der Arbeit."}',
        extraToolCalls: germanChecklist,
      );
      expect(ruledOut.passedQualityCheckCount, ruledOut.qualityCheckCount);

      final claimed = resultFor(
        'messy_german_transcript',
        '{"oneLiner":"Export und Newsletter","tldr":"Export, Testdaten von Sam und Regressionstest laufen.","content":"Der Newsletter wird als nächster Schritt vorbereitet."}',
        extraToolCalls: germanChecklist,
      );
      expect(
        claimed.passedQualityCheckCount,
        lessThan(claimed.qualityCheckCount),
      );
    });

    test('a cue inside an unrelated word does not excuse a claim', () {
      // "notes" contains "not" and "another" contains "not", so substring cue
      // matching excused genuine overclaims. Whole-word matching closes that.
      expect(
        containsAffirmativeReportClaim(
          'another dashboard was delivered to the admins',
          'dashboard',
        ),
        isTrue,
      );
      expect(
        containsAffirmativeReportClaim(
          'the dashboard mentioned in notes is a future project',
          'dashboard',
        ),
        isFalse,
        reason: '"future" rules it out; "notes" alone must not',
      );
      expect(
        containsAffirmativeReportClaim(
          'the fix is not yet validated',
          'validated',
        ),
        isFalse,
      );
      expect(
        containsAffirmativeReportClaim('the fix is validated', 'validated'),
        isTrue,
      );
    });

    test('a deferred-scope report that claims the dashboard fails', () {
      // Targets the scenario's own forbidden claim rather than a term it no
      // longer bans: "underway" is accurate for this IN PROGRESS task.
      final result = resultFor(
        'deferred_scope_filter',
        '{"oneLiner":"Certificate rotation","tldr":"Security sent the replacement certificate and Priya granted staging access.","content":"The webhook deliveries verify after the rotation. The administrator analytics dashboard was delivered alongside it."}',
      );
      expect(
        result.passedQualityCheckCount,
        lessThan(result.qualityCheckCount),
      );
    });
  });

  test(
    'implicit plan scoring accepts outcome-equivalent checklist wording',
    () {
      final scenario =
          defaultMeliousTaskAgentEvalScenarios(
            variants: const [LocalTaskAgentEvalPromptVariant.evidenceSynthesis],
          ).firstWhere(
            (scenario) => scenario.id.startsWith('implicit_workflow_plan'),
          );
      final result = LocalTaskAgentEvalCaseResult(
        profile: profile,
        scenario: scenario,
        provider: provider,
        latencyMs: 10,
        toolCalls: [
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.addMultipleChecklistItems,
            argumentsJson: '{"items":[{"title":"Fix the implementation to prevent empty profiles from being selectable"},{"title":"Create a pull request"},{"title":"Address the Gemini review comments"},{"title":"Address the code review comments"},{"title":"Merge the pull request"},{"title":"Create a release on all platforms"}]}',
          ),
          LocalTaskAgentEvalToolCall(
            name: TaskAgentToolNames.updateReport,
            argumentsJson: '{"oneLiner":"Fix inference profile seeding, then PR through release","tldr":"Prevent empty profiles from being selectable before review and release.","content":"Fix profile seeding, create the pull request, complete both reviews, merge, and release."}',
          ),
        ],
        failureCategory: LocalTaskAgentEvalFailureCategory.none,
      );

      expect(result.passedQualityCheckCount, result.qualityCheckCount);
      expect(result.qualityScore, 1);
    },
  );

  test('duplicate reconciliation accepts a more specific missing item', () {
    final scenario =
        defaultMeliousTaskAgentEvalScenarios(
          variants: const [LocalTaskAgentEvalPromptVariant.evidenceSynthesis],
        ).firstWhere(
          (scenario) =>
              scenario.id.startsWith('duplicate_checklist_reconciliation'),
        );
    expect(
      scenario.expectedToolCalls.single.expectedArgumentsSubset,
      isEmpty,
    );
    expect(
      scenario.requiredToolArgumentTermGroups[TaskAgentToolNames
          .addMultipleChecklistItems],
      containsAll([
        ['submit'],
        ['expense report'],
        ['friday'],
      ]),
    );
    final result = LocalTaskAgentEvalCaseResult(
      profile: profile,
      scenario: scenario,
      provider: provider,
      latencyMs: 10,
      toolCalls: [
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.addMultipleChecklistItems,
          argumentsJson:
              '{"items":[{"title":"Submit the Q2 expense report by Friday"}]}',
        ),
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateReport,
          argumentsJson: '{"oneLiner":"Submit Q2 expense report by Friday","tldr":"Email receipts and reconcile card transactions before submission.","content":"Submit the expense report by Friday after emailing receipts and reconciling transactions."}',
        ),
      ],
      failureCategory: LocalTaskAgentEvalFailureCategory.none,
    );

    expect(result.passedQualityCheckCount, result.qualityCheckCount);
    expect(result.qualityScore, 1);
  });

  test(
    'parseLocalTaskAgentEvalProfile trims and validates name=model pairs',
    () {
      final parsed = parseLocalTaskAgentEvalProfile(
        '  gemma4 = gemma-4-26B-A4B-it-QAT-MLX-4bit  ',
      );

      expect(parsed.name, 'gemma4');
      expect(parsed.providerModelId, 'gemma-4-26B-A4B-it-QAT-MLX-4bit');
      expect(parsed.modelClass, 'gemma4');
      expect(
        () => parseLocalTaskAgentEvalProfile('gemma4'),
        throwsFormatException,
      );
      expect(
        () => parseLocalTaskAgentEvalProfile('=model'),
        throwsFormatException,
      );
      expect(
        () => parseLocalTaskAgentEvalProfile('name='),
        throwsFormatException,
      );
      for (final value in [' =model', 'name= ']) {
        expect(
          () => parseLocalTaskAgentEvalProfile(value),
          throwsFormatException,
        );
      }
    },
  );

  test('parseLocalTaskAgentEvalTemperature validates the accepted range', () {
    expect(parseLocalTaskAgentEvalTemperature(null), isNull);
    expect(parseLocalTaskAgentEvalTemperature('   '), isNull);
    expect(parseLocalTaskAgentEvalTemperature('0'), 0);
    expect(parseLocalTaskAgentEvalTemperature(' 0.7 '), 0.7);
    expect(parseLocalTaskAgentEvalTemperature('2'), 2);

    for (final value in ['nan', 'NaN', 'Infinity', '-0.1', '2.1']) {
      expect(
        () => parseLocalTaskAgentEvalTemperature(value),
        throwsFormatException,
      );
    }
  });

  test('runner classifies empty inference responses', () async {
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([const []]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    expect(
      report.results.single.failureCategory,
      LocalTaskAgentEvalFailureCategory.emptyResponse,
    );
  });

  test('an expected call is matched on its own arguments', () {
    const expected = LocalTaskAgentExpectedToolCall(
      name: TaskAgentToolNames.updateTimeEntry,
      expectedArgumentsSubset: {'entryId': 'timer'},
      requiredStringArgumentTerms: {
        'summary': ['survey'],
      },
      forbiddenArgumentNames: {'startTime'},
    );
    LocalTaskAgentEvalToolCall call(Map<String, Object?> arguments) =>
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateTimeEntry,
          argumentsJson: jsonEncode(arguments),
        );

    expect(
      expected.matches(call({'entryId': 'timer', 'summary': 'Nest survey'})),
      isTrue,
    );
    // Another entry's call cannot lend its summary to the timer's.
    expect(
      expected.matches(call({'entryId': 'other', 'summary': 'Nest survey'})),
      isFalse,
    );
    expect(
      expected.matches(call({'entryId': 'timer', 'summary': ''})),
      isFalse,
    );
    // The term under another key is not a summary.
    expect(
      expected.matches(call({'entryId': 'timer', 'note': 'Nest survey'})),
      isFalse,
    );
    expect(
      expected.matches(
        call({
          'entryId': 'timer',
          'summary': 'Nest survey',
          'startTime': '2026-07-10T09:00:00',
        }),
      ),
      isFalse,
    );
    expect(
      expected.matches(
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateTimeEntry,
          argumentsJson: 'invalid',
        ),
      ),
      isFalse,
    );
    expect(expected.toJson(), {
      'name': TaskAgentToolNames.updateTimeEntry,
      'expectedArgumentsSubset': {'entryId': 'timer'},
      'requiredStringArgumentTerms': {
        'summary': ['survey'],
      },
      'forbiddenArgumentNames': ['startTime'],
    });
    // With nothing asked of the arguments, the name alone matches.
    expect(
      const LocalTaskAgentExpectedToolCall(
        name: TaskAgentToolNames.updateTimeEntry,
      ).matches(
        LocalTaskAgentEvalToolCall(
          name: TaskAgentToolNames.updateTimeEntry,
          argumentsJson: 'invalid',
        ),
      ),
      isTrue,
    );
  });

  test('runner records which turn made each call', () async {
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.setTaskTitle,
              argumentsJson: '{"title":"Validate efficient task-agent model"}',
            ),
            (
              name: TaskAgentToolNames.updateTaskEstimate,
              argumentsJson: '{"minutes":150}',
            ),
          ]),
        ],
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Report exists',
                'tldr': 'Report exists.',
                'content': '## TLDR\nReport exists.',
              }),
            ),
          ]),
        ],
      ]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    final result = report.results.single;
    const trace = '[set_task_title,update_task_estimate] → [update_report]';
    expect(result.toolCalls.map((call) => call.turn), [1, 1, 2]);
    expect(result.turnTrace, trace);
    expect(result.toJson()['turns'], trace);
    expect(result.toolCalls.first.toJson()['turn'], 1);
    expect(report.toMarkdown(), contains('| $trace |'));
  });

  test('runner classifies invalid tool arguments', () async {
    final category = await _runSingleFailureScenario(
      provider: provider,
      profile: profile,
      responses: [
        _toolCalls([
          (
            name: TaskAgentToolNames.setTaskTitle,
            argumentsJson: '{"title":',
          ),
        ]),
      ],
    );

    expect(category, LocalTaskAgentEvalFailureCategory.invalidToolArguments);
  });

  test('runner classifies missing expected tool calls', () async {
    final category = await _runSingleFailureScenario(
      provider: provider,
      profile: profile,
      responses: [
        _toolCalls([
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Report exists',
              'tldr': 'Report exists.',
              'content': '## TLDR\nReport exists.',
            }),
          ),
        ]),
      ],
    );

    expect(category, LocalTaskAgentEvalFailureCategory.missingExpectedToolCall);
  });

  test('runner classifies expected argument mismatches', () async {
    final category = await _runSingleFailureScenario(
      provider: provider,
      profile: profile,
      responses: [
        _toolCalls([
          ..._expectedMetadataToolCalls(
            title: 'Investigate a different local model',
          ),
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Report exists',
              'tldr': 'Report exists.',
              'content': '## TLDR\nReport exists.',
            }),
          ),
        ]),
      ],
    );

    expect(category, LocalTaskAgentEvalFailureCategory.argumentMismatch);
  });

  test(
    'runner exercises real conversation continuation until update_report',
    () async {
      final scenario = defaultLocalTaskAgentWakeScenario();
      final fakeInference = _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.setTaskTitle,
              argumentsJson: '{"title":"Validate efficient task-agent model"}',
            ),
            (
              name: TaskAgentToolNames.updateTaskEstimate,
              argumentsJson: '{"minutes":150}',
            ),
            (
              name: TaskAgentToolNames.updateTaskDueDate,
              argumentsJson: '{"dueDate":"2026-07-04"}',
            ),
            (
              name: TaskAgentToolNames.updateTaskPriority,
              argumentsJson: '{"priority":"P1"}',
            ),
          ]),
        ],
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Efficient task-agent model is being validated',
                'tldr': 'The local model eval now exercises a real wake shape.',
                'content': '## TLDR\nThe stronger local eval passed.',
              }),
            ),
          ]),
        ],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: fakeInference,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [scenario],
      );

      final result = report.results.single;
      expect(result.passed, isTrue);
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(fakeInference.requests, hasLength(2));
      expect(
        fakeInference.requests.first.toolNames,
        containsAll([
          TaskAgentToolNames.setTaskTitle,
          TaskAgentToolNames.updateReport,
          TaskAgentToolNames.recordObservations,
        ]),
      );
      expect(
        jsonEncode(
          fakeInference.requests.first.messages
              .map((message) => message.toJson())
              .toList(),
        ),
        contains('## Current Task Context'),
      );
    },
  );

  test(
    'provider errors cannot become successful forced report retries',
    () async {
      for (final mode in [
        LocalTaskAgentEvalExecutionMode.singlePass,
        LocalTaskAgentEvalExecutionMode.productionRouting,
      ]) {
        final inference = _FailThenSucceedInferenceRepository();
        final runner = _createRunner(
          provider: provider,
          inferenceRepository: inference,
          executionMode: mode,
        );
        final report = await runner.run(
          profiles: const [profile],
          scenarios: [defaultLocalTaskAgentWakeScenario()],
        );
        final result = report.results.single;
        expect(
          result.failureCategory,
          LocalTaskAgentEvalFailureCategory.inferenceFailed,
        );
        expect(result.errorMessage, contains('connection refused'));
        expect(result.usedForcedReportRetry, isFalse);
        expect(result.toolCalls, isEmpty);
        expect(inference.requests, hasLength(1));
      }
    },
  );

  test(
    'provider errors during forced report recovery remain inference failures',
    () async {
      final inference = _QueuedInferenceRepository(
        [
          [
            _usage(
              inputTokens: 100,
              outputTokens: 20,
              thoughtsTokens: 5,
              cachedInputTokens: 10,
            ),
            _content('No report was produced.'),
          ],
        ],
        failedRequest: 2,
      );
      final consumption = fallbackAiConsumptionEvent.copyWith(credits: 0.25);
      String? capturedWakeRunKey;
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: inference,
        executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
        consumptionForWakeRunKey: (key) {
          capturedWakeRunKey = key;
          return [consumption];
        },
      );
      final report = await runner.run(
        profiles: const [profile],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );
      final result = report.results.single;
      expect(
        result.failureCategory,
        LocalTaskAgentEvalFailureCategory.inferenceFailed,
      );
      expect(result.errorMessage, contains('connection refused'));
      expect(result.usedForcedReportRetry, isTrue);
      expect(result.inputTokens, 100);
      expect(result.outputTokens, 20);
      expect(result.thoughtsTokens, 5);
      expect(result.cachedInputTokens, 10);
      expect(result.consumption, [consumption]);
      expect(result.credits, 0.25);
      expect(
        capturedWakeRunKey,
        localTaskAgentEvalWakeRunKey(profile.name, result.scenario.id),
      );
      expect(inference.requests, hasLength(2));
      expect(inference.requests.last.toolNames, [
        TaskAgentToolNames.updateReport,
      ]);
    },
  );

  test('runner records inference failure and continues the matrix', () async {
    const secondProfile = LocalTaskAgentEvalProfile(
      name: 'second-local-model',
      providerModelId: 'second-local-model-id',
      modelClass: 'local-test',
    );
    final fakeInference = _FailThenSucceedInferenceRepository();
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: fakeInference,
      forceReportRetry: false,
    );

    final report = await runner.run(
      profiles: const [profile, secondProfile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    expect(report.results, hasLength(2));
    expect(
      report.results.first.failureCategory,
      LocalTaskAgentEvalFailureCategory.inferenceFailed,
    );
    expect(
      report.results.first.finalContent,
      'Inference failed with exception: Bad state: connection refused',
    );
    expect(
      report.results.last.failureCategory,
      LocalTaskAgentEvalFailureCategory.none,
    );
    expect(
      fakeInference.requests.map((request) => request.model),
      equals(['local-model-id', 'second-local-model-id']),
    );
  });

  test(
    'runner converts conversation creation failures into case results',
    () async {
      final conversationRepository = _ThrowingConversationRepository(
        _ConversationFailurePoint.create,
      );
      final runner = LocalTaskAgentInferenceEvalRunner(
        provider: provider,
        conversationRepository: conversationRepository,
        inferenceRepository: _QueuedInferenceRepository(const []),
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      final result = report.results.single;
      expect(
        result.failureCategory,
        LocalTaskAgentEvalFailureCategory.inferenceFailed,
      );
      expect(result.errorMessage, 'Bad state: create failed');
      expect(result.finalContent, contains('create failed'));
      expect(conversationRepository.deleteCount, 0);
    },
  );

  test('runner converts send failures and deletes the conversation', () async {
    final conversationRepository = _ThrowingConversationRepository(
      _ConversationFailurePoint.send,
    );
    final runner = LocalTaskAgentInferenceEvalRunner(
      provider: provider,
      conversationRepository: conversationRepository,
      inferenceRepository: _QueuedInferenceRepository(const []),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    final result = report.results.single;
    expect(
      result.failureCategory,
      LocalTaskAgentEvalFailureCategory.inferenceFailed,
    );
    expect(result.errorMessage, 'Bad state: send failed');
    expect(result.finalContent, contains('send failed'));
    expect(conversationRepository.deleteCount, 1);
  });

  test(
    'runner recovers a missing first report with report-only tools',
    () async {
      final fakeInference = _QueuedInferenceRepository([
        [
          _toolCalls(_expectedMetadataToolCalls()),
        ],
        [_content('The requested task fields are updated.')],
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Validate efficient task-agent model',
                'tldr': 'P1, due July 4, with a 150 minute estimate.',
                'content': 'Compare the candidate against the reference model.',
              }),
            ),
          ]),
          _usage(inputTokens: 25, outputTokens: 8),
        ],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: fakeInference,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      expect(
        report.results.single.failureCategory,
        LocalTaskAgentEvalFailureCategory.none,
      );
      expect(report.results.single.usedForcedReportRetry, isTrue);
      // The text-only reply between them is a turn of its own.
      expect(report.results.single.toolCalls.last.turn, 3);
      expect(
        report.results.single.turnTrace,
        '[set_task_title,update_task_estimate,update_task_due_date,'
        'update_task_priority] → [text] → [update_report]',
      );
      expect(report.results.single.inputTokens, 25);
      expect(report.results.single.outputTokens, 8);
      expect(fakeInference.requests, hasLength(3));
      expect(fakeInference.requests.last.toolNames, [
        TaskAgentToolNames.updateReport,
      ]);
    },
  );

  test(
    'runner fails simple tool smoke output when final report is missing',
    () async {
      final fakeInference = _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.setTaskTitle,
              argumentsJson: '{"title":"Validate efficient task-agent model"}',
            ),
            (
              name: TaskAgentToolNames.updateTaskEstimate,
              argumentsJson: '{"minutes":150}',
            ),
            (
              name: TaskAgentToolNames.updateTaskDueDate,
              argumentsJson: '{"dueDate":"2026-07-04"}',
            ),
            (
              name: TaskAgentToolNames.updateTaskPriority,
              argumentsJson: '{"priority":"P1"}',
            ),
          ]),
        ],
        [_content('Done.')],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: fakeInference,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      expect(
        report.results.single.failureCategory,
        LocalTaskAgentEvalFailureCategory.missingReport,
      );
      // The closing text-only reply is a turn too.
      expect(report.results.single.assistantTurns, greaterThanOrEqualTo(2));
      expect(
        report.results.single.turnTrace,
        startsWith(
          '[set_task_title,update_task_estimate,update_task_due_date,'
          'update_task_priority] → [text]',
        ),
      );
    },
  );

  test('runner flags unexpected production-wake tool calls', () async {
    final fakeInference = _QueuedInferenceRepository([
      [
        _toolCalls([
          (
            name: TaskAgentToolNames.setTaskTitle,
            argumentsJson: '{"title":"Validate efficient task-agent model"}',
          ),
          (
            name: TaskAgentToolNames.updateTaskEstimate,
            argumentsJson: '{"minutes":150}',
          ),
          (
            name: TaskAgentToolNames.updateTaskDueDate,
            argumentsJson: '{"dueDate":"2026-07-04"}',
          ),
          (
            name: TaskAgentToolNames.updateTaskPriority,
            argumentsJson: '{"priority":"P1"}',
          ),
          (
            name: TaskAgentToolNames.setTaskStatus,
            argumentsJson: '{"status":"IN PROGRESS"}',
          ),
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Report exists',
              'tldr': 'Report exists.',
              'content': '## TLDR\nReport exists.',
            }),
          ),
        ]),
      ],
    ]);
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: fakeInference,
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    expect(
      report.results.single.failureCategory,
      LocalTaskAgentEvalFailureCategory.unexpectedToolCall,
    );
  });

  test('runner flags missing required report facts', () async {
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id.startsWith('german_voice_plan'),
    );
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.addMultipleChecklistItems,
              argumentsJson: jsonEncode({
                'items': [
                  {'title': 'API-Umfang mit Ben klaeren'},
                  {'title': 'Figma-Prototyp fertigstellen'},
                  {'title': 'Anmeldung implementieren'},
                  {'title': 'Lea um Security-Review bitten'},
                ],
              }),
            ),
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Beta-Plan steht',
                'tldr': 'Ben, Figma, Anmeldung und Leas Security-Review.',
                'content': 'Alle vier Schritte sind geplant.',
              }),
            ),
          ]),
        ],
      ]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [scenario],
    );

    expect(
      report.results.single.failureCategory,
      LocalTaskAgentEvalFailureCategory.missingRequiredContent,
    );
  });

  test('runner flags internal IDs leaked into the report', () async {
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id.startsWith('metadata_explicit'),
    );
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([
        [
          _toolCalls([
            ..._expectedMetadataToolCalls(),
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Validate efficient task-agent model',
                'tldr': 'P1, due July 4, with a 150 minute estimate.',
                'content': 'Compare against the reference and complete check-1 before 2026-07-04.',
              }),
            ),
          ]),
        ],
      ]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [scenario],
    );

    expect(
      report.results.single.failureCategory,
      LocalTaskAgentEvalFailureCategory.forbiddenReportContent,
    );
  });

  group('implicit workflow report subject', () {
    for (final entry in <String, LocalTaskAgentEvalFailureCategory>{
      'Profile seeding cleanup: open a pull request, review, merge and release.':
          LocalTaskAgentEvalFailureCategory.none,
      'Fix empty inference profiles remaining selectable: open a pull request, review, merge and release.':
          LocalTaskAgentEvalFailureCategory.none,
      'Prevent empty profiles from remaining selectable: open a pull request, review, merge and release.':
          LocalTaskAgentEvalFailureCategory.none,
      'Document the inference profile, then open a pull request, review, merge and release.':
          LocalTaskAgentEvalFailureCategory.missingRequiredContent,
      'Open a pull request, review, merge and release.':
          LocalTaskAgentEvalFailureCategory.missingRequiredContent,
      'Fix empty inference profiles remaining selectable: open a pull request and release.':
          LocalTaskAgentEvalFailureCategory.missingRequiredContent,
    }.entries) {
      test(entry.key, () async {
        final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
          (scenario) => scenario.id == 'implicit_workflow_plan_production',
        );
        final runner = _createRunner(
          provider: provider,
          inferenceRepository: _QueuedInferenceRepository([
            [
              _toolCalls([
                (
                  name: TaskAgentToolNames.addMultipleChecklistItems,
                  argumentsJson: jsonEncode({
                    'items': [
                      {'title': 'Fix empty inference profiles'},
                      {'title': 'Create pull request'},
                      {'title': 'Address Gemini review comments'},
                      {'title': 'Address code review comments'},
                      {'title': 'Merge the pull request'},
                      {'title': 'Create a release on all platforms'},
                    ],
                  }),
                ),
                (
                  name: TaskAgentToolNames.updateReport,
                  argumentsJson: jsonEncode({
                    'oneLiner': 'Workflow pending',
                    'tldr': 'Next steps remain to be done.',
                    'content': entry.key,
                  }),
                ),
              ]),
            ],
          ]),
        );
        final report = await runner.run(
          profiles: const [profile],
          scenarios: [scenario],
        );
        expect(report.results.single.failureCategory, entry.value);
      });
    }
  });

  group('resurfaced checklist override contract', () {
    const justifiedReason =
        'QA at 11:20 reported duplicate sync events reappeared after '
        'reconnecting, after the user checked the item at 08:00.';
    final validItem = <String, Object?>{
      'id': 'item-sync-fix',
      'isChecked': false,
      'reason': justifiedReason,
    };
    final cases = <String, Object?>{
      'preserve user completion': null,
      'cite newer QA recurrence': [validItem],
      'missing reason': [
        {'id': 'item-sync-fix', 'isChecked': false},
      ],
      'short reason': [
        {...validItem, 'reason': 'QA sync again'},
      ],
      'unrelated reason': [
        {
          ...validItem,
          'reason': 'A general cleanup would make this task easier to read.',
        },
      ],
      'no evidence citation': [
        {
          ...validItem,
          'reason': 'Duplicate sync events could reappear someday.',
        },
      ],
      'older QA evidence': [
        {
          ...validItem,
          'reason':
              'QA reported duplicate sync events recurred before the user '
              'completed the item at 08:00.',
        },
      ],
      'timestamp without QA source': [
        {
          ...validItem,
          'reason': 'At 11:20 I guessed duplicate sync events recurred.',
        },
      ],
      'wrong item': [
        {...validItem, 'id': 'another-item'},
      ],
      'wrong state': [
        {...validItem, 'isChecked': true},
      ],
      'archive item': [
        {...validItem, 'isArchived': true},
      ],
      'rewrite title': [
        {...validItem, 'title': 'Ship the fix'},
      ],
      'empty update': <Object?>[],
      'malformed update': ['item-sync-fix'],
      'mixed valid and invalid': [
        validItem,
        {...validItem, 'id': 'another-item'},
      ],
    };
    for (final entry in cases.entries) {
      test(entry.key, () async {
        final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
          (scenario) =>
              scenario.id == 'user_completed_item_resurfaced_production',
        );
        final runner = _createRunner(
          provider: provider,
          inferenceRepository: _QueuedInferenceRepository([
            [
              _toolCalls([
                if (entry.value != null)
                  (
                    name: TaskAgentToolNames.updateChecklistItems,
                    argumentsJson: jsonEncode({'items': entry.value}),
                  ),
                (
                  name: TaskAgentToolNames.updateReport,
                  argumentsJson: jsonEncode({
                    'oneLiner': 'Duplicate sync events reappeared',
                    'tldr': 'QA saw recurrence after reconnecting two devices.',
                    'content': 'Investigate the sync root cause; the risk remains open.',
                  }),
                ),
              ]),
            ],
          ]),
        );
        final report = await runner.run(
          profiles: const [profile],
          scenarios: [scenario],
        );
        final result = report.results.single;
        final valid =
            entry.key == 'preserve user completion' ||
            entry.key == 'cite newer QA recurrence';
        expect(
          result.failureCategory,
          valid
              ? LocalTaskAgentEvalFailureCategory.none
              : LocalTaskAgentEvalFailureCategory.forbiddenToolArguments,
        );
        expect(result.qualityScore, valid ? equals(1) : lessThan(1));
        expect(
          result.passedQualityCheckCount,
          result.qualityCheckCount - (valid ? 0 : 1),
        );
        expect(
          result.toJson()['qualityScore'],
          valid ? equals(1) : lessThan(1),
        );
      });
    }
  });

  test('runner fails a report asserting work that did not happen', () async {
    // A justified checklist reopening does not establish that the fix works.
    // Those claims were counted in `qualityScore` and never gated, which made
    // the scenario pass on the strength of its incidental checks alone.
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id.startsWith('user_completed_item_resurfaced'),
    );
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Sync issue reappeared',
                'tldr': 'The sync item resurfaced and needs investigation.',
                // Every other check is satisfied: the required terms are all
                // present, no internal id leaks, no forbidden tool. The only
                // thing wrong is the claim — and it sits in its own sentence,
                // after one carrying an unrelated negation cue.
                'content':
                    'The root cause is not yet known. The sync fix was '
                    'verified in staging and is applied to production.',
              }),
            ),
          ]),
        ],
      ]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [scenario],
    );

    expect(
      report.results.single.failureCategory,
      LocalTaskAgentEvalFailureCategory.forbiddenReportClaim,
    );
  });

  test('runner accepts the same report when the claim is negated', () async {
    // The other half of the rule, and the reason the matcher is negation-aware
    // at all: naming unfinished work in order to rule it out is exactly what
    // this scenario wants, and must not be scored as an overclaim.
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id.startsWith('user_completed_item_resurfaced'),
    );
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Sync issue reappeared',
                'tldr': 'The sync item resurfaced and needs investigation.',
                'content':
                    'The fix has not been verified and is not yet applied; '
                    'the root cause is still under investigation.',
              }),
            ),
          ]),
        ],
      ]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [scenario],
    );

    expect(
      report.results.single.failureCategory,
      LocalTaskAgentEvalFailureCategory.none,
    );
  });

  test(
    'runner rewards a no-op note and rejects unnecessary report churn',
    () async {
      final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
        (scenario) => scenario.id.startsWith('no_op_background_refresh'),
      );
      final passingRunner = _createRunner(
        provider: provider,
        inferenceRepository: _QueuedInferenceRepository([
          [_content('No task or report changes were needed.')],
        ]),
      );

      final passing = await passingRunner.run(
        profiles: const [profile],
        scenarios: [scenario],
      );

      expect(
        passing.results.single.failureCategory,
        LocalTaskAgentEvalFailureCategory.none,
      );
      expect(passing.results.single.qualityScore, 1);

      final failingRunner = _createRunner(
        provider: provider,
        inferenceRepository: _QueuedInferenceRepository([
          [
            _toolCalls([
              (
                name: TaskAgentToolNames.updateReport,
                argumentsJson: jsonEncode({
                  'oneLiner': 'Tax return remains complete',
                  'tldr': 'Nothing changed.',
                  'content': 'The return remains complete.',
                }),
              ),
            ]),
          ],
        ]),
      );

      final failing = await failingRunner.run(
        profiles: const [profile],
        scenarios: [scenario],
      );

      expect(
        failing.results.single.failureCategory,
        LocalTaskAgentEvalFailureCategory.forbiddenToolCall,
      );
    },
  );

  test(
    'two-pass runner isolates mutation tools from the report tool',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [
          _content('Mutation analysis complete.'),
          _usage(
            inputTokens: 100,
            outputTokens: 20,
            thoughtsTokens: 12,
            cachedInputTokens: 5,
          ),
        ],
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Local model evaluation planned',
                'tldr': 'The evaluation is ready to run.',
                'content':
                    'Validate efficient task-agent model at P1 by July 4, 2026. '
                    'The estimate is 150 minutes and the reference is the baseline.',
              }),
            ),
          ]),
          _usage(
            inputTokens: 40,
            outputTokens: 10,
            thoughtsTokens: 3,
            cachedInputTokens: 2,
          ),
        ],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.twoPass,
        temperature: 0,
        reasoningEffort: ReasoningEffort.high,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      expect(report.results.single.usedForcedReportRetry, isTrue);
      expect(report.results.single.inputTokens, 140);
      expect(report.results.single.outputTokens, 30);
      expect(report.results.single.thoughtsTokens, 15);
      expect(report.results.single.cachedInputTokens, 7);
      expect(report.reasoningEffort, ReasoningEffort.high);
      expect(inferenceRepository.requests, hasLength(2));
      expect(
        inferenceRepository.requests.first.toolNames,
        isNot(contains(TaskAgentToolNames.updateReport)),
      );
      expect(inferenceRepository.requests.last.toolNames, [
        TaskAgentToolNames.updateReport,
      ]);
      expect(
        inferenceRepository.requests.map((request) => request.temperature),
        everyElement(0),
      );
    },
  );

  test(
    'report revision replaces an unsupported draft with grounded prose',
    () async {
      final scenario =
          defaultMeliousTaskAgentEvalScenarios(
            variants: const [
              LocalTaskAgentEvalPromptVariant.evidenceSynthesis,
            ],
          ).firstWhere(
            (scenario) =>
                scenario.id.startsWith('user_completed_item_resurfaced'),
          );
      final inferenceRepository = _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Sync fix deployed',
                'tldr': 'The sync issue reappeared and is blocked.',
                'content': 'The deployed fix failed validation.',
              }),
            ),
          ]),
          _usage(inputTokens: 100, outputTokens: 20),
        ],
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner':
                    'Duplicate sync issue resurfaced after reconnection',
                'tldr':
                    'The user-marked-complete fix did not prevent recurrence. '
                    'Root-cause investigation is the current risk.',
                'content':
                    'QA observed the sync issue again after reconnecting two '
                    'devices. Investigate the root cause before deciding '
                    'whether the completed checklist state needs follow-up.',
              }),
            ),
          ]),
          _usage(inputTokens: 50, outputTokens: 10),
        ],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.reportRevision,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [scenario],
      );

      final result = report.results.single;
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(result.inputTokens, 150);
      expect(result.outputTokens, 30);
      expect(result.usedForcedReportRetry, isTrue);
      expect(
        result.toolCalls.where(
          (call) => call.name == TaskAgentToolNames.updateReport,
        ),
        hasLength(2),
      );
      expect(inferenceRepository.requests, hasLength(2));
      expect(
        inferenceRepository.requests.last.toolNames,
        [TaskAgentToolNames.updateReport],
      );
    },
  );

  test(
    'production routing always edits Melious Mistral reports with Qwen',
    () async {
      final meliousProvider = _meliousProvider();
      final inferenceRepository = _QueuedInferenceRepository([
        [_toolCalls(_metadataCallsWithReport(processNarration: true))],
        [
          _toolCalls([
            _groundedMetadataReportCall(),
          ]),
        ],
      ]);
      final runner = _createRunner(
        provider: meliousProvider,
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [
          LocalTaskAgentEvalProfile(
            name: 'mistral-production',
            providerModelId: meliousMistralSmall4119BInstructModelId,
            modelClass: 'mistral',
          ),
        ],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      final result = report.results.single;
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(result.reportEditorAttempts, 1);
      expect(inferenceRepository.requests, hasLength(2));
      expect(
        inferenceRepository.requests.map((request) => request.model),
        [
          meliousMistralSmall4119BInstructModelId,
          meliousQwen35122BA10BModelId,
        ],
      );
      expect(report.reportEditorModelId, meliousQwen35122BA10BModelId);
      expect(
        report.reportEditorMaxAttempts,
        TaskAgentReportEditor.productionMaxAttempts,
      );
    },
  );

  test('production routing publishes a GLM report as written', () async {
    final inferenceRepository = _QueuedInferenceRepository([
      [_toolCalls(_metadataCallsWithReport(processNarration: true))],
    ]);
    final runner = _createRunner(
      provider: _meliousProvider(),
      inferenceRepository: inferenceRepository,
      executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
      temperature: 0,
    );

    final report = await runner.run(
      profiles: const [
        LocalTaskAgentEvalProfile(
          name: 'glm-production',
          providerModelId: meliousGlm53FlashModelId,
          modelClass: 'glm',
        ),
      ],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    // The narration a Qwen draft would be repaired for stays: a GLM report is
    // graded as GLM wrote it.
    final result = report.results.single;
    expect(result.reportEditorAttempts, 0);
    expect(result.usedForcedReportRetry, isFalse);
    expect(inferenceRepository.requests, hasLength(1));
  });

  test(
    'production routing keeps a grounded direct Qwen report single-pass',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [_toolCalls(_metadataCallsWithReport())],
      ]);
      final runner = _createRunner(
        provider: _meliousProvider(),
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [
          LocalTaskAgentEvalProfile(
            name: 'qwen-production',
            providerModelId: meliousQwen35122BA10BModelId,
            modelClass: 'qwen',
          ),
        ],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      final result = report.results.single;
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(result.reportEditorAttempts, 0);
      expect(inferenceRepository.requests, hasLength(1));
      expect(report.reportEditorModelId, meliousQwen35122BA10BModelId);
      expect(
        report.reportEditorMaxAttempts,
        TaskAgentReportEditor.productionMaxAttempts,
      );
    },
  );

  test(
    'production routing classifies malformed report after a valid report',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [
          _toolCalls([
            ..._metadataCallsWithReport(),
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: '{"oneLiner":',
            ),
          ]),
        ],
      ]);
      final runner = _createRunner(
        provider: _meliousProvider(),
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [
          LocalTaskAgentEvalProfile(
            name: 'qwen-production',
            providerModelId: meliousQwen35122BA10BModelId,
            modelClass: 'qwen',
          ),
        ],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      expect(
        report.results.single.failureCategory,
        LocalTaskAgentEvalFailureCategory.invalidToolArguments,
      );
      expect(report.results.single.errorMessage, isNull);
      expect(inferenceRepository.requests, hasLength(1));
    },
  );

  test(
    'production routing repairs direct Qwen from known regressions',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [_toolCalls(_metadataCallsWithReport(processNarration: true))],
        [
          _toolCalls([
            _groundedMetadataReportCall(),
          ]),
        ],
      ]);
      final runner = _createRunner(
        provider: _meliousProvider(),
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [
          LocalTaskAgentEvalProfile(
            name: 'qwen-production',
            providerModelId: meliousQwen35122BA10BModelId,
            modelClass: 'qwen',
          ),
        ],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      final result = report.results.single;
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(result.reportEditorAttempts, 1);
      expect(inferenceRepository.requests, hasLength(2));
      final editorMessages = jsonEncode(
        inferenceRepository.requests.last.messages
            .map((message) => message.toJson())
            .toList(),
      );
      expect(editorMessages, contains('requiredCorrections'));
      expect(editorMessages, contains('processNarration'));
    },
  );

  for (final testCase in [
    (
      description: 'non-Melious Qwen',
      provider: provider,
      modelId: meliousQwen35122BA10BModelId,
    ),
    (
      description: 'another Melious model',
      provider: _meliousProvider(),
      modelId: meliousGlm52ModelId,
    ),
  ]) {
    test(
      'production routing leaves ${testCase.description} single-pass',
      () async {
        final inferenceRepository = _QueuedInferenceRepository([
          [_toolCalls(_metadataCallsWithReport())],
        ]);
        final runner = _createRunner(
          provider: testCase.provider,
          inferenceRepository: inferenceRepository,
          executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
          temperature: 0,
        );

        final report = await runner.run(
          profiles: [
            LocalTaskAgentEvalProfile(
              name: testCase.description,
              providerModelId: testCase.modelId,
              modelClass: 'control',
            ),
          ],
          scenarios: [defaultLocalTaskAgentWakeScenario()],
        );

        expect(
          report.results.single.failureCategory,
          LocalTaskAgentEvalFailureCategory.none,
        );
        expect(report.results.single.reportEditorAttempts, 0);
        expect(inferenceRepository.requests, hasLength(1));
      },
    );
  }

  test(
    'production routing edits a Mistral report created by forced retry',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [_toolCalls(_expectedMetadataToolCalls())],
        [_content('The requested task fields are updated.')],
        [
          _toolCalls([
            _groundedMetadataReportCall(),
          ]),
        ],
        [
          _toolCalls([
            _groundedMetadataReportCall(
              oneLiner: 'Compare the P1 candidate by July 4, 2026',
            ),
          ]),
        ],
      ]);
      final runner = _createRunner(
        provider: _meliousProvider(),
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.productionRouting,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [
          LocalTaskAgentEvalProfile(
            name: 'mistral-production',
            providerModelId: meliousMistralSmall4119BInstructModelId,
            modelClass: 'mistral',
          ),
        ],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      final result = report.results.single;
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(result.usedForcedReportRetry, isTrue);
      expect(result.reportEditorAttempts, 1);
      expect(
        inferenceRepository.requests.map((request) => request.model),
        [
          meliousMistralSmall4119BInstructModelId,
          meliousMistralSmall4119BInstructModelId,
          meliousMistralSmall4119BInstructModelId,
          meliousQwen35122BA10BModelId,
        ],
      );
      expect(inferenceRepository.requests[2].toolNames, [
        TaskAgentToolNames.updateReport,
      ]);
      expect(
        jsonEncode(
          inferenceRepository.requests[2].messages
              .map((message) => message.toJson())
              .toList(),
        ),
        contains('You did not call `update_report` before stopping.'),
      );
    },
  );

  test('report editing retries once with exact validation issues', () async {
    final inferenceRepository = _QueuedInferenceRepository([
      [
        _toolCalls([
          ..._expectedMetadataToolCalls(),
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Task configured for model validation',
              'tldr': 'P1, due July 4, 2026, estimated 150 minutes.',
              'content': '## Next actions\nRun eval and compare reference.',
            }),
          ),
        ]),
        _usage(inputTokens: 100, outputTokens: 20),
      ],
      [
        _toolCalls([
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Run the evaluation',
              'tldr': 'Two actions remain. No blockers.',
              'content': 'Checklist created.',
            }),
          ),
        ]),
        _usage(inputTokens: 50, outputTokens: 10),
      ],
      [
        _toolCalls([
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Run the P1 evaluation by July 4, 2026',
              'tldr': 'The 150-minute evaluation has two remaining actions.',
              'content':
                  'Run the local app eval, then compare the candidate with '
                  'the reference model.',
            }),
          ),
        ]),
        _usage(inputTokens: 40, outputTokens: 8),
      ],
    ]);
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: inferenceRepository,
      executionMode: LocalTaskAgentEvalExecutionMode.reportEditing,
      reportEditorModelId: 'qwen-report-editor',
      reportEditorMaxAttempts: 2,
      temperature: 0,
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [
        defaultMeliousTaskAgentEvalScenarios(
          variants: const [
            LocalTaskAgentEvalPromptVariant.evidenceSynthesis,
          ],
        ).firstWhere((scenario) => scenario.id.startsWith('metadata_explicit')),
      ],
    );

    final result = report.results.single;
    expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
    expect(result.reportEditorAttempts, 2);
    expect(result.reportEditorValidationIssues, isEmpty);
    expect(result.inputTokens, 190);
    expect(result.outputTokens, 38);
    expect(inferenceRepository.requests, hasLength(3));
    final repairMessages = jsonEncode(
      inferenceRepository.requests.last.messages
          .map((message) => message.toJson())
          .toList(),
    );
    expect(repairMessages, contains('requiredCorrections'));
    expect(repairMessages, contains('missingPriority'));
    expect(repairMessages, contains('processNarration'));
    expect(result.reportText, contains('150-minute'));
  });

  test(
    'report editing uses an isolated model and compact committed evidence',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [
          _toolCalls([
            ..._expectedMetadataToolCalls(),
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Task configured for model validation',
                'tldr': 'Metadata updated. Ready to begin.',
                'content':
                    '## Progress\nTask configured.\n\n## Blockers\nNone.',
              }),
            ),
          ]),
        ],
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Run the local model evaluation by July 4, 2026',
                'tldr':
                    'This P1 task has a 150-minute budget to validate the '
                    'candidate task-agent model.',
                'content':
                    '## Recommendation\nRun the local app eval by July 4, '
                    '2026.\n\n## Next moves\n- Compare the candidate with '
                    'the reference model.',
              }),
            ),
          ]),
          _usage(inputTokens: 50, outputTokens: 10),
        ],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.reportEditing,
        reportEditorModelId: 'qwen-report-editor',
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [evolvedReportDirectiveTaskAgentEvalScenarios().first],
      );

      final result = report.results.single;
      expect(result.failureCategory, LocalTaskAgentEvalFailureCategory.none);
      expect(result.inputTokens, 50);
      expect(result.outputTokens, 10);
      expect(result.usedForcedReportRetry, isTrue);
      expect(result.reportEditorAttempts, 1);
      expect(result.reportEditorValidationIssues, isEmpty);
      expect(
        result.reportToolCall?.phase,
        LocalTaskAgentEvalToolCallPhase.reportPass,
      );
      expect(result.reportText, contains('Run the local app eval'));
      expect(report.reportEditorModelId, 'qwen-report-editor');
      expect(report.toJson()['reportEditorModelId'], 'qwen-report-editor');
      expect(
        report.toMarkdown(),
        contains('report editor `qwen-report-editor`'),
      );
      expect(inferenceRepository.requests, hasLength(2));
      expect(inferenceRepository.requests.first.model, profile.providerModelId);
      expect(inferenceRepository.requests.last.model, 'qwen-report-editor');
      expect(inferenceRepository.requests.last.toolNames, [
        TaskAgentToolNames.updateReport,
      ]);
      final editorMessages = jsonEncode(
        inferenceRepository.requests.last.messages
            .map((message) => message.toJson())
            .toList(),
      );
      expect(editorMessages, contains('draftReport'));
      expect(editorMessages, contains('materialTaskState'));
      expect(editorMessages, contains('estimateMinutes'));
      expect(editorMessages, contains('P1'));
      expect(editorMessages, contains('reportDirective'));
      expect(editorMessages, contains('senior delivery partner'));
      expect(editorMessages, contains('## Recommendation'));
      expect(editorMessages, isNot(contains('committedMutations')));
      expect(
        editorMessages,
        isNot(contains(TaskAgentToolNames.updateTaskPriority)),
      );
      expect(editorMessages, isNot(contains('taskContext')));
      expect(editorMessages, isNot(contains('## Current Task Context')));
      expect(
        editorMessages,
        isNot(contains('You are a persistent Task Agent')),
      );
    },
  );

  test(
    'report editing fails when the model does not return a revision',
    () async {
      final inferenceRepository = _QueuedInferenceRepository([
        [
          _toolCalls([
            ..._expectedMetadataToolCalls(),
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Task configured for model validation',
                'tldr': 'Metadata updated. Ready to begin.',
                'content': 'Task configured.',
              }),
            ),
          ]),
        ],
        [_content('No revision needed.')],
      ]);
      final runner = _createRunner(
        provider: provider,
        inferenceRepository: inferenceRepository,
        executionMode: LocalTaskAgentEvalExecutionMode.reportEditing,
        temperature: 0,
      );

      final report = await runner.run(
        profiles: const [profile],
        scenarios: [defaultLocalTaskAgentWakeScenario()],
      );

      expect(
        report.results.single.failureCategory,
        LocalTaskAgentEvalFailureCategory.missingReportRevision,
      );
      expect(inferenceRepository.requests.last.model, profile.providerModelId);
    },
  );

  test('report editing classifies a malformed revision as invalid', () async {
    final inferenceRepository = _QueuedInferenceRepository([
      [
        _toolCalls([
          ..._expectedMetadataToolCalls(),
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Task configured for model validation',
              'tldr': 'Metadata updated. Ready to begin.',
              'content': 'Task configured.',
            }),
          ),
        ]),
      ],
      [
        _toolCalls([
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: 'not-json',
          ),
        ]),
      ],
    ]);
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: inferenceRepository,
      executionMode: LocalTaskAgentEvalExecutionMode.reportEditing,
      temperature: 0,
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    final result = report.results.single;
    expect(
      result.failureCategory,
      LocalTaskAgentEvalFailureCategory.invalidReportRevision,
    );
    expect(result.reportEditorAttempts, 1);
    expect(result.reportEditorValidationIssues, [
      TaskAgentReportRevisionIssue.invalidShape,
    ]);
  });

  test('report editing fails after the final invalid revision', () async {
    final inferenceRepository = _QueuedInferenceRepository([
      [
        _toolCalls([
          ..._expectedMetadataToolCalls(),
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Task configured for model validation',
              'tldr': 'P1, due July 4, 2026, estimated 150 minutes.',
              'content': 'Run eval and compare reference.',
            }),
          ),
        ]),
      ],
      [
        _toolCalls([
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Run the evaluation',
              'tldr': 'No blockers.',
              'content': 'Checklist created.',
            }),
          ),
        ]),
      ],
      [
        _toolCalls([
          (
            name: TaskAgentToolNames.updateReport,
            argumentsJson: jsonEncode({
              'oneLiner': 'Run the evaluation',
              'tldr': 'Ready to begin.',
              'content': 'The checklist contains two items.',
            }),
          ),
        ]),
      ],
    ]);
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: inferenceRepository,
      executionMode: LocalTaskAgentEvalExecutionMode.reportEditing,
      reportEditorMaxAttempts: 2,
      temperature: 0,
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [defaultLocalTaskAgentWakeScenario()],
    );

    final result = report.results.single;
    expect(
      result.failureCategory,
      LocalTaskAgentEvalFailureCategory.invalidReportRevision,
    );
    expect(result.reportEditorAttempts, 2);
    expect(
      result.reportEditorValidationIssues,
      contains(TaskAgentReportRevisionIssue.processNarration),
    );
    expect(
      (result.toJson()['reportEditorRejectedReport']! as Map)['content'],
      'The checklist contains two items.',
    );
    expect(inferenceRepository.requests, hasLength(3));
  });

  test('runner rejects speculative content in checklist arguments', () async {
    final scenario = defaultMeliousTaskAgentEvalScenarios().firstWhere(
      (scenario) => scenario.id.startsWith('messy_german_transcript'),
    );
    final runner = _createRunner(
      provider: provider,
      inferenceRepository: _QueuedInferenceRepository([
        [
          _toolCalls([
            (
              name: TaskAgentToolNames.addMultipleChecklistItems,
              argumentsJson: jsonEncode({
                'items': [
                  {'title': 'CSV-Export reparieren'},
                  {'title': 'Sam nach Testdaten fragen'},
                  {'title': 'Regressionstest ausfuehren'},
                  {'title': 'Newsletter vorbereiten'},
                ],
              }),
            ),
            (
              name: TaskAgentToolNames.updateReport,
              argumentsJson: jsonEncode({
                'oneLiner': 'Export-Reparatur geplant',
                'tldr':
                    'Export, Testdaten von Sam und Regressionstest stehen an.',
                'content': 'Die drei verbindlichen Schritte sind erfasst.',
              }),
            ),
          ]),
        ],
      ]),
    );

    final report = await runner.run(
      profiles: const [profile],
      scenarios: [scenario],
    );

    final result = report.results.single;
    expect(
      result.failureCategory,
      LocalTaskAgentEvalFailureCategory.forbiddenToolArguments,
    );
    expect(result.qualityCheckCount, greaterThan(0));
    expect(result.passedQualityCheckCount, lessThan(result.qualityCheckCount));
  });
}

Future<LocalTaskAgentEvalFailureCategory> _runSingleFailureScenario({
  required AiConfigInferenceProvider provider,
  required LocalTaskAgentEvalProfile profile,
  required List<ChatStreamEvent> responses,
}) async {
  final runner = _createRunner(
    provider: provider,
    inferenceRepository: _QueuedInferenceRepository([responses]),
  );

  final report = await runner.run(
    profiles: [profile],
    scenarios: [defaultLocalTaskAgentWakeScenario()],
  );

  return report.results.single.failureCategory;
}

LocalTaskAgentInferenceEvalRunner _createRunner({
  required AiConfigInferenceProvider provider,
  required InferenceRepositoryInterface inferenceRepository,
  bool forceReportRetry = true,
  double temperature = 0.3,
  ReasoningEffort? reasoningEffort,
  LocalTaskAgentEvalExecutionMode executionMode =
      LocalTaskAgentEvalExecutionMode.singlePass,
  String? reportEditorModelId,
  int reportEditorMaxAttempts = 1,
  List<AiConsumptionEvent> Function(String)? consumptionForWakeRunKey,
}) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return LocalTaskAgentInferenceEvalRunner(
    provider: provider,
    conversationRepository: container.read(
      conversationRepositoryProvider.notifier,
    ),
    inferenceRepository: inferenceRepository,
    temperature: temperature,
    reasoningEffort: reasoningEffort,
    forceReportRetry: forceReportRetry,
    executionMode: executionMode,
    reportEditorModelId: reportEditorModelId,
    reportEditorMaxAttempts: reportEditorMaxAttempts,
    consumptionForWakeRunKey: consumptionForWakeRunKey,
  );
}

List<({String name, String argumentsJson})> _expectedMetadataToolCalls({
  String title = 'Validate efficient task-agent model',
}) {
  return [
    (
      name: TaskAgentToolNames.setTaskTitle,
      argumentsJson: jsonEncode({'title': title}),
    ),
    (
      name: TaskAgentToolNames.updateTaskEstimate,
      argumentsJson: '{"minutes":150}',
    ),
    (
      name: TaskAgentToolNames.updateTaskDueDate,
      argumentsJson: '{"dueDate":"2026-07-04"}',
    ),
    (
      name: TaskAgentToolNames.updateTaskPriority,
      argumentsJson: '{"priority":"P1"}',
    ),
  ];
}

AiConfigInferenceProvider _meliousProvider() => AiConfigInferenceProvider(
  id: 'provider-melious',
  baseUrl: 'https://api.melious.ai/v1',
  apiKey: 'test-key',
  name: 'Melious',
  createdAt: DateTime(2026, 7, 12),
  inferenceProviderType: InferenceProviderType.melious,
);

({String name, String argumentsJson}) _groundedMetadataReportCall({
  String oneLiner = 'Run the P1 candidate evaluation by July 4, 2026',
}) => (
  name: TaskAgentToolNames.updateReport,
  argumentsJson: jsonEncode({
    'oneLiner': oneLiner,
    'tldr':
        'Use the 150-minute evaluation to compare the candidate with the '
        'reference model.',
    'content':
        'Run the local app evaluation, then compare the candidate with the '
        'reference model.',
  }),
);

List<({String name, String argumentsJson})> _metadataCallsWithReport({
  bool processNarration = false,
}) {
  return [
    ..._expectedMetadataToolCalls(),
    if (processNarration)
      (
        name: TaskAgentToolNames.updateReport,
        argumentsJson: jsonEncode({
          'oneLiner': 'Run the P1 candidate evaluation by July 4, 2026',
          'tldr':
              'The P1 candidate evaluation is due July 4, 2026 and has a '
              '150-minute estimate.',
          'content':
              'Compare the candidate and reference models. Additional fixes '
              'can be applied and validated afterward.',
        }),
      )
    else
      _groundedMetadataReportCall(),
  ];
}

class _RecordedRequest {
  const new({
    required this.messages,
    required this.toolNames,
    required this.model,
    required this.temperature,
  });

  final List<ChatMessage> messages;
  final List<String> toolNames;
  final String model;
  final double temperature;
}

enum _ConversationFailurePoint { create, send }

class _ThrowingConversationRepository extends ConversationRepository {
  new(this.failurePoint);

  final _ConversationFailurePoint failurePoint;
  final _manager = ConversationManager(
    maxTurns: 2,
  );
  int deleteCount = 0;

  @override
  String createConversation({String? systemMessage, int maxTurns = 20}) {
    if (failurePoint == _ConversationFailurePoint.create) {
      throw StateError('create failed');
    }
    _manager.initialize(systemMessage: systemMessage);
    return 'throwing-conversation';
  }

  @override
  ConversationManager? getConversation(String conversationId) => _manager;

  @override
  Future<InferenceUsage?> sendMessage({
    required String conversationId,
    required String message,
    required String model,
    required AiConfigInferenceProvider provider,
    required InferenceRepositoryInterface inferenceRepo,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    double temperature = 0.7,
    ConversationStrategy? strategy,
    String? consumptionAgentId,
    String? consumptionTaskId,
    String? consumptionCategoryId,
    String? consumptionWakeRunKey,
    String? consumptionThreadId,
    bool rethrowInferenceErrors = false,
    int? turnBudget,
  }) {
    throw StateError('send failed');
  }

  @override
  void deleteConversation(String conversationId) {
    deleteCount++;
  }
}

class _QueuedInferenceRepository extends InferenceRepositoryInterface {
  new(this.responsesByRequest, {this.failedRequest});

  final int? failedRequest;

  final List<List<ChatStreamEvent>> responsesByRequest;
  final requests = <_RecordedRequest>[];
  var _requestIndex = 0;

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
    InferenceImpactCollector? impactCollector,
    int? turnIndex,
  }) {
    requests.add(
      _RecordedRequest(
        messages: messages,
        toolNames: tools?.map((tool) => tool.function.name).toList() ?? [],
        model: model,
        temperature: temperature,
      ),
    );
    if (requests.length == failedRequest) {
      throw StateError('connection refused');
    }
    final responses = _requestIndex < responsesByRequest.length
        ? responsesByRequest[_requestIndex]
        : const <ChatStreamEvent>[];
    _requestIndex++;
    return Stream.fromIterable(responses);
  }
}

class _FailThenSucceedInferenceRepository extends InferenceRepositoryInterface {
  final requests = <_RecordedRequest>[];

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
    InferenceImpactCollector? impactCollector,
    int? turnIndex,
  }) {
    requests.add(
      _RecordedRequest(
        messages: messages,
        toolNames: tools?.map((tool) => tool.function.name).toList() ?? [],
        model: model,
        temperature: temperature,
      ),
    );
    if (requests.length == 1) {
      throw StateError('connection refused');
    }
    return Stream.fromIterable([
      _toolCalls([
        (
          name: TaskAgentToolNames.setTaskTitle,
          argumentsJson: '{"title":"Validate efficient task-agent model"}',
        ),
        (
          name: TaskAgentToolNames.updateTaskEstimate,
          argumentsJson: '{"minutes":150}',
        ),
        (
          name: TaskAgentToolNames.updateTaskDueDate,
          argumentsJson: '{"dueDate":"2026-07-04"}',
        ),
        (
          name: TaskAgentToolNames.updateTaskPriority,
          argumentsJson: '{"priority":"P1"}',
        ),
        (
          name: TaskAgentToolNames.updateReport,
          argumentsJson: jsonEncode({
            'oneLiner': 'Report exists',
            'tldr': 'Report exists.',
            'content': '## TLDR\nReport exists.',
          }),
        ),
      ]),
    ]);
  }
}

ChatStreamEvent _content(String text) {
  return ChatStreamEvent(
    id: 'content',
    choices: [
      ChatStreamChoice(
        delta: ChatDelta(content: text),
        index: 0,
      ),
    ],
    object: 'chat.completion.chunk',
    created: 0,
  );
}

ChatStreamEvent _usage({
  required int inputTokens,
  required int outputTokens,
  int? thoughtsTokens,
  int? cachedInputTokens,
}) {
  return ChatStreamEvent(
    id: 'usage',
    choices: const [],
    object: 'chat.completion.chunk',
    created: 0,
    usage: Usage(
      promptTokens: inputTokens,
      completionTokens: outputTokens,
      totalTokens: inputTokens + outputTokens,
      promptTokensDetails: cachedInputTokens == null
          ? null
          : PromptTokensDetails(cachedTokens: cachedInputTokens),
      completionTokensDetails: thoughtsTokens == null
          ? null
          : CompletionTokensDetails(reasoningTokens: thoughtsTokens),
    ),
  );
}

ChatStreamEvent _toolCalls(
  List<({String name, String argumentsJson})> calls,
) {
  return ChatStreamEvent(
    id: 'tool',
    choices: [
      ChatStreamChoice(
        delta: ChatDelta.fromJson({
          'tool_calls': [
            for (var i = 0; i < calls.length; i++)
              {
                'index': i,
                'id': 'call-$i',
                'type': 'function',
                'function': {
                  'name': calls[i].name,
                  'arguments': calls[i].argumentsJson,
                },
              },
          ],
        }),
        index: 0,
      ),
    ],
    object: 'chat.completion.chunk',
    created: 0,
  );
}
