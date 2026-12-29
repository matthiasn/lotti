import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/seeded_directive_content.dart';
import 'package:lotti/features/agents/workflow/task_agent_evidence_synthesis.dart';
import 'package:lotti/features/agents/workflow/task_agent_prompt_builder.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';

import '../test_utils.dart';

void main() {
  group('TaskAgentPromptBuilder.buildSystemPrompt', () {
    test(
      'the full scaffold asks for every change in one turn where it tells '
      'the agent to call its tools, with the report in a later turn',
      () {
        final full = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
        );
        final compact = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
          modelId: 'qwen3.5-122b-a10b',
        );
        const rule = TaskAgentPromptBuilder.oneTurnRule;

        expect(rule, contains('ONE assistant turn'));
        expect(rule, contains('`update_report` is never in that turn'));
        expect(rule, contains("needs an earlier call's result"));

        // In the numbered step that sends the agent to its tools, not among
        // the tool rules further down, where it was followed half the time.
        expect(
          full.indexOf(rule),
          inInclusiveRange(
            full.indexOf('2. Call tools when appropriate'),
            full.indexOf('3. Keep private notes out of the report'),
          ),
        );
        // The compact scaffold keeps its own line and does not get the rule:
        // with it in their Wake Protocol, Qwen and Mistral Small sent the
        // report in the same turn as the changes.
        expect(compact, isNot(contains(rule)));
        expect(
          compact,
          contains(
            'Batch independent mutations in one assistant turn, but never '
            'batch\n  `update_report` with them',
          ),
        );
      },
    );

    test(
      'sends the agent to refresh_pull_requests only for a pull request '
      'the wake could not read',
      () {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
        );

        expect(
          prompt,
          contains(
            'Call `refresh_pull_requests` only when a linked pull request\n'
            'is marked not refreshed, once, to read it again — never for a '
            'missing summary.',
          ),
        );
        expect(prompt, contains('where one is written'));
        expect(prompt, isNot(contains('it may have merged since')));
      },
    );

    test(
      'tells the agent to write a document only when asked, that the write '
      'is not a proposal, and to read one before revising it',
      () {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
        );

        expect(prompt, contains('## Documents'));
        expect(
          prompt,
          contains(
            'Write a document, or a new version of one, ONLY when the user '
            'asks for it',
          ),
        );
        expect(prompt, contains('is never a reason on its own'));
        expect(prompt, contains('`write_document_version` is not a proposal'));
        expect(prompt, contains('with no confirmation'));
        expect(
          prompt.indexOf('call `read_document`'),
          lessThan(prompt.indexOf('`write_document_version` with that')),
        );
      },
    );

    test(
      'reads a request to add a document as one for a new document, open '
      'until a document is written after it, and acted on in that wake',
      () {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
        );

        expect(
          prompt,
          contains(
            'A request that asks to add, create, write or make a document '
            'asks for a NEW\ndocument: propose it with `propose_document`, '
            'even when the task already holds\ndocuments.',
          ),
        );
        expect(
          prompt,
          contains(
            'A listed document answers it only when the user names that\n'
            'document or asks to change it.',
          ),
        );
        expect(
          prompt,
          contains(
            'a request made after every listed document was written is still '
            'open — act\non it in this wake, whatever else did or did not '
            'change on the task.',
          ),
        );
        expect(
          prompt,
          contains(
            'a request one of them answered\nis closed, and the document is '
            'never written again.',
          ),
        );
      },
    );

    test('both scaffolds defer routine language writes on no-change wakes', () {
      for (final modelId in const [
        'glm-5.3-flash',
        'deepseek-v4.1-flash',
        'qwen3.5-122b-a10b',
        'mistral-small-4-119b-instruct',
      ]) {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
          modelId: modelId,
        );
        expect(
          prompt,
          contains(TaskAgentReportPolicy.languageRule),
          reason: modelId,
        );
      }
    });

    test('identifies only empty and seeded report directives as built in', () {
      for (final scenario in [
        (directive: '', expected: true),
        (directive: taskAgentReportDirective, expected: true),
        (directive: '  $taskAgentReportDirective  ', expected: true),
        (directive: 'Lead with a risk callout.', expected: false),
      ]) {
        expect(
          TaskAgentPromptBuilder.usesBuiltInReportContract(
            makeTestTemplateVersion(reportDirective: scenario.directive),
          ),
          scenario.expected,
          reason: scenario.directive,
        );
      }
    });

    test('resolves the same evolved directive for executor and editor', () {
      const evolvedDirective = '''
Lead with the delivery decision, then list only evidence-backed next moves.
Use the task language and omit empty sections.
''';
      final version = makeTestTemplateVersion(
        reportDirective: '  $evolvedDirective  ',
      );

      expect(
        TaskAgentPromptBuilder.effectiveReportDirective(
          version: version,
          modelId: 'mistral-small-4-119b-instruct',
        ),
        evolvedDirective.trim(),
      );
      expect(
        TaskAgentPromptBuilder.effectiveReportDirective(
          version: makeTestTemplateVersion(
            reportDirective: taskAgentReportDirective,
          ),
          modelId: 'mistral-small-4-119b-instruct',
        ),
        contains('`Progress` (`points`)'),
      );
    });

    test('legacy directives-only template uses the combined heading', () {
      final version = makeTestTemplateVersion(
        directives: 'You are precise and concise.',
      );

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, contains(TaskAgentPromptBuilder.taskAgentScaffoldCore));
      expect(prompt, contains('## Report Directive'));
      expect(prompt, contains('## Evidence-First Synthesis Protocol'));
      expect(prompt, contains('## Your Personality & Directives'));
      expect(prompt, contains('You are precise and concise.'));
    });

    test('new-style reportDirective replaces the default report scaffold', () {
      final version = makeTestTemplateVersion(
        reportDirective: 'Lead the report with a risk callout.',
        generalDirective: 'Be proactive about blockers.',
      );

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, contains(TaskAgentPromptBuilder.taskAgentScaffoldCore));
      expect(prompt, contains('## Report Directive'));
      expect(prompt, contains('Lead the report with a risk callout.'));
      // No soul → general directive uses the combined heading.
      expect(prompt, contains('## Your Personality & Directives'));
      expect(prompt, contains('Be proactive about blockers.'));
    });

    test(
      'uses evidence-first report guidance when only generalDirective is set',
      () {
        final version = makeTestTemplateVersion(
          generalDirective: 'Stay terse.',
        );

        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: version,
          soulVersion: null,
        );

        expect(prompt, contains('## Report Directive'));
        expect(prompt, contains('Write the report as sections'));
        expect(prompt, isNot(contains('Include 1-2 relevant emojis')));
        expect(prompt, contains('Stay terse.'));
      },
    );

    test('soul splits personality from operational directives', () {
      final version = makeTestTemplateVersion(
        generalDirective: 'Escalate blockers quickly.',
        reportDirective: 'Keep the TLDR to one line.',
      );
      final soul = makeTestSoulDocumentVersion(
        voiceDirective: 'Warm but direct.',
        toneBounds: 'Never sarcastic.',
        coachingStyle: 'Ask before assuming.',
        antiSycophancyPolicy: 'Do not flatter.',
      );

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: soul,
      );

      expect(prompt, contains('## Your Personality'));
      expect(prompt, contains('Warm but direct.'));
      expect(prompt, contains('Never sarcastic.'));
      expect(prompt, contains('Ask before assuming.'));
      expect(prompt, contains('Do not flatter.'));
      expect(prompt, contains('## Your Operational Directives'));
      expect(prompt, contains('Escalate blockers quickly.'));
      // Soul path never emits the legacy combined heading.
      expect(prompt, isNot(contains('## Your Personality & Directives')));
    });

    test('falls back to legacy directives when generalDirective empty under '
        'a new reportDirective and no soul', () {
      final version = makeTestTemplateVersion(
        directives: 'Legacy voice.',
        reportDirective: 'Custom report.',
      );

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, contains('Custom report.'));
      expect(prompt, contains('## Your Personality & Directives'));
      expect(prompt, contains('Legacy voice.'));
    });

    test('Flash profiles keep custom reports within compact authority', () {
      for (final model in ['deepseek-v4.1-flash', 'glm-5.3-flash']) {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(
            reportDirective:
                'Write a brief delivery memo in the task language.',
          ),
          soulVersion: null,
          modelId: model,
        );
        expect(
          prompt,
          contains(TaskAgentPromptBuilder.taskAgentCompactScaffold),
        );
        expect(
          prompt,
          isNot(contains(TaskAgentPromptBuilder.taskAgentScaffoldCore)),
        );
        expect(
          prompt,
          contains('Write a brief delivery memo in the task language.'),
        );
        expect(prompt, contains('User actions are sovereign'));
        expect(prompt, contains('Omit absent\nmetadata completely'));
      }
    });

    test(
      'custom directives finish with conditional-section interpretation',
      () {
        const directive =
            'Use the requested evidence heading when a URL exists.';
        for (final model in <String?>[null, 'glm-5.3-flash']) {
          final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
            version: makeTestTemplateVersion(reportDirective: directive),
            soulVersion: null,
            modelId: model,
          );
          expect(prompt, contains(directive));
          expect(
            prompt,
            endsWith('Never invent headings for a directive requesting none.'),
          );
          expect(
            prompt.lastIndexOf('First select the required headings'),
            greaterThan(prompt.indexOf(directive)),
          );
          expect(
            prompt.indexOf(TaskAgentPromptBuilder.reportDirectivePrecedence),
            greaterThan(prompt.indexOf('## Evidence-First Synthesis Protocol')),
          );
          expect(prompt.split(directive), hasLength(2));
        }
      },
    );

    test('conditional additions survive an exact base heading list', () {
      const directive =
          'Use exactly ## Summary and ## Next. '
          'Add ## Sources only when a real external URL exists.';
      for (final model in <String?>[
        null,
        'deepseek-v4.1-flash',
        'glm-5.3-flash',
      ]) {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(reportDirective: directive),
          soulVersion: null,
          modelId: model,
        );
        final afterDirective = prompt.substring(
          prompt.indexOf(directive) + directive.length,
        );
        expect(
          afterDirective,
          contains('does not cancel a later conditional addition'),
        );
        expect(
          afterDirective,
          contains('three sections when a URL is present'),
        );
        expect(
          afterDirective,
          contains('Build this heading outline before writing the prose'),
        );
        expect(
          afterDirective,
          contains('check the sections against that outline'),
        );
        expect(
          afterDirective,
          contains('Never invent headings for a directive requesting none'),
        );
      }
    });

    test('appends evidence synthesis after the active template directives', () {
      final version = makeTestTemplateVersion(
        generalDirective: 'Keep the report conversational.',
        reportDirective: 'Choose the Markdown structure that fits the task.',
      );

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, contains('Choose the Markdown structure that fits'));
      expect(prompt, contains('## Evidence-First Synthesis Protocol'));
      expect(
        prompt.indexOf('## Evidence-First Synthesis Protocol'),
        greaterThan(prompt.indexOf('Keep the report conversational.')),
      );
    });

    test(
      'replaces only the built-in report directive with compact synthesis',
      () {
        final version = makeTestTemplateVersion(
          generalDirective: 'Remain factual.',
          reportDirective: taskAgentReportDirective,
        );

        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: version,
          soulVersion: null,
        );

        expect(prompt, contains('Write the report as sections'));
        expect(prompt, contains('Open with an untitled `text` section'));
        expect(prompt, isNot(contains('Include 1-2 relevant emojis')));
        expect(prompt, isNot(contains('### Required Sections')));
      },
    );

    test('also appends evidence synthesis to legacy templates', () {
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(directives: 'Legacy directive.'),
        soulVersion: null,
      );

      expect(prompt, contains('Legacy directive.'));
      expect(
        prompt,
        endsWith('not Markdown structure or voice.\n'),
      );
    });

    test('uses compact evidence scaffold for efficient model families', () {
      final version = makeTestTemplateVersion(
        reportDirective: taskAgentReportDirective,
      );

      final mistralPrompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
        modelId: 'mistral-small-4-119b-instruct',
      );
      final qwenPrompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
        modelId: 'qwen3.5-122b-a10b',
      );

      expect(
        mistralPrompt,
        contains(TaskAgentPromptBuilder.taskAgentCompactScaffold),
      );
      expect(
        qwenPrompt,
        contains(TaskAgentPromptBuilder.taskAgentCompactScaffold),
      );
      expect(mistralPrompt, isNot(contains('A wake ends in exactly')));
      expect(mistralPrompt, contains('Examples of the boundary:'));
      expect(mistralPrompt, contains('date appears only in prose'));
      expect(mistralPrompt, contains('promote it to the task due date'));
      expect(
        mistralPrompt,
        contains('A committed multi-step plan is mutation intent'),
      );
      expect(
        mistralPrompt,
        contains('Only an explicit request to transition status'),
      );
      expect(mistralPrompt, contains('Open with one untitled'));
      expect(qwenPrompt, isNot(contains('Maybe revisit catering later')));
      expect(qwenPrompt, contains('Write the report as sections'));
      expect(qwenPrompt, contains('## Scope Erasure'));
      expect(qwenPrompt, contains('## Direct Report Grounding'));
      expect(qwenPrompt, contains('invent a root cause'));
      expect(qwenPrompt, contains('"underway"'));
      expect(qwenPrompt, contains('investigation is needed'));
      expect(qwenPrompt, contains('generic downstream fixes'));
      expect(qwenPrompt, contains('promote it to the task due date'));
      expect(qwenPrompt, contains('Omit absent'));
    });

    test('the scaffold teaches the category knowledge section', () {
      const guidance =
          TaskAgentPromptBuilder.taskAgentScaffoldCategoryKnowledge;
      expect(guidance, contains('## Category Knowledge'));
      // The user's brief outranks inference about the domain, is applied
      // silently, and is never something the agent proposes to change.
      expect(guidance, contains('outranks anything you would infer'));
      expect(guidance, contains('never restate it in the report'));
      expect(guidance, contains('never propose changes'));
      // And it is spliced into the composed system prompt — by BOTH
      // scaffolds: the compact one drops project/linked-task teaching, but
      // the user message carries `## Category Knowledge` for every model.
      final full = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(),
        soulVersion: null,
        modelId: 'models/gemini-flash',
      );
      final compact = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(),
        soulVersion: null,
        modelId: 'qwen3.5-122b-a10b',
      );
      expect(full, contains(guidance));
      expect(
        compact,
        contains(TaskAgentPromptBuilder.taskAgentCompactScaffold),
      );
      expect(compact, contains(guidance));
    });

    test('both scaffolds carry the document rules — the document tools are '
        'offered to every model', () {
      const rules = TaskAgentPromptBuilder.taskAgentScaffoldDocuments;
      expect(rules, startsWith('## Documents'));
      expect(rules, contains('ONLY when the user asks for it'));
      expect(rules, contains('asks for a NEW\ndocument'));
      expect(rules, contains('a request one of them answered\nis closed'));
      // Every new document goes to the user's review card, with the skill
      // that fits; the agent never creates one (ADR 0189).
      expect(rules, contains('You never create a document yourself.'));
      expect(rules, contains('call\n`propose_document`'));
      expect(
        rules,
        contains('the general writing skill for a document no other'),
      );
      expect(rules, contains('nothing is written until then'));
      // A request for several documents is one proposal each.
      expect(
        rules,
        contains(
          'asks for several documents at once — three coding prompts, say — '
          'call\n`propose_document` once for each, in the same wake',
        ),
      );
      expect(rules, contains('never\npropose only the first'));
      expect(rules, isNot(contains('write_document_with_skill')));

      for (final modelId in ['models/gemini-flash', 'qwen3.5-122b-a10b']) {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(),
          soulVersion: null,
          modelId: modelId,
        );
        expect(prompt, contains(rules), reason: modelId);
        // Once, not twice: the full scaffold carries it inside its project
        // teaching, the compact one on its own.
        expect(
          RegExp(r'^## Documents$', multiLine: true).allMatches(prompt),
          hasLength(1),
          reason: modelId,
        );
      }
    });

    test('both scaffolds tell the agent what the `## Project` section asks '
        'for — every model receives it', () {
      const rule = TaskAgentPromptBuilder.projectCueRule;
      // Proactive: the task need not name a project for one to be proposed.
      expect(rule, contains('## Project'));
      expect(rule, contains('a task rarely names its project'));
      // The candidates are in the payload, so no read stands in the way.
      expect(rule, contains('the section lists the projects of its category'));
      expect(rule, contains('set_task_project'));
      expect(rule, contains('Propose nothing when no project clearly fits'));

      for (final modelId in ['models/gemini-flash', 'qwen3.5-122b-a10b']) {
        expect(
          TaskAgentPromptBuilder.buildSystemPrompt(
            version: makeTestTemplateVersion(),
            soulVersion: null,
            modelId: modelId,
          ),
          contains(rule),
          reason: modelId,
        );
      }
    });

    test('both scaffolds tell the agent to propose IN PROGRESS for an OPEN '
        'task with tracked time — the compact one as its only exception', () {
      const rule = TaskAgentPromptBuilder.inProgressCueRule;
      expect(rule, contains('`## Status` section'));
      expect(rule, contains('`set_task_status` with IN PROGRESS'));
      expect(rule, contains('if it says time has been tracked'));
      // The creation wake: the time entry is still only a proposal.
      expect(rule, contains('none has and you propose `create_time_entry`'));
      expect(rule, contains('blocked, waiting or on hold'));
      // The section's gate (never left OPEN) is the only way in.
      expect(rule, contains('Without that section, tracked time is no reason'));

      expect(
        TaskAgentPromptBuilder.taskAgentCompactScaffold,
        contains('The one\n  exception to the explicit request: $rule'),
      );
      for (final modelId in ['models/gemini-flash', 'qwen3.5-122b-a10b']) {
        expect(
          TaskAgentPromptBuilder.buildSystemPrompt(
            version: makeTestTemplateVersion(),
            soulVersion: null,
            modelId: modelId,
          ),
          contains(rule),
          reason: modelId,
        );
      }
    });

    test('both scaffolds tell the agent to propose a project the user names '
        'but the category lacks — and only such a project', () {
      const rule = TaskAgentPromptBuilder.createProjectCueRule;
      expect(rule, contains('explicitly names a project'));
      expect(rule, contains('`create_task_project`'));
      expect(rule, contains('exactly as the user gave it'));
      expect(rule, contains('`set_task_project` instead'));
      expect(rule, contains('Never create a project the user did not name'));

      expect(
        TaskAgentPromptBuilder.taskAgentCompactScaffold,
        contains(rule),
      );
      expect(
        TaskAgentPromptBuilder.taskAgentScaffoldProjectContext,
        contains(rule),
      );
    });

    test("both scaffolds read the task's chat as the user's words, and leave "
        'what it proposed to the chat (ADR 0237)', () {
      const rule = TaskAgentPromptBuilder.taskChatRule;
      expect(rule, contains('`chat_user` entries are the user speaking'));
      expect(rule, contains('`chat_agent` entries are your replies'));
      expect(rule, contains('never propose again a change'));
      expect(rule, contains('nor call `flag_unmet_request`'));

      expect(TaskAgentPromptBuilder.taskAgentCompactScaffold, contains(rule));
      expect(TaskAgentPromptBuilder.taskAgentScaffoldTrailing, contains(rule));
    });

    test('both scaffolds teach the typed-relationship tools', () {
      // The full scaffold: relation-aware Linked Tasks reading plus the
      // link_task / create_follow_up_task+relation guidance.
      const full =
          TaskAgentPromptBuilder.taskAgentScaffoldProjectContext +
          TaskAgentPromptBuilder.taskAgentScaffoldTrailing;
      expect(full, contains('`relations` array'));
      expect(full, contains('with THIS task as the subject'));
      expect(full, isNot(contains('typically subtasks')));
      expect(full, isNot(contains('typically epics')));
      expect(full, contains('link_task'));
      expect(full, contains('`is_blocked_by`'));
      expect(full, contains('never assert both directions'));
      expect(full, contains('`create_follow_up_task` with a\n    `relation`'));
      // A task outside the context is found by searching, only when a note
      // refers to it, and read in detail before a doubtful proposal.
      expect(full, contains('`find_related_tasks`'));
      expect(full, contains('`get_task_tldr`'));
      // Linked tasks carry one-liners only; the drill-down is on demand.
      expect(full, contains('`get_task_report` for the whole report'));
      expect(full, isNot(contains('latestTaskAgentReportTldr')));
      expect(full, contains('an\n`omitted` entry counts the rest'));
      expect(full, contains('Never search when no note refers to other work'));

      // The compact scaffold carries the same capability in short form.
      const compact = TaskAgentPromptBuilder.taskAgentCompactScaffold;
      expect(compact, contains('link_task'));
      expect(compact, contains('`relation`'));
      expect(compact, contains('never invent ids'));
      expect(compact, contains('`find_related_tasks`'));
    });

    test('the compact scaffold reads "close this" as a DONE proposal, not an '
        'unmet request', () {
      const compact = TaskAgentPromptBuilder.taskAgentCompactScaffold;
      expect(compact, contains('"close\n  this for now"'));
      expect(compact, contains('propose\n  DONE with `set_task_status`'));
      expect(compact, contains('never\n  one for `flag_unmet_request`'));
      expect(compact, contains('REJECTED remains a user-only status'));
    });

    test(
      'both scaffolds batch dictated work blocks into one id-free create '
      'call and keep entryId for edits',
      () {
        const trailing = TaskAgentPromptBuilder.taskAgentScaffoldTrailing;
        expect(trailing, contains('needs no id at all'));
        expect(trailing, contains('never ask the user for an entry id'));
        expect(
          trailing,
          contains(
            'propose ALL of them in this wake in ONE `create_time_entry`',
          ),
        );
        expect(trailing, contains('Only\n  `update_time_entry` takes an'));
        // The time-entry batch is among the deferred tools that may repeat.
        expect(trailing, contains('the checklist, label and time-entry batch'));

        const compact = TaskAgentPromptBuilder.taskAgentCompactScaffold;
        expect(compact, contains('New time entries need no id'));
        expect(compact, contains('one `entries`\n  element per dictated'));
        expect(compact, isNot(contains('metadata and time tools are single')));
      },
    );

    test('both scaffolds tell the agent that a completed wake is not a met '
        'request, and to flag one it could not meet', () {
      const core = TaskAgentPromptBuilder.taskAgentScaffoldCore;
      expect(core, contains('call `flag_unmet_request`'));
      expect(core, contains('Your\n   wake completing does not mean'));
      expect(core, contains('5. FINAL STEP'));

      const compact = TaskAgentPromptBuilder.taskAgentCompactScaffold;
      expect(compact, contains('call `flag_unmet_request`'));
      expect(compact, contains('A wake that completes is not a request'));
    });

    test('keeps one open text proposal per time entry', () {
      // The running timer's text is revised through update_time_entry like
      // any other entry's; the retired timer tool is never named.
      const trailing = TaskAgentPromptBuilder.taskAgentScaffoldTrailing;
      expect(
        trailing,
        contains(
          'Keep one open\n   `update_time_entry` text proposal per entry',
        ),
      );
      expect(trailing, isNot(contains('update_running_timer')));
    });

    test('compact scaffold preserves soul and custom directives', () {
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          generalDirective: 'Escalate contractual blockers immediately.',
          reportDirective: 'Use any Markdown structure that fits the task.',
        ),
        soulVersion: makeTestSoulDocumentVersion(
          voiceDirective: 'Calm, direct, and specific.',
          toneBounds: 'Never invent progress.',
        ),
        modelId: 'qwen3.5-122b-a10b',
      );

      expect(prompt, contains('## Your Personality'));
      expect(prompt, contains('Calm, direct, and specific.'));
      expect(prompt, contains('Never invent progress.'));
      expect(prompt, contains('## Your Operational Directives'));
      expect(prompt, contains('Escalate contractual blockers immediately.'));
      expect(
        prompt,
        contains('Use any Markdown structure that fits the task.'),
      );
      expect(prompt, contains('## Evidence-First Synthesis Protocol'));
    });
  });

  group('the constitution is code-owned', () {
    // The rules an agent must never lose — user sovereignty, tool discipline,
    // input handling — belong to the scaffold, not to the evolvable
    // `generalDirective`. See docs/adr/0052-agent-directive-constitution.md.
    // Each assertion names a rule that used to live only in the seeded
    // directive, which one evolution session could paraphrase away.
    const codeOwnedRules = <String>[
      'Checklist sovereignty', // user-checked items keep their state
      'a value the user set is sovereign', // priority and due date
      'the user wins — make no call at all', // no-op rule
      'Never change an existing title', // title
      'REJECTED is user-only', // status
      'their words are the decision, so propose it', // "it's done" → DONE
      '## Input Handling', // rough transcripts, ask rather than assume
      '**Past decisions**', // proposal-ledger discipline
    ];

    test('identifies only an empty and the seeded general directive as built '
        'in', () {
      for (final scenario in [
        (directive: '', expected: true),
        (directive: taskAgentGeneralDirective, expected: true),
        (directive: '  $taskAgentGeneralDirective  ', expected: true),
        (directive: 'Escalate contractual blockers.', expected: false),
      ]) {
        final version = makeTestTemplateVersion(
          generalDirective: scenario.directive,
        );
        expect(
          TaskAgentPromptBuilder.usesBuiltInGeneralDirective(version),
          scenario.expected,
          reason: scenario.directive,
        );
        expect(
          TaskAgentPromptBuilder.effectiveGeneralDirective(version),
          scenario.expected ? '' : scenario.directive.trim(),
          reason: scenario.directive,
        );
      }
    });

    test('a stock template gets the rules from the scaffold, not a second '
        'editable copy', () {
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          generalDirective: taskAgentGeneralDirective,
          reportDirective: taskAgentReportDirective,
        ),
        soulVersion: null,
      );

      for (final rule in codeOwnedRules) {
        expect(prompt, contains(rule), reason: rule);
      }
      // The seeded wording is not rendered on top of it: two wordings of one
      // rule cost payload and can disagree once one of them is evolved.
      expect(
        prompt,
        isNot(contains('User input is direct evidence of user intent.')),
        reason: 'the seeded restatement must not be rendered as well',
      );
      expect(prompt, isNot(contains('## Your Personality & Directives')));
    });

    test('an evolved directive that drops the rules cannot remove them', () {
      // The failure this design prevents: `propose_directives` takes a whole
      // rewrite, so a session that paraphrases and omits a bullet used to
      // delete a sovereignty guarantee outright.
      const evolved = '''
## Voice

Lead with the decision. Keep it to three sentences.''';

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(generalDirective: evolved),
        soulVersion: null,
      );

      for (final rule in codeOwnedRules) {
        expect(prompt, contains(rule), reason: rule);
      }
      // The evolved text is still honoured — it adds, it does not replace.
      expect(prompt, contains('Lead with the decision.'));
      expect(
        prompt.indexOf('Lead with the decision.'),
        greaterThan(prompt.indexOf('## Input Handling')),
        reason: 'template guidance is appended after the constitution',
      );
    });

    test('the measured compact prompt is unchanged for a stock template', () {
      // The compact scaffold already suppressed the seeded directive and
      // carries its own constitution; the numbers behind it were measured on
      // that exact text. A stock template must therefore produce the scaffold
      // plus the evidence protocol and nothing else.
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          generalDirective: taskAgentGeneralDirective,
          reportDirective: taskAgentReportDirective,
        ),
        soulVersion: null,
        modelId: 'qwen3.5-122b-a10b',
      );

      expect(
        prompt,
        startsWith(TaskAgentPromptBuilder.taskAgentCompactScaffold),
      );
      expect(prompt, isNot(contains('## Your Personality & Directives')));
      expect(prompt, isNot(contains('## Your Operational Directives')));
      expect(prompt, contains('User actions are sovereign.'));
    });

    test('an install seeded on an older release is still recognised', () {
      // The whole reason provenance decides before text: both seeded constants
      // have been edited, so a template seeded before the last edit stores text
      // that matches neither constant. Judged on text alone it reads as
      // customised — which renders a stale constitution *and* disables the
      // model-tuned report contract, the one that tells a wake not to
      // republish an unchanged report.
      const oldSeededGeneral =
          '## User Sovereignty\n\nAn older release wrote '
          'this text, which no constant matches today.';
      const oldSeededReport =
          '## MANDATORY FINAL TOOL CALL\n\nAn older '
          'release wrote this too.';
      final version = makeTestTemplateVersion(
        generalDirective: oldSeededGeneral,
        reportDirective: oldSeededReport,
        authoredBy: 'system',
      );

      expect(TaskAgentPromptBuilder.usesBuiltInGeneralDirective(version), true);
      expect(TaskAgentPromptBuilder.usesBuiltInReportContract(version), true);

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, isNot(contains('An older release wrote this text')));
      expect(prompt, isNot(contains('MANDATORY FINAL TOOL CALL')));
      expect(prompt, contains('do not republish unchanged content'));
      expect(prompt, contains('## Input Handling'));
    });

    test('a config-change stamp never counts as system authorship', () {
      // `system:config_change` is stamped on versions that COPY directives
      // forward, so on an install that evolved a template and then changed its
      // model it sits on evolved text. Treating it as seeding would delete a
      // user-approved directive from the prompt.
      final version = makeTestTemplateVersion(
        generalDirective: 'Escalate contractual blockers within one wake.',
        reportDirective: 'Lead with the delivery decision.',
        authoredBy: 'system:config_change',
      );

      expect(
        TaskAgentPromptBuilder.usesBuiltInGeneralDirective(version),
        false,
      );
      expect(TaskAgentPromptBuilder.usesBuiltInReportContract(version), false);

      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(
        prompt,
        contains('Escalate contractual blockers within one wake.'),
      );
      expect(prompt, contains('Lead with the delivery decision.'));
    });

    test('an evolved directive is never mistaken for a seeded one', () {
      final version = makeTestTemplateVersion(
        generalDirective: 'Escalate contractual blockers within one wake.',
        authoredBy: 'evolution_agent',
      );

      expect(
        TaskAgentPromptBuilder.usesBuiltInGeneralDirective(version),
        false,
      );
      expect(
        TaskAgentPromptBuilder.effectiveGeneralDirective(version),
        'Escalate contractual blockers within one wake.',
      );
    });

    test('a template directive is labelled as additive, not final', () {
      // Concatenation alone says nothing about precedence, and the template
      // text lands last — the position a model reads as the final word. Both
      // scaffolds must say which side wins.
      for (final modelId in <String?>[null, 'qwen3.5-122b-a10b']) {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(
            generalDirective: 'Escalate contractual blockers within one wake.',
          ),
          soulVersion: null,
          modelId: modelId,
        );

        expect(
          prompt,
          contains(TaskAgentPromptBuilder.templateDirectivePrecedence),
          reason: 'modelId: $modelId',
        );
        expect(
          prompt.indexOf(
            TaskAgentPromptBuilder.templateDirectivePrecedence,
          ),
          lessThan(prompt.indexOf('Escalate contractual blockers')),
          reason: 'the statement must precede the directive it governs',
        );
      }
    });

    test('a custom report directive is scoped to shape, not to timing', () {
      // The evolved directives in the wild descend from the seeded text that
      // demanded `update_report` every wake. Without this, such a directive
      // reads as licence to republish an unchanged report.
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          reportDirective: 'Lead the report with a risk callout.',
        ),
        soulVersion: null,
      );

      expect(
        prompt,
        contains(TaskAgentPromptBuilder.reportDirectivePrecedence),
      );
      expect(prompt, contains(TaskAgentReportPolicy.decisionSectionRule));
      expect(prompt, contains(TaskAgentReportPolicy.publicationRule));
      expect(prompt, contains('First select the required headings'));
      expect(prompt, contains('must appear under its requested heading'));
      expect(
        prompt.indexOf(TaskAgentPromptBuilder.reportDirectivePrecedence),
        lessThan(prompt.indexOf('Lead the report with a risk callout.')),
      );
    });

    test('a stock prompt gains neither statement', () {
      // Both are emitted only where a template actually contributes text, so
      // the shipped prompt — and every measured eval prompt built from it — is
      // byte-identical to what it was.
      for (final modelId in <String?>[null, 'qwen3.5-122b-a10b']) {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(
            generalDirective: taskAgentGeneralDirective,
            reportDirective: taskAgentReportDirective,
          ),
          soulVersion: null,
          modelId: modelId,
        );

        expect(
          prompt,
          isNot(
            contains(TaskAgentPromptBuilder.templateDirectivePrecedence),
          ),
          reason: 'modelId: $modelId',
        );
        expect(
          prompt,
          isNot(contains(TaskAgentPromptBuilder.reportDirectivePrecedence)),
          reason: 'the substituted contract does not override itself',
        );
      }
    });

    test('a stock template never surfaces its legacy persona blob', () {
      // Seeded templates carry both a `directives` blurb and the seeded
      // general directive. Suppressing the latter must not promote the former:
      // the legacy fallback is for versions that predate the split fields.
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          directives: 'You are Laura, a diligent task management agent.',
          generalDirective: taskAgentGeneralDirective,
        ),
        soulVersion: null,
      );

      expect(prompt, isNot(contains('You are Laura')));
      expect(prompt, contains('## Input Handling'));
    });
  });

  group('the seeded report directive is never rendered', () {
    // The constant reads like the live rule and contradicts it. On 2026-08-08
    // it was mistaken for production behaviour and a correct evaluation result
    // was retracted because of it. These assertions make the distinction
    // mechanical instead of something a reader has to know.
    for (final seeded in <({String label, String directive})>[
      (label: 'empty directive', directive: ''),
      (label: 'stock seeded directive', directive: taskAgentReportDirective),
    ]) {
      test('is substituted for a ${seeded.label}', () {
        final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
          version: makeTestTemplateVersion(
            id: 'v-sentinel',
            agentId: 'a-sentinel',
            generalDirective: taskAgentGeneralDirective,
            reportDirective: seeded.directive,
          ),
          soulVersion: null,
          modelId: 'glm-5.2',
        );

        expect(
          prompt,
          isNot(contains('MANDATORY FINAL TOOL CALL')),
          reason: 'the seeded text must never reach a stock agent',
        );
        expect(
          prompt,
          contains('do not republish unchanged content'),
          reason: 'the substituted contract is what the model actually gets',
        );
      });
    }

    test('a genuinely custom directive is sent verbatim', () {
      const custom = '## Custom contract\n\nAlways include a haiku.';
      final prompt = TaskAgentPromptBuilder.buildSystemPrompt(
        version: makeTestTemplateVersion(
          id: 'v-custom',
          agentId: 'a-custom',
          generalDirective: taskAgentGeneralDirective,
          reportDirective: custom,
        ),
        soulVersion: null,
        modelId: 'glm-5.2',
      );

      expect(prompt, contains(custom));
      expect(
        prompt,
        isNot(contains(TaskAgentEvidenceSynthesis.reportDirective.trim())),
        reason: 'substitution must not override an evolved directive',
      );
    });
  });
}
