import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_announced_actions.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';

void main() {
  test('prose is written in the FACTS language, never a guessed one', () {
    // Before a goal could carry a language, the prompt said "the user's
    // language" without naming one, and briefings defaulted to English for
    // users who journal in another language.
    expect(goalAgentSystemPrompt, contains('FACTS language in prose'));
    expect(goalAgentSystemPrompt, isNot(contains("the user's language")));
  });

  test('no prompt or tool text primes the model to talk about a quota', () {
    // "Quota" in the required rolling-window slot and a "not how long they
    // spoke" contrast in tldr came back in German briefings of check-in
    // goals as "Nicht die Quote, sondern …", on goals that have no quota.
    final modelText = [
      goalAgentSystemPrompt,
      for (final tool in goalAgentTools) ...[tool.description, tool.parameters],
    ].join('\n').toLowerCase();
    expect(modelText, isNot(contains('quota')));
    expect(modelText, isNot(contains('rather than how long')));
  });

  test('the prompt stays under the eval-enforced hard cap', () {
    // The payload lesson: long prompts get skimmed. The eval suite pins
    // the same bound; this pins it for the production import path. The
    // ceiling is a discipline rather than a model limit — moved to 3.6k with
    // the standing-report rule, which has to hold in every language and so
    // cannot live in the per-wake FACTS block, to 3.9k with the user-voice
    // rule, for the same reason, to 4.0k with the memory step: told only
    // what observations were NOT for, goal agents recorded next to none, and
    // to 4.1k with the one-response line: a model that makes one call per
    // turn made the first of several and the wake ended, and to 4.3k with
    // the lines against claiming an action without its call and against an
    // empty reply standing in for silence, and the ad rule's "no fresh active
    // ad" spelled out.
    expect(goalAgentSystemPrompt.length, lessThan(4300));
    expect(goalAgentSystemPrompt, contains('or quote attainment'));
    expect(
      goalAgentSystemPrompt,
      contains(
        'Memory: when a message or sinceLastReport userVoice shows something '
        'new',
      ),
    );
    // A check-in carried into later wakes must not be noted again.
    expect(goalAgentSystemPrompt, contains('not in observations'));
    expect(goalAgentSystemPrompt, isNot(contains('only for novel facts')));
    expect(
      goalAgentSystemPrompt,
      contains("The\nreport's reflection engages with them"),
    );
    expect(
      goalAgentSystemPrompt,
      contains('when materialChangeSinceLastReport=true'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('explicitly asks for another ad'),
    );
    expect(goalAgentSystemPrompt, contains('not a general assistant'));
    expect(
      goalAgentSystemPrompt,
      contains(
        'For an unrelated request (coding, trivia, etc.), do not answer',
      ),
    );
    expect(
      goalAgentSystemPrompt,
      contains('`latest.todayStatus=completeOnTarget`'),
    );
    expect(goalAgentSystemPrompt, contains('latestChange'));
    expect(goalAgentSystemPrompt, contains('referenceIsCurrentDay'));
    expect(
      goalAgentSystemPrompt,
      contains('ask the clarifier in ONE reply'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('Never copy FACTS values into banner copy'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('materialChangeSinceLastReport=false'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('write exact FACTS values in their sections'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('Retirement and update_goal_report do NOT satisfy'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('Before stopping, complete every REQUIRED call'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('Make all calls side by side in ONE response'),
    );
    expect(
      goalAgentSystemPrompt,
      contains('unless its call is in that response'),
    );
    expect(goalAgentSystemPrompt, contains('not even an empty reply'));
    expect(
      goalAgentSystemPrompt,
      contains('a fresh active ad that still fits needs no second one'),
    );
  });

  test('the tool surface includes the shared reply carrier and twelve '
      'goal tools', () {
    expect(
      [for (final tool in goalAgentTools) tool.name],
      [
        GoalAgentToolNames.replyToUser,
        GoalAgentToolNames.updateGoalReport,
        GoalAgentToolNames.createGoalAd,
        GoalAgentToolNames.rerunGoalAd,
        GoalAgentToolNames.retireGoalAd,
        GoalAgentToolNames.snoozeGoalAd,
        GoalAgentToolNames.proposeGoalRevision,
        GoalAgentToolNames.recordGoalObservation,
        GoalAgentToolNames.searchGoalMemory,
        GoalAgentToolNames.askGoalQuestion,
        GoalAgentToolNames.proposeGoalNextStep,
        GoalAgentToolNames.proposeGoalHabitDone,
        GoalAgentToolNames.proposeGoalHabit,
        GoalAgentToolNames.rememberGoalFact,
      ],
    );
    for (final tool in goalAgentTools) {
      expect(
        tool.name,
        tool.name == GoalAgentToolNames.replyToUser
            ? AgentConversationToolNames.replyToUser
            : matches(RegExp(r'^[a-z]+_goal_[a-z0-9_]+$')),
      );
    }
    expect(
      GoalAgentToolNames.proposeGoalRevision,
      'propose_goal_revision_v2',
    );
    expect(
      GoalAgentToolNames.isGoalRevisionProposal(
        GoalAgentToolNames.legacyProposeGoalRevision,
      ),
      isTrue,
    );
    final reportTool = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.updateGoalReport,
    );
    final properties =
        reportTool.parameters['properties'] as Map<String, dynamic>;
    final required = reportTool.parameters['required'] as List<dynamic>;
    final report = properties['report'] as Map<String, dynamic>;
    final reportProperties = report['properties'] as Map<String, dynamic>;
    expect(reportTool.parameters['additionalProperties'], isFalse);
    expect(report['additionalProperties'], isFalse);
    expect(
      required,
      containsAll(['status', 'oneLiner', 'report']),
    );
    expect(
      report['required'],
      GoalReportSectionKeys.values,
    );
    expect(
      reportProperties.keys,
      containsAll(GoalReportSectionKeys.values),
    );
    expect(
      (reportProperties[GoalReportSectionKeys.currentPeriod]
          as Map<String, dynamic>)['description'],
      allOf(contains('todayGuidance'), contains('each exact latest')),
    );
    expect(
      (reportProperties[GoalReportSectionKeys.latestChange]
          as Map<String, dynamic>)['description'],
      contains('exact latest'),
    );
    expect(
      (reportProperties[GoalReportSectionKeys.coverage]
          as Map<String, dynamic>)['description'],
      contains("each health series' sample count"),
    );
    expect(
      (reportProperties[GoalReportSectionKeys.nextActions]
          as Map<String, dynamic>)['type'],
      'object',
    );
    expect(
      (reportProperties[GoalReportSectionKeys.nextActions]
          as Map<String, dynamic>)['required'],
      GoalReportActionKeys.values,
    );
    final actionProperties =
        (reportProperties[GoalReportSectionKeys.nextActions]
                as Map<String, dynamic>)['properties']
            as Map<String, dynamic>;
    expect(
      ((actionProperties[GoalReportActionKeys.now]
              as Map<String, dynamic>)['items']
          as Map<String, dynamic>)['required'],
      ['criterionId', 'action'],
    );
  });

  test('the next-step tool asks for one titled action with an optional '
      'day, and carries its own rules: the prompt has no room (ADR 0194)', () {
    final tool = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.proposeGoalNextStep,
    );
    expect(tool.name, 'propose_goal_next_step');
    expect(
      tool.description,
      allOf(
        contains('ONE next step'),
        contains('While FACTS work.nextStep is not null, call this only when'),
        contains('never that it is added or on their list'),
        contains('one small, concrete action'),
        contains('only once the user accepts it'),
      ),
    );
    expect(tool.parameters['required'], ['title']);
    expect(tool.parameters['additionalProperties'], isFalse);
    final properties = tool.parameters['properties'] as Map<String, dynamic>;
    expect(properties.keys, ['title', 'due']);
    expect(
      (properties['title'] as Map<String, dynamic>)['maxLength'],
      goalNextStepTitleLimit,
    );
  });

  test('the question tool carries the rules the prompt has no room for, and '
      'its banner can never roast (ADR 0146)', () {
    final tool = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.askGoalQuestion,
    );
    expect(
      tool.description,
      allOf(
        contains('ONE short question'),
        contains('sinceLastReport'),
        contains('never about numbers'),
        contains('only while the user shows private entries'),
      ),
    );
    final banner =
        (tool.parameters['properties'] as Map<String, dynamic>)['banner']
            as Map<String, dynamic>;
    final tone =
        (banner['properties'] as Map<String, dynamic>)['tone']
            as Map<String, dynamic>;
    expect(tone['enum'], isNot(contains('roast')));
    expect(banner['required'], ['headline', 'tone', 'animation']);
    expect(tone['enum'], containsAll(['encourage', 'nudge', 'celebrate']));
    expect(tool.parameters['required'], ['question']);
  });

  test('the enum vocabularies are derived from the real enums — the '
      'contract cannot drift from the model layer', () {
    expect(
      goalTrackStatusNames,
      [for (final v in GoalTrackStatus.values) v.name],
    );
    expect(
      goalBannerAnimationNames,
      [for (final v in NudgeBannerAnimation.values) v.name],
    );
    expect(
      goalBannerAccentNames,
      [for (final v in NudgeBannerAccent.values) v.name],
    );
    expect(
      goalNudgeToneNames,
      [for (final v in NudgeTone.values) v.name],
    );
  });

  group('GoalStructuredReport', () {
    Map<String, Object?> validReport() => {
      'tldr': 'On target today, still above the weekly average.',
      'currentPeriod': 'Logging is complete today.',
      'rollingWindow': 'The rolling average remains above target.',
      'latestChange': '',
      'coverage': '',
      'nextActions': {
        'now': [
          {'criterionId': 'health-weight', 'action': 'Log weight.'},
        ],
        'later': ['Keep the weekly habit moving.'],
      },
    };

    test(
      'parses complete reports and gates current actions when composing',
      () {
        final report = GoalStructuredReport.tryParse(validReport());

        expect(report, isNotNull);
        expect(
          report!.tldr,
          'On target today, still above the weekly average.',
        );
        // The composed body deliberately omits the TLDR: it is rendered above
        // this, and repeating it would open "Show more" with what the reader
        // just read.
        expect(
          report.visibleSummary(
            allowedCurrentActionCriterionIds: const {'health-weight'},
          ),
          isNot(contains(report.tldr)),
        );
        expect(
          report.visibleSummary(
            allowedCurrentActionCriterionIds: const {'health-weight'},
          ),
          'Logging is complete today.\n\n'
          'The rolling average remains above target.\n\n'
          'Log weight.\n\n'
          'Keep the weekly habit moving.',
        );
        expect(
          report.visibleSummary(
            allowedCurrentActionCriterionIds: const {},
          ),
          isNot(contains('Log weight.')),
        );
      },
    );

    test('sections are persisted as data for the card to render', () {
      final report = GoalStructuredReport.tryParse(validReport())!;
      final sections = report.toProvenance(
        allowedCurrentActionCriterionIds: const {'health-weight'},
      );

      // The sentences are model-authored in the user's language, so the
      // composer cannot wrap them in headings without injecting English.
      // Persisting them separately is what lets the card supply localized
      // headings at display time.
      expect(
        sections[GoalReportSectionKeys.currentPeriod],
        'Logging is complete today.',
      );
      expect(sections[GoalReportSectionKeys.nextActions], [
        'Log weight.',
        'Keep the weekly habit moving.',
      ]);
      // Empty slots are absent rather than present-and-blank: the card draws
      // a heading per entry, and a heading with nothing under it is worse
      // than no heading.
      expect(sections.containsKey(GoalReportSectionKeys.latestChange), isFalse);
      expect(sections.containsKey(GoalReportSectionKeys.coverage), isFalse);
    });

    test('a reflection leads the body and the persisted sections; an absent '
        'or blank one parses as empty and is dropped', () {
      final withReflection = GoalStructuredReport.tryParse({
        ...validReport(),
        GoalReportSectionKeys.reflection:
            '  You said the ice shelf feels exposed.  ',
      })!;
      expect(
        withReflection.reflection,
        'You said the ice shelf feels exposed.',
      );
      expect(
        withReflection.visibleSummary(allowedCurrentActionCriterionIds: {}),
        startsWith(
          'You said the ice shelf feels exposed.\n\n'
          'Logging is complete today.',
        ),
      );
      final sections = withReflection.toProvenance(
        allowedCurrentActionCriterionIds: const {},
      );
      expect(sections.keys.first, GoalReportSectionKeys.reflection);
      expect(
        sections[GoalReportSectionKeys.reflection],
        'You said the ice shelf feels exposed.',
      );

      // A report written before the slot existed still parses — it is the
      // strategy, which knows what is new, that demands a reflection.
      for (final report in [
        validReport(),
        {...validReport(), GoalReportSectionKeys.reflection: '   '},
      ]) {
        final parsed = GoalStructuredReport.tryParse(report)!;
        expect(parsed.reflection, isEmpty);
        expect(
          parsed
              .toProvenance(allowedCurrentActionCriterionIds: const {})
              .containsKey(GoalReportSectionKeys.reflection),
          isFalse,
        );
      }
      expect(
        GoalStructuredReport.lenient({
          GoalReportSectionKeys.reflection: 'Only this.',
        })!.reflection,
        'Only this.',
      );
    });

    test('the reflection slot is in the schema, asked of every report and '
        'described as engagement, not a count', () {
      final reportTool = goalAgentTools.singleWhere(
        (tool) => tool.name == GoalAgentToolNames.updateGoalReport,
      );
      final report =
          (reportTool.parameters['properties']
                  as Map<String, dynamic>)['report']
              as Map<String, dynamic>;
      expect(report['required'], contains(GoalReportSectionKeys.reflection));
      final slot =
          (report['properties']
                  as Map<String, dynamic>)[GoalReportSectionKeys.reflection]
              as Map<String, dynamic>;
      expect(
        slot['description'],
        allOf(
          contains('userVoice'),
          contains('sinceLastReport'),
          contains('Never only that a check-in happened'),
        ),
      );
      expect(
        report['description'],
        contains('Prose slots other than reflection are facts only'),
      );
    });

    test('the current-action gate applies to the persisted sections too', () {
      final report = GoalStructuredReport.tryParse(validReport())!;
      final sections = report.toProvenance(
        allowedCurrentActionCriterionIds: const {},
      );

      // An action the deterministic filter removed must not reappear just
      // because the card reads sections instead of the composed text.
      expect(sections[GoalReportSectionKeys.nextActions], [
        'Keep the weekly habit moving.',
      ]);
    });

    test('rejects empty required standing sections', () {
      for (final key in ['tldr', 'currentPeriod', 'rollingWindow']) {
        final value = validReport()..[key] = '  ';
        expect(
          GoalStructuredReport.tryParse(value),
          isNull,
          reason: key,
        );
      }
    });

    test('rejects missing, mistyped, and empty action fields', () {
      final malformed = [
        validReport()..remove('coverage'),
        validReport()..['latestChange'] = 7,
        validReport()..['nextActions'] = 'later',
        validReport()
          ..['nextActions'] = {
            'now': [
              {'criterionId': '', 'action': 'Log weight.'},
            ],
            'later': <Object?>[],
          },
        validReport()
          ..['nextActions'] = {
            'now': <Object?>[],
            'later': [''],
          },
      ];

      for (final value in malformed) {
        expect(GoalStructuredReport.tryParse(value), isNull, reason: '$value');
      }
    });

    group('lenient', () {
      test('reads the same fields as tryParse on a complete report', () {
        // The guard runs the same rules whichever view it gets, so a valid
        // report has to look identical through both.
        final strict = GoalStructuredReport.tryParse(validReport())!;
        final loose = GoalStructuredReport.lenient(validReport())!;
        expect(loose.tldr, strict.tldr);
        expect(loose.currentPeriod, strict.currentPeriod);
        expect(loose.rollingWindow, strict.rollingWindow);
        expect(loose.latestChange, strict.latestChange);
        expect(loose.coverage, strict.coverage);
        expect(
          loose.now.map((a) => '${a.criterionId}:${a.action}'),
          strict.now.map((a) => '${a.criterionId}:${a.action}'),
        );
        expect(loose.later, strict.later);
      });

      test('recovers the text present in a report tryParse refused', () {
        // The point of the whole method: `latestChange` is gone, so strict
        // parsing yields nothing at all, while the standing the aggregate
        // rule has to read is sitting right there.
        final value = validReport()..remove('latestChange');
        expect(GoalStructuredReport.tryParse(value), isNull);

        final loose = GoalStructuredReport.lenient(value)!;
        expect(loose.rollingWindow, isNotEmpty);
        expect(loose.rollingWindow, validReport()['rollingWindow']);
        expect(loose.latestChange, isEmpty);
      });

      test('degrades every malformed slot to empty rather than failing', () {
        final loose = GoalStructuredReport.lenient({
          'tldr': 7,
          'rollingWindow': '  Averaging 6000 steps.  ',
          'nextActions': {
            'now': [
              {'criterionId': 'steps'},
              'not an action map',
            ],
            'later': ['Keep walking.', 12],
          },
        })!;
        // Mistyped and absent slots read the same: empty, never a throw.
        expect(loose.tldr, isEmpty);
        expect(loose.currentPeriod, isEmpty);
        expect(loose.coverage, isEmpty);
        // Trimmed exactly as the strict reader trims.
        expect(loose.rollingWindow, 'Averaging 6000 steps.');
        // A map missing `action` survives with an empty one; a non-map is
        // dropped, since there is no field to recover from it.
        expect(loose.now, hasLength(1));
        expect(loose.now.single.criterionId, 'steps');
        expect(loose.now.single.action, isEmpty);
        // Non-strings in `later` are dropped for the same reason.
        expect(loose.later, ['Keep walking.']);
      });

      test('returns null only when there is no report map at all', () {
        for (final value in <Object?>[null, 'report', 7, <Object?>[]]) {
          expect(GoalStructuredReport.lenient(value), isNull, reason: '$value');
        }
        // `nextActions` of the wrong type costs the actions, not the report.
        final loose = GoalStructuredReport.lenient(
          validReport()..['nextActions'] = 'later',
        )!;
        expect(loose.now, isEmpty);
        expect(loose.later, isEmpty);
        expect(loose.rollingWindow, isNotEmpty);
      });
    });
  });

  test('a habit check-off names a habit and a day, and its rules keep it a '
      'proposal: open days only, no guessed day, an honest limit '
      '(ADR 0201)', () {
    final tool = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.proposeGoalHabitDone,
    );
    final properties = tool.parameters['properties'] as Map<String, dynamic>;

    expect(tool.name, 'propose_goal_habit_done');
    expect(tool.parameters['additionalProperties'], isFalse);
    expect(properties.keys, ['criterionId', 'day']);
    expect(tool.parameters['required'], ['criterionId', 'day']);
    expect(
      tool.description,
      allOf([
        contains('FACTS habitDays lists as "open"'),
        contains('aboutLocalDays'),
        contains('only once the user accepts it'),
        contains('never say it is recorded'),
        contains('do not guess a day: ask them'),
        contains('cannot be marked done from here; say so'),
      ]),
    );
    // A reply that says it proposed one is held to the call.
    expect(
      goalAnnounceableToolNames,
      contains(GoalAgentToolNames.proposeGoalHabitDone),
    );
  });

  test('a proposed habit has the fields the guided setup proposes them '
      'with, and its rules keep it a proposal', () {
    final tool = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.proposeGoalHabit,
    );
    expect(tool.parameters['properties'], goalHabitFields);
    expect(
      tool.description,
      allOf([
        contains('only once the user accepts it'),
        contains('never say it is set up or recorded'),
        contains('never say whether they have one'),
        contains('at most one'),
      ]),
    );
    expect(
      goalAnnounceableToolNames,
      contains(GoalAgentToolNames.proposeGoalHabit),
    );
    expect(
      GoalAgentToolNames.changesSpec(GoalAgentToolNames.proposeGoalHabit),
      isTrue,
    );
    expect(
      GoalAgentToolNames.changesSpec(GoalAgentToolNames.proposeGoalHabitDone),
      isFalse,
    );
  });

  test("the report names the blocks its read shows: at most two, a callout's "
      'line capped, never a number of its own (ADR 0201)', () {
    final reportTool = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.updateGoalReport,
    );
    final properties =
        reportTool.parameters['properties'] as Map<String, dynamic>;
    final blocks = properties['blocks'] as Map<String, dynamic>;
    final item = blocks['items'] as Map<String, dynamic>;
    final itemProperties = item['properties'] as Map<String, dynamic>;

    expect(blocks['type'], 'array');
    expect(blocks['maxItems'], 2);
    expect(item['required'], ['kind']);
    expect((itemProperties['kind'] as Map)['enum'], ['callout', 'progress']);
    expect((itemProperties['tone'] as Map)['enum'], [
      'celebrate',
      'steady',
      'nudge',
    ]);
    expect(
      (itemProperties['text'] as Map)['description'],
      contains('at most 120 characters'),
    );
    expect(
      blocks['description'],
      allOf([
        contains('callout on every report'),
        contains('Never a number FACTS do not carry'),
        contains('never only praise when the goal is off track'),
        contains('the app draws the bar and the week from its own numbers'),
      ]),
    );
    // Optional: a model that sends none still writes a valid report.
    expect(reportTool.parameters['required'], isNot(contains('blocks')));
  });

  test('the reply declares the writes it announces, optional and limited to '
      'the announceable tools (ADR 0199)', () {
    final reply = goalAgentTools.singleWhere(
      (tool) => tool.name == GoalAgentToolNames.replyToUser,
    );
    final properties = reply.parameters['properties'] as Map<String, dynamic>;
    final announced = properties['announcedActions'] as Map<String, dynamic>;
    expect(announced['type'], 'array');
    expect(
      (announced['items'] as Map<String, dynamic>)['enum'],
      goalAnnounceableToolNames,
    );
    expect(reply.parameters['required'], ['message']);
    expect(
      goalAnnounceableToolNames,
      isNot(contains(GoalAgentToolNames.replyToUser)),
    );
    expect(
      goalAnnounceableToolNames,
      everyElement(isIn([for (final tool in goalAgentTools) tool.name])),
    );
  });
}
